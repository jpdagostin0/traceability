-- Helpers shared by the parts: the field functions of _2018/div_curl.py,
-- charged particles, the IntroduceVectorField staging (plane, title) and
-- the stream line settings.
--
-- Adapted from 3Blue1Brown's "Divergence and curl" (_2018/div_curl.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

local D = {}

D.FOX_COLOR = '#DF7F20'
D.RABBIT_COLOR = '#C6D6EF'

--- four_swirls_function: 0.05 (y^3 - 4y, x^3 - 16x).
function D.four_swirls_function(p)
  local x, y = p[1], p[2]
  return m.vec(0.05 * (y ^ 3 - 4 * y), 0.05 * (x ^ 3 - 16 * x), 0)
end

--- get_force_field_func: inverse-square pulls (strength < 0) or pushes
--- toward each { center, strength }, softened inside `radius` (0.5).
function D.get_force_field_func(pairs_, radius)
  radius = radius or 0.5
  return function(p)
    local rx, ry = 0, 0
    for _, cs in ipairs(pairs_) do
      local c, strength = cs[1], cs[2]
      local tx, ty = c[1] - p[1], c[2] - p[2]
      local n = math.sqrt(tx * tx + ty * ty)
      if n > 0 then
        local k = n < radius and 1 / radius ^ 3 or 1 / n ^ 3
        rx, ry = rx - strength * tx * k, ry - strength * ty * k
      end
    end
    return m.vec(rx, ry, 0)
  end
end

--- divergence(f): dFx/dx + dFy/dy by forward differences. (The original's
--- helper stepped right for both terms; this is the divergence it names.)
function D.divergence(f, dt)
  dt = dt or 1e-5
  return function(p)
    local v = f(p)
    local vx = f(p + m.vec(dt, 0, 0))
    local vy = f(p + m.vec(0, dt, 0))
    return (vx[1] - v[1]) / dt + (vy[2] - v[2]) / dt
  end
end

--- two_d_curl(f): dFy/dx - dFx/dy.
function D.two_d_curl(f, dt)
  dt = dt or 1e-5
  return function(p)
    local v = f(p)
    local vx = f(p + m.vec(dt, 0, 0))
    local vy = f(p + m.vec(0, dt, 0))
    return (vx[2] - v[2]) / dt - (vy[1] - v[1]) / dt
  end
end

-- Complex numbers as { re, im } pairs.
local function cmul(a, b) return { a[1] * b[1] - a[2] * b[2], a[1] * b[2] + a[2] * b[1] } end
local function cdiv(a, b)
  local d = b[1] * b[1] + b[2] * b[2]
  return { (a[1] * b[1] + a[2] * b[2]) / d, (a[2] * b[1] - a[1] * b[2]) / d }
end
local function csqrt(a)
  local r = math.sqrt(math.sqrt(a[1] * a[1] + a[2] * a[2]))
  local th = math.atan2(a[2], a[1]) / 2
  return { r * math.cos(th), r * math.sin(th) }
end

--- joukowsky_map: z + 1/z.
function D.joukowsky_map(z)
  if z[1] == 0 and z[2] == 0 then return { 0, 0 } end
  local inv = cdiv({ 1, 0 }, z)
  return { z[1] + inv[1], z[2] + inv[2] }
end

--- inverse_joukowsky_map: the branch with |z| >= 1 on the right half.
function D.inverse_joukowsky_map(w)
  local u = w[1] >= 0 and 1 or -1
  local s = csqrt({ w[1] * w[1] - w[2] * w[2] - 4, 2 * w[1] * w[2] })
  return { (w[1] + u * s[1]) / 2, (w[2] + u * s[2]) / 2 }
end

--- cylinder_flow_vector_field: the conjugate of (z + 1/z)' = 1 - 1/z^2,
--- flow past the unit disc.
function D.cylinder_flow_vector_field(p)
  local x, y = p[1], p[2]
  local r4 = (x * x + y * y) ^ 2
  if r4 < 1e-12 then return m.vec(0, 0, 0) end
  return m.vec(1 - (x * x - y * y) / r4, -2 * x * y / r4, 0)
end

--- PureAirfoilFlow's field: the cylinder flow carried through the shifted
--- Joukowsky map, by a numerical derivative.
function D.airfoil_flow_vector_field(p)
  local w = { -0.1, 0.2 }
  local n = math.sqrt((w[1] - 1) ^ 2 + w[2] ^ 2)
  local function f(z)
    local inv = D.inverse_joukowsky_map(z)
    return D.joukowsky_map({ inv[1] - w[1] / n, inv[2] - w[2] / n })
  end
  local z = { p[1], p[2] }
  local dt = 1e-6
  local a, b = f(z), f({ z[1] + dt, z[2] })
  local d = { (b[1] - a[1]) / dt, (b[2] - a[2]) / dt }
  return m.vec(d[1], -d[2], 0)
end

D.cmul, D.cdiv = cmul, cdiv

--- get_charged_particles: a filled circle with its sign.
function D.get_charged_particle(color, sign, radius)
  radius = radius or 0.1
  local circle = m.Circle({ radius = radius, stroke_color = m.WHITE, stroke_width = 0.5, fill_color = color, fill_opacity = 0.8 })
  local mark = m.Tex(sign)
  mark:set_width(0.5 * circle:get_width())
  mark:move_to(circle)
  local result = m.VGroup(circle, mark)
  result.radius = radius
  return result
