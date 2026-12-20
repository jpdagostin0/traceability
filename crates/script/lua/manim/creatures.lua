-- Pi creatures for the ports of 3Blue1Brown's videos (the `custom/characters`
-- extensions, not manim itself), drawn from scratch: the body is the math
-- italic pi glyph of New Computer Modern (SIL Open Font License; the
-- creatures in the videos are Computer Modern's pi too), its bar ends bent
-- into arms per mood; eyes, pupils and mouths are simple parametric shapes
-- placed and sized like manim's PiCreature (eyes resting on the bar,
-- pupils 0.4 of the eye with a highlight, `look` moving them to the rim).
-- Fields and methods follow manim (`body`, `eyes`, `mouth`, `change_mode`,
-- `look_at`, `blink`), so scenes port line by line. Also here: speech
-- bubbles, the teacher-and-students staging, the video series icons, the
-- car and the opening quote.

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local cos, sin, sqrt, max, min, abs, PI = math.cos, math.sin, math.sqrt, math.max, math.min, math.abs, math.pi
local tovec, vec, normalize, norm = I.tovec, I.vec, I.normalize, I.norm

-- The glyph outline (font units, y up), from MathJax's NewCM font data.
local GLYPH = '524 431L194 431C153 431 117 415 88 384C74 369 27 305 27 292C31 285 31 279 43 279C50 279 56 283 62 292'
  .. 'C94 341 135 366 184 366L235 366C212 279 170 172 110 45C105 33 102 24 102 19C102-1 113-11 134-11C153-11 167 0 176 21'
  .. 'C194 78 207 122 214 152L269 366L372 366C345 247 331 164 331 117C331 68 342-11 379-11C400-11 423 9 423 30'
  .. 'C423 35 421 43 417 53C398 100 389 153 389 214C389 261 395 312 406 366L515 366C550 366 567 378 567 403'
  .. 'C567 426 549 431 524 431'

-- Geometry in glyph units. The bar's top is y = 431; the eyes (radius R,
-- their centres EYE_DX apart) rest on it, cut flat at 0.6 R below their
-- centres, as in the 3b1b designs.
local R = 35
local EYE_DX = 96
local EYE_X = 322
local CHORD = 0.606
local EYE_Y = 431 + CHORD * R
local TOP = EYE_Y + R -- the plain creature's top (eyes)
local BOTTOM = -11
-- Arms: the bar beyond these x bends about a pivot on the bar's centre line.
local LEFT_PIVOT, RIGHT_PIVOT, BAR_Y = 215, 430, 398.5

