-- Introduction: "Matrices as linear transformations", the teacher saying this
-- one is particularly important, then everything but the title spreading
-- off screen. A TeacherStudentsScene with the stand-in pi creatures.
--
-- Adapted from 3Blue1Brown's "Linear transformations and matrices"
-- (_2016/eola/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
return function(scene)
  scene:section('Introduction', { source = 12 })
  scene:clear()
  local matrices_as = m.TexText('Matrices as', { color = m.YELLOW })
  local linear_transformations = m.TexText('Linear transformations', { color = m.YELLOW })
  local title = m.VGroup(matrices_as, linear_transformations):arrange(m.RIGHT, 0.2)
  title:to_edge(m.UP)
  scene:add(matrices_as, linear_transformations)
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  staging:teacher_says('Listen up folks, this one is \\\\ particularly important')
  staging:blink()
  staging:blink()
  staging:says(staging:get_teacher(), m.VectorizedPoint(), { kind = 'thought' })
  scene:remove(linear_transformations)
  local everything = m.VGroup(matrices_as, staging:get_pi_creatures())
  for _, bubble in pairs(staging.bubbles) do everything:add(bubble) end
  local radius = m.FRAME_X_RADIUS + m.FRAME_Y_RADIUS
  local function spread_out(p)
    local x, y = p[1], p[2] - 2
    local n = math.sqrt(x * x + y * y)
    if n < 1e-6 then return m.vec(0, -radius, 0) end
    return m.vec(radius * x / n, radius * y / n, 0)
  end
  everything:prepare_for_nonlinear_transform()
  scene:play(m.ApplyPointwiseFunction(spread_out, everything),
    m.ApplyFunction(function(mob) return mob:center():to_edge(m.UP) end, linear_transformations))
  scene:remove(everything)
end
