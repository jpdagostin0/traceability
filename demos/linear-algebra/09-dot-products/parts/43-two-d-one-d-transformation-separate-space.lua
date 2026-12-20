-- TwoDOneDTransformationSeparateSpace: any 2d-to-1d linear transform is
-- associated with some vector.
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local S = require 'parts.separate'

local function run(scene)
  scene:clear()
  local s = S.build({ 4, 1 }, 6, 7, 'xy')
  local function words(a, b)
    local w = m.TexText(a, b, { arg_separator = ' ' })
    w:add_background_rectangle()
    w:scale(0.8)
    return w
  end
  local start_words = words('Any time you have a \\\\', '2d-to-1d linear transform...')
  local end_words = words("...it's associated \\\\", 'with some vector')
  start_words:next_to(m.ORIGIN, m.RIGHT, m.MED_SMALL_BUFF):to_edge(m.UP)
  end_words:next_to(m.ORIGIN, m.DL, m.MED_SMALL_BUFF / 2)

  scene:play(m.ShowCreation(s.plane), m.ShowCreation(s.number_line), m.ShowCreation(s.v_line),
    m.Write(s.numbers, { run_time = 2 }))
  scene:play(m.Write(start_words, { run_time = 2 }))
  scene:play(m.Write(s.matrix, { run_time = 1 }))
  S.squish(scene, s)
  scene:wait()
  scene:play(m.TransformFromCopy(start_words, end_words))
  scene:play(m.ShowCreation(s.vect))
  scene:play(m.TransformFromCopy(s.matrix, s.coords))
  scene:wait()
end

--- `opts` (name, source) names the section for the scene's later copy.
return function(scene, opts)
  opts = opts or { name = 'Every such transform has a vector', source = 709 }
  scene:section(opts.name, { source = opts.source })
  run(scene)
end
