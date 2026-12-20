-- TourOfDifferentialEquations (staging.py): the series as five thumbnails
-- along a curve, then a zoom into the first one.
--
-- Adapted from 3Blue1Brown's "Differential equations, a tourist's guide"
-- (_2019/diffyq/part1/ of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local PI = math.pi

-- A small phase-space picture (the LovePhaseSpace image in the original).
local function phase_space_preview(rect)
  local g = m.VGroup()
  for x = -3, 3 do
    for y = -1, 1 do
      local p = m.vec(x * 0.5, y * 0.5, 0)
      local v = m.vec(y, -x - 0.3 * y, 0) * 0.08
      g:add(m.Arrow(p, p + v, { buff = 0, stroke_width = 2, tip_length = 0.06,
        color = m.interpolate_color(m.BLUE, m.RED, math.min(1, math.sqrt(x * x + y * y) / 3)) }))
    end
  end
  g:set_height(0.7 * rect:get_height()):move_to(rect)
  return g
end

-- The heated surface image of the original, as a strip of temperatures.
local function heat_preview(rect)
  local g = m.VGroup()
  local n = 24
  local w = 0.8 * rect:get_width() / n
  for i = 1, n do
    local x = (i - 0.5) / n
    local temp = 0.5 + 0.5 * math.sin(PI * x * 3) * math.exp(-x)
    g:add(m.Rectangle({ width = w, height = 0.5 * rect:get_height() * (0.3 + temp), stroke_width = 0,
      fill_color = m.interpolate_color(m.BLUE, m.RED, temp), fill_opacity = 1 }))
  end
  g:arrange(m.RIGHT, 0, { aligned_edge = m.DOWN })
  g:move_to(rect)
  return g
end

local function fourier_preview(rect)
  local colors = { m.BLUE, m.GREEN, m.YELLOW, m.RED, m.RED_E, m.PINK }
  local waves = m.VGroup()
  for N, color in ipairs(colors) do
    waves:add(m.FunctionGraph(function(x)
      local s = 0
      for n = 1, 2 * (N - 1) + 2, 2 do s = s + math.sin(n * PI * x) / n end
      return s
    end, { x_range = { 0, 2 }, color = color, stroke_width = 1.5 }))
  end
  waves:stretch_to_fit_width(0.8 * rect:get_width())
  waves:stretch_to_fit_height(0.6 * rect:get_height())
  waves:move_to(rect)
  return waves
end

local function matrix_exponent(rect)
  local matrix = m.IntegerMatrix({ { 3, 1 }, { 4, 1 } }, { h_buff = 0.8, v_buff = 0.6 })
  local e = m.Tex('e'):scale(2)
  local t = m.Tex('t'):scale(1.5):next_to(matrix, m.RIGHT, m.SMALL_BUFF)
  e:move_to(matrix:get_corner(m.DL), m.UR)
  local group = m.VGroup(e, matrix, t)
  group:set_height(0.7 * rect:get_height())
  local randy = m.Randolph({ mode = 'confused' }):set_height(0.4 * rect:get_height())
  randy:next_to(group, m.LEFT, m.SMALL_BUFF):align_to(group, m.DOWN)
  group:add(randy)
  group:move_to(rect)
  return group
end

local function laplace_symbol(rect)
  return m.Tex('\\mathcal{L}\\left\\{f(t)\\right\\}'):set_width(0.8 * rect:get_width()):move_to(rect)
end

return function(scene)
  scene:section('A tour of differential equations', { source = 22 })
  C.reset(scene)
  scene:add(C.grey_background())
  local title = m.TexText('A Tourist\'s Guide \\\\ to Differential \\\\ Equations'):scale(1.5):to_corner(m.UR)
  scene:add(title)

  local bez = {}
  for i = 0, 80 do
    local t = i / 80
    local a, b, c, d = (1 - t) ^ 3, 3 * (1 - t) ^ 2 * t, 3 * (1 - t) * t * t, t ^ 3
    bez[#bez + 1] = m.vec(-5 * a + 3 * b - 3 * c + 5 * d, 3 * a + 3 * b - 3 * c - 3 * d, 0)
  end
  local line = m.VMobject(bez, { color = m.WHITE, stroke_width = 4 })
  line:shift(m.MED_SMALL_BUFF * m.LEFT)
  local thumbnails = m.VGroup()
  local builders = { phase_space_preview, heat_preview, fourier_preview, matrix_exponent, laplace_symbol }
  for i, build in ipairs(builders) do
    local rect = m.ScreenRectangle({ height = 1.5, stroke_width = 2, stroke_color = m.WHITE,
      fill_color = m.BLACK, fill_opacity = 1 })
    rect:move_to(line:point_from_proportion((i - 1) / 4))
    thumbnails:add(m.VGroup(rect, build(rect)))
  end
  local dots = m.Tex('\\dots'):next_to(thumbnails[5], m.RIGHT)

  local grows = {}
  for i = 1, 5 do grows[i] = m.GrowFromCenter(thumbnails[i], { run_time = 5 * 0.7 / 5 * 1.4 }) end
  grows[#grows + 1] = { lag_ratio = 1 }
  scene:play(m.Create(line, { run_time = 5 * 5 / 6, rate_func = m.smooth }),
    m.LaggedStart(unpack(grows)), { run_time = 5 })
  scene:play(m.Write(dots))
  scene:wait()

  -- zoom_in_to_one_thumbnail: the camera frame replaces the first one.
  local first = thumbnails[1][1]
  scene:move_camera({ focus = first:get_center(), zoom = m.FRAME_HEIGHT / first:get_height(), run_time = 3 })
  scene:wait()
end
