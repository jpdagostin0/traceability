-- SimpleDefine2dCrossProduct's methods, with its CONFIG (`v_coords`,
-- `w_coords`) in a state table: VisualExample subclasses it with other
-- vectors.
--
-- Adapted from 3Blue1Brown's "Cross products" (_2016/eola/chapter8.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local S = {}

--- The scene set up as the class's LinearTransformationScene (no basis
--- vectors). Returns the state table.
function S.new(scene, cfg)
  C.flat(scene)
  scene:setup_linear_transformation({ show_basis_vectors = false })
  return { scene = scene, v_coords = cfg.v_coords, w_coords = cfg.w_coords }
end

function S.add_vectors(st)
  local scene = st.scene
  scene.plane:fade()
  local v = scene:add_vector(st.v_coords, { color = C.V_COLOR })
  local w = scene:add_vector(st.w_coords, { color = C.W_COLOR })
  v.label = scene:label_vector(v, 'v', { color = C.V_COLOR, direction = 'left' })
  w.label = scene:label_vector(w, 'w', { color = C.W_COLOR, direction = 'right' })
  st.v, st.w = v, w
end

function S.show_area(st)
  local scene, v, w = st.scene, st.v, st.w
  scene:add_unit_square()
  local square = scene.square
  square:apply_function(scene:get_transposed_matrix_transformation({ st.v_coords, st.w_coords }))
  scene:play(m.Create(square))
  scene:wait()
  scene:play(m.FadeOut(square))
  local v_copy, w_copy = v:copy(), w:copy()
  scene:play(v_copy:animate():shift(w:get_end()))
  scene:play(w_copy:animate():shift(v:get_end()))
  scene:wait()
  scene:play(m.FadeIn(square))
  scene:add(v, w, v_copy, w_copy)
  scene:wait()
  scene:play(m.FadeOut(v_copy), m.FadeOut(w_copy))
  st.square = square
end

function S.write_area_words(st)
  local scene, v, w = st.scene, st.v, st.w
  local times = m.Tex('\\times')
  local v_target, w_target = v.label:copy(), w.label:copy()
  local cross = m.VGroup(v_target, times, w_target)
  -- 2016 TeX boxes sat tight: v x w close together, the equals sign spaced.
  cross:arrange(m.RIGHT, 0.08, { aligned_edge = m.DOWN })
  cross:scale(1.5)
  cross:shift(m.UP * 2.5):to_edge(m.LEFT)
  local cross_rect = m.BackgroundRectangle(cross)
  local equals = m.Tex('=')
  equals:add_background_rectangle()
  equals:next_to(cross, m.RIGHT, m.MED_SMALL_BUFF)
  local words = m.TexText('Area of parallelogram')
  words:add_background_rectangle()
  words:next_to(equals, m.RIGHT, m.MED_SMALL_BUFF)
  local arrow = m.Arrow(words:get_bottom(), st.square:get_center(), { color = m.WHITE })

  scene:play(m.FadeIn(cross_rect), m.Write(times),
    m.TransformFromCopy(v.label, v_target), m.TransformFromCopy(w.label, w_target))
  scene:wait()
  scene:play(m.ApplyFunction(function(mob) return mob:scale(1.2):set_color(m.RED) end, times,
    { rate_func = m.there_and_back }))
  scene:wait()
  scene:play(m.Write(words), m.Write(equals))
  scene:play(m.Create(arrow))
  scene:wait()
  scene:play(m.FadeOut(arrow))
  st.area_words, st.cross, st.cross_rect = words, cross, cross_rect
end

--- The vector `vect` turned by `angle` about the origin, with its label
--- rebuilt beside it on `direction`.
local function turned(scene, vect, angle, name, color, direction)
  local target = vect:copy():rotate(angle, { about_point = m.ORIGIN })
  local label = scene:get_vector_label(target, name, { color = color, direction = direction })
  return target, label
end

--- The parallelogram square of the scene mapped onto `v_end`, `w_end`.
local function square_on(scene, v_end, w_end, opacity)
  local square = scene:get_unit_square({ opacity = opacity })
  square:apply_function(scene:get_transposed_matrix_transformation({ { v_end[1], v_end[2] }, { w_end[1], w_end[2] } }))
  return square
end

