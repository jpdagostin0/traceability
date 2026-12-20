-- SetOfInitialConditions: each initial position x0 and velocity v0 gives
-- its own solution: a row of springs released from different offsets, then
-- a grid of them with different starting velocities, and their graphs.
--
-- Adapted from 3Blue1Brown's "The Physics of Euler's Formula | Laplace
-- Transform Prelude" (_2025/laplace/shm.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local S = require 'parts.spring'

local GRAPH_TIME = 8
local K, MU = 9, 0.5

local function solution_graph(box, x0, v0, color)
  local axes = m.Axes({ x_range = { 0, GRAPH_TIME, 1 }, y_range = { -2, 2 }, width = 0.8 * box:get_width(),
    height = box:get_height(), axis_config = { color = m.GREY, stroke_width = 1, tick_size = 0.03 } })
  axes:next_to(box, m.DOWN)
  local f = m.spring_motion({ x0 = x0, v0 = v0, k = K, mu = MU })
  local graph = axes:plot(function(t) return (f(t)) end, { color = color or m.TEAL, stroke_width = 2, samples = 160 })
  return m.VGroup(axes, graph)
end

return function(scene)
  scene:section('A family of solutions', { source = 725 })
  C.fresh(scene)
  local rows, cols = 5, 5
  local grid, springs, spring_mobs = {}, {}, {}
  local all_boxes = m.VGroup()
  for r = 1, rows do
    grid[r], springs[r], spring_mobs[r] = {}, {}, {}
    for c = 1, cols do
      local box = m.Rectangle({ width = 3.5, height = 2, color = m.WHITE, stroke_width = 1 })
      box:move_to(m.vec((c - 3) * 3.5, (3 - r) * 2, 0))
      box:add(m.DashedLine(box:get_center() + m.UP * 0.9, box:get_center() + m.DOWN * 0.9,
        { color = m.GREY_C, stroke_width = 1 }))
      local x0, v0 = -1 + (c - 1) * 0.5, 1 - (r - 1) * 0.5
      local st = S.new({ x0 = x0, v0 = v0, k = K, mu = MU, mass_width = 0.35, equilibrium_length = 1.75,
        equilibrium_position = box:get_center(), spring_radius = 0.1225 })
      grid[r][c], springs[r][c], spring_mobs[r][c] = box, st, S.mobject(st)
      all_boxes:add(box)
    end
  end
  local mid = 3
  local x0_labels = m.VGroup()
  for c = 1, cols do x0_labels:add(m.Tex('x_0 = ' .. (c - 3), { font_size = 48 }):next_to(grid[mid][c], m.UP, m.SMALL_BUFF)) end

  -- The first example: the last box of the middle row.
  local last = grid[mid][cols]
  local last_st = springs[mid][cols]
  C.frame_at(scene, last:get_center(), 5)
  local x_last = last_st.x.value
  last_st.x:set_value(0)
  scene:add(last, spring_mobs[mid][cols])
  local brace_line = m.Line(last:get_center(), last:get_center() + m.RIGHT * x_last)
  local brace = m.Brace(brace_line, m.UP):shift(m.UP * 0.3)
  scene:play(m.GrowFromCenter(brace), m.ChangeValue(last_st.x, x_last), m.Write(x0_labels[cols]))
  scene:wait()
  local last_solution = solution_graph(last, x_last, 0)
  last_st.v:set_value(0)
  C.frame_to(scene, m.vec(6.7, -0.61, 0), 6.16, { run_time = 2, added_anims = { m.FadeIn(last_solution[1]) } })
  S.run(scene, last_st, GRAPH_TIME, { m.Create(last_solution[2], { rate_func = m.linear, run_time = GRAPH_TIME }) })

  -- The full middle row
  local others = {}
  local mid_row_solutions = m.VGroup()
  for c = 1, cols do
    springs[mid][c].x:set_value(c - 3)
    springs[mid][c].v:set_value(0)
    mid_row_solutions:add(c == cols and last_solution or solution_graph(grid[mid][c], c - 3, 0))
  end
  local fades = {}
  for c = cols - 1, 1, -1 do
    fades[#fades + 1] = m.FadeIn(m.VGroup(grid[mid][c], spring_mobs[mid][c], x0_labels[c], mid_row_solutions[c]))
  end
  fades[#fades + 1] = { lag_ratio = 0.75 }
  C.frame_to(scene, m.ORIGIN + m.DOWN * 1, 11, { run_time = 3, added_anims = { m.LaggedStart(unpack(fades)) } })
  scene:wait()
  local row_sts = {}
  for c = 1, cols do row_sts[c] = springs[mid][c] end
  local graphs = m.VGroup()
  for c = 1, cols do graphs:add(mid_row_solutions[c][2]) end
  S.run_many(scene, row_sts, GRAPH_TIME, { m.Create(graphs, { rate_func = m.linear, run_time = GRAPH_TIME }) })
  local resets = { m.FadeOut(mid_row_solutions) }
  for c = 1, cols do
    resets[#resets + 1] = m.ChangeValue(springs[mid][c].x, c - 3)
    resets[#resets + 1] = m.ChangeValue(springs[mid][c].v, 0)
  end
  scene:play(unpack(resets))

  -- Show initial velocities
  scene:section('Initial velocities', { source = 749 })
  local v0_labels = m.VGroup()
  for r = 1, rows do
    v0_labels:add(m.Tex('v_0 = ' .. (3 - r), { font_size = 48, color = m.TEAL }):next_to(grid[r][1], m.LEFT))
  end
  C.frame_to(scene, m.vec(-1, 0, 0), 12, { added_anims = { m.Write(v0_labels[mid]) } })
  scene:wait()
  local fade_rows = {}
  for _, r in ipairs({ 1, 2, 4, 5 }) do
    local g = m.VGroup(v0_labels[r])
    for c = 1, cols do
      g:add(grid[r][c], spring_mobs[r][c])
      springs[r][c].x:set_value(c - 3)
      springs[r][c].v:set_value(3 - r)
    end
    fade_rows[#fade_rows + 1] = m.FadeIn(g)
  end
  fade_rows[#fade_rows + 1] = { lag_ratio = 0.5, run_time = 3 }
  local top_labels = x0_labels:copy():next_to(all_boxes, m.UP, m.SMALL_BUFF)
  scene:play(m.LaggedStart(unpack(fade_rows)), m.Transform(x0_labels, top_labels), m.FadeOut(brace))
  scene:wait()

  -- Let it play
  local everyone = {}
  for r = 1, rows do for c = 1, cols do everyone[#everyone + 1] = springs[r][c] end end
  S.run_many(scene, everyone, 12)

  -- Add graphs
  local all_solutions = m.VGroup()
  for r = 1, rows do
    for c = 1, cols do
      local sol = solution_graph(grid[r][c], c - 3, 3 - r, m.YELLOW)
      sol:move_to(grid[r][c]):scale(0.8)
      all_solutions:add(sol)
    end
  end
  for r = 1, rows do for c = 1, cols do scene:remove(spring_mobs[r][c]) end end
  local all_axes, all_graphs = m.VGroup(), m.VGroup()
  for _, sol in ipairs(all_solutions.submobjects) do all_axes:add(sol[1]) all_graphs:add(sol[2]) end
  scene:add(all_axes)
  scene:play(m.Create(all_graphs, { lag_ratio = 0.1, run_time = 3 }))
  scene:wait()
  local highlight = all_solutions[14]:copy()
  scene:add(highlight)
  scene:play(all_solutions:animate():fade(0.75))
  scene:wait()
end
