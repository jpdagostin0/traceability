-- XSquaredForNegativeInput (full transformation): x^2 on inputs from -4
-- to 4; the negative inputs land on top of the positive ones.
--
-- Adapted from 3Blue1Brown's "The other way to visualize derivatives"
-- (_2018/alt_calc.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local NT = require 'parts.numberline'
local X = require 'parts.x-squared'

local N = {}

N.CONFIG = {
  input_line_config = { x_min = -4, x_max = 4 },
  input_line_zero_point = m.UP * 0.5,
  default_mapping_animation_config = { path_arc = 30 * math.pi / 180 },
  zoomed_display_width = 4,
}

function N.show_full_transformation(s)
  local scene = s.scene
  local sample_dots = NT.get_sample_dots(s, { x_min = -4.005, delta_x = 0.05, dot_radius = 0.05 })
  sample_dots:set_fill(nil, 0.8)
  scene:play(m.LaggedStartMap(m.DrawBorderThenFill, sample_dots, { run_time = 2 }))
  local n = #sample_dots.submobjects
  local half = {}
  for i = math.floor(n / 2) + 1, 2, -1 do half[#half + 1] = sample_dots[i] end
  local anims = {}
  for _, dot in ipairs(half) do
    anims[#anims + 1] = m.ApplyMethod(dot, function(d) d:scale(2):shift(m.UP * m.SMALL_BUFF):set_color(m.PINK) end,
      { rate_func = m.there_and_back })
  end
  anims[#anims + 1] = { lag_ratio = 0.05, run_time = 2 }
  scene:play(m.LaggedStart(unpack(anims)))
  NT.add_sample_dot_ghosts(s, sample_dots)
  NT.apply_function(s, X.func, { sample_dots = sample_dots })
  scene:wait()
end

--- The scene with this CONFIG, before anything is shown.
function N.setup(scene)
  local s = X.setup(scene, N.CONFIG)
  X.add_title(s)
  return s
end

setmetatable(N, { __call = function(_, scene)
  scene:section('Negative inputs', { source = 295 })
  local s = N.setup(scene)
  N.show_full_transformation(s)
end })

return N
