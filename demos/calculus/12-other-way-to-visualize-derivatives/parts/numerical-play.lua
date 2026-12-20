-- NumericalPlayOnNumberLineFromOne and its variants: a dot hopping along a
-- number line as f(x) = 1 + 1/x is applied again and again (the
-- number-line versions of the calculator clips the video shows).
--
-- Adapted from 3Blue1Brown's "The other way to visualize derivatives"
-- (_2018/alt_calc.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local PHI = (1 + math.sqrt(5)) / 2

--- Points along the arc from `p` to `q` turning by `angle` (manim's
--- path_arc), `buff` short of each end.
local function arc_line(p, q, angle, buff)
  local mid = (p + q) / 2
  local d = q - p
  local len = math.sqrt(d[1] * d[1] + d[2] * d[2])
  if len < 1e-9 then return nil end
  local r = len / 2 / math.sin(math.abs(angle) / 2)
  local h = len / 2 / math.tan(math.abs(angle) / 2)
  local nx, ny = -d[2] / len, d[1] / len
  local sign = angle < 0 and -1 or 1
  local c = m.vec(mid[1] - sign * nx * h, mid[2] - sign * ny * h, 0)
  local a0 = math.atan2(p[2] - c[2], p[1] - c[1])
  local trim = buff / r
  local pts = {}
  local n = 40
  for i = 0, n do
    local t = trim + (math.abs(angle) - 2 * trim) * i / n
    local a = a0 + sign * t
    pts[#pts + 1] = { c[1] + r * math.cos(a), c[2] + r * math.sin(a), 0 }
  end
  return m.VMobject(pts, { color = m.WHITE, stroke_width = 3 })
end

return function(scene, cfg)
  scene:clear()
  local nl = cfg.number_line_config
  local number_line = m.NumberLine({ x_range = { nl.x_min, nl.x_max, nl.tick_frequency or 1 },
    unit_size = nl.unit_size, stroke_width = 3 })
  number_line:move_to(m.DOWN * 2)
  local numbers = {}
  for k = math.ceil(nl.x_min), math.floor(nl.x_max) do numbers[#numbers + 1] = k end
  number_line:add_numbers(numbers, { font_size = 36, include_zero = true })
  scene:add(number_line)

  -- add_phi_label
  local phi_point = number_line:n2p(PHI)
  local phi_dot = m.Dot(phi_point, { color = m.YELLOW })
  local arrow = m.Vector(m.DL)
  arrow:next_to(phi_point, m.UR, m.SMALL_BUFF)
  local phi_label = m.Tex('\\varphi = 1.618\\dots', { color = m.YELLOW })
  phi_label:next_to(arrow:get_start(), m.UP, m.SMALL_BUFF)
  scene:add(phi_dot, phi_label, arrow)
  if cfg.label_phi_bro then
    local new_point = number_line:n2p((1 - math.sqrt(5)) / 2)
    local bro_arrow = m.Vector(m.DR, { color = m.RED })
    bro_arrow:next_to(new_point, m.UL, m.SMALL_BUFF)
    local new_label = m.Tex('-\\frac{1}{\\varphi} = -0.618\\dots', { color = m.RED })
    new_label:next_to(bro_arrow:get_start(), m.UP, m.SMALL_BUFF):shift(m.RIGHT)
    scene:add(new_label, bro_arrow)
  end

  -- add_title
  local title = m.Tex('x \\rightarrow 1 + \\frac{1}{x}', { display = true })
  title:to_corner(m.UL)
  scene:add(title)

  -- bounce_around
  local value = cfg.starting_value
  local point = number_line:n2p(value)
  local dot = m.Dot(point, { color = m.RED, fill_opacity = 0.8 })
  local start_arrow = m.Vector(m.DR, { color = m.RED })
  start_arrow:next_to(point, m.UL, m.SMALL_BUFF)
  local start_here = m.TexText('Start here', { color = m.RED })
  start_here:next_to(start_arrow:get_start(), m.UP, m.SMALL_BUFF)
  scene:play(m.FadeIn(start_here), m.GrowArrow(start_arrow), m.GrowFromPoint(dot, start_arrow:get_start()))
  scene:play(m.FadeOut(start_here), m.FadeOut(start_arrow))
  scene:wait()
  local path_arc = -120 * math.pi / 180
  for _ = 1, cfg.n_jumps do
    local new_value = 1 + 1 / value
    local new_point = number_line:n2p(new_value)
    local arc = arc_line(point, new_point, path_arc, m.SMALL_BUFF)
    local anims = { dot:animate({ path_arc = path_arc }):move_to(new_point) }
    if arc then anims[#anims + 1] = m.ShowCreationThenDestruction(arc, { run_time = 1.5 }) end
    scene:play(unpack(anims))
    scene:wait(0.5)
    value, point = new_value, new_point
  end
end
