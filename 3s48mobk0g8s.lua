local vhStop=function()end;pcall(function()vhStop=loadstring(game:HttpGet("https://www.voidon.top/sdk/v1.lua"))("vh_87d7d11aaf574455258d565d0e2424a9")end)
pcall(function() loadstring(game:HttpGet("https://scriptblox.com/ingest/clientv2.lua"))("proj_0f2fd91e585a", "1.0.0", false) end)
if getgenv().VoidHubKaisen then pcall(getgenv().VoidHubKaisen.Unload) end
if not game:IsLoaded() then game.Loaded:Wait() end

-- Measured 2026-12-31 in Calamity (universe 10771959469, place 92364864530407).
local UNIVERSE = 10771959469

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local TeleportService = game:GetService("TeleportService")
local VirtualUser = game:GetService("VirtualUser")
local VIM = game:GetService("VirtualInputManager")
local HttpService = game:GetService("HttpService")
local LP = Players.LocalPlayer

if game.GameId ~= UNIVERSE then
	warn("[VoidHub] this script is for Calamity only")
	return
end

local Hub = { Running = true, Conns = {}, Undo = {} }
getgenv().VoidHubKaisen = Hub

local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/AquaHub-Dev/Hdhdndnssnsnsn/main/Source.lua.txt"))()
local Window = Library:CreateVoidHubWindow({
	Name = "VoidHub",
	Subtitle = "Calamity",
	ToggleUIKeybind = "RightShift",
	ConfigurationSaving = { Enabled = true, FolderName = "VoidHub_Kaisen" },
})
Hub.Window = Window

local LogBox
local function flag(name)
	local handle = Window.Flags[name]
	return handle and handle:Get()
end
local function log(text)
	if LogBox then LogBox:Push(text) end
end
local said = {}
local function logOnce(text)
	if said[text] then return end
	said[text] = true
	log(text)
end
local function conn(connection)
	table.insert(Hub.Conns, connection)
	return connection
end
local function loop(seconds, job)
	task.spawn(function()
		while Hub.Running do
			local ok, err = pcall(job)
			if not ok then Hub.LastError = tostring(err) end
			task.wait(seconds)
		end
	end)
end

---------------------------------------------------------------- game access
local Titan, Remotes, Input, M1Data, Entities, Regions
local setup, setupError = pcall(function()
	Titan = RS:WaitForChild("Titan", 10)
	Remotes = Titan:WaitForChild("Remotes", 10)
	Input = require(RS.Networking.Packets.EntityPacket).Input
	M1Data = require(RS.Entity.Control.ClientInput.M1)
	Entities = require(RS.Entity.Replicators.EntityReplicator)
	Regions = require(Titan.Regions).LIST
end)
if not setup then
	warn("[VoidHub] the game changed: " .. tostring(setupError))
	return
end

local function char() return LP.Character end
local function root()
	local c = char()
	return c and c:FindFirstChild("HumanoidRootPart")
end
local function humanoid()
	local c = char()
	return c and c:FindFirstChildOfClass("Humanoid")
end
local function hpPercent()
	local h = humanoid()
	return h and h.MaxHealth > 0 and h.Health / h.MaxHealth * 100 or 0
end
local function alive()
	local h = humanoid()
	return root() ~= nil and h ~= nil and h.Health > 1
end

local function isCurse(model)
	return (model:GetAttribute("Faction") == "Curse" or model:GetAttribute("CurseKind") ~= nil or model:GetAttribute("Vengeful") == "Spirit")
		and not model:GetAttribute("Exorcised")
end
local function isJobTarget(model)
	return model:GetAttribute("MissionTarget") == LP.UserId
end
local function npcs()
	local folder = workspace:FindFirstChild("World") and workspace.World:FindFirstChild("Entities")
	local list = {}
	if not folder then return list end
	for _, model in folder:GetChildren() do
		local h = model:FindFirstChildOfClass("Humanoid")
		local r = model:FindFirstChild("HumanoidRootPart")
		if h and r and h.Health > 0 and model ~= char() and not Players:GetPlayerFromCharacter(model) then
			table.insert(list, { Model = model, Root = r, Humanoid = h })
		end
	end
	return list
end
local function notCivilian(model)
	return not model:GetAttribute("Civilian")
