-- ShowVCoordinateMeaning and ShowVCoordinateMeaningAfterTransform: v (or
-- L(v)) equals its coordinates x, y, z, which scale i-hat, j-hat and k-hat
-- (or their images) in a sum. Played fixed in the frame over the 3D
-- ScaleAndAdd scenes, as the video composites them.
--
-- Adapted from 3Blue1Brown's "Three-dimensional linear transformations"
-- (_2016/eola/footnote.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local S = require 'parts.space'

local V = {}

V.CONFIG = {
  v_str = '\\vec{\\textbf{v}}',
  i_str = '\\hat{\\imath}',
  j_str = '\\hat{\\jmath}',
  k_str = '\\hat{k}',
  post_transform = false,
}

V.AFTER = {
  v_str = 'L(\\vec{\\textbf{v}})',
  i_str = 'L(\\hat{\\imath})',
  j_str = 'L(\\hat{\\jmath})',
  k_str = 'L(\\hat{k})',
  post_transform = true,
}

function V.construct(scene, config)
  local v = m.Tex(config.v_str)
  v:set_color(m.YELLOW)
  local eq = m.Tex('=')
  local coords = m.Matrix({ 'x', 'y', 'z' })
  local eq2 = eq:copy()
  local coords_group = coords
  if config.post_transform then
    local L, l_paren, r_paren = m.Tex('L'), m.Tex('('), m.Tex(')')
    for _, paren in ipairs({ l_paren, r_paren }) do
      paren:scale(2)
      paren:set_height(coords:get_height(), true)
    end
    coords_group = m.VGroup(L, l_paren, coords, r_paren):arrange(m.RIGHT, 0.1)
  end

  local parts = {}
  for _, s in ipairs({ 'x', config.i_str, '+', 'y', config.j_str, '+', 'z', config.k_str }) do
    parts[#parts + 1] = m.Tex(s)
  end
  local lin_comb = m.VGroup(unpack(parts))
  lin_comb:arrange(m.RIGHT, 0.1, { aligned_edge = config.post_transform and m.ORIGIN or m.DOWN })
  local new_x, new_y, new_z = parts[1], parts[4], parts[7]
  local i, j, k = parts[2], parts[5], parts[8]
  local plusses = { parts[3], parts[6] }
  i:set_color(m.X_COLOR)
  j:set_color(m.Y_COLOR)
  k:set_color(m.Z_COLOR)

  local everything = m.VGroup(v, eq, coords_group, eq2, lin_comb)
  everything:arrange(m.RIGHT, 0.2)
  -- The video's FRAME_WIDTH - 1 band, narrowed for the reader's portrait pane.
  everything:set_width((m.FRAME_WIDTH - 1) * 0.6)
  everything:to_edge(m.DOWN)
  if not config.post_transform then lin_comb:shift(m.UP * 0.35 * 0.6) end
  local backing = m.BackgroundRectangle(everything, { fill_opacity = 0.8, buff = 0.15 })
  S.hud(backing)
  S.hud(everything)
  scene:add(backing)

  scene:play(m.Write(v), m.Write(eq), m.Write(coords_group))
  scene:wait()
  local entries = coords:get_entries():copy()
  S.hud(entries)
  scene:play(
    m.Transform(entries, m.VGroup(new_x, new_y, new_z), { path_arc = -math.pi, lag_ratio = 0.5 }),
    m.Write(m.VGroup(eq2, i, j, k, plusses[1], plusses[2])),
    { run_time = 3 })
  scene:wait()
  return m.VGroup(backing, everything, entries)
end

return V
