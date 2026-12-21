-- BoundaryConditionInterlude (_2019/diffyq/part3/staging.py): the plan
-- (sine curves, linearity, Fourier series) as three pictures joined by
-- arrows, a detour through boundary conditions, and the last two pushed to
-- the next video. The thumbnails are titled cards here.
--
-- Adapted from 3Blue1Brown's "Solving the heat equation | DE3"
-- (github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local H = require 'parts.heat'

-- get_labeled_image: a 16:9 card with its title at the top.
-- Thumbnails drawn with the library where the video shows stills of the
-- earlier scenes (a sine graph, two graphs adding, a square wave's cosine
-- sum, a graph with flat ends).
local function curve(f, x0, x1, color)
  local pts = {}
  for i = 0, 60 do local x = x0 + (x1 - x0) * i / 60 pts[#pts + 1] = m.vec(x, f(x), 0) end
  return m.VMobject(pts, { color = color or m.YELLOW, stroke_width = 3 })
end

local function axes_box(w)
  return m.VGroup(m.Line(m.vec(0, 0, 0), m.vec(w, 0, 0), { stroke_width = 1.5, color = m.GREY_B }),
    m.Line(m.vec(0, -0.6, 0), m.vec(0, 0.6, 0), { stroke_width = 1.5, color = m.GREY_B }))
end

local THUMBS = {
  sine = function()
    return m.VGroup(axes_box(3), curve(function(x) return 0.5 * math.sin(x * 2 * math.pi / 3) end, 0, 3))
  end,
  linearity = function()
    local g = m.VGroup()
    for k, freq in ipairs({ 1, 3 }) do
      local part = m.VGroup(axes_box(1), curve(function(x) return 0.4 * math.sin(freq * x * math.pi) end, 0, 1))
      part:shift(m.RIGHT * (k - 1) * 1.6)
      g:add(part)
    end
    g:add(m.Tex('+'):move_to(m.vec(1.3, 0, 0)), m.Tex('='):move_to(m.vec(2.9, 0, 0)))
    local sum = m.VGroup(axes_box(1), curve(function(x) return 0.4 * (math.sin(x * math.pi) + math.sin(3 * x * math.pi)) end, 0, 1))
    sum:shift(m.RIGHT * 3.2)
    g:add(sum)
    return g
  end,
  fourier = function()
    local function sq(x)
      local s = 0
      for n = 1, 9, 2 do s = s + math.cos(n * math.pi * x) * (n % 4 == 1 and 1 or -1) / n end
      return 0.5 * 4 / math.pi * s
    end
    return m.VGroup(axes_box(3), curve(function(x) return sq(x / 3) end, 0, 3))
  end,
  boundary = function()
    return m.VGroup(axes_box(3), curve(function(x) return 0.5 * math.cos(x * math.pi / 3) end, 0, 3),
      m.Line(m.vec(-0.25, 0.5, 0), m.vec(0.25, 0.5, 0), { color = m.RED, stroke_width = 3 }),
      m.Line(m.vec(2.75, -0.5, 0), m.vec(3.25, -0.5, 0), { color = m.RED, stroke_width = 3 }))
  end,
}

local function labeled_image(text, thumb)
  local rect = m.ScreenRectangle({ height = 2, fill_color = m.BLACK, fill_opacity = 1, stroke_width = 0 })
  local border = m.ScreenRectangle({ height = 2, stroke_width = 2, color = m.WHITE })
  local text_mob = m.TexText(text)
  text_mob:next_to(rect:get_top(), m.DOWN, m.SMALL_BUFF)
  -- The thumbnail fills the space under the title.
  local image = THUMBS[thumb]()
  local room = text_mob:get_bottom()[2] - rect:get_bottom()[2] - 0.25
  image:set_width(2.8)
  if image:get_height() > room then image:set_height(room) end
  image:move_to(m.vec(rect:get_center()[1], (text_mob:get_bottom()[2] + rect:get_bottom()[2]) / 2, 0))
  return m.VGroup(rect, image, border, text_mob)
end

return function(scene)
  H.begin(scene, 'A detour through boundary conditions', 404)
  local background = m.FullScreenFadeRectangle({ fill_color = m.GREY_D, fill_opacity = 1 })
  background:shift(m.IN * 0.06)
  local images = m.VGroup(
    labeled_image('Sine curves', 'sine'),
    labeled_image('Linearity', 'linearity'),
    labeled_image('Fourier series', 'fourier')
  )
  for _, im in ipairs(images.submobjects) do im:set_height(3) end
  images:arrange(m.RIGHT, 1)
  images:set_width(m.FRAME_WIDTH - 1)
  local arrows = m.VGroup()
  for i = 1, 2 do
    local a = m.CurvedArrow(images[i]:get_top() + m.UP * 0.25, images[i + 1]:get_top() + m.UP * 0.25,
      { angle = -120 * H.DEG, color = m.WHITE })
    a:scale(0.7, { about_edge = m.DOWN })
    arrows:add(a)
  end

  local v_shift = m.DOWN * 2
  local bc_image = labeled_image('Boundary\\\\conditions', 'boundary')
  bc_image:set_height(images[1]:get_height())
  bc_image:next_to(images[2], m.UP)
  local new_arrow0 = m.CurvedArrow(arrows[1]:get_start() + v_shift, bc_image:get_left() + m.LEFT * 0.1,
    { angle = -90 * H.DEG, color = m.WHITE })
  local new_mid_arrow = m.CurvedArrow(bc_image:get_bottom(), images[2]:get_top() + v_shift + m.UP * 0.1,
    { angle = 60 * H.DEG, color = m.WHITE })

  scene:add(background, images[1])
  for i = 1, 2 do
    scene:play(m.FadeIn(images[i + 1], { shift = images[i]:get_center() - images[i + 1]:get_center() }),
      m.Create(arrows[i]))
  end
  scene:wait()
  scene:play(m.GrowFromCenter(bc_image), images:animate():shift(v_shift),
    m.Transform(arrows[1], new_arrow0), arrows[2]:animate():shift(v_shift))
  scene:play(m.Create(new_mid_arrow))
  scene:wait()

  -- From the boundary conditions to the next step.
  local rect1 = bc_image[3]:copy():set_stroke(m.YELLOW, 3)
  local rect2 = images[2][3]:copy():set_stroke(m.YELLOW, 3)
  scene:play(m.FadeIn(rect1))
  scene:play(m.Transform(rect1, rect2, { path_arc = 60 * H.DEG }))
  scene:play(m.FadeOut(rect1))

  -- Reorganize images: the sine curves and boundary conditions on the left,
  -- the rest brace-marked for the next video.
  local l_group = m.VGroup(images[1], bc_image)
  local r_group = m.VGroup(images[2], images[3])
  local l_target = l_group:copy():arrange(m.DOWN, m.LARGE_BUFF):center():to_edge(m.LEFT)
  local r_target = r_group:copy():arrange(m.DOWN, m.LARGE_BUFF):center():move_to(m.RIGHT * m.FRAME_WIDTH / 4)
  local brace = m.Brace(r_target, m.LEFT, { color = m.YELLOW })
  local nv_text = m.TexText('Next\\\\video', { color = m.YELLOW }):scale(1.5)
  nv_text:next_to(brace, m.LEFT)
  scene:play(m.Transform(l_group, l_target), m.Transform(r_group, r_target),
    m.FadeOut(m.VGroup(arrows, new_mid_arrow)))
  scene:play(m.GrowFromCenter(brace), m.FadeIn(nv_text, { shift = m.RIGHT }))
  scene:wait(0.5)
end
