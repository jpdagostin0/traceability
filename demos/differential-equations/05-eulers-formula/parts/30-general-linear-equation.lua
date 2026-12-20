-- GeneralLinearEquation (with HoldUpGeneralLinear): any linear
-- constant-coefficient equation: e^{st} turns it into a polynomial in s,
-- whose roots give the exponentials every solution is built from.
--
-- Adapted from 3Blue1Brown's "The Physics of Euler's Formula | Laplace
-- Transform Prelude" (_2025/laplace/*.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
return function(scene) require('parts.atoms').general_linear_equation(scene) end
