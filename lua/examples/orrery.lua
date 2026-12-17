-- Orrery
--
-- Several shapes placed with the transform stack: a sun, a ringed planet
-- on a tilted orbit and a moon around the planet. pass:push saves the
-- transform before each nested placement and pass:pop restores it.

function pipeline.conf(t)
  t.title = 'Orrery'
  t.timeline.duration = 12
  t.surface.segments = { 48, 24 }
end

function pipeline.load()
  glow = pipeline.timeline.track('glow', {
    { 0, 0.55 },
    { 6, 0.7, 'smooth' },
    { 12, 0.55, 'smooth' },
  })
end

local pi = math.pi

function pipeline.draw(pass)
  local year = 2 * pi * pipeline.timeline.getProgress()

  pass:setColor(0xfd971f)
  pass:sphere(0, 0, 0, glow:get())

  pass:push()
    pass:rotate(0.25, 1, 0, 0) -- tilted orbital plane
    pass:rotate(year)
    pass:translate(2.4, 0, 0)

    pass:setColor(0x66d9ef)
    pass:sphere(0, 0, 0, 0.3)

    pass:push()
      pass:rotate(0.4, 0, 0, 1) -- ring tilt
      pass:scale(1, 0.15, 1) -- flatten the ring
      pass:setColor(0xe6db74)
      pass:torus(0, 0, 0, 0.55, 0.08)
    pass:pop()

    pass:push()
      pass:rotate(4 * year)
      pass:translate(0.85, 0, 0)
      pass:setColor(0xf8f8f2)
      pass:sphere(0, 0, 0, 0.09)
    pass:pop()
  pass:pop()
end
