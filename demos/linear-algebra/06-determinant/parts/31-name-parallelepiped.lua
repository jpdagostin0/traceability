-- NameParallelepiped: the name: parallelepiped.
--
-- Adapted from 3Blue1Brown's "The determinant" (_2016/eola/chapter5.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Parallelepiped', { source = 370 })
  -- Composited over the 3D footage in the video: the cube view stays and
  -- the word sits in the upper left.
  local letters = {}
  local word = '“Parallelepiped”'
  for _, ch in ipairs({ '“', 'P', 'a', 'r', 'a', 'l', 'l', 'e', 'l', 'e', 'p', 'i', 'p', 'e', 'd', '”' }) do
    letters[#letters + 1] = ch
  end
  letters[#letters + 1] = { arg_separator = '' }
  local mob = m.TexText(unpack(letters))
  mob.letters_word = true
  mob:to_corner(m.UL)
  local n = #letters - 1
  local half = math.floor(n / 2)
  local first = m.color_gradient({ m.X_COLOR, m.Y_COLOR }, half)
  local second = m.color_gradient({ m.Y_COLOR, m.Z_COLOR }, n - half)
  for i = 1, n do mob[i]:set_color(i <= half and first[i] or second[i - half]) end
  scene:play(m.Write(mob))
  scene:wait(2)
  local _ = word
end
