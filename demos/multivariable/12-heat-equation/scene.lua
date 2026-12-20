-- But what is a partial differential equation?
--
-- Adapted from 3Blue1Brown's "But what is a partial differential equation?
-- | DE2" (scenes in _2019/diffyq/part2/heat_equation.py, wordy_scenes.py,
-- staging.py, pi_scenes.py and fourier_series.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- A port of the video's scenes in their order, one module per manim Scene
-- class under parts/ (listed in parts/list.lua). Each part starts a
-- timeline section at the moment its scene starts in the video (`source`),
-- so the scene keeps the video's pace and the narration (the video's
-- captions) stays with the pictures. The flat scenes look through a
-- straight-down camera of the one ThreeDScene.
local m = require 'manim'

local scene = m.ThreeDScene({ title = 'But what is a partial differential equation?', fit = 'contain' })
scene:describe('A port of the video: a plate and rods whose temperatures even out, the heat equation, '
  .. 'temperature as a surface over position and time, partial derivatives, a discrete row of points '
  .. 'that tend to the average of their neighbours, and the second derivative that this becomes.')

local PARTS = require 'parts.list'
for _, part in ipairs(PARTS) do
  require('parts.' .. part)(scene)
end

scene:sync(PARTS.END)

scene:install()
