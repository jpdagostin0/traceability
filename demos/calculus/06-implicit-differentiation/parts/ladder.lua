-- RelatedRatesExample's ladder against a wall (a ThreeDScene in the
-- original, seen face on), shared by its part and LightweightLadderScene
-- in CompareLadderAndCircle. The ladder's fall and reset move the brace,
-- the x and y lines and their labels with it in one update, computed from
-- the ladder's own state.
--
-- Adapted from 3Blue1Brown's "Implicit differentiation, what's going on
-- here?" (_2017/eoc/chapter6.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local atan2, atan, sqrt, PI = math.atan2, math.atan, math.sqrt, math.pi

local L = {}

L.CONFIG = {
  start_x = 3.0,
  start_y = 4.0,
  wall_dimensions = { 0.3, 5, 5 },
  wall_color = m.color_gradient({ m.GREY_BROWN, m.BLACK }, 4)[2],
  wall_center = m.LEFT * 1.5 + m.UP * 0.5,
}

function L.new(opts)
  local st = {}
  for k, v in pairs(L.CONFIG) do st[k] = v end
  for k, v in pairs(opts or {}) do st[k] = v end
  return st
end

local function rotate_vector(v, angle)
  local c, s = math.cos(angle), math.sin(angle)
  return m.vec(v[1] * c - v[2] * s, v[1] * s + v[2] * c, 0)
end

--- The Ladder VMobject: two rails `height` long, `width` apart, with
--- `n_rungs` rungs, centred. `[1]` the left rail, `[2]` the right one.
function L.Ladder(opts)
  opts = opts or {}
  local height, width, n_rungs = opts.height or 4, opts.width or 1, opts.n_rungs or 7
  local left_line = m.Line(m.ORIGIN, m.UP * height):shift(m.LEFT * (width / 2))
  local right_line = m.Line(m.ORIGIN, m.UP * height):shift(m.RIGHT * (width / 2))
  local ladder = m.VGroup(left_line, right_line)
  local n = 2 * n_rungs
  for k = 1, n - 1, 2 do
    local a = k / n
    ladder:add(m.Line(left_line:point_from_proportion(a), right_line:point_from_proportion(a)))
  end
  ladder:center()
  return ladder
end

function L.get_ladder_length(st) return sqrt(st.start_x ^ 2 + st.start_y ^ 2) end

--- The ladder's lean from the vertical (from `ladder`'s corners).
function L.get_ladder_angle(st, ladder)
  if ladder then
    local c1, c2 = ladder:get_corner(m.UR), ladder:get_corner(m.DL)
    local v = c1 - c2
    return PI / 2 - atan2(v[2], v[1])
  end
  return atan(st.start_x / st.start_y)
end

function L.get_ladder_brace(st, ladder)
  local vect = rotate_vector(m.LEFT, -L.get_ladder_angle(st, ladder))
  local brace = m.Brace(ladder, vect)
  -- The label sits at the brace's tip (use_next_to = False).
  local length_label = m.Tex(string.format('%dm', math.floor(L.get_ladder_length(st))))
  local tip = brace:point_from_proportion(0.5)
  length_label:move_to(tip + vect * (m.SMALL_BUFF + length_label:get_width() / 2))
  brace = m.VGroup(brace, length_label)
  brace.length_label = length_label
  return brace
end

function L.get_x_and_y_lines(ladder)
  local bottom_point, top_point = ladder[2]:get_start(), ladder[2]:get_end()
  local interim_point = m.vec(top_point[1], bottom_point[2], 0) + m.DOWN * m.SMALL_BUFF
  local y_line = m.Line(top_point, interim_point, { color = m.RED })
  local x_line = m.Line(bottom_point, interim_point, { color = m.GREEN })
  return m.VGroup(x_line, y_line)
end

function L.get_x_and_y_labels(x_and_y_lines)
  local x_line, y_line = x_and_y_lines[1], x_and_y_lines[2]
  local x_label = m.Tex('x(t)', { color = m.GREEN })
  x_label:next_to(x_line, m.DOWN, m.SMALL_BUFF)
  local y_label = m.Tex('y(t)', { color = m.RED })
  y_label:next_to(y_line, m.LEFT, m.SMALL_BUFF)
  return m.VGroup(x_label, y_label)
