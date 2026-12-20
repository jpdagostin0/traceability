-- PrerequisiteKnowledge: the videos to know first (the thumbnails are
-- titled cards here).
--
-- Adapted from 3Blue1Brown's "Cramer's rule, explained geometrically"
-- (_2018/cramer.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Prerequisites', { source = 39 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  local randy = staging:get_students()[2]
  scene:add(randy)
  local title = m.TexText('Prerequisites')
  title:to_edge(m.UP)
  local h_line = m.Line(m.LEFT, m.RIGHT):scale(5)
  h_line:next_to(title, m.DOWN)
  local images = m.VGroup(
    m.ImageMobject('Determinants', { height = 2, aspect = 16 / 9, caption = 'Chapter 6' }),
    m.ImageMobject('Dot products', { height = 2, aspect = 16 / 9, caption = 'Chapter 9' }),
    m.ImageMobject('Linear systems', { height = 2, aspect = 16 / 9, caption = 'Chapter 7' })
  )
  images:arrange(m.RIGHT, m.LARGE_BUFF)
  images:set_width(m.FRAME_WIDTH - 1)
  images:next_to(h_line, m.DOWN, m.MED_LARGE_BUFF)
  scene:add(title)
  randy:change_mode('erm')
  scene:play(m.ShowCreation(h_line))
  scene:wait()
  for _, image in ipairs(images.submobjects) do
    local rect = m.SurroundingRectangle(image, { color = m.BLUE })
    randy:change_mode('pondering')
    scene:play(m.FadeInFromDown(image), m.FadeInFromDown(rect),
      randy:animate():look_at(image))
    scene:wait()
  end
end
