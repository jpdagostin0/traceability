-- TemperatureGraphScene (_2019/diffyq/part3/temperature_graphs.py): 3D axes
-- with x along the rod, time going back (y) and temperature up (z), time
-- slices of a temperature function, its surface over the (x, t) plane and
-- the constant-time plane.
--
-- Adapted from 3Blue1Brown's "Solving the heat equation | DE3"
-- (github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local E = require 'parts.evolving-temp-graph'

local TAU = 2 * math.pi
local floor = math.floor

local TG = {}

TG.axes_config = {
  x_min = 0, x_max = TAU, y_min = 0, y_max = 10, z_min = -3, z_max = 3,
  x_unit = 1, y_unit = 1, z_unit = 1,
  x_tick = TAU / 8, y_tick = 1, z_tick = 1,
}

--- `TG.axes_config` with `over` merged in.
function TG.config(over) return E.merge(TG.axes_config, over) end

--- get_three_d_axes: ThreeDAxes with the origin at (x_min, y_min, 0), labels
--- (x, Time, Temperature) unless `opts.include_labels == false`, and
--- `axes.input_plane` (the light blue (x, t) plane, not added).
function TG.get_three_d_axes(cfg, opts)
  cfg = cfg or TG.axes_config
  opts = opts or {}
  local axes = m.ThreeDAxes({
    x_range = { cfg.x_min, cfg.x_max, cfg.x_tick }, y_range = { cfg.y_min, cfg.y_max, cfg.y_tick },
    z_range = { cfg.z_min, cfg.z_max, cfg.z_tick },
    x_length = (cfg.x_max - cfg.x_min) * cfg.x_unit, y_length = (cfg.y_max - cfg.y_min) * cfg.y_unit,
    z_length = (cfg.z_max - cfg.z_min) * cfg.z_unit,
    axis_config = { stroke_width = 2 },
    x_axis_config = { include_tip = false },
  })
  axes:shift(m.ORIGIN - axes:c2p(cfg.x_min, cfg.y_min, 0))
  axes.cfg = cfg
  if opts.include_numbers then TG.add_axes_numbers(axes) end
  if opts.include_labels ~= false then TG.add_axes_labels(axes, opts) end
  axes.input_plane = TG.get_surface(axes, function() return 0 end, {
    fill_color = m.BLUE_B, fill_opacity = 0.5, stroke_width = 0.5 })
  return axes
end

-- add_axes_numbers: pi/2, pi, 3pi/2, 2pi under x; integers along time.
function TG.add_axes_numbers(axes)
  local cfg = axes.cfg
  local xs = m.VGroup()
  for _, tv in ipairs({ { '\\frac{\\pi}{2}', TAU / 4 }, { '\\pi', TAU / 2 }, { '\\frac{3\\pi}{2}', 3 * TAU / 4 },
    { '2\\pi', TAU } }) do
    if tv[2] <= cfg.x_max + 1e-6 then
      xs:add(m.Tex(tv[1], { font_size = 24 }):move_to(axes:c2p(tv[2], 0, 0) + m.vec(0, -0.35, -0.25)))
    end
  end
  axes.x_axis:add(xs)
  axes.x_axis.numbers = xs
  local ts = m.VGroup()
  for t = cfg.y_min + cfg.y_tick, cfg.y_max, cfg.y_tick * (cfg.y_number_step or 2) do
    ts:add(m.Tex(m.format_number(t), { font_size = 24 }):move_to(axes:c2p(0, t, 0) + m.vec(-0.3, 0, -0.2)))
  end
  axes.y_axis:add(ts)
  axes.y_axis.numbers = ts
  return axes
end

-- add_axes_labels: x at the end of the x axis, "Time" behind, "Temperature"
-- above.
function TG.add_axes_labels(axes, opts)
  opts = opts or {}
  local cfg = axes.cfg
  local x_label = m.Tex(opts.x_label or 'x', { font_size = 40 })
  x_label:move_to(axes:c2p(cfg.x_max, 0, 0) + m.vec(0.4, 0, 0))
  local t_label = m.TexText('Time', { font_size = 36 })
  t_label:move_to(axes:c2p(0, cfg.y_max, 0) + m.vec(0, 0.6, 0))
  local temp_label = m.TexText(opts.temp_text or 'Temperature', { font_size = 36 })
  temp_label:move_to(axes:c2p(0, 0, cfg.z_max) + m.vec(1.2, 0, 0.3))
  axes.x_axis.label, axes.y_axis.label, axes.z_axis.label = x_label, t_label, temp_label
  axes.x_axis:add(x_label)
  axes.y_axis:add(t_label)
  axes.z_axis:add(temp_label)
  return axes
end

--- The colour of a point at height `z` (frame units) on manim's
--- VerticalTempGradient background (blue low, red high).
function TG.gradient_color(z, span)
  return m.temperature_to_color(z / (span or 3))
end

--- get_time_slice_graph: x -> (x, t, func(x, t)), coloured by height in
--- runs (or one `opts.color`), `opts.stroke_width` (2).
function TG.get_time_slice_graph(axes, func, t, opts)
  opts = opts or {}
  local cfg = axes.cfg
  local c2p = TG.affine(axes)
  local z_origin = c2p(0, 0, 0)[3]
  local x0, x1 = opts.t_min or cfg.x_min, opts.t_max or cfg.x_max
  local n = opts.samples or 96
  local runs = opts.color and 1 or (opts.runs or 16)
  local g = m.VGroup()
  local per = n / runs
  for r = 0, runs - 1 do
    local seg = {}
    for i = floor(r * per), floor((r + 1) * per) do
      local x = x0 + (x1 - x0) * i / n
      seg[#seg + 1] = c2p(x, t, func(x, t))
    end
    local mid = seg[floor(#seg / 2) + 1]
    g:add(m.VMobject(seg, { color = opts.color or TG.gradient_color(mid[3] - z_origin, opts.span),
      stroke_width = opts.stroke_width or 2, stroke_opacity = opts.opacity }))
  end
  return g
end

function TG.get_initial_state_graph(axes, func, opts)
  return TG.get_time_slice_graph(axes, function(x) return func(x) end, 0, opts)
end

--- A fast `axes:c2p` (the axes are an affine map): origin plus one vector
--- per coordinate, measured where the axes are now.
function TG.affine(axes)
  local o = axes:c2p(0, 0, 0)
  local ex, ey, ez = axes:c2p(1, 0, 0) - o, axes:c2p(0, 1, 0) - o, axes:c2p(0, 0, 1) - o
  local f = function(x, y, z)
    return m.vec(o[1] + x * ex[1] + y * ey[1] + z * ez[1], o[2] + x * ex[2] + y * ey[2] + z * ez[2],
      o[3] + x * ex[3] + y * ey[3] + z * ez[3])
  end
  return f
end

--- get_surface: (x, t) -> func(x, t) for t up to `opts.v_max` (y_max), faint
--- grey faces (`fill_opacity` 0.1) with white mesh lines at the axes' ticks
--- (`opts.resolution` = { t lines, x lines }; `opts.fine` faces per cell).
function TG.get_surface(axes, func, opts)
  opts = opts or {}
  local cfg = axes.cfg
  local c2p = TG.affine(axes)
  local t0, t1 = cfg.y_min, opts.v_max or cfg.y_max
  local x0, x1 = opts.x_min or cfg.x_min, opts.x_max or cfg.x_max
  if t1 - t0 < 1e-3 then return m.VGroup() end
  local res = opts.resolution or {
    floor((cfg.y_max - cfg.y_min) / cfg.y_tick + 0.5), floor((cfg.x_max - cfg.x_min) / cfg.x_tick + 0.5) }
  local fine = opts.fine or 3
  local nu = res[2] * fine
  local nv = math.max(1, floor(res[1] * fine * (t1 - t0) / (cfg.y_max - cfg.y_min) + 0.5))
  -- One evaluation per grid point, shared by the faces and the mesh.
  local grid = {}
  for j = 0, nv do
    local t = t0 + (t1 - t0) * j / nv
    local row = {}
    for i = 0, nu do
      local x = x0 + (x1 - x0) * i / nu
      row[i] = c2p(x, t, func(x, t))
    end
    grid[j] = row
  end
  local surface = m.Surface(function(u, v)
    local i = floor((u - x0) / (x1 - x0) * nu + 0.5)
    local j = floor((v - t0) / (t1 - t0) * nv + 0.5)
    return grid[j][i]
  end, {
    u_range = { x0, x1 }, v_range = { t0, t1 }, resolution = { nu, nv },
    color = opts.fill_color or m.GREY_B, opacity = opts.fill_opacity or 0.1,
  })
  local group = m.VGroup(surface)
  group.surface = surface
  local sw = opts.stroke_width or 0.5
  if sw > 0 then
    local mesh = m.VGroup()
    local style = { color = opts.stroke_color or m.WHITE, stroke_width = sw, stroke_opacity = opts.stroke_opacity or 0.5 }
    -- Constant-x lines.
    for i = 0, nu, fine do
      local pts = {}
      for j = 0, nv do pts[#pts + 1] = grid[j][i] end
      mesh:add(m.VMobject(pts, style))
    end
    -- Constant-t lines at the ticks.
    for j = 0, nv, fine do
      local pts = {}
      for i = 0, nu do pts[#pts + 1] = grid[j][i] end
      mesh:add(m.VMobject(pts, style))
    end
    group:add(mesh)
    group.mesh = mesh
  end
  return group
end

--- The rotation that stands an (x, y) mobject up for the 3D camera
--- (orient_three_d_mobject: phi 85, theta -80 degrees). The scenes using it
--- look through manim's flat camera from distance 100, nearly
--- orthographic: depth is squashed too (`flatten`, default true), or the
--- perspective camera here would blow up the near end.
function TG.orient_three_d_mobject(mob, phi, theta, flatten)
  phi, theta = phi or 85 * m.DEGREES, theta or -80 * m.DEGREES
  mob:rotate(-90 * m.DEGREES - theta, { axis = m.OUT })
  mob:rotate(phi, { axis = m.LEFT })
  if flatten ~= false then mob:stretch(0.02, 3) end
  return mob
end

--- get_const_time_plane: a translucent plane at time `t_tracker`'s value.
function TG.get_const_time_plane(axes, t_tracker, opts)
  opts = opts or {}
  local cfg = axes.cfg
  local opacity = opts.opacity
  return m.always_redraw(function()
    local t = t_tracker:get_value()
    return m.Polygon(axes:c2p(cfg.x_min, t, cfg.z_min), axes:c2p(cfg.x_max, t, cfg.z_min),
      axes:c2p(cfg.x_max, t, cfg.z_max), axes:c2p(cfg.x_min, t, cfg.z_max), {
        stroke_width = 0, fill_color = m.WHITE,
        fill_opacity = type(opacity) == 'table' and opacity:get_value() or opacity or 0.2,
      })
  end)
end

return TG
