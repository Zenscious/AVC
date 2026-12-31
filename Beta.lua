local key = getgenv().hl_SD5mYUYB_pdp6jGzGV5aJiB2plZyobfgQ or ""
local hwid = (gethwid and gethwid()) or "unknown"
local url = "https://loadstri.ng/l/fd5280a6-fd8c-426e-a669-c2fbb044d175"
local send = request or http_request or (syn and syn.request)
if not send then error("A header-capable HTTP request function is required") end
local result = send({Url=url, Method="GET", Headers={ ["X-Hide-Key"]=key, ["X-HWID"]=hwid }})
if not result or not result.Body or (result.StatusCode and (result.StatusCode < 200 or result.StatusCode >= 300)) then error("Authorization failed: " .. tostring(result and result.StatusCode)) end
local chunk, err = loadstring(result.Body)
if not chunk then error(err) end
return chunk()
