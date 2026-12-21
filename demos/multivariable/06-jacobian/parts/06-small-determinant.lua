-- The video cuts the left half to the same animation around (0, 1)
-- (SmallJacobianDeterminant), and the board's evaluation is redone there:
-- x = 0 makes cos(x) = 1, so the determinant is 1 - (0.54) = 0.46. The
-- board has no manim source (the video's handwriting): rebuilt from the
-- video.
--
-- Adapted from 3Blue1Brown's (Grant Sanderson's) "The Jacobian determinant"
-- for Khan Academy. CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local B = require 'parts.board'
local Z = require 'parts.zoom'

return function(scene)
  local G, W = B.GREEN, B.WHITE
  scene:section('Zoom in at (0, 1) instead', { source = 427 })
  B.till(scene, 428.5)
  B.ctx.small_zoom = Z.setup(scene, m.UP)

  local x0 = B.tex('x = 0', W)
  x0:set_height(0.3)
  x0:move_to(B.ctx.xy[1], m.LEFT)
  B.hud(x0)
  B.till(scene, 435.5)
  B.erase(scene, B.ctx.xy[1])
  B.write(scene, 1.5, x0)
  scene:section('Y still equals 1', { source = 437.2 })

  scene:section('cos(0) is exactly 1', { source = 439 })
  local one = B.tex('= 1', G)
  one:set_height(0.3)
  one:move_to(B.ctx.cx, m.LEFT)
  B.hud(one)
  B.till(scene, 442)
  B.erase(scene, B.ctx.cx)
  B.till(scene, 447.5)
  B.write(scene, 1.5, one)

  scene:section('The product is about 0.54', { source = 452 })
  local minus = B.ctx.minus
  local new = m.Tex('1 -', '(0.54)', { color = W, font_size = 72 })
  new:set_height(0.62)
  new:shift(minus[1]:get_center() - new[1]:get_center())
  B.hud(new[2])
  B.till(scene, 456.5)
  B.erase(scene, minus[2])
  B.till(scene, 459.5)
  B.write(scene, 2, new[2])

  scene:section('1 - 0.54 = 0.46', { source = 462 })
  local value = B.tex('0.46', W)
  value:set_height(0.42)
  value:move_to(B.ctx.value, m.LEFT)
  B.hud(value)
  B.till(scene, 466)
  B.erase(scene, B.ctx.value, B.ctx.box)
  B.till(scene, 468.5)
  B.write(scene, 2.5, value)

  scene:section('Less than 1: areas get squished', { source = 474 })
end
