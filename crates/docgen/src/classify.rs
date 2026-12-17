//! Sorts doc comments into the Lua and Rust references.
//!
//! Rules (documented for comment writers in `crates/docgen/README.md`):
//!
//! - A comment with `@lua` or `@luafield` documents the Lua API. Its section
//!   is chosen from the first segment of the name: `pipeline...` names are
//!   module members (section = everything before the last `.`/`:`), any
//!   other first segment is a receiver variable resolved to a class.
//! - A comment with `@luamodule <name>` gives that section its summary.
//! - Other comments on public items form the Rust reference.

use std::collections::{BTreeMap, HashMap, HashSet};

use crate::diag::Diagnostics;
use crate::lua_sig::{self, LuaSig};
use crate::markdown;
use crate::model::{
    ApiDocs, ApiItem, ApiParam, ApiReference, ApiReturn, ApiSection, ItemKind, ReferenceId, Source,
};
use crate::parse::{DocBlock, RustItem, Target};
use crate::source::CrateDocs;
use crate::tags::{self, Doc};

/// The global table every script talks to.
pub const GLOBAL: &str = "pipeline";

/// Type used when a comment does not give one.
pub const UNKNOWN_TYPE: &str = "any";

const LUA_TITLE: &str = "Lua API";
const LUA_SUMMARY: &str =
    "Scripts define a scene through callbacks on the global `pipeline` table.";
const RUST_TITLE: &str = "Rust API";
const RUST_SUMMARY: &str = "The crates behind the two wasm stages.";

/// A comment whose tags are split, with the block it came from.
struct Entry<'a> {
    block: &'a DocBlock,
    doc: Doc,
}

/// Builds both references from the doc comments of `crates`.
pub fn build(crates: &[CrateDocs], diags: &mut Diagnostics) -> ApiDocs {
    let mut lua = Vec::new();
    let mut summaries: BTreeMap<String, String> = BTreeMap::new();
    let mut operators: BTreeMap<String, Vec<String>> = BTreeMap::new();
    let mut rust_sections = Vec::new();

    for krate in crates {
        let mut crate_summary = String::new();
        let mut rust_items = Vec::new();
        for block in &krate.blocks {
            let doc = tags::split(&block.file, &block.lines, diags);
            if let (Some(first), None) = (doc.lua_operators.first(), &doc.lua_module) {
                diags.warn(
                    &block.file,
                    first.line,
                    "@luaoperator outside a @luamodule comment",
                );
            }
            if let Some(module) = &doc.lua_module {
                let ops = doc.lua_operators.iter().map(|t| t.value.clone());
                operators
                    .entry(module.value.clone())
                    .or_default()
                    .extend(ops);
                let text = with_brief(&doc);
                let summary = convert(&text, "lua", block, diags);
                if summaries.insert(module.value.clone(), summary).is_some() {
                    diags.warn(
                        &block.file,
                        module.line,
                        format!("second @luamodule {}", module.value),
                    );
                }
                if doc.is_lua() {
                    lua.push(Entry { block, doc });
                }
                continue;
            }
            if doc.is_lua() {
                lua.push(Entry { block, doc });
                continue;
            }
            match &block.target {
                Target::Module { crate_root: true } => {
                    crate_summary = convert(&with_brief(&doc), "rust", block, diags);
                }
                Target::Rust(item) => rust_items.push((block, doc, item)),
                _ => {}
            }
        }
        rust_sections.push(rust_section(&krate.name, crate_summary, rust_items, diags));
    }

    ApiDocs {
        references: vec![
            ApiReference {
                id: ReferenceId::Lua,
                title: LUA_TITLE.to_owned(),
                summary: LUA_SUMMARY.to_owned(),
                sections: lua_sections(lua, summaries, operators, diags),
            },
            ApiReference {
                id: ReferenceId::Rust,
                title: RUST_TITLE.to_owned(),
                summary: RUST_SUMMARY.to_owned(),
                sections: rust_sections,
            },
        ],
    }
}

/// Brief and body as one Doxygen text, for summaries.
fn with_brief(doc: &Doc) -> String {
    let body = doc.body.join("\n");
    match &doc.brief {
        Some(brief) => format!("{brief}\n\n{body}"),
        None => body,
    }
}

