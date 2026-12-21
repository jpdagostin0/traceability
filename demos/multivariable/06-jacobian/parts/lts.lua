-- The 2015 LinearTransformationScene and ZoomedScene setup the Jacobian
-- animations share (jacobian_animations.py), on the library's
-- LinearTransformationScene (`scene:setup_linear_transformation`): the
-- background plane with coordinates left out of the zoomed camera, larger
-- planes, the dense lines around the zoomed point, and save/restore of
-- everything transformable for the video's rewinds. Played on the
-- chapter's one ZoomedScene.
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

--- Takes the animation (everything not on the board) off the scene.
function L.clear_animation(scene)
  local gone = {}
  for _, mob in ipairs(scene.mobjects) do
    if not mob.on_board then gone[#gone + 1] = mob end
  end
  if #gone > 0 then scene:remove(unpack(gone)) end
end

--- Clears the animation (the board stays) and makes the scene a
--- LinearTransformationScene. Options:
--- `show_coordinates`, `show_basis_vectors` (true), `unit_square`, and the
--- planes' half extents `x_radius` (16), `y_radius` (9). Returns the state
--- `{ scene, plane, square, background_plane }`.
function L.setup(scene, opts)
  opts = opts or {}
  local xr, yr = opts.x_radius or 16, opts.y_radius or 9
  L.clear_animation(scene)
  scene:setup_linear_transformation({
    clear = false,
    show_basis_vectors = opts.show_basis_vectors,
    background_plane_kwargs = { x_radius = xr, y_radius = yr },
    foreground_plane_kwargs = { x_radius = xr, y_radius = yr, faded_line_ratio = 0 },
  })
  local background = scene.background_plane
  if opts.show_coordinates then
    local xs, ys = {}, {}
    for x = -7, 7 do if x ~= 0 then xs[#xs + 1] = x end end
    for y = -5, 5 do if y ~= 0 then ys[#ys + 1] = y end end
    background:add_coordinates(xs, ys)
  end
  -- 2015's zoomed camera left the background plane out.
  background:hide_in_zoomed_cameras()
  local st = { scene = scene, plane = scene.plane, background_plane = background }
  if opts.unit_square then st.square = L.add_unit_square(st) end
  return st
end

--- The unit square (yellow, 0.3 opacity) on i-hat and j-hat, transformable.
function L.add_unit_square(st)
  st.scene:add_unit_square()
  return st.scene.square
end

--- Everything a transformation moves.
local function moved(st)
  local list = {}
  for _, mob in ipairs(st.scene.transformable_mobjects) do list[#list + 1] = mob end
  for _, mob in ipairs(st.scene.moving_vectors) do list[#list + 1] = mob end
  return list
end

--- Remembers the current state of everything transformable, for `restore`.
function L.save(st, ...)
  for _, mob in ipairs(moved(st)) do mob:save_state() end
  for _, mob in ipairs({ ... }) do mob:save_state() end
end

--- Puts everything back to the state `save` remembered: the video cuts
--- back to the start of the animation (`opts.run_time` animates it).
function L.restore(st, opts, ...)
  local anims = {}
  for _, mob in ipairs(moved(st)) do anims[#anims + 1] = m.Restore(mob) end
  for _, mob in ipairs({ ... }) do anims[#anims + 1] = m.Restore(mob) end
  anims[#anims + 1] = opts or { run_time = 1 / 15 }
  st.scene:play(unpack(anims))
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