end

--- Points of `a` and `b` mixed by `t` into `mob` (same family shapes).
local function lerp_into(mob, a, b, t)
  local leaves, la, lb = mob:family_leaves(), a:family_leaves(), b:family_leaves()
  for i, leaf in ipairs(leaves) do
    local pa, pb = la[i].points, lb[i].points
    local pts = {}
    for k = 1, #pa do pts[k] = pa[k] + (pb[k] - pa[k]) * t end
    leaf.points = pts
  end
  return mob
end

function L.introduce_ladder(scene, st)
  local ladder = L.Ladder({ height = L.get_ladder_length(st) })
  local wall = m.Prism({ dimensions = st.wall_dimensions, fill_color = st.wall_color, fill_opacity = 1 })
  wall:rotate(PI / 12, { axis = m.UP })
  wall:sort_faces_back_to_front()
  wall:shift(st.wall_center)
  -- The 2017 3D camera sorted by depth: the ladder, leaning in front of the
  -- wall, drew over it.
  wall:set_z_index(-1)

  local target = ladder:copy()
  local fallen = ladder:copy()
  target:rotate(L.get_ladder_angle(st), { axis = m.LEFT })
  fallen:rotate(PI / 2, { axis = m.LEFT })
  for _, copy in ipairs({ target, fallen }) do
    copy:rotate(-5 * PI / 12, { axis = m.UP })
    copy:next_to(wall, m.LEFT, 0, m.DOWN)
    copy:shift(m.RIGHT * 0.8)
  end
  st.ladder, st.wall, st.target, st.fallen = ladder, wall, target, fallen
  return ladder, wall
end

--- The ladder, brace, lines (and labels, with `opts.labels`) moving from
--- where they are to `to`: one update, `opts.rate_func` and `run_time`,
--- played with `opts.added_anims`.
local function move_ladder(scene, st, to, opts)
  local group = m.VGroup(st.ladder, st.ladder_brace, st.x_and_y_lines)
  if opts.labels then group:add(st.x_and_y_labels) end
  local from = st.ladder:copy()
  local anims = {
    m.UpdateFromAlphaFunc(group, function(g, t)
      lerp_into(g[1], from, to, t)
      g[2]:become(L.get_ladder_brace(st, g[1]))
      g[3]:become(L.get_x_and_y_lines(g[1]))
      if g[4] then g[4]:become(L.get_x_and_y_labels(g[3])) end
    end, { rate_func = opts.rate_func, run_time = opts.run_time }),
  }
  for _, a in ipairs(opts.added_anims or {}) do anims[#anims + 1] = a end
  scene:play(unpack(anims))
end

function L.let_ladder_fall(scene, st, opts)
  opts = opts or {}
  opts.run_time = opts.run_time or st.start_y
  opts.rate_func = opts.rate_func or m.linear
  move_ladder(scene, st, st.fallen, opts)
end

function L.reset_ladder(scene, st, opts)
  opts = opts or {}
  opts.run_time = opts.run_time or 2
  opts.rate_func = opts.rate_func or m.smooth
  move_ladder(scene, st, st.target, opts)
end

function L.measure_ladder(scene, st)
  local ladder = st.ladder
  local ladder_brace = L.get_ladder_brace(st, ladder)
  local x_and_y_lines = L.get_x_and_y_lines(ladder)
  local x_line, y_line = x_and_y_lines[1], x_and_y_lines[2]

  local y_label = m.Tex(string.format('%dm', st.start_y), { color = m.RED })
  y_label:next_to(y_line, m.LEFT, m.SMALL_BUFF)
  local x_label = m.Tex(string.format('%dm', st.start_x), { color = m.GREEN })
  x_label:next_to(x_line, m.UP)

  scene:play(m.Write(ladder_brace))
  scene:wait()
  scene:play(m.ShowCreation(y_line), m.Write(y_label))
  scene:wait()
  scene:play(m.ShowCreation(x_line), m.Write(x_label))
  scene:wait(2)
  scene:play(m.FadeOut(x_label), m.FadeOut(y_label))

  st.ladder_brace = ladder_brace
  st.x_and_y_lines = x_and_y_lines
  st.numerical_x_and_y_labels = m.VGroup(x_label, y_label)
end

return L
