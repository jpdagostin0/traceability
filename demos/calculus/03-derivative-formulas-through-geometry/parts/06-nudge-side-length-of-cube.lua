-- NudgeSideLengthOfCube: x^3 as a cube's volume; nudging the side by dx
-- adds three thin slabs, three bars and a tiny corner cube; the slabs give
-- 3x^2 dx, the rest are multiples of dx^2, and df/dx = 3x^2. A 2D scene:
-- the prisms are rectangles turned in 3D, seen straight on.
--
-- manim replays the scene with dx = 0.02 and morphs into it at two
-- moments (`shrink_dx`); here the replay runs first on a scratch scene
-- that skips animations and keeps copies of its screen at those moments.
--
-- Adapted from 3Blue1Brown's "Derivative formulas through geometry"
-- (_2017/eoc/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local X_RADIUS = m.FRAME_WIDTH / 2

local CONFIG = {
  x_color = m.BLUE, dx_color = m.GREEN, df_color = m.YELLOW,
  x = 3, dx = 0.2, alt_dx = 0.02,
  pose_angle = math.pi / 12, pose_axis = m.UP + m.RIGHT,
  small_piece_scaling_factor = 0.7,
}

local function rotate_vector(v, angle)
  local c, s = math.cos(angle), math.sin(angle)
  return m.vec(v[1] * c - v[2] * s, v[1] * s + v[2] * c, v[3])
end

--- A box `width` x `height` x `depth`: a front rectangle and four sides
--- turned back from its edges.
local function get_prism(width, height, depth)
  local function rect(w, h)
    return m.Rectangle({ width = w, height = h, fill_color = m.YELLOW, fill_opacity = 0.4,
      stroke_color = m.WHITE, stroke_width = 0.1 })
  end
  local front = rect(width, height)
  local face = m.VGroup(front)
  for _, vect in ipairs({ m.LEFT, m.RIGHT, m.UP, m.DOWN }) do
    local side
    if vect == m.LEFT or vect == m.RIGHT then side = rect(depth, height) else side = rect(width, depth) end
    side:next_to(front, vect, 0)
    side:rotate(math.pi / 2, { axis = rotate_vector(vect, -math.pi / 2), about_point = front:get_critical_point(vect) })
    face:add(side)
  end
  return face
end

local function length_over_dim(mob, dim)
  local lo, hi = mob:get_bounds()
  return hi[dim] - lo[dim]
end

local function run(scene, cfg, states)
  local c = {}
  for k, v in pairs(CONFIG) do c[k] = v end
  for k, v in pairs(cfg or {}) do c[k] = v end
  local recursing = states ~= nil
  states = states or {}
  local alt_states
  if not recursing then
    local ghost = m.Scene()
    ghost:force_skipping()
    alt_states = {}
    run(ghost, { dx = c.alt_dx }, alt_states)
  end
  local function section(name, source)
    if not recursing then scene:section(name, { source = source }) end
  end
  local function pose(mob) return mob:rotate(c.pose_angle, { axis = c.pose_axis }) end
  local function unpose(mob) return mob:rotate(-c.pose_angle, { axis = c.pose_axis }) end
  local function get_cube()
    local cube = get_prism(c.x, c.x, c.x)
    cube:set_fill(m.BLUE, 0.3)
    cube:set_stroke(m.WHITE, 1)
    return cube
  end
  local function get_dv_pieces(cube, dx)
    local pieces = m.VGroup()
    for _, v in ipairs({ { 0, 0, 1 }, { 0, 1, 0 }, { 0, 1, 1 }, { 1, 0, 0 }, { 1, 0, 1 }, { 1, 1, 0 }, { 1, 1, 1 } }) do
      local args = {}
      for i = 1, 3 do args[i] = v[i] == 0 and c.x or dx end
      local piece = get_prism(args[1], args[2], args[3])
      piece:next_to(cube, m.vec(v[1], v[2], v[3]), 0)
      local n = v[1] + v[2] + v[3]
      piece.type = n == 1 and 'face' or n == 2 and 'bar' or 'corner_cube'
      pieces:add(piece)
    end
    return pieces
  end
  local function by_type(pieces, kind)
    local g = m.VGroup()
    for _, p in ipairs(pieces.submobjects) do if p.type == kind then g:add(p) end end
    return g
  end

  --- Copies of the screen into `states[name]`; at full speed, everything
  --- morphs into the dx = 0.02 replay's screen there (and back with `restore`).
  local function shrink_dx(name, restore)
    local screen = { unpack(scene.mobjects) }
    local mobjects = {}
    for _, mob in ipairs(scene.mobjects) do if mob.copy then mobjects[#mobjects + 1] = mob end end
    local copies = {}
    for i, mob in ipairs(mobjects) do copies[i] = mob:copy() end
    states[name] = copies
    if recursing then return end
    local targets = alt_states[name]
    local movers
    if restore ~= false then
      movers = copies
      for _, mob in ipairs(movers) do mob:save_state() end
      scene:remove(unpack(mobjects))
      scene:add(unpack(movers))
    else
      movers = mobjects
    end
    local anims = {}
    -- Pair by shape (kind and submobject count) in screen order: the
    -- replay skips animations, so a few mobjects join its screen in
    -- another order than here.
    local function sig(mob) return (mob.kind or '') .. '/' .. #mob.submobjects end
    local used = {}
    for _, mob in ipairs(movers) do
      for j, target in ipairs(targets) do
        if not used[j] and sig(target) == sig(mob) then
          used[j] = true
          anims[#anims + 1] = m.Transform(mob, target)
          break
        end
      end
    end
    scene:play(unpack(anims))
    scene:wait()
    if restore ~= false then
      local back = {}
      for _, mob in ipairs(movers) do back[#back + 1] = m.Restore(mob) end
      scene:play(unpack(back))
      -- manim's `self.mobjects = mobjects`: the screen list as it was, so
      -- the next shrink pairs mobjects with the replay's in the same order
      -- (re-adding them one by one broke up groups holding pieces).
      scene:remove(unpack(movers))
      scene.mobjects = screen
      scene:_checkpoint()
    end
  end

  -- add_title
  local title = m.Tex('f(x) = x^3')
  title:shift(m.LEFT * X_RADIUS / 2)
  title:to_edge(m.UP)
  scene:play(m.Write(title))
  scene:wait()

  -- introduce_cube
  section('The new volume', 290)
  local cube = get_cube()
  cube:to_edge(m.LEFT, 2 * m.LARGE_BUFF)
  cube:shift(m.DOWN)
  local dv_pieces = get_dv_pieces(cube, c.dx)
  local alt_dv_pieces = get_dv_pieces(cube, 0)
  alt_dv_pieces:set_fill(nil, 0)
  local function brace(mob, tex, stretch)
    local b = m.Brace(mob, m.LEFT)
    if stretch then b:stretch(stretch, 2) end
    b:scale(0.95)
    b:rotate(-math.pi / 96)
    b:shift((m.UP + m.LEFT) * 0.3)
    local label = m.Tex(tex):next_to(b, m.LEFT, m.SMALL_BUFF)
    return m.VGroup(b, label)
  end
  local x_brace = brace(cube, 'x')
  local dx_brace = brace(dv_pieces[2], 'dx', 1.5)
  local cube_group = m.VGroup(cube, dv_pieces, alt_dv_pieces)
  pose(cube_group)

  scene:play(m.DrawBorderThenFill(cube))
  scene:play(m.GrowFromCenter(x_brace))
  scene:wait()
  scene:play(m.Transform(alt_dv_pieces, dv_pieces))
  scene:remove(alt_dv_pieces)
  scene:add(dv_pieces)
  scene:play(m.GrowFromCenter(dx_brace))
  scene:wait()
  local spread = {}
  for _, piece in ipairs(dv_pieces.submobjects) do
    spread[#spread + 1] = piece:animate():shift((piece:get_center() - cube:get_center()) * 0.5)
  end
  spread[#spread + 1] = dx_brace:animate():shift(m.UP * 0.7)
  scene:play(unpack(spread))
  scene:wait()
  local faces, bars, corner_cube = by_type(dv_pieces, 'face'), by_type(dv_pieces, 'bar'),
    by_type(dv_pieces, 'corner_cube')

  -- write_df_equation
  section('Three thin square faces', 313)
  local function organize_faces(group)
    unpose(group)
    for _, face in ipairs(group.submobjects) do
      local d = { length_over_dim(face, 1), length_over_dim(face, 2), length_over_dim(face, 3) }
      if d[1] <= d[2] and d[1] <= d[3] then
        face:rotate(math.pi / 2, { axis = m.DOWN })
      elseif d[2] <= d[3] then
        face:rotate(math.pi / 2, { axis = m.RIGHT })
      end
    end
    group:arrange(m.OUT, m.LARGE_BUFF)
    return pose(group)
  end
  local function organize_bars(group)
    unpose(group)
    for _, bar in ipairs(group.submobjects) do
      local d = { length_over_dim(bar, 1), length_over_dim(bar, 2), length_over_dim(bar, 3) }
      if d[1] >= d[2] and d[1] >= d[3] then
        bar:rotate(math.pi / 2, { axis = m.OUT })
      elseif d[3] >= d[2] then
        bar:rotate(math.pi / 2, { axis = m.LEFT })
      end
    end
    group:arrange(m.OUT, m.LARGE_BUFF)
    return pose(group)
  end
  local df_equation = m.VGroup(m.Tex('df'), m.Tex('='), organize_faces(faces:copy()), m.Tex('+'),
    organize_bars(bars:copy()), m.Tex('+'), corner_cube:copy())
  local df, equals, e_faces, plus1, e_bars, plus2, e_corner = df_equation[1], df_equation[2], df_equation[3],
    df_equation[4], df_equation[5], df_equation[6], df_equation[7]
  df:set_color(c.df_color)
  for _, mob in ipairs({ e_faces, e_bars, e_corner }) do mob:scale(c.small_piece_scaling_factor) end
  e_faces:set_fill(nil, 0.3)
  df_equation:arrange(m.RIGHT)
  df_equation:next_to(m.ORIGIN, m.RIGHT)
  df_equation:to_edge(m.UP)
  local faces_brace = m.Brace(e_faces, m.DOWN)
  local derivative = faces_brace:get_tex('3x^2', '\\, dx')
  local extras_brace = m.Brace(m.VGroup(e_bars, e_corner), m.DOWN)
  local ignore_text = m.TexText('Multiple \\\\ of $dx^2$')
  ignore_text:scale(0.7)
  ignore_text:next_to(extras_brace, m.DOWN, m.SMALL_BUFF)
  local x_squared_dx = m.Tex('x^2', '\\, dx')

  local function grab_pieces(start_pieces, end_pieces, to_write)
    local anims = {}
    for _, piece in ipairs(start_pieces.submobjects) do
      piece:generate_target()
      piece.target:rotate(math.pi / 12, { axis = piece:get_center() - cube:get_center() })
      piece.target:set_color(m.RED)
      anims[#anims + 1] = m.MoveToTarget(piece, { rate_func = m.wiggle })
    end
    scene:play(unpack(anims))
    scene:wait()
    local moving = start_pieces:copy()
    if to_write then
      scene:play(m.Transform(moving, end_pieces), m.Write(to_write))
    else
      scene:play(m.Transform(moving, end_pieces))
    end
    scene:remove(moving)
    scene:add(end_pieces)
  end

  scene:play(m.Write(df), m.Write(equals))
  grab_pieces(faces, e_faces)
  scene:wait()
  shrink_dx('Faces are introduced')
  section('Each has volume x squared dx', 333)
  local face = faces[1]
  face:save_state()
  scene:play(face:animate():shift(m.RIGHT * X_RADIUS))
  x_squared_dx:next_to(face, m.LEFT)
  scene:play(m.Write(x_squared_dx, { run_time = 1 }))
  scene:wait()
  local sides = { face[1], m.VGroup(face[2], face[3], face[4], face[5]) }
  for k = 1, 2 do
    scene:play(x_squared_dx[k]:animate({ rate_func = m.there_and_back }):set_color(m.RED),
      sides[k]:animate({ rate_func = m.there_and_back }):set_color(m.RED))
    scene:wait()
  end
  scene:play(m.Restore(face), m.ReplacementTransform(x_squared_dx, derivative), m.GrowFromCenter(faces_brace))
  scene:wait()
  section('Slivers along the edges', 347)
  grab_pieces(bars, e_bars, plus1)
  grab_pieces(corner_cube, e_corner, plus2)
  scene:play(m.GrowFromCenter(extras_brace), m.Write(ignore_text))
  scene:wait()
  local faders = {}
  for _, mob in ipairs({ plus1, e_bars, plus2, e_corner, extras_brace, ignore_text }) do
    faders[#faders + 1] = mob:animate():fade(0.7)
  end
  scene:play(unpack(faders))
  scene:wait()

  -- write_derivative
  section('The derivative of x cubed', 359)
  local df2, equals2 = df:copy(), equals:copy()
  local df_equals = m.VGroup(df2, equals2)
  local deriv = derivative:copy()
  deriv:generate_target()
  deriv.target:shift(m.DOWN * 2)
  local extra_stuff = m.Tex('+(\\dots)', 'dx^2')
  extra_stuff:next_to(deriv.target, m.RIGHT)
  scene:play(m.MoveToTarget(deriv), df_equals:animate():next_to(deriv.target, m.LEFT):shift(m.DOWN * 0.07))
  scene:play(m.Write(extra_stuff))
  scene:wait()

  local frac_line = m.Tex('-')
  frac_line:stretch_to_fit_width(df2:get_width())
  frac_line:move_to(df2)
  -- The dx under df, the extra terms over dx: built in place and morphed
  -- into, as manim moves the TeX pieces.
  local three_x_squared = m.Tex('3x^2'):move_to(deriv[1])
  local dx_under = m.Tex('dx'):next_to(frac_line, m.DOWN, m.SMALL_BUFF)
  local extra_target = m.Tex('+(\\dots)', '\\frac{dx^2}{dx}'):next_to(three_x_squared, m.RIGHT)
  scene:play(m.FadeIn(frac_line), df2:animate({ path_arc = -math.pi }):next_to(frac_line, m.UP, m.SMALL_BUFF),
    m.ReplacementTransform(deriv[2], dx_under, { path_arc = -math.pi }),
    m.ReplacementTransform(extra_stuff, extra_target, { path_arc = -math.pi }))
  scene:wait()
  local leftover = m.Tex('+(\\dots)', 'dx'):next_to(three_x_squared, m.RIGHT)
  scene:play(m.ReplacementTransform(extra_target, leftover))
  scene:wait()
  shrink_dx('Derivative is written', false)
  scene:play(leftover:animate():fade(0.7))
  scene:wait(2)

  local back = {}
  for _, group in ipairs({ faces, bars, corner_cube }) do
    for _, mob in ipairs(group.submobjects) do
      back[#back + 1] = mob:animate():shift((mob:get_center() - cube:get_center()) * (-1 / 3))
    end
  end
  back[#back + 1] = dx_brace:animate():shift(m.DOWN * 0.7)
  scene:play(unpack(back))
  scene:wait()
end

return function(scene)
  scene:section('A cube of side x', { source = 281 })
  scene:clear()
  run(scene, {})
end
