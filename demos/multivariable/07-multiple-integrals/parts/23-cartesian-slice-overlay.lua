-- CartesianSliceOverlay: the volume as the integral of the slices' areas,
-- C e^{-y^2} dy, which is C times C.
--
-- Adapted from 3Blue1Brown's "Why pi is in the normal distribution (beyond
-- integral tricks)" (_2023/gauss_int/integral.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- An overlay in the video, over the slices from CartesianSlices as the
-- camera sways: here a panel fixed in the frame over that 3D view. Each term
-- is its own Tex so boxes and arrows find it.
local m = require 'manim'
local G = require 'parts.gauss'
local C = require 'parts.common'

local function T(tex)
  return C.ctex(tex, { font_size = 48 },
    { ['{x}'] = '#58C4DD', ['{y}'] = '#FFFF00', ['C'] = '#FC6255' })
end

local function row(...)
  return m.VGroup(...):arrange(m.RIGHT, m.SMALL_BUFF)
end

return function(scene)
  scene:section('Adding up the slices', { source = 662 })
  G.camera_to(scene, G.orient(-83 + 20, nil, { run_time = 50, rate_func = m.there_and_back }))

  local integral1 = row(T('\\int_{-\\infty}^\\infty'), T('C \\cdot e^{-{y}^2}'), T('d{y}'))
  local integral2 = row(T('='), T('C'), T('\\int_{-\\infty}^\\infty e^{-{y}^2}d{y}'))
  local rhs = row(T('='), T('C^2'))
  local top_eq = m.VGroup(integral1, integral2, rhs):arrange(m.RIGHT, m.MED_SMALL_BUFF)
  top_eq:to_corner(m.UL)
  local sub_int = T('C = \\int_{-\\infty}^\\infty e^{-{x}^2} d{x}')
  sub_int:next_to(top_eq, m.DOWN, m.LARGE_BUFF, m.LEFT)
  local backing = m.BackgroundRectangle(m.VGroup(top_eq, sub_int), { opacity = 0.85, buff = 0.3 })
  for _, mob in ipairs({ backing, top_eq, sub_int }) do mob:fix_in_frame() end
  scene:add(backing)
  scene:play(m.FadeIn(integral1))
  scene:wait()

  -- Spell out meanings of each part
  scene:section('The area of a slice', { source = 673 })
  local area_part = integral1[2]
  local volume_part = m.VGroup(integral1[2], integral1[3])
  local area_rect = m.SurroundingRectangle(area_part, { buff = 0.05, color = m.TEAL, stroke_width = 1,
    fill_color = m.TEAL, fill_opacity = 0.25 }):fix_in_frame()
  local volume_rect = m.SurroundingRectangle(volume_part, { buff = 0.05, color = m.TEAL, stroke_width = 1,
    fill_color = m.TEAL, fill_opacity = 0.25 }):fix_in_frame()
  local area_word = m.Text('Area of a slice'):next_to(area_rect, m.DOWN, m.LARGE_BUFF, m.LEFT):fix_in_frame()
  local volume_word = m.Text('Volume of a slice'):next_to(volume_rect, m.DOWN, m.LARGE_BUFF, m.LEFT):fix_in_frame()
  local arrow1 = m.Arrow(area_rect:get_bottom(), area_word:get_top()):fix_in_frame()
  local arrow2 = m.Arrow(volume_rect:get_bottom(), volume_word:get_top()):fix_in_frame()
  scene:play(m.FadeIn(area_rect), m.GrowArrow(arrow1), m.FadeIn(area_word))
  scene:wait()
  scene:section('The volume of a slice', { source = 676 })
  scene:play(m.Transform(area_rect, volume_rect), m.Transform(arrow1, arrow2), m.Transform(area_word, volume_word))
  -- The video holds the volume label until C's meaning comes in.
  scene:wait(4)
  scene:play(m.FadeOut(area_rect), m.FadeOut(arrow1), m.FadeOut(area_word))
  scene:wait(0.5)

  -- Show meaning of C
  scene:section('C is the mystery constant', { source = 683 })
  local box = m.SurroundingRectangle(sub_int, { color = m.RED, stroke_width = 2 }):fix_in_frame()
  local c_part = integral1[2]
  local arrow = m.Arrow(c_part:get_bottom() + 0.6 * m.LEFT, box:get_top(), { color = m.RED }):fix_in_frame()
  local box_start = box:copy():replace(c_part, nil, true):set_opacity(0)
  local sub_start = sub_int:copy():replace(c_part, nil, true):set_opacity(0)
  scene:add(box_start, sub_start)
  scene:play(m.Create(arrow), m.ReplacementTransform(box_start, box), m.ReplacementTransform(sub_start, sub_int))
  scene:wait()
  scene:section('Factor out C', { source = 692 })
  scene:play(m.TransformFromCopy(integral1, integral2, { path_arc = 30 * m.DEGREES }))
  scene:wait()

  -- Expand
  local box2 = m.SurroundingRectangle(integral2[3], { buff = m.SMALL_BUFF, color = m.RED, stroke_width = 1 }):fix_in_frame()
  scene:play(m.TransformFromCopy(box, box2))
  scene:wait()
  scene:section('C squared', { source = 705 })
  scene:play(m.FadeOut(box2), m.Write(rhs))
  scene:wait()

  -- Emphasize C^2
  local C2 = rhs[2]
  local everything = m.VGroup(integral1, integral2, sub_int, box, arrow)
  scene:play(m.ApplyMethod(C2, function(c) c:scale(2, { about_point = c:get_left() + 0.1 * m.LEFT }) end))
  scene:play(m.FlashAround(C2, { time_width = 1.5, run_time = 3 }),
    m.ApplyMethod(everything, function(e) e:set_opacity(0.7) end))
  scene:wait()
end
