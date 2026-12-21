-- PowerRuleAlgebra: (x + dx)^n as a product of n factors; x^n, then the n
-- terms with a single dx, each x^(n-1) dx, and everything else a multiple
-- of dx^2. Includes the cutaway ReactToFullExpansion.
--
-- Adapted from 3Blue1Brown's "Derivative formulas through geometry"
-- (_2017/eoc/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local DX_COLOR, X_COLOR = m.YELLOW, m.BLUE

--- ReactToFullExpansion: Randolph pleads, gets angry, then thinks.
local function react_to_full_expansion(scene)
  local randy = m.Randolph()
  scene:add(randy)
  scene:play(randy:animate():change_mode('pleading'))
  scene:play(m.Blink(randy))
  scene:play(randy:animate():change_mode('angry'))
  scene:wait()
  scene:play(randy:animate():change_mode('thinking'))
  scene:play(m.Blink(randy))
  scene:wait()
end

local function color_terms(mob)
  for _, part in ipairs(mob.submobjects) do
    if part.tex_string == 'dx' then part:set_color(DX_COLOR) elseif part.tex_string == 'x' then part:set_color(X_COLOR) end
  end
end

return function(scene)
  scene:section('Nudging x to the n', { source = 478 })
  scene:clear()
  local x_to_n = m.Tex('x^n')
  local down_arrow = m.Arrow(m.UP, m.DOWN, { buff = m.MED_LARGE_BUFF, color = m.YELLOW })
  local paren = { '(', 'x', '+', 'dx', ')' }
  local x_dx_to_n = m.Tex('(', 'x', '+', 'dx', ')', '^n')
  local strings = {}
  for _ = 1, 3 do for _, p in ipairs(paren) do strings[#strings + 1] = p end end
  strings[#strings + 1] = '\\cdots'
  for _, p in ipairs(paren) do strings[#strings + 1] = p end
  local full_product = m.Tex(unpack(strings))
  local equals, equals2 = m.Tex('='), m.Tex('=')
  x_to_n:set_color(X_COLOR)
  color_terms(x_dx_to_n)
  color_terms(full_product)

  local nudge_group = m.VGroup(x_to_n, down_arrow, x_dx_to_n)
  nudge_group:arrange(m.DOWN)
  nudge_group:to_corner(m.UL)
  down_arrow:next_to(x_to_n, m.DOWN)
  equals:next_to(x_dx_to_n, m.RIGHT)
  full_product:next_to(equals, m.RIGHT)
  -- Our TeX runs wider than manim's: keep the product inside the frame.
  local room = m.FRAME_WIDTH / 2 - m.MED_SMALL_BUFF - full_product:get_left()[1]
  if full_product:get_width() > room then
    full_product:set_width(room)
    full_product:next_to(equals, m.RIGHT)
  end
  equals2:next_to(equals, m.DOWN, 1.5 * m.LARGE_BUFF)
  local nudge_brace = m.Brace(x_dx_to_n, m.DOWN)
  local nudged_output = m.TexText('Nudged \\\\ output'):next_to(nudge_brace, m.DOWN, m.SMALL_BUFF)
  local product_brace = m.Brace(full_product, m.UP)
  local n_times = m.TexText('$n$ times'):next_to(product_brace, m.UP, m.SMALL_BUFF)

  scene:add(x_to_n)
  scene:play(m.Create(down_arrow))
  scene:play(m.FadeIn(x_dx_to_n), m.GrowFromCenter(nudge_brace), m.GrowFromCenter(nudged_output))
  scene:wait()
  scene:play(m.Write(equals), m.Write(full_product),
    m.GrowFromCenter(m.VGroup(product_brace, n_times), { rate_func = m.squish_rate_func(m.smooth, 0.6, 1) }),
    { run_time = 3 })
  scene:wait()

  scene:section('Really complicated', { source = 491 })
  C.cutaway(scene, react_to_full_expansion)

  -- workout_product
  scene:section('The first term: x to the n', { source = 499 })
  local parts = full_product.submobjects
  local xs, dxs = m.VGroup(), m.VGroup()
  local cdots
  for _, part in ipairs(parts) do
    if part.tex_string == 'x' then xs:add(part) elseif part.tex_string == 'dx' then dxs:add(part)
    elseif part.tex_string == '\\cdots' then cdots = part end
  end
  local x_to_n2 = m.Tex('x^n'):set_color(X_COLOR):next_to(equals2, m.RIGHT)
  local extra_stuff = m.Tex('+(\\text{Multiple of }\\,', 'dx^2', ')')
  extra_stuff[2]:set_color(DX_COLOR)
  full_product:save_state()
  scene:play(full_product:animate():set_color(m.WHITE))
  local xs_copy = xs:copy()
  scene:play(xs_copy:animate():set_color(X_COLOR))
  scene:play(m.Write(equals2), m.Transform(xs_copy, x_to_n2))
  scene:wait()

  -- pull_out_linear_terms
  scene:section('Terms with a single dx', { source = 504 })
  local n = dxs:len()
  local all_linear_terms = m.VGroup()
  local last_group
  for dx_index = 1, n do
    if dx_index == n then
      local v_dots = m.Tex('\\vdots'):next_to(last_group[2], m.DOWN)
      scene:play(m.ReplacementTransform(cdots:copy(), v_dots))
      all_linear_terms:add(v_dots)
    end
    -- The factors of this term in order: x from every factor but one, dx from that one.
    local sources, row = {}, m.VGroup(m.Tex('+'))
    for k = 1, n do
      sources[#sources + 1] = k == dx_index and dxs[k] or xs[k]
      local term = m.Tex(k == dx_index and 'dx' or 'x'):set_color(k == dx_index and DX_COLOR or X_COLOR)
      row:add(term)
      if k < n then row:add(m.Tex(k == n - 1 and '\\cdots' or '\\cdot')) end
    end
    row:arrange(m.RIGHT, m.SMALL_BUFF)
    if last_group then row:next_to(last_group, m.DOWN, nil, m.LEFT) else row:next_to(x_to_n2, m.RIGHT) end
    last_group = row
    local highlights = {}
    for _, src in ipairs(sources) do
      highlights[#highlights + 1] = src:animate({ rate_func = m.squish_rate_func(m.smooth, 0, 0.5) })
        :set_color(src.tex_string == 'dx' and DX_COLOR or X_COLOR)
    end
    scene:play(unpack(highlights))
    local moves, k = {}, 0
    for i, mob in ipairs(row.submobjects) do
      if mob.tex_string == 'x' or mob.tex_string == 'dx' then
        k = k + 1
        moves[#moves + 1] = m.ReplacementTransform(sources[k]:copy(), mob)
      else
        moves[#moves + 1] = m.Write(row[i])
      end
    end
    scene:play(unpack(moves))
    scene:play(full_product:animate():set_color(m.WHITE), { run_time = 0.3 })
    all_linear_terms:add(row)
  end

  all_linear_terms:generate_target()
  all_linear_terms.target:scale(0.7)
  local brace = m.Brace(all_linear_terms.target, m.UP)
  local compact = m.Tex('+\\,', 'n', 'x^{n-1}', '\\,dx')
  compact[3]:set_color(X_COLOR)
  compact[4]:set_color(DX_COLOR)
  compact:next_to(brace, m.UP)
  local brace_group = m.VGroup(brace, compact)
  local derivative_term = m.VGroup(compact[2], compact[3])
  local shift = x_to_n2:get_right() + m.RIGHT * m.MED_LARGE_BUFF - compact[1]:get_left()
  brace_group:shift(shift)
  all_linear_terms.target:shift(shift)
  scene:play(m.MoveToTarget(all_linear_terms))
  scene:play(m.Write(brace_group, { run_time = 1 }))
  scene:wait()

  scene:section('Everything else is a multiple of dx squared', { source = 552 })
  local circle = m.Circle({ color = C.DERIVATIVE_COLOR })
  circle:replace(derivative_term, nil, true)
  circle:scale(1.4)
  extra_stuff:next_to(brace, m.RIGHT, nil, m.UP)
  scene:play(m.Write(extra_stuff), m.Restore(full_product))
  scene:wait()
  scene:play(m.Create(circle))
  scene:wait()
end
