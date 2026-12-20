-- StartingCalc101: "You" in Calculus 101, a list of what the course holds
-- (hard work, neat and not-so-neat examples, physics, formulas, getting
-- stuck, aha moments, graphical intuition) and a mystery topic.
--
-- Adapted from 3Blue1Brown's "The other way to visualize derivatives"
-- (_2018/alt_calc.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local IMAGE_W, IMAGE_H = 3.5, 2.5

--- Scales `group` down to fit inside an image frame (never up).
local function adjust_size(group)
  local w, h = group:get_width(), group:get_height()
  if w > IMAGE_W - 2 * m.MED_SMALL_BUFF then group:set_width(IMAGE_W - 2 * m.MED_SMALL_BUFF) end
  if h > IMAGE_H - 2 * m.MED_SMALL_BUFF and group:get_height() > IMAGE_H - 2 * m.MED_SMALL_BUFF then
    group:set_height(IMAGE_H - 2 * m.MED_SMALL_BUFF)
  end
  return group
end

local function creature_with(mode, mob)
  local creature = m.Randolph({ height = 1.6 }):change_mode(mode)
  mob:next_to(creature, m.RIGHT, m.SMALL_BUFF, m.UP)
  creature:look_at(mob)
  return m.VGroup(creature, mob)
end

local function hard_work_image()
  local creature = m.Randolph({ height = 1.4 }):change_mode('telepath')
  local bubble = m.SpeechBubble(m.Tex('\\frac{d}{dx}(\\sin(\\sqrt{x}))', { display = true }),
    { kind = 'thought', at = creature:get_corner(m.UR) })
  return m.VGroup(creature, bubble)
end

local function neat_example_image()
  local filled = m.Circle({ stroke_width = 0, fill_color = m.BLUE_E, fill_opacity = 1 })
  local area = m.Tex('\\pi r^2'):move_to(filled)
  local unfilled = m.Circle({ stroke_width = 3, stroke_color = m.YELLOW, fill_opacity = 0 })
  unfilled:next_to(filled, m.RIGHT)
  local circumference = m.Tex('2\\pi r'):move_to(unfilled)
  local equation = m.Tex('{d (', '\\pi r^2', ') \\over dr}', '=', '2\\pi r', { display = true })
  equation[2]:set_color(m.BLUE_D)
  equation[5]:set_color(m.YELLOW)
  equation:next_to(m.VGroup(filled, unfilled), m.UP)
  return m.VGroup(filled, area, unfilled, circumference, equation)
end

local function physics_image()
  local t_max, r = 6.5, 0.2
  local spring = m.ParametricCurve(function(t)
    return m.vec(r * math.sin(math.pi * 2 * t), -t + r * math.cos(math.pi * 2 * t), 0)
  end, { t_range = { 0, t_max }, color = m.GREY_B, stroke_width = 2 })
  spring:stretch_to_fit_height(1.5, { about_edge = m.UP })
  local weight = m.Square({ stroke_width = 0, fill_color = m.GREY_B, fill_opacity = 1 }):set_height(0.4)
  weight:next_to(spring, m.DOWN, 0)
  return m.VGroup(spring, weight)
end

local function getting_stuck_image()
  local eq = m.Tex('\\frac{d}{dx}(x^x)', { display = true })
  return creature_with('angry', eq)
end

local function aha_image()
  local cube = m.Cube({ side_length = 1, fill_color = m.BLUE, fill_opacity = 0.8, stroke_color = m.WHITE,
    stroke_width = 1 })
  cube:rotate(-0.5, { axis = m.UP }):rotate(0.4, { axis = m.RIGHT })
  return creature_with('hooray', cube)
end

local function graphical_intuition_image()
  local axes = m.GraphAxes({ x_axis_label = '', y_axis_label = '' })
  local graph = axes:plot(function(x) return 0.2 * (x - 3) * (x - 5) * (x - 6) + 4 end,
    { x_range = { 2, 8 }, color = m.BLUE })
  local rects = axes:get_riemann_rectangles(graph, { x_range = { 2, 8 }, dx = 0.25, stroke_width = 0.5 })
  local group = m.VGroup(axes, rects, graph)
  group.rects = rects
  return group
end

return function(scene)
  scene:section('Calculus 101', { source = 7 })
  scene:clear()
  local randy = m.Randolph({ height = 2.8 }):to_corner(m.DL, 0.25)
  scene:add(randy)

  -- show_you
  local title = m.Title('Calculus 101')
  local you = m.TexText('You')
  local arrow = m.Vector(m.DL, { color = m.WHITE })
  arrow:next_to(randy, m.UR)
  you:next_to(arrow:get_start(), m.UP)
  scene:play(m.Write(you), m.GrowArrow(arrow), randy:animate():change('erm', title))
  scene:wait()
  scene:play(m.Write(title, { run_time = 1 }))
  scene:play(m.FadeOut(m.VGroup(arrow, you)))

  -- show_images
  local images = {
    hard_work_image(), neat_example_image(), m.Tex('\\int x \\cos(x) \\, dx', { display = true }),
    physics_image(), m.Tex("(f/g)' = \\frac{gf' - fg'}{g^2}", { display = true }), getting_stuck_image(),
    aha_image(), graphical_intuition_image(),
  }
  local colors = m.color_gradient({ m.BLUE, m.YELLOW }, #images)
  local modes = { 'pondering', 'pondering', 'hesitant', 'hesitant', 'horrified', 'horrified', 'thinking', 'thinking' }
  local framed = {}
  for i, image in ipairs(images) do
    adjust_size(image)
    local frame = m.Rectangle({ width = IMAGE_W, height = IMAGE_H, color = colors[i], stroke_width = 2 })
    frame:move_to(image)
    local group = m.VGroup(image, frame)
    group:next_to(title, m.DOWN)
    local alt_i = ((i - 1) % 3) - 1
    group:shift(m.RIGHT * (alt_i * (IMAGE_W + m.LARGE_BUFF)))
    framed[i] = group
  end
  for i, group in ipairs(framed) do
    local anims = { m.FadeIn(group), randy:animate():change_mode(modes[i]) }
    if i >= 4 then anims[#anims + 1] = m.FadeOut(framed[i - 3]) end
    scene:play(unpack(anims))
    scene:wait()
    if i == 1 then scene:section('Examples and formulas', { source = 11 }) end
    if i == 5 then scene:section('Stuck, then aha', { source = 17 }) end
  end
  -- The video moves on sooner than the scene's waits (3 s here, 5 s below).
  scene:wait(1)

  -- show_mystery_topic
  scene:section('A topic you will not see', { source = 34 })
  local mystery_box = m.Rectangle({ width = IMAGE_W, height = IMAGE_H, stroke_color = m.YELLOW,
    fill_color = m.GREY_D, fill_opacity = 0.5 })
  mystery_box:scale(1.5)
  mystery_box:next_to(title, m.DOWN, m.MED_LARGE_BUFF)
  local q_marks = m.Tex('???'):scale(3)
  q_marks:move_to(mystery_box)
  local box = m.VGroup(mystery_box, q_marks)
  for i = #framed - 2, #framed do
    scene:play(framed[i]:animate({ run_time = 1.5 }):shift(m.DOWN):fade(1), randy:animate({ run_time = 1.5 }):change_mode('erm'))
    scene:remove(framed[i])
  end
  scene:wait()
  scene:play(m.FadeInFromDown(box), randy:animate():change_mode('confused'):look_at(box))
  scene:wait(0.5)
end
