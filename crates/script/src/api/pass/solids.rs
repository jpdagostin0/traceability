//! Solids and flat shapes built from patches with analytic normals.

use glam::{DMat4, DVec3};
use mlua::{Lua, Table, UserDataMethods};

use super::{Pass, error, finite, name_option};
use crate::mesh::Patch;
use crate::shapes;

pub(super) fn add_methods<M: UserDataMethods<Pass>>(methods: &mut M) {
    methods.add_method_mut("cube", cube);
    methods.add_method_mut("box", cuboid);
    methods.add_method_mut("cylinder", cylinder);
    methods.add_method_mut("cone", cone);
    methods.add_method_mut("capsule", capsule);
    methods.add_method_mut("plane", plane);
    methods.add_method_mut("rect", rect);
}

/// What one solid call describes.
struct Solid<'a> {
    method: &'static str,
    at: [f64; 3],
    dimensions: &'a [(&'static str, f64)],
    opts: Option<Table>,
    flat: bool,
}

impl Pass {
    /// Checks the arguments of `solid`, then adds `build()` translated to its position.
    fn solid(&mut self, solid: Solid, build: impl FnOnce() -> Vec<Patch>) -> mlua::Result<()> {
        let Solid {
            method,
            at,
            dimensions,
            opts,
            flat,
        } = solid;
        finite(method, &at)?;
        let sizes: Vec<f64> = dimensions.iter().map(|d| d.1).collect();
        finite(method, &sizes)?;
        if let Some((name, _)) = dimensions.iter().find(|d| d.1 < 0.0) {
            return Err(error(method, format!("{name} must not be negative")));
        }
        let name = name_option(method, opts.as_ref())?;
        let saved = self.transform;
        self.transform *= DMat4::from_translation(DVec3::from_array(at));
        let mark = self.mark();
        let added = self.add_patches(&build());
        if added.is_ok() {
            self.record(mark, method, name, dimensions, flat);
        }
        self.transform = saved;
        added
    }

    fn around(&self) -> u32 {
        self.segments.nu
    }
}

/// @brief Draws a cube.
///
/// Axis-aligned before the transform, centred on `x, y, z`. Its UVs wrap
/// like a box's: the top face, then the four sides from the front (`+z`)
/// round to the right, then the bottom face, each band reading upright
/// from outside. Volume `size^3`.
///
/// @lua pl:cube(x, y, z, size, opts)
/// @param x `number` Centre x.
/// @param y `number` Centre y.
/// @param z `number` Centre z.
/// @param size `number` Edge length.
/// @param opts `table?` `{ name = string }`.
/// @code{.lua}
/// pl:cube(0, 0.5, 0, 1)
/// @endcode
fn cube(
    _: &Lua,
    pass: &mut Pass,
    (x, y, z, size, opts): (f64, f64, f64, f64, Option<Table>),
) -> mlua::Result<()> {
    let solid = Solid {
        method: "cube",
        at: [x, y, z],
        dimensions: &[("a", size)],
        opts,
        flat: false,
    };
    pass.solid(solid, || shapes::cuboid(size, size, size))
}

/// @brief Draws a box.
///
/// Axis-aligned before the transform, centred on `x, y, z`. UVs as for
/// `pl:cube`. Volume `width * height * depth`.
///
/// @lua pl:box(x, y, z, width, height, depth, opts)
/// @param x `number` Centre x.
/// @param y `number` Centre y.
/// @param z `number` Centre z.
/// @param width `number` Size along x.
/// @param height `number` Size along y.
/// @param depth `number` Size along z.
/// @param opts `table?` `{ name = string }`.
/// @code{.lua}
/// pl:box(0, 0.25, 0, 2, 0.5, 1, { name = 'slab' })
/// @endcode
fn cuboid(
    _: &Lua,
    pass: &mut Pass,
    (x, y, z, width, height, depth, opts): (f64, f64, f64, f64, f64, f64, Option<Table>),
) -> mlua::Result<()> {
    let solid = Solid {
        method: "box",
        at: [x, y, z],
        dimensions: &[("w", width), ("h", height), ("d", depth)],
        opts,
        flat: false,
    };
    pass.solid(solid, || shapes::cuboid(width, height, depth))
}

/// @brief Draws a closed cylinder standing on the y axis.
///
/// Centred on `x, y, z`. `u` runs around it; `v` runs over the top cap
/// from its centre, down the side, then over the bottom cap to its centre.
/// Uses `t.surface.segments[1]` segments around. Volume `pi r^2 h` (of the
/// inscribed prism, so slightly less).
///
/// @lua pl:cylinder(x, y, z, radius, height, opts)
/// @param x `number` Centre x.
/// @param y `number` Centre y.
/// @param z `number` Centre z.
/// @param radius `number` Radius.
/// @param height `number` Length along y.
/// @param opts `table?` `{ name = string }`.
/// @code{.lua}
/// pl:cylinder(0, 1, 0, 0.5, 2)
/// @endcode
fn cylinder(
    _: &Lua,
    pass: &mut Pass,
    (x, y, z, radius, height, opts): (f64, f64, f64, f64, f64, Option<Table>),
) -> mlua::Result<()> {
    let around = pass.around();
    let solid = Solid {
        method: "cylinder",
        at: [x, y, z],
        dimensions: &[("r", radius), ("h", height)],
        opts,
        flat: false,
    };
    pass.solid(solid, || shapes::cylinder(radius, height, around))
}

