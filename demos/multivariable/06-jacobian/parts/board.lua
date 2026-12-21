-- The Khan Academy screen of the video: the manim animation in the left
-- half and the handwritten blackboard in the right half, both on screen the
-- whole time. The handwriting has no manim source: these helpers rebuild it
-- from the video as TeX written at the moments and places the video writes
-- it. Board items are fixed in the frame (frame units, right half x 0..7.1),
-- left out of the zoomed camera, and drawn over black masks that crop the
-- animation to the window the video shows it in.
--
-- Adapted from 3Blue1Brown's (Grant Sanderson's) "The Jacobian determinant"
-- for Khan Academy. CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local unpack = unpack or table.unpack

local B = { ctx = {} }

-- Chalk colours of the video.
B.GREEN = 0x6FB64F
B.RED = 0xE06C7A
B.YELLOW = 0xE8C33A
B.WHITE = 0xE6E6E6

-- The animation: the 2015 manim frame shown at 0.63 of the screen with its
-- top right corner at the middle of the screen, 0.41 above the centre; the
-- screen cuts its left and bottom off. In world units the screen's centre is
-- (7.32, 3.35) and the window world x -3.97..7.11, y -3.0..4.0.
B.ZOOM = 0.63
B.FOCUS = { 7.32, 3.35, 0 }

local BOARD_Z = 300

-- How far the board is scrolled up (frame units).
B.offset = 0

--- Fixes `mob` in the frame on the board layer.
function B.hud(mob)
  mob:fix_in_frame()
  mob:hide_in_zoomed_cameras()
  mob:set_z_index(BOARD_Z)
  for _, member in ipairs(mob:get_family()) do
    member.on_board = true
    member.board_offset = B.offset
  end
  return mob
end

--- Moves a mobject placed while the board was scrolled elsewhere to where
--- the board is now (the board scrolls only what is written on it).
local function follow(mob)
  local d = B.offset - (mob.board_offset or B.offset)
  if d ~= 0 then mob:shift(m.UP * d) end
  for _, member in ipairs(mob:get_family()) do member.board_offset = B.offset end
end

--- Display-style TeX in `color`, `height` frame units tall (optional).
function B.tex(s, color, height)
  local t = m.Tex(s, { color = color or B.WHITE, font_size = 72 })
  if height then t:set_height(height) end
  return t
end

--- Places `mob` with its left edge at x and its centre at y (frame units).
function B.at(mob, x, y)
  mob:move_to({ x, y, 0 }, m.LEFT)
  return B.hud(mob)
end

--- The board's mobjects, scrolled together.
B.board = m.VGroup()

--- Writes mobjects onto the board (1.5 s by default).
function B.write(scene, run_time, ...)
  local anims = {}
  for _, mob in ipairs({ ... }) do
    follow(mob)
    B.board:add(mob)
    anims[#anims + 1] = m.Write(mob)
  end
  anims[#anims + 1] = { run_time = run_time or 1.5 }
  scene:play(unpack(anims))
end

--- Draws mobjects (lines, loops) onto the board.
function B.draw(scene, run_time, ...)
  local anims = {}
  for _, mob in ipairs({ ... }) do
    follow(mob)
    B.board:add(mob)
    anims[#anims + 1] = m.ShowCreation(mob)
  end
  anims[#anims + 1] = { run_time = run_time or 1 }
  scene:play(unpack(anims))
end

--- Erases board mobjects.
function B.erase(scene, ...)
  local anims = {}
  for _, mob in ipairs({ ... }) do
    B.board:remove(mob)
    anims[#anims + 1] = m.FadeOut(mob)
  end
  anims[#anims + 1] = { run_time = 0.5 }
  scene:play(unpack(anims))
end

--- Scrolls the board to `offset` frame units above where it started.
function B.scroll_to(scene, offset, run_time)
  B.scroll(scene, offset - B.offset, run_time)
end

--- Scrolls the board up by `dy` frame units.
function B.scroll(scene, dy, run_time)
  B.offset = B.offset + dy
  local anims = {}
  for _, mob in ipairs(B.board.submobjects) do
    anims[#anims + 1] = mob:animate():shift(m.UP * dy)
    for _, member in ipairs(mob:get_family()) do member.board_offset = B.offset end
  end
  anims[#anims + 1] = { run_time = run_time or 2 }
  scene:play(unpack(anims))
end

--- A loop (thin ellipse) from p to q around a matrix diagonal.
function B.loop(p, q, color)
  local dx, dy = q[1] - p[1], q[2] - p[2]
  local len = math.sqrt(dx * dx + dy * dy)
  local e = m.Ellipse({ width = len + 0.7, height = 0.55 })
  e:set_stroke(color or B.WHITE, 2)
  e:rotate(math.atan2(dy, dx))
  e:move_to({ (p[1] + q[1]) / 2, (p[2] + q[2]) / 2, 0 })
  return B.hud(e)
end

--- A matrix of TeX entries in `colors[i][j]`, brackets `bracket_color`.
function B.matrix(rows, colors, bracket_color, opts)
  opts = opts or {}
  local mat = m.Matrix(rows, {
    element_to_mobject_config = { font_size = 72 },
    h_buff = opts.h_buff or 1.6, v_buff = opts.v_buff or 1.1,
    element_alignment_corner = m.ORIGIN,
  })
  local e = mat:get_mob_matrix()
  for i, row in ipairs(colors or {}) do
    for j, c in ipairs(row) do e[i][j]:set_color(c) end
  end
  mat:get_brackets():set_color(bracket_color or B.WHITE)
  return mat
end

--- A short check mark.
function B.check(x, y, color)
  local c = m.VMobject({ { x - 0.12, y + 0.02, 0 }, { x - 0.03, y - 0.1, 0 }, { x + 0.14, y + 0.14, 0 } })
  c:set_stroke(color or B.YELLOW, 3)
  return B.hud(c)
end

--- Black masks around the animation's window (frame units), over the
--- animation and under the board.
function B.masks(scene)
  local function rect(x0, y0, x1, y1)
    local r = m.Rectangle({ width = x1 - x0, height = y1 - y0 })
    r:set_stroke(m.BLACK, 0)
    r:set_fill(m.BLACK, 1)
    r:move_to({ (x0 + x1) / 2, (y0 + y1) / 2, 0 })
    r:fix_in_frame()
    r:hide_in_zoomed_cameras()
    r:set_z_index(BOARD_Z - 10)
    return r
  end
  -- Window: x -7.11..-0.13, y -4..0.41 of the frame; masks reach far past
  -- the frame for the reader's taller pane.
  local masks = m.VGroup(
    rect(-0.13, -30, 30, 30),
    rect(-30, 0.41, -0.13, 30),
    rect(-30, -30, -0.13, -4),
    rect(-30, -4, -7.11, 0.41))
  masks.on_board = true
  scene:add(masks)
  return masks
end

return B
