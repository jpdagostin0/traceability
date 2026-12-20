-- PiFourierSeries (_2019/diffyq/part4/fourier_series_scenes.py).
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- 101 rotating vectors on the complex plane draw a pi.
local m = require 'manim'
local C = require 'parts.common'
local S = require 'parts.shapes'

local P = {}

--- `get_path` of PiFourierSeries: a pi 3.5 tall standing on 3 DOWN.
function P.pi_path()
  return S.place(S.pi(), 3.5, m.vec(0, -3 + 1.75, 0))
end

--- PiFourierSeries' set-up: plane, vectors, circles, path and top row.
function P.setup(scene, opts)
  scene:clear()
  local cfg = { n_vectors = 101, max_circle_stroke_width = 1, top_row_copy_scale_factor = 0.6 }
  for k, v in pairs(opts or {}) do cfg[k] = v end
  local fc = C.new(scene, cfg)
  C.setup_plane(fc)
  C.add_vectors_circles_path(fc, P.pi_path())
  C.add_top_row(fc, fc.vectors, fc.circles)
  return fc
end

function P.run(scene)
  scene:section('Rotating vectors draw a pi', { source = 680 })
  local fc = P.setup(scene)
  scene:wait(5)
end

return setmetatable(P, { __call = function(_, scene) return P.run(scene) end })
