-- LinearDependentEquations: dependent means w = a v for some a, or
-- u = a v + b w for some a and b; independent means not equal for all.
--
-- Adapted from 3Blue1Brown's "Linear combinations, span, and basis vectors"
-- (_2016/eola/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

--- Big words at the bottom, no wider than the frame.
local function low(...)
  local words = m.TexText(...)
  words:scale(2)
  if words:get_width() > m.FRAME_WIDTH - 1 then words:set_width(m.FRAME_WIDTH - 1) end
  words:to_edge(m.DOWN)
  return words
end

local function equation1(rel)
  local eq = m.Tex(C.w, rel, 'a', C.v)
  eq[1]:set_color(C.W_COLOR)
  eq[4]:set_color(C.V_COLOR)
  eq:scale(2)
  return eq
end

local function equation2(rel)
  local eq = m.Tex(C.u, rel, 'a', C.v, '+', 'b', C.w)
  eq[1]:set_color(m.RED)
  eq[7]:set_color(C.W_COLOR)
  eq[4]:set_color(C.V_COLOR)
  eq:scale(2)
  return eq
end

return function(scene)
  scene:section('Dependent: one is a combination', { source = 520 })
  scene:clear()
  local title = m.TexText('“Linearly dependent”', { color = m.YELLOW })
  title:scale(2)
  title:to_edge(m.UP)
  scene:add(title)

  local eq1 = equation1('=')
  local low_words1 = low('For some value of $a$')
  local arrow = C.arrows_to_letters(low_words1, eq1, { 0.68 })
  local eq2 = equation2('=')
  local low_words2 = low('For some values of a and b')
  local arrows = C.arrows_to_letters(low_words2, eq2, { 0.37, 0.80 })

  scene:play(m.Write(eq1))
  scene:play(m.ShowCreation(arrow), m.Write(low_words1))
  scene:wait()
  scene:play(m.Transform(eq1, eq2), m.Transform(low_words1, low_words2), m.Transform(arrow, arrows))
  scene:wait(2)

  scene:section('Independent: none is', { source = 532 })
  local new_title = m.TexText('“Linearly independent”', { color = m.GREEN })
  new_title:replace(title, 1)
  local new_low_words1 = low('For', ' all', ' values of a')
  local new_low_words2 = low('For', ' all', ' values of a and b')
  new_low_words1[2]:set_color(m.GREEN)
  new_low_words2[2]:set_color(m.GREEN)
  scene:play(
    m.Transform(title, new_title),
    m.Transform(eq1, equation1('\\neq')),
    m.Transform(arrow, C.arrows_to_letters(new_low_words1, eq1, { 0.68 })),
    m.Transform(low_words1, new_low_words1)
  )
  scene:wait()
  scene:play(
    m.Transform(eq1, equation2('\\neq')),
    m.Transform(arrow, C.arrows_to_letters(new_low_words2, eq2, { 0.37, 0.80 })),
    m.Transform(low_words1, new_low_words2)
  )
  scene:wait()
end