fn convert(text: &str, lang: &str, block: &DocBlock, diags: &mut Diagnostics) -> String {
    markdown::convert(text, lang).unwrap_or_else(|err| {
        diags.error(
            &block.file,
            block.line,
            format!("cannot convert to Markdown: {err}"),
        );
        String::new()
    })
}

/// The brief (plain text) and description (Markdown) of a comment. Without
/// `@brief`, the first sentence of the first paragraph is the brief.
fn brief_and_description(
    brief: Option<&str>,
    body: &[String],
    lang: &str,
    block: &DocBlock,
    diags: &mut Diagnostics,
) -> (String, String) {
    let (brief, rest) = match brief {
        Some(brief) => (brief.to_owned(), body.join("\n")),
        None => {
            let start = body
                .iter()
                .position(|l| !l.trim().is_empty())
                .unwrap_or(body.len());
            let is_fence =
                |l: &String| l.trim_start().starts_with("```") || l.trim_start().starts_with("~~~");
            if body.get(start).is_some_and(is_fence) {
                (String::new(), body.join("\n"))
            } else {
                let end = body[start..]
                    .iter()
                    .position(|l| l.trim().is_empty() || is_fence(l))
                    .map_or(body.len(), |n| start + n);
                let paragraph = body[start..end].join("\n");
                let (sentence, remainder) = markdown::first_sentence(&paragraph);
                let rest = format!("{remainder}\n{}", body[end..].join("\n"));
                (sentence, rest)
            }
        }
    };
    let brief = markdown::plain(&convert(&brief, lang, block, diags));
    (brief, convert(&rest, lang, block, diags))
}

fn unique_id(used: &mut HashSet<String>, base: &str) -> String {
    let mut id = base.to_owned();
    let mut n = 2;
    while !used.insert(id.clone()) {
        id = format!("{base}-{n}");
        n += 1;
    }
    id
}

fn is_module_root(root: &str, modules: &HashSet<String>) -> bool {
    root == GLOBAL || modules.contains(root)
}

/// A class-like type: `Pass`, `Config.timeline`.
fn is_class_name(ty: &str) -> bool {
    ty.chars().next().is_some_and(char::is_uppercase)
        && ty
            .chars()
            .all(|c| c.is_alphanumeric() || c == '_' || c == '.')
}

fn capitalise(name: &str) -> String {
    let mut chars = name.chars();
    chars
        .next()
        .map(|c| c.to_uppercase().chain(chars).collect())
        .unwrap_or_default()
}

/// One Lua signature of an entry, ready to become an item.
struct Placed<'a> {
    entry: usize,
    sig: LuaSig,
    section: String,
    kind: ItemKind,
    id: String,
    /// A second or later `@lua` line of the same comment.
    overload: bool,
    order: (&'a str, u32, usize),
}

