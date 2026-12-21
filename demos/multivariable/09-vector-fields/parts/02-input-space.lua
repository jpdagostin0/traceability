-- InputSpace: a graph would need four dimensions, so the picture lives in
-- the input plane only: the video pastes hand-drawn x and y axes onto the
-- board.
--
-- Built from the Khan Academy video "Vector fields, introduction" (Grant
-- Sanderson; blackboard, no 3b1b/videos scene). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local B = require 'parts.board'

return function(scene, ctx)
  scene:section('Four dimensions', { source = 52 })

  scene:section('Only the input space', { source = 65 })
  local axes, labels = B.axes()
  B.at(scene, 70.5)
  scene:add(axes)
  B.at(scene, 73.5)
  B.write(scene, 1, labels[1])
  B.write(scene, 1, labels[2])
  ctx.axes, ctx.labels = axes, labels
end
