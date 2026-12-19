-- The car's extras from 3Blue1Brown's Car: `car:get_front_line()` (a
-- dashed line at its front, marking where it is) and `car:get_tires()`.

local shared = require 'manim.shared'
local M = shared.M

local base_car = M.Car

local function get_front_line(car)
  local right, bottom, top = car:get_right()[1], car:get_bottom()[2], car:get_top()[2]
  local h = top - bottom
  return M.DashedLine(M.vec(right, bottom - 0.5 * h, 0), M.vec(right, top + 0.5 * h, 0),
    { color = M.YELLOW, stroke_width = 2 })
end

local function get_tires(car) return car.wheels end

--- A car (see `M.Car` in creatures.lua) with `get_front_line` and
--- `get_tires` methods.
function M.Car(opts)
  local car = base_car(opts)
  car.get_front_line, car.get_tires = get_front_line, get_tires
  return car
end
