-- The side-by-side shot of SomeKindOfConnection,
-- TwoDOneDTransformationSeparateSpace and WhatTheVectorWantsToBe: the plane
-- on the left, the number line on the right, a grey wall between, the 1x2
-- matrix [v_x v_y] above the line and the vector (v_x, v_y) in the plane.
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local S = {}

--- Builds the shot for `v_coords`, a plane of `x_radius` by `y_radius`;
--- `squish_order` 'yx' (SomeKindOfConnection) or 'xy' adds the squished
--- basis vectors in that order.
function S.build(v_coords, x_radius, y_radius, squish_order)
  local width = C.FRAME_X_RADIUS - 1
  local function new_plane()
    return m.NumberPlane({ x_range = { -x_radius, x_radius, 1 }, y_range = { -y_radius, y_radius, 1 } })
  end
  local plane, squish = new_plane(), new_plane()
  local i_hat = m.Vector({ 1, 0 }, { color = m.X_COLOR })
  local j_hat = m.Vector({ 0, 1 }, { color = m.Y_COLOR })
  local vect = m.Vector(v_coords, { color = m.YELLOW })
  local all = m.VGroup(plane, vect, i_hat, j_hat)
  all:set_width(C.FRAME_X_RADIUS)
  all:to_edge(m.LEFT, 0)

  squish:apply_function(function(p)
    p = m.tovec(p)
    return m.RIGHT * (4 * p[1] + p[2])
  end)
  local sx = m.Vector(m.RIGHT * v_coords[1], { color = m.X_COLOR })
  local sy = m.Vector(m.RIGHT * v_coords[2], { color = m.Y_COLOR })
  local squish_group = squish_order == 'yx' and m.VGroup(squish, sy, sx) or m.VGroup(squish, sx, sy)
  squish_group:scale(width / m.FRAME_WIDTH, { about_point = m.ORIGIN })
  local plane_group = squish_order == 'yx' and m.VGroup(plane, j_hat, i_hat) or m.VGroup(plane, i_hat, j_hat)

  local number_line = m.NumberLine({ x_range = { -7, 7, 1 }, length = width, color = m.BLUE })
  number_line:to_edge(m.RIGHT)
  squish_group:move_to(number_line)
  local numbers = number_line:add_numbers({ -6, -4, -2, 0, 2, 4, 6 }, { font_size = 36 })
  number_line:remove(numbers)
  local v_line = m.Line(m.UP, m.DOWN):scale(C.FRAME_Y_RADIUS * 2)
  v_line:set_color(m.GREY)
  v_line:set_stroke({ width = 10 })

  local matrix = m.Matrix({ v_coords })
  matrix:set_column_colors(m.X_COLOR, m.Y_COLOR)
  matrix:next_to(number_line, m.UP, m.LARGE_BUFF)
  local coords = m.Matrix(v_coords)
  coords:set_column_colors(m.YELLOW)
  coords:scale(0.75)
  coords:next_to(vect:get_end(), m.RIGHT)
  for _, array in ipairs({ matrix, coords }) do array:add_background_rectangle() end
  return { width = width, plane = plane_group, squish = squish_group, vect = vect, number_line = number_line,
    numbers = numbers, v_line = v_line, matrix = matrix, coords = coords }
end

--- The plane presses onto the line: through a smaller copy over the line,
--- then the squished plane (one second each).
function S.squish(scene, s, extra)
  local mover = s.plane:copy()
  local interim = s.plane:copy():scale(0.8):move_to(s.number_line)
  for _, target in ipairs({ interim, s.squish }) do
    scene:play(m.Transform(mover, target), { run_time = 1 })
  end
  return mover
end

return S
