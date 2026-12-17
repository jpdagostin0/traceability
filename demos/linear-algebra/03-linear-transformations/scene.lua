-- Linear transformations and matrices
--
-- Adapted from 3Blue1Brown's "Linear transformations and matrices"
-- (Essence of Linear Algebra, chapter 3; scenes in _2016/eola/chapter3.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- The plane is drawn on the floor (world x to the right, world -z up the
-- screen in the top view), so a 2D vector (x, y) sits at (x, 0, -y).
-- A matrix morphs from the identity to A while the grid, the basis vectors
-- and one vector v follow it; the camera then tilts to show the floor.

local plane = require 'plane'

local A = mat { { 1, -1 }, { 1, 2 } }
local v = { -1, 2 }

local top = { focus = { 0, 0, 0 }, yaw = 0, pitch = 1.45, radius = 9 }

function pipeline.conf(t)
  t.title = 'Linear transformations'
  t.timeline.duration = 12
  t.timeline.loop = false
  t.camera = {
    { time = 0, focus = top.focus, yaw = top.yaw, pitch = top.pitch, radius = top.radius },
    { time = 8, focus = top.focus, yaw = top.yaw, pitch = top.pitch, radius = top.radius },
    { time = 12, focus = { 0, 0, 0 }, yaw = 0.55, pitch = 0.75, radius = 10 },
  }
end

function pipeline.load()
  -- How far along the way from the identity to A the plane is.
  s = pipeline.timeline.track('s', {
    { 1, 0 },
    { 6, 1, 'smooth' },
  })
end

function pipeline.draw(pl)
  local M = mat.eye(2) * (1 - s:get()) + A * s:get()

  pl:setColor(0x75715e)
  plane.grid(pl, mat.eye(2), 0.012)
  pl:setColor(0x66d9ef)
  plane.grid(pl, M, 0.03)

  local i, j = M:col(1), M:col(2)
  local w = M * mat(v)
  pl:setColor(0xa6e22e)
  plane.arrow(pl, i[1], i[2], { name = 'i-hat' })
  pl:setColor(0xf92672)
  plane.arrow(pl, j[1], j[2], { name = 'j-hat' })
  pl:setColor(0xfd971f)
  plane.arrow(pl, w[1], w[2], { name = 'v' })

  pl:callout(i[1], 0.1, -i[2], '$\\hat\\imath$', { color = 0xa6e22e })
  pl:callout(j[1], 0.1, -j[2], '$\\hat\\jmath$', { color = 0xf92672 })
  pl:callout(w[1], 0.1, -w[2], '$\\vec v = -\\hat\\imath + 2\\hat\\jmath$', { color = 0xfd971f })
end
