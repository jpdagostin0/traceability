-- ThinkAboutWithRepeatedApplication: "Obviously not!" (every term is
-- positive), what the expression means, and the fraction as f applied
-- again and again to a seed, here 1.
--
-- Adapted from 3Blue1Brown's "The other way to visualize derivatives"
-- (_2018/alt_calc.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local P = require 'parts.puzzle'

--- The scene after ask_question, with the first answer kept.
local function replay(scene, steps)
  local s = P.setup(scene, { remove_initial_rhs = false })
  scene:force_skipping()
  P.ask_question(s)
  for _, step in ipairs(steps or {}) do step(s) end
  scene:revert_to_original_skipping_status()
  return s
end

local T = { replay = replay }

setmetatable(T, { __call = function(_, scene)
  scene:section('Obviously not?', { source = 424 })
  local s = replay(scene)
  P.obviously_not(s)
  scene:section('What does it mean?', { source = 432 })
  P.ask_about_fraction(s)
  scene:section('Apply f again and again', { source = 437 })
  P.plug_func_into_self(s, 1, '1')
  local _ = m
end })

return T
