-- The animation plays once more and stays transformed while the board
-- scrolls up and writes the Jacobian matrix of partial derivatives (the
-- x column in green, the y column in red); then the video cuts the left
-- half back to the untransformed plane. The board has no manim source (the
-- video's handwriting): rebuilt from the video.
--
-- Adapted from 3Blue1Brown's (Grant Sanderson's) "The Jacobian determinant"
-- for Khan Academy. CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local B = require 'parts.board'
local Z = require 'parts.zoom'

local function partial(f, v)
  return '\\partial ' .. f .. ' / \\partial ' .. v
end

return function(scene)
  local st = B.ctx.zoom
  scene:section('The matrix of the zoomed-in map', { source = 204 })
  B.till(scene, 204.5)
  Z.play(st)

  scene:section('The Jacobian', { source = 220 })
  B.scroll_to(scene, 4.19, 3)
  local G, R = B.GREEN, B.RED
  local mat = B.matrix({
    { partial('f_1', 'x'), partial('f_1', 'y') },
    { partial('f_2', 'x'), partial('f_2', 'y') },
  }, { { G, R }, { G, R } }, G, { h_buff = 3.2, v_buff = 2.0 })
  mat:set_width(5.64)
  B.at(mat, 0.17, -0.95)
  local e = mat:get_mob_matrix()
  local brackets = mat:get_brackets()
  B.till(scene, 226.5)
  B.write(scene, 1, brackets[1])
  B.write(scene, 2.5, e[1][1])
  B.till(scene, 235)
  B.write(scene, 2.5, e[2][1])
  scene:section('With respect to y', { source = 241 })
  B.till(scene, 242.5)
  B.write(scene, 2.5, e[1][2])
  B.till(scene, 247.5)
  B.write(scene, 2.5, e[2][2])
  scene:section('Close off the matrix', { source = 255 })
  B.till(scene, 256)
  B.write(scene, 1, brackets[2])

  scene:section('Evaluate at a point', { source = 258 })
  B.till(scene, 263)
  Z.rewind(st)

  scene:section('Its determinant', { source = 271 })
  -- The video scrolls back to the top, down past the Jacobian and back.
  B.till(scene, 275)
  B.scroll_to(scene, 0, 2)
  B.till(scene, 279)
  B.scroll_to(scene, 4.19, 3)
  B.till(scene, 282.5)
  B.scroll_to(scene, 6.89, 1.5)
  B.ctx.jacobian = mat
end
