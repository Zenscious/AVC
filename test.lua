local env = type(getgenv) == "function" and getgenv() or _G
local STAMP = "__AvatarSaverBootstrap"
local STATE_FILE = ".Avatar Saver/Bootstrap.txt"
local function now()
    return os.time and os.time() or math.floor(os.clock())
end
local function guiPresent()
    local found = false
    pcall(function()
        local roots = {type(gethui) == "function" and gethui() or nil, game:GetService("CoreGui")}
        local player = game:GetService("Players").LocalPlayer
        if player then roots[#roots + 1] = player:FindFirstChild("PlayerGui") end
        for _, root in ipairs(roots) do
            if root and (root:FindFirstChild("AvatarSaver_UI") or root:FindFirstChild("AvatarSaverV2_UI") or root:FindFirstChild("AvatarSaver_Loader")) then
                found = true
            end
        end
    end)
    return found
end
local function readFileState()
    if type(readfile) ~= "function" or type(isfile) ~= "function" then return nil end
    local ok, present = pcall(isfile, STATE_FILE)
    if not ok or not present then return nil end
    local okRead, text = pcall(readfile, STATE_FILE)
    if not okRead or type(text) ~= "string" then return nil end
    local state, at = text:match("^(%a+)|(%d+)")
    return state, tonumber(at)
end
local function writeFileState(state)
    if type(writefile) ~= "function" then return end
    pcall(function()
        if type(isfolder) == "function" and type(makefolder) == "function" then
            if not isfolder(".Avatar Saver") then makefolder(".Avatar Saver") end
        end
        writefile(STATE_FILE, tostring(state) .. "|" .. tostring(now()))
    end)
end
local function refuse(message)
    return warn("[Avatar Saver] " .. message)
end
local liveRun = type(env.__AvatarSaverRun) == "table" and env.__AvatarSaverRun
if liveRun and liveRun.Alive == true then
    local beat = tonumber(liveRun.Beat) or 0
    if os.clock() - beat < 20 then
        return refuse("It is already running. Close the window or unload it before running it again.")
    end
end
local prior = env[STAMP]
if type(prior) == "table" then
    local age = os.clock() - (tonumber(prior.At) or 0)
    if prior.State == "loading" and age < 120 then
        return refuse("It is already starting. Wait for the window.")
    end
    if prior.State == "running" and age < 120 then
        return refuse("It is already running or was closed a moment ago. Wait two minutes before running it again.")
    end
end
local fileState, fileAt = readFileState()
if fileState == "running" and fileAt then
    local age = now() - fileAt
    if age >= 0 and age < 120 then
        return refuse("It was started less than two minutes ago. Run it again after that, or unload it first.")
    end
end
if fileState == "loading" and fileAt then
    local age = now() - fileAt
    if age >= 0 and age < 120 then
        return refuse("It is already starting. Wait for the window.")
    end
end
if guiPresent() then
    return refuse("Avatar Saver is already open.")
end
env[STAMP] = {State = "loading", At = os.clock()}
env.__AvatarSaverSession = nil
writeFileState("loading")
local key = ""
local hwid = (gethwid and gethwid()) or "unknown"
local send = request or http_request or (syn and syn.request)
if not send then
    env[STAMP] = {State = "idle", At = os.clock()}
    writeFileState("idle")
    return error("This executor cannot load Avatar Saver: it needs request or http_request.")
end
local I1l0Oi1lO0l1 = "837871ecbf9f"
local l1Oi1l0O1l0i = "923ee238"
local O0l1I0i1l1O0 = "8ec7fb288fe1"
env.__AvatarSaverSession = {Key = key, Hwid = hwid, Send = send, v1l = I1l0Oi1lO0l1 .. O0l1I0i1l1O0 .. l1Oi1l0O1l0i}
local url = "https://loadstri.ng/l/fd5280a6-fd8c-426e-a669-c2fbb044d175"
local ok, result = pcall(send, {
    Url = url,
    Method = "GET",
    Headers = {["X-Hide-Key"] = key, ["X-HWID"] = hwid},
})
if not ok or type(result) ~= "table" or not result.Body then
    env[STAMP] = {State = "idle", At = os.clock()}
    writeFileState("idle")
    return error("Avatar Saver could not reach its loader. Check your connection and try again.")
end
local code = tonumber(result.StatusCode)
if code and (code < 200 or code >= 300) then
    env[STAMP] = {State = "idle", At = os.clock()}
    writeFileState("idle")
    if code == 401 or code == 403 then
        return error("Avatar Saver: this key is not valid for this device.")
    elseif code == 429 then
        return error("Avatar Saver: too many attempts. Wait a minute and run it again.")
    end
    return error("Avatar Saver could not load (" .. tostring(code) .. ").")
end
local chunk, err = loadstring(result.Body)
if not chunk then
    env[STAMP] = {State = "idle", At = os.clock()}
    writeFileState("idle")
    return error("Avatar Saver loader failed: " .. tostring(err))
end
env[STAMP] = {State = "running", At = os.clock()}
writeFileState("running")
local okRun, runError = pcall(chunk)
if not okRun then
    env[STAMP] = {State = "idle", At = os.clock()}
    writeFileState("idle")
    return warn("[Avatar Saver] " .. tostring(runError))
end
