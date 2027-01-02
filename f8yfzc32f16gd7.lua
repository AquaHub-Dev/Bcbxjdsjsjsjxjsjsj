

-- VoidHub Key System (fixed build)
-- The old file was only `return function(...) ... end`, so executing it built a
-- function and threw it away: no UI, no errors. It now runs itself.

local function VoidHubKeySystem(...)
if not game:IsLoaded() then
	local waited = 0
	while not game:IsLoaded() and waited < 15 do
		task.wait(0.2)
		waited = waited + 0.2
	end
end

local CONFIG = {
	LootLabsLink = "https://flowauth.net/reward/647035931b7937d31d2c841c29b48894",
	PremiumLink = "https://voidhub.sellhub.cx",
	DiscordLink = "https://discord.gg/YRvdhnKfpA",
	ArtBase = "https://raw.githubusercontent.com/AquaHub-Dev/Hdhdejsbsbsn/main/assets/voidhub/",
	WebsiteLink = "https://www.voidon.top",
	SaveFile = "VoidHub/key.txt",
	AssetFolder = "VoidHub/assets",
	AssetBase = "https://pastevoid.lovable.app/pack/oMf8Azh2aJ/",
	-- Aqua Hub project (id 6351) loader. The project has no custom loader_name set, so the old
	-- ".../Aqua-Hub.lua" URL did not point at a registered loader. This is the project's loader_hash path.
	LoaderUrl = "https://flowauth.net/v1/loaders/763cd36c69eda1c1c7e27d20a51ac28d.lua",
	ValidateKey = nil,
	OnUnlocked = nil,

	-- Globals that mean "the hub started". VoidHubRuntime is set by the Blox Fruits hub (line 59 of the
	-- source); it is compared against its pre-run value because a previous run leaves it behind.
	ReadyMarkers = { "VoidHubReady", "VoidHubLoaded" },
	RuntimeMarker = "VoidHubRuntime",
	ReadyTimeout = 25,
	-- After the loader function returns cleanly with no FlowAuth error, keep listening this long
	-- for a late error code before treating the key as accepted.
	LoaderGrace = 6,

	-- true: an empty key box runs the loader with no key (use when the project/script is keyless).
	-- Premium scripts still answer premium_required, which shows the Get Premium button.
	Keyless = true,
	-- With Keyless on, the loader is tried without a key before any window is made, and the window only
	-- opens if FlowAuth asks for a key or fails. This is how long a late refusal can still open it.
	KeylessWait = 90, -- a load measured 27 to 45 s on Delta Android, 2027-01-02

	-- true: a key saved from an earlier run is submitted automatically a moment after the window opens.
	AutoLoadSavedKey = true,

	-- true: a key handed in as an argument, or already set as the script_key global, is submitted
	-- automatically (executor autoexec: script_key = "KEY" before running this UI).
	AutoSubmitSuppliedKey = true,

	-- Transient FlowAuth/loader failures are retried this many times in total before an error shows.
	MaxAttempts = 3,
	-- After this many failed keys within FailWindow seconds, wait FailCooldown seconds (protects
	-- against FlowAuth's own rate limit and against button mashing).
	FailLimit = 4, FailWindow = 60, FailCooldown = 20,

	HwidResetCooldownHours = 24,
}

local ASSETS = {
	"logo", "glow", "shadow",
	"icon_key", "icon_paste", "icon_arrow", "icon_close", "icon_external",
	"icon_crown", "icon_chat", "icon_globe", "icon_check", "icon_alert",
}

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
do
	local waited = 0
	while not LocalPlayer and waited < 10 do
		task.wait(0.1)
		waited = waited + 0.1
		LocalPlayer = Players.LocalPlayer
	end
end
local Camera = workspace.CurrentCamera or workspace:WaitForChild("Camera", 10)
local env = (getgenv and getgenv()) or _G

local function fs(name)
	local f = env[name]
	if f == nil and getfenv then f = getfenv(0)[name] end
	return type(f) == "function" and f or nil
end
local function try(f, ...)
	local ok, r = pcall(f, ...)
	if ok then return r end
end

local hasFs = fs("writefile") ~= nil and fs("readfile") ~= nil and fs("isfile") ~= nil
local getAsset = fs("getcustomasset") or fs("getsynasset")
local setClip = fs("setclipboard") or fs("toclipboard")
local getClip = fs("getclipboard")

local ROBLOX_UA = "Roblox/WinInet"

local function isBlockStub(body)
	if type(body) ~= "string" or #body > 600 then return false end
	return body:find("FlowAuth", 1, true) ~= nil and body:find("automated source fetching", 1, true) ~= nil
end

-- Returns body, or nil plus "blocked" when FlowAuth answered with its automated-fetch stub.
-- Every path is stub-checked and falls through to the next one (the old code returned a stub
-- from request() straight away and never tried game:HttpGet).
local function httpGet(url)
	local blocked = false
	local function usable(body)
		if type(body) ~= "string" or #body == 0 then return false end
		if isBlockStub(body) then blocked = true return false end
		return true
	end

	local body = try(function() return game:HttpGet(url, true) end)
	if usable(body) then return body end

	local req = fs("request") or fs("http_request") or (syn and syn.request)
	if req then
		for _, headers in ipairs({ { ["User-Agent"] = ROBLOX_UA, ["Accept"] = "*/*" }, {} }) do
			local r = try(req, { Url = url, Method = "GET", Headers = headers })
			if type(r) == "table" and (r.StatusCode == nil or r.StatusCode < 400) and usable(r.Body) then
				return r.Body
			end
		end
	end
	return nil, blocked and "blocked" or nil
end

local ERROR_CODES = {}

local CAPTURE = {}

local function recordCodes(line)
	local found = false
	local code
	for c in line:gmatch("%[FlowAuthError:([%w_]+)%]") do
		code, found = c:lower(), true
		ERROR_CODES[#ERROR_CODES + 1] = code
	end
	if not found then

		code = line:match("FlowAuthError:%s*([%w_]+)")
		if code then
			ERROR_CODES[#ERROR_CODES + 1] = code:lower()
		end
	end
end

local function captureOutput(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[i] = tostring((select(i, ...)))
	end
	local line = table.concat(parts, " ")
	recordCodes(line)
	local low = line:lower()
	if low:find("flowauth", 1, true) then
		local safeLine = "FlowAuth"
		if low:find("linked to another device", 1, true) or low:find("hwid", 1, true) or low:find("device mismatch", 1, true) then
			safeLine = "FlowAuth hwid"
		elseif low:find("expir") or low:find("inactive") then
			safeLine = "FlowAuth expired"
		elseif low:find("blacklist") or low:find("banned") then
			safeLine = "FlowAuth blacklist"
		elseif low:find("rate limit") or low:find("cooldown") or low:find("too many") then
			safeLine = "FlowAuth rate limit"
		elseif low:find("invalid") or low:find("not found") or low:find("wrong") or low:find("unauthorized") or low:find("deleted") or low:find("does not exist") or low:find("revoked") or low:find("suspended") then
			safeLine = "FlowAuth invalid"
		end
		CAPTURE[#CAPTURE + 1] = safeLine
		return true
	end
	CAPTURE[#CAPTURE + 1] = line
	return false
end

local function hookOutputs()
	local targets = { env }
	if _G and _G ~= env then targets[#targets + 1] = _G end
	local saved = {}
	for _, t in ipairs(targets) do
		for _, name in ipairs({ "print", "warn" }) do
			local orig = t[name]
			if type(orig) == "function" then
				local hooked = pcall(function()
					t[name] = function(...)
						local flowAuthMessage = captureOutput(...)
						if flowAuthMessage then return end
						return orig(...)
					end
				end)
				if hooked then saved[#saved + 1] = { t, name, orig } end
			end
		end
	end
	return saved
end

local function unhookOutputs(saved)
	for i = #saved, 1, -1 do
		local rec = saved[i]
		pcall(function() rec[1][rec[2]] = rec[3] end)
	end
end

local ERROR_INFO = {
	invalid_key = { kind = "INVALID", msg = "That key isn't valid. Check for typos or grab a new one." },
	-- Set by this screen, not by FlowAuth: a script that checks its own key tier answered "keyless".
	key_missing = { kind = "INVALID", msg = "This script needs a key. Press Get key, a free one works." },
	key_refused = { kind = "INVALID", msg = "That key didn't work. Get a new one and try again." },
	premium_required = { kind = "PREMIUM", msg = "This script is Premium only. Free keys can't run it, or your key wasn't received. Use a Premium key." },
	invalid_auth_proof = { kind = "SECURITY", msg = "Handshake failed. Rejoin the game and retry. If it keeps happening, update your executor." },
	key_expired = { kind = "EXPIRED", msg = "Your key has expired. Get a fresh one." },
	key_paused = { kind = "PAUSED", msg = "This key is paused by the seller. Ask in Discord." },
	key_revoked = { kind = "REVOKED", msg = "This key was revoked. Get a fresh one." },
	hwid_mismatch = { kind = "HWID", msg = "This key is locked to another device. Reset it (once per 24h) or get a new key." },
	blacklisted = { kind = "BLACKLIST", msg = "This device is blocked from VoidHub." },
	no_script_for_game = { kind = "GAME", msg = "VoidHub doesn't run in this game." },
	script_disabled = { kind = "DISABLED", msg = "VoidHub is temporarily disabled. Try again later." },
	instance_limit_reached = { kind = "INSTANCE", msg = "This key is already running elsewhere. Close it, then retry." },
	incompatible_executor = { kind = "EXECUTOR", msg = "Your executor isn't supported. Switch executor and retry." },
	rate_limited = { kind = "RATE", msg = "Too many attempts. Wait a minute, then retry." },
	payload_too_large = { kind = "LOADER", msg = "The loader payload failed to download. Retry." },
	payload_unavailable = { kind = "LOADER", msg = "The loader payload is unavailable right now. Retry shortly." },
	runtime_outdated = { kind = "OUTDATED", msg = "Your executor's runtime is too old. Update it." },
	nonce_reused = { kind = "SECURITY", msg = "Handshake failed. Rejoin the game and retry." },
	challenge_rejected = { kind = "SECURITY", msg = "Handshake was rejected. Rejoin the game and retry." },
	launch_ticket_rejected = { kind = "SECURITY", msg = "Launch ticket was rejected. Rejoin the game and retry." },
	server_busy = { kind = "SERVER", msg = "FlowAuth is busy. Try again in a moment." },
	database_unavailable = { kind = "SERVER", msg = "FlowAuth is unreachable. Try again in a moment." },
	internal_error = { kind = "SERVER", msg = "FlowAuth hit an internal error. Try again shortly." },
	loader_unavailable = { kind = "LOADER", msg = "Couldn't download the loader. Check your connection and retry." },
	loader_blocked = { kind = "LOADER", msg = "FlowAuth refused the loader download. Update your executor or retry." },
	loadstring_missing = { kind = "EXECUTOR", msg = "loadstring is unavailable in this executor. Switch executor and retry." },
	loader_parse = { kind = "LOADER", msg = "The loader couldn't be parsed. Retry, or update your executor." },
}

local function latestCode()
	return ERROR_CODES[#ERROR_CODES] or nil
end

local ERROR_WORDS = {
	"invalid", "expir", "inactive", "hwid", "device", "blacklist", "banned",
	"unauthor", "not found", "deleted", "does not exist", "rate limit",
	"cooldown", "too many", "revoked", "suspended", "paused", "instance",
}

local function capturedError()
	for _, line in ipairs(CAPTURE) do
		local low = line:lower()
		if low:find("flowauth", 1, true) then
			for _, word in ipairs(ERROR_WORDS) do
				if low:find(word, 1, true) then return line end
			end
		end
	end
	return nil
end

local function envTables()
	if _G and _G ~= env then return { env, _G } end
	return { env }
end

local runtimeBefore
local function snapshotRuntime()
	runtimeBefore = env[CONFIG.RuntimeMarker]
end

local function readReadyMarker()
	for _, t in ipairs(envTables()) do
		for _, name in ipairs(CONFIG.ReadyMarkers) do
			if t[name] then return name end
		end
		local rt = t[CONFIG.RuntimeMarker]
		if rt ~= nil and rt ~= runtimeBefore then return CONFIG.RuntimeMarker end
	end
	return nil
end

local function clearReadyMarker()
	for _, t in ipairs(envTables()) do
		for _, name in ipairs(CONFIG.ReadyMarkers) do
			pcall(function() t[name] = nil end)
		end
	end
end

local FONT = "rbxasset://fonts/families/GothamSSm.json"
local function font(w) return Font.new(FONT, w or Enum.FontWeight.Regular) end

local WHITE = Color3.new(1, 1, 1)
local C = {
	Card = Color3.fromRGB(11, 11, 11),
	Field = Color3.fromRGB(21, 21, 21),
	Sub = Color3.fromRGB(163, 163, 163),
	Muted = Color3.fromRGB(122, 122, 122),
	Faint = Color3.fromRGB(107, 107, 107),
	Link = Color3.fromRGB(189, 189, 189),
	Green = Color3.fromRGB(52, 211, 153),
	Red = Color3.fromRGB(248, 113, 113),
	Amber = Color3.fromRGB(251, 191, 36),
	GoldA = Color3.fromRGB(247, 220, 134),
	GoldB = Color3.fromRGB(221, 174, 64),
	GoldText = Color3.fromRGB(35, 26, 4),
	GoldSub = Color3.fromRGB(90, 69, 16),
}

local function new(class, props, children)
	local inst = Instance.new(class)
	local parent
	for k, v in pairs(props or {}) do
		if k == "Parent" then parent = v else inst[k] = v end
	end
	for _, c in ipairs(children or {}) do c.Parent = inst end
	if parent then inst.Parent = parent end
	return inst
end
local function corner(r) return new("UICorner", { CornerRadius = UDim.new(0, r) }) end
local function stroke(color, tr, th)
	return new("UIStroke", { Color = color, Transparency = tr, Thickness = th or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
end
local function pad(t, r, b, l)
	return new("UIPadding", { PaddingTop = UDim.new(0, t), PaddingRight = UDim.new(0, r), PaddingBottom = UDim.new(0, b), PaddingLeft = UDim.new(0, l) })
end
local function list(dir, gap, h, v)
	return new("UIListLayout", {
		FillDirection = dir, Padding = UDim.new(0, gap or 0), SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = h or Enum.HorizontalAlignment.Left, VerticalAlignment = v or Enum.VerticalAlignment.Top,
	})
end
local function text(props)
	props.BackgroundTransparency = 1
	props.TextColor3 = props.TextColor3 or WHITE
	props.FontFace = props.FontFace or font()
	props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
	props.AutomaticSize = props.AutomaticSize or Enum.AutomaticSize.XY
	return new("TextLabel", props)
end
local function tween(obj, t, goal)
	local tw = TweenService:Create(obj, TweenInfo.new(t, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), goal)
	tw:Play()
	return tw
end
local function hover(btn, target, normal, over)
	btn.MouseEnter:Connect(function() tween(target, 0.15, over) end)
	btn.MouseLeave:Connect(function() tween(target, 0.2, normal) end)
end

local function pressFx(btn, amount)
	local scale = btn:FindFirstChildOfClass("UIScale") or new("UIScale", { Parent = btn, Scale = 1 })
	btn.MouseButton1Down:Connect(function() tween(scale, 0.08, { Scale = amount or 0.97 }) end)
	local function release() tween(scale, 0.2, { Scale = 1 }) end
	btn.MouseButton1Up:Connect(release)
	btn.MouseLeave:Connect(release)
	return scale
end

local function fadeTargets(root)
	local out = {}
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") then
			out[#out + 1] = { d, "TextTransparency", d.TextTransparency }
			if d:IsA("TextButton") then out[#out + 1] = { d, "BackgroundTransparency", d.BackgroundTransparency } end
		elseif d:IsA("ImageLabel") or d:IsA("ImageButton") then
			out[#out + 1] = { d, "ImageTransparency", d.ImageTransparency }
		elseif d:IsA("Frame") then
			out[#out + 1] = { d, "BackgroundTransparency", d.BackgroundTransparency }
		elseif d:IsA("UIStroke") then
			out[#out + 1] = { d, "Transparency", d.Transparency }
		end
	end
	return out
end

local function fadeIn(root, delay, duration)
	local list = fadeTargets(root)
	for _, rec in ipairs(list) do
		pcall(function() rec[1][rec[2]] = 1 end)
	end
	task.delay(delay or 0, function()
		for _, rec in ipairs(list) do
			if rec[1].Parent then
				pcall(function() rec[1][rec[2]] = 1 end)
				tween(rec[1], duration or 0.35, { [rec[2]] = rec[3] })
			end
		end
	end)
end

local function popIn(obj, delay, from)
	local scale = obj:FindFirstChildOfClass("UIScale") or new("UIScale", { Parent = obj, Scale = 1 })
	scale.Scale = from or 0.9
	task.delay(delay or 0, function() tween(scale, 0.42, { Scale = 1 }) end)
	return scale
end

local function shake(obj, degrees, passes)
	degrees = degrees or 2
	passes = passes or 3
	task.spawn(function()
		for _ = 1, passes do
			tween(obj, 0.06, { Rotation = degrees })
			task.wait(0.07)
			tween(obj, 0.06, { Rotation = -degrees })
			task.wait(0.07)
		end
		tween(obj, 0.1, { Rotation = 0 })
	end)
end

local function loopTween(obj, prop, a, b, period, stopFn)
	task.spawn(function()
		while not (stopFn and stopFn()) do
			tween(obj, period, { [prop] = b })
			task.wait(period)
			if stopFn and stopFn() then break end
			tween(obj, period, { [prop] = a })
			task.wait(period)
		end
	end)
end

local function ensureFolder(path)
	local makeFolder, isFolder = fs("makefolder"), fs("isfolder")
	if not (makeFolder and isFolder) then return end
	local acc = ""
	for part in path:gmatch("[^/]+") do
		acc = acc == "" and part or (acc .. "/" .. part)
		if not isFolder(acc) then pcall(makeFolder, acc) end
	end
end

local Images = {}
local function loadAssets()
	if not (hasFs and getAsset) then return end
	ensureFolder(CONFIG.AssetFolder)
	local pending = #ASSETS
	for _, name in ipairs(ASSETS) do
		task.spawn(function()
			local path = CONFIG.AssetFolder .. "/" .. name .. ".png"
			local ok = pcall(function()
				if not fs("isfile")(path) then
					local data = httpGet(CONFIG.AssetBase .. name .. ".png")
					if type(data) ~= "string" or data:sub(2, 4) ~= "PNG" then error("bad png") end
					fs("writefile")(path, data)
				end
			end)
			if ok then
				local okA, id = pcall(getAsset, path)
				if okA and id then Images[name] = id end
			end
			pending = pending - 1
		end)
	end
	local t0 = os.clock()
	while pending > 0 and os.clock() - t0 < 8 do task.wait() end
end

local function icon(parent, name, size, color, props)
	local img = new("ImageLabel", {
		Name = name, Parent = parent, BackgroundTransparency = 1, Size = UDim2.fromOffset(size, size),
		Image = Images[name] or "", ImageColor3 = color or WHITE, ScaleType = Enum.ScaleType.Fit,
	})
	for k, v in pairs(props or {}) do img[k] = v end
	img.Visible = Images[name] ~= nil
	return img
end

local function readSavedKey()
	if not hasFs then return nil end
	local ok, data = pcall(function() return fs("isfile")(CONFIG.SaveFile) and fs("readfile")(CONFIG.SaveFile) end)
	if ok and type(data) == "string" and #data > 0 then return (data:gsub("%s+", "")) end
	return nil
end

-- Pulls the key out of whatever was pasted: a bare key, script_key = "KEY", getgenv().script_key="KEY",
-- loadstring(...)("KEY"), a link with ?key=KEY, or "Key: KEY".
local function extractKey(raw)
	if type(raw) ~= "string" then return nil end
	raw = raw:gsub("^%s+", ""):gsub("%s+$", "")
	if raw == "" then return nil end
	local k = raw:match('[Ss]cript_?[Kk]ey%s*=%s*["\']([^"\']+)["\']')
		or raw:match('%)%s*%(%s*["\']([^"\']+)["\']%s*%)%s*$')
		or raw:match("[?&][Kk]ey=([%w%-_]+)")
		or raw:match("^[Kk]ey%s*[:=]%s*([%w%-_]+)$")
		or raw
	k = k:gsub("%s+", "")
	return k ~= "" and k or nil
end

local function clipboardKey(minLen)
	if not getClip then return nil end
	local ok, raw = pcall(getClip)
	if not ok or type(raw) ~= "string" then return nil end
	local v = extractKey(raw)
	if not v then return nil end
	if #v < (minLen or 8) or #v > 160 then return nil end
	if not v:match("^[%w%-_]+$") then return nil end
	return v
end
local function normalizeKey(value)
	if type(value) ~= "string" then return nil end
	local key = value:gsub("%s+", "")
	return key ~= "" and key or nil
end
local suppliedKey = extractKey((...))
if not suppliedKey then
	-- A key already placed in the script_key global (autoexec) counts as supplied.
	local pre = env.script_key
	if type(pre) == "string" then suppliedKey = extractKey(pre) end
end
local initialKey = suppliedKey
local function saveKey(key)
	if not hasFs then return end
	ensureFolder(CONFIG.SaveFile:match("^(.*)/[^/]+$") or "")
	pcall(fs("writefile"), CONFIG.SaveFile, key)
end
local function clearSavedKey()
	local delFile = fs("delfile")
	if hasFs and delFile then pcall(function() if fs("isfile")(CONFIG.SaveFile) then delFile(CONFIG.SaveFile) end end) end
end

local function describeError(err)
	local raw = tostring(err or "")
	local code = raw:match("%[FlowAuthError:([%w_]+)%]") or raw:match("FlowAuthError:%s*([%w_]+)")
	code = code and code:lower()
	local info = code and ERROR_INFO[code]
	if info then return info.msg, info.kind, code end

	local m = raw:lower()
	if raw ~= "" and not m:find("flowauth", 1, true) and not m:match("^http_%d%d%d") and not m:find("server error", 1, true)
		and raw ~= "No key entered" then
		-- An error thrown by the hub/loader code itself, not a FlowAuth verdict: don't guess a key
		-- problem from words like "instance" or "executor" inside a Lua error message.
		pcall(warn, "[VoidHub] script error while starting: " .. raw:sub(1, 300))
		return "VoidHub hit an error while starting. Retry, or report it in Discord.", "SCRIPT", "script_error"
	end
	if m:match("^http_5%d%d") or m:find("server error") then
		return "FlowAuth is having trouble. Try again shortly.", "SERVER", code
	elseif m:find("linked to another device") or m:find("hwid") or m:find("device mismatch") then
		return ERROR_INFO.hwid_mismatch.msg, "HWID", "hwid_mismatch"
	elseif m:find("expir") or m:find("inactive") then
		return ERROR_INFO.key_expired.msg, "EXPIRED", "key_expired"
	elseif m:find("premium") then
		return ERROR_INFO.premium_required.msg, "PREMIUM", "premium_required"
	elseif m:find("pause") then
		return ERROR_INFO.key_paused.msg, "PAUSED", "key_paused"
	elseif m:find("blacklist") or m:find("banned") or m:find("blocked") then
		return ERROR_INFO.blacklisted.msg, "BLACKLIST", "blacklisted"
	elseif m:find("rate limit", 1, true) or m:find("rate_limit", 1, true) or m:find("cooldown") or m:find("too many") then
		return ERROR_INFO.rate_limited.msg, "RATE", "rate_limited"
	elseif m:find("instance") then
		return ERROR_INFO.instance_limit_reached.msg, "INSTANCE", "instance_limit_reached"
	elseif m:find("executor") then
		return ERROR_INFO.incompatible_executor.msg, "EXECUTOR", "incompatible_executor"
	elseif m:find("without starting") then
		return "That key didn't start VoidHub. It's invalid, used up, or expired.", "INVALID", "no_start"
	elseif m:find("invalid") or m:find("not found") or m:find("wrong") or m:find("unauthor") then
		return ERROR_INFO.invalid_key.msg, "INVALID", "invalid_key"
	end
	return "Key check failed. Please try again.", "UNKNOWN", code
end

local function keyMeta()
	local meta = {}
	for _, t in ipairs(envTables()) do
		if t.LRM_SecondsLeft ~= nil then meta.secondsLeft = tonumber(t.LRM_SecondsLeft) end
		if t.LRM_KeyTier ~= nil then meta.tier = tostring(t.LRM_KeyTier) end
		if t.LRM_TotalExecutions ~= nil then meta.executions = tonumber(t.LRM_TotalExecutions) end
		if t.LRM_UserNote ~= nil then meta.note = tostring(t.LRM_UserNote) end
	end
	return meta
end

local function formatLeft(seconds)
	if not seconds then return nil end
	if seconds < 0 then return "no expiry" end
	local mins = math.floor(seconds / 60)
	local hours = math.floor(mins / 60)
	local days = math.floor(hours / 24)
	if days > 0 then return string.format("%dd %dh left", days, hours % 24) end
	if hours > 0 then return string.format("%dh %dm left", hours, mins % 60) end
	return string.format("%dm left", mins)
end

local function runLoader(key, wait)
	key = tostring(key or ""):gsub("%s+", "")
	if key == "" and not CONFIG.Keyless then return false, "No key entered" end
	if CONFIG.LoaderUrl == "" then return false, "[FlowAuthError:loader_unavailable]" end

	clearReadyMarker()
	env.VoidHubKeyState = nil
	snapshotRuntime()
	CAPTURE = {}
	ERROR_CODES = {}
	local savedHooks = hookOutputs()

	-- FlowAuth loaders take the key as an argument, and the usual convention is the script_key global.
	-- Provide both so the key is received whichever the loader reads.
	for _, t in ipairs(envTables()) do
		pcall(function() t.script_key = (key ~= "") and key or nil end)
	end

	local state = { done = false, ok = false, err = nil }
	local function fail(code)
		state.ok, state.err, state.done = false, "[FlowAuthError:" .. code .. "]", true
	end

	task.spawn(function()
		local thrown, thrownErr = pcall(function()
			local body, why
			for attempt = 1, 3 do
				body, why = httpGet(CONFIG.LoaderUrl)
				if type(body) == "string" and #body > 16 then break end
				body = nil
				if attempt < 3 then task.wait(0.5 * attempt) end
			end
			if not body then return fail(why == "blocked" and "loader_blocked" or "loader_unavailable") end
			local ls = fs("loadstring") or loadstring
			if not ls then return fail("loadstring_missing") end
			local fn = ls(body)
			if type(fn) ~= "function" then return fail("loader_parse") end
			if key ~= "" then
				state.ok, state.err = pcall(fn, key)
			else
				state.ok, state.err = pcall(fn)
			end
			state.done = true
		end)
		if not thrown then state.ok, state.err, state.done = false, thrownErr, true end
	end)

	-- Stop as soon as there is a definite answer: the hub announced itself, FlowAuth reported an
	-- error, or the loader died. A clean return is only trusted after a short grace period, because
	-- FlowAuth can report a rejection a moment after the loader function returns.
	local started = os.clock()
	local doneAt
	while true do
		if readReadyMarker() or env.VoidHubKeyState == "keyless" then break end
		if latestCode() or capturedError() then break end
		if state.done then
			if not state.ok then break end
			doneAt = doneAt or os.clock()
			if os.clock() - doneAt >= CONFIG.LoaderGrace then break end
		end
		if os.clock() - started >= (wait or CONFIG.ReadyTimeout) then break end
		task.wait(0.1)
	end

	local ready = readReadyMarker()
	local code = latestCode()
	local captured = capturedError()
	unhookOutputs(savedHooks)
	local function clearScriptKey()
		for _, t in ipairs(envTables()) do pcall(function() t.script_key = nil end) end
	end

	if env.VoidHubKeyState == "keyless" then
		clearScriptKey()
		return false, "[FlowAuthError:" .. (key == "" and "key_missing" or "key_refused") .. "]"
	end

	if ready then
		local meta = keyMeta()
		meta.confirmed = true
		return true, nil, meta
	end

	if code or captured or (state.done and not state.ok) then
		clearScriptKey() -- don't leave a rejected key behind to be prefilled on the next run
		return false, code and ("[FlowAuthError:" .. code .. "]") or captured or tostring(state.err or "Loader failed"),
			{ code = code }
	end

	-- No error signal at all: the loader returned cleanly (hub running from its own thread) or is
	-- still downloading/running after ReadyTimeout. Both mean no rejection was reported.
	local meta = keyMeta()
	meta.confirmed = state.done
	return true, nil, meta
end

local RETRY_CODES = {
	server_busy = true, database_unavailable = true, internal_error = true,
	loader_unavailable = true, payload_unavailable = true, payload_too_large = true,
}

local function checkKey(key, onRetry, wait)
	if type(CONFIG.ValidateKey) == "function" then
		local ok, valid, msg = pcall(CONFIG.ValidateKey, key)
		if not ok then return false, "UNKNOWN", "Key check failed. Please try again." end
		if valid == true then return true end
		local text, kind, code = describeError(msg or "invalid")
		return false, kind, text, { kind = kind, code = code }
	end
	local attempt = 0
	while true do
		attempt = attempt + 1
		local ok, err, meta = runLoader(key, wait)
		if ok then return true, nil, nil, meta end
		local text, kind, code = describeError(err)
		code = code or (meta and meta.code)
		if RETRY_CODES[code or ""] and attempt < CONFIG.MaxAttempts then
			if onRetry then onRetry(attempt + 1, CONFIG.MaxAttempts) end
			task.wait(1.5 * attempt)
		else
			return false, kind, text, { kind = kind, code = code }
		end
	end
end

local function afterValidate(key)
	if type(CONFIG.ValidateKey) == "function" then
		if type(CONFIG.OnUnlocked) == "function" then
			local ok, err = pcall(CONFIG.OnUnlocked, key)
			if not ok then warn("[VoidHub] OnUnlocked callback failed") end
		elseif CONFIG.LoaderUrl ~= "" then
			runLoader(key)
		end
	end
end

if env.VoidHubKeyUI and env.VoidHubKeyUI.Parent then env.VoidHubKeyUI:Destroy() end

-- A script that runs without a key is loaded straight away, with no window.
-- The window only opens when the script for this game refuses the run.
if CONFIG.Keyless and type(CONFIG.ValidateKey) ~= "function" then
	pcall(function()
		game:GetService("StarterGui"):SetCore("SendNotification", { Title = "VoidHub", Text = "Loading...", Duration = 5 })
	end)
	local mine = suppliedKey or normalizeKey(readSavedKey()) or ""
	local ok, kind = checkKey(mine, nil, CONFIG.KeylessWait)
	if not ok and mine ~= "" and (kind == "INVALID" or kind == "EXPIRED" or kind == "REVOKED" or kind == "HWID") then
		-- The old key is no good, but this game's script may not need one.
		mine = ""
		ok, kind = checkKey("", nil, CONFIG.KeylessWait)
	end
	if ok then
		env.VoidHubKey = mine
		return
	end
	if kind == "PREMIUM" or kind == "INVALID" then
		CONFIG.Keyless = false -- this script needs a key, so the window must not offer to go on without one
	end
end

local guiParent
do
	local ok, hui = pcall(function() return gethui and gethui() end)
	if ok and hui then
		guiParent = hui
	else
		local okC, core = pcall(function() return game:GetService("CoreGui") end)
		guiParent = (okC and core) or LocalPlayer:WaitForChild("PlayerGui")
	end
end

local Gui = new("ScreenGui", {
	Name = "VoidHubKeySystem", IgnoreGuiInset = true, ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 999,
})
if syn and syn.protect_gui then pcall(syn.protect_gui, Gui) end
local placed = pcall(function() Gui.Parent = guiParent end)
if not placed or not Gui.Parent then
	pcall(function() Gui.Parent = LocalPlayer:WaitForChild("PlayerGui", 5) end)
end
if not Gui.Parent then
	warn("[VoidHub] Could not attach the key UI to any GUI container.")
	print("[VoidHub] Could not attach the key UI to any GUI container.")
	Gui:Destroy()
	return
end
env.VoidHubKeyUI = Gui
pcall(function()
	for _, child in ipairs(Gui.Parent:GetChildren()) do
		if child ~= Gui and child.Name == "VoidHubKeySystem" and child:IsA("ScreenGui") then child:Destroy() end
	end
end)

local Dim = new("Frame", {
	Name = "Dim", Parent = Gui, Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, BorderSizePixel = 0,
})

local ART_URL = CONFIG.ArtBase
local AssetService = game:GetService("AssetService")
local EncodingService = game:GetService("EncodingService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")

local CARD_W, CARD_H = 644, 304
local Holder = new("Frame", {
	Name = "Holder", Parent = Gui, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(CARD_W, CARD_H), BackgroundTransparency = 1,
})
local Scale = new("UIScale", { Parent = Holder, Scale = 1 })
local Card = new("Frame", {
	Name = "Card", Parent = Holder, ZIndex = 1, Size = UDim2.fromScale(1, 1), Active = true,
	BackgroundColor3 = C.Card, BorderSizePixel = 0, ClipsDescendants = true,
}, { corner(22), stroke(Color3.fromRGB(139, 124, 240), 0.72) })
local CardScale = new("UIScale", { Parent = Card, Scale = 1 })

local function bold(w) return Font.new("rbxasset://fonts/families/BuilderSans.json", w or Enum.FontWeight.Bold) end
local function label(parent, x, y, w, h, value, size, color, weight)
	return new("TextLabel", {
		Parent = parent, ZIndex = 4, BackgroundTransparency = 1, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h),
		Text = value, TextSize = size, TextColor3 = color or WHITE, FontFace = bold(weight), TextXAlignment = Enum.TextXAlignment.Left,
	})
end

-- Pictures. Each is a zstd block of raw pixels in one of two packs, drawn into an editable image.
local slots, editables, artImages = {}, {}, {}
local function picture(parent, name, props)
	local img = new("ImageLabel", { Name = name, Parent = parent, BackgroundTransparency = 1, ZIndex = 4 })
	for k, v in pairs(props) do img[k] = v end
	slots[#slots + 1] = { img, name }
	return img
end
local function loadPack(file)
	local raw = buffer.fromstring(game:HttpGet(ART_URL .. file, true))
	local size = buffer.readu32(raw, 0)
	local data = HttpService:JSONDecode(buffer.readstring(raw, 4, size))
	data.Raw, data.Start = raw, 4 + size
	return data
end
local function draw(data, name, index, image)
	local info = data.Art[name]
	image = image or AssetService:CreateEditableImage({ Size = Vector2.new(info.W, info.H) })
	local at, size = info.At[index * 2 + 1], info.At[index * 2 + 2]
	local block = buffer.create(size)
	buffer.copy(block, 0, data.Raw, data.Start + at, size)
	image:WritePixelsBuffer(Vector2.zero, Vector2.new(info.W, info.H), EncodingService:DecompressBuffer(block, Enum.CompressionAlgorithm.Zstd))
	return image, info
end

local Art = picture(Card, "Plate", { Position = UDim2.fromOffset(0, 2), Size = UDim2.fromOffset(320, 300), ZIndex = 2 })
new("UICorner", { Parent = Art, CornerRadius = UDim.new(0, 20) })
local Fade = new("Frame", { Parent = Card, ZIndex = 3, Position = UDim2.fromOffset(214, 0), Size = UDim2.fromOffset(108, CARD_H),
	BackgroundColor3 = C.Card, BorderSizePixel = 0 })
new("UIGradient", { Parent = Fade, Transparency = NumberSequence.new(1, 0) })
local Title = label(Card, 22, 252, 280, 34, "V O I D H U B", 27, WHITE, Enum.FontWeight.Heavy)
new("UIStroke", { Parent = Title, Color = Color3.fromRGB(124, 58, 237), Transparency = 0.55, Thickness = 1.5 })

label(Card, 320, 24, 270, 30, "Enter your key", 27, WHITE, Enum.FontWeight.Heavy)
label(Card, 320, 58, 296, 18, "Free. Powerful. No Limits.", 14, Color3.fromRGB(167, 139, 250))

local SOFT, EDGE = Color3.fromRGB(24, 21, 36), Color3.fromRGB(58, 52, 82)
local Field = new("Frame", { Name = "InputKey", Parent = Card, ZIndex = 4, Position = UDim2.fromOffset(320, 88),
	Size = UDim2.fromOffset(296, 46), BackgroundColor3 = SOFT, BorderSizePixel = 0 }, { corner(12) })
local FieldStroke = stroke(WHITE, 0.86)
FieldStroke.Parent = Field
picture(Field, "key", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 14, 0.5, 0), Size = UDim2.fromOffset(17, 17), ImageColor3 = C.Sub })
local KeyBox = new("TextBox", {
	Name = "KeyBox", Parent = Field, ZIndex = 4, BackgroundTransparency = 1, ClearTextOnFocus = false, Text = initialKey or "",
	Position = UDim2.fromOffset(40, 0), Size = UDim2.new(1, -130, 1, 0), PlaceholderText = "Paste your key here",
	PlaceholderColor3 = C.Faint, TextColor3 = WHITE, TextSize = 14, FontFace = bold(Enum.FontWeight.Medium),
	TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
})
local function button(name, x, y, w, h, bg, edge, iconName, caption, color, parent)
	local b = new("TextButton", { Name = name, Parent = parent or Card, ZIndex = 4, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h),
		BackgroundColor3 = bg, BorderSizePixel = 0, AutoButtonColor = false, Text = "" },
		{ corner(12), list(Enum.FillDirection.Horizontal, 7, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center) })
	if edge then stroke(edge, 0.25).Parent = b end
	local ic = iconName and picture(b, iconName, { LayoutOrder = 1, Size = UDim2.fromOffset(16, 16), ImageColor3 = color })
	local tx = text({ Parent = b, ZIndex = 4, LayoutOrder = 2, Text = caption, TextSize = 15, FontFace = bold(), TextColor3 = color })
	pressFx(b, 0.96)
	return b, tx, ic
end
local PasteBtn = button("PasteBtn", 210, 6, 80, 34, Color3.fromRGB(44, 39, 64), nil, "paste", "Paste", WHITE, Field)
KeyBox.Focused:Connect(function() tween(FieldStroke, 0.15, { Transparency = 0.55 }) end)
local submitFromEnter
KeyBox.FocusLost:Connect(function(enterPressed)
	tween(FieldStroke, 0.2, { Transparency = 0.86 })
	if enterPressed and submitFromEnter then submitFromEnter() end
end)

local Continue = new("TextButton", { Name = "ContinueBtn", Parent = Card, ZIndex = 4, Position = UDim2.fromOffset(320, 142),
	Size = UDim2.fromOffset(296, 42), BackgroundColor3 = WHITE, BorderSizePixel = 0, AutoButtonColor = false, Text = "" },
	{ corner(12), list(Enum.FillDirection.Horizontal, 8, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center) })
local ContinueText = text({ Parent = Continue, ZIndex = 4, LayoutOrder = 1, Text = "Continue", TextSize = 17, FontFace = bold(), TextColor3 = C.Card })
local ContinueIcon = picture(Continue, "arrow", { LayoutOrder = 2, Size = UDim2.fromOffset(17, 17), ImageColor3 = C.Card })
pressFx(Continue, 0.985)
local busy, closing = false, false
local function continueLabel()
	if CONFIG.Keyless and ((KeyBox.Text or ""):gsub("%s+", "")) == "" then return "Continue without key" end
	return "Continue"
end
KeyBox:GetPropertyChangedSignal("Text"):Connect(function()
	if not busy and not closing then ContinueText.Text = continueLabel() end
end)

local GetKey = button("GetKeyBtn", 320, 192, 144, 38, SOFT, EDGE, "external", "Get key", WHITE)
local Premium
if CONFIG.PremiumLink ~= "" then
	Premium = button("PremiumBtn", 472, 192, 144, 38, Color3.fromRGB(30, 24, 18), Color3.fromRGB(138, 109, 31), "crown", "Premium", C.GoldA)
end

local Links = new("Frame", { Name = "Links", Parent = Card, ZIndex = 4, BackgroundTransparency = 1,
	Position = UDim2.fromOffset(320, 238), Size = UDim2.fromOffset(296, 30) })
local function footLink(iconName, caption, x, w)
	local b = new("TextButton", { Parent = Links, ZIndex = 4, BackgroundTransparency = 1, Position = UDim2.fromOffset(x, 0),
		Size = UDim2.fromOffset(w, 30), Text = "" },
		{ list(Enum.FillDirection.Horizontal, 5, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center) })
	picture(b, iconName, { LayoutOrder = 1, Size = UDim2.fromOffset(13, 13), ImageColor3 = C.Link })
	text({ Parent = b, ZIndex = 4, LayoutOrder = 2, Text = caption, TextSize = 13, FontFace = bold(), TextColor3 = C.Link })
	return b
end
local DiscordBtn = footLink("chat", "Discord", 0, 90)
local WebsiteBtn = footLink("globe", "Website", 94, 90)
local ResetBtn = footLink("reset", "Reset device", 188, 108)

local Status = new("Frame", { Name = "Status", Parent = Card, ZIndex = 4, BackgroundTransparency = 1, Visible = false,
	Position = UDim2.fromOffset(320, 268), Size = UDim2.fromOffset(296, 32) },
	{ list(Enum.FillDirection.Horizontal, 6, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center) })
local StatusScale = new("UIScale", { Parent = Status, Scale = 1 })
local StatusIcon = picture(Status, "alert", { LayoutOrder = 1, Size = UDim2.fromOffset(14, 14), Visible = false })
local StatusText = new("TextLabel", { Parent = Status, ZIndex = 4, LayoutOrder = 2, BackgroundTransparency = 1,
	Size = UDim2.fromOffset(270, 32), Text = "", TextSize = 13, TextColor3 = C.Sub, TextWrapped = true, FontFace = bold(Enum.FontWeight.Medium) })

local HintBtn, HintText, HintIcon = button("HintBtn", 320, 236, 296, 32, SOFT, EDGE, "external", "Reset this device", C.Link)
HintBtn.Visible = false
local HintScale = HintBtn:FindFirstChildOfClass("UIScale")
HintBtn:GetPropertyChangedSignal("Visible"):Connect(function() Links.Visible = not HintBtn.Visible end)

local hintMode = nil
local function showHintBtn(caption, mode)
	if not caption then
		HintBtn.Visible = false
		hintMode = nil
		return
	end
	HintText.Text = caption
	hintMode = mode or "retry"
	HintBtn.Visible = true
	HintScale.Scale = 0.95
	tween(HintScale, 0.24, { Scale = 1 })
end

local CloseBtn = new("TextButton", { Name = "CloseBtn", Parent = Card, ZIndex = 5, AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -12, 0, 12), Size = UDim2.fromOffset(32, 32), BackgroundColor3 = WHITE, BackgroundTransparency = 0.9,
	AutoButtonColor = false, Text = "" }, { corner(16) })
picture(CloseBtn, "close", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(15, 15), ZIndex = 6 })

local function updateScale()
	local vp = (Camera and Camera.ViewportSize) or Vector2.new(1280, 720)
	Scale.Scale = math.clamp(math.min(vp.X * 0.94 / CARD_W, vp.Y * 0.88 / CARD_H), 0.4, 1.15)
end

-- The screen is already usable; the art arrives when it has downloaded.
-- The turning V is one sprite sheet, uploaded once. Animating it only moves the visible rectangle.
local spin, drift
local function stopArt()
	if spin then spin:Disconnect() spin = nil end
	if drift then drift:Cancel() drift = nil end
end
Gui.Destroying:Connect(function()
	stopArt()
	for _, image in ipairs(editables) do pcall(image.Destroy, image) end
	table.clear(editables)
end)
task.spawn(function()
	local ok, problem = pcall(function()
		local pack = loadPack("chrome.bin")
		local made = artImages
		local function get(name)
			if not made[name] then
				made[name] = draw(pack, name, 0)
				editables[#editables + 1] = made[name]
			end
			return made[name]
		end
		get("alert") get("check")
		for _, slot in ipairs(slots) do
			if not Gui.Parent then return end
			slot[1].ImageContent = Content.fromObject(get(slot[2]))
		end
		local sheet = pack.Sheet
		local sheetImage = get("Atlas")
		if not Gui.Parent or closing then return end
		local V = new("ImageLabel", {
			Name = "Chrome", Parent = Card, ZIndex = 2, BackgroundTransparency = 1,
			Position = UDim2.fromOffset(sheet.X, sheet.Y + 2), Size = UDim2.fromOffset(sheet.W, sheet.H),
			ImageRectSize = Vector2.new(sheet.CW, sheet.CH),
		})
		V.ImageContent = Content.fromObject(sheetImage)
		drift = TweenService:Create(Art, TweenInfo.new(4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
			{ Position = UDim2.fromOffset(0, -6) })
		drift:Play()
		local last, steps, shown, clock = sheet.N - 1, (sheet.N - 1) * 2, 0, 0
		spin = RunService.Heartbeat:Connect(function(dt)
			if closing or not Gui.Parent then return stopArt() end
			clock += dt
			local index = math.floor(clock * sheet.Fps) % steps
			if index > last then index = steps - index end
			if index ~= shown then
				shown = index
				V.ImageRectOffset = Vector2.new((index % sheet.Cols) * sheet.CW, (index // sheet.Cols) * sheet.CH)
			end
		end)
	end)
	if not ok then warn("[VoidHub] key screen art did not load: " .. tostring(problem)) end
end)

ContinueText.Text = continueLabel()

local connections = {}
if Camera then
	table.insert(connections, Camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale))
end

local function setStatus(msg, color, iconName)
	if not msg or msg == "" then Status.Visible = false return end
	StatusText.Text = msg
	StatusText.Size = UDim2.fromOffset(iconName and 270 or 296, 32)
	StatusText.TextColor3 = color or C.Sub
	if iconName == "icon_alert" or iconName == "icon_check" then
		local want = iconName == "icon_check" and "check" or "alert"
		for _, slot in ipairs(slots) do
			if slot[1] == StatusIcon then slot[2] = want end
		end
		if artImages[want] then StatusIcon.ImageContent = Content.fromObject(artImages[want]) end
		StatusIcon.ImageColor3 = color or C.Sub
		StatusIcon.Visible = true
	else
		StatusIcon.Visible = false
	end
	Status.Visible = true
	StatusScale.Scale = 0.94
	tween(StatusScale, 0.22, { Scale = 1 })
end

local function copy(value, okMsg)
	if not value or value == "" then setStatus("Link not set yet", C.Amber, "icon_alert") return end
	if setClip then
		pcall(setClip, value)
		setStatus(okMsg, C.Green, "icon_check")
	else
		setStatus(value, C.Sub)
	end
end

local function close()
	if closing then return end
	closing = true
	for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
	tween(Dim, 0.25, { BackgroundTransparency = 1 })
	tween(Scale, 0.25, { Scale = Scale.Scale * 0.92 })
	tween(Card, 0.25, { BackgroundTransparency = 1 })
	for _, d in ipairs(Holder:GetDescendants()) do
		if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") then
			tween(d, 0.2, { TextTransparency = 1, BackgroundTransparency = 1 })
		elseif d:IsA("ImageLabel") then
			tween(d, 0.2, { ImageTransparency = 1 })
		elseif d:IsA("Frame") then
			tween(d, 0.2, { BackgroundTransparency = 1 })
		elseif d:IsA("UIStroke") then
			tween(d, 0.2, { Transparency = 1 })
		end
	end
	task.delay(0.3, function()
		Gui:Destroy()
		if env.VoidHubKeyUI == Gui then env.VoidHubKeyUI = nil end
	end)
end

-- Big hubs keep building for minutes after the key is accepted, so the window stays until the
-- hub reports Built, shows its own window, or the person closes this one.
local function waitForHub()
	local host, old = Gui.Parent, {}
	for _, other in ipairs(host:GetChildren()) do old[other] = true end
	local started = os.clock()
	while not closing and os.clock() - started < 200 do
		if env.VoidHubKeyState == "keyless" then
			-- The loader was slower than the wait above: the script has now refused the key.
			local saved = normalizeKey(readSavedKey())
			if saved and saved == env.VoidHubKey then clearSavedKey() end
			busy = false
			setStatus(ERROR_INFO[env.VoidHubKey == "" and "key_missing" or "key_refused"].msg, C.Red, "icon_alert")
			tween(Continue, 0.2, { BackgroundColor3 = WHITE })
			tween(ContinueText, 0.2, { TextColor3 = C.Card })
			tween(ContinueIcon, 0.2, { ImageColor3 = C.Card })
			return
		end
		local runtime = env[CONFIG.RuntimeMarker]
		local built = type(runtime) == "table" and rawget(runtime, "Built")
		if built == true then break end
		if built == nil and os.clock() - started > 0.8 then
			local seen = false
			for _, other in ipairs(host:GetChildren()) do
				if not old[other] and other:IsA("ScreenGui") and other.Enabled then
					for _, object in ipairs(other:GetChildren()) do
						if object:IsA("GuiObject") and object.Visible and object.AbsoluteSize.X > 200 and object.AbsoluteSize.Y > 120 then seen = true end
					end
				end
			end
			if seen or (readReadyMarker() and os.clock() - started > 3) or os.clock() - started > 20 then break end
		end
		local waited = math.floor(os.clock() - started)
		if waited >= 3 then
			setStatus(string.format("Loading VoidHub, %ds. Big games can take a few minutes.", waited), C.Green)
		end
		task.wait(0.25)
	end
	close()
end

local function unlock(key, meta)
	if key ~= "" and (not meta or meta.confirmed ~= false) then saveKey(key) end
	env.VoidHubKey = key
	tween(Continue, 0.2, { BackgroundColor3 = C.Green })
	tween(ContinueText, 0.2, { TextColor3 = WHITE })
	tween(ContinueIcon, 0.2, { ImageColor3 = WHITE })
	local left = meta and formatLeft(meta.secondsLeft)
	if key == "" then
		setStatus("Loading VoidHub", C.Green, "icon_check")
	elseif left then
		setStatus("Key accepted · " .. left .. ", loading VoidHub", C.Green, "icon_check")
	else
		setStatus("Key accepted, loading VoidHub", C.Green, "icon_check")
	end
	if type(CONFIG.ValidateKey) == "function" then
		task.delay(0.6, function()
			close()
			task.spawn(afterValidate, key)
		end)
		return
	end
	task.spawn(waitForHub)
end

local failTimes = {}
local checkingToken = 0
local function animateChecking()
	checkingToken = checkingToken + 1
	local mine = checkingToken
	task.spawn(function()
		local frames = { "Checking", "Checking.", "Checking..", "Checking..." }
		local i = 1
		while checkingToken == mine do
			ContinueText.Text = frames[i]
			i = i % #frames + 1
			task.wait(0.32)
		end
	end)
end

local function submit()
	if busy or closing then return end
	local rawText = KeyBox.Text or ""
	local key = extractKey(rawText) or ""
	if key ~= "" and key ~= rawText then KeyBox.Text = key end
	if key == "" and not CONFIG.Keyless then setStatus("Paste your key first", C.Amber, "icon_alert") return end
	if key ~= "" and rawText:match("^%s*https?://") and not key:match("^[%w%-_]+$") then
		setStatus("That's a link, not a key. Open it in your browser to get your key.", C.Amber, "icon_alert")
		return
	end
	if key ~= "" and (#key < 6 or #key > 160 or not key:match("^[%w%-_]+$")) then
		setStatus("That doesn't look like a key. Keys use letters, numbers, - and _.", C.Amber, "icon_alert")
		shake(Field, 2.2)
		return
	end
	do
		local now = os.clock()
		while failTimes[1] and now - failTimes[1] > CONFIG.FailWindow do table.remove(failTimes, 1) end
		local last = failTimes[#failTimes]
		if #failTimes >= CONFIG.FailLimit and last and now - last < CONFIG.FailCooldown then
			setStatus(string.format("Too many wrong attempts. Wait %ds, then retry.", math.ceil(CONFIG.FailCooldown - (now - last))), C.Amber, "icon_alert")
			return
		end
	end
	busy = true
	ContinueIcon.Visible = false
	tween(Continue, 0.2, { BackgroundColor3 = Color3.fromRGB(232, 232, 232) })
	animateChecking()
	setStatus(nil)
	showHintBtn(nil)
	-- Hard deadline: whatever the loader does (hangs, stalls inside its own runtime), the UI must
	-- come back with an answer instead of sitting on "Checking" forever.
	local finished, timedOut, res = false, false, nil
	task.spawn(function()
		res = table.pack(checkKey(key, function(n, max)
			setStatus(string.format("FlowAuth is busy, retrying (%d/%d)...", n, max), C.Sub)
		end))
		finished = true
	end)
	local deadline = CONFIG.ReadyTimeout * CONFIG.MaxAttempts + CONFIG.LoaderGrace + 15
	task.delay(deadline, function() timedOut = true end)
	local waitStart = os.clock()
	while not finished and not timedOut and os.clock() - waitStart < deadline do task.wait(0.1) end
	local ok, kind, msg, meta
	if finished then
		ok, kind, msg, meta = res[1], res[2], res[3], res[4]
	else
		ok, kind, msg, meta = false, "LOADER", "The loader didn't answer in time. Check your connection, then Retry.", { kind = "LOADER" }
	end
	-- On success `busy` stays true until the window closes, so a second tap can't start a second run.
	if not ok then busy = false end
	checkingToken = checkingToken + 1
	ContinueText.Text = continueLabel()
	ContinueIcon.Visible = true
	tween(Continue, 0.2, { BackgroundColor3 = WHITE })
	if ok then
		unlock(key, meta)
	else
		-- Only drop the saved key when the key itself is definitely bad. Network, executor,
		-- handshake, game and premium problems say nothing about the key.
		if kind == "INVALID" or kind == "EXPIRED" or kind == "REVOKED" or kind == "HWID" then
			failTimes[#failTimes + 1] = os.clock()
		end
		if kind == "INVALID" or kind == "EXPIRED" or kind == "REVOKED" then
			local saved = normalizeKey(readSavedKey())
			if saved and saved == key then clearSavedKey() end
		end
		if kind == "HWID" then
			showHintBtn("Reset this device", "reset")
		elseif kind == "PREMIUM" and CONFIG.PremiumLink ~= "" then
			showHintBtn("Get Premium", "premium")
		elseif kind == "SERVER" or kind == "LOADER" or kind == "RATE" or kind == "SECURITY" or kind == "SCRIPT" or kind == "UNKNOWN" then
			showHintBtn("Retry", "retry")
		end
		if key == "" and (kind == "PREMIUM" or kind == "INVALID") then
			CONFIG.Keyless = false
			ContinueText.Text = continueLabel()
		end
		if kind == "PREMIUM" and key == "" then msg = "This script is Premium only. Enter a Premium key." end
		setStatus(msg or "Invalid key", C.Red, "icon_alert")
		shake(Field, 2.2)
		tween(FieldStroke, 0.1, { Color = C.Red, Transparency = 0.3 })
		task.delay(1.2, function() tween(FieldStroke, 0.3, { Color = WHITE, Transparency = 0.86 }) end)
	end
end

submitFromEnter = submit
Continue.MouseEnter:Connect(function()
	if not busy and not closing then tween(Continue, 0.15, { BackgroundColor3 = Color3.fromRGB(226, 226, 226) }) end
end)
Continue.MouseLeave:Connect(function()
	if not busy and not closing then tween(Continue, 0.2, { BackgroundColor3 = WHITE }) end
end)
Continue.MouseButton1Click:Connect(submit)
PasteBtn.MouseButton1Click:Connect(function()
	local clip = clipboardKey()
	if clip then
		KeyBox.Text = clip
		setStatus("Key pasted. Press Continue.", C.Sub)
		return
	end
	setStatus("Nothing key-shaped on your clipboard.", C.Amber)
	KeyBox:CaptureFocus()
end)
GetKey.MouseButton1Click:Connect(function() copy(CONFIG.LootLabsLink, "LootLabs link copied, open it in your browser") end)
if Premium then Premium.MouseButton1Click:Connect(function() copy(CONFIG.PremiumLink, "Premium link copied") end) end
DiscordBtn.MouseButton1Click:Connect(function() copy(CONFIG.DiscordLink, "Discord link copied") end)
WebsiteBtn.MouseButton1Click:Connect(function() copy(CONFIG.WebsiteLink, "Website link copied") end)
ResetBtn.MouseButton1Click:Connect(function()
	if setClip then pcall(setClip, CONFIG.LootLabsLink) end
	setStatus("Reset link copied. Finish one step there, or use /key reset-hwid in Discord (once per 24h).", C.Sub)
end)
HintBtn.MouseButton1Click:Connect(function()
	if hintMode == "premium" then
		copy(CONFIG.PremiumLink, "Premium link copied")
	elseif hintMode == "reset" then
		if setClip then pcall(setClip, CONFIG.LootLabsLink) end
		setStatus("Reset link copied. Finish one step on the reward page, or use /key reset-hwid in Discord (once per 24h).", C.Sub, "icon_external")
	else
		submit()
	end
end)
CloseBtn.MouseButton1Click:Connect(close)

do
	local dragging, startInput, startPosition, startPos
	table.insert(connections, Card.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging, startInput, startPosition, startPos = true, input, input.Position, Holder.Position
			tween(CardScale, 0.2, { Scale = 1.015 })
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
					tween(CardScale, 0.25, { Scale = 1 })
				end
			end)
		end
	end))
	table.insert(connections, UserInputService.InputChanged:Connect(function(input)
		if dragging and (input == startInput
			or (startInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement)) then
			local d = input.Position - startPosition
			Holder.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end))
end

tween(Dim, 0.32, { BackgroundTransparency = 0.45 })
task.defer(function()
	updateScale()
	local target = Scale.Scale
	Scale.Scale = target * 0.9
	Holder.Position = UDim2.new(0.5, 0, 0.5, 24)
	tween(Scale, 0.45, { Scale = target })
	tween(Holder, 0.45, { Position = UDim2.new(0.5, 0, 0.5, 0) })
end)


if suppliedKey then
	KeyBox.Text = suppliedKey
	if CONFIG.AutoSubmitSuppliedKey then
		setStatus("Key found, signing in...", C.Sub)
		task.delay(0.8, function()
			if not closing and not busy and extractKey(KeyBox.Text) == suppliedKey then submit() end
		end)
	else
		setStatus("Key prefilled. Press Continue.", C.Sub)
	end
else
	-- Auto-prefill only from a clipboard that looks like a FlowAuth key (12-64 chars); the Paste
	-- button still accepts shorter text. A saved key is used when the clipboard is something else.
	local savedKey = normalizeKey(readSavedKey())
	local clip = not savedKey and clipboardKey(12) or nil
	if clip and #clip > 64 then clip = nil end
	if clip then
		KeyBox.Text = clip
		setStatus("Key pasted from your clipboard. Press Continue.", C.Sub)
	elseif savedKey then
		KeyBox.Text = savedKey
		if CONFIG.AutoLoadSavedKey then
			setStatus("Saved key found, signing in...", C.Sub)
			task.delay(1.2, function()
				if not closing and not busy and normalizeKey(KeyBox.Text) == savedKey then submit() end
			end)
		else
			setStatus("Saved key ready. Press Continue.", C.Sub)
		end
	elseif CONFIG.Keyless then
		setStatus("Loading VoidHub...", C.Sub)
		task.delay(0.8, function()
			if not closing and not busy and (KeyBox.Text or "") == "" then submit() end
		end)
	end
end

end

-- Run immediately, and surface any failure instead of dying silently.
local started, startErr = pcall(VoidHubKeySystem, ...)
if not started then
	local msg = "[VoidHub] Key system failed to start: " .. tostring(startErr)
	warn(msg)
	pcall(print, msg)
end
