-- Scenes the video leaves and comes back to (DiscussLowercaseDs around the
-- rant and OtherViewsOfDx, LHopitalExample around
-- DerivativeLimitReciprocity): what was on screen is stashed and put back.
--
-- Adapted from 3Blue1Brown's "Limits, L'Hopital's rule, and epsilon delta
-- definitions" (_2017/eoc/chapter7.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local S = {}

--- The scene's current mobjects, to `resume` later.
function S.stash(scene)
  local saved = {}
  for i, mob in ipairs(scene.mobjects) do saved[i] = mob end
  return saved
end

--- Clears the scene and puts `saved` back on screen as it was.
function S.resume(scene, saved)
  scene:clear()
  scene.mobjects = {}
  for i, mob in ipairs(saved) do scene.mobjects[i] = mob end
  scene:add()
end

return S
