//! The JSON document, mirroring `web/src/docs/types.ts` field for field.

use serde::{Deserialize, Serialize};

/// Root of `api.json`.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct ApiDocs {
    pub references: Vec<ApiReference>,
}

/// One reference per language.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct ApiReference {
    pub id: ReferenceId,
    pub title: String,
    pub summary: String,
    pub sections: Vec<ApiSection>,
}

/// `'lua' | 'rust'`.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "lowercase")]
pub enum ReferenceId {
    Lua,
    Rust,
}

/// A Lua module or class, or a Rust crate.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct ApiSection {
    pub id: String,
    pub title: String,
    pub summary: String,
    pub items: Vec<ApiItem>,
    /// lua-language-server operator annotations of a Lua class,
    /// `add(Matrix): Matrix`; absent when empty.
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    pub operators: Vec<String>,
}

/// `ApiItemKind` in TypeScript.
#[derive(Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, Serialize, Deserialize)]
#[serde(rename_all = "lowercase")]
pub enum ItemKind {
    Callback,
    Function,
    Method,
    Field,
    Struct,
    Enum,
    Trait,
    Type,
}

/// One documented entry point.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct ApiItem {
    pub id: String,
    pub name: String,
    pub kind: ItemKind,
    pub signature: String,
    pub brief: String,
    pub description: String,
    pub params: Vec<ApiParam>,
    pub returns: Vec<ApiReturn>,
    pub source: Source,
}

/// A documented parameter.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct ApiParam {
    pub name: String,
    #[serde(rename = "type")]
    pub ty: String,
    pub optional: bool,
    pub description: String,
}

/// A documented return value.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct ApiReturn {
    #[serde(rename = "type")]
    pub ty: String,
    pub description: String,
}

/// Where an item is defined, relative to the repository root.
#[derive(Debug, Clone, PartialEq, Eq, PartialOrd, Ord, Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct Source {
    pub file: String,
    pub line: u32,
}

impl ApiDocs {
    /// Pretty-printed JSON with a trailing newline, as committed.
    pub fn to_json(&self) -> String {
        let mut text = serde_json::to_string_pretty(self).expect("the model always serialises");
        text.push('\n');
        text
    }
}
