-- IllustrationUseVennDiagram: divergence and curl are illustrated by fluid
-- flow and useful for electricity, magnetism, phase flow and Stokes'
-- theorem.
--
-- Adapted from 3Blue1Brown's "Divergence and curl" (_2018/div_curl.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local D = require 'parts.div_curl'

return function(scene)
  scene:section('Illustrated by flow, useful elsewhere', { source = 119 })
  scene:clear()
  local title = m.Title('Divergence & Curl')
  title:to_edge(m.UP, m.MED_SMALL_BUFF)
  local useful_for = m.TexText('Useful for')
  useful_for:next_to(title, m.DOWN)
  useful_for:set_color(m.BLUE)

  local fluid_flow = m.TexText('Fluid \\\\ flow')
  fluid_flow:next_to(m.ORIGIN, m.UL)
  local ff_circle = m.Circle({ color = m.YELLOW })
  ff_circle:stretch_to_fit_width(fluid_flow:get_width() + 0.6)
  ff_circle:stretch_to_fit_height(fluid_flow:get_height() + 0.6)
  ff_circle:move_to(fluid_flow)
  fluid_flow:set_color(m.YELLOW)

  local big_circle = m.Circle({ fill_color = m.BLUE, fill_opacity = 0.2, stroke_color = m.BLUE })
  big_circle:stretch_to_fit_width(9)
  big_circle:stretch_to_fit_height(6)
  big_circle:next_to(useful_for, m.DOWN, m.SMALL_BUFF)

  local illustrated_by = m.TexText('Illustrated by')
  illustrated_by:next_to(big_circle:point_from_proportion(3 / 8), m.UL)
  illustrated_by:set_color(m.YELLOW)
  local arrow = m.CurvedArrow(illustrated_by:get_bottom(), ff_circle:get_left(), { angle = math.pi / 2, color = m.YELLOW })

  local examples = m.VGroup(m.TexText('Electricity'), m.TexText('Magnetism'), m.TexText('Phase flow'),
    m.TexText("Stokes' theorem"))
  local points = { m.vec(2, 0.5, 0), m.vec(2, -0.5, 0), m.vec(0, -2, 0), m.vec(-2, -1, 0) }
  for i, example in ipairs(examples.submobjects) do example:move_to(points[i]) end

  scene:play(m.Write(title, { run_time = 1 }))
  scene:play(m.Write(illustrated_by), m.Create(arrow), { run_time = 1 })
  scene:play(m.Create(ff_circle), m.FadeIn(fluid_flow))
  scene:wait()
  scene:play(m.Write(useful_for), m.DrawBorderThenFill(big_circle))
  scene:play(m.LaggedStartMap(m.FadeIn, examples, { run_time = 3 }))
  scene:wait()
end
