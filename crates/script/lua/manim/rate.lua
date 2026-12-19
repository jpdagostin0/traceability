-- Rate functions: how an animation's progress follows its time (manimgl's).

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local sqrt, sin, min, max, PI = math.sqrt, math.sin, math.min, math.max, math.pi

local function smooth(t)
  local s = 1 - t
  return t * t * t * (10 * s * s + 5 * s * t + t * t)
end
M.smooth = smooth
function M.linear(t) return t end
function M.rush_into(t) return 2 * smooth(0.5 * t) end
function M.rush_from(t) return 2 * smooth(0.5 * (t + 1)) - 1 end
function M.slow_into(t) return sqrt(1 - (1 - t) * (1 - t)) end
function M.double_smooth(t)
  if t < 0.5 then return 0.5 * smooth(2 * t) end
  return 0.5 * (1 + smooth(2 * t - 1))
end
function M.there_and_back(t)
  return smooth(t < 0.5 and 2 * t or 2 * (1 - t))
end
function M.there_and_back_with_pause(t, pause_ratio)
  pause_ratio = pause_ratio or 1 / 3
  local a = 2 / (1 - pause_ratio)
  if t < 0.5 - pause_ratio / 2 then return smooth(a * t) end
  if t < 0.5 + pause_ratio / 2 then return 1 end
  return smooth(a - a * t)
end
function M.wiggle(t, wiggles) return M.there_and_back(t) * sin((wiggles or 2) * PI * t) end
--- `f` squeezed into `[a, b]` of the animation, holding its ends outside.
function M.squish_rate_func(f, a, b)
  a, b = a or 0.4, b or 0.6
  return function(t)
    if a == b then return t < a and f(0) or f(1) end
    return f(min(1, max(0, (t - a) / (b - a))))
  end
end
function M.lingering(t) return M.squish_rate_func(M.linear, 0, 0.8)(t) end
function M.exponential_decay(t, half_life)
  return 1 - math.exp(-t / (half_life or 0.1))
end

--- manim's running_start: pulls back by `pull_factor` (-0.5) before
--- running to 1 (a Bezier through 0, 0, pull, pull, 1, 1, 1).
function M.running_start(t, pull_factor)
  local p = pull_factor or -0.5
  local c = { 0, 0, p, p, 1, 1, 1 }
  local binom = { 1, 6, 15, 20, 15, 6, 1 }
  local out = 0
  for k = 0, 6 do out = out + binom[k + 1] * (1 - t) ^ (6 - k) * t ^ k * c[k + 1] end
  return out
end

--- The 2017 manim `smooth(t, inflection)`: a sigmoid squeezed onto 0..1,
--- steeper in the middle for a larger `inflection` (10). `t` is clamped to
--- 0..1. Today's `m.smooth` is a polynomial close to inflection 10.
function M.sigmoid_smooth(t, inflection)
  inflection = inflection or 10
  t = math.max(0, math.min(1, t))
  local function sigmoid(x) return 1 / (1 + math.exp(-x)) end
  local err = sigmoid(-inflection / 2)
  return math.min(1, math.max(0, (sigmoid(inflection * (t - 0.5)) - err) / (1 - 2 * err)))
end

I.smooth = smooth
