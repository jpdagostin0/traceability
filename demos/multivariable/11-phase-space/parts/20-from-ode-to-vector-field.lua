-- FromODEToVectorField (staging.py) and LorenzVectorField: any
-- system of ODEs is a vector field: the Lorenz equations and their flow in
-- three dimensions (an external animation in the video, drawn here as
-- Lorenz trajectories seen by a slowly turning 3D camera).
--
-- Adapted from 3Blue1Brown's "Differential equations, a tourist's guide"
-- (_2019/diffyq/part1/ of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local B = require 'parts.bodies'

local function col(c, s) return C.col(c, s) end

return function(scene)
  scene:section('Any system is a vector field', { source = 1023 })
  C.reset(scene)
  local x, y, z = col(m.GREEN, 'x'), col(m.RED, 'y'), col(m.BLUE, 'z')
  local vect = C.get_vector_symbol(x .. '(t)', y .. '(t)', z .. '(t)')
  local d_vect = C.get_vector_symbol('\\sigma\\big(' .. y .. '(t) - ' .. x .. '(t)\\big)',
    x .. '(t)\\big(\\rho - ' .. z .. '(t)\\big) - ' .. y .. '(t)', x .. '(t)' .. y .. '(t) - \\beta ' .. z .. '(t)')
  local equation = m.VGroup(m.Tex('{d \\over dt}', { display = true }):scale(1.5), vect, m.Tex('='), d_vect)
  equation:scale(0.8):arrange(m.RIGHT):to_edge(m.UP)
  local arrow = m.Vector(m.DOWN, { color = m.YELLOW }):next_to(equation, m.DOWN)
  scene:add(equation)
  scene:play(m.Create(arrow))
  scene:wait()

  -- LorenzVectorField: trajectories of the Lorenz system (sigma 10,
  -- rho 28, beta 8/3), scaled into the frame and turning slowly.
  local starts = { { 1, 1, 1 }, { -1, 2, 20 }, { 5, -3, 30 }, { -8, -8, 15 }, { 0.5, 6, 10 } }
  local colors = { m.BLUE, m.GREEN, m.YELLOW, m.RED, m.PINK }
  local paths = {}
  local T, rate = 16, 60
  for i, st in ipairs(starts) do
    local px, py, pz = st[1], st[2], st[3]
    local pts = { px, py, pz }
    local h = 1 / rate / 20
    for _ = 1, T * rate do
      for _ = 1, 20 do
        local dx, dy, dz = 10 * (py - px), px * (28 - pz) - py, px * py - 8 / 3 * pz
        px, py, pz = px + h * dx, py + h * dy, pz + h * dz
      end
      pts[#pts + 1], pts[#pts + 2], pts[#pts + 3] = px, py, pz
    end
    paths[i] = pts
  end
  local t0 = scene.time + 1
  local k = 0.11
  local view = m.always_redraw(function()
    local t = math.max(0, C.now(scene) - t0)
    local theta = math.rad(-110) + 0.1 * t
    local g = m.VGroup()
    local n = math.min(T * rate, math.floor(t * rate * 0.8))
    for i, pts in ipairs(paths) do
      local line = {}
      local from = math.max(0, n - 240)
      for j = from, n, 2 do
        local px, py = B.project(pts[3 * j + 1], pts[3 * j + 2], pts[3 * j + 3] - 25, math.rad(70), theta)
        line[#line + 1] = m.vec(px * k, py * k - 1.2, 0)
      end
      if #line >= 2 then
        g:add(m.VMobject(line, { color = colors[i], stroke_width = 2 }))
        g:add(m.Dot(line[#line], { color = colors[i], radius = 0.06 }))
      end
    end
    return g
  end)
  scene:play(m.FadeOut(arrow))
  scene:add(view)
  scene:wait(16)
end
