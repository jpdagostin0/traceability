-- ThreeStepPlan: the plan: the area, where e^{-x^2} comes from, the CLT.
--
-- Adapted from 3Blue1Brown's "Why pi is in the normal distribution (beyond
-- integral tricks)" (_2023/gauss_int/supplements.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

--- `source`: the video reuses this scene later (scene.lua plays it twice).
return function(scene, source)
  C.start(scene, 'A three-step plan', source or 179)
  local kw = { font_size = 36, color = m.GREY_A }
  local contents = {
    { 'Explain why the area under', '\\\\', '$e^{-x^2}$ is $\\sqrt{\\pi}$' },
    { 'Explain where $e^{-x^2}$ comes from', '\\\\', 'in the first place' },
    { 'Connect it all to the', '\\\\', 'Central Limit Theorem' },
  }
  local steps, step_contents, rects = m.VGroup(), {}, {}
  for n = 1, 3 do
    local title = m.Text('Step ' .. n, { font_size = 48 })
    local args = { unpack(contents[n]) }
    args[#args + 1] = kw
    local content = m.TexText(unpack(args))
    content:next_to(title, m.DOWN, m.MED_SMALL_BUFF, m.LEFT)
    step_contents[n] = content
    steps:add(m.VGroup(title, content))
  end
  steps:arrange(m.DOWN, 0.75, { aligned_edge = m.LEFT })
  steps:to_corner(m.UL)
  for n = 1, 3 do
    rects[n] = m.SurroundingRectangle(step_contents[n], { fill_color = m.GREY_E, fill_opacity = 1, color = m.RED,
      stroke_width = 1, stroke_opacity = 0.5 })
  end
  for n = 1, 3 do scene:add(steps[n][1]) end
  for n = 1, 3 do scene:add(rects[n]) end
  scene:wait()
  for n = 1, 3 do
    scene:add(step_contents[n], rects[n])
    scene:play(m.ApplyMethod(rects[n], function(r) r:stretch(0, 1, { about_edge = m.RIGHT }):set_stroke(nil, nil, 0) end))
    scene:remove(rects[n])
    scene:wait()
  end
  -- Step by step: one at full size, the others smaller and faded.
  for n = 1, 3 do steps[n]:save_state() end
  for n = 1, 3 do
    local anims = { m.Restore(steps[n]) }
    for k = 1, 3 do
      if k ~= n then
        anims[#anims + 1] = m.ApplyMethod(steps[k], function(s)
          s:restore():scale(0.75, { about_edge = m.LEFT }):set_opacity(0.5)
        end)
      end
    end
    scene:play(unpack(anims))
    scene:wait()
  end
end
