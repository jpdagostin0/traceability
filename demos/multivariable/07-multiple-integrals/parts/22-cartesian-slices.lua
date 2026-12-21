-- CartesianSlices: the same volume sliced parallel to the xz-plane; every
-- slice is the bell curve scaled by e^{-y^2}, so its area is that times C.
--
-- Adapted from 3Blue1Brown's "Why pi is in the normal distribution (beyond
-- integral tricks)" (_2023/gauss_int/integral.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- MysteryConstant (supplements.py), an overlay naming C, plays over it as
-- in the video. Changes for the port: the surface's clip plane is a surface
-- redrawn over y >= the slice's y; labels in space face the camera; the
-- slice label's brace is left out (e^{-y^2} sits over its number); the
-- slice-width brace is a short line marked dy.
local m = require 'manim'
local C = require 'parts.common'
local G = require 'parts.gauss'

local exp = math.exp
local unpack = unpack or table.unpack

return function(scene)
  C.start(scene, 'Slicing the other way', 571)
  local axes = G.get_axes()
  scene:set_camera_orientation(G.orient(-15, 70, { focus = m.ORIGIN, zoom = 1 }))
  local y_tracker = m.ValueTracker(3)
  local get_y = function() return y_tracker:get_value() end
  local graph = m.always_redraw(function()
    local y0 = math.min(get_y(), 2.999)
    return m.Surface(function(x, y) return axes:c2p(x, y, G.func(x, y)) end, {
      u_range = { -3, 3 }, v_range = { y0, 3 }, resolution = { 40, math.max(1, math.floor((3 - y0) * 6)) },
      color = m.interpolate_color(m.BLUE_E, m.BLACK, 0.6),
    })
  end)
  local full_graph = G.get_gaussian_graph(axes)
  local graph_mesh = G.get_mesh(full_graph)
  local x_slice = m.always_redraw(function() return G.get_x_slice(axes, get_y()) end)
  scene:add(axes, graph, graph_mesh, x_slice)
  scene:play(m.ChangeValue(y_tracker, -3, { run_time = 5, rate_func = m.linear }))
  scene:wait()

  -- Show many slices
  local function get_x_slices(dx)
    local slices = m.Group()
    local y = 3
    while y > -3 + 1e-9 do
      local s = G.get_x_slice(axes, y)
      s.curve:set_stroke(m.BLUE, 2, 0.5)
      slices:add(s)
      y = y - dx
    end
    return slices
  end
  scene:section('Slices parallel to the x axis', { source = 579 })
  local x_slices = get_x_slices(0.25)
  scene:move_camera(G.orient(-80, nil, { run_time = 4, added_anims = {
    m.FadeOut(graph, { run_time = 1 }),
    m.FadeOut(x_slice, { run_time = 1 }),
    m.FadeIn(x_slices, { shift = 0.1 * m.OUT, lag_ratio = 0.1, run_time = 4 }),
    m.ApplyMethod(axes.labels[3], function(l) l:set_opacity(0) end, { run_time = 4 }),
  } }))
  scene:move_camera(G.orient(-100, nil, { run_time = 3 }))
  scene:wait()
  y_tracker:set_value(-3)
  scene:section('The slice at y = 0', { source = 584 })
  scene:move_camera(G.orient(-15, nil, { zoom = 8 / 6, run_time = 5, added_anims = {
    m.FadeOut(x_slices, { shift = 0.1 * m.IN, run_time = 2.5 }),
    m.FadeIn(graph, { run_time = 2.5 }),
    m.FadeIn(x_slice, { run_time = 1 }),
    m.ChangeValue(y_tracker, 0, { run_time = 5 }),
  } }))

  -- Discuss area of each slice
  local kw = { font_size = 42 }
  local slice_point = function(t) return axes:c2p(-3 + 6 * t, get_y(), G.func(-3 + 6 * t, get_y())) end
  local y0_label = C.ctex('{y} = 0', kw)
  y0_label:move_to(slice_point(0.35) + 0.6 * m.OUT + 0.6 * m.LEFT)
  local flash_curve = G.get_x_slice(axes, 0).curve:set_stroke(m.YELLOW, 8):shift(0.02 * m.OUT)
  scene:play(
    m.ShowPassingFlash(flash_curve, { time_width = 1.5, run_time = 3 }),
    m.ShowPassingFlash(m.Line(axes:c2p(-3, 0, 0), axes:c2p(3, 0, 0), { color = m.YELLOW, stroke_width = 8 }),
      { time_width = 1.5, run_time = 3 }),
    m.Write(y0_label)
  )
  scene:wait()

  local label_spot = slice_point(0.6) + 0.5 * m.OUT + 0.5 * m.RIGHT
  local func_label = C.ctex('e^{-({x}^2 + {y}^2)}', kw)
  func_label:move_to(label_spot + 1.6 * m.OUT)
  local fx0 = C.ctex('e^{-({x}^2 + 0^2)} = e^{-{x}^2}', kw)
  fx0:move_to(func_label:get_center() + 0.9 * m.IN)
  scene:section('Plug in y = 0', { source = 593 })
  scene:play(m.FadeIn(func_label))
  scene:wait()
  scene:play(m.TransformMatchingTex(func_label:copy(), fx0))
  scene:wait()
  scene:play(m.FadeOut(fx0, { shift = m.RIGHT, rate_func = m.running_start }))

  -- e^{-(x^2+y^2)} = e^{-y^2} e^{-x^2}; on a slice the first factor is a number.
  scene:section('It factors', { source = 600 })
  local factored = C.ctex('e^{-{y}^2} e^{-{x}^2}', kw)
  factored:move_to(label_spot)
  scene:play(m.TransformMatchingShapes(func_label:copy(), factored))
  scene:wait()
  local function slice_label()
    local coef = m.DecimalNumber(exp(-get_y() ^ 2), { color = m.YELLOW, font_size = 42 })
    local x_term = C.ctex('e^{-{x}^2}', kw)
    local row = m.VGroup(coef, x_term):arrange(m.RIGHT, m.SMALL_BUFF)
    local y_term = C.ctex('e^{-{y}^2}', kw):scale(0.8)
    local lbl = m.VGroup(row, y_term)
    lbl:move_to(slice_point(0.6) + 0.8 * m.OUT + 0.5 * m.RIGHT)
    y_term:move_to(coef:get_center() + 0.55 * m.OUT)
    return lbl
  end
  local x_slice_label = m.always_redraw(slice_label)
  scene:section('A number times the bell curve', { source = 607 })
  scene:play(m.FadeOut(factored), m.FadeIn(x_slice_label), m.FadeOut(func_label, { shift = m.OUT }))
  scene:wait()

  -- Note the area
  local function get_area_label()
    local area_label = m.VGroup(m.TexText('Area = '), m.DecimalNumber(exp(-get_y() ^ 2)), m.Tex('\\cdot C', { color = m.RED }))
    area_label:arrange(m.RIGHT, m.SMALL_BUFF):scale(30 / 48)
    area_label:move_to(axes:c2p(0, get_y(), 0.66 * G.func(0, get_y())) + 0.1 * m.DOWN)
    return area_label
  end
  scene:section('The area of this slice', { source = 616 })
  local first_area = get_area_label()
  scene:play(m.FadeIn(first_area, { run_time = 3, rate_func = m.there_and_back_with_pause }))
  scene:remove(first_area)

  -- MysteryConstant, the overlay naming C, over the inset the video keeps in
  -- the upper left from here to the end of the slices: the bell curve and
  -- its integral (an earlier scene's frame, drawn with the library).
  scene:section('The mystery constant', { source = 620 })
  local inset = m.Screen({ height = 2.9, aspect_ratio = 5.2 / 2.9, color = m.GREY_B, stroke_width = 1,
    content = function()
      local plane = m.NumberPlane({ x_range = { -4, 4, 1 }, y_range = { 0, 1.5, 0.5 }, width = 7.6, height = 2.4,
        background_line_style = { stroke_color = m.GREY_C, stroke_width = 1, stroke_opacity = 0.6 } })
      plane:shift(m.DOWN * 0.55)
      local pts = { plane:c2p(-4, 0) }
      for i = 0, 100 do
        local x = -4 + 8 * i / 100
        pts[#pts + 1] = plane:c2p(x, exp(-x * x))
      end
      pts[#pts + 1] = plane:c2p(4, 0)
      local bell = m.Polygon(unpack(pts))
      bell:set_fill(m.BLUE_D, 0.8):set_stroke(m.BLUE_B, 2)
      local fx = C.ctex('e^{-{x}^2}', { font_size = 36 })
      fx:move_to(plane:c2p(1.0, 1.0))
      local integral = C.ctex('\\int_{-\\infty}^\\infty e^{-{x}^2}\\,d{x} = C', { font_size = 36 }, { C = '#FC6255' })
      integral:move_to(m.UP * 1.45)
      return m.VGroup(m.Rectangle({ width = 7.4, height = 4.1 }):set_stroke(m.BLACK, 0), plane, bell, fx, integral)
    end })
  inset:to_corner(m.UL, 0.15)
  inset:fix_in_frame()
  local words = m.Text('Mystery Constant', { font_size = 56, color = m.RED })
  -- Right of the slice's label, which sits higher here than in the video.
  words:move_to(m.vec(4.55, 3.45, 0))
  local mc_arrow = m.Arrow(words:get_left(), inset:get_corner(m.UR) + m.vec(-0.7, -0.32, 0), { color = m.RED, buff = 0.15 })
  local overlay = m.VGroup(words, mc_arrow):fix_in_frame()
  scene:play(m.FadeIn(inset), m.Write(words), m.GrowArrow(mc_arrow))
  scene:wait(3)

  -- Move the slice
  scene:section('Other slices', { source = 623 })
  local y0_curve = G.get_x_slice(axes, 0).curve:set_stroke(nil, nil, 0)
  scene:play(m.FadeOut(y0_label))
  for _, value in ipairs({ -0.5, -0.75, -1 }) do
    scene:play(m.ChangeValue(y_tracker, value, { run_time = 3 }))
    local area_label = get_area_label()
    local copy = y0_curve:copy()
    scene:play(m.FadeIn(area_label))
    local moved = copy:copy():shift(axes:c2p(0, value, 0) - axes:c2p(0, 0, 0)):set_stroke(m.YELLOW, 3, 1)
    scene:play(m.Transform(copy, moved))
    scene:wait(0.25)
    local h = G.func(0, value)
    local squished = moved:copy():apply_points(function(px, py, pz)
      local base = axes:c2p(0, 0, 0)[3]
      return px, py, base + (pz - base) * h
    end):set_stroke(nil, nil, 0)
    scene:play(m.Transform(copy, squished))
    scene:remove(copy)
    scene:wait()
    if value == -0.75 then
      scene:play(m.FadeOut(area_label), m.FadeOut(overlay))
    else
      scene:play(m.FadeOut(area_label))
    end
  end

  -- Go back to finer slices
  scene:section('Each slice the same shape', { source = 642 })
  local fine = get_x_slices(0.1)
  scene:move_camera(G.orient(-83, 72, { zoom = 1, focus = m.ORIGIN, run_time = 5, added_anims = {
    m.FadeIn(fine, { shift = 0.1 * m.OUT, lag_ratio = 0.1, run_time = 4 }),
    m.FadeOut(graph),
    m.FadeOut(x_slice, { run_time = 4 }),
    m.FadeOut(x_slice_label, { run_time = 4 }),
  } }))
  -- Ambient sway: theta0 - 0.2 sin(0.1 t).
  scene:move_camera(G.orient(-83 - 0.2 * math.sin(1) * 180 / math.pi, nil, { run_time = 10, rate_func = m.linear }))

  -- Show slice width
  local k = math.floor(#fine.submobjects / 2) - 3
  local y_a, y_b = 3 - (k - 1) * 0.1, 3 - k * 0.1
  local top = G.func(0, y_a) + 0.05
  local dy_line = m.Line(axes:c2p(0, y_a, top), axes:c2p(0, y_b, top), { color = m.WHITE, stroke_width = 3 })
  local dy_label = m.Tex('dy', { font_size = 30 }):move_to(dy_line:get_center() + 0.3 * m.OUT)
  scene:play(m.FadeIn(m.VGroup(dy_line, dy_label)), m.FadeOut(inset))
  scene:wait()
end
