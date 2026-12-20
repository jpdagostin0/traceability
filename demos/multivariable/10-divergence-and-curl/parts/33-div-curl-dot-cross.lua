-- DivCurlDotCross: four screens, divergence and curl over dot and cross
-- product.
--
-- Adapted from 3Blue1Brown's "Divergence and curl" (_2018/div_curl.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Dot and cross products', { source = 669 })
  scene:clear()
  local rects = m.VGroup()
  for _ = 1, 4 do rects:add(m.ScreenRectangle({ height = 2.5 })) end
  rects:arrange_in_grid({ rows = 2, buff = m.LARGE_BUFF })
  rects[3]:shift(m.DOWN * m.MED_LARGE_BUFF)
  rects[4]:shift(m.DOWN * m.MED_LARGE_BUFF)
  local titles = m.VGroup()
  for i, word in ipairs({ 'Divergence', 'Curl', 'Dot product', 'Cross product' }) do
    local title = m.TexText(word)
    title:next_to(rects[i], m.UP)
    titles:add(title)
  end
  scene:add(rects, titles)
  scene:wait(5)
end
