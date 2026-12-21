-- Composing nudges (7:16-7:44): partial f over partial x cancels with dx,
-- partial f over partial y with dy, and the two terms are the two paths by
-- which dt reaches f (dt -> dx -> df and dt -> dy -> df); each is only part
-- of the change in f, together they are all of it.
--
-- The video shows this on its blackboard: the derived rule boxed like the
-- chain rule at the top, the cancelling pieces marked, the two paths
-- traced on the picture. CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local B = require 'parts.board'

return function(scene, b)
  local r = b.rule
  scene:section('Composing nudges', { source = 436 })
  -- The video boxes the derived rule like the one at the top.
  scene:play(b.rule_box:animate():set_color(m.TEAL), m.Indicate(r, { color = m.WHITE, scale_factor = 1.03 }),
    { run_time = 1.5 })
  scene:play(m.Indicate(b.formula, { color = m.WHITE, scale_factor = 1.03 }), { run_time = 1.5 })
  scene:wait(2)

  -- talk_through_mvcr_parts: what cancels.
  scene:section('Partial f cancels with dx', { source = 441 })
  local rect = m.SurroundingRectangle(m.VGroup(r[3], r[4]), { color = m.YELLOW, buff = 0.1 })
  local x_slashes = m.VGroup(B.slash(r[3], 'lower'), B.slash(r[4], 'upper'))
  scene:play(m.Create(rect))
  scene:play(m.Create(x_slashes, { lag_ratio = 0.5 }))
  scene:wait(1.5)
  scene:section('and partial y with dy', { source = 446 })
  local y_slashes = m.VGroup(B.slash(r[6], 'lower'), B.slash(r[7], 'upper'))
  scene:play(rect:animate():become(m.SurroundingRectangle(m.VGroup(r[6], r[7]), { color = m.YELLOW, buff = 0.1 })),
    m.FadeOut(x_slashes))
  scene:play(m.Create(y_slashes, { lag_ratio = 0.5 }))
  scene:wait(0.5)

  -- The two paths on the picture: dt -> dx -> df and dt -> dy -> df.
  local x_path = m.VGroup(b.dt_arrow, b.dx_arrow, b.dfx_arrow)
  local y_path = m.VGroup(b.dt_arrow, b.dy_arrow, b.dfy_arrow)
  local function flash(path)
    return m.ShowCreationThenDestruction(path:copy():set_stroke(m.YELLOW, 6), { lag_ratio = 1, run_time = 1.5 })
  end
  scene:section('Two paths from t to f', { source = 449 })
  scene:play(m.FadeOut(y_slashes),
    rect:animate():become(m.SurroundingRectangle(m.VGroup(r[3], r[4]), { color = m.YELLOW, buff = 0.1 })))
  scene:play(flash(x_path))
  scene:section('Each only part of the change', { source = 453 })
  scene:play(rect:animate():become(m.SurroundingRectangle(m.VGroup(r[6], r[7]), { color = m.YELLOW, buff = 0.1 })))
  scene:play(flash(y_path))
  -- One long caption here needs a second more than the video gives it.
  scene:wait(2.5)

  scene:section('Together, all of the change in f', { source = 457 })
  scene:play(rect:animate():become(m.SurroundingRectangle(m.VGroup(r[3], r[4], r[5], r[6], r[7]),
    { color = m.YELLOW, buff = 0.1 })))
  for _ = 1, 2 do
    scene:play(flash(x_path), flash(y_path))
  end
  scene:play(m.FadeOut(rect), m.Indicate(b.df_arrow, { color = m.YELLOW }))
  scene:wait(1)
end
