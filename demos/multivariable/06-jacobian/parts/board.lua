-- The Khan Academy blackboard between the animations. The video's
-- handwritten derivations have no manim source: these parts rebuild them
-- from the captions as TeX written on the board at the moments the
-- narration writes them. `B.ctx` carries the board from one part to the next.
--
-- Adapted from 3Blue1Brown's (Grant Sanderson's) "The Jacobian determinant"
-- for Khan Academy. CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

local B = { ctx = {} }

-- Chalk colours.
B.F1 = m.BLUE_C
B.F2 = m.YELLOW
B.X = m.GREEN_C
B.Y = m.RED_C

--- Display-style TeX in `color`.
function B.tex(s, color, size)
  return m.Tex(s, { display = true, color = color, font_size = size or 44 })
end

--- Writes mobjects onto the board (1.5 s by default).
function B.write(scene, run_time, ...)
  local anims = {}
  for _, mob in ipairs({ ... }) do anims[#anims + 1] = m.Write(mob) end
  anims[#anims + 1] = { run_time = run_time or 1.5 }
  scene:play(unpack(anims))
end

--- A matrix of display-style TeX entries.
function B.matrix(rows, opts)
  opts = opts or {}
  return m.Matrix(rows, {
    element_to_mobject_config = { display = true, font_size = opts.font_size or 44 },
    h_buff = opts.h_buff or 1.6, v_buff = opts.v_buff or 1.1,
    element_alignment_corner = m.ORIGIN,
  })
end

return B
