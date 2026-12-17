//! Renders Rust declarations without bodies or attributes, for the Rust
//! reference.

use syn::{Block, Fields, FnArg, Item, ItemFn, Signature, TraitItem, Type, Visibility};

/// Formats one item with prettyplease.
fn unparse(item: Item) -> String {
    let file = syn::File {
        shebang: None,
        frontmatter: None,
        attrs: Vec::new(),
        items: vec![item],
    };
    prettyplease::unparse(&file).trim().to_owned()
}

/// A function or method signature: `pub fn respond(request: &[u8]) -> Vec<u8>`.
pub fn function(vis: &Visibility, sig: &Signature) -> String {
    let mut sig = sig.clone();
    for arg in &mut sig.inputs {
        match arg {
            FnArg::Receiver(receiver) => receiver.attrs.clear(),
            FnArg::Typed(typed) => typed.attrs.clear(),
        }
    }
    let item = ItemFn {
        attrs: Vec::new(),
        vis: vis.clone(),
        modifiers: Default::default(),
        sig,
        block: Box::new(Block {
            brace_token: Default::default(),
            stmts: Vec::new(),
        }),
    };
    let text = unparse(Item::Fn(item));
    text.strip_suffix("{}")
        .unwrap_or(&text)
        .trim_end()
        .to_owned()
}

/// A type as source text: `&[u8]`, `Vec<u8>`.
pub fn ty(ty: &Type) -> String {
    let alias: Item = syn::parse_quote!(type T = #ty;);
    let text = unparse(alias);
    text.strip_prefix("type T = ")
        .and_then(|rest| rest.strip_suffix(';'))
        .unwrap_or(&text)
        .to_owned()
}

/// A field declaration: `pub title: String`.
pub fn field(field: &syn::Field) -> String {
    let vis = match field.vis {
        Visibility::Public(_) => "pub ",
        _ => "",
    };
    let name = field
        .ident
        .as_ref()
        .map(|i| format!("{i}: "))
        .unwrap_or_default();
    format!("{vis}{name}{}", ty(&field.ty))
}

/// A declaration with attributes, private fields and default method bodies
/// removed.
pub fn item(item: &Item) -> String {
    let mut item = item.clone();
    match &mut item {
        Item::Struct(s) => {
            s.attrs.clear();
            strip_fields(&mut s.fields);
        }
        Item::Union(u) => {
            u.attrs.clear();
            u.fields.named = std::mem::take(&mut u.fields.named)
                .into_pairs()
                .filter(|pair| matches!(pair.value().vis, Visibility::Public(_)))
                .map(|pair| {
                    let mut field = pair.into_value();
                    field.attrs.clear();
                    field
                })
                .collect();
        }
        Item::Enum(e) => {
            e.attrs.clear();
            for variant in &mut e.variants {
                variant.attrs.clear();
                for field in variant.fields.iter_mut() {
                    field.attrs.clear();
                }
            }
        }
        Item::Trait(t) => {
            t.attrs.clear();
            for member in &mut t.items {
                match member {
                    TraitItem::Fn(f) => {
                        f.attrs.clear();
                        f.default = None;
                        f.semi_token = Some(Default::default());
                    }
                    TraitItem::Const(c) => c.attrs.clear(),
                    TraitItem::Type(t) => t.attrs.clear(),
                    _ => {}
                }
            }
        }
        Item::Type(t) => t.attrs.clear(),
        Item::Const(c) => c.attrs.clear(),
        Item::Static(s) => s.attrs.clear(),
        Item::Fn(f) => return function(&f.vis, &f.sig),
        _ => {}
    }
    unparse(item)
}

/// Keeps public named fields only; tuple fields stay so the arity is right.
fn strip_fields(fields: &mut Fields) {
    if let Fields::Named(named) = fields {
        named.named = std::mem::take(&mut named.named)
            .into_pairs()
            .filter(|pair| matches!(pair.value().vis, Visibility::Public(_)))
            .map(|pair| pair.into_value())
            .collect();
    }
    for field in fields.iter_mut() {
        field.attrs.clear();
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn parse(src: &str) -> Item {
        syn::parse_str(src).unwrap()
    }

    #[test]
    fn functions_lose_their_bodies() {
        let Item::Fn(f) = parse("/// doc\npub fn respond(request: &[u8]) -> Vec<u8> { todo!() }")
        else {
            panic!()
        };
        assert_eq!(
            function(&f.vis, &f.sig),
            "pub fn respond(request: &[u8]) -> Vec<u8>"
        );
    }

    #[test]
    fn structs_hide_private_fields() {
        let s = parse("#[derive(Debug)]\npub struct A {\n/// x\npub x: f32,\ny: f32 }");
        assert_eq!(item(&s), "pub struct A {\n    pub x: f32,\n}");
    }

    #[test]
    fn traits_lose_default_bodies() {
        let t = parse("pub trait T { /// d\nfn a(&self) -> u8 { 1 } }");
        assert_eq!(item(&t), "pub trait T {\n    fn a(&self) -> u8;\n}");
    }

    #[test]
    fn types_render_compactly() {
        let t: Type = syn::parse_str("& [ u8 ]").unwrap();
        assert_eq!(ty(&t), "&[u8]");
    }
}
