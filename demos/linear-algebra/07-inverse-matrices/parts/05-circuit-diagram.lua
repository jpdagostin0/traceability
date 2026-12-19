-- CircuitDiagram: voltages in a circuit as unknowns.
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

--- A resistor: a zigzag from `a` to `b` with straight leads.
local function resistor(a, b, zigs)
  a, b = m.vec(unpack(a)), m.vec(unpack(b))
  local d = b - a
  local len = math.sqrt(d[1] ^ 2 + d[2] ^ 2)
  local u = d * (1 / len)
  local n = m.vec(-u[2], u[1], 0)
  local pts = { { a[1], a[2], 0 } }
  local lead = 0.25 * len
  local body = len - 2 * lead
  zigs = zigs or 6
  local p0 = a + u * lead
  pts[#pts + 1] = { p0[1], p0[2], 0 }
  for k = 1, zigs do
    local p = p0 + u * (body * (k - 0.5) / zigs) + n * ((k % 2 == 1) and 0.2 or -0.2)
    pts[#pts + 1] = { p[1], p[2], 0 }
  end
  local p1 = b - u * lead
  pts[#pts + 1] = { p1[1], p1[2], 0 }
  pts[#pts + 1] = { b[1], b[2], 0 }
  return m.VMobject(pts, { stroke_width = 4 })
end

--- A voltage source: a circle with + and - between two leads.
local function source(p1, p2)
  local mid = (m.vec(unpack(p1)) + m.vec(unpack(p2))) * 0.5
  local circle = m.Circle({ radius = 0.5, color = m.WHITE }):move_to(mid)
  local plus = m.Tex('+'):scale(0.7):move_to(mid + m.UP * 0.22)
  local minus = m.Tex('-'):scale(0.7):move_to(mid + m.DOWN * 0.22)
  return m.VGroup(m.Line(p1, mid + m.UP * 0.5), circle, plus, minus, m.Line(mid + m.DOWN * 0.5, p2))
end

return function(scene)
  scene:section('Voltages', { source = 61 })
  scene:clear()
  scene:add(m.TexText('Voltages'):to_edge(m.UP))
  local p1, p2 = { 0, 1, 0 }, { 0, -1, 0 }
  local R = function(p, k) return { p[1] + 2 * k, p[2], 0 } end
  local src = source(p1, p2)
  local r1 = resistor(p1, R(p1, 1))
  local r2 = resistor(R(p1, 1), R(p2, 1), 8)
  local r3 = resistor(R(p1, 1), R(p1, 2))
  local l1 = m.Line(R(p1, 2), R(p2, 2))
  local l2 = m.Line(R(p2, 2), p2)
  local circuit = m.VGroup(src, r1, r2, r3, l1, l2)
  circuit:center()
  local v1 = m.Tex('v_1'):next_to(r1, m.UP)
  local v2 = m.Tex('v_2'):next_to(r2, m.RIGHT)
  local v3 = m.Tex('v_3'):next_to(r3, m.UP)
  local unknowns = m.VGroup(v1, v2, v3)
  unknowns:set_color(m.BLUE)
  scene:play(m.ShowCreation(circuit))
  scene:wait()
  scene:play(m.Write(unknowns))
  scene:wait()
end
