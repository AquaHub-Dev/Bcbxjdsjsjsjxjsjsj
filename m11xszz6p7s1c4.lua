-- Vanta Hub key screen. The screen is Key.lua from the Vanta repo; this file connects it to FlowAuth.
-- The protected script starts with gate.lua: it reports the key tier and, when this screen asks, stops a keyless run.
-- Loading the script without this screen stays keyless.
local CONFIG = {
	-- FlowAuth project 15531 "Vanta Hub", Blox Fruits script 22652. Read 2027-01-02.
	Loader = "https://flowauth.net/v1/loaders/7cc34ea11d5e33c0cc2babf2a5e1a7d0.lua",
	GetKey = "https://flowauth.net/reward/f358fefac2bbdc51c42f2208643eb7b2", -- needs reward checkpoints in the project
	Discord = "https://discord.gg/YRvdhnKfpA",
	Premium = nil, -- link not given yet; the button stays hidden
	Screen = "https://raw.githubusercontent.com/AquaHub-Dev/Hdhdejsbsbsn/main/Key.lua",
}

local env = getgenv()
local KeyUI = loadstring(game:HttpGet(CONFIG.Screen))()

KeyUI:Open({
	Name = "Vanta Hub",
	FolderName = "VantaHub",
	GetKey = CONFIG.GetKey,
	Discord = CONFIG.Discord,
	Premium = CONFIG.Premium,
	SaveKey = true,
	CheckTimeout = 75, -- a check measured 27 to 45 s on Delta Android, 2027-01-02

	-- Runs the protected script with the key. Its gate answers with the tier FlowAuth gave the key.
	Check = function(key)
		env.VantaKeyState, env.script_key, env.VantaRequireKey = nil, key, true
		local failed
		task.spawn(function()
			local ok, problem = pcall(function() loadstring(game:HttpGet(CONFIG.Loader))(key) end)
			if not ok then failed = tostring(problem) end
		end)
		local started = os.clock()
		while env.VantaKeyState == nil and not failed and os.clock() - started < 72 do task.wait(0.1) end
		env.script_key = nil
		local state = env.VantaKeyState
		if state == "keyless" then env.VantaRequireKey = nil return false, "That key didn't work." end
		if state then env.VantaRequireKey = nil return true end
		if failed and failed:find("invalid_key", 1, true) then return false, "That key didn't work." end
		-- No answer says nothing about the key, so it is an error and the saved key is kept.
		error(failed or "FlowAuth did not answer", 0)
	end,

	-- The script is already starting. Keep the loading ring up while it builds its window.
	OnSuccess = function()
		local started = os.clock()
		while os.clock() - started < 15 do
			local runtime = env.VantaHubRuntime
			if type(runtime) == "table" and runtime.Built then break end
			task.wait(0.25)
		end
	end,
})
