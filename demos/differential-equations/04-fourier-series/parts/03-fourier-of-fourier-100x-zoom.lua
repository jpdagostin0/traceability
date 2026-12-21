-- FourierOfFourier100xZoom (_2019/diffyq/part4/long_fourier_scenes.py) and
-- Zoom100Label (staging.py).
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- A hundred times closer on the last tip, the clock slowed tenfold: the
-- littlest arrows spin frantically while the drawing barely moves. Then the
-- video's composite comes back: the full-screen zoom shrinks into the inset
-- beside the whole drawing.
local m = require 'manim'
local Z = require 'parts.zoom'

return function(scene)
  -- The zoom starts at 1:06 in the video; the section keeps its time.
  scene:sync(66)
  local fc = Z.setup(scene, {
    n_vectors = 300, max_circle_stroke_width = 0.3, slow_factor = 0.001, rect_scale_factor = 0.01,
    vector_config = { max_tip_length_to_length_ratio = 0.15 * 0.4, tip_length = 0.05 * 0.2, stroke_width = 3,
      min_length = 0.0001, max_stroke_width_to_length_ratio = 80 * 5 },
  })
  -- run_one_cycle
  fc.vector_clock:set_value(0.3)
  Z.follow_camera(fc, 15.5, true)
  -- Zoom100Label, laid over the zoom's upper right in editing.
  local label = m.TexText('100x Zoom'):scale(2)
  label:to_corner(m.UR, 0.6):fix_in_frame()
  scene:play(m.GrowFromCenter(label))
  scene:wait(3.5)
  scene:play(m.FadeOut(label))
  scene:sync(72)
  scene:section('Zoomed in a hundred times', { source = 72 })
  scene:wait(9.5)
  Z.reset_camera(scene)

  -- Back to the composite: the drawing resumed where FourierOfFourier left
  -- it (clock 1 at 0:37, a hundredth of a turn per second).
  local _, display = Z.inset_setup(scene, { clock = 1 + (scene.time - 37) * 0.01, full = true })
  Z.inset = { fc = fc, display = display }
  display:generate_target()
  Z.to_inset(display.target)
  scene:play(m.MoveToTarget(display, { run_time = 2 }))
  scene:wait(18)
end
