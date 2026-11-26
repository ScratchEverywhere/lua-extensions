local function toNumber(v)
  if type(v) == "boolean" then return v and 1 or 0 end
  if type(v) == "number" then return v end
  return tonumber(v) or 0
end

local function toNaNNumber(v)
  if type(v) == "boolean" then return v and 1 or 0 end
  if type(v) == "number" then return v end
  local n = tonumber(v)
  if n == nil then return 0 / 0 end
  return n
end

local function isNotActuallyZero(val)
  if type(val) ~= "string" then return false end
  for i = 1, #val do
    local c = val:byte(i)
    if c ~= 48 and c ~= 9 then return true end
  end
  return false
end

local function exactlyCompare(v1, v2)
  local n1 = tonumber(v1)
  local n2 = tonumber(v2)
  if n1 == nil then n1 = 0 / 0 end
  if n2 == nil then n2 = 0 / 0 end
  if n1 == 0 and isNotActuallyZero(v1) then n1 = 0 / 0 end
  if n2 == 0 and isNotActuallyZero(v2) then n2 = 0 / 0 end
  if n1 ~= n1 or n2 ~= n2 then
    local s1 = tostring(v1)
    local s2 = tostring(v2)
    if s1 < s2 then return -1 end
    if s1 > s2 then return 1 end
    return 0
  end
  if (n1 == math.huge and n2 == math.huge) or (n1 == -math.huge and n2 == -math.huge) then
    return 0
  end
  return n1 - n2
end

local function cmp(a, b)
  local na = tonumber(a)
  local nb = tonumber(b)
  if na and nb then return na - nb end
  local sa = tostring(a)
  local sb = tostring(b)
  if sa < sb then return -1 end
  if sa > sb then return 1 end
  return 0
end

local function isTrueInt(val)
  if type(val) == "number" then
    if val ~= val then return true end
    return val == math.floor(val)
  elseif type(val) == "boolean" then
    return true
  elseif type(val) == "string" then
    local n = tonumber(val)
    if n == nil then return true end
    return n == math.floor(n)
  end
  return false
end

-- type: reporter
function blocks.exponent_block(args)
  return toNumber(args["A"]) ^ toNumber(args["B"])
end

-- type: reporter
function blocks.root_block(args)
  return toNumber(args["B"]) ^ (1 / toNumber(args["A"]))
end

-- type: reporter
function blocks.negative_block(args)
  return 0 - toNumber(args["A"])
end

-- type: boolean
function blocks.more_or_equal_block(args)
  return cmp(args["A"], args["B"]) >= 0
end

-- type: boolean
function blocks.less_or_equal_block(args)
  return cmp(args["A"], args["B"]) <= 0
end

-- type: boolean
function blocks.not_equal_block(args)
  return cmp(args["A"], args["B"]) ~= 0
end

-- type: boolean
function blocks.exactly_equal_block(args)
  return exactlyCompare(args["A"], args["B"]) == 0
end

-- type: boolean
function blocks.not_exactly_equal_block(args)
  return exactlyCompare(args["A"], args["B"]) ~= 0
end

-- type: boolean
function blocks.almost_equal_block(args)
  local c = cmp(args["A"], args["B"])
  return c <= 0.5 and c >= -0.5
end

-- type: boolean
function blocks.not_almost_equal_block(args)
  local c = cmp(args["A"], args["B"])
  return not (c <= 0.5 and c >= -0.5)
end

-- type: boolean
function blocks.nand_block(args)
  return not (toNumber(args["A"]) ~= 0 and toNumber(args["B"]) ~= 0)
end

-- type: boolean
function blocks.nor_block(args)
  return not (toNumber(args["A"]) ~= 0 or toNumber(args["B"]) ~= 0)
end

-- type: boolean
function blocks.xor_block(args)
  return (toNumber(args["A"]) ~= 0) ~= (toNumber(args["B"]) ~= 0)
end

-- type: boolean
function blocks.xnor_block(args)
  return (toNumber(args["A"]) ~= 0) == (toNumber(args["B"]) ~= 0)
end

-- type: boolean
function blocks.between_or_equal(args)
  return cmp(args["A"], args["B"]) <= 0 and cmp(args["B"], args["C"]) <= 0
end

-- type: boolean
function blocks.between(args)
  return cmp(args["A"], args["B"]) < 0 and cmp(args["B"], args["C"]) < 0
end

-- type: boolean
function blocks.exactly_cont_block(args)
  return string.find(tostring(args["A"]), tostring(args["B"]), 1, true) ~= nil
end

-- type: reporter
function blocks.sign_of(args)
  local n = toNumber(args["A"])
  if n > 0 then return 1 end
  if n < 0 then return -1 end
  return 0
end

-- type: reporter
function blocks.clamp_block(args)
  if cmp(args["A"], args["B"]) < 0 then return args["B"] end
  if cmp(args["A"], args["C"]) > 0 then return args["C"] end
  return args["A"]
end

-- type: reporter
function blocks.scale_block(args)
  return (((toNumber(args["A"]) - toNumber(args["m1"])) * (toNumber(args["M2"]) - toNumber(args["m2"]))) / (toNumber(args["M1"]) - toNumber(args["m1"]))) + toNumber(args["m2"])
end

-- type: reporter
function blocks.trunc2_block(args)
  local n = math.floor(toNumber(args["B"]))
  if n >= 1 then
    n = 10 ^ n
    if n ~= math.huge then
      return math.modf(toNumber(args["A"]) * n) / n
    end
    return toNumber(args["A"])
  end
  return math.modf(toNumber(args["A"]))
end

-- type: reporter
function blocks.trunc_block(args)
  return math.modf(toNumber(args["A"]))
end

-- type: boolean
function blocks.is_multiple_of_block(args)
  return toNumber(args["A"]) % toNumber(args["B"]) == 0
end

-- type: reporter
function blocks.log_with_base_block(args)
  return math.log(toNumber(args["A"])) / math.log(toNumber(args["B"]))
end

-- type: reporter
function blocks.true_math_op(args)
  local op = string.lower(tostring(args["OPERATOR"]))
  local n = toNumber(args["NUM"])
  if op == "sin" then return math.sin(n) end
  if op == "cos" then return math.cos(n) end
  if op == "tan" then return math.tan(n) end
  if op == "asin" then return math.asin(n) end
  if op == "acos" then return math.acos(n) end
  if op == "atan" then return math.atan(n) end
  return 0
end

-- type: reporter
function blocks.pi_block(args)
  return math.pi
end

-- type: reporter
function blocks.e_block(args)
  return math.exp(1)
end

-- type: reporter
function blocks.infinity_block(args)
  return math.huge
end

-- type: boolean
function blocks.is_safe_number_block(args)
  local n = toNumber(args["A"])
  if n ~= n then return false end
  if n ~= math.floor(n) then return false end
  if n > 9007199254740991 or n < -9007199254740991 then return false end
  return true
end

-- type: boolean
function blocks.is_number_block(args)
  local n = toNaNNumber(args["A"])
  return n == n
end

-- type: boolean
function blocks.is_int_block(args)
  return isTrueInt(args["A"]) and (toNaNNumber(args["A"]) == toNaNNumber(args["A"]))
end

-- type: boolean
function blocks.is_float_block(args)
  return (not isTrueInt(args["A"])) and (toNaNNumber(args["A"]) == toNaNNumber(args["A"]))
end
