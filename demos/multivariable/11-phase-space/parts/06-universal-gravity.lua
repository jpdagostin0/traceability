-- TwoBodiesInSpace and UniversalGravityLawSymbols (staging.py): two
-- bodies pulling on each other, then Newton's law of gravitation taken
-- apart: force, unit vector, inverse square, and x' = v.
--
-- Adapted from 3Blue1Brown's "Differential equations, a tourist's guide"
-- (_2019/diffyq/part1/ of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local B = require 'parts.bodies'

local X1, X2, A1, V1 = '\\vec{\\textbf{x}}_1', '\\vec{\\textbf{x}}_2', '\\vec{\\textbf{a}}_1', '\\vec{\\textbf{v}}_1'

return function(scene)
  scene:section('Two bodies', { source = 254 })
  C.reset(scene)
  -- TwoBodiesInSpace: masses 6 and 36 at distance 3 from their centre of
  -- mass, moving at 0.75 across the line between them.
  local bodies = {
    { pos = { 3 * 0.6, 3 * 0.8, 0 }, mass = 6, color = m.GREY },
    { pos = { -3 * 0.8, -3 * 0.6, 0 }, mass = 36, color = m.BLUE },
  }
  for _, b in ipairs(bodies) do
    local x, y = b.pos[1], b.pos[2]
    local r = math.sqrt(x * x + y * y)
    b.vel = { 0.75 * y / r, -0.75 * x / r, 0 }
  end
  local total, cm, mom = 0, { 0, 0, 0 }, { 0, 0, 0 }
  for _, b in ipairs(bodies) do total = total + b.mass end
  for _, b in ipairs(bodies) do
    for d = 1, 3 do
      cm[d] = cm[d] + b.mass * b.pos[d] / total
      mom[d] = mom[d] + b.mass * b.vel[d] / total
    end
  end
  for _, b in ipairs(bodies) do
    for d = 1, 3 do b.pos[d], b.vel[d] = b.pos[d] - cm[d], b.vel[d] - mom[d] end
    -- body.point = 3 * normalize(center)
    local r = math.sqrt(b.pos[1] ^ 2 + b.pos[2] ^ 2 + b.pos[3] ^ 2)
    for d = 1, 3 do b.pos[d] = 3 * b.pos[d] / r end
  end
  local at = B.simulate(bodies, 0.5, 14)
  scene:add(B.view(scene, bodies, at, scene.time, { vectors = true }))
  scene:wait(12)

  -- UniversalGravityLawSymbols
  scene:section('The law of gravitation', { source = 266 })
  scene:clear()
  local brown = m.interpolate_color(m.GREY_B, m.LIGHT_BROWN, 0.5)
  local x1, x2 = C.col(m.BLUE_C, X1), C.col(brown, X2)
  local law = m.Tex('F_1 = ' .. C.col(m.BLUE_C, 'm_1') .. C.col(m.YELLOW, A1), '=',
    'G ' .. C.col(m.BLUE_C, 'm_1') .. C.col(brown, 'm_2'),
    '\\left({' .. x2 .. ' - ' .. x1 .. ' \\over ||' .. x2 .. ' - ' .. x1 .. '||}\\right)',
    '\\left({1 \\over ||' .. x2 .. ' - ' .. x1 .. '||^2}\\right)', { display = true })
  law:set_width(math.min(law:get_width(), 13)):to_edge(m.UP)
  local force, unit_vect, inverse_square = law[1], law[4], law[5]
  local words = { 'Force on \\\\ mass 1', 'Unit vector \\\\ towards mass 2', 'Inverse square \\\\ law' }
  scene:add(law)
  local braces = m.VGroup()
  local labels = m.VGroup()
  -- Parts share the whole formula's box, so braces span measured stretches.
  local lo, hi = law:get_bounds()
  local w = hi[1] - lo[1]
  for i, span in ipairs({ { 0, 0.27 }, { 0.48, 0.78 }, { 0.78, 1 } }) do
    local a = m.vec(lo[1] + span[1] * w, lo[2], 0)
    local b = m.vec(lo[1] + span[2] * w, lo[2], 0)
    local brace = m.Brace(m.Line(a, b), m.DOWN)
    braces:add(brace)
    labels:add(m.TexText(words[i]):scale(0.8):next_to(brace, m.DOWN))
  end
  for i = 1, 3 do
    local rect = m.SurroundingRectangle(braces[i], { color = m.YELLOW, stroke_width = 1 })
    if i < 3 then
      scene:play(m.ShowCreationThenDestruction(rect, { run_time = 1 }), m.GrowFromCenter(braces[i]),
        m.FadeIn(labels[i], { shift = m.UP }))
    else
      scene:play(m.ShowCreationThenDestruction(rect, { run_time = 1 }), m.TransformFromCopy(braces[2], braces[3]),
        m.FadeIn(labels[3], { shift = m.UP }))
    end
    scene:wait()
  end

  -- Position derivative
  scene:section('Velocity and acceleration', { source = 277 })
  local x_deriv = m.Tex('{d' .. x1 .. ' \\over dt}', '=', C.col(m.RED, V1), { display = true }):to_corner(m.UL)
  local v_deriv = m.Tex('{d' .. C.col(m.RED, V1) .. ' \\over dt}', '=', { display = true })
  local target = m.VGroup(law:copy(), braces[2]:copy(), braces[3]:copy(), labels[2]:copy(), labels[3]:copy())
  target[1][1]:set_opacity(0)
  target[1][2]:set_opacity(0)
  target:to_edge(m.RIGHT):shift(m.DOWN * 1.5)
  local tl, th = target[1]:get_bounds()
  v_deriv:next_to(m.vec(tl[1] + 0.46 * (th[1] - tl[1]), (tl[2] + th[2]) / 2, 0), m.LEFT)
  scene:play(m.FadeInFromDown(x_deriv),
    m.Transform(m.VGroup(law, braces[2], braces[3], labels[2], labels[3]), target),
    m.FadeOut(labels[1]), m.FadeOut(braces[1]))
  scene:play(m.ShowCreationThenDestruction(m.SurroundingRectangle(x_deriv)))
  scene:play(m.TransformFromCopy(x_deriv[3], v_deriv[1]), m.Write(v_deriv[2]))
  scene:play(m.ShowCreationThenDestruction(m.SurroundingRectangle(target[1], { color = m.BLUE_C })))
  scene:wait(8)
end
