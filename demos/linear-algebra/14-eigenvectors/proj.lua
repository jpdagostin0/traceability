-- A small hand-rolled 3D view for a 2D scene: rotates points about an axis
-- and projects them orthographically for a camera at azimuth `theta` and
-- elevation `phi`. Used because fixed-in-frame labels are shaded (dim) in
-- the lit view of m.ThreeDScene; a 2D scene keeps TeX labels crisp.
--
-- Part of an adaptation of 3Blue1Brown's "Eigenvectors and eigenvalues".
-- CC BY-NC-SA 4.0, see demos/LICENSE.

local m = require 'manim'

local P = {}

--- Rotates `p` by `angle` about the unit vector `k` (Rodrigues).
function P.rotate(p, k, angle)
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

--- A projector for a camera looking at the origin from azimuth `theta`
--- (about z, from the x axis) and elevation `phi`, with `scale` and an
--- on-screen `center`. Returns screen points and a depth (larger = nearer).
function P.camera(theta, phi, scale, center)
  local ct, st, cp, sp = math.cos(theta), math.sin(theta), math.cos(phi), math.sin(phi)
  local right = { -st, ct, 0 }
  local up = { -ct * sp, -st * sp, cp }
  local toward = { ct * cp, st * cp, sp }
  center = center or m.ORIGIN
  local cam = {}
  function cam.point(p)
    local x = p[1] * right[1] + p[2] * right[2] + p[3] * right[3]
    local y = p[1] * up[1] + p[2] * up[2] + p[3] * up[3]
    return m.vec(center[1] + scale * x, center[2] + scale * y, 0)
  end
  function cam.depth(p)
    return p[1] * toward[1] + p[2] * toward[2] + p[3] * toward[3]
  end
  return cam
end

return P
