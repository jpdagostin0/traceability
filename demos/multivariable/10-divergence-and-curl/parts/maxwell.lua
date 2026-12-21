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
    equations:add(m.Tex(colored(tex)))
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

-- The video shows IllustrateGaussLaw and IllustrateGaussMagnetic in a framed
-- inset beside the equations (an edit; the source renders them full screen).
-- Their pictures are built around X.INSET_ORIGIN, far above the screen, and a
-- zoomed camera whose frame is `frame_width` wide there shows them in the
-- inset (16:9, right of the equations, where the video has it).
X.INSET_ORIGIN = m.vec(0, 60, 0)

function X.inset(scene, frame_width)
  local width = 7
  local camera, display = scene:add_zoomed_camera({
    zoomed_display_width = width, zoomed_display_height = width * 9 / 16,
    zoomed_display_center = m.vec(2.1, 0.15, 0),
    zoom_factor = frame_width / width,
    zoomed_camera_frame_starting_position = X.INSET_ORIGIN,
    zoomed_camera_config = { magnify_strokes = false },
    image_frame_stroke_width = 3,
  })
  return camera, display
end

-- A point `p` of the inset's picture, given in its own frame coordinates.
function X.at(p) return X.INSET_ORIGIN + p end

-- Field functions written around the origin, moved to the inset's picture.
function X.shifted(func)
  return function(p) return func(p - X.INSET_ORIGIN) end
end

return X
