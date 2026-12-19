-- ItDoesntMatterWhich: the physics student's arrows and the CS student's
-- lists are two sides of one idea; what matters is translating between
-- them. Pi creatures are stand-ins (see manim/creatures.lua).
--
-- Adapted from 3Blue1Brown's "Vectors" (_2016/eola/chapter1.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Arrows or lists?', { source = 509 })
  scene:clear()
  local physy, compy = C.Physicist(), C.ComputerScientist()
  physy.title = m.TexText('Physics student'):to_corner(m.DL)
  compy.title = m.TexText('CS student'):to_corner(m.DR)
  for _, pi in ipairs({ physy, compy }) do
    pi:next_to(pi.title, m.UP)
    scene:add(pi, pi.title)
  end
  local function statement(direction)
    local s = m.VGroup(m.Vector({ 2, 1 }, { color = m.YELLOW }), m.Tex('\\Rightarrow'), m.Matrix({ '2', '1' }))
    s:arrange(direction)
    return s
  end
  local physy_statement = statement(m.RIGHT)
  local compy_statement = statement(m.LEFT)
  local physy_speech = physy:get_bubble(physy_statement)
  local compy_speech = compy:get_bubble(compy_statement)

  local new_arrow = m.Vector({ 2, 1 }, { color = m.YELLOW })
  local x_line = m.Line(m.ORIGIN, m.RIGHT * 2, { color = m.X_COLOR })
  local y_line = m.Line(m.RIGHT * 2, m.RIGHT * 2 + m.UP, { color = m.Y_COLOR })
  local x_mob = m.Tex('2'):next_to(x_line, m.DOWN)
  local y_mob = m.Tex('1'):next_to(y_line, m.RIGHT)
  new_arrow:add(x_line, y_line, x_mob, y_mob)
  local back_and_forth = m.VGroup(new_arrow, m.Tex('\\Leftrightarrow'), m.Matrix({ '2', '1' }))
  back_and_forth:arrange(m.LEFT):center()

  scene:wait()
  physy:change_mode('speaking')
  scene:play(m.ShowCreation(physy_speech.shape), m.Write(physy_statement), { run_time = 1 })
  scene:play(m.Blink(compy))
  scene:section('Or lists with a picture', { source = 516 })
  physy:change_mode('sassy')
  compy:change_mode('speaking')
  scene:play(m.FadeOut(physy_speech.shape), m.ShowCreation(compy_speech.shape),
    m.Transform(physy_statement, compy_statement, { path_arc = math.pi }))
  scene:wait(2)
  scene:section('Translating back and forth', { source = 522 })
  physy:change_mode('pondering')
  compy:change_mode('pondering')
  scene:play(m.Transform(compy_speech.shape, m.VectorizedPoint(compy_speech.shape:get_corner(m.DR))),
    m.Transform(physy_statement, back_and_forth))
  scene:wait()
end
