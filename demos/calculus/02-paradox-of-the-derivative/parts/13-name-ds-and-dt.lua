-- CompareTwoVerySimilarTimes, continued: the 0.01 s is dt, the 0.21 m is
-- ds, and the velocity is ds over dt.
--
-- Adapted from 3Blue1Brown's "The paradox of the derivative"
-- (_2017/eoc/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local G = require 'parts.graph-car'
local T = require 'parts.compare-times'

return function(scene)
  scene:section('dt and ds', { source = 313 })
  scene:clear()
  local t = T.new({ start_distance = 20, start_time = 3, end_distance = 20.21, end_time = 3.01,
    fade_at_the_end = false })
  scene:force_skipping()
  T.play(scene, t)
  scene:revert_to_original_skipping_status()

  local formula = t.formula
  local ds_symbols = m.VGroup(formula[2], formula[4])
  local dt_symbols = m.VGroup(formula[8], formula[10])
  local ds_brace = m.Brace(ds_symbols, m.UP)
  local ds_text = ds_brace:get_text('$ds$', { buff = m.SMALL_BUFF })
  ds_text:set_color(G.DISTANCE_COLOR)
  local dt_brace = m.Brace(dt_symbols, m.DOWN)
  local dt_text = dt_brace:get_text('$dt$', { buff = m.SMALL_BUFF })
  dt_text:set_color(G.TIME_COLOR)
  scene:play(m.GrowFromCenter(dt_brace), m.Write(dt_text))
  formula:add(dt_brace, dt_text)
  scene:wait(2)

  formula:generate_target()
  -- The braced formula keeps the old formula's top (the original moved it
  -- up half a unit, into the arrow above it).
  m.VGroup(ds_brace, ds_text, formula.target):move_to(formula, m.UP)
  scene:play(m.MoveToTarget(formula), m.GrowFromCenter(ds_brace), m.Write(ds_text))
  scene:wait(2)
end
