local lastTime = nil
local deltaTime = 0
local framesPerSecond = 60

function update.preUpdate()
  local now = nil
  if os and os.clock then
    local ok, t = pcall(os.clock)
    if ok then now = t end
  end
  if now == nil then
    deltaTime = 1 / 60
    framesPerSecond = 60
    return
  end
  if lastTime ~= nil then
    local dt = now - lastTime
    if dt > 0 then
      deltaTime = dt
      framesPerSecond = 1 / dt
    end
  end
  lastTime = now
end

-- type: reporter
function blocks.dt(args)
  return deltaTime
end

-- type: reporter
function blocks.fps(args)
  return framesPerSecond
end
