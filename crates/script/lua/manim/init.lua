-- manim-lite: a port of the manim animation library to Traceability.
--
-- MIT License. Modelled on manim by 3Blue1Brown (https://github.com/3b1b/manim,
-- MIT, Copyright (c) 2020-2024 3Blue1Brown LLC) and its community edition; the
-- names, colours, rate functions and defaults follow manimgl. This is a
-- reimplementation, not a copy: mobjects are polylines drawn with Pass
-- primitives, and a scene is a timeline evaluated at any time t.
--
-- A scene is described once (at chunk level) with add / play / wait. Every
-- play records the animation and snapshots what changed, so drawing at time t
-- looks up states instead of replaying anything: frames can be evaluated in
-- any order, as the playground requires.
--
-- The library is split into parts (manim/*.lua) that fill in one module
-- table; `require 'manim'` loads them all and returns it.

local shared = require 'manim.shared'

for _, part in ipairs({
  'vector', 'color', 'rate', 'path', 'mobject', 'geometry', 'text', 'matrix', 'coordinates',
  'three_d', 'graph', 'animation', 'draw', 'scene', 'zoomed', 'vector_scene', 'transformation',
  'creatures', 'graph_scene', 'bubbles', 'props', 'frame', 'layout', 'clock', 'speedometer',
  'solids', 'show_creation_then_destruction', 'title', 'teacher_holds_up', 'det_text', 'blob',
  'surface_mesh', 'torus', 'vector_draw', 'vector_field', 'phase_flow', 'curved_arrow',
  'faceted_surface', 'v_fade', 'flash_around', 'show_creation_then_fade_out', 'cross',
  'full_screen_fade_rectangle', 'match', 'cylinder', 'stream_lines', 'temperature_to_color',
  'show_increasing_subsets', 'dashed_vmobject', 'frame_time', 'underline',
  'change_decimal_to_value', 'pendulum', 'fourier_circles_scene', 'glow_dot', 'complex_plane',
  'spring_mass', 'complex_graph',
}) do
  require('manim.' .. part)
end

return shared.M
