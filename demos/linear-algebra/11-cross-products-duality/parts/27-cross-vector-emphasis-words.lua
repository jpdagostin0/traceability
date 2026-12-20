-- CrossVectorEmphasisWords: perpendicular to v and w; length = area of
-- the parallelogram (written over the 3D render of v x w); then back to
-- the summary of part 26: both ways give the same vector.
--
-- Adapted from 3Blue1Brown's "Cross products in the light of linear
-- transformations" (_2016/eola/chapter8p2.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local Space = require 'parts.space'

return function(scene)
  scene:section('Perpendicular, with the area as length', { source = 746 })
  C.cutaway(scene, function()
    local view = Space.new(scene, { show = { para = 1, p = 1 } })
    local v_tex = '$' .. C.vect_tex('v') .. '$'
    local w_tex = '$' .. C.vect_tex('w') .. '$'
    local words = {
      m.TexText('Perpendicular to', v_tex, 'and', w_tex, { arg_separator = ' ' }),
      m.TexText('Length = (Area of', 'parallelogram', ')', { arg_separator = ' ' }),
    }
    words[1][2]:set_color(m.ORANGE)
    words[1][4]:set_color(C.W_COLOR)
    words[2][2]:set_color(m.BLUE)
    for n, word in ipairs(words) do
      word:to_edge(m.UP, 0.4):add_background_rectangle()
      view:play(n == 1 and { line = 1 } or { line = 0 }, 1, { m.Write(word) })
      view:wait(2)
      view:play({}, 1, { m.FadeOut(word) })
    end
  end)

  scene:section('The same vector', { source = 759 })
  local sum = C.ctx.sum
  local perp = m.TexText('Perpendicular to', '$' .. C.vect_tex('v') .. '$', 'and', '$' .. C.vect_tex('w') .. '$',
    { arg_separator = ' ' })
  perp[2]:set_color(m.ORANGE)
  perp[4]:set_color(C.W_COLOR)
  local length = m.TexText('Length = (Area of', 'parallelogram', ')', { arg_separator = ' ' })
  length[2]:set_color(m.BLUE)
  local geometry = m.VGroup(perp, length)
  geometry:arrange(m.DOWN, m.MED_SMALL_BUFF)
  geometry:scale(0.8):next_to(sum.right, m.DOWN, m.MED_LARGE_BUFF)
  -- Room for the "=" between the two answers.
  local gap = geometry:get_left()[1] - sum.det_text:get_right()[1]
  if gap < 1 then geometry:shift(m.RIGHT * (1 - gap)) end
  scene:play(m.FadeIn(geometry))
  -- Between the two answers (on the line itself it ran into the words).
  local same = m.Tex('=')
  same:scale(1.5):move_to((sum.det_text:get_right() + geometry:get_left()) * 0.5):set_y(sum.det_text:get_y())
  local cross = m.Tex(C.ctex(C.vect_tex('p'), C.P_COLOR) .. ' = ' .. C.ctex(C.vect_tex('v'), C.V_COLOR)
    .. '\\times ' .. C.ctex(C.vect_tex('w'), C.W_COLOR))
  cross:next_to(geometry, m.DOWN, m.LARGE_BUFF):set_x(0)
  scene:play(m.FadeOut(sum.v_line), m.Write(same))
  scene:play(m.Write(cross))
  scene:wait(2)
end
