-- The equations of MaxwellsEquations, shared by its three parts.
--
-- Adapted from 3Blue1Brown's "Divergence and curl" (_2018/div_curl.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

local X = {}

X.FADED_OPACITY = 0.3

local function hex(c)
  local h = m.interpolate_color(c, c, 0)
  if type(h) == 'number' then return string.format('#%06x', h) end
  return h
end

-- tex_to_color_map E: BLUE, B: YELLOW, as \textcolor inside one Tex each.
local function colored(tex)
  tex = tex:gsub('\\textbf{E}', '{\\textcolor{' .. hex(m.BLUE) .. '}{\\textbf{E}}}')
  tex = tex:gsub('\\textbf{B}', '{\\textcolor{' .. hex(m.YELLOW) .. '}{\\textbf{B}}}')
  return tex
end
X.colored = colored

--- add_equations: the title, the field names and the four equations.
function X.build()
  local title = m.Title("Maxwell's equations")
  title:to_edge(m.UP, m.MED_SMALL_BUFF)
  local equations = m.VGroup()
  for _, tex in ipairs({
    '\\text{div} \\, \\textbf{E} = {\\rho \\over \\varepsilon_0}',
    '\\text{div} \\, \\textbf{B} = 0',
    '\\text{curl} \\, \\textbf{E} = -{\\partial \\textbf{B} \\over \\partial t}',
    '\\text{curl} \\, \\textbf{B} = \\mu_0 \\left( \\textbf{J} + \\varepsilon_0 {\\partial \\textbf{E} \\over \\partial t} \\right)',
  }) do
    equations:add(m.Tex(colored(tex), { display = true }))
  end
  equations:arrange(m.DOWN, m.MED_LARGE_BUFF)
  for _, eq in ipairs(equations.submobjects) do eq:align_to(equations, m.LEFT) end
  local defs = m.VGroup(m.Tex(colored('\\text{Electric field: } \\textbf{E}')),
    m.Tex(colored('\\text{Magnetic field: } \\textbf{B}')))
  defs:arrange(m.RIGHT, m.MED_LARGE_BUFF)
  defs:next_to(title, m.DOWN, m.MED_LARGE_BUFF)
  equations:next_to(defs, m.DOWN, m.MED_LARGE_BUFF)
  defs:shift(m.UP * m.MED_SMALL_BUFF)
  return { title = title, defs = defs, equations = equations }
end

return X
