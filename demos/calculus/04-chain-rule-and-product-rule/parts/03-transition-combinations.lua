-- TransitionFromLastVideo, second half: sums, products and compositions,
-- why subtraction and division add nothing new, and a monstrous expression
-- peeled layer by layer.
--
-- Adapted from 3Blue1Brown's "Visualizing the chain rule and product rule"
-- (_2017/eoc/chapter4.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local T = require 'parts.transition'

return function(scene)
  scene:section('Combining functions', { source = 35 })
  scene:clear()
  local s = T.new(scene)
  -- The first half, which the video left for the spring.
  scene:force_skipping()
  T.simple_rules(s)
  scene:revert_to_original_skipping_status()

  -- ComingUp, which the video cuts in here: a screen previewing the product
  -- as an area and the three number lines of the chain rule.
  scene:wait(math.max(0, 43 - scene.time))
  local saved = {}
  for i, mob in ipairs(scene.mobjects) do saved[i] = mob end
  scene:clear()
  local title = m.TexText('Coming up...'):to_edge(m.UP)
  local screen = m.Screen({ height = m.FRAME_HEIGHT - 2, content = function()
    local box = m.Rectangle({ width = 1.3, height = 1.1, stroke_width = 0, fill_color = m.YELLOW, fill_opacity = 0.75 })
    box:move_to(m.LEFT * 4.6 + m.UP * 0.9)
    local right = m.Rectangle({ width = 0.12, height = 1.1, stroke_width = 0, fill_color = m.GREEN, fill_opacity = 0.75 })
    right:next_to(box, m.RIGHT, 0.04)
    local bottom = m.Rectangle({ width = 1.3, height = 0.18, stroke_width = 0, fill_color = m.GREEN, fill_opacity = 0.75 })
    bottom:next_to(box, m.DOWN, 0.04)
    local top_brace = m.Brace(box, m.UP)
    local sin = m.Tex('\\sin(x)'):scale(0.5):next_to(top_brace, m.UP, 0.05)
    local dsin = m.Tex('d(\\sin(x))'):scale(0.5):set_color(m.GREEN):next_to(sin, m.RIGHT, 0.12)
    local side_brace = m.Brace(box, m.RIGHT):shift(m.RIGHT * 0.12)
    local x2 = m.Tex('x^2'):scale(0.5):next_to(side_brace, m.RIGHT, 0.05)
    local dx2 = m.Tex('d(x^2)'):scale(0.5):set_color(m.GREEN):next_to(bottom, m.RIGHT, 0.25)
    local area = m.Tex('f(x) = \\sin(x)x^2 = ', '\\text{Area}'):scale(0.5):move_to(m.RIGHT * 0.8 + m.UP * 1.5)
    area[2]:set_color(m.YELLOW)
    local line = m.NumberLine({ x_range = { 0, 3, 0.25 }, length = 3.2 }):move_to(m.RIGHT * 0.9 + m.DOWN * 1.3)
    local nums = m.VGroup()
    for k = 0, 3 do nums:add(m.Tex(tostring(k)):scale(0.4):next_to(line:n2p(k), m.UP, 0.1)) end
    local marker = m.RegularPolygon({ n = 3, start_angle = math.pi / 2, fill_color = m.BLUE, fill_opacity = 1,
      stroke_width = 0 }):set_height(0.1):move_to(line:n2p(0.75), m.UP)
    local xl = m.Tex('x'):scale(0.4):next_to(marker, m.DOWN, 0.05)
    return m.VGroup(box, right, bottom, top_brace, sin, dsin, side_brace, x2, dx2, area, line, nums, marker, xl)
  end })
  screen:next_to(title, m.DOWN)
  scene:play(m.Write(title))
  scene:play(m.Create(screen.frame), m.FadeIn(screen.content))
  scene:wait(3)
  scene:clear()
  for _, mob in ipairs(saved) do scene.mobjects[#scene.mobjects + 1] = mob end
  scene:add()

  T.combination_rules(s)
  scene:section('Subtraction and division', { source = 60 })
  T.subtraction_and_division(s)
  scene:section('A monstrous expression', { source = 77 })
  T.monster(s)
  scene:section('Sum, product, composition', { source = 98 })
  T.bring_back(s)
end
