-- NotSameEffectAsRotating, ShowParameterization, RdLabels and
-- SameEffectAsRotating: stretching a rectangle's width by R/d and its height
-- by d/R is a 90 degree turn only when its sides start in the ratio d : R,
-- which the sphere's parameterization happens to give.
--
-- Adapted from 3Blue1Brown's "But why is a sphere's surface area four times
-- its shadow?" (_2018/sphere_area.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local DEG = m.DEGREES

--- SameEffectAsRotating with `rectangle_config`'s width and height.
local function same_effect_as_rotating(scene, width, height)
  local x_stretch, y_stretch = 2, 0.5
  local rect1 = m.Rectangle({ width = width, height = height, stroke_width = 0, fill_color = m.YELLOW, fill_opacity = 1 })
  local rect2 = rect1:copy()
  rect2:stretch(x_stretch, 1)
  rect2:stretch(y_stretch, 2)
  local rotated_rect1 = rect1:copy()
  rotated_rect1:rotate(-90 * DEG)
  local arrow = m.Arrow(m.ORIGIN, m.RIGHT, { buff = 0, color = m.WHITE })
  local group = m.VGroup(rect1, arrow, rect2)
  group:arrange(m.RIGHT)
  group:center()
  local moving_rect = rect1:copy()

  local low_brace = m.always_redraw(function() return m.Brace(moving_rect, m.DOWN, { buff = m.SMALL_BUFF }) end)
  local right_brace = m.always_redraw(function() return m.Brace(moving_rect, m.RIGHT, { buff = m.SMALL_BUFF }) end)
  local times_R_over_d = m.always_redraw(function()
    return m.Tex('\\times {R \\over d}'):next_to(moving_rect:get_bottom(), m.DOWN, 0.6)
  end)
  local times_d_over_R = m.always_redraw(function()
    return m.Tex('\\times {d \\over R}'):next_to(moving_rect:get_right(), m.RIGHT, 0.5)
  end)

  scene:add(rect1, arrow)
  scene:play(moving_rect:animate():move_to(rect2))
  scene:add(low_brace)
  scene:play(moving_rect:animate():stretch_to_fit_width(rect2:get_width()), m.FadeIn(times_R_over_d))
  scene:add(right_brace)
  scene:play(moving_rect:animate():stretch_to_fit_height(rect2:get_height()), m.FadeIn(times_d_over_R))
  scene:wait()
  rotated_rect1:move_to(rect2)
  scene:play(m.TransformFromCopy(rect1, rotated_rect1, { path_arc = -90 * DEG, run_time = 2 }))
  scene:wait()
end

local function show_parameterization(scene)
  local function colored(...)
    local t = m.Tex(...)
    t:set_color_by_tex('u', m.PINK)
    t:set_color_by_tex('v', m.GREEN)
    return t
  end
  local vector = m.MobjectMatrix({
    { colored('\\cos(', 'u', ')\\sin(', 'v', ')') },
    { colored('\\sin(', 'u', ')\\sin(', 'v', ')') },
    { colored('\\cos(', 'v', ')') },
  })
  vector:to_edge(m.UP)
  local ranges = m.VGroup(
    colored('0 \\le ', 'u', ' \\le 2\\pi'),
    colored('0 \\le ', 'v', ' \\le \\pi'),
    m.TexText('Sample $u$ and $v$ with \\\\ the same density')
  )
  ranges:arrange(m.DOWN)
  ranges:next_to(vector, m.DOWN)
  scene:add(vector, ranges)
  scene:wait(4)
end

local function rd_labels(scene)
  local rect = m.Rectangle({ height = 1, width = 0.5 })
  local cR = m.Tex('c', 'R')
  cR:next_to(rect, m.LEFT, m.SMALL_BUFF)
  local cd = m.Tex('c', 'd')
  cd:next_to(rect, m.DOWN, m.SMALL_BUFF)
  scene:add(rect)
  for _, label in ipairs({ cd, cR }) do
    label[2]:set_color(m.BLUE)
    scene:play(m.FadeInFromDown(label))
  end
  scene:wait(2)
end

return function(scene)
  scene:section('Not a rotation in general', { source = 506 })
  scene:clear()
  C.flat_camera(scene)
  same_effect_as_rotating(scene, 1.5, 1.5)
  scene:section('The parameterization', { source = 516 })
  scene:clear()
  show_parameterization(scene)
  scene:section('Sides d to R', { source = 521 })
  scene:clear()
  rd_labels(scene)
  scene:section('A 90 degree rotation', { source = 525 })
  scene:clear()
  same_effect_as_rotating(scene, 1, 2)
  scene:wait(4)
end
