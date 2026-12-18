//! Lua modules shipped with the script stage, found by `require` when the
//! project has no file of that name.

/// Module name, path (for error messages) and source of each built-in module.
const MODULES: &[(&str, &str, &str)] = &[
    (
        "manim",
        "manim/init.lua",
        include_str!("../../lua/manim/init.lua"),
    ),
    (
        "manim.shared",
        "manim/shared.lua",
        include_str!("../../lua/manim/shared.lua"),
    ),
    (
        "manim.vector",
        "manim/vector.lua",
        include_str!("../../lua/manim/vector.lua"),
    ),
    (
        "manim.color",
        "manim/color.lua",
        include_str!("../../lua/manim/color.lua"),
    ),
    (
        "manim.rate",
        "manim/rate.lua",
        include_str!("../../lua/manim/rate.lua"),
    ),
    (
        "manim.path",
        "manim/path.lua",
        include_str!("../../lua/manim/path.lua"),
    ),
    (
        "manim.mobject",
        "manim/mobject.lua",
        include_str!("../../lua/manim/mobject.lua"),
    ),
    (
        "manim.geometry",
        "manim/geometry.lua",
        include_str!("../../lua/manim/geometry.lua"),
    ),
    (
        "manim.text",
        "manim/text.lua",
        include_str!("../../lua/manim/text.lua"),
    ),
    (
        "manim.matrix",
        "manim/matrix.lua",
        include_str!("../../lua/manim/matrix.lua"),
    ),
    (
        "manim.coordinates",
        "manim/coordinates.lua",
        include_str!("../../lua/manim/coordinates.lua"),
    ),
    (
        "manim.three_d",
        "manim/three_d.lua",
        include_str!("../../lua/manim/three_d.lua"),
    ),
    (
        "manim.animation",
        "manim/animation.lua",
        include_str!("../../lua/manim/animation.lua"),
    ),
    (
        "manim.draw",
        "manim/draw.lua",
        include_str!("../../lua/manim/draw.lua"),
    ),
    (
        "manim.scene",
        "manim/scene.lua",
        include_str!("../../lua/manim/scene.lua"),
    ),
    (
        "manim.zoomed",
        "manim/zoomed.lua",
        include_str!("../../lua/manim/zoomed.lua"),
    ),
    (
        "manim.transformation",
        "manim/transformation.lua",
        include_str!("../../lua/manim/transformation.lua"),
    ),
];

/// The path and source of built-in module `name`.
pub(super) fn module(name: &str) -> Option<(&'static str, &'static str)> {
    MODULES
        .iter()
        .find(|(module, _, _)| *module == name)
        .map(|&(_, path, source)| (path, source))
}
