-- OpeningQuote: Calvin and Hobbes on maths as a religion.
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Opening quote', { source = 0 })
  scene:clear()
  local quotes = {
    { 'Calvin:', m.YELLOW, "You know, I don't think math is a science, I think it's a religion." },
    { 'Hobbes:', '#fd9c2b', 'A religion?' },
    { 'Calvin:', m.YELLOW, 'Yeah. All these equations are like miracles. You take two numbers and when you add '
      .. "them, they magically become one NEW number! No one can say how it happens. You either believe it or you don't." },
  }
  local lines = m.VGroup()
  for _, q in ipairs(quotes) do
    local speaker = m.TexText(q[1], { font_size = 32, color = q[2] })
    local line = m.VGroup(speaker)
    line.speaker, line.words = speaker, q[3]
    lines:add(line)
  end
  -- The long quote wraps: words in rows of at most ~60 characters.
  for _, line in ipairs(lines.submobjects) do
    local rows, row = {}, ''
    for word in line.words:gmatch('%S+') do
      if #row + #word > 58 then rows[#rows + 1] = row row = word
      else row = row == '' and word or (row .. ' ' .. word) end
    end
    rows[#rows + 1] = row
    local text = m.VGroup()
    for _, r in ipairs(rows) do text:add(m.Text(r, { font_size = 32 })) end
    text:arrange(m.DOWN, 0.15, { aligned_edge = m.LEFT })
    line.quote = text
    line:add(text)
    text:next_to(line.speaker, m.RIGHT, 0.2, m.UP)
  end
  lines:arrange(m.DOWN, 0.35, { aligned_edge = m.LEFT })
  if lines:get_width() > m.FRAME_WIDTH - 1 then lines:set_width(m.FRAME_WIDTH - 1) end
  lines:to_edge(m.UP)

  for _, line in ipairs(lines.submobjects) do
    scene:play(m.FadeIn(line.speaker, { run_time = 0.5 }))
    local n = select(2, line.words:gsub('%S+', ''))
    scene:play(m.Write(line.quote, { run_time = math.max(1, n / 18) }))
  end
  scene:wait(2)
end