function S.show_sign(st)
  local scene, v, w, square = st.scene, st.v, st.w, st.square
  local saved = { square:copy(), v:copy(), w:copy(), v.label:copy(), w.label:copy() }
  local v_t, v_label_t = turned(scene, v, -math.pi / 2, 'v', C.V_COLOR, 'left')
  local w_t, w_label_t = turned(scene, w, math.pi / 2, 'w', C.W_COLOR, 'right')
  local square_t = square_on(scene, v_t:get_end(), w_t:get_end(), 0.15)

  local positive = m.TexText('Positive'):set_color(m.GREEN)
  local negative = m.TexText('Negative'):set_color(m.RED)
  for _, word in ipairs({ positive, negative }) do
    word:add_background_rectangle()
    word.arrow = m.Arrow(word:get_top(), word:get_top() + m.UP * 1.5, { color = word:get_color() })
    m.VGroup(word, word.arrow):next_to(st.area_words, m.DOWN, m.SMALL_BUFF, m.LEFT)
  end
  local minus_sign = m.Tex('-')
  minus_sign:set_color(m.RED)
  minus_sign:move_to(st.area_words, m.LEFT)
  st.area_words.target = st.area_words:copy()
  st.area_words.target:next_to(minus_sign, m.RIGHT)

  scene:play(m.Transform(square, square_t), m.Transform(v, v_t), m.Transform(w, w_t),
    m.Transform(v.label, v_label_t), m.Transform(w.label, w_label_t))
  local arc = C.get_arc(v, w, 1.5)
  arc:set_color(m.GREEN)
  scene:play(m.Create(arc))
  scene:wait()
  scene:play(m.Write(positive), m.Create(positive.arrow))
  scene:remove(arc)
  scene:play(m.FadeOut(positive), m.FadeOut(positive.arrow),
    m.Transform(square, saved[1]), m.Transform(v, saved[2]), m.Transform(w, saved[3]),
    m.Transform(v.label, saved[4]), m.Transform(w.label, saved[5]))
  arc = C.get_arc(v, w, 1.5)
  arc:set_color(m.RED)
  scene:play(m.Create(arc))
  scene:play(m.Write(negative), m.Create(negative.arrow), m.Write(minus_sign),
    m.MoveToTarget(st.area_words))
  scene:wait()
  scene:play(m.FadeOut(negative), m.FadeOut(negative.arrow), m.FadeOut(arc))
  st.minus_sign = minus_sign
end

function S.swap_v_and_w(st)
  local scene, v, w, square = st.scene, st.v, st.w, st.square
  local new_cross = st.cross:copy()
  new_cross:arrange(m.LEFT, 0.08, { aligned_edge = m.DOWN })
  new_cross:move_to(st.area_words, m.LEFT)
  local new_rect = m.BackgroundRectangle(new_cross)
  scene:play(m.FadeOut(st.area_words), m.FadeIn(new_rect),
    m.Transform(st.cross:copy(), new_cross, { path_arc = math.pi / 2 }))
  scene:wait()

  -- The map taking v to w and w to v.
  local a, b = v:get_end(), w:get_end()
  local det = a[1] * b[2] - a[2] * b[1]
  local inv = { { b[2] / det, -b[1] / det }, { -a[2] / det, a[1] / det } }
  local function f(p)
    local x = inv[1][1] * p[1] + inv[1][2] * p[2]
    local y = inv[2][1] * p[1] + inv[2][2] * p[2]
    return m.vec(x * b[1] + y * a[1], x * b[2] + y * a[2], 0)
  end
  local square_t = square:copy():apply_function(f)
  scene:play(m.Transform(square, square_t), m.Transform(v, w:copy()), m.Transform(w, v:copy()),
    { rate_func = m.there_and_back, run_time = 3 })
  scene:wait()
end

--- Plays SimpleDefine2dCrossProduct.construct (sections at the video's
--- beats when `sources` is given).
function S.construct(scene, cfg, sources)
  local st = S.new(scene, cfg)
  S.add_vectors(st)
  scene:section('The parallelogram of v and w', { source = sources[1] })
  S.show_area(st)
  scene:section('v cross w is its area', { source = sources[2] })
  S.write_area_words(st)
  scene:section('Orientation: the sign', { source = sources[3] })
  S.show_sign(st)
  scene:section('Order matters', { source = sources[4] })
  S.swap_v_and_w(st)
  return st
end

return S
