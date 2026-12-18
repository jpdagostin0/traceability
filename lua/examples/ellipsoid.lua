-- Squashed sphere
--
-- A sphere stretched into an ellipsoid and back with pl:surface. The
-- semi-axes are a = s and b = c = 1 / sqrt(s), so the volume
-- V = 4/3 pi a b c stays 4/3 pi while the area changes.

function pipeline.conf(t)
  t.title = 'Squashed sphere'
  t.description = 'A sphere stretching into a tall ellipsoid and flattening back while its volume stays the same.'
  t.timeline.duration = 6
  t.surface.segments = { 72, 36 }
end

function pipeline.load()
  stretch = pipeline.timeline.track('stretch', {
    { 0, 1 },
    { 2, 2.2, 'smooth' },
    { 3, 2.2 },
    { 5, 0.6, 'smooth' },
    { 6, 1, 'out' },
  })
end

local function ellipsoid(a, b, c)
  return function(u, v)
    local s = math.sin(v)
    return a * s * math.cos(u), b * math.cos(v), c * s * math.sin(u)
  end
end

function pipeline.draw(pl)
  local s = stretch:get()
  local b = 1 / math.sqrt(s)

  -- Blend from orange to blue as the sphere stretches.
  local k = pipeline.math.smoothstep(0.6, 2.2, s)
  pl:setColor(pipeline.math.lerp(0.99, 0.4, k), pipeline.math.lerp(0.59, 0.85, k), pipeline.math.lerp(0.12, 0.94, k))

  -- u around the y axis, v from pole to pole: UVs still span 0..1.
  pl:surface(ellipsoid(s, b, b), { u = { 0, 2 * math.pi }, v = { 0, math.pi } })

  pl:label(0.5, 0.45, '$V = \\frac{4}{3}\\pi abc$')
end
