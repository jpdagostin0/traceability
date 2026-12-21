-- Stills for the screens the video's opening composites its scenes over
-- (clips of this trilogy's three videos, then this video's two halves).
-- The clips are footage; these are library drawings of what they show.
--
-- Adapted from 3Blue1Brown's "The Physics of Euler's Formula | Laplace
-- Transform Prelude" (_2025/laplace of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local cos, sin, exp, PI = math.cos, math.sin, math.exp, math.pi

local I = {}

local function plane(w)
  local p = m.ComplexPlane({ x_range = { -2, 2 }, y_range = { -2, 2 }, width = w, height = w,
    background_line_style = { stroke_color = m.BLUE, stroke_width = 1 } })
  return p
end

--- This video: Re[e^{st}] over time above the s-plane and the output plane.
function I.this_video()
  local axes = m.Axes({ x_range = { 0, 10, 1 }, y_range = { -1, 1, 1 }, x_length = 5.5, y_length = 1.4,
    axis_config = { include_tip = false, stroke_width = 1.5 } })
  local graph = axes:plot(function(t) return exp(-0.3 * t) * cos(3 * t) end, { samples = 200 }):set_stroke(m.TEAL, 2)
  local label = m.Tex('\\text{Re}[e^{st}]', { font_size = 20 }):next_to(axes:c2p(0, 1), m.RIGHT, 0.1)
  local s_plane, out_plane = plane(2.4), plane(2.4)
  m.VGroup(s_plane, out_plane):arrange(m.RIGHT, 0.5)
  local s = m.Dot(s_plane:n2p(-0.3, 1.5), { color = m.YELLOW, radius = 0.05 })
  local spiral = C.curve(function(t)
    local r = exp(-0.3 * t)
    return out_plane:n2p(r * cos(3 * t) * 1.6, r * sin(3 * t) * 1.6)
  end, 0, 6, 160, { stroke_color = m.TEAL, stroke_width = 2 })
  local est = m.Tex(C.est(), { font_size = 28 }):next_to(out_plane, m.UR, 0.05):shift(m.LEFT * 0.4 + m.DOWN * 0.3)
  local planes = m.VGroup(s_plane, s, out_plane, spiral, est)
  return m.VGroup(m.VGroup(axes, graph, label), planes):arrange(m.DOWN, 0.4)
end

--- Part 2: the transform of cos(t) as a surface over the s-plane, two
--- spikes at the poles s = +-i (a flat drawing of the 3D graph).
function I.part_two()
  local w, d = 4, 1.6
  local function p(x, y) return m.vec(x * w / 4 + y * d / 4 * 0.6, y * d / 4 - 0.6, 0) end
  local grid = m.VGroup()
  for k = -2, 2 do
    grid:add(m.Line(p(-2, k), p(2, k), { stroke_color = m.GREY_B, stroke_width = 1 }))
    grid:add(m.Line(p(k, -2), p(k, 2), { stroke_color = m.GREY_B, stroke_width = 1 }))
  end
  local spikes = m.VGroup()
  for _, y in ipairs({ -1, 1 }) do
    local base = p(0, y)
    local spike = m.Polygon(base + m.LEFT * 0.35, base + m.UP * 3.2 + m.LEFT * 0.06, base + m.UP * 3.2 + m.RIGHT * 0.06,
      base + m.RIGHT * 0.35, { stroke_width = 0, fill_opacity = 0.85 })
    spike:set_fill(y > 0 and m.TEAL or m.GREEN, 0.85)
    spikes:add(spike)
  end
  local label = m.Tex('F(s) = \\int_0^\\infty \\cos(t) e^{-st} dt', { font_size = 22 }):move_to(p(0, 2) + m.UP * 3.4)
  return m.VGroup(grid, spikes, label)
end

--- Part 3: the inverse transform's path up the plane, the result drawn
--- in red.
function I.part_three()
  local pl = plane(4)
  local path = C.curve(function(y) return pl:n2p(0.5 * sin(2.5 * y) * exp(-0.2 * y * y) + 0.1, y) end, -2, 2, 120,
    { stroke_color = m.RED, stroke_width = 3 })
  return m.VGroup(pl, path)
end

