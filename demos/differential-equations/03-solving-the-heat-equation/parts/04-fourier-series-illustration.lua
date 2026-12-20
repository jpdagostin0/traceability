-- FourierSeriesIllustraiton (_2019/diffyq/part3/staging.py): cosine waves
-- (4/pi)(-1)^((n-1)/2) cos(n pi x)/n for odd n are added one by one, their
-- partial sums closing in on the step function on the right.
--
-- Adapted from 3Blue1Brown's "Solving the heat equation | DE3"
-- (github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local H = require 'parts.heat'

local PI = math.pi
local cos = math.cos

local COLORS = { m.BLUE, m.GREEN, m.RED, m.YELLOW, m.PINK }

local function nth_func(n)
  local c = (4 / PI) * (1 / n) * ((n - 1) / 2 % 2 == 0 and 1 or -1)
  return function(x) return c * cos(PI * n * x) end
end

local function axes_with_numbers()
  local axes = m.Axes({
    x_range = { 0, 1, 0.25 }, y_range = { -1, 1, 0.5 }, x_length = 4, y_length = 2,
    axis_config = { include_tip = false },
  })
  local nums = m.VGroup()
  for _, x in ipairs({ 0.5, 1 }) do
    nums:add(m.Tex(string.format('%.1f', x), { font_size = 28 }):next_to(axes:c2p(x, 0), m.DOWN, 0.15))
  end
  for _, y in ipairs({ -1, 1 }) do
    nums:add(m.Tex(string.format('%.1f', y), { font_size = 28 }):next_to(axes:c2p(0, y), m.LEFT, 0.15))
  end
  axes:add(nums)
  return axes
end

return function(scene)
  H.begin(scene, 'Fourier series', 108)
  local n_range = {}
  for n = 1, 29, 2 do n_range[#n_range + 1] = n end

  -- get_axes_arrow_axes
  local axes1 = axes_with_numbers()
  local axes2 = axes_with_numbers()
  local arrow = m.Arrow(m.LEFT, m.RIGHT, { color = m.WHITE })
  local group = m.VGroup(axes1, arrow, axes2)
  group:arrange(m.RIGHT, m.MED_LARGE_BUFF)
  group:shift(m.UP * 2)
  group:shift_onto_screen()

  -- get_target_func_graph: the step with its midpoint dot.
  local step = m.VGroup(
    axes2:plot(function() return 1 end, { x_range = { 0, 0.5 }, color = m.YELLOW, stroke_width = 3 }),
    axes2:plot(function() return -1 end, { x_range = { 0.5, 1 }, color = m.YELLOW, stroke_width = 3 }),
    m.Dot(axes2:c2p(0.5, 0), { color = m.YELLOW }):scale(0.5)
  )
  axes2:add(step)

  local sine_graphs, partial_sums = {}, {}
  for k, n in ipairs(n_range) do
    sine_graphs[k] = axes1:plot(nth_func(n), { samples = 40 * n + 40, color = COLORS[(k - 1) % #COLORS + 1],
      stroke_width = 3 })
    partial_sums[k] = axes1:plot(function(x)
      local s = 0
      for j = 1, k do s = s + nth_func(n_range[j])(x) end
      return s
    end, { samples = 40 * n + 40, color = COLORS[(k - 1) % #COLORS + 1], stroke_width = 3 })
  end

  -- get_sum_tex (\Big instead of a \left( split across parts).
  local sum_tex = m.Tex('\\frac{4}{\\pi} \\Big(', '\\frac{\\cos(\\pi x)}{1}', '-\\frac{\\cos(3\\pi x)}{3}',
    '+\\frac{\\cos(5\\pi x)}{5}', '- \\cdots \\Big)', { display = true })
  sum_tex:scale(0.75)
  -- Placed by a one-piece twin: a multi-part Tex's edges are not its ink's.
  local twin = m.Tex('\\frac{4}{\\pi} \\Big(\\frac{\\cos(\\pi x)}{1} -\\frac{\\cos(3\\pi x)}{3}'
    .. ' +\\frac{\\cos(5\\pi x)}{5} - \\cdots \\Big)', { display = true })
  twin:scale(0.75)
  twin:next_to(axes1, m.DOWN, m.LARGE_BUFF)
  twin:shift(m.RIGHT)
  sum_tex:move_to(twin)
  local target_func_tex = m.Tex('\\begin{cases} 1 & \\text{if } x < 0.5 \\\\ 0 & \\text{if } x = 0.5 \\\\ '
    .. '-1 & \\text{if } x > 0.5 \\end{cases}', { display = true })
  target_func_tex:next_to(axes2, m.DOWN)
  target_func_tex:match_y(sum_tex)
  local eq = m.Tex('=')
  eq:move_to((target_func_tex:get_left() + twin:get_right()) * 0.5)
  local range_words = m.TexText('For $0 \\le x \\le 1$')
  range_words:next_to(m.VGroup(twin, target_func_tex), m.DOWN)

  scene:add(axes1, arrow, axes2)
  scene:add(sum_tex, eq, target_func_tex)
  scene:add(range_words)

  local rt = 0.85
  local curr
  for k, sine_graph in ipairs(sine_graphs) do
    local rect
    if k <= 3 then
      -- Tex parts carry the whole expression's box: size the box by hand.
      rect = m.Rectangle({ width = 1.3, height = 1.05, color = sine_graph:get_color(), stroke_width = 3 })
      rect:move_to(sum_tex[k + 1]:get_center())
    end
    local anims1 = { m.Create(sine_graph) }
    if rect then anims1[#anims1 + 1] = m.Create(rect) end
    anims1[#anims1 + 1] = { run_time = rt }
    scene:play(unpack(anims1))
    local anims2 = { m.ReplacementTransform(sine_graph, partial_sums[k]) }
    if curr then anims2[#anims2 + 1] = m.FadeOut(curr) end
    if rect then anims2[#anims2 + 1] = m.FadeOut(rect) end
    anims2[#anims2 + 1] = { run_time = rt }
    scene:play(unpack(anims2))
    curr = partial_sums[k]
  end
end
