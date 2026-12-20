-- Helpers shared by the parts: coloured TeX (the source's t2c maps), boxes
-- around single TeX parts, the Laplace-arrow builders of derivatives.py and
-- derivative_supplements.py, the camera moves of the 2D scenes, and saving
-- and restoring the screen around cutaways.
--
-- Adapted from 3Blue1Brown's "Why Laplace transforms are so useful"
-- (_2025/laplace/ of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local C = {}

function C.hex(c)
  if type(c) == 'string' then return c end
  return string.format('#%06X', c)
end

-- x(t), x'(t), x''(t): color_gradient([TEAL, RED], 3, interp_by_hsl=True).
C.X_COLORS = { m.TEAL, m.interpolate_color(m.TEAL, m.RED, 0.5), m.RED }
C.S_COLOR, C.T_COLOR, C.W_COLOR = m.YELLOW, m.BLUE, m.PINK

-- Markers in TeX strings: `@s` is a yellow s, `@t` a blue t, `@w` a pink
-- omega, `@x`/`@v`/`@a` are x(t), x'(t), x''(t), `@p`/`@q` x_0 and v_0,
-- `@c` a teal c (c_n). One pass, so replacements are never re-matched.
local MARKS = {
  s = { 's', C.S_COLOR }, t = { 't', C.T_COLOR }, w = { '\\omega', C.W_COLOR },
  x = { 'x(t)', C.X_COLORS[1] }, v = { "x'(t)", C.X_COLORS[2] }, a = { "x''(t)", C.X_COLORS[3] },
  p = { 'x_0', C.X_COLORS[1] }, q = { 'v_0', C.X_COLORS[2] }, c = { 'c', m.TEAL },
}

function C.color_tex(s)
  return (s:gsub('@(%a)', function(k)
    local mark = MARKS[k]
    if not mark then return '@' .. k end
    return '{\\textcolor{' .. C.hex(mark[2]) .. '}{' .. mark[1] .. '}}'
  end))
end

--- `m.Tex` of the strings with the markers coloured; options last.
function C.tex(...)
  local args = { ... }
  local opts = {}
  if type(args[#args]) == 'table' then opts = table.remove(args) end
  for i, s in ipairs(args) do args[i] = C.color_tex(s) end
  args[#args + 1] = opts
  return m.Tex(unpack(args))
end

--- `C.tex` (display style, as every `m.Tex` now).
function C.dtex(...)
  local args = { ... }
  local opts = {}
  if type(args[#args]) == 'table' then opts = table.remove(args) end
  args[#args + 1] = opts
  return C.tex(unpack(args))
end

--- The ink box of a TeX part (a part's own box is the whole expression's,
--- centred on its ink): centre, width and height.
function C.ink_box(part)
  local center = part:get_center()
  local w, h = part:get_width(), part:get_height()
  local text = part.text
  if text and pipeline.text and pipeline.text.bounds then
    local size = 1
    local mw, mh = pipeline.text.measure(text, size)
    local x0, y0, x1, y1 = pipeline.text.bounds(text, size)
    if mw and mw > 1e-6 and x1 and x1 > x0 then
      w = w * (x1 - x0) / mw
      h = h * (y1 - y0) / mh
    end
  end
  return center, w, h
end

--- SurroundingRectangle of a mobject, or of TeX parts by their ink.
function C.rect(mobs, opts)
  opts = opts or {}
  local buff = opts.buff or 0.15
  if type(mobs) ~= 'table' or mobs.submobjects then mobs = { mobs } end
  local x0, y0, x1, y1 = math.huge, math.huge, -math.huge, -math.huge
  local function grow(c, w, h)
    x0, x1 = math.min(x0, c[1] - w / 2), math.max(x1, c[1] + w / 2)
    y0, y1 = math.min(y0, c[2] - h / 2), math.max(y1, c[2] + h / 2)
  end
  for _, mob in ipairs(mobs) do
    if mob.text and mob.tex_string then
      grow(C.ink_box(mob))
    else
      grow(mob:get_center(), mob:get_width(), mob:get_height())
    end
  end
  if x0 > x1 then x0, x1, y0, y1 = 0, 0, 0, 0 end
  return m.Rectangle({
    width = x1 - x0 + 2 * buff, height = y1 - y0 + 2 * buff,
    color = opts.color or m.YELLOW, stroke_width = opts.stroke_width or 4,
    fill_opacity = opts.fill_opacity or 0, fill_color = opts.fill_color,
  }):move_to({ (x0 + x1) / 2, (y0 + y1) / 2, 0 })
end

--- An arrow with an L label beside its middle (PreviewStrategy.get_lt_arrow).
function C.lt_arrow(m1, m2, opts)
  opts = opts or {}
  local a = type(m1) == 'table' and m1.get_center and m1 or nil
  local b = type(m2) == 'table' and m2.get_center and m2 or nil
  local p1, p2 = a and a:get_center() or m1, b and b:get_center() or m2
  local dx, dy = p2[1] - p1[1], p2[2] - p1[2]
  local len = math.sqrt(dx * dx + dy * dy)
  local ux, uy = dx / len, dy / len
  -- Leave the mobjects' boxes, as manim's Arrow(m1, m2, buff).
  local function exit(mob, sign)
    if not mob then return 0 end
    local hw, hh = mob:get_width() / 2, mob:get_height() / 2
    local tx = math.abs(ux) > 1e-6 and hw / math.abs(ux) or math.huge
    local ty = math.abs(uy) > 1e-6 and hh / math.abs(uy) or math.huge
    return math.min(tx, ty)
  end
  local buff = opts.buff or 0.15
  local s = exit(a) + buff
  local e = len - exit(b) - buff
  if e - s < 0.3 then s, e = len / 2 - 0.15, len / 2 + 0.15 end
  local start = { p1[1] + ux * s, p1[2] + uy * s, 0 }
  local stop = { p1[1] + ux * e, p1[2] + uy * e, 0 }
  local arrow = m.Arrow(start, stop, { buff = 0, color = opts.color or m.WHITE,
    stroke_width = opts.stroke_width or 4, tip_length = 0.2 })
  local label = C.tex(opts.label_tex or '\\mathcal{L}', { font_size = opts.label_font_size or 36 })
  label:move_to({ (start[1] + stop[1]) / 2, (start[2] + stop[2]) / 2, 0 })
  -- rotate_vector(direction, 90 degrees), 1.25 label heights out.
  local off = 1.25 * math.max(label:get_height(), 0.3)
  label:shift({ -uy * off, ux * off, 0 })
  local group = m.VGroup(arrow, label)
  group.arrow, group.label = arrow, label
  return group
end

function C.grow_lt_arrow(group, opts)
  local arrow = group[1]
  local v = arrow:get_end() - arrow:get_start()
  return m.AnimationGroup(m.GrowArrow(arrow), m.FadeIn(group[2], { shift = v * 0.25 }), opts)
end

--- derivative_supplements.get_lt_group: src, an arrow right with L above, trg.
function C.lt_group(src, trg, opts)
  opts = opts or {}
  local buff = opts.buff or 0.25
  local arrow = m.Vector(m.RIGHT * (opts.arrow_length or 1.5),
    { stroke_width = opts.arrow_thickness or 4, tip_length = 0.25 })
  arrow:next_to(src, m.RIGHT, buff)
  trg:next_to(arrow, m.RIGHT, buff)
  local label = m.Tex('\\mathcal{L}', { font_size = opts.label_font_size or 48 })
  label:next_to(arrow, m.UP, 0.1)
  return m.VGroup(src, arrow, label, trg)
end

--- manim's frame.reorient(0, 0, 0, center, height) in a 2D part.
function C.frame_to(scene, center, height, opts)
  opts = opts or {}
  scene:move_camera({
    phi = 0, theta = -90 * m.DEGREES, zoom = 8 / (height or 8), focus = { center[1], center[2], 0 },
    run_time = opts.run_time or 1, rate_func = opts.rate_func, added_anims = opts.added_anims,
  })
end

--- A fresh 2D shot: empty screen, manim's default frame.
function C.start(scene, name, source)
  scene:section(name, { source = source })
  scene:stop_ambient_camera_rotation()
  scene:clear()
  scene:set_camera_orientation({ phi = 0, theta = -90 * m.DEGREES, zoom = 1, focus = { 0, 0, 0 } })
end

-- A part the video leaves and resumes keeps its screen here.
C.saved = {}

function C.save(key, scene, extra)
  local list = {}
  for _, mob in ipairs(scene.mobjects) do list[#list + 1] = mob end
  C.saved[key] = { mobjects = list, extra = extra }
end

function C.restore(key, scene)
  local saved = C.saved[key]
  scene:clear()
  for _, mob in ipairs(saved.mobjects) do scene:add(mob) end
  return saved.extra
end

--- Something the port cannot show (stock footage): a titled card.
function C.placeholder(scene, title, caption, duration)
  local card = m.ImageMobject(title, { height = 5, caption = caption })
  scene:play(m.FadeIn(card))
  scene:wait(math.max(0, duration - 2))
  scene:play(m.FadeOut(card))
end

--- `obj:animate()` style shortcut with options.
function C.fade_to(mob, opacity)
  return mob:animate():set_opacity(opacity)
end

return C
