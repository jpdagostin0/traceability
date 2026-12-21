-- DetEquationLineOfReasoning: an externally animated scene (not in
-- quick_eigen.py). The video holds the "Quick review" screen with the four
-- equations here instead, so the port does too.
--
-- Adapted from 3Blue1Brown's "A quick trick for computing eigenvalues"
-- (_2021/quick_eigen.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
return function(scene)
  scene:section('A minus lambda I squishes space', { source = 62 })
  scene:wait(2)
end
