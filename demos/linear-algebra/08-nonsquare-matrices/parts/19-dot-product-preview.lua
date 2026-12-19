-- DotProductPreview: v dot w as projecting w onto v's number line and
-- scaling by the length of v. In the video it plays inside NextVideo's
-- screen; here it fills the frame.
--
-- Adapted from 3Blue1Brown's "Nonsquare matrices as transformations between
-- dimensions" (_2016/eola/footnote2.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local V_COORDS, W_COORDS = { 3, 1 }, { 2, -1 }
local V_COLOR, W_COLOR = m.YELLOW, m.MAROON_C

return function(scene)
  scene:section('A preview of the dot product', { source = 242 })
  scene:clear()
  C.flat(scene)
  local vs = m.VectorScene({ scene = scene })
  vs:lock_in_faded_grid()

  -- add_symbols
  local v_sym = m.Matrix(V_COORDS):set_color(V_COLOR)
  local w_sym = m.Matrix(W_COORDS):set_color(W_COLOR)
  v_sym:add_background_rectangle()
  w_sym:add_background_rectangle()
  local eq = m.VGroup(v_sym, m.Tex('\\cdot'), w_sym)
  eq:arrange(m.RIGHT, m.SMALL_BUFF)
  eq:to_corner(m.UL)
  scene:play(m.Write(eq), { run_time = 1 })

  -- add_vectors
  local v = m.Vector(V_COORDS, { color = V_COLOR })
  local w = m.Vector(W_COORDS, { color = W_COLOR })
  scene:play(m.Create(v))
  scene:play(m.Create(w))

  -- grow_number_line
  local angle = v:get_angle()
  local line = m.NumberLine({ x_range = { -8, 8, 1 }, stroke_width = 2, color = m.WHITE })
  line:add_numbers()
  line:rotate(angle, { about_point = m.ORIGIN })
  scene:play(m.Write(line))
  scene:add(v, w)
  scene:play(line:animate():set_color(V_COLOR), { rate_func = m.there_and_back })
  scene:wait()

  -- project_w
  local v_end, w_end = v:get_end(), w:get_end()
  local dot_product = m.dot(v_end, w_end)
  local v_norm = m.norm(v_end)
  local projected_w = m.Vector(v_end * (dot_product / v_norm ^ 2), { color = W_COLOR })
  local projection_line = m.Line(w_end, projected_w:get_end(), { color = m.GREY })
  scene:play(m.Create(projection_line))
  scene:add(w:copy():fade())
  scene:add(w)
  scene:play(m.Transform(w, projected_w))
  scene:wait()

  -- show_scaling
  local braces = {}
  local texs = {
    m.Tex('1'),
    m.Tex('\\text{Scale by }', '||\\vec{\\textbf{v}}||'),
    m.Tex('\\text{Length of}', '\\text{ scaled projection}'),
  }
  texs[2][2]:set_color(V_COLOR)
  texs[3][2]:set_color(W_COLOR)
  -- Labels stay upright (text faces the camera here): only the brace turns,
  -- and the label moves to where its tip went.
  local up = m.vec(-math.sin(angle), math.cos(angle), 0)
  for k, norm in ipairs({ 1, v_norm, dot_product }) do
    local brace = m.Brace(m.Line(m.ORIGIN, norm * m.RIGHT), m.UP)
    local tex = texs[k]
    tex:add_background_rectangle()
    local lift = brace:get_top()[2] + m.SMALL_BUFF + tex:get_height() / 2
    brace:rotate(angle, { about_point = m.ORIGIN })
    tex:move_to(m.vec(math.cos(angle), math.sin(angle), 0) * (norm / 2) + up * lift)
    braces[k] = m.VGroup(brace, tex)
  end
  local new_w = w:copy():scale(v_norm, { about_point = m.ORIGIN })

  scene:play(m.Write(braces[1]))
  scene:wait()
  scene:play(m.Transform(braces[1], braces[2]), m.Transform(w, new_w))
  scene:wait()
  scene:play(m.Transform(braces[1], braces[3]))
  scene:wait()
end
