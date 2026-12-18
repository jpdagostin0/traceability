-- Seashell
--
-- A logarithmic spiral swept by a growing circle, built with pl:surface
-- over custom parameter ranges. The shell grows from one turn to three by
-- animating the end of the u range; the UVs still span 0..1, so the label
-- slides along the shell as it grows. The surface is open, so the measured
-- volume is not meaningful here; the area is.

function pipeline.conf(t)
  t.title = 'Seashell'
  t.description = 'A spiral seashell growing from one turn to three, swept by a widening circle.'
  t.timeline.duration = 10
  t.surface.segments = { 160, 24 }
end

function pipeline.load()
  turns = pipeline.timeline.track('turns', {
    { 0, 1 },
    { 7, 3, 'smooth' },
  })
end

local exp, sin, cos, pi = math.exp, math.sin, math.cos, math.pi

-- Paul Bourke's seashell with y up; u winds the spiral, v goes round the tube.
local function shell(u, v)
  local grow = exp(u / (6 * pi))
  local ring = cos(v / 2) ^ 2
  local x = 2 * (1 - grow) * cos(u) * ring
  local z = 2 * (grow - 1) * sin(u) * ring
  local y = 1 - exp(u / (3 * pi)) - sin(v) + grow * sin(v)
  return x, y, z
end

function pipeline.draw(pl)
  pl:setColor(0xe6db74)
  pl:translate(0, 1.5, 0)
  pl:rotate(2 * pi * pipeline.timeline.getProgress())
  pl:scale(0.45)
  pl:surface(shell, { u = { 0, 2 * pi * turns:get() }, v = { 0, 2 * pi } })

  pl:label(0.9, 0.3, 'aperture')
end
