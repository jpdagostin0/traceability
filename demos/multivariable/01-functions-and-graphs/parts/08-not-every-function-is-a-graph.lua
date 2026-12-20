-- A caution: a graph works here only because a two-dimensional input and a
-- one-dimensional output fit into three dimensions; a three-dimensional
-- input with a two-dimensional output would need a five-dimensional graph.
-- Built from the captions (no scene code for this Khan Academy video), in
-- manim's style for on-screen equations.
--
-- Adapted from 3Blue1Brown's "Introduction to 3d graphs" (Grant Sanderson for Khan Academy,
-- multivariable calculus). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local G = require 'parts.graph'

local hud = G.hud

return function(scene, ctx)
  scene:section('Not every function is a graph', { source = 354 })
  scene:play(m.FadeOut(ctx.scaled), m.FadeOut(ctx.graph), m.FadeOut(ctx.axes), m.FadeOut(ctx.labels),
    m.FadeOut(ctx.formula), { run_time = 1.5 })

  local headers = hud(m.VGroup(
    m.Text('input', { font_size = 34, color = m.GREEN }),
    m.Text('output', { font_size = 34, color = m.RED }),
    m.Text('graph', { font_size = 34, color = m.YELLOW })
  ))
  local xs = { -3.5, -0.5, 3 }
  for k = 1, 3 do headers[k]:move_to({ xs[k], 2.3, 0 }) end
  local function row(a, b, c, y)
    local r = hud(m.VGroup(
      m.Tex(a, { font_size = 60, color = m.GREEN }):move_to({ xs[1], y, 0 }),
      m.Tex('+', { font_size = 60 }):move_to({ (xs[1] + xs[2]) / 2, y, 0 }),
      m.Tex(b, { font_size = 60, color = m.RED }):move_to({ xs[2], y, 0 }),
      m.Tex('\\rightarrow', { font_size = 60 }):move_to({ (xs[2] + xs[3]) / 2, y, 0 }),
      m.Tex(c, { font_size = 60, color = m.YELLOW }):move_to({ xs[3], y, 0 })
    ))
    return r
  end
  local fits = row('2', '1', '3', 0.9)
  local too_many = row('3', '2', '5', -1.0)
  local check = hud(m.Tex('\\checkmark', { font_size = 60, color = m.GREEN }))
  check:move_to({ 5, 0.9, 0 })
  local cross = hud(m.VGroup(
    m.Line({ -0.35, -0.35, 0 }, { 0.35, 0.35, 0 }, { color = m.RED, stroke_width = 6 }),
    m.Line({ -0.35, 0.35, 0 }, { 0.35, -0.35, 0 }, { color = m.RED, stroke_width = 6 })
  ))
  cross:move_to({ 5, -1.0, 0 })

  scene:wait(8)
  scene:section('Two inputs and one output fit in three dimensions', { source = 369 })
  scene:play(m.FadeIn(headers[1]), m.Write(fits[1]))
  scene:wait(1)
  scene:play(m.FadeIn(headers[2]), m.Write(m.VGroup(fits[2], fits[3])))
  scene:wait(2)
  scene:play(m.FadeIn(headers[3]), m.Write(m.VGroup(fits[4], fits[5])))
  scene:play(m.Write(check))
  scene:wait(2)

  scene:section('A five-dimensional graph', { source = 383 })
  scene:play(m.Write(m.VGroup(too_many[1], too_many[2], too_many[3])))
  scene:wait(2)
  scene:play(m.Write(m.VGroup(too_many[4], too_many[5])))
  scene:play(m.Create(cross))
  scene:wait(3)

  ctx.caution = m.VGroup(headers, fits, too_many, check, cross)
end
