# pipeline-docgen

Generates the API reference from the Doxygen comments in the Rust sources:

- `web/src/generated/api.json`, the shape in `web/src/docs/types.ts`, read by
  the Docs page and the editor completions;
- `lua/library/pipeline.lua`, `---@meta` definitions for lua-language-server.

Both are written from the same model, so they cannot disagree.

```sh
just docs                  # regenerate both files
just docs --check          # exit 1 if the committed files are stale (CI)
just docs --strict         # also fail on warnings
just docs --help           # --root, --crate DIR (repeatable), --json, --lua
```

By default it reads `crates/script` and `crates/view`. Errors (malformed
tags, unparsable files) are printed as `file:line: error: ...` and nothing is
written; warnings (`@lua` items without a brief or without parameter types)
are printed and the files are still written.

## What is read

Every `.rs` file under each crate's `src/`, parsed with `syn`. Doc comments
are collected from functions, methods in `impl` blocks, structs and their
fields, enums and variants, traits and their methods, type aliases, consts,
statics, macros, `impl` blocks, modules (`//!`), and also from statements
inside function bodies, so a comment can sit on the line that registers a Lua
function:

```rust
impl UserData for Pass {
    fn add_methods<M: UserDataMethods<Self>>(methods: &mut M) {
        /// @brief Saves the transform.
        /// @lua pass:push()
        methods.add_method_mut("push", |_, this, ()| this.push());
    }
}
```

(rustc warns `unused_doc_comments` there; `#[allow(unused_doc_comments)]`
on the function silences it.) Items under `#[cfg(test)]`, including
out-of-line `#[cfg(test)] mod tests;` files, are skipped.

## Comment format

The base format is described in `docs/ERD.md` (API reference generation).
Tags may be written with `@` or `\`, at the start of a doc line.

| Tag | Meaning |
|---|---|
| `@brief <text>` | One-line summary (continues until a blank line or tag). Without it, the first sentence of the first paragraph is used. |
| `@lua <signature>` | Marks the item as Lua API. Repeat it for overloads. |
| ``@param <name> `<type>` <text>`` | A parameter. `?` after the type or the name marks it optional. |
| ``@return `<type>` <text>`` | A return value; repeat for several. `@returns` and `@result` work too. |
| `@code{.lua}` ... `@endcode` | Example code; becomes a fenced `lua` block. Several are fine. Markdown fences work as well. |
| `//! @luamodule <name>` | The rest of this module comment is the summary of section `<name>`. |
| `@luaoperator <op>` | On a `@luamodule` comment: an operator of that class, as lua-language-server writes it (`add(Matrix\|number): Matrix`, `unm: Matrix`, `call(integer): number`). Repeat for each. |

Also accepted: types in braces (`{number}`), type before name
(``@param `number` x``), `[name]` for optional, `number|nil` for optional,
Doxygen directions (`@param[in] x`), descriptions continued on the next
lines, and `@brief` text over several lines. Other Doxygen commands
(`@p`, `@c`, `@b`, `@note`, `@see`, ...) are converted by `doxygen-bindgen`.

### Extensions

Additions to the base format, for the cases it leaves open.

**Kinds.** The kind of a Lua item comes from its signature:

| Signature | Kind |
|---|---|
| `function pipeline.draw(pass)`, `pipeline.draw(pass)` (a function directly on `pipeline`), or any signature plus `@callback` | `callback` |
| `pipeline.timeline.track(name, keyframes, opts)` | `function` |
| `pass:surface(fn, opts)` | `method` |
| `t.timeline.duration` (no parentheses) | `field` |

The JSON `signature` of a callback drops the `function` keyword. Library
functions live in sub-tables (`pipeline.timeline`, `pipeline.math`), so
anything called directly on `pipeline` is a callback the script defines. In
the definitions a callback is a typed field, which still type-checks calls
should a plain function ever be added there.

**Fields.** A field is either `@lua <name>` without parentheses plus
``@type `<type>` ``, or one line:

```rust
/// @luafield t.timeline.duration `number` Length in seconds. Defaults to 10.
```

Without `@brief`, the first sentence of the `@luafield` text is the brief.
A field's type is reported as its only entry in `returns` (`ApiItem` has no
type slot). Nested names (`t.timeline.duration`) make nested classes in the
definitions (`Config.timeline`).

**Sections.** The first segment of the name decides the section:

