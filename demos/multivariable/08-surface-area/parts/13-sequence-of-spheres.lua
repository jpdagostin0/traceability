-- SequenceOfSpheres: ever finer rectangulated spheres above their equal
-- cylinders, both sequences heading for the same limit.
--
-- Adapted from 3Blue1Brown's "But why is a sphere's surface area four times
-- its shadow?" (_2018/sphere_area.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local DEG = m.DEGREES

return function(scene)
  scene:section('Finer and finer coverings', { source = 567 })
  scene:clear()
  local n_shapes = 4
  -- 4 to 16 rings (the video's 6 to 48: its finest pair alone has 9000 faces).
  local spheres, cylinders = m.VGroup(), m.VGroup()
  for k = 1, n_shapes do
    local n = 4 * k
    spheres:add(C.get_sphere({ resolution = { n, 2 * n } }))
    cylinders:add(C.get_cylinder({ resolution = { n, 2 * n }, stroke_width = 0 }))
  end
  local groups = m.VGroup(spheres, cylinders)
  groups:scale(0.5)
  for _, group in ipairs(groups.submobjects) do
    group:add(m.Tex('?'):scale(2))
    group:arrange(m.RIGHT, m.LARGE_BUFF)
  end
  groups:arrange(m.IN, 1.5)

  local all_equals = m.VGroup()
  for i = 1, n_shapes - 1 do
    local equals = m.Tex('\\Vert'):scale(1.5)
    equals:move_to((spheres[i]:get_critical_point(m.IN) + cylinders[i]:get_critical_point(m.OUT)) / 2)
    all_equals:add(equals)
  end

  local arrow_groups = m.VGroup()
  for _, group in ipairs(groups.submobjects) do
    local arrow_group = m.VGroup()
    for i = 1, #group.submobjects - 1 do
      local arrow = m.Tex('\\rightarrow')
      arrow:move_to((group[i]:get_right() + group[i + 1]:get_left()) / 2)
      arrow_group:add(arrow)
    end
    arrow_groups:add(arrow_group)
  end
  local q_marks = m.VGroup(spheres[n_shapes + 1], cylinders[n_shapes + 1])
  local final_arrows = m.VGroup(arrow_groups[1][n_shapes], arrow_groups[2][n_shapes])
  for _, arrow in ipairs(final_arrows.submobjects) do
    local dots = m.Tex('\\dots')
    dots:next_to(arrow, m.RIGHT, m.SMALL_BUFF)
    arrow:add(dots)
  end
  q_marks:shift(m.MED_LARGE_BUFF * m.RIGHT)
  local middle = q_marks:get_center()
  local tilted_final_arrows = m.VGroup(
    final_arrows[1]:copy():shift(0.4 * m.IN),
    final_arrows[2]:copy():shift(0.4 * m.OUT)
  )
  local final_q_mark = q_marks[1]:copy():move_to(middle)

  scene:set_camera_orientation({ phi = 80 * DEG, theta = -90 * DEG, zoom = 0.9, focus = m.ORIGIN })
  for i = 1, n_shapes do
    local anims = {
      m.FadeIn(spheres[i], { shift = 0.5 * m.LEFT }),
      m.FadeIn(cylinders[i], { shift = 0.5 * m.LEFT }),
    }
    if i > 1 then
      for _, arrow_group in ipairs(arrow_groups.submobjects) do anims[#anims + 1] = m.Write(arrow_group[i - 1]) end
    end
    anims[#anims + 1] = { run_time = 1 }
    scene:play(unpack(anims))
    if all_equals[i] then scene:play(m.GrowFromCenter(all_equals[i])) end
  end
  scene:play(m.FadeIn(q_marks, { shift = 0.5 * m.LEFT }), m.Write(final_arrows))
  scene:wait()
  scene:play(m.Transform(final_arrows, tilted_final_arrows), m.Transform(q_marks, m.VGroup(final_q_mark, final_q_mark:copy())))
  scene:wait(11)
end
