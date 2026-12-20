-- OrthonormalWords: transformations preserving every dot product are
-- called orthonormal (shown over a grid).
--
-- Adapted from 3Blue1Brown's "Cramer's rule, explained geometrically"
-- (_2018/cramer.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Orthonormal', { source = 271 })
  scene:setup_linear_transformation()
  local v_tex, w_tex = '\\vec{\\textbf{v}}', '\\vec{\\textbf{w}}'
  local top_words = m.Tex('\\text{If }', 'T(', v_tex, ')', '\\cdot', 'T(', w_tex, ')', '=', v_tex, '\\cdot',
    w_tex, '\\text{ for all }', v_tex, '\\text{ and }', w_tex)
  for _, k in ipairs({ 3, 10, 14 }) do top_words[k]:set_color(m.YELLOW) end
  for _, k in ipairs({ 7, 12, 16 }) do top_words[k]:set_color(m.MAROON_B) end
  local bottom_words = m.TexText('$T$', 'is', '“Orthonormal”', { arg_separator = ' ' })
  bottom_words[3]:set_color(m.BLUE)
  local words = m.VGroup(top_words, bottom_words)
  words:arrange(m.DOWN, m.MED_LARGE_BUFF)
  if words:get_width() > m.FRAME_WIDTH - 1 then words:set_width(m.FRAME_WIDTH - 1) end
  for _, word in ipairs(words.submobjects) do word:add_background_rectangle() end
  words:to_edge(m.UP)
  words:set_z_index(101)
  scene:play(m.Write(words))
  scene:add_foreground_mobject(words)
  scene:wait()
end