-- Outline points with the arm each belongs to (1 left, 2 right).
local base_outline
local function outline()
  if base_outline then return base_outline end
  local pts, arm = {}, {}
  local seg, x, y = 0, nil, nil
  local nums, cmds = {}, {}
  for c, args in GLYPH:gsub('^', 'M'):gmatch('([MLC])([^MLC]*)') do
    local list = {}
    for n in args:gmatch('-?%d+%.?%d*') do list[#list + 1] = tonumber(n) end
    cmds[#cmds + 1], nums[#nums + 1] = c, list
  end
  local right_start
  for k, c in ipairs(cmds) do
    local a = nums[k]
    seg = seg + 1
    if c == 'M' then
      x, y = a[1], a[2]
      pts[#pts + 1] = { x, y }
    elseif c == 'L' then
      local tx, ty = a[1], a[2]
      if tx == 515 then right_start = #pts end
      local n = max(1, math.floor(math.sqrt((tx - x) ^ 2 + (ty - y) ^ 2) / 14))
      for j = 1, n do pts[#pts + 1] = { x + (tx - x) * j / n, y + (ty - y) * j / n } end
      x, y = tx, ty
    else
      local n = 7
      for j = 1, n do
        local s = j / n
        local p, q, r, t = (1 - s) ^ 3, 3 * (1 - s) ^ 2 * s, 3 * (1 - s) * s * s, s ^ 3
        pts[#pts + 1] = { p * x + q * a[1] + r * a[3] + t * a[5], p * y + q * a[2] + r * a[4] + t * a[6] }
      end
      x, y = a[5], a[6]
    end
    if k == 7 then
      -- After `L235 366` (the bar's underside on the left): the left leg starts.
      for i = 1, #pts do
        if pts[i][1] < LEFT_PIVOT then arm[i] = 1 end
      end
    end
  end
  table.remove(pts) -- the path closes on its first point
  for i = 1, #pts do
    if pts[i][1] > RIGHT_PIVOT and (i >= right_start or pts[i][2] > 420) then arm[i] = 2 end
  end
  local first, last
  for i = 1, #pts do
    if arm[i] == 1 then first, last = first or i, i end
  end
  base_outline = { pts = pts, arm = arm, left = { first, last } }
  return base_outline
end

-- Bends the bar beyond `pivot` by `angle` (radians, positive up): the
-- outer `zone` (0..1, 1 by default) of the arm bends with a constant
-- curvature (a wrist or elbow), the rest stays straight. `out` is -1 for
-- the left arm.
local function bend(px, py, pivot, out, angle, zone)
  local d = (px - pivot) * out
  local h = py - BAR_Y
  local length = out < 0 and (pivot - 27) or (567 - pivot)
  local d0 = length * (1 - (zone or 1))
  if d <= d0 or abs(angle) < 1e-6 then return px, py end
  local k = angle / (length - d0)
  local phi = k * (d - d0)
  local cx, cy = d0 + sin(phi) / k, (1 - cos(phi)) / k
  -- Normal of the bent centre line at phi (up for phi = 0).
  local nx, ny = -sin(phi), cos(phi)
  return pivot + out * (cx + nx * h), BAR_Y + cy + ny * h
end

-- Moods: `l`/`r` the eyelids (the lid's height above the eye's centre, in
-- eye radii, as c0 + c1 u + c2 u^2 across the eye, u in -1..1), `m` the
-- mouth (centre x and width in eye radii from the eyes' centre, then the
-- top and bottom edges' heights as quadratics in u), `a` the arms' bends
-- in degrees (left, right; positive raises the hand), the outer share of
-- each arm that bends (1, all of it, by default) and whether the left arm
-- is a plain bar instead of the glyph's hanging curl. Bends keep a radius
-- above half the bar's thickness and the glyph's curl is never bent far:
-- a self-overlapping outline fills with holes (blobs by the face).
-- Measured against the creatures in the videos.
local MODES = {
  plain = { m = { 0.03, 1.55, -1.64, 0.01, 0.01, -1.80, 0.01, 0 }, a = { 0, 0 } },
  pondering = { l = { 0.65, -0.01, -0.18 }, r = { 0.67, -0.03, -0.2 }, m = { -0.96, 0.91, -1.49, -0.01, -0.02, -1.64, 0, 0 }, a = { -155, 0, 1, 1, true } },
  thinking = { l = { 0.44, 0.03, -0.04 }, r = { 0.47, 0.04, -0.03 }, m = { -1.14, 0.91, -1.57, -0.07, 0.12, -1.72, -0.05, 0.07 }, a = { -155, 0, 1, 1, true } },
  confused = { l = { 0.56, 0, -0.39 }, r = { 0.93, 0.15, -0.36 }, m = { -1.09, 0.96, -1.25, -0.06, -0.05, -1.44, -0.03, -0.06 }, a = { 200, 0, 1, 1, true } },
  raise_right_hand = { m = { 0.79, 0.7, -1.39, 0, 0.01, -1.54, 0.01, 0 }, a = { 0, 60 } },
  raise_left_hand = { m = { -1.29, 0.72, -1.49, 0, 0.01, -1.64, 0.01, 0 }, a = { 60, 0, 1, 1, true } },
  happy = { m = { -0.09, 1.79, -1.48, -0.05, 0.33, -1.67, -0.07, 0.28 }, a = { 0, 0 } },
  sassy = { l = { 0.8, -0.03, -0.28 }, m = { -0.16, 1.07, -1.35, -0.11, -0.14, -1.61, -0.04, -0.07 }, a = { -120, 0, 1, 1, true } },
  erm = { l = { 0.75, 0, -0.44 }, m = { -1.12, 0.68, -1.38, -0.03, -0.03, -1.68, 0.03, 0.04 }, a = { -70, 0 } },
  hooray = { m = { -0.14, 1.48, -1.36, 0.01, 0.02, -1.81, 0, 0.18 }, a = { 95, 90, 1, 1, true } },
  angry = { l = { 0.72, -0.13, -0.48 }, r = { 0.71, 0.1, -0.45 }, m = { -0.62, 1.29, -1.35, 0.03, -0.16, -1.51, 0.05, -0.19 }, a = { 35, 35, 1, 1, true } },
  hesitant = { l = { 0.82, 0.04, -0.3 }, r = { 0.85, -0.01, -0.31 }, m = { -1.18, 0.97, -1.46, -0.03, -0.03, -1.68, 0.01, 0.05 }, a = { -130, 0, 1, 1, true } },
  tease = { l = { 0.68, 0.04, -0.29 }, r = { 0.69, 0.01, -0.35 }, m = { -1, 0.83, -1.54, 0, 0.13, -1.7, 0.02, 0.06 }, a = { -130, 0, 1, 1, true } },
  guilty = { l = { 0.67, 0.01, -0.34 }, r = { 0.72, -0.05, -0.4 }, m = { 0.03, 1.44, -1.44, 0, 0.01, -1.59, 0.01, 0 }, a = { -100, -20, 1, 1, true } },
  speaking = { m = { -0.11, 1.54, -1.36, -0.03, -0.01, -1.83, 0.14, 0.12 }, a = { -10, 20, 0.5, 0.5 } },
  maybe = { l = { 0.63, 0.05, -0.44 }, m = { -1.13, 1, -1.29, -0.05, 0.02, -1.5, -0.01, 0.02 }, a = { 50, 50, 1, 1, true } },
  tired = { l = { 0.49, 0.03, -0.37 }, r = { 0.5, -0.03, -0.36 }, m = { 0.02, 1.43, -1, 0, 0.01, -1.1, 0.01, -0.05 }, a = { -140, -10, 1, 1, true } },
  surprised = { m = { -0.01, 1.42, -1.41, -0.01, -0.08, -1.92, -0.01, 0.16 }, a = { 40, 40, 1, 1, true } },
  horrified = { m = { 0.05, 1.44, -1.28, -0.02, -0.16, -1.62, 0.01, -0.01 }, a = { 30, 30, 1, 1, true } },
  shruggie = { l = { 0.95, 0.06, -0.45 }, m = { 0.02, 1.32, -1.49, 0.34, 0.28, -1.75, 0.21, 0.23 }, a = { 80, 80, 1, 1, true } },
  pleading = { l = { 0.9, 0.06, -0.46 }, r = { 0.9, -0.05, -0.43 }, m = { -0.18, 1.39, -1.36, 0.02, -0.08, -1.71, 0.04, -0.02 }, a = { 50, 50, 1, 1, true } },
  sad = { l = { 0.87, 0.2, -0.35 }, r = { 0.83, -0.12, -0.44 }, m = { 0.03, 1.44, -1.31, 0.01, -0.13, -1.48, 0.01, -0.17 }, a = { -100, -15, 1, 1, true } },
  well = { l = { 0.93, 0.05, -0.28 }, m = { -0.41, 1.07, -1.46, 0.02, 0.13, -1.69, 0.04, 0.1 }, a = { -100, 0, 1, 1, true } },
  dejected = { l = { 0.53, 0.01, -0.27 }, r = { 0.53, 0.01, -0.27 }, m = { 0.02, 1.44, -1.18, 0.01, -0.05, -1.33, 0.01, -0.06 }, a = { -140, -30, 1, 1, true } },
  concentrating = { l = { 0.45, -0.04, -0.02 }, r = { 0.46, 0.04, -0.03 }, m = { -0.53, 1.1, -1.49, -0.04, 0.04, -1.69, -0.03, 0.09 }, a = { -155, 0, 1, 1, true } },
  concerned_musician = { l = { 0.7, 0.23, -0.13 }, r = { 0.7, -0.27, -0.12 }, m = { -1, 1.02, -1.27, -0.07, -0.06, -1.47, -0.07, -0.08 }, a = { -100, 0, 1, 1, true } },
}
I.PI_CREATURE_MODES = MODES

local function mode_of(name) return MODES[name] or MODES.plain end

-- The left arm as a plain bar with a round end (for raised hands, where
-- the glyph's hanging curl would point sideways), `n` points from the top
-- edge at the pivot round the end to the bottom edge.
local function straight_left_arm(n)
  local r, tip = (431 - 366) / 2, 70
  local top, arc = LEFT_PIVOT - tip, PI * r
  local total = 2 * top + arc
  local out = {}
  for j = 0, n - 1 do
    local s = total * j / (n - 1)
    if s <= top then
      out[#out + 1] = { LEFT_PIVOT - s, 431 }
    elseif s <= top + arc then
      local a = PI / 2 + (s - top) / r
      out[#out + 1] = { tip + r * cos(a), BAR_Y + r * sin(a) }
    else
      out[#out + 1] = { tip + (s - top - arc), 366 }
    end
  end
  return out
end

local function body_points(mode)
  local o = outline()
  local left, right = mode.a[1] * PI / 180, mode.a[2] * PI / 180
  local plain_arm = mode.a[5] and straight_left_arm(o.left[2] - o.left[1] + 1)
  local out = {}
  for i, p in ipairs(o.pts) do
    local x, y = p[1], p[2]
    if o.arm[i] == 1 then
      if plain_arm then x, y = plain_arm[i - o.left[1] + 1][1], plain_arm[i - o.left[1] + 1][2] end
      x, y = bend(x, y, LEFT_PIVOT, -1, left, mode.a[3])
    elseif o.arm[i] == 2 then
      x, y = bend(x, y, RIGHT_PIVOT, 1, right, mode.a[4])
    end
    out[#out + 1] = { x, y }
  end
  return out
end

local IRIS_N = 48
-- An eye's outline: a circle cut flat below and by the lid above.
local function iris_points(cx, lid)
  local out = {}
  for i = 0, IRIS_N - 1 do
    local a = PI / 2 + 2 * PI * i / IRIS_N
    local u, v = cos(a), sin(a)
    v = max(v, -CHORD)
    if lid then
      local top = lid[1] + lid[2] * u + lid[3] * u * u
      v = min(v, max(top, -CHORD + 0.02))
    end
    out[#out + 1] = { cx + R * u, EYE_Y + R * v }
  end
  return out
end

local MOUTH_N = 16
local function mouth_points(mode)
  local mx, w = mode.m[1], mode.m[2]
  local out = {}
  local function edge(c0, c1, c2, u) return EYE_Y + R * (c0 + c1 * u + c2 * u * u) end
  for i = 0, MOUTH_N do
    local u = -1 + 2 * i / MOUTH_N
    out[#out + 1] = { EYE_X + R * (mx + u * w / 2), edge(mode.m[3], mode.m[4], mode.m[5], u) }
  end
  for i = MOUTH_N - 1, 1, -1 do
    local u = -1 + 2 * i / MOUTH_N
    -- The ends meet in a point.
    local top, bottom = edge(mode.m[3], mode.m[4], mode.m[5], u), edge(mode.m[6], mode.m[7], mode.m[8], u)
    out[#out + 1] = { EYE_X + R * (mx + u * w / 2), min(bottom, top - 0.6) }
  end
  return out
end

local function circle_points(cx, cy, r, n)
  local out = {}
  for i = 0, n - 1 do
    local a = 2 * PI * i / n
    out[#out + 1] = { cx + r * cos(a), cy + r * sin(a) }
  end
  return out
end

-- Canonical (glyph unit) shapes of a mood: body, mouth, irises.
local function shapes(name)
  local mode = mode_of(name)
  return {
    body = body_points(mode),
    mouth = mouth_points(mode),
    irises = { iris_points(EYE_X - EYE_DX / 2, mode.l), iris_points(EYE_X + EYE_DX / 2, mode.r) },
  }
end

local Creature = I.class('PiCreature', M.Mobject)
I.PiCreature = Creature

-- Parts are found by position, never stored in fields: a copy's fields
-- would still name the original's children (copies share field values),
-- so `copy:look_at(...)` moved the original's pupils.
local creature_parts = { body = 1, mouth = 2, eyes = 3 }
Creature.__index = function(c, key)
  local subs = rawget(c, 'submobjects')
  if type(key) == 'number' then return subs[key] end
  local i = creature_parts[key]
  if i then return subs[i] end
  if key == 'pupils' then
    local eyes = subs[3]
    return M.VGroup(eyes.submobjects[1].submobjects[2], eyes.submobjects[2].submobjects[2])
  end
  return Creature[key]
end

-- An eye: `iris` (the white) and `pupil` (black disc and highlight).
local Eye = I.class('PiCreatureEye', M.Mobject)
Eye.__index = function(e, key)
  local subs = rawget(e, 'submobjects')
  if type(key) == 'number' then return subs[key] end
  if key == 'iris' then return subs[1] end
  if key == 'pupil' then return subs[2] end
  return Eye[key]
end

local function to_scene(frame, p)
  local x = (p[1] - EYE_X) * frame.s
  if frame.flipped then x = -x end
  return frame.origin[1] + x, frame.origin[2] + (p[2] - (EYE_Y - CHORD * R)) * frame.s, frame.origin[3]
end

local function set_path(leaf, pts, frame)
  local flat = {}
  for _, p in ipairs(pts) do
    local x, y, z = to_scene(frame, p)
    flat[#flat + 1], flat[#flat + 2], flat[#flat + 3] = x, y, z
  end
  leaf.points = flat
end

-- Reads where the creature is from its irises (their x centres and flat
-- bottoms survive moves, scaling and flips): origin = the point between
-- the eyes' bottoms, s = scene units per glyph unit.
local function read_frame(c)
  local a, b = c.eyes.submobjects[1].iris, c.eyes.submobjects[2].iris
  local alo, ahi = a:get_bounds()
  local blo, bhi = b:get_bounds()
  local ax, bx = (alo[1] + ahi[1]) / 2, (blo[1] + bhi[1]) / 2
  local s = abs(bx - ax) / EYE_DX
  if s < 1e-9 then return c.frame end
  return { origin = vec((ax + bx) / 2, (alo[2] + blo[2]) / 2, (alo[3] + ahi[3]) / 2), s = s, flipped = ax > bx }
end

local PUPIL_N = 24

local function draw_mode(c, name)
  local frame = c.frame
  local sh = shapes(name)
  set_path(c.body, sh.body, frame)
  set_path(c.mouth, sh.mouth, frame)
  for i, eye in ipairs(c.eyes.submobjects) do set_path(eye.iris, sh.irises[i], frame) end
  I.touch(c)
end

--- A pi creature: `opts.mode` ('plain'), `opts.color` (BLUE_E), `opts.height`
--- (3, eyes to feet of the plain pose), `opts.flip_at_start` (or `flip`)
--- faces left. Submobjects `body`, `mouth`, `eyes` (each eye `iris` +
--- `pupil`); `pupils` groups the pupils.
function M.PiCreature(opts)
  opts = opts or {}
  local h = opts.height or 3
  local color = opts.color or M.BLUE_E
  local c = I.new_mobject('group')
  setmetatable(c, Creature)
  c.frame = { origin = vec(0, 0, 0), s = h / (TOP - BOTTOM), flipped = false }
  local body = M.VMobject({}, { closed = true, stroke_width = 0, fill_color = color, fill_opacity = 1, color = color })
  local mouth = M.VMobject({}, { closed = true, stroke_width = 0, fill_color = M.BLACK, fill_opacity = 1, color = M.BLACK })
  local eyes = M.VGroup()
  for _ = 1, 2 do
    local iris = M.VMobject({}, { closed = true, stroke_width = 0, fill_color = M.WHITE, fill_opacity = 1, color = M.WHITE })
    local black = M.VMobject({}, { closed = true, stroke_width = 0, fill_color = M.BLACK, fill_opacity = 1, color = M.BLACK })
    local dot = M.VMobject({}, { closed = true, stroke_width = 0, fill_color = M.WHITE, fill_opacity = 1, color = M.WHITE })
    eyes:add(setmetatable(M.VGroup(iris, M.VGroup(black, dot)), Eye))
  end
  c:add(body, mouth, eyes)
  -- Every part is a fill: fading the creature to 0 and back restores it.
  for _, leaf in ipairs(c:family_leaves()) do leaf.filled = true end
  c.mode = opts.mode or 'plain'
  draw_mode(c, c.mode)
  -- Pupils: 0.4 of the eye's radius, a highlight 0.3 of that touching
  -- their upper left (manim's draw_eyes).
  local pr = 0.4 * R * c.frame.s
  for _, eye in ipairs(c.eyes.submobjects) do
    local black, dot = eye.pupil.submobjects[1], eye.pupil.submobjects[2]
    local center = eye.iris:get_center()
    local bp, dp = {}, {}
    for _, p in ipairs(circle_points(center[1], center[2], pr, PUPIL_N)) do
      bp[#bp + 1], bp[#bp + 2], bp[#bp + 3] = p[1], p[2], 0
    end
    local dr = 0.3 * pr
    local a = 3 * PI / 4
    local dc = { center[1] + (pr - dr) * cos(a), center[2] + (pr - dr) * sin(a) }
    for _, p in ipairs(circle_points(dc[1], dc[2], dr, 12)) do
      dp[#dp + 1], dp[#dp + 2], dp[#dp + 3] = p[1], p[2], 0
    end
    black.points, dot.points = bp, dp
  end
  c:look(vec(0.88, 0.47, 0))
  -- Centred on the origin, like an SVG mobject.
  c:center()
  if opts.flip_at_start or opts.flip then c:flip() end
  if opts.start_corner then c:to_corner(opts.start_corner) end
  return c
end

--- Randolph (blue) and Mortimer (grey brown, facing left).
function M.Randolph(opts)
  opts = opts or {}
  opts.color = opts.color or M.BLUE_E
  return M.PiCreature(opts)
end

function M.Mortimer(opts)
  opts = opts or {}
  opts.color = opts.color or M.GREY_BROWN
  if opts.flip == nil and opts.flip_at_start == nil then opts.flip_at_start = true end
  return M.PiCreature(opts)
end

--- Whether the creature faces left (Mortimer, or after `flip`).
function Creature:is_flipped()
  local a, b = self.eyes.submobjects[1].iris:get_center(), self.eyes.submobjects[2].iris:get_center()
  return a[1] > b[1]
end

--- Mirrors the creature (about the vertical axis by default); its looking
--- direction turns with it.
function Creature:flip(axis, opts)
  I.Mobject.flip(self, axis, opts)
  local d = rawget(self, 'look_direction')
  if d and (axis == nil or abs(tovec(axis)[1]) < 1e-9) then self.look_direction = vec(-d[1], d[2], d[3]) end
  return self
end

--- Takes the mood `mode` ('pondering', 'hooray', ...): body pose, eyelids
--- and mouth change; the eyes stay where they are and keep looking the
--- same way (manim's change_mode). Unknown moods draw the plain pose.
function Creature:change_mode(mode)
  self.frame = read_frame(self)
  self.mode = mode
  draw_mode(self, mode)
  if self.look_direction then
    self:look(self.look_direction)
  else
    self:look(self:get_looking_direction())
  end
  return self
end

function Creature:get_mode() return self.mode end

--- Points the pupils in `direction` (manim's look: towards the rim of the
--- eye, the right eye's pupil level with the left's).
function Creature:look(direction)
  local d = tovec(direction)
  if norm(d) < 1e-9 then return self end
  d = normalize(d)
  self.look_direction = d
  for _, eye in ipairs(self.eyes.submobjects) do
    local lo, hi = eye.iris:get_bounds()
    local center = (lo + hi) / 2
    local right, up = (hi[1] - lo[1]) / 2, (hi[2] - lo[2]) / 2
    local v = vec(d[1] * right, d[2] * up, 0)
    local n = norm(v)
    local pupil_r = eye.pupil:get_width() / 2
    if n > 1e-9 then v = v * ((n - 0.75 * pupil_r) / n) end
    eye.pupil:move_to(center + v)
  end
  local a, b = self.eyes.submobjects[1].pupil, self.eyes.submobjects[2].pupil
  b:align_to(a, M.DOWN)
  return self
end

--- Points the pupils at a point or mobject.
function Creature:look_at(target)
  local p = I.is_mobject(target) and target:get_center() or tovec(target)
  return self:look(p - self.eyes:get_center())
end

--- Where the pupils point now.
function Creature:get_looking_direction()
  local eye = self.eyes.submobjects[1]
  local v = eye.pupil:get_center() - eye.iris:get_center()
  if norm(v) < 1e-9 then return vec(1, 0, 0) end
  return normalize(v)
end

--- A point one unit away in the looking direction.
function Creature:get_look_at_spot()
  return self.eyes:get_center() + self:get_looking_direction()
end

--- `change_mode` and `look_at` together.
function Creature:change(mode, target)
  self:change_mode(mode)
  if target then self:look_at(target) end
  return self
end

--- Two creatures look at each other's eyes.
function Creature:make_eye_contact(other)
  self:look_at(other.eyes)
  other:look_at(self.eyes)
  return self
end

--- The eyes (the creature's `eyes` group).
function Creature:get_eyes() return self.eyes end

--- Colours the body only, as manim (eyes and mouth keep theirs).
function Creature:set_color(color)
  self.body:set_color(color)
  return self
end

function Creature:get_color() return self.body:get_color() end

--- Closes the eyes: flattened onto their bottom edge (manim's blink).
function Creature:blink()
  self.eyes:stretch(0.02, 2, { about_edge = M.DOWN })
  return self
end

--- Blinks: the eyes close onto their bottom edge and open again.
function M.Blink(creature, opts)
  opts = opts or {}
  local a = M.ApplyMethod(creature.eyes, function(e) e:stretch(0.02, 2, { about_edge = M.DOWN }) end,
    { run_time = opts.run_time or 0.4, rate_func = opts.rate_func or M.there_and_back })
  return a
end

-- Animations of a creature (`animate():change_mode(...)`, ApplyMethod,
-- Transform into another creature) hand its mood and looking direction on
-- with the shape.
local base_transform = M.Transform
function M.Transform(mob, target, opts)
  local a = base_transform(mob, target, opts)
  if getmetatable(mob) == Creature then
    local finish = a._finish
    a._finish = function(self, scene)
      finish(self, scene)
      local t = self:_target()
      if t and getmetatable(t) == Creature and math.abs(self.rate_func(1)) > 1e-9 then
        mob.mode, mob.look_direction, mob.frame = t.mode, t.look_direction, t.frame
      end
    end
  end
  return a
end

--- A speech (or, with `opts.kind = 'thought'`, thought) bubble around
--- `content` (a mobject or TeX text), its tail pointing at `opts.at` from
--- the side `opts.direction` (LEFT: the bubble sits up and to the left).
function M.SpeechBubble(content, opts)
  opts = opts or {}
  if type(content) == 'string' then content = M.TexText(content) end
  local w = max(content:get_width() * 1.3 + 0.6, 2.5)
  local h = max(content:get_height() * 1.6 + 0.6, 1.4)
  local tip = vec(-w * 0.45, -h * 0.95, 0)
  local style = { closed = true, stroke_color = M.WHITE, stroke_width = 3,
    fill_color = M.BLACK, fill_opacity = opts.fill_opacity or 0.8 }
  local shape
  if opts.kind == 'thought' then
    -- A cloud (the ellipse with scalloped bumps) and three shrinking puffs
    -- leading down to the tip, like 3b1b's ThoughtBubble.
    local cloud, bumps, m = {}, 12, 192
    for i = 0, m - 1 do
      local a = 2 * PI * i / m
      local k = 1 + 0.08 * abs(sin(bumps * a / 2))
      cloud[#cloud + 1] = { k * w / 2 * cos(a), k * h / 2 * sin(a), 0 }
    end
    shape = M.VGroup(M.VMobject(cloud, style))
    local edge = vec(w / 2 * cos(1.3 * PI), h / 2 * sin(1.3 * PI), 0)
    for _, p in ipairs({ { 0.3, 0.13 }, { 0.62, 0.09 }, { 0.92, 0.055 } }) do
      local c = edge + (tip - edge) * p[1]
      local puff = M.Ellipse({ width = 2.4 * p[2] * h, height = 2 * p[2] * h })
      puff:move_to(c)
      puff:set_stroke(M.WHITE, 3):set_fill(M.BLACK, opts.fill_opacity or 0.8)
      shape:add(puff)
    end
  else
    -- An ellipse with a gap at the bottom left for the tail.
    local pts = {}
    local n = 64
    local gap0, gap1 = 1.25 * PI, 1.4 * PI
    for i = 0, n do
      local a = gap1 + (2 * PI - (gap1 - gap0)) * i / n
      pts[#pts + 1] = { w / 2 * cos(a), h / 2 * sin(a), 0 }
    end
    pts[#pts + 1] = { tip[1], tip[2], tip[3] }
    shape = M.VMobject(pts, style)
  end
  -- The ellipse's centre (the box centre sits lower: the tail hangs below).
  local middle = vec(0, 0, 0)
  if opts.direction and tovec(opts.direction)[1] > 0 then
    middle = vec(2 * shape:get_center()[1], 0, 0)
    shape:flip(M.UP)
    tip = vec(-tip[1], tip[2], 0)
  end
  local bubble = M.VGroup(shape, content)
  content:move_to(middle + vec(0, h * 0.05, 0))
  bubble.content, bubble.shape = content, shape
  if opts.at then bubble:shift(tovec(opts.at) - tip) end
  return bubble
end
--- A thought bubble: `M.SpeechBubble` with `kind = 'thought'` (a cloud
--- and puffs).
function M.ThoughtBubble(content, opts)
  opts = opts or {}
  if opts.kind == nil then opts.kind = 'thought' end
  return M.SpeechBubble(content, opts)
end

--- A bubble from `creature` saying `content` (see `M.SpeechBubble`).
function Creature:get_bubble(content, opts)
  opts = opts or {}
  local facing_left = self:is_flipped()
  local at = self:get_corner(facing_left and M.UL or M.UR) + vec(facing_left and 0.2 or -0.2, 0.1, 0)
  return M.SpeechBubble(content, { at = at, direction = facing_left and M.RIGHT or M.LEFT,
    kind = opts.kind, fill_opacity = opts.fill_opacity })
end

local Staging = {}
Staging.__index = Staging
I.TeacherStudentsStaging = Staging

--- TeacherStudentsScene's staging in a scene: `teacher` (Mortimer, lower
--- right) and three `students` (Randolphs, 0.8 of the teacher's height, in a
--- row at the lower left; `opts.student_colors`, by default BLUE_D, BLUE_C,
--- BLUE_E from the left), looking at each other as in manim. Sizes and
--- margins are measured on the 2016-2019 videos: teacher 2.8 tall (`opts.height`),
--- students 2.24, 0.25 from the frame's edges, 0.1 apart. `enter`/`exit`
--- bring them in and out; `teacher_says`, `student_says`, `look_at`, `blink`
--- and `remove_bubbles` play into the scene.
function M.TeacherStudents(scene, opts)
  opts = opts or {}
  local h = opts.height or 2.8
  local scale = opts.student_scale_factor or 0.8
  local s = setmetatable({ scene = scene, bubbles = {} }, Staging)
  s.teacher = M.Mortimer({ height = h, color = opts.teacher_color }):to_corner(M.DR, 0.25)
  s.teacher:look(M.DL)
  s.students = M.VGroup()
  for _, color in ipairs(opts.student_colors or { M.BLUE_D, M.BLUE_C, M.BLUE_E }) do
    s.students:add(M.Randolph({ height = h, color = color }))
  end
  s.students:arrange(M.RIGHT, 0.1 / scale)
  s.students:scale(scale)
  s.students:to_corner(M.DL, 0.25)
  s.teacher:look_at(s.students.submobjects[#s.students.submobjects].eyes)
  for _, student in ipairs(s.students.submobjects) do student:look_at(s.teacher.eyes) end
  s.creatures = M.VGroup(s.students, s.teacher)
  -- manim's TeacherStudentsScene has filled its frame GREY_E (DARKER_GREY)
  -- since December 2019; the earlier videos' was black (no backing).
  local background = opts.background_color
  if background == nil then background = M.config.teacher_students_background end
  if scene and background and background ~= false then
    s.background = M.FullScreenFadeRectangle({ fill_color = background, fill_opacity = 1 })
    -- Behind everything, a little below the plane (a ThreeDScene's flat
    -- content on it would z-fight).
    s.background:shift(M.IN * 0.05)
    scene:remove(s.background)
    table.insert(scene.mobjects, 1, s.background)
    scene:_checkpoint()
  end
  return s
end

function Staging:get_teacher() return self.teacher end
function Staging:get_students() return self.students.submobjects end
function Staging:get_pi_creatures() return self.creatures end

--- Fades the creatures in.
function Staging:enter(run_time)
  self.scene:play(M.FadeIn(self.creatures, { run_time = run_time or 1 }))
  return self
end

--- Fades the creatures and any bubbles out.
function Staging:exit(run_time)
  local anims = { M.FadeOut(self.creatures) }
  for _, b in pairs(self.bubbles) do anims[#anims + 1] = M.FadeOut(b) end
  anims[#anims + 1] = { run_time = run_time or 1 }
  self.bubbles = {}
  self.scene:play(unpack(anims))
  return self
end

--- `creature` says `content`: its old bubble goes, the new one grows.
function Staging:says(creature, content, opts)
  opts = opts or {}
  local bubble = creature:get_bubble(content, opts)
  local anims = { M.GrowFromCenter(bubble.shape), M.Write(bubble.content) }
  -- As manim's introduce_bubble: every other bubble goes too.
  for _, old in pairs(self.bubbles) do anims[#anims + 1] = M.FadeOut(old) end
  self.bubbles = {}
  for _, a in ipairs(opts.added_anims or {}) do anims[#anims + 1] = a end
  if opts.target_mode then anims[#anims + 1] = creature:animate():change_mode(opts.target_mode) end
  anims[#anims + 1] = { run_time = opts.run_time or 1.5 }
  self.scene:play(unpack(anims))
  self.bubbles[creature] = bubble
  return bubble
end

function Staging:teacher_says(content, opts) return self:says(self.teacher, content, opts) end

--- Student `opts.index` (2, the middle one) says `content`.
function Staging:student_says(content, opts)
  opts = opts or {}
  return self:says(self.students.submobjects[opts.index or 2], content, opts)
end

--- Takes every bubble away (manim's RemovePiCreatureBubble).
function Staging:remove_bubbles(run_time)
  local anims = {}
  for _, b in pairs(self.bubbles) do anims[#anims + 1] = M.FadeOut(b) end
  self.bubbles = {}
  if #anims == 0 then return self end
  anims[#anims + 1] = { run_time = run_time or 1 }
  self.scene:play(unpack(anims))
  return self
end

--- Every creature (or those in `opts.who`) looks at `target`, with
--- `opts.added_anims`.
function Staging:look_at(target, opts)
  opts = opts or {}
  local anims = {}
  for _, c in ipairs(opts.who or self.creatures:get_family()) do
    if getmetatable(c) == Creature then anims[#anims + 1] = c:animate():look_at(target) end
  end
  for _, a in ipairs(opts.added_anims or {}) do anims[#anims + 1] = a end
  anims[#anims + 1] = { run_time = opts.run_time or 1 }
  self.scene:play(unpack(anims))
  return self
end

--- manim's `play_student_changes(*modes, look_at = ...)`: each student takes
--- its mood (nil keeps it) and looks at `opts.look_at` (the teacher's eyes;
--- `false` keeps the eyes) in one play, with `opts.added_anims`.
function Staging:play_student_changes(modes, opts)
  opts = opts or {}
  modes = modes or {}
  local target = opts.look_at
  if target == nil then target = self.teacher.eyes end
  local anims = {}
  for i, student in ipairs(self.students.submobjects) do
    local change = student:animate()
    if modes[i] then change:change_mode(modes[i]) end
    if target then change:look_at(target) end
    anims[#anims + 1] = change
  end
  for _, a in ipairs(opts.added_anims or {}) do anims[#anims + 1] = a end
  anims[#anims + 1] = { run_time = opts.run_time or 1 }
  self.scene:play(unpack(anims))
  return self
end

--- Blinks a creature (the teacher by default).
function Staging:blink(creature)
  self.scene:play(M.Blink(creature or self.teacher))
  return self
end

--- A video icon: a rounded 16:9 outline with a play triangle (3b1b's
--- `VideoIcon`, drawn in one colour).
function M.VideoIcon(opts)
  opts = opts or {}
  local w = opts.width or 1.2
  local color = opts.color or M.BLUE_B
  local h, r = w * 0.6, w * 0.08
  local pts = {}
  for k, c in ipairs({ { w / 2 - r, h / 2 - r }, { -w / 2 + r, h / 2 - r }, { -w / 2 + r, -h / 2 + r }, { w / 2 - r, -h / 2 + r } }) do
    for j = 0, 6 do
      local a = (k - 1) * PI / 2 + j * PI / 12
      pts[#pts + 1] = vec(c[1] + r * cos(a), c[2] + r * sin(a), 0)
    end
  end
  local frame = M.VMobject(pts, { closed = true, stroke_width = 2, color = color, fill_opacity = 0 })
  local s = w * 0.15
  local play = M.Polygon(vec(-s * 0.6, s, 0), vec(-s * 0.6, -s, 0), vec(s, 0, 0),
    { stroke_width = 0, fill_color = color, fill_opacity = 1 })
  return M.VGroup(frame, play)
end

--- The series of `opts.num_videos` (11) icons in a row, BLUE_B to BLUE_D,
--- `opts.width` wide (the frame width less one).
function M.VideoSeries(opts)
  opts = opts or {}
  local n = opts.num_videos or 11
  local colors = M.color_gradient({ M.BLUE_B, M.BLUE_D }, n)
  local series = M.VGroup()
  for i = 1, n do series:add(M.VideoIcon({ color = colors[i] })) end
  series:arrange(M.RIGHT, M.SMALL_BUFF)
  series:set_width(opts.width or (M.FRAME_WIDTH - 1))
  return series
end

--- A dashed line at the car's front, marking where it is (3Blue1Brown's
--- `car.get_front_line()`).
local function car_front_line(car)
  local right, bottom, top = car:get_right()[1], car:get_bottom()[2], car:get_top()[2]
  local h = top - bottom
  return M.DashedLine(vec(right, bottom - 0.5 * h, 0), vec(right, top + 0.5 * h, 0),
    { color = M.YELLOW, stroke_width = 2 })
end

local function car_tires(car) return car.wheels end

--- A car seen from the side, facing right (light grey, manim's GREY_B, unless
--- `opts.color`): body, cabin and two wheels
--- (`car.wheels`, also `car:get_tires()`), and `car:get_front_line()`.
function M.Car(opts)
  opts = opts or {}
  local L = opts.length or 2
  local color = opts.color or M.GREY_B
  local body = M.Polygon(vec(-L / 2, 0.15, 0), vec(L / 2, 0.15, 0), vec(L / 2, 0.45, 0),
    vec(L * 0.3, 0.55, 0), vec(-L / 2, 0.55, 0), { color = color, fill_color = color, fill_opacity = 1, stroke_width = 2 })
  local cabin = M.Polygon(vec(-L * 0.3, 0.55, 0), vec(L * 0.2, 0.55, 0), vec(L * 0.05, 0.85, 0), vec(-L * 0.25, 0.85, 0),
    { color = color, fill_color = M.BLUE_E, fill_opacity = 1, stroke_width = 2 })
  local wheels = M.VGroup()
  for _, x in ipairs({ -L * 0.3, L * 0.3 }) do
    wheels:add(M.Circle({ radius = L * 0.11, arc_center = vec(x, 0.15, 0), color = M.GREY_B,
      fill_color = M.BLACK, fill_opacity = 1, stroke_width = 3 }))
  end
  local car = M.VGroup(body, cabin, wheels)
  car.wheels = wheels
  car.get_front_line, car.get_tires = car_front_line, car_tires
  return car
end

--- Drives `car` so its centre ends at `point` (manim's MoveCar, without
--- the wheels turning).
function M.MoveCar(car, point, opts)
  opts = opts or {}
  return M.ApplyMethod(car, function(c) c:move_to(point) end, opts)
end

-- OpeningQuote's `text_size`, `\Large`.
local QUOTE_FONT_SIZE = 48 * 1.44

--- Plays 3b1b's chapter opening: `config.quote` (a list of strings joined
--- by `quote_arg_separator`, a space; `\\` breaks lines) fades in word
--- group by word group, `highlighted_quote_terms` coloured, then the
--- `author` is written beneath. Returns the quote and author.
function M.play_opening_quote(scene, config)
  local parts = {}
  for _, s in ipairs(config.quote) do parts[#parts + 1] = s end
  local size = config.font_size or QUOTE_FONT_SIZE
  parts[#parts + 1] = { arg_separator = config.quote_arg_separator or ' ', font_size = size }
  local quote = M.TexText(unpack(parts))
  for term, color in pairs(config.highlighted_quote_terms or {}) do
    quote:set_color_by_tex(term, color)
  end
  quote:to_edge(M.UP, 1)
  if quote:get_width() > M.FRAME_WIDTH - 1 then quote:set_width(M.FRAME_WIDTH - 1) end
  local author = M.TexText('-' .. config.author, { color = M.YELLOW, font_size = size })
  author:next_to(quote, M.DOWN, 1)
  scene:play(M.FadeIn(quote, { lag_ratio = 0.5, rate_func = M.linear, run_time = config.run_time or 5 }))
  scene:wait(2)
  scene:play(M.Write(author, { run_time = 3 }))
  scene:wait(config.wait or 2)
  return quote, author
end
