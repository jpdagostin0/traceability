-- Introduction: a field pointing away from the centre with flashes of its
-- flow under the title "Divergence", then a rotating field and "Curl".
--
-- Adapted from 3Blue1Brown's "Divergence and curl" (_2018/div_curl.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local D = require 'parts.div_curl'

local function title_of(word)
  local title = m.TexText(word)
  title:scale(2)
  title:to_edge(m.UP)
  title:add_background_rectangle()
  return title
end

local function stream_lines(func)
  local lines = m.StreamLines(func, {
    start_points_generator_config = { delta_x = 0.5, delta_y = 0.5, y_min = -4.5, y_max = 4.5 },
    virtual_time = 3, min_magnitude = 0, max_magnitude = 2,
  })
  return D.shuffle(lines)
end

return function(scene)
  scene:section('Divergence and curl', { source = 0 })
  scene:clear()
  -- Divergence
  local function div_func(p) return m.vec(p[1] / 3, p[2] / 3, 0) end
  local div_field = m.VectorField(div_func)
  local lines = stream_lines(div_func)
  local div_title = title_of('Divergence')
  scene:add(div_field)
  scene:add_foreground_mobjects(div_title)
  scene:play(m.ShowPassingFlash(lines, { run_time = 2, lag_ratio = 0.01, time_width = 0.3 }),
    m.FadeIn(div_title))

  -- Curl
  local function curl_func(p) return m.vec(-p[2] / 3, p[1] / 3, 0) end
  local curl_field = m.VectorField(curl_func)
  local curl_lines = stream_lines(curl_func)
  local curl_title = title_of('Curl')
  scene:add_foreground_mobjects(curl_title)
  scene:remove(curl_title)
  scene:play(m.ReplacementTransform(div_field, curl_field),
    m.ReplacementTransform(div_title, curl_title, { path_arc = math.pi / 2 }))
  scene:play(m.ShowPassingFlash(curl_lines, { run_time = 3, time_width = 0.3 }))
  scene:wait()
end
