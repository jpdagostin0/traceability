-- A torus whose tube radius is solved from a keyframed target volume.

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
  local R = 1.2
  local r = math.sqrt(volume:get() / (2 * math.pi ^ 2 * R))

  pass:setColor(0xa6e22e)
  pass:torus(0, 0, 0, R, r)
  pass:label(0.25, 0.5, '$V = 2\\pi^2 R r^2$')
end
