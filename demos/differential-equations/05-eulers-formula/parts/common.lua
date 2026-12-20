-- Shared helpers for the parts of "The physics of Euler's formula": colours,
-- complex arithmetic, coloured TeX, a scene clock for time-driven updaters,
-- frame moves and the 3Blue1Brown-style staging used across the video.
--
-- Adapted from 3Blue1Brown's "The Physics of Euler's Formula | Laplace
-- Transform Prelude" (_2025/laplace/*.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

local C = {}
local exp, cos, sin, sqrt = math.exp, math.cos, math.sin, math.sqrt

C.PI, C.TAU, C.DEG = math.pi, 2 * math.pi, math.pi / 180
C.S_COLOR, C.T_COLOR = m.YELLOW, m.BLUE
C.VELOCITY_COLOR, C.POSITION_COLOR, C.CONST_COLOR = m.GREEN, m.BLUE, m.YELLOW

--- `e^{(a + bi) t}` as re, im.
function C.cexp(a, b, t)
  t = t or 1
  local r = exp(a * t)
  return r * cos(b * t), r * sin(b * t)
end

--- `r e^{i theta}` as re, im.
function C.polar(r, theta) return r * cos(theta), r * sin(theta) end

--- `(a + bi)(c + di)` as re, im.
function C.cmul(a, b, c, d) return a * c - b * d, a * d + b * c end

--- Hex string of a colour, for `\textcolor`.
function C.hex(color) return string.format('#%06X', m.interpolate_color(color, color, 0)) end

--- `tex` coloured (braced, so it is safe after `^` or `_`).
function C.c(color, tex) return '{\\textcolor{' .. C.hex(color) .. '}{' .. tex .. '}}' end

--- The coef colours of x, x', x'' (TEAL to RED, manim's get_coef_colors).
C.COEF = m.color_gradient({ m.TEAL, m.RED }, 3)

--- `e^{st}` with s yellow and t blue.
function C.est(s, t)
  return 'e^{' .. C.c(C.S_COLOR, s or 's') .. C.c(C.T_COLOR, t or 't') .. '}'
end

--- A fresh shot: nothing on screen, the camera back on the default frame.
function C.fresh(scene)
  scene:clear()
  scene:set_camera_orientation({ focus = m.ORIGIN, zoom = 1 })
end

--- Moves the frame to centre `center` and height `height` (manim's
--- `frame.animate.move_to(...).set_height(...)`), with `added_anims`.
function C.frame_to(scene, center, height, opts)
  opts = opts or {}
  scene:move_camera({ focus = center, zoom = m.FRAME_HEIGHT / (height or m.FRAME_HEIGHT),
    run_time = opts.run_time or 1, added_anims = opts.added_anims, rate_func = opts.rate_func })
end

--- Moves the frame there at once.
function C.frame_at(scene, center, height)
  scene:set_camera_orientation({ focus = center, zoom = m.FRAME_HEIGHT / (height or m.FRAME_HEIGHT) })
end

--- Plays `anims` while `clock` (a ValueTracker of time) runs on linearly by
--- `duration` at `rate` (1): manim's `t_tracker.add_updater(dt)` while the
--- scene waits or plays.
function C.tick(scene, clock, duration, anims, rate)
  local list = { m.ChangeValue(clock, clock.value + duration * (rate or 1), { run_time = duration, rate_func = m.linear }) }
  for _, a in ipairs(anims or {}) do list[#list + 1] = a end
  -- Other animations keep their own run times (manimgl).
  scene:play(unpack(list))
end

--- A polyline through `f(t)` (a point) for t in [t0, t1], `n` samples.
function C.curve(f, t0, t1, n, opts)
  local pts = {}
  n = n or 100
  if t1 <= t0 then return m.VMobject({ f(t0), f(t0) }, opts) end
  for i = 0, n do pts[#pts + 1] = f(t0 + (t1 - t0) * i / n) end
  return m.VMobject(pts, opts)
end

--- An equation as a row of separate Tex terms (Tex parts share the whole
--- expression's box, so boxes and braces around a part need terms of their
--- own). Each term gets the same hairline strut so the baselines line up; `opts.center`
--- centres them instead (for rows with fractions). `opts.buff` (0.08).
function C.row(terms, opts)
  opts = opts or {}
  local g = m.VGroup()
  for _, t in ipairs(terms) do
    -- A hairline rule as the strut: phantoms draw nothing, so they would not
    -- count towards the term's box.
    local tex = opts.center and t or ('\\rule[-0.3em]{0.01pt}{1.15em}' .. t)
    g:add(m.Tex(tex, { font_size = opts.font_size, display = opts.display, color = opts.color }))
  end
  g:arrange(m.RIGHT, opts.buff or 0.08, { aligned_edge = not opts.center and m.DOWN or nil })
  return g
end

--- A placeholder card for footage the port cannot show (photos, other
--- channels' thumbnails, clips from another video).
function C.card(title, caption, opts)
  opts = opts or {}
  return m.ImageMobject(title, { caption = caption, height = opts.height or 2.2, aspect = opts.aspect or 16 / 9 })
end

--- A text label with a dark backing.
function C.backed(mob, buff)
  mob:add_background_rectangle({ buff = buff or 0.08, fill_opacity = 0.85 })
  return mob
end

return C
