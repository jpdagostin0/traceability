-- SolveDampedSpringEquation (with JustAlgebra, BothPositiveNumbers): 
-- plugging e^{st} in leaves m s^2 + mu s + k = 0; without damping s = +-i omega.
--
-- Adapted from 3Blue1Brown's "The Physics of Euler's Formula | Laplace
-- Transform Prelude" (_2025/laplace/shm.py and prequel_equations.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
return function(scene) require('parts.guess').solve_for_s(scene) end
