-- ThreeMainObservations (_2019/diffyq/part3/wordy_scenes.py): Fourier's
-- thought bubble becomes three numbered observations: sine = nice,
-- linearity, Fourier series. Fourier's portrait is a titled card.
--
-- Adapted from 3Blue1Brown's "Solving the heat equation | DE3"
-- (github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local H = require 'parts.heat'

return function(scene)
  H.begin(scene, 'Three main observations', 87)
  local fourier = m.ImageMobject('Joseph Fourier', { height = 5, caption = 'portrait' })
  fourier:to_corner(m.DR)
  fourier:shift(m.LEFT)
  local tip = fourier:get_corner(m.UL) + m.DR * 0.5
  local bubble = m.ThoughtBubble(m.Rectangle({ width = 2.6, height = 1.6, stroke_width = 0 }),
    { at = tip, direction = m.RIGHT, kind = 'thought' })

  local observations = m.VGroup(
    m.TexText('1)', ' Sine = Nice'),
    m.TexText('2)', ' Linearity'),
    m.TexText('3)', ' Fourier series')
  )
  -- Lined up by their numbers (multi-part TexText edges are not their
  -- ink's, so aligned_edge = LEFT would not line them up).
  observations:scale(1.4)
  for i, obs in ipairs(observations.submobjects) do
    obs:shift(m.vec(-5.6 - obs[1]:get_center()[1], 2.4 - 2.4 * (i - 1) - obs:get_center()[2], 0))
  end

  scene:add(fourier)
  scene:play(m.Create(bubble))
  scene:wait()
  scene:play(m.LaggedStart(
    m.TransformFromCopy(bubble.shape, observations[1][1]),
    m.TransformFromCopy(bubble.shape, observations[2][1]),
    m.TransformFromCopy(bubble.shape, observations[3][1]),
    { lag_ratio = 0.2 }))
  scene:play(m.FadeOut(fourier), m.FadeOut(bubble))
  scene:wait()
  for i, source in ipairs({ 92, 97, 103 }) do
    if i > 1 then scene:section('Observation ' .. i, { source = source }) end
    scene:play(m.FadeIn(observations[i][2], { shift = m.LEFT }))
    scene:wait()
  end
end
