-- HerschelDescription: mathematician, scientist, inventor; his contributions and Saturn's moons.
--
-- Adapted from 3Blue1Brown's "Why pi is in the normal distribution (beyond
-- integral tricks)" (_2023/gauss_int/supplements.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
--
-- The moon images are left out; the names stand alone. The bio from
-- HerschelMaxwellTitle stays on the left, as the two are cut together.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Mathematician, scientist, inventor', { source = 773 })
  local positions = { m.Text('Mathematician'), m.Text('Scientist'), m.Text('Inventor') }
  for _, p in ipairs(positions) do p:scale(1.5):to_edge(m.RIGHT, 1.5) end
  local last
  for _, p in ipairs(positions) do
    if last then
      scene:play(m.FadeIn(p, { shift = 0.5 * m.UP }), m.FadeOut(last, { shift = 0.5 * m.UP }))
    else
      scene:play(m.FadeIn(p, { shift = 0.5 * m.UP }))
    end
    scene:wait(0.5)
    last = p
  end
  scene:wait()
  scene:play(m.FadeOut(last))

  scene:section('Contributions', { source = 779 })
  local contributions = m.VGroup(m.Text('Chemistry'), m.Text('Astronomy'), m.Text('Photography'), m.Text('Botany'))
  contributions:scale(1.25)
  contributions:arrange(m.DOWN, m.MED_LARGE_BUFF, { aligned_edge = m.LEFT })
  contributions:move_to(3 * m.RIGHT)
  for i = 1, 4 do
    scene:add(contributions[i])
    scene:wait(0.75)
  end
  scene:play(m.LaggedStartMap(m.FadeOut, contributions, { lag_ratio = 0.5, run_time = 3 }))

  scene:section('Saturn\'s moons', { source = 783 })
  local desc = m.TexText('He named many of', '\\\\', 'Saturn\'s moons')
  desc:move_to(3.5 * m.RIGHT):to_edge(m.UP)
  local moons = m.VGroup()
  for _, n in ipairs({ 'Mimas', 'Enceladus', 'Tethys', 'Dione', 'Rhea', 'Titan', 'Iapetus' }) do
    moons:add(m.Text(n, { color = m.GREY_B }):scale(0.75))
  end
  moons:arrange(m.DOWN, m.MED_LARGE_BUFF * 0.6, { aligned_edge = m.LEFT })
  moons:next_to(desc, m.DOWN, m.MED_LARGE_BUFF)
  scene:play(m.FadeIn(desc), m.LaggedStartMap(m.FadeIn, moons, { shift = 0.5 * m.DOWN, lag_ratio = 0.5, run_time = 3 }))
  scene:wait()
end
