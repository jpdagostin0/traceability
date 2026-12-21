-- IllustrateGaussMagnetic with ThatWeKnowOf: the field around two wires
-- carrying current in and out of the screen; its flow has no sources or
-- sinks ("*that we know of!").
--
-- Adapted from 3Blue1Brown's "Divergence and curl" (_2018/div_curl.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local D = require 'parts.div_curl'
local X = require 'parts.maxwell'

local function func(p)
  local x, y = p[1], p[2]
  local tx, ty = y - 1, -x
  local bx, by = -(y + 1), x
  local nt, nb = math.sqrt(tx * tx + ty * ty), math.sqrt(bx * bx + by * by)
  local dt = math.sqrt(x * x + (y - 1) ^ 2)
  local db = math.sqrt(x * x + (y + 1) ^ 2)
  local kt, kb = 1 / (nt * dt + 0.1), 1 / (nb * db + 0.1)
  return m.vec(tx * kt + bx * kb, ty * kt + by * kb, 0)
end

return function(scene, ctx)
  scene:section('Magnetic field of two wires', { source = 411 })
  -- The video shows this in a framed inset beside the equations, with
  -- div B = 0 still boxed (parts/maxwell.lua `X.inset`).
  local o = X.INSET_ORIGIN
  local f = X.shifted(func)
  -- add_wires
  local top = m.Circle({ radius = 0.275, stroke_color = m.WHITE, fill_color = m.BLACK, fill_opacity = 1 })
  local bottom = top:copy()
  top:add(m.Tex('\\times'):scale(0.5))
  bottom:add(m.Dot():scale(0.5))
  top:move_to(X.at(m.UP))
  bottom:move_to(X.at(m.DOWN))
  scene:add_foreground_mobjects(top, bottom)
  -- zoom_in to a frame 7 wide: the inset shows the picture so throughout.
  local _, display = X.inset(scene, 7)
  scene:play(m.FadeIn(display))
  -- show_vector_field
  local field = m.VectorField(f, { x_min = -4, x_max = 4, y_min = o[2] - 2.5, y_max = o[2] + 2.5,
    length_func = function() return 0.3 end, min_magnitude = 0, max_magnitude = 1 })
  table.sort(field.submobjects, function(a, b) return a:get_length() > b:get_length() end)
  scene:play(m.LaggedStartMap(m.GrowArrow, field, { run_time = 2 }))
  field:set_z_index(100)
  scene:wait(1)
  -- show_flow
  local lines = m.StreamLines(f, {
    start_points_generator_config = { x_min = -3.5, x_max = 3.5, y_min = o[2] - 2, y_max = o[2] + 2, delta_x = 0.25, delta_y = 0.25 },
    colors = { m.BLUE_E, m.BLUE_D, m.BLUE_C }, stroke_width = 3, virtual_time = 5, min_magnitude = 0, max_magnitude = 1,
  })
  scene:add(m.AnimatedStreamLines(lines, { lag_range = 0 }))
  scene:wait(6)
  -- ThatWeKnowOf, an overlay below the inset
  local words = m.TexText('*That we know of!')
  words:next_to(display, m.DOWN)
  scene:play(m.FadeIn(words))
  scene:wait(3)
  scene:play(m.FadeOut(words))
  if ctx.div_b_rect then scene:play(m.FadeOut(ctx.div_b_rect)) end
end
