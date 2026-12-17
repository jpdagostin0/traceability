//! Collects doc comments from one Rust source file with `syn`.

use proc_macro2::Span;
use syn::spanned::Spanned;
use syn::visit::{self, Visit};
use syn::{Attribute, Expr, Fields, ImplItem, Item, Lit, Meta, Stmt, TraitItem, Type, Visibility};

use crate::model::ItemKind;
use crate::signature;

/// One line of a doc comment with its line number in the source file.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct DocLine {
    pub line: u32,
    pub text: String,
}

/// The doc comment of one item, module or statement.
#[derive(Debug, Clone)]
pub struct DocBlock {
    /// Path relative to the repository root, with `/` separators.
    pub file: String,
    /// Line of the documented item's name.
    pub line: u32,
    pub lines: Vec<DocLine>,
    pub target: Target,
}

/// What a doc comment is attached to.
#[derive(Debug, Clone)]
pub enum Target {
    /// Inner docs (`//!`) of a module; `crate_root` for `lib.rs` / `main.rs`.
    Module { crate_root: bool },
    /// A public item that can appear in the Rust reference.
    Rust(RustItem),
    /// Anything else: private items, statements in bodies, trait impls,
    /// enum variants. Only `@lua` comments on these are used.
    Other,
}

/// What the Rust reference needs to know about a public item.
#[derive(Debug, Clone)]
pub struct RustItem {
    pub kind: ItemKind,
    /// `respond`, `ScriptHost::handle`.
    pub name: String,
    pub signature: String,
    /// Parameter names and types, `self` excluded.
    pub params: Vec<(String, String)>,
    pub output: Option<String>,
}

/// Parses `text` and returns every doc comment in it.
pub fn file_docs(file: &str, text: &str, crate_root: bool) -> syn::Result<Vec<DocBlock>> {
    Ok(ast_docs(file, &syn::parse_file(text)?, crate_root))
}

/// Every doc comment of an already parsed file.
pub fn ast_docs(file: &str, ast: &syn::File, crate_root: bool) -> Vec<DocBlock> {
    let mut collector = Collector {
        file: file.to_owned(),
        blocks: Vec::new(),
        in_body: 0,
    };
    let lines = doc_lines(&ast.attrs, true);
    collector.push(1, lines, Target::Module { crate_root });
    for item in &ast.items {
        collector.visit_item(item);
    }
    collector.blocks
}

/// Names of the out-of-line modules declared `#[cfg(test)] mod name;`.
pub fn test_modules(ast: &syn::File) -> Vec<String> {
    ast.items
        .iter()
        .filter_map(|item| match item {
            Item::Mod(m) if m.content.is_none() && is_test_only(&m.attrs) => {
                Some(m.ident.to_string())
            }
            _ => None,
        })
        .collect()
}

/// Joins `#[doc]` attributes into unindented lines with line numbers.
pub fn doc_lines(attrs: &[Attribute], inner: bool) -> Vec<DocLine> {
    let mut lines = Vec::new();
    for attr in attrs {
        if !attr.path().is_ident("doc") || matches!(attr.style, syn::AttrStyle::Inner(_)) != inner {
            continue;
        }
        let Meta::NameValue(nv) = &attr.meta else {
            continue;
        };
        let Expr::Lit(lit) = &nv.value else { continue };
        let Lit::Str(s) = &lit.lit else { continue };
        let first = line_of(s.span());
        for (i, text) in s.value().split('\n').enumerate() {
            lines.push(DocLine {
                line: first + i as u32,
                text: text.trim_end().to_owned(),
            });
        }
    }
    strip_block_stars(&mut lines);
    unindent(&mut lines);
    while lines.first().is_some_and(|l| l.text.is_empty()) {
        lines.remove(0);
    }
    while lines.last().is_some_and(|l| l.text.is_empty()) {
        lines.pop();
    }
    lines
}

