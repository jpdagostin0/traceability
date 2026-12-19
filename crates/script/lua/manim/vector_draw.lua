-- VectorDraw: the parametric-curve animation of 3b1b's 2015 KA playground
-- (_2015/ka_playgrounds/parametric_curves.py, MIT-style reimplementation).

local shared = require 'manim.shared'
local M = shared.M

--- A vector from the origin to `func(t)` while its tip draws the curve, for
--- t from `t_min` (0) to `t_max` (10) over `run_time` (7). Colours
--- `vector_color` (GREEN_B) and `line_color` (YELLOW); `samples` (200)
--- points along the curve. The animation's mobject is a VGroup of the
--- vector and the curve (`.vector`, `.curve`), which stay drawn afterwards.
function M.VectorDraw(func, opts)
  opts = opts or {}
  local t_min, t_max = opts.t_min or 0, opts.t_max or 10
  local samples = opts.samples or 200
  local vector_color = opts.vector_color or M.GREEN_B
  local line_color = opts.line_color or M.YELLOW
  local stroke_width = opts.stroke_width or 4
  local function at(t)
    local p = func(t)
    return { p[1], p[2], p[3] or 0 }
  end
  local function vector_to(t)
    return M.Vector(at(t), { color = vector_color })
  end
  local function curve_to(t)
    -- Fixed sample count: the curve keeps one leaf of constant size.
    return M.ParametricCurve(at, { t_range = { t_min, t }, samples = samples,
      color = line_color, stroke_width = stroke_width })
  end
  local vector, curve = vector_to(t_min), curve_to(t_min)
  local group = M.VGroup(vector, curve)
  group.vector, group.curve = vector, curve
  return M.UpdateFromAlphaFunc(group, function(g, alpha)
    local t = alpha * t_max + (1 - alpha) * t_min
    g[1]:become(vector_to(t))
    g[2]:become(curve_to(t))
  end, {
    run_time = opts.run_time or 7,
    rate_func = opts.rate_func,
  })
end
