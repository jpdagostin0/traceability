-- Each marked line must be reported, proving the API types resolve.

function pipeline.draw(pass)
  pass:nothere() -- undefined-field
  ---@type string
  local s = pass -- assign-type-mismatch
  pipeline.timeline.nope() -- undefined-field
  print(s)
end

function pipeline.conf(t)
  t.bogus = 1 -- inject-field
end
