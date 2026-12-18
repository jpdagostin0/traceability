-- Normal modes of a chain of masses and springs, from mat.eig.
--
-- N equal masses joined by equal springs between two walls: the stiffness
-- matrix K is tridiagonal, its eigenvectors are the mode shapes and the
-- square roots of its eigenvalues the angular frequencies. The timeline
-- plays the first three modes in turn, then all three together. The
-- frequencies and their error against the closed form go to the Console.

local N = 9
local SPEED = 4

local shapes, omega, mode

function pipeline.conf(t)
  t.title = 'Normal modes'
  t.description = 'A row of masses joined by springs between two walls, vibrating in each of its first three normal modes and then in all three at once.'
  t.timeline.duration = 16
end

function pipeline.load()
  local off = mat.ones(N - 1, 1)
  local K = 2 * mat.eye(N) - mat.diag(off, 1) - mat.diag(off, -1)
  local d, V = K:eig()
  omega = mat.sqrt(d)
  shapes = V
  -- Start every mode upwards on the first mass.
  for k = 1, N do
    if V:get(1, k) < 0 then
      shapes:setsub(':', k, -V:col(k))
    end
  end

  print('K =')
  print(K)
  print('angular frequencies:')
  print(omega.T)
  local exact = mat.map(mat.range(1, N).T, function(k)
    return 2 * math.sin(k * math.pi / (2 * (N + 1)))
  end)
  local error = mat.max(mat.abs(omega - exact))
  print('largest error against 2 sin(k pi / 2(N + 1)):', error)

  -- 0 plays the three modes together.
  mode = pipeline.timeline.track('mode', {
    { 0, 1 }, { 4, 2, 'step' }, { 8, 3, 'step' }, { 12, 0, 'step' },
  })
end

--- Displacements of the masses at time `t`, a column.
local function displacement(t)
  local k = math.floor(mode:get() + 0.5)
  if k > 0 then
    return shapes:col(k) * math.cos(omega:get(k) * t * SPEED)
  end
  local x = mat.zeros(N, 1)
  for j = 1, 3 do
    x = x + shapes:col(j) * (math.cos(omega:get(j) * t * SPEED) / j)
  end
  return x
end

function pipeline.draw(pl)
  local wall = (N + 1) / 2
  local px = mat.range(1, N).T - wall
  local py = 1.5 * displacement(pipeline.timeline.getTime())

  pl:setColor(0x75715e)
  pl:box(-wall - 0.05, 0, 0, 0.1, 1.6, 1.2, { name = 'wall' })
  pl:box(wall + 0.05, 0, 0, 0.1, 1.6, 1.2, { name = 'wall' })

  -- The springs: a thin tube through the walls and the masses, sampled
  -- once per tessellation column.
  local columns = 160
  local tx = mat.linspace(-wall, wall, columns + 1)
  local ty = mat.interp1(mat.vertcat(-wall, px, wall), mat.vertcat(0, py, 0), tx) --[[@as Matrix]]
  pl:setColor(0x66d9ef)
  pl:surface(function(u, v)
    local k = math.floor(u * columns + 0.5) + 1
    local a = 2 * math.pi * v
    return tx:get(k), ty:get(k) + 0.05 * math.cos(a), 0.05 * math.sin(a)
  end, { segments = { columns, 8 }, name = 'springs' })

  pl:setColor(0xf92672)
  for i = 1, N do
    pl:sphere(px:get(i), py:get(i), 0, 0.22, { name = 'm' .. i })
  end
end