fn lua_sections(
    entries: Vec<Entry<'_>>,
    summaries: BTreeMap<String, String>,
    operators: BTreeMap<String, Vec<String>>,
    diags: &mut Diagnostics,
) -> Vec<ApiSection> {
    let mut sigs: Vec<Vec<LuaSig>> = Vec::new();
    for entry in &entries {
        let mut parsed = Vec::new();
        let tagged = entry.doc.lua.iter().map(|t| (t.line, t.value.clone()));
        let field = entry.doc.lua_field.iter().map(|f| (f.line, f.name.clone()));
        for (line, text) in tagged.chain(field) {
            match lua_sig::parse(&text) {
                Ok(sig) if sig.path.len() < 2 => {
                    diags.error(
                        &entry.block.file,
                        line,
                        format!("`{}` names no member", sig.name),
                    );
                }
                Ok(sig) => parsed.push(sig),
                Err(message) => diags.error(&entry.block.file, line, message),
            }
        }
        sigs.push(parsed);
    }

    // Receiver variables typed by a documented parameter (`@param pass
    // `Pass``) name their class.
    let mut receivers: HashMap<String, String> = HashMap::new();
    for entry in &entries {
        for param in &entry.doc.params {
            let Some(ty) = &param.ty else { continue };
            if is_class_name(ty) && !receivers.contains_key(&param.name) {
                receivers.insert(param.name.clone(), ty.clone());
            }
        }
    }

    // `@luamodule pass` means the class of the `pass` receiver: a name
    // typed by a parameter or used before `:` in a signature.
    let method_roots: HashSet<&str> = sigs
        .iter()
        .flatten()
        .filter(|sig| sig.method && sig.root() != GLOBAL)
        .map(|sig| sig.root())
        .collect();
    let section_of = |name: String| match receivers.get(&name) {
        Some(class) => class.clone(),
        None if method_roots.contains(name.as_str()) => capitalise(&name),
        None => name,
    };
    let operators: BTreeMap<String, Vec<String>> = operators
        .into_iter()
        .map(|(name, ops)| (section_of(name), ops))
        .collect();
    let summaries: BTreeMap<String, String> = summaries
        .into_iter()
        .map(|(name, summary)| (section_of(name), summary))
        .collect();
    // Other lowercase @luamodule roots are global tables like `pipeline`.
    let modules: HashSet<String> = summaries
        .keys()
        .filter_map(|name| name.split(['.', ':']).next())
        .filter(|root| root.chars().next().is_some_and(char::is_lowercase))
        .map(str::to_owned)
        .collect();

    let mut placed = Vec::new();
    let mut used = HashSet::new();
    for (index, (entry, entry_sigs)) in entries.iter().zip(sigs).enumerate() {
        let mut first_section: Option<String> = None;
        for (n, sig) in entry_sigs.into_iter().enumerate() {
            let root = sig.root().to_owned();
            let (section, kind, base_id) = if is_module_root(&root, &modules) {
                let section = sig.path[..sig.path.len() - 1].join(".");
                // Functions directly on the global table are the script's
                // callbacks; library functions live in sub-tables.
                let direct = root == GLOBAL && sig.path.len() == 2 && !sig.method;
                let kind = if entry.doc.callback
                    || sig.function_keyword
                    || (direct && sig.params.is_some())
                {
                    ItemKind::Callback
                } else if sig.params.is_none() {
                    ItemKind::Field
                } else if sig.method {
                    ItemKind::Method
                } else {
                    ItemKind::Function
                };
                let id = sig.path.join(".");
                (section, kind, id)
            } else {
                let class = entry
                    .doc
                    .lua_class
                    .as_ref()
                    .map(|c| c.value.clone())
                    .or_else(|| receivers.get(&root).cloned())
                    .unwrap_or_else(|| capitalise(&root));
                let kind = if sig.params.is_none() {
                    ItemKind::Field
                } else if sig.method {
                    ItemKind::Method
                } else {
                    ItemKind::Function
                };
                let id = format!("{class}.{}", sig.path[1..].join("."));
                (class, kind, id)
            };
            let id = unique_id(&mut used, &base_id);
            let order = (entry.block.file.as_str(), entry.block.line, n);
            // A signature in another section (`mat.inv(A)` and `A:inv()`)
            // documents a second entry point, not an overload.
            let overload = n > 0 && first_section.as_ref() == Some(&section);
            first_section.get_or_insert_with(|| section.clone());
            placed.push(Placed {
                entry: index,
                sig,
                section,
                kind,
                id,
                overload,
                order,
            });
        }
    }

    let mut sections: BTreeMap<(u8, String), Vec<Placed>> = BTreeMap::new();
    for name in summaries.keys() {
        sections.entry(section_key(name, &modules)).or_default();
    }
    for p in placed {
        sections
            .entry(section_key(&p.section, &modules))
            .or_default()
            .push(p);
    }

    let mut out = Vec::new();
    for ((_, name), mut items) in sections {
        items.sort_by(|a, b| {
            let callback = |p: &Placed| p.kind != ItemKind::Callback;
            (callback(a), a.order).cmp(&(callback(b), b.order))
        });
        let items = items
            .iter()
            .map(|p| lua_item(&entries[p.entry], p, diags))
            .collect();
        let summary = summaries.get(&name).cloned().unwrap_or_default();
        out.push(ApiSection {
            id: name.clone(),
            title: name.clone(),
            summary,
            items,
            operators: operators.get(&name).cloned().unwrap_or_default(),
        });
    }
    out
}

/// `pipeline` first, then other modules, then classes, each alphabetical.
fn section_key(name: &str, modules: &HashSet<String>) -> (u8, String) {
    let root = name.split(['.', ':']).next().unwrap_or(name);
    let rank = if name == GLOBAL {
        0
    } else if is_module_root(root, modules) {
        1
    } else {
        2
    };
    (rank, name.to_owned())
}

