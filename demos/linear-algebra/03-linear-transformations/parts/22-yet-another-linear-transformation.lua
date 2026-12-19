-- YetAnotherLinearTransformation: [-1 3; 1 2]; how would you describe one of
-- these numerically?
--
-- Adapted from 3Blue1Brown's "Linear transformations and matrices"
-- (_2016/eola/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local E = require 'parts.eola'
local simple = require 'parts.simple-linear'

return function(scene)
  scene:section('Describing them numerically', { source = 208 })
  scene:clear()
  local lt = simple(scene, { { -1, 1 }, { 3, 2 } })
  local words = m.TexText('How would you describe \\\\ one of these numerically?', { color = m.GREEN })
  words:add_background_rectangle()
  words:to_edge(m.UP)
  local formula = m.Tex(E.column_tex({ 'x_\\text{in}', 'y_\\text{in}' }), '\\rightarrow ???? \\rightarrow',
    E.column_tex({ 'x_\\text{out}', 'y_{\\text{out}}' }))
  formula:add_background_rectangle()

  scene:play(m.Write(words))
  scene:wait()
  scene:section('A formula for the computer', { source = 215 })
  scene:play(lt.plane:animate():fade(0.7), lt.background_plane:animate():fade(0.7), m.Write(formula, { run_time = 2 }))
  scene:wait()
end
