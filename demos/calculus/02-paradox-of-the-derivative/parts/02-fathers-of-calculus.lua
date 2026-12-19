-- FathersOfCalculus: Barrow, Newton and Leibniz discovered it; Cauchy and
-- Weierstrass made it rigorous. The portraits are out of reach here:
-- titled cards stand in for them.
--
-- Adapted from 3Blue1Brown's "The paradox of the derivative"
-- (_2017/eoc/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local NAMES = { 'Barrow', 'Newton', 'Leibniz', 'Cauchy', 'Weierstrass' }
local PICTURE_HEIGHT = 2.5

return function(scene)
  scene:section('Fathers of calculus', { source = 56 })
  scene:clear()
  local title = m.TexText('(A few) Fathers of Calculus'):to_edge(m.UP)
  scene:add(title)

  local men = m.VGroup()
  for _, name in ipairs(NAMES) do
    local card = m.Rectangle({ width = PICTURE_HEIGHT * 0.8, height = PICTURE_HEIGHT, color = m.GREY_B,
      fill_color = m.GREY_E, fill_opacity = 1, stroke_width = 2 })
    local portrait = m.TexText('(portrait)', { font_size = 24, color = m.GREY_B }):move_to(card)
    local label = m.TexText(name):scale(0.8):next_to(card, m.DOWN)
    men:add(m.VGroup(card, portrait, label))
  end
  men:arrange(m.RIGHT, m.MED_SMALL_BUFF, { aligned_edge = m.UP })
  men:shift(m.DOWN)

  local discover_brace = m.Brace(m.VGroup(men[1], men[2], men[3]), m.UP)
  local discover = discover_brace:get_text('Discovered it')
  m.VGroup(discover_brace, discover):set_color(m.BLUE)
  local rigor_brace = m.Brace(m.VGroup(men[4], men[5]), m.UP)
  local rigor = rigor_brace:get_text('Made it rigorous')
  rigor:shift(m.DOWN * 0.1)
  m.VGroup(rigor_brace, rigor):set_color(m.YELLOW)

  for i = 1, men:len() do scene:play(m.FadeIn(men[i])) end
  scene:play(m.GrowFromCenter(discover_brace), m.Write(discover, { run_time = 1 }))
  scene:play(m.GrowFromCenter(rigor_brace), m.Write(rigor, { run_time = 1 }))
  scene:wait()
end
