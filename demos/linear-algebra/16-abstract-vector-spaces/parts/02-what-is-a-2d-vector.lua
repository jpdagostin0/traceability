-- WhatIsA2DVector: an arrow or a pair of numbers? The physics and CS students disagree.
--
-- Adapted from 3Blue1Brown's "Abstract vector spaces"
-- (_2016/eola/chapter11.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local unpack = unpack or table.unpack

local V_COORDS = { 1, 2 }

--- get_small_bubble (chapter9.py): a thought bubble (cloud and puffs) above
--- the student, kept in the frame; its content goes in the cloud's middle.
local function small_bubble(student, content)
  local holder = m.Rectangle({ width = 2.6, height = 1.2 })
  local left = student:get_center()[1] < 0
  local b = m.SpeechBubble(holder, { kind = 'thought', fill_opacity = 0.8,
    direction = left and m.RIGHT or m.LEFT })
  b:next_to(student, m.UP, m.MED_SMALL_BUFF)
  b:shift_onto_screen()
  content:move_to(holder:get_center())
  return m.VGroup(b.shape, content), b.shape
end

local function introduce_vector_and_space(scene)
  -- The 2016 Vector default colour is yellow.
  local v = m.Vector(V_COORDS, { color = m.YELLOW })
  local coords = m.Matrix(V_COORDS)
  coords:add_background_rectangle()
  coords:next_to(v:get_end(), m.RIGHT)

  local two_d_vector = m.TexText('“Two-dimensional ', 'vector', '”')
  two_d_vector[2]:set_color(m.YELLOW)
  two_d_vector:add_background_rectangle()
  two_d_vector:to_edge(m.UP)

  scene:play(m.Write(two_d_vector), m.Create(v), m.Write(coords), { run_time = 2 })
  scene:wait()
  return v, coords, two_d_vector
end

local function bring_in_students(scene, v, coords, everything)
  local physics_student, cs_student = C.PhysicsStudent(), C.CSStudent()
  local students = { physics_student, cs_student }
  for k, student in ipairs(students) do
    student:set_height(2.6)
    student:change_mode('confused')
    student:to_corner(k == 1 and m.DL or m.DR, m.MED_LARGE_BUFF)
    student:look_at(v)
  end
  scene:play(m.FadeIn(physics_student), m.FadeIn(cs_student))
  scene:play(m.Blink(physics_student))
  scene:wait()
  for k, student in ipairs(students) do
    local vect = k == 1 and m.RIGHT or m.LEFT
    local arrow = m.Tex('\\Rightarrow')
    local vt, ct = v:copy():scale(0.7), coords:copy():scale(0.7)
    local group = m.VGroup(vt, arrow, ct)
    group:arrange(vect)
    local bubble, shape = small_bubble(student, group)
    bubble.shape = shape
    student.bubble, student.arrow = bubble.shape, arrow
    student.v, student.coords = v:copy(), coords:copy()
    student:change_mode('pondering')
    scene:play(m.Create(bubble.shape), m.Write(arrow),
      m.Transform(student.v, vt), m.Transform(student.coords, ct))
    scene:play(m.Blink(student))
    scene:wait(k == 1 and 1 or 0.5)
  end
  local anims = {}
  for _, student in ipairs(students) do
    local vt, ct = student.v:copy(), student.coords:copy()
    local group = m.VGroup(vt, ct)
    group:arrange(m.DOWN)
    group:set_height(ct:get_height())
    group:next_to(student.arrow, m.RIGHT)
    student.q_marks = m.Tex('???')
    student.q_marks:set_color_by_gradient(m.BLUE, m.YELLOW)
    student.q_marks:next_to(student.arrow, m.LEFT)
    student:change_mode('erm')
    anims[#anims + 1] = m.Write(student.q_marks)
    anims[#anims + 1] = m.Transform(student.v, vt)
    anims[#anims + 1] = m.Transform(student.coords, ct)
    anims[#anims + 1] = student:animate():look_at(student.bubble)
  end
  local v_saved, c_saved = cs_student.v:copy(), cs_student.coords:copy()
  scene:play(unpack(anims))
  for _, student in ipairs(students) do scene:play(m.Blink(student)) end
  -- Paced to the video (the fade comes at 0:43).
  scene:wait(3)
  local fades = {}
  for _, mob in ipairs(everything) do fades[#fades + 1] = m.FadeOut(mob) end
  for _, mob in ipairs({ physics_student.bubble, physics_student.v, physics_student.coords,
    physics_student.arrow, physics_student.q_marks, cs_student.q_marks }) do
    fades[#fades + 1] = m.FadeOut(mob)
  end
  fades[#fades + 1] = m.Transform(cs_student.v, v_saved)
  fades[#fades + 1] = m.Transform(cs_student.coords, c_saved)
  scene:play(unpack(fades))
  physics_student:change_mode('plain')
  cs_student:change_mode('speaking')
  local bubble = cs_student:get_bubble('Consider higher \\\\ dimensions', { fill_opacity = 1 })
  scene:play(m.Create(bubble.shape), m.Write(bubble.content))
  scene:play(m.Blink(physics_student))
  scene:wait()
end

return function(scene)
  scene:section('Arrow or list of numbers?', { source = 24 })
  scene:setup_linear_transformation({
    show_basis_vectors = false, include_background_plane = false,
    foreground_plane_kwargs = { x_radius = m.FRAME_WIDTH, y_radius = m.FRAME_HEIGHT, secondary_line_ratio = 1 },
  })
  scene.plane:fade()
  local v, coords, title = introduce_vector_and_space(scene)
  bring_in_students(scene, v, coords, { scene.plane, v, coords, title })
end
