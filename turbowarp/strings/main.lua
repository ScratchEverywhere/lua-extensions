local function splitString(str, sep)
  local result = {}
  local i = 1
  local seplen = #sep
  if seplen == 0 then
    table.insert(result, str)
    return result
  end
  local lowerStr = string.lower(str)
  local lowerSep = string.lower(sep)
  while true do
    local s, e = string.find(lowerStr, lowerSep, i, true)
    if not s then
      table.insert(result, string.sub(str, i))
      break
    end
    table.insert(result, string.sub(str, i, s - 1))
    i = e + 1
  end
  return result
end

-- type: boolean
function blocks.identical(args)
  return tostring(args["OPERAND1"]) == tostring(args["OPERAND2"]) and type(args["OPERAND1"]) == type(args["OPERAND2"])
end

-- type: reporter
function blocks.unicodeof(args)
  local s = tostring(args["STRING"])
  local out = {}
  local ok, res = pcall(function()
    for p, c in utf8.codes(s) do table.insert(out, c) end
  end)
  if not ok then
    for i = 1, #s do table.insert(out, s:byte(i)) end
  end
  return table.concat(out, " ")
end

-- type: reporter
function blocks.unicodefrom(args)
  local n = tonumber(args["NUM"]) or 0
  local ok, r = pcall(function() return utf8.char(n) end)
  if ok then return r end
  return string.char(n)
end

-- type: reporter
function blocks.letters_of(args)
  local s = tostring(args["STRING"])
  local l1 = tonumber(args["LETTER1"]) or 1
  local l2 = tonumber(args["LETTER2"]) or #s
  return string.sub(s, l1, l2)
end

-- type: reporter
function blocks.split(args)
  local s = tostring(args["STRING"])
  local sep = tostring(args["SPLIT"])
  local item = tonumber(args["ITEM"]) or 1
  local arr = splitString(s, sep)
  return arr[item] or ""
end

-- type: reporter
function blocks.count(args)
  local s = tostring(args["STRING"])
  local sub = tostring(args["SUBSTRING"])
  local arr = splitString(s, sub)
  return #arr - 1
end

-- type: reporter
function blocks.replace(args)
  local s = tostring(args["STRING"])
  local sub = tostring(args["SUBSTRING"])
  local repl = tostring(args["REPLACE"])
  local lowerS = string.lower(s)
  local lowerSub = string.lower(sub)
  local i = string.find(lowerS, lowerSub, 1, true)
  if not i then return s end
  local e = i + #sub - 1
  return string.sub(s, 1, i - 1) .. repl .. string.sub(s, e + 1)
end

-- type: reporter
function blocks.indexof(args)
  local s = string.lower(tostring(args["STRING"]))
  local sub = string.lower(tostring(args["SUBSTRING"]))
  local i = string.find(s, sub, 1, true)
  if not i then return 0 end
  return i
end

-- type: reporter
blocks["repeat"] = function(args)
  local s = tostring(args["STRING"])
  local n = math.floor(tonumber(args["REPEAT"]) or 0)
  if n < 0 then return "" end
  return string.rep(s, n)
end

-- type: reporter
function blocks.replaceRegex(args)
  local s = tostring(args["STRING"])
  local regex = tostring(args["REGEX"])
  local replacer = tostring(args["REPLACE"])
  local flags = tostring(args["FLAGS"])
  local ok, r = pcall(function() return (s:gsub(regex, replacer)) end)
  if ok then return r end
  return s
end

-- type: reporter
function blocks.matchRegex(args)
  local s = tostring(args["STRING"])
  local regex = tostring(args["REGEX"])
  local flags = tostring(args["FLAGS"])
  local item = tonumber(args["ITEM"]) or 1
  local arr = {}
  local ok = pcall(function()
    for m in string.gmatch(s, regex) do table.insert(arr, m) end
  end)
  if not ok then return "" end
  return arr[item] or ""
end

-- type: reporter
function blocks.matchRegexJSON(args)
  local s = tostring(args["STRING"])
  local regex = tostring(args["REGEX"])
  local flags = tostring(args["FLAGS"])
  local arr = {}
  local ok = pcall(function()
    for m in string.gmatch(s, regex) do table.insert(arr, m) end
  end)
  if not ok then return "[]" end
  -- encode as JSON array manually
  local parts = {}
  for _, v in ipairs(arr) do
    table.insert(parts, '"' .. tostring(v):gsub('"', '\\"') .. '"')
  end
  return "[" .. table.concat(parts, ",") .. "]"
end

-- type: reporter
function blocks.countRegex(args)
  local s = tostring(args["STRING"])
  local regex = tostring(args["REGEX"])
  local arr = {}
  local ok = pcall(function()
    for m in string.gmatch(s, regex) do table.insert(arr, m) end
  end)
  if not ok then return 0 end
  return #arr