/// `/** ... */` comments often prefix lines with ` * `.
fn strip_block_stars(lines: &mut [DocLine]) {
    let starred = |l: &DocLine| l.text.trim_start().starts_with('*');
    let content: Vec<_> = lines.iter().filter(|l| !l.text.trim().is_empty()).collect();
    if content.len() < 2 || !content.iter().all(|l| starred(l)) {
        return;
    }
    for line in lines.iter_mut() {
        if let Some(rest) = line.text.trim_start().strip_prefix('*') {
            line.text = rest.to_owned();
        }
    }
}

/// Removes the indentation shared by all non-blank lines, like rustdoc.
fn unindent(lines: &mut [DocLine]) {
    let indent = lines
        .iter()
        .filter(|l| !l.text.trim().is_empty())
        .map(|l| l.text.len() - l.text.trim_start().len())
        .min()
        .unwrap_or(0);
    for line in lines {
        line.text = line.text.get(indent..).unwrap_or("").to_owned();
    }
}

fn line_of(span: Span) -> u32 {
    span.start().line as u32
}

fn is_public(vis: &Visibility) -> bool {
    matches!(vis, Visibility::Public(_))
}

/// `#[cfg(test)]`, including `#[cfg(all(test, ...))]` but not `not(test)`.
fn is_test_only(attrs: &[Attribute]) -> bool {
    attrs.iter().any(|attr| {
        let Meta::List(list) = &attr.meta else {
            return false;
        };
        if !attr.path().is_ident("cfg") {
            return false;
        }
        let text = list.tokens.to_string();
        let words: Vec<&str> = text
            .split(|c: char| !(c.is_alphanumeric() || c == '_'))
            .collect();
        words.contains(&"test") && !words.contains(&"not")
    })
}

/// `#[doc(hidden)]`.
fn is_hidden(attrs: &[Attribute]) -> bool {
    attrs.iter().any(|attr| {
        attr.path().is_ident("doc")
            && matches!(&attr.meta, Meta::List(list) if list.tokens.to_string().contains("hidden"))
    })
}

/// The last path segment of an impl's self type: `ScriptHost` for
/// `impl crate::ScriptHost<T>`.
fn type_name(ty: &Type) -> String {
    match ty {
        Type::Path(path) => path
            .path
            .segments
            .last()
            .map(|s| s.ident.to_string())
            .unwrap_or_default(),
        Type::Reference(r) => type_name(&r.elem),
        other => signature::ty(other),
    }
}

fn params(sig: &syn::Signature) -> Vec<(String, String)> {
    sig.inputs
        .iter()
        .filter_map(|arg| match arg {
            syn::FnArg::Typed(typed) => {
                // Destructuring patterns have no single name to document.
                let name = match &*typed.pat {
                    syn::Pat::Ident(ident) => ident.ident.to_string(),
                    _ => "_".to_owned(),
                };
                Some((name, signature::ty(&typed.ty)))
            }
            syn::FnArg::Receiver(_) => None,
        })
        .collect()
}

fn output(sig: &syn::Signature) -> Option<String> {
    match &sig.output {
        syn::ReturnType::Default => None,
        syn::ReturnType::Type(_, ty) => Some(signature::ty(ty)),
    }
}

struct Collector {
    file: String,
    blocks: Vec<DocBlock>,
    /// Depth of function bodies being visited; items inside are not part of
    /// the Rust reference.
    in_body: usize,
}

impl Collector {
    fn push(&mut self, line: u32, lines: Vec<DocLine>, target: Target) {
        if lines.is_empty() {
            return;
        }
        self.blocks.push(DocBlock {
            file: self.file.clone(),
            line,
            lines,
            target,
        });
    }

    /// Records outer docs of an item; `rust` is used when the item is
    /// public, outside any function body and not hidden.
    fn item(
        &mut self,
        attrs: &[Attribute],
        line: u32,
        public: bool,
        rust: impl FnOnce() -> RustItem,
    ) {
        let lines = doc_lines(attrs, false);
        if lines.is_empty() {
            return;
        }
        let target = if public && self.in_body == 0 && !is_hidden(attrs) {
            Target::Rust(rust())
        } else {
            Target::Other
        };
        self.push(line, lines, target);
    }

    fn simple(kind: ItemKind, name: String, item: &Item) -> impl FnOnce() -> RustItem {
        let signature = signature::item(item);
        move || RustItem {
            kind,
            name,
            signature,
            params: Vec::new(),
            output: None,
        }
    }

