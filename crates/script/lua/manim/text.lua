-- Text and TeX, numbers, braces, value trackers and redrawn mobjects.

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local sqrt, atan2, floor, abs, min, max, PI = math.sqrt, math.atan2, math.floor, math.abs, math.min, math.max, math.pi
local tovec, rgb, Mobject, class, current = I.tovec, I.rgb, I.Mobject, I.class, I.current
local new_mobject, touch, VMobject, vmobject = I.new_mobject, I.touch, I.VMobject, I.vmobject

--- Settings shared by every mobject made after they change (manimgl's
--- `manim_config`). `font_size_for_unit_height` (144, manimgl's): the font
--- size at which a "0" is one unit tall, so font 48 is 1/2 unit per em.
--- Measured on the videos (2016 eola, 2017 eoc, 2019 diffyq), the older
--- manim's TeX has this size too, within ~7% (108, font 48 = 2/3 unit per
--- em, made the ports' text 4/3 too large and wide formulas left the
--- frame). Set it once at the top of a scene.
M.config = M.config or {}

-- The height of the ink of a "0" per em of the TeX font (Computer Modern).
local ZERO_EM = 0.666
-- manimgl's default `font_size_for_unit_height`.
local UNIT_HEIGHT_FONT = 144

--- World units per em per point of font size, as `M.config` says.
local function font_unit()
  return 1 / ((M.config.font_size_for_unit_height or UNIT_HEIGHT_FONT) * ZERO_EM)
end
I.font_unit = font_unit

--- Text with inline TeX (`$...$`), drawn with `pl:text`.
function M.Text(text, opts)
  opts = opts or {}
  local size = (opts.font_size or 48) * font_unit()
  local w, h = pipeline.text.measure(text, size)
  w, h = max(w, 1e-3), max(h, 1e-3)
  local color = rgb(opts.color or M.WHITE)
  local m = new_mobject('text', {
    text = text,
    text_width = w / size,
    text_height = h / size,
    -- Corners: bottom left, bottom right, top right, top left.
    points = { -w / 2, -h / 2, 0, w / 2, -h / 2, 0, w / 2, h / 2, 0, -w / 2, h / 2, 0 },
    fill_color = color,
    stroke_color = color,
    fill_opacity = opts.opacity or 1,
    stroke_opacity = opts.opacity or 1,
    stroke_width = 0,
  })
  return m
end

