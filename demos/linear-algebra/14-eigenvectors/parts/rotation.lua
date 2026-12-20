-- The 3D rotation shots (ThreeDShowRotation, ThreeDShowRotationWithEigenvector:
-- empty classes in the source, rendered separately for the video). A small
-- hand-rolled 3D view inside the 2D scene: a turn by 120 degrees about
-- (1, 1, 1) carries i-hat to j-hat to k-hat, seen from a slowly circling
-- viewpoint, projected orthographically (crisp TeX labels in a 2D scene).
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (_2016/eola/chapter10.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

local R = {}

--- Rotates `p` by `angle` about the unit vector `k` (Rodrigues).
function R.rotate(p, k, angle)
  local c, s = math.cos(angle), math.sin(angle)
  local d = k[1] * p[1] + k[2] * p[2] + k[3] * p[3]
  local cx = k[2] * p[3] - k[3] * p[2]
  local cy = k[3] * p[1] - k[1] * p[3]
  local cz = k[1] * p[2] - k[2] * p[1]
  return {
    p[1] * c + cx * s + k[1] * d * (1 - c),
    p[2] * c + cy * s + k[2] * d * (1 - c),
    p[3] * c + cz * s + k[3] * d * (1 - c),
  }
end

--- A projector for a camera looking at the origin from azimuth `theta` and
--- elevation `phi`, `scale` units per unit, centred at `center`.
function R.camera(theta, phi, scale, center)
  local ct, st, cp, sp = math.cos(theta), math.sin(theta), math.cos(phi), math.sin(phi)
  local right = { -st, ct, 0 }
  local up = { -ct * sp, -st * sp, cp }
  local toward = { ct * cp, st * cp, sp }
  local cam = {}
  function cam.point(p)
    local x = p[1] * right[1] + p[2] * right[2] + p[3] * right[3]
    local y = p[1] * up[1] + p[2] * up[2] + p[3] * up[3]
    return m.vec(center[1] + scale * x, center[2] + scale * y, 0)
  end
  function cam.depth(p) return p[1] * toward[1] + p[2] * toward[2] + p[3] * toward[3] end
  return cam
end

local K = { 1 / math.sqrt(3), 1 / math.sqrt(3), 1 / math.sqrt(3) }
R.AXIS_COLOR = m.MAROON_B

--- Adds the figure to `scene`; returns a view with trackers `turn` (angle),
--- `view` (azimuth offset), `shown` (0..1) and `axis_on` (0..1), and
--- `orbit(dt)`, an animation that keeps the viewpoint circling.
function R.new(scene)
  local v = {
    turn = m.ValueTracker(0), view = m.ValueTracker(0),
    shown = m.ValueTracker(0), axis_on = m.ValueTracker(0), T = 0,
  }
  local L = 1.8
  local function space()
    local cam = R.camera(-0.35 + v.view:get_value(), 0.42, 1.45, m.vec(0, -0.4, 0))
    local reveal = v.shown:get_value()
    local g = m.VGroup()
    if reveal <= 0 then return g end
    for x = -3, 3 do
      g:add(m.Line(cam.point({ x, -3, 0 }), cam.point({ x, 3, 0 }), { color = m.BLUE_D, stroke_width = 1.5, opacity = 0.45 * reveal }))
      g:add(m.Line(cam.point({ -3, x, 0 }), cam.point({ 3, x, 0 }), { color = m.BLUE_D, stroke_width = 1.5, opacity = 0.45 * reveal }))
    end
    for _, e in ipairs({ { 3.4, 0, 0 }, { 0, 3.4, 0 }, { 0, 0, 2.6 } }) do
      g:add(m.Arrow(cam.point({ -e[1], -e[2], -e[3] }), cam.point(e),
        { color = m.GREY_A, stroke_width = 2, buff = 0, tip_length = 0.18, opacity = reveal }))
    end
    local a = v.axis_on:get_value()
    local function axis_part(s0, s1)
      return m.Line(cam.point({ K[1] * s0, K[2] * s0, K[3] * s0 }), cam.point({ K[1] * s1, K[2] * s1, K[3] * s1 }),
        { color = R.AXIS_COLOR, stroke_width = 5, opacity = a })
    end
    if a > 0 then g:add(axis_part(-3.2, 0)) end
    local ang = v.turn:get_value()
    local tips = {}
    for n, b in ipairs({ { L, 0, 0 }, { 0, L, 0 }, { 0, 0, L } }) do tips[n] = R.rotate(b, K, ang) end
    -- The unit cube's three faces at the origin turn with the basis.
    local faces = { { 1, 2 }, { 2, 3 }, { 3, 1 } }
    for _, f in ipairs(faces) do
      local p, q = tips[f[1]], tips[f[2]]
      g:add(m.Polygon(cam.point({ 0, 0, 0 }), cam.point(p), cam.point({ p[1] + q[1], p[2] + q[2], p[3] + q[3] }), cam.point(q),
        { color = m.BLUE_C, fill_color = m.BLUE_E, fill_opacity = 0.3 * reveal, stroke_width = 1.5, opacity = reveal }))
    end
    local order = { 1, 2, 3 }
    table.sort(order, function(p, q) return cam.depth(tips[p]) < cam.depth(tips[q]) end)
    local colors = { m.X_COLOR, m.Y_COLOR, m.Z_COLOR }
    for _, n in ipairs(order) do
      g:add(m.Arrow(cam.point({ 0, 0, 0 }), cam.point(tips[n]),
        { color = colors[n], stroke_width = 6, buff = 0, tip_length = 0.25, opacity = reveal }))
    end
    if a > 0 then
      g:add(axis_part(0, 3.2))
      g:add(m.Arrow(cam.point({ 0, 0, 0 }), cam.point({ K[1] * 2.2, K[2] * 2.2, K[3] * 2.2 }),
        { color = R.AXIS_COLOR, stroke_width = 7, buff = 0, tip_length = 0.28, opacity = a }))
    end
    return g
  end
  v.figure = m.always_redraw(space)
  scene:add(v.figure)
  function v.orbit(dt)
    v.T = v.T + dt
    return m.ChangeValue(v.view, 0.12 * v.T, { rate_func = m.linear, run_time = dt })
  end
  return v
end

return R
