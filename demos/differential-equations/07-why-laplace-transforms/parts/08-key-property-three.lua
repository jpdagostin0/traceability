-- KeyProperties (derivative_supplements.py), third property: Mortimer
-- points at it as the derivative rule L{f'} = sF(s) - f(0) is written.
--
-- Adapted from 3Blue1Brown's "Why Laplace transforms are so useful"
-- (_2025/laplace/derivative_supplements.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('A third key property', { source = 270 })
  C.restore('key_properties', scene)
  scene:set_camera_orientation({ phi = 0, theta = -90 * m.DEGREES, zoom = 1, focus = { 0, 0, 0 } })
  local K = C.key_properties
  local number_labels, properties = K.number_labels, K.properties
  local deriv_prop = properties[3]

  local morty = m.Mortimer():flip()
  morty:next_to(number_labels[3], m.DR, 0.7)
  -- frame.animate.set_height(12, about_edge=UP)
  C.frame_to(scene, { 0, -2, 0 }, 12, { added_anims = {
    m.FadeIn(morty),
    morty:animate():change('raise_left_hand', number_labels[3]),
    m.VGroup(properties[1], properties[2], number_labels[1], number_labels[2]):animate():set_opacity(0.5),
    m.Write(number_labels[3]),
  } })
  scene:wait()
  scene:play(m.LaggedStart(
    m.Write(deriv_prop[1]),
    m.GrowArrow(deriv_prop[2]),
    m.FadeIn(deriv_prop[3], { shift = m.RIGHT * 0.25 }),
    morty:animate():change('pondering', deriv_prop[1])))
  scene:play(m.Blink(morty))
  scene:wait()
  scene:play(m.Write(deriv_prop[4]), morty:animate():change('raise_right_hand', deriv_prop[4]))
  scene:play(m.Blink(morty))
  scene:wait(2)
end