--- The three screens of the trilogy, with stills, laid out as in the
--- video's composite (square-ish, in a row below the middle).
function I.trilogy_screens()
  local screens = m.VGroup(
    m.Screen({ height = 4.2, aspect_ratio = 1, content = I.this_video }),
    m.Screen({ height = 4.2, aspect_ratio = 1, content = I.part_two }),
    m.Screen({ height = 4.2, aspect_ratio = 1, content = I.part_three }))
  screens:arrange(m.RIGHT, 0.6)
  screens:move_to(m.DOWN * 0.95)
  return screens
end

--- First half of this video: e^t's graph, the half turn of pi, e^{pi i}.
function I.first_half()
  local axes = m.Axes({ x_range = { -1, 3, 1 }, y_range = { 0, 8, 2 }, x_length = 3, y_length = 2.4,
    axis_config = { include_tip = false, stroke_width = 1.5 } })
  local graph = axes:plot(math.exp, { x_range = { -1, 2.05 } }):set_stroke(m.TEAL, 2)
  local tangent = m.Line(axes:c2p(-0.2, 0), axes:c2p(2.4, exp(1) * 2.2), { stroke_color = m.WHITE, stroke_width = 1 })
  local arc = m.Arc({ start_angle = 0, angle = PI, radius = 0.8, color = m.RED, stroke_width = 4 })
  local circle = m.Circle({ radius = 0.8, color = m.WHITE, stroke_width = 1 })
  local pi = m.Tex('\\pi', { color = m.RED, font_size = 30 }):next_to(arc, m.UP, 0.08)
  local circ = m.VGroup(circle, arc, pi)
  local i2 = m.Tex(C.c(m.BLUE, 'i') .. '^2 = -1', { font_size = 40 })
  local top = m.VGroup(m.VGroup(axes, graph, tangent), circ, i2):arrange(m.RIGHT, 0.6)
  local euler = m.Tex('e^{' .. C.c(m.RED, '\\pi') .. C.c(m.BLUE, 'i') .. '} = -1', { font_size = 48 })
  return m.VGroup(top, euler):arrange(m.DOWN, 0.4)
end

--- Second half: a table of springs started from different positions x0
--- and velocities v0.
function I.second_half()
  local table = m.VGroup()
  for row = 1, 5 do
    for col = 1, 5 do
      local x0, v0 = col - 3, 3 - row
      local cell = m.Rectangle({ width = 1.6, height = 0.9, stroke_color = m.GREY_B, stroke_width = 1 })
      cell:move_to(m.vec((col - 3) * 1.6, (3 - row) * 0.9, 0))
      local spring = m.SpringMassSystem({ x = 0.25 * x0, equilibrium_length = 0.9, equilibrium_position = m.ORIGIN,
        mass_width = 0.25, spring_radius = 0.06, n_spring_curls = 6 })
      spring:scale(0.9):move_to(cell)
      table:add(cell, spring)
      if row == 1 then
        table:add(m.Tex('x_0 = ' .. x0, { font_size = 18 }):next_to(cell, m.UP, 0.08))
      end
      if col == 1 then
        table:add(m.Tex('v_0 = ' .. v0, { font_size = 18, color = m.TEAL }):next_to(cell, m.LEFT, 0.08))
      end
    end
  end
  return table
end

--- The s-plane and the output plane of e^{st} that "Why" and "Wait, what
--- does this even mean?" are laid over. Returns the group and the e^{st}.
function I.why_planes()
  local left, right = plane(5), plane(5)
  m.VGroup(left, right):arrange(m.RIGHT, 1.2)
  local title = m.Text('Complex Plane', { font_size = 30 })
  title:next_to(left, m.UP, 0.1):align_to(left, m.LEFT)
  local dot = m.Dot(left:n2p(-0.5, 1), { color = m.YELLOW, radius = 0.07 })
  local dot_label = m.Tex('s = -0.5 + 1i', { font_size = 24, color = m.YELLOW }):next_to(dot, m.UR, 0.05)
  local spiral = C.curve(function(t)
    local r = exp(-0.5 * t)
    return right:n2p(1.5 * r * cos(t), 1.5 * r * sin(t))
  end, 0, 7, 160, { stroke_color = m.YELLOW, stroke_width = 2 })
  local vec = m.Arrow(right:n2p(0, 0), right:n2p(1.5, 0), { buff = 0, color = m.YELLOW, stroke_width = 4 })
  local est = m.Tex(C.est(), { font_size = 60 }):next_to(right, m.UP, 0.1):align_to(right, m.RIGHT)
  return m.VGroup(left, title, dot, dot_label, right, spiral, vec, est), est
end

return I
