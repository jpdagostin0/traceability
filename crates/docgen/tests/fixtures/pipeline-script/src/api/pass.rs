//! @luamodule Pass
//!
//! Records what a frame draws: surfaces, colours, transforms and labels.

use mlua::{Function, Table, UserData, UserDataMethods};

/// The draw pass handed to `pipeline.draw`.
pub(crate) struct Pass;

impl UserData for Pass {
    fn add_methods<M: UserDataMethods<Self>>(methods: &mut M) {
        /// @brief Sets the colour of what follows.
        ///
        /// Components are 0 to 1, or a single `0xRRGGBB` number.
        ///
        /// @lua pass:setColor(r, g, b, a)
        /// @lua pass:setColor(hex)
        /// @param r `number` Red.
        /// @param g `number` Green.
        /// @param b `number` Blue.
        /// @param a `number?` Alpha, defaults to 1.
        /// @param hex `integer` Colour as `0xRRGGBB`.
        /// @code{.lua}
        /// pass:setColor(0xa6e22e)
        /// pass:setColor(1, 0.5, 0)
        /// @endcode
        methods.add_method_mut("setColor", |_, _, ()| Ok(()));

        /// @brief Saves the transform.
        /// @lua pass:push()
        methods.add_method_mut("push", |_, _, ()| Ok(()));

        /// @brief Restores the transform saved by `pass:push`.
        /// @lua pass:pop()
        methods.add_method_mut("pop", |_, _, ()| Ok(()));

        /// @brief Resets the transform.
        /// @lua pass:origin()
        methods.add_method_mut("origin", |_, _, ()| Ok(()));

        /// @brief Moves what follows.
        /// @lua pass:translate(x, y, z)
        /// @param x `number`
        /// @param y `number`
        /// @param z `number`
        methods.add_method_mut("translate", |_, _, ()| Ok(()));

        /// @brief Rotates what follows by `angle` radians about an axis.
        /// @lua pass:rotate(angle, ax, ay, az)
        /// @param angle `number` Radians.
        /// @param ax `number`
        /// @param ay `number`
        /// @param az `number`
        methods.add_method_mut("rotate", |_, _, ()| Ok(()));

        /// @brief Scales what follows.
        /// @lua pass:scale(x, y, z)
        /// @param x `number`
        /// @param y `number?` Defaults to `x`.
        /// @param z `number?` Defaults to `x`.
        methods.add_method_mut("scale", |_, _, ()| Ok(()));

        /// @brief Tessellates a parametric surface.
        ///
        /// The function is called once per grid vertex. Mesh UVs are the
        /// parameters remapped to 0..1 whatever the ranges are. Normals are
        /// smooth, including across a seam where the surface closes on
        /// itself.
        ///
        /// @lua pass:surface(fn, opts)
        /// @param fn `fun(u: number, v: number): number, number, number` Maps parameters to a point.
        /// @param opts `{ u: number[]?, v: number[]?, segments: integer[]? }?` Ranges
        ///   (default `{ 0, 1 }`) and tessellation `{ nu, nv }`.
        /// @code{.lua}
        /// pass:surface(function(u, v) return u, v, 0 end)
        /// @endcode
        methods.add_method_mut("surface", surface);

        /// @brief Draws a sphere.
        /// @lua pass:sphere(x, y, z, radius)
        /// @param x `number`
        /// @param y `number`
        /// @param z `number`
        /// @param radius `number`
        methods.add_method_mut("sphere", |_, _, ()| Ok(()));

        /// @brief Draws a torus around the y axis.
        /// @lua pass:torus(x, y, z, radius, thickness)
        /// @param x `number`
        /// @param y `number`
        /// @param z `number`
        /// @param radius `number` Ring radius.
        /// @param thickness `number` Tube radius.
        methods.add_method_mut("torus", |_, _, ()| Ok(()));

        /// @brief Places an annotation on the model.
        ///
        /// `$...$` in the text is typeset as TeX with KaTeX.
        ///
        /// @lua pass:label(u, v, text)
        /// @param u `number` Horizontal UV coordinate.
        /// @param v `number` Vertical UV coordinate, top to bottom.
        /// @param text `string` Label text.
        /// @code{.lua}
        /// pass:label(0.25, 0.5, '$V = 2\\pi^2 R r^2$')
        /// @endcode
        methods.add_method_mut("label", |_, _, ()| Ok(()));
    }
}

fn surface(_: &mlua::Lua, _: &mut Pass, _: (Function, Option<Table>)) -> mlua::Result<()> {
    Ok(())
}
