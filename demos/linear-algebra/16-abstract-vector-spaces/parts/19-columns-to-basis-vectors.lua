-- ColumnsToBasisVectors (chapter3.py, imported here): a transformation is fixed by where the basis vectors land: the columns of [3 1; 1 2], and (-1, 2) as their scaled sum.
--
-- Adapted from 3Blue1Brown's "Abstract vector spaces"
-- (_2016/eola/chapter11.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local unpack = unpack or table.unpack

local cols = require 'parts.columns'

local T_MATRIX = { { 3, 1 }, { 1, 2 } }
local VECTOR_COORDS = { -1, 2 }

return function(scene)
  scene:section('Determined by the basis vectors', { source = 344 })
  local lt = scene:setup_linear_transformation()
  local vector = cols.move_matrix_columns(scene, lt, T_MATRIX, VECTOR_COORDS)
  scene:section('Scale and add the moved basis vectors', { source = 357 })
  cols.scale_and_add(scene, lt, vector, VECTOR_COORDS)
  scene:wait(3)
end
