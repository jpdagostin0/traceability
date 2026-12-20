-- ManyFunctions: random polynomial graphs pile up while Randolph gets confused.
--
-- Adapted from 3Blue1Brown's "Abstract vector spaces"
-- (_2016/eola/chapter11.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local unpack = unpack or table.unpack

-- A fixed pseudo-random sequence (Park-Miller), so the scene is the same every run.
local seed = 7
local function random()
  seed = (seed * 16807) % 2147483647
  return seed / 2147483647
end
local function randint(a, b) return a + math.floor(random() * (b - a)) end

local function random_bright_color()
  local c = m.interpolate_color(m.WHITE, m.color_gradient({ m.RED, m.YELLOW, m.GREEN, m.TEAL, m.BLUE, m.PURPLE, m.PINK }, 7)[randint(1, 8)], 0.6 + 0.4 * random())
  return c
end

local function add_random_function(fg, run_time, added_anims)
  local coefs = {}
  for i = 1, randint(3, 8) do coefs[i] = randint(-3, 3) end
  local function func(x)
    local s = 0
    for i, c in ipairs(coefs) do s = s + c * x ^ (i - 1) end
    return s
  end
  -- Sampled where it stays near the frame, then squeezed into it.
  local graph = C.get_function_graph(fg, func, { animate = false, add = false })
  if graph:get_height() > m.FRAME_HEIGHT then
    graph:stretch_to_fit_height(m.FRAME_HEIGHT)
    graph:shift(m.DOWN * graph:point_from_proportion(0.5)[2])
    graph:shift(m.UP * (-3 + 6 * random()))
  end
  graph:set_color(random_bright_color())
  local anims = { m.Create(graph, { run_time = run_time }) }
  for _, a in ipairs(added_anims or {}) do anims[#anims + 1] = a end
  fg.scene:play(unpack(anims))
end

return function(scene)
  scene:section('Many functions', { source = 133 })
  local fg = C.function_graph_scene(scene)
  local randy = m.Randolph():to_corner(m.DL)
  scene:add(randy)
  -- The original draws 100 graphs (about 27 s); the video cuts away after
  -- a few seconds, so this draws the first 20.
  for i = 0, 19 do
    local run_time = i < 3 and 1 or (i < 10 and 0.4 or 0.2)
    local added = {}
    if i == 3 then added = { m.ApplyMethod(randy, function(r) r:change_mode('confused') end) } end
    if i == 10 then added = { m.ApplyMethod(randy, function(r) r:change_mode('pleading') end) } end
    add_random_function(fg, run_time, added)
  end
end
