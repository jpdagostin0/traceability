-- The 2015 LinearTransformationScene and ZoomedScene setup the Jacobian
-- animations share (jacobian_animations.py): a grey background plane with
-- coordinates, a moving blue plane, optional basis vectors and unit square,
-- the dense lines around the zoomed point, and `apply` for a (non)linear map
-- of everything transformable. Played on the chapter's one ZoomedScene.
--
-- Adapted from 3Blue1Brown's (Grant Sanderson's) Khan Academy animations
-- (_2015/ka_playgrounds/jacobian_animations.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local unpack = unpack or table.unpack
local sin = math.sin

local L = {}

--- The example function of the zoomed scenes, f(x, y) = (x + sin y, y + sin x).
function L.example_function(p)
  local x, y = p[1], p[2]
  return m.vec(x + sin(y), y + sin(x), 0)
end

--- Clears the scene and sets up a LinearTransformationScene on it.
--- Options: `show_coordinates`, `show_basis_vectors` (true), `unit_square`,
--- and the planes' half extents `x_radius`, `y_radius`.
function L.setup(scene, opts)
  opts = opts or {}
  scene:clear()
  local xr, yr = opts.x_radius or 16, opts.y_radius or 9
  local st = { scene = scene, transformable = {}, vectors = {} }
  local background = m.NumberPlane({
    x_range = { -xr, xr, 1 }, y_range = { -yr, yr, 1 },
    axis_config = { color = m.GREY },
    background_line_style = { stroke_color = m.GREY, stroke_width = 1 },
    faded_line_ratio = 0,
  })
  if opts.show_coordinates then
    local xs, ys = {}, {}
    for x = -7, 7 do if x ~= 0 then xs[#xs + 1] = x end end
    for y = -5, 5 do if y ~= 0 then ys[#ys + 1] = y end end
    background:add_coordinates(xs, ys)
  end
  -- 2015's zoomed camera left the background plane out.
  background:hide_in_zoomed_cameras()
  st.background_plane = background
  scene:add(background)
  st.plane = m.NumberPlane({ x_range = { -xr, xr, 1 }, y_range = { -yr, yr, 1 }, faded_line_ratio = 0 })
  L.add_transformable(st, st.plane)
  if opts.unit_square then st.square = L.add_unit_square(st) end
  if opts.show_basis_vectors ~= false then
    st.i_hat = m.Vector({ 1, 0, 0 }, { color = m.GREEN_C })
    st.j_hat = m.Vector({ 0, 1, 0 }, { color = m.RED_C })
    st.vectors = { st.i_hat, st.j_hat }
    scene:add(st.i_hat, st.j_hat)
  end
  return st
end

function L.add_transformable(st, ...)
  for _, mob in ipairs({ ... }) do
    st.transformable[#st.transformable + 1] = mob
    st.scene:add(mob)
  end
end

--- The unit square (yellow, 0.3 opacity) with its lower left corner at
--- the origin, as a transformable mobject.
function L.add_unit_square(st)
  local square = m.Square({ side_length = 1, color = m.YELLOW, fill_color = m.YELLOW,
    fill_opacity = 0.3, stroke_width = 3 })
  square:move_to({ 0.5, 0.5, 0 })
  L.add_transformable(st, square)
  return square
end

--- Everything a transformation moves.
local function moved(st)
  local list = {}
  for _, mob in ipairs(st.transformable) do list[#list + 1] = mob end
  for _, mob in ipairs(st.vectors) do list[#list + 1] = mob end
  return list
end

--- Remembers the current state of everything transformable, for `restore`.
function L.save(st, ...)
  for _, mob in ipairs(moved(st)) do mob:save_state() end
  for _, mob in ipairs({ ... }) do mob:save_state() end
end

--- Animates everything back to the state `save` remembered.
function L.restore(st, opts, ...)
  local anims = {}
  for _, mob in ipairs(moved(st)) do anims[#anims + 1] = m.Restore(mob) end
  for _, mob in ipairs({ ... }) do anims[#anims + 1] = m.Restore(mob) end
  anims[#anims + 1] = opts or { run_time = 2 }
  st.scene:play(unpack(anims))
end

--- Plays `f` on every transformable mobject and vector (3 s), with
--- `opts.added_anims`; `opts.nonlinear` subdivides the paths first,
--- `opts.samples` points per path (paths listed in `opts.dense` get
--- `opts.dense_samples`).
function L.apply(st, f, opts)
  opts = opts or {}
  local dense = {}
  for _, mob in ipairs(opts.dense or {}) do dense[mob] = true end
  local anims = {}
  for _, mob in ipairs(moved(st)) do
    if opts.nonlinear then
      mob:prepare_for_nonlinear_transform(dense[mob] and (opts.dense_samples or 400) or (opts.samples or 50))
    end
    anims[#anims + 1] = m.ApplyPointwiseFunction(f, mob)
  end
  for _, a in ipairs(opts.added_anims or {}) do anims[#anims + 1] = a end
  anims[#anims + 1] = { run_time = opts.run_time or 3 }
  st.scene:play(unpack(anims))
end

--- `apply` for a 2x2 matrix given by its columns' images, as manim's
--- `apply_transposed_matrix([[a, b], [c, d]])`: i-hat goes to (a, b), j-hat
--- to (c, d).
function L.apply_transposed_matrix(st, t, opts)
  L.apply(st, function(p)
    return m.vec(t[1][1] * p[1] + t[2][1] * p[2], t[1][2] * p[1] + t[2][2] * p[2], 0)
  end, opts)
end

--- ExampleMultivariableFunctionWithZoom.get_dense_lines: five vertical and
--- five horizontal blue lines through the zoomed region around `point`,
--- the middle ones white.
function L.get_dense_lines(point, frame_height)
  local radius = 0.4 * frame_height
  local n_steps = 5
  local vert, horiz = m.VGroup(), m.VGroup()
  local h, w = m.FRAME_HEIGHT / 2, m.FRAME_WIDTH / 2
  for k = 0, n_steps - 1 do
    local s = -radius + 2 * radius * k / (n_steps - 1)
    vert:add(m.Line({ point[1] + s, -h, 0 }, { point[1] + s, h, 0 }))
    horiz:add(m.Line({ -w, point[2] + s, 0 }, { w, point[2] + s, 0 }))
  end
  local dense = m.VGroup(vert, horiz)
  dense:set_stroke(m.BLUE, 2)
  -- group[n_steps/2] in the Python 2 source: the middle line.
  vert[3]:set_color(m.WHITE)
  horiz[3]:set_color(m.WHITE)
  return dense
end

return L
