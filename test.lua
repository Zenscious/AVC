local key = "" --The Script is Keyless
local hwid = (gethwid and gethwid()) or "unknown"

local send = request or http_request or (syn and syn.request)
if not send then
    error("This executor cannot load Avatar Saver: it needs request/http_request.")
end

local url = "https://loadstri.ng/l/fd5280a6-fd8c-426e-a669-c2fbb044d175"
local ok, result = pcall(send, {Url = url, Method = "GET", Headers = {["X-Hide-Key"] = key, ["X-HWID"] = hwid}})
if not ok or type(result) ~= "table" or not result.Body then
    error("Avatar Saver could not reach its loader. Check your connection and try again.")
end
local code = tonumber(result.StatusCode)
if code and (code < 200 or code >= 300) then
    if code == 401 or code == 403 then
        error("Avatar Saver: this key is not valid for this device. Check the key in the loader file.")
    elseif code == 429 then
        error("Avatar Saver: too many attempts. Wait a minute and run it again.")
    end
    error("Avatar Saver could not load (" .. tostring(code) .. ").")
end

local chunk, err = loadstring(result.Body)
if not chunk then error("Avatar Saver loader failed: " .. tostring(err)) end
return chunk(key, hwid, send)