end

function D.get_proton(radius) return D.get_charged_particle(m.RED, '+', radius or 0.1) end
function D.get_electron(radius) return D.get_charged_particle(m.BLUE, '-', radius or 0.05) end

--- IntroduceVectorField.add_plane: a NumberPlane with coordinates.
function D.add_plane(scene)
  local plane = m.NumberPlane()
  plane:add_coordinates()
  scene:add(plane)
  return plane
end

--- IntroduceVectorField.add_title: `text` ("Vector field") on an opaque backing.
function D.add_title(scene, text)
  local title = m.TexText(text or 'Vector field')
  title:scale(1.5)
  title:to_edge(m.UP, m.MED_SMALL_BUFF)
  title:add_background_rectangle({ opacity = 1, buff = m.SMALL_BUFF })
  scene:add_foreground_mobjects(title)
  return title
end

-- IntroduceVectorField.CONFIG.vector_field_config.
D.vector_field_config = { delta_x = 0.5, delta_y = 0.5 }

--- Stream lines and their animation for `func`. The original seeds lines
--- every 1/8 to 1/4 unit; this keeps one per `delta` (0.6) unit, jittered,
--- so a frame stays a few hundred flashes.
function D.stream(func, opts)
  opts = opts or {}
  local cfg = opts.start_points_generator_config or {}
  cfg.delta_x = cfg.delta_x or opts.delta or 0.6
  cfg.delta_y = cfg.delta_y or opts.delta or 0.6
  local lines = m.StreamLines(func, {
    start_points_generator_config = cfg,
    start_points_generator = opts.start_points_generator,
    virtual_time = opts.virtual_time or 3,
    min_magnitude = opts.min_magnitude, max_magnitude = opts.max_magnitude,
    colors = opts.colors, stroke_width = opts.stroke_width,
    color_lines_by_magnitude = opts.color_lines_by_magnitude,
    random_seed = opts.random_seed,
  })
  local anim = m.AnimatedStreamLines(lines, {
    line_anim_class = opts.line_anim_class, warm_up = opts.warm_up, run_time = opts.run_time,
    time_width = opts.time_width,
  })
  return lines, anim
end

--- A copy of the group with its submobjects in a seeded random order
--- (manim's `shuffle`).
function D.shuffle(group, seed)
  local s = seed or 3
  local list = {}
  for i, sub in ipairs(group.submobjects) do list[i] = sub end
  for i = #list, 2, -1 do
    s = (s * 16807) % 2147483647
    local j = s % i + 1
    list[i], list[j] = list[j], list[i]
  end
  group.submobjects = list
  return group
end

--- A seeded normal sampler (Box-Muller on an LCG): `normal(sigma)`.
function D.normal_source(seed)
  local s = seed or 1
  local function uniform()
    s = (s * 16807) % 2147483647
    return (s - 1) / 2147483646
  end
  return function(sigma)
    local u1, u2 = math.max(uniform(), 1e-9), uniform()
    return sigma * math.sqrt(-2 * math.log(u1)) * math.cos(2 * math.pi * u2)
  end
end

--- A live number: `value()` typeset with `places` decimals (and a sign
--- with `include_sign`) on a backing, placed by `place(mob)` each frame.
function D.live_decimal(value, place, opts)
  opts = opts or {}
  return m.always_redraw(function()
    local v = value()
    local d = m.DecimalNumber(v, { num_decimal_places = opts.places or 2, include_sign = opts.include_sign,
      color = opts.color })
    if opts.scale then d:scale(opts.scale) end
    if opts.background ~= false then d:add_background_rectangle() end
    place(d)
    return d
  end)
end

--- Earth and Moon stand-ins for the original's photos: shaded discs.
function D.earth(radius)
  local r = radius or 1
  local disc = m.Circle({ radius = r, stroke_width = 0, fill_color = m.BLUE_D, fill_opacity = 1 })
  local land = m.VGroup(
    m.Ellipse({ width = 0.9 * r, height = 0.6 * r, stroke_width = 0, fill_color = m.GREEN_D, fill_opacity = 1 }):shift(m.vec(-0.3 * r, 0.25 * r, 0)),
    m.Ellipse({ width = 0.6 * r, height = 0.9 * r, stroke_width = 0, fill_color = m.GREEN_D, fill_opacity = 1 }):shift(m.vec(0.35 * r, -0.3 * r, 0)))
  return m.VGroup(disc, land)
end

function D.moon(radius)
  local r = radius or 0.5
  return m.VGroup(
    m.Circle({ radius = r, stroke_width = 0, fill_color = m.GREY_B, fill_opacity = 1 }),
    m.Circle({ radius = 0.25 * r, stroke_width = 0, fill_color = m.GREY_D, fill_opacity = 1 }):shift(m.vec(0.3 * r, 0.2 * r, 0)),
    m.Circle({ radius = 0.15 * r, stroke_width = 0, fill_color = m.GREY_D, fill_opacity = 1 }):shift(m.vec(-0.35 * r, -0.3 * r, 0)))
end

return D
