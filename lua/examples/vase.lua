-- Lathed vase
--
-- A surface of revolution turned from a profile in a project file. The
-- profile, `data/vase.csv`, holds `r,y` points; `lib/lathe.lua` parses it and
-- builds the surface. Import both into the Files panel to run this script.
-- Widening the radius by s multiplies the volume by s^2.

local lathe = require 'lib.lathe'
local profile = lathe.parse(pipeline.fs.read('data/vase.csv'))
local rest = lathe.volume(profile)

function pipeline.conf(t)
  t.title = 'Lathed vase'
  t.description = 'A vase turned from a profile curve, widening and narrowing over time.'
  t.timeline.duration = 6
  -- A multiple of the profile's spans along v keeps its corners sharp.
  t.surface.segments = { 72, 8 * (#profile - 1) }
end

function pipeline.load()
  swell = pipeline.timeline.track('swell', {
    { 0, 1 },
    { 3, 1.25, 'smooth' },
    { 6, 1, 'smooth' },
  })
  print(('profile: %d points, rest volume %.4f'):format(#profile, rest))
end

function pipeline.draw(pl)
  local s = swell:get()
  pl:setColor(0x66d9ef)
  pl:surface(lathe.surface(profile, s), { u = { 0, 2 * math.pi }, v = { 0, #profile - 1 } })
  pl:label(0.25, 0.5, ('$V = %.3f$'):format(rest * s * s))
end
