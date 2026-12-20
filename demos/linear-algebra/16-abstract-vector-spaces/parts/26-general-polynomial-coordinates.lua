-- GeneneralPolynomialCoordinates: a general polynomial: finitely many coordinates, then zeros.
--
-- Adapted from 3Blue1Brown's "Abstract vector spaces"
-- (_2016/eola/chapter11.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local unpack = unpack or table.unpack

local P = require 'parts.polynomial-space'

return function(scene)
  scene:section('Finitely many nonzero coordinates', { source = 533 })
  P.stash(scene)
  local poly = m.Tex('a_n', 'x^n', '+', 'a_{n-1}', 'x^{n-1}', '+', '\\cdots', 'a_1', 'x', '+', 'a_0')
  poly[1]:set_color(m.YELLOW)
  poly[4]:set_color(m.MAROON_B)
  poly[8]:set_color(m.RED)
  poly[11]:set_color(m.GREEN)
  poly:scale(1.3)
  local array = m.Matrix({ 'a_0', 'a_1', '\\vdots', 'a_{n-1}', 'a_n', '0', '\\vdots' })
  local entries = array:get_entries()
  entries[1]:set_color(m.GREEN)
  entries[2]:set_color(m.RED)
  entries[4]:set_color(m.MAROON_B)
  entries[5]:set_color(m.YELLOW)
  array:scale(1.2)
  local equals = m.Tex('='):scale(1.3)
  local group = m.VGroup(poly, equals, array)
  group:arrange(m.RIGHT)
  group:to_edge(m.RIGHT)

  local left = poly:get_left()
  local pre_entries = m.VGroup(poly[11]:copy(), poly[8]:copy(), poly[7]:copy(), poly[4]:copy(), poly[1]:copy(),
    m.VectorizedPoint(left), m.VectorizedPoint(left))
  scene:add(poly, equals, array:get_brackets())
  scene:wait()
  scene:play(m.Transform(pre_entries, entries:copy()))
  scene:wait()
end
