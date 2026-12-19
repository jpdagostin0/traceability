-- TransitionFromLastVideo (a TeacherStudentsScene) as a helper: the simple
-- rules of the last video, then the three ways to combine functions, the
-- subtraction and division asides and a monstrous expression peeled into
-- layers. The video cuts to DampenedSpring in the middle, so the scene is
-- played in two parts (01 and 03).
--
-- Adapted from 3Blue1Brown's "Visualizing the chain rule and product rule"
-- (_2017/eoc/chapter4.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local T = {}

--- The staging, the series and the rules, placed as in `construct`.
function T.new(scene)
  local s = { scene = scene }
  s.staging = m.TeacherStudents(scene)
  local teacher = s.staging:get_teacher()
  s.simple_rules = m.VGroup(
    m.Tex('\\frac{d(x^3)}{dx} = 3x^2'),
    m.Tex('\\frac{d(\\sin(x))}{dx} = \\cos(x)'),
    m.Tex('\\frac{d(1/x)}{dx} = -\\frac{1}{x^2}'))
  -- Each rule is d/dx, the interior, and the closing bracket; the last
  -- interior splits further so its inner x^2 can move alone.
  s.combination_rules = m.VGroup(
    m.Tex('\\frac{d}{dx}\\Big(', '\\sin(x) + x^2', '\\Big)'),
    m.Tex('\\frac{d}{dx}\\Big(', '\\sin(x)(x^2)', '\\Big)'),
    m.Tex('\\frac{d}{dx}\\Big(', '\\sin(', 'x^2', ')', '\\Big)'))
  for _, rules in ipairs({ s.simple_rules, s.combination_rules }) do
    rules:arrange(m.RIGHT, m.LARGE_BUFF)
    if rules:get_width() > m.FRAME_WIDTH - 1 then rules:set_width(m.FRAME_WIDTH - 1) end
    rules:next_to(teacher, m.UP, m.MED_LARGE_BUFF)
    rules:to_edge(m.LEFT)
  end
  s.series = m.VideoSeries():to_edge(m.UP)
  s.last_video = s.series[3]
  s.last_video:save_state()
  s.this_video = s.series[4]
  s.brace = m.Brace(s.last_video)
  return s
end

--- Simple rules: the last video's derivatives, filed under its icon.
function T.simple_rules(s)
  local scene = s.scene
  scene:add(s.series, s.staging:get_pi_creatures())
  scene:play(m.FadeIn(s.brace), s.last_video:animate():set_color(m.YELLOW))
  for _, rule in ipairs(s.simple_rules.submobjects) do
    scene:play(m.Write(rule, { run_time = 2 }))
    for _, pi in ipairs(s.staging:get_students()) do pi:change_mode('pondering') end
    scene:wait()
  end
  scene:wait(2)
  scene:play(s.simple_rules:animate():replace(s.last_video))
  scene:play(m.Restore(s.last_video), s.brace:animate():next_to(s.this_video, m.DOWN),
    s.this_video:animate():set_color(m.YELLOW))
end

--- Combination rules: sum, product, composition.
function T.combination_rules(s)
  local scene = s.scene
  local rules = s.combination_rules
  scene:play(m.Write(rules))
  scene:wait(2)
  scene:section('Add, multiply, compose', { source = 49 })
  for i, rule in ipairs(rules.submobjects) do
    if i == rules:len() then
      local inner_func = rule[3]
      scene:play(inner_func:animate():shift(m.UP * 0.5))
      scene:play(m.VGroup(rule[2], rule[4]):animate():set_color(m.YELLOW),
        inner_func:animate():shift(m.DOWN * 0.5):set_color(m.YELLOW))
    else
      scene:play(rule[2]:animate():set_color(m.YELLOW))
    end
    scene:wait()
  end
  scene:wait()
end

--- Address subtraction and division.
function T.subtraction_and_division(s)
  local scene, staging = s.scene, s.staging
  local subtraction = m.Tex('\\sin(x)', '-', 'x^2')
  local decomposed_subtraction = m.Tex('\\sin(x)', '+(-1)\\cdot', 'x^2')
  local division = m.Tex('{\\sin(x)', '\\over', 'x^2}')
  local decomposed_division = m.Tex('\\sin(x)', '\\cdot', '\\frac{1}{x^2}')
  local anchor = m.VGroup(staging:get_teacher(), staging:get_students()[3])
  for _, mob in ipairs({ subtraction, decomposed_subtraction, division, decomposed_division }) do
    mob:next_to(anchor, m.UP, m.MED_LARGE_BUFF)
  end
  local top_group = m.VGroup(s.series, s.simple_rules, s.brace)
  s.combination_rules:save_state()
  scene:play(top_group:animate():next_to(m.UP * m.FRAME_Y_RADIUS, m.UP), s.combination_rules:animate():to_edge(m.UP))
  local pairs = { { subtraction, decomposed_subtraction, 2 }, { division, decomposed_division, 3 } }
  for k, pair in ipairs(pairs) do
    if k == 2 then scene:section('Division', { source = 68 }) end
    local question, answer = pair[1], pair[2]
    scene:play(m.Write(question), s.combination_rules:animate():fade(0.2))
    scene:wait()
    answer[pair[3]]:set_color(m.GREEN)
    scene:play(m.Transform(question, answer))
    scene:wait()
    scene:play(m.FadeOut(question))
  end
end

--- Monstrous expression: built up layer by layer, then named layer by layer.
function T.monster(s)
  local scene, staging = s.scene, s.staging
  local monster = m.Tex('\\Big(', 'e^{\\sin(x)} \\cdot', '\\cos\\Big(', '\\frac{1}{x^3}', ' + x^3', '\\Big)', '\\Big)^4')
  monster:next_to(staging:get_pi_creatures(), m.UP)
  local parts = {
    monster[4],
    monster[5],
    m.VGroup(monster[3], monster[6]),
    monster[2],
    m.VGroup(monster[1], monster[7]),
  }
  for _, part in ipairs(parts) do
    scene:play(m.FadeIn(part, { lag_ratio = 0.5 }))
  end
  scene:wait()
  staging:play_student_changes({ 'happy', 'happy', 'happy' })
  scene:section('Peel through the layers', { source = 87 })
  local words = { 'composition', 'product', 'composition', 'sum', 'composition' }
  for k, text in ipairs(words) do
    local part = parts[#parts + 1 - k]
    local word = m.TexText(text, { color = m.YELLOW }):next_to(monster, m.UP)
    scene:play(m.FadeIn(word), part:animate():scale(1.2):set_color(m.YELLOW))
    scene:wait()
    scene:play(m.FadeOut(word), m.FadeOut(part))
  end
end

--- Bring back combinations.
function T.bring_back(s)
  local scene = s.scene
  scene:play(m.Restore(s.combination_rules))
  for _, pi in ipairs(s.staging:get_pi_creatures():get_family()) do
    if pi.change_mode then pi:change_mode('pondering') end
  end
  scene:wait(2)
end

return T