fn lua_item(entry: &Entry<'_>, placed: &Placed<'_>, diags: &mut Diagnostics) -> ApiItem {
    let Entry { block, doc } = entry;
    let sig = &placed.sig;
    let file = block.file.as_str();
    let overload = placed.overload;

    let mut brief_text = doc.brief.clone();
    let mut body = doc.body.clone();
    if let Some(field) = &doc.lua_field
        && brief_text.is_none()
        && !field.description.is_empty()
    {
        let (sentence, rest) = markdown::first_sentence(&field.description);
        brief_text = Some(sentence);
        body.splice(0..0, [rest, String::new()]);
    }
    let (brief, description) =
        brief_and_description(brief_text.as_deref(), &body, "lua", block, diags);
    if brief.is_empty() && !overload {
        diags.warn(file, block.line, format!("`{}` has no brief", sig.name));
    }

    let mut params = Vec::new();
    for sp in sig.params.iter().flatten() {
        let documented = doc.params.iter().find(|p| p.name == sp.name);
        let ty = match documented.and_then(|p| p.ty.clone()) {
            Some(ty) => ty,
            None => {
                if !overload {
                    diags.warn(
                        file,
                        block.line,
                        format!("`{}`: parameter `{}` has no type", sig.name, sp.name),
                    );
                }
                UNKNOWN_TYPE.to_owned()
            }
        };
        let description = documented.map_or(String::new(), |p| {
            convert(&p.description, "lua", block, diags)
        });
        params.push(ApiParam {
            name: sp.name.clone(),
            ty,
            optional: sp.optional || documented.is_some_and(|p| p.optional),
            description,
        });
    }
    if !overload {
        let all_names: HashSet<String> = doc
            .lua
            .iter()
            .filter_map(|t| lua_sig::parse(&t.value).ok())
            .flat_map(|s| s.params.unwrap_or_default())
            .map(|p| p.name)
            .collect();
        for param in &doc.params {
            if sig.params.is_some() && !all_names.contains(&param.name) {
                diags.warn(
                    file,
                    param.line,
                    format!("`{}` has no parameter `{}`", sig.name, param.name),
                );
            }
        }
    }

    let mut returns: Vec<ApiReturn> = doc
        .returns
        .iter()
        .map(|r| {
            let ty = r.ty.clone().unwrap_or_else(|| {
                diags.warn(file, r.line, format!("`{}`: @return has no type", sig.name));
                UNKNOWN_TYPE.to_owned()
            });
            ApiReturn {
                ty,
                description: convert(&r.description, "lua", block, diags),
            }
        })
        .collect();
    if placed.kind == ItemKind::Field {
        let ty = doc
            .lua_field
            .as_ref()
            .and_then(|f| f.ty.clone())
            .or_else(|| doc.field_type.as_ref().map(|t| t.value.clone()));
        if let Some(ty) = ty {
            returns = vec![ApiReturn {
                ty,
                description: String::new(),
            }];
        } else if returns.is_empty() {
            diags.warn(
                file,
                block.line,
                format!("field `{}` has no type", sig.name),
            );
            returns = vec![ApiReturn {
                ty: UNKNOWN_TYPE.to_owned(),
                description: String::new(),
            }];
        }
    }

    ApiItem {
        id: placed.id.clone(),
        name: sig.name.clone(),
        kind: placed.kind,
        signature: sig.written.clone(),
        brief,
        description: if overload { String::new() } else { description },
        params,
        returns,
        source: Source {
            file: file.to_owned(),
            line: block.line,
        },
    }
}

