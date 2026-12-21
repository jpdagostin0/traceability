-- The 3D rotation shots (ThreeDShowRotation, ThreeDShowRotationWithEigenvector:
-- empty classes in the source, rendered separately for the video). As in the
-- video: a translucent cube centred on yellow 3D axes (cyan top, red and green
-- sides) turning about a pink axis of rotation, seen from a fixed viewpoint.
-- A small hand-rolled 3D view inside the 2D scene, projected orthographically
-- (crisp TeX labels in a 2D scene).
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

local norm = math.sqrt(0.25 + 1)
local K = { 0, 0.5 / norm, 1 / norm }
R.AXIS_COLOR = m.MAROON_B
R.CENTER = m.vec(-0.45, -0.2, 0)
local AXIS_LEN, HALF = 3.4, 1.15
local FACE_COLORS = { 0x5F7F3A, 0x8E2A2A, 0x8CC7D6 } -- x, y, z faces as in the video's render
local CAM = R.camera(math.rad(30), math.rad(38), 1, R.CENTER)

--- Where the arrow along the rotation axis ends (for labels beside its tip).
function R.axis_tip()
  return CAM.point({ K[1] * 3.3, K[2] * 3.3, K[3] * 3.3 })
end

--- Adds the figure to `scene`; returns a view with trackers `turn` (angle),
--- `view` (kept for timing, the camera is fixed), `shown` (0..1) and `axis_on`
--- (0..1), and `orbit(dt)`, an animation lasting `dt` (holds the pace).
function R.new(scene)
  local v = {
    turn = m.ValueTracker(0), view = m.ValueTracker(0),
    shown = m.ValueTracker(0), axis_on = m.ValueTracker(0), T = 0,
  }
  local cam = CAM
  local function space()
    local reveal = v.shown:get_value()
    local g = m.VGroup()
    if reveal <= 0 then return g end
    local O = cam.point({ 0, 0, 0 })
    local dirs = { { 1, 0, 0 }, { 0, 1, 0 }, { 0, 0, 1 } }
    local function axis(e, s0, s1)
      return m.Line(cam.point({ e[1] * s0, e[2] * s0, e[3] * s0 }), cam.point({ e[1] * s1, e[2] * s1, e[3] * s1 }),
        { color = m.YELLOW, stroke_width = 2, opacity = reveal })
    end
    -- Axes behind and inside the cube first, seen through its faces.
    for _, e in ipairs(dirs) do g:add(axis(e, -AXIS_LEN, AXIS_LEN)) end
    -- Cube faces, rotated, back to front.
    local ang = v.turn:get_value()
    local faces = {}
    for n = 1, 3 do
      for _, sgn in ipairs({ -1, 1 }) do
        local a, b = n % 3 + 1, (n + 1) % 3 + 1
        local corners = {}
        for _, ab in ipairs({ { -1, -1 }, { 1, -1 }, { 1, 1 }, { -1, 1 } }) do
          local p = { 0, 0, 0 }
          p[n], p[a], p[b] = sgn * HALF, ab[1] * HALF, ab[2] * HALF
          corners[#corners + 1] = R.rotate(p, K, ang)
        end
        local c = { 0, 0, 0 }
        c[n] = sgn * HALF
        faces[#faces + 1] = { corners = corners, depth = cam.depth(R.rotate(c, K, ang)), color = FACE_COLORS[n] }
      end
    end
    table.sort(faces, function(p, q) return p.depth < q.depth end)
    for _, f in ipairs(faces) do
      local pts = {}
      for i, p in ipairs(f.corners) do pts[i] = cam.point(p) end
      g:add(m.Polygon(pts[1], pts[2], pts[3], pts[4],
        { color = f.color, fill_color = f.color, fill_opacity = 0.62 * reveal, stroke_width = 1, opacity = 0.5 * reveal }))
    end
    -- Axis parts outside the cube in front, with tips on the positive ends.
    for _, e in ipairs(dirs) do
      local s0 = HALF * 1.75
      g:add(m.Arrow(cam.point({ e[1] * s0, e[2] * s0, e[3] * s0 }),
        cam.point({ e[1] * AXIS_LEN, e[2] * AXIS_LEN, e[3] * AXIS_LEN }),
        { color = m.YELLOW, stroke_width = 2, buff = 0, tip_length = 0.25, max_tip_length_to_length_ratio = 0.5, opacity = reveal }))
    end
    local a = v.axis_on:get_value()
    if a > 0 then
      g:add(m.Arrow(O, R.axis_tip(), { color = R.AXIS_COLOR, stroke_width = 5, buff = 0, tip_length = 0.25, opacity = a }))
    end
    return g
  end
  v.figure = m.always_redraw(space)
  scene:add(v.figure)
  function v.orbit(dt)
    v.T = v.T + dt
    return m.ChangeValue(v.view, v.T, { rate_func = m.linear, run_time = dt })
  end
  return v
end

return R
