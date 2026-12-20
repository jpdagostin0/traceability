-- SolveDampedSpringEquation (F = ma): m x'' = -k x - mu x', with the
-- spring springing back and forth beside it (KIsSomeConstant, WriteMu).
--
-- Adapted from 3Blue1Brown's "The Physics of Euler's Formula | Laplace
-- Transform Prelude" (_2025/laplace/shm.py and prequel_equations.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
return function(scene) require('parts.basic_spring').spring_equation(scene) end
