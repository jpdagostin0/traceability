-- FormalDefinitionOfLinear: additivity and scaling, shown with vectors v and w under a transformation L.
--
-- Adapted from 3Blue1Brown's "Abstract vector spaces"
-- (_2016/eola/chapter11.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local unpack = unpack or table.unpack

local T_MATRIX = { { 1, 1 }, { -0.5, 1 } }
local W_COORDS, V_COORDS = { 1, 1 }, { 1, -2 }
local V, W = C.vec_tex('v'), C.vec_tex('w')

local function colored(parts)
  local tex = m.Tex(unpack(parts))
  for i, p in ipairs(parts) do
    if p == V then tex[i]:set_color(m.YELLOW) elseif p == W then tex[i]:set_color(m.MAROON_B)
    elseif p == 'c' then tex[i]:set_color(m.GREEN) end
  end
  return tex
end

local function write_properties(scene)
  local title = m.TexText('Formal definition of linearity')
  title:add_background_rectangle()
  title:to_edge(m.UP)
  local h_line = m.Line(m.LEFT, m.RIGHT):scale(m.FRAME_X_RADIUS)
  h_line:next_to(title, m.DOWN)
  scene.linearity_rule = h_line
  local tex_sets = {
    { { '\\text{Additivity: }' }, { 'L(', V, '+', W, ')' }, { '=', 'L(', V, ')', '+', 'L(', W, ')' } },
    { { '\\text{Scaling: }' }, { 'L(', 'c', V, ')' }, { '=', 'c', 'L(', V, ')' } },
  }
  local properties = m.VGroup()
  for _, set in ipairs(tex_sets) do
    local words = m.VGroup()
    for _, parts in ipairs(set) do words:add(colored(parts)) end
    words:arrange(m.RIGHT)
    words.lhs, words.rhs = words[2], words[3]
    words:add_background_rectangle()
    properties:add(words)
  end
  properties:arrange(m.DOWN, m.MED_SMALL_BUFF, { aligned_edge = m.LEFT })
  properties:next_to(h_line, m.DOWN, m.MED_LARGE_BUFF):to_edge(m.LEFT)

  scene:play(m.Write(title), m.Create(h_line))
  scene:wait()
  for _, words in ipairs(properties.submobjects) do scene:play(m.Write(words)) end
  scene:wait()
  scene:add_foreground_mobject(title, h_line, properties[1], properties[2])
  -- parts/18 replays the header over the transformed grid, as the video does.
  scene.linearity_header = m.VGroup(title, h_line, properties[1], properties[2])
end

local function label_copy(label)
  return label:copy()
end

local function show_additive_property(scene)
  local plane_saved = scene.plane:copy()
  scene:section('Additivity', { source = 286 })
  local v = scene:add_vector(V_COORDS)
  local v_label = scene:add_transformable_label(v, 'v', { direction = 'right' })
  local w = scene:add_vector(W_COORDS, { color = m.MAROON_B })
  local w_label = scene:add_transformable_label(w, 'w', { direction = 'left' })
  local w_group = m.VGroup(w, w_label)
  local w_group_saved = w_group:copy()
  scene:play(w_group:animate():shift(v:get_end()))
  local vw_sum = scene:add_vector(w:get_end(), { color = m.PINK })
  local plus = m.Tex('+')
  local vt, wt = label_copy(v_label), label_copy(w_label)
  local vw_target = m.VGroup(vt, plus, wt)
  vw_target:arrange(m.RIGHT)
  vw_target:next_to(vw_sum:get_end(), m.RIGHT)
  local v_label_copy, w_label_copy = v_label:copy(), w_label:copy()
  scene:play(m.Transform(v_label_copy, vt), m.Transform(w_label_copy, wt), m.Write(plus))
  scene:remove(v_label_copy, w_label_copy, plus)
  local vw_label = m.VGroup(vt:copy(), plus:copy(), wt:copy())
  scene:add(vw_label)
  scene:play(m.Transform(w_group, w_group_saved))

  local inner = m.VGroup(vt:copy(), plus:copy(), wt:copy())
  local vw_label_target = m.VGroup(m.Tex('L('):scale(0.8), inner, m.Tex(')'):scale(0.8))
  vw_label_target:arrange(m.RIGHT, 0.1)
  vw_label_target:add_background_rectangle()
  local point = scene:get_transposed_matrix_transformation(T_MATRIX)(vw_sum:get_end())
  vw_label_target:next_to(point, m.UP)
  scene:apply_transposed_matrix(T_MATRIX, { added_anims = { m.Transform(vw_label, vw_label_target) } })
  scene:wait()
  scene:play(w_group:animate():shift(v:get_end()))
  local equals, plus2 = m.Tex('='), m.Tex('+')
  local vt2, wt2 = v_label:copy(), w_label:copy()
  local rhs = m.VGroup(equals, vt2, plus2, wt2)
  rhs:arrange(m.RIGHT)
  rhs:next_to(vw_label, m.RIGHT)
  local rect = m.BackgroundRectangle(rhs)
  local v_label_copy2, w_label_copy2 = v_label:copy(), w_label:copy()
  scene:play(m.FadeIn(rect), m.Write(equals), m.Write(plus2), m.Transform(v_label_copy2, vt2),
    m.Transform(w_label_copy2, wt2))
  scene:wait()
  local fades = {}
  for _, mob in ipairs({ scene.plane, v, v_label, w_group, vw_label, vw_sum, rect, equals, plus2, v_label_copy2,
    w_label_copy2 }) do fades[#fades + 1] = m.FadeOut(mob) end
  scene:play(unpack(fades))
  scene.plane:become(plane_saved)
  scene:play(m.FadeIn(scene.plane))
  scene.transformable_mobjects, scene.moving_vectors, scene.transformable_labels, scene.moving_mobjects = {}, {}, {}, {}
  scene:add_transformable_mobject(scene.plane)
  scene:add(unpack(scene.foreground_mobjects))
end

local function show_scaling_property(scene)
  scene:section('Scaling', { source = 304 })
  local v = scene:add_vector({ 1, -1 })
  local v_label = scene:add_transformable_label(v, 'v')
  local scaled_v = v:copy():scale(2, { about_point = m.ORIGIN })
  local scaled_v_label = m.Tex('c', V)
  scaled_v_label:set_color(m.YELLOW)
  scaled_v_label[1]:set_color(m.GREEN)
  scaled_v_label:next_to(scaled_v:get_end(), m.RIGHT)
  scaled_v_label:add_background_rectangle()
  local v_copy, v_label_copy = v:copy(), v_label:copy()
  scene:play(m.Transform(v_copy, scaled_v), m.Transform(v_label_copy, scaled_v_label))
  scene:remove(v_copy, v_label_copy)
  scene:add(scaled_v_label)
  scene:add_vector(scaled_v, { animate = false })
  scene:wait()

  local point = scene:get_transposed_matrix_transformation(T_MATRIX)(scaled_v:get_end())
  local target = m.Tex('L(', 'c', V, ')')
  target[2]:set_color(m.GREEN)
  target[3]:set_color(m.YELLOW)
  target:scale(0.8)
  target:next_to(point, m.RIGHT)
  target:add_background_rectangle()
  scene:apply_transposed_matrix(T_MATRIX, { added_anims = { m.Transform(scaled_v_label, target) } })
  scene:wait()
  local scaled = v:copy():scale(2, { about_point = m.ORIGIN })
  local rhs = m.Tex('=', 'c', 'L(', V, ')')
  rhs[2]:set_color(m.GREEN)
  rhs[4]:set_color(m.YELLOW)
  rhs:add_background_rectangle()
  rhs:scale(0.8)
  rhs:next_to(scaled_v_label, m.RIGHT)
  local v_copy2 = v:copy()
  scene:add(v_copy2)
  scene:play(m.Transform(v, scaled))
  scene:play(m.Write(rhs))
  scene:wait()
  local faders = { scaled_v_label, scaled_v, v_copy2, v, rhs }
  for _, l in ipairs(scene.transformable_labels) do faders[#faders + 1] = l end
  for _, mv in ipairs(scene.moving_vectors) do faders[#faders + 1] = mv end
  local anims = {}
  for _, f in ipairs(faders) do anims[#anims + 1] = m.FadeOut(f) end
  scene:play(unpack(anims))
end

local function add_words(scene)
  scene:section('Preserving addition and scaling', { source = 321 })
  local randy = m.Randolph():shift(m.LEFT):to_edge(m.DOWN)
  local words = C.text('Linear transformations\\\\', 'preserve', 'addition and \\\\ scalar multiplication')
  words:scale(0.9)
  words[2]:set_color(m.YELLOW)
  local bubble = randy:get_bubble(words, { fill_opacity = 0.8 })
  bubble:shift(0.5 * m.DOWN)
  local group = m.VGroup(randy, bubble)
  group:to_edge(m.RIGHT, 0)
  -- Keep the bubble under the title's rule (the source's 6x4 bubble ends below it).
  local over = bubble:get_top()[2] - (scene.linearity_rule:get_center()[2] - m.SMALL_BUFF)
  if over > 0 then bubble:shift(over * m.DOWN) end
  group:set_z_index(200)
  scene:play(m.FadeIn(randy))
  randy:change_mode('speaking')
  scene:play(m.Create(bubble.shape), m.Write(words))
  scene:play(m.Blink(randy))
  scene:wait()
end

return function(scene)
  scene:section('Formal definition of linearity', { source = 262 })
  scene:setup_linear_transformation({
    show_basis_vectors = false, include_background_plane = false,
    foreground_plane_kwargs = { x_radius = m.FRAME_WIDTH, y_radius = m.FRAME_HEIGHT, secondary_line_ratio = 1 },
  })
  scene.plane:fade()
  write_properties(scene)
  show_additive_property(scene)
  show_scaling_property(scene)
  add_words(scene)
end
