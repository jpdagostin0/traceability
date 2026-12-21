-- Shared steps of the chapter's scenes: the colours and helpers at the top of
-- chapter8.py (get_vect_tex, the get_arc method of the 2D scenes), the
-- staging of one ThreeDScene that plays every manim scene of the video (2D
-- scenes look straight down on the xy plane; the 3D shots, rendered outside
-- chapter8.py, orbit the same space), and a table the 3D parts share.
--
-- Adapted from 3Blue1Brown's "Cross products" (_2016/eola/chapter8.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

local C = {}

C.U_COLOR = m.ORANGE
C.V_COLOR = m.YELLOW
C.W_COLOR = m.MAROON_B
C.P_COLOR = m.RED

--- What the 3D parts hand on to each other (the shown vectors, ...).
C.ctx = {}

--- `\vec{\textbf{s}}` for each letter (one string for one letter).
function C.vect_tex(...)
  local out = {}
  for i, s in ipairs({ ... }) do out[i] = '\\vec{\\textbf{' .. s .. '}}' end
  if #out == 1 then return out[1] end
  return unpack(out)
end

--- manim's 2D camera: straight down on the xy plane, the whole frame.
function C.flat(scene)
  scene:stop_ambient_camera_rotation()
  scene:set_camera_orientation({ phi = 0, theta = -90 * m.DEGREES, zoom = 1, focus = { 0, 0, 0 } })
end

--- The camera looking at space from above and in front.
function C.space(scene, opts)
  local o = { phi = 70 * m.DEGREES, theta = -50 * m.DEGREES, zoom = 1, focus = { 0, 0, 0.8 } }
  for k, v in pairs(opts or {}) do o[k] = v end
  scene:set_camera_orientation(o)
end

--- The x, y and z axes of the 3D shots (yellow in the video's renders).
function C.axes(extent)
  extent = extent or 4
  return m.ThreeDAxes({ x_range = { -extent, extent, 1 }, y_range = { -extent, extent, 1 },
    z_range = { -extent + 1, extent - 1, 1 }, axis_config = { color = m.YELLOW } })
end

--- A faded grid of the xy plane for the 3D shots.
function C.floor(n)
  return m.NumberPlane({ x_range = { -n, n, 1 }, y_range = { -n, n, 1 },
    background_line_style = { stroke_color = m.BLUE_D, stroke_width = 1.5, stroke_opacity = 0.5 },
    faded_line_ratio = 0 })
end

--- The parallelogram on `v` and `w` (points), filled.
function C.parallelogram(v, w, opts)
  opts = opts or {}
  v, w = m.tovec(v), m.tovec(w)
  local color = opts.color or m.BLUE
  return m.Polygon(m.ORIGIN, v, v + w, w, { color = color, stroke_width = opts.stroke_width or 2,
    fill_color = color, fill_opacity = opts.opacity or 0.4 })
end

--- The get_arc method of the 2D scenes: an arrow-tipped arc of `radius`
--- (2) from the direction of `v` towards `w`, nudged off both.
function C.get_arc(v, w, radius)
  local va, wa = v:get_angle(), w:get_angle()
  local nudge = 0.05
  local arc = m.Arc({ angle = (1 - 2 * nudge) * (wa - va), start_angle = va + nudge * (wa - va),
    radius = radius or 2, stroke_width = 8 })
  arc:add_tip()
  return arc
end

--- A title card over a screen rectangle (LastVideo, PrereqDeterminant,
--- NextVideo).
function C.title_and_screen(scene, text, opts)
  opts = opts or {}
  local title = m.TexText(text)
  if opts.width then title:set_width(opts.width) end
  if opts.height then title:set_height(opts.height) end
  title:to_edge(m.UP, opts.buff)
  -- The video plays the named chapter in the screen: a title card for it.
  local rect = m.Screen({ height = 6, color = m.BLUE, title = opts.card, subtitle = 'Essence of linear algebra',
    content = opts.content })
  rect:next_to(title, m.DOWN)
  scene:add(title)
  scene:play(m.Create(rect))
  scene:wait()
end

--- A TexText fixed in the frame with a backing.
function C.hud(mob)
  mob:add_background_rectangle()
  mob:fix_in_frame()
  return mob
end

--- A column vector's TeX (manim's matrix_to_tex_string).
function C.column_tex(entries)
  return '\\begin{bmatrix}' .. table.concat(entries, '\\\\') .. '\\end{bmatrix}'
end

--- Lays `mobs` out left to right and returns them as a VGroup.
function C.row(mobs, buff)
  local g = m.VGroup(unpack(mobs))
  g:arrange(m.RIGHT, buff)
  return g
end

return C
