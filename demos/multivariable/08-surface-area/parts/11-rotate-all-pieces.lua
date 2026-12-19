-- RotateAllPiecesWithExpansion: the sphere's pieces fly apart, each turns
-- 90 degrees, and together they become the cylinder.
--
-- Adapted from 3Blue1Brown's "But why is a sphere's surface area four times
-- its shadow?" (_2018/sphere_area.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local P = require 'parts.06-show-projection'

local DEG = m.DEGREES

return function(scene)
  scene:section('Rotate every piece', { source = 536 })
  scene:clear()
  local st = P.setup_shapes(scene, { radius = 1.5 })
  local sphere, cylinder, ghost_sphere = st.sphere, st.cylinder, st.ghost_sphere
  ghost_sphere:scale(0.99)

  -- Shuffle sphere and cylinder the same way.
  C.shuffle(sphere.submobjects, C.random(11))
  C.shuffle(cylinder.submobjects, C.random(11))

  local rand = C.random(5)
  for _, piece in ipairs(sphere.submobjects) do
    local a = piece:get_anchors()
    local pts = {}
    for _, p in ipairs({ a[4], a[1], a[2], a[3] }) do
      pts[#pts + 1], pts[#pts + 2], pts[#pts + 3] = p[1], p[2], p[3]
    end
    piece.points = pts
    piece:shift(m.ORIGIN)
    piece:generate_target()
    piece.target:move_to((1 + rand()) * piece:get_center())
  end

  scene:add(ghost_sphere, sphere)
  scene:wait()
  scene:play(m.LaggedStartMap(m.MoveToTarget, sphere, { run_time = 3 }))
  scene:wait()
  local anims = {}
  for _, piece in ipairs(sphere.submobjects) do
    anims[#anims + 1] = m.Rotate(piece, 90 * DEG, { axis = piece:get_center() })
  end
  scene:play(unpack(anims))
  scene:wait()
  scene:play(m.Transform(sphere, cylinder, { run_time = 2 }))
  scene:wait(5)
  scene:stop_ambient_camera_rotation()
end
