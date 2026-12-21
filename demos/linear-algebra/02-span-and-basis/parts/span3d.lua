-- The video's 3D span scenes (IntroduceThreeDSpan, ThreeDVectorSpan,
-- LinearCombinationOfThreeVectors, VaryingLinearCombinationOfThreeVectors,
-- ThirdVectorOnSpanOfFirstTwo, ThirdVectorOutsideSpanOfFirstTwo): their
-- classes in chapter2.py are empty (`pass`; the footage was made with a
-- separate 3D tool), so these are rebuilt from the narration with the
-- chapter's colours: vectors in space scaled and added tip to tail while
-- readouts show the scalars, the tip's trail, and the span sheet.
--
-- Adapted from 3Blue1Brown's "Linear combinations, span, and basis vectors"
-- (_2016/eola/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local S = {}

S.V = m.vec(2, 1, 0.5)
S.W = m.vec(-1, 2, 1)
-- A third vector on the span of v and w, and one off it.
S.U_ON = S.V * 0.6 - S.W * 0.7
S.U_OFF = m.vec(0.5, -1.5, 2)

S.CAMERA = { phi = 70 * m.DEGREES, theta = -60 * m.DEGREES, zoom = 0.85, focus = { 0, 0, 0.5 } }

--- Clears the scene to the 3D axes, seen from `S.CAMERA` (unless
--- `opts.keep_camera`). Returns the state the other steps take.
function S.setup(scene, opts)
  opts = opts or {}
  scene:clear()
  if not opts.keep_camera then scene:set_camera_orientation(S.CAMERA) end
  local axes = m.ThreeDAxes({ x_range = { -5, 5, 1 }, y_range = { -5, 5, 1 }, z_range = { -3, 4, 1 } })
  -- The video's 3D footage draws yellow axes.
  axes:set_stroke(m.YELLOW, 2)
  scene:add(axes)
  return { scene = scene, axes = axes, vectors = {}, colors = {}, arrows = {} }
end

--- The plane through the origin spanned by `p` and `q` (`opts.extent`
--- of each either way, 2.5), translucent grey like the video's sheet.
function S.sheet(p, q, opts)
  opts = opts or {}
  local e = opts.extent or 2.5
  local sheet = m.Surface(function(s, t)
    local r = p * s + q * t
    return { r[1], r[2], r[3] }
  end, { u_range = { -e, e }, v_range = { -e, e }, resolution = { 8, 8 },
    color = opts.color or m.GREY, opacity = opts.opacity or 0.55 })
  if opts.shift then sheet:shift(opts.shift) end
  return sheet
end

--- Grows vector `coords` (colour `color`) from the origin.
function S.grow(st, coords, color)
  local arrow = m.Vector(coords, { color = color })
  st.vectors[#st.vectors + 1] = m.vec(coords[1], coords[2], coords[3])
  st.colors[#st.colors + 1] = color
  st.arrows[#st.arrows + 1] = arrow
  st.scene:play(m.GrowArrow(arrow))
  return arrow
end

--- The scaled vectors tip to tail, the sum (green, as in the video's 3D
--- footage) and the scalar readouts.
local function shapes(st, scalars)
  local out, tail = {}, m.vec(0, 0, 0)
  for i, base in ipairs(st.vectors) do
    local head = tail + base * scalars[i]
    out[#out + 1] = m.Arrow(tail, head, { buff = 0, color = st.colors[i] })
    tail = head
  end
  out[#out + 1] = m.Vector(tail, { color = m.GREEN })
  local names = { 'a', 'b', 'c' }
  local lines = m.VGroup()
  for i = 1, #st.vectors do
    lines:add(m.Tex(string.format('%s = %.2f', names[i], scalars[i]), { color = st.colors[i], font_size = 36 }))
  end
  lines:arrange(m.DOWN, 0.15, { aligned_edge = m.LEFT })
  lines:to_corner(m.UL, 0.4)
  lines:add_background_rectangle()
  lines:fix_in_frame()
  out[#out + 1] = lines
  return out, tail
end

--- Adds vector `coords` (colour `color`) at once, as `S.grow` would.
function S.place(st, coords, color)
  local arrow = m.Vector(coords, { color = color })
  st.vectors[#st.vectors + 1] = m.vec(coords[1], coords[2], coords[3])
  st.colors[#st.colors + 1] = color
  st.arrows[#st.arrows + 1] = arrow
  st.scene:add(arrow)
  return arrow
end

--- The vectors move tip to tail and the sum and the readouts appear.
function S.start_combination(st)
  st.scalars = {}
  for i = 1, #st.vectors do st.scalars[i] = 1 end
  local target = shapes(st, st.scalars)
  local anims = {}
  for i, arrow in ipairs(st.arrows) do anims[i] = m.Transform(arrow, target[i]) end
  st.sum = target[#st.vectors + 1]
  st.readouts = target[#st.vectors + 2]
  anims[#anims + 1] = m.GrowArrow(st.sum)
  anims[#anims + 1] = m.FadeIn(st.readouts)
  st.scene:play(unpack(anims))
end

--- Turns the knobs: the scalars go to `scalars` over `opts.run_time` (2),
--- everything following; `opts.trail` leaves a dot at the new tip.
function S.move(st, scalars, opts)
  opts = opts or {}
  local from = {}
  for i, s in ipairs(st.scalars) do from[i] = s end
  local members = {}
  for _, a in ipairs(st.arrows) do members[#members + 1] = a end
  members[#members + 1] = st.sum
  members[#members + 1] = st.readouts
  local anims = { m.UpdateFromAlphaFunc(m.VGroup(unpack(members)), function(c, t)
    local now = {}
    for i = 1, #from do now[i] = from[i] + (scalars[i] - from[i]) * t end
    local s = shapes(st, now)
    for i, sub in ipairs(c.submobjects) do sub:become(s[i]) end
  end, { run_time = opts.run_time or 2 }) }
  for _, a in ipairs(opts.added_anims or {}) do anims[#anims + 1] = a end
  st.scene:play(unpack(anims))
  st.scalars = scalars
  if opts.trail then
    local _, tip = shapes(st, scalars)
    st.scene:add(m.Dot(tip, { color = m.GREEN, radius = 0.06 }))
  end
  if opts.wait ~= 0 then st.scene:wait(opts.wait or 0.5) end
end

--- The caption cut-ins between 3D shots: a cleared 2D frame seen from above.
function S.cut_to_words(scene)
  scene:clear()
  C.top_view(scene)
end

return S
