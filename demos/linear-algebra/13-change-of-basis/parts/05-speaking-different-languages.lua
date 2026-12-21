-- SpeakingDifferentLanguages: one vector, "looks to be (3, 2)" and
-- "non, c'est (5/3, 1/3)".
--
-- Adapted from 3Blue1Brown's "Change of basis" (_2016/eola/chapter9.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local J = require 'parts.jennifer'

return function(scene)
  scene:section('Different languages', { source = 192 })
  local S = J.jennifer_scene(scene)
  local jenny, you = S.jenny, S.you
  local title = m.TexText('Different languages')
  title:to_edge(m.UP)

  local vector = m.Vector({ 3, 2 }, { color = m.YELLOW }) -- 2016 Vector() was YELLOW
  vector:center():shift(m.DOWN)
  you.coords = m.Matrix({ 3, 2 })
  you.text = m.TexText('Looks to be')
  jenny.coords = m.Matrix({ '5/3', '1/3' })
  jenny.text = m.TexText("Non, c'est")
  for _, pi in ipairs({ jenny, you }) do
    if pi ~= you then pi.coords:scale(0.8) end
    pi.coords:next_to(pi.text, m.RIGHT, m.MED_SMALL_BUFF)
    local content = m.VGroup(pi.text, pi.coords)
    local bubble = pi:get_bubble(content)
    bubble:shift((pi == you and m.RIGHT or m.LEFT) * m.MED_SMALL_BUFF)
    -- Smaller than the stand-in's default, clear of the title.
    bubble:scale(0.8, { about_edge = pi == you and m.DR or m.DL })
    pi.bubble = bubble
  end

  scene:add(you, jenny)
  scene:play(m.Write(title))
  scene:play(m.ShowCreation(vector), you:animate():look_at(vector), jenny:animate():look_at(vector))
  for _, pi in ipairs({ you, jenny }) do
    scene:play(m.ApplyMethod(pi, function(c) c:change_mode(pi == you and 'speaking' or 'sassy') end),
      m.ShowCreation(pi.bubble.shape), m.Write(pi.bubble.content))
    scene:play(m.Blink(pi))
  end
  scene:wait()
end
