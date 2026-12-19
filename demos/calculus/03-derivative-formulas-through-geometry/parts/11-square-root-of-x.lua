-- SquareRootOfX: the challenge. A square of area x has side sqrt(x);
-- growing its area by dx grows each side by d sqrt(x).
--
-- Adapted from 3Blue1Brown's "Derivative formulas through geometry"
-- (_2017/eoc/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local CONFIG = {
  square_color_kwargs = { stroke_color = m.WHITE, stroke_width = 1, fill_color = m.BLUE_E, fill_opacity = 1 },
  bigger_square_color_kwargs = { stroke_color = m.WHITE, stroke_width = 1, fill_color = m.YELLOW, fill_opacity = 0.7 },
  square_corner = m.LEFT * 6 + m.UP * 3,
  square_width = 3,
  d_sqrt_x = 0.3,
}

local function square(side, kwargs)
  local o = { side_length = side }
  for k, v in pairs(kwargs) do o[k] = v end
  return m.Square(o)
end

return function(scene)
  scene:section('The square root of x', { source = 743 })
  scene:clear()
  local c = CONFIG
  -- add_title
  local title = m.Tex('f(x) = \\sqrt{x}')
  title:next_to(m.ORIGIN, m.RIGHT)
  title:to_edge(m.UP)
  scene:add(title)

  -- introduce_square
  local sq = square(c.square_width, c.square_color_kwargs)
  sq:move_to(c.square_corner, m.UL)
  local area_label = m.TexText('Area $ = x$'):move_to(sq)
  local braces = m.VGroup()
  for _, vect in ipairs({ m.DOWN, m.RIGHT }) do
    local brace = m.Brace(sq, vect)
    braces:add(m.VGroup(brace, m.TexText('$\\sqrt{x}$'):next_to(brace, vect, m.SMALL_BUFF)))
  end
  local bottom_brace, right_brace = braces[1], braces[2]
  scene:play(m.DrawBorderThenFill(sq), m.Write(area_label))
  scene:play(m.FadeIn(bottom_brace), m.FadeIn(right_brace))
  scene:wait()

  -- nudge_square
  local bigger_square = square(c.square_width + c.d_sqrt_x, c.bigger_square_color_kwargs)
  bigger_square:move_to(c.square_corner, m.UL)
  local square_copy = sq:copy()
  local lines = m.VGroup()
  for _, cv in ipairs({ { m.DL, m.RIGHT }, { m.UR, m.DOWN } }) do
    for _, s in ipairs({ sq, bigger_square }) do
      lines:add(m.DashedLine(m.ORIGIN, cv[2] * (c.square_width + m.MED_LARGE_BUFF), { color = m.WHITE, stroke_width = 3 })
        :shift(s:get_corner(cv[1])))
    end
  end
  local little_braces = m.VGroup()
  for _, pv in ipairs({ { m.VGroup(lines[1], lines[2]), m.RIGHT }, { m.VGroup(lines[3], lines[4]), m.DOWN } }) do
    local brace = m.Brace(pv[1], pv[2])
    local tex = m.TexText('$d\\sqrt{x}$'):scale(0.8):next_to(brace, pv[2], m.SMALL_BUFF)
    little_braces:add(m.VGroup(brace, tex))
  end
  local area_increase = m.TexText('$dx$ = New area')
  area_increase:set_color(m.YELLOW)
  area_increase:next_to(sq, m.RIGHT, 4)
  local question = m.Tex('\\frac{d\\sqrt{x}}{dx} = ???')
  question:next_to(area_increase, m.DOWN, m.LARGE_BUFF, m.LEFT)
  scene:add(square_copy, sq, area_label)
  scene:play(m.Transform(square_copy, bigger_square),
    bottom_brace:animate():next_to(bigger_square, m.DOWN, m.SMALL_BUFF, m.LEFT),
    right_brace:animate():next_to(bigger_square, m.RIGHT, m.SMALL_BUFF, m.UP))
  scene:play(m.Write(area_increase))
  local anims = {}
  for _, l in ipairs(lines.submobjects) do anims[#anims + 1] = m.Create(l) end
  for _, b in ipairs(little_braces.submobjects) do anims[#anims + 1] = m.FadeIn(b) end
  scene:play(unpack(anims))
  scene:play(m.Write(question))
  scene:wait()
end
