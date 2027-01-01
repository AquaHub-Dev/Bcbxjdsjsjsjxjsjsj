--[[ Auto Dodge | Blox Fruits | measured 2027-01-01, place 85211729168715
Measured on Monkey NPCs: attack animations run at Action priority and the damage lands 0.11-0.26 s later.
Players, bosses, fruit skills and projectiles were NOT measured. ]]
local env = getgenv()
if env.VHDodge then pcall(env.VHDodge.Unload) end
if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local lp = Players.LocalPlayer

local Config = {
	Game = "Blox Fruits", Measured = "2027-01-01", Place = 85211729168715,
	Folders = { "Enemies", "Characters" },
	Range = 25,          -- studs; measured hits started 1.5-11 studs away
	Step = 18,           -- studs per sidestep
	Speed = 260,         -- studs per second, so a full step takes about 0.07 s
	ServerPos = true,    -- also range-check against the position the server still has
	Projectiles = true,  -- untested heuristic
	ProjectileSpeed = 60, ProjectileRadius = 8, ProjectileLead = 0.5,
}

local Hub = { Enabled = true, Running = true, Dodges = 0, Config = Config }
local conns, hooked, history, moving = {}, {}, {}, {}
local dash = nil -- { dir, left }

local function connect(signal, fn)
	local c = signal:Connect(fn)
	table.insert(conns, c)
	return c
end

local function me()
	local char = lp.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if hum and root and root.Parent and hum.Health > 0 then return char, hum, root end
end

