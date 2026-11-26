-- TODO: file picking stuff (waiting for API additions)

-- type: reporter
function blocks.showPicker(args)
  return ""
end

-- type: reporter
function blocks.showPickerExtensions(args)
  return ""
end

-- type: reporter
function blocks.showPickerAs(args)
  return ""
end

-- type: reporter
function blocks.showPickerExtensionsAs(args)
  return ""
end

-- type: command
function blocks.download(args)
  local text = tostring(args["text"])
  local file = tostring(args["file"])
  files.write(file, text)
end

-- type: command
function blocks.downloadURL(args)
  local url = tostring(args["url"])
  local file = tostring(args["file"])
  local resp = network.http.get(url)
  files.write(file, resp.body or "")
end

-- type: command
function blocks.setOpenMode(args)
  -- no-op
end
