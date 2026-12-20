-- LaplaceTransformOfCosineSymbolically (second half), with IntegrationByParts:
-- a general frequency omega puts the poles at +-omega i; combining the two
-- fractions gives the table's s / (s^2 + omega^2). Run backwards, integration
-- by parts and partial fractions recover the exponential pieces.
--
-- Adapted from 3Blue1Brown's "But what is a Laplace Transform?" (_2025/laplace/main_equations.py, main_supplements.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local L = require 'parts.laplace'
local ctx = require 'parts.ctx'

local function lt_string(inner) return '\\int_0^\\infty ' .. inner .. ' e^{-{s}{t}} d{t}' end

return function(scene)
  scene:section('What a table would show', { source = 1874 })
  scene:clear()
  L.flat(scene)
  local S = ctx.sym
  scene:add(S.cos_t, S.arrow, S.fancy_L, S.lt_def, S.split_inside, S.side_eq, S.pole_sum)
  scene:wait(4)
  -- A general angular frequency omega.
  scene:section('Frequency omega', { source = 1885 })
  local kw = { display = true }
  local new = {
    L.tex('\\cos({w}{t})', kw), L.tex(lt_string('\\cos({w}{t})'), kw),
    L.tex('=' .. lt_string('\\left(\\frac{1}{2} e^{i{w}{t}} {+} \\frac{1}{2} e^{-i{w}{t}}\\right)'), kw),
    L.tex('\\frac{1}{2} \\frac{1}{{s} - {w} i} + \\frac{1}{2} \\frac{1}{{s} + {w} i}', kw),
  }
  local old = { S.cos_t, S.lt_def, S.split_inside, S.pole_sum }
  local anims = {}
  -- manim: each new piece takes the old one's width and place.
  for i = 1, 4 do
    new[i]:match_width(old[i])
    new[i]:move_to(old[i])
  end
  new[1]:scale(1.25, { about_edge = m.RIGHT })
  -- With omega the split integral is wider than the frame's right edge
  -- allows (it ran to x = 7.1): shrink it from its left end to fit.
  local limit = m.FRAME_WIDTH / 2 - m.MED_SMALL_BUFF
  local width = new[3]:get_width()
  local room = limit - new[3]:get_left()[1]
  if width > 0 and room < width then new[3]:scale(room / width, { about_edge = m.LEFT }) end
  for i = 1, 4 do anims[#anims + 1] = m.ReplacementTransform(old[i], new[i]) end
  local orect = m.SurroundingRectangle(new[1], { color = m.PINK, stroke_width = 2 })
  scene:play(m.Create(orect), anims[1])
  scene:wait()
  scene:play(anims[2], anims[3], anims[4], { run_time = 2 })
  scene:play(m.FadeOut(orect))
  scene:wait(6)
  -- Not the standard form: combine the fractions.
  scene:section('Combine the fractions', { source = 1908 })
  local lower_arrow = m.Tex('\\longleftarrow', { font_size = 60 }):next_to(new[4], m.LEFT)
  local steps = {
    '\\frac{1}{2}\\left(\\frac{{s} + {w} i}{({s} - {w} i)({s} + {w} i)} + \\frac{{s} - {w} i}{({s} - {w} i)({s} + {w} i)}\\right)',
    '\\frac{1}{2}\\left(\\frac{{s} + {w} i}{{s}^2 + {w}^2} + \\frac{{s} - {w} i}{{s}^2 + {w}^2}\\right)',
    '\\frac{1}{2} \\frac{{s} + {w} i + {s} - {w} i}{{s}^2 + {w}^2}',
    '\\frac{1}{2} \\frac{2{s}}{{s}^2 + {w}^2}',
    '\\frac{{s}}{{s}^2 + {w}^2}',
  }
  local mobs = {}
  for i, t in ipairs(steps) do
    mobs[i] = L.tex(t, { display = true })
    -- The first steps run past the zoomed-out frame's left edge (x = -8) in
    -- MathJax's wider glyphs: shrink just those to fit.
    local room = lower_arrow:get_left()[1] - m.MED_SMALL_BUFF - (-8 + 0.2)
    if mobs[i]:get_width() > room then mobs[i]:set_width(room) end
    mobs[i]:next_to(lower_arrow, m.LEFT)
  end
  -- frame.animate.set_height(8.5, about_edge=DR)
  scene:move_camera({ zoom = 8 / 8.5, focus = { -0.444, 0.25, 0 }, run_time = 2,
    added_anims = { m.Write(lower_arrow), m.FadeIn(mobs[1]) } })
  for i = 2, #mobs do
    scene:play(m.ReplacementTransform(mobs[i - 1], mobs[i]))
    scene:wait(i == #mobs and 1 or 0.6)
  end
  local answer = mobs[#mobs]
  scene:section('The table entry', { source = 1920 })
  scene:play(answer:animate():scale(1.5, { about_edge = m.RIGHT }))
  local arect = m.SurroundingRectangle(answer, { color = m.TEAL, stroke_width = 3 })
  scene:play(m.Create(arect))
  scene:wait(2)
  -- The logic could flow the other way.
  scene:section('The other way around', { source = 1924 })
  local direct = m.Tex('=', { font_size = 90 }):rotate(math.pi / 2):next_to(new[2], m.DOWN, m.MED_LARGE_BUFF)
  scene:play(lower_arrow:animate():set_opacity(0), m.VGroup(new[3], S.side_eq, new[4]):animate():set_opacity(0.2),
    L.surround(arect, m.VGroup(new[2], answer)), m.Write(direct))
  scene:wait(4)
  -- IntegrationByParts (a cutaway).
  scene:section('Integration by parts', { source = 1941 })
  local stash = {}
  for _, mob in ipairs(scene.mobjects) do stash[#stash + 1] = mob end
  scene:clear()
  L.flat(scene)
  local ibp = {
    'X = \\int_0^\\infty \\cos({w}{t}) e^{-{s}{t}} d{t}',
    'X = \\frac{{s}}{{w}} \\int_0^\\infty \\sin({w}{t}) e^{-{s}{t}} d{t}',
    'X = \\frac{{s}}{{w}} \\left(\\frac{1}{{w}} - \\frac{{s}}{{w}} \\int_0^\\infty \\cos({w}{t}) e^{-{s}{t}} d{t} \\right)',
    'X = \\frac{{s}}{{w}^2} \\left(1 - {s} X \\right)',
    'X\\left({w}^2 + {s}^2 \\right) = {s}',
    'X = \\frac{{s}}{{w}^2 + {s}^2}',
  }
  local col = m.VGroup()
  for _, t in ipairs(ibp) do col:add(L.tex(t, { font_size = 30, display = true })) end
  col:arrange(m.DOWN, 0.35, { aligned_edge = m.LEFT })
  col:to_edge(m.LEFT, m.LARGE_BUFF)
  local randy = m.Randolph({ height = 2 }):to_corner(m.DR)
  local rule = m.Tex('\\int u \\, dv = uv - \\int v \\, du'):next_to(randy, m.UP, m.MED_LARGE_BUFF)
  rule:shift_onto_screen()
  randy:look_at(col)
  scene:add(randy)
  scene:play(m.FadeIn(rule, { shift = m.UP }))
  scene:play(m.Write(col), { run_time = 3 })
  scene:play(randy:animate():look_at(col[#col.submobjects]))
  scene:wait(3)
  scene:clear()
  scene:set_camera_orientation({ zoom = 8 / 8.5, focus = { -0.444, 0.25, 0 } })
  scene:add(unpack(stash))
  -- Partial fractions expose the poles.
  scene:section('Partial fractions', { source = 1950 })
  -- Only the arrow turns along an arc (the source's set_anim_args).
  scene:play(lower_arrow:animate({ path_arc = math.pi }):set_opacity(1):rotate(math.pi),
    L.surround(arect, m.VGroup(answer, new[4])), new[4]:animate():set_opacity(1))
  scene:wait(8)
  scene:section('What it feels like in practice', { source = 1973 })
  scene:wait(4)
end
