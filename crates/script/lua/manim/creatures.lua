-- Stand-ins for the custom mobjects of 3Blue1Brown's videos (the
-- `manim_imports_ext` extensions, not manim itself): pi creatures with
-- speech bubbles, the teacher-and-students staging, the video series
-- icons, the car and the opening quote. They are simple shapes with the
-- same names and methods, so the scenes that use them port line by line;
-- the creatures' moods (`change_mode`) are recorded but not drawn.

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local cos, sin, max, PI, unpack = math.cos, math.sin, math.max, math.pi, unpack or table.unpack
local tovec, vec, normalize, norm = I.tovec, I.vec, I.normalize, I.norm

local Creature = I.class('PiCreature', M.Mobject)

--- A pi creature stand-in: a `\pi` body with two eyes whose pupils look
--- at things. `opts.color` (BLUE_E), `opts.height` (3), `opts.flip` faces
--- left (Mortimer). Fields `body`, `eyes`, `pupils`, `mode`.
function M.PiCreature(opts)
  opts = opts or {}
  local h = opts.height or 3
  local body = M.Tex('\\pi', { color = opts.color or M.BLUE_E })
  body:set_height(h * 0.78)
  local eyes, pupils = M.VGroup(), M.VGroup()
  local r = h * 0.085
  for k = -1, 1, 2 do
    local center = body:get_top() + vec(k * r * 1.15, r * 0.7, 0)
    eyes:add(M.Circle({ radius = r, arc_center = center, color = M.BLACK, stroke_width = 1,
      fill_color = M.WHITE, fill_opacity = 1 }))
    pupils:add(M.Dot(center, { radius = r * 0.5, color = M.BLACK }))
  end
  local c = I.new_mobject('group')
  setmetatable(c, Creature)
  c:add(body, eyes, pupils)
  c.body, c.eyes, c.pupils, c.mode = body, eyes, pupils, opts.mode or 'plain'
  c.eye_radius = r
  if opts.flip then c:look(M.LEFT) else c:look(M.RIGHT) end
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
  opts.flip = opts.flip ~= false
  return M.PiCreature(opts)
end

--- Records the mood (`'pondering'`, `'hooray'`, ...); the stand-in has no
--- faces, so nothing changes on screen.
function Creature:change_mode(mode)
  self.mode = mode
  return self
end

--- Points the pupils in `direction`.
function Creature:look(direction)
  local d = tovec(direction)
  if norm(d) < 1e-9 then return self end
  d = normalize(d)
  for i, pupil in ipairs(self.pupils.submobjects) do
    local eye = self.eyes.submobjects[i]:get_center()
    pupil:move_to(eye + d * (self.eye_radius * 0.45))
  end
  return self
end

--- Points the pupils at a point or mobject.
function Creature:look_at(target)
  local p = I.is_mobject(target) and target:get_center() or tovec(target)
  return self:look(p - self.eyes:get_center())
end

--- `change_mode` and `look_at` together.
function Creature:change(mode, target)
  self:change_mode(mode)
  if target then self:look_at(target) end
  return self
end

