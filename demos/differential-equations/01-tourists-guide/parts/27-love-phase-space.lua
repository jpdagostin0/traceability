-- LovePhaseSpace (phase_space.py): the love equations as a
-- field of rotation: states cycle forever; add a resistance term and they
-- spiral in to mutual ambivalence.
--
-- Adapted from 3Blue1Brown's "Differential equations, a tourist's guide"
-- (_2019/diffyq/part1/ of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local A, B, MU = 0.5, 0.3, 0.2

return function(scene)
  scene:section('The phase space of love', { source = 1309.69 })
  C.reset(scene)
  local plane = m.NumberPlane({ x_range = { -7, 7, 1 }, y_range = { -4, 4, 1 }, x_length = 14, y_length = 8,
    background_line_style = { stroke_color = m.BLUE_D, stroke_width = 1 } })
  local coords = m.VGroup()
  for x = -6, 6 do if x ~= 0 then coords:add(m.Tex(tostring(x)):scale(0.5):next_to(plane:c2p(x, 0), m.DR, m.SMALL_BUFF)) end end
  for y = -3, 3 do if y ~= 0 then coords:add(m.Tex(tostring(y)):scale(0.5):next_to(plane:c2p(0, y), m.DL, m.SMALL_BUFF)) end end
  local h1 = C.get_heart_var(1):scale(0.5):next_to(plane:c2p(7, 0), m.UL, m.SMALL_BUFF)
  local h2 = C.get_heart_var(2):scale(0.5):next_to(plane:c2p(0, 4), m.DR, m.SMALL_BUFF)
  scene:add(plane, coords, h1, h2)
  local equations = m.VGroup(C.get_love_equation(1), C.get_love_equation(2)):scale(0.5)
  equations:arrange(m.DOWN, m.MED_LARGE_BUFF, { aligned_edge = m.LEFT }):to_corner(m.UL)
  equations:add_background_rectangle()
  scene:add(equations)

  -- show_vector_field
  local function func(mu) return function(p) return m.vec(A * p[2], -mu * p[2] - B * p[1], 0) end end
  local field = m.VectorField(func(0), { max_magnitude = 4 })
  local x_arrows, y_arrows = m.VGroup(), m.VGroup()
  for x = -7, 7, 0.5 do local v = field:get_vector(m.vec(x, 0, 0)) if v then x_arrows:add(v) end end
  for y = -4, 4, 0.5 do local v = field:get_vector(m.vec(0, y, 0)) if v then y_arrows:add(v) end end
  scene:play(m.LaggedStartMap(m.GrowArrow, x_arrows, { run_time = 2 }))
  scene:play(m.LaggedStartMap(m.GrowArrow, y_arrows, { run_time = 2 }))
  scene:section('An endless cycle', { source = 1311.79 })
  scene:wait()
  scene:play(m.FadeIn(field, { run_time = 3 }), m.FadeOut(m.VGroup(x_arrows, y_arrows)))
  scene:add(equations, h1, h2)
  scene:wait()

  -- show_example_trajectories: 20 starts within 2.5 of the origin.
  local starts = {}
  local seed = 11
  local function rnd() seed = (seed * 16807) % 2147483647 return seed / 2147483647 end
  for i = 1, 20 do
    local r, a = 2.5 * rnd(), 2 * math.pi * rnd()
    starts[i] = m.vec(r * math.cos(a), r * math.sin(a), 0)
  end
  local words = m.TexText('Possible initial \\\\ conditions'):scale(1.5):shift(m.FRAME_WIDTH * m.RIGHT / 4):to_edge(m.UP)
  words:add_background_rectangle()
  local function flows(mu, t0, run)
    local paths = {}
    for i, sp in ipairs(starts) do paths[i] = m.flow_trajectory(func(mu), sp, 30, 300) end
    return m.always_redraw(function()
      local t = math.max(0, math.min(run, C.now(scene) - t0)) / run * 300
      local g = m.VGroup()
      for i, path in ipairs(paths) do
        local color = m.interpolate_color(m.BLUE, m.WHITE, (i - 1) / 19)
        local pts = {}
        for j = 0, math.floor(t) do pts[#pts + 1] = m.vec(path[3 * j + 1], path[3 * j + 2], 0) end
        if #pts >= 2 then g:add(m.VMobject(pts, { color = color, stroke_width = 2 })) end
        g:add(m.Dot(pts[#pts], { color = color }))
      end
      return g
    end)
  end
  local dots = m.VGroup()
  for i, sp in ipairs(starts) do dots:add(m.Dot(sp, { color = m.interpolate_color(m.BLUE, m.WHITE, (i - 1) / 19) })) end
  scene:play(m.FadeIn(dots, { lag_ratio = 0.1 }), m.FadeInFromDown(words))
  scene:remove(dots)
  local f1 = flows(0, scene.time, 10)
  scene:add(f1)
  scene:wait(10)

  -- add_resistance_term
  scene:section('A resistance term', { source = 1323 })
  local eq2 = m.VGroup(C.get_heart_var_deriv(2), m.Tex('='):scale(2), m.Tex('-\\mu'):scale(2), C.get_heart_var(2),
    m.Tex('-b'):scale(2), C.get_heart_var(1))
  eq2:arrange(m.RIGHT):scale(0.5):move_to(equations[2], m.LEFT)
  local brace = m.Brace(m.VGroup(eq2[3], eq2[4]), m.DOWN, { buff = m.SMALL_BUFF })
  local rwords = m.TexText('“Resistance” term'):next_to(brace, m.DOWN, m.SMALL_BUFF)
  rwords:add_background_rectangle()
  scene:play(m.ReplacementTransform(equations[2], eq2), m.GrowFromCenter(brace), m.Write(rwords))
  scene:play(m.ShowCreationThenDestruction(m.SurroundingRectangle(m.VGroup(eq2[3], eq2[4]))))

  -- show_new_trajectories
  local new_field = m.VectorField(func(MU), { max_magnitude = 4 })
  scene:play(m.FadeOut(f1), m.FadeOut(words))
  scene:play(m.Transform(field, new_field))
  local f2 = flows(MU, scene.time, 10)
  scene:add(f2)
  scene:wait(11)
end
