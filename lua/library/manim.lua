---@meta manim

-- lua-language-server definitions for the built-in `manim` library
-- (crates/script/lua/manim), written by hand. `local m = require 'manim'`.

---A 3-vector; `+`, `-`, `*` (by a number or element-wise) and `/` work.
---Anywhere a point is expected, a plain `{ x, y, z }` (or `{ x, y }`) works too.
---@class manim.Vec
---@operator add(manim.Point): manim.Vec
---@operator sub(manim.Point): manim.Vec
---@operator mul(number|manim.Point): manim.Vec
---@operator div(number): manim.Vec
---@operator unm: manim.Vec
---@field [1] number
---@field [2] number
---@field [3] number

---@alias manim.Point manim.Vec|number[]
---@alias manim.Color integer|string|number[] `0xRRGGBB`, `'#rrggbb'` or `{ r, g, b }`.
---@alias manim.RateFunc fun(t: number): number

---Options every animation takes.
---@class manim.AnimationOpts
---@field run_time? number Seconds, 1 by default.
---@field rate_func? manim.RateFunc `m.smooth` by default.
---@field lag_ratio? number Stagger of submobjects (0 to 1).
---@field path_arc? number Transforms: points move along arcs of this angle (radians).
---@field path_arc_axis? manim.Point Axis of `path_arc`, `m.OUT` by default.
---@field remover? boolean The animated mobject leaves the scene when the play ends.

---Options of shapes.
---@class manim.StyleOpts
---@field color? manim.Color
---@field stroke_color? manim.Color
---@field stroke_width? number manim units: 4 is 0.04 world units.
---@field stroke_opacity? number
---@field fill_color? manim.Color
---@field fill_opacity? number

---A mobject: a shape, text or group. Methods that change it return it, so
---calls chain.
---@class manim.Mobject
---@field submobjects manim.Mobject[]
---@field [integer] manim.Mobject `mob[i]` is submobject `i`, like manim's `group[i]`.
---@field target? manim.Mobject Set by `generate_target`.
local Mobject = {}

