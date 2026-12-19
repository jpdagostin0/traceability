-- ShowRepeatedApplication: an arbitrary starting value, f applied over and
-- over, and the golden ratio phi at the end.
--
-- Adapted from 3Blue1Brown's "The other way to visualize derivatives"
-- (_2018/alt_calc.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Try it on a calculator', { source = 487 })
  scene:clear()
  local title = m.VGroup(m.Tex('f(x)'), m.Tex('='), m.Tex('1 + {1 \\over x}', { display = true }))
  title:arrange(m.RIGHT)
  title:to_corner(m.UL)
  title:set_color(m.YELLOW)
  scene:add(title)

  local phi = (1 + math.sqrt(5)) / 2
  local function func(x) return 1 + 1 / x end
  local function decimal(v) return m.Tex(string.format('%.3f', v) .. '\\dots') end
  local line = m.VGroup()
  local function get_arrow()
    local arrow = m.Tex('\\rightarrow'):stretch(1.5, 1)
    arrow:next_to(line[line:len()], m.RIGHT)
    local tex = m.Tex('f(x)', { color = m.YELLOW, font_size = 24 })
    tex:next_to(arrow, m.UP, m.SMALL_BUFF)
    return m.VGroup(arrow, tex)
  end
  local value = 2.71828
  line:add(decimal(value))
  for _ = 1, 2 do
    local arrow = get_arrow()
    line:add(arrow)
    value = func(value)
    local term = decimal(value)
    term:next_to(arrow[1], m.RIGHT)
    line:add(term)
  end
  line:add(get_arrow())
  line:add(m.Tex('\\dots\\dots'):next_to(line[line:len()][1], m.RIGHT))
  line:add(decimal(phi):next_to(line[line:len()], m.RIGHT))
  line:move_to(m.DOWN)

  local middle = m.VGroup()
  for i = 2, 7 do middle:add(line[i]) end
  local rects = m.VGroup(m.SurroundingRectangle(line[1]), m.SurroundingRectangle(middle), m.SurroundingRectangle(line[8]))
  rects:set_stroke(m.BLUE, 2)
  local braces = m.VGroup()
  for i = 1, 3 do braces:add(m.Brace(rects[i], m.DOWN, { buff = m.SMALL_BUFF })) end
  braces:set_color_by_gradient(m.GREEN, m.YELLOW)
  local texts = {
    m.TexText('Arbitrary \\\\ starting \\\\ value'),
    m.TexText('Repeatedly apply $f(x)$'),
    m.VGroup(m.Tex('\\varphi', { color = m.YELLOW }):scale(2), m.TexText("``Golden ratio''")),
  }
  texts[3]:arrange(m.DOWN, m.MED_SMALL_BUFF)
  local brace_texts = m.VGroup()
  for i = 1, 3 do
    texts[i]:scale(0.75)
    texts[i]:next_to(braces[i], m.DOWN, m.SMALL_BUFF)
    brace_texts:add(texts[i])
  end

  scene:add(line[1])
  scene:play(m.GrowFromCenter(braces[1]), m.Write(brace_texts[1]))
  scene:wait()
  scene:play(m.GrowFromEdge(line[2], m.LEFT), m.FadeIn(braces[2]), m.FadeIn(brace_texts[2]))
  scene:play(m.ReplacementTransform(line[1]:copy(), line[3]))
  scene:wait()
  scene:play(m.GrowFromEdge(line[4], m.LEFT))
  scene:play(m.ReplacementTransform(line[3]:copy(), line[5]))
  scene:wait()
  scene:play(m.GrowFromEdge(line[6], m.LEFT))
  scene:play(m.GrowFromCenter(line[7]))
  scene:wait()
  scene:play(m.FadeIn(line[8]))
  scene:play(m.GrowFromCenter(braces[3]), m.FadeIn(brace_texts[3]))
  scene:wait()
end
