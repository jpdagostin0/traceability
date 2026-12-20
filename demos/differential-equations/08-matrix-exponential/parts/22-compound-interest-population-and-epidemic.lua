-- CompoundInterestPopulationAndEpidemic: dollars, then people, then
-- viruses multiplying as the view zooms out (dots stand in for the person
-- and virus icons; 800 points instead of the original's 16000). CovidPlot, an
-- external clip, is not shown.
--
-- Adapted from 3Blue1Brown's "How (and why) to raise e to the power of a
-- matrix | DE6" (_2021/matrix_exp.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Interest, populations, epidemics', { source = 916 })
  scene:clear()
  -- Points in a disk of radius 2 FRAME_WIDTH, sorted outwards (jittered).
  local seed = 12345
  local function rand()
    seed = (seed * 16807) % 2147483647
    return seed / 2147483647
  end
  local points = {}
  for _ = 1, 800 do
    local x, y = 2 * rand() - 1, 2 * rand() - 1
    if x * x + y * y < 1 then
      points[#points + 1] = { x * 2 * m.FRAME_WIDTH, y * 2 * m.FRAME_WIDTH, key = math.sqrt(x * x + y * y) * 2 * m.FRAME_WIDTH + 0.5 * rand() }
    end
  end
  table.sort(points, function(a, b) return a.key < b.key end)

  local start_time = scene.time
  local mob_height = 0.25
  local sizes = { m.ValueTracker(1), m.ValueTracker(0), m.ValueTracker(0) }
  local limits = { 20, 500, #points }
  local colors = { m.GREEN, m.GREY_B, m.RED }
  local dollar = m.Tex('\\$', { color = m.GREEN })
  local crowd = m.always_redraw(function()
    local t = m.frame_time(start_time) - start_time
    local n = math.floor(math.exp(0.75 * math.max(t, 0)))
    -- The frame's height grows by 20% a second from 2 (camera zooming out).
    local zoom = m.FRAME_HEIGHT / (2 * math.exp(0.2 * math.max(t, 0)))
    local g = m.VGroup()
    for k = 1, 3 do
      local size = sizes[k]:get_value() * mob_height * zoom
      if size > 0.004 then
        for i = 1, math.min(n, limits[k]) do
          local p = points[i]
          local center = m.vec(p[1] * zoom, p[2] * zoom, 0)
          if math.abs(center[1]) < 12 and math.abs(center[2]) < 12 then
            if k == 1 then
              g:add(dollar:copy():set_height(size):move_to(center))
            else
              g:add(m.Dot(center, { radius = size / 2, color = colors[k], fill_opacity = 0.9 }))
            end
          end
        end
      end
    end
    return g
  end)
  scene:add(crowd)
  scene:wait(3)
  scene:play(m.ChangeValue(sizes[2], 1), m.ChangeValue(sizes[1], 0))
  scene:wait(4)
  scene:play(m.ChangeValue(sizes[3], 1), m.ChangeValue(sizes[2], 0))
  scene:wait(4)
  scene:remove(crowd)
end
