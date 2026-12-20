-- DivergenceAsNewFunction: the field as a function from points to
-- vectors, read off at a moving input; then div F as a new function, its
-- value at the input with a ring of nearby vectors and bursts of flow.
--
-- Adapted from 3Blue1Brown's "Divergence and curl" (_2018/div_curl.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local D = require 'parts.div_curl'

local function func(p)
  local x, y = p[1], p[2]
  return m.vec(math.sin(x + y), math.sin(y * x / 3), 0)
end

return function(scene)
  scene:section('A function of points', { source = 212 })
  scene:clear()
  local plane = m.NumberPlane()
  plane:add_coordinates()
  scene:add(plane)

  -- show_vector_field_function
  local in_dot = m.Dot(m.ORIGIN, { color = m.PINK })
  local start = m.vec(-3.75, 1.25, 0)
  local out_color = m.YELLOW
  -- F(x, y) = [x', y'] in the corner, numbers live (the original's
  -- ContinualChangingDecimal over faded placeholders).
  local func_tex = m.Tex('\\textbf{F}(', '+0.00', ',', '+0.00', ')', '=')
  local rhs = m.Tex('\\begin{bmatrix} \\phantom{+0.00} \\\\ \\phantom{+0.00} \\end{bmatrix}')
  rhs:next_to(func_tex, m.RIGHT)
  local equation = m.VGroup(func_tex, rhs)
  equation:to_corner(m.UL, m.MED_SMALL_BUFF)
  func_tex[2]:set_opacity(0)
  func_tex[4]:set_opacity(0)
  local backing = m.BackgroundRectangle(equation)
  local slots = { func_tex[2]:get_center(), func_tex[4]:get_center(),
    rhs:get_center() + m.vec(0, 0.3, 0), rhs:get_center() + m.vec(0, -0.3, 0) }
  local show_out = m.ValueTracker(0)
  local numbers = m.always_redraw(function()
    local p = in_dot:get_center()
    local v = func(p)
    local g = m.VGroup()
    for i, value in ipairs({ p[1], p[2] }) do
      g:add(m.DecimalNumber(value, { include_sign = true, color = m.PINK }):scale(0.8):move_to(slots[i]))
    end
    local o = show_out:get_value()
    if o > 0 then
      for i, value in ipairs({ v[1], v[2] }) do
        g:add(m.DecimalNumber(value, { include_sign = true, color = out_color }):scale(0.8):move_to(slots[i + 2]):set_opacity(o))
      end
    end
    return g
  end)
  -- The output vector at its true length (unscaled_vector_field).
  local out_vect = m.always_redraw(function()
    local o = show_out:get_value()
    local p = in_dot:get_center()
    local v = func(p)
    local n = math.sqrt(v[1] ^ 2 + v[2] ^ 2)
    if o <= 0 or n < 1e-6 then return m.VGroup() end
    return m.Arrow(p, p + v, { buff = 0, stroke_width = 3, tip_length = 0.2, opacity = o,
      color = m.color_by_magnitude(n, 0, 2, { m.BLUE_C, m.YELLOW, m.RED }) })
  end)
  scene:add(backing, equation, numbers, out_vect, in_dot)
  scene:play(in_dot:animate():move_to(start))
  scene:wait()
  scene:play(m.ChangeValue(show_out, 1))
  scene:wait()
  for _, v in ipairs({ m.DOWN, m.RIGHT * 2, m.UP }) do
    scene:play(in_dot:animate():shift(v * 3), { run_time = 3 })
    scene:wait()
  end

  -- show_divergence_function
  scene:section('Divergence as a new function', { source = 228 })
  local field = m.VectorField(func)
  for i = #field.submobjects, 1, -1 do
    local s = field.submobjects[i]:get_start()
    if s[1] < 0 and s[2] > 2 then table.remove(field.submobjects, i) end
  end
  field:set_opacity(0.5)
  local function neighbours(step_sizes)
    local p = in_dot:get_center()
    local out = {}
    for _, r in ipairs(step_sizes) do
      for k = 0, 11 do
        local a = 2 * math.pi * k / 12
        out[#out + 1] = p + m.vec(r * math.cos(a), r * math.sin(a), 0)
      end
    end
    return out
  end
  local ring = m.always_redraw(function()
    local g = m.VGroup()
    for _, q in ipairs(neighbours({ 0.3 })) do
      local v = field:get_vector(q)
      if v then g:add(v) end
    end
    return g
  end)
  local div_func = D.divergence(func)
  local div_tex = m.Tex('\\text{div}')
  local new_lhs = m.Tex('\\textbf{F}(', '+0.00', ',', '+0.00', ')', '=')
  local div_group = m.VGroup(div_tex, new_lhs)
  div_group:arrange(m.RIGHT, m.SMALL_BUFF)
  div_group:to_corner(m.UL, m.MED_SMALL_BUFF)
  new_lhs[2]:set_opacity(0)
  new_lhs[4]:set_opacity(0)
  local show_div = m.ValueTracker(0)
  local new_backing = m.BackgroundRectangle(div_group)
  local div_numbers = m.always_redraw(function()
    local p = in_dot:get_center()
    local g = m.VGroup()
    for i, value in ipairs({ p[1], p[2] }) do
      g:add(m.DecimalNumber(value, { include_sign = true, color = m.PINK }):scale(0.8):move_to(new_lhs[2 * i]:get_center()))
    end
    local o = show_div:get_value()
    if o > 0 then
      local d = m.DecimalNumber(div_func(p), { include_sign = true }):set_opacity(o)
      d:next_to(div_group, m.RIGHT, m.SMALL_BUFF)
      d:add_background_rectangle()
      g:add(d)
    end
    return g
  end)
  scene:play(m.FadeOut(m.VGroup(backing, equation)), m.ChangeValue(show_out, 0),
    m.FadeIn(new_backing), m.Write(div_tex), m.FadeIn(new_lhs))
  scene:remove(numbers, out_vect)
  scene:add(div_numbers)
  scene:add_foreground_mobjects(new_backing, div_tex, new_lhs, div_numbers)
  scene:play(m.LaggedStartMap(m.GrowArrow, field, { run_time = 2 }))
  scene:add(ring)
  scene:remove(in_dot)
  scene:add_foreground_mobjects(in_dot)
  scene:wait()

  local function show_flow()
    local starts = neighbours({ 0.1, 0.2, 0.3, 0.4 })
    local lines = m.StreamLines(func, { virtual_time = 1, stroke_width = 3,
      start_points_generator = function() return starts end })
    D.shuffle(lines)
    scene:play(m.ShowCreationThenDestruction(lines, { lag_ratio = 0.05, run_time = 2 }))
  end
  scene:play(m.ChangeValue(show_div, 1))
  show_flow()
  for _, v in ipairs({ m.RIGHT * 2, m.DOWN * 3, m.LEFT * 2, m.LEFT * 2 }) do
    scene:play(in_dot:animate():shift(v), { run_time = 3 })
    show_flow()
  end
  scene:wait()
end
