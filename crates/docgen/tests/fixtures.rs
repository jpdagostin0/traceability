//! Runs the generator on the fixture crates, which document the whole Lua
//! API in the comment format the script stage uses.

use std::collections::BTreeSet;
use std::fs;
use std::path::{Path, PathBuf};

use pipeline_docgen::diag::Level;
use pipeline_docgen::model::{ApiDocs, ApiItem, ApiSection, ItemKind, ReferenceId};
use pipeline_docgen::{Outputs, generate};

fn root() -> PathBuf {
    PathBuf::from(env!("CARGO_MANIFEST_DIR"))
}

fn run() -> Outputs {
    let fixtures = root().join("tests/fixtures");
    generate(
        &root(),
        &[
            fixtures.join("pipeline-script"),
            fixtures.join("pipeline-view"),
        ],
    )
}

fn lua(docs: &ApiDocs) -> &[ApiSection] {
    &docs
        .references
        .iter()
        .find(|r| r.id == ReferenceId::Lua)
        .unwrap()
        .sections
}

fn rust(docs: &ApiDocs) -> &[ApiSection] {
    &docs
        .references
        .iter()
        .find(|r| r.id == ReferenceId::Rust)
        .unwrap()
        .sections
}

fn item<'a>(docs: &'a ApiDocs, id: &str) -> &'a ApiItem {
    docs.references
        .iter()
        .flat_map(|r| &r.sections)
        .flat_map(|s| &s.items)
        .find(|i| i.id == id)
        .unwrap_or_else(|| panic!("no item {id}"))
}

/// Compares with a file under `tests/fixtures/expected`, or rewrites it
/// when `UPDATE_EXPECTED` is set.
fn expect_file(name: &str, actual: &str) {
    let path = root().join("tests/fixtures/expected").join(name);
    if std::env::var_os("UPDATE_EXPECTED").is_some() {
        fs::create_dir_all(path.parent().unwrap()).unwrap();
        fs::write(&path, actual).unwrap();
        return;
    }
    let expected = fs::read_to_string(&path).unwrap_or_default();
    assert!(
        expected == actual,
        "{} differs; rerun with UPDATE_EXPECTED=1 and review the diff",
        path.display()
    );
}

#[test]
fn only_expected_diagnostics() {
    let out = run();
    let shown: Vec<String> = out.diagnostics.iter().map(|d| d.to_string()).collect();
    assert_eq!(
        shown,
        [
            "tests/fixtures/pipeline-script/src/api/timeline.rs:10: warning: `pipeline.timeline.getTime` has no brief"
        ]
    );
    assert!(out.diagnostics.iter().all(|d| d.level == Level::Warning));
}

#[test]
fn covers_the_whole_lua_api() {
    let out = run();
    let found: BTreeSet<(String, String, ItemKind)> = lua(&out.docs)
        .iter()
        .flat_map(|s| {
            s.items
                .iter()
                .map(move |i| (s.id.clone(), i.name.clone(), i.kind))
        })
        .collect();
    use ItemKind::*;
    let expected = [
        ("pipeline", "pipeline.conf", Callback),
        ("pipeline", "pipeline.load", Callback),
        ("pipeline", "pipeline.update", Callback),
        ("pipeline", "pipeline.draw", Callback),
        ("Config", "t.title", Field),
        ("Config", "t.timeline", Field),
        ("Config", "t.timeline.duration", Field),
        ("Config", "t.timeline.fps", Field),
        ("Config", "t.timeline.loop", Field),
        ("Config", "t.surface", Field),
        ("Config", "t.surface.segments", Field),
        ("pipeline.timeline", "pipeline.timeline.getTime", Function),
        (
            "pipeline.timeline",
            "pipeline.timeline.getDuration",
            Function,
        ),
        (
            "pipeline.timeline",
            "pipeline.timeline.getProgress",
            Function,
        ),
        ("pipeline.timeline", "pipeline.timeline.track", Function),
        ("pipeline.timeline", "pipeline.timeline.get", Function),
        ("Track", "track:get", Method),
        ("Track", "track:getName", Method),
        ("pipeline.math", "pipeline.math.lerp", Function),
        ("pipeline.math", "pipeline.math.clamp", Function),
        ("pipeline.math", "pipeline.math.smoothstep", Function),
        ("pipeline.math", "pipeline.math.remap", Function),
        ("Pass", "pass:setColor", Method),
        ("Pass", "pass:push", Method),
        ("Pass", "pass:pop", Method),
        ("Pass", "pass:origin", Method),
        ("Pass", "pass:translate", Method),
        ("Pass", "pass:rotate", Method),
        ("Pass", "pass:scale", Method),
        ("Pass", "pass:surface", Method),
        ("Pass", "pass:sphere", Method),
        ("Pass", "pass:torus", Method),
        ("Pass", "pass:label", Method),
    ];
    let expected: BTreeSet<_> = expected
        .into_iter()
        .map(|(s, n, k)| (s.to_owned(), n.to_owned(), k))
        .collect();
    assert_eq!(found, expected);
}

