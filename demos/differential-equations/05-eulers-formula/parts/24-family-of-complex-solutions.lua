-- ShowFamilyOfComplexSolutions: scaling e^{+-i omega t}
-- by complex constants and adding them gives every solution; real ones
-- come from the initial conditions.
--
-- Adapted from 3Blue1Brown's "The Physics of Euler's Formula | Laplace
-- Transform Prelude" (_2025/laplace/shm.py and prequel_equations.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
return function(scene) require('parts.rotating').family_of_complex_solutions(scene) end
