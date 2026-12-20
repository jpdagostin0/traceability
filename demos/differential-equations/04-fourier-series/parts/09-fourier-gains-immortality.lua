-- FourierGainsImmortality (_2019/diffyq/part4/staging.py).
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- Fourier joins a wall of math's immortals (portraits as titled cards).
local m = require 'manim'

local MATHEMATICIANS = {
  'Pythagoras', 'Euclid', 'Archimedes', 'Fermat', 'Newton', 'Leibniz', 'Johann Bernoulli', 'Euler',
  'Joseph Fourier', 'Gauss', 'Riemann', 'Cantor', 'Noether', 'Ramanujan', 'Godel', 'Turing',
}

local P = {}

--- `get_immortals`: a 4 x 4 grid of portrait cards under a title, framed.
function P.get_immortals()
  local images = m.VGroup()
  local by_name = {}
  for _, name in ipairs(MATHEMATICIANS) do
    local card = m.ImageMobject(name, { height = 1, aspect = 0.8 })
    images:add(card)
    by_name[name] = card
  end
  images:arrange_in_grid({ n_rows = 4, buff = 0.2 })
  local frame = m.SurroundingRectangle(images, { color = m.WHITE })
  local title = m.TexText('Immortals of Math')
  title:match_width(frame)
  title:next_to(frame, m.UP)
  local result = m.VGroup(title, frame, images)
  result:set_height(m.FRAME_HEIGHT - 1)
  result:to_edge(m.RIGHT)
  result.images, result.by_name = images, by_name
  return result
end

function P.run(scene)
  scene:section('Fourier gains immortality', { source = 258 })
  scene:clear()
  local fourier = m.ImageMobject('Joseph Fourier', { height = 5, aspect = 0.8 })
  fourier:to_edge(m.LEFT)
  local name = m.TexText('Joseph Fourier')
  name:next_to(fourier, m.DOWN)
  local immortals = P.get_immortals()
  local slot = immortals.by_name['Joseph Fourier']
  immortals.images:remove(slot)
  scene:add(fourier, name)
  scene:play(m.LaggedStartMap(m.FadeIn, immortals, { lag_ratio = 0.1, run_time = 2 }))
  scene:play(m.TransformFromCopy(fourier, slot))
  scene:wait()
end

return setmetatable(P, { __call = function(_, scene) return P.run(scene) end })
