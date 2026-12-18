-- Orrery
--
-- Several shapes placed with the transform stack: a sun, a ringed planet
-- on a tilted orbit and a moon around the planet. pl:push saves the
-- transform before each nested placement and pl:pop restores it.

function pipeline.conf(t)
  t.title = 'Orrery'
  t.description = 'A sun with a ringed planet on a tilted orbit around it and a moon circling the planet.'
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

function pipeline.draw(pl)
  local year = 2 * pi * pipeline.timeline.getProgress()

  pl:setColor(0xfd971f)
  pl:sphere(0, 0, 0, glow:get())

  pl:push()
    pl:rotate(0.25, 1, 0, 0) -- tilted orbital plane
    pl:rotate(year)
    pl:translate(2.4, 0, 0)

    pl:setColor(0x66d9ef)
    pl:sphere(0, 0, 0, 0.3)

    pl:push()
      pl:rotate(0.4, 0, 0, 1) -- ring tilt
      pl:scale(1, 0.15, 1) -- flatten the ring
      pl:setColor(0xe6db74)
      pl:torus(0, 0, 0, 0.55, 0.08)
    pl:pop()

    pl:push()
      pl:rotate(4 * year)
      pl:translate(0.85, 0, 0)
      pl:setColor(0xf8f8f2)
      pl:sphere(0, 0, 0, 0.09)
    pl:pop()
  pl:pop()
end
