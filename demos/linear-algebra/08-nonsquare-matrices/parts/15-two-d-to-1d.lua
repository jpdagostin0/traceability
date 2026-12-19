-- TwoDTo1DTransform: the plane and the number line, then [1 2] presses the
-- plane onto the line.
--
-- Adapted from 3Blue1Brown's "Nonsquare matrices as transformations between
-- dimensions" (_2016/eola/footnote2.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local unpack = unpack or table.unpack

local P = require 'parts.two-d-to-1d'

return function(scene)
  scene:section('2d space to the number line', { source = 205 })
  local lts = P.setup(scene)
  local line = P.number_line()
  local plane_words = m.TexText('2d space')
  plane_words:next_to(lts.j_hat, m.UP, m.MED_SMALL_BUFF)
  plane_words:add_background_rectangle()
  local line_words = m.TexText('1d space (number line)')
  line_words:next_to(line, m.UP)

  scene:play(m.Write(plane_words))
  scene:wait()
  scene:remove(plane_words)
  local mobjects = {}
  for i, mob in ipairs(scene.mobjects) do mobjects[i] = mob end
  local fades = {}
  for i, mob in ipairs(mobjects) do fades[i] = m.FadeOut(mob) end
  fades[#fades + 1] = m.Create(line)
  scene:play(unpack(fades))
  scene:play(m.Write(line_words))
  scene:wait()
  scene:remove(line_words)
  local ins = {}
  for i, mob in ipairs(mobjects) do ins[i] = m.FadeIn(mob) end
  scene:play(unpack(ins))
  lts:apply_transposed_matrix(P.T_MATRIX)
  scene:play(m.Write(line:get_number_mobjects()))
  scene:wait()
end
