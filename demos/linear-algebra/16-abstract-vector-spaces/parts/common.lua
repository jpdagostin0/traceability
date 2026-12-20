-- Shared staging for the parts: the chapter's pi creature cast (the physics
-- and CS students, the mathematician), TeacherStudentsScene's random
-- blinks and thought-bubble zoom, the FunctionGraphScene base class and
-- the TeX of bold vector names.
--
-- Adapted from 3Blue1Brown's "Abstract vector spaces"
-- (_2016/eola/chapter11.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

local unpack = unpack or table.unpack

local C = {}

--- 2016 OldTexText joined its parts with a space.
function C.text(...)
  local parts = { ... }
  local last = parts[#parts]
  if type(last) == 'table' then
    last.arg_separator = last.arg_separator or ' '
  else
    parts[#parts + 1] = { arg_separator = ' ' }
  end
  return m.TexText(unpack(parts))
end

--- `\vec{\textbf{v}}`, the 2016 eola vector name.
function C.vec_tex(s) return '\\vec{\\textbf{' .. s .. '}}' end

--- Student(PiCreature): a coloured pi creature with `get_name`.
local function student(color, name, flip)
  local s = m.PiCreature({ color = color, flip = flip })
  s.name = name
  function s.get_name(self)
    local text = m.TexText(self.name)
    text:add_background_rectangle()
    text:next_to(self, m.DOWN)
    return text
  end
  return s
end

function C.PhysicsStudent() return student(m.PINK, 'Physics student', false) end
function C.CSStudent() return student(m.PURPLE_E, 'CS Student', true) end

--- Mathematician: a grey pi creature.
function C.Mathematician(opts)
  opts = opts or {}
  opts.color = opts.color or m.GREY
  return m.PiCreature(opts)
end

--- A Randolph turned to the left (`Randolph().flip()`), coloured.
function C.flipped_randolph(color)
  return m.PiCreature({ color = color, flip = true })
end

--- TeacherStudentsScene: a cleared scene with the teacher and students.
function C.teacher_students(scene)
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  return staging
end

--- manim's `random_blink(n)`: n blinks of random creatures, a second each.
function C.random_blink(scene, creatures, n, seed)
  n = n or 1
  for k = 1, n do
    local c = creatures[((seed or 0) + k * 2) % #creatures + 1]
    scene:play(m.Blink(c))
    scene:wait(0.6)
  end
end

--- The creatures of a TeacherStudents staging as a plain list.
function C.cast(staging)
  local list = { staging:get_teacher() }
  for _, s in ipairs(staging:get_students()) do list[#list + 1] = s end
  return list
end

--- `zoom_in_on_thought_bubble`: the bubble grows until it fills the frame
--- and everything else fades, leaving an empty screen.
function C.zoom_in_on_thought_bubble(scene, bubble, run_time)
  local anims = {}
  for _, mob in ipairs(scene.mobjects) do
    if mob ~= bubble and mob ~= bubble.shape then anims[#anims + 1] = m.FadeOut(mob) end
  end
  anims[#anims + 1] = m.ApplyMethod(bubble.shape, function(b)
    b:set_fill(m.BLACK, 1)
    b:scale(12, { about_point = b:get_center() })
    b:move_to(m.ORIGIN)
  end)
  anims[#anims + 1] = { run_time = run_time or 2 }
  scene:play(unpack(anims))
  scene:clear()
end

--- FunctionGraphScene's CONFIG.
C.GRAPH_COLORS = { m.RED, m.YELLOW, m.PINK }
C.DEFAULT_FUNCTIONS = {
  function(x) return (x ^ 3 - 9 * x) / 20 end,
  function(x) return -(x ^ 2) / 8 + 1 end,
}
C.DEFAULT_NAMES = { 'f', 'g', 'h' }
C.X_MIN, C.X_MAX = -4, 4
C.LINE_TO_LINE_BUFF = 0.03

--- FunctionGraphScene.setup: unit axes over the frame, `fg.graphs`.
function C.function_graph_scene(scene)
  scene:clear()
  local fg = { scene = scene, graphs = {} }
  fg.axes = m.Axes({ x_range = { C.X_MIN, C.X_MAX, 1 }, y_range = { -4, 4, 1 }, x_length = 8, y_length = 8,
    axis_config = { include_tip = false } })
  scene:add(fg.axes)
  return fg
end

local function index_of(fg, graph)
  for i, g in ipairs(fg.graphs) do if g == graph then return i end end
  fg.graphs[#fg.graphs + 1] = graph
  return #fg.graphs
end

--- get_function_graph(func, animate, add, kwargs).
function C.get_function_graph(fg, func, opts)
  opts = opts or {}
  local index = #fg.graphs + 1
  func = func or C.DEFAULT_FUNCTIONS[(index - 1) % #C.DEFAULT_FUNCTIONS + 1]
  local color = opts.color or C.GRAPH_COLORS[(index - 1) % #C.GRAPH_COLORS + 1]
  local graph = m.FunctionGraph(func, { x_range = { opts.x_min or C.X_MIN, opts.x_max or C.X_MAX },
    color = color, samples = 160 })
  graph.func = func
  graph.x_min, graph.x_max = opts.x_min or C.X_MIN, opts.x_max or C.X_MAX
  if opts.animate ~= false then fg.scene:play(m.Create(graph)) end
  if opts.add ~= false then fg.scene:add(graph) end
  fg.graphs[#fg.graphs + 1] = graph
  return graph
end

--- get_output_lines: vertical lines from the x axis to the graph at
--- `num_steps` (FunctionGraph's 2016 default, 20) inputs, nudged right by
--- the graph's index so overlapping lines show.
function C.get_output_lines(fg, graph, opts)
  opts = opts or {}
  local index = index_of(fg, graph) - 1
  local n = opts.num_steps or 20
  local lines = m.VGroup()
  local nudge = opts.nudge == false and 0 or index * C.LINE_TO_LINE_BUFF
  for k = 0, n - 1 do
    local x = graph.x_min + (graph.x_max - graph.x_min) * k / (n - 1) + nudge
    local y = graph.func(x)
    lines:add(m.Line(m.vec(x, 0, 0), m.vec(x, y, 0)))
  end
  lines:set_color(graph:get_color())
  return lines
end

function C.add_lines(fg, lines)
  fg.scene:play(m.Create(lines, { lag_ratio = 0.5, run_time = 2 }))
end

--- label_graph: `name(x)` beside the graph's right end.
function C.label_graph(fg, graph, name, animate)
  local index = index_of(fg, graph)
  name = name or C.DEFAULT_NAMES[(index - 1) % #C.DEFAULT_NAMES + 1]
  local label = m.Tex(name .. '(x)')
  label:next_to(graph:point_from_proportion(1), m.RIGHT)
  label:shift_onto_screen()
  label:set_color(graph:get_color())
  if animate ~= false then fg.scene:play(m.Write(label)) else fg.scene:add(label) end
  return label
end

--- A matrix column of TeX entries.
function C.column(entries, opts)
  return m.Matrix(entries, opts)
end

--- An eight-pointed "hypercube" projection (HyperCube): the edges of a
--- `dims`-cube, the last coordinate shrinking or growing the first three,
--- seen at an angle.
function C.HyperCube(opts)
  opts = opts or {}
  local dims = opts.dims or 4
  local corners = {}
  local function gen(prefix)
    if #prefix == dims then corners[#corners + 1] = prefix return end
    for _, s in ipairs({ -1, 1 }) do
      local p = { unpack(prefix) }
      p[#p + 1] = s
      gen(p)
    end
  end
  gen({})
  local function project(a)
    local w = a[dims]
    local scalar = 0.8 + 0.4 * (w + 1) / 2
    local x, y, z = a[1] * scalar, a[2] * scalar, (a[3] or 0) * scalar
    -- pose_at_angle: turned about the vertical, then tipped toward the viewer.
    local th, ph = math.pi / 7, math.pi / 9
    local x1, z1 = x * math.cos(th) + z * math.sin(th), -x * math.sin(th) + z * math.cos(th)
    local y1 = y * math.cos(ph) + z1 * math.sin(ph)
    return m.vec(x1, y1, 0)
  end
  local cube = m.VGroup()
  for i = 1, #corners do
    for j = i + 1, #corners do
      local same = 0
      for d = 1, dims do if corners[i][d] == corners[j][d] then same = same + 1 end end
      if same == dims - 1 then cube:add(m.Line(project(corners[i]), project(corners[j]))) end
    end
  end
  cube:set_color_by_gradient(opts.color or m.BLUE_C, opts.color2 or m.BLUE_D)
  return cube
end

return C
