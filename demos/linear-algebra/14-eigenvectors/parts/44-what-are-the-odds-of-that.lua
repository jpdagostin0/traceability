-- WhatAreTheOddsOfThat: what are the odds of basis vectors being eigenvectors? (stand-in pi creatures)
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (_2016/eola/chapter10.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('What are the odds?', { source = 876 })
  local staging = C.staging(scene)
  staging:student_says(C.text('Sure, but what are the \\\\ odds of that happening?'))
  C.random_blink(scene, staging, 1)
  staging:play_student_changes({ 'pondering' })
  C.random_blink(scene, staging, 1)
end
