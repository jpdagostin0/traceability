-- PrereqDeterminant: the determinant chapter is the prerequisite.
--
-- Adapted from 3Blue1Brown's "Cross products" (_2016/eola/chapter8.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local S = require 'parts.stills'

return function(scene)
  scene:section('Prerequisite: determinants', { source = 140 })
  scene:clear()
  C.flat(scene)
  C.title_and_screen(scene, 'Prerequisite: Understanding determinants', { width = m.FRAME_WIDTH - 2,
    card = 'The determinant', content = S.determinant })
  -- Room for the narration's long recommendation to rewatch chapter 5.
  scene:wait(9)
  scene:section('Worth a rewatch', { source = 148 })
end
