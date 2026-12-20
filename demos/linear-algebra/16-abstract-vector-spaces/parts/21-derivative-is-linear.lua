-- DerivativeIsLinear: additivity and scaling for d/dx, term by term.
--
-- Adapted from 3Blue1Brown's "Abstract vector spaces"
-- (_2016/eola/chapter11.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local unpack = unpack or table.unpack

local V, W = C.vec_tex('v'), C.vec_tex('w')
local D = '\\dfrac{d}{dx}'

local function colored(parts, colors)
  local tex = m.Tex(unpack(parts))
  for i, p in ipairs(parts) do
    if colors[p] then tex[i]:set_color(colors[p]) end
  end
  return tex
end

local function point_out(scene, ...)
  local anims = {}
  for _, term in ipairs({ ... }) do
    anims[#anims + 1] = m.ApplyMethod(term, function(t) t:scale(1.2):set_color(m.RED) end)
  end
  anims[#anims + 1] = { run_time = 1, rate_func = m.there_and_back }
  scene:play(unpack(anims))
end

local function g(tex, ...)
  local out = m.VGroup()
  for _, i in ipairs({ ... }) do out:add(tex[i]) end
  return out
end

return function(scene)
  scene:section('Derivative is linear', { source = 388 })
  scene:clear()
  local title = m.TexText('Derivative is linear')
  title:to_edge(m.UP)
  scene:add(title)
  local general_colors = { [V] = m.YELLOW, [W] = m.MAROON_B, c = m.GREEN }
  local deriv_colors = { ['x^3'] = m.YELLOW, ['x^2'] = m.MAROON_B, ['4'] = m.GREEN }
  local additivity = colored({ 'L(', V, '+', W, ')', '=', 'L(', V, ')+L(', W, ')' }, general_colors)
  local scaling = colored({ 'L(', 'c', V, ')=', 'c', 'L(', V, ')' }, general_colors)
  local deriv_additivity = colored({ D, '(', 'x^3', '+', 'x^2', ')', '=', D, '(', 'x^3', ')', '+', D, '(', 'x^2', ')' },
    deriv_colors)
  local deriv_scaling = colored({ D, '(', '4', 'x^3', ')', '=', '4', D, '(', 'x^3', ')' }, deriv_colors)

  -- show_additivity
  local deriv = deriv_additivity
  local group = m.VGroup(additivity, deriv)
  group:arrange(m.DOWN, 1.5)
  scene:play(m.FadeIn(group))
  scene:wait()
  point_out(scene, g(deriv, 3, 4, 5))
  point_out(scene, g(deriv, 1, 2, 6))
  scene:wait()
  point_out(scene, g(deriv, 8, 9, 11), g(deriv, 13, 14, 16))
  point_out(scene, deriv[10], deriv[15])
  point_out(scene, deriv[12])
  scene:wait()
  scene:play(m.FadeOut(group))

  -- show_scaling
  scene:section('Scaling', { source = 400 })
  deriv = deriv_scaling
  group = m.VGroup(scaling, deriv)
  group:arrange(m.DOWN, 1.5)
  scene:play(m.FadeIn(group))
  scene:wait()
  point_out(scene, g(deriv, 3, 4))
  point_out(scene, g(deriv, 1, 2, 5))
  scene:wait()
  point_out(scene, g(deriv, 8, 9, 10, 11))
  point_out(scene, deriv[7])
  scene:wait()
end