--- The eyes (the creature's `eyes` group).
function Creature:get_eyes() return self.eyes end

--- Blinks: the eyes close and open, nothing else changes.
function M.Blink(creature, opts)
  opts = opts or {}
  local group = M.VGroup(creature.eyes, creature.pupils)
  local a = M.ApplyMethod(group, function(c) c:stretch(0.1, 2) end,
    { run_time = opts.run_time or 0.4, rate_func = M.there_and_back })
  -- The eyes end open, as they started.
  a._finish = function() end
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
  local pts = {}
  local n = 64
  -- An ellipse with a gap at the bottom left for the tail.
  local gap0, gap1 = 1.25 * PI, 1.4 * PI
  for i = 0, n do
    local a = gap1 + (2 * PI - (gap1 - gap0)) * i / n
    pts[#pts + 1] = { w / 2 * cos(a), h / 2 * sin(a), 0 }
  end
  local tip = vec(-w * 0.45, -h * 0.95, 0)
  pts[#pts + 1] = { tip[1], tip[2], tip[3] }
  local shape = M.VMobject(pts, { closed = true, stroke_color = M.WHITE, stroke_width = 3,
    fill_color = M.BLACK, fill_opacity = opts.fill_opacity or 0.8 })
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
M.ThoughtBubble = M.SpeechBubble

--- A bubble from `creature` saying `content` (see `M.SpeechBubble`).
function Creature:get_bubble(content, opts)
  opts = opts or {}
  local facing_left = self.pupils:get_center()[1] < self.eyes:get_center()[1]
  local at = self:get_corner(facing_left and M.UL or M.UR) + vec(facing_left and 0.2 or -0.2, 0.1, 0)
  return M.SpeechBubble(content, { at = at, direction = facing_left and M.RIGHT or M.LEFT,
    kind = opts.kind, fill_opacity = opts.fill_opacity })
end

local Staging = {}
Staging.__index = Staging
I.TeacherStudentsStaging = Staging

--- TeacherStudentsScene's staging in a scene: `teacher` (Mortimer, lower
--- right) and three `students` (lower left). `enter`/`exit` bring them in
--- and out; `teacher_says`, `student_says`, `look_at`, `blink` and
--- `remove_bubbles` play into the scene.
function M.TeacherStudents(scene, opts)
  opts = opts or {}
  local h = opts.height or 2.2
  local s = setmetatable({ scene = scene, bubbles = {} }, Staging)
  s.teacher = M.Mortimer({ height = h }):to_corner(M.DR, 0.4)
  s.students = M.VGroup()
  for i, color in ipairs({ M.BLUE_D, M.BLUE_E, M.BLUE_C }) do
    local student = M.Randolph({ height = h, color = color })
    student:move_to(vec(-6.2 + i * 2.1, -4 + h / 2 + 0.3, 0))
    student:look_at(s.teacher)
    s.students:add(student)
  end
  s.creatures = M.VGroup(s.students, s.teacher)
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
  if opts.target_mode then creature:change_mode(opts.target_mode) end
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

--- Every creature (or those in `opts.who`) looks at `target`.
function Staging:look_at(target, opts)
  opts = opts or {}
  local anims = {}
  for _, c in ipairs(opts.who or self.creatures:get_family()) do
    if getmetatable(c) == Creature then
      anims[#anims + 1] = M.ApplyMethod(c.pupils, function(p)
        local probe = c:copy()
        probe:look_at(target)
        for i, pupil in ipairs(p.submobjects) do pupil:move_to(probe.pupils.submobjects[i]:get_center()) end
      end)
      c:look_at(target)
    end
  end
  anims[#anims + 1] = { run_time = opts.run_time or 1 }
  self.scene:play(unpack(anims))
  return self
end

--- manim's `play_student_changes(*modes, look_at = ...)`: the moods are
--- recorded and the students look at `opts.look_at` (the teacher).
function Staging:play_student_changes(modes, opts)
  opts = opts or {}
  for i, mode in ipairs(modes or {}) do
    local student = self.students.submobjects[i]
    if student then student:change_mode(mode) end
  end
  return self:look_at(opts.look_at or self.teacher, { who = self.students.submobjects, run_time = opts.run_time })
end

--- Blinks a creature (the teacher by default).
function Staging:blink(creature)
  self.scene:play(M.Blink(creature or self.teacher))
  return self
end

--- A video icon: a rounded 16:9 frame with a play triangle.
function M.VideoIcon(opts)
  opts = opts or {}
  local w = opts.width or 1.2
  local frame = M.Rectangle({ width = w, height = w * 0.6, stroke_width = 2,
    color = opts.color or M.BLUE_B, fill_color = opts.color or M.BLUE_B, fill_opacity = 0.3 })
  local s = w * 0.15
  local play = M.Polygon(vec(-s * 0.6, s, 0), vec(-s * 0.6, -s, 0), vec(s, 0, 0),
    { stroke_width = 0, fill_color = M.WHITE, fill_opacity = 1 })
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

--- A car seen from the side, facing right: body, cabin and two wheels
--- (`car.wheels`, also `car:get_tires()`), and `car:get_front_line()`.
function M.Car(opts)
  opts = opts or {}
  local L = opts.length or 2
  local color = opts.color or M.RED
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
