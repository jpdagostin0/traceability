-- ShowDotProduct and ShowCrossProduct: two unit vectors swinging apart and
-- back; the dot product measures how aligned they are, the cross product
-- (the area of their parallelogram) how perpendicular.
--
-- Change: the vectors swing 2 (dot) and 3 (cross) times instead of 5, the
-- length of the video's cutaways.
--
-- Adapted from 3Blue1Brown's "Divergence and curl" (_2018/div_curl.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

local P = {}

local function angle_vec(a) return m.vec(math.cos(a), math.sin(a), 0) end

--- One cutaway: `cross` for ShowCrossProduct.
function P.play(scene, cross, swings)
  scene:clear()
  -- camera_frame height 4 with its lower left corner at DL.
  local h = 4
  local w = h * m.FRAME_WIDTH / m.FRAME_HEIGHT
  scene:set_camera_orientation({ zoom = m.FRAME_HEIGHT / h, focus = m.vec(-1 + w / 2, -1 + h / 2, 0) })
  local plane = m.NumberPlane()
  local theta = m.ValueTracker(0)
  local function v1() return angle_vec(theta:get_value()) end
  local function v2() return angle_vec(math.pi / 2 - theta:get_value()) end
  local function product()
    local a, b = v1(), v2()
    if cross then return math.abs(a[1] * b[2] - a[2] * b[1]) end
    return a[1] * b[1] + a[2] * b[2]
  end
  local label = m.Tex('\\vec{\\textbf{v}}', cross and '\\times' or '\\cdot', '\\vec{\\textbf{w}}', '=')
  label[1]:set_color(m.BLUE)
  label[3]:set_color(m.YELLOW)
  label:add_background_rectangle()
  label:next_to(m.UP * 2.25, m.RIGHT)
  local value = m.always_redraw(function()
    local d = m.DecimalNumber(product())
    d:add_background_rectangle()
    d:next_to(label, m.RIGHT)
    return d
  end)
  local vectors = m.always_redraw(function()
    local a, b = v1(), v2()
    local g = m.VGroup()
    if cross then
      g:add(m.Polygon(m.ORIGIN, a, a + b, b, { stroke_color = m.YELLOW, stroke_width = 3, fill_color = m.YELLOW,
        fill_opacity = 0.2 }))
    end
    g:add(m.Vector(a, { color = m.BLUE }), m.Vector(b, { color = m.YELLOW }))
    g:set_z_index(100)
    return g
  end)
  scene:add(plane, label, value, vectors)
  for _ = 1, swings do
    scene:play(m.ChangeValue(theta, math.pi / 4, { run_time = 3, rate_func = m.there_and_back }))
    scene:wait(0.5)
  end
end

return P
