-- The opening: the video starts on an empty blackboard and writes the title
-- "Vector field" in its top left corner while the narration names fluid
-- flow and electrodynamics. No manim source (the video's handwriting).
--
-- Built from the Khan Academy video "Vector fields, introduction" (Grant
-- Sanderson). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local B = require 'parts.board'

return function(scene, ctx)
  scene:section('Introduce vector fields', { source = 0 })
  scene:clear()
  local title = m.TexText('Vector field', { color = B.YELLOW })
  title:set_width(3.5)
  title:move_to({ -5.15, 3.3, 0 })
  B.at(scene, 0.5)
  B.write(scene, 7, title)
  ctx.title = title

  scene:section('Fluid flow', { source = 8 })
  scene:section('Electrodynamics', { source = 13 })
end
