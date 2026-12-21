-- Shared staging and helpers of quick_eigen.py: the colours, `det_path_anim`,
-- `get_diag_rects`, `get_mod_mat`, `get_det_mod_mat`, and the camera. One
-- ThreeDScene plays every Scene class of the video: the 2D ones look straight
-- down on the xy plane (manim's 2D frame), the few 3D shots (spin
-- measurements, spinning spheres, a general direction) orbit the same space.
--
-- Adapted from 3Blue1Brown's "A quick trick for computing eigenvalues"
-- (_2021/quick_eigen.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local C = {}

C.COL_COLORS = { m.MAROON_B, m.MAROON_C }
C.EIGEN_COLORS = { m.TEAL_A, m.TEAL_D }
C.MEAN_COLOR = m.BLUE_B
C.PROD_COLOR = m.BLUE_D

--- '#rrggbb' of a manim colour, for `\textcolor`.
function C.hex(color)
  return string.format('#%06x', color)
end

--- `\textcolor{color}{tex}`.
function C.tc(color, tex)
  return '\\textcolor{' .. C.hex(color) .. '}{' .. tex .. '}'
end

C.L1 = C.tc(C.EIGEN_COLORS[1], '\\lambda_1')
C.L2 = C.tc(C.EIGEN_COLORS[2], '\\lambda_2')
C.LAMBDA = C.tc(C.EIGEN_COLORS[2], '\\lambda')
C.M = C.tc(C.MEAN_COLOR, 'm')
C.P = C.tc(C.PROD_COLOR, 'p')

--- manim's 2D camera: straight down on the xy plane, the whole frame.
function C.flat(scene)
  scene:set_camera_orientation({ phi = 0, theta = -90 * m.DEGREES, zoom = 1, focus = { 0, 0, 0 } })
end

--- RecapWrapper: the video shows VisualizeEigenvector and
--- EigenvalueEquationRearranging inside a screen (height 6.75, BLUE_B,
--- to_edge(DOWN, 0.25)) under the title "Quick review", on GREY_E. The scenes
--- draw full-frame in world space; the camera zooms out so their frame fills
--- the screen, and a HUD frame (grey surround, outline, title) covers the rest.
function C.recap_wrapper(scene)
  local h = 6.75
  local w = h * 16 / 9
  local cy = -4 + 0.25 + h / 2
  local z = h / 8
  scene:set_camera_orientation({ phi = 0, theta = -90 * m.DEGREES, zoom = z, focus = { 0, -cy / z, 0 } })
  local hud = m.VGroup()
  local big = 40
  local function grey(x0, y0, x1, y1)
    local r = m.Rectangle({ width = x1 - x0, height = y1 - y0, stroke_width = 0, fill_color = m.GREY_E, fill_opacity = 1 })
    r:move_to(m.vec((x0 + x1) / 2, (y0 + y1) / 2, 0))
    hud:add(r)
  end
  grey(-big, cy + h / 2, big, big)
  grey(-big, -big, big, cy - h / 2)
  grey(-big, cy - h / 2, -w / 2, cy + h / 2)
  grey(w / 2, cy - h / 2, big, cy + h / 2)
  local outline = m.Rectangle({ width = w, height = h, color = m.BLUE_B, stroke_width = 2 })
  outline:move_to(m.vec(0, cy, 0))
  local title = m.Text('Quick review'):set_width(3.8)
  title:to_edge(m.UP, 0.25)
  hud:add(outline, title)
  hud:fix_in_frame()
  scene:add(hud)
  return hud
end

--- Starts a Scene class: a section at video second `source`, a clean
--- screen and the flat camera.
function C.start(scene, name, source)
  scene:section(name, { source = source })
  scene:stop_ambient_camera_rotation()
  scene:clear()
  C.flat(scene)
end

--- A smooth path through `points` (Catmull-Rom, `n` samples per span).
function C.smooth_path(points, opts)
  local pts = {}
  for i = 1, #points do pts[i] = m.tovec(points[i]) end
  local out = {}
  local n = 12
  for i = 1, #pts - 1 do
    local p0, p1, p2, p3 = pts[math.max(1, i - 1)], pts[i], pts[i + 1], pts[math.min(#pts, i + 2)]
    for k = 0, n - 1 do
      local t = k / n
      local t2, t3 = t * t, t * t * t
      local p = (p1 * 2 + (p2 - p0) * t + (p0 * 2 - p1 * 5 + p2 * 4 - p3) * t2
        + (p1 * 3 - p0 - p2 * 3 + p3) * t3) * 0.5
      out[#out + 1] = { p[1], p[2], p[3] }
    end
  end
  local last = pts[#pts]
  out[#out + 1] = { last[1], last[2], last[3] }
  return m.VMobject(out, opts)
end

--- The flash tracing ad - bc over a 2x2 matrix mobject (`det_path_anim`).
function C.det_path_anim(matrix, run_time)
  local e = matrix:get_entries().submobjects
  local path = C.smooth_path({
    matrix:get_corner(m.UL), e[1]:get_center(), e[4]:get_center(), e[2]:get_center(), e[3]:get_center(),
    matrix:get_corner(m.DL),
  }, { stroke_color = m.BLUE, stroke_width = 3 })
  return m.VShowPassingFlash(path, { time_width = 1, run_time = run_time or 2, rate_func = m.linear })
end

--- Rectangles around the diagonal (or off-diagonal) entries.
function C.get_diag_rects(matrix, color, off_diagonal)
  local e = matrix:get_entries().submobjects
  local picks = off_diagonal and { e[2], e[3] } or { e[1], e[4] }
  local g = m.VGroup()
  for _, entry in ipairs(picks) do
    g:add(m.SurroundingRectangle(entry, { buff = m.SMALL_BUFF, color = color or C.MEAN_COLOR }))
  end
  return g
end

--- [[a - λ, b], [c, d - λ]] with the λs in the eigenvalue colour.
function C.get_mod_mat(rows, opts)
  opts = opts or {}
  return m.Matrix({
    { rows[1][1] .. ' - ' .. C.LAMBDA, rows[1][2] },
    { rows[2][1], rows[2][2] .. ' - ' .. C.LAMBDA },
  }, { h_buff = opts.h_buff or 2.0, v_buff = opts.v_buff or 0.8 })
end

--- "det( mod_mat )": the word, stretched parentheses and the matrix.
function C.get_det_mod_mat(mod_mat)
  local h = mod_mat:get_height()
  local lp = m.Tex('(')
  local rp = m.Tex(')')
  for _, p in ipairs({ lp, rp }) do p:stretch(2, 2):set_height(h) end
  lp:next_to(mod_mat, m.LEFT, m.SMALL_BUFF)
  rp:next_to(mod_mat, m.RIGHT, m.SMALL_BUFF)
  local parens = m.VGroup(lp, rp)
  local det = m.Tex('\\text{det}')
  det:next_to(parens, m.LEFT, m.MED_SMALL_BUFF)
  return m.VGroup(det, parens, mod_mat)
end

--- A row of separate Tex mobjects (real boxes each, unlike Tex parts, so
--- rectangles and `next_to` fit every piece), `buff` (0.1) apart.
function C.row(texs, buff, opts)
  local g = m.VGroup()
  for _, t in ipairs(texs) do g:add(type(t) == 'string' and m.Tex(t, opts) or t) end
  g:arrange(m.RIGHT, buff or 0.1)
  return g
end

--- A rectangle around the ink of Tex part `part` (parts have the whole
--- expression's box): `tex` typeset alone gives the size, the part's centre
--- the place. `opts` as for SurroundingRectangle.
function C.part_rect(part, tex, opts)
  local probe = m.Tex(tex, opts and opts.font_size and { font_size = opts.font_size } or nil)
  probe:move_to(part:get_center())
  return m.SurroundingRectangle(probe, opts)
end

C.PAULI_COLORS = { m.RED, m.GREEN, m.BLUE }

--- PauliMatrices.get_lhss_and_matrices: "sigma_x =" ... and the three
--- Pauli matrices, stacked, the group centred at 2 LEFT.
function C.pauli_lhss_and_matrices()
  local lhss, matrices = m.VGroup(), m.VGroup()
  for i, c in ipairs({ 'x', 'y', 'z' }) do
    lhss:add(m.Tex('\\sigma_' .. c .. ' = ', { color = C.PAULI_COLORS[i] }))
  end
  local rows = { { { '0', '1' }, { '1', '0' } }, { { '0', '-i' }, { 'i', '0' } }, { { '1', '0' }, { '0', '-1' } } }
  for _, r in ipairs(rows) do matrices:add(m.Matrix(r, { h_buff = 1.0, v_buff = 0.7 })) end
  lhss:arrange(m.DOWN, 2.5)
  for i = 1, 3 do
    matrices[i]:set_height(1.5)
    matrices[i]:next_to(lhss[i], m.RIGHT)
  end
  local group = m.VGroup(lhss, matrices)
  group:move_to(2 * m.LEFT)
  return lhss, matrices, group
end

--- Mesh lines of a sphere of `radius` at the origin whose poles lie on
--- `axis` (lines of latitude and longitude).
function C.sphere_mesh(radius, axis, color, n_lon, n_lat)
  local a = m.tovec(axis)
  a = a / math.sqrt(a[1] ^ 2 + a[2] ^ 2 + a[3] ^ 2)
  -- An orthonormal frame (u, v, a).
  local helper = math.abs(a[3]) < 0.9 and m.vec(0, 0, 1) or m.vec(1, 0, 0)
  local u = m.vec(helper[2] * a[3] - helper[3] * a[2], helper[3] * a[1] - helper[1] * a[3], helper[1] * a[2] - helper[2] * a[1])
  u = u / math.sqrt(u[1] ^ 2 + u[2] ^ 2 + u[3] ^ 2)
  local v = m.vec(a[2] * u[3] - a[3] * u[2], a[3] * u[1] - a[1] * u[3], a[1] * u[2] - a[2] * u[1])
  local g = m.VGroup()
  local style = { stroke_color = color, stroke_width = 1, stroke_opacity = 0.8 }
  for k = 0, (n_lon or 12) - 1 do
    local phi = 2 * math.pi * k / (n_lon or 12)
    local pts = {}
    for j = 0, 24 do
      local th = math.pi * j / 24
      local p = (u * math.cos(phi) + v * math.sin(phi)) * (radius * math.sin(th)) + a * (radius * math.cos(th))
      pts[#pts + 1] = { p[1], p[2], p[3] }
    end
    g:add(m.VMobject(pts, style))
  end
  for j = 1, (n_lat or 6) - 1 do
    local th = math.pi * j / (n_lat or 6)
    local pts = {}
    for k = 0, 36 do
      local phi = 2 * math.pi * k / 36
      local p = (u * math.cos(phi) + v * math.sin(phi)) * (radius * math.sin(th)) + a * (radius * math.cos(th))
      pts[#pts + 1] = { p[1], p[2], p[3] }
    end
    g:add(m.VMobject(pts, style))
  end
  return g
end

--- "m +- sqrt(m^2 - p)" as a row of whole Tex mobjects (a radical can't be
--- split into Tex parts): `mean`, `pm` and `sqrt`, where `formula:sqrt_tex(
--- show_mean, show_prod)` makes the radical with either inner piece hidden
--- (same size, so it can replace `sqrt` in place), and `inner_rect('mean' |
--- 'prod', opts)` a rectangle around an inner piece. `mean_tex`/`prod_tex`
--- are TeX (coloured); `opts.font_size`, `opts.lhs` (TeX put in front).
function C.mp_formula(mean_tex, prod_tex, opts)
  opts = opts or {}
  local fo = opts.font_size and { font_size = opts.font_size } or nil
  local function sqrt_tex(show_mean, show_prod)
    local mt = show_mean and mean_tex or ('\\phantom{' .. mean_tex .. '}')
    local pt = show_prod and prod_tex or ('\\phantom{' .. prod_tex .. '}')
    return m.Tex('\\sqrt{\\,' .. mt .. '^2 - ' .. pt .. '}', fo)
  end
  local items = {}
  if opts.lhs then items[#items + 1] = m.Tex(opts.lhs, fo) end
  local mean = m.Tex(mean_tex, fo)
  local pm = m.Tex('\\pm', fo)
  local sqrt = sqrt_tex(true, true)
  items[#items + 1] = mean
  items[#items + 1] = pm
  items[#items + 1] = sqrt
  local row = C.row(items, 0.12)
  row.lhs = opts.lhs and items[1] or nil
  row.mean, row.pm, row.sqrt = mean, pm, sqrt
  function row:sqrt_tex(show_mean, show_prod)
    local t = sqrt_tex(show_mean, show_prod)
    t:move_to(self.sqrt)
    return t
  end
  function row:inner_rect(which, ropts)
    local content = m.Tex('\\,' .. mean_tex .. '^2 - ' .. prod_tex, fo)
    local lo, hi = self.sqrt:get_bounds()
    local sign = (hi[1] - lo[1]) - content:get_width()
    local y = lo[2] + content:get_height() / 2
    local probe
    if which == 'mean' then
      probe = m.Tex(mean_tex, fo)
      probe:move_to(m.vec(lo[1] + sign + 0.08 + probe:get_width() / 2, y, 0))
    else
      probe = m.Tex(prod_tex, fo)
      probe:move_to(m.vec(hi[1] - probe:get_width() / 2, y, 0))
    end
    return m.SurroundingRectangle(probe, ropts)
  end
  return row
end

--- The screen's mobjects, to `resume` after a cutaway.
function C.stash(scene)
  local saved = {}
  for i, mob in ipairs(scene.mobjects) do saved[i] = mob end
  return saved
end

--- Clears the scene and puts `saved` back as it was.
function C.resume(scene, saved)
  scene:clear()
  scene.mobjects = {}
  for i, mob in ipairs(saved) do scene.mobjects[i] = mob end
  scene:add()
end

--- Animations turning `creatures` to look at `target` (with `mode`).
function C.look(creatures, target, mode)
  local out = {}
  for _, c in ipairs(creatures) do
    if mode then
      out[#out + 1] = c:animate():change(mode, target)
    else
      out[#out + 1] = c:animate():look_at(target)
    end
  end
  return out
end

--- The students' moods (`modes`) and gaze at `target`, as animations
--- (manim's `self.change_students(...)` inside a play).
function C.change_students(staging, modes, target)
  local out = {}
  for i, s in ipairs(staging:get_students()) do
    local mode = modes[i]
    if target then
      out[#out + 1] = s:animate():change(mode, target)
    else
      out[#out + 1] = s:animate():change_mode(mode)
    end
  end
  return out
end

--- `play(list..., opts)` for a list of animations plus extras.
function C.play(scene, ...)
  local args = {}
  for _, x in ipairs({ ... }) do
    if type(x) == 'table' and getmetatable(x) == nil and x[1] ~= nil then
      for _, a in ipairs(x) do args[#args + 1] = a end
    else
      args[#args + 1] = x
    end
  end
  scene:play(unpack(args))
end

return C
