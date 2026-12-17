-- Uses every documented entry point; must check without diagnostics.

local volume

function pipeline.conf(t)
  t.title = 'Breathing torus'
  t.timeline.duration = 8
  t.timeline.fps = 30
  t.timeline.loop = true
  t.surface.segments = { 64, 32 }
end

function pipeline.load()
  volume = pipeline.timeline.track('volume', {
    { 0, 1.5 }, { 4, 4.0, 'smooth' }, { 8, 1.5, 'smooth' },
  }, { unit = 'u³' })
end

function pipeline.update(time)
  local p = pipeline.timeline.getProgress() + time
  local d = pipeline.timeline.getDuration() + pipeline.timeline.getTime()
  local v = pipeline.timeline.get('volume') + pipeline.timeline.get('volume', 2)
  local m = pipeline.math.lerp(0, 1, p) + pipeline.math.clamp(d, 0, 1)
  print(m + pipeline.math.smoothstep(0, 1, v) + pipeline.math.remap(m, 0, 1, 2, 3))
end

function pipeline.draw(pass)
  local R = 1.2
  local r = math.sqrt(volume:get() / (2 * math.pi ^ 2 * R))
  local name = volume:getName() .. '!'
  pass:setColor(0xa6e22e)
  pass:setColor(1, 0.5, 0)
  pass:setColor(1, 0.5, 0, 1)
  pass:push()
  pass:translate(1, 2, 3)
  pass:rotate(math.pi, 0, 1, 0)
  pass:scale(2)
  pass:scale(1, 2, 3)
  pass:origin()
  pass:surface(function(u, w) return u, w, 0 end, { u = { 0, 1 }, segments = { 8, 8 } })
  pass:surface(function(u, w) return u, w, 0 end)
  pass:sphere(0, 0, 0, 1)
  pass:torus(0, 0, 0, R, r)
  pass:pop()
  pass:label(0.25, 0.5, '$V = 2\\pi^2 R r^2$ ' .. name)
end
