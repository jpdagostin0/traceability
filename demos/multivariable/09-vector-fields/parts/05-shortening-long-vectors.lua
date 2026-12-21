-- ShorteningLongVectors: another field, its arrows all one length but
-- coloured by their true length (red long, blue short), then scaled roughly
-- in proportion so the blue ones shrink to almost nothing.
--
-- Adapted from 3Blue1Brown's _2018/div_curl.py (github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- The video shows a vector field grapher here (footage, not manim); this
-- div_curl field stands in for it, without the scene's title.
--
-- Change: the original contrasts the coloured field with arrows at their
-- true length in white; the video at this point scales them "roughly
-- proportional" and capped, so the target here is that field.
local m = require 'manim'
local D = require 'parts.div_curl'

return function(scene)
  scene:section('Colour shows length', { source = 251 })
  scene:clear()
  D.add_plane(scene)
  local func = D.four_swirls_function
  local adjusted = m.VectorField(func)
  local proportional = m.VectorField(func, { length_func = function(n) return 0.45 * math.min(1, n / 2) end })
  for i, v in ipairs(adjusted.submobjects) do
    v:save_state()
    v.target = proportional.submobjects[i]
  end
  scene:play(m.LaggedStartMap(m.GrowArrow, adjusted, { run_time = 2 }))
  scene:wait(4)
  local legend = m.VGroup(m.TexText('long'), m.TexText('short'))
  legend[1]:set_color(m.RED)
  legend[2]:set_color(m.BLUE)
  legend:arrange(m.DOWN, m.SMALL_BUFF)
  legend:to_corner(m.DR, 0.4)
  legend:add_background_rectangle({ opacity = 0.9 })
  scene:add_foreground_mobjects(legend)
  scene:play(m.FadeIn(legend[1]))
  scene:wait(2)
  scene:play(m.FadeIn(legend[2]))
  scene:wait(4)

  scene:section('Scaled roughly in proportion', { source = 274 })
  scene:play(m.LaggedStartMap(m.MoveToTarget, adjusted, { run_time = 3 }))
  scene:wait(10)
end
