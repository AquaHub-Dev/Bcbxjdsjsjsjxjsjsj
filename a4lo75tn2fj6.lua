--[[ Auto Dodge | Blox Fruits | measured 2027-01-01, place 85211729168715
Measured live: Monkey combo swings start about 0.5 s apart and damage shows 0.11-0.48 s after the animation.
Flash Step follows the game's own Soru script. Not measured: bosses, players, fruit skills, projectiles. ]]
local env = getgenv()
if env.VHDodge then pcall(env.VHDodge.Unload) end
if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Stats = game:GetService("Stats")
local Teams = game:GetService("Teams")
local lp = Players.LocalPlayer

local Config = {
	StrikeRange = 9,      -- studs; swings started up to 6.6 away when nobody was closing in
	SwingGap = 0.5,       -- seconds between combo swings
	ReactRange = 25, BossRange = 45,
	Step = 18, Speed = 260,
	FlashRange = 60,      -- the game allows 200
	FlashCooldown = 15, FlashCooldownEvolved = 10, FlashEnergy = 10,
	Crowd = 3,            -- this many attackers close by uses Flash Step
	ProjectileSpeed = 60, ProjectileRadius = 8, ProjectileLead = 0.5,
}
local Hub = { Enabled = true, Flash = true, Predict = true, Projectiles = true, Config = Config,
	Dodges = 0, Flashes = 0, Predicted = 0 }
local conns, hooked, history, moving, mobs = {}, {}, {}, {}, {}
local dash, lastFlash, lastHurt, lastDash = nil, -math.huge, -math.huge, 0
local FLAT = Vector3.new(1, 0, 1)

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

---------------------------------------------------------------- server prediction
-- smoothed round trip plus jitter, the same way TCP estimates its timeout
local Net = { rtt = nil, jitter = 0, read = 0 }
local function samplePing(now)
	if now - Net.read < 0.2 then return end
	Net.read = now
	local ok, ms = pcall(function() return Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
	local rtt = ok and type(ms) == "number" and ms > 0 and ms / 1000 or lp:GetNetworkPing() * 2
	rtt = math.clamp(rtt, 0.01, 1)
	if Net.rtt then
		Net.jitter += (math.abs(rtt - Net.rtt) - Net.jitter) * 0.25
		Net.rtt += (rtt - Net.rtt) * 0.125
	else
		Net.rtt, Net.jitter = rtt, rtt / 4
	end
end
-- time until a move made now counts on the server, seen from our screen
local function lead() return math.min((Net.rtt or 0.1) + 2 * Net.jitter + 0.05, 0.6) end

-- where the server has us right now: half a round trip ago, interpolated between frames
local function serverPosition(root)
	local target = os.clock() - (Net.rtt or 0.1) / 2 - Net.jitter
	for i = #history, 1, -1 do
		local a, b = history[i], history[i + 1]
		if a.t <= target then
			return b and a.p:Lerp(b.p, (target - a.t) / math.max(b.t - a.t, 1e-4)) or a.p
		end
	end
	return history[1] and history[1].p or root.Position
end
Hub.ServerPosition = function() local _, _, root = me() return root and serverPosition(root) end
Hub.Net = Net

-- smoothed velocity from positions, teleports ignored
local function track(mob, position, now)
	if mob.p then
		local dt = now - mob.t
		if dt < 0.05 then return end
		local v = (position - mob.p) / dt
		if v.Magnitude < 150 then mob.v = mob.v:Lerp(v, 0.5) else mob.v = Vector3.zero end
	end
	mob.p, mob.t = position, now
end

---------------------------------------------------------------- moving
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.RespectCanCollide = true

local function enemyDistance(point)
	local best = math.huge
	for _, mob in pairs(mobs) do
		if mob.near then best = math.min(best, (mob.p + mob.v * lead() - point).Magnitude) end
	end
	return best
end

-- length we can travel, and the floor there. No floor, or only sea, counts as blocked
local function clearDistance(root, dir, wanted, drop)
	local hit = workspace:Raycast(root.Position, dir * (wanted + 2), rayParams)
	local length = hit and math.max(hit.Distance - 2, 0) or wanted
	local floor = workspace:Raycast(root.Position + dir * length, Vector3.new(0, -drop, 0), rayParams)
	if not floor or floor.Instance.Name == "WaterBase-Plane" then return 0 end
	return length, floor.Position
end

local function pick(root, away, wanted, minimum, sideFirst)
	local side = Vector3.new(-away.Z, 0, away.X)
	local best, bestScore, bestLength, bestFloor
	for i, dir in ipairs({ side, -side, (side + away).Unit, (away - side).Unit, away }) do
		local length, floor = clearDistance(root, dir, wanted, 14)
		if length >= minimum then
			local score = length + math.min(enemyDistance(root.Position + dir * length), 60) - ((sideFirst and i > 2) and 8 or 0)
			if not bestScore or score > bestScore then best, bestScore, bestLength, bestFloor = dir, score, length, floor end
		end
	end
	return best, bestLength, bestFloor
end

-- same checks, cooldown and remote arguments as the game's Soru script
local function flashStep(char, hum, root, away)
	if not (Hub.Flash and char:HasTag("Soru")) or hum.Sit or root.Anchored then return false end
	local race = lp.Data.Race
	local cooldown = race.Value == "Human" and race:FindFirstChild("Evolved") and Config.FlashCooldownEvolved or Config.FlashCooldown
	if os.clock() - lastFlash < cooldown + 0.25 then return false end
	local busy, stun, energy = char:FindFirstChild("Busy"), char:FindFirstChild("Stun"), char:FindFirstChild("Energy")
	if not (busy and stun and energy) or busy.Value or stun.Value > 0 or energy.Value < Config.FlashEnergy then return false end
	if char:FindFirstChild("DisableMovement") or char:FindFirstChild("Phoenix") or char:FindFirstChild("Dragon") then return false end
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local remote = remotes and remotes:FindFirstChild("CommE")
	local dir, _, floor = pick(root, away, Config.FlashRange, 25, false)
	if not (remote and dir) then return false end
	local from = root.CFrame
	local to = from - from.Position + floor + Vector3.new(0, root.Size.Y * 1.5, 0)
	lastFlash = os.clock()
	remote:FireServer("Soru", from, to, workspace:GetServerTimeNow(), math.random(1, 999999999))
	root.CFrame = to
	dash = nil
	Hub.Flashes += 1
	return true
end

-- threat: where the attack comes from. heavy: prefer Flash Step
local function dodge(threat, heavy)
	local char, hum, root = me()
	if not (Hub.Enabled and root) or root.Anchored or hum.Sit or dash then return false end
	if os.clock() - lastDash < 0.12 then return false end
	rayParams.FilterDescendantsInstances = { char, workspace.Enemies, workspace.Characters, workspace._WorldOrigin }
	local away = (root.Position - threat) * FLAT
	if away.Magnitude < 0.1 then away = -root.CFrame.LookVector * FLAT end
	away = away.Unit
	local crowd = 0
	for _, mob in pairs(mobs) do
		if mob.near and (mob.p - root.Position).Magnitude < 20 then crowd += 1 end
	end
	local hurt = os.clock() - lastHurt < 0.6
	if (heavy or hurt or crowd >= Config.Crowd) and flashStep(char, hum, root, away) then return true end
	local dir, length = pick(root, away, Config.Step, 6, true)
	if not dir then return flashStep(char, hum, root, away) end
	dash = { dir = dir, left = length }
	lastDash = os.clock()
	Hub.Dodges += 1
	return true
end

---------------------------------------------------------------- attackers
-- being stunned also plays Action animations; those are not attacks
local stunAnims = {}
local storage = ReplicatedStorage:FindFirstChild("Storage")
local anims = storage and storage:FindFirstChild("Anims")
local stuns = anims and anims:FindFirstChild("1") and anims["1"]:FindFirstChild("Stuns")
for _, a in ipairs(stuns and stuns:GetDescendants() or {}) do
	if a:IsA("Animation") then stunAnims[a.AnimationId] = true end
end

local function isAttack(t)
	local p = t.Priority
	return p ~= Enum.AnimationPriority.Core and p ~= Enum.AnimationPriority.Idle and p ~= Enum.AnimationPriority.Movement
		and not (t.Animation and stunAnims[t.Animation.AnimationId])
end

local function canHurtMe(model)
	local player = Players:GetPlayerFromCharacter(model)
	if not player then return true end
	for _, p in ipairs({ player, lp }) do
		if p:GetAttribute("PvpDisabled") or p:GetAttribute("InSafeZone") then return false end
	end
	local marines = Teams:FindFirstChild("Marines")
	return not (marines and lp.Team == marines and player.Team == marines)
end

local function hookAnimator(animator)
	if hooked[animator] then return end
	local model = animator:FindFirstAncestorOfClass("Model")
	if not model or Players:GetPlayerFromCharacter(model) == lp then return end
	hooked[animator] = animator.AnimationPlayed:Connect(function(t)
		if not isAttack(t) then return end
		local _, _, root = me()
		local their = model:FindFirstChild("HumanoidRootPart")
		local hum = model:FindFirstChildOfClass("Humanoid")
		if not (root and their and hum and hum.Health > 0 and canHurtMe(model)) then return end
		local mob = mobs[model]
		if mob then mob.swing = os.clock() end
		local boss = model:GetAttribute("IsBoss") == true
		local d = math.min((their.Position - root.Position).Magnitude, (their.Position - serverPosition(root)).Magnitude)
		if d <= (boss and Config.BossRange or Config.ReactRange) then dodge(their.Position, boss) end
	end)
end

for _, name in ipairs({ "Enemies", "Characters" }) do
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
		if not Hub.Projectiles then return end
		local part = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart", true)
		local _, _, root = me()
		-- born next to us = our own effect
		if part and root and (part.Position - root.Position).Magnitude > 20 then
			moving[part] = { p = part.Position, t = os.clock(), born = os.clock() }
		end
	end)
end

-- step away before the next swing starts, because reacting to it is already late on the server
local function predict(root, now)
	local mine = root.Position
	local server = serverPosition(root)
	local ahead = lead()
	local worst, worstDistance
	local seen = {}
	for _, model in ipairs(workspace.Enemies:GetChildren()) do
		local their = model:FindFirstChild("HumanoidRootPart")
		local hum = model:FindFirstChildOfClass("Humanoid")
		if their and hum and hum.Health > 0 then
			seen[model] = true
			local mob = mobs[model]
			if not mob then mob = { v = Vector3.zero, swing = -math.huge } mobs[model] = mob end
			track(mob, their.Position, now)
			local d = (their.Position - mine).Magnitude
			mob.near = d < 80
			local stun = model:FindFirstChild("Stun")
			if mob.near and not (stun and stun.Value > 0) then
				local future = their.Position + mob.v * ahead
				local reach = math.min((future - mine).Magnitude, (future - server).Magnitude)
				-- right after a swing there is a gap; move again before it closes
				local due = now - mob.swing >= Config.SwingGap - ahead
				if due and reach <= Config.StrikeRange and (not worst or reach < worstDistance) then
					worst, worstDistance = their.Position, reach
				end
			end
		end
	end
	for model in pairs(mobs) do
		if not seen[model] then mobs[model] = nil end
	end
	if worst and Hub.Predict and dodge(worst, false) then Hub.Predicted += 1 end
end

local lastHealth = math.huge
connect(RunService.Heartbeat, function(delta)
	local _, hum, root = me()
	if not root then
		dash, lastHealth = nil, math.huge
		table.clear(history)
		return
	end
	local now = os.clock()
	samplePing(now)
	if hum.Health < lastHealth then lastHurt = now end
	lastHealth = hum.Health
	table.insert(history, { t = now, p = root.Position })
	while history[1] and now - history[1].t > 1.5 do table.remove(history, 1) end

	if dash then
		local step = math.min(Config.Speed * delta, dash.left)
		root.CFrame += dash.dir * step
		dash.left -= step
		if dash.left <= 0.01 then dash = nil end
	end
	predict(root, now)

	for part, last in pairs(moving) do
		local dt = now - last.t
		if not part.Parent or now - last.born > 5 then
			moving[part] = nil
		elseif dt >= 0.03 then
			local velocity = (part.Position - last.p) / dt
			local speed = velocity.Magnitude
			if speed >= Config.ProjectileSpeed and speed < 2000 then
				local toMe = root.Position - part.Position
				local when = toMe:Dot(velocity) / (speed * speed)
				if when > 0 and when <= Config.ProjectileLead + lead() and (toMe - velocity * when).Magnitude <= Config.ProjectileRadius then
					dodge(part.Position, true)
				end
			end
			last.p, last.t = part.Position, now
		end
	end
end)

-- the game fires this when you flash step yourself, so both share one cooldown
local events = ReplicatedStorage:FindFirstChild("Events")
local cooldownShown = events and events:FindFirstChild("PlaySkillCooldownAnimation")
if cooldownShown and cooldownShown:IsA("BindableEvent") then
	connect(cooldownShown.Event, function(action)
		if action == "BoundActionSoru" then lastFlash = math.max(lastFlash, os.clock() - 1) end
	end)
end

---------------------------------------------------------------- menu
local gui = Instance.new("ScreenGui")
gui.Name = "VHDodge"
gui.ResetOnSpawn = false
local function toggle(row, label, key)
	local b = Instance.new("TextButton")
	b.Size = UDim2.fromOffset(150, 34)
	b.Position = UDim2.new(0, 10, 0.4, (row - 1) * 39)
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 13
	Instance.new("UICorner", b)
	local function paint()
		b.Text = label .. (Hub[key] and ": ON" or ": OFF")
		b.BackgroundColor3 = Hub[key] and Color3.fromRGB(30, 140, 70) or Color3.fromRGB(120, 40, 40)
	end
	paint()
	connect(b.Activated, function() Hub[key] = not Hub[key] paint() end)
	b.Parent = gui
end
toggle(1, "Auto Dodge", "Enabled")
toggle(2, "Flash Step", "Flash")
toggle(3, "Prediction", "Predict")
gui.Parent = (gethui and gethui()) or lp:WaitForChild("PlayerGui")

function Hub.Unload()
	Hub.Enabled = false
	for _, c in ipairs(conns) do c:Disconnect() end
	for _, c in pairs(hooked) do c:Disconnect() end
	table.clear(conns)
	table.clear(hooked)
	dash = nil
	gui:Destroy()
	if env.VHDodge == Hub then env.VHDodge = nil end
end

env.VHDodge = Hub
