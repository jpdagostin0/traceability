-- WriteOpeningWords: "Dear calculus student, ..." fading in word by word.
--
-- Adapted from 3Blue1Brown's "The other way to visualize derivatives"
-- (_2018/alt_calc.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local function words_of(raw)
  local list = {}
  for w in raw:gmatch('%S+') do list[#list + 1] = w end
  return list
end

--- A TexText with one part per word.
local function text_of(list, font_size)
  local args = {}
  for i, w in ipairs(list) do args[i] = w end
  args[#args + 1] = { arg_separator = ' ', font_size = font_size }
  return m.TexText(unpack(args))
end

return function(scene)
  scene:section('Dear calculus student', { source = 0 })
  scene:clear()
  local list1 = words_of('Dear calculus student,')
  local list2 = words_of("You're about to go through your first course. Like "
    .. 'any new topic, it will take some hard work to understand,')
  -- Both \Large, then the group is set to the frame width (manim).
  local words1, words2 = text_of(list1, 69), text_of(list2, 69)
  words1:next_to(words2, m.UP, m.LARGE_BUFF, m.LEFT)
  local group = m.VGroup(words1, words2)
  local max_w = m.FRAME_WIDTH - 2 * m.LARGE_BUFF
  group:set_width(max_w)
  group:to_edge(m.UP)

  local letter_wait = 0.05
  local word_wait = 2 * letter_wait
  local comma_wait = 5 * letter_wait
  local words = {}
  for i, w in ipairs(list1) do words[#words + 1] = { words1[i], w } end
  for i, w in ipairs(list2) do words[#words + 1] = { words2[i], w } end
  for _, entry in ipairs(words) do
    local word, str = entry[1], entry[2]
    scene:play(m.FadeIn(word, { run_time = #str * letter_wait }))
    scene:wait(word_wait)
    if str:sub(-1) == ',' then scene:wait(comma_wait) end
  end
end
