-- JingleAnimation: Tim's jingle, "m plus or minus squared root of m squared
-- minus p", the formula built up beat by beat.
--
-- Adapted from 3Blue1Brown's "A quick trick for computing eigenvalues"
-- (_2021/quick_eigen.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local function snap(t) return t ^ 5 end

--- The formula with only the pieces in `shown` drawn (the rest are
--- phantoms, so every state has the same size and lines up).
local function state(shown)
  local function piece(k, tex) return shown[k] and tex or ('\\phantom{' .. tex .. '}') end
  local radical = shown.sqrt and '\\sqrt' or '\\phantom'
  local src = piece('m', C.M) .. ' ' .. piece('pm', '\\pm') .. ' ' .. radical .. '{\\,' .. piece('m2', C.M)
    .. piece('sq', '^2') .. ' ' .. piece('minus', '-') .. ' ' .. piece('p', C.P) .. '}'
  local t = m.Tex(src)
  t:set_height(2)
  return t
end

return function(scene)
  local shown = {}
  local function show(key)
    shown[key] = true
    return state(shown)
  end
  local mm = show('m')
  local mean = m.Text('mean', { color = m.WHITE })
  mean:next_to(mm, m.DOWN)
  mean:shift(m.vec(-mm:get_width() * 0.42, 0, 0))
  scene:play(m.FadeIn(mm, { scale = 0.5, rate_func = snap, run_time = 0.5 }))
  scene:add(mean)
  scene:wait(0.4)
  local pm_x = mm:get_left()[1] + mm:get_width() * 0.2
  local plus = m.Tex('+'):scale(2.5):move_to(m.vec(pm_x, 1, 0))
  local minus_sign = m.Tex('-'):scale(2.5):move_to(m.vec(pm_x, -1, 0))
  local plus_word = m.Text('plus', { color = m.YELLOW })
  plus_word:next_to(plus, m.UP)
  local minus_word = m.Text('minus', { color = m.YELLOW })
  minus_word:next_to(minus_sign, m.DOWN)
  scene:add(plus, plus_word)
  scene:wait(0.2)
  scene:add(minus_sign, minus_word)
  scene:wait(0.2)
  local s2 = show('pm')
  scene:play(m.ReplacementTransform(m.VGroup(mm, plus, minus_sign), s2, { run_time = 0.5 }),
    m.FadeOut(m.VGroup(plus_word, minus_word, mean), { run_time = 0.5 }))

  local cur = s2
  local function reveal(key, run_time, extra)
    local nxt = show(key)
    local anims = { m.FadeIn(nxt, { run_time = run_time }), m.FadeOut(cur, { run_time = run_time }) }
    for _, a in ipairs(extra or {}) do anims[#anims + 1] = a end
    scene:play(unpack(anims))
    cur = nxt
    return nxt
  end
  local s3 = reveal('sqrt', 1)
  local outline = s3:copy()
  outline:set_color(m.YELLOW)
  scene:play(m.VShowPassingFlash(outline, { time_width = 2, run_time = 0.6 }))
  reveal('m2', 0.6)
  reveal('sq', 0.5)
  reveal('minus', 0.5)
  scene:wait(0.2)
  local final = reveal('p', 0.5)
  local product = m.Text('product', { color = m.WHITE })
  product:next_to(final, m.DOWN)
  product:shift(m.vec(final:get_width() * 0.3, 0, 0))
  scene:add(product)
  scene:wait(0.4)
  scene:play(m.Flash(final:get_right() + m.vec(-final:get_width() * 0.08, 0, 0),
    { flash_radius = 1, run_time = 0.5, color = C.PROD_COLOR }))
  scene:wait(0.3)
  scene:remove(product)
  scene:wait()
  return final
end
