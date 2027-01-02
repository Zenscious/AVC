local env = type(getgenv) == "function" and getgenv() or _G
local STAMP = "__AvatarSaverBootstrap"

local prior = env[STAMP]
if type(prior) == "table" then
    local age = os.clock() - (tonumber(prior.At) or 0)
    if prior.State == "loading" and age < 60 then
        return warn("[Avatar Saver] It is already starting. Wait for the window.")
    end
    if prior.State == "running" and age < 20 then
        return warn("[Avatar Saver] It is already running. Unload it from Settings > Script Settings first.")
    end
end
env[STAMP] = {State = "loading", At = os.clock()}

local function finish(state)
    local record = env[STAMP]
    if type(record) == "table" then
        record.State = state or "idle"
        record.At = os.clock()
    end
end

env.__AvatarSaverSession = nil

local key = "" --KEYLESS
local hwid = (gethwid and gethwid()) or "unknown"
env.__AvatarSaverSession = {Key = key, Hwid = hwid}

local send = request or http_request or (syn and syn.request)
if not send then
    finish("idle")
    return error("This executor cannot load Avatar Saver: it needs request or http_request.")
end
env.__AvatarSaverSession.Send = send

local url = "https://loadstri.ng/l/fd5280a6-fd8c-426e-a669-c2fbb044d175"
local ok, result = pcall(send, {
    Url = url,
    Method = "GET",
    Headers = {["X-Hide-Key"] = key, ["X-HWID"] = hwid},
})
if not ok or type(result) ~= "table" or not result.Body then
    finish("idle")
    return error("Avatar Saver could not reach its loader. Check your connection and try again.")
end

local code = tonumber(result.StatusCode)
if code and (code < 200 or code >= 300) then
    finish("idle")
    if code == 401 or code == 403 then
        return error("Avatar Saver: this key is not valid for this device.")
    elseif code == 429 then
        return error("Avatar Saver: too many attempts. Wait a minute and run it again.")
    end
    return error("Avatar Saver could not load (" .. tostring(code) .. ").")
end

local chunk, err = loadstring(result.Body)
if not chunk then
    finish("idle")
    return error("Avatar Saver loader failed: " .. tostring(err))
end

local okRun, runError = pcall(chunk)
finish(okRun and "running" or "idle")
if not okRun then
    return warn("[Avatar Saver] " .. tostring(runError))
end
