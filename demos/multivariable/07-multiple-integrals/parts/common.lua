-- Shared helpers for the parts: the 2D camera (most supplement scenes are
-- flat on the chapter's one ThreeDScene), VideoWrapper, cutaways that
-- leave a scene and resume it.
--
-- Adapted from 3Blue1Brown's "Why pi is in the normal distribution"
-- (_2023/gauss_int/ and custom/backdrops.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

local C = {}

--- manim's 2D camera on the shared ThreeDScene: looking down z, frame centred.
function C.flat(scene)
  scene:set_camera_orientation({ phi = 0, theta = -90 * m.DEGREES, zoom = 1, focus = m.ORIGIN })
end

--- Starts a part: a timeline section at video time `source`, a clean flat scene.
function C.start(scene, name, source)
  scene:section(name, { source = source })
  scene:clear()
  C.flat(scene)
end

--- custom/backdrops.py VideoWrapper: a grey backdrop, a dark screen with a
--- blue border and the title written above it, then a wait.
function C.video_wrapper(scene, title, wait_time, screen_title)
  local backdrop = m.FullScreenRectangle({ fill_color = m.GREY_E, fill_opacity = 1, stroke_width = 0 })
  local screen = m.ScreenRectangle({ height = 6.25, fill_color = m.BLACK, fill_opacity = 1, color = m.BLUE_D, stroke_width = 3 })
  screen:to_edge(m.DOWN)
  scene:add(backdrop, screen)
  if screen_title then
    local card = m.ImageMobject(screen_title, { height = 3, aspect = 16 / 9 })
    card:move_to(screen)
    scene:add(card)
  end
  if title then
    local text = m.TexText(title, { font_size = 60 })
    if text:get_width() > screen:get_width() then text:set_width(screen:get_width()) end
    text:next_to(screen, m.UP)
    scene:play(m.Write(text))
  end
  scene:wait(wait_time)
end

--- A cutaway: what is on screen is kept aside while `fn(scene)` plays on a
--- clean flat screen, then put back (the camera too: `camera` re-sets it).
function C.cutaway(scene, fn, camera)
  local saved = {}
  for i, mob in ipairs(scene.mobjects) do saved[i] = mob end
  scene:clear()
  C.flat(scene)
  fn(scene)
  scene:clear()
  for _, mob in ipairs(saved) do scene:add(mob) end
  if camera then scene:set_camera_orientation(camera) end
end

return C