local function ping()
	local ok, ms = pcall(function() return Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
	if ok and type(ms) == "number" and ms > 0 then return math.min(ms / 1000, 1) end
	return math.min(lp:GetNetworkPing() * 2, 1)
end

-- where the server most likely still has us: our position one ping ago
local function serverPosition(root)
	local target = os.clock() - ping()
	for _, s in ipairs(history) do
		if s.t >= target then return s.p end
	end
	return root.Position
end

local function distanceToMe(position, root)
	local d = (position - root.Position).Magnitude
	if Config.ServerPos then d = math.min(d, (position - serverPosition(root)).Magnitude) end
	return d
end

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude

-- how far we can step that way: stops at walls, returns 0 when there is no floor to land on
local function clearDistance(root, dir)
	local hit = workspace:Raycast(root.Position, dir * (Config.Step + 2), rayParams)
	local length = hit and math.max(hit.Distance - 2, 0) or Config.Step
	local floor = workspace:Raycast(root.Position + dir * length, Vector3.new(0, -20, 0), rayParams)
	return floor and length or 0
end

local function enemyDistance(point)
	local best = math.huge
	local enemies = workspace:FindFirstChild("Enemies")
	for _, m in ipairs(enemies and enemies:GetChildren() or {}) do
		local p = m:FindFirstChild("HumanoidRootPart")
		local h = m:FindFirstChildOfClass("Humanoid")
		if p and h and h.Health > 0 then best = math.min(best, (p.Position - point).Magnitude) end
	end
	return best
end

-- threat: world position the attack comes from
local function dodge(threat)
	local char, hum, root = me()
	if not (Hub.Enabled and root) or root.Anchored or hum.Sit or dash then return end
	rayParams.FilterDescendantsInstances = { char, workspace:FindFirstChild("Enemies"), workspace:FindFirstChild("Characters") }
	local away = (root.Position - threat) * Vector3.new(1, 0, 1)
	away = away.Magnitude > 0.1 and away.Unit or -root.CFrame.LookVector * Vector3.new(1, 0, 1)
	local side = Vector3.new(-away.Z, 0, away.X)
	local best, bestScore, bestLength
	-- sides first, then the diagonals backwards, then straight back
	for i, dir in ipairs({ side, -side, (side + away).Unit, (away - side).Unit, away }) do
		local length = clearDistance(root, dir)
		if length >= 6 then
			local score = length + math.min(enemyDistance(root.Position + dir * length), 40) * 0.5 - (i > 2 and 6 or 0)
			if not bestScore or score > bestScore then best, bestScore, bestLength = dir, score, length end
		end
	end
	if not best then return end
	dash = { dir = best, left = bestLength }
	Hub.Dodges += 1
end

local function isAttack(track)
	local p = track.Priority
	return p ~= Enum.AnimationPriority.Core and p ~= Enum.AnimationPriority.Idle and p ~= Enum.AnimationPriority.Movement
end

local function hookAnimator(animator)
	if hooked[animator] then return end
	local model = animator:FindFirstAncestorOfClass("Model")
	if not model or model == lp.Character or Players:GetPlayerFromCharacter(model) == lp then return end
	hooked[animator] = connect(animator.AnimationPlayed, function(track)
		local _, _, root = me()
		local their = model:FindFirstChild("HumanoidRootPart")
		local hum = model:FindFirstChildOfClass("Humanoid")
		if not (root and their and hum and hum.Health > 0 and isAttack(track)) then return end
		if distanceToMe(their.Position, root) <= Config.Range then dodge(their.Position) end
	end)
end

for _, name in ipairs(Config.Folders) do
	local folder = workspace:FindFirstChild(name)
	if folder then
		for _, d in ipairs(folder:GetDescendants()) do
			if d:IsA("Animator") then hookAnimator(d) end
		end
		connect(folder.DescendantAdded, function(d)
			if d:IsA("Animator") then task.defer(hookAnimator, d) end
		end)
		connect(folder.DescendantRemoving, function(d)
			if hooked[d] then hooked[d]:Disconnect() hooked[d] = nil end
		end)
	end
end

local origin = workspace:FindFirstChild("_WorldOrigin")
if origin then
	connect(origin.ChildAdded, function(obj)
		if not Config.Projectiles then return end
		local part = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart", true)
		local _, _, root = me()
		-- born next to us = our own effect
		if part and root and (part.Position - root.Position).Magnitude > 20 then
			moving[part] = { p = part.Position, t = os.clock() }
		end
	end)
end

connect(RunService.Heartbeat, function(delta)
	local _, _, root = me()
	if not root then dash = nil table.clear(history) return end
	local now = os.clock()
	table.insert(history, { t = now, p = root.Position })
	while history[1] and now - history[1].t > 1.5 do table.remove(history, 1) end

	for part, last in pairs(moving) do
		local dt = now - last.t
		if not part.Parent or dt > 3 then
			moving[part] = nil
		elseif dt >= 0.03 then
			local velocity = (part.Position - last.p) / dt
			local speed = velocity.Magnitude
			local toMe = root.Position - part.Position
			if speed >= Config.ProjectileSpeed and speed < 2000 then
				local when = math.clamp(toMe:Dot(velocity) / (speed * speed), 0, Config.ProjectileLead + ping())
				if when > 0 and (toMe - velocity * when).Magnitude <= Config.ProjectileRadius then dodge(part.Position) end
			end
			last.p, last.t = part.Position, now
		end
	end

	if dash then
		local step = math.min(Config.Speed * delta, dash.left)
		root.CFrame += dash.dir * step
		dash.left -= step
		if dash.left <= 0.01 then dash = nil end
	end
end)

connect(lp.CharacterAdded, function() dash = nil table.clear(history) end)

local gui = Instance.new("ScreenGui")
gui.Name = "VHDodge"
gui.ResetOnSpawn = false
local button = Instance.new("TextButton")
button.Size = UDim2.fromOffset(150, 40)
button.Position = UDim2.new(0, 10, 0.4, 0)
button.TextColor3 = Color3.new(1, 1, 1)
button.Font = Enum.Font.GothamBold
button.TextSize = 14
button.Parent = gui
Instance.new("UICorner", button)
local function paint()
	button.Text = Hub.Enabled and "Auto Dodge: ON" or "Auto Dodge: OFF"
	button.BackgroundColor3 = Hub.Enabled and Color3.fromRGB(30, 140, 70) or Color3.fromRGB(120, 40, 40)
end
paint()
connect(button.Activated, function() Hub.Enabled = not Hub.Enabled paint() end)
gui.Parent = (gethui and gethui()) or lp:WaitForChild("PlayerGui")

function Hub.Unload()
	Hub.Running = false
	Hub.Enabled = false
	for _, c in ipairs(conns) do c:Disconnect() end
	table.clear(conns)
	dash = nil
	gui:Destroy()
	env.VHDodge = nil
end

env.VHDodge = Hub
