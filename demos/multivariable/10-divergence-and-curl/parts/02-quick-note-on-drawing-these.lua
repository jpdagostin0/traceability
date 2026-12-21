-- QuickNoteOnDrawingThese: in the source a TeacherStudentsScene where the
-- teacher announces a note on drawing vector fields. The video cuts it: the
-- note is narrated over the magnet's field, which stays on screen until the
-- long vectors of the next scene, so this section only holds that picture.
--
-- Adapted from 3Blue1Brown's "Divergence and curl" (_2018/div_curl.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
return function(scene)
  scene:section('Quick note on drawing these', { source = 30 })
  -- As long as the cut scene (5.5 s), keeping later sections put.
  scene:wait(5.5)
end
