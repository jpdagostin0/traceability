-- TweakLambda: turning lambda as a knob in A - lambda I until the determinant hits zero at lambda = 1.
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (_2016/eola/chapter10.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Tweak lambda', { source = 455 })
  local t = { { 2, 1 }, { 2, 3 } }
  scene:setup_linear_transformation({ t_matrix = t, include_background_plane = false,
    foreground_plane_kwargs = { x_radius = m.FRAME_WIDTH, y_radius = m.FRAME_WIDTH, secondary_line_ratio = 1 } })
  local lam = m.ValueTracker(0)
  -- The diagonal entries are laid out as "2-0.00" (invisible); "2-" and a
  -- live decimal are drawn over them (TeX boxes follow the ink, so a
  -- \phantom would not reserve the room).
  -- Columns wider apart than manim's 1.3: the "1" ran into "3-0.64".
  local matrix = m.Matrix({ { '2-0.00', '2' }, { '1', '3-0.00' } }, { h_buff = 2.4 })
  matrix:add_background_rectangle()
  matrix:next_to(m.ORIGIN, m.LEFT, m.LARGE_BUFF)
  matrix:to_edge(m.UP)
  local mm = matrix:get_mob_matrix()
  local heads, slots = m.VGroup(), {}
  for i, head in ipairs({ '2-', '3-' }) do
    local e = mm[i][i]
    local h = m.Tex(head):move_to(e, m.LEFT)
    heads:add(h)
    slots[i] = h
    e:set_opacity(0)
  end
  local lambda_vals = m.always_redraw(function()
    local g = m.VGroup()
    for _, h in ipairs(slots) do
      local d = m.DecimalNumber(lam:get_value(), { color = C.LAMBDA })
      d:next_to(h, m.RIGHT, 0.05)
      g:add(d)
    end
    return g
  end)
  local brace = m.Brace(matrix, m.DOWN)
  local brace_text = C.boxed(C.row({ '(A-', '\\lambda', 'I)' }, { colors = { nil, C.LAMBDA }, buff = 0.05 }))
  brace_text:next_to(brace, m.DOWN)
  local det_text = m.get_det_text(matrix)
  local equals = m.Tex('='):next_to(det_text, m.RIGHT)
  local function det_of(l)
    local a = C.minus_lambda(t, l)
    return a[1][1] * a[2][2] - a[1][2] * a[2][1]
  end
  local det_rect = m.BackgroundRectangle(m.DecimalNumber(-10):next_to(equals, m.RIGHT))
  local det = m.always_redraw(function()
    local d = m.DecimalNumber(det_of(lam:get_value()), { color = m.YELLOW })
    d:move_to(det_rect, m.LEFT)
    return d
  end)
  -- The widened matrix pushes det( off the left edge: shift it all in.
  local dx = math.max(0, -m.FRAME_X_RADIUS + 0.3 - det_text:get_left()[1])
  m.VGroup(matrix, heads, brace, brace_text, det_text, equals, det_rect):shift(m.RIGHT * dx)
  scene:add_foreground_mobject(matrix, heads, brace, brace_text, lambda_vals)
  scene:add_unit_square()
  -- Paced as in the video (its range_lambda steps ran slower than their run_time).
  scene:wait(2.5)
  scene:apply_transposed_matrix(t)
  scene:play(m.Write(det_text), m.Write(equals), m.FadeIn(det_rect), m.FadeIn(det))
  scene:add_foreground_mobject(det_text, equals, det_rect, det)
  scene:wait(2)
  local current = 0
  local function range_lambda(to, run_time)
    local from_m = C.minus_lambda(t, current)
    local to_m = C.minus_lambda(t, to)
    -- Rows-first matrices: the step from (A - a I) to (A - b I).
    local step = C.matmul(C.transpose(to_m), C.inverse(C.transpose(from_m)))
    scene:apply_matrix(step, { run_time = run_time, path_arc = 0,
      added_anims = { m.ChangeValue(lam, to, { run_time = run_time }) } })
    current = to
  end
  range_lambda(3, 8)
  scene:wait()
  range_lambda(0.5, 8.5)
  scene:wait()
  range_lambda(1.5, 5.5)
  scene:wait(0.5)
  range_lambda(1, 2.5)
  scene:wait()
  -- A long caption here ("So this is kind of a lot...") gets more room.
  scene:section('Unravel it', { source = 500 })
  scene:wait(3.2)
end
