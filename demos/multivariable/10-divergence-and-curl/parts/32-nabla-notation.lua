-- NablaNotation: div F written as nabla dot F and curl F as nabla cross F;
-- nabla as a vector of partial derivatives makes each a sum of
-- derivatives; then "something deeper at play". A PiCreatureScene with a
-- stand-in pi creature.
--
-- Change: manim's WiggleOutThenIn on the nablas is an ApplyWave.
--
-- Adapted from 3Blue1Brown's "Divergence and curl" (_2018/div_curl.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Nabla notation', { source = 643 })
  scene:clear()
  local morty = m.Mortimer({ color = m.GREY_BROWN })
  morty:to_corner(m.DL)
  scene:add(morty)
  -- show_notation
  local function equation(name, op, color)
    local eq = m.Tex('\\text{' .. name .. '} \\, \\textbf{F}', '=', op, '\\textbf{F}')
    eq[1]:set_color(color)
    eq[3]:set_color(color)
    return eq
  end
  local div_eq = equation('div', '\\nabla \\cdot', m.BLUE)
  local curl_eq = equation('curl', '\\nabla \\times', m.YELLOW)
  local eqs = m.VGroup(div_eq, curl_eq)
  eqs:arrange(m.DOWN, m.LARGE_BUFF)
  eqs:next_to(morty, m.UP, 2)
  eqs:to_edge(m.LEFT)
  scene:play(m.FadeInFromDown(div_eq), morty:animate():change_mode('raise_right_hand'))
  scene:wait()
  scene:play(m.ApplyWave(div_eq[3]))
  scene:wait()
  scene:play(m.FadeInFromDown(curl_eq), morty:animate():change_mode('raise_left_hand'))
  scene:wait()
  scene:play(m.ApplyWave(curl_eq[3]))
  scene:wait()

  -- show_expansion
  scene:section('A vector of derivatives', { source = 654 })
  local colors = { m.BLUE, m.YELLOW }
  local lhs_groups, rhs_groups = {}, {}
  for i, op in ipairs({ '\\cdot', '\\times' }) do
    -- Matrix([[\partial \over \partial x], ...], v_buff=1.5) and the F column
    -- (v_buff 1.2) matched in height; only the nabla's brackets are coloured.
    local nabla = m.Matrix({ { '\\partial \\over \\partial x' }, { '\\partial \\over \\partial y' } }, { v_buff = 1.5 })
    local F = m.Matrix({ { '\\textbf{F}_x' }, { '\\textbf{F}_y' } }, { v_buff = 1.2 })
    nabla:match_height(F)
    nabla:get_brackets():set_color(colors[i])
    local lhs = m.VGroup(nabla, m.Tex(op):scale(1.5):set_color(colors[i]), F, m.Tex('='))
    lhs:arrange(m.RIGHT, m.MED_SMALL_BUFF)
    lhs_groups[i] = lhs
  end
  lhs_groups[1]:to_edge(m.UP)
  lhs_groups[2]:next_to(lhs_groups[1], m.DOWN, m.LARGE_BUFF)
  local rhs_tex = {
    '{\\partial F_x \\over \\partial x} + {\\partial F_y \\over \\partial y}',
    '{\\partial F_y \\over \\partial x} - {\\partial F_x \\over \\partial y}',
  }
  for i, tex in ipairs(rhs_tex) do
    local rhs = m.Tex(tex)
    rhs:next_to(lhs_groups[i], m.RIGHT)
    rhs_groups[i] = {
      rhs = rhs,
      rect = m.SurroundingRectangle(rhs, { color = colors[i] }),
      label = m.Tex('\\text{' .. (i == 1 and 'div' or 'curl') .. '} \\, \\textbf{F}'):set_color(colors[i]),
    }
    rhs_groups[i].label:next_to(rhs_groups[i].rect, m.UP)
  end
  for i = 1, 2 do
    local lhs = lhs_groups[i]
    local eq = i == 1 and div_eq or curl_eq
    scene:play(m.ReplacementTransform(eq[3]:copy(), lhs[1]), m.ReplacementTransform(eq[4]:copy(), lhs[3]),
      morty:animate():change_mode('pondering'),
      m.GrowFromPoint(lhs[2], eq:get_right()), m.GrowFromPoint(lhs[4], eq:get_right()), { run_time = 2 })
    scene:wait()
  end
  scene:wait()
  for _, g in ipairs(rhs_groups) do
    scene:play(m.Write(g.rhs), morty:animate():change_mode('confused'))
    scene:play(m.Create(g.rect), m.FadeInFromDown(g.label))
    scene:wait()
  end
  scene:play(morty:animate():change_mode('erm'))
  scene:wait(3)

  -- zoom_out: the frame grows to FRAME_HEIGHT + 3, the old screen outlined.
  local screen_rect = m.Rectangle({ width = m.FRAME_WIDTH * 1.01, height = m.FRAME_HEIGHT * 1.01, color = m.WHITE,
    stroke_width = 3 })
  local words = m.TexText('Something deeper at play...')
  words:scale(1.3)
  words:next_to(screen_rect, m.UP)
  scene:add(screen_rect)
  scene:move_camera({ zoom = m.FRAME_HEIGHT / (m.FRAME_HEIGHT + 3), run_time = 2,
    added_anims = { m.Write(words, { rate_func = m.squish_rate_func(m.smooth, 0.3, 1) }) } })
  scene:wait()
  scene:set_camera_orientation({ zoom = 1, focus = m.ORIGIN })
end
