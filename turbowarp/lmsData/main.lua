-- TODO: forEach stuff

local function findList(name)
  if not runtime or not runtime.targets then return nil end
  for _, t in ipairs(runtime.targets) do
    if t.lists and t.lists[name] then return t.lists[name] end
  end
  return nil
end

local function toStr(v) return tostring(v) end

-- type: command
function blocks.deleteItems(args)
  local list = findList(tostring(args["LIST"]))
  if not list or type(list.items) ~= "table" then return end
  local n1 = tonumber(args["NUM1"]) or 1
  local n2 = tonumber(args["NUM2"]) or 1
  if n1 > n2 then n1, n2 = n2, n1 end
  n1 = math.max(1, math.floor(n1))
  n2 = math.min(#list.items, math.floor(n2))
  local out = {}
  for i = 1, #list.items do
    if i < n1 or i > n2 then table.insert(out, list.items[i]) end
  end
  list.items = out
end

-- type: command
function blocks.deleteAllOfItem(args)
  local list = findList(tostring(args["LIST"]))
  if not list or type(list.items) ~= "table" then return end
  local item = args["ITEM"]
  local out = {}
  for _, v in ipairs(list.items) do
    if v ~= item then table.insert(out, v) end
  end
  list.items = out
end

-- type: command
function blocks.replaceAllOfItem(args)
  local list = findList(tostring(args["LIST"]))
  if not list or type(list.items) ~= "table" then return end
  local i1 = args["ITEM1"]
  local i2 = args["ITEM2"]
  for i, v in ipairs(list.items) do
    if v == i1 then list.items[i] = i2 end
  end
end

-- type: command
function blocks.repeatList(args)
  local list1 = findList(tostring(args["LIST1"]))
  local list2 = findList(tostring(args["LIST2"]))
  if not list1 or not list2 then return end
  local n = tonumber(args["NUM"]) or 0
  n = math.floor(n)
  if n < 0 then return end
  local cur = {}
  for _, v in ipairs(list1.items or {}) do table.insert(cur, v) end
  for i = 1, n do
    for _, v in ipairs(cur) do table.insert(list2.items, v) end
  end
end

-- type: reporter
function blocks.getListJoin(args)
  local list = findList(tostring(args["LIST"]))
  if not list or type(list.items) ~= "table" then return "" end
  local sep = tostring(args["STRING"])
  local strs = {}
  for _, v in ipairs(list.items) do table.insert(strs, tostring(v)) end
  return table.concat(strs, sep)
end

-- type: reporter
function blocks.timesItemAppears(args)
  local list = findList(tostring(args["LIST"]))
  if not list or type(list.items) ~= "table" then return 0 end
  local item = args["ITEM"]
  local n = 0
  for _, v in ipairs(list.items) do
    if v == item then n = n + 1 end
  end
  return n
end

-- type: reporter
function blocks.itemIndex(args)
  local list = findList(tostring(args["LIST"]))
  if not list or type(list.items) ~= "table" then return 0 end
  local item = args["ITEM"]
  local indexes = {}
  for i, v in ipairs(list.items) do
    if v == item then table.insert(indexes, i) end
  end
  if #indexes == 0 then return 0 end
  local idx = args["INDEX"]
  if idx == "_first_" then return indexes[1] end
  if idx == "_last_" then return indexes[#indexes] end
  if idx == "_random_" then return indexes[math.random(1, #indexes)] end
  local n = tonumber(idx)
  if n then return indexes[n] or 0 end
  return indexes[1]
end

-- type: boolean
function blocks.listIsEmpty(args)
  local list = findList(tostring(args["LIST"]))
  if not list or type(list.items) ~= "table" then return true end
  return #list.items == 0
end

-- type: boolean
function blocks.itemNumExists(args)
  local list = findList(tostring(args["LIST"]))
  if not list or type(list.items) ~= "table" then return false end
  local n = tonumber(args["NUM"]) or 0
  n = math.floor(n)
  return n >= 1 and n <= #list.items
end

-- type: boolean
function blocks.orderIs(args)
  local list = findList(tostring(args["LIST"]))
  if not list or type(list.items) ~= "table" then return false end
  local order = tostring(args["ORDER"])
  for i = 1, #list.items - 1 do
    local a = list.items[i]; local b = list.items[i+1]
    local cmp = 0
    if tonumber(a) and tonumber(b) then
      cmp = tonumber(a) - tonumber(b)
    else
      if tostring(a) < tostring(b) then cmp = -1 elseif tostring(a) > tostring(b) then cmp = 1 end
    end
    if order == "ascending" and cmp > 0 then return false end
    if order == "descending" and cmp < 0 then return false end
  end
  return true
end

-- type: command
function blocks.orderList(args)
  local list = findList(tostring(args["LIST"]))
  if not list or type(list.items) ~= "table" then return end
  local order = tostring(args["ORDER"])
  if order == "reversed" then
    local out = {}
    for i = #list.items, 1, -1 do table.insert(out, list.items[i]) end
    list.items = out
  elseif order == "randomised" or order == "randomized" then
    for i = #list.items, 2, -1 do
      local j = math.random(1, i)
      list.items[i], list.items[j] = list.items[j], list.items[i]
    end
  elseif order == "ascending" then
    table.sort(list.items, function(a,b)
      if tonumber(a) and tonumber(b) then return tonumber(a) < tonumber(b) end
      return tostring(a) < tostring(b)
    end)
  elseif order == "descending" then
    table.sort(list.items, function(a,b)
      if tonumber(a) and tonumber(b) then return tonumber(a) > tonumber(b) end
      return tostring(a) > tostring(b)
    end)
  end
end

-- type: command
function blocks.setListToList(args)
  local list1 = findList(tostring(args["LIST1"]))
  local list2 = findList(tostring(args["LIST2"]))
  if not list1 or not list2 then return end
  local out = {}
  for _, v in ipairs(list2.items or {}) do table.insert(out, v) end
  list1.items = out
end

-- type: command
function blocks.joinLists(args)
  local list1 = findList(tostring(args["LIST1"]))
  local list2 = findList(tostring(args["LIST2"]))
  if not list1 or not list2 then return end
  for _, v in ipairs(list1.items or {}) do table.insert(list2.items, v) end
end

-- type: boolean
function blocks.forEachListItem(args)
  return false
end

-- type: boolean
function blocks.forEachListItemNum(args)
  return false
end

-- type: command
function blocks.setListArray(args)
  local list = findList(tostring(args["LIST"]))
  if not list then return end
  local ok, arr = pcall(function() return json.decode(tostring(args["ARRAY"])) end)
  if ok and type(arr) == "table" then list.items = arr end
end

-- type: reporter
function blocks.getListArray(args)
  local list = findList(tostring(args["LIST"]))
  if not list then return "" end
  local ok, s = pcall(function() return json.encode(list.items or {}) end)
  if ok then return s end
  return "[]"
end
