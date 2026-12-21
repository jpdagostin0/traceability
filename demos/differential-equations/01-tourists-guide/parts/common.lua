-- Shared constructs of DE1 (_2019/diffyq/part1/shared_constructs.py):
-- the damped pendulum ODE, the period formula, column vectors, the love
-- hearts and a few colours and backgrounds the scenes share.
--
-- Adapted from 3Blue1Brown's "Differential equations, a tourist's guide"
-- (_2019/diffyq/part1/ of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local C = {}
local PI = math.pi

--- `#rrggbb` of a manim colour, for \textcolor.
function C.hex(c) return string.format('#%06X', m.interpolate_color(c, c, 0)) end

--- TeX coloured with `\textcolor` (braced, as MathJax needs).
function C.col(c, tex) return '{\\textcolor{' .. C.hex(c) .. '}{' .. tex .. '}}' end

C.THETA = C.col(m.BLUE, '\\theta')
C.THETA_DOT = C.col(m.RED, '\\dot\\theta')
C.THETA_DDOT = C.col(m.YELLOW, '\\ddot\\theta')
C.L = C.col(m.BLUE, 'L')
C.G = C.col(m.YELLOW, 'g')

--- get_ode(): theta'' = -mu theta' - g/L sin(theta), in four parts.
function C.get_ode(opts)
  return m.Tex(C.THETA_DDOT .. '(t)', '=', '-\\mu ' .. C.THETA_DOT .. '(t)',
    '-{g \\over L} \\sin\\big(' .. C.THETA .. '(t)\\big)', opts or {})
end

--- get_period_formula(): 2 pi sqrt(L / g) with L blue and g yellow.
function C.get_period_formula()
  return m.Tex('2\\pi', '\\sqrt{\\,' .. C.L .. '/' .. C.G .. '}')
end

--- A column vector of TeX entries (get_vector_symbol).
function C.get_vector_symbol(...)
  local rows = {}
  for i, tex in ipairs({ ... }) do rows[i] = { tex } end
  return m.Matrix(rows, { include_background_rectangle = true, h_buff = 0.6, v_buff = 0.8 })
end

--- The pendulum's phase-space field (pendulum_vector_field_func).
function C.pendulum_field(mu, g, L)
  return function(p) return m.pendulum_vector_field_func(p, mu, g, L) end
end

--- A filled heart of height 1 (the classic parametric heart curve).
function C.heart(color)
  local pts = {}
  for i = 0, 64 do
    local t = 2 * PI * i / 64
    local x = 16 * math.sin(t) ^ 3
    local y = 13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t)
    pts[#pts + 1] = m.vec(x, y, 0)
  end
  local heart = m.VMobject(pts, { color = color, fill_color = color, fill_opacity = 1, stroke_width = 1 })
  heart:set_height(1):move_to(m.ORIGIN)
  return heart
end

--- get_heart_var(i): a heart (blue 1, green 2) with its index.
function C.get_heart_var(index)
  local color = index == 1 and m.BLUE_C or m.GREEN
  local heart = C.heart(color):set_height(0.45)
  local n = m.Tex(tostring(index)):scale(0.7)
  n:next_to(heart, m.RIGHT, 0.04):align_to(heart, m.DOWN):shift(0.12 * m.DOWN)
  local g = m.VGroup(heart, n)
  g.heart_color = color
  return g
end

--- get_heart_var_deriv(i): d(heart_i)/dt.
function C.get_heart_var_deriv(index)
  -- d and a heart as tall as it over dt, the bar as wide as d and the heart
  -- (the video's d<heart>/dt).
  local heart = C.get_heart_var(index):scale(1.6)
  local d = m.Tex('d'):scale(2)
  local num = m.VGroup(d, heart):arrange(m.RIGHT, 0.06)
  heart:align_to(d, m.DOWN)
  local bar = m.Line(m.LEFT, m.RIGHT, { stroke_width = 3 })
  bar:set_width(num:get_width() + 0.1)
  local dt = m.Tex('dt'):scale(2)
  m.VGroup(num, bar, dt):arrange(m.DOWN, 0.12)
  local frac = m.VGroup(d, bar, dt)
  local g = m.VGroup(frac, heart)
  g.heart = heart
  return g
end

--- get_love_equation1/2: d(h1)/dt = a h2, d(h2)/dt = -b h1.
function C.get_love_equation(which)
  local a, b = which == 1 and 1 or 2, which == 1 and 2 or 1
  local eq = m.VGroup(C.get_heart_var_deriv(a), m.Tex('='):scale(2),
    m.Tex(which == 1 and 'a' or '-b'):scale(2), C.get_heart_var(b))
  eq:arrange(m.RIGHT)
  return eq
end

--- A grey (GREY_E) background big enough for the reader's pane.
function C.grey_background()
  return m.Rectangle({ width = 60, height = 40, fill_color = m.GREY_E, fill_opacity = 1, stroke_width = 0 })
    :set_z_index(-100)
end

--- Clears the scene and resets the camera to manim's default frame.
function C.reset(scene)
  scene:clear()
  scene:set_camera_orientation({ zoom = 1, focus = m.ORIGIN })
end

--- The scene time being drawn (or the scene's time while building): for
--- `always_redraw` builders that change at a moment of the timeline.
function C.now(scene) return m.frame_time(scene.time) end

--- manim's DashedVMobject of the polyline through `pts`: `num_dashes`
--- separate dashes (cheaper to draw than a long dashed path).
function C.dashed_curve(pts, num_dashes, opts)
  local lengths, total = { 0 }, 0
  for i = 2, #pts do
    local d = pts[i] - pts[i - 1]
    total = total + math.sqrt(d[1] * d[1] + d[2] * d[2] + d[3] * d[3])
    lengths[i] = total
  end
  local function at(s)
    local lo, hi = 1, #pts
    while hi - lo > 1 do
      local mid = math.floor((lo + hi) / 2)
      if lengths[mid] <= s then lo = mid else hi = mid end
    end
    local seg = lengths[hi] - lengths[lo]
    local f = seg > 0 and (s - lengths[lo]) / seg or 0
    return pts[lo] + (pts[hi] - pts[lo]) * f, lo, hi
  end
  local g = m.VGroup()
  local step = total / num_dashes
  for k = 0, num_dashes - 1 do
    local a, b = k * step, (k + 0.5) * step
    local pa, _, ia = at(a)
    local pb, lb = at(b)
    local dash = { pa }
    for i = ia, lb do dash[#dash + 1] = pts[i] end
    dash[#dash + 1] = pb
    g:add(m.VMobject(dash, opts))
  end
  return g
end

--- The scene's current mobjects, to `resume` after a cutaway.
function C.stash(scene)
  local saved = {}
  for i, mob in ipairs(scene.mobjects) do saved[i] = mob end
  return saved
end

--- Clears the scene and puts `saved` back as it was.
function C.resume(scene, saved)
  scene:clear()
  scene.mobjects = {}
  for i, mob in ipairs(saved) do scene.mobjects[i] = mob end
  scene:add()
end

C.PI = PI
return C