-- TeX in parts. Each part is a text mobject drawing the whole expression
-- with every other part in `\textcolor{transparent}{...}`: the layout (and
-- so the part's place) is the whole expression's, the ink only the part's.

-- Text-mode macros TexText keeps (MathJax's textmacros typesets them inside
-- `\\text{...}`) with their braced arguments.
local TEXT_MACROS = {
  textcolor = true, color = true, textbf = true, textit = true, emph = true, underline = true,
  textrm = true, textsf = true, texttt = true,
}

-- Text-mode symbols textmacros lacks, as TeX it typesets (LaTeX's `\\dots`
-- is an ellipsis; MathJax drew an error bar).
local TEXT_SYMBOLS = {
  dots = '\\ldots{}', ldots = '\\ldots{}', textellipsis = '\\ldots{}', textbackslash = '$\\backslash$',
  quad = '\\quad{}', qquad = '\\qquad{}',
}

-- Accents (`\\"o`, `\\^{o}`) and spaces (`\\,`, `\\ `) textmacros has.
local TEXT_ACCENTS, TEXT_SPACES = '[\'`%^"~=%.]', '[,;:! ]'

--- TeX special characters of plain text escaped for `\\text{...}`. With
--- `macros` (TexText), LaTeX's text mode: TEXT_MACROS and the braces of
--- their arguments, accents, spaces and TEXT_SYMBOLS stay TeX; any other
--- backslash is a literal one.
local function escape_text(s, macros)
  local out, i, raw, after = {}, 1, 0, false
  while i <= #s do
    local c = s:sub(i, i)
    local name = macros and c == '\\' and s:match('^\\(%a+)', i)
    local nxt = s:sub(i + 1, i + 1)
    if name and TEXT_MACROS[name] then
      out[#out + 1] = '\\' .. name
      i = i + 1 + #name
      after = true
      -- A colour argument (`{#58C4DD}`, `{red}`) is a name, not text: its
      -- `#` would otherwise turn into a literal `\#` and the colour fail.
      local color = (name == 'textcolor' or name == 'color') and s:match('^%b{}', i)
      if color then
        out[#out + 1] = color
        i = i + #color
        after = name == 'textcolor' and s:sub(i, i) == '{'
      end
    elseif name and TEXT_SYMBOLS[name] then
      out[#out + 1] = TEXT_SYMBOLS[name]
      i = i + 1 + #name
      -- The space after a control word only ends it.
      if s:sub(i, i) == ' ' then i = i + 1 end
      after = false
    elseif macros and c == '\\' and nxt:match(TEXT_ACCENTS) then
      out[#out + 1] = c .. nxt
      i = i + 2
      after = true
    elseif macros and c == '\\' and nxt:match(TEXT_SPACES) then
      out[#out + 1] = c .. nxt
      i = i + 2
      after = false
    elseif after and c == '{' then
      out[#out + 1] = c
      raw = raw + 1
      after = false
      i = i + 1
    elseif raw > 0 and c == '}' then
      out[#out + 1] = c
      raw = raw - 1
      -- A second argument (`\\textcolor{red}{word}`) follows at once.
      after = s:sub(i + 1, i + 1) == '{'
      i = i + 1
    else
      if not c:match('%s') then after = false end
      if c == '\\' then
        out[#out + 1] = '$\\backslash$'
      elseif c == '^' then
        out[#out + 1] = '\\^{}'
      elseif c == '~' then
        out[#out + 1] = '\\~{}'
      elseif c:match('[{}#%%&_%$]') then
        out[#out + 1] = '\\' .. c
      else
        out[#out + 1] = c
      end
      i = i + 1
    end
  end
  return table.concat(out)
end

--- A part of a TexText (text with `$...$` math) as math-mode TeX.
local function text_to_math(s)
  local out, math = {}, false
  for run in (s .. '$'):gmatch('(.-)%$') do
    if run ~= '' then out[#out + 1] = math and ('{' .. run .. '}') or ('\\text{' .. escape_text(run, true) .. '}') end
    math = not math
  end
  return table.concat(out)
end

--- The first TeX token of `s` (a character, a command or a braced group)
--- and the rest.
local function first_token(s)
  local c = s:sub(1, 1)
  if c == '\\' then
    local cmd = s:match('^\\%a+') or s:sub(1, 2)
    return cmd, s:sub(#cmd + 1)
  elseif c == '{' then
    local depth = 0
    for i = 1, #s do
      local d = s:sub(i, i)
      if d == '{' then
        depth = depth + 1
      elseif d == '}' then
        depth = depth - 1
        if depth == 0 then return s:sub(1, i), s:sub(i + 1) end
      end
    end
    return s, ''
  end
  return c, s:sub(2)
end

--- Positions of the braces in `src` that close or open outside it (a part
--- like `{dA` of manim's `'{dA', '\\over', 'dx}'`).
local function unmatched_braces(src)
  local open, unmatched, i = {}, {}, 1
  while i <= #src do
    local c = src:sub(i, i)
    if c == '\\' then
      i = i + 1
    elseif c == '{' then
      open[#open + 1] = i
    elseif c == '}' then
      if #open > 0 then open[#open] = nil else unmatched[i] = true end
    end
    i = i + 1
  end
  for _, k in ipairs(open) do unmatched[k] = true end
  return unmatched
end

--- Splits one part's source into layout tokens and content. Layout stays
--- outside the colour groups: line breaks `\\`, alignment `&`, `\over`,
--- braces that open or close in another part, and the `^`/`_` of a part
--- that starts with a script (its first token is the script's content).
local function split_part(src, text_mode)
  if not text_mode then
    -- A part ending in `\\frac{a}{` (manim's `'1 + \\frac{1}{', 'x', '}'`)
    -- leaves the denominator to later parts; as `{a \\over ` the bar is a
    -- layout `\\over` this part owns, instead of a `\\frac` cut off by the
    -- part's colour group (a MathJax error bar).
    src = src:gsub('\\frac%s*(%b{})%s*{%s*$', function(num) return '{' .. num:sub(2, -2) .. ' \\over ' end)
  end
  -- `depth` counts braces, `env` open environments: `\\` and `&` inside
  -- either (a bmatrix's rows and columns) are content, not layout.
  local pieces, buf, depth, env, i = {}, {}, 0, 0, 1
  local unmatched = text_mode and {} or unmatched_braces(src)
  local function flush()
    local content = table.concat(buf)
    buf = {}
    if content:match('^%s*$') then
      -- Spaces between words are text (math mode would drop them): a part
      -- that is only a space (`'Compute the', ' ', '$e^{At}$'`) keeps it.
      if content ~= '' and text_mode then
        pieces[#pieces + 1] = { layout = '\\ ' }
      elseif content ~= '' and #pieces > 0 then
        pieces[#pieces + 1] = { layout = content }
      end
      return
    end
    if text_mode then
      pieces[#pieces + 1] = { content = text_to_math(content) }
      return
    end
    -- A script mark the part ends on (`e^` before a part `x`, `\\lim_` before
    -- `{h`) belongs to the next part's content: it stays outside the colour
    -- group, which could not end on it.
    local lone = content:match('^%s*([%^_])%s*$')
    if lone then
      pieces[#pieces + 1] = { layout = lone, dangling = true }
      return
    end
    local body, mark = content:match('^(.-[^\\])%s*([%^_])%s*$')
    if mark then content = body end
    while content ~= '' do
      local script, rest = content:match('^%s*([%^_])%s*(.*)$')
      if not script then
        pieces[#pieces + 1] = { content = content }
        break
      end
      local token
      token, content = first_token(rest)
      pieces[#pieces + 1] = { layout = script, script = true, content = token:match('^{(.*)}$') or token }
      if content:match('^%s*$') then break end
    end
    if mark then pieces[#pieces + 1] = { layout = mark, dangling = true } end
  end
  while i <= #src do
    local c = src:sub(i, i)
    if c == '\\' then
      local nxt = src:sub(i + 1, i + 1)
      local over = depth == 0 and env == 0 and not text_mode and src:match('^\\over%f[%A]', i)
      if src:match('^\\begin%s*{', i) then
        env = env + 1
      elseif src:match('^\\end%s*{', i) then
        env = env - 1
      end
      if nxt == '\\' and depth == 0 and env == 0 then
        flush()
        pieces[#pieces + 1] = { layout = '\\\\' }
        i = i + 2
      elseif over then
        flush()
        pieces[#pieces + 1] = { layout = '\\over ' }
        i = i + #over
      else
        buf[#buf + 1] = c .. nxt
        i = i + 2
      end
    elseif c == '&' and depth == 0 and env == 0 and not text_mode then
      flush()
      pieces[#pieces + 1] = { layout = '&' }
      i = i + 1
    elseif unmatched[i] then
      flush()
      pieces[#pieces + 1] = { layout = c }
      i = i + 1
    else
      if c == '{' then depth = depth + 1 elseif c == '}' then depth = depth - 1 end
      buf[#buf + 1] = c
      i = i + 1
    end
  end
  flush()
  return pieces
end

--- Operators whose limits go under them (`\\lim_{h \\to 0}`).
local BIG_OPERATORS = {
  lim = true, sum = true, prod = true, max = true, min = true, sup = true, inf = true,
  limsup = true, liminf = true,
}

--- Groups (1 the whole expression, then each layout `{` in order) whose
--- fraction bar a part owns: the part holding their `\over`.
local function bar_owners(parts)
  local owners, stack, n = {}, { 1 }, 1
  for k, pieces in ipairs(parts) do
    for _, p in ipairs(pieces) do
      if p.layout == '{' then
        n = n + 1
        stack[#stack + 1] = n
      elseif p.layout == '}' then
        if #stack > 1 then stack[#stack] = nil end
      elseif p.layout == '\\over ' then
        owners[stack[#stack]] = k
      end
    end
  end
  return owners
end

--- The whole expression in math-mode TeX with part `shown` in the current
--- colour and the others transparent (all shown when `shown` is true). A
--- group with an `\over` is wrapped in its owner's colour, so only the part
--- holding the `\over` draws the bar (as manim's parts do). `display`
--- typesets in display style.
--- A hidden part's own colours turned transparent too: an inner
--- `\\textcolor{red}{x}` would otherwise show through every other part.
local function hide_colors(s)
  return (s:gsub('\\textcolor%s*%b{}', '\\textcolor{transparent}'):gsub('\\color%s*%b{}', '\\color{transparent}'))
end

local function compose(parts, shown, env, display)
  local owners = env and {} or bar_owners(parts)
  local out, n = {}, 1
  local closers = {}
  local function open_group(g)
    local owner = owners[g]
    if owner then
      local color = (shown == true or shown == owner) and 'currentColor' or 'transparent'
      out[#out + 1] = '\\textcolor{' .. color .. '}{'
    end
    closers[#closers + 1] = owner and '}' or ''
  end
  open_group(1)
  -- After a dangling script mark the next content is its (braced) argument.
  local dangling = false
  for k, pieces in ipairs(parts) do
    local color = (shown == true or shown == k) and 'currentColor' or 'transparent'
    local function body(s) return color == 'transparent' and hide_colors(s) or s end
    for _, p in ipairs(pieces) do
      if p.script then
        out[#out + 1] = p.layout .. '{\\textcolor{' .. color .. '}{' .. body(p.content) .. '}}'
        dangling = false
      elseif p.layout == '{' then
        out[#out + 1] = '{'
        n = n + 1
        open_group(n)
        dangling = false
      elseif p.layout == '}' and #closers > 1 then
        out[#out + 1] = table.remove(closers) .. '}'
      elseif p.layout then
        out[#out + 1] = p.layout
        dangling = p.dangling or (dangling and p.layout:match('^%s*$') ~= nil)
      else
        local group = '\\textcolor{' .. color .. '}{' .. body(p.content) .. '}'
        -- A colour group around `\\lim` (or `\\sum`, ...) would make it an
        -- ordinary symbol with its limits beside it, not under it.
        if BIG_OPERATORS[p.content:match('^%s*\\(%a+)%s*$') or ''] then
          group = '\\mathop{' .. group .. '}\\limits'
        end
        out[#out + 1] = dangling and ('{' .. group .. '}') or group
        dangling = false
      end
    end
  end
  for i = #closers, 1, -1 do out[#out + 1] = closers[i] end
  local body = table.concat(out)
  if env then body = '\\begin{' .. env .. '}' .. body .. '\\end{' .. env .. '}' end
  if display then body = '\\displaystyle ' .. body end
  return '$' .. body .. '$'
end

--- Breaks `strings` further at every occurrence of the keys of
--- `tex_to_color_map` (longest first), as manim does, returning the parts and
--- the colour of each (nil for none).
local function split_by_map(strings, map)
  if not map then return strings, {} end
  local keys = {}
  for k in pairs(map) do keys[#keys + 1] = k end
  table.sort(keys, function(a, b) return #a > #b end)
  local out, colors = {}, {}
  for _, s in ipairs(strings) do
    local i = 1
    while i <= #s do
      local best, best_key
      for _, key in ipairs(keys) do
        local at = s:find(key, i, true)
        if at and (not best or at < best) then best, best_key = at, key end
      end
      if not best then
        out[#out + 1] = s:sub(i)
        break
      end
      if best > i then out[#out + 1] = s:sub(i, best - 1) end
      out[#out + 1] = best_key
      colors[#out] = map[best_key]
      i = best + #best_key
    end
  end
  return out, colors
end

--- Whether `M.Tex` typesets `opts` in display style: manim's TexMobject
--- (2015-2019) and manimgl's Tex both wrap the expression in `align*`.
local function tex_display(opts)
  if opts.display ~= nil then return opts.display end
  return M.config.tex_display ~= false
end

--- TeX or text in parts: a group with one text mobject per string, laid out
--- as the joined expression.
local function tex_parts(strings, opts, text_mode)
  local separator = opts.arg_separator or (text_mode and '' or ' ')
  local colors
  strings, colors = split_by_map(strings, opts.tex_to_color_map)
  local parts, env = {}, nil
  local has_break, has_align = false, false
  for k, src in ipairs(strings) do
    parts[k] = split_part(src, text_mode)
    if k > 1 and separator ~= '' then
      table.insert(parts[k], 1, { layout = text_mode and ('\\text{' .. escape_text(separator) .. '}') or separator })
    end
    for _, p in ipairs(parts[k]) do
      if p.layout == '\\\\' then has_break = true elseif p.layout == '&' then has_align = true end
    end
  end
  if has_align then env = 'aligned' elseif has_break then env = 'gathered' end
  local size = (opts.font_size or 48) * font_unit()
  local display = not text_mode and tex_display(opts)
  local whole = compose(parts, true, env, display)
  local X0, Y0, X1, Y1 = pipeline.text.bounds(whole, size)
  local cx, cy = (X0 + X1) / 2, (Y0 + Y1) / 2
  local group = new_mobject('group')
  group.tex_string = table.concat(strings, separator)
  for k, src in ipairs(strings) do
    local text = compose(parts, k, env, display)
    local part = M.Text(text, { font_size = opts.font_size, color = colors[k] or opts.color, opacity = opts.opacity })
    local x0, y0, x1, y1 = pipeline.text.bounds(text, size)
    if x1 > x0 then
      part:shift(I.vec((x0 + x1) / 2 - cx, (y0 + y1) / 2 - cy, 0))
    else
      -- No ink (spaces): a point at the part's place in the layout.
      part.points = { 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }
      part:shift(I.vec(x0 - cx, 0, 0))
    end
    part.tex_string = src
    group:add(part)
  end
  return group
end

--- TeX math. One string (without `tex_to_color_map`) is one text mobject;
--- several are a group of parts (manim's Tex / OldTex): `tex[i]`,
--- `get_part_by_tex`, `set_color_by_tex`, and transforms between parts.
--- Parts may split a group as manim's do (`'{dA', '\\over \\,', 'dx}'`);
--- `\\`, `&` and `\over` at a part's top level are layout, and a part
--- starting with `^` or `_` is that script. Typeset in display style, as
--- every manim version's `align*` template does (full-size fractions, limits
--- under sums); `opts.display = false` (or `M.config.tex_display = false`)
--- typesets inline style instead.
function M.Tex(...)
  local args = { ... }
  local opts = {}
  if type(args[#args]) == 'table' then opts = table.remove(args) end
  if #args == 1 and not opts.tex_to_color_map and not args[1]:find('\\\\', 1, true) then
    local m = M.Text('$' .. (tex_display(opts) and '\\displaystyle ' or '') .. args[1] .. '$', opts)
    m.tex_string = args[1]
    return m
  end
  return tex_parts(args, opts, false)
end
M.MathTex = M.Tex
M.OldTex = M.Tex

--- Text that may hold inline TeX between dollar signs. Several strings (or a
--- line break `\\`, or `tex_to_color_map`) make a group of parts, as `M.Tex`.
function M.TexText(...)
  local args = { ... }
  local opts = {}
  if type(args[#args]) == 'table' then opts = table.remove(args) end
  if #args == 1 and not opts.tex_to_color_map and not args[1]:find('\\\\', 1, true) then
    -- Commands (`\\textcolor`, `\\dots`, accents) take the TeX path: plain
    -- text would show their backslashes.
    local src = args[1]
    local m = M.Text(src:find('\\', 1, true) and ('$' .. text_to_math(src) .. '$') or src, opts)
    m.tex_string = src
    return m
  end
  return tex_parts(args, opts, true)
end
M.OldTexText = M.TexText

--- Whether part source `s` matches `tex`: containing it, or equal to it
--- (surrounding spaces ignored) with `substring = false`.
local function tex_matches(s, tex, substring)
  if not s then return false end
  if substring == false then return s:match('^%s*(.-)%s*$') == tex:match('^%s*(.-)%s*$') end
  return s:find(tex, 1, true) ~= nil
end

--- The parts of a Tex or TexText whose source contains `tex` (or equals it
--- with `opts.substring = false`), as a group.
function Mobject:get_parts_by_tex(tex, opts)
  local substring = opts
  if type(opts) == 'table' then substring = opts.substring end
  local found = M.VGroup()
  for _, mob in ipairs(self:get_family()) do
    if mob ~= self or #self.submobjects == 0 then
      if tex_matches(mob.tex_string, tex, substring) and mob.kind ~= 'group' then found:add(mob) end
    end
  end
  return found
end

--- The first part matching `tex` (see `get_parts_by_tex`), or nil.
function Mobject:get_part_by_tex(tex, opts)
  return self:get_parts_by_tex(tex, opts).submobjects[1]
end

--- Colours every part matching `tex` (see `get_parts_by_tex`).
function Mobject:set_color_by_tex(tex, color, opts)
  for _, part in ipairs(self:get_parts_by_tex(tex, opts).submobjects) do part:set_color(color) end
  return self
end

--- Colours the parts named by the keys of `map`.
function Mobject:set_color_by_tex_to_color_map(map, opts)
  for tex, color in pairs(map) do self:set_color_by_tex(tex, color, opts) end
  return self
end

--- `v` with `places` decimals (none for integers, else 2 by default).
function M.format_number(v, places)
  places = places or (v == floor(v) and 0 or 2)
  local s = string.format('%.' .. places .. 'f', v)
  if s == '-0' then s = '0' end
  return s
end

--- `v` as Python's `str()` prints a number in manim's matrices: 12
--- significant digits at most (Python 2's float str, which the 2016-2018
--- videos used), trailing zeros dropped (`0.5`, not `0.50`). With `float`,
--- whole numbers keep a `.0` (`-3.0`), as numpy prints a matrix holding
--- any non-integer entry.
function M.py_str(v, float)
  if v ~= v then return 'nan' end
  if v == math.huge then return 'inf' elseif v == -math.huge then return '-inf' end
  local s = string.format('%.12g', v)
  if s:find('e', 1, true) then
    -- Python writes 1e-05 and 1e+16 with two exponent digits at least.
    s = s:gsub('e([+-])0*(%d%d)', 'e%1%2')
  elseif float and not s:find('.', 1, true) then
    s = s .. '.0'
  end
  if s == '-0' then s = '0' elseif s == '-0.0' then s = '0.0' end
  return s
end

--- A number typeset with `num_decimal_places` (2) decimals.
function M.DecimalNumber(value, opts)
  opts = opts or {}
  local places = opts.num_decimal_places or 2
  local text = string.format('%.' .. places .. 'f', value)
  if opts.include_sign and value >= 0 then text = '+' .. text end
  local m = M.Tex(text, opts)
  m.value = value
  return m
end

function M.Integer(value, opts)
  opts = opts or {}
  opts.num_decimal_places = 0
  return M.DecimalNumber(value, opts)
end

--- A curly brace along the `direction` side (DOWN) of a mobject.
function M.Brace(mob, direction, opts)
  opts = opts or {}
  direction = tovec(direction or M.DOWN)
  local angle = atan2(direction[2], direction[1]) + PI / 2
  -- Built below the mobject turned so that `direction` points down.
  local lo, hi = mob:copy():rotate(-angle, { about_point = M.ORIGIN }):get_bounds()
  local width = hi[1] - lo[1]
  local depth = min(0.25, 0.1 + width * 0.05)
  local top = lo[2] - M.SMALL_BUFF
  local pts = {}
  local n = 64
  for i = 0, n do
    local s = i / n
    -- Rounded ends rising to the arms, and a point in the middle.
    local ends = sqrt(min(1, s * 12)) * sqrt(min(1, (1 - s) * 12))
    local tip = max(0, 1 - abs(s - 0.5) * 24)
    local y = top - depth * (0.5 * ends + 0.5 * tip)
    pts[#pts + 1], pts[#pts + 2], pts[#pts + 3] = lo[1] + width * s, y, 0
  end
  local brace = vmobject(pts, opts, { stroke_width = 3 })
  brace:rotate(angle, { about_point = M.ORIGIN })
  brace.brace_direction = direction
  return setmetatable(brace, I.Brace)
end

I.Brace = class('Brace', VMobject)

--- Text placed at the tip of the brace.
function I.Brace:get_text(text, opts)
  local label = M.Text(text, opts)
  label:next_to(self, self.brace_direction, M.SMALL_BUFF)
  return label
end

function I.Brace:get_tex(...)
  local label = M.Tex(...)
  label:next_to(self, self.brace_direction, M.SMALL_BUFF)
  return label
end

--- A value tracked over the timeline, for `always_redraw` and updaters.
function M.ValueTracker(value)
  local t = new_mobject('value', { value = value or 0 })
  t.is_tracker = true
  return t
end

--- A tracker following the scene parameter `name` from `t.params`: its value
--- is `pipeline.params[name]` whenever it is read, so `always_redraw`
--- builders follow the page's slider. `default` stands in while there is no
--- value yet (at chunk level, before `pipeline.conf`).
function M.Parameter(name, default)
  local t = M.ValueTracker(default)
  if default ~= nil then t.value = default end
  t.param = name
  return t
end

function Mobject:get_value()
  if self.param then
    local value = pipeline.params[self.param]
    if value ~= nil then return value end
  end
  return current(self).value
end

function Mobject:set_value(value)
  if self.param then error("m.Parameter '" .. self.param .. "' is set on the page, not by the scene", 2) end
  self.value = value
  touch(self)
  return self
end

function Mobject:increment_value(d) return self:set_value(self.value + d) end

--- A mobject rebuilt by `f()` every time it is drawn (manim's always_redraw).
function M.always_redraw(f)
  local m = new_mobject('dynamic', { builder = f })
  return m
end