end

-- type: boolean
function blocks.testRegex(args)
  local s = tostring(args["STRING"])
  local regex = tostring(args["REGEX"])
  local flags = tostring(args["FLAGS"])
  local ok, r = pcall(function() return string.match(s, regex) ~= nil end)
  if ok then return r end
  return false
end

-- type: boolean
function blocks.isCase(args)
  local s = tostring(args["STRING"])
  local tc = tostring(args["TEXTCASE"])
  if tc == "lowercase" then return s == string.lower(s) end
  if tc == "uppercase" then return s == string.upper(s) end
  if tc == "mixedcase" then
    return not (s == string.upper(s) or s == string.lower(s))
  end
  if tc == "titlecase" then
    for w in string.gmatch(s, "%S+") do
      if w ~= (string.upper(string.sub(w,1,1)) .. string.sub(w,2)) then return false end
    end
    return true
  end
  if tc == "exacttitlecase" then
    for w in string.gmatch(s, "%S+") do
      if w ~= (string.upper(string.sub(w,1,1)) .. string.lower(string.sub(w,2))) then return false end
    end
    return true
  end
  if tc == "camelcase" then
    return string.match(s, "^[^A-Z%s][^%s]*$") ~= nil
  end
  if tc == "randomcase" then return true end
  if tc == "sentencecase" then
    return string.match(s, "^[A-Z][^?.!]*(.*)$") ~= nil
  end
  return false
end

-- type: reporter
function blocks.toCase(args)
  local s = tostring(args["STRING"])
  local tc = tostring(args["TEXTCASE"])
  if tc == "lowercase" then return string.lower(s) end
  if tc == "uppercase" then return string.upper(s) end
  if tc == "mixedcase" then
    local out = {}
    for i = 1, #s do
      local c = string.sub(s, i, i)
      if i % 2 == 1 then table.insert(out, string.upper(c)) else table.insert(out, string.lower(c)) end
    end
    return table.concat(out)
  end
  if tc == "titlecase" then
    local out = {}
    for w in string.gmatch(s, "%S+") do
      table.insert(out, string.upper(string.sub(w,1,1)) .. string.sub(w,2))
    end
    return table.concat(out, " ")
  end
  if tc == "exacttitlecase" then
    local out = {}
    for w in string.gmatch(s, "%S+") do
      table.insert(out, string.upper(string.sub(w,1,1)) .. string.lower(string.sub(w,2)))
    end
    return table.concat(out, " ")
  end
  if tc == "sentencecase" then
    local out = {}
    local cap = true
    for i = 1, #s do
      local c = string.sub(s, i, i)
      if cap and string.match(c, "%a") then
        table.insert(out, string.upper(c)); cap = false
      else
        if c == "." or c == "!" or c == "?" then cap = true end
        table.insert(out, string.lower(c))
      end
    end
    return table.concat(out)
  end
  if tc == "randomcase" then
    local out = {}
    for i = 1, #s do
      local c = string.sub(s, i, i)
      if math.random() > 0.5 then table.insert(out, string.upper(c)) else table.insert(out, string.lower(c)) end
    end
    return table.concat(out)
  end
  if tc == "camelcase" then
    local out = {}
    for i = 1, #s do
      local c = string.sub(s, i, i)
      if i == 1 or string.match(string.sub(s, i-1, i-1), "%s") then
        table.insert(out, string.upper(c))
      else
        table.insert(out, string.lower(c))
      end
    end
    return table.concat(out):gsub("%s", "")
  end
  return s
end

-- type: boolean
function blocks.posWith(args)
  local s = tostring(args["STRING"])
  local sub = tostring(args["SUBSTRING"])
  if tostring(args["POSITION"]) == "starts" then
    return string.sub(s, 1, #sub) == sub
  end
  return string.sub(s, -#sub) == sub
end

-- type: reporter
function blocks.reverse(args)
  local s = tostring(args["STRING"])
  local out = {}
  local ok = pcall(function()
    local cps = {}
    for p, c in utf8.codes(s) do table.insert(cps, c) end
    for i = #cps, 1, -1 do table.insert(out, utf8.char(cps[i])) end
  end)
  if not ok then
    for i = #s, 1, -1 do table.insert(out, string.sub(s, i, i)) end
  end
  return table.concat(out)
end

-- type: reporter
function blocks.trim(args)
  local s = tostring(args["STRING"])
  local method = tostring(args["METHOD"])
  if method == "start" then return (s:gsub("^%s*", "")) end
  if method == "end" then return (s:gsub("%s*$", "")) end
  return (s:match("^%s*(.-)%s*$") or s)
end
