-- StrogatzQuote (wordy_scenes.py): Strogatz on the laws of physics written
-- in the language of differential equations.
--
-- Adapted from 3Blue1Brown's "Differential equations, a tourist's guide"
-- (_2019/diffyq/part1/ of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local function get_quote()
  local opts = { arg_separator = ' ' }
  local line1 = m.TexText('“Since Newton, mankind has come to realize', opts)
  local line2 = m.TexText('that the', 'laws of physics', 'are always expressed', opts)
  local line3 = m.TexText('in the', 'language of differential equations', '.”', opts)
  local lines = m.VGroup(line1, line2, line3):arrange(m.DOWN, 0.25)
  local author = m.TexText('-Steven Strogatz')
  local quote = m.VGroup(lines, author)
  quote.law_part, quote.language_part, quote.author_part = line2[2], line3[2], author
  lines:set_width(12)
  lines:to_edge(m.UP)
  author:scale(1.2)
  author:next_to(lines, m.DOWN, m.MED_LARGE_BUFF):align_to(lines, m.RIGHT):shift(m.RIGHT + 0.5 * m.DOWN)
  return quote
end

return function(scene)
  scene:section('Strogatz on differential equations', { source = 0 })
  C.reset(scene)
  local quote = get_quote()
  scene:play(m.FadeIn(quote.author_part, { shift = m.LEFT }),
    m.FadeIn(quote[1], { lag_ratio = 0.05, run_time = 2 }))
  scene:wait()
  local law = quote.law_part:copy():set_color(m.YELLOW)
  scene:play(m.Write(law), { run_time = 1 })
  scene:wait()
  local language = quote.language_part:copy():set_color(m.BLUE)
  scene:play(m.Write(language), { run_time = 1.5 })
  scene:wait(2)
end
