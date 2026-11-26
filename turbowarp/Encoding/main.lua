local b64chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"

local function b64encode(data)
  local result = {}
  local i = 1
  while i <= #data do
    local a = string.byte(data, i) or 0
    local b = string.byte(data, i + 1) or 0
    local c = string.byte(data, i + 2) or 0
    local n = a * 65536 + b * 256 + c
    local c1 = math.floor(n / 262144) % 64
    local c2 = math.floor(n / 4096) % 64
    local c3 = math.floor(n / 64) % 64
    local c4 = n % 64
    table.insert(result, b64chars:sub(c1 + 1, c1 + 1))
    table.insert(result, b64chars:sub(c2 + 1, c2 + 1))
    if i + 1 <= #data then
      table.insert(result, b64chars:sub(c3 + 1, c3 + 1))
    else
      table.insert(result, "=")
    end
    if i + 2 <= #data then
      table.insert(result, b64chars:sub(c4 + 1, c4 + 1))
    else
      table.insert(result, "=")
    end
    i = i + 3
  end
  return table.concat(result)
end

local function b64decode(data)
  data = data:gsub("[^A-Za-z0-9+/=]", "")
  local result = {}
  for i = 1, #data, 4 do
    local c1 = (b64chars:find(data:sub(i, i)) or 1) - 1
    local c2 = (b64chars:find(data:sub(i + 1, i + 1)) or 1) - 1
    local c3char = data:sub(i + 2, i + 2)
    local c4char = data:sub(i + 3, i + 3)
    local c3 = c3char == "=" and 0 or ((b64chars:find(c3char) or 1) - 1)
    local c4 = c4char == "=" and 0 or ((b64chars:find(c4char) or 1) - 1)
    local n = c1 * 262144 + c2 * 4096 + c3 * 64 + c4
    local a = math.floor(n / 65536) % 256
    local b = math.floor(n / 256) % 256
    local c = n % 256
    table.insert(result, string.char(a))
    if c3char ~= "=" then table.insert(result, string.char(b)) end
    if c4char ~= "=" then table.insert(result, string.char(c)) end
  end
  return table.concat(result)
end

local function urlEncode(s)
  return (s:gsub("([^%w%-%_%.%~])", function(c)
    return string.format("%%%02X", string.byte(c))
  end))
end

local function urlDecode(s)
  s = s:gsub("+", " ")
  return (s:gsub("%%(%x%x)", function(h) return string.char(tonumber(h, 16)) end))
end

-- type: reporter
function blocks.encode(args)
  local s = tostring(args["string"])
  local code = tostring(args["code"])
  if code == "Base64" then return b64encode(s) end
  if code == "URL" then return urlEncode(s) end
  return ""
end

-- type: reporter
function blocks.decode(args)
  local s = tostring(args["string"])
  local code = tostring(args["code"])
  if code == "Base64" then
    local ok, r = pcall(function() return b64decode(s) end)
    if ok then return r end
    return ""
  end
  if code == "URL" then return urlDecode(s) end
  return ""
end

-- type: reporter
function blocks.hash(args)
  -- using simpler DJB2 instead of MD5 here
  local str = tostring(args["string"] or "")
  local hash = 5381
  for i = 1, #str do
    hash = (hash * 33 + string.byte(str, i)) % 4294967296
  end
  return string.format("%08x", hash)
end

-- type: reporter
function blocks.Conversioncodes(args)
  local s = tostring(args["string"])
  local list = tostring(args["CodeList"])
  if list == "UNICODE" then
    local ok, c = pcall(function() return utf8.codepoint(s, 1) end)
    if ok then return c end
    return string.byte(s, 1) or 0
  end
  return 0
end

-- type: reporter
function blocks.Restorecode(args)
  local n = tonumber(args["string"]) or 0
  local list = tostring(args["CodeList"])
  if list == "UNICODE" then
    local ok, r = pcall(function() return utf8.char(n) end)
    if ok then return r end
    return string.char(n)
  end
  return ""
end

-- type: reporter
function blocks.Randomstrings(args)
  local pos = tonumber(args["position"]) or 8
  if not (pos == pos) then return "" end
  pos = math.floor(pos)
  local t = "ABCDEFGHJKMNPQRSTWXYZabcdefhijkmnprstwxyz2345678"
  local a = #t
  local out = {}
  for i = 1, pos do
    local idx = math.random(1, a)
    table.insert(out, t:sub(idx, idx))
  end
  return table.concat(out)
end

-- type: reporter
function blocks.Fontgenerationstring(args)
  local wb = tostring(args["wordbank"])
  local pos = tonumber(args["position"]) or 8
  if not (pos == pos) then return "" end
  pos = math.floor(pos)
  local a = #wb
  if a == 0 then return "" end
  local out = {}
  for i = 1, pos do
    local idx = math.random(1, a)
    table.insert(out, wb:sub(idx, idx))
  end
  return table.concat(out)
end