#[test]
fn sections_have_a_fixed_order_and_summaries() {
    let out = run();
    let ids: Vec<&str> = lua(&out.docs).iter().map(|s| s.id.as_str()).collect();
    assert_eq!(
        ids,
        [
            "pipeline",
            "pipeline.math",
            "pipeline.timeline",
            "Config",
            "Pass",
            "Track"
        ]
    );
    let pass = &lua(&out.docs)[4];
    assert_eq!(
        pass.summary,
        "Records what a frame draws: surfaces, colours, transforms and labels."
    );
    let rust_ids: Vec<&str> = rust(&out.docs).iter().map(|s| s.id.as_str()).collect();
    assert_eq!(rust_ids, ["pipeline_script", "pipeline_view"]);
    assert_eq!(rust(&out.docs)[0].title, "pipeline-script");
    assert_eq!(
        rust(&out.docs)[0].summary,
        "Lua 5.1 scripting stage of the pipeline.\n\nTurns a script and a time into a mesh, labels and measurements."
    );
}

#[test]
fn callbacks_come_first_then_source_order() {
    let out = run();
    let names: Vec<&str> = lua(&out.docs)[0]
        .items
        .iter()
        .map(|i| i.name.as_str())
        .collect();
    assert_eq!(
        names,
        [
            "pipeline.conf",
            "pipeline.load",
            "pipeline.update",
            "pipeline.draw"
        ]
    );
    let timeline: Vec<&str> = lua(&out.docs)[2]
        .items
        .iter()
        .map(|i| i.id.as_str())
        .collect();
    assert_eq!(
        timeline,
        [
            "pipeline.timeline.getTime",
            "pipeline.timeline.getDuration",
            "pipeline.timeline.getProgress",
            "pipeline.timeline.track",
            "pipeline.timeline.get"
        ]
    );
}

#[test]
fn the_reference_example_item() {
    let out = run();
    let surface = item(&out.docs, "Pass.surface");
    assert_eq!(surface.name, "pass:surface");
    assert_eq!(surface.signature, "pass:surface(fn, opts)");
    assert_eq!(surface.brief, "Tessellates a parametric surface.");
    assert!(
        surface
            .description
            .starts_with("The function is called once per grid vertex.")
    );
    assert!(
        surface
            .description
            .ends_with("```lua\npass:surface(function(u, v) return u, v, 0 end)\n```")
    );
    assert_eq!(surface.params.len(), 2);
    assert_eq!(
        surface.params[0].ty,
        "fun(u: number, v: number): number, number, number"
    );
    assert!(!surface.params[0].optional);
    assert_eq!(
        surface.params[1].ty,
        "{ u: number[]?, v: number[]?, segments: integer[]? }"
    );
    assert!(surface.params[1].optional);
    assert_eq!(
        surface.params[1].description,
        "Ranges\n(default `{ 0, 1 }`) and tessellation `{ nu, nv }`."
    );
    assert!(surface.returns.is_empty());
    assert_eq!(
        surface.source.file,
        "tests/fixtures/pipeline-script/src/api/pass.rs"
    );
}

