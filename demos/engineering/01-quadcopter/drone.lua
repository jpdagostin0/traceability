-- The quadcopter: its parts and assembly, built from the design parameters,
-- and the performance numbers that follow from them. Lengths in millimetres;
-- y is up and the camera looks along +z. Part of the Traceability quadcopter
-- chapter (CC BY-NC-SA 4.0, see demos/LICENSE).

local cad = require 'cad'

local drone = {}

local pi = math.pi
local box, cyl, cone, sphere, place = cad.box, cad.cylinder, cad.cone, cad.sphere, cad.place

local CARBON = 0x3b3f45
local ALU = 0xc45ac8
local STEEL = 0xb8bcc2
local NYLON = 0xe8e2d0

--- `v` scaled by `s`.
local function scale(v, s)
  return { v[1] * s, v[2] * s, v[3] * s }
end

local function add(a, b)
  return { a[1] + b[1], a[2] + b[2], a[3] + b[3] }
end

--- Builds the model from `p` (params.lua).
function drone.build(p)
  local asm = cad.assembly()
  local R = p.wheelbase / 2
  local tb, ta = p.bottom.thickness, p.arm.thickness
  local armTop = tb + ta
  local plateGap = p.standoff.height
  local topY = tb + plateGap -- underside of the top plate
  local topSurface = topY + p.top.thickness
  local propRadius = p.prop.diameter * 25.4 / 2

  -- Made parts: carbon plates and arms, aluminium standoffs.
  local bottom = cad.part {
    key = 'bottom', name = 'Bottom plate', color = CARBON, density = p.carbon,
    spec = ('%g x %g mm, %g mm carbon'):format(p.bottom.width, p.bottom.length, tb),
    solids = { place(box(p.bottom.width, tb, p.bottom.length), { 0, tb / 2, 0 }) },
  }
  local r0 = 12
  local padR = p.arm.pad
  -- The bar stops where the motor pad's circle is as wide as the arm, so the two solids only touch.
  local barEnd = R - math.sqrt(padR ^ 2 - (p.arm.width / 2) ^ 2)
  local arm = cad.part {
    key = 'arm', name = 'Arm', color = CARBON, density = p.carbon,
    spec = ('%g mm reach, %g x %g mm carbon'):format(R, p.arm.width, ta),
    solids = {
      place(box(barEnd - r0, ta, p.arm.width), { (barEnd + r0) / 2, 0, 0 }),
      place(cyl(padR, ta), { R, 0, 0 }),
    },
  }
  local standoff = cad.part {
    key = 'standoff', name = 'Standoff', color = ALU, density = p.aluminium,
    spec = ('M3, %g mm aluminium'):format(plateGap),
    solids = { place(cyl(p.standoff.radius, plateGap), { 0, 0, 0 }) },
  }
  local sideW, sideH, sideL = 2, plateGap, 28
  local sidePlate = cad.part {
    key = 'side', name = 'Camera side plate', color = CARBON, density = p.carbon,
    spec = ('%g x %g mm, %g mm carbon'):format(sideL, sideH, sideW),
    solids = { place(box(sideW, sideH, sideL)) },
  }
  local top = cad.part {
    key = 'top', name = 'Top plate', color = CARBON, density = p.carbon,
    spec = ('%g x %g mm, %g mm carbon'):format(p.top.width, p.top.length, p.top.thickness),
    solids = { place(box(p.top.width, p.top.thickness, p.top.length), { 0, p.top.thickness / 2, 0 }) },
  }

  -- Bought parts, with catalogue masses.
  local motor = cad.part {
    key = 'motor', name = 'Motor', spec = p.motor.name, mass = p.motor.mass, color = 0xd23c3c,
    solids = {
      place(cyl(14, 4), { 0, 2, 0 }, nil, 0x2a2a2a),
      place(cyl(p.motor.radius, 14), { 0, 11, 0 }),
      place(cyl(2.5, 9), { 0, 22.5, 0 }, nil, STEEL),
    },
  }
  local function prop(dir)
    local blades = {}
    local hubR, chord, thick = 6, 13, 1.6
    local len = propRadius - hubR + 1
    -- `dir` 1 turns clockwise seen from above; the leading edge sits higher than the trailing one.
    local pitch = -dir * 0.26
    for j = 0, p.prop.blades - 1 do
      local a = 2 * pi * j / p.prop.blades
      local centre = cad.transform({ hubR - 1 + len / 2, 0, 0 }, nil, { { a, 0, 1, 0 } })
      blades[#blades + 1] = place(box(len, thick, chord), centre, { { a, 0, 1, 0 }, { pitch, 1, 0, 0 } })
    end
    blades[#blades + 1] = place(cyl(hubR, 7), { 0, 0, 0 })
    return cad.part {
      key = dir > 0 and 'prop-cw' or 'prop-ccw', name = dir > 0 and 'Propeller, CW' or 'Propeller, CCW',
      spec = p.prop.name, mass = p.prop.mass, color = dir > 0 and 0x66d9ef or 0xf92672, solids = blades,
    }
  end
  local propCW, propCCW = prop(1), prop(-1)
  local function screw(key, name, length, mass)
    return cad.part {
      key = key, name = name, spec = 'Steel socket head', mass = mass, color = STEEL,
      -- Origin on the head's bearing face; the shank points up.
      solids = { place(cyl(2.75, 3), { 0, -1.5, 0 }), place(cyl(1.5, length), { 0, length / 2, 0 }) },
    }
  end
  local frameScrew = screw('m3x8', 'M3 x 8 screw', 8, 0.55)
  local motorScrew = screw('m3x6', 'M3 x 6 screw', 6, 0.45)
  local postH = 18
  local post = cad.part {
    key = 'post', name = 'Stack post', spec = ('M3 nylon, %g mm'):format(postH), mass = 0.3, color = NYLON,
    solids = { place(cyl(2.5, postH), { 0, postH / 2, 0 }) },
  }
  local board = p.stack.board
  local esc = cad.part {
    key = 'esc', name = 'ESC', spec = '4-in-1, 45 A, 30.5 mm', mass = 14, color = 0x2f4fa8,
    solids = {
      place(box(board, 1.6, board)),
      place(box(7, 1.4, 7), { -9, 1.5, -9 }, nil, 0x111111),
      place(box(7, 1.4, 7), { 9, 1.5, -9 }, nil, 0x111111),
      place(box(7, 1.4, 7), { -9, 1.5, 9 }, nil, 0x111111),
      place(box(7, 1.4, 7), { 9, 1.5, 9 }, nil, 0x111111),
    },
  }
  local fc = cad.part {
    key = 'fc', name = 'Flight controller', spec = 'F7, 30.5 mm', mass = 8, color = 0x2e8b57,
    solids = { place(box(board, 1.6, board)), place(box(10, 1.4, 10), { 0, 1.5, 0 }, nil, 0x111111) },
  }
  local receiver = cad.part {
    key = 'rx', name = 'Receiver', spec = 'ELRS 2.4 GHz', mass = 1.5, color = 0x6a6a6a,
    solids = { place(box(12, 4, 18)) },
  }
  local camera = cad.part {
    key = 'camera', name = 'FPV camera', spec = '19 mm micro', mass = 6.5, color = 0x2a2a2a,
    solids = {
      place(box(19, 19, 20)),
      place(cyl(6.5, 8), { 0, 0, 14 }, { { pi / 2, 1, 0, 0 } }, 0x111111),
    },
  }
  local vtx = cad.part {
    key = 'vtx', name = 'Video transmitter', spec = '5.8 GHz, 20 x 30 mm', mass = 5, color = 0x8a6d3b,
    solids = { place(box(20, 5, 30)) },
  }
  local antenna = cad.part {
    key = 'antenna', name = 'Antenna', spec = '5.8 GHz lollipop', mass = 3, color = 0x222222,
    solids = { place(cyl(2, 40), { 0, 20, 0 }), place(sphere(6.5), { 0, 46, 0 }, nil, 0xe0e0e0) },
  }
  local pad = cad.part {
    key = 'pad', name = 'Battery pad', spec = 'Rubber, 30 x 65 mm', mass = 2, color = 0x555555,
    solids = { place(box(30, 1, 65)) },
  }
  local bs = p.battery.size
  local battery = cad.part {
    key = 'battery', name = 'Battery', spec = p.battery.name, mass = p.battery.mass, color = 0xfd971f,
    solids = {
      place(box(bs[1], bs[2], bs[3])),
      place(box(16, 8, 10), { 0, -bs[2] / 2 + 6, -bs[3] / 2 - 5 }, nil, 0xe6db74),
    },
  }
  local strapW = 20
  local strap = cad.part {
    key = 'strap', name = 'Battery strap', spec = 'Kevlar, 20 mm', mass = 3, color = 0x9f6ad4,
    solids = {
      place(box(bs[1] + 4, 1.5, strapW), { 0, bs[2] / 2 + 0.75, 0 }),
      place(box(1.5, bs[2] + 2, strapW), { bs[1] / 2 + 1.25, 0, 0 }),
      place(box(1.5, bs[2] + 2, strapW), { -bs[1] / 2 - 1.25, 0, 0 }),
    },
  }
  local nut = cad.part {
    key = 'nut', name = 'Prop nut', spec = 'M5 locknut', mass = 1.2, color = STEEL,
    solids = { place(cyl(4.5, 5)) },
  }

  -- Step 1: bottom plate, arms and the screws clamping them.
  asm:add(bottom, { step = 1, explode = { 0, -40, 0 } })
  local arms = {}
  for k = 0, 3 do
    local a = pi / 4 + k * pi / 2
    local dir = cad.transform({ 1, 0, 0 }, nil, { { a, 0, 1, 0 } })
    arms[k + 1] = { angle = a, dir = dir, motor = scale(dir, R) }
    asm:add(arm, { step = 1, at = { 0, tb + ta / 2, 0 }, turns = { { a, 0, 1, 0 } }, explode = scale(dir, 60) })
  end
  for _, a in ipairs(arms) do
    for _, r in ipairs { 18, 26 } do
      asm:add(frameScrew, { step = 1, at = add(scale(a.dir, r), { 0, 0, 0 }), explode = { 0, -70, 0 } })
    end
  end

  -- Step 2: standoffs, stack posts and the camera side plates.
  local sx, sz = p.standoff.x, p.standoff.z
  for _, c in ipairs { { sx, sz }, { -sx, sz }, { sx, -sz }, { -sx, -sz } } do
    asm:add(standoff, { step = 2, at = { c[1], tb + plateGap / 2, c[2] }, explode = { 0, 30, 0 } })
  end
  local h = p.stack.pattern / 2
  for _, c in ipairs { { h, h }, { -h, h }, { h, -h }, { -h, -h } } do
    asm:add(post, { step = 2, at = { c[1], armTop, c[2] }, explode = { 0, 45, 0 } })
  end
  local camZ = p.bottom.length / 2 - 12
  for _, s in ipairs { 1, -1 } do
    asm:add(sidePlate, { step = 2, at = { s * (19 / 2 + 1 + sideW / 2), tb + sideH / 2, camZ - 2 }, explode = { s * 40, 0, 0 } })
  end

  -- Step 3: motors and their screws, from below through the arm pads.
  for _, a in ipairs(arms) do
    asm:add(motor, { step = 3, at = { a.motor[1], armTop, a.motor[3] }, explode = add(scale(a.dir, 20), { 0, 60, 0 }) })
  end
  for _, a in ipairs(arms) do
    for j = 0, 3 do
      local q = pi / 4 + j * pi / 2
      asm:add(motorScrew, {
        step = 3, at = { a.motor[1] + 9.5 * math.cos(q), tb, a.motor[3] + 9.5 * math.sin(q) },
        explode = { 0, -50, 0 },
      })
    end
  end

  -- Step 4: ESC and flight controller on the stack, receiver behind it.
  asm:add(esc, { step = 4, at = { 0, armTop + 4, 0 }, explode = { 0, 60, 0 } })
  asm:add(fc, { step = 4, at = { 0, armTop + 12, 0 }, explode = { 0, 95, 0 } })
  asm:add(receiver, { step = 4, at = { 0, tb + 2, -40 }, explode = { 0, 0, -60 } })

  -- Step 5: camera between the side plates, video transmitter and antenna at the back.
  local tilt = 25 * pi / 180
  asm:add(camera, { step = 5, at = { 0, tb + 17, camZ }, turns = { { -tilt, 1, 0, 0 } }, explode = { 0, 0, 70 } })
  asm:add(vtx, { step = 5, at = { 0, topY - 3, -38 }, explode = { 0, 45, -55 } })
  asm:add(antenna, { step = 5, at = { 0, topSurface, -p.top.length / 2 + 4 }, turns = { { -pi / 4, 1, 0, 0 } }, explode = { 0, 60, -80 } })

  -- Step 6: top plate and its screws, from above into the standoffs.
  asm:add(top, { step = 6, at = { 0, topY, 0 }, explode = { 0, 120, 0 } })
  for _, c in ipairs { { sx, sz }, { -sx, sz }, { sx, -sz }, { -sx, -sz } } do
    asm:add(frameScrew, { step = 6, at = { c[1], topSurface, c[2] }, turns = { { pi, 1, 0, 0 } }, explode = { 0, 150, 0 } })
  end

  -- Step 7: pad, battery and strap.
  local bz = p.battery.offset
  asm:add(pad, { step = 7, at = { 0, topSurface + 0.5, bz }, explode = { 0, 160, 0 } })
  asm:add(battery, { step = 7, at = { 0, topSurface + 1 + bs[2] / 2, bz }, explode = { 0, 195, 0 } })
  asm:add(strap, { step = 7, at = { 0, topSurface + 1 + bs[2] / 2, bz }, explode = { 0, 240, 0 } })

  -- Step 8: propellers, "props out": the blades move outwards at the front, so the front
  -- right and back left ones turn clockwise seen from above.
  local propY = armTop + 21
  for k, a in ipairs(arms) do
    local front = a.motor[3] > 0
    local right = a.motor[1] < 0 -- looking forwards (+z) with y up, right is -x
    local dir = (front == right) and 1 or -1
    local inst = asm:add(dir > 0 and propCW or propCCW, {
      step = 8, at = { a.motor[1], propY, a.motor[3] }, explode = add(scale(a.dir, 20), { 0, 90, 0 }),
    })
    inst.spin = dir
    arms[k].spin = dir
  end
  for _, a in ipairs(arms) do
    asm:add(nut, { step = 8, at = { a.motor[1], propY + 6, a.motor[3] }, explode = add(scale(a.dir, 20), { 0, 115, 0 }) })
  end

  return { asm = asm, arms = arms, height = topSurface + 2 + bs[2] }
end

--- The numbers that follow from the design: masses, balance, clearance,
--- thrust-to-weight and a hover estimate.
function drone.performance(p, asm)
  local mass, cg = asm:massProperties()
  local made = 0
  for _, line in ipairs(asm:bom()) do
    if line.made then made = made + line.total end
  end
  local spacing = p.wheelbase / math.sqrt(2)
  local propD = p.prop.diameter * 25.4
  local g, rho = 9.81, 1.225
  local thrust = mass / 1000 * g / 4 -- N per rotor in a hover
  local area = pi * (propD / 2000) ^ 2 -- m^2 per rotor disc
  local ideal = thrust ^ 1.5 / math.sqrt(2 * rho * area) -- W per rotor
  local power = 4 * ideal / p.figureOfMerit / p.efficiency
  local energy = p.battery.cells * 3.7 * p.battery.capacity / 1000 -- Wh
  return {
    mass = mass,
    frame = made,
    cg = cg,
    spacing = spacing,
    clearance = spacing - propD,
    tw = 4 * p.motor.thrust / mass,
    idealPower = 4 * ideal,
    power = power,
    energy = energy,
    minutes = p.usable * energy / power * 60,
    discLoading = mass / 4 / (area * 1e4), -- g/cm^2
  }
end

return drone
