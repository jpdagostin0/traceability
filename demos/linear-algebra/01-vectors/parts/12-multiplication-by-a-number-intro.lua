-- MultiplicationByANumberIntro: v multiplied by 2, by one third and by
-- -1.8.
--
-- Adapted from 3Blue1Brown's "Vectors" (_2016/eola/chapter1.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Multiplication by a number', { source = 414 })
  scene:clear()
  local v = m.Tex(C.VEC('v'), { color = m.YELLOW })
  local nums = { m.Tex('2'), m.Tex('\\dfrac{1}{3}'), m.Tex('-1.8') }
  v:scale(1.5)
  for _, num in ipairs(nums) do num:scale(1.5) end

  scene:play(m.Write(v, { run_time = 1 }))
  local last
  for _, num in ipairs(nums) do
    num:next_to(v, m.LEFT)
    if last then
      scene:play(m.Transform(last, num))
    else
      scene:play(m.FadeIn(num))
      last = num
    end
    scene:wait()
  end
end