#[test]
fn callbacks_and_receivers() {
    let out = run();
    let draw = item(&out.docs, "pipeline.draw");
    assert_eq!(draw.kind, ItemKind::Callback);
    assert_eq!(draw.signature, "pipeline.draw(pass)");
    assert_eq!(draw.params[0].ty, "Pass");
    let load = item(&out.docs, "pipeline.load");
    assert_eq!(
        (load.brief.as_str(), load.description.as_str()),
        (
            "Called once, after conf.",
            "Declare tracks and precompute here."
        )
    );
    let update = item(&out.docs, "pipeline.update");
    assert_eq!(
        update.params[0].description,
        "Seconds from the start of\nthe timeline."
    );
    // `t` is typed `Config` by `pipeline.conf`'s parameter, `track` is
    // capitalised.
    assert_eq!(
        item(&out.docs, "Config.timeline.duration").returns[0].ty,
        "number"
    );
    assert_eq!(item(&out.docs, "Track.getName").returns[0].ty, "string");
}

#[test]
fn fields_carry_their_type_as_a_return() {
    let out = run();
    let title = item(&out.docs, "Config.title");
    assert_eq!(title.kind, ItemKind::Field);
    assert_eq!(title.signature, "t.title");
    assert_eq!(title.brief, "Title shown in the playground.");
    assert_eq!(title.description, "Defaults to `'Untitled'`.");
    assert_eq!(title.returns[0].ty, "string");
    assert!(title.params.is_empty());
    let segments = item(&out.docs, "Config.surface.segments");
    assert_eq!(segments.brief, "Grid size { nu, nv }.");
    assert_eq!(segments.returns[0].ty, "integer[]");
}

#[test]
fn overloads_become_separate_items() {
    let out = run();
    let first = item(&out.docs, "Pass.setColor");
    let second = item(&out.docs, "Pass.setColor-2");
    assert_eq!(first.signature, "pass:setColor(r, g, b, a)");
    let names: Vec<&str> = first.params.iter().map(|p| p.name.as_str()).collect();
    assert_eq!(names, ["r", "g", "b", "a"]);
    assert!(first.params[3].optional);
    assert_eq!(second.signature, "pass:setColor(hex)");
    assert_eq!(second.params[0].ty, "integer");
    assert_eq!(second.brief, first.brief);
    assert_eq!(second.description, "");
}

#[test]
fn backslash_tags_returns_and_several_code_blocks() {
    let out = run();
    let duration = item(&out.docs, "pipeline.timeline.getDuration");
    assert_eq!(duration.brief, "Returns the timeline length.");
    assert_eq!(duration.returns[0].ty, "number");
    let progress = item(&out.docs, "pipeline.timeline.getProgress");
    assert_eq!(
        progress.returns[0].description,
        "`time / duration`, from 0 to 1."
    );
    let track = item(&out.docs, "pipeline.timeline.track");
    assert_eq!(track.description.matches("```lua").count(), 2);
    assert!(track.description.contains("Read it back while drawing:"));
    assert_eq!(
        track.params[0].description,
        "Unique track name, also used by `\\ptrack{name}`."
    );
    assert_eq!(track.returns[0].ty, "Track");
    let label = item(&out.docs, "Pass.label");
    assert!(
        label
            .description
            .contains("pass:label(0.25, 0.5, '$V = 2\\\\pi^2 R r^2$')")
    );
}

#[test]
fn rust_reference() {
    let out = run();
    let names: Vec<(&str, ItemKind)> = rust(&out.docs)[0]
        .items
        .iter()
        .map(|i| (i.name.as_str(), i.kind))
        .collect();
    use ItemKind::*;
    assert_eq!(
        names,
        [
            ("respond", Function),
            ("MAX_KEYFRAMES", Field),
            ("Runtime", Struct),
            ("Runtime::duration", Field),
            ("ScriptError", Enum),
            ("Result", Type),
            ("Measure", Trait),
            ("Measure::volume", Method),
            ("Measure::area", Method),
            ("Runtime::evaluate", Method),
            ("Runtime::handle", Method),
        ]
    );
    let runtime = item(&out.docs, "pipeline_script.Runtime");
    assert_eq!(
        runtime.signature,
        "pub struct Runtime {\n    pub duration: f64,\n}"
    );
    assert_eq!(
        runtime.description,
        "Frames are evaluated in any order, so nothing here depends on how many\ntimes `Runtime::evaluate` ran. \
         See the frame type.\n\n#### Examples\n\n```rust\nlet mut runtime = Runtime::default();\nlet frame = runtime.evaluate(0.5);\n```"
    );
    let evaluate = item(&out.docs, "pipeline_script.Runtime.evaluate");
    assert_eq!(
        evaluate.signature,
        "pub fn evaluate(&mut self, time: f64) -> Result<Vec<u8>>"
    );
    assert_eq!(evaluate.params[0].ty, "f64");
    assert_eq!(
        evaluate.params[0].description,
        "Seconds from the start of the timeline."
    );
    assert_eq!(evaluate.returns[0].ty, "Result<Vec<u8>>");
    let area = item(&out.docs, "pipeline_script.Measure.area");
    assert_eq!(area.signature, "fn area(&self) -> f64");
    let respond = item(&out.docs, "pipeline_script.respond");
    assert_eq!(
        respond.returns[0].description,
        "A finished `ScriptResponse`."
    );
    let view: Vec<&str> = rust(&out.docs)[1]
        .items
        .iter()
        .map(|i| i.id.as_str())
        .collect();
    assert_eq!(view, ["pipeline_view.run", "pipeline_view.frame"]);
}

