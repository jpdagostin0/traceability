-- ApplyComplexFunction and its subclasses ExponentialTransformation and
-- CrazyTransformation: the plane moved by a complex function, along arcs of
-- a quarter turn.
--
-- Adapted from 3Blue1Brown's "Linear transformations and matrices"
-- (_2016/eola/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
-- Points sent past this stay there (exp and sinh grow without bound).
local CLAMP = 100

local function clamp(v) return math.max(-CLAMP, math.min(CLAMP, v)) end

local C = {}

--- 0.5 z^2.
function C.half_square(x, y) return 0.5 * (x * x - y * y), x * y end

--- e^z.
function C.exp(x, y)
  local r = math.exp(math.min(x, 10))
  return clamp(r * math.cos(y)), clamp(r * math.sin(y))
end

--- sin(z)^2 + sinh(z).
function C.crazy(x, y)
  local a, b = math.sin(x) * math.cosh(y), math.cos(x) * math.sinh(y)
  local u, v = a * a - b * b, 2 * a * b
  return clamp(u + math.sinh(x) * math.cos(y)), clamp(v + math.cosh(x) * math.sin(y))
end

function C.play(scene, f)
  local lt = scene:setup_linear_transformation({
    clear = false,
    show_basis_vectors = false,
    foreground_plane_kwargs = { x_range = { -7, 7, 1 }, y_range = { -4, 4, 1 }, faded_line_ratio = 0 },
  })
  lt.plane:prepare_for_nonlinear_transform(100)
  scene:wait()
  -- The source says run_time 5; the video's morph takes about 3 seconds
  -- (the scene's length is unchanged: the hold after it is longer).
  scene:play(m.ApplyMethod(lt.plane, function(p) p:apply_complex_function(f) end,
    { run_time = 3, path_arc = math.pi / 2 }))
  scene:wait(3)
end

return C
