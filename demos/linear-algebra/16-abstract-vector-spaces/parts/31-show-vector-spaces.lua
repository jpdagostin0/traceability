-- ShowVectorSpaces: arrows, lists of numbers and functions side by side: vector spaces.
--
-- Adapted from 3Blue1Brown's "Abstract vector spaces"
-- (_2016/eola/chapter11.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local unpack = unpack or table.unpack

local seed = 11
local function random()
  seed = (seed * 16807) % 2147483647
  return seed / 2147483647
end

local function get_vectors(n)
  local vectors = m.VGroup()
  for k = 0, n - 1 do
    local angle = 6 * k / (n - 1)
    vectors:add(m.Vector(m.RIGHT):scale(2 * random() + 0.5, { about_point = m.ORIGIN })
      :rotate(angle, { about_point = m.ORIGIN }))
  end
  vectors:set_color_by_gradient(m.YELLOW, m.MAROON_B)
  return vectors
end

local function get_arrays()
  local arrays = m.VGroup()
  for _ = 1, 3 do
    local sub = m.VGroup()
    for _ = 1, 4 do sub:add(m.Matrix({ math.floor(-9 + 18 * random()), math.floor(-9 + 18 * random()) })) end
    sub:arrange(m.DOWN, m.MED_SMALL_BUFF)
    arrays:add(sub)
  end
  arrays:arrange(m.RIGHT)
  arrays:scale(0.7)
  arrays:set_color_by_gradient(m.YELLOW, m.MAROON_B)
  return arrays
end

local function get_functions()
  local axes = m.Axes({ x_range = { -7, 7, 1 }, y_range = { -4, 4, 1 }, x_length = 14, y_length = 8,
    axis_config = { include_tip = false } })
  axes:scale(0.3)
  local functions = m.VGroup()
  for _, f in ipairs({
    function(x) return x ^ 3 - 9 * x end,
    function(x) return x ^ 3 - 4 * x end,
    function(x) return x ^ 2 - 1 end,
  }) do
    functions:add(m.FunctionGraph(f, { x_range = { -4, 4 }, samples = 120 }))
  end
  functions:stretch_to_fit_width(m.FRAME_X_RADIUS / 2)
  functions:stretch_to_fit_height(6)
  functions:set_color_by_gradient(m.YELLOW, m.MAROON_B)
  functions:center()
  return m.VGroup(axes, functions)
end

return function(scene)
  scene:section('Vector spaces', { source = 697 })
  scene:clear()
  local title = m.TexText('Vector spaces')
  title:to_edge(m.UP)
  local h_line = m.Line(m.LEFT, m.RIGHT):scale(m.FRAME_X_RADIUS)
  h_line:next_to(title, m.DOWN)
  local v_lines = {}
  for k, vect in ipairs({ m.LEFT, m.RIGHT }) do
    v_lines[k] = m.Line(h_line:get_center(), m.DOWN * m.FRAME_Y_RADIUS):shift(vect * m.FRAME_X_RADIUS / 3)
  end
  local vectors = get_vectors(10)
  vectors:shift(m.LEFT * m.FRAME_X_RADIUS * 2 / 3)
  local arrays = get_arrays()
  local functions = get_functions()
  functions:shift(m.RIGHT * m.FRAME_X_RADIUS * 2 / 3)

  scene:add(h_line, v_lines[1], v_lines[2])
  scene:play(m.Create(vectors, { run_time = 3 }))
  scene:play(m.Write(arrays))
  scene:play(m.Write(functions))
  scene:wait()
  scene:play(m.Write(title))
end
