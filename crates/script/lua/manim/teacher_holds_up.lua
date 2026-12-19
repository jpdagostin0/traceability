-- TeacherStudentsScene's `screen` and `teacher_holds_up`: the teacher
-- raises a mobject over their hand (3b1b's teacher-and-students staging).

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local Staging = I.TeacherStudentsStaging

--- The point the teacher holds things up at: above the teacher's upper left.
function Staging:get_hold_up_spot()
  return self.teacher:get_corner(M.UL) + M.UP * M.MED_LARGE_BUFF
end

--- The screen in the upper left that the creatures look at (a 16:9 outline
--- 4 high, manim's `self.screen`), made on first use; not added to the scene.
function Staging:get_screen()
  if not self.screen then
    self.screen = M.ScreenRectangle({ height = 4 }):to_corner(M.UL)
  end
  return self.screen
end

--- The teacher holds `mob` up: it rises into place over the teacher's hand
--- (FadeInFromDown) with `opts.added_anims`; `opts.target_mode`
--- ('raise_right_hand') is the teacher's mood, `opts.run_time` (1).
function Staging:teacher_holds_up(mob, opts)
  opts = opts or {}
  mob:move_to(self:get_hold_up_spot(), M.DOWN)
  mob:shift_onto_screen()
  self.teacher:change_mode(opts.target_mode or 'raise_right_hand')
  local anims = { M.FadeInFromDown(mob) }
  for _, a in ipairs(opts.added_anims or {}) do anims[#anims + 1] = a end
  anims[#anims + 1] = { run_time = opts.run_time or 1 }
  self.scene:play(unpack(anims))
  return mob
end
