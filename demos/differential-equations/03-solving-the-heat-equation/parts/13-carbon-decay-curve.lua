-- CarbonDecayCurve with CarbonDecayingInMammoth (_2019/diffyq/part3/
-- staging.py): carbon-14 decaying at -k times itself, its exponential
-- graph, and atoms in a mammoth (a titled card here; the original is an
-- SVG drawing) disappearing at random, 20% per second.
--
-- Adapted from 3Blue1Brown's "Solving the heat equation | DE3"
-- (github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local H = require 'parts.heat'
local IG = require 'parts.investment-growth'

local log = math.log

return function(scene)
  H.begin(scene, 'Carbon-14 decay', 310)
  local function mammoth(T0, now)
    local card = m.ImageMobject('Mammoth', { height = 3.2, aspect = 1.3, color = m.GREY_BROWN or m.GREY_B })
    card:move_to(m.vec(4.4, 0.6, 0))
    local rnd = IG.random(11)
    local atoms = {}
    local lo, hi = card:get_corner(m.DL) + m.vec(0.3, 0.3, 0), card:get_corner(m.UR) - m.vec(0.3, 0.9, 0)
    for i = 1, 300 do
      local p = m.vec(lo[1] + (hi[1] - lo[1]) * rnd(), lo[2] + (hi[2] - lo[2]) * rnd(), 0)
      -- Each atom survives an exponential time with rate p_decay = 0.2.
      atoms[i] = { p = p, life = -log(1 - rnd() * 0.999999) / 0.2 }
    end
    local live = m.always_redraw(function()
      local t = now() - T0
      local g = m.VGroup()
      for _, a in ipairs(atoms) do
        if a.life > t then g:add(m.Dot(a.p, { radius = 0.03, color = m.GOLD })) end
      end
      return g
    end)
    return m.VGroup(card, live)
  end
  IG.run(scene, {
    output_tex = '^{14}C', output_color = m.GOLD, initial_value = 4, initial_value_tex = '^{14}C_0',
    k = -0.1, k_tex = '-k', time_rate = 6,
  }, mammoth, 4)
end
