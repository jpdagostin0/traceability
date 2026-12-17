-- Breathing torus
--
-- A torus whose tube radius is solved from a keyframed target volume.
-- A torus with ring radius R and tube radius r encloses V = 2 pi^2 R r^2,
-- so r = sqrt(V / (2 pi^2 R)). The volume measured from the mesh follows
-- the track, a little under it because the tessellation is inscribed.

local R = 1.2 -- ring radius

function pipeline.conf(t)
  t.title = 'Breathing torus'
  t.timeline.duration = 8
end

function pipeline.load()
  volume = pipeline.timeline.track('volume', {
    { 0, 1.5 },
    { 4, 4.0, 'smooth' },
    { 8, 1.5, 'smooth' },
  }, { unit = 'u³' })
end

function pipeline.draw(pass)
  local r = math.sqrt(volume:get() / (2 * math.pi ^ 2 * R))

  pass:setColor(0xa6e22e)
  pass:torus(0, 0, 0, R, r)

  -- v = 0.25 runs along the top of the tube. Labels are fixed text: the
  -- annotation texture is only redrawn when they change.
  pass:label(0.125, 0.25, '$V = 2\\pi^2 R r^2$')
  pass:label(0.625, 0.25, '$r = \\sqrt{V / 2\\pi^2 R}$')
end