    fn fields(&mut self, owner: &str, public: bool, fields: &Fields) {
        for field in fields.iter() {
            let Some(ident) = &field.ident else { continue };
            let line = line_of(ident.span());
            let name = format!("{owner}::{ident}");
            let signature = signature::field(field);
            self.item(&field.attrs, line, public && is_public(&field.vis), || {
                RustItem {
                    kind: ItemKind::Field,
                    name,
                    signature,
                    params: Vec::new(),
                    output: None,
                }
            });
        }
    }

    fn body<T>(&mut self, f: impl FnOnce(&mut Self) -> T) -> T {
        self.in_body += 1;
        let result = f(self);
        self.in_body -= 1;
        result
    }

    fn impl_block(&mut self, block: &syn::ItemImpl) {
        let owner = type_name(&block.self_ty);
        let inherent = block.trait_.is_none();
        for member in &block.items {
            match member {
                ImplItem::Fn(f) => {
                    if is_test_only(&f.attrs) {
                        continue;
                    }
                    let name = format!("{owner}::{}", f.sig.ident);
                    let signature = signature::function(&f.vis, &f.sig);
                    let (p, o) = (params(&f.sig), output(&f.sig));
                    self.item(
                        &f.attrs,
                        line_of(f.sig.ident.span()),
                        inherent && is_public(&f.vis),
                        || RustItem {
                            kind: ItemKind::Method,
                            name,
                            signature,
                            params: p,
                            output: o,
                        },
                    );
                    self.body(|c| c.visit_block(&f.block));
                }
                ImplItem::Const(c) => {
                    let name = format!("{owner}::{}", c.ident);
                    let ty = signature::ty(&c.ty);
                    let vis = if is_public(&c.vis) { "pub " } else { "" };
                    let signature = format!("{vis}const {}: {ty}", c.ident);
                    self.item(
                        &c.attrs,
                        line_of(c.ident.span()),
                        inherent && is_public(&c.vis),
                        || RustItem {
                            kind: ItemKind::Field,
                            name,
                            signature,
                            params: Vec::new(),
                            output: None,
                        },
                    );
                }
                _ => {}
            }
        }
    }

    fn trait_block(&mut self, t: &syn::ItemTrait) {
        let public = is_public(&t.vis);
        for member in &t.items {
            if let TraitItem::Fn(f) = member {
                let name = format!("{}::{}", t.ident, f.sig.ident);
                let signature = signature::function(&Visibility::Inherited, &f.sig);
                let (p, o) = (params(&f.sig), output(&f.sig));
                self.item(&f.attrs, line_of(f.sig.ident.span()), public, || RustItem {
                    kind: ItemKind::Method,
                    name,
                    signature,
                    params: p,
                    output: o,
                });
                if let Some(block) = &f.default {
                    self.body(|c| c.visit_block(block));
                }
            }
        }
    }
}