/// @brief Draws a closed cone pointing up.
///
/// The centre of its base is `x, y, z`; the apex is `height` above it. `v`
/// runs from the apex down the side, then over the base to its centre.
/// Volume `pi r^2 h / 3`.
///
/// @lua pl:cone(x, y, z, radius, height, opts)
/// @param x `number` Base centre x.
/// @param y `number` Base centre y.
/// @param z `number` Base centre z.
/// @param radius `number` Base radius.
/// @param height `number` From the base to the apex.
/// @param opts `table?` `{ name = string }`.
/// @code{.lua}
/// pl:cone(0, 0, 0, 0.6, 1.5)
/// @endcode
fn cone(
    _: &Lua,
    pass: &mut Pass,
    (x, y, z, radius, height, opts): (f64, f64, f64, f64, f64, Option<Table>),
) -> mlua::Result<()> {
    let around = pass.around();
    let solid = Solid {
        method: "cone",
        at: [x, y, z],
        dimensions: &[("r", radius), ("h", height)],
        opts,
        flat: false,
    };
    pass.solid(solid, || shapes::cone(radius, height, around))
}

/// @brief Draws a capsule standing on the y axis.
///
/// A cylinder with hemispherical caps, centred on `x, y, z`; `length` is
/// the distance between the centres of the caps, so it is `length + 2 r`
/// tall. Smooth all over; `v` runs from the top pole to the bottom one.
/// Volume `pi r^2 (length + 4 r / 3)`.
///
/// @lua pl:capsule(x, y, z, radius, length, opts)
/// @param x `number` Centre x.
/// @param y `number` Centre y.
/// @param z `number` Centre z.
/// @param radius `number` Radius of the tube and caps.
/// @param length `number` Length of the straight part.
/// @param opts `table?` `{ name = string }`.
/// @code{.lua}
/// pl:capsule(0, 0, 0, 0.4, 1)
/// @endcode
fn capsule(
    _: &Lua,
    pass: &mut Pass,
    (x, y, z, radius, length, opts): (f64, f64, f64, f64, f64, Option<Table>),
) -> mlua::Result<()> {
    let segments = pass.segments;
    let solid = Solid {
        method: "capsule",
        at: [x, y, z],
        dimensions: &[("r", radius), ("l", length)],
        opts,
        flat: false,
    };
    pass.solid(solid, || shapes::capsule(radius, length, segments))
}

/// @brief Draws a flat rectangle lying in the xz plane, facing up.
///
/// Centred on `x, y, z`. Seen from above, `u` runs along `+x` and `v`
/// along `+z`. Both sides are drawn. A plane encloses nothing, so it adds
/// no volume (its area still counts).
///
/// @lua pl:plane(x, y, z, width, depth, opts)
/// @param x `number` Centre x.
/// @param y `number` Centre y.
/// @param z `number` Centre z.
/// @param width `number` Size along x.
/// @param depth `number` Size along z.
/// @param opts `table?` `{ name = string }`.
/// @code{.lua}
/// pl:setColor(0x75715e)
/// pl:plane(0, -1, 0, 4, 4, { name = 'floor' })
/// @endcode
fn plane(
    _: &Lua,
    pass: &mut Pass,
    (x, y, z, width, depth, opts): (f64, f64, f64, f64, f64, Option<Table>),
) -> mlua::Result<()> {
    let solid = Solid {
        method: "plane",
        at: [x, y, z],
        dimensions: &[("w", width), ("d", depth)],
        opts,
        flat: true,
    };
    pass.solid(solid, || vec![shapes::plane(width, depth)])
}

/// @brief Draws a flat rectangle standing in the xy plane, facing `+z`.
///
/// Centred on `x, y, z`; `u` runs left to right and `v` top to bottom seen
/// from `+z`, so a label on it reads like a sign. Adds no volume, like
/// `pl:plane`.
///
/// @lua pl:rect(x, y, z, width, height, opts)
/// @param x `number` Centre x.
/// @param y `number` Centre y.
/// @param z `number` Centre z.
/// @param width `number` Size along x.
/// @param height `number` Size along y.
/// @param opts `table?` `{ name = string }`.
/// @code{.lua}
/// pl:rect(0, 1, -1, 2, 1)
/// pl:label(0.5, 0.5, 'Sign')
/// @endcode
fn rect(
    _: &Lua,
    pass: &mut Pass,
    (x, y, z, width, height, opts): (f64, f64, f64, f64, f64, Option<Table>),
) -> mlua::Result<()> {
    let solid = Solid {
        method: "rect",
        at: [x, y, z],
        dimensions: &[("w", width), ("h", height)],
        opts,
        flat: true,
    };
    pass.solid(solid, || vec![shapes::rect(width, height)])
}
