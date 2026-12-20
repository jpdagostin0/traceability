-- ThreeExplanations (derivative_supplements.py): why L{f'(t)} = sF(s) - f(0)?
-- Three explanations: elementary but limited (start with e^{at}), general
-- but opaque (integration by parts), the favourite but theoretical (the
-- derivative of the inverse Laplace transform).
--
-- Adapted from 3Blue1Brown's "Why Laplace transforms are so useful"
-- (_2025/laplace/derivative_supplements.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'Three explanations', 1074)
  local title = C.tex("\\text{Why } \\mathcal{L}\\big\\{f'(@t)\\big\\} = @s F(@s) - f(0)"):to_edge(m.UP)
  local underline = m.Line(title:get_corner(m.DL), title:get_corner(m.DR), { stroke_width = 2 }):shift(m.DOWN * 0.1)
  local nums = m.VGroup()
  for n = 1, 3 do nums:add(m.Text(n .. ')'):scale(1.25)) end
  nums:arrange(m.DOWN, 1.25, { aligned_edge = m.LEFT })
  nums:next_to(title, m.DOWN, 1.25):to_edge(m.LEFT, 1.0)
  local descriptors = m.VGroup(m.Text('[Elementary, but limited]', { color = m.GREY_B }),
    m.Text('[General, but opaque]', { color = m.GREY_B }), m.Text('[My favorite, but theoretical]', { color = m.GREY_B }))
  local explanations = m.VGroup(C.tex('\\text{Start with } e^{a@t}'), m.Tex('\\text{Integration by parts}'),
    C.tex('\\frac{d}{d@t} \\Big(\\text{Inverse Laplace Transform}\\Big)', { display = true }))
  for i = 1, 3 do
    descriptors[i]:next_to(nums[i], m.RIGHT, 0.5)
    explanations[i]:next_to(nums[i], m.RIGHT, 0.5)
  end
  explanations[1]:shift(m.UP * 0.1)

  scene:add(title)
  scene:play(m.Create(underline))
  scene:wait()
  scene:play(m.LaggedStartMap(m.FadeIn, nums, { shift = m.UP, lag_ratio = 0.25 }))
  scene:wait()
  for i = 1, 3 do
    scene:play(m.FadeIn(descriptors[i], { lag_ratio = 0.2 }))
    scene:wait(3.2)
  end
  scene:section('Explanation one: try it on e^{at}', { source = 1090 })
  for i = 1, 3 do
    local anims = { m.FadeOut(descriptors[i], { shift = m.UP * 0.5 }), m.FadeIn(explanations[i], { shift = m.UP * 0.5 }) }
    for j = 1, i - 1 do
      anims[#anims + 1] = nums[j]:animate():set_opacity(0.25)
      anims[#anims + 1] = explanations[j]:animate():set_opacity(0.25)
    end
    scene:play(unpack(anims))
    scene:wait(0.5)
  end
  scene:play(m.FadeOut(m.VGroup(title, underline, nums, explanations), { shift = m.LEFT }), { run_time = 1 })
end