impl<'ast> Visit<'ast> for Collector {
    fn visit_item(&mut self, item: &'ast Item) {
        let attrs: &[Attribute] = match item {
            Item::Const(i) => &i.attrs,
            Item::Enum(i) => &i.attrs,
            Item::Fn(i) => &i.attrs,
            Item::Impl(i) => &i.attrs,
            Item::Macro(i) => &i.attrs,
            Item::Mod(i) => &i.attrs,
            Item::Static(i) => &i.attrs,
            Item::Struct(i) => &i.attrs,
            Item::Trait(i) => &i.attrs,
            Item::Type(i) => &i.attrs,
            Item::Union(i) => &i.attrs,
            _ => &[],
        };
        if is_test_only(attrs) {
            return;
        }
        match item {
            Item::Fn(f) => {
                let name = f.sig.ident.to_string();
                let signature = signature::function(&f.vis, &f.sig);
                let (p, o) = (params(&f.sig), output(&f.sig));
                self.item(
                    &f.attrs,
                    line_of(f.sig.ident.span()),
                    is_public(&f.vis),
                    || RustItem {
                        kind: ItemKind::Function,
                        name,
                        signature,
                        params: p,
                        output: o,
                    },
                );
                self.body(|c| c.visit_block(&f.block));
            }
            Item::Struct(s) => {
                let make = Self::simple(ItemKind::Struct, s.ident.to_string(), item);
                self.item(&s.attrs, line_of(s.ident.span()), is_public(&s.vis), make);
                self.fields(&s.ident.to_string(), is_public(&s.vis), &s.fields);
            }
            Item::Union(u) => {
                let make = Self::simple(ItemKind::Struct, u.ident.to_string(), item);
                self.item(&u.attrs, line_of(u.ident.span()), is_public(&u.vis), make);
                self.fields(
                    &u.ident.to_string(),
                    is_public(&u.vis),
                    &Fields::Named(u.fields.clone()),
                );
            }
            Item::Enum(e) => {
                let make = Self::simple(ItemKind::Enum, e.ident.to_string(), item);
                self.item(&e.attrs, line_of(e.ident.span()), is_public(&e.vis), make);
                for variant in &e.variants {
                    let lines = doc_lines(&variant.attrs, false);
                    self.push(line_of(variant.ident.span()), lines, Target::Other);
                }
            }
            Item::Trait(t) => {
                let make = Self::simple(ItemKind::Trait, t.ident.to_string(), item);
                self.item(&t.attrs, line_of(t.ident.span()), is_public(&t.vis), make);
                self.trait_block(t);
            }
            Item::Type(t) => {
                let make = Self::simple(ItemKind::Type, t.ident.to_string(), item);
                self.item(&t.attrs, line_of(t.ident.span()), is_public(&t.vis), make);
            }
            Item::Const(c) => {
                let make = Self::simple(ItemKind::Field, c.ident.to_string(), item);
                self.item(&c.attrs, line_of(c.ident.span()), is_public(&c.vis), make);
            }
            Item::Static(s) => {
                let make = Self::simple(ItemKind::Field, s.ident.to_string(), item);
                self.item(&s.attrs, line_of(s.ident.span()), is_public(&s.vis), make);
            }
            Item::Impl(i) => {
                let lines = doc_lines(&i.attrs, false);
                self.push(line_of(i.impl_token.span), lines, Target::Other);
                self.impl_block(i);
            }
            Item::Mod(m) => {
                let mut lines = doc_lines(&m.attrs, false);
                if let Some((_, items)) = &m.content {
                    // Inner docs of an inline module follow its outer docs.
                    let inner = doc_lines(&m.attrs, true);
                    lines.extend(inner);
                    self.push(
                        line_of(m.ident.span()),
                        lines,
                        Target::Module { crate_root: false },
                    );
                    for item in items {
                        self.visit_item(item);
                    }
                } else {
                    self.push(
                        line_of(m.ident.span()),
                        lines,
                        Target::Module { crate_root: false },
                    );
                }
            }
            Item::Macro(m) => {
                let lines = doc_lines(&m.attrs, false);
                self.push(line_of(m.mac.path.span()), lines, Target::Other);
            }
            _ => {}
        }
    }

    fn visit_stmt(&mut self, stmt: &'ast Stmt) {
        match stmt {
            Stmt::Local(local) => {
                let lines = doc_lines(&local.attrs, false);
                self.push(line_of(local.let_token.span), lines, Target::Other);
            }
            Stmt::Macro(m) => {
                let lines = doc_lines(&m.attrs, false);
                self.push(line_of(m.mac.path.span()), lines, Target::Other);
            }
            Stmt::Expr(expr, _) => {
                if let Some(attrs) = expr_attrs(expr) {
                    // The expression's span starts at its attributes.
                    let lines = doc_lines(attrs, false);
                    let line = lines.last().map_or(line_of(expr.span()), |l| l.line + 1);
                    self.push(line, lines, Target::Other);
                }
            }
            Stmt::Item(item) => {
                self.visit_item(item);
                return;
            }
        }
        visit::visit_stmt(self, stmt);
    }
}

