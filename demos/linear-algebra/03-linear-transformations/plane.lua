-- Drawing a 2D plane on the 3D floor: (x, y) sits at (x, 0, -y).

local plane = {}

--- The 3x3 world matrix applying the 2x2 matrix M to the floor.
function plane.world(M)
  local a, b, c, d = M(1, 1), M(1, 2), M(2, 1), M(2, 2)
  return { { a, 0, -b }, { 0, 1, 0 }, { -c, 0, d } }
end

--- Grid lines from -4 to 4, mapped through M, `width` thick.
function plane.grid(pl, M, width)
  local extent = 4
  pl:push()
  pl:transform(plane.world(M))
  for k = -extent, extent do
    pl:box(0, 0, -k, 2 * extent, width / 3, width)
    pl:box(k, 0, 0, width, width / 3, 2 * extent)
  end
  pl:pop()
end

--- An arrow from the origin to (x, y): a shaft and a cone for the tip.
function plane.arrow(pl, x, y, opts)
  local length = math.sqrt(x * x + y * y)
  if length < 1e-6 then return end
  local tip = math.min(0.3, length / 2)
  pl:push()
  -- Lay the arrow's y axis along (x, 0, -y).
  pl:rotate(math.atan2(y, x), 0, 1, 0)
  pl:rotate(-math.pi / 2, 0, 0, 1)
  pl:cylinder(0, (length - tip) / 2, 0, 0.05, length - tip, opts)
  pl:cone(0, length - tip, 0, 0.12, tip, opts)
  pl:pop()
end

return plane
