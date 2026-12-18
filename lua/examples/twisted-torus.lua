-- Twisted torus
--
-- An elliptic tube swept around a ring while the ellipse turns one and a
-- half times. An ellipse is symmetric under a half turn, so the surface
-- still closes. By Pappus' theorem the volume is the section area times
-- the length of the ring, V = pi a b * 2 pi R: the section changes shape
-- with a b fixed, so the measured volume stays put while the shape moves.

local R = 1.4 -- ring radius
local AB = 0.18 -- a * b, the section area over pi

function pipeline.conf(t)
  t.title = 'Twisted torus'
  t.description = 'A ring-shaped tube with an elliptical cross-section that turns as it goes around, changing shape while its volume stays fixed.'
  t.timeline.duration = 8
  t.surface.segments = { 128, 48 }
end

function pipeline.load()
  aspect = pipeline.timeline.track('aspect', {
    { 0, 1 },
    { 3, 3.5, 'smooth' },
    { 5, 3.5 },
    { 8, 1, 'smooth' },
  })
end

local sin, cos, pi = math.sin, math.cos, math.pi

function pipeline.draw(pl)
  local a = math.sqrt(AB * aspect:get())
  local b = AB / a
  local spin = 2 * pi * pipeline.timeline.getProgress()

  pl:setColor(0xae81ff)
  pl:surface(function(u, v)
    -- Turn the section by 1.5 turns around the ring, plus a spin over time.
    local twist = 1.5 * u + spin
    local x0, y0 = a * cos(v), b * sin(v)
    local x = x0 * cos(twist) - y0 * sin(twist)
    local y = x0 * sin(twist) + y0 * cos(twist)
    return (R + x) * cos(u), y, (R + x) * sin(u)
  end, { u = { 0, 2 * pi }, v = { 0, 2 * pi } })

  pl:label(0.25, 0.25, '$V = 2\\pi^2 R\\,ab$')
end