/// Attributes of the expression kinds that commonly start a statement, such
/// as `methods.add_method(...)` with a doc comment above it.
fn expr_attrs(expr: &Expr) -> Option<&[Attribute]> {
    Some(match expr {
        Expr::Assign(e) => &e.attrs,
        Expr::Block(e) => &e.attrs,
        Expr::Call(e) => &e.attrs,
        Expr::Closure(e) => &e.attrs,
        Expr::Macro(e) => &e.attrs,
        Expr::MethodCall(e) => &e.attrs,
        Expr::Path(e) => &e.attrs,
        Expr::Try(e) => &e.attrs,
        Expr::Unsafe(e) => &e.attrs,
        _ => return None,
    })
}

#[cfg(test)]
mod tests {
    use super::*;

    const SOURCE: &str = r#"//! Crate docs.
//!
//!     indented

/// A public function.
pub fn public(a: u8, (b, c): (u8, u8)) -> u8 { a }

/// A private helper.
fn private() {
    /// @lua pass:push()
    methods.add_method("push", |_, _, ()| Ok(()));
    /// @lua pass:pop()
    let pop = 1;
}

/// The host.
pub struct Host {
    /// Visible.
    pub visible: u32,
    /// Hidden.
    hidden: u32,
}

impl Host {
    /// Makes one.
    pub fn new() -> Self { Host { visible: 0, hidden: 0 } }
    /// Internal.
    fn internal(&self) {}
}

impl Default for Host {
    /// Trait impl docs.
    fn default() -> Self { Self::new() }
}

/**
 * Starred block.
 * @brief Two lines.
 */
pub const MAX: u32 = 3;

#[cfg(test)]
mod tests {
    /// Never seen.
    pub fn t() {}
}

/// @luamodule pipeline.math
pub mod math {}
"#;

    fn blocks() -> Vec<DocBlock> {
        file_docs("crates/x/src/lib.rs", SOURCE, true).unwrap()
    }

    fn rust_names(blocks: &[DocBlock]) -> Vec<String> {
        blocks
            .iter()
            .filter_map(|b| match &b.target {
                Target::Rust(item) => Some(item.name.clone()),
                _ => None,
            })
            .collect()
    }

    #[test]
    fn crate_docs_keep_relative_indentation() {
        let blocks = blocks();
        assert!(matches!(
            blocks[0].target,
            Target::Module { crate_root: true }
        ));
        let text: Vec<_> = blocks[0]
            .lines
            .iter()
            .map(|l| (l.line, l.text.as_str()))
            .collect();
        assert_eq!(text, [(1, "Crate docs."), (2, ""), (3, "    indented")]);
    }

    #[test]
    fn only_public_items_reach_the_rust_reference() {
        let names = rust_names(&blocks());
        assert_eq!(
            names,
            ["public", "Host", "Host::visible", "Host::new", "MAX"]
        );
    }

    #[test]
    fn statements_in_bodies_are_collected() {
        let blocks = blocks();
        let lua: Vec<_> = blocks
            .iter()
            .filter(|b| b.lines.iter().any(|l| l.text.starts_with("@lua ")))
            .map(|b| (b.line, b.lines[0].line))
            .collect();
        assert_eq!(lua, [(11, 10), (13, 12)]);
    }

    #[test]
    fn params_and_lines_come_from_the_ast() {
        let blocks = blocks();
        let Target::Rust(item) = &blocks[1].target else {
            panic!()
        };
        assert_eq!(blocks[1].line, 6);
        assert_eq!(
            item.params,
            [("a".into(), "u8".into()), ("_".into(), "(u8, u8)".into())]
        );
        assert_eq!(item.output.as_deref(), Some("u8"));
        assert_eq!(
            item.signature,
            "pub fn public(a: u8, (b, c): (u8, u8)) -> u8"
        );
    }

    #[test]
    fn block_comments_lose_their_stars() {
        let blocks = blocks();
        let max = blocks
            .iter()
            .find(|b| b.lines[0].text == "Starred block.")
            .unwrap();
        assert_eq!(max.lines[1].text, "@brief Two lines.");
        assert_eq!(max.lines[0].line, 37);
    }

    #[test]
    fn test_modules_are_skipped() {
        assert!(blocks().iter().all(|b| b.lines[0].text != "Never seen."));
    }
}
