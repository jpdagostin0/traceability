-- A 5-inch quadcopter designed in code: the parametric model of cad.lua,
-- drone.lua and params.lua, assembled step by step, spun up, and taken apart
-- into an exploded view with the item numbers of the bill of materials.
-- Written for Traceability. CC BY-NC-SA 4.0, see demos/LICENSE.

local cad = require 'cad'
local drone = require 'drone'
local params = require 'params'

local model = drone.build(params)
local asm = model.asm
local bom = asm:bom()
local perf = drone.performance(params, asm)

local pi = math.pi
local MM = cad.MM

-- The timeline: an overview, eight assembly steps, a spin-up and an exploded view.
local OVERVIEW = 4
local STEP = 4.5
local steps = {
  'Frame: arms on the bottom plate',
  'Standoffs, stack posts, camera plates',
  'Motors',
  'ESC, flight controller, receiver',
  'Camera, video transmitter, antenna',
  'Top plate',
  'Battery',
  'Propellers',
}
local BUILT = OVERVIEW + #steps * STEP
local SPIN = BUILT + 5
local EXPLODED = SPIN + 7
local DURATION = EXPLODED + 2

--- When step `s` starts.
local function stepStart(s)
  return OVERVIEW + (s - 1) * STEP
end

-- Frames of the camera (cm): yaw about y, pitch above the horizon.
local function key(time, focus, yaw, pitch, radius)
  return { time = time, focus = focus, yaw = yaw, pitch = pitch, radius = radius }
end

function pipeline.conf(t)
  t.title = 'Quadcopter'
  t.description = 'A 5-inch racing quadcopter assembles part by part on a dark grid, spins its propellers and lifts off, then '
    .. 'separates into an exploded view with numbered callouts.'
  t.timeline.duration = DURATION
  t.surface.segments = { 32, 8 }
  -- Keep the reader pane's width (672 x 920) whole in narrower panes, which
  -- otherwise cropped the arms and props at the sides.
  t.view.frameAspect = 0.73
  local s = stepStart
  t.camera = {
    key(0, { 0, 3, 0 }, 0.6, 0.45, 48),
    key(OVERVIEW - 0.5, { 0, 3, 0 }, 1.6, 0.4, 48),
    key(s(1) + 0.5, { 0, 0, 0 }, 2.4, 0.75, 42),
    key(s(2) + 0.5, { 0, 1.5, 1 }, 2.9, 0.5, 30),
    key(s(3) + 0.5, { 0, 1, 0 }, 3.5, 0.55, 42),
    key(s(4) + 0.5, { 0, 1.5, 0 }, 3.0, 0.7, 26),
    key(s(5) + 0.5, { 0, 2, 0 }, 2.5, 0.3, 32),
    key(s(6) + 0.5, { 0, 2.5, 0 }, 2.2, 0.55, 38),
    key(s(7) + 0.5, { 0, 4, 0 }, 1.8, 0.45, 40),
    key(s(8) + 0.5, { 0, 3, 0 }, 1.0, 0.6, 46),
    key(BUILT + 0.5, { 0, 3, 0 }, 0.7, 0.35, 48),
    key(SPIN, { 0, 6, 0 }, 0.3, 0.3, 50),
    key(SPIN + 1.5, { 0, 8, 0 }, 0.75, 0.3, 56),
    key(EXPLODED - 0.5, { 0, 8, 0 }, 1.3, 0.35, 56),
    key(DURATION, { 0, 3, 0 }, 1.6, 0.4, 48),
  }
end

function pipeline.load()
  -- Every derived number is a constant track, so the text reads it with \ptrack.
  local function value(name, v, unit)
    pipeline.timeline.track(name, { { 0, v } }, { unit = unit })
  end
  value('auw', perf.mass, 'g')
  value('frame', perf.frame, 'g')
  value('tw', perf.tw)
  value('spacing', perf.spacing, 'mm')
  value('clearance', perf.clearance, 'mm')
  value('cgz', perf.cg[3], 'mm')
  value('cgx', perf.cg[1], 'mm')
  value('cgy', perf.cg[2], 'mm')
  value('ideal', perf.idealPower, 'W')
  value('power', perf.power, 'W')
  value('energy', perf.energy, 'Wh')
  value('minutes', perf.minutes, 'min')
  value('loading', perf.discLoading, 'g/cm²')
  for _, line in ipairs(bom) do
    value('m-' .. line.key, line.total, 'g')
  end

  print(('%-3s %-4s %-22s %-28s %9s'):format('#', 'qty', 'part', 'spec', 'mass (g)'))
  for _, line in ipairs(bom) do
    print(('%-3d %-4d %-22s %-28s %9.1f'):format(line.item, line.qty, line.name, line.spec, line.total))
  end
  print(('all-up mass %.1f g, frame %.1f g, thrust/weight %.2f, hover %.0f W, %.1f min'):format(
    perf.mass, perf.frame, perf.tw, perf.power, perf.minutes))
  -- Design rules: the model still builds when one fails, but says so.
  if perf.clearance < 5 then
    print(('warning: props are %.1f mm apart; give them at least 5 mm'):format(perf.clearance))
  end
  if math.abs(perf.cg[3]) > 3 then
    print(('warning: the centre of mass is %.1f mm off the thrust centre; move the battery'):format(perf.cg[3]))
  end
  if perf.tw < 4 then
    print(('warning: thrust to weight is only %.1f'):format(perf.tw))
  end