#[test]
fn briefs_are_one_plain_line() {
    let out = run();
    for item in out
        .docs
        .references
        .iter()
        .flat_map(|r| &r.sections)
        .flat_map(|s| &s.items)
    {
        assert!(
            !item.brief.contains('\n') && !item.brief.contains('`'),
            "{}: {:?}",
            item.id,
            item.brief
        );
    }
}

#[test]
fn ids_are_unique() {
    let out = run();
    let mut seen = BTreeSet::new();
    for item in out
        .docs
        .references
        .iter()
        .flat_map(|r| &r.sections)
        .flat_map(|s| &s.items)
    {
        assert!(seen.insert(&item.id), "duplicate id {}", item.id);
    }
}

#[test]
fn json_round_trips_through_the_typescript_shape() {
    let out = run();
    assert!(out.json.ends_with("}\n"));
    let parsed: ApiDocs = serde_json::from_str(&out.json).unwrap();
    assert_eq!(parsed, out.docs);
    expect_file("api.json", &out.json);
}

#[test]
fn output_is_deterministic() {
    let (a, b) = (run(), run());
    assert_eq!(a.json, b.json);
    assert_eq!(a.lua, b.lua);
}

#[test]
fn lua_definitions() {
    let out = run();
    let lua = &out.lua;
    assert!(lua.starts_with("---@meta\n"));
    for line in [
        "---@class pipeline\n",
        "---@field draw? fun(pass: Pass)\n",
        "---@field conf? fun(t: Config)\n",
        "pipeline = {}\n",
        "---@class pipeline.timeline\npipeline.timeline = {}\n",
        "function pipeline.timeline.track(name, keyframes, opts) end\n",
        "---@param opts? { unit: string? } Display options; `opts.unit` is shown next to values.\n",
        "---@return Track # The new track.\n",
        "---@class Pass\nlocal Pass = {}\n",
        "---@overload fun(self: Pass, hex: integer)\nfunction Pass:setColor(r, g, b, a) end\n",
        "---@field timeline Config.timeline\n",
        "---@class Config.timeline\n",
        "---@field loop boolean\n",
        "function Track:get(time) end\n",
    ] {
        assert!(lua.contains(line), "missing {line:?}");
    }
    // Each field sits in its own `---@class` block so lua-language-server
    // attaches the right description to it.
    for block in lua.split("\n\n").filter(|b| b.contains("---@field")) {
        assert!(block.starts_with("---@class "), "{block}");
        assert_eq!(block.matches("---@field").count(), 1, "{block}");
    }
    // Callbacks are fields, not functions, so scripts can define them.
    assert!(!lua.lines().any(|l| l.starts_with("function pipeline.draw")));
    expect_file("pipeline.lua", lua);
}

#[test]
fn committed_outputs_match_the_shape() {
    let repo = root().join("../..");
    let text = fs::read_to_string(repo.join("web/src/generated/api.json")).unwrap();
    let docs: ApiDocs = serde_json::from_str(&text).unwrap();
    assert_eq!(docs.references.len(), 2);
    assert!(Path::new(&repo.join("lua/library/pipeline.lua")).is_file());
}
