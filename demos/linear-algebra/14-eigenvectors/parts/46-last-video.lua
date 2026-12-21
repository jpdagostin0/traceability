-- LastVideo: a cutaway to the last chapter, change of basis.
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (_2016/eola/chapter10.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Last chapter: change of basis', { source = 897 })
  local saved = {}
  for k, mob in ipairs(scene.mobjects) do saved[k] = mob end
  scene:clear()
  local title = m.TexText('Last chapter: Change of basis')
  title:to_edge(m.UP)
  -- The video's screen shows a still of the last chapter: Jennifer (pink)
  -- wondering about the matrix [? ?; ? ?] over her skewed grid.
  local screen = m.Screen({ height = 6, color = m.BLUE, buff = 0, content = function()
    local w, h = 4 * 16 / 9 - 0.02, 3.98
    local g = m.VGroup()
    local b1, b2 = { 1, 0.5 }, { -0.5, 0.5 }
    local u = 0.55
    -- A line through p along d, clipped to the screen's box.
    local function clipped(p, d, color, width)
      local t0, t1 = -100, 100
      for k, half in ipairs({ w / 2, h / 2 }) do
        if math.abs(d[k]) < 1e-9 then
          if math.abs(p[k]) > half then return end
        else
          local a, b = (-half - p[k]) / d[k], (half - p[k]) / d[k]
          if a > b then a, b = b, a end
          t0, t1 = math.max(t0, a), math.min(t1, b)
        end
      end
      if t1 <= t0 then return end
      g:add(m.Line(m.vec(p[1] + t0 * d[1], p[2] + t0 * d[2], 0), m.vec(p[1] + t1 * d[1], p[2] + t1 * d[2], 0),
        { color = color, stroke_width = width }))
    end
    for k = -12, 12 do
      local c = k == 0 and m.WHITE or m.BLUE_D
      local sw = k == 0 and 1.5 or 1
      clipped({ k * b2[1] * u, k * b2[2] * u }, b1, c, sw)
      clipped({ k * b1[1] * u, k * b1[2] * u }, b2, c, sw)
    end
    g:add(m.Arrow(m.ORIGIN, m.vec(b1[1] * u, b1[2] * u, 0), { color = m.X_COLOR, buff = 0, stroke_width = 3, tip_length = 0.12 }))
    g:add(m.Arrow(m.ORIGIN, m.vec(b2[1] * u, b2[2] * u, 0), { color = m.Y_COLOR, buff = 0, stroke_width = 3, tip_length = 0.12 }))
    local jennifer = m.Randolph({ height = 1.2, color = m.PINK })
    jennifer:move_to(m.vec(-w / 2 + 0.75, -h / 2 + 0.7, 0))
    jennifer:look(m.UR)
    local q = m.Matrix({ { '?', '?' }, { '?', '?' } }):scale(0.28)
    local bubble = m.ThoughtBubble(q, { at = jennifer:get_top() + m.UP * 0.05 })
    g:add(jennifer, bubble)
    return g
  end })
  screen:next_to(title, m.DOWN, m.MED_SMALL_BUFF)
  scene:add(title)
  scene:play(m.Create(screen.frame), m.FadeIn(screen.content))
  scene:wait()
  -- The next part brings the eigenvector scene back when the video does.
  scene.saved_mobjects = saved
end
