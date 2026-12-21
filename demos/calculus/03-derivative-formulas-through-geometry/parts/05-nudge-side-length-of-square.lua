-- NudgeSideLengthOfSquare: x^2 as a square's area; nudging the side by dx
-- adds two thin rectangles and a tiny square, df = 2x dx + dx^2, the rule
-- of thumb, and df/dx = 2x at x = 3 and x = 5. Includes the cutaway
-- ChangeInAreaOverChangeInX. A PiCreatureScene.
--
-- manim replays the whole scene with other constants (dx = 0.01, side 5)
-- and morphs into it; here `run` plays the scene's steps on a scratch
-- scene that skips animations and hands back what is on screen at that
-- point.
--
-- Adapted from 3Blue1Brown's "Derivative formulas through geometry"
-- (_2017/eoc/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local CONFIG = {
  square_width = 3, alt_square_width = 5, dx = 0.25, alt_dx = 0.01,
  square_color = m.GREEN, square_fill_opacity = 0.75, three_color = m.GREEN, dx_color = m.BLUE_B,
}

local function brace_with(mob, direction, tex, opts)
  opts = opts or {}
  local brace = m.Brace(mob, direction)
  local text = m.TexText(tex)
  if opts.color then text:set_color(opts.color) end
  if opts.scale then text:scale(opts.scale) end
  text:next_to(brace, direction, opts.buff or m.SMALL_BUFF)
  local group = m.VGroup(brace, text)
  group.label = text
  return group
end

--- Copies of what is on `scene`'s screen.
local function screen_copies(scene)
  local out = {}
  for i, mob in ipairs(scene.mobjects) do out[i] = mob.copy and mob:copy() or mob end
  return out
end

--- Every mobject on screen morphs into its counterpart in `targets`, the
--- screen of the scene replayed with other constants.
local function morph_into(scene, targets)
  local anims = {}
  for i, mob in ipairs(scene.mobjects) do
    if targets[i] and mob.copy then anims[#anims + 1] = m.Transform(mob, targets[i]) end
  end
  return anims
end

--- Plays the scene's steps with `cfg` on `scene`; `stop_at` ('show_smaller_dx'
--- or 'write_out_derivative') ends it early with copies of the screen there.
local function run(scene, cfg, stop_at)
  local c = {}
  for k, v in pairs(CONFIG) do c[k] = v end
  for k, v in pairs(cfg or {}) do c[k] = v end
  local recursing = stop_at ~= nil
  local function section(name, source)
    if not recursing then scene:section(name, { source = source }) end
  end

  local s = m.PiCreatureScene(scene)
  local pi = s.pi_creature
  pi:change_mode('speaking')
  scene:add(pi)

  -- add_function_label
  local function_label = m.Tex('f(x) = x^2')
  function_label:next_to(m.ORIGIN, m.RIGHT, (c.square_width - 3) / 2)
  function_label:to_edge(m.UP)
  scene:add(function_label)

  -- introduce_square
  local square = m.Square({ side_length = c.square_width, stroke_width = 0, fill_opacity = c.square_fill_opacity,
    fill_color = c.square_color })
  square:to_corner(m.UL, m.LARGE_BUFF)
  local x_squared = m.Tex('x^2'):move_to(square)
  local side_braces = m.VGroup(brace_with(square, m.RIGHT, '$x$'), brace_with(square, m.DOWN, '$x$'))
  scene:play(m.DrawBorderThenFill(square), pi:animate():change_mode('plain'))
  scene:play(m.GrowFromCenter(side_braces[1]), m.GrowFromCenter(side_braces[2]))
  scene:play(m.Write(x_squared))
  s:change_mode('pondering')
  scene:wait()

  -- increase_area
  section('Nudge the side by dx', 159)
  local color_kwargs = { fill_color = m.YELLOW, fill_opacity = c.square_fill_opacity, stroke_width = 0 }
  local function rect(w, h)
    return m.Rectangle({ width = w, height = h, fill_color = color_kwargs.fill_color,
      fill_opacity = color_kwargs.fill_opacity, stroke_width = 0 })
  end
  local right_rect = rect(c.dx, c.square_width)
  local bottom_rect = right_rect:copy():rotate(-math.pi / 2)
  right_rect:next_to(square, m.RIGHT, 0)
  bottom_rect:next_to(square, m.DOWN, 0)
  local corner_square = rect(c.dx, c.dx):next_to(square, m.DR, 0)
  local right_line = m.Line(square:get_corner(m.UR), square:get_corner(m.DR), { stroke_width = 0 })
  local bottom_line = m.Line(square:get_corner(m.DR), square:get_corner(m.DL), { stroke_width = 0 })
  local corner_point = m.VectorizedPoint(square:get_corner(m.DR))
  local little_braces = m.VGroup(
    brace_with(corner_square, m.RIGHT, '$dx$', { color = c.dx_color }),
    brace_with(corner_square, m.DOWN, '$dx$', { color = c.dx_color }))
  local right_brace, bottom_brace = side_braces[1], side_braces[2]
  scene:play(m.Transform(right_line, right_rect), m.Transform(bottom_line, bottom_rect),
    m.Transform(corner_point, corner_square),
    right_brace:animate():next_to(right_rect, m.RIGHT, m.SMALL_BUFF),
    bottom_brace:animate():next_to(bottom_rect, m.DOWN, m.SMALL_BUFF))
  scene:remove(corner_point, bottom_line, right_line)
  scene:add(corner_square, bottom_rect, right_rect)
  scene:play(m.GrowFromCenter(little_braces[1]), m.GrowFromCenter(little_braces[2]))
  scene:wait()
  scene:play(right_rect:animate():shift(m.RIGHT * m.SMALL_BUFF), bottom_rect:animate():shift(m.DOWN * m.SMALL_BUFF),
    corner_square:animate():shift(m.DR * m.SMALL_BUFF), right_brace:animate():shift(m.RIGHT * m.SMALL_BUFF),
    bottom_brace:animate():shift(m.DOWN * m.SMALL_BUFF), little_braces:animate():shift(m.DR * m.SMALL_BUFF))
  s:change_mode('thinking')
  scene:wait()

  -- write_df_equation
  section('df in pieces', 166)
  local df_equation = m.VGroup(
    m.Tex('df'):set_color(right_rect:get_color()), m.Tex('='), right_rect:copy(), m.TexText('+'),
    right_rect:copy(), m.Tex('+'), corner_square:copy())
  df_equation:arrange(m.RIGHT)
  df_equation:next_to(function_label, m.DOWN, m.SMALL_BUFF, m.LEFT)
  local df, equals, r1, plus1, r2, plus2, sq = df_equation[1], df_equation[2], df_equation[3], df_equation[4],
    df_equation[5], df_equation[6], df_equation[7]
  -- Each piece starts where it comes from: df on the label's f, the
  -- rectangles and the tiny square on the figure.
  df:save_state()
  df:move_to(function_label, m.LEFT)
  for _, pair in ipairs({ { r1, right_rect }, { r2, bottom_rect }, { sq, corner_square } }) do
    pair[1]:save_state()
    pair[1]:become(pair[2]:copy())
  end
  scene:play(m.Restore(df))
  scene:wait()
  scene:play(m.Restore(r1), m.Restore(r2), m.Restore(sq), m.Write(equals), m.Write(plus1), m.Write(plus2),
    { run_time = 2 })
  s:change_mode('happy')
  scene:wait()

  -- set_color_shapes
  section('Two thin rectangles and a tiny square', 179)
  for _, tup in ipairs({ { right_rect, bottom_rect, r1, r2 }, { corner_square, sq } }) do
    local anims = {}
    for _, mob in ipairs(tup) do
      anims[#anims + 1] = mob:animate({ rate_func = m.there_and_back }):scale(1.2):set_color(m.RED)
    end
    scene:play(unpack(anims))
    scene:wait()
  end

  -- examine_thin_rectangles
  section('2x dx', 186)
  local rects = m.VGroup(r1, r2)
  local thin_rect_brace = m.Brace(rects, m.DOWN)
  local text = m.TexText('$2$', '$x$', '$\\, dx$')
  text[3]:set_color(c.dx_color)
  text:next_to(thin_rect_brace, m.DOWN, m.SMALL_BUFF)
  local alt_text = m.TexText('$2(3)(0.01)$'):next_to(thin_rect_brace, m.DOWN, m.SMALL_BUFF)
  local example_value = m.Tex('=0.06'):next_to(alt_text, m.DOWN)
  scene:play(m.GrowFromCenter(thin_rect_brace))
  scene:play(m.Write(text), pi:animate():change_mode('pondering'))
  scene:wait()
  local xs = m.VGroup(side_braces[1].label, side_braces[2].label)
  local dxs = m.VGroup(little_braces[1].label, little_braces[2].label)
  local function numbers_for(group, tex, color)
    group:save_state()
    group:generate_target()
    for _, sub in ipairs(group.target.submobjects) do
      sub:become(m.Tex(tex):set_color(color):move_to(sub))
    end
  end
  section('For example x = 3, dx = 0.01', 198)
  numbers_for(xs, '3', c.three_color)
  scene:play(m.MoveToTarget(xs))
  numbers_for(dxs, '0.01', c.dx_color)
  scene:play(m.MoveToTarget(dxs))
  scene:wait()
  text:save_state()
  scene:play(m.Transform(text, alt_text))
  scene:wait()
  scene:play(m.Write(example_value))
  scene:wait()
  scene:play(m.FadeOut(example_value), m.Restore(xs), m.Restore(dxs), m.Restore(text))
  scene:wait()

  -- examine_tiny_square
  section('dx squared', 209)
  local dx_squared = m.Tex('dx^2')
  dx_squared:set_color(c.dx_color)
  dx_squared:next_to(sq, m.UP)
  dx_squared:save_state()
  local dx_squared_alt = m.TexText('0.0001'):move_to(dx_squared)
  scene:play(m.Write(dx_squared))
  s:change_mode('surprised')
  scene:wait()
  numbers_for(dxs, '0.01', c.dx_color)
  scene:play(m.MoveToTarget(dxs), pi:animate():change_mode('plain'))
  scene:play(m.Transform(dx_squared, dx_squared_alt), pi:animate():change_mode('raise_right_hand'))
  scene:wait(2)
  scene:play(m.Restore(dxs), m.Restore(dx_squared), pi:animate():change_mode('erm'))

  -- show_smaller_dx
  if stop_at == 'show_smaller_dx' then return screen_copies(scene) end
  if not recursing then
    section('Think of dx as tiny', 221)
    local ghost = m.Scene()
    ghost:force_skipping()
    local alt = run(ghost, { dx = c.alt_dx }, 'show_smaller_dx')
    for _, mob in ipairs(scene.mobjects) do if mob.save_state then mob:save_state() end end
    scene:play(unpack(morph_into(scene, alt)))
    scene:wait()
    local back = {}
    for _, mob in ipairs(scene.mobjects) do if mob.save_state then back[#back + 1] = m.Restore(mob) end end
    scene:play(unpack(back))
    s:change_mode('happy')
    scene:wait()
  end

  -- rule_of_thumb
  section('Rule of thumb', 233)
  local circle = m.Circle({ color = m.RED })
  local dx_squared_group = m.VGroup(dx_squared, sq)
  circle:replace(dx_squared_group, nil, true)
  dx_squared_group:add(plus2)
  circle:scale(1.5)
  local safe_to_ignore = m.TexText('Safe to ignore')
  safe_to_ignore:next_to(circle, m.DOWN, nil, m.LEFT)
  safe_to_ignore:set_color(m.RED)
  scene:play(m.Create(circle))
  scene:play(m.Write(safe_to_ignore, { run_time = 2 }), pi:animate():change_mode('raise_right_hand'))
  scene:play(m.FadeOut(circle), m.FadeOut(safe_to_ignore),
    dx_squared_group:animate():fade(0.5):to_corner(m.UR), pi:animate():change_mode('plain'))
  scene:wait()

  -- write_out_derivative
  section('df over dx is 2x', 247)
  local frac_line = m.Tex('-')
  frac_line:stretch_to_fit_width(df:get_width())
  frac_line:move_to(df)
  -- `text` is "2x dx" in parts 2, x, dx.
  local dx, x = text[3], text[2]
  local dx_below = m.Tex('dx'):set_color(c.dx_color):next_to(frac_line, m.DOWN, m.SMALL_BUFF)
  scene:play(m.Transform(r1, right_rect), m.Transform(r2, bottom_rect), m.FadeOut(plus1), m.FadeOut(thin_rect_brace))
  scene:play(text:animate():next_to(m.VGroup(df, equals), m.RIGHT, m.MED_SMALL_BUFF, m.UP),
    pi:animate():change_mode('thinking'))
  scene:wait(2)
  scene:play(df:animate({ path_arc = -math.pi }):next_to(frac_line, m.UP, m.SMALL_BUFF),
    m.ReplacementTransform(dx, dx_below, { path_arc = -math.pi }), m.Write(frac_line))
  scene:wait()
  section('At x = 3', 259)
  local x_mobs = { side_braces[1].label, side_braces[2].label, x }
  local number_tex = string.format('(%d)', c.square_width)
  for k, x_mob in ipairs(x_mobs) do
    local number
    if k < 3 then
      -- manim: number.move_to(x_mob, LEFT), clear of the brace.
      number = m.Tex(number_tex):move_to(x_mob, m.LEFT)
    else
      -- `x` is a part (whole-expression box): typeset "2(3)" whole, line
      -- its 2 up with the 2 on screen and take the number from it.
      local row = m.TexText('$2$', '$' .. number_tex .. '$')
      row:shift(text[1]:get_center() - row[1]:get_center())
      number = row[2]
    end
    x_mob:save_state()
    x_mob.target = number
  end
  scene:play(m.MoveToTarget(x_mobs[1]), m.MoveToTarget(x_mobs[2]), m.MoveToTarget(x_mobs[3]))
  scene:wait(2)

  if stop_at == 'write_out_derivative' then return screen_copies(scene) end
  if recursing then return screen_copies(scene) end
  -- ChangeInAreaOverChangeInX: the video lays it over the square scene,
  -- below df/dx = 2(3), then takes it away again.
  section('Change in area over change in x', 264)
  do
    local fractions = {}
    for k, pair in ipairs({ { 'Change in area', 'Change in $x$' }, { '$d(x^2)$', '$dx$' } }) do
      local top, bottom = m.TexText(pair[1]), m.TexText(pair[2])
      top:set_color(m.YELLOW)
      bottom:set_color(m.BLUE_B)
      local line = m.Tex('-')
      line:stretch_to_fit_width(top:get_width())
      top:next_to(line, m.UP, m.SMALL_BUFF)
      bottom:next_to(line, m.DOWN, m.SMALL_BUFF)
      fractions[k] = m.VGroup(top, line, bottom):move_to(m.RIGHT * 1.06 + m.DOWN * 0.2)
    end
    local words, symbols = fractions[1], fractions[2]
    scene:play(m.Write(words[1], { run_time = 1 }))
    scene:play(m.Write(words[2]), m.Write(words[3]), { run_time = 1 })
    scene:wait()
    scene:play(m.Transform(words, symbols))
    scene:wait()
    scene:remove(words)
  end

  -- The same with a wider square (x = 5).
  section('At x = 5', 269)
  local ghost = m.Scene()
  ghost:force_skipping()
  local alt = run(ghost, { square_width = c.alt_square_width }, 'write_out_derivative')
  scene:play(unpack(morph_into(scene, alt)))
  s:change_mode('happy')
  scene:wait(2)
end

return function(scene)
  scene:section('A square of side x', { source = 150 })
  scene:clear()
  run(scene, {})
end
