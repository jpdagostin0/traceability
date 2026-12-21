-- AskIfThatsBetter: its "Is that better?" bubble plays over MeanProductExample
-- in the video (parts/13). Here the video holds OutlineThreeFacts' third fact
-- under the number line with "Quick to re-derive" (added in editing), then
-- brings back the whole outline.
--
-- Adapted from 3Blue1Brown's "A quick trick for computing eigenvalues"
-- (_2021/quick_eigen.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene, ctx)
  scene:section('Is that better?', { source = 270 })
  local o = ctx.otf
  local words = m.Text('Quick to re-derive')
  words:next_to(o.rect, m.UP, m.SMALL_BUFF)
  scene:wait()
  scene:play(m.FadeIn(words, { shift = 0.25 * m.UP }))
  scene:wait(3.5)
  local fades = { m.FadeOut(o.full_rect), m.FadeOut(words) }
  for _, mob in ipairs(ctx.mpe_top) do fades[#fades + 1] = m.FadeOut(mob) end
  scene:play(unpack(fades))
  scene:wait(7.8)
end
