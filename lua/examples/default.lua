-- Breathing torus
--
-- A torus whose tube radius is solved from a keyframed target volume.
-- A torus with ring radius R and tube radius r encloses V = 2 pi^2 R r^2,
-- so r = sqrt(V / (2 pi^2 R)). The volume measured from the mesh follows
-- the track, a little under it because the tessellation is inscribed.
-- The ring radius, colour and formula labels are scene parameters: the
-- Parameters panel over the render shows them as controls.

local colors = { green = 0xa6e22e, blue = 0x66d9ef, orange = 0xfd971f }

function pipeline.conf(t)
  t.title = 'Breathing torus'
  t.description = 'A green torus whose tube swells and shrinks over eight seconds, with callouts giving its dimensions and volume.'
  t.timeline.duration = 8
  -- Callouts with each shape's dimensions and the total volume.
  t.annotations.auto = true
  t.params = {
    { 'R', label = 'Ring radius R', min = 0.6, max = 2, step = 0.05, default = 1.2 },
    { 'color', label = 'Colour', choices = { 'green', 'blue', 'orange' }, default = 'green' },
    { 'formulas', label = 'Formulas', default = true },
  }
end

function pipeline.load()
  volume = pipeline.timeline.track('volume', {
    { 0, 1.5 },
    { 4, 4.0, 'smooth' },
    { 8, 1.5, 'smooth' },
  }, { unit = 'u³' })
end

function pipeline.draw(pl)
  local R = pipeline.params.R
  local r = math.sqrt(volume:get() / (2 * math.pi ^ 2 * R))

  pl:setColor(colors[pipeline.params.color])
  pl:torus(0, 0, 0, R, r)
end

-- Strokes and labels drawn on the model in the viewport are added here.
function pipeline.annotate(pl)
  -- v = 0.25 runs along the top of the tube. Labels are fixed text: the
  -- annotation texture is only redrawn when they change.
  if not pipeline.params.formulas then return end
  pl:label(0.125, 0.25, '$V = 2\\pi^2 R r^2$')
  pl:label(0.625, 0.25, '$r = \\sqrt{V / 2\\pi^2 R}$')
end