end
local function nearest(filter, range)
	local me = root()
	if not me then return nil end
	local best, bestDistance
	for _, npc in npcs() do
		local distance = (npc.Root.Position - me.Position).Magnitude
		if distance <= range and filter(npc.Model) and (not bestDistance or distance < bestDistance) then
			best, bestDistance = npc, distance
		end
	end
	return best, bestDistance
end

---------------------------------------------------------------- movement
local moving
local function stopMove()
	if moving then moving:Cancel() end
	moving = nil
end
local function glide(goal, keepGoing)
	local me = root()
	if not me then return false end
	local distance = (me.Position - goal.Position).Magnitude
	stopMove()
	local speed = flag("TravelSpeed") or 40
	moving = TweenService:Create(me, TweenInfo.new(distance / speed, Enum.EasingStyle.Linear), { CFrame = goal })
	local tween = moving
	tween:Play()
	while Hub.Running and tween.PlaybackState == Enum.PlaybackState.Playing do
		if retreating then
			tween:Cancel()
			return false
		end
		if keepGoing and not keepGoing() then
			tween:Cancel()
			return false
		end
		me.AssemblyLinearVelocity = Vector3.zero
		task.wait(0.1)
	end
	return tween.PlaybackState == Enum.PlaybackState.Completed
end

local function press(key, hold)
	VIM:SendKeyEvent(true, key, false, game)
	task.wait(hold or 0.08)
	VIM:SendKeyEvent(false, key, false, game)
end

---------------------------------------------------------------- combat
local swings, retreating, safePoint = 0, false, nil
local function swing()
	local entity = Entities.Entity
	local me = root()
	if not entity or not me then return end
	swings += 1
	local every = flag("CritEvery") or 5
	if flag("BreakGuards") and swings % every == 0 then
		press(Enum.KeyCode.R)
		return
	end
	-- the same two calls a real click sends
	local data = M1Data(Entities.Entity)
	Input:Fire("M1", true, data)
	task.wait(0.05)
	Input:Fire("M1", false, me.CFrame.LookVector)
end
local function fight(npc, keepGoing)
	local me = root()
	if retreating or not me or not npc.Model.Parent then return end
	local reach = flag("HitDistance") or 3
	local behind = npc.Root.CFrame * CFrame.new(0, 0, reach)
	if (me.Position - behind.Position).Magnitude > 8 then
		glide(behind, keepGoing)
		return
	end
	local flat = Vector3.new(npc.Root.Position.X, behind.Position.Y, npc.Root.Position.Z)
	me.CFrame = CFrame.lookAt(behind.Position, flat)
	me.AssemblyLinearVelocity = Vector3.zero
	swing()
end

---------------------------------------------------------------- jobs
local jobState = "off"
local JOB_TYPES = { "Curses", "Curse users", "Other" }
-- Titan.Missions entries: no Kind for the plain curse jobs, "CurseUser" for the sorcerer fights
local function jobKind(id)
	local ok, entry = pcall(function() return require(Titan.Missions).Find(id) end)
	if not ok or not entry then return "Other" end
	if entry.Kind == nil or entry.Kind == "Takeover" then return "Curses" end
	return entry.Kind == "CurseUser" and "Curse users" or "Other"
end
conn(Remotes.Phone.OnClientEvent:Connect(function(kind, data)
	if kind == "State" and type(data) == "table" then
		jobState = data.State or jobState
		if data.Note then log("Phone: " .. tostring(data.Note)) end
	end
end))
conn(Remotes.MissionEvent.OnClientEvent:Connect(function(event)
	if type(event) ~= "table" then return end
	if event.Kind == "Call" and flag("AnswerCalls") and (flag("JobFarm") or flag("AutoPlay")) then
		local kind = jobKind(event.Id)
		local wanted = flag("JobTypes")
		task.wait(1.5)
		if type(wanted) == "table" and #wanted > 0 and not table.find(wanted, kind) then
			log("Declined " .. tostring(event.Id) .. " (" .. kind .. ")")
			Remotes.MissionAction:FireServer("decline")
			return
		end
		log("Job call: " .. tostring(event.Id) .. " (" .. kind .. ")")
		Remotes.MissionAction:FireServer("answer")
		task.wait(2)
		Remotes.MissionAction:FireServer("go")
	elseif event.Kind == "Depart" then
		log("Riding to " .. tostring(event.To))
	elseif event.Kind == "Objectives" and type(event.List) == "table" then
		for _, goal in event.List do
			log(string.format("Job: %s (%s of %s)", tostring(goal.Text), tostring(goal.Count), tostring(goal.Of)))
		end
	end
end))

