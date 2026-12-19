-- VectorsToDotsScene as a helper: many vectors drawn, one becomes the dot
-- at its tip, then all do, and the dots become the line or the plane they
-- fill (VectorsOnALine, VectorsInThePlane).
--
-- Adapted from 3Blue1Brown's "Linear combinations, span, and basis vectors"
-- (_2016/eola/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local D = {}

D.CONFIG = { num_vectors = 16, start_color = m.PINK, end_color = m.BLUE_E }

local function v_to_dot(vector)
  return m.Dot(vector:get_end(), { color = vector:get_color() })
end

--- VectorsToDotsScene.construct: `get_vectors()` makes the vectors and
--- `play_final_animation(scene, vectors, rate_functions)` ends it.
function D.construct(scene, get_vectors, play_final_animation)
  scene:lock_in_faded_grid()
  local vectors = get_vectors()
  local n = #vectors
  for i, v in ipairs(vectors) do
    v:set_color(m.interpolate_color(D.CONFIG.start_color, D.CONFIG.end_color, n > 1 and (i - 1) / (n - 1) or 0))
  end
  -- Python 2's vectors[3*len(vectors)/4].
  local prototype = vectors[math.floor(3 * n / 4) + 1]

  local vector_group = m.VGroup(unpack(vectors))
  scene:play(m.ShowCreation(vector_group, { run_time = 3 }))
  table.sort(vectors, function(a, b) return a:get_length() < b:get_length() end)
  scene:remove(vector_group)
  scene:add(unpack(vectors))
  scene:wait()
  for k = #vectors, 1, -1 do
    if vectors[k] == prototype then table.remove(vectors, k) end
  end
  local fades = {}
  for i, v in ipairs(vectors) do fades[i] = m.FadeOut(v) end
  scene:play(unpack(fades))
  scene:add(prototype)
  scene:wait()
  scene:play(m.Transform(prototype, v_to_dot(prototype)))
  scene:wait()
  local fade_ins = {}
  for i, v in ipairs(vectors) do fade_ins[i] = m.FadeIn(v) end
  scene:play(unpack(fade_ins))
  local rate_functions = {}
  for x = 1, #vectors do
    rate_functions[x] = m.squish_rate_func(m.smooth, (x - 1) / (#vectors + 2), 1)
  end
  local anims = {}
  for i, v in ipairs(vectors) do
    anims[i] = m.Transform(v, v_to_dot(v), { rate_func = rate_functions[i], run_time = 2 })
  end
  scene:play(unpack(anims))
  scene:wait()
  scene:remove(prototype)
  play_final_animation(scene, vectors, rate_functions)
  scene:wait()
end

--- VectorsOnALine: 16 vectors along (1.5, 1) from -4 to 4 times it. The
--- dots join into the line through them (end to end; manim's line runs
--- from the shortest vector's tip to the longest's).
function D.on_a_line(scene)
  D.construct(scene, function()
    local vectors = {}
    local n = D.CONFIG.num_vectors
    for i = 0, n - 1 do
      local a = -m.FRAME_Y_RADIUS + 2 * m.FRAME_Y_RADIUS * i / (n - 1)
      vectors[#vectors + 1] = m.Vector({ 1.5 * a, a })
    end
    return vectors
  end, function(s, vectors, rate_functions)
    local far = m.vec(1.5, 1, 0) * m.FRAME_Y_RADIUS
    local anims = {}
    for i, v in ipairs(vectors) do
      anims[i] = m.Transform(v, m.Line(-far, far, { color = v:get_color() }),
        { rate_func = rate_functions[i], run_time = 2 })
    end
    s:play(unpack(anims))
  end)
end

--- VectorsInThePlane: a vector to every half-integer point; the dots turn
--- into the lines of a NumberPlane.
function D.in_the_plane(scene)
  D.construct(scene, function()
    local vectors = {}
    local xr, yr = math.floor(m.FRAME_X_RADIUS), math.floor(m.FRAME_Y_RADIUS)
    for x = -xr - 0.5, xr - 0.5 do
      for y = -yr - 0.5, yr - 0.5 do
        vectors[#vectors + 1] = m.Vector({ x, y })
      end
    end
    return vectors
  end, function(s, vectors, rate_functions)
    local anims = { m.ShowCreation(m.NumberPlane()) }
    for i, v in ipairs(vectors) do
      local c = v:get_center()
      local pair = m.VGroup(
        m.Line({ m.FRAME_X_RADIUS, c[2], 0 }, { -m.FRAME_X_RADIUS, c[2], 0 }, { stroke_width = 0.5, color = m.BLUE_E }),
        m.Line({ c[1], m.FRAME_Y_RADIUS, 0 }, { c[1], -m.FRAME_Y_RADIUS, 0 }, { stroke_width = 0.5, color = m.BLUE_E })
      )
      anims[#anims + 1] = m.Transform(v, pair, { rate_func = rate_functions[i] })
    end
    s:play(unpack(anims))
    s:remove(unpack(vectors))
    s:wait()
  end)
end

return D
