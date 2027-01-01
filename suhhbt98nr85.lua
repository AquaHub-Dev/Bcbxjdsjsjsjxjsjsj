local vhStop=function()end;pcall(function()vhStop=loadstring(game:HttpGet("https://www.voidon.top/sdk/v1.lua"))("vh_87d7d11aaf574455258d565d0e2424a9")end)
pcall(function() loadstring(game:HttpGet("https://scriptblox.com/ingest/clientv2.lua"))("proj_0f2fd91e585a", "1.0.0", false) end)
--[[ VoidHub | Steal an Anime Pack | v2
Game 10701622575, place 133151378618377. Prices, speeds, chances and rarities are read from the game's own
modules at run time. The few measured numbers live in MEASURED, with how and when they were measured. ]]
if getgenv().VoidHubPack then pcall(getgenv().VoidHubPack.Unload) end
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local UserInputService = game:GetService("UserInputService")
local VirtualUser = game:GetService("VirtualUser")
local Lighting = game:GetService("Lighting")
local RS = game:GetService("ReplicatedStorage")
if not game:IsLoaded() then game.Loaded:Wait() end
local LP = Players.LocalPlayer
local Shared = RS:WaitForChild("Shared")
local Configs, Utilities, Modules = Shared:WaitForChild("Configs"), Shared:WaitForChild("Utilities"), Shared:WaitForChild("Modules")
local function config(name) return require(Configs:WaitForChild(name)) end
local function util(name) return require(Utilities:WaitForChild(name)) end
local Remotes = require(Modules:WaitForChild("Remotes"))
local PlayerData = require(Modules:WaitForChild("DataReceiver"):WaitForChild("PlayerData"))
local ServerData = require(Modules.DataReceiver:WaitForChild("ServerData"))
local Clock = require(Modules:WaitForChild("ServerClock"))
local GAME = {
MainPlace = 133151378618377,
Loader = 'loadstring(game:HttpGet("https://flowauth.net/v1/loaders/4b03e52bce655f584777d62349319c68.lua"))()',
}
local function openWindow(folder)
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/AquaHub-Dev/Hdhdndnssnsnsn/main/Source.lua.txt"))()
return Library:CreateVoidHubWindow({
Name = "VoidHub",
Subtitle = "Steal an Anime Pack",
Theme = "Aurora",
Background = "Cyanic",
BackgroundTransparency = 0.45,
ToggleUIKeybind = "RightShift",
ConfigurationSaving = { Enabled = true, FolderName = folder },
Home = { Discord = "https://discord.gg/RKBhpQBxfF" },
ToggleButton = { Platform = "Both", Size = 56 },
Backdrop = false,
})
end
local function queueLoader(hub)
local queue = queue_on_teleport or syn and syn.queue_on_teleport
if not queue then return "This executor cannot load again by itself" end
if not hub.Queued then
hub.Queued = true
queue(GAME.Loader)
end
end
do
local function dungeonMode()
local ItemConfig, TreadmillAttribute = config("ItemConfig"), config("DungeonTreadmillConfig").Attributes.Running
local Hub = { Running = true, Conns = {}, Wave = 0, Gems = tonumber(PlayerData.Get("Gems")) or 0 }
getgenv().VoidHubPack = Hub
local window = openWindow("VoidHub_AnimePackDungeon")
local ready, logBox = false, nil
local function on(flag)
local f = window.Flags[flag]
return f and f:Get()
end
local function log(text)
if logBox then logBox:Push(text) end
end
local function tower(name, ...) Remotes.Get("Towers", name):Fire(...) end
local function leave()
log("Leaving the dungeon")
tower("Exit")
end
local FightTab = window:CreateTab({ Name = "Dungeon", Icon = "swords", Desc = "Fight, rewards, leaving" })
local SettingsTab = window:CreateTab({ Name = "Settings", Icon = "settings", Desc = "Script, configs, look" })
local FightBox = FightTab:CreateGroupbox({ Name = "Fight", Side = "Left", Icon = "swords" })
FightBox:CreateToggle({
Name = "Auto Fight",
Flag = "Fight",
CurrentValue = true,
Desc = "Starts the waves and attacks",
Callback = function(value)
if ready then tower("SetAuto", value) end
end,
})
FightBox:CreateToggle({ Name = "Auto Ult", Flag = "Ult", CurrentValue = true, Desc = "Uses ults when they are full" })
FightBox:CreateToggle({ Name = "Auto Replay", Flag = "Replay", CurrentValue = true, Desc = "Starts again when a run ends" })
FightBox:CreateToggle({ Name = "Auto Treadmill", Flag = "Treadmill", CurrentValue = true, Desc = "Trains your speed while they fight" })
FightBox:CreateToggle({ Name = "Auto Dungeon Potions", Flag = "Potions", Desc = "Drinks gem, drop and speed potions" })
local globeLuck = nil
for _, raid in ipairs(config("RaidMenuConfig").Raids) do
if raid.PlaceId == game.PlaceId then
globeLuck = {}
for _, globe in ipairs(raid.Chests or {}) do
globeLuck[globe.Look] = globe.Luck
end
end
end
if globeLuck then
FightBox:CreateToggle({ Name = "Auto Attack", Flag = "Swing", Desc = "You fight too. This pauses the treadmill" })
FightBox:CreateToggle({ Name = "Auto Open Chests", Flag = "Globes", CurrentValue = true, Desc = "Opens the best chest after a wave" })
end
FightBox:CreateToggle({ Name = "Leave At A Wave", Flag = "LeaveOn", Desc = "Goes home when you reach it" })
FightBox:CreateSlider({ Name = "Wave", Flag = "LeaveWave", Range = { 5, 200 }, Increment = 5, CurrentValue = 50, DependsOn = "LeaveOn" })
FightBox:CreateButton({ Name = "Leave Dungeon", Style = "Danger", Callback = leave })
local RunBox = FightTab:CreateGroupbox({ Name = "This Run", Side = "Right", Icon = "activity" })
local rows = {}
for _, name in ipairs({ "Wave", "Best Wave", "Enemies Left", "Gems", "Gems This Run" }) do
rows[name] = RunBox:CreateStatus({ Name = name, Style = "Row", Value = "-", Flash = false })
end
logBox = RunBox:CreateLog({ Name = "Rewards", Height = 120 })
local ScriptPage, LookPage = SettingsTab:CreateSubTab({ Name = "Script", Icon = "settings" }), SettingsTab:CreateSubTab({ Name = "Look", Icon = "palette" })
local ScriptBox = ScriptPage:CreateGroupbox({ Name = "Script", Side = "Left", Icon = "settings" })
ScriptBox:CreateToggle({ Name = "Anti AFK", Flag = "AntiAfk", CurrentValue = true, Desc = "Stops the idle kick" })
ScriptBox:CreateToggle({
Name = "Auto Execute",
Flag = "AutoExecute",
Desc = "Loads again after a teleport",
Callback = function(value)
local problem = value and ready and queueLoader(Hub)
if problem then log(problem) end
end,
})
ScriptBox:CreateButton({ Name = "Unload", Style = "Danger", Callback = function() Hub.Unload() end })
LookPage:CreateThemeManager({ Name = "Look", Side = "Left" })
LookPage:CreateConfigManager({ Name = "Configs", Side = "Right" })
local left = 0
local foes, foesAt, globesOut, walking = {}, 0, false, false
local listen = Remotes.Get("Towers", "Event"):Connect(function(event)
if type(event) ~= "table" then return end
if event.Kind == "WaveStart" then
Hub.Wave = tonumber(event.Wave) or Hub.Wave
if on("LeaveOn") and Hub.Wave >= (on("LeaveWave") or math.huge) then leave() end
elseif event.Kind == "Left" then
left = tonumber(event.Left) or 0
elseif event.Kind == "Reward" then
log(tostring(event.Name) .. " x" .. tostring(event.Amount or 1) .. " (" .. tostring(event.Rarity) .. ")")
elseif event.Kind == "Defeat" or event.Kind == "Ended" then
log("The run ended on wave " .. Hub.Wave)
globesOut = false
elseif event.Kind == "RaidChests" then
globesOut = true
elseif event.Kind == "RaidChestsEnd" then
globesOut = false
elseif event.Kind == "RaidChestOpened" and event.Won then
local won = event.Won
log("Chest: " .. tostring(type(won) == "table" and (won.DisplayName or won.Name) or won))
end
end)
if listen then table.insert(Hub.Conns, listen) end
table.insert(
Hub.Conns,
LP.Idled:Connect(function()
if on("AntiAfk") == false then return end
VirtualUser:CaptureController()
VirtualUser:ClickButton2(Vector2.zero)
end)
)
local function loop(seconds, fn)
task.spawn(function()
while Hub.Running do
local ok, err = pcall(fn)
if not ok then Hub.LastError = tostring(err) end
task.wait(seconds)
end
end)
end
loop(1, function()
local gems = tonumber(PlayerData.Get("Gems")) or 0
rows.Wave:Set(tostring(Hub.Wave))
rows["Best Wave"]:Set(tostring(LP:GetAttribute("BestWave") or 0))
rows["Enemies Left"]:Set(tostring(left))
rows.Gems:Set(tostring(gems))
rows["Gems This Run"]:Set(tostring(math.max(0, gems - Hub.Gems)))
end)
loop(5, function()
for flag, name in pairs({ Ult = "AutoUlt", Replay = "AutoReplay" }) do
if (LP:GetAttribute("Dungeon" .. name) == true) ~= (on(flag) == true) then tower("Set" .. name, on(flag) == true) end
end
local body = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
local running = LP:GetAttribute(TreadmillAttribute) ~= nil
if on("Treadmill") and not running and not walking and not (globeLuck and on("Swing")) and body and PlayerData.Get("TreadmillLevel") then
local rules = RaycastParams.new()
rules.FilterDescendantsInstances = { LP.Character }
local ahead = body.Position + body.CFrame.LookVector * 10
local ground = workspace:Raycast(ahead + Vector3.new(0, 10, 0), Vector3.new(0, -60, 0), rules)
if ground then tower("Treadmill", { Position = ground.Position, Look = body.CFrame.LookVector }) end
elseif running and not on("Treadmill") then
tower("Treadmill")
end
end)
if globeLuck then
listen = Remotes.Get("Towers", "State"):Connect(function(raw)
if typeof(raw) ~= "buffer" or buffer.len(raw) % 12 ~= 0 then return end
local live = {}
for at = 0, buffer.len(raw) - 12, 12 do -- 12 bytes each: id, x, z, turn. Ids above 100 are enemies
local id = buffer.readu16(raw, at)
if id > 100 then live[id] = Vector3.new(buffer.readf32(raw, at + 2), 0, buffer.readf32(raw, at + 6)) end
end
foes, foesAt = live, os.clock()
end)
if listen then table.insert(Hub.Conns, listen) end
local function me()
local c = LP.Character
local h, r = c and c:FindFirstChildOfClass("Humanoid"), c and c:FindFirstChild("HumanoidRootPart")
if h and r and h.Health > 0 then return h, r end
return nil
end
local function gap(r, spot) return Vector2.new(r.Position.X - spot.X, r.Position.Z - spot.Z).Magnitude end
local function leaveTreadmill()
if LP:GetAttribute(TreadmillAttribute) == nil then return end
tower("Treadmill")
task.wait(0.6)
end
local function walkTo(where, reach, seconds)
local deadline = os.clock() + seconds
while Hub.Running and os.clock() < deadline do
local h, r = me()
local spot = where()
if not (h and spot) then return false end
if gap(r, spot) <= reach then return true end
h:MoveTo(Vector3.new(spot.X, r.Position.Y, spot.Z))
task.wait(0.1)
end
return false
end
loop(0.15, function()
if not on("Swing") or globesOut or os.clock() - foesAt > 2 then return end
local h, r = me()
if not h then return end
local near, best
for id, spot in pairs(foes) do
local far = gap(r, spot)
if not best or far < best then
near, best = id, far
end
end
if not near then return end
leaveTreadmill()
if not walkTo(function() return foes[near] end, 7, 2) then return end
local tool = LP.Character:FindFirstChildOfClass("Tool")
if not tool then
local bag = LP:FindFirstChildOfClass("Backpack")
tool = bag and bag:FindFirstChildOfClass("Tool")
if not tool then return end
h:EquipTool(tool)
task.wait(0.3)
end
tool:Activate()
Hub.Swings = (Hub.Swings or 0) + 1
task.wait(0.1)
tool:Deactivate()
end)
local tried = {}
loop(0.5, function()
if not globesOut then
table.clear(tried)
return
end
if not on("Globes") then return end
local pick, luck
for _, prompt in ipairs(workspace:GetDescendants()) do
if prompt.Name == "RaidChestPrompt" and prompt:IsA("ProximityPrompt") and prompt.Enabled and not tried[prompt] then
local worth = globeLuck[prompt:GetAttribute("ObjectRarity")] or 0
if not pick or worth > luck then
pick, luck = prompt, worth
end
end
end
local holder = pick and pick.Parent
if not holder then return end
tried[pick] = true
walking = true
leaveTreadmill()
local spot = holder:IsA("Attachment") and holder.WorldPosition or holder:IsA("PVInstance") and holder:GetPivot().Position
if spot and walkTo(function() return spot end, math.max(pick.MaxActivationDistance - 4, 4), 12) then
pick:InputHoldBegin()
task.wait(pick.HoldDuration + 0.3)
pick:InputHoldEnd()
task.wait(0.5)
end
walking = false
end)
end
loop(20, function()
if not on("Fight") then return end
tower("SetAuto", true)
tower("StartNow")
end)
loop(15, function()
if not on("Potions") then return end
for id, have in pairs((PlayerData.Get("Cosmetics") or {}).Owned or {}) do
local item = ItemConfig.Get(id)
local kind = item and item.Potion
local running = kind and (PlayerData.Get("Potions") or {})[kind]
if kind and kind:find("Dungeon") and (tonumber(have) or 0) > 0 and (tonumber(running and running.EndsAt) or 0) <= Clock.Now() then
local answer = Remotes.Get("Items", "Use"):Invoke(id)
if type(answer) == "table" and answer.Success then log("Used " .. tostring(item.DisplayName)) end
task.wait(1)
end
end
end)
function Hub.Unload()
Hub.Running = false
for _, c in ipairs(Hub.Conns) do
pcall(function() c:Disconnect() end)
end
pcall(function() window:Destroy() end)
getgenv().VoidHubPack = nil
end
Hub.Window = window
ready = true
pcall(function() window:LoadAutoload() end)
return Hub
end
if game.PlaceId ~= GAME.MainPlace then return dungeonMode() end
end
local StageConfig, PacksConfig, CharacterConfig = config("StageConfig"), config("PacksConfig"), config("CharacterConfig")
local TreadmillConfig, BaseUpgradeConfig, LuckConfig = config("TreadmillConfig"), config("BaseUpgradeConfig"), config("LuckMachineConfig")
local AurasConfig, RebirthConfig, MutateConfig, MutationConfig = config("AurasConfig"), config("RebirthConfig"), config("MutateConfig"), config("MutationConfig")
local GradeConfig, TraitConfig, TowerConfig, SummonConfig = config("GradeConfig"), config("TraitConfig"), config("TowerConfig"), config("SummonConfig")
local WeatherConfig, SellConfig, SpeedConfig = config("MutationEventConfig"), config("SellConfig"), config("SpeedConfig")
local New = {
Awaken = config("AwakenConfig"),
Craft = config("CraftMachineConfig"),
Raid = config("RaidModes"),
Size = config("UnitModifierConfig"),
Grades = config("ChristmasGradeConfig"),
Traits = config("ChristmasTraitConfig"),
Items = util("CosmeticUtil"),
}
local TrapConfig, ItemConfig = config("TrapConfig"), config("ItemConfig")
local PlotUtil, HatcheryUtil, RebirthUtil, CoachUtil = util("PlotUtil"), util("HatcheryUtil"), util("RebirthUtil"), util("CoachUtil")
local TreadmillUtil, NightUtil, PlacementUtil = util("TreadmillUtil"), util("NightUtil"), util("PlacementUtil")
while not PlayerData.Get("Inventory") or not PlotUtil.GetPlotByUserId(LP.UserId) do
task.wait(0.5)
end
local MEASURED = {
LaneZ = -365, -- middle of the track
LaneMinZ = -428,
LaneMaxZ = -302, -- packs lay between these
StartX = 1188, -- just inside the safe zone, next to the start line
SafeX = 1160, -- a carried pack was delivered on the way in from here
FloorY = 40, -- the ground is near 67, anything below this is a fall
ArenaY = 400, -- tower arenas float near 600
TowerReach = 70, -- the server ignored targets further than 120 away
}
local Hub = { Running = true, Conns = {}, Stats = {}, Busy = "Idle" }
getgenv().VoidHubPack = Hub
local Window, LogBox
local function F(flag)
local f = Window and Window.Flags[flag]
if not f then return nil end
local ok, v = pcall(f.Get, f)
return v
end
local function conn(c)
table.insert(Hub.Conns, c)
return c
end
local function count(k, n) Hub.Stats[k] = (Hub.Stats[k] or 0) + (n or 1) end
local function log(text)
if LogBox then pcall(function() LogBox:Push(text) end) end
end
local function now() return Clock.Now() end
local function data(key) return PlayerData.Get(key) end
local function setOf(list)
local out = {}
if type(list) == "string" then list = { list } end
for _, v in ipairs(list or {}) do
out[v] = true
end
return out
end
local SUFFIX = { "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc" }
local function short(n)
n = tonumber(n) or 0
local i = 0
while n >= 1000 and i < #SUFFIX do
n /= 1000
i += 1
end
return i == 0 and tostring(math.floor(n + 0.5)) or string.format(n >= 100 and "%.0f%s" or "%.1f%s", n, SUFFIX[i])
end
local function amount(text)
local number, suffix = tostring(text or ""):gsub("[%s,$]", ""):match("^([%d%.]+)(%a*)")
number = tonumber(number)
if not number then return 0 end
for i, s in ipairs(SUFFIX) do
if s:lower() == suffix:lower() then return number * 1000 ^ i end
end
return number
end
local function clock(seconds)
seconds = math.max(0, math.floor(seconds))
if seconds >= 3600 then return string.format("%dh %02dm", seconds // 3600, seconds % 3600 // 60) end
return string.format("%d:%02d", seconds // 60, seconds % 60)
end
local function fire(space, name, ...)
local args = table.pack(...)
return pcall(function() Remotes.Get(space, name):Fire(table.unpack(args, 1, args.n)) end)
end
local function ask(space, name, ...)
local args, out = table.pack(...), nil
task.spawn(function()
out = table.pack(pcall(function() return Remotes.Get(space, name):Invoke(table.unpack(args, 1, args.n)) end))
end)
local deadline = os.clock() + 8
while not out and os.clock() < deadline do
task.wait(0.05)
end
if not out or not out[1] then return nil end
return table.unpack(out, 2, out.n)
end
local function worked(answer) return type(answer) == "table" and answer.Success == true end
local function reason(answer) return type(answer) == "table" and tostring(answer.Reason or answer.Message or "refused") or "no answer" end
local function char() return LP.Character end
local function root()
local c = char()
return c and c:FindFirstChild("HumanoidRootPart")
end
local function humanoid()
local c = char()
return c and c:FindFirstChildOfClass("Humanoid")
end
local function alive()
if Hub.GoTo then return false end -- a travel button was pressed: whatever runs now stops first
local h = humanoid()
return Hub.Running and root() ~= nil and h ~= nil and h.Health > 0
end
local function flat(a, b) return Vector2.new(a.X - b.X, a.Z - b.Z).Magnitude end
local function waitFor(seconds, test)
local deadline = os.clock() + seconds
while Hub.Running and os.clock() < deadline do
if test() then return true end
task.wait(0.1)
end
return test()
end
local function inArena()
local r = root()
return r ~= nil and r.Position.Y > MEASURED.ArenaY
end
local function trapped()
local c = char()
return c ~= nil and (c:GetAttribute(TrapConfig.TrappedAttribute) == true or c:GetAttribute("Ragdolled") == true)
end
local function training() return LP:GetAttribute(TreadmillConfig.Training.PlayerAttributeName) ~= nil end
local function carrying()
local all = ServerData.Get("Stealing")
return type(all) == "table" and all[tostring(LP.UserId)] or nil
end
local RARITIES = {}
for name in pairs(PacksConfig.DisplayLuckByRarity) do
table.insert(RARITIES, name)
end
for _, stage in ipairs(StageConfig.GetRuntimeStageNames()) do
local rarity = StageConfig.Get(stage).Rarity
if rarity and not table.find(RARITIES, rarity) then table.insert(RARITIES, rarity) end
end
table.sort(RARITIES, function(a, b)
local x, y = RebirthUtil.GetRarityRank(a), RebirthUtil.GetRarityRank(b)
if x == y then return a < b end
return x < y
end)
local function rank(rarity) return table.find(RARITIES, rarity) or 0 end
local function packs() return (data("Inventory") or {}).Packs or {} end
local function isUnit(item) return PacksConfig.IsCharacter(item) end
local function unitRarity(item)
local info = CharacterConfig.Get(item.CharacterName or item.PackName)
return item.Rarity or info and info.Rarity or "Common"
end
local function income(item)
local ok, value = pcall(CharacterConfig.Income, item)
return ok and tonumber(value) or 0
end
local function packIncome(item) return income({ CharacterName = item.PackName, Size = item.Size, Rarity = item.Rarity }) end
local function units(where)
local out = {}
for _, bag in ipairs(where and { where } or { "Placed", "Backpack" }) do
for _, item in pairs(packs()[bag] or {}) do
if type(item) == "table" and item.Id and isUnit(item) then table.insert(out, item) end
end
end
table.sort(out, function(a, b) return income(a) > income(b) end)
return out
end
local function bagPacks()
local out = {}
for _, item in pairs(packs().Backpack or {}) do
if type(item) == "table" and item.Id and not isUnit(item) and item.OpeningCommittedAt == nil then table.insert(out, item) end
end
table.sort(out, function(a, b) return packIncome(a) > packIncome(b) end)
return out
end
local function growing()
local out = {}
for _, item in pairs(packs().Placed or {}) do
if type(item) == "table" and item.Id and not isUnit(item) and item.OpeningCommittedAt == nil then table.insert(out, item) end
end
return out
end
local function unitName(item)
local parts = {}
for _, extra in ipairs({ item.Mutation, item.SecondMutation }) do
table.insert(parts, tostring(extra))
end
table.insert(parts, tostring(item.CharacterName or item.PackName))
return table.concat(parts, " ")
end
local function unitLabel(item) return unitName(item) .. " $" .. short(income(item)) .. "/s #" .. tostring(item.Id):sub(1, 4) end
local function weather() return WeatherConfig.GetActive() end
local function sendWebhook(title, text)
local url = tostring(F("Webhook") or "")
local send = request or http_request
if not (F("WebhookOn") and send and url:find("^https://[%w%.]*discord[%w]*%.com/api/webhooks/")) then return end
local ping = tostring(F("PingId") or ""):match("%d+")
pcall(send, {
Url = url,
Method = "POST",
Headers = { ["Content-Type"] = "application/json" },
Body = HttpService:JSONEncode({
content = F("PingOn") and ping and "<@" .. ping .. ">" or nil,
embeds = { { title = title, description = text, color = 7506394, footer = { text = "VoidHub, Steal an Anime Pack" } } },
}),
})
end
local function worthPosting(rarity, perSecond)
local picks = setOf(F("HookRarities"))
return (next(picks) == nil or picks[rarity]) and (perSecond or 0) >= amount(F("HookIncome"))
end
local function pace()
local h = humanoid()
local run = SpeedConfig.ToWalkSpeed(tonumber(data("Speed")) or 0, data("SlowMode") == true)
return math.max(h and h.WalkSpeed or 16, tonumber(run) or 16) * (F("Pace") or 100) / 100
end
local function leaveTreadmill()
if not training() then return true end
fire("Treadmill", "ExitRequest")
return waitFor(3, function() return not training() end)
end
local STAGES, STAGE_NAMES = {}, {}
for _, key in ipairs(StageConfig.GetRuntimeStageNames()) do
local info = StageConfig.Get(key)
local label = tostring(key):match("%d+") .. ". " .. tostring(info.Text)
table.insert(STAGES, { Key = key, Label = label, Speed = tonumber(info.RecommendedSpeed) or 0 })
table.insert(STAGE_NAMES, label)
end
local function obstacles()
local out, me = {}, root()
if not me then return out end
if F("AvoidTraps") then
local folder = workspace.Game:FindFirstChild("PlayerTraps")
for _, trap in ipairs(folder and folder:GetChildren() or {}) do
if trap:GetAttribute(TrapConfig.OwnerAttribute) ~= LP.UserId and trap:GetAttribute(TrapConfig.ActiveAttribute) ~= false then
local ok, pivot = pcall(trap.GetPivot, trap)
if ok then table.insert(out, { pivot.Position, 11 }) end
end
end
end
if F("JukePlayers") and carrying() then
for _, p in ipairs(Players:GetPlayers()) do
local r = p ~= LP and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
if r then table.insert(out, { r.Position, 20 }) end
end
for _, stage in ipairs(STAGES) do
local folder = workspace.Game.Packs:FindFirstChild(stage.Key)
local guard = folder and folder:FindFirstChild("Enemy")
if guard then table.insert(out, { guard:GetPivot().Position, 28 }) end
end
end
return out
end
local function steer(position, way, list)
local side = Vector3.new(-way.Z, 0, way.X)
local bend = Vector3.zero
for _, o in ipairs(list) do
local off = (o[1] - position) * Vector3.new(1, 0, 1)
local ahead, across = off:Dot(way), off:Dot(side)
if ahead > -3 and ahead < o[2] * 2.2 and math.abs(across) < o[2] then
bend += side * (across >= 0 and -1 or 1) * (1 - math.abs(across) / o[2]) * 2
end
end
if bend.Magnitude < 0.05 then return way end
return (way + bend).Unit
end
local function glide(goal, keep, reach)
local r = root()
if not r or not leaveTreadmill() then return false end
reach = reach or 1.5
local expected, moved = r.Position, 0
local list, listAt = {}, 0
local best, bestAt = math.huge, os.clock()
while alive() and (keep == nil or keep()) do
local dt = math.min(RunService.Heartbeat:Wait(), 0.15)
r = root()
if not r or r.Position.Y < MEASURED.FloorY then return false end
if flat(r.Position, expected) > 25 then return false end
if flat(r.Position, expected) > 6 then
moved += 1
if moved > 6 then return false end
task.wait(0.25)
r = root()
if not r then return false end
end
local offset = Vector3.new(goal.X - r.Position.X, 0, goal.Z - r.Position.Z)
if offset.Magnitude <= reach then
r.AssemblyLinearVelocity = Vector3.new(0, r.AssemblyLinearVelocity.Y, 0)
return true
end
if offset.Magnitude < best - 2 then
best, bestAt = offset.Magnitude, os.clock()
end
if os.clock() - bestAt > 12 then return false end
if trapped() then
expected = r.Position
bestAt = os.clock()
task.wait(0.2)
continue
end
local way, speed = offset.Unit, pace()
if r.Position.X > MEASURED.StartX and not inArena() then
if os.clock() - listAt > 0.2 then
list, listAt = obstacles(), os.clock()
end
if offset.Magnitude > 8 then way = steer(r.Position, way, list) end
end
local step = way * math.min(offset.Magnitude, speed * dt)
local spot = r.Position + step
if r.Position.X > MEASURED.StartX and not inArena() then spot = Vector3.new(spot.X, spot.Y, math.clamp(spot.Z, MEASURED.LaneMinZ - 6, MEASURED.LaneMaxZ + 6)) end
expected = spot
r.CFrame = CFrame.lookAt(spot, spot + way)
r.AssemblyLinearVelocity = Vector3.new(way.X * speed, r.AssemblyLinearVelocity.Y, way.Z * speed)
end
return false
end
local function plotName()
local slot = PlotUtil.GetPlotByUserId(LP.UserId)
return slot and slot.Name
end
local function area()
local name = plotName()
return name and PlotUtil.GetAnimeArea(name)
end
local function onPlot() return PlacementUtil.IsPlayerInOwnedPlot(LP) == true end
local function outside()
local r = root()
return r ~= nil and r.Position.X > MEASURED.StartX + 6 and not inArena()
end
local function goStart(keep) return glide(Vector3.new(MEASURED.StartX, 0, MEASURED.LaneZ), keep, 3) end
local function goHome(keep)
if outside() and not glide(Vector3.new(MEASURED.SafeX, 0, math.clamp(root().Position.Z, -390, -340)), keep, 4) then return false end
local floor = area()
if not floor then return false end
return onPlot() or glide(floor.Position, keep or function() return not onPlot() end, 4) or onPlot()
end
local function stagePlace(key)
local folder = workspace.Game.Packs:FindFirstChild(key)
local spawned = folder and folder:FindFirstChild("SpawnedPacks")
local thing = spawned and spawned:FindFirstChildWhichIsA("Model") or folder and folder:FindFirstChild("Enemy")
return thing and thing:GetPivot().Position
end
local skip = {}
local function stageAllowed(stage)
local picks = setOf(F("Stages"))
if next(picks) then return picks[stage.Label] == true end
return stage == STAGES[1] or (tonumber(data("Speed")) or 0) >= stage.Speed
end
local function packInfo(model)
local info = PacksConfig.Get(model.Name)
if not info then return nil end
local who = CharacterConfig.Get(model.Name)
return PacksConfig.GetDisplayLuck(info), model:GetAttribute("Rarity") or who and who.Rarity or "Common"
end
local function promptSpot(prompt, model)
local holder = prompt and prompt.Parent
if holder and holder:IsA("Attachment") then return holder.WorldPosition end
return holder and holder:IsA("BasePart") and holder.Position or model:GetPivot().Position
end
local seen = { List = {}, At = 0 }
local function trackPacks()
if os.clock() - seen.At < 0.5 then return seen.List end
local out = {}
for _, stage in ipairs(STAGES) do
local folder = workspace.Game.Packs:FindFirstChild(stage.Key)
folder = folder and folder:FindFirstChild("SpawnedPacks")
for _, model in ipairs(folder and folder:GetChildren() or {}) do
local id = model:GetAttribute("PackId")
if id and model.Name ~= "PackAreaRock" and model:IsA("Model") then
local prompt = model:FindFirstChild("StealPrompt", true)
local luck, rarity = packInfo(model)
if luck and (not prompt or prompt.Enabled) then
table.insert(out, {
Model = model,
Id = id,
Prompt = prompt,
Luck = luck,
Rarity = rarity,
Income = packIncome({ PackName = model.Name, Size = model:GetScale() / (model:GetAttribute("AuthoredModelScale") or 1), Rarity = rarity }),
Stage = stage,
Position = promptSpot(prompt, model),
})
end
end
end
end
seen.List, seen.At = out, os.clock()
return out
end
local function stealTarget()
local r = root()
if not r then return nil end
local picks, least, poorest, first = setOf(F("Rarities")), amount(F("MinLuck")), amount(F("MinIncome")), F("TakeFirst")
local best, bestScore
for _, p in ipairs(trackPacks()) do
if p.Model.Parent and (skip[p.Id] or 0) < os.clock() and stageAllowed(p.Stage) and p.Luck >= least and p.Income >= poorest and (next(picks) == nil or picks[p.Rarity]) then
local far = flat(p.Position, r.Position)
local score = (first == "Highest Luck" and p.Luck * 1e5 or first ~= "Nearest" and p.Income * 100 or 0) - far
if not best or score > bestScore then
best, bestScore = p, score
end
end
end
return best
end
local function night() return NightUtil.IsActive() == true end
local function nightEnds()
local folder = NightUtil.GetFolder()
return folder and tonumber(folder:GetAttribute("NightPhaseEndsAt")) or 0
end
local function bringHome()
local load = carrying()
if not load then return end
Hub.Busy = "Bringing " .. tostring(load.PackName) .. " home"
local still = function() return carrying() ~= nil end
glide(Vector3.new(MEASURED.SafeX, 0, math.clamp(root().Position.Z, -390, -340)), still, 4)
if carrying() then goHome(still) end
waitFor(2, function() return carrying() == nil end)
for _, item in ipairs(bagPacks()) do
if item.Id == load.Id then
count("Stolen")
log("Got " .. tostring(load.PackName) .. " (" .. tostring(load.Rarity) .. ")")
local perSecond = packIncome(load)
if F("HookStolen") and worthPosting(load.Rarity, perSecond) then sendWebhook("Pack stolen", "**" .. tostring(load.PackName) .. "**\nRarity: " .. tostring(load.Rarity) .. "\nAbout $" .. short(perSecond) .. "/s") end
return
end
end
end
local function holdPrompt(prompt, done)
local began = false
local watch = prompt.PromptButtonHoldBegan:Connect(function() began = true end)
for _ = 1, 4 do
if done() or not (alive() and prompt.Parent and prompt.Enabled) then break end
prompt:InputHoldBegin()
if waitFor(0.4, function() return began end) then
waitFor(prompt.HoldDuration + 0.9, function() return done() or trapped() or not (alive() and prompt.Parent and prompt.Enabled) end)
pcall(prompt.InputHoldEnd, prompt)
break
end
pcall(prompt.InputHoldEnd, prompt)
task.wait(0.15)
end
watch:Disconnect()
return waitFor(0.6, done)
end
local function steal(target)
Hub.Busy = "Going to " .. target.Model.Name .. " (" .. target.Rarity .. ")"
local model = target.Model
local there = function()
if carrying() or night() or not model.Parent then return false end
local prompt = model:FindFirstChild("StealPrompt", true)
return F("AutoSteal") and (not prompt or prompt.Enabled)
end
if not outside() and root().Position.X < MEASURED.SafeX and not goStart(there) then return end
if not glide(target.Position - Vector3.new(4, 0, 0), there, 2) then
if not carrying() then skip[target.Id] = os.clock() + 8 end
return
end
waitFor(1.5, function() return model:FindFirstChild("StealPrompt", true) ~= nil end)
local prompt = model:FindFirstChild("StealPrompt", true)
if not (prompt and prompt.Enabled and alive()) then
skip[target.Id] = os.clock() + 15
return
end
Hub.Busy = "Stealing " .. model.Name
holdPrompt(prompt, function() return carrying() ~= nil end)
if carrying() then
bringHome()
else
skip[target.Id] = os.clock() + 10
end
end
local function freeSpots(item)
local floor, name, out = area(), plotName(), {}
local shape = floor and HatcheryUtil.GetPlacementFootprint(item)
if not shape then return out end
local turn = PlotUtil.GetFrontRotation(name)
local top = floor.Position.Y + floor.Size.Y / 2
local edge = math.max(shape.Size.X, shape.Size.Z) / 2 + 1
for z = -floor.Size.Z / 2 + edge, floor.Size.Z / 2 - edge, 2.5 do
for x = -floor.Size.X / 2 + edge, floor.Size.X / 2 - edge, 2.5 do
local spot = (floor.CFrame * CFrame.new(x, 0, z)).Position
spot = Vector3.new(spot.X, top, spot.Z)
local box, size = HatcheryUtil.GetPlacementBox(shape, spot, turn)
if not HatcheryUtil.OverlapsPlacedModels(box, size) then table.insert(out, spot) end
end
end
return out
end
local placeAgain = 0
local function holdPack(id)
for _, bag in ipairs({ char(), LP:FindFirstChildOfClass("Backpack") }) do
for _, tool in ipairs(bag:GetChildren()) do
if tool:IsA("Tool") and tool:GetAttribute("PackId") == id then
if tool.Parent ~= char() then humanoid():EquipTool(tool) end
return waitFor(1, function() return tool.Parent == char() end) and task.wait(0.3)
end
end
end
end
local function placeAll()
Hub.Busy = "Placing packs"
if not goHome(function() return not onPlot() and carrying() == nil end) then return end
task.wait(0.4)
local placed = false
for _, item in ipairs(bagPacks()) do
if not (alive() and F("AutoPlace") and onPlot()) then return end
local spots = freeSpots(item)
if #spots > 0 then holdPack(item.Id) end
for try = 0, math.min(#spots, 5) - 1 do
local answer = ask("Packs", "PlaceOwned", { PackId = item.Id, Position = spots[1 + math.floor(try * (#spots - 1) / 4)] })
if worked(answer) then
placed = true
count("Placed")
Hub.PlaceNote = "placed " .. tostring(item.PackName)
break
end
Hub.PlaceNote = "refused, " .. reason(answer)
local why = reason(answer)
if why ~= "OVERLAPS_PACK" and why ~= "NOT_IN_PLOT" then break end
task.wait(why == "NOT_IN_PLOT" and 0.8 or 0.3)
end
if #spots == 0 then Hub.PlaceNote = "no room for " .. tostring(item.PackName) end
task.wait(0.3)
end
pcall(function() humanoid():UnequipTools() end)
if not placed then placeAgain = os.clock() + 45 end
end
local Tower = { Raids = {}, Live = {}, Active = false, Floor = 0 }
local TOWERS = {}
for i, key in ipairs(TowerConfig.Order) do
TOWERS[i] = i .. ". " .. tostring(StageConfig.Get(key).Text) .. " (" .. tostring(TowerConfig.Towers[key].Difficulty) .. ")"
end
local DUNGEONS = {}
for name in pairs(TowerConfig.Dungeons) do
table.insert(DUNGEONS, name)
end
for _, raid in ipairs(config("RaidMenuConfig").Raids) do
table.insert(DUNGEONS, raid.Name)
Tower.Raids[raid.Name] = true
end
table.sort(DUNGEONS)
New.Modes = {}
for _, mode in ipairs(New.Raid.List) do
table.insert(New.Modes, mode.Name)
end
local function rewardText(rewards)
local parts = {}
for _, r in pairs(type(rewards) == "table" and rewards or {}) do
if type(r) == "table" then
table.insert(parts, tostring(r.DisplayName or r.Name or r.Kind or "reward") .. (r.Amount and " x" .. tostring(r.Amount) or ""))
else
table.insert(parts, tostring(r))
end
end
return table.concat(parts, ", ")
end
local listen = Remotes.Get("Towers", "Event"):Connect(function(event)
if type(event) ~= "table" then return end
if event.Kind == "Enter" then
Tower.Active, Tower.Live, Tower.Floor = true, {}, 0
elseif event.Kind == "Floor" then
Tower.Floor = tonumber(event.Floor) or 0
elseif event.Kind == "Cleared" then
count("Floors")
local text = rewardText(event.Rewards)
if text ~= "" then
log("Tower floor " .. tostring(event.Floor) .. ": " .. text)
if F("HookTower") then sendWebhook("Tower reward", "Floor " .. tostring(event.Floor) .. "\n" .. text) end
end
elseif event.Kind == "Defeat" then
log("The team fell on floor " .. tostring(event.Floor))
elseif event.Kind == "Ended" then
Tower.Active, Tower.Live = false, {}
end
end)
if listen then conn(listen) end
listen = Remotes.Get("Towers", "State"):Connect(function(raw)
if typeof(raw) ~= "buffer" or buffer.len(raw) % 12 ~= 0 then return end
local live = {}
for at = 0, buffer.len(raw) - 12, 12 do -- 12 bytes each: id, x, z, turn. Ids above 100 are enemies
local id = buffer.readu16(raw, at)
if id > 100 then live[id] = Vector3.new(buffer.readf32(raw, at + 2), 0, buffer.readf32(raw, at + 6)) end
end
Tower.Live, Tower.SeenAt = live, os.clock()
end)
if listen then conn(listen) end
local function leaveTower()
if not (Tower.Active or inArena()) then return true end
fire("Towers", "Exit")
return waitFor(12, function() return not Tower.Active and not inArena() end)
end
local function bestTeam()
local ids = {}
for _, unit in ipairs(units()) do
if #ids < TowerConfig.TeamSize then table.insert(ids, unit.Id) end
end
return ids
end
local function askDungeon(name, value)
local answer
for _ = 1, 5 do
answer = ask("DungeonParty", name, value)
if worked(answer) or not reason(answer):find("Slow down") then break end
task.wait(1.5)
end
return answer
end
local function enterDungeon()
local team = bestTeam()
if #team == 0 then return log("Dungeon: you have no anime") end
for _, step in ipairs({ { "SetTeam", team }, { "Open", Tower.Raids[F("Dungeon")] and New.Raid.Party(F("Dungeon"), F("RaidMode")) or F("Dungeon") }, { "Start" } }) do
local answer = askDungeon(step[1], step[2])
if not worked(answer) then return log("Dungeon: " .. reason(answer)) end
task.wait(1)
end
log("Dungeon: going in")
end
local function runTower(want)
if not (Tower.Active and inArena()) then
local team = bestTeam()
if #team == 0 then return end
if outside() and not goStart() then return end
if not leaveTreadmill() then return end
local key = TowerConfig.Order[tonumber(tostring(F("Tower") or ""):match("^(%d+)")) or 1]
Hub.Busy = "Starting the tower"
local answer = ask("Towers", "Start", { Tower = key, Ids = team, Auto = false })
if not worked(answer) then
log("Tower: " .. reason(answer))
Hub.TowerAgain = os.clock() + 20
return
end
if not waitFor(6, function() return Tower.Active and inArena() end) then return end
task.wait(1)
end
local target, told = nil, 0
while alive() and Tower.Active and want() do
task.wait(0.1)
Hub.Busy = "Tower floor " .. Tower.Floor
local r = root()
if not r or r.Position.Y < MEASURED.ArenaY then break end
local here = r.Position * Vector3.new(1, 0, 1)
if not Tower.Live[target] then
target, told = nil, 0
local near = math.huge
for id, spot in pairs(Tower.Live) do
local far = (spot - here).Magnitude
if far < near then
target, near = id, far
end
end
end
local spot = target and Tower.Live[target]
if spot and (spot - here).Magnitude < 900 then
if (spot - here).Magnitude > MEASURED.TowerReach + 15 then
local stop = spot - (spot - here).Unit * MEASURED.TowerReach
glide(stop, function() return Tower.Active and Tower.Live[target] ~= nil and inArena() end, 3)
end
if os.clock() - told > 1.5 then
fire("Towers", "Target", target)
told = os.clock()
end
end
end
if Tower.Active and not want() then leaveTower() end
waitFor(5, function() return not inArena() end)
end
local function treadmillSeat()
local machine = TreadmillUtil.GetMachine(LP.UserId)
return machine and TreadmillUtil.GetSeat(machine)
end
local function train()
if training() then
Hub.Busy = "Training"
task.wait(0.3)
return
end
local seat = treadmillSeat()
if outside() and not goHome() then return end
if not seat then
task.wait(1)
return
end
Hub.Busy = "Going to the treadmill"
glide(seat.Position, function() return not training() end, 1)
waitFor(1.5, training)
end
listen = Remotes.Get("Treadmill", "Boost"):Connect(function(code)
if not F("AutoBoost") then return end
task.wait(0.25 + math.random() * 0.35)
fire("Treadmill", "Boost", code)
count("Boosts")
end)
if listen then conn(listen) end
local giftSkip = {}
local function giftPrompt(model) return model:FindFirstChild("GiftPrompt", true) end
local function nextGift()
local folder, r = workspace:FindFirstChild("ChristmasGifts"), root()
local best, near = nil, math.huge
local reach = 0
for _, stage in ipairs(STAGES) do
if (tonumber(data("Speed")) or 0) >= stage.Speed then
local place = stagePlace(stage.Key)
if place then reach = math.max(reach, place.X + 80) end
end
end
for _, model in ipairs(folder and r and folder:GetChildren() or {}) do
local id, prompt = model:GetAttribute("GiftId"), giftPrompt(model)
local landed = (tonumber(model:GetAttribute("LandAt")) or 0) <= now()
if (id or prompt) and landed and (giftSkip[model] or 0) < os.clock() then
local spot = model:GetPivot().Position
local far = flat(spot, r.Position)
if far < near and spot.X < reach then
best, near = model, far
end
end
end
return best
end
local function carryingGift() return LP:GetAttribute("CarryingGift") ~= nil end
local function takeGift(model)
Hub.Busy = "Getting a Christmas gift"
local spot = model:GetPivot().Position
local there = function() return model.Parent ~= nil and not carryingGift() and carrying() == nil end
if not outside() and root().Position.X < MEASURED.SafeX and not goStart(there) then return end
if not glide(spot - Vector3.new(3, 0, 0), there, 2) then
giftSkip[model] = os.clock() + 8
return
end
local prompt = giftPrompt(model)
if prompt then holdPrompt(prompt, carryingGift) end
if not carryingGift() then giftSkip[model] = os.clock() + 10 end
end
local function bringGift()
Hub.Busy = "Bringing the gift home"
goHome(carryingGift)
if not waitFor(2, function() return not carryingGift() end) then return end
count("Gifts")
end
local JOBS = { "Steal", "Tower", "Treadmill" }
local function jobWants(name)
if name == "Steal" then
if not F("AutoSteal") then return false end
if night() then return F("NightLine") == true end
return stealTarget() ~= nil
elseif name == "Tower" then
return F("AutoTower") == true and (Hub.TowerAgain or 0) < os.clock() and #units() > 0
end
return F("AutoTreadmill") == true and TreadmillUtil.GetMachine(LP.UserId) ~= nil
end
local function jobTime(name) return ((name == "Steal" and F("StealMinutes") or name == "Tower" and F("TowerMinutes") or F("TrainMinutes")) or 5) * 60 end
local rotation = { Name = nil, Until = 0 }
local function pickJob()
local order = F("Order")
if type(order) ~= "table" or #order == 0 then order = JOBS end
if not F("Rotate") then
for _, name in ipairs(order) do
if jobWants(name) then return name end
end
return nil
end
if rotation.Name and os.clock() < rotation.Until and jobWants(rotation.Name) then return rotation.Name end
local at = table.find(order, rotation.Name) or 0
for step = 1, #order do
local name = order[(at + step - 1) % #order + 1]
if jobWants(name) then
rotation.Name, rotation.Until = name, os.clock() + jobTime(name)
return name
end
end
return nil
end
local jobChecked, jobNow = 0, nil
local function stillJob(name)
if os.clock() - jobChecked > 1 then
jobChecked, jobNow = os.clock(), pickJob()
end
return jobNow == name
end
local jobs = {
{ "Trapped", trapped, function() task.wait(0.2) end },
{ "Carrying", function() return carrying() ~= nil and F("AutoSteal") end, bringHome },
{ "Gift", carryingGift, bringGift },
{
"Tower running",
function() return Tower.Active and inArena() and F("AutoTower") end,
function()
runTower(function() return F("AutoTower") and stillJob("Tower") end)
end,
},
{
"Left in the arena",
function() return inArena() and not Tower.Active end,
function()
Hub.Busy = "Leaving the arena"
if not waitFor(4, function() return Tower.Active or not inArena() end) then leaveTower() end
end,
},
{ "Placing packs", function() return F("AutoPlace") and placeAgain < os.clock() and not inArena() and #bagPacks() > 0 end, placeAll },
{
"Treadmill upgrade",
function()
if not F("UpTreadmill") or inArena() or (Hub.UpgradeAgain or 0) > os.clock() then return false end
local price = TreadmillConfig.GetPriceForNextLevel(data("TreadmillLevel"))
return price ~= nil and (tonumber(data("Cash")) or 0) >= price
end,
function()
Hub.Busy = "Upgrading the treadmill"
Hub.UpgradeAgain = os.clock() + 1
local place = TreadmillUtil.GetPlacement(LP.UserId)
local button = place and place:FindFirstChild("TreadmillUpgrade")
if not button then return end
local spot = button:GetPivot().Position
if flat(spot, root().Position) > TreadmillConfig.Upgrade.InteractionDistanceStuds - 4 then
if outside() and not goHome() then return end
glide(spot, nil, 10)
end
local answer = ask("Treadmill", "Upgrade", {})
if worked(answer) then
count("TreadmillUps")
log("Treadmill upgraded")
else
Hub.UpgradeAgain = os.clock() + 15
Hub.UpgradeNote = reason(answer)
end
end,
},
{ "Christmas gifts", function() return F("AutoGifts") and not inArena() and not night() and nextGift() ~= nil end, function() takeGift(nextGift()) end },
{
"Work",
function()
Hub.Job = not inArena() and pickJob() or nil
return Hub.Job ~= nil
end,
function()
if Hub.Job == "Steal" then
if night() then
Hub.Busy = "At the start line, day in " .. clock(nightEnds() - now())
if flat(root().Position, Vector3.new(MEASURED.StartX, 0, MEASURED.LaneZ)) > 5 then goStart(night) end
task.wait(0.1)
else
local target = stealTarget()
if target then steal(target) end
end
elseif Hub.Job == "Tower" then
runTower(function() return F("AutoTower") and stillJob("Tower") end)
else
train()
end
end,
},
}
task.spawn(function()
while Hub.Running do
task.wait(0.05)
local go = Hub.GoTo
Hub.GoTo = nil
if go then
Hub.Busy = "Travelling"
pcall(go)
end
if alive() and Window then
local ran = false
for _, job in ipairs(jobs) do
local ok, want = pcall(job[2])
if not ok then
Hub.LastError = job[1] .. " check: " .. tostring(want)
elseif want then
ran = true
local fine, err = pcall(job[3])
if not fine then
Hub.LastError = job[1] .. ": " .. tostring(err)
log("Error in " .. job[1])
task.wait(1)
end
break
end
end
if not ran then
Hub.Busy = "Idle"
task.wait(0.2)
end
end
end
end)
local function loop(seconds, fn)
task.spawn(function()
while Hub.Running do
if Window then
local ok, err = pcall(fn)
if not ok then Hub.LastError = tostring(err) end
end
task.wait(seconds)
end
end)
end
do
local openWait = {}
loop(1, function()
if not F("AutoOpen") then return end
if F("OpenWeather") then
local active, picks = weather(), setOf(F("Weathers"))
if not active or next(picks) and not picks[active] then return end
end
for _, item in ipairs(growing()) do
if (tonumber(item.GrowthEndsAt) or math.huge) <= now() and (openWait[item.Id] or 0) < os.clock() then
openWait[item.Id] = os.clock() + 6
if worked(ask("Packs", "OpenOwned", item.Id)) then
count("Opened")
task.spawn(function()
task.wait(4)
for _, unit in ipairs(units()) do
if unit.Id == item.Id then
local perSecond, rarity = income(unit), unitRarity(unit)
log("Opened " .. unitName(unit) .. ", $" .. short(perSecond) .. "/s")
if F("HookOpened") and worthPosting(rarity, perSecond) then sendWebhook("Pack opened", "**" .. unitName(unit) .. "**\nRarity: " .. rarity .. "\n$" .. short(perSecond) .. "/s") end
end
end
end)
task.wait(0.6)
end
end
end
end)
end
do
local lastTeam = ""
loop(4, function()
if not F("EquipBest") then return end
local ids = {}
for _, unit in ipairs(units()) do
table.insert(ids, unit.Id .. math.floor(income(unit)))
end
local key = table.concat(ids, ",") .. "|" .. tostring(data("BaseUpgradeLevel")) .. tostring(data("Rebirths"))
if key == lastTeam or #ids == 0 then return end
if worked(ask("Packs", "EquipBest", {})) then lastTeam = key end
end)
end
local function sellList()
local limit, picks, out = amount(F("SellBelow")), setOf(F("SellRarities")), {}
if limit <= 0 and next(picks) == nil then return out end
for _, unit in ipairs(units("Backpack")) do
local cheap = limit <= 0 or income(unit) < limit
if cheap and (next(picks) == nil or picks[unitRarity(unit)]) and unit.Locked ~= true and not setOf(F("FusePicks"))[unit.CharacterName] then
table.insert(out, unit.Id)
if #out >= SellConfig.MaxItems then break end
end
end
return out
end
loop(6, function()
if not F("AutoSell") then return end
local list = sellList()
if #list > 0 and worked(ask("Economy", "SellItems", list)) then
count("Sold", #list)
log("Sold " .. #list .. " anime")
end
end)
local FUSE_STEPS = { "No Mutation" }
for _, name in ipairs(MutationConfig.Order) do
if MutateConfig.Upgrades[name] then table.insert(FUSE_STEPS, name) end
end
local function fuseGroups()
local groups, picks, steps, limit = {}, setOf(F("FusePicks")), setOf(F("FuseMutations")), amount(F("FuseBelow"))
for _, unit in ipairs(units(not F("FuseEquipped") and "Backpack" or nil)) do
local mutation = unit.Mutation
local known = mutation == nil or MutateConfig.Upgrades[mutation] ~= nil
if known and unit.Locked ~= true and unit.CharacterName and (F("FuseAll") or picks[unit.CharacterName]) and (next(steps) == nil or steps[mutation or "No Mutation"]) and (limit <= 0 or income(unit) < limit) then
local key = unit.CharacterName .. "|" .. tostring(mutation)
groups[key] = groups[key] or {}
table.insert(groups[key], unit)
end
end
local out = {}
for _, list in pairs(groups) do
if #list >= MutateConfig.Slots then
table.sort(list, function(a, b) return (tonumber(a.Weight) or 0) > (tonumber(b.Weight) or 0) end)
table.insert(out, { list[1], list[#list - 1], list[#list] })
end
end
table.sort(out, function(a, b) return income(a[1]) > income(b[1]) end)
return out
end
local function fusePrediction(group)
local unit = group[1]
local text = unit.CharacterName .. " " .. short(unit.Weight) .. " KG becomes "
if unit.Mutation then return text .. MutateConfig.Upgrades[unit.Mutation] end
local total, parts = 0, {}
for _, chance in ipairs(MutateConfig.Chances) do
total += chance.Weight
end
for i = 1, 3 do
local chance = MutateConfig.Chances[i]
table.insert(parts, chance.Mutation .. " " .. math.floor(100 * chance.Weight / total + 0.5) .. "%")
end
return text .. table.concat(parts, ", ")
end
local function fuseOne()
local group = fuseGroups()[1]
if not group then return false, "no three of the same" end
local answer = ask("Mutate", "Fuse", { group[1].Id, group[2].Id, group[3].Id })
if not worked(answer) then return false, reason(answer) end
count("Fused")
local made = answer.Character
log("Fused " .. tostring(group[1].CharacterName) .. (type(made) == "table" and made.Mutation and " into " .. made.Mutation or ""))
return true
end
loop(2, function()
if not F("AutoFuse") or #fuseGroups() == 0 then return end
local ok, why = fuseOne()
Hub.FuseNote = ok and "working" or why
if not ok then task.wait(8) end
end)
loop(3, function()
if not F("AutoMerge") then return end
local first = {}
for _, item in ipairs(bagPacks()) do
if first[item.PackName] then
local answer = ask("Mutate", "MergeAll", item.Id)
if worked(answer) then
count("Merged")
log("Merged " .. tostring(item.PackName) .. " packs")
else
Hub.MergeNote = reason(answer)
task.wait(10)
end
return
end
first[item.PackName] = true
end
end)
local function rollPool()
local pool = units(F("RollEquipped") and "Placed" or nil)
local picks = setOf(F("RollOn"))
if next(picks) == nil then return pool end
local out = {}
for _, unit in ipairs(pool) do
if picks[unitLabel(unit)] or picks[unit.CharacterName] then table.insert(out, unit) end
end
return out
end
do
local ROLLS = {
{ Flag = "AutoGrade", Space = "Grades", Field = "Grade", Stop = "StopGrades", Config = GradeConfig },
{ Flag = "AutoTrait", Space = "Traits", Field = "Trait", Stop = "StopTraits", Config = TraitConfig },
{ Flag = "AutoXmasGrade", Space = "ChristmasGrades", Field = "Grade", Stop = "StopXmasGrades", Config = New.Grades, Note = "XmasGradeNote" },
{ Flag = "AutoXmasTrait", Space = "ChristmasTraits", Field = "Trait", Stop = "StopXmasTraits", Config = New.Traits, Note = "XmasTraitNote" },
}
for _, roll in ipairs(ROLLS) do
task.spawn(function()
while Hub.Running do
task.wait(math.max(0.35, (roll.Config.RateLimit or 0) + 0.1))
local stop, keep = setOf(F(roll.Stop)), {}
for _, other in ipairs(ROLLS) do
if other.Field == roll.Field then
for name in pairs(setOf(F(other.Stop))) do
keep[name] = true
end
end
end
local note = "off"
if F(roll.Flag) then
local cost, have = roll.Config.RollCost, tonumber(data(roll.Config.DataName)) or 0
local target
for _, unit in ipairs(rollPool()) do
if not keep[unit[roll.Field] or ""] then
target = unit
break
end
end
if next(stop) == nil then
note = "pick where to stop"
elseif not target then
note = "done"
elseif have < cost then
note = "needs " .. cost .. ", has " .. short(have)
task.wait(2)
else
local answer = ask(roll.Space, "Roll", target.Id)
if worked(answer) then
count(roll.Field .. "s")
local got = answer[roll.Field]
note = unitName(target) .. ": " .. tostring(got)
if stop[got] then
log(unitName(target) .. " got " .. roll.Field:lower() .. " " .. tostring(got))
if F("HookRolls") then sendWebhook(roll.Field .. " hit", "**" .. unitName(target) .. "** got **" .. tostring(got) .. "**") end
end
else
note = reason(answer)
task.wait(3)
end
end
end
Hub[roll.Note or roll.Field .. "Note"] = note
end
end)
end
end
function New.held(id)
local item = New.Items.Get(id)
return item and tonumber(New.Items.GetPlayerCount(LP, item)) or 0
end
do
local function sleepers()
local out, picks = {}, setOf(F("AwakenPicks"))
for _, unit in ipairs(units()) do
if New.Awaken.FormOf(unit.CharacterName) and New.Awaken.CanAwaken(unitRarity(unit)) and (next(picks) == nil or picks[unit.CharacterName]) then table.insert(out, unit) end
end
return out
end
loop(3, function()
if not F("AutoAwaken") then return end
local unit, cores, have = sleepers()[1], math.min(F("AwakenCores") or 1, New.Awaken.MaxCores()), New.held(New.Awaken.Core)
if not unit then
Hub.AwakenNote = "no anime that can awaken"
elseif have < cores then
Hub.AwakenNote = "needs " .. cores .. " cores, has " .. have
else
local answer = ask("Awaken", "Awaken", { Target = unit.Id, Cores = cores })
if worked(answer) then
count("AwakenTries")
Hub.AwakenNote = unitName(unit) .. (answer.Awakened and " awakened!" or " did not awaken")
if answer.Awakened then
log(unitName(unit) .. " awakened")
if F("HookRolls") then sendWebhook("Awakened", "**" .. unitName(unit) .. "** awakened") end
end
else
Hub.AwakenNote = reason(answer)
task.wait(6)
end
end
end)
function New.fragments()
local total = 0
for _, piece in ipairs(New.Craft.Fragments) do
total += math.max(New.held(piece.Id), 0)
end
return total
end
loop(4, function()
if not F("AutoCraft") then return end
local have = New.fragments()
if have < New.Craft.Slots then
Hub.CraftNote = "needs " .. New.Craft.Slots .. " fragments, has " .. have
return
end
local answer = ask("Craft", "SpinAll", { Machine = New.Craft.Current })
if worked(answer) then
count("Crafts", tonumber(answer.Spins) or 1)
Hub.CraftNote = "best was " .. tostring(answer.Best)
log("Craft Machine: " .. tostring(answer.Spins or 1) .. " spins, best " .. tostring(answer.Best))
else
Hub.CraftNote = reason(answer)
task.wait(8)
end
end)
loop(3, function()
if not F("AutoSize") then return end
if New.held("SizeModifier") < 1 then
Hub.SizeNote = "you have no Size Modifier"
return
end
local picks = setOf(F("SizePicks"))
for _, unit in ipairs(units()) do
if (next(picks) == nil or picks[unit.CharacterName]) and not New.Size.IsBiggest(unit) then
local before = tonumber(unit.Weight) or 0
local answer = ask("Items", "UseModifier", { Id = "SizeModifier", Target = unit.Id })
if worked(answer) then
task.wait(1)
local after = before
for _, same in ipairs(units()) do
if same.Id == unit.Id then after = tonumber(same.Weight) or before end
end
Hub.SizeNote = unitName(unit) .. ", " .. short(before) .. " to " .. short(after) .. " KG"
log("Size Modifier: " .. Hub.SizeNote)
else
Hub.SizeNote = reason(answer)
task.wait(6)
end
return
end
end
Hub.SizeNote = "no anime that can grow"
end)
end
local function cash() return tonumber(data("Cash")) or 0 end
loop(2, function()
if F("UpBase") then
local price = BaseUpgradeConfig.GetPriceForNextLevel(data("BaseUpgradeLevel"))
if price and cash() >= price and worked(ask("BaseUpgrade", "Purchase", {})) then
log("Base upgraded")
task.wait(1)
end
end
if F("AutoRebirth") and (tonumber(data("Speed")) or 0) >= RebirthUtil.GetRequirement(tonumber(data("Rebirths")) or 0) then
if worked(ask("Rebirth", "Request")) then
count("Rebirths")
log("Rebirth done")
end
task.wait(3)
end
end)
loop(3, function()
if not F("UpLuck") then return end
local save = 0
if F("UpBase") then save = math.max(save, BaseUpgradeConfig.GetPriceForNextLevel(data("BaseUpgradeLevel")) or 0) end
if F("UpTreadmill") then save = math.max(save, TreadmillConfig.GetPriceForNextLevel(data("TreadmillLevel")) or 0) end
local price = LuckConfig.GetPrice(tonumber(data("HatchLuckLevel")) or 1)
if type(price) ~= "number" or price > cash() or price > (F("LuckShare") or 5) / 100 * math.max(save, cash()) then return end
ask("LuckMachine", "Upgrade", "One")
end)
loop(5, function()
local auras = data("Auras") or {}
local owned = auras.Owned or {}
if F("BuyAura") then
local best, bestOwned = nil, 0
for _, aura in ipairs(AurasConfig.Ordered) do
if owned[aura.Id] then bestOwned = math.max(bestOwned, aura.SpeedMultiplier or 0) end
if not owned[aura.Id] and aura.CashPrice and aura.CashPrice <= cash() and (not best or aura.SpeedMultiplier > best.SpeedMultiplier) then best = aura end
end
if best and best.SpeedMultiplier > bestOwned and worked(ask("Auras", "Purchase", best.Id)) then
log("Bought " .. best.DisplayName)
task.wait(1)
end
end
if F("BestAura") then
local best
for _, aura in ipairs(AurasConfig.Ordered) do
if owned[aura.Id] and (not best or (aura.SpeedMultiplier or 0) > (best.SpeedMultiplier or 0)) then best = aura end
end
if best and auras.Equipped ~= best.Id then ask("Auras", "Equip", best.Id) end
end
local coaches = data("Coaches") or {}
local function strength(id)
local entry, mutation = CoachUtil.Get(id)
return entry and CoachUtil.GetEntryMultiplier(entry, mutation) or 0
end
if F("BuyCoach") then
local top = 0
for id in pairs(coaches.Owned or {}) do
top = math.max(top, strength(id))
end
local best
for _, coach in ipairs(CoachUtil.GetAll()) do
if
type(coach.Price) == "number"
and coach.Price <= cash()
and strength(coach.Id) > top
and CoachUtil.GetRemaining(coaches, coach, CoachUtil.GetWindow(now())) > 0
and (not best or strength(coach.Id) > strength(best.Id))
then
best = coach
end
end
if best and worked(ask("Coaches", "Purchase", best.Id)) then
log("Bought coach " .. best.Name)
task.wait(1)
end
end
if F("BestCoach") then
local best
for id in pairs(coaches.Owned or {}) do
if CoachUtil.IsOwned(coaches, id) and (not best or strength(id) > strength(best)) then best = id end
end
if best and coaches.Equipped ~= best then ask("Coaches", "Equip", best) end
end
end)
do
local CLAIM_ORDER = { false }
for _, name in ipairs(MutationConfig.Order) do
table.insert(CLAIM_ORDER, name)
end
loop(20, function()
if not F("ClaimIndex") then return end
for _, mutation in ipairs(CLAIM_ORDER) do
local ok, _, amountClaimed = ask("Index", "ClaimReward", nil, nil, mutation or nil)
if ok == true and (tonumber(amountClaimed) or 0) > 0 then
count("Index", tonumber(amountClaimed))
log("Index: " .. tostring(amountClaimed) .. " " .. (mutation or "normal") .. " rewards")
end
task.wait(0.4)
end
end)
end
loop(300, function()
if not F("ClaimFree") then return end
local daily = ask("Daily", "Claim")
if worked(daily) then log("Daily reward taken") end
if ask("Offline", "Claim") == true then log("Offline cash taken") end
if data("GroupRewardClaimed") ~= true and ask("FreeGift", "Claim") == true then log("Free gift taken") end
end)
loop(3, function()
if not F("OpenGifts") then return end
for _, bag in ipairs({ LP:FindFirstChildOfClass("Backpack"), char() }) do
for _, tool in ipairs(bag:GetChildren()) do
local id = tool:IsA("Tool") and tool:GetAttribute("ChristmasGiftId")
if type(id) == "string" then
local answer = ask("Christmas", "OpenGift", id)
if worked(answer) then
log("Opened a Christmas gift")
else
Hub.GiftNote = reason(answer)
task.wait(8)
end
return
end
end
end
end)
local CODES = {
"UPDATE65",
"IceGrades",
"FrozenTraits",
"BoundlessCraft",
"AwakenMe",
"MerryChristmas",
"SantaGifts",
"ShinyGems",
"LetItSnow",
"DragonBolls",
"KrampusIsHere",
}
local function redeemCodes()
local used = data("RedeemedCodes") or {}
for _, code in ipairs(CODES) do
if not (used[code] or used[code:upper()] or table.find(used, code)) then
local answer = ask("Codes", "Redeem", code)
log("Code " .. code .. ": " .. (worked(answer) and "redeemed" or reason(answer)))
task.wait(1.5)
end
end
end
local POTIONS = {}
for _, item in pairs(ItemConfig.Items) do
if item.Potion and not table.find(POTIONS, item.Potion) then table.insert(POTIONS, item.Potion) end
end
table.sort(POTIONS)
loop(10, function()
if F("BestGear") then ask("Items", "EquipBest") end
if not F("UsePotions") then return end
local picks, best = setOf(F("Potions")), {}
for id, have in pairs((data("Cosmetics") or {}).Owned or {}) do
local item = ItemConfig.Get(id)
local kind = item and item.Potion
if kind and (tonumber(have) or 0) > 0 and (picks[kind] or next(picks) == nil and not kind:find("Dungeon")) and (not best[kind] or (item.Multiplier or 0) > (best[kind].Multiplier or 0)) then best[kind] = item end
end
for kind, item in pairs(best) do
local running = (data("Potions") or {})[kind]
if not running or (tonumber(running.EndsAt) or 0) <= now() then
local answer = ask("Items", "UseAmount", { Id = item.Id, Amount = 1 })
if worked(answer) then log("Used " .. tostring(item.DisplayName)) end
task.wait(1)
end
end
end)
local BANNERS, TIERS = {}, {}
do
local PURSE = { StarShard = "Shards", Essence = "Essence", GoldenSeal = "Seals", MoonShard = "Moon", BloodMoonShard = "BloodMoon" }
for _, banner in ipairs(SummonConfig.Banners) do
table.insert(BANNERS, banner.Id)
end
for _, tier in ipairs(SummonConfig.Tiers) do
table.insert(TIERS, tier.Id)
end
loop(4, function()
if not F("AutoSummon") then return end
local state = ask("Summon", "State")
if type(state) ~= "table" then return end
local rolls = tonumber(F("SummonCount")) or 1
local coin, cost = SummonConfig.GetCost(SummonConfig.GetBanner(F("Banner")), F("SummonTier"), rolls, false)
local have = tonumber(state[PURSE[coin] or ""]) or 0
if have >= cost then
local answer = ask("Summon", "Roll", { Count = rolls, Tier = F("SummonTier"), Banner = F("Banner") })
if worked(answer) then
count("Summons", rolls)
log("Summoned " .. rolls .. "x on " .. tostring(F("Banner")))
end
Hub.SummonNote = worked(answer) and "rolling" or reason(answer)
else
Hub.SummonNote = "needs " .. short(cost) .. " " .. coin .. ", has " .. short(have)
end
end)
end
local window = openWindow("VoidHub_AnimePack")
local DESC = {
AutoPlay = "Does everything to progress for you",
AutoSteal = "Takes packs and brings them home",
AvoidTraps = "Walks around traps on the track",
JukePlayers = "Dodges players and guards",
TakeFirst = "Best Earner counts the size of the pack too.",
NightLine = "Waits at the start until day",
Stages = "Empty uses the stages your speed can handle.",
Rarities = "Leave empty to take every rarity.",
MinIncome = "Skips packs that will earn less, like 10K.",
MinLuck = "Skips packs under this luck, like 100 or 2.5K.",
AutoPlace = "Puts your packs on the plot",
AutoOpen = "Opens packs when they are grown",
OpenWeather = "Keeps packs shut until weather",
Weathers = "Leave empty for any weather.",
EquipBest = "Puts your best earners on the plot",
AutoMerge = "Joins two of the same pack",
AutoSell = "Never sells placed or locked anime",
SellBelow = "Sells anime that earn less, like 500 or 10K.",
SellRarities = "Leave empty for every rarity.",
AutoTreadmill = "Trains your speed",
AutoBoost = "Taps the 2x bubble while training",
UpTreadmill = "Buys the next treadmill",
UpBase = "Room for more anime",
UpLuck = "Better anime from packs",
LuckShare = "Most cash one luck level may cost",
AutoRebirth = "Rebirths when your speed is enough",
BuyAura = "Buys the strongest you can afford",
BestAura = "Wears your strongest aura",
BuyCoach = "Buys the strongest one in stock",
BestCoach = "Uses your strongest coach",
AutoTower = "Fights with your best team",
Tower = "The tower your team climbs.",
Dungeon = "Takes you to the dungeon with your best anime.",
AutoGrade = "Rolls grades with your gems",
AutoTrait = "Rolls traits with your rerolls",
RollOn = "Leave empty to roll on every anime.",
RollEquipped = "Skips anime in your bag",
StopGrades = "Stops on any grade you pick.",
StopTraits = "Stops on any trait you pick.",
RaidMode = "Only for raids. Hard needs 3 Normal clears.",
AutoXmasGrade = "Rolls with Magic Gems",
AutoXmasTrait = "Rolls with Snowflakes",
StopXmasGrades = "Stops on any grade you pick.",
StopXmasTraits = "Stops on any trait you pick.",
AutoAwaken = "Tries with your Awakening Cores",
AwakenCores = "More cores give better odds",
AwakenPicks = "Empty tries your best earner first.",
AutoCraft = "Spins all your fragments",
AutoSize = "50% bigger, 40% same, 10% smaller",
SizePicks = "Empty uses your best earner first.",
AutoFuse = "Fuses three of the same anime",
FuseAll = "Off fuses only the ones you pick",
FusePicks = "Anime to fuse. These are never sold.",
FuseMutations = "Leave empty for every mutation.",
FuseEquipped = "Also uses anime on your plot",
FuseBelow = "Only fuses anime that earn less. 0 is any.",
Order = "The top job runs first",
Rotate = "Switches jobs when the time is up",
StealMinutes = "Time before the next job",
TowerMinutes = "Time before the next job",
TrainMinutes = "Time before the next job",
AutoSummon = "Summons with your shards",
Banner = "The banner to summon on.",
ClaimIndex = "Takes index rewards of every kind",
ClaimFree = "Daily, offline and free gift",
BestGear = "Wears your best items",
UsePotions = "Drinks one when the last ran out",
Potions = "Empty uses all but the dungeon ones.",
AutoGifts = "Grabs gifts that fall on the track",
OpenGifts = "Opens the gifts you brought home",
Pace = "100 is your own walking speed",
JumpValue = "Your jump height",
JumpOn = "Changes how high you jump",
InfJump = "Jump again in the air",
EspPacks = "Shows name, luck and distance",
EspRarity = "Packs under this are not shown.",
EspPlayers = "Shows name and distance",
EspTraps = "Shows traps on the track",
PackAlert = "Tells you when a rare pack is out",
LowGfx = "Less detail for more FPS",
NoShake = "Keeps your camera steady",
ClosePopups = "Shuts windows the game opens",
Mute = "Turns the game sound off",
Fps = "Caps your frame rate",
WebhookOn = "Posts in your Discord channel",
Webhook = "Paste your Discord webhook here.",
HookStolen = "Every pack you bring home",
HookOpened = "Every anime you open",
HookRolls = "When a roll stops on your pick",
HookTower = "What the tower gives you",
HookRarities = "Leave empty for every rarity.",
HookIncome = "Leave out anime that earn less.",
PingOn = "Mentions you in the message",
PingId = "Your Discord user ID.",
AntiAfk = "Stops the idle kick",
AutoRejoin = "Comes back after a disconnect",
AutoExecute = "Loads again after a teleport",
}
local NEEDS = {
Weathers = "OpenWeather",
LuckShare = "UpLuck",
StealMinutes = "Rotate",
TowerMinutes = "Rotate",
TrainMinutes = "Rotate",
JumpValue = "JumpOn",
EspRarity = "EspPacks",
PingId = "PingOn",
}
local EMPTY = {
Stages = "Auto",
Rarities = "All",
Weathers = "Any",
SellRarities = "All",
RollOn = "All",
StopGrades = "None",
StopTraits = "None",
StopXmasGrades = "None",
StopXmasTraits = "None",
AwakenPicks = "All",
SizePicks = "All",
FusePicks = "None",
FuseMutations = "All",
Potions = "All",
HookRarities = "All",
}
local function toggle(box, name, flag, default, callback) return box:CreateToggle({ Name = name, Flag = flag, CurrentValue = default == true, Callback = callback, Desc = DESC[flag], DependsOn = NEEDS[flag] }) end
local function slider(box, name, flag, min, max, step, default, suffix, callback)
return box:CreateSlider({ Name = name, Flag = flag, Range = { min, max }, Increment = step, CurrentValue = default, Suffix = suffix, Callback = callback, Desc = DESC[flag], DependsOn = NEEDS[flag] })
end
local function hint(box, flag)
if DESC[flag] then box:CreateLabel({ Text = DESC[flag], Color = "Muted", DependsOn = NEEDS[flag] }) end
end
local function dropdown(box, name, flag, options, default, multiple)
local handle = box:CreateDropdown({ Name = name, Flag = flag, Options = options, CurrentOption = default, MultipleOptions = multiple == true, AllowNone = multiple == true, NoneText = EMPTY[flag], DependsOn = NEEDS[flag] })
hint(box, flag)
return handle
end
local function input(box, name, flag, default, placeholder)
box:CreateInput({ Name = name, Flag = flag, CurrentValue = default, Default = default, Placeholder = placeholder or default, DependsOn = NEEDS[flag] })
hint(box, flag)
end
local function page(tab, name, icon) return tab:CreateSubTab({ Name = name, Icon = icon }) end
local function box(where, name, side, icon) return where:CreateGroupbox({ Name = name, Side = side, Icon = icon }) end
local status = {}
local function stat(where, key, style, name)
status[key] = status[key] or {}
name = name or key
local handle
if style == "Text" then
local text = where:CreateLabel({ Text = name .. ": -", Color = "Accent" })
handle = { Set = function(_, value) text:Set(name .. ": " .. tostring(value)) end, SetName = function(_, new) name = new end }
else
handle = where:CreateStatus({ Name = name, Style = style or "Row", Value = "-", Flash = false })
end
table.insert(status[key], handle)
end
local AUTO_FLAGS =
{ "AutoSteal", "AutoPlace", "AutoOpen", "EquipBest", "AutoTreadmill", "AutoBoost", "UpTreadmill", "UpBase", "UpLuck", "BuyAura", "BestAura", "BuyCoach", "BestCoach", "ClaimIndex", "ClaimFree", "AutoGifts", "OpenGifts" }
local OTHER_FLAGS = { "AutoPlay", "AutoTower", "AutoRebirth", "AutoSell", "AutoMerge", "AutoFuse", "AutoGrade", "AutoTrait", "AutoXmasGrade", "AutoXmasTrait", "AutoAwaken", "AutoCraft", "AutoSize", "AutoSummon" }
local function setFlags(list, on)
for _, flag in ipairs(list) do
if window.Flags[flag] then window.Flags[flag]:Set(on) end
end
end
local Lists = {}
do
local FarmTab = window:CreateTab({ Name = "Farm", Icon = "footprints", Desc = "Steal, tower, treadmill" })
local PlotTab = window:CreateTab({ Name = "Plot", Icon = "package", Desc = "Packs, selling, upgrades" })
local AnimeTab = window:CreateTab({ Name = "Anime", Icon = "sparkles", Desc = "Grades, traits, fuse, summon" })
local RewardTab = window:CreateTab({ Name = "Rewards", Icon = "gift", Desc = "Claims, codes, Christmas" })
local PlayerTab = window:CreateTab({ Name = "Player", Icon = "user", Desc = "Travel, ESP, graphics" })
local SettingsTab = window:CreateTab({ Name = "Settings", Icon = "settings", Desc = "Webhook, configs, look" })
do -- Home
local PlayBox = box(window.Home, "Auto Play", "Left", "play")
toggle(PlayBox, "Auto Play", "AutoPlay", false, function(on)
if not (Window and on ~= Hub.AutoPlayWas) then return end
Hub.AutoPlayWas = on
setFlags(AUTO_FLAGS, on)
end)
stat(PlayBox, "Doing", "Text", "Doing")
PlayBox:CreateButtonRow({
Buttons = {
{
Name = "Go To Base",
Callback = function()
Hub.GoTo = function()
if leaveTower() then goHome() end
end
end,
},
{
Name = "Stop All",
Style = "Danger",
Callback = function()
setFlags(OTHER_FLAGS, false)
setFlags(AUTO_FLAGS, false)
end,
},
},
})
local SessionBox = box(window.Home, "This Session", "Left", "activity")
stat(SessionBox, "Stolen", "Row", "Packs Stolen")
stat(SessionBox, "Opened", "Row", "Packs Opened")
stat(SessionBox, "Floors", "Row", "Tower Floors")
stat(SessionBox, "Earned", "Row", "Speed Gained")
local ProgressBox = box(window.Home, "Progress", "Right", "trending-up")
stat(ProgressBox, "Next Stage", "Bar", "Next Stage")
stat(ProgressBox, "Rebirth", "Bar", "Rebirth")
stat(ProgressBox, "Base", "Bar", "Next Base Level")
local NowBox = box(window.Home, "Right Now", "Right", "clock")
stat(NowBox, "Night", "Row", "Night In")
stat(NowBox, "Weather")
stat(NowBox, "Christmas", "Row", "Christmas Event")
stat(NowBox, "Best Pack", "Text", "Best pack out")
pcall(function() window.Home:_columns().Holder.LayoutOrder = 1 end)
end
do -- Farm
local StealPage, TowerPage, TrainPage, TaskPage = page(FarmTab, "Steal", "footprints"), page(FarmTab, "Tower", "swords"), page(FarmTab, "Treadmill", "dumbbell"), page(FarmTab, "Tasks", "list")
local StealBox = box(StealPage, "Steal", "Left", "footprints")
toggle(StealBox, "Auto Steal", "AutoSteal")
dropdown(StealBox, "Take First", "TakeFirst", { "Best Earner", "Highest Luck", "Nearest" }, "Best Earner")
toggle(StealBox, "Avoid Traps", "AvoidTraps", true)
toggle(StealBox, "Juke Players", "JukePlayers", true)
toggle(StealBox, "Night Start Line", "NightLine", true)
stat(StealBox, "Target", "Text", "Next")
local FilterBox = box(StealPage, "Which Packs", "Right", "filter")
dropdown(FilterBox, "Stages", "Stages", STAGE_NAMES, {}, true)
dropdown(FilterBox, "Rarities", "Rarities", RARITIES, {}, true)
input(FilterBox, "Lowest Pack Luck", "MinLuck", "0")
input(FilterBox, "Lowest $/s", "MinIncome", "0")
local TowerBox = box(TowerPage, "Tower", "Left", "swords")
toggle(TowerBox, "Auto Tower", "AutoTower")
dropdown(TowerBox, "Tower", "Tower", TOWERS, TOWERS[1])
stat(TowerBox, "Floor")
stat(TowerBox, "Best Floor", "Row", "Best Floor")
local TeamBox = box(TowerPage, "Team", "Right", "users")
stat(TeamBox, "Team 1", "Text", "1")
stat(TeamBox, "Team 2", "Text", "2")
stat(TeamBox, "Team 3", "Text", "3")
stat(TeamBox, "Team 4", "Text", "4")
TeamBox:CreateLabel({ Text = "Your four best earners go in.", Color = "Muted" })
local DungeonBox = box(TowerPage, "Dungeon", "Right", "castle")
dropdown(DungeonBox, "Dungeon", "Dungeon", DUNGEONS, DUNGEONS[1])
dropdown(DungeonBox, "Raid Difficulty", "RaidMode", New.Modes, New.Modes[1])
DungeonBox:CreateButton({ Name = "Enter With Best Team", Style = "Primary", Callback = function() task.spawn(enterDungeon) end })
local TrainBox = box(TrainPage, "Treadmill", "Left", "dumbbell")
toggle(TrainBox, "Auto Treadmill", "AutoTreadmill")
toggle(TrainBox, "Auto x2 Boost", "AutoBoost", true)
stat(TrainBox, "Speed")
stat(TrainBox, "Combo", "Row", "Boost Now")
local TrainUpBox = box(TrainPage, "Upgrade", "Right", "arrow-up")
toggle(TrainUpBox, "Auto Upgrade Treadmill", "UpTreadmill")
stat(TrainUpBox, "Treadmill Price", "Bar", "Next Treadmill")
local OrderBox = box(TaskPage, "Priority", "Left", "list")
OrderBox:CreateOrderList({ Name = "Priority Order", Flag = "Order", Items = JOBS, Desc = DESC.Order })
stat(OrderBox, "Job", "Text", "Job now")
local TimerBox = box(TaskPage, "Timers", "Right", "clock")
toggle(TimerBox, "Rotate Jobs", "Rotate")
slider(TimerBox, "Steal For", "StealMinutes", 1, 60, 1, 10, "m")
slider(TimerBox, "Tower For", "TowerMinutes", 1, 60, 1, 10, "m")
slider(TimerBox, "Train For", "TrainMinutes", 1, 60, 1, 5, "m")
end
do -- Plot
local PackPage, SellPage, UpPage = page(PlotTab, "Packs", "package"), page(PlotTab, "Sell", "coins"), page(PlotTab, "Upgrades", "arrow-up")
local PlaceBox = box(PackPage, "Packs", "Left", "package")
toggle(PlaceBox, "Auto Place Packs", "AutoPlace")
toggle(PlaceBox, "Auto Open Packs", "AutoOpen")
toggle(PlaceBox, "Auto Merge Packs", "AutoMerge")
toggle(PlaceBox, "Auto Equip Best", "EquipBest")
toggle(PlaceBox, "Auto Equip Best Gear", "BestGear")
local WeatherBox = box(PackPage, "Weather", "Right", "cloud")
toggle(WeatherBox, "Only Open On Weather", "OpenWeather")
dropdown(
WeatherBox,
"Weather Filter",
"Weathers",
(function()
local out = {}
for _, n in ipairs(MutationConfig.Order) do
if WeatherConfig.Events[n] then table.insert(out, n) end
end
return out
end)(),
{},
true
)
stat(WeatherBox, "Weather", "Row", "Weather Now")
stat(WeatherBox, "Growing", "Row", "Packs Growing")
stat(WeatherBox, "In Bag", "Row", "Packs In Bag")
stat(WeatherBox, "Place Note", "Text", "Last")
local SellBox = box(SellPage, "Sell", "Left", "coins")
toggle(SellBox, "Auto Sell Unequipped", "AutoSell")
input(SellBox, "Sell Below $/s", "SellBelow", "0")
dropdown(SellBox, "Sell Rarities", "SellRarities", RARITIES, {}, true)
local SellNow = box(SellPage, "What Would Go", "Right", "list")
stat(SellNow, "Would Sell", "Row", "Matches Now")
SellNow:CreateLabel({ Text = "Nothing is sold until you set a price or a rarity.", Color = "Muted" })
SellNow:CreateButton({
Name = "Sell These Now",
Style = "Danger",
Callback = function()
local list = sellList()
if #list > 0 and worked(ask("Economy", "SellItems", list)) then
count("Sold", #list)
log("Sold " .. #list .. " anime")
else
log("Nothing to sell")
end
end,
})
local BaseBox = box(UpPage, "Base", "Left", "home")
toggle(BaseBox, "Auto Upgrade Base", "UpBase")
stat(BaseBox, "Base", "Bar", "Next Base Level")
toggle(BaseBox, "Auto Upgrade Luck Machine", "UpLuck")
slider(BaseBox, "Luck Spend", "LuckShare", 1, 100, 1, 5, "%")
toggle(BaseBox, "Auto Rebirth", "AutoRebirth")
stat(BaseBox, "Rebirth", "Bar", "Rebirth")
local GearBox = box(UpPage, "Auras And Coaches", "Right", "zap")
toggle(GearBox, "Auto Buy Best Aura", "BuyAura")
toggle(GearBox, "Auto Equip Best Aura", "BestAura")
toggle(GearBox, "Auto Buy Best Coach", "BuyCoach")
toggle(GearBox, "Auto Equip Best Coach", "BestCoach")
stat(GearBox, "Coach Restock", "Row", "Coach Restock")
end
do -- Anime
local RollPage, XmasPage, AwakenPage, FusePage, SummonPage =
page(AnimeTab, "Rolls", "dices"), page(AnimeTab, "Christmas", "snowflake"), page(AnimeTab, "Awaken", "zap"), page(AnimeTab, "Fuse", "combine"), page(AnimeTab, "Summon", "star")
local RollBox = box(RollPage, "Grades And Traits", "Left", "dices")
toggle(RollBox, "Auto Grade", "AutoGrade")
stat(RollBox, "Grade Note", "Text", "Grade")
toggle(RollBox, "Auto Trait", "AutoTrait")
stat(RollBox, "Trait Note", "Text", "Trait")
dropdown(RollBox, "Stop At Grades", "StopGrades", GradeConfig.Order, {}, true)
dropdown(RollBox, "Stop At Traits", "StopTraits", TraitConfig.Order, {}, true)
local PickBox = box(RollPage, "Roll On", "Right", "users")
Lists.RollOn = dropdown(PickBox, "Roll On", "RollOn", {}, {}, true)
toggle(PickBox, "Equipped Only", "RollEquipped")
PickBox:CreateLabel({ Text = "Equipped now", Color = "Accent" })
Lists.Equipped = PickBox:CreateLabel({ Text = "-", Color = "Muted" })
do
local XmasGradeBox = box(XmasPage, "Christmas Grades", "Left", "snowflake")
toggle(XmasGradeBox, "Auto Christmas Grade", "AutoXmasGrade")
dropdown(XmasGradeBox, "Stop At Christmas Grades", "StopXmasGrades", New.Grades.Order, {}, true)
stat(XmasGradeBox, "Magic Gems")
stat(XmasGradeBox, "Xmas Grade Note", "Text", "Grade")
local XmasTraitBox = box(XmasPage, "Christmas Traits", "Right", "snowflake")
toggle(XmasTraitBox, "Auto Christmas Trait", "AutoXmasTrait")
dropdown(XmasTraitBox, "Stop At Christmas Traits", "StopXmasTraits", New.Traits.Order, {}, true)
stat(XmasTraitBox, "Snowflakes")
stat(XmasTraitBox, "Xmas Trait Note", "Text", "Trait")
XmasTraitBox:CreateLabel({ Text = "These replace the normal grade or trait. Roll On in Rolls picks the anime.", Color = "Muted" })
end
do
local AwakenBox = box(AwakenPage, "Awaken", "Left", "zap")
toggle(AwakenBox, "Auto Awaken", "AutoAwaken")
slider(AwakenBox, "Cores Per Try", "AwakenCores", New.Awaken.MinCores, New.Awaken.MaxCores(), 1, New.Awaken.MaxCores())
Lists.AwakenPicks = dropdown(AwakenBox, "Awaken Which", "AwakenPicks", {}, {}, true)
stat(AwakenBox, "Cores", "Row", "Awakening Cores")
stat(AwakenBox, "Awaken Chance", "Row", "Chance")
stat(AwakenBox, "Awaken Note", "Text", "Awaken")
local CraftBox = box(AwakenPage, "Craft Machine", "Right", "hammer")
toggle(CraftBox, "Auto Craft", "AutoCraft")
stat(CraftBox, "Fragments")
stat(CraftBox, "Craft Note", "Text", "Craft")
local SizeBox = box(AwakenPage, "Size Modifier", "Right", "maximize")
toggle(SizeBox, "Auto Size Modifier", "AutoSize")
Lists.SizePicks = dropdown(SizeBox, "Use On", "SizePicks", {}, {}, true)
stat(SizeBox, "Size Modifiers", "Row", "You Have")
stat(SizeBox, "Size Note", "Text", "Size")
end
local FuseBox = box(FusePage, "Fuse", "Left", "combine")
toggle(FuseBox, "Auto Fuse", "AutoFuse")
toggle(FuseBox, "Fuse All Eligible", "FuseAll", true)
toggle(FuseBox, "Use Equipped Anime", "FuseEquipped")
Lists.FusePicks = dropdown(FuseBox, "Fuse Selected Anime", "FusePicks", {}, {}, true)
dropdown(FuseBox, "Mutation Filter", "FuseMutations", FUSE_STEPS, {}, true)
input(FuseBox, "Only Fuse Below $/s", "FuseBelow", "0")
local PredictBox = box(FusePage, "Fuse Predictor", "Right", "eye")
stat(PredictBox, "Fuse Ready", "Row", "Fuses Ready")
stat(PredictBox, "Fuse Next", "Text", "Next")
stat(PredictBox, "Fused", "Row", "Fused")
PredictBox:CreateLabel({ Text = "The heaviest of the three comes out with its own weight.", Color = "Muted" })
PredictBox:CreateButton({
Name = "Fuse Now",
Style = "Primary",
Callback = function()
local ok, why = fuseOne()
if not ok then log("Fuse: " .. tostring(why)) end
end,
})
local SummonBox = box(SummonPage, "Summon", "Left", "star")
toggle(SummonBox, "Auto Summon", "AutoSummon")
dropdown(SummonBox, "Banner", "Banner", BANNERS, BANNERS[1])
dropdown(SummonBox, "Tier", "SummonTier", TIERS, TIERS[1])
dropdown(
SummonBox,
"How Many At Once",
"SummonCount",
(function()
local out = {}
for _, n in ipairs(SummonConfig.Counts) do
table.insert(out, tostring(n))
end
return out
end)(),
"1"
)
local ShardBox = box(SummonPage, "Shards", "Right", "coins")
stat(ShardBox, "Summon Note", "Text", "Summon")
ShardBox:CreateLabel({ Text = "Star Shards drop in dungeons and Christmas gifts.", Color = "Muted" })
end
do -- Rewards
local ClaimBox = box(RewardTab, "Claims", "Left", "gift")
toggle(ClaimBox, "Auto Claim Index", "ClaimIndex")
toggle(ClaimBox, "Auto Claim Rewards", "ClaimFree")
local PotionBox = box(RewardTab, "Potions", "Right", "flask-conical")
toggle(PotionBox, "Auto Use Potions", "UsePotions")
dropdown(PotionBox, "Potions", "Potions", POTIONS, {}, true)
local CodeBox = box(RewardTab, "Codes", "Left", "ticket")
CodeBox:CreateButton({ Name = "Redeem All Codes", Style = "Primary", Callback = function() task.spawn(redeemCodes) end })
CodeBox:CreateLabel({ Text = #CODES .. " codes. Some potions start at once, so use them when you play.", Color = "Muted" })
local XmasBox = box(RewardTab, "Christmas", "Right", "snowflake")
toggle(XmasBox, "Auto Collect Gifts", "AutoGifts")
toggle(XmasBox, "Auto Open Gifts", "OpenGifts")
stat(XmasBox, "Christmas", "Row", "Next Event")
stat(XmasBox, "Gifts", "Row", "Gifts Collected")
end
do -- Player
local MovePage, LookPage = page(PlayerTab, "Movement", "footprints"), page(PlayerTab, "Visuals", "eye")
local MoveBox = box(MovePage, "Movement", "Left", "footprints")
slider(MoveBox, "Glide Speed", "Pace", 50, 120, 5, 100, "%")
toggle(MoveBox, "Jump Power", "JumpOn")
slider(MoveBox, "Power", "JumpValue", 50, 250, 5, 100)
toggle(MoveBox, "Infinite Jump", "InfJump")
local TravelBox = box(MovePage, "Travel", "Right", "navigation")
TravelBox:CreateDropdown({ Name = "Stage To Visit", Flag = "VisitStage", Options = STAGE_NAMES, CurrentOption = STAGE_NAMES[1] })
TravelBox:CreateButton({
Name = "Go To Stage",
Style = "Primary",
Callback = function()
Hub.GoTo = function()
for _, stage in ipairs(STAGES) do
local place = stage.Label == F("VisitStage") and stagePlace(stage.Key)
if place and leaveTower() and (outside() or goStart()) then
glide(place, nil, 6)
return
end
end
end
end,
})
TravelBox:CreateButtonRow({
Buttons = {
{
Name = "Base",
Callback = function()
Hub.GoTo = function()
if leaveTower() then goHome() end
end
end,
},
{
Name = "Start Line",
Callback = function()
Hub.GoTo = function()
if leaveTower() then goStart() end
end
end,
},
},
})
local EspBox = box(LookPage, "ESP", "Left", "eye")
toggle(EspBox, "Packs", "EspPacks")
dropdown(EspBox, "Lowest Rarity", "EspRarity", RARITIES, RARITIES[1])
toggle(EspBox, "Players", "EspPlayers")
toggle(EspBox, "Traps", "EspTraps")
toggle(EspBox, "Rare Pack Alert", "PackAlert")
local LookBox = box(LookPage, "Game", "Right", "monitor")
toggle(LookBox, "Ultra FPS Boost", "LowGfx", false, function(on)
if not Window then return end
pcall(function() settings().Rendering.QualityLevel = on and 1 or 0 end)
Lighting.GlobalShadows = not on
task.spawn(function()
for _, id in ipairs({ "PerformanceMode", "HideOthersUnits" }) do
ask("Settings", "Update", { Id = id, Value = on })
end
end)
end)
local Shaker, realUpdate = require(Modules:WaitForChild("CameraShaker")), nil
local function noShake(on)
if on and not realUpdate and type(Shaker.Update) == "function" then
realUpdate = Shaker.Update
Shaker.Update = function() return CFrame.new() end
elseif not on and realUpdate then
Shaker.Update, realUpdate = realUpdate, nil
end
end
Hub.NoShake = noShake
toggle(LookBox, "No Camera Shake", "NoShake", false, noShake)
toggle(LookBox, "Auto Close Popups", "ClosePopups")
local volume
toggle(LookBox, "Mute Game", "Mute", false, function(on)
local ok, user = pcall(function() return UserSettings():GetService("UserGameSettings") end)
if not ok then return end
if on then
volume = user.MasterVolume
user.MasterVolume = 0
elseif volume then
user.MasterVolume = volume
volume = nil
end
end)
slider(LookBox, "FPS Limit (0 = Off)", "Fps", 0, 240, 10, 0, nil, function(n)
if setfpscap and n > 0 then setfpscap(n) end
end)
end
do -- Settings
local ScriptPage, HookPage, LookTab = page(SettingsTab, "Script", "settings"), page(SettingsTab, "Webhook", "bell"), page(SettingsTab, "Look", "palette")
local HookBox = box(HookPage, "Discord Webhook", "Left", "bell")
toggle(HookBox, "Webhook", "WebhookOn")
input(HookBox, "Webhook Link", "Webhook", "", "https://discord.com/api/webhooks/...")
toggle(HookBox, "Discord Ping", "PingOn")
input(HookBox, "Discord User ID", "PingId", "", "123456789012345678")
HookBox:CreateButton({ Name = "Send A Test", Callback = function() sendWebhook("Test", "The webhook works.") end })
local WhatBox = box(HookPage, "What To Post", "Right", "list")
toggle(WhatBox, "Stolen Packs", "HookStolen", true)
toggle(WhatBox, "Opened Anime", "HookOpened", true)
toggle(WhatBox, "Grade And Trait Hits", "HookRolls", true)
toggle(WhatBox, "Tower Rewards", "HookTower", true)
dropdown(WhatBox, "Rarity Filter", "HookRarities", RARITIES, {}, true)
input(WhatBox, "Lowest $/s", "HookIncome", "0")
local ScriptBox = box(ScriptPage, "Script", "Left", "settings")
toggle(ScriptBox, "Anti AFK", "AntiAfk", true)
toggle(ScriptBox, "Auto Reconnect", "AutoRejoin")
toggle(ScriptBox, "Auto Execute", "AutoExecute", false, function(on)
local problem = on and Window and queueLoader(Hub)
if problem then log(problem) end
end)
ScriptBox:CreateButtonRow({
Buttons = {
{ Name = "Rejoin", Callback = function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP) end },
{
Name = "Copy Job ID",
Callback = function()
if setclipboard then
setclipboard(game.JobId)
log("Job ID copied")
end
end,
},
},
})
ScriptBox:CreateButton({ Name = "Unload", Style = "Danger", Callback = function() Hub.Unload() end })
local ActivityBox = box(ScriptPage, "Activity", "Right", "list")
LogBox = ActivityBox:CreateLog({ Name = "Activity", Height = 180 })
LookTab:CreateThemeManager({ Name = "Look", Side = "Left" })
LookTab:CreateConfigManager({ Name = "Configs", Side = "Right" })
end
end
Window = window
local shown = {}
local function show(key, value, name)
local id = tostring(value) .. "\0" .. tostring(name)
if shown[key] == id or not status[key] then return end
shown[key] = id
for _, handle in ipairs(status[key]) do
if name then handle:SetName(name) end
handle:Set(value)
end
end
local function part(have, need) return need and need > 0 and math.floor(100 * math.min(1, have / need)) / 100 or 0 end
do
local startSpeed = tonumber(data("Speed")) or 0
loop(1, function()
local speed = tonumber(data("Speed")) or 0
show("Doing", Hub.Busy)
for _, name in ipairs({ "Stolen", "Opened", "Floors", "Fused", "Gifts" }) do
show(name, tostring(Hub.Stats[name] or 0))
end
show("Earned", short(math.max(0, speed - startSpeed)))
show("Speed", short(speed))
local following
for _, stage in ipairs(STAGES) do
if stage.Speed > speed then
following = stage
break
end
end
show("Next Stage", following and part(speed, following.Speed) or "all open", following and "Stage " .. following.Label or "Stages")
local rebirths = tonumber(data("Rebirths")) or 0
local need = RebirthUtil.GetRequirement(rebirths)
show("Rebirth", part(speed, need), "Rebirth " .. (rebirths + 1) .. " at " .. short(need) .. " speed")
local price = BaseUpgradeConfig.GetPriceForNextLevel(data("BaseUpgradeLevel"))
show("Base", price and part(cash(), price) or "max", price and "Next Base, $" .. short(price) or "Base")
price = TreadmillConfig.GetPriceForNextLevel(data("TreadmillLevel"))
show("Treadmill Price", price and part(cash(), price) or "max", price and "Next Treadmill, $" .. short(price) or "Treadmill")
show("Combo", training() and "x" .. tostring(LP:GetAttribute(TreadmillConfig.Combo.MultiplierAttributeName) or 1) or "not training")
local ends = nightEnds() - now()
show("Night", clock(ends), night() and "Day In" or "Night In")
show("Weather", weather() or "none")
local event = RS:FindFirstChild("ChristmasEvent")
local nextAt = event and tonumber(event:GetAttribute("NextAt"))
show("Christmas", event and event:GetAttribute("Active") and "on now" or nextAt and nextAt > now() and clock(nextAt - now()) or "-")
show("Growing", tostring(#growing()))
show("In Bag", tostring(#bagPacks()))
show("Place Note", Hub.PlaceNote or "-")
show("Would Sell", tostring(#sellList()))
show("Coach Restock", clock(CoachUtil.GetNextRestock(now()) - now()))
show("Floor", Tower.Active and tostring(Tower.Floor) or "not inside")
local towerData = data("Tower") or {}
local key = TowerConfig.Order[tonumber(tostring(F("Tower") or ""):match("^(%d+)")) or 1]
show("Best Floor", tostring(type(towerData.Bests) == "table" and towerData.Bests[key] or 0))
local all = units()
for i = 1, 4 do
show("Team " .. i, all[i] and unitName(all[i]) .. ", $" .. short(income(all[i])) .. "/s" or "empty")
end
show("Job", Hub.Job and (Hub.Job .. (F("Rotate") and rotation.Name == Hub.Job and ", " .. clock(rotation.Until - os.clock()) .. " left" or "")) or "none")
show("Grade Note", Hub.GradeNote or "off")
show("Trait Note", Hub.TraitNote or "off")
show("Magic Gems", short(data(New.Grades.DataName)))
show("Snowflakes", short(data(New.Traits.DataName)))
show("Xmas Grade Note", Hub.XmasGradeNote or "off")
show("Xmas Trait Note", Hub.XmasTraitNote or "off")
show("Cores", tostring(New.held(New.Awaken.Core)))
show("Awaken Chance", string.format("%.1f%%", New.Awaken.Chance(F("AwakenCores") or 1, New.Awaken.OddsOf(LP))))
show("Awaken Note", F("AutoAwaken") and Hub.AwakenNote or "off")
show("Fragments", tostring(New.fragments()))
show("Craft Note", F("AutoCraft") and Hub.CraftNote or "off")
show("Size Modifiers", tostring(New.held("SizeModifier")))
show("Size Note", F("AutoSize") and Hub.SizeNote or "off")
show("Summon Note", F("AutoSummon") and Hub.SummonNote or "off")
local groups = fuseGroups()
show("Fuse Ready", tostring(#groups))
show("Fuse Next", groups[1] and fusePrediction(groups[1]) or "you need 3 of the same anime")
end)
end
loop(2, function()
local best
for _, p in ipairs(trackPacks()) do
if not best or p.Luck > best.Luck then best = p end
end
show("Best Pack", best and best.Model.Name .. ", x" .. short(best.Luck) .. " luck, stage " .. best.Stage.Label:match("%d+") or "none")
local target = stealTarget()
show("Target", night() and "closed at night" or target and target.Model.Name .. ", " .. target.Rarity .. ", x" .. short(target.Luck) .. " luck" or "no pack matches")
end)
do
local listKey = ""
loop(3, function()
local labels, kinds, seen, placed = {}, {}, {}, {}
for _, unit in ipairs(units()) do
table.insert(labels, unitLabel(unit))
if unit.CharacterName and not seen[unit.CharacterName] then
seen[unit.CharacterName] = true
table.insert(kinds, unit.CharacterName)
end
end
for _, unit in ipairs(units("Placed")) do
if #placed < 12 then table.insert(placed, unitName(unit) .. ", $" .. short(income(unit)) .. "/s" .. (unit.Grade and ", " .. unit.Grade or "") .. (unit.Trait and ", " .. unit.Trait or "")) end
end
table.sort(kinds)
local key = table.concat(labels, "|") .. table.concat(placed, "|")
if key == listKey then return end
listKey = key
Lists.RollOn:Refresh(labels, true, true)
Lists.FusePicks:Refresh(kinds, true, true)
Lists.SizePicks:Refresh(kinds, true, true)
local able = {}
for _, name in ipairs(kinds) do
local info = CharacterConfig.Get(name)
if New.Awaken.FormOf(name) and info and New.Awaken.CanAwaken(info.Rarity) then table.insert(able, name) end
end
Lists.AwakenPicks:Refresh(able, true, true)
Lists.Equipped:Set(#placed > 0 and table.concat(placed, "\n") or "nothing on the plot")
end)
end
local marks = {}
local function mark(inst, text, color, keepFlag)
local m = marks[inst]
if not m then
local adornee = inst:IsA("Model") and (inst.PrimaryPart or inst:FindFirstChildWhichIsA("BasePart", true)) or inst
if not adornee then return end
local gui = Instance.new("BillboardGui")
gui.AlwaysOnTop, gui.Size, gui.StudsOffsetWorldSpace, gui.Adornee = true, UDim2.fromOffset(200, 30), Vector3.new(0, 6, 0), adornee
local label = Instance.new("TextLabel")
label.BackgroundTransparency, label.Size, label.Font, label.TextSize, label.TextStrokeTransparency = 1, UDim2.fromScale(1, 1), Enum.Font.GothamBold, 13, 0.3
label.Parent = gui
gui.Parent = gethui and gethui() or game:GetService("CoreGui")
m = { Gui = gui, Label = label }
marks[inst] = m
end
m.Label.Text, m.Label.TextColor3, m.Flag, m.Seen = text, color, keepFlag, os.clock()
end
local function clearMarks(all)
for inst, m in pairs(marks) do
if all or not inst.Parent or os.clock() - m.Seen > 1.5 or not F(m.Flag) then
m.Gui:Destroy()
marks[inst] = nil
end
end
end
loop(0.5, function()
local r = root()
if r and F("EspPacks") then
for _, p in ipairs(trackPacks()) do
if rank(p.Rarity) >= rank(F("EspRarity")) then
mark(p.Model, p.Model.Name .. "  " .. p.Rarity .. "  x" .. short(p.Luck) .. "  " .. math.floor(flat(p.Position, r.Position)) .. "m", Color3.fromRGB(255, 205, 70), "EspPacks")
end
end
end
if r and F("EspPlayers") then
for _, p in ipairs(Players:GetPlayers()) do
local head = p ~= LP and p.Character and p.Character:FindFirstChild("Head")
if head then mark(head, p.DisplayName .. "  " .. math.floor(flat(head.Position, r.Position)) .. "m", Color3.new(1, 1, 1), "EspPlayers") end
end
end
if r and F("EspTraps") then
local folder = workspace.Game:FindFirstChild("PlayerTraps")
for _, trap in ipairs(folder and folder:GetChildren() or {}) do
if trap:GetAttribute(TrapConfig.OwnerAttribute) ~= LP.UserId then mark(trap, "TRAP", Color3.fromRGB(255, 80, 80), "EspTraps") end
end
end
clearMarks(false)
end)
do
local told = {}
loop(3, function()
if not F("PackAlert") then return end
local picks, own = setOf(F("Rarities")), rank("Mythical")
for _, p in ipairs(trackPacks()) do
local rare = next(picks) and picks[p.Rarity] or next(picks) == nil and stageAllowed(p.Stage) and rank(p.Rarity) >= own
if rare and not told[p.Id] then
told[p.Id] = true
log("Rare pack: " .. p.Model.Name .. ", " .. p.Rarity .. ", stage " .. p.Stage.Label)
pcall(function() window:Notify({ Title = "Rare pack", Content = p.Model.Name .. ", " .. p.Rarity .. ", stage " .. p.Stage.Label, Duration = 6 }) end)
end
end
end)
end
do
local Screens = require(RS:WaitForChild("UI"):WaitForChild("Controller"))
loop(1, function()
if F("ClosePopups") and Screens.IsModalOpen() then Screens.HideAll() end
end)
end
local baseJump
conn(RunService.Heartbeat:Connect(function()
local h = humanoid()
if not h then return end
if F("JumpOn") then
baseJump = baseJump or h.JumpPower
h.UseJumpPower = true
h.JumpPower = F("JumpValue") or 100
elseif baseJump then
h.JumpPower = baseJump
baseJump = nil
end
end))
conn(UserInputService.JumpRequest:Connect(function()
local h = F("InfJump") and humanoid()
if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
end))
conn(LP.Idled:Connect(function()
if F("AntiAfk") == false then return end
VirtualUser:CaptureController()
VirtualUser:ClickButton2(Vector2.zero)
end))
conn(game:GetService("GuiService").ErrorMessageChanged:Connect(function()
if F("AutoRejoin") then
task.wait(3)
TeleportService:Teleport(game.PlaceId, LP)
end
end))
function Hub.Unload()
Hub.Running = false
for _, c in ipairs(Hub.Conns) do
pcall(function() c:Disconnect() end)
end
clearMarks(true)
Hub.NoShake(false)
local h = humanoid()
if h and baseJump then h.JumpPower = baseJump end
pcall(function() window:Destroy() end)
getgenv().VoidHubPack = nil
end
Hub.Window = window
pcall(function() window:LoadAutoload() end)
return Hub