fn rust_section(
    crate_name: &str,
    summary: String,
    items: Vec<(&DocBlock, Doc, &RustItem)>,
    diags: &mut Diagnostics,
) -> ApiSection {
    let section_id = crate_name.replace('-', "_");
    let mut used = HashSet::new();
    let mut out = Vec::new();
    for (block, doc, item) in items {
        let (brief, description) =
            brief_and_description(doc.brief.as_deref(), &doc.body, "rust", block, diags);
        let mut params = Vec::new();
        if !doc.params.is_empty() {
            for (name, ty) in &item.params {
                let documented = doc.params.iter().find(|p| &p.name == name);
                params.push(ApiParam {
                    name: name.clone(),
                    ty: documented
                        .and_then(|p| p.ty.clone())
                        .unwrap_or_else(|| ty.clone()),
                    optional: documented.is_some_and(|p| p.optional),
                    description: documented.map_or(String::new(), |p| {
                        convert(&p.description, "rust", block, diags)
                    }),
                });
            }
            for param in &doc.params {
                if !item.params.iter().any(|(name, _)| name == &param.name) {
                    diags.warn(
                        &block.file,
                        param.line,
                        format!("`{}` has no parameter `{}`", item.name, param.name),
                    );
                }
            }
        }
        let returns = doc
            .returns
            .iter()
            .map(|r| ApiReturn {
                ty: r
                    .ty
                    .clone()
                    .or_else(|| item.output.clone())
                    .unwrap_or_default(),
                description: convert(&r.description, "rust", block, diags),
            })
            .collect();
        let id = unique_id(
            &mut used,
            &format!("{section_id}.{}", item.name.replace("::", ".")),
        );
        out.push(ApiItem {
            id,
            name: item.name.clone(),
            kind: item.kind,
            signature: item.signature.clone(),
            brief,
            description,
            params,
            returns,
            source: Source {
                file: block.file.clone(),
                line: block.line,
            },
        });
    }
    ApiSection {
        id: section_id,
        title: crate_name.to_owned(),
        summary,
        items: out,
        operators: Vec::new(),
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::parse;

    fn build_from(src: &str) -> (ApiDocs, Vec<String>) {
        let blocks = parse::file_docs("x.rs", src, true).unwrap();
        let krate = CrateDocs {
            name: "pipeline-x".into(),
            blocks,
        };
        let mut diags = Diagnostics::default();
        let docs = build(&[krate], &mut diags);
        (
            docs,
            diags
                .into_sorted()
                .iter()
                .map(ToString::to_string)
                .collect(),
        )
    }

    fn lua_ids(docs: &ApiDocs) -> Vec<(String, String)> {
        docs.references[0]
            .sections
            .iter()
            .flat_map(|s| s.items.iter().map(move |i| (s.id.clone(), i.id.clone())))
            .collect()
    }

    #[test]
    fn receivers_resolve_to_classes() {
        let (docs, diags) = build_from(
            "/// @brief A.\n/// @lua function pipeline.draw(p)\n/// @param p `Pass` P.\nfn a() {}\n\
             /// @brief B.\n/// @lua p:push()\nfn b() {}\n\
             /// @brief C.\n/// @lua mesh:clear()\n/// @luaclass Model\nfn c() {}\n\
             /// @brief D.\n/// @lua track:get()\nfn d() {}\n",
        );
        assert!(diags.is_empty(), "{diags:?}");
        let ids = lua_ids(&docs);
        let pairs: Vec<(&str, &str)> = ids.iter().map(|(s, i)| (s.as_str(), i.as_str())).collect();
        assert_eq!(
            pairs,
            [
                ("pipeline", "pipeline.draw"),
                ("Model", "Model.clear"),
                ("Pass", "Pass.push"),
                ("Track", "Track.get")
            ]
        );
    }

    #[test]
    fn lowercase_luamodule_roots_are_globals() {
        let (docs, _) = build_from(
            "//! @luamodule util\n//! Helpers.\n\n/// @brief A.\n/// @lua util.f()\nfn a() {}\n",
        );
        let section = &docs.references[0].sections[0];
        assert_eq!(
            (section.id.as_str(), section.summary.as_str()),
            ("util", "Helpers.")
        );
        assert_eq!(section.items[0].kind, ItemKind::Function);
        let lua = crate::meta::write(&docs);
        assert!(lua.contains("\n---@class util\nutil = {}\n"), "{lua}");
    }

    #[test]
    fn global_functions_are_callbacks() {
        let (docs, _) = build_from(
            "/// @brief A.\n/// @lua pipeline.draw(pass)\nfn a() {}\n/// @brief B.\n/// @lua pipeline.math.f()\nfn b() {}\n",
        );
        let kinds: Vec<ItemKind> = docs.references[0]
            .sections
            .iter()
            .flat_map(|s| s.items.iter().map(|i| i.kind))
            .collect();
        assert_eq!(kinds, [ItemKind::Callback, ItemKind::Function]);
    }

    #[test]
    fn impl_block_docs_count() {
        let (docs, _) = build_from("/// @luamodule Pass\n/// Draws.\nimpl UserData for Pass {}\n");
        assert_eq!(docs.references[0].sections[0].summary, "Draws.");
    }

    #[test]
    fn luamodule_on_a_receiver_names_its_class() {
        let (docs, _) = build_from(
            "//! @luamodule pass\n//! Draws.\n\n/// @brief A.\n/// @lua function pipeline.draw(pass)\n/// @param pass `Pass`\nfn a() {}\n/// @brief B.\n/// @lua pass:push()\nfn b() {}\n",
        );
        let sections: Vec<(&str, &str)> = docs.references[0]
            .sections
            .iter()
            .map(|s| (s.id.as_str(), s.summary.as_str()))
            .collect();
        assert_eq!(sections, [("pipeline", ""), ("Pass", "Draws.")]);
        let (docs, _) = build_from(
            "//! @luamodule track\n//! Keyframes.\n\n/// @brief A.\n/// @lua track:get()\nfn a() {}\n",
        );
        let section = &docs.references[0].sections[0];
        assert_eq!(
            (section.id.as_str(), section.summary.as_str()),
            ("Track", "Keyframes.")
        );
    }

    #[test]
    fn operators_annotate_their_class() {
        let (docs, diags) = build_from(
            "//! @luamodule Vec\n//! Vectors.\n//! @luaoperator add(Vec): Vec\n\n\
             /// @brief A.\n/// @lua v:len()\n/// @luaclass Vec\nfn a() {}\n",
        );
        assert!(diags.is_empty(), "{diags:?}");
        let section = &docs.references[0].sections[0];
        assert_eq!(section.operators, ["add(Vec): Vec"]);
        assert_eq!(section.summary, "Vectors.");
        let lua = crate::meta::write(&docs);
        assert!(
            lua.contains("---@class Vec\n---@operator add(Vec): Vec\n"),
            "{lua}"
        );
        let (_, diags) = build_from("/// @luaoperator add(Vec): Vec\nfn a() {}\n");
        assert_eq!(
            diags,
            ["x.rs:1: warning: @luaoperator outside a @luamodule comment"]
        );
    }

    #[test]
    fn signatures_in_other_sections_keep_the_description() {
        let (docs, diags) = build_from(
            "//! @luamodule m\n//! M.\n\n\
             /// @brief Inverts.\n///\n/// Fails when singular.\n///\n\
             /// @lua m.inv(A)\n/// @lua A:inv()\n/// @lua m.inverse(A)\n\
             /// @param A `Mat` Input.\nfn a() {}\n",
        );
        assert!(diags.is_empty(), "{diags:?}");
        let items: Vec<(&str, &str)> = docs.references[0]
            .sections
            .iter()
            .flat_map(|s| s.items.iter())
            .map(|i| (i.id.as_str(), i.description.as_str()))
            .collect();
        assert_eq!(
            items,
            [
                ("m.inv", "Fails when singular."),
                ("m.inverse", ""),
                ("Mat.inv", "Fails when singular.")
            ]
        );
    }

    #[test]
    fn names_need_a_member() {
        let (_, diags) = build_from("/// @lua pipeline\nfn a() {}\n");
        assert_eq!(diags, ["x.rs:1: error: `pipeline` names no member"]);
    }

    #[test]
    fn undocumented_parameters_are_reported() {
        let (_, diags) = build_from(
            "/// @brief A.\n/// @lua pass:a(x)\n/// @param x `number`\n/// @param y `number`\nfn a() {}\n",
        );
        assert_eq!(diags, ["x.rs:4: warning: `pass:a` has no parameter `y`"]);
    }

    #[test]
    fn lua_items_stay_out_of_the_rust_reference() {
        let (docs, _) = build_from(
            "/// @brief A.\n/// @lua pass:a()\npub fn a() {}\n/// Plain.\npub fn b() {}\n",
        );
        let rust: Vec<&str> = docs.references[1].sections[0]
            .items
            .iter()
            .map(|i| i.name.as_str())
            .collect();
        assert_eq!(rust, ["b"]);
    }
}
