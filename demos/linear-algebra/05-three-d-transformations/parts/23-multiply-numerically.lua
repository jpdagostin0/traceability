-- ShowMatrixMultiplication again: computing the product numerically works
-- as in two dimensions; reasoning through it is left as the exercise the
-- video suggests.
--
-- Adapted from 3Blue1Brown's "Three-dimensional linear transformations"
-- (_2016/eola/footnote.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local S = require 'parts.space'
local P = require 'parts.matrix-multiplication'

return function(scene)
  scene:section('Multiplying numerically', { source = 244 })
  scene:clear()
  S.flat_camera(scene)
  local p = P.build()
  scene:add(p.group)
  scene:wait(2)
  local eq = m.Tex('=')
  local unknown = m.Matrix({ { '?', '?', '?' }, { '?', '?', '?' }, { '?', '?', '?' } })
  local all = m.VGroup(p.left, p.right, eq, unknown)
  local target = all:copy()
  target:arrange(m.RIGHT, 0.15)
  if target:get_width() > m.FRAME_WIDTH - 1 then target:set_width(m.FRAME_WIDTH - 1) end
  target:center()
  eq:move_to(target[3])
  unknown:move_to(target[4])
  unknown:match_height(target[4])
  scene:play(m.FadeOut(p.right_brace), m.FadeOut(p.left_brace),
    p.left:animate():move_to(target[1]), p.right:animate():move_to(target[2]), { run_time = 1.5 })
  scene:play(m.Write(eq), m.Write(unknown))
  scene:wait(4)
  -- The first column of the product: the left matrix applied to where the
  -- right one sends i-hat.
  local col = m.VGroup()
  for i = 1, 3 do col:add(unknown:get_mob_matrix()[i][1]) end
  scene:play(m.Indicate(p.right:get_columns()[1]), m.Indicate(col))
  scene:wait(4)
end
