-- IntroduceContinuedFractionPuzzle's methods, shared by
-- ThinkAboutWithRepeatedApplication and its variants: a friend asks
-- whether the infinite fraction 1 + 1/(1 + 1/(...)) could equal -0.61803...,
-- setting it equal to x, "obviously not", and plugging values into
-- f(x) = 1 + 1/x again and again.
--
-- Adapted from 3Blue1Brown's "The other way to visualize derivatives"
-- (_2018/alt_calc.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local CF = require 'parts.fractions'

local P = {}
local PHI_BRO = (1 - math.sqrt(5)) / 2

--- The scene cleared, with Morty and the friend (green) at the bottom.
function P.setup(scene, config)
  scene:clear()
  local s = { scene = scene, remove_initial_rhs = true }
  for k, v in pairs(config or {}) do s[k] = v end
  local morty = m.Mortimer({ height = 2 }):to_corner(m.DR)
  local friend = m.PiCreature({ color = m.GREEN, height = 2 }):to_edge(m.DOWN):shift(m.LEFT)
  m.VGroup(morty, friend):shift(m.LEFT * 2)
  s.morty, s.friend = morty, friend
  scene:add(morty, friend)
  return s
end

--- Where the fraction's first bar is: below the top "1".
local function first_bar_y(frac)
  local one = m.Tex('1'):scale(frac.scale_factor or 1)
  return frac:get_top()[2] - one:get_height() - 0.08 * (frac.scale_factor or 1)
end
P.first_bar_y = first_bar_y

function P.ask_question(s)
  local scene, morty, friend = s.scene, s.morty, s.friend
  local frac = CF.phi_continued_fraction(9)
  frac.scale_factor = 0.8 * 1.5
  frac:scale(0.8 * 1.5)
  local rhs = m.Tex(string.format('%.5f', PHI_BRO) .. '\\dots', { color = m.YELLOW }):scale(1.5)
  local equals = m.Tex('='):scale(1.5)
  -- MathJax sets the nested fraction larger than manim did: keep it to
  -- the width measured on the video (7.9, from the left edge to past the
  -- middle).
  if frac:get_width() > 7.9 then
    frac.scale_factor = frac.scale_factor * 7.9 / frac:get_width()
    frac:set_width(7.9)
  end
  local group = m.VGroup(frac, equals, rhs)
  equals:next_to(frac, m.RIGHT)
  equals:set_y(first_bar_y(frac))
  rhs:next_to(equals, m.RIGHT)
  group:to_corner(m.UR)

  friend:change_mode('confused')
  morty:change_mode('pondering')
  -- The video's bubble sits to the friend's left, under the fraction, its
  -- words smaller (measured).
  local get_bubble = friend.get_bubble
  function friend.get_bubble(self, content, opts)
    local b = m.SpeechBubble(content, { at = self:get_corner(m.UL) + m.vec(0.2, 0.1, 0), direction = m.RIGHT,
      kind = opts and opts.kind })
    self.get_bubble = get_bubble
    return b
  end
  local question = m.TexText('Would this be valid? \\\\ If not, why not?', { font_size = 30 })
  scene:play(m.Write(frac, { run_time = 15 }), m.FadeInFromDown(equals), m.FadeInFromDown(rhs),
    m.PiCreatureSays(friend, question, { look_at = frac }),
    morty:animate():look_at(frac))
  scene:wait()
  local anims = { m.RemovePiCreatureBubble(friend, { target_mode = 'pondering', look_at = frac }) }
  if s.remove_initial_rhs then
    anims[#anims + 1] = m.FadeOut(equals)
    anims[#anims + 1] = rhs:animate():scale(0.5):to_corner(m.DL)
  end
  scene:play(unpack(anims))
  s.neg_one_over_phi, s.equals, s.frac = rhs, equals, frac
end

function P.set_equal_to_x(s)
  local scene, frac, morty, friend = s.scene, s.frac, s.morty, s.friend
  local k = frac.scale_factor or 1
  -- The inner fraction: everything under the first bar, after "1 +".
  local one_plus = m.Tex('1+'):scale(k)
  local bar_y = first_bar_y(frac)
  local left = frac:get_left()[1] + one_plus:get_width()
  local inner_rect = m.Rectangle({ width = math.max(0.1, frac:get_right()[1] - left + 0.1),
    height = math.max(0.1, bar_y - frac:get_bottom()[2]), stroke_width = 2, color = m.YELLOW })
  inner_rect:move_to(m.vec((left + frac:get_right()[1]) / 2, (bar_y + frac:get_bottom()[2]) / 2 - 0.05, 0))

  local equals = m.Tex('=')
  equals:next_to(frac, m.RIGHT)
  equals:set_y(bar_y)
  local x = m.Tex('x', { color = m.YELLOW }):scale(1.3)
  x:next_to(equals, m.RIGHT)
  local new_x = m.Tex('x', { color = m.YELLOW }):scale(1.3)
  new_x:move_to(m.vec(left + 0.4, bar_y - 0.45, 0))
  local fixed_point_words = m.VGroup(m.TexText('Fixed point of'),
    m.Tex('f(', 'x', ') = 1 + \\frac{1}{', 'x', '}'))
  fixed_point_words[2][2]:set_color(m.YELLOW)
  fixed_point_words[2][4]:set_color(m.YELLOW)
  fixed_point_words:arrange(m.DOWN)

  scene:play(m.Write(x), m.Write(equals))
  scene:wait()
  scene:play(m.Create(inner_rect))
  scene:wait()
  -- The inner fraction is the whole fraction again: a copy of it moves
  -- aside, and x takes its place.
  local inner = m.VGroup(frac:copy(), inner_rect)
  scene:play(inner:animate():scale(0.75):center():to_edge(m.LEFT),
    m.TransformFromCopy(x, new_x, { path_arc = -math.pi / 2 }))
  scene:wait()
  local collapsed = m.Tex('1 + {1 \\over', 'x', '}')
  collapsed:scale(k)
  collapsed[2]:set_color(m.YELLOW)
  collapsed:next_to(equals, m.LEFT)
  scene:play(m.ReplacementTransform(frac, collapsed), m.FadeOut(new_x))
  s.frac = collapsed
  scene:wait()
  fixed_point_words:next_to(m.VGroup(collapsed, x), m.DOWN, m.LARGE_BUFF)
  morty:change_mode('hooray')
  friend:change_mode('happy')
  scene:play(m.Write(fixed_point_words))
  scene:wait(3)
end

function P.obviously_not(s)
  local scene, morty, friend = s.scene, s.morty, s.friend
  friend:change_mode('confused')
  local randy = m.Randolph({ height = 2 }):to_corner(m.DL)
  local frac, rhs = s.frac, s.neg_one_over_phi
  scene:play(m.FadeIn(randy))
  morty:change_mode('guilty')
  friend:change_mode('hesitant')
  scene:play(m.PiCreatureSays(randy, 'Obviously not!', { target_mode = 'angry', run_time = 1 }))
  scene:wait()
  morty:change_mode('confused')
  scene:play(m.RemovePiCreatureBubble(randy, { target_mode = 'sassy' }))
  -- The plusses: every term is positive.
  scene:play(m.ShowCreationThenDestruction(m.SurroundingRectangle(frac, { color = m.PINK, buff = 0.1 }),
    { run_time = 2 }))
  scene:play(m.WiggleOutThenIn(rhs))
  scene:wait(2)
  morty:change_mode('pondering')
  friend:change_mode('pondering')
  scene:play(frac:animate():scale(0.5):to_corner(m.UL), m.FadeOut(s.equals),
    rhs:animate():scale(0.5):center():to_edge(m.LEFT), m.FadeOut(randy))
end

function P.ask_about_fraction(s)
  local scene, frac = s.scene, s.frac
  local arrow = m.Vector(m.LEFT, { color = m.RED })
  arrow:next_to(frac, m.RIGHT)
  local question = m.TexText('What does this \\\\ actually mean?', { color = m.RED })
  question:next_to(arrow, m.RIGHT)
  scene:play(m.FadeIn(question), m.GrowArrow(arrow),
    m.ApplyMethod(frac, function(f) f:set_color(m.RED) end, { rate_func = m.there_and_back, run_time = 2 }))
  scene:wait()
  scene:play(m.FadeOut(question), m.FadeOut(arrow))
end

--- f(c), f(f(c)), ... next to the nested fractions they are, with their
--- values, seed `value` written `value_str`.
function P.plug_func_into_self(s, value, value_str)
  value, value_str = value or 1, value_str or '1'
  local scene, morty, friend = s.scene, s.morty, s.friend
  local function func(x) return 1 + 1 / x end
  local lines, value_labels = m.VGroup(), m.VGroup()
  for n_terms = 0, 4 do
    local lhs = CF.nested_f(n_terms, 'c')
    local equals = m.Tex('=')
    local rhs = CF.nested_one_plus_one_over_x(n_terms, value_str)
    equals:next_to(rhs, m.LEFT)
    lhs:next_to(equals, m.LEFT)
    lines:add(m.VGroup(lhs, equals, rhs))
    value_labels:add(m.Tex(string.format('= %.3f\\dots', value)))
    value = func(value)
  end
  lines:arrange(m.DOWN, m.MED_LARGE_BUFF)
  m.VGroup(lines, value_labels):scale(0.8)
  -- Kept clear of the fraction in the upper left and inside the frame.
  local fit = math.min(1, 6.8 / math.max(lines:get_height(), 1e-9), 6.5 / math.max(lines:get_width(), 1e-9))
  if fit < 1 then m.VGroup(lines, value_labels):scale(fit) end
  lines:to_corner(m.UR)
  lines:to_edge(m.RIGHT, m.MED_LARGE_BUFF + m.MED_SMALL_BUFF + value_labels:get_width())
  for i = 1, 5 do value_labels[i]:move_to(lines[i][2]):to_edge(m.RIGHT) end
  local colors = m.color_gradient({ m.YELLOW, m.RED, m.PINK }, 4)
  for n = 2, 5 do
    lines[n][1]:set_color(colors[n - 1])
    lines[n][3]:set_color(colors[n - 1])
  end
  local arrow = m.Vector(m.DOWN * 0.5, { color = m.WHITE })
  arrow:next_to(value_labels[5], m.DOWN)
  local q_marks = m.Tex('???')
  q_marks:next_to(arrow, m.DOWN)

  scene:play(m.FadeInFromDown(lines[1]), m.FadeInFromDown(value_labels[1]))
  for n = 2, 5 do
    local new_line, last_line = lines[n], lines[n - 1]
    local anims = { m.FadeIn(new_line[2]) }
    if n == 5 then
      morty:change_mode('horrified')
      anims[#anims + 1] = m.FadeOut(morty, { shift = m.DOWN * 2.5 })
    end
    scene:play(unpack(anims))
    scene:wait()
    scene:play(m.TransformFromCopy(last_line[1], new_line[1]), m.TransformFromCopy(last_line[3], new_line[3]))
    scene:play(m.FadeIn(value_labels[n]))
    scene:wait()
  end
  friend:change_mode('confused')
  scene:play(m.GrowArrow(arrow), m.Write(q_marks))
  scene:wait(3)
  s.top_line = m.VGroup(lines[1], value_labels[1])
end

return P
