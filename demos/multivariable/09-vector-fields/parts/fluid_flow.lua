-- FluidFlow: the base class of the Khan Academy fluid-flow playground scenes
-- (a field of equal-length arrows, a grid of dots, and the flow carrying
-- the dots along the field).
--
-- Adapted from 3Blue1Brown's _2015/ka_playgrounds/fluid_flow.py
-- (github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

local F = {}

-- FluidFlow.CONFIG, with the FRAME radii of 2015 manim.
F.CONFIG = {
  vector_spacing = 1,
  dot_spacing = 0.5,
  dot_color = m.BLUE_C,
  text_color = m.WHITE,
  vector_color = m.YELLOW,
  vector_length = 0.5,
  points_height = 4,
  points_width = 7.1,
}

--- A FluidFlow state: `opts` overrides CONFIG (a subclass's CONFIG).
function F.new(scene, opts)
  local self = { scene = scene }
  for k, v in pairs(F.CONFIG) do self[k] = v end
  for k, v in pairs(opts or {}) do self[k] = v end
  return self
end

function F.use_function(self, f) self.func = f end

--- The grid of points `spacing` apart inside the points box.
function F.get_points(self, spacing)
  local xr = self.points_width - self.points_width % spacing
  local yr = self.points_height - self.points_height % spacing
  local pts = {}
  local nx, ny = math.floor(2 * xr / spacing + 0.5), math.floor(2 * yr / spacing + 0.5)
  for i = 0, nx do
    for j = 0, ny do pts[#pts + 1] = m.vec(-xr + i * spacing, -yr + j * spacing, 0) end
  end
  return pts
end

function F.add_axes(self, show_creation)
  self.axes = m.Axes({
    x_range = { -7, 7, 1 }, y_range = { -4, 4, 1 }, x_length = 14, y_length = 8,
    axis_config = { include_tip = false, color = m.WHITE, stroke_width = 2 },
  })
  self.scene:add(self.axes)
  if show_creation then
    self.scene:play(m.Create(self.axes))
    self.scene:wait()
  end
end

function F.add_dots(self, show_creation)
  self.dots = m.VGroup()
  for _, p in ipairs(F.get_points(self, self.dot_spacing)) do
    self.dots:add(m.Dot(p, { radius = 0.06, color = self.dot_color }))
  end
  self.scene:add(self.dots)
  if show_creation then
    self.scene:remove(self.dots)
    self.scene:play(m.Create(self.dots))
    self.scene:wait()
  end
end

function F.add_vectors(self, true_length, show_creation)
  self.vectors = m.VGroup()
  for _, p in ipairs(F.get_points(self, self.vector_spacing)) do
    local d = self.func(p)
    local n = m.norm(m.vec(d[1], d[2], 0))
    if n > 0.01 then
      if not true_length then d = m.vec(d[1], d[2], 0) * (self.vector_length / n) end
      self.vectors:add(m.Vector(d, { start = p, color = self.vector_color, tip_length = 0.1,
        stroke_width = 3, max_tip_length_to_length_ratio = 0.35 }))
    end
  end
  self.scene:add(self.vectors)
  if show_creation then
    self.scene:remove(self.vectors)
    self.scene:play(m.Create(self.vectors))
    self.scene:wait()
  end
end

--- ApplyToCenters(PhaseFlow, dots, function = func, ...).
function F.flow(self, opts)
  self.scene:play(m.PhaseFlow(self.func, self.dots, {
    apply_to_centers = true, virtual_time = opts.virtual_time or 1, run_time = opts.run_time or 1,
    rate_func = opts.rate_func,
  }))
end

--- VectorFieldExample's function: F(x, y) = (y^3 - 9y, x^3 - 9x) drawn
--- at half scale (points 0.5 apart stand for inputs 1 apart).
function F.example_function(p)
  local x, y = 2 * p[1], 2 * p[2]
  return m.vec(0.5 * (y ^ 3 - 9 * y), 0.5 * (x ^ 3 - 9 * x), 0)
end

-- VectorFieldExample.CONFIG.
F.EXAMPLE = { points_height = 4, points_width = 4, vector_spacing = 0.5, vector_length = 0.3 }

return F
