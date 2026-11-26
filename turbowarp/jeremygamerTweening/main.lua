-- TODO: sprite position tweening (waiting for API additions)

local function interpolate(time, a, b)
  return time * (b - a) + a
end

local function linear(x, dir)
  return x
end

local function sine(x, dir)
  if dir == "in" then return 1 - math.cos((x * math.pi) / 2) end
  if dir == "out" then return math.sin((x * math.pi) / 2) end
  if dir == "in out" then return -(math.cos(math.pi * x) - 1) / 2 end
  return 0
end

local function quad(x, dir)
  if dir == "in" then return x * x end
  if dir == "out" then return 1 - (1 - x) * (1 - x) end
  if dir == "in out" then
    if x < 0.5 then return 2 * x * x end
    return 1 - (-2 * x + 2) ^ 2 / 2
  end
  return 0
end

local function cubic(x, dir)
  if dir == "in" then return x * x * x end
  if dir == "out" then return 1 - (1 - x) ^ 3 end
  if dir == "in out" then
    if x < 0.5 then return 4 * x * x * x end
    return 1 - (-2 * x + 2) ^ 3 / 2
  end
  return 0
end

local function quart(x, dir)
  if dir == "in" then return x * x * x * x end
  if dir == "out" then return 1 - (1 - x) ^ 4 end
  if dir == "in out" then
    if x < 0.5 then return 8 * x * x * x * x end
    return 1 - (-2 * x + 2) ^ 4 / 2
  end
  return 0
end

local function quint(x, dir)
  if dir == "in" then return x * x * x * x * x end
  if dir == "out" then return 1 - (1 - x) ^ 5 end
  if dir == "in out" then
    if x < 0.5 then return 16 * x * x * x * x * x end
    return 1 - (-2 * x + 2) ^ 5 / 2
  end
  return 0
end

local function expo(x, dir)
  if dir == "in" then
    if x == 0 then return 0 end
    return 2 ^ (10 * x - 10)
  end
  if dir == "out" then
    if x == 1 then return 1 end
    return 1 - 2 ^ (-10 * x)
  end
  if dir == "in out" then
    if x == 0 then return 0 end
    if x == 1 then return 1 end
    if x < 0.5 then return 2 ^ (20 * x - 10) / 2 end
    return (2 - 2 ^ (-20 * x + 10)) / 2
  end
  return 0
end

local function circ(x, dir)
  if dir == "in" then return 1 - math.sqrt(1 - x ^ 2) end
  if dir == "out" then return math.sqrt(1 - (x - 1) ^ 2) end
  if dir == "in out" then
    if x < 0.5 then return (1 - math.sqrt(1 - (2 * x) ^ 2)) / 2 end
    return (math.sqrt(1 - (-2 * x + 2) ^ 2) + 1) / 2
  end
  return 0
end

local function back(x, dir)
  local c1 = 1.70158
  local c3 = c1 + 1
  if dir == "in" then return c3 * x * x * x - c1 * x * x end
  if dir == "out" then return 1 + c3 * (x - 1) ^ 3 + c1 * (x - 1) ^ 2 end
  if dir == "in out" then
    local c2 = c1 * 1.525
    if x < 0.5 then return ((2 * x) ^ 2 * ((c2 + 1) * 2 * x - c2)) / 2 end
    return ((2 * x - 2) ^ 2 * ((c2 + 1) * (x * 2 - 2) + c2) + 2) / 2
  end
  return 0
end

local function elastic(x, dir)
  if dir == "in" then
    local c4 = (2 * math.pi) / 3
    if x == 0 then return 0 end
    if x == 1 then return 1 end
    return -(2 ^ (10 * x - 10)) * math.sin((x * 10 - 10.75) * c4)
  end
  if dir == "out" then
    local c4 = (2 * math.pi) / 3
    if x == 0 then return 0 end
    if x == 1 then return 1 end
    return 2 ^ (-10 * x) * math.sin((x * 10 - 0.75) * c4) + 1
  end
  if dir == "in out" then
    local c5 = (2 * math.pi) / 4.5
    if x == 0 then return 0 end
    if x == 1 then return 1 end
    if x < 0.5 then return -(2 ^ (20 * x - 10) * math.sin((20 * x - 11.125) * c5)) / 2 end
    return (2 ^ (-20 * x + 10) * math.sin((20 * x - 11.125) * c5)) / 2 + 1
  end
  return 0
end

local function bounce(x, dir)
  if dir == "in" then return 1 - bounce(1 - x, "out") end
  if dir == "out" then
    local n1 = 7.5625
    local d1 = 2.75
    if x < 1 / d1 then
      return n1 * x * x
    elseif x < 2 / d1 then
      x = x - 1.5 / d1
      return n1 * x * x + 0.75
    elseif x < 2.5 / d1 then
      x = x - 2.25 / d1
      return n1 * x * x + 0.9375
    else
      x = x - 2.625 / d1
      return n1 * x * x + 0.984375
    end
  end
  if dir == "in out" then
    if x < 0.5 then return (1 - bounce(1 - 2 * x, "out")) / 2 end
    return (1 + bounce(2 * x - 1, "out")) / 2
  end
  return 0
end

local easingMethods = {
  linear = linear,
  sine = sine,
  quad = quad,
  cubic = cubic,
  quart = quart,
  quint = quint,
  expo = expo,
  circ = circ,
  back = back,
  elastic = elastic,
  bounce = bounce,
}

-- type: reporter
function blocks.tweenValue(args)
  local mode = tostring(args["MODE"])
  local direction = tostring(args["DIRECTION"])
  local startValue = tonumber(args["START"]) or 0
  local endValue = tonumber(args["END"]) or 0
  local progress = (tonumber(args["AMOUNT"]) or 0) / 100
  local easingFunction = easingMethods[mode]
  if not easingFunction then return startValue end
  local tweened = easingFunction(progress, direction)
  return interpolate(tweened, startValue, endValue)
end

-- type: command
function blocks.tweenVariable(args)
  local id = tostring(args["VAR"])
  local value = tonumber(args["VALUE"]) or 0
  if runtime and runtime.targets then
    for _, target in ipairs(runtime.targets) do
      if target.variables and target.variables[id] then
        target.variables[id].value = value
        return
      end
    end
  end
end

-- type: command
function blocks.tweenXY(args)
  -- requires the current target, which is not exposed to Lua extensions
end

-- type: command
function blocks.tweenProperty(args)
  -- requires the current target, which is not exposed to Lua extensions
end
