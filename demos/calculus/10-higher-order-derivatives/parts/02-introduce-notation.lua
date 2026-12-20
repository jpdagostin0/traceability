-- IntroduceNotation: "What's that notation?" The clunky d(df/dx)/dx, a
-- small change to the derivative over a small change to x, both dx to 0,
-- abbreviated to d^2 f / dx^2. A TeacherStudentsScene with stand-in pi
-- creatures.
--
-- Adapted from 3Blue1Brown's "Higher order derivatives" (_2017/eoc/footnote.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Notation', { source = 113 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  local teacher, students = staging:get_teacher(), staging:get_students()
  scene:add(staging:get_pi_creatures())

  local clunky_deriv = m.Tex('{d', '\\big(', '{df', '\\over', 'dx}', '\\big)', '\\over', 'dx }', { display = true })
  local c = clunky_deriv
  local numerator = m.VGroup(c[1], c[2], c[3], c[4], c[5], c[6])
  local denominator = m.VGroup(c[8])
  local lp, rp = c[2], c[6]
  local dxs = m.VGroup(c[5], c[8])
  local d = c[1]

  local d2f_over_dx2 = m.Tex('{d^2 f', '\\over', 'dx', '^2}', { display = true })
  d2f_over_dx2:set_color_by_tex('dx', m.YELLOW)
  for _, mob in ipairs({ clunky_deriv, d2f_over_dx2 }) do mob:next_to(teacher, m.UL) end

  for _, mob in ipairs({ numerator, denominator }) do
    local circle = m.Circle({ color = m.YELLOW })
    circle:replace(mob, nil, true)
    circle:scale(1.3)
    mob.circle = circle
  end
  local dx_to_zero = m.Tex('dx \\to 0')
  dx_to_zero:set_color(m.YELLOW)
  dx_to_zero:next_to(clunky_deriv, m.UL)

  local question = staging:student_says("What's that notation?", { target_mode = 'raise_left_hand' })
  staging:play_student_changes({ 'confused', 'raise_left_hand', 'confused' })
  staging.bubbles[students[2]] = nil
  teacher:change_mode('raise_right_hand')
  scene:play(m.FadeIn(clunky_deriv, { run_time = 2, lag_ratio = 0.5 }), m.FadeOut(question))
  scene:wait()
  scene:section('A small change to the derivative', { source = 117 })
  scene:play(m.Create(numerator.circle))
  scene:wait()
  scene:play(m.ReplacementTransform(numerator.circle, denominator.circle))
  scene:wait()
  scene:section('Both dx approach 0', { source = 125 })
  scene:play(m.FadeOut(denominator.circle), m.Write(dx_to_zero), dxs:animate():set_color(m.YELLOW))
  scene:wait()
  scene:play(m.FadeOut(dx_to_zero))

  scene:section('Abbreviated: d squared f over dx squared', { source = 135 })
  -- manim scales df/dx up to the outer dx's size and slides it right of
  -- d/dx (0.8 left, 0.05 up). Tex parts carry the whole expression's box,
  -- so part geometry can't place that ink: morph the parts into a d/dx df/dx
  -- typeset there instead.
  local mid = m.Tex('{d', '\\over', 'dx}', '{df', '\\over', 'dx}', { display = true })
  mid:move_to(clunky_deriv):shift(m.LEFT * 0.4 + m.UP * 0.05)
  mid[3]:set_color(m.YELLOW)
  mid[6]:set_color(m.YELLOW)
  scene:play(m.ReplacementTransform(d, mid[1]), m.ReplacementTransform(c[7], mid[2]),
    m.ReplacementTransform(c[8], mid[3]), m.ReplacementTransform(c[3], mid[4]),
    m.ReplacementTransform(c[4], mid[5]), m.ReplacementTransform(c[5], mid[6]),
    m.FadeOut(m.VGroup(lp, rp)))
  scene:wait()
  local pairs_ = {
    { m.VGroup(mid[1], mid[4]), d2f_over_dx2[1] },
    { m.VGroup(mid[2], mid[5]), d2f_over_dx2[2] },
    { m.VGroup(mid[3], mid[6]), d2f_over_dx2[3] },
    { m.VGroup(mid[6]:copy()), d2f_over_dx2[4] },
  }
  local anims = {}
  for _, p in ipairs(pairs_) do anims[#anims + 1] = m.ReplacementTransform(p[1], p[2]) end
  scene:play(unpack(anims))
  scene:wait(2)

  scene:section('How does one read that?', { source = 144 })
  staging:student_says('How does one... \\\\ read that?', { index = 1 })
  scene:play(teacher:animate():change_mode('happy'))
  scene:wait(2)
end
