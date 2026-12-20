-- Test (_2015/ka_playgrounds/parametric_curves.py): the previous video's
-- picture of a one-parameter function, a vector from the origin whose tip
-- draws the spiral 0.5 (t cos t, t sin t), drawn twice.
--
-- Adapted from 3Blue1Brown's KA playground scenes (github.com/3b1b/videos)
-- for Grant Sanderson's "Parametric surfaces" (Khan Academy).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local S = require 'parts.surface'

return function(scene)
  scene:section('Last time: one parameter', { source = 18 })
  scene:clear()
  scene:set_camera_orientation(S.FLAT_VIEW)

  local axes = m.Axes({ x_range = { -5, 5, 1 }, y_range = { -5, 5, 1 } })
  local function func(t)
    return { 0.5 * t * math.cos(t), 0.5 * t * math.sin(t), 0 }
  end

  local words = m.TexText('Parametric functions')
  words:set_color(m.YELLOW)
  words:to_corner(m.UL)
  words:fix_in_frame()
  scene:add(words)

  scene:play(m.ShowCreation(axes))
  scene:wait(2)
  local first = m.VectorDraw(func)
  scene:play(first)
  scene:wait(3)
  scene:clear()
  scene:add(axes, words)
  scene:wait()
  scene:play(m.VectorDraw(func, { rate_func = m.rush_from }))
  scene:wait()
end
