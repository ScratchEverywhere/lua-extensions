-- TODO: maybe better stubbed values and/or platform web applet handling in API?

-- type: boolean
function blocks.connected_to_internet_block(args)
  return network.connected and true or false
end

-- type: reporter
function blocks.browser_block(args)
  return ""
end

-- type: reporter
function blocks.current_url_block(args)
  return ""
end

-- type: reporter
function blocks.network_type_block(args)
  return ""
end

-- type: reporter
function blocks.network_generation_block(args)
  return ""
end

-- type: reporter
function blocks.downlink_speed_block(args)
  return 0
end

-- type: reporter
function blocks.downlink_max_speed_block(args)
  return 0
end

-- type: reporter
function blocks.rtt_block(args)
  return 0
end

local function doReq(method, args)
  local url = tostring(args["USER_URL"])
  local headers = nil
  local data = nil
  if method ~= "GET" and method ~= "DELETE" then
    local ct = tonumber(args["CONTENT_TYPE"]) or 0
    if ct == 1 then
      headers = { ["Content-Type"] = "text/plain" }
      data = tostring(args["BODY"])
    else
      headers = { ["Content-Type"] = "application/json" }
      data = args["BODY"]
    end
  end
  local ok, resp
  if method == "GET" then ok, resp = pcall(function() return network.http.get(url, headers) end)
  elseif method == "DELETE" then ok, resp = pcall(function() return network.http.delete(url, headers) end)
  elseif method == "POST" then ok, resp = pcall(function() return network.http.post(url, headers, data) end)
  elseif method == "PUT" then ok, resp = pcall(function() return network.http.put(url, headers, data) end)
  elseif method == "PATCH" then ok, resp = pcall(function() return network.http.patch(url, headers, data) end)
  end
  if not ok or type(resp) ~= "table" then return "" end
  return resp.body or ""
end

-- type: reporter
function blocks.get_block(args)
  return doReq("GET", args)
end

-- type: reporter
function blocks.delete_block(args)
  return doReq("DELETE", args)
end

-- type: reporter
function blocks.post_block(args)
  return doReq("POST", args)
end

-- type: reporter
function blocks.put_block(args)
  return doReq("PUT", args)
end

-- type: reporter
function blocks.patch_block(args)
  return doReq("PATCH", args)
end

-- type: command
function blocks.open_link_block(args)
  -- cannot open links in SE! runtime; stub
end

-- type: command
function blocks.open_window_block(args)
  -- stub
end

-- type: command
function blocks.redirect_link_block(args)
  -- stub
end
