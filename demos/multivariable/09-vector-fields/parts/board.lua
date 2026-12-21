-- The Khan Academy blackboard of the video (no manim source): the title,
-- the function, hand-drawn axes and the evaluation at (1, 2), placed where
-- the video writes them. `B.c2p` maps board coordinates (ticks half a unit
-- apart, origin just right of and above the centre) to the frame.
--
-- Built from the Khan Academy video "Vector fields, introduction" (Grant
-- Sanderson). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local unpack = unpack or table.unpack

local B = {}

B.YELLOW = 0xDCDC4A
B.RED = 0xD43420
B.WHITE = 0xE0E0E0
-- Measured on the video (854 x 446 pixels, 14.22 units wide).
B.ORIGIN = { 0.14, 0.09 }
B.UNIT = 0.465

function B.c2p(x, y)
  return m.vec(B.ORIGIN[1] + B.UNIT * x, B.ORIGIN[2] + B.UNIT * y, 0)
end

--- Waits until scene time `t` (this chapter's sections follow the video).
function B.at(scene, t)
  if t > scene.time + 1e-6 then scene:wait(t - scene.time) end
end

--- Writes mobjects over `run_time` seconds.
function B.write(scene, run_time, ...)
  local anims = {}
  for _, mob in ipairs({ ... }) do anims[#anims + 1] = m.Write(mob) end
  anims[#anims + 1] = { run_time = run_time or 1.5 }
  scene:play(unpack(anims))
end

--- A column vector of TeX rows in `color`.
function B.column(rows, color, v_buff)
  local list = {}
  for i, r in ipairs(rows) do list[i] = { r } end
  local mat = m.Matrix(list, { v_buff = v_buff or 0.8, element_alignment_corner = m.LEFT })
  mat:set_color(color or B.WHITE)
  return mat
end

--- The hand-drawn axes: lines across the board with ticks every half unit
--- and yellow x and y labels.
function B.axes()
  local o = B.c2p(0, 0)
  local x_axis = m.Line({ -7.1, o[2], 0 }, { 7.1, o[2], 0 })
  local y_axis = m.Line({ o[1], -4.4, 0 }, { o[1], 3.6, 0 })
  local ticks = m.VGroup()
  for k = -15, 15 do
    if k ~= 0 then
      local p = B.c2p(k, 0)
      ticks:add(m.Line(p + m.DOWN * 0.07, p + m.UP * 0.07))
    end
  end
  for k = -8, 6 do
    if k ~= 0 then
      local p = B.c2p(0, k)
      ticks:add(m.Line(p + m.LEFT * 0.07, p + m.RIGHT * 0.07))
    end
  end
  local axes = m.VGroup(x_axis, y_axis, ticks)
  axes:set_stroke(B.WHITE, 2)
  local x_label = m.Tex('x', { color = B.YELLOW, font_size = 40 })
  x_label:move_to(B.c2p(14.3, -0.6))
  local y_label = m.Tex('y', { color = B.YELLOW, font_size = 40 })
  y_label:move_to(B.c2p(0.6, 7.3))
  return axes, m.VGroup(x_label, y_label)
end

return B