---@param ... manim.Mobject
---@return self
function Mobject:add(...) end
---@param ... manim.Mobject
---@return self
function Mobject:remove(...) end
---Submobject `i`, or a group of submobjects `i` to `j`.
---@param i integer
---@param j? integer
---@return manim.Mobject
function Mobject:get(i, j) end
---@return self
function Mobject:copy() end
---@return manim.Mobject[]
function Mobject:get_family() end
---@return manim.Vec lo, manim.Vec hi
function Mobject:get_bounds() end
---The bounding box point in `direction` (`m.UP`, `m.DL`, `m.ORIGIN`, ...).
---@param direction manim.Point
---@return manim.Vec
function Mobject:get_critical_point(direction) end
---@return manim.Vec
function Mobject:get_center() end
---@return manim.Vec
function Mobject:get_top() end
---@return manim.Vec
function Mobject:get_bottom() end
---@return manim.Vec
function Mobject:get_left() end
---@return manim.Vec
function Mobject:get_right() end
---@param direction manim.Point
---@return manim.Vec
function Mobject:get_corner(direction) end
---@return number
function Mobject:get_width() end
---@return number
function Mobject:get_height() end
---@return number
function Mobject:get_depth() end
---@return number
function Mobject:get_x() end
---@return number
function Mobject:get_y() end
---@return number
function Mobject:get_z() end
---@return manim.Vec
function Mobject:get_start() end
---@return manim.Vec
function Mobject:get_end() end
---@return manim.Vec start, manim.Vec end_
function Mobject:get_start_and_end() end
---@return manim.Vec
function Mobject:get_vector() end
---@return number
function Mobject:get_length() end
---@return number
function Mobject:get_angle() end
---The point a fraction `t` along the path.
---@param t number
---@return manim.Vec
function Mobject:point_from_proportion(t) end
---@return manim.Vec[]
function Mobject:get_all_points() end
---@param ... manim.Point
---@return self
function Mobject:shift(...) end
---@param target manim.Point|manim.Mobject
---@param aligned_edge? manim.Point
---@return self
function Mobject:move_to(target, aligned_edge) end
---@param x number
---@return self
function Mobject:set_x(x) end
---@param y number
---@return self
function Mobject:set_y(y) end
---@param z number
---@return self
function Mobject:set_z(z) end
---@return self
function Mobject:center() end
---@param factor number|manim.Point
---@param opts? { about_point?: manim.Point, about_edge?: manim.Point }
---@return self
function Mobject:scale(factor, opts) end
---@param factor number
---@param dim integer 1, 2 or 3.
---@param opts? { about_point?: manim.Point, about_edge?: manim.Point }
---@return self
function Mobject:stretch(factor, dim, opts) end
---@param width number
---@param stretch? boolean
---@return self
function Mobject:set_width(width, stretch) end
---@param height number
---@param stretch? boolean
---@return self
function Mobject:set_height(height, stretch) end
---@param width number
---@return self
function Mobject:stretch_to_fit_width(width) end
---@param height number
---@return self
function Mobject:stretch_to_fit_height(height) end
---Takes `mob`'s place: scaled to its width (`dim_to_match` 1, the default)
---or height (2), or `stretch`ed to both, and centred on it.
---@param mob manim.Mobject
---@param dim_to_match? integer
---@param stretch? boolean
---@return self
function Mobject:replace(mob, dim_to_match, stretch) end
---Number of submobjects (manim's `len(group)`). `#group` is always 0: Lua
---5.1 ignores `__len` on tables; use this or `#group.submobjects`.
---@return integer
function Mobject:len() end
---@param other manim.Mobject
---@return self
function Mobject:match_width(other) end
---@param other manim.Mobject
---@return self
function Mobject:match_height(other) end
---Moves so its centre's x matches the target's (a mobject or point).
---@param target manim.Mobject|manim.Vec
---@return self
function Mobject:match_x(target) end
---Moves so its centre's y matches the target's.
---@param target manim.Mobject|manim.Vec
---@return self
function Mobject:match_y(target) end
---Moves so its centre's z matches the target's.
---@param target manim.Mobject|manim.Vec
---@return self
function Mobject:match_z(target) end
---Takes the other mobject's colour.
---@param other manim.Mobject
---@return self
function Mobject:match_color(other) end
---Rotates by `angle` radians about `opts.axis` (`m.OUT`) through the centre.
---@param angle number
---@param opts? { axis?: manim.Point, about_point?: manim.Point, about_edge?: manim.Point }
---@return self
function Mobject:rotate(angle, opts) end
---@param axis? manim.Point
---@param opts? { about_point?: manim.Point }
---@return self
function Mobject:flip(axis, opts) end
---Applies a 2x2 or 3x3 matrix (rows, or a `mat` Matrix).
---@param matrix number[][]|Matrix
---@param opts? { about_point?: manim.Point }
---@return self
function Mobject:apply_matrix(matrix, opts) end
---@param f fun(p: manim.Vec): manim.Point
---@return self
function Mobject:apply_function(f) end
---@param f fun(x: number, y: number): number, number Real and imaginary parts.
---@return self
function Mobject:apply_complex_function(f) end
---@param f fun(x: number, y: number, z: number): number, number, number
---@return self
function Mobject:apply_points(f) end
---Adds points along straight segments so curving maps bend them.
---@param n? integer 50 by default.
---@return self
function Mobject:prepare_for_nonlinear_transform(n) end
---Leaves the mobject's family out of every zoomed camera's display while it
---stays in the main view (2015's ZoomedScene left the background plane out);
---`hidden = false` shows it there again.
---@param hidden? boolean
---@return self
function Mobject:hide_in_zoomed_cameras(hidden) end
---@param target manim.Point|manim.Mobject
---@param direction? manim.Point `m.RIGHT` by default.
---@param buff? number
---@param aligned_edge? manim.Point
---@return self
function Mobject:next_to(target, direction, buff, aligned_edge) end
---@param direction? manim.Point
---@param buff? number
---@return self
function Mobject:to_edge(direction, buff) end
---Moves the mobject back inside the frame wherever an edge sticks out.
---@param buff? number
---@return self
function Mobject:shift_onto_screen(buff) end
---Puts `...` first among the submobjects (drawn underneath).
---@param ... manim.Mobject
---@return self
function Mobject:add_to_back(...) end
---@param direction? manim.Point
---@param buff? number
---@return self
function Mobject:to_corner(direction, buff) end
---@param target manim.Point|manim.Mobject
---@param direction manim.Point
---@return self
function Mobject:align_to(target, direction) end
---@param direction? manim.Point
---@param buff? number
---@param opts? { aligned_edge?: manim.Point, center?: boolean }
---@return self
function Mobject:arrange(direction, buff, opts) end
---@param opts? { rows?: integer, cols?: integer, n_rows?: integer, n_cols?: integer, buff?: number, h_buff?: number, v_buff?: number, aligned_edge?: manim.Point, fill_rows_first?: boolean }
---@return self
function Mobject:arrange_in_grid(opts) end
---@param color manim.Color
---@return self
function Mobject:set_color(color) end
---Parts of a Tex/TexText whose source contains `tex` (equals it with
---`substring = false`), as a group.
---@param tex string
---@param opts? { substring?: boolean }|boolean
---@return manim.Mobject
function Mobject:get_parts_by_tex(tex, opts) end
---The first part matching `tex`, or nil.
---@param tex string
---@param opts? { substring?: boolean }|boolean
---@return manim.Mobject?
function Mobject:get_part_by_tex(tex, opts) end
---@param tex string
---@param color manim.Color
---@param opts? { substring?: boolean }|boolean
---@return self
function Mobject:set_color_by_tex(tex, color, opts) end
---@param map table<string, manim.Color>
---@param opts? { substring?: boolean }|boolean
---@return self
function Mobject:set_color_by_tex_to_color_map(map, opts) end
---@return integer
function Mobject:get_color() end
---@param ... manim.Color
---@return self
function Mobject:set_color_by_gradient(...) end
---Whether `point` lies inside the closed curve (manim's Blob test).
---@param point manim.Point
---@return boolean
function Mobject:probably_contains(point) end
---@param color? manim.Color|{ color?: manim.Color, width?: number, opacity?: number }
---@param width? number
---@param opacity? number
---@return self
function Mobject:set_stroke(color, width, opacity) end
---@param color? manim.Color|{ color?: manim.Color, opacity?: number }
---@param opacity? number
---@return self
function Mobject:set_fill(color, opacity) end
---@param opacity number
---@return self
function Mobject:set_opacity(opacity) end
---@param darkness? number 0.5 by default.
---@return self
function Mobject:fade(darkness) end
---Shades the family's leaves by the way they face manim's light in 3D
---scenes (`shade_in_3d`).
---@param on? boolean `false` turns it off.
---@return self
function Mobject:set_shade_in_3d(on) end
---The family's corner points (polylines have no handles).
---@return manim.Vec[]
function Mobject:get_anchors() end
---A faceted surface's grid-line u and v values.
---@return number[] us
---@return number[] vs
function Mobject:get_u_values_and_v_values() end
---Recolours a faceted surface's faces in a checkerboard of the colours.
---@param ... manim.Color
---@return self
function Mobject:set_fill_by_checkerboard(...) end
---Reorders the submobjects (a solid's faces) by the depth of their centres,
---farthest first, so the near faces draw over the far ones.
---@return self
function Mobject:sort_faces_back_to_front() end
---Scales the mobject so its extent along z is `depth` (`stretch`: along z only).
---@param depth number
---@param stretch? boolean
---@return self
function Mobject:set_depth(depth, stretch) end
---@param mob manim.Mobject
---@param stretch? boolean
---@return self
function Mobject:match_depth(mob, stretch) end
---@param z integer Higher draws later (on top).
---@return self
function Mobject:set_z_index(z) end
---Keeps the mobject on screen: its coordinates are frame coordinates
---(`to_edge`/`to_corner` work), whatever the camera's zoom, focus, distance
---or angle; in 3D scenes it draws over the 3D content.
---@return self
function Mobject:fix_in_frame() end
---Puts a BackgroundRectangle behind the mobject as its first submobject
---(kept in `background_rectangle`).
---@param opts? { buff?: number, fill_color?: manim.Color, fill_opacity?: number }
---@return self
function Mobject:add_background_rectangle(opts) end
---Colours a surface's vertices `f(point)`, blended across its faces.
---@param f fun(point: manim.Vec): manim.Color
---@return self
function Mobject:set_color_by_function(f) end
---Colours a surface's vertices by their coordinate along `axis` on `axes`
---(manim's set_fill_by_value): `colorscale` lists colours spread over the
---axis range, or `{ color, value }` pairs.
---@param axes manim.Axes
---@param colorscale (manim.Color|{ [1]: manim.Color, [2]: number })[]
---@param axis? integer 1, 2 or 3 (the default, z).
---@return self
function Mobject:set_fill_by_value(axes, colorscale, axis) end
---@return manim.Mobject
function Mobject:generate_target() end
---@return self
function Mobject:save_state() end
---@return self
function Mobject:restore() end
---@param start manim.Point
---@param end_ manim.Point
---@return self
function Mobject:put_start_and_end_on(start, end_) end
---An animation to the result of the method calls chained on it:
---`scene:play(sq:animate():shift(m.RIGHT):set_color(m.RED))`.
---@param opts? manim.AnimationOpts
---@return manim.Animate
function Mobject:animate(opts) end
---The value of a `ValueTracker` (at the drawing time while drawing), or of
---the scene parameter an `m.Parameter` follows (a boolean or string for
---checkbox and choice parameters).
---@return number
function Mobject:get_value() end
---Errors on an `m.Parameter`: its value is set on the page.
---@param value number
---@return self
function Mobject:set_value(value) end
---@param d number
---@return self
function Mobject:increment_value(d) end
---Smooths a path through its points.
---@param samples? integer
---@return self
function Mobject:make_smooth(samples) end
---Takes `other`'s shape and style at once (manim's `become`).
---@param other manim.Mobject
---@return self
function Mobject:become(other) end
---Adds a filled arrow tip at the path's end (`at_start`: its start) as `self.tip`.
---@param opts? { tip_length?: number, at_start?: boolean }
---@return self
function Mobject:add_tip(opts) end
---Spreads the submobjects' places about the centre by `factor` (1.5), sizes kept.
---@param factor? number
---@return self
function Mobject:space_out_submobjects(factor) end

---@class manim.NumberLine: manim.Mobject
---@field x_min number
---@field x_max number
---@field x_step number
---@field ticks manim.Mobject
---@field numbers? manim.Mobject
local NumberLine = {}
---@param x number
---@return manim.Vec
function NumberLine:number_to_point(x) end
---@param x number
---@return manim.Vec
function NumberLine:n2p(x) end
---@param p manim.Point
---@return number
function NumberLine:point_to_number(p) end
---@param p manim.Point
---@return number
function NumberLine:p2n(p) end
---@return number
function NumberLine:get_unit_size() end
---@param numbers? number[]
---@param opts? { font_size?: number, direction?: manim.Point, buff?: number, num_decimal_places?: integer, include_zero?: boolean }
---@return manim.Mobject
function NumberLine:add_numbers(numbers, opts) end
---The number labels (`add_numbers`), adding the default ones first if the
---line has none (manim's get_number_mobjects).
---@param numbers? number[]
---@param opts? { font_size?: number, direction?: manim.Point, buff?: number, num_decimal_places?: integer, include_zero?: boolean }
---@return manim.Mobject
function NumberLine:get_number_mobjects(numbers, opts) end

---@class manim.Axes: manim.Mobject
---@field x_axis manim.NumberLine
---@field y_axis manim.NumberLine
---@field z_axis? manim.NumberLine
---@field x_range number[] `{ min, max, step }`.
---@field y_range number[]
---@field z_range? number[] On `ThreeDAxes`.
local Axes = {}
---@param x number|number[]
---@param y? number
---@param z? number
---@return manim.Vec
function Axes:coords_to_point(x, y, z) end
---@param x number|number[]
---@param y? number
---@param z? number
---@return manim.Vec
function Axes:c2p(x, y, z) end
---@param p manim.Point
---@return number x, number y, number? z
function Axes:point_to_coords(p) end
---@param p manim.Point
---@return number x, number y, number? z
function Axes:p2c(p) end
---@return manim.Mobject
function Axes:get_axes() end
---The graph of `f` over `opts.x_range` (the x axis range by default). With
---`clip` (true for the y axis range, or `{ min, max }`) the curve stops at
---the window's edges and the graph is a group of the pieces inside.
---@param f fun(x: number): number
---@param opts? manim.StyleOpts|{ x_range?: number[], samples?: integer, clip?: boolean|number[] }
---@return manim.Mobject
function Axes:plot(f, opts) end
---Level curves of `f(x, y)` in the axes' coordinates (see `m.Contours`),
---over the axes' ranges by default.
---@param f fun(x: number, y: number): number
---@param levels number[]
---@param opts? manim.ContourOpts
---@return manim.Mobject
function Axes:get_contours(f, levels, opts) end
---@param f fun(x: number, y: number): number
---@param levels number[]
---@param opts? manim.ContourOpts
---@return manim.Mobject
function Axes:plot_contours(f, levels, opts) end
---@param f fun(x: number): number
---@param opts? manim.StyleOpts|{ x_range?: number[], samples?: integer }
---@return manim.Mobject
function Axes:get_graph(f, opts) end
---@param f fun(t: number): number[]
---@param opts? manim.StyleOpts|{ t_range?: number[], samples?: integer }
---@return manim.Mobject
function Axes:plot_parametric_curve(f, opts) end
---@param x number
---@param graph manim.Mobject A graph from `plot`.
---@return manim.Vec
function Axes:input_to_graph_point(x, graph) end
---@param x number
---@param graph manim.Mobject
---@return manim.Vec
function Axes:i2gp(x, graph) end
---@param point manim.Point
---@param opts? { color?: manim.Color, stroke_width?: number }
---@return manim.Mobject
function Axes:get_v_line(point, opts) end
---@param point manim.Point
---@param opts? { color?: manim.Color, stroke_width?: number }
---@return manim.Mobject
function Axes:get_h_line(point, opts) end
---@param x_label? string TeX.
---@param y_label? string TeX.
---@return manim.Mobject
function Axes:get_axis_labels(x_label, y_label) end
---GraphScene's secant through the graph at `x` and `x + dx`: `dx_line`,
---`df_line`, `secant_line` (unless `include_secant_line = false`), and with
---`dx_label`/`df_label` (TeX) the labels `dx_label`/`df_label` beside the
---legs, sized to fit them. Slide it with `m.SecantSlopeGroupChange` or
---`scene:animate_secant_slope_group_change`.
---@param x number
---@param graph manim.Mobject
---@param opts? { dx?: number, dx_line_color?: manim.Color, df_line_color?: manim.Color, secant_line_color?: manim.Color, secant_line_length?: number, dx_label?: string|manim.Mobject, df_label?: string|manim.Mobject, include_secant_line?: boolean }
---@return manim.Mobject
function Axes:get_secant_slope_group(x, graph, opts) end
---GraphScene's line from the x axis up to `graph` at input `x`: `line_class`
---`m.Line` (default) or `m.DashedLine` (also by name), in the graph's colour.
---@param x number
---@param graph manim.Mobject
---@param opts? { line_class?: 'Line'|'DashedLine'|(fun(a: manim.Point, b: manim.Point, opts?: table): manim.Mobject), color?: manim.Color, stroke_width?: number, dash_length?: number }
---@return manim.Mobject
function Axes:get_vertical_line_to_graph(x, graph, opts) end
---GraphScene's comb of `num_lines` (20) vertical lines to `graph` from `x_min`
---to `x_max` (the x axis's range), ends included; other options as for
---`get_vertical_line_to_graph`.
---@param graph manim.Mobject
---@param opts? { x_min?: number, x_max?: number, num_lines?: integer, line_class?: 'Line'|'DashedLine'|(fun(a: manim.Point, b: manim.Point, opts?: table): manim.Mobject), color?: manim.Color, stroke_width?: number }
---@return manim.Mobject
function Axes:get_vertical_lines_to_graph(graph, opts) end
---The on-screen angle of `graph`'s tangent at `x`, from the points at `x` and `x + dx` (0.01).
---@param x number
---@param graph manim.Mobject
---@param dx? number
---@return number
function Axes:angle_of_tangent(x, graph, dx) end
---The on-screen slope of `graph`'s tangent at `x` (tan of `angle_of_tangent`).
---@param x number
---@param graph manim.Mobject
---@param dx? number
---@return number
function Axes:slope_of_tangent(x, graph, dx) end
---A tangent segment to `graph` at `x`, `length` (4) long, centred on the graph.
---@param x number
---@param graph manim.Mobject
---@param opts? { length?: number, color?: manim.Color, stroke_width?: number, dx?: number }
---@return manim.Mobject
function Axes:get_tangent_line(x, graph, opts) end
---@param graph manim.Mobject
---@param opts? { x_range?: number[], x_min?: number, x_max?: number, dx?: number, input_sample_type?: 'left'|'right'|'center', colors?: manim.Color[], start_color?: manim.Color, end_color?: manim.Color, fill_opacity?: number, stroke_width?: number, stroke_color?: manim.Color }
---@return manim.Mobject
function Axes:get_riemann_rectangles(graph, opts) end
---Rectangle groups for `dx` halving `n_iterations` times from `opts.max_dx` (0.5).
---@param graph manim.Mobject
---@param n_iterations integer
---@param opts? table Options of `get_riemann_rectangles`, plus `max_dx`.
---@return manim.Mobject[]
function Axes:get_riemann_rectangles_list(graph, n_iterations, opts) end
---GraphScene's graph label: TeX beside the graph's point at `x_val` (by default
---the rightmost point inside the frame), in its colour, kept on screen.
---@param graph manim.Mobject
---@param label? string|manim.Mobject
---@param opts? { x_val?: number, direction?: manim.Point, buff?: number, color?: manim.Color }
---@return manim.Mobject
function Axes:get_graph_label(graph, label, opts) end
---The derivative of `graph`'s function, plotted by central differences.
---@param graph manim.Mobject
---@param opts? manim.StyleOpts|{ dx?: number }
---@return manim.Mobject
function Axes:get_derivative_graph(graph, opts) end
---@param graph manim.Mobject
---@param opts? { x_range?: number[], color?: manim.Color, fill_opacity?: number }
---@return manim.Mobject
function Axes:get_area_under_graph(graph, opts) end

---@class manim.NumberPlane: manim.Axes
---@field background_lines manim.Mobject
---@field faded_lines manim.Mobject
---@field coordinate_labels? manim.Mobject Set by `add_coordinates`.
local NumberPlane = {}
---The point of the complex number `x + iy`.
---@param x number
---@param y? number
---@return manim.Vec
function NumberPlane:n2p(x, y) end
---An arrow from the plane's origin to the point at `coords`.
---@param coords number[]
---@param opts? { color?: manim.Color, stroke_width?: number, buff?: number }
---@return manim.Mobject
function NumberPlane:get_vector(coords, opts) end
---Numbers along both axes (every step but zero by default), added to the
---plane and returned.
---@param x_values? number[]
---@param y_values? number[]
---@param opts? { font_size?: number, buff?: number }
---@return manim.Mobject
function NumberPlane:add_coordinates(x_values, y_values, opts) end
---@param x_values? number[]
---@param y_values? number[]
---@param opts? { font_size?: number, buff?: number }
---@return manim.Mobject
function NumberPlane:add_coordinate_labels(x_values, y_values, opts) end

---Options of `m.Contours` and `Axes:get_contours`.
---@class manim.ContourOpts
---@field x_range? number[] `{ min, max }`, -4 to 4 by default.
---@field y_range? number[]
---@field resolution? integer Samples a side, 64 by default.
---@field colors? manim.Color[]|fun(level: number): manim.Color One per level.
---@field color? manim.Color For every level, yellow by default.
---@field stroke_width? number
---@field lift? boolean Puts each curve at `z = level`.
---@field to_point? fun(x: number, y: number, z: number): manim.Point

---@class manim.Brace: manim.Mobject
local Brace = {}
---@param text string Text with inline TeX.
---@param opts? { font_size?: number, color?: manim.Color }
---@return manim.Mobject
function Brace:get_text(text, opts) end
---@param ... string|table TeX, then options.
---@return manim.Mobject
function Brace:get_tex(...) end

---An animation, played with `scene:play`.
---@class manim.Animation
---@field run_time number
---@field rate_func manim.RateFunc
---@field lag_ratio number

---What `mob:animate()` returns: chain mobject methods, then play it.
---@class manim.Animate: manim.Animation, manim.Mobject

---Camera settings of a 3D scene, angles in radians.
---@class manim.CameraOpts
---@field phi? number Angle from the z axis (0 looks straight down).
---@field theta? number Angle about the z axis; -90 degrees looks along +y.
---@field zoom? number 1 shows manim's 8 unit tall frame.
---@field focus? manim.Point
---@field frame_center? manim.Point
---@field run_time? number For `move_camera`.
---@field rate_func? manim.RateFunc For `move_camera`.
---@field added_anims? manim.Animation[] Played during `move_camera`.

---A timeline of mobjects and animations, drawn at any time.
---@class manim.Scene
local Scene = {}
---Adds mobjects from now on (and moves them to the top if already there).
---@param ... manim.Mobject
---@return self
function Scene:add(...) end
---@param ... manim.Mobject
---@return self
function Scene:remove(...) end
---@return self
function Scene:clear() end
---@param ... manim.Mobject
---@return self
function Scene:add_foreground_mobjects(...) end
---@param ... manim.Mobject
---@return self
function Scene:add_fixed_in_frame_mobjects(...) end
---Plays animations together, each over its own run time; the last argument
---may be animation options applied to all of them (a `run_time` there is
---every animation's). (`mob:animate()` chains type as mobjects.)
---@param ... manim.Animation|manim.Mobject|manim.AnimationOpts
---@return self
function Scene:play(...) end
---@param duration? number Seconds, 1 by default.
---@return self
function Scene:wait(duration) end
---@return number
function Scene:duration() end
---Sets what the scene shows in a sentence or two: the text alternative of
---the render, which `configure` writes to `t.description`.
---@param text string
---@return self
function Scene:describe(text) end
---Starts a named section of the timeline here (`t.timeline.sections`, ticks
---on the timeline bar); `opts.source` is where it starts in the adapted video,
---in seconds: the scene `sync`s to it first, and `just narrate` retimes the
---video's captions onto the sections.
---@param name string
---@param opts? { source?: number }
---@return self
function Scene:section(name, opts) end
---Plays leave their end states and waits do nothing, without taking time,
---until `revert_to_original_skipping_status` (manim's `force_skipping`).
---@return self
function Scene:force_skipping() end
---GraphScene's method: plays a secant slope group sliding to `opts.target_x`
---and/or changing to `opts.target_dx` over `opts.run_time` (3; 0 jumps), with
---`opts.added_anims` alongside.
---@param group manim.Mobject From `Axes:get_secant_slope_group`.
---@param opts? { target_x?: number, target_dx?: number, run_time?: number, rate_func?: (fun(t: number): number), added_anims?: manim.Animation[] }
---@return manim.Scene
function Scene:animate_secant_slope_group_change(group, opts) end
---@return self
function Scene:revert_to_original_skipping_status() end
---Waits until the scene is as far past the last sourced section as the video
---is past its start at `source` seconds; nothing when it already is.
---@param source number
---@return self
function Scene:sync(source) end
---@param opts manim.CameraOpts
---@return self
function Scene:set_camera_orientation(opts) end
---@param opts manim.CameraOpts
---@return self
function Scene:move_camera(opts) end
---@param rate? number Radians per second.
---@return self
function Scene:begin_ambient_camera_rotation(rate) end
---Stops the rotation; the angle turned stays, and later moves to an angle
---end at that angle.
---@return self
function Scene:stop_ambient_camera_rotation() end
---Declares the scene parameter `name` with `spec` (a `t.params` entry
---without the name: `{ min = 0, max = 3, default = 1 }`,
---`{ default = true }` or `{ choices = { 'a', 'b' } }`), which `install` and
---`configure` add to `t.params`, and returns an `m.Parameter` following it.
---Without `spec` it only returns the tracker, for a parameter declared in
---`pipeline.conf`.
---@param name string
---@param spec? { label?: string, min?: number, max?: number, step?: number, default?: number|boolean|string, choices?: string[] }
---@return manim.Mobject
function Scene:param(name, spec) end
---Fills the config: title, description, duration, view, camera keyframes
---and the parameters declared with `scene:param`.
---@param t Config
function Scene:configure(t) end
---Draws the scene at time `t` (the timeline's time by default).
---@param pl Pass
---@param t? number
function Scene:draw(pl, t) end
---Runs `f` with mobject queries answering for time `t`.
---@generic T
---@param t number
---@param f fun(): T
---@return T
function Scene:evaluate(t, f) end
---Defines `pipeline.conf` and `pipeline.draw` for the scene, keeping and
---calling after it any the script already defined.
---@return self
function Scene:install() end

---Gives this scene VectorScene's methods from now on (a scene that has them
---keeps its class) and returns it: ports playing every manim Scene class on
---one shared scene call it where a VectorScene class starts.
---@param opts? { basis_vector_stroke_width?: number }
---@return manim.VectorScene
function Scene:setup_vector_scene(opts) end
---Makes this scene a LinearTransformationScene from now on (manim's
---`setup`): clears it unless `clear` is false, then adds a grey background
---plane, a moving plane (a frame width square) and i-hat/j-hat. Plane
---kwargs also take manim's 2016 `x_radius`, `y_radius`,
---`secondary_line_ratio`. Call it again for the next manim scene.
---@param opts? manim.LinearTransformationOpts
---@return manim.LinearTransformationScene
function Scene:setup_linear_transformation(opts) end

---@class manim.LinearTransformationOpts
---@field clear? boolean Clear the scene first (true).
---@field include_background_plane? boolean
---@field include_foreground_plane? boolean
---@field show_basis_vectors? boolean
---@field show_coordinates? boolean
---@field background_plane_kwargs? table
---@field foreground_plane_kwargs? table
---@field i_hat_color? manim.Color
---@field j_hat_color? manim.Color
---@field basis_vector_stroke_width? number
---@field leave_ghost_vectors? boolean
---@field t_matrix? number[][] manim's default {{3, 0}, {1, 2}}.

---@alias manim.ApplyOpts { run_time?: number, rate_func?: manim.RateFunc, added_anims?: manim.Animation[], path_arc?: number, nonlinear?: boolean }

---manim's LinearTransformationScene (a VectorScene): a faint background
---plane, a moving plane and i-hat and j-hat; applied matrices move the plane
---and transformable mobjects point by point, rebuild the moving vectors at
---their new tips, re-label transformable labels and move moving mobjects.
---@class manim.LinearTransformationScene: manim.VectorScene
---@field plane? manim.NumberPlane The moving plane.
---@field background_plane manim.NumberPlane
---@field i_hat? manim.Mobject
---@field j_hat? manim.Mobject
---@field basis_vectors? manim.Mobject
---@field square? manim.Mobject The unit square of `add_unit_square`.
---@field title_mobject? manim.Mobject manim's `self.title` (`add_title`).
---@field t_matrix number[][]
---@field moving_vectors manim.Mobject[]
---@field transformable_mobjects manim.Mobject[]
---@field moving_mobjects manim.Mobject[]
---@field foreground_mobjects manim.Mobject[]
local LinearTransformationScene = {}
---Mobjects drawn under everything (z index -10).
---@param ... manim.Mobject
---@return self
function LinearTransformationScene:add_background_mobject(...) end
---Mobjects drawn over everything (z index 100), left alone by maps.
---@param ... manim.Mobject
---@return self
function LinearTransformationScene:add_foreground_mobject(...) end
---@param ... manim.Mobject
---@return self
function LinearTransformationScene:add_foreground_mobjects(...) end
---Adds mobjects every applied map deforms point by point.
---@param ... manim.Mobject
---@return self
function LinearTransformationScene:add_transformable_mobject(...) end
---Adds a mobject (a label) that moves undeformed to where a map takes its
---centre; with `target` it turns into `target` placed there.
---@param mob manim.Mobject
---@param target? manim.Mobject
---@return self
function LinearTransformationScene:add_moving_mobject(mob, target) end
---Stops `...` moving with later maps (they stay drawn).
---@param ... manim.Mobject
---@return self
function LinearTransformationScene:forget(...) end
---The unit square on i-hat and j-hat (yellow, fill 0.3).
---@param opts? { color?: manim.Color, opacity?: number, stroke_width?: number }
---@return manim.Mobject
function LinearTransformationScene:get_unit_square(opts) end
---Adds the unit square (`self.square`) under the moving vectors.
---@param opts? { color?: manim.Color, opacity?: number, stroke_width?: number, animate?: boolean }
---@return self
function LinearTransformationScene:add_unit_square(opts) end
---Labels `vector` (as `label_vector`); maps turn the label into `new_label`
---or `<transformation_name>(<label>)` ("L") beside the moved vector.
---@param vector manim.Mobject
---@param label string|manim.Mobject
---@param opts? { new_label?: string, transformation_name?: string, direction?: 'left'|'right', rotate?: boolean, at_tip?: boolean, color?: manim.Color, label_scale_factor?: number, animate?: boolean }
---@return manim.Mobject
function LinearTransformationScene:add_transformable_label(vector, label, opts) end
---A title at the top with a backing, in the foreground (`self.title_mobject`).
---@param title string|string[]|manim.Mobject TeX text, TexText parts or a mobject.
---@param opts? { scale_factor?: number, buff?: number, animate?: boolean }
---@return self
function LinearTransformationScene:add_title(title, opts) end
---The map `p -> matrix p` (rows first). The 2016 eola code's version took
---the transposed matrix: use `get_transposed_matrix_transformation` there.
---@param matrix number[][]
---@return fun(p: manim.Point): manim.Vec
function LinearTransformationScene:get_matrix_transformation(matrix) end
---The map of a transposed matrix (rows: where i-hat and j-hat land).
---@param t_matrix number[][]
---@return fun(p: manim.Point): manim.Vec
function LinearTransformationScene:get_transposed_matrix_transformation(t_matrix) end
---Plays a matrix (rows first) on everything that moves, along arcs of its
---mean rotation (`m.net_rotation`) unless `path_arc` is given (0: straight).
---@param matrix number[][]|Matrix
---@param opts? manim.ApplyOpts
---@return self
function LinearTransformationScene:apply_matrix(matrix, opts) end
---@param t_matrix number[][]
---@param opts? manim.ApplyOpts
---@return self
function LinearTransformationScene:apply_transposed_matrix(t_matrix, opts) end
---@param matrix number[][]
---@param opts? manim.ApplyOpts
---@return self
function LinearTransformationScene:apply_inverse(matrix, opts) end
---Plays the inverse of `apply_transposed_matrix(t_matrix)`.
---@param t_matrix number[][]
---@param opts? manim.ApplyOpts
---@return self
function LinearTransformationScene:apply_inverse_transpose(t_matrix, opts) end
---Plays a nonlinear map; the moving plane is prepared to bend first.
---@param f fun(p: manim.Vec): manim.Point
---@param opts? manim.ApplyOpts
---@return self
function LinearTransformationScene:apply_nonlinear_transformation(f, opts) end
---Plays `f` on everything that moves (`run_time` 3; 0 jumps there).
---@param f fun(p: manim.Vec): manim.Point
---@param opts? manim.ApplyOpts
---@return self
function LinearTransformationScene:apply_function(f, opts) end

---manim's ZoomedScene: a 2D scene whose zoomed camera frame marks a region
---that the zoomed display shows magnified (stretched onto it, clipped to
---it). Both join the scene with `activate_zooming`. `add_zoomed_camera`
---adds more camera/display pairs (an extension; manim has one).
---@class manim.ZoomedScene: manim.Scene
---@field zoomed_camera manim.ZoomedCamera
---@field zoomed_display manim.ZoomedDisplay
---@field zoomed_cameras manim.ZoomedCamera[] The scene's camera, then the added ones.
---@field zoom_factor number
---@field zoom_activated boolean
local ZoomedScene = {}
---Adds another zoomed camera and its display (an extension: manim's
---ZoomedScene has one). Options default to the scene's. Pass the camera as
---`camera` to the zooming methods.
---@param opts? manim.ZoomedCameraOpts
---@return manim.ZoomedCamera camera
---@return manim.ZoomedDisplay display
function ZoomedScene:add_zoomed_camera(opts) end
---Shows the display and the frame from now on; with `animate`, the frame
---first shrinks onto its region from the whole screen, then the display
---pops out of it. `camera` picks one from `add_zoomed_camera`.
---@param opts? boolean|{ animate?: boolean, camera?: manim.ZoomedCamera }
---@return self
function ZoomedScene:activate_zooming(opts) end
---Hides the display and the frame again (`disactivate_zooming` in 2017 scenes).
---@param opts? { camera?: manim.ZoomedCamera }
---@return self
function ZoomedScene:deactivate_zooming(opts) end
ZoomedScene.disactivate_zooming = ZoomedScene.deactivate_zooming
---The frame shrinking from the whole screen to where it is (2 s).
---@param opts? manim.ZoomedAnimationOpts
---@return manim.Animation
function ZoomedScene:get_zoom_in_animation(opts) end
---The display growing out of the frame to where it is.
---@param opts? manim.ZoomedAnimationOpts
---@return manim.Animation
function ZoomedScene:get_zoomed_display_pop_out_animation(opts) end
---Frame height over display height, for the scene's camera or `camera`.
---@param camera? manim.ZoomedCamera
---@return number
function ZoomedScene:get_zoom_factor(camera) end

---A zoomed camera: `frame` is a rectangle in the scene; move, scale or
---animate it.
---@class manim.ZoomedCamera
---@field frame manim.Mobject

---The zoomed display: an opaque backing (`display`) the magnified view is
---drawn on, and its border (`display_frame`).
---@class manim.ZoomedDisplay: manim.Mobject
---@field display manim.Mobject
---@field display_frame manim.Mobject
---@field camera manim.ZoomedCamera The camera it shows.

---@class manim.ZoomedAnimationOpts: manim.AnimationOpts
---@field camera? manim.ZoomedCamera One from `add_zoomed_camera` (the scene's by default).

---@class manim.ZoomedCameraOpts
---@field zoom_factor? number Frame size over display size (0.15).
---@field zoomed_display_height? number 3.
---@field zoomed_display_width? number 3.
---@field zoomed_display_center? manim.Point
---@field zoomed_display_corner? manim.Point `m.UR` unless a centre is given.
---@field zoomed_display_corner_buff? number
---@field zoomed_camera_frame_starting_position? manim.Point
---@field image_frame_stroke_width? number The display border (3).
---@field zoomed_camera_config? { default_frame_stroke_width?: number, default_frame_stroke_color?: manim.Color, magnify_strokes?: boolean } `magnify_strokes = false`: strokes keep their width in the display.

---@class manim.ZoomedSceneOpts: manim.SceneOpts, manim.ZoomedCameraOpts

---The built-in manim library: `local m = require 'manim'`. Colours are
---manim's, as `0xRRGGBB` numbers.
---@class manim
---@field ORIGIN manim.Vec
---@field UP manim.Vec
---@field DOWN manim.Vec
---@field LEFT manim.Vec
---@field RIGHT manim.Vec
---@field IN manim.Vec
---@field OUT manim.Vec
---@field UL manim.Vec
---@field UR manim.Vec
---@field DL manim.Vec
---@field DR manim.Vec
---@field X_AXIS manim.Vec
---@field Y_AXIS manim.Vec
---@field Z_AXIS manim.Vec
---@field FRAME_HEIGHT number
---@field FRAME_WIDTH number
---@field FRAME_X_RADIUS number
---@field FRAME_Y_RADIUS number
---@field SMALL_BUFF number
---@field MED_SMALL_BUFF number
---@field MED_LARGE_BUFF number
---@field LARGE_BUFF number
---@field DEFAULT_MOBJECT_TO_EDGE_BUFF number
---@field DEFAULT_MOBJECT_TO_MOBJECT_BUFF number
---@field DEFAULT_STROKE_WIDTH number
---@field DEGREES number
---@field PI number
---@field TAU number
---@field BLUE_E integer
---@field BLUE_D integer
---@field BLUE_C integer
---@field BLUE_B integer
---@field BLUE_A integer
---@field BLUE integer
---@field TEAL_E integer
---@field TEAL_D integer
---@field TEAL_C integer
---@field TEAL_B integer
---@field TEAL_A integer
---@field TEAL integer
---@field GREEN_E integer
---@field GREEN_D integer
---@field GREEN_C integer
---@field X_COLOR integer i-hat's colour (GREEN_C).
---@field Y_COLOR integer j-hat's colour (RED_C).
---@field Z_COLOR integer k-hat's colour (BLUE_D).
---@field GREEN_B integer
---@field GREEN_A integer
---@field GREEN integer
---@field YELLOW_E integer
---@field YELLOW_D integer
---@field YELLOW_C integer
---@field YELLOW_B integer
---@field YELLOW_A integer
---@field YELLOW integer
---@field GOLD_E integer
---@field GOLD_D integer
---@field GOLD_C integer
---@field GOLD_B integer
---@field GOLD_A integer
---@field GOLD integer
---@field RED_E integer
---@field RED_D integer
---@field RED_C integer
---@field RED_B integer
---@field RED_A integer
---@field RED integer
---@field MAROON_E integer
---@field MAROON_D integer
---@field MAROON_C integer
---@field MAROON_B integer
---@field MAROON_A integer
---@field MAROON integer
---@field PURPLE_E integer
---@field PURPLE_D integer
---@field PURPLE_C integer
---@field PURPLE_B integer
---@field PURPLE_A integer
---@field PURPLE integer
---@field GREY_E integer
---@field GREY_D integer
---@field GREY_C integer
---@field GREY_B integer
---@field GREY_A integer
---@field GREY integer
---@field GRAY_E integer
---@field GRAY_D integer
---@field GRAY_C integer
---@field GRAY_B integer
---@field GRAY_A integer
---@field GRAY integer
---@field WHITE integer
---@field BLACK integer
---@field GREY_BROWN integer
---@field GRAY_BROWN integer
---@field DARK_BROWN integer
---@field LIGHT_BROWN integer
---@field PINK integer
---@field LIGHT_PINK integer
---@field GREEN_SCREEN integer
---@field ORANGE integer
---@field PURE_RED integer
---@field PURE_GREEN integer
---@field PURE_BLUE integer
local m = {}

---@param x? number
---@param y? number
---@param z? number
---@return manim.Vec
function m.vec(x, y, z) end
---@param p manim.Point|number
---@return manim.Vec
function m.tovec(p) end
---@param a manim.Point
---@param b manim.Point
---@return number
function m.dot(a, b) end
---@param a manim.Point
---@param b manim.Point
---@return manim.Vec
function m.cross(a, b) end
---@param a manim.Point
---@return number
function m.norm(a) end
---@param a manim.Point
---@return manim.Vec
function m.normalize(a) end
---@param c manim.Color
---@return number[] rgb Components 0 to 1.
function m.rgb(c) end
---@param a manim.Color
---@param b manim.Color
---@param alpha number
---@return integer
function m.interpolate_color(a, b, alpha) end
---@param colors manim.Color[]
---@param n integer
---@return integer[]
function m.color_gradient(colors, n) end
---@param matrix number[][]|Matrix
---@return number[][]
function m.matrix3(matrix) end
---@param v number
---@param places? integer
---@return string
function m.format_number(v, places) end
---`v` as Python's str() printed it in manim's matrices: at most 12
---significant digits, `0.5` (not `0.50`); `float` keeps `.0` on whole numbers.
---@param v number
---@param float? boolean
---@return string
function m.py_str(v, float) end

---@type manim.RateFunc
function m.linear(t) end
---@type manim.RateFunc
function m.smooth(t) end
---@type manim.RateFunc
function m.rush_into(t) end
---@type manim.RateFunc
function m.rush_from(t) end
---@type manim.RateFunc
function m.slow_into(t) end
---@type manim.RateFunc
function m.double_smooth(t) end
---@type manim.RateFunc
function m.there_and_back(t) end
---@param t number
---@param pause_ratio? number
---@return number
function m.there_and_back_with_pause(t, pause_ratio) end
---@param t number
---@param wiggles? number
---@return number
function m.wiggle(t, wiggles) end
---@param f manim.RateFunc
---@param a? number
---@param b? number
---@return manim.RateFunc
function m.squish_rate_func(f, a, b) end
---@type manim.RateFunc
function m.lingering(t) end
---@param t number
---@param half_life? number
---@return number
function m.exponential_decay(t, half_life) end

---Options of scenes. The frame (`frame_width` 14.22 by `frame_height` 8)
---is what `to_edge` and fixed-in-frame mobjects place against. `fit =
---'contain'` keeps the whole frame in sight on any canvas shape, `'height'`
---frames its height only; 2D scenes contain unless the script frames the
---camera itself (`set_camera_orientation`, `move_camera` or its own
---`t.camera`).
---@class manim.SceneOpts
---@field background? manim.Color|false
---@field title? string
---@field description? string What the scene shows, for screen readers and embeds (`t.description`).
---@field frame_width? number
---@field frame_height? number
---@field fit? 'contain'|'height'

---@param opts? manim.SceneOpts
---@return manim.Scene
function m.Scene(opts) end
---@param opts? manim.SceneOpts
---@return manim.Scene
function m.ThreeDScene(opts) end
---A scene set up as manim's LinearTransformationScene.
---@param opts? manim.SceneOpts|manim.LinearTransformationOpts
---@return manim.LinearTransformationScene
function m.LinearTransformationScene(opts) end
---The mean angle a matrix (rows first) turns i-hat and j-hat by: manim's
---default `path_arc` for applied matrices.
---@param matrix number[][]
---@return number
function m.net_rotation(matrix) end
---The inverse of a transposed 2x2 matrix, transposed (`inv(t.T).T`).
---@param t_matrix number[][]
---@return number[][]
function m.inverse_transpose(t_matrix) end
---@param opts? manim.ZoomedSceneOpts
---@return manim.ZoomedScene
function m.ZoomedScene(opts) end

---@param ... manim.Mobject
---@return manim.Mobject
function m.VGroup(...) end
---@param ... manim.Mobject
---@return manim.Mobject
function m.Group(...) end
---@param points manim.Point[]
---@param opts? manim.StyleOpts|{ closed?: boolean }
---@return manim.Mobject
function m.VMobject(points, opts) end
---@param point? manim.Point
---@return manim.Mobject
function m.VectorizedPoint(point) end
---@param point? manim.Point
---@param opts? { radius?: number, color?: manim.Color, fill_opacity?: number }
---@return manim.Mobject
function m.Dot(point, opts) end
---@param point? manim.Point
---@param opts? { radius?: number, color?: manim.Color }
---@return manim.Mobject
function m.SmallDot(point, opts) end
---@param start? manim.Point
---@param end_? manim.Point
---@param opts? manim.StyleOpts|{ buff?: number }
---@return manim.Mobject
function m.Line(start, end_, opts) end
---@param start? manim.Point
---@param end_? manim.Point
---@param opts? manim.StyleOpts|{ buff?: number, dash_length?: number }
---@return manim.Mobject
function m.DashedLine(start, end_, opts) end
---@param start? manim.Point
---@param end_? manim.Point
---@param opts? { buff?: number, color?: manim.Color, stroke_width?: number, opacity?: number, tip_length?: number, max_tip_length_to_length_ratio?: number }
---@return manim.Mobject
function m.Arrow(start, end_, opts) end
---An arrow from the origin (or `opts.start`) to `direction`.
---@param direction? manim.Point
---@param opts? { start?: manim.Point, color?: manim.Color, stroke_width?: number, tip_length?: number }
---@return manim.Mobject
function m.Vector(direction, opts) end
---@param start manim.Point
---@param end_ manim.Point
---@return manim.Mobject
function m.DoubleArrow(start, end_) end
---@param opts? manim.StyleOpts|{ radius?: number, angle?: number, start_angle?: number, arc_center?: manim.Point }
---@return manim.Mobject
function m.Arc(opts) end
---An arc from `start` to `end_` turning through `opts.angle` (PI / 2; positive is
---counterclockwise, so LEFT -> RIGHT bulges down, as in manim).
---@param start manim.Point
---@param end_ manim.Point
---@param opts? manim.StyleOpts|{ angle?: number, num_components?: integer }
---@return manim.Mobject
function m.ArcBetweenPoints(start, end_, opts) end
---An arc with an arrow tip at `end_`: a group with fields `arc` and `tip`.
---`buff` (0) shortens both ends along the arc (manim's `Arrow(path_arc = a)`
---is `{ angle = a, buff = 0.25 }`); mobject ends meet their boxes.
---@param start manim.Point|manim.Mobject
---@param end_ manim.Point|manim.Mobject
---@param opts? manim.StyleOpts|{ angle?: number, path_arc?: number, buff?: number, tip_length?: number }
---@return manim.Mobject
function m.CurvedArrow(start, end_, opts) end
---A curved arrow with tips at both ends: fields `arc` and `tips`.
---@param start manim.Point|manim.Mobject
---@param end_ manim.Point|manim.Mobject
---@param opts? manim.StyleOpts|{ angle?: number, path_arc?: number, buff?: number, tip_length?: number }
---@return manim.Mobject
function m.CurvedDoubleArrow(start, end_, opts) end
---@param opts? manim.StyleOpts|{ radius?: number, arc_center?: manim.Point }
---@return manim.Mobject
function m.Circle(opts) end
---@param opts? manim.StyleOpts|{ width?: number, height?: number }
---@return manim.Mobject
function m.Ellipse(opts) end
---@param opts? manim.StyleOpts|{ inner_radius?: number, outer_radius?: number }
---@return manim.Mobject
function m.Annulus(opts) end
---Corners, optionally followed by style options.
---@param ... manim.Point|manim.StyleOpts
---@return manim.Mobject
function m.Polygon(...) end
---A regular polygon; `m.RegularPolygon({ n = 3, ... })` (manim's keywords) works too.
---@param n integer|table
---@param opts? { radius?: number, start_angle?: number, color?: manim.Color, stroke_color?: manim.Color, stroke_width?: number, fill_color?: manim.Color, fill_opacity?: number }
---@return manim.Mobject
function m.RegularPolygon(n, opts) end
---@param opts? { radius?: number, color?: manim.Color }
---@return manim.Mobject
function m.Triangle(opts) end
---@param opts? manim.StyleOpts|{ width?: number, height?: number }
---@return manim.Mobject
function m.Rectangle(opts) end
---@param opts? manim.StyleOpts|{ side_length?: number }
---@return manim.Mobject
function m.Square(opts) end
---@param mob manim.Mobject
---@param opts? manim.StyleOpts|{ buff?: number }
---@return manim.Mobject
function m.SurroundingRectangle(mob, opts) end
---A dark backing drawn right under `mob`, over whatever was drawn before it.
---@param mob manim.Mobject
---@param opts? { buff?: number, fill_color?: manim.Color, fill_opacity?: number }
---@return manim.Mobject
function m.BackgroundRectangle(mob, opts) end
---@param f fun(x: number): number
---@param opts? manim.StyleOpts|{ x_range?: number[], samples?: integer }
---@return manim.Mobject
function m.FunctionGraph(f, opts) end
---@param f fun(t: number): number[]
---@param opts? manim.StyleOpts|{ t_range?: number[], samples?: integer }
---@return manim.Mobject
function m.ParametricCurve(f, opts) end
---@param f fun(t: number): number[]
---@param opts? manim.StyleOpts|{ t_range?: number[], samples?: integer }
---@return manim.Mobject
function m.ParametricFunction(f, opts) end

---Text with inline TeX between dollar signs.
---@param text string
---@param opts? { font_size?: number, color?: manim.Color, opacity?: number }
---@return manim.Mobject
function m.Text(text, opts) end
---@alias manim.TexOpts { font_size?: number, color?: manim.Color, opacity?: number, arg_separator?: string, tex_to_color_map?: table<string, manim.Color>, display?: boolean }
---Text with inline TeX (`$...$`). Several strings, a line break `\\\\` or
---`tex_to_color_map` make a group of parts, as `m.Tex`; lines are centred.
---@param ... string|manim.TexOpts
---@return manim.Mobject
function m.TexText(...) end
---TeX math. One string is one text mobject; several (or `tex_to_color_map`,
---which splits at its keys) are a group of parts laid out as the joined
---expression (`arg_separator`, a space by default): `tex[i]`,
---`get_part_by_tex`, `set_color_by_tex`, transforms between parts. Parts may
---split a group as manim's do (`'{dA', '\\over', 'dx}'`); `\\\\`, `&` and
---`\\over` at a part's top level are layout, and a part starting with `^`/`_`
---is that script. Typeset in display style, as every manim version's
---align* template does (full-size fractions, limits under sums);
---`display = false` (or `m.config.tex_display = false`) typesets inline.
---`m.TexText`'s `$...$` math stays inline, as in manim's TextMobject.
---@param ... string|manim.TexOpts
---@return manim.Mobject
function m.Tex(...) end
---@param ... string|manim.TexOpts
---@return manim.Mobject
function m.MathTex(...) end
---@class manim.MatrixOpts
---@field v_buff? number Row pitch (0.8).
---@field h_buff? number Column pitch (1.3), widened for wide entries.
---@field bracket_h_buff? number Gap between entries and brackets (MED_SMALL_BUFF).
---@field bracket_v_buff? number Bracket overhang above and below (MED_SMALL_BUFF).
---@field element_to_mobject? fun(entry: any, config: table): manim.Mobject Makes an entry (Tex).
---@field element_to_mobject_config? table Options for each entry, e.g. `{ color = m.BLUE }`.
---@field element_alignment_corner? manim.Vec Corner entries align on (DR).
---@field bracket_config? manim.StyleOpts Style of the brackets.
---@field add_background_rectangles_to_entries? boolean
---@field include_background_rectangle? boolean
---@field font_size? number Scales the whole matrix from font size 48 (port extension).
---@field numpy_floats? boolean Numbers print as `str()` of numpy's array (true): one non-integer entry makes every entry a float (`0.0`, `-1.5`, `2.0`), as manim's Matrix did through 2021; false prints each number on its own (2022+ manimgl).

---A matrix: `mob[1]` the entries, `mob[2]` the brackets.
---@class manim.Matrix: manim.Mobject
local MatrixMob = {}
---@return manim.Mobject[][]
function MatrixMob:get_mob_matrix() end
---@return manim.Mobject
function MatrixMob:get_entries() end
---@return manim.Mobject
function MatrixMob:get_brackets() end
---A group per column, each a group of its entries.
---@return manim.Mobject
function MatrixMob:get_columns() end
---A group per row, each a group of its entries.
---@return manim.Mobject
function MatrixMob:get_rows() end
---Colours column k with the k-th colour.
---@param ... manim.Color
---@return self
function MatrixMob:set_column_colors(...) end
---Colours row k with the k-th colour.
---@param ... manim.Color
---@return self
function MatrixMob:set_row_colors(...) end
---@return self
function MatrixMob:add_background_to_entries() end

---A matrix of entries (numbers or TeX strings) between brackets; a flat list
---is one column. Entries are Tex unless `element_to_mobject` says otherwise.
---@param matrix any[][]|any[]|Matrix
---@param opts? manim.MatrixOpts
---@return manim.Matrix
function m.Matrix(matrix, opts) end
---@param matrix integer[][]|integer[]
---@param opts? manim.MatrixOpts
---@return manim.Matrix
function m.IntegerMatrix(matrix, opts) end
---Entries with `element_to_mobject_config.num_decimal_places` (1) decimals.
---@param matrix number[][]|number[]
---@param opts? manim.MatrixOpts
---@return manim.Matrix
function m.DecimalMatrix(matrix, opts) end
---@param matrix manim.Mobject[][]|manim.Mobject[]
---@param opts? manim.MatrixOpts
---@return manim.Matrix
function m.MobjectMatrix(matrix, opts) end
---@param value number
---@param opts? { num_decimal_places?: integer, include_sign?: boolean, font_size?: number, color?: manim.Color }
---@return manim.Mobject
function m.DecimalNumber(value, opts) end
---@param value integer
---@param opts? { font_size?: number, color?: manim.Color }
---@return manim.Mobject
function m.Integer(value, opts) end
---@param mob manim.Mobject
---@param direction? manim.Point `m.DOWN` by default.
---@param opts? manim.StyleOpts
---@return manim.Brace
function m.Brace(mob, direction, opts) end
---@param value? number
---@return manim.Mobject
function m.ValueTracker(value) end
---A tracker following the scene parameter `name` (`t.params`): `get_value()`
---answers `pipeline.params[name]`, so `m.always_redraw` builders follow the
---page's control. `default` stands in at chunk level, before the
---parameters have values.
---@param name string
---@param default? number|boolean|string
---@return manim.Mobject
function m.Parameter(name, default) end
---A mobject rebuilt by `f` whenever it is drawn; queries inside `f`
---(`get_center`, `get_value`, ...) answer for the time drawn. Its bounds
---(for `next_to`, `get_center`, ...) are those of what `f` builds.
---@param f fun(): manim.Mobject
---@return manim.Mobject
function m.always_redraw(f) end

---@class manim.AxisOpts
---@field include_tip? boolean
---@field include_numbers? boolean
---@field color? manim.Color
---@field stroke_width? number
---@field tick_size? number
---@field font_size? number

---@param opts? { x_range?: number[], length?: number, unit_size?: number, color?: manim.Color, stroke_width?: number, include_ticks?: boolean, tick_size?: number, include_tip?: boolean, include_numbers?: boolean, leftmost_tick?: number }
---@return manim.NumberLine
function m.NumberLine(opts) end
---A number line from 0 to 1 with ticks every `tick_frequency` (0.1).
---@param opts? { unit_size?: number, color?: manim.Color, tick_frequency?: number, tick_size?: number, stroke_width?: number }
---@return manim.NumberLine
function m.UnitInterval(opts) end
---@param opts? { x_range?: number[], y_range?: number[], x_length?: number, y_length?: number, axis_config?: manim.AxisOpts, x_axis_config?: manim.AxisOpts, y_axis_config?: manim.AxisOpts, include_numbers?: boolean }
---@return manim.Axes
function m.Axes(opts) end
---@param opts? { x_range?: number[], y_range?: number[], x_length?: number, y_length?: number, axis_config?: manim.AxisOpts, background_line_style?: { stroke_color?: manim.Color, stroke_width?: number, stroke_opacity?: number }, faded_line_ratio?: integer }
---@return manim.NumberPlane
function m.NumberPlane(opts) end
---A number plane for complex numbers: `n2p(x, y)` and `p2n(p)` (returns
---x, y); `add_coordinate_labels` labels the vertical axis i, 2i, -i, ...
---@param opts? { x_range?: number[], y_range?: number[], x_length?: number, y_length?: number, width?: number, height?: number, background_line_style?: { stroke_color?: manim.Color, stroke_width?: number, stroke_opacity?: number }, faded_line_ratio?: integer }
---@return manim.ComplexPlane
function m.ComplexPlane(opts) end
---@class manim.ComplexPlane: manim.NumberPlane
local ComplexPlane = {}
---The complex number at point `p`, as its real and imaginary parts.
---@param p manim.Point
---@return number, number
function ComplexPlane:p2n(p) end
---Labels the real axis with numbers and the imaginary one with multiples of i.
---@param x_values? number[]
---@param y_values? number[]
---@param opts? { font_size?: number, buff?: number }
---@return manim.Mobject
function ComplexPlane:add_coordinate_labels(x_values, y_values, opts) end
---Level curves `f(x, y) = level` by marching squares: a group of paths,
---one per curve, each with its `level`.
---@param f fun(x: number, y: number): number
---@param levels number[]
---@param opts? manim.ContourOpts
---@return manim.Mobject
function m.Contours(f, levels, opts) end
---x, y and z axes, z up. An axis tip seen end-on (the z tip looking
---straight down) fades out instead of showing as a blob.
---@param opts? { x_range?: number[], y_range?: number[], z_range?: number[], x_length?: number, y_length?: number, z_length?: number, axis_config?: manim.AxisOpts }
---@return manim.Axes
function m.ThreeDAxes(opts) end
---@param f fun(u: number, v: number): number[]
---@param opts? { u_range?: number[], v_range?: number[], resolution?: integer|integer[], color?: manim.Color, fill_color?: manim.Color, opacity?: number, fill_opacity?: number }
---@return manim.Mobject
function m.Surface(f, opts) end
---@param f fun(u: number, v: number): number[]
---@param opts? { u_range?: number[], v_range?: number[], resolution?: integer|integer[], color?: manim.Color, opacity?: number }
---@return manim.Mobject
function m.ParametricSurface(f, opts) end
---@param opts? { radius?: number, center?: manim.Point, resolution?: integer[], color?: manim.Color, opacity?: number }
---@return manim.Mobject
function m.Sphere(opts) end
---A torus around the z axis (manimgl's Torus): `r1` (3) from the axis to
---the tube's centre, tube radius `r2` (1); u runs around the axis, v around
---the tube from its inner equator.
---@param opts? { r1?: number, r2?: number, u_range?: number[], v_range?: number[], center?: manim.Point, resolution?: integer|integer[], color?: manim.Color, opacity?: number, fill_opacity?: number }
---@return manim.Mobject
function m.Torus(opts) end
---The u- and v-lines of every surface in `surface`'s family (manimgl's
---SurfaceMesh): `resolution` { 21, 11 } lines (a number sets both) at evenly
---spread, interpolated grid indices, the constant-u ones first, nudged
---`normal_nudge` (0.01) along the normal. `stroke_color` GREY_A.
---@param surface manim.Mobject
---@param opts? { resolution?: integer|integer[], normal_nudge?: number, stroke_color?: manim.Color, color?: manim.Color, stroke_width?: number, stroke_opacity?: number }
---@return manim.Mobject
function m.SurfaceMesh(surface, opts) end
---|F(s)| as a surface over the complex plane `plane`, coloured by the phase
---of F(s) (the 2025 Laplace videos' get_complex_graph): `func(x, y)` returns
---F(x + iy)'s real and imaginary parts. A Group of the surface (`[1]`,
---`.graph`) and its SurfaceMesh (`[2]`, `.mesh`). `min_real` cuts the domain,
---`max_height` (6) softly caps poles, `z_scale` stretches heights.
---@param plane manim.Mobject
---@param func fun(x: number, y: number): number, number
---@param opts? { min_real?: number, pole_buff?: number, color_by_phase?: boolean, opacity?: number, resolution?: integer|integer[], saturation?: number, luminance?: number, mesh_resolution?: integer|integer[]|false, mesh_stroke_style?: { color?: manim.Color, width?: number, opacity?: number }, max_height?: number|false, z_scale?: number, x_range?: number[], y_range?: number[], color?: manim.Color }
---@return manim.Mobject
function m.get_complex_graph(plane, func, opts) end
---The colour of `re + i im` by its phase (hue = angle / tau), saturation and
---luminance 0.5 by default.
---@param re number
---@param im number
---@param sat? number
---@param lum? number
---@return number[]
function m.z_to_color(re, im, sat, lum) end
---HSL (each 0..1) to an `{ r, g, b }` colour.
---@param h number
---@param s number
---@param l number
---@return number[]
function m.hsl_to_rgb(h, s, l) end
---A vector from the origin to `func(t)` while its tip draws the curve
---(2015 KA playground's VectorDraw), t from `t_min` (0) to `t_max` (10) over
---`run_time` (7). The vector and curve stay drawn afterwards.
---@param func fun(t: number): number[]
---@param opts? { t_min?: number, t_max?: number, run_time?: number, rate_func?: fun(t: number): number, vector_color?: manim.Color, line_color?: manim.Color, stroke_width?: number, samples?: integer }
---@return manim.Animation
function m.VectorDraw(func, opts) end
---@param start manim.Point
---@param end_ manim.Point
---A tube arrow with a cone tip. Its tip and shaft (`stroke_width` 1 is
---0.01 units) are world-sized and zoom with the scene, as in manim.
---@param opts? { color?: manim.Color, stroke_width?: number, tip_length?: number }
---@return manim.Mobject
function m.Arrow3D(start, end_, opts) end
---@param start manim.Point
---@param end_ manim.Point
---@param opts? manim.StyleOpts
---@return manim.Mobject
function m.Line3D(start, end_, opts) end

---@param mob manim.Mobject
---@param target manim.Mobject
---@param opts? manim.AnimationOpts
---@return manim.Animation
function m.Transform(mob, target, opts) end
---@param mob manim.Mobject
---@param target manim.Mobject
---@param opts? manim.AnimationOpts
---@return manim.Animation
function m.ReplacementTransform(mob, target, opts) end
---@param mob manim.Mobject
---@param target manim.Mobject
---@param opts? manim.AnimationOpts
---@return manim.Animation
function m.TransformFromCopy(mob, target, opts) end
---@param mob manim.Mobject
---@param target manim.Mobject
---@param opts? manim.AnimationOpts
---@return manim.Animation
function m.FadeTransform(mob, target, opts) end
---@param mob manim.Mobject
---@param target manim.Mobject
---@param opts? manim.AnimationOpts
---@return manim.Animation
function m.TransformMatchingTex(mob, target, opts) end
---@param mob manim.Mobject
---@param opts? manim.AnimationOpts
---@return manim.Animation
function m.MoveToTarget(mob, opts) end
---@param mob manim.Mobject
---@param opts? manim.AnimationOpts
---@return manim.Animation
function m.Restore(mob, opts) end
---Transform to a copy changed by `f(copy)`.
---@param mob manim.Mobject
---@param f fun(copy: manim.Mobject)
---@param opts? manim.AnimationOpts
---@return manim.Animation
function m.ApplyMethod(mob, f, opts) end
---@param matrix number[][]|Matrix
---@param mob manim.Mobject
---@param opts? manim.AnimationOpts|{ about_point?: manim.Point }
---@return manim.Animation
function m.ApplyMatrix(matrix, mob, opts) end
---@param f fun(copy: manim.Mobject): manim.Mobject?
---@param mob manim.Mobject
---@param opts? manim.AnimationOpts
---@return manim.Animation
function m.ApplyFunction(f, mob, opts) end
---@param f fun(p: manim.Vec): manim.Point
---@param mob manim.Mobject
---@param opts? manim.AnimationOpts
---@return manim.Animation
function m.ApplyPointwiseFunction(f, mob, opts) end
---@param f fun(x: number, y: number): number, number
---@param mob manim.Mobject
---@param opts? manim.AnimationOpts
---@return manim.Animation
function m.ApplyComplexFunction(f, mob, opts) end
---Rotates along arcs.
---@param mob manim.Mobject
---@param angle number
---@param opts? manim.AnimationOpts|{ axis?: manim.Point, about_point?: manim.Point }
---@return manim.Animation
function m.Rotate(mob, angle, opts) end
---@param mob manim.Mobject
---@param opts? manim.AnimationOpts
---@return manim.Animation
function m.Create(mob, opts) end
---@param mob manim.Mobject
---@param opts? manim.AnimationOpts
---@return manim.Animation
function m.ShowCreation(mob, opts) end
---@param mob manim.Mobject
---@param opts? manim.AnimationOpts
---@return manim.Animation
function m.Uncreate(mob, opts) end
---@param mob manim.Mobject
---@param opts? manim.AnimationOpts
---@return manim.Animation
function m.Write(mob, opts) end
---@param mob manim.Mobject
---@param opts? manim.AnimationOpts
---@return manim.Animation
function m.Unwrite(mob, opts) end
---@param mob manim.Mobject
---@param opts? manim.AnimationOpts
---@return manim.Animation
function m.DrawBorderThenFill(mob, opts) end
---@param mob manim.Mobject
---@param opts? manim.AnimationOpts|{ shift?: manim.Point, scale?: number }
---@return manim.Animation
function m.FadeIn(mob, opts) end
---@param mob manim.Mobject
---@param opts? manim.AnimationOpts|{ shift?: manim.Point, scale?: number }
---@return manim.Animation
function m.FadeOut(mob, opts) end
---@param mob manim.Mobject
---@param opts? manim.AnimationOpts
---@return manim.Animation
function m.FadeInFromDown(mob, opts) end
---@param mob manim.Mobject
---@param direction? manim.Point
---@param opts? manim.AnimationOpts
---@return manim.Animation
function m.FadeOutAndShift(mob, direction, opts) end
---@param mob manim.Mobject
---@param point? manim.Point
---@param opts? manim.AnimationOpts
---@return manim.Animation
function m.GrowFromPoint(mob, point, opts) end
---@param mob manim.Mobject
---@param opts? manim.AnimationOpts
---@return manim.Animation
function m.GrowFromCenter(mob, opts) end
---@param mob manim.Mobject
---@param edge manim.Point
---@param opts? manim.AnimationOpts
---@return manim.Animation
function m.GrowFromEdge(mob, edge, opts) end
---@param arrow manim.Mobject
---@param opts? manim.AnimationOpts
---@return manim.Animation
function m.GrowArrow(arrow, opts) end
---@param mob manim.Mobject
---@param opts? manim.AnimationOpts
---@return manim.Animation
function m.SpinInFromNothing(mob, opts) end
---@param mob manim.Mobject
---@param opts? manim.AnimationOpts|{ color?: manim.Color, scale_factor?: number }
---@return manim.Animation
function m.Indicate(mob, opts) end
---@param point manim.Point|manim.Mobject
---@param opts? manim.AnimationOpts|{ color?: manim.Color, num_lines?: integer, flash_radius?: number, line_length?: number }
---@return manim.Animation
function m.Flash(point, opts) end
---Calls `f` on a fresh copy of `mob` every frame.
---@param mob manim.Mobject
---@param f fun(copy: manim.Mobject)
---@param opts? manim.AnimationOpts
---@return manim.Animation
function m.UpdateFromFunc(mob, f, opts) end
---@param mob manim.Mobject
---@param f fun(copy: manim.Mobject, alpha: number)
---@param opts? manim.AnimationOpts
---@return manim.Animation
function m.UpdateFromAlphaFunc(mob, f, opts) end
---@param tracker manim.Mobject
---@param value number
---@param opts? manim.AnimationOpts
---@return manim.Animation
function m.ChangeValue(tracker, value, opts) end
---Animations together; a trailing table holds options (`lag_ratio`).
---@param ... manim.Animation|manim.AnimationOpts
---@return manim.Animation
function m.AnimationGroup(...) end
---@param ... manim.Animation|manim.AnimationOpts
---@return manim.Animation
function m.LaggedStart(...) end
---@param anim fun(mob: manim.Mobject, opts?: manim.AnimationOpts): manim.Animation
---@param group manim.Mobject
---@param opts? manim.AnimationOpts|{ sub_run_time?: number }
---@return manim.Animation
function m.LaggedStartMap(anim, group, opts) end
---@param ... manim.Animation|manim.AnimationOpts
---@return manim.Animation
function m.Succession(...) end
---@param run_time? number
---@return manim.Animation
function m.Wait(run_time) end

---Axes as GraphScene's `setup_axes()` builds them from its CONFIG (`x_min`,
---`x_max`, `x_axis_width`, `x_tick_frequency`, `x_labeled_nums`,
---`x_axis_label`, the same for y with `y_axis_height`, `axes_color`,
---`graph_origin`, `exclude_zero_label`, `x_leftmost_tick`, `y_bottom_tick`).
---@param config? table
---@return manim.Axes
function m.GraphAxes(config) end
---Moves every point by `f(x, y, z, t)` as `t` runs from 0 to 1.
---@param f fun(x: number, y: number, z: number, t: number): number, number, number
---@param mob manim.Mobject
---@param opts? manim.AnimationOpts
---@return manim.Animation
function m.Homotopy(f, mob, opts) end
---A pulse running left to right through the mobject.
---@param mob manim.Mobject
---@param opts? { direction?: manim.Point, amplitude?: number, run_time?: number }
---@return manim.Animation
function m.ApplyWave(mob, opts) end

---A pi creature (3b1b's character): a pi whose moods (`change_mode`) draw
---their pose, eyelids and mouth, with eyes that look at things and blink.
---@class manim.PiCreature: manim.Mobject
---@field body manim.Mobject
---@field mouth manim.Mobject
---@field eyes manim.Mobject Two eyes, each with `iris` and `pupil`.
---@field pupils manim.Mobject A fresh group of both pupils.
---@field mode string
---@field bubble? manim.Mobject
local PiCreature = {}
---@param mode string 'plain', 'pondering', 'thinking', 'confused', 'happy', 'hooray', 'raise_right_hand', 'raise_left_hand', 'sassy', 'erm', 'angry', 'hesitant', 'tease', 'guilty', 'speaking', 'maybe', 'tired', 'surprised', 'horrified', 'shruggie', 'pleading', 'sad', 'well', 'dejected', 'concentrating', 'concerned_musician'; others draw 'plain'.
---@return self
function PiCreature:change_mode(mode) end
---@return string
function PiCreature:get_mode() end
---@param target manim.Point|manim.Mobject
---@return self
function PiCreature:look_at(target) end
---@param direction manim.Point
---@return self
function PiCreature:look(direction) end
---@return manim.Vec
function PiCreature:get_looking_direction() end
---@return manim.Vec
function PiCreature:get_look_at_spot() end
---@param other manim.PiCreature
---@return self
function PiCreature:make_eye_contact(other) end
---Closes the eyes onto their bottom edge (`m.Blink` animates it).
---@return self
function PiCreature:blink() end
---@return boolean
function PiCreature:is_flipped() end
---@param mode string
---@param target? manim.Point|manim.Mobject
---@return self
function PiCreature:change(mode, target) end
---@param content string|manim.Mobject
---@param opts? { kind?: 'speech'|'thought', fill_opacity?: number }
---@return manim.Mobject
function PiCreature:get_bubble(content, opts) end
---@param opts? { color?: manim.Color, height?: number, flip?: boolean, flip_at_start?: boolean, mode?: string, start_corner?: manim.Point }
---@return manim.PiCreature
function m.PiCreature(opts) end
---@param opts? { color?: manim.Color, height?: number, flip?: boolean, mode?: string }
---@return manim.PiCreature
function m.Randolph(opts) end
---@param opts? { color?: manim.Color, height?: number, flip?: boolean, mode?: string }
---@return manim.PiCreature
function m.Mortimer(opts) end
---@param creature manim.PiCreature
---@param opts? { run_time?: number, rate_func?: fun(t: number): number }
---@return manim.Animation
function m.Blink(creature, opts) end
---A speech bubble around `content`, its tail at `opts.at`; `kind = 'thought'`
---draws a cloud with puffs leading to the tail instead.
---@param content string|manim.Mobject
---@param opts? { at?: manim.Point, direction?: manim.Point, fill_opacity?: number, kind?: 'speech'|'thought' }
---@return manim.Mobject
function m.SpeechBubble(content, opts) end
---A thought bubble (a cloud and puffs) around `content`: `m.SpeechBubble`
---with `kind = 'thought'`.
---@param content string|manim.Mobject
---@param opts? { at?: manim.Point, direction?: manim.Point, fill_opacity?: number }
---@return manim.Mobject
function m.ThoughtBubble(content, opts) end
---A lone creature says `content` (manim's PiCreatureSays): its bubble grows
---and the words are written over `run_time` (1.5); the bubble is kept in
---`creature.bubble`.
---@param creature manim.PiCreature
---@param content string|manim.Mobject
---@param opts? { target_mode?: string, look_at?: manim.Point|manim.Mobject, kind?: 'speech'|'thought', fill_opacity?: number, run_time?: number }
---@return manim.Animation
function m.PiCreatureSays(creature, content, opts) end
m.PiCreatureBubbleIntroduction = m.PiCreatureSays
---Takes `creature.bubble` away over `run_time` (1); only waits without one.
---@param creature manim.PiCreature
---@param opts? { target_mode?: string, look_at?: manim.Point|manim.Mobject, run_time?: number }
---@return manim.Animation
function m.RemovePiCreatureBubble(creature, opts) end
---A titled card standing in for an image (a portrait, a photo) the port cannot show.
---@param title string Underscores show as spaces.
---@param opts? { height?: number, aspect?: number, caption?: string, color?: manim.Color }
---@return manim.Mobject
function m.ImageMobject(title, opts) end
---A laptop seen from the front; `laptop.screen` is its display.
---@param opts? { width?: number, body_color?: manim.Color, screen_color?: manim.Color }
---@return manim.Mobject
function m.Laptop(opts) end
---A box of `dimensions = { width, height, depth }` ({ 3, 2, 1 }): six square
---faces, back to front, shaded by the way they face.
---@param opts? { dimensions?: number[], fill_color?: manim.Color, color?: manim.Color, fill_opacity?: number, stroke_color?: manim.Color, stroke_width?: number }
---@return manim.Mobject
function m.Prism(opts) end
---A surface `func(u, v)` cut into `resolution` ({ 12, 24 }) quad faces over
---`u_range` and `v_range`, each a filled polygon submobject (2018 manim's
---ParametricSurface): corners (u1, v1), (u2, v1), (u2, v2), (u1, v2); faces
---carry `u_index`, `v_index`, `u1`, `u2`, `v1`, `v2` and are shaded in 3D.
---@param func fun(u: number, v: number): number[]
---@param opts? { u_range?: number[], v_range?: number[], resolution?: number|number[], checkerboard_colors?: manim.Color[]|false, fill_color?: manim.Color, fill_opacity?: number, stroke_color?: manim.Color, stroke_width?: number, shade_in_3d?: boolean }
---@return manim.Mobject
function m.FacetedSurface(func, opts) end
---A sphere of quad faces (2018 manim's Sphere): u the polar angle from +z,
---v the azimuth; `radius` (1), `center`, and `m.FacetedSurface`'s options.
---@param opts? { radius?: number, center?: manim.Vec, resolution?: number|number[], checkerboard_colors?: manim.Color[]|false, fill_color?: manim.Color, fill_opacity?: number, stroke_color?: manim.Color, stroke_width?: number, shade_in_3d?: boolean }
---@return manim.Mobject
function m.FacetedSphere(opts) end
---A cube of side `side_length` (2), as `m.Prism`.
---@param opts? { side_length?: number, fill_color?: manim.Color, fill_opacity?: number, stroke_color?: manim.Color, stroke_width?: number }
---@return manim.Mobject
function m.Cube(opts) end
---The side of a cylinder of `radius` (1) and `height` (2) about the z axis,
---centred at the origin.
---@param opts? { radius?: number, height?: number, color?: manim.Color, opacity?: number, resolution?: integer[] }
---@return manim.Mobject
function m.Cylinder(opts) end
---TeacherStudentsScene's staging inside a scene.
---@class manim.TeacherStudents
---@field teacher manim.PiCreature
---@field students manim.Mobject
local TeacherStudents = {}
---@return self
function TeacherStudents:enter(run_time) end
---@return self
function TeacherStudents:exit(run_time) end
---@param content string|manim.Mobject
---@param opts? { target_mode?: string, run_time?: number, added_anims?: manim.Animation[] }
---@return manim.Mobject
function TeacherStudents:teacher_says(content, opts) end
---@param content string|manim.Mobject
---@param opts? { index?: integer, target_mode?: string, run_time?: number, added_anims?: manim.Animation[] }
---@return manim.Mobject
function TeacherStudents:student_says(content, opts) end
---@return self
function TeacherStudents:remove_bubbles(run_time) end
---@param target manim.Point|manim.Mobject
---@param opts? { who?: manim.PiCreature[], run_time?: number, added_anims?: manim.Animation[] }
---@return self
function TeacherStudents:look_at(target, opts) end
---Each student takes its mood (nil keeps it) and looks at `opts.look_at` (the teacher's eyes; false keeps the eyes).
---@param modes (string|nil)[]
---@param opts? { look_at?: manim.Point|manim.Mobject|false, run_time?: number, added_anims?: manim.Animation[] }
---@return self
function TeacherStudents:play_student_changes(modes, opts) end
---@param creature? manim.PiCreature
---@return self
function TeacherStudents:blink(creature) end
---@return manim.PiCreature
function TeacherStudents:get_teacher() end
---@return manim.PiCreature[]
function TeacherStudents:get_students() end
---@return manim.Mobject
function TeacherStudents:get_pi_creatures() end
---@param scene manim.Scene
---@param opts? { height?: number, student_colors?: manim.Color[], teacher_color?: manim.Color, student_scale_factor?: number, background_color?: manim.Color|false }
---@return manim.TeacherStudents
function m.TeacherStudents(scene, opts) end
---Where the teacher holds things up: above the teacher's upper left.
---@return manim.Point
function TeacherStudents:get_hold_up_spot() end
---The 16:9 screen in the upper left the creatures look at (not added).
---@return manim.Mobject
function TeacherStudents:get_screen() end
---The teacher holds `mob` up over their hand (it rises into place).
---@param mob manim.Mobject
---@param opts? { target_mode?: string, run_time?: number, added_anims?: manim.Animation[] }
---@return manim.Mobject
function TeacherStudents:teacher_holds_up(mob, opts) end
---Text at the top edge with a rule under it (`title.words`, `title.underline`); options last.
---@param ... string|{ include_underline?: boolean, underline_width?: number, underline_buff?: number, match_underline_width_to_text?: boolean, scale_factor?: number, underline_color?: manim.Color }
---@return manim.Mobject
function m.Title(...) end
---Draws each leaf along its path, then erases it from the start, and removes the mobject (2 s).
---@param mob manim.Mobject
---@param opts? manim.AnimationOpts
---@return manim.Animation
function m.ShowCreationThenDestruction(mob, opts) end
---A window `time_width` (0.1) of each leaf's path passes along it; removes the mobject.
---@param mob manim.Mobject
---@param opts? manim.AnimationOpts|{ time_width?: number }
---@return manim.Animation
function m.ShowPassingFlash(mob, opts) end
---Fades in without moving, `always_redraw` members included (manim's VFadeIn).
---@param mob manim.Mobject
---@param opts? manim.AnimationOpts
---@return manim.Animation
function m.VFadeIn(mob, opts) end
---Fades out without moving and removes the mobject, `always_redraw` members included.
---@param mob manim.Mobject
---@param opts? manim.AnimationOpts
---@return manim.Animation
function m.VFadeOut(mob, opts) end
---Fades in and back out (there_and_back), then removes the mobject.
---@param mob manim.Mobject
---@param opts? manim.AnimationOpts
---@return manim.Animation
function m.VFadeInThenOut(mob, opts) end
---manim's VShowPassingFlash (the same as ShowPassingFlash).
---@param mob manim.Mobject
---@param opts? manim.AnimationOpts|{ time_width?: number }
---@return manim.Animation
function m.VShowPassingFlash(mob, opts) end
---A flash passing once around a surrounding rectangle (YELLOW, 1 s).
---@param mob manim.Mobject
---@param opts? manim.AnimationOpts|{ buff?: number, color?: manim.Color, stroke_width?: number, time_width?: number }
---@return manim.Animation
function m.FlashAround(mob, opts) end
---A flash passing along a line under the mobject (YELLOW, 1 s).
---@param mob manim.Mobject
---@param opts? manim.AnimationOpts|{ buff?: number, color?: manim.Color, stroke_width?: number, time_width?: number }
---@return manim.Animation
function m.FlashUnder(mob, opts) end
---Draws the mobject, then fades it out and removes it (2 s).
---@param mob manim.Mobject
---@param opts? manim.AnimationOpts
---@return manim.Animation
function m.ShowCreationThenFadeOut(mob, opts) end
---An X of two red lines over the mobject's bounding box.
---@param mob manim.Mobject
---@param opts? { stroke_color?: manim.Color, color?: manim.Color, stroke_width?: number|number[] }
---@return manim.Mobject
function m.Cross(mob, opts) end
---A black veil (opacity 0.7) covering the frame `scale` (3) times over.
---@param opts? { fill_color?: manim.Color, fill_opacity?: number, scale?: number }
---@return manim.Mobject
function m.FullScreenFadeRectangle(opts) end
---Heat colours, cold to hot: BLUE, TEAL, GREEN, YELLOW, red.
---@type manim.Color[]
m.TEMPERATURE_COLORS = {}
---The colour of a temperature on a scale from `min_temp` (-1, blue) to `max_temp` (1, red).
---@param temp number
---@param min_temp? number
---@param max_temp? number
---@return manim.Color
function m.temperature_to_color(temp, min_temp, max_temp) end
---Shows the first `int_func(alpha * n)` submobjects at each moment (`int_func` math.floor).
---@param group manim.Mobject
---@param opts? manim.AnimationOpts|{ int_func?: fun(x: number): integer }
---@return manim.Animation
function m.ShowIncreasingSubsets(group, opts) end
---A copy drawn as `num_dashes` (15) dashes per path.
---@param vmob manim.Mobject
---@param opts? { num_dashes?: integer }
---@return manim.Mobject
function m.DashedVMobject(vmob, opts) end
---Draws a rectangle (YELLOW) around the mobject, then fades it out (2 s).
---@param mob manim.Mobject
---@param opts? manim.AnimationOpts|{ surrounding_rectangle_config?: { buff?: number, color?: manim.Color, stroke_color?: manim.Color, stroke_width?: number } }
---@return manim.Animation
function m.ShowCreationThenFadeAround(mob, opts) end
---The scene time of the frame being drawn (inside `always_redraw` builders), else `fallback`.
---@param fallback? number
---@return number|nil
function m.frame_time(fallback) end
---A video icon: a rounded 16:9 outline with a filled play triangle.
---@param opts? { width?: number, color?: manim.Color }
---@return manim.Mobject
function m.VideoIcon(opts) end
---@param opts? { num_videos?: integer, width?: number }
---@return manim.Mobject
function m.VideoSeries(opts) end
---@class manim.Car: manim.Mobject
---@field wheels manim.Mobject
local Car = {}
---A dashed line at the car's front, marking where it is.
---@return manim.Mobject
function Car:get_front_line() end
---@return manim.Mobject
function Car:get_tires() end
---A car seen from the side (light grey, manim's GREY_B, unless `opts.color`).
---@param opts? { length?: number, color?: manim.Color }
---@return manim.Car
function m.Car(opts) end
---@class manim.Clock: manim.Mobject
---@field circle manim.Mobject
---@field ticks manim.Mobject
---@field hour_hand manim.Mobject
---@field minute_hand manim.Mobject
---A clock face with twelve ticks and hands at 12.
---@param opts? { radius?: number, color?: manim.Color }
---@return manim.Clock
function m.Clock(opts) end
---Time passing on `clock`: the minute hand turns `hours_passed` (12) times over `run_time` (5).
---@param clock manim.Clock
---@param opts? { hours_passed?: number, run_time?: number }
---@return manim.Animation
function m.ClockPassesTime(clock, opts) end
---The 2017 sigmoid smooth: 0..1, steeper in the middle for a larger `inflection` (10).
---@param t number
---@param inflection? number
---@return number
function m.sigmoid_smooth(t, inflection) end
---@param car manim.Mobject
---@param point manim.Point
---@param opts? manim.AnimationOpts
---@return manim.Animation
function m.MoveCar(car, point, opts) end
---A 16:9 (`aspect_ratio`) outline `height` (4) tall: "a video goes here".
---@param opts? manim.StyleOpts|{ height?: number, aspect_ratio?: number }
---@return manim.Mobject
function m.ScreenRectangle(opts) end
---A rectangle covering the whole frame.
---@param opts? manim.StyleOpts
---@return manim.Mobject
function m.FullScreenRectangle(opts) end
---@class manim.Screen: manim.Mobject
---@field frame manim.Mobject The outline with its black backing.
---@field content manim.Mobject What the screen shows.
---A ScreenRectangle with what the video shows in it, not an empty frame:
---`content` (a mobject, or a function returning one, built for a 4-unit
---screen) scaled to fit inside `buff` (0.2) and centred, or else a title card
---naming the referenced video (play icon, `title`, `subtitle`).
---@param opts? manim.StyleOpts|{ height?: number, aspect_ratio?: number, content?: manim.Mobject|fun(): manim.Mobject, title?: string, subtitle?: string, buff?: number, title_color?: manim.Color, icon_color?: manim.Color }
---@return manim.Screen
function m.Screen(opts) end
---Plays 3b1b's opening quote: the quote fades in, then the author is written.
---@param scene manim.Scene
---@param config { quote: string[], quote_arg_separator?: string, highlighted_quote_terms?: table<string, manim.Color>, author: string, run_time?: number, wait?: number, font_size?: number }
---@return manim.Mobject quote
---@return manim.Mobject author
function m.play_opening_quote(scene, config) end

---A speedometer (3b1b's car scenes): an arc with ticks 0, 10, ... and a needle.
---@class manim.Speedometer: manim.Mobject
---@field arc manim.Mobject
---@field needle manim.Mobject
---@field pivot manim.Mobject
local Speedometer = {}
---The centre the needle turns about.
---@return manim.Vec
function Speedometer:get_pivot() end
---@return manim.Vec
function Speedometer:get_needle_tip() end
---@return number radians
function Speedometer:get_needle_angle() end
---@param angle number
---@return self
function Speedometer:rotate_needle(angle) end
---@param velocity number
---@return self
function Speedometer:move_needle_to_velocity(velocity) end
---@param opts? { arc_angle?: number, num_ticks?: integer, tick_length?: number, needle_width?: number, needle_height?: number, needle_color?: manim.Color }
---@return manim.Speedometer
function m.Speedometer(opts) end
---Turns the needle by `radians` about the pivot (there_and_back by default).
---@param speedometer manim.Speedometer
---@param radians number
---@param opts? manim.AnimationOpts
---@return manim.Animation
function m.RotateNeedle(speedometer, radians, opts) end
---A Tex counting up from `start_num`, `changes_per_second` times a second.
---@param num_mob manim.Mobject
---@param opts? { start_num?: integer, changes_per_second?: number, run_time?: number }
---@return manim.Animation
function m.IncrementNumber(num_mob, opts) end

m.OldTex = m.Tex
m.OldTexText = m.TexText
m.Rotating = m.Rotate

---A translucent spotlight shrinking from the whole frame onto `focus` (manim's FocusOn); the mobject is untouched.
---@param focus manim.Mobject|manim.Vec
---@param opts? { opacity?: number, color?: manim.Color, run_time?: number }
---@return manim.Animation
function m.FocusOn(focus, opts) end

m.WiggleOutThenIn = m.Indicate
m.TransformMatchingShapes = m.ReplacementTransform

---The secant slope group sliding to `target_x` and/or narrowing to `target_dx`
---along its graph, rebuilt every frame (GraphScene's
---`animate_secant_slope_group_change`; 3 s by default).
---@param group manim.Mobject A group from `Axes:get_secant_slope_group`.
---@param opts? { target_x?: number, target_dx?: number, run_time?: number, rate_func?: fun(t: number): number }
---@return manim.Animation
function m.SecantSlopeGroupChange(group, opts) end

---PiCreatureScene's staging: one pi creature that says, thinks and changes mode.
---@class manim.PiCreatureScene
---@field pi_creature manim.PiCreature
local PiCreatureScene = {}
---@param content string|manim.Mobject
---@param opts? { target_mode?: string, added_anims?: manim.Animation[], run_time?: number, kind?: 'thought' }
---@return manim.Mobject
function PiCreatureScene:say(content, opts) end
---@param content string|manim.Mobject
---@param opts? { target_mode?: string, added_anims?: manim.Animation[], run_time?: number }
---@return manim.Mobject
function PiCreatureScene:think(content, opts) end
---The bubble going (`m.RemovePiCreatureBubble`), or nil without a bubble.
---@param opts? table
---@return manim.Animation?
function PiCreatureScene:remove_bubble_animation(opts) end
---@param opts? table
---@return self
function PiCreatureScene:remove_bubble(opts) end
---A one-second play while the creature changes mood.
---@param mode string
---@param opts? { run_time?: number }
---@return self
function PiCreatureScene:change_mode(mode, opts) end
---@param target manim.Point|manim.Mobject
---@param opts? { run_time?: number }
---@return self
function PiCreatureScene:look_at(target, opts) end
---The staging for `scene`: Mortimer lower right (`use_morty`, default) or Randolph lower left.
---@param scene manim.Scene
---@param opts? { use_morty?: boolean, height?: number, color?: manim.Color }
---@return manim.PiCreatureScene
function m.PiCreatureScene(scene, opts) end

---manim's running_start: pulls back by `pull_factor` (-0.5), then runs to 1.
---@param t number
---@param pull_factor? number
---@return number
function m.running_start(t, pull_factor) end

---manim's DEFAULT_SCALAR_FIELD_COLORS: BLUE_E, GREEN, YELLOW, RED (slow to fast).
---@type manim.Color[]
m.DEFAULT_SCALAR_FIELD_COLORS = {}
---The logistic sigmoid 1 / (1 + e^-x).
---@param x number
---@return number
function m.sigmoid(x) end
---The colour of `value` along `colors` (DEFAULT_SCALAR_FIELD_COLORS) over [min_value, max_value].
---@param value number
---@param min_value number
---@param max_value number
---@param colors? manim.Color[]
---@return integer
function m.color_by_magnitude(value, min_value, max_value, colors) end

---@class manim.VectorField: manim.Mobject
---@field func fun(p: manim.Vec): manim.Point
local VectorField = {}
---The arrow the field draws at `point`, or nil where the field is zero.
---@param point manim.Point
---@return manim.Mobject?
function VectorField:get_vector(point) end
---@class manim.VectorFieldOpts
---@field x_range? number[] `{ min, max, step }` (-8, 8, 0.5)
---@field y_range? number[] `{ min, max, step }` (-4, 4, 0.5)
---@field x_min? number
---@field x_max? number
---@field y_min? number
---@field y_max? number
---@field delta_x? number
---@field delta_y? number
---@field length_func? fun(norm: number): number drawn length (0.45 sigmoid(norm))
---@field colors? manim.Color[] magnitude gradient (DEFAULT_SCALAR_FIELD_COLORS)
---@field min_magnitude? number 0
---@field max_magnitude? number 2
---@field opacity? number 1
---@field vector_config? table options for each arrow (stroke_width 3, tip_length 0.15, max_tip_length_to_length_ratio 0.35)
---@field z? number height of the grid (0; fields on the floor of a 3D scene)
---A grid of arrows of `func(point)`, scaled by `length_func` and coloured by magnitude (manim's VectorField).
---@param func fun(p: manim.Vec): manim.Point
---@param opts? manim.VectorFieldOpts
---@return manim.VectorField
function m.VectorField(func, opts) end
---The trajectory of `point` under `func` for `virtual_time`, `samples` + 1 positions as a flat xyz list.
---@param func fun(p: manim.Vec): manim.Point
---@param point manim.Point
---@param virtual_time number
---@param samples integer
---@param opts? { max_step?: number, escape?: number }
---@return number[]
function m.flow_trajectory(func, point, virtual_time, samples, opts) end
---@class manim.PhaseFlowOpts: manim.AnimationOpts
---@field virtual_time? number flow time covered (1)
---@field apply_to_centers? boolean move each leaf rigidly by its centre (ApplyToCenters)
---@field samples? integer trajectory samples (15 per run-time second)
---@field max_step? number
---@field escape? number
---Carries `mob` along the field `func` for `virtual_time` (manim's PhaseFlow; linear).
---@param func fun(p: manim.Vec): manim.Point
---@param mob manim.Mobject
---@param opts? manim.PhaseFlowOpts
---@return manim.Animation
function m.PhaseFlow(func, mob, opts) end
---`ApplyToCenters(PhaseFlow, mob, ...)`: PhaseFlow moving each leaf by its centre.
---@param func fun(p: manim.Vec): manim.Point
---@param mob manim.Mobject
---@param opts? manim.PhaseFlowOpts
---@return manim.Animation
function m.ApplyToCentersPhaseFlow(func, mob, opts) end

---@class manim.StreamLinesOpts
---@field start_points_generator? fun(cfg: table): manim.Point[]
---@field start_points_generator_config? { x_min?: number, x_max?: number, y_min?: number, y_max?: number, delta_x?: number, delta_y?: number, n_repeats?: integer, noise_factor?: number }
---@field virtual_time? number flow time per line (3)
---@field n_anchors_per_line? integer points per line (30)
---@field dt? number Euler step (0.05)
---@field cutoff_norm? number lines stop beyond this distance (15)
---@field max_step? number longest integration step (0.25)
---@field color_lines_by_magnitude? boolean (true)
---@field colors? integer[] (DEFAULT_SCALAR_FIELD_COLORS)
---@field min_magnitude? number (0.5)
---@field max_magnitude? number (1.5)
---@field color? manim.Color when not coloured by magnitude (BLUE_D)
---@field stroke_width? number (1)
---@field random_seed? integer jitter of the grid start points
---@field stroke_opacity? number (1)
---@field x_range? number[] manimgl: `{ min, max, step }` grid (-8, 8, 1)
---@field y_range? number[] manimgl: `{ min, max, step }` grid (-4, 4, 1)
---@field step_multiple? number manimgl: grid spacing in steps (0.5)
---@field noise_factor? number manimgl: start-point jitter (half a y step)
---@field arc_len? number manimgl: lines stop once this long (3)
---@field max_time_steps? integer manimgl: (200)
---@field n_samples_per_line? integer manimgl: points kept per line (10)
---@field magnitude_range? number[] manimgl: `{ min, max }`
---@field color_by_magnitude? boolean manimgl's name for color_lines_by_magnitude
---@field stroke_color? manim.Color manimgl's name for color
---@field seed? integer manimgl's name for random_seed
---Curves following `func` from a jittered grid of start points (manim's StreamLines).
---@param func fun(p: manim.Vec): manim.Point
---@param opts? manim.StreamLinesOpts
---@return manim.Mobject
function m.StreamLines(func, opts) end
---@class manim.AnimatedStreamLines: manim.Mobject
---@field opacity manim.Mobject a ValueTracker scaling the flashes' opacity
local AnimatedStreamLines = {}
---Fades the flashing in (a ChangeValue of `opacity` from 0 to 1).
---@param opts? manim.AnimationOpts
---@return manim.Animation
function AnimatedStreamLines:fade_in(opts) end
---Fades the flashing out (a ChangeValue of `opacity` to 0).
---@param opts? manim.AnimationOpts
---@return manim.Animation
function AnimatedStreamLines:fade_out(opts) end
---@class manim.AnimatedStreamLinesOpts
---@field lag_range? number random start delay per line (4)
---@field run_time? number seconds per flash (4)
---@field time_width? number flash length as a fraction of the line (0.3)
---@field line_anim_class? string 'ShowPassingFlash' | 'ShowPassingFlashWithThinningStrokeWidth'
---@field line_anim_config? { run_time?: number, time_width?: number, n_segments?: integer }
---@field thinning? boolean taper the flashes from their heads
---@field n_segments? integer tapering steps (2)
---@field warm_up? number seconds already run when added (manim's `update(3)`)
---@field start_time? number scene time the clock starts (when added)
---@field opacity? number (1)
---@field random_seed? integer
---Flashes running along every stream line again and again while the scene plays (manim's AnimatedStreamLines).
---@param stream_lines manim.Mobject
---@param opts? manim.AnimatedStreamLinesOpts
---@return manim.AnimatedStreamLines
function m.AnimatedStreamLines(stream_lines, opts) end
---A copy of `mob` turning at `rate` rad/s (20 degrees) about `about_point` from when it is added (manim's always_rotate). Add the result instead of `mob`.
---@param mob manim.Mobject
---@param opts? { rate?: number, about_point?: manim.Point, start_time?: number }
---@return manim.Mobject
function m.always_rotate(mob, opts) end
---A line under `mob`, `buff` (SMALL_BUFF) below it (manim's Underline).
---@param mob manim.Mobject
---@param opts? { buff?: number, color?: manim.Color, stroke_width?: number }
---@return manim.Mobject
function m.Underline(mob, opts) end
---Counts a DecimalNumber to `value` (manim's ChangeDecimalToValue).
---@param dec manim.Mobject
---@param value number
---@param opts? { num_decimal_places?: integer, edge?: manim.Point, run_time?: number, rate_func?: fun(t: number): number }
---@return manim.Animation
function m.ChangeDecimalToValue(dec, value, opts) end
---@class manim.Pendulum: manim.Mobject
---@field rod manim.Mobject
---@field weight manim.Mobject
---@field dashed_line manim.Mobject
---@field angle_arc manim.Mobject
---@field theta_label? manim.Mobject
---@field velocity_vector? manim.Mobject
---@field rotating_group manim.Mobject
---@field live? manim.Mobject the redrawn copy shown while swinging
---@field length number
---@field gravity number
---@field damping number
local Pendulum = {}
---Angle and angular velocity at scene time `t` (now).
---@param t? number
---@return number theta, number omega
function Pendulum:state_at(t) end
---@param t? number
---@return number
function Pendulum:get_theta(t) end
---@param t? number
---@return number
function Pendulum:get_omega(t) end
---@return manim.Vec
function Pendulum:get_fixed_point() end
---@param t? number
---@return manim.Vec
function Pendulum:get_weight_center(t) end
---@param theta number
---@return manim.Pendulum
function Pendulum:set_theta(theta) end
---@param omega number
---@return manim.Pendulum
function Pendulum:set_omega(omega) end
---Swings from the scene's current time (manim's start_swinging); `speed` scales physics time.
---@param scene manim.Scene
---@param opts? { speed?: number }
---@return manim.Pendulum
function Pendulum:start_swinging(scene, opts) end
---@param scene manim.Scene
---@return manim.Pendulum
function Pendulum:end_swinging(scene) end
---Drives the angle (and with `omega_tracker` the velocity vector) by trackers; anything with `get_value` works.
---@param scene manim.Scene
---@param tracker manim.Mobject|{ get_value: fun(self): number }
---@param omega_tracker? manim.Mobject|{ get_value: fun(self): number }
---@param opts? { offset?: fun(): manim.Vec }
---@return manim.Pendulum
function Pendulum:follow(scene, tracker, omega_tracker, opts) end
---Ends `follow` at the tracker's angle.
---@param scene manim.Scene
---@return manim.Pendulum
function Pendulum:unfollow(scene) end
---The 2019 diffyq pendulum (manim CONFIG names: length 3, gravity 9.8, damping 0.1, initial_theta 0.3, top_point 2 UP, weight_diameter 0.5, include_theta_label, include_velocity_vector, ...).
---@param opts? table
---@return manim.Pendulum
function m.Pendulum(opts) end
---A yellow gravity arrow hanging from the pendulum's weight, following it (`length_multiple` 1/9.8, `with_components`).
---@param pendulum manim.Pendulum
---@param opts? { length_multiple?: number, color?: manim.Color, with_components?: boolean }
---@return manim.Mobject
function m.GravityVector(pendulum, opts) end
---@class manim.ThetaVsTAxes: manim.Axes
---@field t_label manim.Mobject
---@field theta_label manim.Mobject
---@field x_axis_label manim.Mobject
---@field y_axis_label manim.Mobject
local ThetaVsTAxes = {}
---The pendulum's angle graphed live from scene time `t0`.
---@param pendulum manim.Pendulum
---@param t0 number
---@param opts? { t_max?: number, color?: manim.Color, stroke_width?: number }
---@return manim.Mobject
function ThetaVsTAxes:get_live_drawn_graph(pendulum, t0, opts) end
---manim's ThetaVsTAxes (t 0..8, theta -pi/2..pi/2).
---@param opts? { x_max?: number, y_max?: number, y_min?: number, x_unit?: number, y_unit?: number, x_step?: number, number_step?: number }
---@return manim.ThetaVsTAxes
function m.ThetaVsTAxes(opts) end
---The damped pendulum field (theta, omega) -> (omega, -sqrt(g/L) sin theta - mu omega).
---@param point manim.Point
---@param mu? number
---@param g? number
---@param L? number
---@return manim.Vec
function m.pendulum_vector_field_func(point, mu, g, L) end
---@alias manim.Complex { [1]: number, [2]: number } a complex number `{ re, im }`

---A clock running at `rate` through every play and wait (manim's `vector_clock`
---ValueTracker with its incrementing updater), a function of the scene time.
---@class manim.VectorClock
local VectorClock = {}
---The value at the drawing time (or the scene's current time, or `t`).
---@param t? number
---@return number
function VectorClock:get_value(t) end
---@param v number
---@return manim.VectorClock
function VectorClock:set_value(v) end
---@param d number
---@return manim.VectorClock
function VectorClock:increment_value(d) end
---Stops the clock from the scene's current time on.
function VectorClock:suspend_updating() end
function VectorClock:resume_updating() end
---Units per scene second (manim's `slow_factor`).
---@param rate number
function VectorClock:set_rate(rate) end
---@return number
function VectorClock:get_rate() end
---An animation moving the clock to `v` over its play (smooth by default).
---@param v number
---@param opts? manim.AnimationOpts
---@return manim.Animation
function VectorClock:animate_to(v, opts) end
---@param scene manim.Scene
---@param opts? { rate?: number, value?: number }
---@return manim.VectorClock
function m.VectorClock(scene, opts) end
---`r e^{i angle}` as `{ re, im }`.
---@param r number
---@param angle number
---@return manim.Complex
function m.complex_polar(r, angle) end
---`n` points (x and y arrays indexed from 0) spread evenly by arc length along
---the closed path through the flat xyz list `p`.
---@param p number[]
---@param n integer
---@return number[], number[]
function m.sample_closed_path(p, n) end

---manim's `get_rotating_vectors` group: one redrawn arrow per frequency, chained tip to tail.
---@class manim.RotatingVectors: manim.Mobject
---@field freqs integer[]
---@field vector_config table
local RotatingVectors = {}
---@param t? number
---@return manim.Complex[]
function RotatingVectors:get_coefficients(t) end
---Jumps to new coefficients (complex pairs or real numbers) from the scene's current time.
---@param list (manim.Complex|number)[]
---@return manim.RotatingVectors
function RotatingVectors:set_coefficients(list) end
---An animation interpolating the coefficients (`opts.morph`: straight moves of each vector).
---@param list (manim.Complex|number)[]
---@param opts? manim.AnimationOpts|{ morph?: boolean }
---@return manim.Animation
function RotatingVectors:animate_coefficients(list, opts) end
---manim's transition_to_alt_path: each vector moves in a straight line to its new place.
---@param list (manim.Complex|number)[]
---@param opts? manim.AnimationOpts
---@return manim.Animation
function RotatingVectors:morph_to(list, opts) end
---@param p manim.Point
---@return manim.RotatingVectors
function RotatingVectors:set_center(p) end
---@return manim.Vec
function RotatingVectors:get_center_point() end
---The chain's points now (index 0 is the start).
---@return table<integer, manim.Vec>
function RotatingVectors:get_ends() end
---The last tip now.
---@return manim.Vec
function RotatingVectors:get_end() end
---@param i integer
---@return manim.Vec, manim.Vec
function RotatingVectors:get_start_and_end(i) end
---A redrawn copy of vector `i` starting at `center`, scaled by `opts.scale`.
---@param i integer
---@param center manim.Point|fun(): manim.Point
---@param opts? { scale?: number, color?: manim.Color, stroke_width?: number, vector_config?: table }
---@return manim.Mobject
function RotatingVectors:get_vector_copy(i, center, opts) end

---FourierCirclesScene's CONFIG and methods on a scene (3b1b's diffyq part 2).
---@class manim.FourierCirclesScene
---@field scene manim.Scene
---@field vector_clock manim.VectorClock
---@field n_vectors integer
---@field slow_factor number
---@field center_point manim.Vec
---@field colors manim.Color[]
---@field vector_config table
---@field circle_config table
---@field drawn_path_color manim.Color
---@field drawn_path_stroke_width number
---@field max_circle_stroke_width number
---@field parametric_function_step_size number
local FourierCirclesScene = {}
---@return number
function FourierCirclesScene:get_slow_factor() end
---@return number
function FourierCirclesScene:get_vector_time() end
---0, 1, -1, 2, -2, ... (`n` or `n_vectors` of them).
---@param n? integer
---@return integer[]
function FourierCirclesScene:get_freqs(n) end
---@return manim.Complex[]
function FourierCirclesScene:get_coefficients() end
---c_n of a closed path (a VMobject or points) relative to `center_point`.
---@param path manim.Mobject|manim.Point[]|number[]
---@param opts? { freqs?: integer[], n_samples?: integer }
---@return manim.Complex[]
function FourierCirclesScene:get_coefficients_of_path(path, opts) end
---@param opts? { freqs?: integer[], coefficients?: (manim.Complex|number)[], center?: manim.Point, vector_config?: table }
---@return manim.RotatingVectors
function FourierCirclesScene:get_rotating_vectors(opts) end
---One redrawn circle per vector.
---@param vectors manim.RotatingVectors
---@param opts? { color?: manim.Color, stroke_width?: number, stroke_opacity?: number }
---@return manim.Mobject
function FourierCirclesScene:get_circles(vectors, opts) end
---The circle of vector `i` (a copy at `opts.center`, scaled by `opts.scale`).
---@param vectors manim.RotatingVectors
---@param i integer
---@param opts? { color?: manim.Color, stroke_width?: number, stroke_opacity?: number, center?: manim.Point|fun(): manim.Point, scale?: number }
---@return manim.Mobject
function FourierCirclesScene:get_circle(vectors, i, opts) end
---@param circles manim.Mobject
---@return manim.Mobject
function FourierCirclesScene:set_decreasing_stroke_widths(circles) end
---The static curve the vector sum traces for t in [0, 1].
---@param vectors manim.RotatingVectors
---@param opts? { color?: manim.Color, stroke_width?: number, samples?: integer }
---@return manim.VMobject
function FourierCirclesScene:get_vector_sum_path(vectors, opts) end
---The traced path, faded just ahead of the last tip (manim's path fader).
---@param vectors manim.RotatingVectors
---@param opts? { color?: manim.Color, stroke_width?: number, fade_rate?: number, samples?: integer, pieces?: integer, to_tip?: boolean, lag?: number }
---@return manim.Mobject
function FourierCirclesScene:get_drawn_path(vectors, opts) end
---Waits one turn of the base frequency (1 / slow factor).
function FourierCirclesScene:run_one_cycle() end
---@param scene manim.Scene
---@param opts? table CONFIG overrides
---@return manim.FourierCirclesScene
function m.FourierCirclesScene(scene, opts) end

---Settings for mobjects made after they change (manimgl's `manim_config`).
---@class manim.Config
---@field font_size_for_unit_height? number The font size at which a "0" is one unit tall (nil = 144, manimgl's, which the 2015-2019 videos' TeX matches too)
---@field tex_display? boolean `m.Tex` in display style (nil = true: every manim version's align*)
---@field teacher_students_background? manim.Color TeacherStudentsScene's frame colour (nil = none, black: before December 2019; 2020+ videos use GREY_E)
m.config = {}

---The base of every mobject, for adding methods.
m.Mobject = Mobject

---The linear algebra series' axis colours (GREEN_C, RED_C, BLUE_D).
m.X_COLOR = 0x83C167
m.Y_COLOR = 0xFC6255
m.Z_COLOR = 0x236B8E
---How much coordinate columns and vector labels are scaled (0.8).
m.VECTOR_LABEL_SCALE_FACTOR = 0.8

---The coordinates of a vector's tip as a column matrix on backings, beside
---the tip (right of it when the vector points right). `integer_labels`
---(true) rounds them (false: two decimals); the matrix's backing is `label.rect`.
---@param vector_mob manim.Mobject
---@param opts? { integer_labels?: boolean, n_dim?: integer, color?: manim.Color }
---@return manim.Matrix
function m.vector_coordinate_label(vector_mob, opts) end

---manim's VectorScene (Essence of Linear Algebra): arrows on a plane, their
---labels, coordinates read off an arrow or drawn into one, ghost movements.
---@class manim.VectorScene: manim.Scene
---@field plane? manim.NumberPlane The plane `add_plane` added.
local VectorScene = {}
---Adds a NumberPlane (x -10..10, y a frame width up and down unless given),
---drawn in when `animate`. Also `add_plane({ animate = true, ... })`.
---@param animate? boolean|table
---@param opts? table NumberPlane options.
---@return manim.NumberPlane
function VectorScene:add_plane(animate, opts) end
---Adds axes across the frame (`color` WHITE), drawn in when `animate`.
---Also `add_axes({ animate, color })`.
---@param animate? boolean|{ animate?: boolean, color?: manim.Color }
---@param color? manim.Color
---@return manim.Axes
function VectorScene:add_axes(animate, color) end
---Adds a plane faded by `dimness` (0.7) with its axes white and faded by
---`axes_dimness` (0.5).
---@param dimness? number
---@param axes_dimness? number
---@return manim.NumberPlane plane
---@return manim.Mobject axes
function VectorScene:lock_in_faded_grid(dimness, axes_dimness) end
---A vector from the origin to `coords` (yellow).
---@param coords manim.Point
---@param opts? { color?: manim.Color, stroke_width?: number }
---@return manim.Mobject
function VectorScene:get_vector(coords, opts) end
---Adds a vector from the origin (grown in unless `animate` is false).
---@param vector manim.Mobject|manim.Point
---@param opts? { color?: manim.Color, stroke_width?: number, animate?: boolean, run_time?: number }
---@return manim.Mobject
function VectorScene:add_vector(vector, opts) end
---Writes the coordinates of `vector` beside its tip.
---@param vector manim.Mobject
---@param opts? { integer_labels?: boolean, n_dim?: integer, color?: manim.Color }
---@return manim.Matrix
function VectorScene:write_vector_coordinates(vector, opts) end
---Fresh i-hat and j-hat (X_COLOR, Y_COLOR) as a group.
---@param i_hat_color? manim.Color
---@param j_hat_color? manim.Color
---@return manim.Mobject
function VectorScene:get_basis_vectors(i_hat_color, j_hat_color) end
---@param opts? { direction?: 'left'|'right', rotate?: boolean, at_tip?: boolean }
---@return manim.Mobject
function VectorScene:get_basis_vector_labels(opts) end
---A label on a backing beside the middle of `vector` (one letter becomes
---`\vec{\textbf{v}}`): on its left (`direction`), upright unless `rotate`,
---or past the tip with `at_tip`.
---@param vector manim.Mobject
---@param label string|manim.Mobject
---@param opts? { direction?: 'left'|'right', rotate?: boolean, at_tip?: boolean, color?: manim.Color, label_scale_factor?: number }
---@return manim.Mobject
function VectorScene:get_vector_label(vector, label, opts) end
---Writes `get_vector_label` (only adds it when `animate` is false).
---@param vector manim.Mobject
---@param label string|manim.Mobject
---@param opts? { direction?: 'left'|'right', rotate?: boolean, at_tip?: boolean, color?: manim.Color, label_scale_factor?: number, animate?: boolean }
---@return manim.Mobject
function VectorScene:label_vector(vector, label, opts) end
---@param x_coord manim.Mobject
---@param x_line manim.Mobject
---@param vector manim.Point
---@return manim.Mobject
function VectorScene:position_x_coordinate(x_coord, x_line, vector) end
---@param y_coord manim.Mobject
---@param y_line manim.Mobject
---@param vector manim.Point
---@return manim.Mobject
function VectorScene:position_y_coordinate(y_coord, y_line, vector) end
---Plays coordinates becoming an arrow: the column, its entries moving to
---green and red steps, then the arrow. `clean_up` (true) restores the scene.
---@param vector number[]
---@param opts? { coords_start?: manim.Point, clean_up?: boolean }
---@return manim.Matrix array
---@return manim.Mobject x_line
---@return manim.Mobject y_line
---@return manim.Mobject arrow
function VectorScene:coords_to_vector(vector, opts) end
---Plays an arrow becoming its coordinates: steps along x and y with their
---lengths, which move into a column. `clean_up` (true) restores the scene.
---@param vector manim.Mobject|number[]
---@param opts? { integer_labels?: boolean, clean_up?: boolean }
---@return manim.Matrix array
---@return manim.Mobject x_line
---@return manim.Mobject y_line
function VectorScene:vector_to_coords(vector, opts) end
---Plays a grid of dots drifting along `vector`.
---@param vector manim.Mobject|manim.Point
function VectorScene:show_ghost_movement(vector) end
---A scene with VectorScene's methods (`three_d = true` for 3D chapters).
---@param opts? manim.SceneOpts|{ basis_vector_stroke_width?: number, three_d?: boolean }
---@return manim.VectorScene
function m.VectorScene(opts) end

---"det( matrix ) = determinant" around a Matrix mobject (manim's
---`get_det_text`): a group `{ det, l_paren, r_paren[, eq, result] }`.
---@param matrix manim.Mobject
---@param determinant? number|string
---@param opts? { background_rect?: boolean, font_size?: number, color?: manim.Color, result_color?: manim.Color, stroke_width?: number }
---@return manim.Mobject
function m.get_det_text(matrix, determinant, opts) end
---manim's Blob: a lumpy closed filled curve (seeded), standing for any region.
---Test points with `blob:probably_contains(p)`.
---@param opts? { height?: number, random_seed?: number, random_nudge_size?: number, color?: manim.Color, stroke_color?: manim.Color, fill_color?: manim.Color, fill_opacity?: number }
---@return manim.Mobject
function m.Blob(opts) end

---A dot with a soft glow (manimgl's GlowDot); `dot.core` is its centre.
---@param point? manim.Point
---@param opts? { color?: manim.Color, radius?: number, glow_factor?: number, core_radius?: number }
---@return manim.Mobject
function m.GlowDot(point, opts) end
---@class manim.SpringMassSystem: manim.Mobject
---@field spring manim.Mobject
---@field mass manim.Mobject
local SpringMassSystem = {}
---Moves the mass to offset `x` from equilibrium, stretching the spring.
---@param x number
---@return manim.SpringMassSystem
function SpringMassSystem:set_x(x) end
---@return number
function SpringMassSystem:get_x() end
---A spring from a fixed point to a labelled square mass (3b1b's
---SrpingMassSystem), drawn at offset `x0`.
---@param opts? { x0?: number, v0?: number, k?: number, mu?: number, direction?: manim.Point, equilibrium_position?: manim.Point, equilibrium_length?: number, spring_stroke_color?: manim.Color, spring_stroke_width?: number, spring_radius?: number, n_spring_curls?: integer, mass_width?: number, mass_color?: manim.Color, mass_label?: string|false }
---@return manim.SpringMassSystem
function m.SpringMassSystem(opts) end
---The motion of m x'' + mu x' + k x = force(t) from x0, v0: `f(t) -> x, v`.
---@param opts? { x0?: number, v0?: number, k?: number, mu?: number, m?: number, force?: fun(t: number): number, dt?: number }
---@return fun(t: number): number, number
function m.spring_motion(opts) end

return m
