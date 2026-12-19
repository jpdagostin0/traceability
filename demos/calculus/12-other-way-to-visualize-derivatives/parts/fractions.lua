-- Continued fractions for the puzzle scenes: 1 + 1/(1 + 1/(...)) written as
-- separate pieces, one per "1", "+", fraction bar and bottom term, so the
-- scenes can colour and move them (get_nested_one_plus_one_over_x and
-- get_nested_f of alt_calc.py).
--
-- Adapted from 3Blue1Brown's "The other way to visualize derivatives"
-- (_2018/alt_calc.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local CF = {}

--- "1 + 1/(1 + 1/(... bottom))" with `n_terms` bars: one Tex whose parts
--- are, per level, "1", "+", the bar part holding the rest; `frac.ones`,
--- `frac.plusses` list the visible pieces. The whole thing is a single
--- display-style TeX so it typesets like manim's.
function CF.nested_one_plus_one_over_x(n_terms, bottom_term, opts)
  opts = opts or {}
  bottom_term = bottom_term or 'x'
  local tex = string.rep('1+ {1 \\over ', n_terms) .. bottom_term .. string.rep('}', n_terms)
  local mob = m.Tex(tex, { display = true, font_size = opts.font_size, color = opts.color })
  mob.n_terms = n_terms
  mob.tex = tex
  return mob
end

function CF.phi_continued_fraction(n_terms, opts)
  return CF.nested_one_plus_one_over_x(n_terms, '1+\\cdots', opts)
end

--- f(f(...f(arg)...)) with `n_terms` f's.
function CF.nested_f(n_terms, arg, opts)
  opts = opts or {}
  local tex = string.rep('f(', n_terms) .. (arg or 'x') .. string.rep(')', n_terms)
  local mob = m.Tex(tex, { font_size = opts.font_size, color = opts.color })
  mob.tex = tex
  return mob
end

return CF
