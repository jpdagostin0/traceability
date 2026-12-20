-- AssociationBetweenMatricesAndVectors: tip a 2d vector on its side to get
-- a 1x2 matrix, and back.
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local A = {}

function A.run(scene, matrices, color)
  scene:clear()
  local matrices_words = m.TexText('$1\\times 2$ matrices')
  matrices_words:set_color(m.BLUE)
  local vectors_words = m.TexText('2d vectors')
  vectors_words:set_color(m.YELLOW)
  local arrow = m.DoubleArrow(m.LEFT, m.RIGHT, { color = m.WHITE })
  m.VGroup(matrices_words, arrow, vectors_words):arrange(m.RIGHT, m.MED_SMALL_BUFF)

  local mats, vecs = m.VGroup(), m.VGroup()
  for _, rows in ipairs(matrices) do
    mats:add(m.Matrix(rows))
    vecs:add(m.Matrix(rows[1]))
  end
  for _, group in ipairs({ mats, vecs }) do
    for _, mat in ipairs(group.submobjects) do
      if color then color(mat) else
        local e = mat:get_entries()
        e[1]:set_color(m.X_COLOR)
        e[2]:set_color(m.Y_COLOR)
      end
    end
  end
  for _, t in ipairs({ { mats, matrices_words }, { vecs, vectors_words } }) do
    for i, dir in ipairs({ m.UP, m.DOWN }) do
      local mat = t[1].submobjects[i]
      if mat then mat:next_to(t[2], dir, m.MED_SMALL_BUFF) end
    end
  end

  scene:play(m.Write(matrices_words), m.Write(vectors_words))
  scene:play(m.ShowCreation(arrow))
  scene:wait()
  scene:play(m.FadeIn(vecs))
  vecs:save_state()
  scene:wait()
  scene:play(m.Transform(vecs, mats, { path_arc = math.pi / 2, lag_ratio = 0.5, run_time = 2 }))
  scene:wait()
  scene:play(m.Restore(vecs, { path_arc = -math.pi / 2, lag_ratio = 0.5, run_time = 2 }))
  scene:wait()
end

return A
