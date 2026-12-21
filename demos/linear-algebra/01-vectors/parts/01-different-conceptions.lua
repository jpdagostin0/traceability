-- DifferentConceptions: a vector and its coordinates, then the three
-- conceptions of vectors: the physics student's arrows, the CS student's
-- lists of numbers (the house example) and the mathematician's
-- generalisation. Pi creatures are stand-ins (see manim/creatures.lua); the
-- separate ThreeDVectorField clip is a projected 3D field here.
--
-- Adapted from 3Blue1Brown's "Vectors" (_2016/eola/chapter1.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local function intro_vector(scene)
  local plane = m.NumberPlane({ x_range = { -10, 10, 1 }, y_range = { -8, 8, 1 } })
  local labels = m.NumberPlane():add_coordinates()
  local vector = m.Vector(m.RIGHT + m.UP * 2, { color = m.YELLOW })
  local coordinates = m.vector_coordinate_label(vector)
  local symbol = m.Tex(C.VEC('v'))
  symbol:shift((m.RIGHT + m.UP) * 0.5)

  scene:play(m.ShowCreation(plane, { lag_ratio = 1, run_time = 3 }))
  scene:play(m.ShowCreation(vector))
  scene:play(m.Write(labels), m.Write(coordinates), m.Write(symbol))
  scene:wait(2)
  scene:play(m.FadeOut(plane), m.FadeOut(labels),
    vector:animate():shift(m.LEFT * 4 + m.UP),
    coordinates:animate():shift(m.RIGHT * 2.5 + m.DOWN * 0.5),
    symbol:animate():shift((m.UP + m.LEFT) * 0.5))
  return vector, symbol, coordinates
end

