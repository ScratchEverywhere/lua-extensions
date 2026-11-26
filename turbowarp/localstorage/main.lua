local namespace = "default"
local store = nil

local function storePath()
  return tostring(namespace) .. ".json"
end

local function loadStore()
  if store ~= nil then return store end
  store = {}
  local ok, content = pcall(function() return files.read(storePath()) end)
  if ok and content then
    local ok2, data = pcall(function() return json.decode(content) end)
    if ok2 and type(data) == "table" then store = data end
  end
  return store
end

local function saveStore()
  local ok, s = pcall(function() return json.encode(loadStore()) end)
  if ok then pcall(function() files.write(storePath(), s) end) end
end

-- type: reporter
function blocks.get(args)
  local key = tostring(args["KEY"])
  local st = loadStore()
  local v = st[key]
  if v == nil then return "" end
  return v
end

-- type: command
function blocks.set(args)
  local key = tostring(args["KEY"])
  local val = args["VALUE"]
  local st = loadStore()
  st[key] = val
  saveStore()
end

-- type: command
function blocks.remove(args)
  local key = tostring(args["KEY"])
  local st = loadStore()
  st[key] = nil
  saveStore()
end

-- type: command
function blocks.removeAll(args)
  store = {}
  saveStore()
end

-- type: reporter
function blocks.keyCount(args)
  local st = loadStore()
  local n = 0
  for _ in pairs(st) do n = n + 1 end
  return n
end

-- type: reporter
function blocks.itemOfKey(args)
  local num = tonumber(args["NUM"]) or 1
  local st = loadStore()
  local keys = {}
  for k in pairs(st) do table.insert(keys, k) end
  table.sort(keys)
  return keys[num] or ""
end

-- type: event
function blocks.whenChanged(args)
  -- stub: SE! lua api does not expose storage change events
end

-- type: command
function blocks.setProjectId(args)
  namespace = tostring(args["ID"])
  store = nil
end
