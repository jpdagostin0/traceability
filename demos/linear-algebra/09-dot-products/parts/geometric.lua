-- GeometricInterpretation: project w onto the line through v, then
-- multiply the projection's length by v's length (negative when the
-- projection points against v). GeometricInterpretationNegative and
-- GeometricInterpretationSwapVectors run it with other CONFIG.
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local G = {}

G.CONFIG = { v_coords = { 4, 1 }, w_coords = { 2, -1 }, v_color = C.V_COLOR, w_color = C.W_COLOR,
  project_onto_v = true }

local function sign(x) if x > 0 then return 1 elseif x < 0 then return -1 end return 0 end

local function add_symbols(scene, s)
  local v = m.Matrix(s.v_coords):set_color(s.v_color)
  local w = m.Matrix(s.w_coords):set_color(s.w_color)
  v:add_background_rectangle()
  w:add_background_rectangle()
  local dot = m.Tex('\\cdot')
  local eq = m.VGroup(v, dot, w)
  eq:arrange(m.RIGHT, m.SMALL_BUFF)
  eq:to_corner(m.UL)
  scene:play(m.Write(eq), { run_time = 1 })
  for _, pair in ipairs({ { v, 'v', s.v_color }, { w, 'w', s.w_color } }) do
    local brace = m.Brace(pair[1], m.DOWN)
    local label = m.Tex(C.vec(pair[2]))
    label:next_to(brace, m.DOWN, m.SMALL_BUFF)
    label:set_color(pair[3])
    scene:play(m.GrowFromCenter(brace), m.Write(label), { run_time = 1 })
  end
  s.dot_product = eq
end

local function add_vectors(scene, s)
  s.v = m.Vector(s.v_coords, { color = s.v_color })
  s.w = m.Vector(s.w_coords, { color = s.w_color })
  scene:play(m.ShowCreation(s.v))
  scene:play(m.ShowCreation(s.w))
  for _, t in ipairs({ { s.v, 'v', m.DR }, { s.w, 'w', m.DOWN } }) do
    local label = m.Tex(C.vec(t[2]))
    label:next_to(t[1]:get_end(), t[3])
    label:set_color(t[1]:get_color())
    scene:play(m.Write(label, { run_time = 1 }))
  end
  s.stable_vect = s.project_onto_v and s.v or s.w
  s.proj_vect = s.project_onto_v and s.w or s.v
end

local function line(scene, s)
  local l = m.Line(m.LEFT, m.RIGHT):scale(C.FRAME_X_RADIUS)
  l:rotate(s.stable_vect:get_angle())
  scene:play(m.ShowCreation(l))
  scene:wait()
end

local function project(scene, s)
  local stable = s.stable_vect:get_end()
  local dp = C.dot(s.v:get_end(), s.w:get_end())
  local projected = m.Vector(stable * (dp / C.dot(stable, stable)), { color = s.proj_vect:get_color() })
  local projection_line = m.Line(s.proj_vect:get_end(), projected:get_end(), { color = m.GREY })
  scene:play(m.ShowCreation(projection_line))
  scene:add(s.proj_vect:copy():fade())
  scene:play(m.Transform(s.proj_vect, projected))
  scene:wait()
end

local function show_lengths(scene, s)
  local stable_char = s.project_onto_v and 'v' or 'w'
  local proj_char = s.project_onto_v and 'w' or 'v'
  local function words(t) return m.TexText(t, { font_size = 43 }) end
  local proj_words = words('Length of projected $\\vec{\\textbf{' .. proj_char .. '}}$')
  local stable_words = words('Length of $\\vec{\\textbf{' .. stable_char .. '}}$')
  local product = m.VGroup(words('='), words('('), proj_words, words(')'), words('('), stable_words, words(')'))
  product:arrange(m.RIGHT, 0.06)
  product[1]:shift(m.RIGHT * 0.1)
  product:next_to(s.dot_product, m.RIGHT)
  proj_words:set_color(s.proj_vect:get_color())
  stable_words:set_color(s.stable_vect:get_color())
  local rest = m.VGroup(product[1], product[2], product[4], product[5], product[7])
  for _, w in ipairs({ stable_words, proj_words }) do
    w:add_background_rectangle()
    w.start = w:copy()
  end
  local angle = s.stable_vect:get_angle()
  local stable_end = s.stable_vect:get_end()
  local braces = {}
  for i, t in ipairs({ { s.proj_vect, proj_words }, { s.stable_vect, stable_words } }) do
    local sgn = sign(C.dot(t[1]:get_end(), stable_end))
    local brace = m.Brace(m.Line(m.ORIGIN, m.RIGHT * (t[1]:get_length() * sgn)), m.UP)
    t[2].start:next_to(brace, m.UP, m.SMALL_BUFF)
    brace:rotate(angle, { about_point = m.ORIGIN })
    t[2].start:rotate(angle, { about_point = m.ORIGIN })
    braces[i] = brace
  end

  scene:play(m.GrowFromCenter(braces[1]), m.Write(proj_words.start, { run_time = 2 }))
  scene:wait()
  scene:play(m.ReplacementTransform(proj_words.start, proj_words), m.FadeOut(braces[1]))
  scene:play(m.GrowFromCenter(braces[2]), m.Write(stable_words.start, { run_time = 2 }))
  scene:wait()
  scene:play(m.ReplacementTransform(stable_words.start, stable_words), m.FadeOut(braces[2]), m.Write(rest))
  scene:wait()
  s.product = product
end

local function handle_possible_negative(scene, s)
  if C.dot(s.w:get_end(), s.v:get_end()) > 0 then return end
  local product = s.product
  local neg = m.Tex('-'):set_color(m.RED)
  neg:next_to(product[1], m.RIGHT)
  local words = m.TexText('Should be negative')
  words:set_color(m.RED)
  local tail = m.VGroup(product[2], product[3], product[4], product[5], product[6], product[7])
  words:next_to(m.VGroup(product[3], product[4], product[5], product[6], product[7]), m.DOWN, m.LARGE_BUFF, m.LEFT)
  words:add_background_rectangle()
  local arrow = m.Arrow(words:get_left(), neg:get_center(), { color = m.RED })
  scene:play(m.Write(neg), m.ShowCreation(arrow),
    tail:animate():next_to(neg, m.RIGHT, 0.06), m.Write(words))
  scene:wait()
end

--- Plays GeometricInterpretation with `cfg` over G.CONFIG. `cfg.sections`
--- maps step names ('line', 'lengths') to video times; `cfg.skip` names
--- steps to jump over ('symbols', 'vectors', 'line', 'project', 'lengths').
function G.run(scene, cfg)
  local s = {}
  for k, v in pairs(G.CONFIG) do s[k] = v end
  for k, v in pairs(cfg or {}) do s[k] = v end
  local sections = s.sections or {}
  local skip = s.skip or {}
  local function step(name, f)
    if skip[name] then scene:force_skipping() end
    f(scene, s)
    if skip[name] then scene:revert_to_original_skipping_status() end
  end
  C.vector_scene(scene)
  scene:lock_in_faded_grid()
  step('symbols', add_symbols)
  step('vectors', add_vectors)
  if sections.line then scene:section(sections.line[1], { source = sections.line[2] }) end
  step('line', line)
  step('project', project)
  if sections.lengths then scene:section(sections.lengths[1], { source = sections.lengths[2] }) end
  step('lengths', show_lengths)
  handle_possible_negative(scene, s)
  return s
end

return G
