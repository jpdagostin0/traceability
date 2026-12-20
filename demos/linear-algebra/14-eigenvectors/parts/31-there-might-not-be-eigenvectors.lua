-- ThereMightNotBeEigenvectors: there could be no eigenvectors. (stand-in pi creatures)
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (_2016/eola/chapter10.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Maybe no eigenvectors', { source = 645 })
  local staging = C.staging(scene)
  staging:teacher_says(C.text('There could be \\\\ \\emph{no} eigenvectors'))
  C.random_blink(scene, staging, 1)
end