- `pipeline` (and any lowercase root named by a `@luamodule`) is a global
  table: the section is the name without its last segment
  (`pipeline.timeline.track` -> `pipeline.timeline`).
- Anything else is a receiver variable, and the section is a class named:
  1. by `@luaclass <Class>` on the comment, if present;
  2. else by the type of a documented parameter with the same name anywhere
     in the Lua API: ``@param pass `Pass` `` on `pipeline.draw` makes `pass:x`
     belong to `Pass`, and ``@param t `Config` `` on `pipeline.conf` makes
     `t.title` belong to `Config`;
  3. else by the name itself when capitalised, or the name capitalised
     (`track:get` -> `Track`).

All of a class's fields go in that class's section, however deep the name.
`@luamodule` takes the class name (`@luamodule Pass`) or, equivalently, the
receiver (`@luamodule pass`, resolved by the rules above whenever `pass` is a
typed parameter or appears before `:` in a signature).

**Ids.** Module items: the name with `:` as `.` (`pipeline.timeline.track`).
Class items: class plus the rest of the name (`Pass.surface`,
`Config.timeline.duration`). Rust items: crate (with `_`) plus the name with
`::` as `.` (`pipeline_script.Runtime.evaluate`). Duplicates get `-2`, `-3`.

**Overloads.** Several `@lua` lines on one comment produce one item per
signature (`Pass.setColor`, `Pass.setColor-2`), each with the parameters its
signature names; only the first carries the description. In the definitions
the extra signatures become `---@overload` lines. A signature in another
section is not an overload: `@lua mat.inv(A)` plus `@lua A:inv()` documents
the function and the method, both with the full description.

**Operators.** `@luaoperator` lines on a `@luamodule` comment become the
section's `operators` in `api.json` (absent when empty) and `---@operator`
lines after its `---@class` in the definitions.

**Order.** Sections: `pipeline`, then other global tables, then classes, each
alphabetical. Items: callbacks first, then source order (file path, line).
Rust sections follow the `--crate` order; items are in source order.

## Rust reference

Items declared `pub` (not `pub(crate)`), in any module, with doc comments
and no Lua tags, one section per crate titled with the package name; the
crate root's `//!` comment is the section summary. Methods are listed as `Type::method` from
inherent impls and `Trait::method` from public traits; public fields of
public structs as `Type::field`. Consts and statics use the `field` kind.
Signatures are rendered from the syntax tree without bodies, attributes or
private fields. `@param` and `@return` are optional; their types default to
the Rust ones.

## Markdown

Tags above are removed, code blocks and inline code are set aside, and the
rest goes through `doxygen_bindgen::transform`. Afterwards headings are
demoted to `####` (rustdoc's `# Examples` would otherwise be a page title),
intra-doc links (`[`Foo`]`, `[text](crate::Foo)`, `[a::b]`) become code or
plain text, rustdoc fence attributes (`no_run`, `ignore`, ...) become `rust`,
and hidden `# ` lines in Rust examples are dropped. `brief` is plain text on
one line.

## Definitions file

- Global tables are `---@class pipeline` / `pipeline = {}` and
  `---@class pipeline.timeline` / `pipeline.timeline = {}`; any section
  with a lowercase name (`mat`) is one.
- Callbacks are optional fields, `---@field draw? fun(pass: Pass)`, so a
  script's `function pipeline.draw(pass)` is not a duplicate definition and
  `pass` is typed `Pass`.
- Each `---@field` sits in its own `---@class` block: lua-language-server
  attaches the comment lines after a `---@field` to it, so fields sharing a
  block would take their neighbour's description.
- Functions and methods are declared with empty bodies and `---@param`,
  `---@return` and `---@overload` annotations.

## Tests

```sh
cargo test -p pipeline-docgen
LUA_LANGUAGE_SERVER=/path/to/lua-language-server cargo test -p pipeline-docgen
UPDATE_EXPECTED=1 cargo test -p pipeline-docgen --test fixtures
```

`tests/fixtures/` holds crates documenting the whole Lua API in this format,
with the expected outputs in `tests/fixtures/expected/`. The
lua-language-server test checks a script using every entry point
(`tests/fixtures/lua/sample.lua`, no diagnostics allowed) and one misusing it
(`negative.lua`, each misuse must be reported). It finds the server through
`LUA_LANGUAGE_SERVER`, `.tools/` or `PATH`, and is skipped without one.
