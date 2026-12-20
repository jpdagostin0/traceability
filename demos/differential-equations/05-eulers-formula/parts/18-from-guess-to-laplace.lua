-- FromGuessToLaplace: the "strategy" of guessing e^{st}
-- seems dumb, and leads to the Laplace transform.
--
-- Adapted from 3Blue1Brown's "The Physics of Euler's Formula | Laplace
-- Transform Prelude" (_2025/laplace/shm.py and prequel_equations.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
return function(scene) require('parts.guess').from_guess_to_laplace(scene) end
