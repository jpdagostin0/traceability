-- TalkThroughXSquaredExample's setup and methods, shared by the x squared
-- scenes (ZoomInOnXSquared*, XSquaredForNegativeInput): f(x) = x^2 from
-- inputs 0 to 5 onto outputs 0 to 25, whole numbers first, then dots.
--
-- Adapted from 3Blue1Brown's "The other way to visualize derivatives"
-- (_2018/alt_calc.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local NT = require 'parts.numberline'

local X = {}

X.CONFIG = {
  number_line_config = { x_min = 0, x_max = 5, unit_size = 1.25 },
  output_line_config = { x_max = 25 },
  default_delta_x = 0.2,
}

function X.func(x) return x * x end

--- The scene set up with TalkThroughXSquaredExample's CONFIG and `extra`.
function X.setup(scene, extra)
  local cfg = NT.merge(X.CONFIG, {})
  for k, v in pairs(extra or {}) do
    if type(v) == 'table' and type(cfg[k]) == 'table' and k:find('config$') then
      cfg[k] = NT.merge(cfg[k], v)
    else
      cfg[k] = v
    end
  end
  local s = NT.setup(scene, cfg)
  s.func = X.func
  return s
end

function X.add_title(s)
  local title = m.TexText('$f(x) = x^2$')
  title:to_edge(m.UP, m.MED_SMALL_BUFF)
  s.scene:add(title)
  s.title = title
end

--- Whole numbers 1 to 5 carried to their squares, then dots every 0.2.
function X.show_specific_points_mapping(s)
  local scene = s.scene
  local int_dots = NT.get_sample_dots(s, { x_min = 1, x_max = 6, delta_x = 1 })
  local int_dot_ghosts = int_dots:copy():fade(0.5)
  local int_arrows = m.VGroup()
  for x = 1, 5 do
    int_arrows:add(m.Arrow(NT.get_input_point(s, x), NT.get_output_point(s, X.func(x)),
      { buff = m.MED_SMALL_BUFF, stroke_width = 3 }))
  end
  local point_func = NT.number_func_to_point_func(s, X.func)
  local numbers = s.input_line.numbers
  numbers:next_to(s.input_line, m.UP, m.SMALL_BUFF)
  s.titles[1]:next_to(numbers, m.UP, m.MED_SMALL_BUFF, m.LEFT)

  for i = 1, 5 do
    local dot, ghost, arrow = int_dots[i], int_dot_ghosts[i], int_arrows[i]
    arrow:set_color(dot:get_color())
    scene:play(m.DrawBorderThenFill(dot, { run_time = 1 }))
    scene:add(ghost)
    scene:play(m.GrowArrow(arrow), dot:animate():move_to(point_func(dot:get_center())))
  end
  scene:wait()

  local sample_dots = NT.get_sample_dots(s)
  local sample_dot_ghosts = sample_dots:copy():fade(0.5)
  scene:play(m.LaggedStartMap(m.DrawBorderThenFill, sample_dots, { run_time = 2 }),
    m.LaggedStartMap(m.FadeOut, int_arrows, { run_time = 2 }))
  scene:remove(int_dot_ghosts)
  scene:add(sample_dot_ghosts, sample_dots)
  NT.apply_function(s, X.func, { sample_dots = sample_dots })
  scene:remove(int_dots)
  scene:wait()
  s.sample_dots = sample_dots
  s.sample_dot_ghosts = sample_dot_ghosts
end

--- ZoomInOnXSquaredNearOne.setup: the scene after the mapping above.
function X.setup_after_mapping(scene, extra)
  local s = X.setup(scene, extra)
  scene:force_skipping()
  X.add_title(s)
  X.show_specific_points_mapping(s)
  scene:revert_to_original_skipping_status()
  return s
end

--- The colour of the middle sample dot.
function X.middle_color(s)
  local n = #s.sample_dots.submobjects
  return s.sample_dots[math.floor(n / 2) + 1]:get_color()
end

--- "Zoomed view \\ near ..." under the zoomed display.
function X.zoom_words(s, tex)
  local words = m.TexText(tex)
  words:next_to(s.display, m.DOWN)
  -- Our text runs wider than manim's: keep it in the frame.
  words:shift_onto_screen()
  return words
end

return X
