-- FromPropertyToLaplaceTransform (derivatives.py): the goal, d/dt becoming
-- times s, and threads of reasoning from it that lead to the Laplace
-- transform and its inversion formula as one pair.
--
-- Adapted from 3Blue1Brown's "Why Laplace transforms are so useful"
-- (_2025/laplace/derivatives.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

-- get_thread: a smooth random walk to the right (a fixed seed here).
local seed = 7
local function rand()
  seed = (seed * 1103515245 + 12345) % 2147483648
  return seed / 2147483648
end

local function get_thread(start, n_steps)
  local pts = { { start[1], start[2], 0 } }
  for _ = 1, n_steps or 20 do
    local a = (rand() - 0.5) * math.pi / 2
    local p = pts[#pts]
    pts[#pts + 1] = { p[1] + 0.15 * math.cos(a), p[2] + 0.15 * math.sin(a), 0 }
  end
  local path = m.VMobject(pts, { color = m.GREY, stroke_width = 1 })
  path:make_smooth()
  return path
end

return function(scene)
  C.start(scene, 'Reinventing the transform', 1329)
  local prop = m.VGroup(C.tex('d / d@t', { font_size = 72 }), m.Vector(m.DOWN, { stroke_width = 5 }),
    C.tex('\\times @s', { font_size = 72 }))
  prop:arrange(m.DOWN, 0.25):to_edge(m.LEFT, 1.0)
  local prop_rect = C.rect(prop, { buff = 0.4, color = m.GREEN, stroke_width = 2 })
  local goal = m.Text('Goal', { font_size = 72, color = m.GREEN }):next_to(prop_rect, m.UP)
  scene:add(prop)
  scene:play(m.Create(prop_rect), m.Write(goal))

  -- Show threads
  local n = 10
  local threads = m.VGroup()
  for i = 0, n - 1 do
    threads:add(get_thread(prop_rect:get_right() + m.UP * (0.5 - i / (n - 1))))
  end
  scene:play(m.LaggedStartMap(m.Create, threads, { lag_ratio = 1 / n, run_time = 4 }))
  scene:wait()

  -- Transforms
  scene:section('A transform and its inverse', { source = 1344 })
  local transforms = m.VGroup(
    C.dtex('F(@s) = \\int_0^\\infty f(@t) e^{-@s@t} d@t'),
    C.dtex('f(@t) = \\frac{1}{2\\pi i} \\int_{a - i\\infty}^{a + i\\infty} F(@s) e^{@s@t} d@s'))
  transforms:arrange(m.DOWN, 2.5):to_edge(m.RIGHT)
  local rects = m.VGroup(C.rect(transforms[1], { color = m.GREY, stroke_width = 1 }),
    C.rect(transforms[2], { color = m.GREY, stroke_width = 1 }))
  local v_line = m.Line(rects[1]:get_bottom(), rects[2]:get_top(), { color = m.GREY, stroke_width = 1 })
  local h_line = m.Line(prop_rect:get_right(), v_line:get_center(), { color = m.GREY, stroke_width = 1 })
  local merges = {}
  for i = 1, n do merges[i] = m.Transform(threads[i], h_line:copy()) end
  merges.lag_ratio, merges.run_time = 0.1, 3
  scene:play(m.LaggedStart(unpack(merges)))
  scene:remove(threads)
  scene:add(h_line)
  scene:play(m.GrowFromCenter(v_line, { run_time = 0.5 }))
  scene:play(m.FadeIn(rects), m.FadeIn(transforms))
  scene:wait()

  -- Unify
  scene:section('One unified pair', { source = 1352 })
  local target = transforms:copy()
  target:space_out_submobjects(0.7)
  -- MathJax's box of the inverse formula is narrower than its ink (the
  -- limits of the integral and the italic f stick out): a wider margin
  -- keeps the formula inside, as the source's SurroundingRectangle.
  local new_rect = C.rect(target, { buff = 0.35, color = m.GREY, stroke_width = 2 })
  scene:play(m.Transform(transforms, target), m.ReplacementTransform(rects, new_rect),
    v_line:animate():scale(0), h_line:animate():put_start_and_end_on(prop_rect:get_right(), new_rect:get_left()))
  scene:wait(10)
end