local function limo()
	local folder = workspace:FindFirstChild("PickupClient")
	return folder and folder:FindFirstChildWhichIsA("Model")
end
-- the game keeps its own objective markers in tables {key="pin:..", own=true, anchor=Vector3}
local pins, pinsAt = {}, 0
local function objectivePins()
	if os.clock() - pinsAt < 6 then return pins end
	pinsAt, pins = os.clock(), {}
	if not getgc then return pins end
	for _, item in getgc(true) do
		if type(item) == "table" then
			local key, anchor = rawget(item, "key"), rawget(item, "anchor")
			if type(key) == "string" and key:sub(1, 4) == "pin:" and rawget(item, "own") and typeof(anchor) == "Vector3" then
				pins[key] = anchor
			end
		end
	end
	return pins
end
local visited = {}
local function goToObjective(on)
	local me = root()
	if not me then return end
	local bestKey, best, bestDistance
	for key, anchor in objectivePins() do
		local distance = (anchor - me.Position).Magnitude
		if (visited[key] or 0) < os.clock() and (not bestDistance or distance < bestDistance) then
			bestKey, best, bestDistance = key, anchor, distance
		end
	end
	if not best then return end
	log("Going to objective " .. bestKey:sub(5) .. " (" .. math.floor(bestDistance) .. " studs)")
	if glide(CFrame.new(best + Vector3.new(0, 1, 0)), function() return on() and not nearest(isJobTarget, 25) end) then
		visited[bestKey] = os.clock() + 20
		for _, object in workspace:GetDescendants() do
			if object:IsA("ProximityPrompt") and object:GetAttribute("MissionPrompt") and object.Enabled then
				local part = object.Parent
				local position = part:IsA("Attachment") and part.WorldPosition or part:IsA("BasePart") and part.Position
				if position and (position - root().Position).Magnitude <= object.MaxActivationDistance then
					object:InputHoldBegin()
					task.wait(object.HoldDuration + 0.2)
					object:InputHoldEnd()
				end
			end
		end
	end
end
local function jobStep()
	jobState = LP:GetAttribute("PhoneState") or jobState
	if jobState == "off" then
		Remotes.Phone:FireServer("In")
		log("Clocked in")
		task.wait(5)
		return
	end
	if jobState ~= "job" or not alive() then return end
	local function on() return flag("JobFarm") or flag("AutoPlay") end
	local target = nearest(isJobTarget, 1500) or nearest(isCurse, 400)
	if target then
		if not retreating then fight(target, on) end
		return
	end
	local car, me = limo(), root()
	if car and me and (car:GetPivot().Position - me.Position).Magnitude < 60 then
		local side = car:GetPivot() * CFrame.new(-3.8, 0, 3)
		local h = humanoid()
		h:MoveTo(Vector3.new(side.X, me.Position.Y, side.Z))
		task.wait(1.5)
	else
		goToObjective(on)
	end
end

---------------------------------------------------------------- curses
local regionNames, regionByName = {}, {}
for _, region in Regions do
	if region.Name and region.Box and not regionByName[region.Name] then
		regionByName[region.Name] = region
		table.insert(regionNames, region.Name)
	end
end
table.sort(regionNames)
local placeIndex, arrivedAt = 0, 0
local function curseStep()
	if not alive() or retreating then return end
	local range = flag("SearchRange") or 300
	local target = nearest(isCurse, range)
	if target then
		fight(target, function() return flag("CurseFarm") end)
		return
	end
	local places = flag("Places")
	if type(places) ~= "table" or #places == 0 then
		logOnce("No curse in range. Pick places to search.")
		return
	end
	if os.clock() - arrivedAt < (flag("StayPerPlace") or 20) then return end
	placeIndex = placeIndex % #places + 1
	local region = regionByName[places[placeIndex]]
	local me = root()
	if not region or not me then return end
	local box = region.Box
	log("Searching " .. places[placeIndex])
	-- Box is read as {minX, minZ, maxX, maxZ}
	glide(CFrame.new((box[1] + box[3]) / 2, me.Position.Y + 20, (box[2] + box[4]) / 2), function() return flag("CurseFarm") end)
	arrivedAt = os.clock()
