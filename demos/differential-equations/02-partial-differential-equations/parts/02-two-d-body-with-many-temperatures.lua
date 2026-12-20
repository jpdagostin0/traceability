-- TwoDBodyWithManyTemperatures (_2019/diffyq/part2/heat_equation.py): a
-- piece of metal, then its 400 cells revealed one by one, each with its
-- temperature read off beside it.
--
-- Adapted from 3Blue1Brown's "But what is a partial differential
-- equation? | DE2" (github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local P = require 'parts.plate'

return function(scene)
  C.start(scene, 'A plate with many temperatures', 13)
  local height = 6
  local p = P.new(m.vec(-7.11 + m.MED_LARGE_BUFF + height / 2, 0, 0), height)

  -- introduce_body
  local plate = m.Square({ side_length = height, stroke_width = 0, fill_color = m.GREY_D, fill_opacity = 1 })
  plate:move_to(p.center)
  local plate_words = m.TexText('Piece of \\\\ metal', { font_size = 96, color = m.BLACK })
  plate_words:move_to(plate)
  scene:play(m.DrawBorderThenFill(plate),
    m.Write(plate_words, { run_time = 2, rate_func = m.squish_rate_func(m.smooth, 0.5, 1) }))
  scene:wait()
  scene:remove(plate_words)

  -- show_temperature_at_all_points
  local count = m.ValueTracker(0)
  local total = P.cells * P.cells
  local body = m.always_redraw(function()
    return P.cells_up_to(p, math.floor(count:get_value() + 0.5))
  end)
  local function point()
    return P.cell_center(p, math.max(1, math.min(total, math.floor(count:get_value() + 0.5))))
  end
  local lhs = m.Tex('T = ')
  lhs:next_to(plate, m.RIGHT, m.LARGE_BUFF)
  local decimal = m.always_redraw(function()
    local d = m.Tex(string.format('%.1f^\\circ', 40 + 50 * P.temp(p, point())))
    return d:next_to(lhs, m.RIGHT, m.MED_SMALL_BUFF)
  end)
  local arrow = m.always_redraw(function()
    return m.Arrow(lhs:get_left() + m.LEFT * m.MED_SMALL_BUFF, point(), { buff = 0, color = m.YELLOW, stroke_width = 5 })
  end)
  scene:add(body, lhs, decimal, arrow)
  scene:play(m.ChangeValue(count, total, { run_time = 10, rate_func = m.linear }))
  scene:wait()
  scene:play(m.FadeOut(arrow), m.FadeOut(lhs), m.FadeOut(decimal))
end
