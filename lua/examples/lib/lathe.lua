-- Surfaces of revolution from a profile of (r, y) points.

local lathe = {}

--- Parses `r,y` lines; lines that are not two numbers (a header) are skipped.
function lathe.parse(csv)
  local points = {}
  for line in csv:gmatch('[^\r\n]+') do
    local r, y = line:match('^%s*([^,]+),%s*([^,]+)%s*$')
    r, y = tonumber(r), tonumber(y)
    if r and y then points[#points + 1] = { r = r, y = y } end
  end
  assert(#points >= 2, 'a profile needs at least two points')
  return points
end

--- The volume enclosed by turning the profile about the y axis: a sum of
--- conical frustums.
function lathe.volume(points)
  local v = 0
  for i = 2, #points do
    local a, b = points[i - 1], points[i]
    v = v + math.pi * (b.y - a.y) * (a.r * a.r + a.r * b.r + b.r * b.r) / 3
  end
  return math.abs(v)
end

--- `fn(u, v)` for pass:surface: u is the angle, v runs from 0 to #points - 1
--- along the profile, linearly between points. `scale` widens the radius.
function lathe.surface(points, scale)
  return function(u, v)
    local i = math.min(math.floor(v), #points - 2)
    local t = v - i
    local a, b = points[i + 1], points[i + 2]
    local r = (a.r + (b.r - a.r) * t) * scale
    local y = a.y + (b.y - a.y) * t
    return r * math.cos(u), y, -r * math.sin(u)
  end
end

return lathe