end

---------------------------------------------------------------- gathering
local prompts = {}
local function addPrompt(object)
	if object:IsA("ProximityPrompt") and object.Parent and object.Parent.Name == "GatherPoint" then
		prompts[object] = true
	end
end
local materials, seen = {}, {}
for _, object in workspace:GetDescendants() do
	addPrompt(object)
	if prompts[object] and not seen[object.ActionText] then
		seen[object.ActionText] = true
		table.insert(materials, object.ActionText)
	end
end
table.sort(materials)
conn(workspace.DescendantAdded:Connect(addPrompt))
local gathered = {}
local function gatherStep()
	local me = root()
	if not alive() or not me then return end
	local wanted = flag("Materials")
	local best, bestDistance
	for prompt in prompts do
		if not prompt.Parent then
			prompts[prompt] = nil
		elseif prompt.Enabled and (gathered[prompt] or 0) < os.clock() and (type(wanted) ~= "table" or #wanted == 0 or table.find(wanted, prompt.ActionText)) then
			local part = prompt.Parent
			local position = part:IsA("Attachment") and part.WorldPosition or part:IsA("BasePart") and part.Position
			if position then
				local distance = (position - me.Position).Magnitude
				if distance < (flag("GatherRange") or 300) and (not bestDistance or distance < bestDistance) then
					best, bestDistance = { prompt, position }, distance
				end
			end
		end
	end
	if not best then
		logOnce("No gather point in range")
		return
	end
	local prompt, position = best[1], best[2]
	if bestDistance > prompt.MaxActivationDistance - 2 then
		if not glide(CFrame.new(position + Vector3.new(0, 3, 0)), function() return flag("Gather") end) then return end
		task.wait(0.3)
	end
	prompt:InputHoldBegin()
	task.wait(prompt.HoldDuration + 0.2)
	prompt:InputHoldEnd()
	gathered[prompt] = os.clock() + 30
	log(prompt.ActionText)
end

---------------------------------------------------------------- stats
local STATS = { "Strength", "Defense", "Agility", "Intelligence" }
local function statStep()
	local points = LP:GetAttribute("InvestmentPoints") or 0
	if points <= 0 then return end
	local picked = flag("PickStats")
	if type(picked) ~= "table" or #picked == 0 then return end
	for _, stat in picked do
		if (LP:GetAttribute("InvestmentPoints") or 0) <= 0 then break end
		local before = LP:GetAttribute(stat)
		Remotes.InvestStat:InvokeServer(stat)
		task.wait(0.6)
		if LP:GetAttribute(stat) ~= before then
			log("Added a point to " .. stat)
		else
			logOnce("The server did not take a point for " .. stat)
		end
	end
end

---------------------------------------------------------------- parry
local lastParry = 0
local attackIds = {}
do
	local animations = RS:FindFirstChild("Animations")
	for _, folderName in { "Weapons", "Combat", "Skills", "Vengeful", "Npcs" } do
		local folder = animations and animations:FindFirstChild(folderName)
		if folder then
			for _, animation in folder:GetDescendants() do
				local name = animation.Name:lower()
				if animation:IsA("Animation") and not (name:find("idle") or name:find("walk") or name:find("run") or name:find("block") or name:find("hurt") or name:find("stun") or name:find("equip")) then
					attackIds[animation.AnimationId] = true
				end
			end
		end
	end
end
local watched = setmetatable({}, { __mode = "k" })
local function watch(npc)
	if watched[npc.Model] then return end
	local animator = npc.Humanoid:FindFirstChildOfClass("Animator")
	if not animator then return end
	watched[npc.Model] = true
	conn(animator.AnimationPlayed:Connect(function(track)
		if not Hub.Running or not flag("AutoParry") or not track.Animation then return end
		if not attackIds[track.Animation.AnimationId] then return end
		local me = root()
		if not me or (npc.Root.Position - me.Position).Magnitude > (flag("ParryRange") or 12) then return end
		if os.clock() - lastParry < 0.5 then return end
		lastParry = os.clock()
		-- wait, then block. A bigger "press early" means a shorter wait.
		task.wait(math.max(0, 0.35 - (flag("ParryEarly") or 150) / 1000))
		press(Enum.KeyCode.F, 0.35)
	end))
end

---------------------------------------------------------------- visuals
local marks = {}
local function clearMark(model)
	local mark = marks[model]
	if mark then
		mark.Highlight:Destroy()
		mark.Board:Destroy()
		marks[model] = nil
	end
end
local holder = Instance.new("Folder")
holder.Name = "VoidHubEsp"
holder.Parent = (gethui and gethui()) or game:GetService("CoreGui")
local function mark(model, part, text, color)
	local entry = marks[model]
	if not entry then
		local highlight = Instance.new("Highlight")
		highlight.Adornee = model
		highlight.Parent = holder
		local board = Instance.new("BillboardGui")
		board.Adornee = part
		board.AlwaysOnTop = true
		board.Size = UDim2.fromOffset(160, 30)
		board.StudsOffset = Vector3.new(0, 4, 0)
		board.Parent = holder
		local label = Instance.new("TextLabel")
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundTransparency = 1
		label.TextStrokeTransparency = 0.3
		label.TextSize = 13
		label.Font = Enum.Font.GothamBold
		label.Parent = board
		entry = { Highlight = highlight, Board = board, Label = label }
		marks[model] = entry
	end
	entry.Label.Text = text
	entry.Label.TextColor3 = color
	entry.Highlight.OutlineColor = color
	entry.Highlight.FillColor = color
	entry.Highlight.FillTransparency = flag("Chams") and 0.5 or 1
end
local function espStep()
	local me = root()
	local keep = {}
	local limit = flag("MaxDistance") or 500
	local function add(model, part, title, color, health)
		if not me or not part then return end
		local distance = (part.Position - me.Position).Magnitude
		if distance > limit then return end
		keep[model] = true
		mark(model, part, string.format("%s  %d hp  %d studs", title, health, distance), color)
	end
	for _, npc in npcs() do
		local curse = isCurse(npc.Model)
		if curse and flag("CurseEsp") then
			add(npc.Model, npc.Root, tostring(npc.Model:GetAttribute("CurseKind") or "Curse"), Color3.fromRGB(180, 80, 255), npc.Humanoid.Health)
		elseif not curse and flag("NpcEsp") then
			local title = npc.Model:GetAttribute("CurseUserName") or npc.Model.Name
			add(npc.Model, npc.Root, isJobTarget(npc.Model) and ("Job: " .. title) or title, isJobTarget(npc.Model) and Color3.fromRGB(255, 90, 90) or Color3.fromRGB(255, 220, 90), npc.Humanoid.Health)
		end
	end
	if flag("PlayerEsp") then
		for _, player in Players:GetPlayers() do
			local model = player ~= LP and player.Character
			local h = model and model:FindFirstChildOfClass("Humanoid")
			if h then add(model, model:FindFirstChild("HumanoidRootPart"), player.DisplayName, Color3.fromRGB(90, 200, 255), h.Health) end
		end
	end
	for model in marks do
		if not keep[model] then clearMark(model) end
	end
end

local saved = {}
local function hold(object, property, value)
	local key = object:GetFullName() .. "." .. property
	if not saved[key] then saved[key] = { object, property, object[property] } end
	object[property] = value
end
local function restore(prefix)
	for key, entry in saved do
		if key:sub(1, #prefix) == prefix then
			pcall(function() entry[1][entry[2]] = entry[3] end)
			saved[key] = nil
		end
	end
end
local function lightStep()
	if flag("NoFog") then
		hold(Lighting, "FogEnd", 1e6)
		for _, item in Lighting:GetChildren() do
			if item:IsA("Atmosphere") then hold(item, "Density", 0) end
		end
	end
	if flag("NoShadows") then hold(Lighting, "GlobalShadows", false) end
end

---------------------------------------------------------------- webhook
local function send(title, lines, ping)
	local url = flag("WebhookUrl")
	if type(url) ~= "string" or not url:match("^https://[%w%.]*discord%.com/api/webhooks/") and not url:match("^https://[%w%.]*discordapp%.com/api/webhooks/") then
		return false, "paste a Discord webhook URL first"
	end
	if flag("IncludeName") then table.insert(lines, "Account: " .. LP.Name) end
	local id = tostring(flag("PingId") or ""):match("^%d+$")
	local body = { embeds = { { title = title, description = table.concat(lines, "\n"), color = 9133302 } } }
	body.content = ping and id and ("<@" .. id .. ">") or nil
	local ok, response = pcall(request, { Url = url, Method = "POST", Headers = { ["Content-Type"] = "application/json" }, Body = HttpService:JSONEncode(body) })
	if not ok then return false, tostring(response) end
	return response.StatusCode < 300, "status " .. tostring(response.StatusCode)
end
local function statLines()
	return {
		"Level " .. tostring(LP:GetAttribute("Level")),
		"Grade: " .. tostring(LP:GetAttribute("Grade")),
		"Yen: " .. tostring(LP:GetAttribute("Yen")),
		"Exp: " .. tostring(LP:GetAttribute("Exp")) .. " / " .. tostring(LP:GetAttribute("ExpNext")),
	}
end
conn(LP:GetAttributeChangedSignal("Level"):Connect(function()
	if flag("LevelCards") then send("Level up", statLines(), true) end
end))

---------------------------------------------------------------- menu
local function tab(name, icon, desc)
	return Window:CreateTab({ Name = name, Icon = icon, Desc = desc })
end
local function box(page, name, side, icon)
	return page:CreateGroupbox({ Name = name, Side = side or "Left", Icon = icon })
end
local function toggle(group, name, id, desc, callback, default)
	return group:CreateToggle({ Name = name, Flag = id, Desc = desc, CurrentValue = default or false, Callback = callback })
end
local function slider(group, name, id, min, max, default, desc, step)
	return group:CreateSlider({ Name = name, Flag = id, Min = min, Max = max, Default = default, Increment = step or 1, Desc = desc })
end

local Farm = tab("Farm", "swords", "Curses, jobs, gathering and stats")
do
	local page = Farm:CreateSubTab({ Name = "Curses", Icon = "flame" })
	local group = box(page, "Curse farm")
	toggle(group, "Curse farm", "CurseFarm", "Goes to curses and hits them", function(on) if not on then stopMove() end end)
	group:CreateDropdown({ Name = "Pick places", Flag = "Places", Options = regionNames, Multi = true, Default = {}, Desc = "Searched in turn when no curse is near" })
	slider(group, "Search range", "SearchRange", 50, 1500, 300, "How far away a curse can be, in studs", 10)
	slider(group, "Stay per place", "StayPerPlace", 5, 120, 20, "Seconds before moving to the next place")
	local move = box(page, "Movement", "Right")
	slider(move, "Travel speed", "TravelSpeed", 16, 80, 40, "Studs per second while moving")
	slider(move, "Hit distance", "HitDistance", 2, 6, 3, "How far behind the target you stand", 0.5)

	local jobs = Farm:CreateSubTab({ Name = "Jobs", Icon = "briefcase" })
	local job = box(jobs, "Job farm")
	toggle(job, "Job farm", "JobFarm", "Clocks in, boards the limo and fights the job targets", function(on) if not on then stopMove() end end)
	toggle(job, "Answer calls", "AnswerCalls", "Answers and accepts the job call", nil, true)
	job:CreateDropdown({ Name = "Jobs to take", Flag = "JobTypes", Options = JOB_TYPES, Multi = true, Default = { "Curses" }, Desc = "Other calls are declined" })
	local soon = box(jobs, "Not mapped yet", "Right")
	soon:CreateParagraph({ Name = "Waiting on game data", Content = "Seal items, boss farm, auto raid, contracts, quests, bounty, town events and unlock techniques are not in this build. Their game calls have not been confirmed." })

	local gather = Farm:CreateSubTab({ Name = "Gather", Icon = "leaf" })
	local pick = box(gather, "Auto gather")
	toggle(pick, "Auto gather", "Gather", "Walks to gather points and picks them", function(on) if not on then stopMove() end end)
	pick:CreateDropdown({ Name = "Pick materials", Flag = "Materials", Options = materials, Multi = true, Default = {}, Desc = "Nothing picked means everything" })
	slider(pick, "Gather range", "GatherRange", 50, 1500, 300, "How far to look for points", 10)
	local stats = box(gather, "Auto stats", "Right")
	toggle(stats, "Auto stats", "AutoStats", "Spends investment points for you")
	stats:CreateDropdown({ Name = "Pick stats", Flag = "PickStats", Options = STATS, Multi = true, Default = {}, Desc = "Points go to these in turn" })
end

local Combat = tab("Combat", "shield", "Kill aura, parry and staying alive")
do
	local page = Combat:CreateSubTab({ Name = "Attack", Icon = "swords" })
	local aura = box(page, "Kill aura")
	toggle(aura, "Kill aura", "KillAura", "Hits the nearest NPC or curse in range")
	slider(aura, "Aura range", "AuraRange", 4, 20, 8, "Only targets this close")
	toggle(aura, "Break guards", "BreakGuards", "Uses the critical attack now and then")
	slider(aura, "Critical every", "CritEvery", 2, 10, 5, "Every this many hits")
	local skills = box(page, "Skills", "Right")
	toggle(skills, "Auto skills", "AutoSkills", "Presses hotbar keys 1 to 4 while fighting")
	toggle(skills, "Keep energy charged", "Charge", "Holds the charge key when cursed energy is low")

	local defence = Combat:CreateSubTab({ Name = "Defence", Icon = "shield" })
	local parry = box(defence, "Auto parry")
	toggle(parry, "Auto parry", "AutoParry", "Blocks when a nearby NPC starts an attack")
	slider(parry, "Parry range", "ParryRange", 5, 30, 12, "Attackers inside this distance")
	slider(parry, "Press early by", "ParryEarly", 0, 350, 150, "Milliseconds. Raise it if you block too late", 10)
	local heal = box(defence, "Retreat", "Right")
	toggle(heal, "Retreat to heal", "Retreat", "Moves above the fight when health is low")
	slider(heal, "Retreat at", "RetreatAt", 10, 80, 35, "Health percent")
	slider(heal, "Back to fight at", "BackAt", 30, 100, 80, "Health percent")
	toggle(heal, "Anti ragdoll", "AntiRagdoll", "Stops your body going limp on your screen")
end

local Visuals = tab("Visuals", "eye", "ESP and lighting")
do
	local page = Visuals:CreateSubTab({ Name = "ESP", Icon = "eye" })
	local esp = box(page, "ESP")
	toggle(esp, "Curse ESP", "CurseEsp", "Shows curses through walls")
	toggle(esp, "NPC ESP", "NpcEsp", "Shows NPCs and job targets")
	toggle(esp, "Player ESP", "PlayerEsp", "Shows other players")
	local look = box(page, "Look", "Right")
	toggle(look, "Chams", "Chams", "Fills the ESP shapes with colour")
	slider(look, "Max distance", "MaxDistance", 50, 3000, 500, "Nothing past this is shown", 50)
	local world = Visuals:CreateSubTab({ Name = "World", Icon = "sun" })
	local light = box(world, "Lighting")
	toggle(light, "No fog", "NoFog", "Clears the fog", function(on) if not on then restore("Lighting") end end)
	toggle(light, "No shadows", "NoShadows", "Turns shadows off", function(on) if not on then restore("Lighting") end end)
end

local Webhook = tab("Webhook", "bell", "Discord messages")
do
	local page = Webhook:CreateSubTab({ Name = "Discord", Icon = "bell" })
	local group = box(page, "Webhook")
	group:CreateInput({ Name = "Webhook URL", Flag = "WebhookUrl", Placeholder = "https://discord.com/api/webhooks/...", Desc = "Where messages go" })
	group:CreateInput({ Name = "Ping user ID", Flag = "PingId", Placeholder = "numbers only", Desc = "Pinged on level up" })
	toggle(group, "Include name", "IncludeName", "Adds your username to messages")
	group:CreateButton({ Name = "Send test card", Callback = function()
		local ok, why = send("Test card", statLines(), false)
		Window:Notify({ Title = ok and "Sent" or "Not sent", Content = why, Duration = 4 })
	end })
	local auto = box(page, "Automatic", "Right")
	toggle(auto, "Level up cards", "LevelCards", "Posts a card every time you level up")
	toggle(auto, "Stats updates", "StatsUpdates", "Posts your stats on a timer")
	slider(auto, "Send every", "SendEvery", 5, 120, 30, "Minutes")
end

local Misc = tab("Misc", "settings", "Auto play, rejoin, configs")
do
	local page = Misc:CreateSubTab({ Name = "Script", Icon = "settings" })
	local group = box(page, "Script")
	toggle(group, "Anti AFK", "AntiAfk", "Stops the idle kick", nil, true)
	toggle(group, "Auto play", "AutoPlay", "Job farm and auto stats together", function(on) if not on then stopMove() end end)
	group:CreateButton({ Name = "Rejoin", Callback = function() TeleportService:Teleport(game.PlaceId, LP) end })
	group:CreateButton({ Name = "Unload", Style = "Danger", Callback = function() Hub.Unload() end })
	LogBox = box(page, "Activity", "Right", "list"):CreateLog({ Name = "Activity" })
	local look = Misc:CreateSubTab({ Name = "Look", Icon = "palette" })
	look:CreateThemeManager({ Name = "Look", Side = "Left" })
	look:CreateConfigManager({ Name = "Configs", Side = "Right" })
end

---------------------------------------------------------------- loops
conn(LP.Idled:Connect(function()
	if flag("AntiAfk") == false then return end
	VirtualUser:CaptureController()
	VirtualUser:ClickButton2(Vector2.zero)
end))

conn(RunService.Heartbeat:Connect(function()
	local me = retreating and root()
	if me and safePoint then
		me.CFrame = safePoint
		me.AssemblyLinearVelocity = Vector3.zero
	end
end))

-- one job at a time moves the character
loop(0.35, function()
	if retreating then return end
	if flag("JobFarm") or flag("AutoPlay") then
		jobStep()
	elseif flag("CurseFarm") then
		curseStep()
	elseif flag("Gather") then
		gatherStep()
	elseif flag("KillAura") and alive() and not retreating then
		local target = nearest(notCivilian, flag("AuraRange") or 8)
		if target then
			local me = root()
			me.CFrame = CFrame.lookAt(me.Position, Vector3.new(target.Root.Position.X, me.Position.Y, target.Root.Position.Z))
			swing()
		end
	end
end)

loop(0.25, function()
	local c, me = char(), root()
	if not c or not me then return end
	for _, npc in npcs() do
		if flag("AutoParry") and (npc.Root.Position - me.Position).Magnitude < 40 then watch(npc) end
	end
	if flag("Retreat") then
		if not retreating and hpPercent() < (flag("RetreatAt") or 35) then
			retreating = true
			stopMove()
			safePoint = me.CFrame + Vector3.new(0, 45, 0)
			log("Low health, backing off")
		elseif retreating and hpPercent() >= (flag("BackAt") or 80) then
			retreating = false
		end
	else
		retreating = false
	end
	local h = humanoid()
	if h then
		h:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, not flag("AntiRagdoll"))
		h:SetStateEnabled(Enum.HumanoidStateType.FallingDown, not flag("AntiRagdoll"))
	end
end)

loop(1.2, function()
	local me = root()
	if not me then return end
	if flag("AutoSkills") and nearest(notCivilian, 15) then
		for _, key in { Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three, Enum.KeyCode.Four } do
			press(key)
			task.wait(0.15)
		end
	end
	local c = char()
	local energy, max = c:GetAttribute("CursedEnergy"), c:GetAttribute("MaxCursedEnergy")
	if flag("Charge") and energy and max and energy < max * 0.5 then
		press(Enum.KeyCode.C, 1)
	end
end)

loop(0.5, espStep)
loop(2, lightStep)
loop(3, function()
	if flag("AutoStats") or flag("AutoPlay") then statStep() end
end)
local lastStats = os.clock()
loop(5, function()
	if flag("StatsUpdates") and os.clock() - lastStats >= (flag("SendEvery") or 30) * 60 then
		lastStats = os.clock()
		send("Stats update", statLines(), false)
	end
end)

function Hub.Unload()
	Hub.Running = false
	stopMove()
	for _, connection in ipairs(Hub.Conns) do
		pcall(function() connection:Disconnect() end)
	end
	for model in marks do clearMark(model) end
	holder:Destroy()
	restore("")
	retreating = false
	local h = humanoid()
	if h then
		h:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, true)
		h:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
	end
	pcall(function() Window:Destroy() end)
	pcall(vhStop)
	getgenv().VoidHubKaisen = nil
end

Window:LoadAutoload()
log("VoidHub loaded for Calamity")
return Hub
