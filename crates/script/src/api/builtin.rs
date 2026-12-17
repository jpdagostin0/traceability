//! Lua modules shipped with the script stage, found by `require` when the
//! project has no file of that name.

/// Path (for error messages) and source of each built-in module.
const MODULES: &[(&str, &str, &str)] = &[("manim", "manim.lua", include_str!("../../lua/manim.lua"))];

/// The path and source of built-in module `name`.
pub(super) fn module(name: &str) -> Option<(&'static str, &'static str)> {
    MODULES
        .iter()
        .find(|(module, _, _)| *module == name)
        .map(|&(_, path, source)| (path, source))
}
