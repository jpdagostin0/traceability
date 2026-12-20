-- SchroedingersEquationIntro: Schrodinger's equation, its state as a
-- vector, rewritten as d/dt |psi> = (1 / i hbar) H |psi>, "a certain
-- matrix", and the complicating factors (a function, an operator, complex
-- values).
--
-- Adapted from 3Blue1Brown's "How (and why) to raise e to the power of a
-- matrix | DE6" (_2021/matrix_exp.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section("Schrodinger's equation", { source = 826 })
  scene:clear()
  -- Show equation
  local title = m.Text('Schrödinger equation', { font_size = 72 })
  title:to_edge(m.UP)
  scene:add(title)
  local original_equation = m.Tex('i\\hbar', '\\frac{\\partial}{\\partial t}', '|\\psi \\rangle', '=', '{H}',
    '|\\psi \\rangle', { display = true })
  local equation = m.Tex('\\frac{\\partial}{\\partial t}', '|\\psi \\rangle', '=', '\\frac{1}{i\\hbar}', '{H}',
    '|\\psi \\rangle', { display = true })
  original_equation:scale(1.5)
  equation:scale(1.5)
  original_equation[5]:set_color(m.GREY_A)
  equation[5]:set_color(m.GREY_A)
  local psis = m.VGroup(original_equation[3], original_equation[6])
  local state_label = m.TexText('State of a system \\\\ as a vector', { font_size = 36, color = m.BLUE })
  state_label:next_to(psis, m.DOWN, 1.5)
  state_label:shift(m.RIGHT * 0.5)
  local function arrows_to(a, b)
    return m.VGroup(m.Arrow(state_label:get_top(), a:get_bottom(), { color = m.BLUE }),
      m.Arrow(state_label:get_top(), b:get_bottom(), { color = m.BLUE }))
  end
  local state_arrows = arrows_to(psis[1], psis[2])
  local randy = m.Randolph({ height = 2.0, color = m.BLUE_C })
  randy:to_corner(m.DL)

  scene:play(m.Write(original_equation, { run_time = 3 }))
  scene:wait()
  randy:change('horrified', original_equation)
  scene:play(m.FadeIn(randy))
  scene:play(m.Blink(randy))
  scene:section('The state vector', { source = 843 })
  scene:play(randy:animate():change('pondering', state_label), psis:animate():set_color(m.BLUE),
    m.FadeIn(state_label, { shift = m.DOWN * 0.25 }), m.GrowArrow(state_arrows[1]), m.GrowArrow(state_arrows[2]))
  scene:wait()
  scene:play(m.Blink(randy))
  scene:wait(2)

  scene:section('A matrix times the state', { source = 851 })
  equation[2]:set_color(m.BLUE)
  equation[6]:set_color(m.BLUE)
  scene:play(m.ReplacementTransform(original_equation[2], equation[1]),
    m.ReplacementTransform(original_equation[3], equation[2]), m.ReplacementTransform(original_equation[4], equation[3]),
    m.ReplacementTransform(original_equation[1], equation[4], { path_arc = 90 * m.DEGREES }),
    m.ReplacementTransform(original_equation[5], equation[5]), m.ReplacementTransform(original_equation[6], equation[6]),
    m.Transform(state_arrows, arrows_to(equation[2], equation[6])), randy:animate():change('hesitant', equation))
  scene:play(m.FlashAround(equation[1], { time_width = 2, run_time = 2 }))
  scene:play(m.Blink(randy))
  local mat_rect = m.SurroundingRectangle(m.VGroup(equation[4], equation[5]), { buff = 0.05, color = m.TEAL })
  local mat_label = m.TexText('A certain ', 'matrix', { font_size = 36, color = m.TEAL })
  mat_label:next_to(mat_rect, m.UP)
  scene:play(m.ShowCreation(mat_rect), m.FadeIn(mat_label, { shift = m.UP * 0.25 }))
  scene:wait()
  scene:play(randy:animate():change('confused', equation))
  scene:play(m.Blink(randy))
  scene:wait(3)

  -- Complicating factors
  scene:section('Complicating factors', { source = 864 })
  local psi_words = m.VGroup(m.TexText('Often this is a function.', { color = m.RED }),
    m.TexText('(But whatever, functions are really\\\\just infinite-dimensional vectors)', { color = m.RED_D }))
  psi_words:arrange(m.DOWN, 0.1)
  psi_words:scale(0.75)
  psi_words:move_to(state_label, m.UP)
  local mat_line = m.Line(mat_label[2]:get_left(), mat_label[2]:get_right(), { color = m.RED, stroke_width = 5 })
  local operator_word = m.Text('operator', { font_size = 36, color = m.RED })
  operator_word:next_to(mat_label, m.UP, m.SMALL_BUFF)
  local complex_valued = m.Text('Complex-valued', { font_size = 30, color = m.RED })
  complex_valued:next_to(equation, m.DOWN, m.LARGE_BUFF)
  complex_valued:to_edge(m.RIGHT)
  local cv_arrow = m.Arrow(complex_valued:get_top(), equation[4]:get_bottom(), { color = m.RED })
  scene:play(m.LaggedStart(m.FadeOut(state_label), m.FadeOut(state_arrows), m.FadeIn(psi_words), m.ShowCreation(mat_line),
    m.Write(operator_word, { run_time = 1 }), m.GrowArrow(cv_arrow), m.FadeIn(complex_valued),
    randy:animate():change('horrified', equation), { lag_ratio = 0.5 }))
  scene:play(m.Blink(randy))
  scene:wait(4)
end
