-- A small parametric CAD kernel: parts built from solids whose volumes are
-- known, assemblies of placed part instances, mass properties and a bill of
-- materials. Lengths are millimetres and masses grams; the scene draws in
-- centimetres. Part of the Traceability quadcopter chapter (CC BY-NC-SA 4.0,
-- see demos/LICENSE).

local cad = {}

--- Scene units (centimetres) per millimetre.
cad.MM = 0.1

local pi = math.pi

--- A box `w` (x) by `h` (y) by `d` (z), centred.
function cad.box(w, h, d)
  return { kind = 'box', w = w, h = h, d = d, volume = w * h * d, centroid = 0 }
end

--- A cylinder along y, centred.
function cad.cylinder(r, h)
  return { kind = 'cylinder', r = r, h = h, volume = pi * r * r * h, centroid = 0 }
end

--- A cone along y with its base centre at the origin, apex up.
function cad.cone(r, h)
  return { kind = 'cone', r = r, h = h, volume = pi * r * r * h / 3, centroid = h / 4 }
end

--- A sphere, centred.
function cad.sphere(r)
  return { kind = 'sphere', r = r, volume = 4 / 3 * pi * r ^ 3, centroid = 0 }
end

--- Rotates `p` by `angle` radians about the unit axis `a` (Rodrigues).
local function rotate(p, angle, a)
  local c, s = math.cos(angle), math.sin(angle)
  local dot = a[1] * p[1] + a[2] * p[2] + a[3] * p[3]
  local cx = a[2] * p[3] - a[3] * p[2]
  local cy = a[3] * p[1] - a[1] * p[3]
  local cz = a[1] * p[2] - a[2] * p[1]
  return {
    p[1] * c + cx * s + a[1] * dot * (1 - c),
    p[2] * c + cy * s + a[2] * dot * (1 - c),
    p[3] * c + cz * s + a[3] * dot * (1 - c),
  }
end

--- Applies a placement: `turns` (a list of `{ angle, ax, ay, az }`, the way
--- successive pl:rotate calls compose) then the translation `at`.
function cad.transform(p, at, turns)
  for i = #(turns or {}), 1, -1 do
    local t = turns[i]
    local n = math.sqrt(t[2] ^ 2 + t[3] ^ 2 + t[4] ^ 2)
    p = rotate(p, t[1], { t[2] / n, t[3] / n, t[4] / n })
  end
  at = at or { 0, 0, 0 }
  return { p[1] + at[1], p[2] + at[2], p[3] + at[3] }
end

--- A solid placed in its part's frame; `color` overrides the part's colour.
function cad.place(solid, at, turns, color)
  return { solid = solid, at = at or { 0, 0, 0 }, turns = turns or {}, color = color }
end

--- Defines a part. `def` fields: `key` (BOM key), `name`, `spec` (BOM text),
--- `color`, `solids` (placed solids), and either `density` (g/cm^3: a part
--- made from stock, its mass computed from the volume) or `mass` (grams: a
--- bought part, the catalogue mass). Solids of one part must not overlap.
function cad.part(def)
  local volume, moment = 0, { 0, 0, 0 }
  for _, s in ipairs(def.solids) do
    local c = cad.transform({ 0, s.solid.centroid, 0 }, s.at, s.turns)
    volume = volume + s.solid.volume
    for i = 1, 3 do
      moment[i] = moment[i] + s.solid.volume * c[i]
    end
  end
  def.volume = volume
  def.centroid = { moment[1] / volume, moment[2] / volume, moment[3] / volume }
  def.made = def.density ~= nil
  if def.made then def.mass = volume / 1000 * def.density end
  assert(def.mass, def.name .. ': a part needs a density or a mass')
  return def
end

local Assembly = {}
Assembly.__index = Assembly

--- An empty assembly.
function cad.assembly()
  return setmetatable({ instances = {} }, Assembly)
end

--- Places `part` in the assembly. `opts`: `at` (mm), `turns`, `step`
--- (assembly step), `explode` (mm, the direction it moves in exploded views).
function Assembly:add(part, opts)
  opts = opts or {}
  local inst = {
    part = part,
    at = opts.at or { 0, 0, 0 },
    turns = opts.turns or {},
    step = opts.step or 1,
    explode = opts.explode or { 0, 0, 0 },
  }
  self.instances[#self.instances + 1] = inst
  return inst
end

--- Where an instance's centre of mass sits in the assembly frame.
function cad.centre(inst)
  return cad.transform(inst.part.centroid, inst.at, inst.turns)
end

--- Total mass and centre of mass of the assembly.
function Assembly:massProperties()
  local mass, moment = 0, { 0, 0, 0 }
  for _, inst in ipairs(self.instances) do
    local c = cad.centre(inst)
    mass = mass + inst.part.mass
    for i = 1, 3 do
      moment[i] = moment[i] + inst.part.mass * c[i]
    end
  end
  return mass, { moment[1] / mass, moment[2] / mass, moment[3] / mass }
end

--- The bill of materials: one line per part, in order of first use, with
--- the item number, quantity, unit and line mass and the step it enters.
function Assembly:bom()
  local lines, byKey = {}, {}
  for _, inst in ipairs(self.instances) do
    local p = inst.part
    local line = byKey[p.key]
    if not line then
      line = { item = #lines + 1, key = p.key, name = p.name, spec = p.spec, made = p.made, unit = p.mass, qty = 0, step = inst.step, first = inst }
      lines[#lines + 1] = line
      byKey[p.key] = line
    end
    assert(line.unit == p.mass, 'two parts share the BOM key ' .. p.key)
    line.qty = line.qty + 1
  end
  for _, line in ipairs(lines) do
    line.total = line.qty * line.unit
  end
  return lines
end

local function drawSolid(pl, s, name)
  local m = cad.MM
  local k = s.kind
  if k == 'box' then
    pl:box(0, 0, 0, s.w * m, s.h * m, s.d * m, { name = name })
  elseif k == 'cylinder' then
    pl:cylinder(0, 0, 0, s.r * m, s.h * m, { name = name })
  elseif k == 'cone' then
    pl:cone(0, 0, 0, s.r * m, s.h * m, { name = name })
  elseif k == 'sphere' then
    pl:sphere(0, 0, 0, s.r * m, { name = name })
  end
end

local function applyTurns(pl, turns)
  for _, t in ipairs(turns) do
    pl:rotate(t[1], t[2], t[3], t[4])
  end
end

--- Draws one part at the current transform.
function cad.drawPart(pl, part)
  local m = cad.MM
  for _, s in ipairs(part.solids) do
    pl:setColor(s.color or part.color or 0x888888)
    pl:push()
    pl:translate(s.at[1] * m, s.at[2] * m, s.at[3] * m)
    applyTurns(pl, s.turns)
    drawSolid(pl, s.solid, part.name)
    pl:pop()
  end
end

--- Draws the assembly. `pose(inst)` returns nil to hide an instance, or an
--- offset in mm and an extra list of turns applied in the part's own frame.
function Assembly:draw(pl, pose)
  local m = cad.MM
  for _, inst in ipairs(self.instances) do
    local offset, spin = pose(inst)
    if offset then
      pl:push()
      pl:translate((inst.at[1] + offset[1]) * m, (inst.at[2] + offset[2]) * m, (inst.at[3] + offset[3]) * m)
      applyTurns(pl, inst.turns)
      if spin then applyTurns(pl, spin) end
      cad.drawPart(pl, inst.part)
      pl:pop()
    end
  end
end

return cad
