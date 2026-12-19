-- Design parameters of the quadcopter. Every dimension of the model, the
-- bill of materials and the numbers in the text follow from this table:
-- change a value and run the scene again. Lengths in millimetres, masses in
-- grams. Part of the Traceability quadcopter chapter (CC BY-NC-SA 4.0, see
-- demos/LICENSE).

return {
  -- Frame (carbon fibre plate, density in g/cm^3)
  wheelbase = 220, -- diagonal motor-to-motor distance
  carbon = 1.6,
  aluminium = 2.7,
  arm = { width = 12, thickness = 5, pad = 14 }, -- pad: radius of the motor mount
  bottom = { width = 42, length = 120, thickness = 2.5 },
  top = { width = 36, length = 110, thickness = 2 },
  standoff = { height = 30, radius = 2.5, x = 15, z = 45 },

  -- Bought parts (catalogue values)
  motor = { name = '2207 1950KV motor', mass = 32.5, radius = 13.75, thrust = 1400 }, -- thrust: g, full throttle on 6S
  prop = { name = '5.1x4.3x3 propeller', diameter = 5.1, mass = 4.4, blades = 3 }, -- diameter in inches
  battery = { name = '6S 1100 mAh LiPo', cells = 6, capacity = 1100, mass = 185, size = { 35, 37, 72 }, offset = 0 },
  stack = { pattern = 30.5, board = 36 },

  -- Hover estimate (momentum theory): rotor figure of merit and motor/ESC efficiency
  figureOfMerit = 0.45,
  efficiency = 0.7,
  usable = 0.8, -- fraction of the battery's energy used in a flight
}