end

local function ease(x)
  x = math.max(0, math.min(1, x))
  return x * x * (3 - 2 * x)
end

-- Order of each instance within its step, to stagger arrivals.
local order = {}
do
  local seen = {}
  for _, inst in ipairs(asm.instances) do
    seen[inst.step] = (seen[inst.step] or 0) + 1
    order[inst] = seen[inst.step] - 1
  end
end

--- How far exploded the model is at `t`: 0 assembled, 1 fully apart.
local function explosion(t)
  if t < SPIN + 1 then return 0 end
  if t < SPIN + 2.5 then return ease((t - SPIN - 1) / 1.5) end
  if t < EXPLODED then return 1 end
  return 1 - ease((t - EXPLODED) / 1.6)
end

--- Height of the hover at `t` (mm).
local function lift(t)
  if t < BUILT + 1.5 or t > SPIN + 1.2 then return 0 end
  local up = ease((t - BUILT - 1.5) / 1.5)
  local down = 1 - ease((t - SPIN) / 1.2)
  return 60 * math.min(up, down)
end

local function propAngle(t)
  if t < BUILT then return 0 end
  -- Spin up over a second, then turn at a steady rate (slow enough to see the blades).
  local s = t - BUILT
  local spun = s < 1 and s * s / 2 or s - 0.5
  return 9 * spun
end

local function pose(t)
  local x = explosion(t)
  local y = lift(t)
  local a = propAngle(t)
  return function(inst)
    local start = stepStart(inst.step) + 0.18 * order[inst]
    local offset
    if t >= OVERVIEW and t < BUILT then
      if t < start then return nil end
      local k = 1 - ease((t - start) / 1.4)
      offset = { inst.explode[1] * 1.4 * k, inst.explode[2] * 1.4 * k, inst.explode[3] * 1.4 * k }
    else
      offset = { inst.explode[1] * x, inst.explode[2] * x + y, inst.explode[3] * x }
    end
    -- A positive turn about +y is counter-clockwise seen from above.
    local spin = inst.spin and a > 0 and { { -inst.spin * a, 0, 1, 0 } } or nil
    return offset, spin
  end
end

--- The step whose parts are arriving at `t`, if any.
local function currentStep(t)
  if t < OVERVIEW or t >= BUILT then return nil end
  return math.floor((t - OVERVIEW) / STEP) + 1
end

function pipeline.draw(pl)
  local t = pipeline.timeline.getTime()
  asm:draw(pl, pose(t))

  -- The centre of mass, in the overview and while hovering.
  if t < OVERVIEW or (t > BUILT and t < SPIN + 1) then
    local c = perf.cg
    pl:dot(c[1] * MM, (c[2] + lift(t)) * MM, c[3] * MM, { radius = 0.45, color = 0xe6db74 })
  end
  -- Spin directions over the motors once the propellers are on.
  if t > stepStart(8) + 1.5 and t < SPIN + 1 then
    for _, a in ipairs(model.arms) do
      local cx, cz = a.motor[1] * MM, a.motor[3] * MM
      local y = (params.bottom.thickness + params.arm.thickness + 34 + lift(t)) * MM
      local pts = {}
      for i = 0, 16 do
        local q = 0.3 + a.spin * i / 16 * 1.6 * pi
        pts[#pts + 1] = { cx + 4.2 * math.cos(q), y, cz + 4.2 * math.sin(q) }
      end
      local col = a.spin > 0 and 0x66d9ef or 0xf92672
      pl:polyline(pts, { width = 0.18, color = col })
      local p1, p2 = pts[#pts - 1], pts[#pts]
      pl:arrow(p1[1], p1[2], p1[3], p2[1], p2[2], p2[3], { width = 0.18, tipLength = 0.9, tipWidth = 0.7, color = col })
    end
  end
end

function pipeline.annotate(pl)
  local t = pipeline.timeline.getTime()
  local s = currentStep(t)
  if s then
    -- Name what this step adds, once per part kind.
    for _, line in ipairs(bom) do
      if line.step == s and t > stepStart(s) + 1 then
        local c = cad.centre(line.first)
        pl:callout(c[1] * MM, c[2] * MM, c[3] * MM, ('%d. %s%s'):format(line.item, line.qty > 1 and (line.qty .. ' x ') or '', line.name))
      end
    end
  elseif t > SPIN + 2.5 and t < EXPLODED then
    -- Item numbers of the bill of materials in the exploded view.
    for _, line in ipairs(bom) do
      local inst = line.first
      local c = cad.centre(inst)
      pl:callout((c[1] + inst.explode[1]) * MM, (c[2] + inst.explode[2]) * MM, (c[3] + inst.explode[3]) * MM, tostring(line.item))
    end
  end
end

