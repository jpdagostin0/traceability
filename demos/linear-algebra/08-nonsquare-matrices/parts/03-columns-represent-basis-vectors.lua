-- ColumnsRepresentBasisVectors: how to read a 3x2 matrix, then the whole
-- question in a thought bubble.
--
-- Adapted from 3Blue1Brown's "Nonsquare matrices as transformations between
-- dimensions" (_2016/eola/footnote2.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local unpack = unpack or table.unpack

local function put_in_thought_bubble(scene)
  local everything = m.VGroup(unpack(scene.mobjects))
  local randy = m.Randolph():to_corner(m.DL)
  local target = everything:copy()
  target:set_height(2.5)
  local bubble = randy:get_bubble(target, { kind = 'thought', fill_opacity = 0 })

  scene:play(m.FadeIn(randy))
  scene:play(m.Transform(everything, target), m.Create(bubble.shape), m.ApplyMethod(randy, function(r) r:change_mode('pondering') end))
  scene:play(m.Blink(randy))
  scene:wait()
  scene:play(m.ApplyMethod(randy, function(r) r:change_mode('surprised') end))
  scene:wait()
end

return function(scene)
  scene:section('Reading a 3x2 matrix', { source = 29 })
  scene:clear()
  C.flat(scene)
  local matrix = m.Matrix({ { 3, 1 }, { 4, 1 }, { 5, 9 } })
  local i_hat_words = m.TexText('Where $\\hat{\\imath}$ lands', { color = C.X_COLOR })
  local j_hat_words = m.TexText('Where $\\hat{\\jmath}$ lands', { color = C.Y_COLOR })
  i_hat_words:next_to(m.ORIGIN, m.LEFT):to_edge(m.UP)
  j_hat_words:next_to(m.ORIGIN, m.RIGHT):to_edge(m.UP)
  local question = m.TexText('How to interpret?', { color = m.YELLOW })
  question:next_to(matrix, m.UP)

  scene:add(matrix)
  scene:play(m.Write(question, { run_time = 2 }))
  scene:wait()
  scene:play(m.FadeOut(question))
  local columns = matrix:get_columns()
  for i, words in ipairs({ i_hat_words, j_hat_words }) do
    local color = words:get_color()
    local arrow = m.Arrow(words:get_bottom(), matrix:get_mob_matrix()[1][i]:get_top(), { color = color })
    scene:play(m.Write(words, { run_time = 1 }), m.Create(arrow), columns[i]:animate():set_color(color))
  end
  scene:wait(2)

  scene:section('Ponder it on your own', { source = 37 })
  put_in_thought_bubble(scene)
end