local function fade_all_but(scene, creatures, index)
  local anims = {}
  for i, pi in ipairs(creatures) do
    if i ~= index then anims[#anims + 1] = C.fade_to(m.VGroup(pi, pi.title), 0) end
  end
  scene:play(unpack(anims))
end

local function restore_creatures(scene, creatures)
  local anims = {}
  for _, pi in ipairs(creatures) do
    pi:change_mode('plain')
    anims[#anims + 1] = C.fade_to(m.VGroup(pi, pi.title), 1)
  end
  scene:play(unpack(anims))
end

--- ThreeDVectorField (a separate 3D clip in the video): a 7 x 7 x 7 grid
--- of arrows pointing away from the centre, coloured by length (blue,
--- green, yellow, red), seen in perspective from above.
local function three_d_vector_field()
  local field = m.VGroup()
  local az, el, dist = math.rad(-70), math.rad(25), 18
  local sa, ca, se, ce = math.sin(az), math.cos(az), math.sin(el), math.cos(el)
  local function project(x, y, z)
    -- Camera on the far side of -y, raised by `el`; nearer points spread.
    local sx = -sa * x + ca * y
    local sy = -ca * se * x - sa * se * y + ce * z
    local depth = ca * ce * x + sa * ce * y + se * z
    local f = dist / (dist - depth)
    return m.vec(sx * f, sy * f, 0)
  end
  for x = -3, 3 do
    for y = -3, 3 do
      for z = -3, 3 do
        local v = m.vec(x, y, z) * 0.11
        local len = math.sqrt(x * x + y * y + z * z) * 0.11
        local a, b = project(x, y, z), project(x + v[1], y + v[2], z + v[3])
        local color = m.color_by_magnitude(len, 0, 0.85)
        if len < 0.05 then
          field:add(m.Dot(a, { radius = 0.04, color = color }))
        else
          field:add(m.Arrow(a, b, { buff = 0, color = color, stroke_width = 2, tip_length = 0.1 }))
        end
      end
    end
  end
  field:set_height(6.2):move_to(m.RIGHT * 2.9 + m.DOWN * 0.4)
  return field
end

local function physics_conception(scene, creatures, original_vector)
  fade_all_but(scene, creatures, 1)
  local physy = creatures[1]

  local vector = m.Vector(m.RIGHT * 2, { color = m.YELLOW })
  vector:next_to(physy, m.UR)
  local brace = m.Brace(vector, m.DOWN)
  local length = m.TexText('Length')
  length:next_to(brace, m.DOWN)
  local group = m.VGroup(vector, brace, length)
  group:rotate(math.pi / 6)

  local direction = m.TexText('Direction')
  direction:next_to(vector, m.RIGHT)
  direction:shift(m.UP)

  local two_dimensional = m.TexText('Two-dimensional')
  local three_dimensional = m.TexText('Three-dimensional')
  two_dimensional:to_corner(m.UR)
  three_dimensional:to_corner(m.UR)

  local rand = C.random(7)
  local random_vectors = m.VGroup()
  for _ = 1, 5 do
    local v = m.Vector(m.RIGHT * rand(-2, 2) + m.UP * rand(-2, 2))
    v:shift(m.RIGHT * rand(0, 4) + m.UP * rand(-1, 2))
    v:set_color(C.random_color(rand))
    random_vectors:add(v)
  end

  physy:change_mode('speaking')
  scene:play(m.Transform(original_vector, vector))
  scene:remove(original_vector)
  scene:add(vector)
  scene:wait()
  scene:play(m.GrowFromCenter(brace), m.Write(length), { run_time = 1 })
  scene:wait()
  scene:remove(brace, length)
  -- Rotations "in place" turn the vector about its tail.
  scene:play(m.Rotate(vector, math.pi / 3, { about_point = vector:get_start() }), m.Write(direction),
    { run_time = 1 })
  for _, angle in ipairs({ -2 * math.pi / 3, math.pi / 3 }) do
    scene:play(m.Rotate(vector, angle, { about_point = vector:get_start(), run_time = 1 }))
  end
  scene:play(physy:animate():change_mode('plain'))
  scene:remove(direction)
  for _, point in ipairs({ m.UP * 2, m.RIGHT * 4, m.ORIGIN }) do
    scene:play(vector:animate():move_to(point))
  end
  scene:wait()
  scene:section('Two and three dimensions', { source = 44 })
  physy:change_mode('pondering')
  scene:play(m.Write(two_dimensional), m.ShowCreation(random_vectors, { lag_ratio = 0.5 }), { run_time = 1 })
  scene:wait(2)
  scene:remove(random_vectors, vector)
  local field = three_d_vector_field()
  scene:play(m.Transform(two_dimensional, three_dimensional), m.FadeIn(field))
  -- The video cuts this wait (5 s in the source) short.
  scene:wait(2)
  scene:remove(two_dimensional, field)
  restore_creatures(scene, creatures)
end

local function house_example(scene, starter_mobject, title)
  local house = C.House()
  house:set_height(3)
  house:center()
  local square_footage_words = m.TexText('Square footage:')
  local price_words = m.TexText('Price: ')
  local square_footage = m.Tex('2{,}600\\text{ ft}^2')
  local price = m.Tex('\\$300{,}000')

  house:to_edge(m.LEFT):shift(m.UP)
  square_footage_words:next_to(house, m.RIGHT)
  square_footage_words:shift(m.UP * 0.5)
  square_footage_words:set_color(m.RED)
  price_words:next_to(square_footage_words, m.DOWN, nil, m.LEFT)
  price_words:set_color(m.GREEN)
  square_footage:next_to(square_footage_words)
  square_footage:set_color(m.RED)
  price:next_to(price_words)
  price:set_color(m.GREEN)

  local vector = m.MobjectMatrix({ square_footage:copy(), price:copy() })
  vector:next_to(house, m.RIGHT):shift(m.UP * 0.25)
  local entries = vector:get_mob_matrix()
  local new_square_footage, new_price = entries[1][1], entries[2][1]
  local not_equals = m.Tex('\\ne')
  not_equals:next_to(vector)
  local alt_vector = m.MobjectMatrix({
    m.Tex('300{,}000\\text{ ft}^2', { color = m.RED }),
    m.Tex('\\$2{,}600', { color = m.GREEN }),
  })
  alt_vector:next_to(not_equals)

  local brace = m.Brace(vector, m.RIGHT)
  local two_dimensional = m.TexText('2 dimensional')
  two_dimensional:next_to(brace)
  local brackets = vector:get_brackets()

  scene:play(m.Transform(starter_mobject, house))
  scene:remove(starter_mobject)
  scene:add(house)
  scene:add(square_footage_words)
  scene:play(m.Write(square_footage, { run_time = 2 }))
  scene:add(price_words)
  scene:play(m.Write(price, { run_time = 2 }))
  scene:wait()
  scene:section('A pair of numbers', { source = 63 })
  scene:play(m.FadeOut(square_footage_words), m.FadeOut(price_words),
    m.Transform(square_footage, new_square_footage), m.Transform(price, new_price),
    m.Write(brackets), { run_time = 1 })
  scene:wait()
  scene:section('Order matters', { source = 69 })
  scene:play(m.Write(not_equals), m.Write(alt_vector), { run_time = 1 })
  scene:wait()
  scene:play(m.FadeOut(not_equals), m.FadeOut(alt_vector))
  scene:wait()
  scene:section('Two-dimensional lists', { source = 75 })
  scene:play(m.GrowFromCenter(brace), m.Write(two_dimensional), { run_time = 1 })
  scene:wait()

  local everything = m.VGroup(house, square_footage, price, brackets, brace, two_dimensional, title)
  scene:play(everything:animate():shift(m.LEFT * m.FRAME_WIDTH))
  scene:remove(everything)
end

local function cs_conception(scene, creatures)
  fade_all_but(scene, creatures, 2)
  local compy = creatures[2]

  local title = m.TexText('Vectors $\\Leftrightarrow$ lists of numbers')
  title:to_edge(m.UP)
  local vectors = m.VGroup(
    m.Matrix({ '2', '1' }),
    m.Matrix({ '5', '0', '0', '-3' }),
    m.Matrix({ '2.3', '-7.1', '0.1' }))
  vectors:arrange(m.RIGHT, 1)
  vectors:to_edge(m.LEFT)

  compy:change_mode('sassy')
  scene:play(compy:animate():change_mode('sassy'), m.Write(title, { run_time = 1 }))
  scene:play(m.Write(vectors))
  scene:wait()
  scene:play(compy:animate():change_mode('pondering'))
  scene:section('House prices', { source = 57 })
  house_example(scene, vectors, title)
  restore_creatures(scene, creatures)
end

local function add_scaling(scene, arrows, syms, arrays)
  local s_arrows = m.VGroup(m.Tex('2'), m.Vector({ 1, 1 }):set_color(m.YELLOW), m.Tex('='),
    m.Vector({ 2, 2 }):set_color(m.WHITE))
  s_arrows:arrange(m.RIGHT)
  s_arrows:scale(0.75)
  s_arrows:next_to(arrows, m.DOWN)

  local s_arrays = m.VGroup(m.Tex('2'), m.Matrix({ '3', '-5' }):set_color(m.YELLOW), m.TexText('='),
    m.Matrix({ '2(3)', '2(-5)' }))
  s_arrays:arrange(m.RIGHT)
  s_arrays:scale(0.75)
  s_arrays:next_to(arrays, m.DOWN)

  local s_syms = m.Tex('2', C.VEC('v'))
  s_syms[2]:set_color(m.YELLOW)
  s_syms:next_to(syms, m.DOWN)

  scene:play(m.Write(s_arrows), m.Write(s_arrays), m.Write(s_syms), { run_time = 2 })
  scene:wait()
end

local function handle_mathy(scene, creatures)
  fade_all_but(scene, creatures, 3)
  local mathy = creatures[3]
  local v_color, w_color, sum_color = m.YELLOW, m.BLUE, m.GREEN

  local v_arrow = m.Vector({ 1, 1 })
  local w_arrow = m.Vector({ 2, 1 })
  w_arrow:shift(v_arrow:get_end())
  local sum_arrow = m.Vector(w_arrow:get_end())
  local arrows = m.VGroup(v_arrow, w_arrow, sum_arrow)
  arrows:scale(0.7)
  arrows:to_edge(m.LEFT, 2)

  local v_array = m.Matrix({ '3', '-5' })
  local w_array = m.Matrix({ '2', '1' })
  local sum_array = m.Matrix({ '3+2', '-5+1' })
  local arrays = m.VGroup(v_array, m.Tex('+'), w_array, m.Tex('='), sum_array)
  arrays:arrange(m.RIGHT)
  arrays:scale(0.75)
  arrays:to_edge(m.RIGHT):shift(m.UP)

  local v_sym, w_sym = m.Tex(C.VEC('v')), m.Tex(C.VEC('w'))
  local syms = m.VGroup(v_sym, m.Tex('+'), w_sym)
  syms:arrange(m.RIGHT)
  syms:center():shift(m.UP * 2)

  local statement = m.TexText("We'll ignore him \\\\ for now")
  statement:set_color(m.PINK)
  statement:set_width(arrays:get_width())
  -- The source's buff is 1.5; our scaled arrays below the sums are a little
  -- taller than 2016's, so the statement sits lower to clear them.
  statement:next_to(arrays, m.DOWN, 2)
  local circle = m.Circle()
  circle:shift(syms:get_bottom())

  m.VGroup(v_arrow, v_array, v_sym):set_color(v_color)
  m.VGroup(w_arrow, w_array, w_sym):set_color(w_color)
  m.VGroup(sum_arrow, sum_array):set_color(sum_color)

  mathy:change_mode('pondering')
  scene:play(m.Write(syms), m.Write(arrays), m.ShowCreation(arrows), { run_time = 2 })
  scene:play(m.Blink(mathy))
  add_scaling(scene, arrows, syms, arrays)
  scene:section('Ignore him for now', { source = 99 })
  scene:play(m.Write(statement))
  scene:play(mathy:animate():change_mode('sad'))
  scene:wait()
  scene:section('Addition and scaling', { source = 108 })
  scene:play(m.ShowCreation(circle), mathy:animate():change_mode('plain'))
  scene:wait()
end

return function(scene)
  scene:section('What is a vector?', { source = 10 })
  scene:clear()
  local physy, mathy, compy = C.Physicist(), C.Mathematician(), C.ComputerScientist()
  local creatures = { physy, compy, mathy }
  physy.title = m.TexText('Physics student'):to_corner(m.DL)
  compy.title = m.TexText('CS student'):to_corner(m.DR)
  mathy.title = m.TexText('Mathematician'):to_edge(m.DOWN)
  local names = m.VGroup(physy.title, mathy.title, compy.title)
  names:arrange(m.RIGHT, 1)
  -- Our TeX text is larger than 2016's: keep the three titles in the frame.
  if names:get_width() > m.FRAME_WIDTH - 1 then names:set_width(m.FRAME_WIDTH - 1) end
  names:to_corner(m.DL)
  for _, pi in ipairs(creatures) do pi:next_to(pi.title, m.UP) end

  local vector, symbol, coordinates = intro_vector(scene)
  scene:section('Three ideas about vectors', { source = 20 })
  for _, pi in ipairs(creatures) do
    scene:play(m.Write(pi.title), m.FadeIn(pi), { run_time = 1 })
  end
  scene:wait(2)
  scene:remove(symbol, coordinates)
  scene:section('The physics student', { source = 30 })
  physics_conception(scene, creatures, vector)
  scene:section('The CS student', { source = 51 })
  cs_conception(scene, creatures)
  scene:section('The mathematician', { source = 85 })
  handle_mathy(scene, creatures)
end
