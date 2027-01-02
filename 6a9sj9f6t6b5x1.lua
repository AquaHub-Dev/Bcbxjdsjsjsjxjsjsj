-- LRM_KeyTier is "keyless" with no key or a wrong key, else the key's tier. Only the key screen asks for a key.
getgenv().VantaKeyState = tostring(LRM_KeyTier)
if getgenv().VantaRequireKey and getgenv().VantaKeyState == "keyless" then return end
do
local env = getgenv()
if env.VoidAntiAFK and env.VoidAntiAFK.Stop then pcall(env.VoidAntiAFK.Stop) end
local Players = game:GetService("Players")
local VirtualUser = game:GetService("VirtualUser")
local lp = Players.LocalPlayer
local state = { Active = true, Enabled = true, Conns = {}, Kicks = 0, LastPing = os.clock() }
env.VoidAntiAFK = state
pcall(function()
if getconnections then
for _, c in ipairs(getconnections(lp.Idled)) do
pcall(function() c:Disable() end)
end
end
end)
table.insert(state.Conns, lp.Idled:Connect(function()
if not state.Enabled then return end
state.LastPing = os.clock()
pcall(function()
VirtualUser:CaptureController()
VirtualUser:ClickButton2(Vector2.new(0, 0))
end)
end))
task.spawn(function()
while state.Active do
task.wait(240)
if not state.Active then break end
if state.Enabled then pcall(function()
VirtualUser:CaptureController()
VirtualUser:ClickButton2(Vector2.new(0, 0))
state.LastPing = os.clock()
end) end
end
end)
function state.Stop()
state.Active = false
for _, c in ipairs(state.Conns) do pcall(function() c:Disconnect() end) end
end
function state.SetEnabled(on) state.Enabled = on end
end
local VoidNativeTask = task
local VoidRuntime = { Flags = {}, Threads = {}, Connections = {}, Active = true }
local shouldTween = false
for _, key in ipairs({ "VoidHubRuntime", "VantaHubRuntime" }) do
local old = getgenv()[key]
if old and old.Unload then pcall(old.Unload) end
getgenv()[key] = nil
end
getgenv().VantaHubRuntime = VoidRuntime
local _G = VoidRuntime.Flags
function VoidRuntime.Unload()
VoidRuntime.Active = false
shouldTween = false
if VoidRuntime.RemoveEffects then pcall(VoidRuntime.RemoveEffects, false) end
if VoidRuntime.RestoreZoom then pcall(VoidRuntime.RestoreZoom) end
if VoidRuntime.FpsBoost then pcall(VoidRuntime.FpsBoost, false) end
if VoidRuntime.BlackScreenOff then pcall(VoidRuntime.BlackScreenOff) end
if VoidRuntime.RemoveFog then pcall(VoidRuntime.RemoveFog, false) end
if VoidRuntime.ClearSeaMap then pcall(VoidRuntime.ClearSeaMap, false) end
local plate = workspace:FindFirstChild("VoidWater")
if plate then plate:Destroy() end
if VoidRuntime.PerformanceFFlags then pcall(VoidRuntime.PerformanceFFlags, false) end
if VoidRuntime.Helm then pcall(VoidRuntime.Helm.Unhook) end
if VoidRuntime.RemoveAimHook then pcall(VoidRuntime.RemoveAimHook) end
if getgenv().VoidAntiAFK then pcall(getgenv().VoidAntiAFK.Stop) end
pcall(function() if VoidRuntime.Nav then VoidRuntime.Nav.Release() VoidRuntime.Nav.ClearLocks() end end)
local character = game:GetService("Players").LocalPlayer.Character
local root = character and character:FindFirstChild("HumanoidRootPart")
for key, value in pairs(VoidRuntime.Flags) do
if type(value) == "boolean" then VoidRuntime.Flags[key] = false end
end
for _, connection in pairs(VoidRuntime.Connections) do pcall(function() connection:Disconnect() end) end
VoidNativeTask.delay(3, function()
for thread in pairs(VoidRuntime.Threads) do
pcall(VoidNativeTask.cancel, thread)
end
end)
for _, key in ipairs({ "Z", "X", "C", "V", "F", "Y", "T", "E", "W" }) do
pcall(function() game:GetService("VirtualInputManager"):SendKeyEvent(false, key, false, game) end)
end
if VoidRuntime.Window then pcall(function() VoidRuntime.Window:Destroy() end) end
for _, signal in ipairs({ game:GetService("RunService").Heartbeat, game:GetService("RunService").RenderStepped }) do
for _, connection in ipairs(getconnections and getconnections(signal) or {}) do
if connection.Function and debug.info(connection.Function, "s") == "VantaHubUI" then
pcall(connection.Disconnect, connection)
end
end
end
if VoidRuntime.FovGui then VoidRuntime.FovGui:Destroy() end
if VoidRuntime.EspFolder then VoidRuntime.EspFolder:Destroy() end
end
local task = setmetatable({}, { __index = VoidNativeTask })
function task.spawn(fn, ...)
if not VoidRuntime.Active then return nil end
local thread = VoidNativeTask.spawn(function(...)
local current = coroutine.running()
VoidRuntime.Threads[current] = true
local ok, err = pcall(fn, ...)
VoidRuntime.Threads[current] = nil
if not ok and VoidRuntime.Active then warn("[Vanta Hub] " .. tostring(err)) end
end, ...)
return thread
end
function task.delay(seconds, fn, ...)
if not VoidRuntime.Active then return nil end
local thread
thread = VoidNativeTask.delay(seconds, function(...)
VoidRuntime.Threads[thread] = nil
if VoidRuntime.Active then fn(...) end
end, ...)
VoidRuntime.Threads[thread] = true
return thread
end
local spawn, delay = task.spawn, task.delay
function VoidRuntime.Connect(signal, fn)
local connection = signal:Connect(fn)
table.insert(VoidRuntime.Connections, connection)
return connection
end
local function geniter(f, s, c)
if type(f) ~= "function" then
local mt = getmetatable(f)
if type(mt) == "table" and mt.__iter then
f, s, c = mt.__iter(f)
elseif type(f) == "table" then
f, s, c = next, f, nil
end
end
return function()
local r = table.pack(f(s, c))
if r[1] == nil then
return false
end
c = r[1]
return true, table.unpack(r, 1, r.n)
end
end
ply = game.Players
plr = ply.LocalPlayer
if not plr.Character then
local t0 = os.clock()
while not plr.Character and os.clock() - t0 < 6 do
task.wait(0.25)
end
end
if not plr.Character and not plr.Team then
local side = "Pirates"
pcall(function()
local cfg = game:GetService("HttpService"):JSONDecode(readfile("VantaHub_FruitFarm/config.json"))
if cfg and cfg.FF_Side == "Marines" then
side = "Marines"
end
end)
pcall(function()
game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("SetTeam", side)
end)
end
Root = (plr.Character or plr.CharacterAdded:Wait()):WaitForChild("HumanoidRootPart")
VoidRuntime.Connect(plr.CharacterAdded, function(char)
Root = char:WaitForChild("HumanoidRootPart")
end)
replicated = game:GetService("ReplicatedStorage")
Lv = game.Players.LocalPlayer.Data.Level.Value
TeleportService = game:GetService("TeleportService")
TW = game:GetService("TweenService")
Lighting = game:GetService("Lighting")
Enemies = workspace.Enemies
vim1 = game:GetService("VirtualInputManager")
vim2 = game:GetService("VirtualUser")
TeamSelf = plr.Team
RunSer = game:GetService("RunService")
Stats = game:GetService("Stats")
Energy = plr.Character.Energy.Value
BringConnections = {}
BossList = {}
MaterialList = {}
NPCList = {}
shouldTween = false
getgenv().OnFarm = false
getgenv().AutoMaterial = false
NextIs = false
senth = false
senth2 = false
SoulGuitar = false
KenTest = true
VoidDojoDebug = false
_G.Seriality = true
Brazier1 = false
Brazier2 = false
Brazier3 = false
Sec = 0.1
ClickState = 0
Num_self = 25
VoidRuntime.NativeJoin = function(job)
if type(job) ~= "string" or job == "" then return false end
local rs = game:GetService("ReplicatedStorage")
local remote = rs:FindFirstChild("__ServerBrowser")
local ts = game:GetService("TeleportService")
local plr_ = game:GetService("Players").LocalPlayer
local fired = false
if remote then
fired = pcall(function() remote:InvokeServer("teleport", job) end)
end
local origin = game.JobId
task.delay(fired and 8 or 0, function()
if game.JobId == origin then
pcall(function() ts:TeleportToPlaceInstance(game.PlaceId, job, plr_) end)
end
end)
return fired
end
local function voidHTTPServers(maxPages)
maxPages = maxPages or 5
local out = {}
local req = (syn and syn.request) or (http and http.request) or request
if type(req) ~= "function" then return out end
local cursor = ""
for _ = 1, maxPages do
local url = "https://games.roblox.com/v1/games/" .. tostring(game.PlaceId)
.. "/servers/Public?sortOrder=Asc&limit=100" .. cursor
local ok, res = pcall(req, { Url = url, Method = "GET" })
if not ok or type(res) ~= "table" or not res.Body then break end
local data = nil
pcall(function()
data = game:GetService("HttpService"):JSONDecode(res.Body)
end)
if type(data) ~= "table" or type(data.data) ~= "table" then break end
for _, s in ipairs(data.data) do
out[#out + 1] = {
Job = tostring(s.id),
Count = tonumber(s.playing) or -1,
MaxPlayers = tonumber(s.maxPlayers) or 12,
Region = "Web",
}
end
if not data.nextPageCursor or #out >= 400 then break end
cursor = "&cursor=" .. tostring(data.nextPageCursor)
end
return out
end
VoidRuntime.Inventory = function()
local cache = VoidRuntime.InventoryCache
if cache and os.clock() - cache.time < 2 then
return cache.items
end
local rs = game:GetService("ReplicatedStorage")
local service = require(rs.ItemReplicationService)
local query = require(rs.ItemConfig).Query
local keys = service.KEYS
local mastery, equipped = {}, {}
for _, entry in pairs(service:GetItems(keys.MASTERY) or {}) do
mastery[entry.ItemId] = tonumber(entry.Value)
end
for _, entry in pairs(service:GetItems(keys.IS_EQUIPPED) or {}) do
equipped[entry.ItemId] = entry.Value == true
end
local items = {}
for _, entry in pairs(service:GetItems(keys.QUANTITY) or {}) do
local config = query.selectOne({ Index = { ItemId = entry.ItemId } }):asNullable()
if config and (tonumber(entry.Value) or 0) > 0 then
items[#items + 1] = {
Name = config.Index.StorageKey,
Type = config.Display and config.Display.Category,
Count = entry.Value,
Mastery = mastery[entry.ItemId] or 0,
Equipped = equipped[entry.ItemId] == true,
Stored = config.Index.IdType == "PhysicalMoveset",
Price = config.Quality and config.Quality.MoneyPrice
}
end
end
VoidRuntime.InventoryCache = { time = os.clock(), items = items }
return items
end
VoidRuntime.StoredFruits = function()
local fruits = {}
for _, item in ipairs(VoidRuntime.Inventory()) do
if item.Stored and item.Price then
fruits[#fruits + 1] = item
end
end
table.sort(fruits, function(a, b)
return a.Price < b.Price
end)
return fruits
end
local HOP_FILE = "VantaHub_BloxFruits/visited.json"
local RESUME_FILE = "VantaHub_BloxFruits/resume.txt"
local RESUME_CONFIG = "Resume after rejoin"
local RESUME_LOADER = 'loadstring(game:HttpGet("https://flowauth.net/v1/loaders/bd56c69a71892b35e5309b45e007853b.lua"))()'
local function readVisited()
local visited = {}
pcall(function()
for job, when in pairs(game:GetService("HttpService"):JSONDecode(readfile(HOP_FILE))) do
if os.time() - when < 3600 then visited[job] = when end
end
end)
return visited
end
function VoidRuntime.QueueLoader()
local queue = queue_on_teleport or (syn and syn.queue_on_teleport)
if type(queue) == "function" and not VoidRuntime.ResumeQueued then
local key = getgenv().script_key
local prefix = type(key) == "string" and ("getgenv().script_key = %q "):format(key) or ""
VoidRuntime.ResumeQueued = pcall(queue, prefix .. RESUME_LOADER)
end
end
function VoidRuntime.PrepareResume()
if not VoidRuntime.ResumeEnabled or not VoidRuntime.Window then return end
pcall(function()
VoidRuntime.Window:SaveConfig(RESUME_CONFIG)
writefile(RESUME_FILE, tostring(os.time()))
end)
VoidRuntime.QueueLoader()
end
function VoidRuntime.LoadResume()
local ok, saved = pcall(readfile, RESUME_FILE)
if not ok then return end
pcall(delfile, RESUME_FILE)
if os.time() - (tonumber(saved) or 0) < 600 then
pcall(function() VoidRuntime.Window:LoadConfig(RESUME_CONFIG) end)
end
end
function VoidRuntime.Hop(lowest)
if VoidRuntime.Hopping and os.clock() - VoidRuntime.Hopping < 25 then return false end
VoidRuntime.Hopping = os.clock()
local visited = readVisited()
visited[game.JobId] = os.time()
local open = {}
for _, server in ipairs(voidHTTPServers(lowest and 1 or 3)) do
if not visited[server.Job] and server.Count > 0 and server.Count < server.MaxPlayers - 1 then
open[#open + 1] = server
end
end
if #open == 0 then
pcall(delfile, HOP_FILE)
VoidRuntime.Hopping = nil
return false
end
table.sort(open, function(a, b) return a.Count < b.Count end)
local pick = lowest and open[1] or open[math.random(#open)]
visited[pick.Job] = os.time()
pcall(function() writefile(HOP_FILE, game:GetService("HttpService"):JSONEncode(visited)) end)
VoidRuntime.PrepareResume()
return VoidRuntime.NativeJoin(pick.Job)
end
do
local Loading
;(function()
repeat
Loading = plr.PlayerGui:WaitForChild("Main"):WaitForChild("Loading") and game:IsLoaded()
wait()
until Loading
end)()
end
World1 = game.PlaceId == 2753915549 or game.PlaceId == 85211729168715
World2 = game.PlaceId == 4442272183 or game.PlaceId == 79091703265657
World3 = game.PlaceId == 7449423635 or game.PlaceId == 100117331123089
do
Marines = function()
replicated.Remotes.CommF_:InvokeServer("SetTeam", "Marines")
end
end
do
Pirates = function()
replicated.Remotes.CommF_:InvokeServer("SetTeam", "Pirates")
end
end
if World1 then
BossList = {
"The Gorilla King",
"Bobby",
"The Saw",
"Yeti",
"Mob Leader",
"Vice Admiral",
"Saber Expert",
"Warden",
"Chief Warden",
"Swan",
"Magma Admiral",
"Fishman Lord",
"Wysper",
"Thunder God",
"Cyborg",
"Ice Admiral",
"Greybeard"
}
elseif World2 then
BossList = {
"Diamond",
"Jeremy",
"Orbitus",
"Don Swan",
"Smoke Admiral",
"Awakened Ice Admiral",
"Tide Keeper",
"Darkbeard",
"Cursed Captain",
"Order"
}
elseif World3 then
BossList = {
"Stone",
"Hydra Leader",
"Kilo Admiral",
"Captain Elephant",
"Beautiful Pirate",
"Cake Queen",
"Dough King",
"Longma",
"Soul Reaper",
"rip_indra True Form",
"Tyrant of the Skies"
}
end
if World1 then
MaterialList = {
"Leather + Scrap Metal",
"Angel Wings",
"Magma Ore",
"Fish Tail"
}
elseif World2 then
MaterialList = {
"Leather + Scrap Metal",
"Radioactive Material",
"Ectoplasm",
"Mystic Droplet",
"Magma Ore",
"Vampire Fang"
}
elseif World3 then
MaterialList = {
"Scrap Metal",
"Demonic Wisp",
"Conjured Cocoa",
"Dragon Scale",
"Gunpowder",
"Fish Tail",
"Mini Tusk"
}
end
local t1 = {
"Snow Lurker",
"Arctic Warrior",
"Hidden Key",
"Awakened Ice Admiral"
}
local t2 = {
"Part",
"SpawnLocation",
"Terrain",
"WedgePart",
"MeshPart"
}
local t3 = {
"Swan Pirate",
"Jeremy"
}
local t4 = {
"Fajita",
"Jeremy",
"Diamond"
}
local t5 = { "Cookie Crafter", "Cake Guard", "Baking Staff", "Head Baker" }
local t6 = { "Reborn Skeleton", "Living Zombie", "Demonic Soul", "Possessed Mummy" }
local t7 = {
["Pirate Millionaire"] = CFrame.new(-712.8272705078125, 98.577049255371094, 5711.9541015625),
["Pistol Billionaire"] = CFrame.new(-723.43316650390625, 147.42906188964844, 5931.9931640625),
["Dragon Crew Warrior"] = CFrame.new(7021.50439453125, 55.762702941894531, -730.12908935546875),
["Dragon Crew Archer"] = CFrame.new(6625, 378, 244),
["Female Islander"] = CFrame.new(4692.7939453125, 797.9766845703125, 858.8480224609375),
["Venomous Assailant"] = CFrame.new(4902, 670, 39),
["Marine Commodore"] = CFrame.new(2401, 123, -7589),
["Marine Rear Admiral"] = CFrame.new(3588, 229, -7085),
["Fishman Raider"] = CFrame.new(-10941, 332, -8760),
["Fishman Captain"] = CFrame.new(-11035, 332, -9087),
["Forest Pirate"] = CFrame.new(-13446, 413, -7760),
["Mythological Pirate"] = CFrame.new(-13510, 584, -6987),
["Jungle Pirate"] = CFrame.new(-11778, 426, -10592),
["Musketeer Pirate"] = CFrame.new(-13282, 496, -9565),
["Reborn Skeleton"] = CFrame.new(-8764, 142, 5963),
["Living Zombie"] = CFrame.new(-10227, 421, 6161),
["Demonic Soul"] = CFrame.new(-9579, 6, 6194),
["Posessed Mummy"] = CFrame.new(-9579, 6, 6194),
["Peanut Scout"] = CFrame.new(-1993, 187, -10103),
["Peanut President"] = CFrame.new(-2215, 159, -10474),
["Ice Cream Chef"] = CFrame.new(-877, 118, -11032),
["Ice Cream Commander"] = CFrame.new(-877, 118, -11032),
["Cookie Crafter"] = CFrame.new(-2021, 38, -12028),
["Cake Guard"] = CFrame.new(-2024, 38, -12026),
["Baking Staff"] = CFrame.new(-1932, 38, -12848),
["Head Baker"] = CFrame.new(-1932, 38, -12848),
["Cocoa Warrior"] = CFrame.new(95, 73, -12309),
["Chocolate Bar Battler"] = CFrame.new(647, 42, -12401),
["Sweet Thief"] = CFrame.new(116, 36, -12478),
["Candy Rebel"] = CFrame.new(47, 61, -12889),
Ghost = CFrame.new(5251, 5, 1111)
}
local t8 = {
RFJobsRemoteFunction = replicated.Modules.Net["RF/JobsRemoteFunction"],
RFCraft = replicated:WaitForChild("Modules"):WaitForChild("Net"):WaitForChild("RF/Craft")
}
EquipWeapon = (function(p1)
if not p1 and VoidHelpers and VoidHelpers.autoSelectWeapon then
p1 = VoidHelpers.autoSelectWeapon()
end
if not p1 then
return
end
if plr.Backpack:FindFirstChild(p1) then
plr.Character.Humanoid:EquipTool(plr.Backpack:FindFirstChild(p1))
end
end)
weaponSc = function(p2)
for _, child in pairs(plr.Backpack:GetChildren()) do
if child:IsA("Tool") and child.ToolTip == p2 then
EquipWeapon(child.Name)
end
end
end
VoidHelpers = {}
function VoidHelpers.autoSelectWeapon()
local char = plr.Character
if _G.SelectWeapon and (plr.Backpack:FindFirstChild(_G.SelectWeapon) or (char and char:FindFirstChild(_G.SelectWeapon))) then
return _G.SelectWeapon
end
local owned = plr.Backpack:GetChildren()
local held = char and char:FindFirstChildOfClass("Tool")
if held then
table.insert(owned, held)
end
local preference = { "Melee", "Sword", "Gun", "Blox Fruit" }
for _, tip in ipairs(preference) do
local best, bestLevel = nil, -1
for _, child in ipairs(owned) do
if child:IsA("Tool") and child.ToolTip == tip then
local lvl = -1
pcall(function()
lvl = child:FindFirstChild("Level") and child.Level.Value or 0
end)
if lvl > bestLevel then
bestLevel = lvl
best = child.Name
end
end
end
if best then
_G.SelectWeapon = best
return best
end
end
return nil
end
function VoidHelpers.keepEquipped()
if not _G.SelectWeapon then
VoidHelpers.autoSelectWeapon()
end
if _G.SelectWeapon then
local char = plr.Character
if char and not char:FindFirstChild(_G.SelectWeapon) then
EquipWeapon(_G.SelectWeapon)
end
end
end
function VoidHelpers.mobNameMatches(name, names)
if names == nil then
return true
end
for _, wanted in ipairs(type(names) == "table" and names or { names }) do
if name == wanted or name:sub(1, #wanted + 2) == wanted .. " [" then
return true
end
end
return false
end
function VoidHelpers.nearestMob(names, container)
local root = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
local best, bestDistance = nil, math.huge
for _, child in ipairs(root and container:GetChildren() or {}) do
local mobRoot = child:IsA("Model") and VoidHelpers.mobNameMatches(child.Name, names) and child:FindFirstChild("HumanoidRootPart")
local humanoid = mobRoot and child:FindFirstChildOfClass("Humanoid")
if humanoid and humanoid.Health > 0 then
local distance = (mobRoot.Position - root.Position).Magnitude
if distance < bestDistance then
best, bestDistance = child, distance
end
end
end
return best
end
local patrol = { key = nil, visited = {} }
function VoidHelpers.patrolSpawns(names)
local root = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
local origin = workspace:FindFirstChild("_WorldOrigin")
local spawns = origin and origin:FindFirstChild("EnemySpawns")
if not root or not spawns or names == nil then
return
end
local key = type(names) == "table" and table.concat(names, "|") or names
if patrol.key ~= key then
patrol.key, patrol.visited = key, {}
end
local best, bestDistance = nil, math.huge
local known = false
for _, spawnPart in ipairs(spawns:GetChildren()) do
if spawnPart:IsA("BasePart") and VoidHelpers.mobNameMatches(spawnPart.Name, names) then
known = true
local distance = (spawnPart.Position - root.Position).Magnitude
if distance < 30 then
patrol.visited[spawnPart] = true
elseif not patrol.visited[spawnPart] and distance < bestDistance then
best, bestDistance = spawnPart, distance
end
end
end
if best then
_tp(best.CFrame * CFrame.new(0, 20, 0))
elseif known then
patrol.visited = {}
end
end
function VoidHelpers.takeQuest(quests)
local active, title = _G.CheckQuestVisible(plr)
if active then
local data = require(replicated.Quests)
for _, quest in ipairs(quests) do
for mobName in pairs(data[quest[1]][quest[2]].Task) do
if title:find(mobName, 1, true) then
return
end
end
end
replicated.Remotes.CommF_:InvokeServer("AbandonQuest")
task.wait(0.5)
end
local quest = quests[math.random(1, #quests)]
replicated.Remotes.CommF_:InvokeServer("StartQuest", quest[1], quest[2])
task.wait(0.5)
end
function VoidHelpers.farmStatus()
local t = {
weapon = _G.SelectWeapon,
onFarm = getgenv().OnFarm,
levelFarm = _G.Level,
shouldTweenHint = "internal",
proxyExists = workspace:FindFirstChild("Rip_Indra") ~= nil,
}
local char = plr.Character
t.characterAlive = char and char:FindFirstChildOfClass("Humanoid") and char:FindFirstChildOfClass("Humanoid").Health > 0 or false
t.equippedTool = char and (char:FindFirstChildOfClass("Tool") and char:FindFirstChildOfClass("Tool").Name or nil)
return t
end
local t9 = {}
t9.__index = t9
do
t9.Alive = (function(p3)
if not p3 then
return
end
local Humanoid = p3:FindFirstChild("Humanoid")
return Humanoid and Humanoid.Health > 0
end)
end
t9.Pos = (function(p4, p5)
if typeof(p4) == "CFrame" then p4 = p4.Position end
if typeof(p4) ~= "Vector3" then return false end
return (Root.Position - p4).Magnitude <= p5
end)
t9.Dist = (function(p6, p7)
return (Root.Position - p6:FindFirstChild("HumanoidRootPart").Position).Magnitude <= p7
end)
t9.DistH = (function(p8, p9)
return (Root.Position - p8:FindFirstChild("HumanoidRootPart").Position).Magnitude > p9
end)
t9.Hover = function(mob, offset)
local root = mob:FindFirstChild("HumanoidRootPart")
if not root then
return
end
local goal = root.Position + offset
local hover = VoidRuntime.Hover
if hover and hover.Offset == offset and (goal - hover.Goal).Magnitude < 5 then
goal = hover.Goal
end
VoidRuntime.Hover = { Mob = root.Position, Goal = goal, Offset = offset, Until = os.clock() + 0.6 }
_tp(CFrame.new(goal), true)
end
t9.Lock = function(mob)
if not mob:GetAttribute("Locked") then
mob:SetAttribute("Locked", mob.HumanoidRootPart.CFrame)
end
PosMon = mob:GetAttribute("Locked").Position
BringEnemy(mob)
end
do
local SPIN = {}
for index = 1, 8 do
local angle = index * math.pi / 4
SPIN[index] = Vector3.new(math.cos(angle) * 18, 0, math.sin(angle) * 18)
end
RandomCFrame = true
t9.HoverFor = function(mob, height)
if RandomCFrame then
local offset = SPIN[math.floor(os.clock() / 0.4) % #SPIN + 1]
t9.Hover(mob, offset + Vector3.new(0, height, 0))
else
t9.Hover(mob, Vector3.new(0, height, 0))
end
end
t9.Kill = (function(p10, p11)
if p10 and p11 then
t9.Lock(p10)
EquipWeapon(_G.SelectWeapon)
local Tool = plr.Character:FindFirstChildOfClass("Tool")
t9.HoverFor(p10, Tool and Tool.ToolTip == "Blox Fruit" and (Tool.Name == "Venom-Venom" and 34 or 30) or 30)
end
end)
t9.Kill2 = t9.Kill
end
do
t9.KillSea = (function(p14, p15)
if p14 and p15 then
if not p14:GetAttribute("Locked") then
p14:SetAttribute("Locked", p14.HumanoidRootPart.CFrame)
end
PosMon = p14:GetAttribute("Locked").Position
BringEnemy(p14)
EquipWeapon(_G.SelectWeapon)
local Tool = game.Players.LocalPlayer.Character:FindFirstChildOfClass("Tool")
if (Tool and Tool.ToolTip or "") == "Blox Fruit" then
_tp(p14.HumanoidRootPart.CFrame * CFrame.new(0, 30, 0) * CFrame.Angles(0, math.rad(90), 0))
else
notween(p14.HumanoidRootPart.CFrame * CFrame.new(0, 50, 8))
wait(0.85)
notween(p14.HumanoidRootPart.CFrame * CFrame.new(0, 400, 0))
wait(1)
end
end
end)
end
t9.Sword = (function(p16, p17)
if p16 and p17 then
t9.Lock(p16)
weaponSc("Sword")
t9.HoverFor(p16, 30)
end
end)
t9.FarmStep = (function(names, isOn, attack, stay)
local mob = VoidHelpers.nearestMob(names, workspace.Enemies)
if mob then
attack = attack or t9.Kill
repeat
attack(mob, true)
task.wait(Sec)
until not isOn() or not mob.Parent or not t9.Alive(mob) or not mob:FindFirstChild("HumanoidRootPart")
return true
end
local parked = VoidHelpers.nearestMob(names, replicated)
if parked then
_tp(parked.HumanoidRootPart.CFrame * CFrame.new(0, 20, 0))
elseif not stay then
VoidHelpers.patrolSpawns(names)
end
return false
end)
t9.FarmBoss = function(name, isOn, spawn)
if VoidHelpers.nearestMob(name, workspace.Enemies) or VoidHelpers.nearestMob(name, replicated) then
t9.FarmStep(name, isOn)
else
_tp(spawn)
end
end
t9.Mas = (function(p18, p19)
if p18 and p19 then
t9.Lock(p18)
if p18.Humanoid.Health <= HealthM or VenomTransformed() then
t9.HoverFor(p18, 34)
local SelectedMasterySkills = _G.SelectedMasterySkills
if type(SelectedMasterySkills) ~= "table" then
SelectedMasterySkills = {
"Z",
"X",
"C",
"V",
"F"
}
end
for k, SelectedMasterySkill in pairs(SelectedMasterySkills) do
if type(k) == "number" then
Useskills("Blox Fruit", SelectedMasterySkill)
elseif type(k) == "string" and SelectedMasterySkill == true then
Useskills("Blox Fruit", k)
end
end
else
weaponSc("Melee")
t9.HoverFor(p18, 34)
end
end
end)
do
t9.Masgun = (function(p20, p21)
if p20 and p21 then
t9.Lock(p20)
if p20.Humanoid.Health <= HealthM then
t9.HoverFor(p20, 34)
local SelectedMasterySkills = _G.SelectedMasterySkills
if type(SelectedMasterySkills) ~= "table" then
SelectedMasterySkills = {
"Z",
"X",
"C",
"V",
"F"
}
end
for k, SelectedMasterySkill in pairs(SelectedMasterySkills) do
if type(k) == "number" then
Useskills("Gun", SelectedMasterySkill)
elseif type(k) == "string" and SelectedMasterySkill == true then
Useskills("Gun", k)
end
end
else
weaponSc("Melee")
t9.HoverFor(p20, 34)
end
end
end)
end
statsSetings = function(p22, p23)
if p22 == "Melee" then
if plr.Data.Points.Value ~= 0 then
replicated.Remotes.CommF_:InvokeServer("AddPoint", "Melee", p23)
end
elseif p22 == "Defense" then
if plr.Data.Points.Value ~= 0 then
replicated.Remotes.CommF_:InvokeServer("AddPoint", "Defense", p23)
end
elseif p22 == "Sword" then
if plr.Data.Points.Value ~= 0 then
replicated.Remotes.CommF_:InvokeServer("AddPoint", "Sword", p23)
end
elseif p22 == "Gun" then
if plr.Data.Points.Value ~= 0 then
replicated.Remotes.CommF_:InvokeServer("AddPoint", "Gun", p23)
end
elseif p22 == "Devil" and plr.Data.Points.Value ~= 0 then
replicated.Remotes.CommF_:InvokeServer("AddPoint", "Demon Fruit", p23)
end
end
BringEnemy = (function(p24)
if not _B then
return
end
if not p24 then
local HumanoidRootPart = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
if not HumanoidRootPart then
return
end
local huge = math.huge
for _, child in ipairs(workspace.Enemies:GetChildren()) do
local Humanoid = child:FindFirstChildOfClass("Humanoid")
local HumanoidRootPart2 = child:FindFirstChild("HumanoidRootPart")
if Humanoid and HumanoidRootPart2 and Humanoid.Health > 0 then
local Magnitude = (HumanoidRootPart2.Position - HumanoidRootPart.Position).Magnitude
if Magnitude < huge then
huge = Magnitude
p24 = child
end
end
end
if not p24 then
return
end
end
local function v35(p25)
local Humanoid = p25:FindFirstChildOfClass("Humanoid")
local HumanoidRootPart = p25:FindFirstChild("HumanoidRootPart")
return Humanoid and HumanoidRootPart and Humanoid.Health > 0, HumanoidRootPart, Humanoid
end
local function v38(p26)
if isnetworkowner then
return isnetworkowner(p26)
end
return p26.ReceiveAge == 0 and not p26.Anchored and p26.Velocity.Magnitude > 0
end
local function hold(root)
if not root:FindFirstChild("BodyVelocity") then
local BodyVelocity = Instance.new("BodyVelocity")
BodyVelocity.Name = "BodyVelocity"
BodyVelocity.MaxForce = Vector3.new(1e9, 1e9, 1e9)
BodyVelocity.Velocity = Vector3.zero
BodyVelocity.Parent = root
end
end
pcall(function()
if sethiddenproperty then
sethiddenproperty(plr, "SimulationRadius", math.huge)
end
local Position = p24.HumanoidRootPart.Position
for _, child in ipairs(workspace.Enemies:GetChildren()) do
if child ~= p24 then
local v42, v43, v44 = v35(child)
if v42 and child.Name == p24.Name then
local Magnitude = (v43.Position - Position).Magnitude
if Magnitude <= 350 then
hold(v43)
if Magnitude > 10 and v38(v43) then
v43.CFrame = CFrame.new(Position)
end
v43.CanCollide = false
v44.WalkSpeed = 0
v44.JumpPower = 0
end
end
end
end
if p24 and p24:FindFirstChild("HumanoidRootPart") then
hold(p24.HumanoidRootPart)
p24.HumanoidRootPart.CanCollide = false
p24.Humanoid.WalkSpeed = 0
p24.Humanoid.JumpPower = 0
end
end)
end)
do
function VenomTransformed()
local tool = plr.Character and plr.Character:FindFirstChild("Venom-Venom")
local transformed = tool and tool:FindFirstChild("Transformed")
return transformed ~= nil and transformed.Value
end
SkillReady = function(p27, p28)
local LocalPlayer = game.Players.LocalPlayer
local Name
local v50, v51, v52 = pairs(LocalPlayer.Character:GetChildren())
local v53 = geniter(v50, v51, v52)
;(function()
while true do
local v54 = table.pack(v53())
if not v54[1] then
break
end
local v55 = v54[3]
if v55:IsA("Tool") and v55.ToolTip == p27 then
Name = v55.Name
break
end
end
end)()
if not Name then
local v56, v57, v58 = pairs(LocalPlayer.Backpack:GetChildren())
for _, v1 in v56, v57, v58 do
if v1:IsA("Tool") then
if v1.ToolTip == p27 then
Name = v1.Name
break
end
end
end
end
if Name then
if LocalPlayer.PlayerGui:FindFirstChild("Main") then
if LocalPlayer.PlayerGui.Main:FindFirstChild("Skills") then
local v61 = LocalPlayer.PlayerGui.Main.Skills:FindFirstChild(Name)
if v61 then
local v62 = v61:FindFirstChild(p28)
if not v62 then
return false
end
local Title = v62:FindFirstChild("Title")
if Title and Title:IsA("TextLabel") and Title.TextColor3.R < 0.5 then
return false
end
local Cooldown = v62:FindFirstChild("Cooldown")
if Cooldown and (Cooldown.Size.X.Scale > 0 or Cooldown.AbsoluteSize.X > 0) then
return false
end
return true
end
end
end
local layer = LocalPlayer.PlayerGui:FindFirstChild("Main") and LocalPlayer.PlayerGui.Main:FindFirstChild("SkillsLayer")
local list = layer and layer:FindFirstChild("SkillList", true)
local skill = list and list:FindFirstChild(p28)
local cooldown = skill and skill:FindFirstChild("Cooldown")
if cooldown and cooldown.Size.X.Scale > 0 then
return false
end
local label = skill and skill:FindFirstChild("Level")
local needed = label and tonumber(label.Text:match("%d+"))
local tool = LocalPlayer.Character:FindFirstChild(Name) or LocalPlayer.Backpack:FindFirstChild(Name)
local mastery = tool and tool:FindFirstChild("Level")
if needed and mastery and mastery.Value < needed then
return false
end
if Name == "Venom-Venom" and p28 == "V" then
local fury = LocalPlayer.Character:FindFirstChild("Rage")
return not VenomTransformed() and fury ~= nil and fury.Value >= 100
end
end
return true
end
Useskills = function(weapon, key)
if weapon ~= "nil" then
weaponSc(weapon)
local deadline = os.clock() + 0.5
local held
repeat
held = plr.Character and plr.Character:FindFirstChildOfClass("Tool")
until held and held.ToolTip == weapon or os.clock() > deadline or not task.wait()
if not held or held.ToolTip ~= weapon or not SkillReady(weapon, key) then
return false
end
end
vim1:SendKeyEvent(true, key, false, game)
task.wait(VoidRuntime.SkillHold or 0.1)
vim1:SendKeyEvent(false, key, false, game)
return true
end
end
do
local metatable = getrawmetatable(game)
local original, hook
if getgenv().VoidNamecall then
getgenv().VoidNamecall.Aim = nil
end
local function wanted()
if not MousePos or VoidRuntime.Active == false then
return false
end
if (_G.FarmMastery_G or _G.FarmMastery_AllG) and not SoulGuitar or _G.FarmMastery_Dev or _G.FarmBlazeEM or _G.FullPrehistoric or _G.Prehis_Skills or _G.Leviathan1 or _G.Complete_Trials or _G.AimMethod then
return true
end
return os.clock() < (VoidRuntime.GlideAimUntil or 0) or VoidRuntime.Sail ~= nil and VoidRuntime.Sail.Fighting == true
end
local function install()
original = metatable.__namecall
hook = newcclosure(function(...)
if getnamecallmethod() ~= "FireServer" or not wanted() then
return original(...)
end
local arguments = table.pack(...)
local remote = arguments[1]
if typeof(remote) == "Instance" and remote.Name == "RemoteEvent" and type(arguments[2]) ~= "boolean" then
arguments[2] = MousePos
end
return original(table.unpack(arguments, 1, arguments.n))
end)
setreadonly(metatable, false)
metatable.__namecall = hook
setreadonly(metatable, true)
end
local function remove()
if hook and metatable.__namecall == hook then
setreadonly(metatable, false)
metatable.__namecall = original
setreadonly(metatable, true)
hook = nil
end
end
VoidRuntime.RemoveAimHook = remove
task.spawn(function()
while task.wait(0.2) do
if wanted() then
if not hook then
install()
end
elseif hook then
remove()
end
end
end)
end
GetLiveEnemy = function(p31)
local en = game.Workspace:FindFirstChild("Enemies")
if not en then return nil end
for _, v1 in ipairs(en:GetChildren()) do
if v1:IsA("Model") and v1.Parent == en then
local nameOk = (typeof(p31) == "table" and table.find(p31, v1.Name)) or v1.Name == p31
if nameOk then
local h = v1:FindFirstChildOfClass("Humanoid")
if h and h.Health > 0 and v1:FindFirstChild("HumanoidRootPart") then
return v1
end
end
end
end
return nil
end
GetConnectionEnemies = function(p31)
local live = GetLiveEnemy(p31)
if live then return live end
for _, child in pairs(replicated:GetChildren()) do
if child:IsA("Model") then
if (typeof(p31) == "table" and table.find(p31, child.Name) or child.Name == p31) then
local h = child:FindFirstChildOfClass("Humanoid")
if h and h.Health > 0 and child:FindFirstChild("HumanoidRootPart") then
return child
end
end
end
end
end
LowCpu = function()
local Terrain = game.Workspace.Terrain
Terrain.WaterWaveSize = 0
Terrain.WaterWaveSpeed = 0
Terrain.WaterReflectance = 0
Terrain.WaterTransparency = 0
game.Lighting.GlobalShadows = false
game.Lighting.FogEnd = 9e9
game.Lighting.Brightness = 0
settings().Rendering.QualityLevel = "Level01"
for _, descendant in pairs(game:GetDescendants()) do
if not (descendant:IsA("Part") or descendant:IsA("Union") or descendant:IsA("CornerWedgePart")) then
if not descendant:IsA("TrussPart") then
if not descendant:IsA("Decal") then
if not descendant:IsA("Texture") then
if descendant:IsA("ParticleEmitter") or descendant:IsA("Trail") then
descendant.Lifetime = NumberRange.new(0)
elseif descendant:IsA("Explosion") then
descendant.BlastPressure = 1
descendant.BlastRadius = 1
elseif descendant:IsA("Fire") or descendant:IsA("SpotLight") or descendant:IsA("Smoke") or descendant:IsA("Sparkles") then
descendant.Enabled = false
elseif descendant:IsA("MeshPart") then
descendant.Material = "Plastic"
descendant.Reflectance = 0
descendant.TextureID = 10385902758728956
end
continue
end
end
descendant.Transparency = 1
continue
end
end
descendant.Material = "Plastic"
descendant.Reflectance = 0
end
for _, child in pairs(game.Lighting:GetChildren()) do
if child:IsA("BlurEffect") or child:IsA("SunRaysEffect") or child:IsA("ColorCorrectionEffect") or child:IsA("BloomEffect") or child:IsA("DepthOfFieldEffect") then
child.Enabled = false
end
end
end
CheckF = function()
if not (GetBP("Dragon-Dragon") or GetBP("Gas-Gas")) then
if not (GetBP("Yeti-Yeti") or GetBP("Kitsune-Kitsune") or not not GetBP("T-Rex-T-Rex")) then
return
end
end
return true
end
CheckBoat = function()
for _, boat in ipairs(workspace.Boats:GetChildren()) do
local owner = boat:FindFirstChild("Owner")
if owner and tostring(owner.Value) == plr.Name then
return boat
end
end
return false
end
CheckEnemiesBoat = function()
for _, child in pairs(workspace.Enemies:GetChildren()) do
if child.Name == "FishBoat" then
if child:FindFirstChild("Health").Value > 0 then
return true
end
end
end
return false
end
CheckPirateGrandBrigade = function()
for _, child in pairs(workspace.Enemies:GetChildren()) do
if (child.Name == "PirateGrandBrigade" or child.Name == "PirateBrigade") and child:FindFirstChild("Health").Value > 0 then
return true
end
end
return false
end
CheckShark = function()
for _, child in pairs(workspace.Enemies:GetChildren()) do
if child.Name == "Shark" and t9.Alive(child) then
return true
end
end
return false
end
do
CheckTerrorShark = function()
for _, child in pairs(workspace.Enemies:GetChildren()) do
if child.Name == "Terrorshark" and t9.Alive(child) then
return true
end
end
return false
end
end
do
CheckPiranha = function()
for _, child in pairs(workspace.Enemies:GetChildren()) do
if child.Name == "Piranha" then
if t9.Alive(child) then
return true
end
end
end
return false
end
end
CheckFishCrew = function()
for _, child in pairs(workspace.Enemies:GetChildren()) do
if child.Name ~= "Fish Crew Member" then
if child.Name ~= "Haunted Crew Member" then
continue
end
end
if t9.Alive(child) then
return true
end
end
return false
end
do
CheckHauntedCrew = function()
for _, child in pairs(workspace.Enemies:GetChildren()) do
if child.Name == "Haunted Crew Member" and t9.Alive(child) then
return true
end
end
return false
end
end
do
CheckSeaBeast = function()
if workspace.SeaBeasts:FindFirstChild("SeaBeast1") then
return true
end
return false
end
end
do
CheckLeviathan = function()
if workspace.SeaBeasts:FindFirstChild("Leviathan") then
return true
end
return false
end
end
do
UpdStFruit = function()
local children, v102 = plr.Backpack:GetChildren()
for _, v1 in next, children, v102 do
StoreFruit = v1:FindFirstChild("EatRemote", true)
if StoreFruit then
replicated.Remotes.CommF_:InvokeServer("StoreFruit", StoreFruit.Parent:GetAttribute("OriginalName"), plr.Backpack:FindFirstChild(v1.Name))
end
end
end
end
collectFruits = function(p32)
if p32 then
local Character = plr.Character
for _, child in pairs(workspace:GetChildren()) do
if string.find(child.Name, "Fruit") then
child.Handle.CFrame = Character.HumanoidRootPart.CFrame
end
end
end
end
Getmoon = function()
local sky = Lighting:FindFirstChild("Sky") or Lighting:FindFirstChild("FantasySky") or Lighting:FindFirstChildOfClass("Sky")
if sky then
return sky.MoonTextureId
end
return nil
end
DropFruits = function()
local children, v109 = plr.Backpack:GetChildren()
for _, v1 in next, children, v109 do
if string.find(v1.Name, "Fruit") then
EquipWeapon(v1.Name)
wait(0.1)
if plr.PlayerGui.Main.Dialogue.Visible == true then
plr.PlayerGui.Main.Dialogue.Visible = false
end
EquipWeapon(v1.Name)
plr.Character:FindFirstChild(v1.Name).EatRemote:InvokeServer("Drop")
end
end
for _, child in pairs(plr.Character:GetChildren()) do
if string.find(child.Name, "Fruit") then
EquipWeapon(child.Name)
wait(0.1)
if plr.PlayerGui.Main.Dialogue.Visible == true then
plr.PlayerGui.Main.Dialogue.Visible = false
end
EquipWeapon(child.Name)
plr.Character:FindFirstChild(child.Name).EatRemote:InvokeServer("Drop")
end
end
end
do
GetBP = function(p33)
return plr.Backpack:FindFirstChild(p33) or plr.Character:FindFirstChild(p33)
end
end
do
GetIn = function(p34)
for _, v1 in pairs(VoidRuntime.Inventory()) do
if type(v1) == "table" then
if v1.Name == p34 then
return true
end
if plr.Character:FindFirstChild(p34) then
return true
end
if plr.Backpack:FindFirstChild(p34) then
return true
end
end
end
return false
end
end
GetM = function(p35)
for _, v1 in pairs(VoidRuntime.Inventory()) do
if type(v1) == "table" and v1.Type == "Material" and v1.Name == p35 then
return v1.Count
end
end
return 0
end
GetWP = function(p36)
local response = VoidRuntime.Inventory()
if type(response) ~= "table" then
return false
end
for _, v1 in pairs(response) do
if type(v1) == "table" and v1.Type == "Sword" then
if v1.Name == p36 then
return true
end
if plr.Character then
if plr.Character:FindFirstChild(p36) then
return true
end
end
if not plr.Backpack then
continue
end
if plr.Backpack:FindFirstChild(p36) then
return true
end
end
end
return false
end
getInfinity_Ability = function(p37, p38)
if not Root then
return
end
if p37 == "Soru" and p38 then
local next_ = next
local v122, v123 = getgc()
for _, v1 in next_, v122, v123 do
if plr.Character.Soru then
if typeof(v1) == "function" and getfenv(v1).script == plr.Character.Soru then
local next_2 = next
local v127, v128 = getupvalues(v1)
for _, v2 in next_2, v127, v128 do
if typeof(v2) == "table" then
repeat
wait(Sec)
v2.LastUse = 0
until plr.Character.Humanoid.Health <= 0
end
end
end
end
end
elseif p37 == "Energy" and p38 then
plr.Character.Energy.Changed:connect(function()
if p38 then
plr.Character.Energy.Value = Energy
end
end)
elseif p37 == "Observation" and p38 then
plr.VisionRadius.Value = math.huge
end
end
Hop = function()
VoidRuntime.Hop()
end
local Part = Instance.new("Part", workspace)
Part.Size = Vector3.new(1, 1, 1)
Part.Name = "Rip_Indra"
Part.Anchored = true
Part.CanCollide = false
Part.CanTouch = false
Part.Transparency = 1
do
local PartName = workspace:FindFirstChild(Part.Name)
if PartName and PartName ~= Part then
PartName:Destroy()
end
end
do
task.spawn((function()
while task.wait() do
pcall(function()
if Part and Part.Parent == workspace then
if shouldTween then
getgenv().OnFarm = true
else
getgenv().OnFarm = false
end
else
getgenv().OnFarm = false
end
end)
end
end))
end
do
task.spawn((function()
local LocalPlayer = game.Players.LocalPlayer
while true do
task.wait()
if not LocalPlayer.Character then
continue
end
if LocalPlayer.Character.PrimaryPart then
break
end
end
Part.CFrame = LocalPlayer.Character.PrimaryPart.CFrame
while task.wait(getgenv().OnFarm and 0 or 0.5) do
pcall(function()
if getgenv().OnFarm then
if not _G.WasOnFarm then
_G.WasOnFarm = true
end
if Part and Part.Parent == workspace then
local PrimaryPart = LocalPlayer.Character and LocalPlayer.Character.PrimaryPart
if PrimaryPart and (PrimaryPart.Position - Part.Position).Magnitude <= 200 then
PrimaryPart.CFrame = CFrame.new(Part.Position)
PrimaryPart.AssemblyLinearVelocity = Vector3.zero
elseif PrimaryPart then
local goal = VoidRuntime.TripGoal
local flying = VoidRuntime.CurrentTween and VoidRuntime.CurrentTween.PlaybackState == Enum.PlaybackState.Playing
if flying then
VoidRuntime.CurrentTween:Cancel()
end
Part.CFrame = PrimaryPart.CFrame
if flying and goal then
task.spawn(_tp, CFrame.new(goal), true)
end
end
end
local Character = LocalPlayer.Character
if Character then
for _, child in pairs(Character:GetChildren()) do
if child:IsA("BasePart") then
child.CanCollide = false
end
end
end
elseif _G.WasOnFarm then
_G.WasOnFarm = false
local Character = LocalPlayer.Character
if Character then
for _, child in pairs(Character:GetChildren()) do
if child:IsA("BasePart") then
child.CanCollide = true
end
end
end
end
end)
end
end))
end
local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("TweenService")
game:GetService("RunService")
do
local LocalPlayer = game:GetService("Players").LocalPlayer
sea1 = game.PlaceId == 2753915549 or game.PlaceId == 85211729168715
sea2 = game.PlaceId == 4442272183 or game.PlaceId == 79091703265657
sea3 = game.PlaceId == 7449423635 or game.PlaceId == 100117331123089
local t11 = {
["Tween Speed"] = 200,
["Bypass Teleport"] = false,
["Up Y"] = false,
["Up Y When Low Health"] = false,
["Same Y"] = false
}
local cFrame = CFrame.new(10641.0918, -1953.92981, 9825.07031, -0.652825892, -9.2805891e-08, -0.757508039, -2.73638356e-08, 1, -9.89323823e-08, 0.757508039, -4.38572947e-08, -0.652825892)
local cFrame2 = CFrame.new(-16271.126, 25.5847301, 1371.98755, 0.999396622, -5.78875188e-08, -0.0347310975, 5.52972779e-08, 1, -8.7544322e-08, 0.034731105, 8.28877091e-08, 0.999396741)
Convert_CFrame = function(p39)
if not p39 then
return
end
if typeof(p39) == "Vector3" then
return CFrame.new(p39)
end
if typeof(p39) == "CFrame" then
return p39
end
if typeof(p39) == "Model" then
return p39:GetPivot()
end
if p39.CFrame then
return p39.CFrame
end
return nil
end
GetDistance = function(p40, p41, p42)
if p40 == nil then
return 9e9
end
local Character = LocalPlayer.Character
if not Character then
return 9e9
end
local Humanoid = Character:FindFirstChild("Humanoid")
if not Humanoid or Humanoid.Health <= 0 then
return 9e9
end
if p41 == nil then
p41 = Character:FindFirstChild("HumanoidRootPart")
if not p41 then
return 9e9
end
end
local v151 = Convert_CFrame(p40)
local v152 = Convert_CFrame(p41)
if p42 then
return (Vector3.new(v151.X, 0, v151.Z) - Vector3.new(v152.X, 0, v152.Z)).Magnitude
end
return (v151.Position - v152.Position).Magnitude
end
InArea = function(p43)
local _WorldOrigin = workspace:FindFirstChild("_WorldOrigin")
if not _WorldOrigin then
return {
Name = ""
}
end
local v154 = Convert_CFrame(p43)
local children, v156 = _WorldOrigin.Locations:GetChildren()
for _, v1 in next, children, v156 do
if v1:FindFirstChild("Mesh") and (v154.Position - v1.Position).Magnitude <= v1.Mesh.Scale.X then
return v1
end
end
return {
Name = ""
}
end
GetSpawnPoint = function(p44)
local Pirates_ = workspace:FindFirstChild("_WorldOrigin") and workspace._WorldOrigin:FindFirstChild("PlayerSpawns") and workspace._WorldOrigin.PlayerSpawns:FindFirstChild("Pirates")
if not Pirates_ then
return
end
local children, v161 = Pirates_:GetChildren()
for _, v1 in next, children, v161 do
if v1:FindFirstChild("Part") and (v1.Part.Position - p44.Position).Magnitude <= 2500 then
return v1
end
end
end
CheckLegendaryItems = function()
local function v164(p45)
local children, v166 = LocalPlayer.Backpack:GetChildren()
for _, v1 in next, children, v166 do
if v1:IsA("Tool") then
if v1.Name == p45 then
return v1
end
if string.find(v1.Name, p45) then
return v1
end
end
end
local children2, v170 = LocalPlayer.Character:GetChildren()
for _, v1 in next, children2, v170 do
if v1:IsA("Tool") and (v1.Name == p45 or string.find(v1.Name, p45)) then
return v1
end
end
end
if v164("God's Chalice") or v164("Fist of Darkness") or v164("Sweet Chalice") or v164("Hallow Essence") or v164("Flower1") then
return true
end
return false
end
WaitForHumanoid = function()
local Character = LocalPlayer.Character
if not Character then
return nil
end
local Humanoid = Character:FindFirstChild("Humanoid")
if Humanoid then
return Humanoid
end
local v175 = tick() + 5
local Humanoid2
while true do
if not (tick() < v175) then
return nil
end
Humanoid2 = Character:FindFirstChild("Humanoid")
if Humanoid2 then
break
end
task.wait(0.1)
end
return Humanoid2
end
checkinventory = function(p46)
if p46 then
local inventory = VoidRuntime.Inventory()
for _, v1 in pairs(type(inventory) == "table" and inventory or {}) do
if v1.Name == p46 then
return true
end
end
end
return false
end
getdis = function(p47, p48)
local CFrame_ = p48 or LocalPlayer.Character.HumanoidRootPart.CFrame
return (CFrame.new(p47.X, CFrame_.Y, p47.Z).Position - CFrame.new(CFrame_.X, CFrame_.Y, CFrame_.Z).Position).Magnitude
end
CanBypassTeleport = function(p49)
local Name = InArea(p49).Name
if Name == "" then
return false
end
if t11["Bypass Teleport"] and not Name:find("Dimension") then
if not (Name:find("Submerged") or Name == "Sealed Cavern") then
if not Name:lower():find("under") and not CheckLegendaryItems() then
if LocalPlayer.Data and LocalPlayer.Data.LastSpawnPoint and LocalPlayer.Data.LastSpawnPoint.Value == "SubmergedIsland" then
return false
end
if GetDistance(p49.Position) <= 3500 then
return false
end
return true
end
end
end
return false
end
GetBypassCFrame = function(p50)
local huge = math.huge
local v182
local children = workspace._WorldOrigin.PlayerSpawns.Pirates:GetChildren()
local HumanoidRootPart = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
if not HumanoidRootPart then
return nil
end
for _, v1 in next, children, nil do
if v1:FindFirstChild("Part") and (p50.Position - HumanoidRootPart.Position).Magnitude >= 3000 and GetSpawnPoint(v1.Part) ~= GetSpawnPoint(HumanoidRootPart) and (v1.Part.Position - HumanoidRootPart.Position).Magnitude <= 10000 and (v1.Part.Position - p50.Position).Magnitude <= huge then
huge = (v1.Part.Position - p50.Position).Magnitude
v182 = v1
end
end
return v182
end
BypassTP = function(p51)
local Character = LocalPlayer.Character
if not Character then
return
end
local v188 = WaitForHumanoid()
if not v188 or v188.Health <= 0 then
return
end
if CanBypassTeleport(p51) and GetBypassCFrame(p51) then
local v189 = GetBypassCFrame(p51)
if v189 and v189:FindFirstChild("Part") then
Character.LastSpawnPoint.Disabled = true
ReplicatedStorage.Remotes.CommF_:InvokeServer("SetLastSpawnPoint", v189.Name)
ReplicatedStorage.Remotes.CommF_:InvokeServer("SetSpawnPoint")
Character:PivotTo(v189.Part.CFrame)
v188:ChangeState(15)
;(function()
while true do
task.wait()
if not LocalPlayer.Character then
continue
end
if WaitForHumanoid() and WaitForHumanoid().Health > 0 then
break
end
end
end)()
end
end
end
local portalBlockedUntil = 0
requestentrance = function(p52)
if getdis(p52) < 1000 or os.clock() < portalBlockedUntil then
return
end
local Position = p52
if typeof(p52) == "CFrame" then
Position = p52.Position
end
local t12
if sea1 then
t12 = {
Sky3 = Vector3.new(-7894, 5547, -380),
Sky3Exit = Vector3.new(-4607, 874, -1667),
UnderWater = Vector3.new(61163, 11, 1819),
["Underwater City"] = Vector3.new(61165.19140625, 0.18704631924629211, 1897.379150390625),
["Pirate Village"] = Vector3.new(-1242.4625244140625, 4.7870597839355469, 3901.282958984375),
UnderwaterExit = Vector3.new(4050, -1, -1814)
}
else
return
end
local v194
local huge = math.huge
for _, v1 in pairs(t12) do
local Magnitude = typeof(v1) == "Vector3" and (v1 - Position).Magnitude or (v1.Position - Position).Magnitude
if Magnitude < huge then
huge = Magnitude
v194 = v1
end
end
if v194 and huge and huge < getdis(p52) then
pcall(function()
if VoidRuntime.CurrentTween then
VoidRuntime.CurrentTween:Cancel()
end
end)
local before = LocalPlayer.Character.HumanoidRootPart.Position
ReplicatedStorage.Remotes.CommF_:InvokeServer("requestEntrance", v194)
wait(1)
if (LocalPlayer.Character.HumanoidRootPart.Position - before).Magnitude < 300 then
portalBlockedUntil = os.clock() + 20
end
end
end
local PORTALS = sea2 and {
{ Vector3.new(-6496.9, 89, -116.5), Vector3.new(920.5, 154.9, 32839) }, -- graveyard ship, Cursed Ship
{ Vector3.new(-287, 306.1, 592.9), Vector3.new(2284.9, 15.5, 910.5) } -- mansion roof, Swan Room
} or {
{ Vector3.new(-5060, 318.5, -3193), Vector3.new(-12463, 378.3, -7566) }, -- castle, floating turtle mansion
{ Vector3.new(-5027, 318.5, -3206), Vector3.new(5651, 1017.3, -350) }, -- castle, Hydra Island
{ Vector3.new(-5097, 318.5, -3178), Vector3.new(-16799, 84.3, 291) } -- castle, Tiki Outpost
}
local MYSTERIOUS_FORCE = Vector3.new(3032.78, 2283.85, -7321.48)
local walkInBlockedUntil, waitingSince, waitingAt = 0, nil, nil
local nextTempleRequest = 0
local function inTemple(position)
return position.X > 20000 and position.Y > 12000
end
local function portalRoute(from, to, hops)
local best, entry = (to - from).Magnitude, nil
if hops > 0 then
for _, pair in ipairs(PORTALS) do
for side = 1, 2 do
local cost = (pair[side] - from).Magnitude + 600 + portalRoute(pair[3 - side], to, hops - 1)
if cost < best then
best, entry = cost, pair[side]
end
end
end
end
return best, entry
end
local function portalStop(from, to)
local humanoid = plr.Character:FindFirstChildOfClass("Humanoid")
if not humanoid or humanoid.Sit then
return
end
if inTemple(from) ~= inTemple(to) then
local leaving = inTemple(from)
if not leaving and (from - MYSTERIOUS_FORCE).Magnitude > 12 then
local _, entry = portalRoute(from, MYSTERIOUS_FORCE, 2)
return CFrame.new(entry or MYSTERIOUS_FORCE)
end
if os.clock() > nextTempleRequest then
nextTempleRequest = os.clock() + 4
task.spawn(function()
local stashed = ReplicatedStorage.MapStash:FindFirstChild("Temple of Time")
if stashed and not leaving then
stashed.Parent = workspace.Map
end
ReplicatedStorage.Remotes.CommF_:InvokeServer("RaceV4Progress", leaving and "TeleportBack" or "Teleport")
end)
end
return CFrame.new(from)
end
if os.clock() < walkInBlockedUntil or (to - from).Magnitude < 1500 then
return
end
local _, entry = portalRoute(from, to, 2)
if not entry then
waitingAt = nil
return
end
if (from - entry).Magnitude < 12 then
if waitingAt ~= entry then
waitingAt, waitingSince = entry, os.clock()
elseif os.clock() - waitingSince > 8 then
waitingAt = nil
walkInBlockedUntil = os.clock() + 120
return
elseif os.clock() - waitingSince > 3 then
return CFrame.new(entry + Vector3.new(0, 30, 0))
end
end
return CFrame.new(entry)
end
local submarineDown = cFrame2
local submarineUp = CFrame.new(11427.9, -2152, 9732)
local nextBoarding = 0
local function onSubmergedIsland(position)
return position.Y < -1000 and (Vector3.new(position.X, 0, position.Z) - Vector3.new(cFrame.X, 0, cFrame.Z)).Magnitude < 6000
end
function submarineStop(from, to)
local leaving = onSubmergedIsland(from)
if leaving == onSubmergedIsland(to) then
return nil
end
local stop = leaving and submarineUp or submarineDown
if (from - stop.Position).Magnitude < 12 and os.clock() > nextBoarding then
nextBoarding = os.clock() + 6
task.spawn(function()
local Net = ReplicatedStorage.Modules.Net
if leaving then
Net["RF/SubmarineTransportation"]:InvokeServer("InitiateTeleport", "Tiki Outpost")
else
Net["RF/SubmarineWorkerSpeak"]:InvokeServer("AskKilledTikiBoss")
task.wait(0.5)
Net["RF/SubmarineWorkerSpeak"]:InvokeServer("TravelToSubmergedIsland")
end
end)
end
return stop
end
_tp = (function(p53, fromHover)
local cFrame3
if typeof(p53) == "Vector3" then
cFrame3 = CFrame.new(p53)
elseif typeof(p53) == "CFrame" then
cFrame3 = p53
else
cFrame3 = p53 and p53.CFrame
end
if not cFrame3 then
return
end
if not plr.Character or not plr.Character:FindFirstChild("HumanoidRootPart") then
return
end
local HumanoidRootPart = plr.Character.HumanoidRootPart
local hover = VoidRuntime.Hover
if VoidRuntime.Helm.Driving() then
plr.Character.Humanoid.Sit = false
end
if not fromHover and hover and os.clock() < hover.Until and (cFrame3.Position - hover.Mob).Magnitude <= 60 then
return VoidRuntime.CurrentTween
end
VoidRuntime.TripGoal = cFrame3.Position
cFrame3 = sea3 and submarineStop(HumanoidRootPart.Position, cFrame3.Position)
or (sea2 or sea3) and portalStop(HumanoidRootPart.Position, cFrame3.Position) or cFrame3
local running = VoidRuntime.CurrentTween
if running and VoidRuntime.TweenGoal and running.PlaybackState == Enum.PlaybackState.Playing
and (VoidRuntime.TweenGoal - cFrame3.Position).Magnitude < 0.5 then
VoidRuntime.NavHoldUntil = math.max(VoidRuntime.NavHoldUntil or 0, os.clock() + 2)
return running
end
pcall(function()
if CanBypassTeleport(cFrame3) then
BypassTP(cFrame3)
task.wait(0.5)
end
end)
pcall(function()
requestentrance(cFrame3)
end)
local Magnitude = (cFrame3.Position - HumanoidRootPart.Position).Magnitude
local speed = Magnitude <= 15 and (getgenv().TweenSpeedNear or 180) or getgenv().TweenSpeedFar or 150
local tweenInfo = TweenInfo.new(Magnitude / speed, Enum.EasingStyle.Linear)
local tween = game:GetService("TweenService"):Create(Part, tweenInfo, {
CFrame = CFrame.new(cFrame3.Position)
})
if plr.Character.Humanoid.Sit == true then
Part.CFrame = CFrame.new(Part.Position.X, cFrame3.Y, Part.Position.Z)
end
if os.clock() >= (VoidRuntime.NavSuppressUntil or 0) then
VoidRuntime.NavHoldUntil = os.clock() + tweenInfo.Time + 2
shouldTween = true
end
VoidRuntime.CurrentTween = tween
VoidRuntime.TweenGoal = cFrame3.Position
tween:Play()
task.spawn((function()
while tween.PlaybackState == Enum.PlaybackState.Playing do
if shouldTween then
task.wait(0.1)
else
tween:Cancel()
break
end
end
if shouldTween then getgenv().OnFarm = true end
end))
return tween
end)
end
VoidRuntime.Helm = {}
do
local Helm = VoidRuntime.Helm
local SEA_LEVEL = -4
local LOOK_AHEAD = 1000
local controller = replicated.Controllers:FindFirstChild("BoatController")
local seatRemote = replicated.Modules.Net:FindFirstChild("RE/ServerSeat")
local input, gameSample, boats
local goal, goalUntil = nil, 0
local axes = { throttle = 0, steer = 0, boost = false }
local slowSince
local heading, plannedAt = nil, 0
local satAt = 0
local function hook()
if input or not controller then
return input ~= nil
end
local ok, reader = pcall(require, controller.Input)
if not ok or type(reader) ~= "table" or type(reader.sample) ~= "function" then
return false
end
boats = require(controller)
input, gameSample = reader, reader.sample
input.sample = function()
if goal and os.clock() < goalUntil and VoidRuntime.Active ~= false then
return axes
end
return gameSample()
end
return true
end
function Helm.Unhook()
if input then
input.sample = gameSample
input = nil
end
if Helm.Probe then
Helm.Probe:Destroy()
end
end
function Helm.Busy()
return os.clock() < (Helm.BoardingUntil or 0) or Helm.Driving()
end
function Helm.Seat(boat)
local seat = boat and boat:FindFirstChild("VehicleSeat")
return seat and seat:IsA("BasePart") and seat or nil
end
function Helm.Driving(boat)
local character = plr.Character
if not character or not character:HasTag("ServerSeated") then
return false
end
if boat then
local seat = Helm.Seat(boat)
return seat ~= nil and seat:GetAttribute("ServerSeatOccupant") == plr.UserId
end
return character:GetAttribute("ServerSeatKind") == "Vehicle"
end
function Helm.Sit(boat)
local character = plr.Character
local root = character and character:FindFirstChild("HumanoidRootPart")
local seat = Helm.Seat(boat)
if not root or not seat or not seatRemote then
return false
end
if Helm.Driving(boat) then
return true
end
if os.clock() - satAt < 3.5 then
return false
end
Helm.BoardingUntil = os.clock() + 3
VoidRuntime.Nav.Release()
task.wait(0.1)
for _, child in ipairs(root:GetChildren()) do
if child:IsA("BodyMover") then
child:Destroy()
end
end
root.CFrame = seat.CFrame * CFrame.new(0, 5, 0)
satAt = os.clock()
seatRemote:FireServer("Sit", seat)
local deadline = os.clock() + 2
repeat
task.wait(0.1)
until Helm.Driving(boat) or os.clock() > deadline
Helm.BoardingUntil = 0
return Helm.Driving(boat)
end
function Helm.Pose(boat)
if not hook() then
return boat:GetPivot()
end
return boats.getPose(boat) or boat:GetPivot()
end
local formations, reefs, simulation, driving
local function seaLists()
if formations == nil then
local function load(find)
local ok, module = pcall(function()
return require(find())
end)
return ok and module or false
end
formations = load(function() return replicated.Modules.World.SeaFormations end)
reefs = load(function() return replicated.RockGenerator.Layout end)
simulation = load(function() return replicated.Modules.Boats.Sim end)
driving = load(function() return controller.Driving end)
end
end
local function rockNear(x, z, margin)
seaLists()
return formations and formations.isEnabled() and formations.isReady() and formations.isNear(x, z, margin) or false
end
local function rocksAround(center, reach, keel)
seaLists()
local round, walls = {}, {}
local fromX, fromZ, toX, toZ = center.X - reach, center.Z - reach, center.X + reach, center.Z + reach
if reefs then
for _, reef in ipairs(reefs.reefsIn(fromX, fromZ, toX, toZ, {})) do
if reef.top > keel then
table.insert(round, reef)
end
end
end
if formations and formations.isEnabled() and formations.isReady() then
formations.footprintsIn(fromX, fromZ, toX, toZ, walls)
end
return round, walls
end
local BEAM_SPARE = 12 -- studs of water that have to stay between the hull and a rock
local COMFORT = 60 -- more than this is not worth a detour
local HORIZON, STEP = 6, 0.3 -- seconds
local lookAhead = { Land = {}, LandAt = -math.huge }
local function helmState(boat, pose)
seaLists()
local driven = driving and driving.get()
local predictor = driven and driven.predictor
if not predictor or not simulation then
return
end
local params, stats, state = driven.params, predictor.stats, predictor.current
local top = math.max(simulation.getMaxSpeed(stats, state.tick) * 1.2, 30)
local steering = simulation.Steering
local length = params.modelSize.Z
return {
Yaw = state.yaw, Speed = state.speed, Rudder = state.steer, Top = top,
Rate = math.max(steering.turnRate(params, stats, top), 0.05), Swing = math.max(steering.swingRate(params, stats, top), 0.05),
Pivot = pose * CFrame.new(steering.pivot(params, 1)).Position,
Lead = length * 0.1, Radius = params.modelSize.X / 2, Half = length / 2,
Keel = pose.Position.Y + params.centerOffset.Y - params.modelSize.Y / 2
}
end
local function wrap(angle)
return (angle + math.pi) % (2 * math.pi) - math.pi
end
local function clearance(helm, x, z, yaw, round, walls)
local forwardX, forwardZ = -math.sin(yaw), -math.cos(yaw)
local radius, ends = helm.Radius, helm.Half - helm.Radius
local least, room = COMFORT, math.huge
x, z = x - forwardX * helm.Lead, z - forwardZ * helm.Lead
local far = helm.Half + COMFORT
for _, reef in ipairs(round) do
local toX, toZ = reef.x - x, reef.z - z
local range = far + reef.radius
local square = toX * toX + toZ * toZ
if square < range * range then
room = 0
local along = math.clamp(toX * forwardX + toZ * forwardZ, -ends, ends)
local sideX, sideZ = toX - forwardX * along, toZ - forwardZ * along
least = math.min(least, math.sqrt(sideX * sideX + sideZ * sideZ) - reef.radius - radius)
else
room = math.min(room, math.sqrt(square) - range)
end
end
for _, wall in ipairs(walls) do
local toX, toZ = wall.x - x, wall.z - z
local range = far + wall.reach
local square = toX * toX + toZ * toZ
if square < range * range then
room = 0
for part = -3, 3 do
local along = ends * part / 3
local gapX, gapZ = toX - forwardX * along, toZ - forwardZ * along
local across = math.abs(gapZ * wall.lx - gapX * wall.lz) - wall.halfX
local down = math.abs(gapX * wall.lx + gapZ * wall.lz) - wall.halfZ
local outside = math.sqrt(math.max(across, 0) ^ 2 + math.max(down, 0) ^ 2)
least = math.min(least, (outside > 0 and outside or math.max(across, down)) - radius)
end
else
room = math.min(room, math.sqrt(square) - range)
end
end
return least, room
end
local function rehearse(helm, aim, round, walls, held)
local x, z, yaw = helm.Pivot.X, helm.Pivot.Z, helm.Yaw
local speed, rudder = helm.Speed, helm.Rudder
local tightest = COMFORT
local goalSpeed = held and -helm.Top / 1.4 or helm.Top
local start, room = clearance(helm, x, z, yaw, round, walls)
for step = 1, (held and 3 or HORIZON) / STEP do
local input = held or math.clamp(-wrap(aim - yaw) * 3, -1, 1)
if math.abs(input) >= 0.5 then
rudder = math.clamp(rudder + helm.Swing * input * STEP, -helm.Rate, helm.Rate)
else
rudder = rudder * 0.2
end
speed = speed + math.clamp(goalSpeed - speed, -helm.Top * STEP, helm.Top * STEP / 2.4)
yaw = yaw - rudder * math.abs(speed) / helm.Top * STEP
x, z = x - math.sin(yaw) * speed * STEP, z - math.cos(yaw) * speed * STEP
room = room - math.abs(speed) * STEP
if room <= 0 then
local free
free, room = clearance(helm, x, z, yaw, round, walls)
if free < BEAM_SPARE and free < start - 1 then
return step * STEP, free, x, z, yaw
end
start = math.max(start, math.min(free, BEAM_SPARE))
tightest = math.min(tightest, free)
end
end
return math.huge, tightest, x, z, yaw
end
local landParams = RaycastParams.new()
local nearParams = OverlapParams.new()
landParams.FilterType, nearParams.FilterType = Enum.RaycastFilterType.Include, Enum.RaycastFilterType.Include
landParams.FilterDescendantsInstances, nearParams.FilterDescendantsInstances = { workspace.Map }, { workspace.Map }
landParams.RespectCanCollide, nearParams.RespectCanCollide = true, true
nearParams.MaxParts = 1
local function freeWater(helm, yaw)
local forward = CFrame.Angles(0, yaw, 0).LookVector
local center = helm.Pivot - CFrame.Angles(0, helm.Yaw, 0).LookVector * helm.Lead
local best = LOOK_AHEAD
for _, height in ipairs({ SEA_LEVEL - 8, SEA_LEVEL + 4, SEA_LEVEL + 35 }) do
local hit = workspace:Blockcast(CFrame.new(center.X, height, center.Z) * CFrame.Angles(0, yaw, 0), Vector3.new(math.min(helm.Radius * 2 + BEAM_SPARE, 500), 1, 1), forward * LOOK_AHEAD, landParams)
if hit then
best = math.min(best, hit.Distance)
end
end
return math.max(best - helm.Half, 0)
end
local function plan(helm, target)
local here = helm.Pivot
local gap = target - here
local wanted = math.atan2(-gap.X, -gap.Z)
local round, walls = rocksAround(here, helm.Top * HORIZON + helm.Half + COMFORT, helm.Keel)
if os.clock() - lookAhead.LandAt > 0.6 then
lookAhead.LandAt, lookAhead.Land = os.clock(), {}
lookAhead.OpenSea = #workspace:GetPartBoundsInBox(CFrame.new(here.X, SEA_LEVEL + 15, here.Z), Vector3.new(2 * LOOK_AHEAD + 400, 50, 2 * LOOK_AHEAD + 400), nearParams) == 0
end
local function land(yaw)
if lookAhead.OpenSea then
return LOOK_AHEAD
end
local slice = math.round(yaw / (2 * math.pi) * 30) % 30
if not lookAhead.Land[slice] then
lookAhead.Land[slice] = freeWater(helm, slice / 30 * 2 * math.pi)
end
return lookAhead.Land[slice]
end
local function judge(step)
local yaw = wanted + step * math.rad(12)
local seconds, tight, x, z = rehearse(helm, yaw, round, walls)
local free = land(yaw)
if free < LOOK_AHEAD - helm.Half - 1 then
seconds = math.min(seconds, free / helm.Top)
end
local left = math.sqrt((target.X - x) ^ 2 + (target.Z - z) ^ 2) / helm.Top
local cost = left + math.max(COMFORT - tight, 0) / COMFORT * 1.5 + math.abs(wrap(yaw - (lookAhead.Heading or yaw))) * 0.4
if seconds < HORIZON then
cost = cost + 20 + (HORIZON - seconds) * 10
end
return yaw, cost, seconds, tight
end
local best, bestCost, bestSeconds, tight = judge(0)
if bestSeconds < HORIZON or tight < COMFORT * 0.6 then
for _, step in ipairs({ 1, 2, 3, 4, 5, 7, 9, 11, 13, 15 }) do
for _, side in ipairs({ step, -step }) do
local yaw, cost, seconds = judge(side)
if cost < bestCost then
best, bestCost, bestSeconds = yaw, cost, seconds
end
end
end
end
lookAhead.Heading = best
local back
if bestSeconds < 2.2 then
local side = wrap(best - helm.Yaw) > 0 and -1 or 1
local bestBack = 0.6
for _, held in ipairs({ side, 0, -side }) do
local seconds = math.min(rehearse(helm, nil, round, walls, held), 3)
if seconds > bestBack + 0.3 then
back, bestBack = held, seconds
end
end
end
return best, bestSeconds, back
end
local CELL = 50
local CHART_RANGE = 1300 -- how far ahead a way is looked up at once
local solid, solidCount = {}, 0
local probe
local way, wayIndex, charting = nil, 1, false
local wayAt = 0
local function blocked(x, z)
local key = x * 100000 + z
local known = solid[key]
if known and os.clock() - known.At < 25 then
return known.Land
end
if not probe then
probe = Instance.new("Part")
probe.Name = "VantaHubProbe"
probe.Anchored, probe.CanCollide, probe.CanQuery, probe.CanTouch = true, false, false, false
probe.Transparency = 1
probe.Size = Vector3.new(84, 40, 84)
probe.Parent = workspace
Helm.Probe = probe
end
probe.CFrame = CFrame.new(x * CELL, SEA_LEVEL + 16, z * CELL)
local round, walls = rocksAround(probe.Position, 42, SEA_LEVEL - 12)
local land = #walls > 0 and rockNear(x * CELL, z * CELL, 42)
for _, reef in ipairs(round) do
land = land or (Vector3.new(reef.x, 0, reef.z) - Vector3.new(x * CELL, 0, z * CELL)).Magnitude < reef.radius + 42
end
known = { Land = land or workspace:GetPartsInPart(probe, nearParams)[1] ~= nil, At = os.clock() }
solidCount = solidCount + 1
if solidCount > 6000 then
solid, solidCount = {}, 0
end
solid[key] = known
return known.Land
end
function Helm.FindWay(from, to, isLand, breathe, cell, range, limit)
local CELL = cell or CELL
local startX, startZ = math.round(from.X / CELL), math.round(from.Z / CELL)
local goalX, goalZ = math.round(to.X / CELL), math.round(to.Z / CELL)
local reach = (range or CHART_RANGE) / CELL
local heap, cost, parent, closed = {}, {}, {}, {}
local STEP = 100000
local function push(node, rank)
local index = #heap + 1
heap[index] = { node, rank }
while index > 1 do
local up = index // 2
if heap[up][2] <= heap[index][2] then
break
end
heap[up], heap[index] = heap[index], heap[up]
index = up
end
end
local function pop()
local top, last = heap[1], table.remove(heap)
if #heap > 0 then
heap[1] = last
local index = 1
while true do
local child = index * 2
if child > #heap then
break
end
if child < #heap and heap[child + 1][2] < heap[child][2] then
child = child + 1
end
if heap[index][2] <= heap[child][2] then
break
end
heap[child], heap[index] = heap[index], heap[child]
index = child
end
end
return top[1]
end
local function left(x, z)
return math.sqrt((x - goalX) * (x - goalX) + (z - goalZ) * (z - goalZ))
end
local function id(x, z)
return (x - startX + 1000) * STEP + (z - startZ + 1000)
end
local first = id(startX, startZ)
cost[first] = 0
push(first, left(startX, startZ))
for _ = 1, limit or 4000 do
if #heap == 0 then
return nil
end
local node = pop()
if not closed[node] then
closed[node] = true
local x, z = node // STEP - 1000 + startX, node % STEP - 1000 + startZ
local done = (x - startX) * (x - startX) + (z - startZ) * (z - startZ) >= reach * reach or (x == goalX and z == goalZ)
or (range and math.max(math.abs(x - goalX), math.abs(z - goalZ)) <= 2)
if done then
local route = {}
while node do
table.insert(route, 1, Vector3.new((node // STEP - 1000 + startX) * CELL, 0, (node % STEP - 1000 + startZ) * CELL))
node = parent[node]
end
return route
end
local narrow = isLand(x + 1, z) or isLand(x - 1, z) or isLand(x, z + 1) or isLand(x, z - 1)
for dx = -1, 1 do
for dz = -1, 1 do
local nextX, nextZ = x + dx, z + dz
local following = id(nextX, nextZ)
if (dx ~= 0 or dz ~= 0) and not closed[following] and not isLand(nextX, nextZ)
and (dx == 0 or dz == 0 or not isLand(x, nextZ) and not isLand(nextX, z)) then
local total = cost[node] + math.sqrt(dx * dx + dz * dz) * (narrow and 2 or 1)
if not cost[following] or total < cost[following] then
cost[following], parent[following] = total, node
push(following, total + left(nextX, nextZ) * (range and 1.3 or 1))
end
end
end
end
end
if breathe then
breathe()
end
end
return nil
end
local function chart(from)
if charting or os.clock() - wayAt < 4 then
return
end
charting, wayAt = true, os.clock()
local target = goal
task.spawn(function()
local slice = os.clock()
local ok, route = pcall(Helm.FindWay, from, target, blocked, function()
if os.clock() - slice > 0.006 then
task.wait()
slice = os.clock()
end
end)
charting, wayAt = false, os.clock()
Helm.Way = ok and route and #route or tostring(route)
if ok and route and #route > 2 then
way, wayIndex = route, 1
end
end)
end
local function followWay(pose)
if not way then
return nil
end
local here = Vector3.new(pose.Position.X, 0, pose.Position.Z)
local best, bestDistance = wayIndex, math.huge
for index = wayIndex, math.min(wayIndex + 8, #way) do
local distance = (way[index] - here).Magnitude
if distance < bestDistance then
best, bestDistance = index, distance
end
end
wayIndex = best
if best >= #way - 1 or bestDistance > 250 then
way = nil
return nil
end
return way[math.min(best + 6, #way)]
end
local backing = nil
local function steer()
local boat = Helm.Boat
local pose = Helm.Pose(boat)
local helm = helmState(boat, pose)
if not helm then
axes.throttle, axes.steer = 0, 0
return
end
local now = os.clock()
Helm.Speed = math.abs(helm.Speed)
if now - plannedAt > 0.2 then
plannedAt = now
local seconds, back
heading, seconds, back = plan(helm, followWay(pose) or goal)
Helm.HitIn, Helm.Clear = seconds, seconds < math.huge and seconds * helm.Top or LOOK_AHEAD
if back and (not backing or now > backing.To) then
backing = { Rudder = back, From = now, To = now + 3 }
Helm.Backed = (Helm.Backed or 0) + 1
elseif backing and now - backing.From > 1.2 and seconds > 4 then
backing = nil
end
if seconds < 3 then
chart(pose.Position)
end
end
if Helm.Speed < 12 and not backing then
slowSince = slowSince or now
if now - slowSince > 2.5 then
slowSince = nil
backing = { Rudder = 0, From = now, To = now + 3 }
chart(pose.Position)
end
else
slowSince = nil
end
if backing and now < backing.To then
axes.throttle, axes.steer = -127, backing.Rudder * 127
return
end
backing = nil
axes.throttle, axes.steer = 127, math.round(math.clamp(-wrap(heading - helm.Yaw) * 3, -1, 1) * 127)
end
local LONG_CELL = 150
local long = { At = -math.huge }
local function openLine(from, to, limit)
local gap = (to - from) * Vector3.new(1, 0, 1)
local length = math.min(gap.Magnitude, limit or math.huge)
for distance = 0, length, 110 do
local point = from + gap.Unit * distance
if rockNear(point.X, point.Z, 100) then
return false
end
end
return true
end
function Helm.Detour(from, target)
from, target = from * Vector3.new(1, 0, 1), target * Vector3.new(1, 0, 1)
if (target - from).Magnitude < 300 then
return target
end
if long.Way then
local best, bestDistance = long.Index, math.huge
for index = long.Index, math.min(long.Index + 14, #long.Way) do
local distance = (long.Way[index] - from).Magnitude
if distance < bestDistance then
best, bestDistance = index, distance
end
end
if bestDistance > 1500 or (long.Goal - target).Magnitude > 1200 or best >= #long.Way - 1 then
long.Way = nil
else
long.Index = best
for ahead = 9, 2, -1 do
local point = long.Way[math.min(best + ahead, #long.Way)]
if openLine(from, point) then
return point
end
end
return long.Way[math.min(best + 2, #long.Way)]
end
end
if not long.Busy and os.clock() - long.At > 3 then
long.At = os.clock()
if not openLine(from, target) then
long.Busy = true
task.spawn(function()
local slice = os.clock()
local ok, route = pcall(Helm.FindWay, from, target, function(x, z)
return rockNear(x * LONG_CELL, z * LONG_CELL, 120)
end, function()
if os.clock() - slice > 0.006 then
task.wait()
slice = os.clock()
end
end, LONG_CELL, math.huge, 60000)
long.Busy, long.At = false, os.clock() + (ok and route and 0 or 40)
Helm.LongWay = ok and route and #route or tostring(route)
if ok and route and #route > 3 then
long.Way, long.Index, long.Goal = route, 1, target
end
end)
end
end
return target
end
function Helm.Go(boat, position)
if not hook() then
return false
end
if Helm.Boat ~= boat then
Helm.Boat, slowSince, way = boat, nil, nil
end
goal, goalUntil = Helm.Detour(Helm.Pose(boat).Position, position), os.clock() + 1
return true
end
VoidRuntime.Connect(game:GetService("RunService").Heartbeat, function()
if goal and os.clock() < goalUntil and Helm.Boat and Helm.Boat.Parent and Helm.Driving(Helm.Boat) then
local ok, err = pcall(steer)
if not ok then
Helm.Error = err
end
elseif goal then
goal = nil
end
end)
end
VoidRuntime.Sail = {
TurnAfter = 15000,
Dealer = CFrame.new(-16927.451, 9.086, 433.864), -- Tiki Outpost boat dealer, place version 475
HomePoint = CFrame.new(-16279, 50, 536), -- "Set Home Point" NPC of Tiki Outpost, answers within about 10 studs
Zones = {
["Lv 1"] = Vector3.new(-21998, 0, -682),
["Lv 2"] = Vector3.new(-26780, 0, -823),
["Lv 3"] = Vector3.new(-31172, 0, -2257),
["Lv 4"] = Vector3.new(-34055, 0, -2560),
["Lv 5"] = Vector3.new(-38888, 0, -2163),
["Lv 6"] = Vector3.new(-44542, 0, -1245)
}
}
do
local Sail = VoidRuntime.Sail
local leg, legKey = 1, nil
local DETOURS = {
{ flag = "TreasureIsland", names = { "TreasureIsland", "Shipwreck" }, island = true },
{ flag = "SeaBeast1", names = { "SeaBeast" } },
{ flag = "TerrorShark", names = { "Terrorshark" } },
{ flag = "Shark", names = { "Shark" } },
{ flag = "SeaAnimals", names = { "WildIsland" }, island = true, near = 1200 }
}
local MIRAGE_FIGHTS = { SeaBeast1 = true, TerrorShark = true }
local passed = {}
local lastPurchase = 0
local spawnAttempts = 0
local resetFrom
local CREATURES = {
Shark = "Shark",
Terrorshark = "TerrorShark",
Piranha = "Piranha",
["Fish Crew Member"] = "MobCrew",
["Haunted Crew Member"] = "HCM"
}
local SHIPS = {
FishBoat = "FishBoat",
PirateBrigade = "PGB",
PirateGrandBrigade = "PGB"
}
local function shipFlag(model)
local kind = tostring(model:GetAttribute("NpcShip") or model.Name)
if kind:find("Ghost") or kind:find("Haunted") then
return "GhostShip"
end
return SHIPS[kind] or SHIPS[model.Name]
end
local BEASTS = {
SeaBeast1 = "SeaBeast1",
Leviathan = "Leviathan1"
}
local function me()
local character = plr.Character
local root = character and character:FindFirstChild("HumanoidRootPart")
local humanoid = character and character:FindFirstChildOfClass("Humanoid")
if root and humanoid and humanoid.Health > 0 then
return root, humanoid
end
end
local function flat(position)
return Vector3.new(position.X, 0, position.Z)
end
local heading
local function follow(position)
local root = me()
if not root then
return
end
local tolerance = math.max((position - root.Position).Magnitude * 0.1, 12)
if not heading or (heading - position).Magnitude > tolerance then
heading = position
end
_tp(CFrame.new(heading))
end
local raidShips = setmetatable({}, { __mode = "k" })
local function shipHealth(model)
local value = model:FindFirstChild("Health") or model:FindFirstChild("Humanoid")
return value and value:IsA("ValueBase") and value or nil
end
local function enemyShips()
local ships = {}
for _, folder in ipairs({ workspace.Enemies, workspace.Boats }) do
for _, model in ipairs(folder:GetChildren()) do
local owner = model:FindFirstChild("Owner")
if shipFlag(model) and not (owner and owner:IsA("ObjectValue") and owner.Value) and shipHealth(model) then
table.insert(ships, model)
end
end
end
return ships
end
local function markRaids()
local ships = enemyShips()
for _, model in ipairs(ships) do
local group = 0
for _, other in ipairs(ships) do
if (other:GetPivot().Position - model:GetPivot().Position).Magnitude < 1500 then
group = group + 1
end
end
if group >= 3 then
raidShips[model] = true
end
end
end
function Sail.AimPart(model)
return model:FindFirstChild("Leviathan Segment") or model:FindFirstChild("Engine") or model:FindFirstChild("HumanoidRootPart")
or model:FindFirstChild("RootPart") -- sea beasts since place version 476
end
local function atBoat(model)
local seat = CREATURES[model.Name] and model.Name ~= "Terrorshark" and VoidRuntime.Helm.Seat(CheckBoat())
local part = seat and model:FindFirstChild("HumanoidRootPart")
return part ~= nil and part ~= false and (part.Position - seat.Position).Magnitude < 300
end
local function nearTerrorshark(root)
for _, model in ipairs(workspace.Enemies:GetChildren()) do
local part = _G.TerrorShark and model.Name == "Terrorshark" and t9.Alive(model) and model:FindFirstChild("HumanoidRootPart")
if part and (part.Position - root.Position).Magnitude < 800 then
return model
end
end
end
local function boatUnderAttack()
local root = me()
if root and nearTerrorshark(root) then
return false
end
for _, model in ipairs(workspace.Enemies:GetChildren()) do
if CREATURES[model.Name] and _G[CREATURES[model.Name]] and t9.Alive(model) and atBoat(model) then
return true
end
end
return false
end
function Sail.Animals()
local animals = {}
for _, model in ipairs(game:GetService("CollectionService"):GetTagged("SeaAnimalGait")) do
if model:IsA("Model") and model:IsDescendantOf(workspace) and model:FindFirstChild("HumanoidRootPart") and t9.Alive(model) then
table.insert(animals, model)
end
end
return animals
end
function Sail.Target(any)
local root = me()
if not root then
return
end
markRaids()
local terrorshark = nearTerrorshark(root)
if terrorshark then
return terrorshark, "creature", "TerrorShark"
end
local best, kind, flag
local bestDistance = 2000
local function consider(model, newKind, newFlag, part)
if _G.FindMirage and not any and not MIRAGE_FIGHTS[newFlag] then
return
end
local distance = part and (part.Position - root.Position).Magnitude
if distance and distance < bestDistance and Sail.Protect and atBoat(model) then
distance = distance * 0.1
end
if distance and distance < bestDistance and (any or _G[newFlag]) then
best, kind, flag, bestDistance = model, newKind, newFlag, distance
end
end
for _, model in ipairs(workspace.Enemies:GetChildren()) do
if CREATURES[model.Name] then
if t9.Alive(model) then
consider(model, "creature", CREATURES[model.Name], model:FindFirstChild("HumanoidRootPart"))
end
end
end
for _, model in ipairs(Sail.Animals()) do
consider(model, "creature", "SeaAnimals", model.HumanoidRootPart)
end
for _, model in ipairs(enemyShips()) do
if shipHealth(model).Value > 0 and (any or not (Sail.SkipRaids and raidShips[model])) then
consider(model, "ship", shipFlag(model), Sail.AimPart(model))
end
end
for _, model in ipairs(workspace.SeaBeasts:GetChildren()) do
local health = model:FindFirstChild("Health")
if BEASTS[model.Name] and health and health.Value > 0 then
consider(model, "beast", BEASTS[model.Name], Sail.AimPart(model))
end
end
return best, kind, flag
end
function Sail.LeftAloneShips()
local ships = {}
for _, model in ipairs(enemyShips()) do
if shipHealth(model).Value > 0 and ((Sail.SkipRaids and raidShips[model]) or not _G[shipFlag(model)]) then
table.insert(ships, model)
end
end
return ships
end
function Sail.Board()
local root, humanoid = me()
if not root then
return
end
local own = VoidRuntime.Helm.Seat(CheckBoat())
local atSeat = own and (own.Position - root.Position).Magnitude < 40
if not humanoid.Sit and not atSeat and root.Position.Y < 5 and root.Position.Y > -200 and not VoidRuntime.Helm.Busy() then
Sail.Status = "Climbing out of the water"
_tp(CFrame.new(root.Position + Vector3.new(0, 90, 0)))
task.wait(0.6)
root, humanoid = me()
if not root then
return
end
end
local distance = (Sail.Dealer.Position - root.Position).Magnitude
local spawnsAtDealer = plr.Data.SpawnPoint.Value == "Tiki"
if Sail.ResetWhenLost and not spawnsAtDealer and not humanoid.Sit and distance < 1500 and spawnAttempts < 5 then
if (Sail.HomePoint.Position - root.Position).Magnitude > 5 then
_tp(Sail.HomePoint)
return
end
spawnAttempts = spawnAttempts + 1
replicated.Remotes.CommF_:InvokeServer("SetSpawnPoint")
task.wait(0.5)
end
if plr.Character:GetAttribute("FULL_TRANSFORMATIONServer") == 1 then
Sail.Status = "Turning back to normal to sit down"
VoidRuntime.TurnBack()
return
end
local boat = CheckBoat()
local seat = VoidRuntime.Helm.Seat(boat)
if boat and not seat and (boat:GetPivot().Position - root.Position).Magnitude < 1000 then
return
end
if seat and Sail.ResetWhenLost and (seat.Position - root.Position).Magnitude > 5000 then
seat = nil
end
if seat and not VoidRuntime.Helm.Driving(boat) and (seat.Position - root.Position).Magnitude > distance + 1500 then
seat = nil
end
if seat and Sail.ReplaceDamaged and not _G.FindLair and not Sail.Target(true) and boat.Humanoid.Value < (boat:GetAttribute("OriginalMaxHealth") or 0) * (Sail.ReplaceBelow or 30) / 100 then
seat = nil
end
if seat then
if VoidRuntime.Helm.Driving(boat) then
return boat
elseif (seat.Position - root.Position).Magnitude > 12 then
Sail.Status = "Flying to the boat"
_tp(seat.CFrame * CFrame.new(0, 5, 0))
elseif VoidRuntime.Helm.Sit(boat) then
return boat
end
return
end
local spawns = workspace._WorldOrigin.PlayerSpawns:FindFirstChild(tostring(plr.Team))
local spawnPoint = spawns and spawns:FindFirstChild(plr.Data.SpawnPoint.Value)
if resetFrom and (distance < 2500 or (root.Position - resetFrom).Magnitude > 3000) then
resetFrom = nil
end
if Sail.ResetWhenLost and not resetFrom and spawnPoint and distance - (spawnPoint:GetPivot().Position - Sail.Dealer.Position).Magnitude > 2500 then
resetFrom = root.Position
Sail.Status = "Respawning next to the boat dealer"
humanoid.Health = 0
task.wait(6)
return
end
if distance > 10 then
Sail.Status = "Flying to the boat dealer"
_tp(Sail.Dealer)
elseif os.clock() - lastPurchase > 3 then
lastPurchase = os.clock()
for _, name in ipairs({ _G.SelectedBoat or "Guardian", "Beast Hunter", "PirateGrandBrigade", "MarineGrandBrigade", "PirateBrigade", "PirateSloop" }) do
if replicated.Remotes.CommF_:InvokeServer("BuyBoat", name) == 1 then
break
end
end
end
end
local DODGE_RANGE = { Terrorshark = 1100, SeaBeast1 = 1300, FishBoat = 1300 }
function Sail.DodgePoint(position)
if not _G.DodgeSea then
return
end
local push = Vector3.zero
for _, folder in ipairs({ workspace.Enemies, workspace.SeaBeasts }) do
for _, model in ipairs(folder:GetChildren()) do
local range = DODGE_RANGE[model.Name]
local part = range and not _G[CREATURES[model.Name] or BEASTS[model.Name] or SHIPS[model.Name]] and Sail.AimPart(model)
if part and part.Position.Y > -5000 then
local away = flat(position) - flat(part.Position)
if away.Magnitude < range then
push = push + (away.Magnitude > 1 and away.Unit or Vector3.xAxis) * (1 - away.Magnitude / range)
end
end
end
end
for _, location in ipairs(workspace._WorldOrigin.Locations:GetChildren()) do
if not _G.SeaBeast1 and location:IsA("BasePart") and location.Name:find("^Rumbling Waters") then
local range = (location:GetAttribute("IslandRadius") or 1000) + 1200
local away = flat(position) - flat(location.Position)
if away.Magnitude < range then
push = push + (away.Magnitude > 1 and away.Unit or Vector3.xAxis) * 2 * (1 - away.Magnitude / range)
end
end
end
for _, model in ipairs(Sail.LeftAloneShips()) do
local part = Sail.AimPart(model)
local away = part and flat(position) - flat(part.Position)
if away and away.Magnitude < 1400 then
push = push + (away.Magnitude > 1 and away.Unit or Vector3.xAxis) * (1 - away.Magnitude / 1400)
end
end
return push.Magnitude > 0 and position + push.Unit * 1500 or nil
end
function Sail.Cruise(key, route)
if Sail.Fighting or Sail.Visiting or Sail.Paused or Sail.AtDungeon then
return false
end
local body, human = me()
if body and human.Health > 0 then
local share = human.Health / human.MaxHealth
Sail.Healing = share < (Sail.Healing and 0.85 or 0.35)
if Sail.Healing then
Sail.Status = "Healing high above the sea"
human.Sit = false
local away = Vector3.zero
for _, model in ipairs(workspace.Enemies:GetChildren()) do
local part = CREATURES[model.Name] and model:FindFirstChild("HumanoidRootPart")
local gap = part and body.Position - part.Position
if gap and gap.Magnitude < 350 then
away = away + flat(gap)
end
end
if away.Magnitude > 1 then
away = away.Unit * 700
end
_tp(CFrame.new(flat(body.Position) + away + Vector3.new(0, 450, 0)))
return false
end
end
local boat = Sail.Board()
if not boat then
Sail.Status = Sail.Status or "Getting on the boat"
return false
end
local root = me()
if not VoidRuntime.Helm.Go(boat, flat(root.Position)) then
Sail.Status = "The game's steering could not be read, rejoin and load the script again"
return false
end
local danger = Sail.DodgePoint(root.Position)
if danger then
Sail.Status = "Steering around a sea enemy"
if os.clock() - (Sail.DodgedAt or 0) > 40 then
Sail.DodgeStart = os.clock()
end
Sail.DodgedAt = os.clock()
if os.clock() - Sail.DodgeStart > 15 and #route > 1 then
Sail.DodgeStart = os.clock()
leg = leg % #route + 1
end
local ahead = Sail.InBounds(route[math.min(leg, #route)]) - flat(root.Position)
local out = flat(danger) - flat(root.Position)
if ahead.Magnitude > 1 and out.Magnitude > 1 and ahead.Unit:Dot(out.Unit) > -0.7 then
danger = flat(root.Position) + (out.Unit + ahead.Unit * 0.8).Unit * 1500
end
VoidRuntime.Helm.Go(boat, Sail.InBounds(danger))
return true
end
if _G.EscapeRough then
for _, location in ipairs(workspace._WorldOrigin.Locations:GetChildren()) do
if location:IsA("BasePart") and location.Name:find("^Rough Sea") then
local offset = flat(root.Position) - flat(location.Position)
local radius = location:GetAttribute("IslandRadius") or math.max(location.Size.X, location.Size.Z) / 2
if offset.Magnitude < radius + 200 then
Sail.Status = "Leaving the rough sea"
VoidRuntime.Helm.Go(boat, Sail.InBounds(flat(location.Position) + (offset.Magnitude > 1 and offset.Unit or Vector3.xAxis) * (radius + 1200)))
return true
end
end
end
end
local dungeon = not _G.FindMirage and _G.SeaDungeon and Sail.DungeonEntrance()
if dungeon and (flat(dungeon.Position) - flat(root.Position)).Magnitude > (Sail.LairDistance or math.huge) then
dungeon = nil
end
if dungeon and not Sail.LeftDungeon(dungeon) then
Sail.Status = "Sailing to a Sea Lair"
VoidRuntime.Helm.Go(boat, Sail.InBounds(dungeon.Position))
return true
end
local lair, kind = Sail.FarLair(root.Position)
if lair and not Sail.LairsEnough then
Sail.Status = "Sailing to a Lair in sight (" .. kind .. ")"
VoidRuntime.Helm.Go(boat, Sail.InBounds(lair))
return true
end
for _, detour in ipairs(DETOURS) do
local seen = (not _G.FindMirage or MIRAGE_FIGHTS[detour.flag]) and _G[detour.flag] and Sail.Far(detour.names, function(position)
local spot = tostring(position)
local close = (flat(position) - flat(root.Position)).Magnitude < (detour.near or 2000)
if close and detour.island then
passed[spot] = true
end
return close or passed[spot]
end)
if seen then
Sail.Status = "Sailing to something in sight"
VoidRuntime.Helm.Go(boat, Sail.InBounds(seen))
return true
end
end
if legKey ~= key then
legKey, leg = key, 1
end
if (flat(root.Position) - Sail.InBounds(route[leg])).Magnitude < 300 then
leg = leg % #route + 1
end
Sail.Status = ("Sailing, %d studs to the next turn"):format((flat(root.Position) - Sail.InBounds(route[leg])).Magnitude)
VoidRuntime.Helm.Go(boat, Sail.InBounds(route[leg]))
return true
end
local EDGE_MARGIN = 5000
function Sail.InBounds(position)
local ok, inside = pcall(function()
local map = require(replicated.Modules.World.SeaMap).get()
local center = map and Vector3.new(map.frame.x, 0, map.frame.z)
local offset = center and flat(position) - center
if offset and offset.Magnitude > map.frame.edge - EDGE_MARGIN then
return center + offset.Unit * (map.frame.edge - EDGE_MARGIN)
end
end)
return ok and inside or flat(position)
end
function Sail.DungeonEntrance()
local root = me()
local best, bestDistance
for _, location in ipairs(workspace._WorldOrigin.Locations:GetChildren()) do
if location:IsA("BasePart") and type(location:GetAttribute("IslandRadius")) == "number" and not Sail.EventName(location.Name)
and not (Sail.LeftDungeon and Sail.LeftDungeon(location)) then
local distance = root and (flat(location.Position) - flat(root.Position)).Magnitude or 0
if not best or distance < bestDistance then
best, bestDistance = location, distance
end
end
end
return best
end
function Sail.Far(names, skip)
local records = replicated:FindFirstChild("SeaImposters")
local root = me()
local best, bestDistance
for _, record in ipairs(root and records and records:GetChildren() or {}) do
local pivot = record:GetAttribute("Pivot")
for _, name in ipairs(names) do
if typeof(pivot) == "CFrame" and (record.Name:sub(1, #name) == name or tostring(record:GetAttribute("Sheet")):sub(1, #name) == name) and not (skip and skip(pivot.Position)) then
local distance = (flat(pivot.Position) - flat(root.Position)).Magnitude
if not best or distance < bestDistance then
best, bestDistance = pivot.Position, distance
end
end
end
end
return best
end
local EVENT_NAMES = {
["Mirage Island"] = "Mirage Island", MysticIsland = "Mirage Island",
["Kitsune Island"] = "Kitsune Island", KitsuneIsland = "Kitsune Island",
["Prehistoric Island"] = "Prehistoric Island", PrehistoricIsland = "Prehistoric Island",
["Frozen Dimension"] = "Frozen Dimension", LeviathanGate = "Leviathan Gate",
["Treasure Island"] = "Treasure Island", TreasureIsland = "Treasure Island", Shipwreck = "Haunted Shipwreck",
WildIsland = "Wild Island",
["Rumbling Waters"] = "Rumbling Waters", ["Rough Sea"] = "Rough Sea", RogueWave = "Rogue Wave", Twister = "Twister",
SeaBeast = "Sea Beast", Terrorshark = "Terrorshark"
}
local function eventName(name)
for start, title in pairs(EVENT_NAMES) do
if name:sub(1, #start) == start then
return title
end
end
end
Sail.EventName = eventName
function Sail.Sights()
local root = me()
local nearest = {}
local function add(title, position)
local distance = title and root and (flat(position) - flat(root.Position)).Magnitude
if distance and distance < (nearest[title] or math.huge) then
nearest[title] = distance
end
end
for _, location in ipairs(workspace._WorldOrigin.Locations:GetChildren()) do
if location:IsA("BasePart") then
add(eventName(location.Name), location.Position)
end
end
local dungeon = Sail.DungeonEntrance()
if dungeon then
add("Sea Dungeon Entrance", dungeon.Position)
end
for _, model in ipairs(Sail.Animals()) do
add(model:GetAttribute("Animal") or "Boar Or Crab", model:GetPivot().Position)
end
local records = replicated:FindFirstChild("SeaImposters")
for _, record in ipairs(records and records:GetChildren() or {}) do
local pivot = record:GetAttribute("Pivot")
if typeof(pivot) == "CFrame" then
add(eventName(record.Name) or eventName(tostring(record:GetAttribute("Sheet"))), pivot.Position)
end
end
for _, model in ipairs(workspace.SeaBeasts:GetChildren()) do
local part = Sail.AimPart(model)
if part and part.Position.Y > -5000 then
add(eventName(model.Name), part.Position)
end
end
pcall(function()
local bosses = require(replicated.Modules.World.SeaBosses)
for _, body in ipairs(bosses.getBodies()) do
add(body.kind == "KingGravelhead" and "King Gravelhead" or body.kind, bosses.headAt(body, workspace:GetServerTimeNow()))
end
end)
local sights = {}
for title, distance in pairs(nearest) do
table.insert(sights, { name = title, distance = distance })
end
table.sort(sights, function(a, b)
return a.distance < b.distance
end)
return sights
end
function Sail.Route()
local zone = Sail.Zones[_G.DangerSc]
if zone then
return _G.DangerSc .. Sail.TurnAfter, { zone, zone + Vector3.new(0, 0, Sail.TurnAfter) }
end
return Sail.SearchRoute()
end
function Sail.SearchRoute()
local start, side = Sail.Zones["Lv 6"], Sail.TurnAfter
return "search" .. side, {
start - Vector3.new(side, 0, 0),
start + Vector3.new(-side, 0, side),
start + Vector3.new(0, 0, side),
start
}
end
function Sail.Search(find, picture)
local found = find()
if found then
local _, humanoid = me()
if humanoid and humanoid.Sit then
humanoid.Sit = false
end
return found
end
local seen = picture and Sail.Far({ picture })
if seen then
Sail.Cruise("seen" .. picture, { seen })
else
Sail.Cruise(Sail.SearchRoute())
end
end
Sail.SkillKeys = { Z = true, X = true, C = true, V = true }
Sail.SkillWeapons = { ["Blox Fruit"] = true, Melee = true, Sword = true, Gun = true }
VoidRuntime.PickedSet = function(selected)
local set = {}
for key, value in pairs(selected) do
if type(key) == "number" then
set[value] = true
elseif value == true then
set[key] = true
end
end
return set
end
local function transformingFruit()
for _, holder in ipairs({ plr.Character, plr.Backpack }) do
for _, tool in ipairs(holder:GetChildren()) do
if tool:IsA("Tool") and tool.ToolTip == "Blox Fruit" and tool:FindFirstChild("Transformed") then
return true
end
end
end
return plr.Data.DevilFruit.Value == "Dragon-Dragon"
end
function Sail.Skills(part, isOn, everything)
for _, group in ipairs({ { "Blox Fruit", "Z", "X", "C", "V", "F" }, { "Melee", "Z", "X", "C" }, { "Sword", "Z", "X" }, { "Gun", "Z", "X" } }) do
local formed = VoidRuntime.IsTransformed()
if (formed or VoidRuntime.Glide.OnlyFruit) and group[1] ~= "Blox Fruit" then
return
end
for index = 2, #group do
if not isOn() or not part.Parent then
return
end
MousePos = part.Position
AitSeaSkill_Custom = part.CFrame
local transforms = group[index] == "V" and group[1] == "Blox Fruit" and transformingFruit()
if (everything and group[index] ~= "F" or Sail.SkillWeapons[group[1]] and Sail.SkillKeys[group[index]]) and not transforms
and not (formed and group[index] == "F") and SkillReady(group[1], group[index]) then
Sail.LastSkill = group[1] .. " " .. group[index]
Useskills(group[1], group[index])
task.wait(0.25)
end
end
end
end
function Sail.Click(part)
local root = me()
for _, holder in ipairs({ plr.Character, plr.Backpack }) do
for _, tool in ipairs(holder:GetChildren()) do
local click = tool:IsA("Tool") and tool.ToolTip == "Blox Fruit" and tool:FindFirstChild("LeftClickRemote")
if root and click then
click:FireServer((part.Position - root.Position).Unit, 1, true)
return
end
end
end
end
local PARK_DISTANCE = 1000
function Sail.Park(model, isOn)
local started = os.clock()
local startDistance
while Sail.Protect and isOn() and os.clock() - started < 8 do
local root, humanoid = me()
local part = Sail.AimPart(model)
if not root or not humanoid.Sit or not part or part.Position.Y < -5000 then
return
end
local away = flat(root.Position) - flat(part.Position)
startDistance = startDistance or away.Magnitude
if away.Magnitude >= PARK_DISTANCE or os.clock() - started > 2.5 and away.Magnitude < startDistance + 250 then
return
end
local direction = away.Magnitude > 1 and away.Unit or Vector3.zAxis
VoidRuntime.Helm.Go(CheckBoat(), flat(part.Position) + direction * (PARK_DISTANCE + 100))
task.wait()
end
end
local HEIGHTS = { FishBoat = 45, PirateBrigade = 45, PirateGrandBrigade = 50, Terrorshark = 150 }
local function strike(model, part)
local tool = plr.Character and plr.Character:FindFirstChildOfClass("Tool")
if not tool then
return
elseif tool.ToolTip == "Gun" then
VoidRuntime.Aim.ShootGun(part)
elseif tool.ToolTip == "Melee" or tool.ToolTip == "Sword" then
replicated.Modules.Net["RE/RegisterAttack"]:FireServer(0)
require(replicated.Global).SendHitsToServer(part, { { model, part } })
end
end
local function circle(radius)
local angle = os.clock() * 110 / radius
return Vector3.new(math.cos(angle) * radius, 0, math.sin(angle) * radius)
end
local function recover(position, kind)
local _, humanoid = me()
if not humanoid or humanoid.Health > humanoid.MaxHealth * (kind == "beast" and 0.5 or 0.35) then
return false
end
local deadline = os.clock() + 60
local height, lastHealth = 400, humanoid.Health
repeat
if humanoid.Health < lastHealth - 1 then
height = math.min(height + 60, 1600)
end
lastHealth = humanoid.Health
local refuge = position + Vector3.new(0, height, 0)
if kind == "beast" then
local root = me()
local away = root and flat(root.Position) - flat(position) or Vector3.zero
away = away.Magnitude > 1 and away.Unit or Vector3.xAxis
refuge = flat(position) + away * 1700 + Vector3.new(0, position.Y + height - 400, 0)
end
follow(refuge)
task.wait(0.1)
_, humanoid = me()
until not humanoid or humanoid.Health > humanoid.MaxHealth * 0.75 or os.clock() > deadline
return true
end
local function fight(model, kind, flag)
local function isOn()
return _G[flag] and (not _G.FindMirage or MIRAGE_FIGHTS[flag]) and model.Parent ~= nil and not (VoidRuntime.Christmas and VoidRuntime.Christmas.Busy and VoidRuntime.Christmas.Busy())
end
local _, humanoid = me()
if humanoid and humanoid.Sit then
Sail.Park(model, isOn)
humanoid.Sit = false
task.wait(0.2)
end
if kind == "creature" and not HEIGHTS[model.Name] then
while isOn() and t9.Alive(model) and model:FindFirstChild("HumanoidRootPart") and me() do
if model.Name ~= "Terrorshark" and nearTerrorshark(me()) then
return
end
if not recover(model:GetPivot().Position) then
t9.Kill(model, true)
end
task.wait()
end
return
end
local value = shipHealth(model)
local function health()
return value and value.Value or model.Humanoid.Health
end
local shooting = false
local lastClick = 0
local lastBoatCheck = os.clock()
local lastSeen
local lastHealth, lastHurtAt = health(), os.clock()
while isOn() and health() > 0 and me() do
local part = Sail.AimPart(model)
if not part then
return
end
if health() ~= lastHealth then
lastHealth, lastHurtAt = health(), os.clock()
end
if kind ~= "beast" and Sail.Protect and os.clock() - lastBoatCheck > 1 then
lastBoatCheck = os.clock()
if boatUnderAttack() then
return
end
end
local diving = part.Position.Y < -5000
if diving then
if not lastSeen or os.clock() - lastHurtAt > 90 then
return
end
elseif kind == "beast" then
local water = workspace.Map:FindFirstChild("WaterBase-Plane")
lastSeen = Vector3.new(part.Position.X, (water and water.Position.Y or 0) + 200, part.Position.Z)
else
lastSeen = part.Position + Vector3.new(0, HEIGHTS[model.Name] or 45, 0)
end
if not recover(lastSeen, kind) then
if kind == "beast" and _G.SeaBeastM1 and not diving then
follow(part.Position + Vector3.new(0, 15, 0) + circle(40))
else
follow(kind == "beast" and lastSeen + circle(110) or lastSeen)
end
end
MousePos = part.Position
local inRange = plr:DistanceFromCharacter(diving and lastSeen or part.Position) <= 400
if inRange and not shooting then
shooting = true
task.spawn(function()
pcall(Sail.Skills, part, isOn, kind == "ship" and _G.ShipSkills ~= false)
shooting = false
end)
end
if inRange and not diving and os.clock() - lastClick > 0.2 then
lastClick = os.clock()
if _G.SeaM1 ~= false then
Sail.Click(part)
if kind == "ship" or _G.SeaBeastM1 then
strike(model, part)
end
end
end
task.wait()
end
end
spawn(function()
while task.wait(0.1) do
local christmas = VoidRuntime.Christmas
Sail.Paused = christmas ~= nil and christmas.Busy ~= nil and christmas.Busy()
local model, kind, flag
if not Sail.Paused and not Sail.AtDungeon then
model, kind, flag = Sail.Target()
end
if model then
Sail.Enemy = model
Sail.Fighting = true
Sail.Status = "Fighting: " .. model.Name
pcall(fight, model, kind, flag)
Sail.Fighting = false
end
end
end)
end
do
local Sail = VoidRuntime.Sail
local taken = setmetatable({}, { __mode = "k" })
local REACH = 2500
local function rootPart()
return plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
end
local function isOn()
return _G.TreasureIsland and not _G.FindMirage and not Sail.Fighting and not Sail.Paused and not Sail.AtDungeon and VoidRuntime.Active ~= false
end
local function flat(position)
return Vector3.new(position.X, 0, position.Z)
end
local function islands()
local found = {}
for _, model in ipairs(workspace.Map:GetChildren()) do
if model.Name:find("^TreasureIsland") or model.Name:find("^WildIsland") or model.Name:find("^Shipwreck") then
table.insert(found, model)
end
end
return found
end
local function loot(island)
local list = {}
local chests = island:FindFirstChild("Chests")
for _, chest in ipairs(chests and chests:GetChildren() or {}) do
if chest:IsA("BasePart") and not taken[chest] then
table.insert(list, { part = chest })
end
end
for _, prompt in ipairs(island:GetDescendants()) do
if prompt:IsA("ProximityPrompt") and prompt.Enabled and not taken[prompt] and prompt.Parent:IsA("BasePart")
and (prompt.Name == "DigPrompt" or prompt:HasTag("CavePick")) then
table.insert(list, { part = prompt.Parent, prompt = prompt })
end
end
return list
end
local function goTo(position)
local root = rootPart()
local deadline = os.clock() + (root and (root.Position - position).Magnitude / 100 or 0) + 10
while isOn() and os.clock() < deadline do
root = rootPart()
if not root then
return false
elseif (root.Position - position).Magnitude < 4 then
return true
end
_tp(CFrame.new(position))
task.wait(0.1)
end
return false
end
local function take(item)
if not goTo(item.part.Position + Vector3.new(0, item.prompt and 3 or 0, 0)) then
return false
end
if item.prompt then
item.prompt:InputHoldBegin()
task.wait(item.prompt.HoldDuration + 0.5)
item.prompt:InputHoldEnd()
else
task.wait(0.4)
end
return true
end
function Sail.VisitTreasure()
local root = rootPart()
local visited = false
for _, island in ipairs(islands()) do
if root and (flat(island:GetPivot().Position) - flat(root.Position)).Magnitude < REACH then
for _, item in ipairs(loot(island)) do
if not isOn() then
return true
end
visited = true
Sail.Visiting = true
local humanoid = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
if humanoid and humanoid.Sit then
humanoid.Sit = false
task.wait(0.3)
end
if take(item) or not Sail.Fighting then
taken[item.prompt or item.part] = true
end
end
end
end
return visited
end
spawn(function()
while task.wait(2) do
if isOn() then
pcall(Sail.VisitTreasure)
Sail.Visiting = false
end
end
end)
end
do
local Sail = VoidRuntime.Sail
local tagged = game:GetService("CollectionService")
local REACH = 2500
local GIVE_UP = 90 -- seconds without a copy or a portal
local left = setmetatable({}, { __mode = "k" })
local function flat(position)
return Vector3.new(position.X, 0, position.Z)
end
function Sail.LeftDungeon(entrance)
return left[entrance] == true
end
local KINDS = {
Skyward = "Eagle (Skyward)", Burning = "Burning", NorthDragon = "North Dragon", Demonic = "Demonic", Venom = "Venom", Crystal = "Crystal", Pain = "Pain"
}
local seenLairs = {}
function Sail.FarLair(from)
local records = _G.SeaDungeon and not _G.FindMirage and replicated:FindFirstChild("SeaImposters")
local best, bestDistance, bestKind
for _, record in ipairs(records and records:GetChildren() or {}) do
local kind, pivot = record:GetAttribute("RiftKind"), record:GetAttribute("Pivot")
local title = kind and KINDS[kind] or kind
if kind and typeof(pivot) == "CFrame" and record:GetAttribute("DemonicStage") ~= "Closed" and (not KINDS[kind] or not Sail.LairKinds or Sail.LairKinds[title]) then
local distance = (flat(pivot.Position) - flat(from)).Magnitude
if distance < 1500 then
seenLairs[record] = true
elseif not seenLairs[record] and distance <= (Sail.LairDistance or math.huge) and (not best or distance < bestDistance) then
best, bestDistance, bestKind = pivot.Position, distance, title
end
end
end
return best, bestKind
end
Sail.LairKindNames = { "Eagle (Skyward)", "Burning", "North Dragon", "Demonic", "Venom", "Crystal", "Pain" }
Sail.LairsDone = 0
local function announce(text)
if _G.LairMessages and VoidRuntime.Alert then
VoidRuntime.Alert("Sea Lair", text)
end
end
local function rootPart()
return plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
end
local function insideCave()
local ok, snapshot = pcall(function()
return require(replicated.Controllers.CaveController):GetSnapshot()
end)
return ok and snapshot ~= nil
end
local function copyAt(center, radius)
local best, bestDistance
for _, model in ipairs(workspace.Enemies:GetChildren()) do
local part = model:FindFirstChild("HumanoidRootPart")
if part and t9.Alive(model) and (part.Position - center).Magnitude < radius then
local distance = plr:DistanceFromCharacter(part.Position)
if not best or distance < bestDistance then
best, bestDistance = model, distance
end
end
end
return best
end
local function openPortal(center, radius)
local state = require(replicated.Modules.CaveState)
for _, gate in ipairs(tagged:GetTagged("DungeonRift")) do
if gate:IsA("BasePart") and gate:IsDescendantOf(workspace) and (gate.Position - center).Magnitude < radius
and state.riftAdmits(gate.Parent, plr.UserId, workspace:GetServerTimeNow()) then
return gate
end
end
end
local function closesIn(gate)
local deadline = gate.Parent and gate.Parent:GetAttribute("RiftDeadline")
return type(deadline) == "number" and deadline - workspace:GetServerTimeNow() or nil
end
local lairData
local function lairView()
if not lairData then
for _, value in pairs(debug.getupvalues(require(replicated.Controllers.CaveDungeonController).getBag)) do
if type(value) == "table" and rawget(value, "resultOpen") ~= nil then
lairData = value
end
end
end
return lairData and lairData.view, lairData
end
local entryRemote = replicated.Modules.Net:FindFirstChild("RE/CaveGate")
if entryRemote then
VoidRuntime.Connect(entryRemote.OnClientEvent, function(entry)
if _G.SeaDungeon and Sail.AtDungeon and type(entry) == "table" and not (entry.leaving or entry.blocked or entry.lock) then
entryRemote:FireServer("Enter")
elseif _G.SeaDungeon and Sail.AtDungeon and type(entry) == "table" and entry.leaving then
local view = lairView()
if view and view.phase == "Escape" then
entryRemote:FireServer("Leave")
end
end
end)
end
local function nearestTagged(tag, range, skip)
local root = rootPart()
local best, bestDistance, bestPosition
for _, item in ipairs(root and tagged:GetTagged(tag) or {}) do
if item:IsDescendantOf(workspace) and (item:IsA("BasePart") or item:IsA("Model")) and not (skip and skip[item]) then
local position = item:GetPivot().Position
local distance = (position - root.Position).Magnitude
if distance < (bestDistance or range) then
best, bestDistance, bestPosition = item, distance, position
end
end
end
return best, bestPosition
end
local threats = {}
local lairRemote = replicated.Modules.Net:FindFirstChild("RE/CaveDungeon")
if lairRemote then
VoidRuntime.Connect(lairRemote.OnClientEvent, function(packet)
local event = type(packet) == "table" and packet.type == "Event" and packet.event
local data = type(event) == "table" and event.name == "Cue" and event.data
local root = rootPart()
if not _G.SeaDungeon or not root or type(data) ~= "table" then
return
end
local now = os.clock()
local wait = tonumber(data.delay) or tonumber(data.seconds) or tonumber(data.warn)
if data.player == plr and type(data.radius) == "number" and type(data.seconds) == "number" then
table.insert(threats, { from = now + math.max(data.seconds - 0.9, 0), to = now + data.seconds + 0.4, radius = data.radius })
elseif typeof(data.at) == "Vector3" and typeof(data.toward) == "Vector3" and type(data.delay) == "number" then
table.insert(threats, { from = now, to = now + data.delay + 0.5, at = data.at, toward = data.toward })
elseif typeof(data.at) == "Vector3" and type(data.radius) == "number" then
table.insert(threats, { from = now, to = now + (wait or 1) + 0.4, at = data.at, circle = data.radius })
elseif type(data.spots) == "table" then
for _, spot in pairs(data.spots) do
spot = type(spot) == "table" and (spot.at or spot.position) or spot
spot = typeof(spot) == "CFrame" and spot.Position or spot
if typeof(spot) == "Vector3" then
table.insert(threats, { from = now, to = now + (wait or 0.8) + 0.4, at = spot, circle = tonumber(data.radius) or 24 })
end
end
end
end)
end
local fight = {}
local resting = false
local function evade(enemyAt)
local root = rootPart()
local _, humanoid = VoidRuntime.Glide.Body()
local now = os.clock()
if not root or not humanoid then
return
end
for index = _G.LairDodge == false and 0 or #threats, 1, -1 do
local threat = threats[index]
if now > threat.to then
table.remove(threats, index)
elseif now >= threat.from then
if threat.circle then
local offset = flat(root.Position - threat.at)
if offset.Magnitude < threat.circle + 10 then
local out = threat.at + (offset.Magnitude > 1 and offset.Unit or Vector3.xAxis) * (threat.circle + 22)
return Vector3.new(out.X, root.Position.Y, out.Z)
end
elseif threat.radius then
local inward = flat((fight.center or enemyAt) - root.Position)
threat.goal = threat.goal or root.Position + (inward.Magnitude > 1 and inward.Unit or Vector3.xAxis) * (threat.radius + 30)
return threat.goal
else
local line = flat(threat.toward - threat.at)
local offset = flat(root.Position - threat.at)
if line.Magnitude > 1 then
local side = offset - line.Unit * offset:Dot(line.Unit)
if side.Magnitude < 50 then
if not threat.goal then
local across = line.Unit:Cross(Vector3.yAxis)
if side.Magnitude > 12 then
across = side.Unit
elseif flat(root.Position + across * 75 - (fight.center or enemyAt)).Magnitude > flat(root.Position - across * 75 - (fight.center or enemyAt)).Magnitude then
across = -across
end
threat.goal = root.Position + across * 75
end
return threat.goal
end
end
end
end
end
local health = humanoid.Health / math.max(humanoid.MaxHealth, 1)
local careful = fight.center and (fight.share or 1) < 0.4 or (fight.lives or 0) < 1
local leave, back = careful and 0.7 or 0.55, careful and 0.95 or 0.85
if _G.LairSafeMode then
leave = (_G.LairRestBelow or 55) / 100
back = math.max((_G.LairBackAt or 90) / 100, leave + 0.05)
end
resting = health < (resting and back or leave)
if resting then
if fight.center then
local offset = flat(root.Position - fight.center)
local angle = math.atan2(offset.Z, offset.X) + 0.5
return Vector3.new(fight.center.X + math.cos(angle) * fight.reach, enemyAt.Y + 60, fight.center.Z + math.sin(angle) * fight.reach)
end
local fire, fireAt
if _G.LairCampfires ~= false then
fire, fireAt = nearestTagged("CaveCampfire", 700)
end
if fire then
return fireAt + Vector3.new(0, 12, 0)
end
return enemyAt + Vector3.new(math.cos(now * 1.2) * 45, 50, math.sin(now * 1.2) * 45)
end
end
local function islandAt(entrance)
for _, island in ipairs(workspace.Map:GetChildren()) do
if island:GetAttribute("RiftIsland") and island:GetAttribute("Location") == entrance.Name then
return island
end
end
end
local function altarPrompt(island)
local mirror = island and island:FindFirstChild("DarkMirror")
local prompt = mirror and mirror:FindFirstChildWhichIsA("ProximityPrompt", true)
if prompt or not island then
return prompt
end
for _, item in ipairs(island:GetDescendants()) do
if item:IsA("ProximityPrompt") and item.Enabled then
local holder = item.Parent
while holder and holder ~= island do
if holder:GetAttribute("Altar") then
return item
end
holder = holder.Parent
end
end
end
end
local function summon(entrance)
local prompt = altarPrompt(islandAt(entrance))
if not prompt or not prompt.Enabled then
return false
end
Sail.Status = "Calling the guards of the Lair"
local function isOn()
return _G.SeaDungeon and VoidRuntime.Active ~= false and not Sail.Paused and prompt:IsDescendantOf(workspace)
end
local holder = prompt.Parent
local spot = holder:IsA("Attachment") and holder.WorldPosition or holder:GetPivot().Position
if VoidRuntime.Glide.Fly(spot + Vector3.new(0, 4, 0), isOn, 40) then
task.wait(0.3)
fireproximityprompt(prompt)
task.wait(1.5)
if isOn() and prompt.Enabled then
prompt:InputHoldBegin()
task.wait(prompt.HoldDuration + 0.3)
prompt:InputHoldEnd()
task.wait(1)
end
end
VoidRuntime.Glide.Release()
return true
end
local function newLairMap()
local Map = { cells = {}, blocked = {}, walls = {}, CLOSED = 100000 }
local size, origin
local filter = RaycastParams.new()
filter.RespectCanCollide = true
filter.FilterType = Enum.RaycastFilterType.Exclude
function Map.learn(snapshot)
size, origin = snapshot.cellSize, snapshot.origin
for _, section in ipairs(snapshot.sections) do
local level = section.level or 1
for _, cell in ipairs(section.cells) do
local key = cell.X .. "," .. cell.Y .. "," .. level
local known = Map.cells[key]
if not known then
known = { x = cell.X, y = cell.Y, level = level, key = key }
Map.cells[key] = known
end
known.floor, known.section, known.kind = section.floor, section.id, section.kind
known.explored, known.loaded = section.explored, section.loaded
end
end
end
function Map.centre(cell, height)
return origin * Vector3.new((cell.x + 0.5) * size, cell.floor + (height or 14), (cell.y + 0.5) * size)
end
function Map.at(position)
local spot = origin:PointToObjectSpace(position)
local x, y = math.floor(spot.X / size), math.floor(spot.Z / size)
local best, bestDistance, nearest, nearestDistance
for _, cell in pairs(Map.cells) do
local gap = math.abs(spot.Y - cell.floor)
if cell.x == x and cell.y == y and (not best or gap < bestDistance) then
best, bestDistance = cell, gap
end
local distance = (Map.centre(cell) - position).Magnitude
if not nearest or distance < nearestDistance then
nearest, nearestDistance = cell, distance
end
end
return best or nearest, best ~= nil
end
local function walled(a, b)
local key = a.key < b.key and a.key .. "|" .. b.key or b.key .. "|" .. a.key
local seen = Map.walls[key]
if not seen or os.clock() - seen.at > 4 then
filter.FilterDescendantsInstances = { workspace.Enemies, workspace.Characters, workspace:FindFirstChild("_WorldOrigin") }
local from = Map.centre(a, 16)
local way = Map.centre(b, 16) - from
local side = flat(way).Magnitude > 1 and flat(way).Unit:Cross(Vector3.yAxis) * size * 0.2 or Vector3.zero
seen = { at = os.clock(), hit = true }
for _, shift in ipairs({ Vector3.zero, side, -side }) do
local hit = workspace:Raycast(from + shift, way, filter)
if not hit then
seen.hit = false
elseif hit.Instance:FindFirstAncestor("BossDoor") then
seen.hit, seen.door = true, true
break
end
end
Map.walls[key] = seen
end
return seen.hit, seen.door
end
local gate, gateAt = nil, -math.huge
local function throughGate(a, b)
if os.clock() - gateAt > 5 then
gateAt = os.clock()
local model = workspace:FindFirstChild("BossGate", true)
local arena
gate = nil
for _, cell in pairs(Map.cells) do
if cell.kind == "Arena" then
arena = cell
end
end
if model and arena and not Map.open then
local spot = origin:PointToObjectSpace(model:GetPivot().Position)
local x, z = spot.X / size, spot.Z / size
local alongX = math.abs(z - math.round(z)) <= math.abs(x - math.round(x))
gate = { x = x, z = z, alongX = alongX, side = alongX and math.sign(arena.y + 0.5 - z) or math.sign(arena.x + 0.5 - x) }
end
end
if not gate then
return false
elseif gate.alongX then
return b.y - a.y == gate.side and math.abs((a.y + b.y + 1) / 2 - gate.z) < 0.4 and math.abs(a.x + 0.5 - gate.x) < 1.8
end
return b.x - a.x == gate.side and math.abs((a.x + b.x + 1) / 2 - gate.x) < 0.4 and math.abs(a.y + 0.5 - gate.z) < 1.8
end
local function cost(a, b)
local price = 1 + (Map.blocked[a.key .. "|" .. b.key] or 0)
if a.level == b.level and throughGate(a, b) then
price = price + Map.CLOSED
end
if b.loaded and b.hole == nil then
b.hole = workspace:Raycast(Map.centre(b, 40), Vector3.new(0, -110, 0), filter) == nil
end
if b.hole then
price = price + 60
end
if a.level ~= b.level then
price = price + 5
elseif a.section ~= b.section and (a.loaded and b.loaded or Map.walls[a.key < b.key and a.key .. "|" .. b.key or b.key .. "|" .. a.key]) then
local wall, door
if a.loaded and b.loaded then
wall, door = walled(a, b)
else
local seen = Map.walls[a.key < b.key and a.key .. "|" .. b.key or b.key .. "|" .. a.key]
wall, door = seen.hit, seen.door
end
price = price + (door and Map.CLOSED or wall and 1000 or 0)
end
return price
end
function Map.flood(start)
local price, before, done = { [start.key] = 0 }, {}, {}
local grid = {}
for _, cell in pairs(Map.cells) do
local column = cell.x .. "," .. cell.y
grid[column] = grid[column] or {}
table.insert(grid[column], cell)
end
while true do
local current
for key, value in pairs(price) do
if not done[key] and (not current or value < price[current.key]) then
current = Map.cells[key]
end
end
if not current then
return price, before
end
done[current.key] = true
for _, step in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 }, { 0, 0 } }) do
for _, cell in ipairs(grid[(current.x + step[1]) .. "," .. (current.y + step[2])] or {}) do
if not done[cell.key] then
local total = price[current.key] + cost(current, cell)
if not price[cell.key] or total < price[cell.key] then
price[cell.key], before[cell.key] = total, current
end
end
end
end
end
end
local plan, leg = {}, {}
local lastFrom, lastAt
local function clearTo(from, to)
local way = to - from
if flat(way).Magnitude < 1 then
return true
end
local side = flat(way).Unit:Cross(Vector3.yAxis) * 6
for _, shift in ipairs({ Vector3.zero, side, -side }) do
if workspace:Raycast(from + shift, way, filter) then
return false
end
end
for _, part in ipairs({ 0.35, 0.7 }) do
if not workspace:Raycast(from + way * part + Vector3.new(0, 4, 0), Vector3.new(0, -90, 0), filter) then
return false
end
end
return true
end
function Map.route(from, goal)
if not origin then
return goal
end
local here, inside = Map.at(from)
local target = Map.at(goal)
if lastFrom and os.clock() - lastAt < 0.5 and (from - lastFrom).Magnitude > 28 and leg.from and leg.to then
local key = leg.from.key .. "|" .. leg.to.key
Map.blocked[key] = (Map.blocked[key] or 0) + 200
plan, leg = {}, {}
end
lastFrom, lastAt = from, os.clock()
if not here or not target or here == target or (goal - from).Magnitude < size * 0.26 then
return goal
elseif here.kind == "Arena" and target.kind == "Arena" then
return goal
elseif not inside then
return Map.centre(here)
end
if plan.from ~= here or plan.to ~= target or os.clock() - plan.at > 1 then
local _, before = Map.flood(here)
local cell = target
local path = { cell }
while cell and before[cell.key] and before[cell.key] ~= here do
cell = before[cell.key]
table.insert(path, 1, cell)
end
plan = { from = here, to = target, at = os.clock(), next = cell and before[cell.key] == here and cell or nil }
if plan.next then
for index = math.min(#path, 7), 2, -1 do
local far = path[index]
if far.level == here.level and far.loaded and clearTo(from, Map.centre(far)) then
plan.far = Map.centre(far)
break
end
end
end
end
if plan.far and plan.next then
if leg.from ~= here or leg.to ~= plan.next then
leg = { from = here, to = plan.next, best = flat(plan.far - from).Magnitude, at = os.clock() }
elseif os.clock() - leg.at < 3 then
return plan.far
else
plan.far = nil
end
if plan.far then
return plan.far
end
end
local following = plan.next
if not following then
return goal
end
local middle, there = Map.centre(here), Map.centre(following)
local remaining = flat(there - from).Magnitude
if leg.from ~= here or leg.to ~= following then
leg = { from = here, to = following, best = remaining, at = os.clock() }
elseif remaining < leg.best - 8 then
leg.best, leg.at = remaining, os.clock()
elseif os.clock() - leg.at > 3 then
local key = here.key .. "|" .. following.key
Map.blocked[key] = (Map.blocked[key] or 0) + 400
plan, leg = {}, {}
return middle
end
if following.level ~= here.level then
return Vector3.new(there.X, middle.Y, there.Z)
end
local line = flat(there - middle).Unit
local offset = flat(from - middle)
if (offset - line * offset:Dot(line)).Magnitude > size * 0.2 then
return middle + line * math.clamp(offset:Dot(line), -size * 0.39, size * 0.39)
end
return there
end
function Map.size()
return size or 153.6
end
function Map.count()
local seen, all = 0, 0
for _, cell in pairs(Map.cells) do
all = all + 1
seen = seen + (cell.explored and 1 or 0)
end
return seen, all
end
function Map.arena(boss)
local room = Map.at(boss)
local sum, count, low, high = Vector3.zero, 0, math.huge, -math.huge
for _, cell in pairs(Map.cells) do
if room and cell.section == room.section and cell.level == room.level then
sum, count = sum + Map.centre(cell), count + 1
low, high = math.min(low, cell.x), math.max(high, cell.x)
end
end
if count > 0 then
return sum / count, math.clamp((high - low + 1) * size * 0.37, 45, 175)
end
end
return Map
end
local function fruitInBag()
for _, holder in ipairs({ plr.Character, plr.Backpack }) do
for _, tool in ipairs(holder:GetChildren()) do
if tool:IsA("Tool") and tool.ToolTip == "Blox Fruit" then
return true
end
end
end
return false
end
function Sail.RunLair(inside)
local Glide = VoidRuntime.Glide
local cave = require(replicated.Controllers.CaveController)
local dungeon = require(replicated.Modules.CaveDungeon)
local enemies = require(replicated.Controllers.CaveEnemyController)
local FINISH = 0.14 -- share of the boss' health left when only the fruit is used
local skipped = setmetatable({}, { __mode = "k" })
local map, visited = newLairMap(), {}
local mapOf
local askedAt, healedFor = 0, 0
local stage, cleared
local searching, searchCell
local function isOn()
return _G.SeaDungeon and VoidRuntime.Active ~= false and not Sail.Paused and inside()
end
local function say(text)
local ok, title = pcall(function()
local view = lairView()
local left = view and view.deadline and math.max(0, math.floor(view.deadline - workspace:GetServerTimeNow()))
local seen, all = map.count()
return cave:GetSnapshot().name .. (left and (", %d:%02d left"):format(left // 60, left % 60) or "")
.. (", keys %s/%s, map %d/%d"):format(tostring(view and view.keys or "?"), tostring(view and view.needed or "?"), seen, all)
end)
Sail.LairStatus, Sail.Status = (ok and title .. ", " or "") .. text, "In a Lair: " .. text
end
local function wayTo(position, price)
local straight = (position - rootPart().Position).Magnitude
local steps = price[map.at(position).key] or 9999
return (straight < map.size() * 1.04 and steps < 1000) and straight or steps * map.size()
end
local function nearestEnemy(snapshot, price)
local best, bestDistance
for _, enemy in ipairs(workspace.Enemies:GetChildren()) do
local part = enemy:FindFirstChild("HumanoidRootPart")
if part and t9.Alive(enemy) and math.abs(part.Position.Y - snapshot.origin.Position.Y) < 2048
and flat(part.Position - snapshot.origin.Position).Magnitude < 8000 then
local distance = wayTo(part.Position, price)
if not best or distance < bestDistance then
best, bestDistance = enemy, distance
end
end
end
return best, bestDistance
end
local function nextCell(price, again)
local best
for key, cell in pairs(map.cells) do
if not visited[key] and price[key] and price[key] < (again and map.CLOSED or 1000) and (again or not cell.explored) and cell.kind ~= "Arena" and cell.kind ~= "Landing"
and (not best or price[key] < price[best.key]) then
best = cell
end
end
return best
end
local function step()
local snapshot, view, data = cave:GetSnapshot(), lairView()
if not rootPart() or not snapshot or not view then
say("loading")
task.wait(0.5)
return
end
local floorKey = tostring(snapshot.caveId) .. " " .. tostring(view.floor)
if mapOf ~= floorKey then
mapOf, map, visited = floorKey, newLairMap(), {}
Glide.Route = map.route
healedFor = 0
end
map.open = view.phase ~= "Keys"
map.learn(snapshot)
local here, known = map.at(rootPart().Position)
if not here then
say("loading the map")
task.wait(0.5)
return
elseif known then
visited[here.key] = true
end
if stage ~= view.phase then
stage = view.phase
if stage == "Keys" then
announce("Started: " .. tostring(snapshot.name))
elseif stage == "Boss" then
announce("At the boss of " .. tostring(snapshot.name))
elseif stage == "Escape" then
cleared = true
Sail.LairsDone = Sail.LairsDone + 1
announce(("Cleared %s, %d so far"):format(tostring(snapshot.name), Sail.LairsDone))
end
end
local price = map.flood(here)
local escaping = view.phase == "Escape" or view.phase == "Collapsed"
local boss = view.boss and enemies.view(view.boss)
boss = boss and t9.Alive(boss) and boss:FindFirstChild("HumanoidRootPart") and boss or nil
fight.lives, fight.center, fight.share = view.lives, nil, nil
Glide.OnlyFruit = nil
if escaping and view.exit then
say(view.exit.open and "leaving through the exit" or "waiting in the exit ring")
resting = false
local ring = view.exit.at.Position + Vector3.new(0, 4, 0)
if (rootPart().Position - ring).Magnitude > 8 then
Glide.Fly(ring, isOn, 5)
else
task.wait(0.5)
end
return
end
if boss then
local humanoid = boss:FindFirstChildOfClass("Humanoid")
local share = humanoid.Health / math.max(humanoid.MaxHealth, 1)
local finishing = _G.LairFruitFinish ~= false and share < FINISH and fruitInBag()
fight.center, fight.reach = map.arena(boss.HumanoidRootPart.Position)
fight.share = share
Glide.OnlyFruit = finishing or nil
say(("boss %s, %d%%%s"):format(boss.Name, share * 100, resting and ", healing first" or finishing and ", fruit only" or ""))
if (_G.LairTransform == "Whole Lair" or _G.LairTransform == "Boss Only" or _G.LairTransform == "Boss Finish" and share < FINISH + 0.06)
and not VoidRuntime.IsTransformed() and (boss.HumanoidRootPart.Position - rootPart().Position).Magnitude > 90 then
VoidRuntime.Transform()
end
Glide.Height = finishing and 22 or 28
Glide.Kill(boss, isOn, 1)
Glide.Height = nil
return
end
local needed = (view.needed or 0) - (view.keys or 0)
local mine = view.heldByYou or 0
if view.phase == "Keys" then
if _G.LairTransform ~= "Whole Lair" and VoidRuntime.IsTransformed() then
say("turning back, the rooms are done with the normal weapon")
VoidRuntime.TurnBack()
end
local key, keyAt = nearestTagged(dungeon.TAGS.Key, 6000, skipped)
if needed > 0 and mine > 0 and view.door and (mine >= needed or not key) then
say(("bringing %d key(s) to the door"):format(mine))
if Glide.Fly(view.door.Position + Vector3.new(0, 3, 0), isOn, 3) then
task.wait(0.5)
end
return
elseif needed > 0 and key then
say(("picking up a key, %d still needed"):format(needed))
if Glide.Fly(keyAt + Vector3.new(0, 2, 0), isOn, 3) then
task.wait(0.6)
if key:IsDescendantOf(workspace) and (lairView() or {}).heldByYou == mine then
skipped[key] = true
task.delay(8, function()
skipped[key] = nil
end)
end
end
return
end
end
local fighting = view.phase ~= "Keys" or needed > 0 or _G.LairClear
local enemy, distance
if fighting then
enemy, distance = nearestEnemy(snapshot, price)
end
local cell = searching and map.cells[searching] == searchCell and searchCell
if not cell or visited[searching] or cell.explored or not price[searching] or price[searching] >= 1000 or view.phase ~= "Keys" then
cell, searching, searchCell = nil, nil, nil
end
cell = view.phase == "Keys" and (needed > 0 or _G.LairClear) and (not enemy or distance > map.size() * 2) and (cell or nextCell(price)) or nil
if cell and (not enemy or price[cell.key] * map.size() <= distance) then
searching, searchCell = cell.key, cell
say("looking through the rooms")
Glide.Fly(map.centre(cell), function()
local near = rootPart()
if near and map.at(near.Position) == cell then
visited[cell.key] = true
end
return isOn() and not visited[cell.key]
end, 1.5)
return
end
if enemy then
local humanoid = enemy:FindFirstChildOfClass("Humanoid")
say(("fighting %s, %d%%"):format(enemy.Name, humanoid.Health / math.max(humanoid.MaxHealth, 1) * 100))
if _G.LairTransform == "Whole Lair" then
VoidRuntime.Transform()
end
Glide.Kill(enemy, isOn, distance < map.size() * 1.04 and 4 or 1)
return
end
local spawner, spawnerAt
if fighting then
spawner, spawnerAt = nearestTagged(dungeon.SPAWNER, 400, skipped)
end
if spawner then
local part = spawner:FindFirstChild("Hitbox", true) or spawner:FindFirstChildWhichIsA("BasePart", true)
say("breaking a spawner")
if not Glide.Fly(spawnerAt + Vector3.new(0, 8, 0), isOn, 10) then
skipped[spawner] = true
return
end
for _ = 1, 40 do
if not isOn() or not part or not part:IsDescendantOf(workspace) then
break
end
Glide.Hit(part)
task.wait(0.25)
end
skipped[spawner] = part ~= nil and part:IsDescendantOf(workspace) or nil
return
end
if _G.RelicChests and VoidRuntime.Relics then
local chest = VoidRuntime.Relics.NearestChest(600)
if chest then
say("opening a relic chest")
VoidRuntime.Relics.TakeChest(chest, isOn)
return
end
end
if _G.LairPickUp then
local root = rootPart()
for _, prompt in ipairs(tagged:GetTagged("CaveProp")) do
local button = prompt:IsDescendantOf(workspace) and prompt:FindFirstChildWhichIsA("ProximityPrompt", true)
if button and button.Enabled and not skipped[button] and (prompt:GetPivot().Position - root.Position).Magnitude < 250 then
skipped[button] = true
say("picking something up")
if Glide.Fly(prompt:GetPivot().Position + Vector3.new(0, 4, 0), isOn, 8) then
fireproximityprompt(button)
task.wait(0.5)
end
return
end
end
end
if view.gate then
local ring = view.gate.at.Position + Vector3.new(0, 3, 0)
say(view.gate.you and "ready, waiting for the others" or "going to the boss ring")
if (rootPart().Position - ring).Magnitude > 6 then
Glide.Fly(ring, isOn, 3)
return
end
local _, humanoid = Glide.Body()
if not view.gate.you and humanoid and humanoid.Health < humanoid.MaxHealth * 0.95 and healedFor < 90 then
healedFor = healedFor + 0.5
say(("healing before the boss, %d%%"):format(humanoid.Health / humanoid.MaxHealth * 100))
elseif not view.gate.you and data.action and os.clock() - askedAt > 2 then
askedAt = os.clock()
data.action:InvokeServer({ type = "Ready" })
end
task.wait(0.5)
return
end
if view.phase == "Boss" and here.kind ~= "Arena" then
local arena
for _, room in pairs(map.cells) do
if room.kind == "Arena" and price[room.key] and (not arena or price[room.key] < price[arena.key]) then
arena = room
end
end
if arena then
say("going into the boss room")
Glide.Fly(map.centre(arena), isOn, 2)
return
end
end
if view.phase == "Keys" and needed > 0 then
local again = nextCell(price, true)
if again then
say("looking through the rooms once more")
Glide.Fly(map.centre(again), function()
return isOn() and not nearestTagged(dungeon.TAGS.Key, 6000, skipped)
end, 1.5)
else
visited = {}
end
return
end
say("waiting (" .. tostring(view.phase) .. ")")
task.wait(0.3)
end
Glide.Direct, Glide.Evade, Glide.Speed = true, evade, 130
while isOn() do
local ok, err = pcall(step)
if not ok then
VoidRuntime.LastError = "Lair: " .. tostring(err)
say("retrying")
task.wait(1)
end
task.wait()
end
Glide.Direct, Glide.Evade, Glide.Height, Glide.Speed, Glide.Route, Glide.OnlyFruit = nil, nil, nil, nil, nil, nil
fight.center, fight.share, resting = nil, nil, false
Glide.Release()
Sail.LairStatus = nil
if not cleared and stage and _G.SeaDungeon then
announce("Failed: the Lair ended before the boss was beaten")
end
end
local announced
local function visit(entrance)
local called = false
local healing = false
local radius = math.max(entrance:GetAttribute("IslandRadius") * 1.5, 600)
local quietSince = os.clock()
local arrivedAt = quietSince
while _G.SeaDungeon and VoidRuntime.Active ~= false and entrance.Parent and not Sail.Paused and rootPart() do
if insideCave() then
left[entrance] = true
return
end
local humanoid = plr.Character:FindFirstChildOfClass("Humanoid")
if humanoid and humanoid.Sit then
humanoid.Sit = false
task.wait(0.3)
end
local island = islandAt(entrance)
local kind = island and island:GetAttribute("RiftKind")
if kind and KINDS[kind] and Sail.LairKinds and not Sail.LairKinds[KINDS[kind]] then
Sail.Status = KINDS[kind] .. " Lair is not picked, sailing on"
left[entrance] = true
return
elseif kind and announced ~= entrance then
announced = entrance
announce("Found: " .. tostring(KINDS[kind] or kind))
end
if island and island:GetAttribute("DemonicStage") == "Closed" then
Sail.Status = "This Lair is already closed"
left[entrance] = true
return
end
local share = humanoid and humanoid.Health / math.max(humanoid.MaxHealth, 1) or 1
healing = share < (healing and 0.9 or 0.45)
if healing then
quietSince, arrivedAt = os.clock(), arrivedAt + 0.5
Sail.Status = "Healing high above the Lair"
Sail.WasAt = entrance
_tp(CFrame.new(flat(rootPart().Position) + Vector3.new(0, 800, 0)))
task.wait(0.5)
continue
end
Sail.WasAt = entrance
if not island and os.clock() - arrivedAt < 180 then
local out = flat(rootPart().Position) - flat(entrance.Position)
quietSince = os.clock()
Sail.Status = "Waiting beside the Lair until its island appears"
_tp(CFrame.new(flat(entrance.Position) + (out.Magnitude > 1 and out.Unit or Vector3.xAxis) * (1975 + 175 * math.sin(os.clock() / 5)) + Vector3.new(0, 300, 0)))
task.wait(0.5)
continue
end
local copy = copyAt(entrance.Position, radius)
local portal = not copy and openPortal(entrance.Position, radius)
if copy then
quietSince = os.clock()
Sail.Status = "Beating the guards of the Lair"
t9.Kill(copy, true)
elseif portal and (closesIn(portal) or math.huge) < plr:DistanceFromCharacter(portal.Position) / (getgenv().TweenSpeedFar or 150) then
Sail.Status = "This Lair closes too soon, skipping it"
left[entrance] = true
return
elseif portal and _G.LairJoin == false and not called and (tonumber(portal.Parent:GetAttribute("RiftEntered")) or 0) > 0 then
Sail.Status = "Somebody else is in this Lair, skipping it"
left[entrance] = true
return
elseif portal then
quietSince = os.clock()
Sail.Status = "Going into the Lair"
_tp(CFrame.new(portal.Position))
elseif _G.LairSeal ~= false and summon(entrance) then
called = true
quietSince = os.clock()
elseif os.clock() - quietSince > GIVE_UP then
left[entrance] = true
return
else
_tp(CFrame.new(entrance.Position + Vector3.new(0, 30, 0)))
end
task.wait()
end
end
spawn(function()
while task.wait(1) do
local root = rootPart()
local enough = (_G.LairStopAfter or 0) > 0 and Sail.LairsDone >= _G.LairStopAfter
local entrance = _G.SeaDungeon and not enough and not _G.FindMirage and not Sail.Paused and root and Sail.DungeonEntrance()
Sail.LairsEnough = enough
if entrance and not left[entrance] and not Sail.Fighting
and ((entrance.Position - root.Position) * Vector3.new(1, 0, 1)).Magnitude < REACH then
Sail.AtDungeon = true
pcall(visit, entrance)
end
if entrance and entrance == Sail.WasAt and not left[entrance] and not Sail.Fighting and not insideCave()
and ((entrance.Position - root.Position) * Vector3.new(1, 0, 1)).Magnitude >= REACH then
local back = (root.Position - entrance.Position) * Vector3.new(1, 0, 1)
Sail.AtDungeon = true
Sail.Status = "Flying back to the Lair"
pcall(function()
VoidRuntime.Nav.Goto(CFrame.new(entrance.Position * Vector3.new(1, 0, 1) + back.Unit * 1950 + Vector3.new(0, 300, 0)), function()
return _G.SeaDungeon and not Sail.Paused and entrance.Parent ~= nil and VoidRuntime.Active ~= false
end, 240)
end)
end
if _G.SeaDungeon and not Sail.Paused and insideCave() then
Sail.AtDungeon = true
local ok, err = pcall(Sail.RunLair, insideCave)
if not ok then
VoidRuntime.LastError = "Lair: " .. tostring(err)
end
end
Sail.AtDungeon = _G.SeaDungeon and insideCave() or false
end
end)
end
VoidRuntime.Nav = {}
do
local Nav = VoidRuntime.Nav
local PS = game:GetService("Players")
Nav.WaitTween = function(tween, maxT)
if not tween then return false end
local deadline = os.clock() + (maxT or 90)
while os.clock() < deadline do
local ok, st = pcall(function() return tween.PlaybackState end)
if not ok then break end
if st ~= Enum.PlaybackState.Playing and st ~= Enum.PlaybackState.Delayed then break end
if VoidRuntime.Active == false then break end
task.wait(0.05)
end
return true
end
Nav.Release = function()
VoidRuntime.NavHoldUntil = 0
pcall(function() if VoidRuntime.CurrentTween then VoidRuntime.CurrentTween:Cancel() end end)
VoidRuntime.CurrentTween = nil
shouldTween = false
pcall(function() getgenv().OnFarm = false end)
pcall(function()
local char = PS.LocalPlayer.Character
if not char then return end
local root = char:FindFirstChild("HumanoidRootPart")
if root then
for _, n in ipairs({ "BodyClip" }) do
local o = root:FindFirstChild(n)
if o then o:Destroy() end
end
root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
root.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
end
local hl = char:FindFirstChild("highlight")
if hl then hl:Destroy() end
for _, n in ipairs({ "HumanoidRootPart", "Head", "Torso", "UpperTorso", "LowerTorso",
"LeftArm", "RightArm", "LeftLeg", "RightLeg", "LeftLowerArm", "RightLowerArm",
"LeftUpperArm", "RightUpperArm", "LeftUpperLeg", "RightUpperLeg",
"LeftLowerLeg", "RightLowerLeg", "LeftFoot", "RightFoot", "LeftHand", "RightHand" }) do
local p = char:FindFirstChild(n)
if p and p:IsA("BasePart") then p.CanCollide = true end
end
local hum = char:FindFirstChildOfClass("Humanoid")
if hum then
hum.PlatformStand = false
if hum.WalkSpeed < 1 then hum.WalkSpeed = 16 end
local cam = workspace.CurrentCamera
if cam and cam.CameraSubject ~= hum then cam.CameraSubject = hum end
if cam and cam.CameraType ~= Enum.CameraType.Custom then cam.CameraType = Enum.CameraType.Custom end
end
end)
end
Nav.ClearLocks = function()
pcall(function()
local lp = PS.LocalPlayer
for _, a in ipairs({ "NPC_INTERACTION_LOCKClient", "FORCED_WALKING_STATEClient", "MenuHiddenClient" }) do
if lp:GetAttribute(a) ~= nil and lp:GetAttribute(a) ~= 0 then lp:SetAttribute(a, 0) end
end
end)
pcall(function()
local G = require(game:GetService("ReplicatedStorage").Global)
if G.ALREADYINDOOR == true then G.ALREADYINDOOR = false end
end)
end
Nav.Goto = function(cf, still, maxT)
local char = PS.LocalPlayer.Character
local root = char and char:FindFirstChild("HumanoidRootPart")
if not root then return false end
local pos = typeof(cf) == "CFrame" and cf.Position or cf
local dist = (root.Position - pos).Magnitude
local speed = tonumber(getgenv().TweenSpeedFar) or 150
local limit = maxT or math.clamp(dist / math.max(speed, 30) + 8, 8, 150)
local t0 = os.clock()
Nav.Trip = (Nav.Trip or 0) + 1
local trip = Nav.Trip
if os.clock() >= (VoidRuntime.NavSuppressUntil or 0) then VoidRuntime.NavHoldUntil = os.clock() + limit + 1 end
local tween = _tp(typeof(cf) == "CFrame" and cf or CFrame.new(cf))
local lastIssue = os.clock()
while os.clock() - t0 < limit and VoidRuntime.Active do
if still and not still() then break end
if Nav.Trip ~= trip then return false end
root = PS.LocalPlayer.Character and PS.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
if not root then return false end
if (root.Position - pos).Magnitude < 4 then return true end
local playing = false
if tween then
local ok, st = pcall(function() return tween.PlaybackState end)
playing = ok and (st == Enum.PlaybackState.Playing or st == Enum.PlaybackState.Delayed)
end
if not playing and os.clock() - lastIssue > 1.5 then
lastIssue = os.clock()
if os.clock() >= (VoidRuntime.NavSuppressUntil or 0) then VoidRuntime.NavHoldUntil = os.clock() + limit end
tween = _tp(typeof(cf) == "CFrame" and cf or CFrame.new(cf))
end
task.wait(0.1)
end
root = PS.LocalPlayer.Character and PS.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
return root ~= nil and (root.Position - pos).Magnitude < 12
end
Nav.OnToggleOff = function()
VoidRuntime.NavSuppressUntil = os.clock() + 2.5
VoidRuntime.NavHoldUntil = 0
pcall(function() if VoidRuntime.CurrentTween then VoidRuntime.CurrentTween:Cancel() end end)
VoidRuntime.CurrentTween = nil
end
table.insert(VoidRuntime.Connections, PS.LocalPlayer.CharacterAdded:Connect(function()
task.wait(0.3)
Nav.Release()
Nav.ClearLocks()
end))
end
old_tp = function(p54)
if plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
plr.Character.HumanoidRootPart.CFrame = p54
end
end
TeleportToTarget = function(p55)
local v207 = _tp(p55)
if v207 then
VoidRuntime.Nav.WaitTween(v207)
end
task.wait(0.1)
end
notween = function(p56)
plr.Character.HumanoidRootPart.CFrame = p56
end
do
BTP = function(p57)
local LocalPlayer = game.Players.LocalPlayer
local HumanoidRootPart = LocalPlayer.Character.HumanoidRootPart
local Humanoid = LocalPlayer.Character.Humanoid
local Main = LocalPlayer.PlayerGui.Main
local Position = HumanoidRootPart.Position
repeat
Humanoid.Health = 0
HumanoidRootPart.CFrame = p57
Main.Quest.Visible = false
if (HumanoidRootPart.Position - Position).Magnitude > 1 then
Position = HumanoidRootPart.Position
HumanoidRootPart.CFrame = p57
end
task.wait(0.5)
until (p57.Position - HumanoidRootPart.Position).Magnitude <= 2000
end
end
do
spawn(function()
(function()
while task.wait() do
pcall(function()
if not VoidRuntime.Helm.Busy() and not VoidRuntime.Glide.Holding() and not VoidRuntime.Repairing and (_G.RequestEntranceTravel or (os.clock() < (VoidRuntime.NavHoldUntil or 0)) or _G.Auto_StartRaid or _G.SailBoat_Hydra or _G.WardenBoss or _G.AutoFactory or _G.HighestMirage or _G.HCM or _G.PGB or _G.GhostShip or _G.Leviathan1 or _G.UPGDrago or _G.Complete_Trials or _G.TpDrago_Prehis or _G.BuyDrago or _G.AutoFireFlowers or _G.DT_Uzoth or _G.AutoBerry or _G.Prefully or _G.FullPrehistoric or _G.Prehis_Find or _G.Prehis_Skills or _G.Prehis_DB or _G.Prehis_DE or _G.FarmBlazeEM or _G.Dojoo or _G.CollectPresent or _G.AutoLawKak or _G.TpLab or _G.AutoPhoenixF or _G.AutoFarmChest or _G.AutoHytHallow or _G.LongsWord or _G.BlackSpikey or _G.AutoHolyTorch or _G.TrainDrago or _G.AutoSaber or _G.FarmMastery_Dev or _G.CitizenQuest or _G.AutoEctoplasm or _G.KeysRen or _G.Auto_Rainbow_Haki or _G.obsFarm or _G.AutoBigmom or _G.Doughv2 or _G.AuraBoss or _G.Raiding or _G.Auto_Cavender or _G.TpPly or _G.Bartilo_Quest or _G.Level or _G.FarmEliteHunt or _G.AutoZou or _G.AutoFarm_Bone or getgenv().AutoMaterial or _G.CraftVM or _G.FrozenTP or _G.TPDoor or _G.AcientOne or _G.AutoFarmNear or _G.AutoRaidCastle or _G.DarkBladev3 or _G.AutoFarmRaid or _G.Auto_Cake_Prince or _G.Addealer or _G.TPNpc or _G.TwinHook or _G.FindMirage or _G.FarmChestM or _G.Shark or _G.TerrorShark or _G.Piranha or _G.MobCrew or _G.SeaBeast1 or _G.FishBoat or _G.SeaDungeon or _G.SeaAnimals or _G.TreasureIsland or _G.AutoPole or _G.AutoPoleV2 or _G.Auto_SuperHuman or _G.AutoDeathStep or _G.Auto_SharkMan_Karate or _G.Auto_Electric_Claw or _G.AutoDragonTalon or _G.Auto_Def_DarkCoat or _G.Auto_God_Human or _G.Auto_Tushita or _G.AutoMatSoul or _G.AutoKenVTWO or _G.AutoSerpentBow or _G.AutoFMon or _G.Auto_Soul_Guitar or _G.TPGEAR or _G.AutoSaw or _G.AutoTridentW2 or _G.AutoEvoRace or _G.AutoGetQuestBounty or _G.MarinesCoat or _G.TravelDres or _G.Defeating or _G.DummyMan or _G.Auto_Yama or _G.Auto_SwanGG or _G.SwanCoat or _G.AutoEcBoss or _G.Auto_Mink or _G.Auto_Human or _G.Auto_Skypiea or _G.Auto_Fish or _G.CDK_TS or _G.CDK_YM or _G.CDK or _G.AutoFarmGodChalice or _G.AutoFistDarkness or _G.AutoMiror or _G.Teleport or _G.AutoKilo or _G.AutoGetUsoap or _G.Praying or _G.TryLucky or _G.AutoColShad or _G.AutoShad or _G.AutoUnHaki or _G.Auto_DonAcces or _G.AutoRipIngay or _G.DragoV3 or _G.DragoV1 or _G.SailBoats or _G.FindLair or NextIs or _G.FarmGodChalice or _G.IceBossRen or senth or senth2 or _G.Lvthan or _G.beasthunter or _G.DangerLV or _G.Relic123 or _G.tweenKitsune or _G.Collect_Ember or _G.AutofindKitIs or _G.snaguine or _G.TwFruits or _G.tweenKitShrine or _G.Tp_LgS or _G.Tp_MasterA or _G.tweenShrine or _G.FullKitsune or _G.Trade_Ember or _G.FarmPlanks or _G.FarmMastery_G or _G.FarmMastery_AllG or _G.FarmMastery_S or _G.FarmBoss or _G.AutoFarmAllBoss or _G.AutoFishSlap or _G.FarmTyrant or _G.FarmPhaBinh or _G.AutoSpawnCP or _G.AutoBerryH or _G.AutoChestBP or _G.FarmEliteHop or _G.AutoHop_Dough or _G.AutoDoughKing or _G.AutoAttackDoughKing or _G.StartEvent or _G.AutoMysticIsland or _G.AutoPlayerHunter or _G.SafeMode or _G.AutoKillMob or _G.AutoStartPrehistoric or _G.AutoUnHaki or _G.AutoAttackRipIndra or _G.AutoFarmIsland or _G.AutoFarmDungeon or _G.AutoTP_Gift or _G.AutoTPGift or _G.AutoTPAndCollect or _G.MasterAutoLevel or _G.AutoJoinDungeon) then
shouldTween = true
if not plr.Character.HumanoidRootPart:FindFirstChild("BodyClip") then
local BodyVelocity = Instance.new("BodyVelocity")
BodyVelocity.Name = "BodyClip"
BodyVelocity.Parent = plr.Character.HumanoidRootPart
BodyVelocity.MaxForce = Vector3.new(100000, 100000, 100000)
BodyVelocity.Velocity = Vector3.new(0, 0, 0)
end
if not plr.Character:FindFirstChild("highlight") then
local Highlight = Instance.new("Highlight")
Highlight.Name = "highlight"
Highlight.Enabled = true
Highlight.FillColor = Color3.fromRGB(0, 255, 254)
Highlight.OutlineColor = Color3.fromRGB(0, 255, 254)
Highlight.FillTransparency = 0.5
Highlight.OutlineTransparency = 0.2
Highlight.Parent = plr.Character
end
for _, descendant in pairs(plr.Character:GetDescendants()) do
if descendant:IsA("BasePart") and descendant.CanCollide then
descendant.CanCollide = false
end
end
else
shouldTween = false
if plr.Character.HumanoidRootPart:FindFirstChild("BodyClip") then
plr.Character.HumanoidRootPart:FindFirstChild("BodyClip"):Destroy()
end
if plr.Character:FindFirstChild("highlight") then
plr.Character:FindFirstChild("highlight"):Destroy()
end
end
end)
end
end)()
end)
end
QuestB = function()
if World1 then
if _G.FindBoss == "The Gorilla King" then
bMon = "The Gorilla King"
Qname = "JungleQuest"
Qdata = 3
PosQBoss = CFrame.new(-1601.6553955078, 36.85213470459, 153.38809204102)
PosB = CFrame.new(-1088.75977, 8.13463783, -488.559906, -0.707134247, 0, 0.707079291, 0, 1, 0, -0.707079291, 0, -0.707134247)
elseif _G.FindBoss == "Bobby" then
bMon = "Bobby"
Qname = "BuggyQuest1"
Qdata = 3
PosQBoss = CFrame.new(-1140.1761474609, 4.752049446106, 3827.4057617188)
PosB = CFrame.new(-1087.3760986328, 46.949409484863, 4040.1462402344)
elseif _G.FindBoss == "The Saw" then
bMon = "The Saw"
PosB = CFrame.new(-784.89715576172, 72.427383422852, 1603.5822753906)
elseif _G.FindBoss == "Yeti" then
bMon = "Yeti"
Qname = "SnowQuest"
Qdata = 3
PosQBoss = CFrame.new(1386.8073730469, 87.272789001465, -1298.3576660156)
PosB = CFrame.new(1218.7956542969, 138.01184082031, -1488.0262451172)
elseif _G.FindBoss == "Mob Leader" then
bMon = "Mob Leader"
PosB = CFrame.new(-2844.7307128906, 7.4180502891541, 5356.6723632813)
elseif _G.FindBoss == "Vice Admiral" then
bMon = "Vice Admiral"
Qname = "MarineQuest2"
Qdata = 2
PosQBoss = CFrame.new(-5036.2465820313, 28.677835464478, 4324.56640625)
PosB = CFrame.new(-5006.5454101563, 88.032081604004, 4353.162109375)
elseif _G.FindBoss == "Saber Expert" then
bMon = "Saber Expert"
PosB = CFrame.new(-1458.89502, 29.8870335, -50.633564)
elseif _G.FindBoss == "Warden" then
bMon = "Warden"
Qname = "ImpelQuest"
Qdata = 1
PosB = CFrame.new(5278.04932, 2.15167475, 944.101929, 0.220546961, -4.49946401e-06, 0.975376427, -1.95412576e-05, 1, 9.03162072e-06, -0.975376427, -2.10519756e-05, 0.220546961)
PosQBoss = CFrame.new(5191.86133, 2.84020686, 686.438721, -0.731384635, 0, 0.681965172, 0, 1, 0, -0.681965172, 0, -0.731384635)
elseif _G.FindBoss == "Chief Warden" then
bMon = "Chief Warden"
Qname = "ImpelQuest"
Qdata = 2
PosB = CFrame.new(5206.92578, 0.997753382, 814.976746, 0.342041343, -0.00062915677, 0.939684749, 0.00191645394, 0.999998152, -2.80422337e-05, -0.939682961, 0.00181045406, 0.342041939)
PosQBoss = CFrame.new(5191.86133, 2.84020686, 686.438721, -0.731384635, 0, 0.681965172, 0, 1, 0, -0.681965172, 0, -0.731384635)
elseif _G.FindBoss == "Swan" then
bMon = "Swan"
Qname = "ImpelQuest"
Qdata = 3
PosB = CFrame.new(5325.09619, 7.03906584, 719.570679, -0.309060812, 0, 0.951042235, 0, 1, 0, -0.951042235, 0, -0.309060812)
PosQBoss = CFrame.new(5191.86133, 2.84020686, 686.438721, -0.731384635, 0, 0.681965172, 0, 1, 0, -0.681965172, 0, -0.731384635)
elseif _G.FindBoss == "Magma Admiral" then
bMon = "Magma Admiral"
Qname = "MagmaQuest"
Qdata = 3
PosQBoss = CFrame.new(-5314.6220703125, 12.262420654297, 8517.279296875)
PosB = CFrame.new(-5765.8969726563, 82.92064666748, 8718.3046875)
elseif _G.FindBoss == "Fishman Lord" then
bMon = "Fishman Lord"
Qname = "FishmanQuest"
Qdata = 3
PosQBoss = CFrame.new(61122.65234375, 18.497442245483, 1569.3997802734)
PosB = CFrame.new(61260.15234375, 30.950881958008, 1193.4329833984)
elseif _G.FindBoss == "Wysper" then
bMon = "Wysper"
Qname = "SkyExp1Quest"
Qdata = 3
PosQBoss = CFrame.new(-7861.947265625, 5545.517578125, -379.85974121094)
PosB = CFrame.new(-7866.1333007813, 5576.4311523438, -546.74816894531)
elseif _G.FindBoss == "Thunder God" then
bMon = "Thunder God"
Qname = "SkyExp2Quest"
Qdata = 3
PosQBoss = CFrame.new(-7903.3828125, 5635.9897460938, -1410.923828125)
PosB = CFrame.new(-7994.984375, 5761.025390625, -2088.6479492188)
elseif _G.FindBoss == "Cyborg" then
bMon = "Cyborg"
Qname = "FountainQuest"
Qdata = 3
PosQBoss = CFrame.new(5258.2788085938, 38.526931762695, 4050.044921875)
PosB = CFrame.new(6094.0249023438, 73.770050048828, 3825.7348632813)
elseif _G.FindBoss == "Ice Admiral" then
bMon = "Ice Admiral"
Qdata = nil
PosQBoss = CFrame.new(1266.08948, 26.1757946, -1399.57678, -0.573599219, 0, -0.81913656, 0, 1, 0, 0.81913656, 0, -0.573599219)
PosB = CFrame.new(1266.08948, 26.1757946, -1399.57678, -0.573599219, 0, -0.81913656, 0, 1, 0, 0.81913656, 0, -0.573599219)
elseif _G.FindBoss == "Greybeard" then
bMon = "Greybeard"
Qdata = nil
PosQBoss = CFrame.new(-5081.3452148438, 85.221641540527, 4257.3588867188)
PosB = CFrame.new(-5081.3452148438, 85.221641540527, 4257.3588867188)
end
end
if World2 then
if _G.FindBoss == "Diamond" then
bMon = "Diamond"
Qname = "Area1Quest"
Qdata = 3
PosQBoss = CFrame.new(-427.5666809082, 73.313781738281, 1835.4208984375)
PosB = CFrame.new(-1711, 206, -97)
elseif _G.FindBoss == "Jeremy" then
bMon = "Jeremy"
Qname = "Area2Quest"
Qdata = 3
PosQBoss = CFrame.new(636.79943847656, 73.413787841797, 918.00415039063)
PosB = CFrame.new(2338, 451, 700)
elseif _G.FindBoss == "Orbitus" then
bMon = "Orbitus"
Qname = "MarineQuest3"
Qdata = 3
PosQBoss = CFrame.new(-2441.986328125, 73.359344482422, -3217.5324707031)
PosB = CFrame.new(-2138, 75, -4326)
elseif _G.FindBoss == "Don Swan" then
bMon = "Don Swan"
PosB = CFrame.new(2286.2004394531, 15.177839279175, 863.8388671875)
elseif _G.FindBoss == "Smoke Admiral" then
bMon = "Smoke Admiral"
Qname = "IceSideQuest"
Qdata = 3
PosQBoss = CFrame.new(-6231, 80, -4851)
PosB = CFrame.new(-4857, 233, -5583)
elseif _G.FindBoss == "Awakened Ice Admiral" then
bMon = "Awakened Ice Admiral"
Qname = "FrostQuest"
Qdata = 3
PosQBoss = CFrame.new(5668.9780273438, 28.519989013672, -6483.3520507813)
PosB = CFrame.new(6552, 323, -6990)
elseif _G.FindBoss == "Tide Keeper" then
bMon = "Tide Keeper"
Qname = "ForgottenQuest"
Qdata = 3
PosQBoss = CFrame.new(-3053.9814453125, 237.18954467773, -10145.0390625)
PosB = CFrame.new(-3795.6423339844, 105.88877105713, -11421.307617188)
elseif _G.FindBoss == "Darkbeard" then
bMon = "Darkbeard"
Qdata = nil
PosQBoss = CFrame.new(3677.08203125, 62.751937866211, -3144.8332519531)
PosB = CFrame.new(3677.08203125, 62.751937866211, -3144.8332519531)
elseif _G.FindBoss == "Cursed Captain" then
bMon = "Cursed Captain"
Qdata = nil
PosQBoss = CFrame.new(916.928589, 181.092773, 33422)
PosB = CFrame.new(916.928589, 181.092773, 33422)
elseif _G.FindBoss == "Order" then
bMon = "Order"
Qdata = nil
PosQBoss = CFrame.new(-5553, 225, -5930)
PosB = PosQBoss
end
end
if World3 then
if _G.FindBoss == "Stone" then
bMon = "Stone"
Qname = "PiratePortQuest"
Qdata = 3
PosQBoss = CFrame.new(-289.76705932617, 43.819011688232, 5579.9384765625)
PosB = CFrame.new(-1027.6512451172, 92.404174804688, 6578.8530273438)
elseif _G.FindBoss == "Hydra Leader" then
bMon = "Hydra Leader"
Qname = "VenomCrewQuest"
Qdata = 3
PosQBoss = CFrame.new(5211.021484375, 1004.35778859375, 758.18475341796875)
PosB = CFrame.new(5821.89794921875, 1019.0950927734375, -73.719230651855469)
elseif _G.FindBoss == "Kilo Admiral" then
bMon = "Kilo Admiral"
Qname = "MarineTreeIsland"
Qdata = 3
PosQBoss = CFrame.new(2179.3010253906, 28.731239318848, -6739.9741210938)
PosB = CFrame.new(2764.2233886719, 432.46154785156, -7144.4580078125)
elseif _G.FindBoss == "Captain Elephant" then
bMon = "Captain Elephant"
Qname = "DeepForestIsland"
Qdata = 3
PosQBoss = CFrame.new(-13232.682617188, 332.40396118164, -7626.01171875)
PosB = CFrame.new(-13376.7578125, 433.28689575195, -8071.392578125)
elseif _G.FindBoss == "Beautiful Pirate" then
bMon = "Beautiful Pirate"
Qname = "DeepForestIsland2"
Qdata = 3
PosQBoss = CFrame.new(-12682.096679688, 390.88653564453, -9902.1240234375)
PosB = CFrame.new(5283.609375, 22.56223487854, -110.78285217285)
elseif _G.FindBoss == "Cake Queen" then
bMon = "Cake Queen"
Qname = "IceCreamIslandQuest"
Qdata = 3
PosQBoss = CFrame.new(-819.376709, 64.9259796, -10967.2832, -0.766061664, 0, 0.642767608, 0, 1, 0, -0.642767608, 0, -0.766061664)
PosB = CFrame.new(-678.648804, 381.353943, -11114.2012, -0.908641815, 0.00149294338, 0.41757378, 0.00837114919, 0.999857843, 0.0146408929, -0.417492568, 0.0167988986, -0.90852499)
elseif _G.FindBoss == "Longma" then
bMon = "Longma"
Qdata = nil
PosQBoss = CFrame.new(-10238.875976563, 389.7912902832, -9549.7939453125)
PosB = CFrame.new(-10238.875976563, 389.7912902832, -9549.7939453125)
elseif _G.FindBoss == "Soul Reaper" then
bMon = "Soul Reaper"
Qdata = nil
PosQBoss = CFrame.new(-9524.7890625, 315.80429077148, 6655.7192382813)
PosB = CFrame.new(-9524.7890625, 315.80429077148, 6655.7192382813)
end
end
end
QuestBeta = function()
QuestB()
return {
[0] = _G.FindBoss,
bMon,
Qdata,
Qname,
PosB,
PosQBoss
}
end
do
local Quests = require(game:GetService("ReplicatedStorage"):WaitForChild("Quests"))
local GuideModule = require(game:GetService("ReplicatedStorage"):WaitForChild("GuideModule"))
local t13 = {
"MarineQuest",
"BartiloQuest",
"CitizenQuest",
"Trainees"
}
CheckSea = function(p58)
if (game.PlaceId == 2753915549 or game.PlaceId == 85211729168715) and p58 == 1 then
return true
end
if (game.PlaceId == 4442272183 or game.PlaceId == 79091703265657) and p58 == 2 then
return true
end
if (game.PlaceId == 7449423635 or game.PlaceId == 100117331123089) and p58 == 3 then
return true
end
return false
end
GetQuestPointFromNPC = function(p59)
for _, child in pairs(workspace.NPCs:GetChildren()) do
if child.Name == p59 and child:FindFirstChild("HumanoidRootPart") then
return child.HumanoidRootPart.CFrame
end
end
for _, child in pairs(replicated.NPCs:GetChildren()) do
if child.Name == p59 and child:FindFirstChild("HumanoidRootPart") then
return child.HumanoidRootPart.CFrame
end
end
return nil
end
GetQuests = function()
local Value = plr.Data.Level.Value
local n1 = 0
local t14 = {}
if Value >= 700 and CheckSea(1) then
t14.Mob = "Galley Captain"
t14.NameQuest = "FountainQuest"
t14.ID = 2
t14.LevelReq = 700
elseif Value >= 1500 and CheckSea(2) then
t14.Mob = "Water Fighter"
t14.NameQuest = "ForgottenQuest"
t14.ID = 2
t14.LevelReq = 1450
else
for k, Quest in pairs(Quests) do
for k2, v1 in pairs(Quest) do
local LevelReq = v1.LevelReq
for k3 in pairs(v1.Task) do
if LevelReq <= Value and n1 <= LevelReq and v1.Task[k3] > 1 then
if not table.find(t13, k) then
n1 = LevelReq
t14.Mob = k3
t14.NameQuest = k
t14.ID = k2
t14.LevelReq = LevelReq
end
end
end
end
end
end
return t14
end
GetQuestPoint = function(questName)
local list = GuideModule and GuideModule.Data and GuideModule.Data.NPCList
if type(list) == "table" then
for _, npc in pairs(list) do
if type(npc) == "table" and npc.InternalQuestName == questName and typeof(npc.Position) == "Vector3" then
return CFrame.new(npc.Position)
end
end
end
return nil
end
end
MaterialMon = function()
local LocalPlayer = game.Players.LocalPlayer
local HumanoidRootPart = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
if not HumanoidRootPart then
return
end
shouldRequestEntrance = function(p60, p61)
if p61 <= (HumanoidRootPart.Position - p60).Magnitude then
replicated.Remotes.CommF_:InvokeServer("requestEntrance", p60)
end
end
if World1 then
if SelectMaterial == "Angel Wings" then
MMon = {
"Shanda",
"Royal Squad",
"Royal Soldier",
"Wysper",
"Thunder God"
}
MPos = CFrame.new(-4698, 845, -1912)
SP = "Default"
shouldRequestEntrance(Vector3.new(-4607.82275, 872.54248, -1667.55688), 10000)
elseif SelectMaterial == "Leather + Scrap Metal" then
MMon = {
"Brute",
"Pirate"
}
MPos = CFrame.new(-1145, 15, 4350)
SP = "Default"
elseif SelectMaterial == "Magma Ore" then
MMon = {
"Military Soldier",
"Military Spy",
"Magma Admiral"
}
MPos = CFrame.new(-5815, 84, 8820)
SP = "Default"
elseif SelectMaterial == "Fish Tail" then
MMon = {
"Fishman Warrior",
"Fishman Commando",
"Fishman Lord"
}
MPos = CFrame.new(61123, 19, 1569)
SP = "Default"
shouldRequestEntrance(Vector3.new(61163.8515625, 5.3423423767089844, 1819.7841796875), 17000)
end
elseif World2 then
if SelectMaterial == "Leather + Scrap Metal" then
MMon = { "Marine Captain" }
MPos = CFrame.new(-2010.5059814453125, 73.00115966796875, -3326.620849609375)
SP = "Default"
elseif SelectMaterial == "Magma Ore" then
MMon = {
"Magma Ninja",
"Lava Pirate"
}
MPos = CFrame.new(-5783, 37, -5558)
SP = "Default"
elseif SelectMaterial == "Ectoplasm" then
MMon = {
"Ship Deckhand",
"Ship Engineer",
"Ship Steward",
"Ship Officer"
}
MPos = CFrame.new(911.35827636719, 125.95812988281, 33159.5390625)
SP = "Default"
elseif SelectMaterial == "Mystic Droplet" then
MMon = { "Water Fighter" }
MPos = CFrame.new(-3385, 239, -10542)
SP = "Default"
elseif SelectMaterial == "Radioactive Material" then
MMon = { "Factory Staff" }
MPos = CFrame.new(295, 73, -56)
SP = "Default"
elseif SelectMaterial == "Vampire Fang" then
MMon = { "Vampire" }
MPos = CFrame.new(-6033, 7, -1317)
SP = "Default"
end
elseif World3 then
if SelectMaterial == "Scrap Metal" then
MMon = {
"Jungle Pirate",
"Forest Pirate"
}
MPos = CFrame.new(-11975.78515625, 331.77340698242188, -10620.0302734375)
SP = "Default"
elseif SelectMaterial == "Fish Tail" then
MMon = {
"Fishman Raider",
"Fishman Captain"
}
MPos = CFrame.new(-10993, 332, -8940)
SP = "Default"
elseif SelectMaterial == "Conjured Cocoa" then
MMon = {
"Chocolate Bar Battler",
"Cocoa Warrior"
}
MPos = CFrame.new(620.63446044921875, 78.936447143554688, -12581.369140625)
SP = "Default"
elseif SelectMaterial == "Dragon Scale" then
MMon = {
"Dragon Crew Archer",
"Dragon Crew Warrior"
}
MPos = CFrame.new(6594, 383, 139)
SP = "Default"
elseif SelectMaterial == "Gunpowder" then
MMon = { "Pistol Billionaire" }
MPos = CFrame.new(-84.855690002441406, 85.620613098144531, 6132.0087890625)
SP = "Default"
elseif SelectMaterial == "Mini Tusk" then
MMon = { "Mythological Pirate" }
MPos = CFrame.new(-13545, 470, -6917)
SP = "Default"
elseif SelectMaterial == "Demonic Wisp" then
MMon = { "Demonic Soul" }
MPos = CFrame.new(-9495.6806640625, 453.58624267578125, 5977.3486328125)
SP = "Default"
end
end
end
do
QuestNeta = function()
local v235 = GetQuests()
return {
v235.Mob,
v235.ID,
v235.NameQuest,
v235.LevelReq,
v235.Mob,
(GetQuestPoint(v235.NameQuest))
}
end
end
local VANTA = "https://raw.githubusercontent.com/AquaHub-Dev/Hdhdejsbsbsn/main/"
local Library = loadstring(game:HttpGet(VANTA .. "Source.lua"), "=VantaHubUI")()
assert(Library, "[Vanta Hub] could not load the UI library")
pcall(function()
loadstring(game:HttpGet(VANTA .. "Cinematic.lua"))()(Library, nil, { "Liquid metal" })
end)
pcall(function() Library:PreloadIcons() end)
local Window = Library:CreateVantaHubWindow({
Name                = "Vanta Hub",
Subtitle            = "Blox Fruits",
ToggleUIKeybind     = "RightShift",
OpenAnimation       = "Liquid metal",
ConfigurationSaving = { Enabled = true, FolderName = "VantaHub_BloxFruits" },
Home                = { Welcome = "Welcome back", Discord = "https://discord.gg/YRvdhnKfpA" },
ToggleButton        = { Platform = "Both", Size = 56 },
Backdrop            = false,
})
VoidRuntime.Window = Window
Window._introDone = true
VoidRuntime.PlayOpening = function()
	if VoidRuntime.Opened then return end
	VoidRuntime.Opened = true
	Window._introDone = false
	Window:_playIntro()
end
task.delay(240, VoidRuntime.PlayOpening)
VoidRuntime.ApplyLook = function() end
task.spawn(function()
local sidebar = Window.Body and Window.Body:FindFirstChild("Sidebar")
local sea = World1 and "Sea 1" or World2 and "Sea 2" or "Sea 3"
for _ = 1, 40 do
for _, text in ipairs(sidebar and sidebar:QueryDescendants("TextLabel") or {}) do
if text.Text:find("Blox Fruits") and text.Parent:IsA("TextButton") then
text.Text = sea
end
end
task.wait(0.5)
end
end)
local TAB_LAYOUT = {
{
Name = "Home",
{ Name = "Home",
{ "Quick Start", "Quick Auto_Farm_Level=Auto Farm Level", "Quick Candy_Farm=Christmas Candy Farm", "Quick Auto_Krampus=Krampus",
"Quick FF_Master=Fruit Farm", "Quick Auto_Raid_+_Next_Island=Auto Raid" },
{ "World Status", "Fruits Here#1=Fruits on the map", "Mirage Island#1=Mirage Island", "Kitsune Island#1=Kitsune Island",
"Prehistoric Island#1=Prehistoric Island", "Frozen Dimension#1=Frozen Dimension", "Full Moon#1=Moon" },
{ "Session", "Sea 1 Secret Quests#1", "Game Time#1=Server age", "Time Zone#1=Your time" },
{ "Boss Status", "Rip Indra#1=Rip Indra", "Dough King#1=Dough King", "Cake Prince Status#1=Cake Prince",
"Farm Elite Hunter#2=Elite Hunter", "Legendary Sword#1=Legendary Sword Dealer", "Bone#1=Bones" },
},
},
{
Name = "Farm", Icon = "swords", Desc = "Levels, bosses, fruits",
{ Name = "Main", Icon = "power",
{ Side = "Left", "Combat", "Select_Weapon=Weapon", "Fast_Attack", "Bring_Mobs", "Skill_Hold=Hold Skills For (seconds)" },
{ Side = "Right", "Buffs", "Auto_Turn_on_Buso=Auto Buso", "Auto_Haki_Observation=Auto Instinct", "AutoTurnonRaceV3=Auto Race V3",
"Auto_Turn_on_Race_V4=Auto Race V4", "Auto_Turn_on_Spin__xyz=Orbit Around Mobs" },
},
{ Name = "Safety", Icon = "shield",
{ Side = "Left", "Safety", "Safe_Mode", "No_Clip", "Anti_AFK", "Auto_Anti_-_Admin_Join_Server=Leave When Admin Joins",
"Auto_Set_Spawn_Point" },
{ Side = "Right", "Less Lag", "FPS_Boost=FPS Boost (biggest help)", "Black_Screen_Fight=Black Screen While Farming",
"Black_Screen_Always=Black Screen All The Time", "Remove_Effects=Remove Skill Effects" },
},
{ Name = "Levels", Icon = "trending-up",
{ Side = "Left", "Auto Farm", "Auto_Farm_Level", "Auto_Farm_Nearest", "Auto_Farm_Ectoplasm" },
{ Side = "Right", "Chosen Mob", "Auto_Kill_Mob", "Select_Mob=Mob" },
{ Side = "Right", "Whole Island", "Auto_Farm_All_Island=Farm All On Island", "Select_Island=Island" },
},
{ Name = "Mastery", Icon = "star",
{ Side = "Left", "Mastery", "Auto_Mastery_Fruits=Fruit Mastery", "Auto_Mastery_Gun=Gun Mastery (equipped gun)",
"Auto_Mastery_All_Gun=All Guns Mastery", "Auto_Mastery_All_Sword=All Swords Mastery" },
{ Side = "Right", "Mastery Options", "Farming Mastery#1",
"Choose_Island=Farm At", "Select_Skills=Skills To Use", "NPC Health % Switch to Weapon=Switch Weapon At Health %",
"Mastery_Goal=Stop At Mastery" },
},
{ Name = "Bosses", Icon = "skull",
{ Side = "Left", "Any Boss", "Auto_Farm_Boss", "Auto_Farm_All_Boss=Farm All Bosses", "Accept_Quests", "Select_Boss=Boss" },
{ Side = "Left", "Elite Hunter", "Auto_Farm_Elite", "Auto_Farm_Elite_+_Hop=Farm Elite + Hop Until Found", "Farm Elite Hunter#1=Killed",
"Farm Elite Hunter#2=Status" },
{ Side = "Right", "Cake Prince & Dough King", "Farming Cake#1=Mobs killed", "Auto_Farm_Cake_Prince=Auto Cake Prince",
"Auto_Summon_Cake_Prince=Auto Summon Cake Prince", "Accept_Quests_Cake=Accept Quests", "Auto_Farm_Dough_King=Auto Dough King",
"Auto_Farm_Dough_King_+_Hop=Dough King + Hop Until Found", "Auto_Dough_King_[Fully]=Full Auto Dough King" },
{ Side = "Right", "Rip Indra", "Auto_Attack_Rip_Indra", "Auto_Unlocked_Haki=Auto Unlock Haki Colours" },
},
{ Name = "Tyrant & Raids", Icon = "flame",
{ Side = "Left", "Tyrant of the Skies", "Auto_Farm_Boss_TOTS=Auto Farm Tyrant", "Auto_Summon_Boss=Auto Summon", "Tyrant of the Skies#1=Tyrant",
"Tyrant of the Skies#2" },
{ Side = "Right", "Island Raids", "Auto_Factory_Raid", "Factory_Hop=Hop When There Is No Factory", "Auto_Pirate_Raid" },
},
{ Name = "Collect", Icon = "package",
{ Side = "Left", "Chests", "Auto_Farm_Chest=Auto Farm Chests", "Auto_Chest_Bypass=Chest Bypass", "Stop_Items=Stop On Rare Item" },
{ Side = "Left", "Materials", "Auto_Farm_Materials=Auto Farm Material", "Choose_Material=Material" },
{ Side = "Right", "Berries", "Auto_Farm_Berry=Auto Collect Berries", "Berry_Every_Island=Search Every Island", "Auto_Farm_Berry_+_Hop=Collect Berries + Hop",
"Select_Berry=Berry (empty = all)" },
},
{ Name = "Bones", Icon = "bone",
{ Side = "Left", "Bones", "Farming Bone#1=Bones", "Auto_Farm_Bone=Auto Farm Bones", "Accept_Quests_Bone=Accept Quests", "Auto_Soul_Reaper" },
{ Side = "Right", "Graveyard", "Auto_Random_Bones=Auto Trade Bones", "Auto_Try_Luck_Gravestone=Auto Try Luck", "Auto_Pray_Gravestone=Auto Pray" },
},
{ Name = "Fruit Farm", Icon = "apple",
{ Side = "Left", "Fruit Farm", "FF_Master=Fruit Farm", "Fruit Farm#2", "Fruit Farm#1", "FF_Fruits=Fruits (empty = by rarity)",
"FF_Rarity=Lowest Rarity", "FF_Skip_Stored=Skip Fruits I Have Stored", "FF_Side=Join Side", "FF_Auto_Store=Store After Pickup" },
{ Side = "Right", "Fruit Server Hop", "FF_Auto_Hop=Hop When No Fruit", "FF_Sea=Sea", "FF_Min_Players=Min Players", "FF_Max_Players=Max Players",
"FF_Hop_Delay=Wait Before Hop (s)", "Server Hop / Sea#1", "Hop Server Now=Hop Now", "Travel To Selected Sea=Travel To Sea" },
},
{ Name = "Fruits", Icon = "cherry",
{ Side = "Left", "Fruits In This Server", "Auto_Tween_to_Fruit=Auto Tween To Fruit", "Auto_Collect_Fruit", "Auto_Store_Fruit", "Auto_Drop_Fruit" },
{ Side = "Left", "Fruit Farm Config", "FF_Config_AutoLoad=Load On Join", "Fruit Farm Config#1", "Save Fruit Farm Config=Save",
"Load Fruit Farm Config=Load" },
{ Side = "Right", "Fruit Dealer", "Auto_Random_Fruit", "Fruits Options#2", "Auto_Buy_Fruit_Shop=Auto Buy Fruit", "Select_Fruit_Shop=Fruit",
"Fruits Options#1" },
},
{ Name = "Fishing", Icon = "fish",
{ Side = "Left", "Fishing", "Auto_Fishing", "Auto_Spam_Skill_Z", "Auto_Sell_Fish" },
{ Side = "Left", "Fishing Quests", "Auto_Quest_Fishing=Auto Take Quest", "Auto_Complete_Quest" },
{ Side = "Right", "Gear", "Select_Fishing_Rod=Fishing Rod", "Select_Bait=Bait", "Auto_Buy_Bait" },
},
},
{
Name = "Quests", Icon = "scroll-text", Desc = "Secret quests, items",
{ Name = "Secret Quests", Icon = "compass",
{ Side = "Left", "Sea 1 Secret Quests", "Auto_Secret_Quests", "Secret_Quest_Hop=Hop When No Quest Is Ready", "Auto_Close_Dialogue", "Sea 1 Secret Quests#1" },
{ Side = "Right", "Quest List", "Quest List#1", "Quest List#2", "Quest List#3" },
},
{ Name = "Sea Quests", Icon = "map",
{ Side = "Left", "Next Sea", "Auto_Quest_Sea_2", "Auto_Quest_Sea_3", "Give_Trevor_Fruit=Give Trevor A Fruit (cheapest over 1M)" },
{ Side = "Left", "Observation", "Auto_Farm_Observation", "Auto_Observation_V2", "Auto_Training_Dummy" },
{ Side = "Right", "Story Quests", "Auto_Done_Bartilo_Quest=Auto Bartilo Quest", "Auto_Done_Citizen_Quest=Auto Citizen Quest",
"Auto_Unlocked_DonSwan=Unlock Don Swan" },
{ Side = "Right", "Player Quests", "Auto_Kill_Player_Quest=Auto Kill Quest Target", "Auto_Get_PlayerQuest=Auto Get Quest", "Get player quests=Get Quest" },
},
{ Name = "Big Swords", Icon = "swords",
{ Side = "Left", "Cursed Dual Katana", "Cursed Dual Katana#1=Quest", "Auto_Yama_Sword=Auto Yama", "Auto_Tushita_Sword=Auto Tushita",
"Auto_Yama_CDK=Yama CDK Trial", "Auto_Tushita_CDK=Tushita CDK Trial", "Auto_Get_CDK_[_Last_Quest_]=Last CDK Quest" },
{ Side = "Right", "True Triple Katana", "Auto_True_Triple_Katana=Auto True Triple Katana (Sea 2)", "TTK_Hop=Hop When The Dealer Is Not Here", "True Triple Katana Sword#1=Status", "Tween_to_Legendary_Sword_Dealer=Tween To Sword Dealer", "Buy Legendary Sword",
"Buy True Triple Katana Sword=Buy TTK" },
},
{ Name = "Swords", Icon = "sword",
{ Side = "Left", "Sea 1 Swords", "Auto_Pole_V1", "Auto_Pole_V2_[Beta]=Auto Pole V2 (beta)", "Auto_Saw_Sword=Auto Saw", "Auto_Saber_Sword=Auto Saber",
"Auto_Bisento_V2", "Auto_Warden_Sword" },
{ Side = "Left", "Sea 3 Swords", "Auto_Canvendish_Sword=Auto Canvander", "Auto_Twin_Hooks" },
{ Side = "Right", "Sea 2 Swords", "Auto_Rengoku_Sword=Auto Rengoku", "Auto_Key_Rengoku=Auto Rengoku Key", "Auto_Dragon_Trident", "Auto_Long_Sword",
"Auto_Midnight_Blade", "Auto_Black_Spikey", "Auto_Dark_Blade_V3" },
},
{ Name = "Items", Icon = "shirt",
{ Side = "Left", "Accessories", "Auto_Usoap's_Hat", "Auto_Marine_Coat", "Auto_Swan_Coat", "Auto_Swan_Glasses", "Auto_Lei_Accessory=Auto Lei" },
{ Side = "Right", "Guns", "Auto_Skull_Guitar", "Skull Guitars / Misc#1=Skull Guitar quest", "Auto_Farm_Material_Skull_Guitar=Farm Skull Guitar Materials",
"Auto_Serpent_Bow" },
},
{ Name = "Drops & Aura", Icon = "sparkles",
{ Side = "Left", "Bosses For Drops", "Auto_Darkbeard", "Auto_Bigmom=Auto Big Mom", "Auto_Cybrog=Auto Cyborg" },
{ Side = "Right", "Aura Colours", "Auto_Teleport_Barista_Cousin=Go To Barista Cousin", "Auto_Rainbow_Colors=Auto Rainbow Quest",
"Accept_Rainbow_Quest_Faster=Accept Quest Faster", "Buy Buso Colors=Buy Aura Colour" },
},
{ Name = "Fighting Styles", Icon = "hand",
{ Side = "Left", "Auto Get Style", "Fighting Melee Styles*" },
{ Side = "Right", "Fighting Style", { pick = "Style", button = "Buy", "Buy Black Leg=Black Leg", "Buy Electro=Electro", "Buy Fishman Karate=Fishman Karate",
"Buy DragonClaw=Dragon Claw", "Buy Superhuman=Superhuman", "Buy Death Step=Death Step", "Buy Sharkman Karate=Sharkman Karate",
"Buy ElectricClaw=Electric Claw", "Buy DragonTalon=Dragon Talon", "Buy Godhuman=Godhuman", "Buy SanguineArt=Sanguine Art" } },
},
},
{
Name = "Sea", Icon = "waves", Desc = "Sea events, islands",
{ Name = "Sea Fights", Icon = "waves",
{ Side = "Left", "Fight Creatures", "Auto_Sail_Boat=Auto Sail", "Auto_Shark=Shark", "Auto_Piranha=Piranha", "Auto_Terror_Shark=Terror Shark",
"Auto_Fish_Crew_Member=Fish Crew", "Auto_Haunted_Crew_Member=Haunted Crew" },
{ Side = "Right", "Fight Ships", "Auto_Attack_PirateGrandBrigade=Pirate Ships (both sizes)", "Auto_Attack_Ghost_Ship=Ghost Ship",
"Auto_Attack_Fish_Boat=Fish Boat", "Auto_Attack_Sea_Beast=Sea Beast", "Sea_Beast_M1=M1 Sea Beasts Too" },
},
{ Name = "Sailing", Icon = "sailboat",
{ Side = "Left", "Sailing", "Choose Sea Event#2=Doing Now", "Choose Sea Event#1=In Sight", "Clear_Sea_Map=Clear Sea Map Fog", "Select_Sea_Level=Sea Level", "Sail_Turn_After=Distance Before Turning (studs)",
"Skip_Ship_Raids=Skip Ships In Groups Of 3" },
{ Side = "Right", "Boat", "Select_Boats=Boat", "Buy Boats=Buy Boat", "Auto_Press_W=Hold W" },
},
{ Name = "Boat Safety", Icon = "anchor",
{ Side = "Left", "Boat Safety", "Protect_Boat=Protect Boat In Fights", "Dodge_Sea_Enemies=Dodge Enemies I Do Not Farm", "Escape_Rough_Sea=Escape Rough Sea", "Replace_Damaged_Boat=New Boat When Damaged", "Replace_Boat_Below=New Boat Below Health %",
"Reset_When_Boat_Lost=Reset When Boat Dies", "Auto_Repair_Ship=Auto Repair Ship", "Auto_Farm_Planks=Farm Wooden Planks" },
{ Side = "Right", "Crafting", { pick = "Item To Craft", button = "Craft", "Craft SharkTooth=Shark Tooth Necklace", "Craft TerrorJaw=Terror Jaw",
"Craft SharkAnchor=Shark Anchor", "Craft LeviathanCrown=Leviathan Crown", "Craft LeviathanShield=Leviathan Shield",
"Craft LeviathanBoat=Leviathan Boat", "Craft LegendaryScroll=Legendary Scroll", "Craft MythicalScroll=Mythical Scroll" } },
},
{ Name = "Sea Skills", Icon = "zap",
{ Side = "Left", "Skills In Sea Fights", "Sea_Skill_Keys=Skill Keys", "Sea_Skill_Weapons=Skill Weapons", "Ship_All_Skills=All Skills On Ships", "Sea_M1=Normal Attacks Between Skills" },
{ Side = "Right", "Frozen Dimension", "Frozen Dimension Event#1=Frozen Dimension", "Frozen Dimension Event#2=Leviathan spy",
"Auto_Teleport_Frozen_Dimension=Go To Frozen Dimension", "Auto_Drive_To_Hydra_Island=Drive To Hydra Island",
"Auto_Attack_Leviathan=Attack Leviathan", "Buy Spy" },
},
{ Name = "Sea Lairs", Icon = "gem",
{ Side = "Left", "Lairs", "Auto_Find_Lair=Auto Find Lair (buys a boat and sails)", "Auto_Sea_Dungeon=Auto Lair (rooms, keys, boss, exit)", "Lairs#1=Status", "Lair_Kinds=Lairs To Enter",
"Lair_Max_Distance=Max Distance (studs, 60,000 = any)", "Lair_Seal=Open The Seal", "Lair_Join=Join Lairs Of Others", "Lair_Stop_After=Stop After Lairs (0 = never)" },
{ Side = "Right", "Fight In Lairs", "Lair_Dodge=Auto Dodge", "Lair_Clear=Clear Lair Before Boss", "Lair_Transform=Transform In Lairs (needs a fruit that transforms)", "Lair_Fruit_Finish=Kill The Boss With The Fruit (last 14%)" },
{ Side = "Right", "Collect And Tell Me", "Lair_Pick_Up=Take Bags And Plants On The Way", "Auto_Relic_Chest=Open Relic Chests", "Lair_Messages=Lair Messages (screen + your Discord webhook)" },
},
{ Name = "Lair Safety", Icon = "shield",
{ Side = "Left", "Stay Alive", "Lair_Safe_Mode=Safe Mode With My Limits", "Lair_Rest_Below=Rest Below Health %", "Lair_Back_At=Fight Again At Health %", "Lair_Campfires=Rest At Campfires" },
{ Side = "Right", "Treasure Islands", "Auto_Treasure_Island=Auto Treasure Island Chests" },
{ Side = "Right", "Boar And Crab Islands", "Auto_Sea_Animals=Auto Fight Boars And Crabs" },
},
{ Name = "Kitsune", Icon = "flame",
{ Side = "Left", "Full Auto", "Full_Auto_Kitsune=Full Auto Kitsune", "Kitsune Island / Event#1=Kitsune Island" },
{ Side = "Left", "Step By Step", "Auto_Find_Kitsune_Island=Find Island", "Auto_Teleport_to_Shrine_Actived=Start Shrine",
"Auto_Collect_Azure_Ember=Collect Embers" },
{ Side = "Right", "Ember Trading", "Auto_Trade_Azure_Ember=Trade Embers", "Trade_Embers_At=Trade At Amount",
"Trade Embers Now", "Touch Statue Now" },
},
{ Name = "Volcano", Icon = "mountain",
{ Side = "Left", "Prehistoric Island", "Full_Auto_Prehistoric=Full Auto Prehistoric", "Prehistoric Island#2=Prehistoric Island",
"Auto_Find_Prehistoric_Island=Find Island", "Auto_Start_Prehistoric_Event=Start Event", "Auto_Patch_Prehistoric_Event=Patch Lava",
"Kill_Aura", "Auto_Collect_Dino_Bones=Collect Dino Bones", "Auto_Collect_Dragon_Eggs=Collect Dragon Eggs",
"Auto_Reset_When_Complete_Volcano=Reset When Done" },
{ Side = "Right", "Dojo & Dragon Hunter", "Auto_Dojo_Trainer=Auto Dojo Trainer (not Orange / Blue belt)", "Dojo Quest#1", "Auto_Dragon_Hunter=Auto Dragon Hunter",
"Dojo Quest#2", "Dojo Quest=Take Dojo Quest" },
{ Side = "Right", "Volcanic Crafting", "Craft_Volcanic_Magnet=Auto Craft Volcanic Magnet", { pick = "Volcanic Item", button = "Craft",
"Craft Volcanic Magnet=Volcanic Magnet", "Craft Dragonheart=Dragonheart", "Craft Dragonstorm=Dragonstorm", "Craft Dino Hood=Dino Hood",
"Craft T-Rex Skull=T-Rex Skull" } },
},
{ Name = "Draco", Icon = "zap",
{ Side = "Left", "Draco Race", "Auto_Drago_(V1)=Draco V1", "Auto_Drago_(V2)=Draco V2", "Auto_Drago_(V3)=Draco V3", "Auto_Train_Drago_v4=Train Draco V4",
"Auto_Relic_Drago_Trial_[Beta]=Relic Trial (beta)" },
{ Side = "Right", "Draco Trials", "Tween_to_Drago_Trials=Go To Trials", "Tween_To_Upgrade_Droco_Trial=Go To Upgrade",
"Swap_Drago_Race=Swap To Draco", "Upgrade_Dragon_Talon_With_Uzoth=Upgrade Dragon Talon" },
},
{ Name = "Mirage", Icon = "moon",
{ Side = "Left", "Mirage Island", "Mystic Island / Full Moon#2=Mirage Island", "Auto_Find_Mirage_Island=Find Mirage Island", "Auto_Tween_To_Mirage_Island=Go To Mirage Island",
"Auto_Tween_To_Highest_Point=Go To Highest Point", "Auto_Collect_Gear=Collect Gear", "Auto_Collect_Mirage_Chest=Collect Chests",
"Auto_Tween_Advanced_Fruit_Dealer=Go To Advanced Fruit Dealer", "Esp_Mirage_Island=Mirage Island ESP",
"Change_Transparency_can_see=See Through Island" },
{ Side = "Right", "Moon", "Mystic Island / Full Moon#1=Moon", "Auto_Look_At_Moon=Look At Moon", "Look_Moon_+_Auto_V3=Look At Moon + Race V3",
"Talk With Stone=Talk To Stone" },
},
{ Name = "Race", Icon = "users",
{ Side = "Left", "Race V2 & V3", "Auto_Upgrade_Mink=Upgrade Mink", "Auto_Upgrade_Human=Upgrade Human", "Auto_Upgrade_Angel=Upgrade Angel",
"Auto_Upgrade_FishMan=Upgrade Fishman" },
{ Side = "Right", "Race V4", "Trials Quest V4#1=Tier", "Auto_Pull_Lever=Pull Lever", "Auto_Train_V4=Train V4", "Auto_Teleport_to_Race_Doors=Go To Race Door",
"Auto_Complete_Trial_Race=Complete Trial", "Auto_Kill_Player_After_Trial=Kill Players After Trial",
{ pick = "Temple Place", button = "Teleport", "Teleport to Temple of Time=Temple of Time", "Teleport to Ancient One=Ancient One",
"Teleport to Ancient Clock=Ancient Clock" } },
},
},
{
Name = "Events", Icon = "zap", Desc = "Christmas, chef, raids",
{ Name = "Christmas", Icon = "gift",
{ Side = "Left", "Candy Farm", "Auto_Christmas_Event=Auto Christmas Event (everything below)", "Candy_Farm=Candy Farm (chimneys + gift boxes)", "Christmas#1=Status", "Christmas#3=Deliveries" },
{ Side = "Left", "Step By Step", "Auto_Chimneys=Chimney Deliveries", "Auto_Gift_Boxes=Gift Boxes", "Hop_When_Gifts_Broken=Hop When All Gifts Are Broken", "Trade_Stockings=Trade Stockings For Deliveries",
"Stockings_To_Keep=Stockings To Keep" },
{ Side = "Right", "Krampus & Presents", "Auto_Krampus=Auto Krampus (gets the items)", "Christmas_Skills=Use Skills In Christmas Fights", "Christmas#4=Krampus", "Auto_Presents=Claim Free Presents", "Present_Action=Present", "Auto_Holiday_Gifts=Open Or Store Presents In The Backpack", "Reset_When_Full=Reset If Fruit Storage Is Full", "Auto_Candy_Spill=Pick Up Candy Spills" },
},
{ Name = "Candy Shop", Icon = "candy",
{ Side = "Left", "Candy Shop", "Candy_Product=Item", "Buy With Candy=Buy", "Auto_Buy_Candy=Auto Buy", "Auto_Candy_Items=Auto Buy These", "Candy_Times=Times Per Thing (0 = no limit)", "Candy_Exp_When_Out=2x EXP Only When It Ran Out", "Candy_To_Keep=Candy To Keep" },
{ Side = "Right", "Your Loot", "Christmas#2=Candy", "Christmas#6=Stockings", "Christmas#7=Ornaments", "Christmas#8=This Session", "Christmas#5=Free Fruit Drop" },
{ Side = "Right", "Festive Gacha (250 Candy)", "Christmas#9=Status", "Auto_Gacha=Auto Roll", "Roll Festive Gacha=Roll Once" },
},
{ Name = "Relics & Fruit Tree", Icon = "star",
{ Side = "Left", "Relics", "Relics#1=Relics", "Relics#2=Status", "Auto_Relic_Equip=Auto Equip Best (4 relics)", "Relic_Wear=Wear", "Relic_Set=Set", "Auto_Relic_Polish=Auto Polish Worn Relics",
"Relic_Dust_Keep=Relic Dust To Keep", "Auto_Relic_Salvage=Auto Salvage (never worn, locked, Mythical)", "Relic_Salvage_Rarity=Salvage These" },
{ Side = "Right", "Fruit Skill Tree", "Fruit Skill Tree#1=Status", "Fruit Skill Tree#2=Shards", "Auto_Skill_Tree=Auto Skill Tree (spends shards)", "Tree_Skills=Skills To Upgrade", "Tree_Keep_Fragments=Keep Fragments" },
{ Side = "Right", "Fruit Forms", "Unlock_North_Dragon=Auto Unlock North Dragon", "Unlock_Venom_Crawler=Auto Unlock Venom Crawler", "Tree_Farm_Lairs=Do Lairs For Missing Shards" },
},
{ Name = "Chef", Icon = "utensils",
{ Side = "Left", "Chef Class", "Chef#1=Status", "Chef#2=Pantry", "Chef_Class=Auto Get Chef Class (3,000 Fragments)", "Chef_Skills=Auto Upgrade Chef Skills" },
{ Side = "Right", "Meals", "Chef_Cook=Auto Cook (slices for you)", "Chef_Meal=Meal", "Chef_Eat=Auto Eat Meals", "Chef_Meat=Sail For Mystery Meat" },
},
{ Name = "Raids", Icon = "swords",
{ Side = "Left", "Raid", "Auto_Raid_+_Next_Island=Auto Raid + Next Island", "Auto_Start_Raid", "Auto_Awakening", "Auto_Teleport_To_Lab=Go To Lab" },
{ Side = "Right", "Chip", "Select_Chip=Chip", "Auto_Select_Dungeon_Chip=Pick Best Chip", "Get_Fruit_In_Inventory_Below_1M=Use Fruit Below 1M",
"Auto_Buy_Chip_[Beli]=Auto Buy With Beli", "Auto_Buy_Chip_[Devil_Fruit]=Auto Buy With Fruit",
{ pick = "Pay With", button = "Buy Chip", "Buy Dungeon Chips [Beli]=Beli", "Buy Dungeon Chips [Devil Fruit]=Devil Fruit" } },
},
{ Name = "Dungeon", Icon = "door-open",
{ Side = "Left", "Dungeon", "Auto_Farm_Dungeon", "Auto_Join_Dungeon", "Dungeon_Difficulty=Difficulty", "Auto_Dungeon_Exit=Go To Next Floor",
"Leave Dungeon / Back To Sea=Leave Dungeon" },
{ Side = "Right", "Cards", "Auto_Dungeon_Card=Auto Pick Card", "Dungeon_Cards=Take First" },
{ Side = "Right", "Law Raid", "Auto_Kill_Law", "Auto_Start_Law_Raids=Auto Start Law Raid", "Auto_Buy_Microchip_Law=Auto Buy Microchip",
"Buy Microchip Law=Buy Microchip", "Start Law Raids=Start Law Raid" },
},
},
{
Name = "Player", Icon = "user", Desc = "Aim, ESP, travel, shop",
{ Name = "Aim & PvP", Icon = "crosshair",
{ Side = "Left", "Aimbot", "Combat / AimBot#2=Aimbot", "Aimbot_Method_Skills=Aim Skills", "Aimbot_Guns=Aim Guns", "Aimbot_Camera_Closet_Players=Aim Camera",
"Select_Aim_Method=Aim At", "Aim_Speed=Camera Speed", "Aim_FOV_Circle=FOV Circle (only aim inside)", "Aim_FOV_Radius=FOV Size (pixels)" },
{ Side = "Right", "Target", "Combat / AimBot#1=Players here", "Select_Players=Player", "Teleport_To_Select_Players=Teleport To Player",
"Spectate_Select_Players=Spectate Player" },
{ Side = "Right", "Rules", "Ignore_Same_Teams=Ignore Same Team", "Accept_Allies", "Auto_Enable_PvP", "Auto_Safe_Mode=PvP Safe Mode" },
},
{ Name = "Movement", Icon = "footprints",
{ Side = "Left", "Fly", "Enable_Fly=Fly", "Speed Fly Mode=Fly Speed" },
{ Side = "Left", "World", "Turn_on_Walk_on_Water=Walk On Water", "Turn_on_Ice_Walk=Ice Walk" },
{ Side = "Right", "Infinite", "Dash_No_Cooldown", "Instance_Energy_[_INF_]=Infinite Energy", "Instance_Soru_[_INF_]=Infinite Soru",
"Instance_Mink_V3_[_INF_]=Infinite Mink V3", "Instance_Observation_Range_[_INF_]=Infinite Observation Range" },
},
{ Name = "ESP", Icon = "eye",
{ Side = "Left", "World ESP", "Esp_Player", "Esp_Fruit", "Esp_Chest", "Esp_Berry", "Esp_Flower" },
{ Side = "Right", "Place ESP", "Esp*" },
},
{ Name = "Stats", Icon = "trending-up",
{ Side = "Left", "Auto Stats", "Auto_Melee=Melee", "Auto_Swords=Sword", "Auto_Gun=Gun", "Auto_Blox_Fruit=Blox Fruit", "Auto_Defense=Defense",
"Stats Value=Points Each Time" },
{ Side = "Right", "Sea", { pick = "Sea", button = "Travel", "Travel East Blue (World 1)=Sea 1", "Travel Dressrosa (World 2)=Sea 2", "Travel Zou (World 3)=Sea 3" } },
{ Side = "Right", "Portal", "Select_Portal=Portal", "Teleport To Portal=Teleport" },
},
{ Name = "Teleport", Icon = "map-pin",
{ Side = "Left", "Island", "Auto_Travel=Travel To Island", "Select_Travelling=Island", "Fly_Speed=Tween Speed" },
{ Side = "Left", "Travel", "Sleigh To North Pole", "Go To Santa", "Go To Tree Elf" },
{ Side = "Right", "NPC", "Auto_Tween_to_NPC=Tween To NPC", "Select_NPCs=NPC" },
},
{ Name = "Shop", Icon = "coins",
{ Side = "Left", "Weapon", { pick = "Weapon", button = "Buy", "Buy Cutlass=Cutlass", "Buy Katana=Katana", "Buy Iron Mace=Iron Mace",
"Buy Duel Katana=Dual Katana", "Buy Triple Katana=Triple Katana", "Buy Pipe=Pipe", "Buy Dual-Headed Blade=Dual-Headed Blade",
"Buy Bisento=Bisento", "Buy Soul Cane=Soul Cane", "Buy Slingshot=Slingshot", "Buy Musket=Musket", "Buy Flintlock=Flintlock",
"Buy Dual Flintlock=Dual Flintlock", "Buy Refined Flintlock=Refined Flintlock", "Buy Cannon=Cannon", "Buy Kabucha=Kabucha",
"Buy Bizarre Rifle=Bizarre Rifle" } },
{ Side = "Left", "Accessory", { pick = "Accessory", button = "Buy", "Buy Tomoe Ring=Tomoe Ring", "Buy Black Cape=Black Cape",
"Buy Swordsman Hat=Swordsman Hat", "Buy Ghoul Mask=Ghoul Mask" } },
{ Side = "Right", "Abilities", { pick = "Ability", button = "Buy", "Buy Buso=Buso Haki", "Buy Geppo=Geppo", "Buy Soru=Soru", "Buy Ken=Observation" } },
{ Side = "Right", "Race & Stats", { pick = "Service", button = "Buy", "Buy Refund Stats=Refund Stats", "Buy Reroll Race=Reroll Race",
"Buy Ghoul Race=Ghoul Race", "Buy Cyborg Race (2.5k)=Cyborg Race (2.5k)", "Buy Draco Race=Draco Race" } },
},
},
{
Name = "Settings", Icon = "settings", Desc = "Servers, configs, lag",
{ Name = "Servers", Icon = "server",
{ Side = "Left", "Hop", "Auto_Hop_Server_with_time=Auto Hop On Timer", "Hop Delay (Minutes)=Minutes Between Hops", "Hop Server",
"Hop to Lowest Players=Fewest Players", "Hop to Lowest Pings Server=Lowest Ping", "Rejoin Server" },
{ Side = "Right", "Find An Event", "Servers_Event=Event", "Server Browser#2", "Join Best Server", "Stop Event Search=Stop Search" },
{ Side = "Right", "After A Kick", "Auto_Rejoin", "Resume_After_Rejoin=Resume Farm After Hop" },
},
{ Name = "Server List", Icon = "list",
{ Side = "Left", "Server Filters", "Filters#1", "Filters#2", "Servers_Region=Region", "Min Players", "Servers_Hide_Full", "Servers_Auto_Refresh=Auto Refresh (60s)", "Refresh Server List=Refresh List" },
{ Side = "Left", "Job ID", "Input_Job_Id=Job ID", "Teleport [Job ID]=Join Job ID", "Copy JobID=Copy This Job ID" },
{ Side = "Right", "Server List", "Server Browser#1", "Live Servers" },
},
{ Name = "Performance", Icon = "gauge",
{ Side = "Left", "Less Lag", "Performance_FFlags", "Remove_Hit_VFX=Remove Hit Effects",
"Remove_Death_&_Respawned_VFX=Remove Death Effects", "Turn on Fast Mode=Fast Mode", "Turn on Low CPU=Low CPU Mode" },
{ Side = "Right", "View", "Remove_Fog", "Turn_on_Full_Bright=Full Bright", "Infinite_Zoom", "Turn_on_RTX_Mode=RTX Mode", "Turn_on_Time=Lock Time Of Day",
"Select_Time=Time Of Day", "Remove Lighting Effect=Remove Lighting" },
},
{ Key = "Config", Name = "Config", Icon = "save",
{ Side = "Right", "Script", "Unload Vanta Hub" },
{ Side = "Right", "Codes", "Redeem All Codes" },
{ Side = "Right", "Alerts", "Alert_Fruit=Fruit On The Map", "Alert_Sword=Legendary Sword Dealer", "Alert_Krampus=Krampus Ready", "Alert_Webhook=Discord Webhook", "Test Alert" },
{ Side = "Right", "Team", "Set Pirate Team=Join Pirates", "Set Marine Team=Join Marines" },
},
{ Key = "Themes", Name = "Themes", Icon = "palette",
},
{ Name = "Misc", Icon = "wrench",
{ Side = "Left", "Haki Stage", "Select_Haki_States=Stage", "ChangeBusoStage=Change Stage" },
{ Side = "Left", "Fun", "Rain Fruits (Client)=Rain Fruits" },
{ Side = "Right", "Game Windows", "Disable_Chat_GUI=Hide Chat", "Disable_Leader_Board_GUI=Hide Leaderboard", "Disable_Notify=Hide Notifications",
"Open Awakenings Expert=Awakenings Expert", "Open Title Selection=Titles" },
},
},
}
local _tabCache   = {}   -- main tabs, by main-tab name
local _subCache   = {}   -- pages by key, and the box owners the features ask for
local _tabsReady  = false
local ROUTES, PICKS = {}, {}
local _labelCount = {}
local function splitName(entry)
local id, name = entry:match("^(.-)=(.+)$")
return id or entry, name
end
local function breathe()
local now = os.clock()
if now - (VoidRuntime.Stamp or 0) > 0.05 then
task.wait()
VoidRuntime.Stamp = os.clock()
end
end
local SHORT = {['Hold Skills For (seconds)']='Skill Hold Seconds',['Switch Weapon At Health %']='Weapon Swap HP %',['Give Trevor A Fruit (cheapest over 1M)']='Give Trevor A Fruit',['Distance Before Turning (studs)']='Turn Distance',['New Boat Below Health %']='New Boat HP %',['Candy Farm (chimneys + gift boxes)']='Candy Farm',['Auto Christmas Event (everything below)']='Auto Christmas',['Open Or Store Presents In The Backpack']='Handle Presents',['Times Per Thing (0 = no limit)']='Buys Per Item',['Auto Find Lair (buys a boat and sails)']='Auto Find Lair',['Max Distance (studs, 60,000 = any)']='Max Distance',['Stop After Lairs (0 = never)']='Stop After Lairs',['Transform In Lairs (needs a fruit that transforms)']='Transform In Lairs',['Kill The Boss With The Fruit (last 14%)']='Fruit Finishes Boss',['Take Bags And Plants On The Way']='Pick Up Loot',['Lair Messages (screen + your Discord webhook)']='Lair Messages',['Fight Again At Health %']='Fight Again HP %',['Auto Salvage (never worn, locked, Mythical)']='Auto Salvage',['Auto Get Chef Class (3,000 Fragments)']='Auto Chef Class',['Auto Dojo Trainer (not Orange / Blue belt)']='Auto Dojo Trainer',['Discord Webhook']='Webhook',}
local OPTION = {["Accept_Allies"]=true,["Accept_Quests"]=true,["Accept_Quests_Bone"]=true,["Accept_Quests_Cake"]=true,["Accept_Rainbow_Quest_Faster"]=true,["Aim_FOV_Circle"]=true,["Alert_Fruit"]=true,["Alert_Krampus"]=true,["Alert_Sword"]=true,["Anti_AFK"]=true,["Auto_Anti_-_Admin_Join_Server"]=true,["Auto_Set_Spawn_Point"]=true,["Auto_Close_Dialogue"]=true,["Auto_Dungeon_Card"]=true,["Auto_Dungeon_Exit"]=true,["Auto_Rejoin"]=true,["Auto_Select_Dungeon_Chip"]=true,["Berry_Every_Island"]=true,["Black_Screen_Always"]=true,["Black_Screen_Fight"]=true,["Disable_Chat_GUI"]=true,["Disable_Leader_Board_GUI"]=true,["Disable_Notify"]=true,["Dodge_Sea_Enemies"]=true,["Escape_Rough_Sea"]=true,["Factory_Hop"]=true,["FF_Auto_Store"]=true,["FF_Config_AutoLoad"]=true,["FF_Skip_Stored"]=true,["Get_Fruit_In_Inventory_Below_1M"]=true,["Give_Trevor_Fruit"]=true,["Hop_When_Gifts_Broken"]=true,["Ignore_Same_Teams"]=true,["Lair_Campfires"]=true,["Lair_Clear"]=true,["Lair_Dodge"]=true,["Lair_Fruit_Finish"]=true,["Lair_Join"]=true,["Lair_Messages"]=true,["Lair_Pick_Up"]=true,["Lair_Safe_Mode"]=true,["Lair_Seal"]=true,["Protect_Boat"]=true,["Remove_Death_&_Respawned_VFX"]=true,["Remove_Effects"]=true,["Remove_Fog"]=true,["Remove_Hit_VFX"]=true,["Replace_Damaged_Boat"]=true,["Reset_When_Boat_Lost"]=true,["Reset_When_Full"]=true,["Resume_After_Rejoin"]=true,["Sea_Beast_M1"]=true,["Sea_M1"]=true,["Secret_Quest_Hop"]=true,["Servers_Auto_Refresh"]=true,["Servers_Hide_Full"]=true,["Ship_All_Skills"]=true,["Skip_Ship_Raids"]=true,["Stop_Items"]=true,["TTK_Hop"]=true,["Tree_Farm_Lairs"]=true,["Turn_on_Time"]=true,["Candy_Exp_When_Out"]=true,["Christmas_Skills"]=true,["Auto_Turn_on_Buso"]=true,["Auto_Haki_Observation"]=true,["Bring_Mobs"]=true,["Fast_Attack"]=true,}
local function openBox(place)
breathe()
place.box.Frame.Visible = true
place.box._order = place.order * 10
return setmetatable({}, { __index = function(_, method)
return function(_, opts, ...)
if type(opts) == "table" and SHORT[opts.Name] then
opts.Desc = opts.Desc or opts.Name
opts.Name = SHORT[opts.Name]
end
local element = place.box[method](place.box, opts, ...)
if method == "CreateToggle" and (opts.CurrentValue or not opts.Flag or OPTION[opts.Flag]) then
element.ShowOnHome = false
end
return element
end
end })
end
local function placesOf(id, wildcard)
if ROUTES[id] then
return ROUTES[id]
end
local group = wildcard and ROUTES[wildcard .. "*"]
if group then
group[1].order = group[1].order + 1
return { { box = group[1].box, order = group[1].order } }
end
VoidRuntime.Unplaced = VoidRuntime.Unplaced or {}
table.insert(VoidRuntime.Unplaced, id)
if not ROUTES.Other then
ROUTES.Other = { { box = _subCache.Misc._tab:CreateGroupbox({ Name = "Other", Side = "Right" }), order = 0 } }
end
local other = ROUTES.Other[1]
other.order = other.order + 1
return { { box = other.box, order = other.order } }
end
local function buildPick(box, order, pick)
local names, funcs, chosen = {}, {}, nil
for _, entry in ipairs(pick) do
local id, name = splitName(entry)
names[#names + 1] = name or id
PICKS[id] = function(func)
funcs[name or id] = func
openBox({ box = box, order = order })
end
end
chosen = names[1]
box._order = order * 10
box:CreateDropdown({
Name          = pick.pick,
Flag          = "Pick_" .. pick.pick:gsub("%s+", "_"),
Options       = names,
CurrentOption = chosen,
Callback      = function(name) chosen = name end,
})
box:CreateButton({
Name     = pick.button,
Callback = function()
if funcs[chosen] then funcs[chosen]() end
end,
})
end
local function buildBoxes(page, boxes)
local rows, total = {}, 0
for index, box in ipairs(boxes) do
rows[index] = 2
for _, entry in ipairs(box) do
rows[index] = rows[index] + (type(entry) == "table" and 2 or 1)
end
total = total + rows[index]
end
local before = 0
for index, box in ipairs(boxes) do
local side = box.Side or (index == 1 or before + rows[index] / 2 < total / 2) and "Left" or "Right"
before = before + rows[index]
local grp = page:CreateGroupbox({ Name = box[1], Side = side })
grp.Frame.Visible = false
for order = 2, #box do
local entry = box[order]
if type(entry) == "table" then
buildPick(grp, order, entry)
else
local id, name = splitName(entry)
ROUTES[id] = ROUTES[id] or {}
table.insert(ROUTES[id], { box = grp, order = order, name = name })
end
end
end
end
local TAB_ICONS = {}
for _, main in ipairs(TAB_LAYOUT) do
TAB_ICONS[main.Name] = main.Icon
for _, sub in ipairs(main) do
if sub.Name then
TAB_ICONS[sub.Name] = sub.Icon
end
end
end
local GroupboxHandle = {}
GroupboxHandle.__index = GroupboxHandle
VoidRuntime.OnByDefault = {}
VoidRuntime.FullBright = function(enabled)
local lighting = game:GetService("Lighting")
VoidRuntime.BrightOn = enabled == true
if not enabled then
local old = VoidRuntime.BrightOld
if old then
lighting.Ambient, lighting.OutdoorAmbient, lighting.Brightness = old[1], old[2], old[3]
VoidRuntime.BrightOld = nil
end
return
end
if VoidRuntime.BrightOld then return end
VoidRuntime.BrightOld = { lighting.Ambient, lighting.OutdoorAmbient, lighting.Brightness }
task.spawn(function()
while VoidRuntime.BrightOn and VoidRuntime.Active do
lighting.Ambient, lighting.OutdoorAmbient, lighting.Brightness = Color3.new(1, 1, 1), Color3.new(1, 1, 1), 2
task.wait(0.5)
end
end)
end
VoidRuntime.Targets = {
["Auto_Pole_V1"] = { "Thunder God" }, ["Auto_Saw_Sword"] = { "The Saw" }, ["Auto_Saber_Sword"] = { "Saber Expert" },
["Auto_Warden_Sword"] = { "Chief Warden", "Vice Admiral" }, ["Auto_Bisento_V2"] = { "Greybeard" },
["Auto_Rengoku_Sword"] = { "Awakened Ice Admiral" }, ["Auto_Key_Rengoku"] = { "Awakened Ice Admiral" },
["Auto_Marine_Coat"] = { "Vice Admiral" }, ["Auto_Swan_Coat"] = { "Swan" }, ["Auto_Cybrog"] = { "Cyborg" },
}
VoidRuntime.NotHere = function(flag)
local targets = VoidRuntime.Targets[flag]
local world = workspace:FindFirstChild("_WorldOrigin")
local spawns = world and world:FindFirstChild("EnemySpawns")
if not targets or not spawns or #spawns:GetChildren() < 20 then return nil end
local storage = game:GetService("ReplicatedStorage")
local enemies = workspace:FindFirstChild("Enemies")
for _, name in ipairs(targets) do
if storage:FindFirstChild(name) or (enemies and enemies:FindFirstChild(name)) then return nil end
for _, point in ipairs(spawns:GetChildren()) do
if (point.Name:gsub("%s*%[.-%]", "")) == name then return nil end
end
end
return table.concat(targets, " / ")
end
function GroupboxHandle:AddToggle(flag, opts)
VoidRuntime.OnByDefault[flag] = opts.Default == true or nil
local userCb = opts.Callback or function() end
local place = placesOf(flag, self._name)[1]
return openBox(place):CreateToggle({
Name         = place.name or (opts.Text or flag):gsub("^Esp ", ""),
Flag         = flag,
CurrentValue = opts.Default or false,
Callback     = function(v, ...)
local missing = v and VoidRuntime.NotHere(flag)
if missing then
Window:Notify({ Title = "Not in this sea", Content = missing .. " does not spawn here, so this stays off.", Duration = 5 })
task.defer(function()
local handle = Window.Flags[flag]
if handle then handle:Set(false) end
end)
return
end
local ok, err = pcall(userCb, v, ...)
if v == false then
pcall(function() VoidRuntime.Nav.OnToggleOff() end)
end
if not ok then error(err, 0) end
end,
})
end
function GroupboxHandle:AddDropdown(flag, opts)
local values, default = opts.Values or {}, opts.Default
if type(default) == "number" then
default = values[default]
elseif type(default) == "table" and #default == 0 then
local names = {}
for _, name in ipairs(values) do
if default[name] then names[#names + 1] = name end
end
default = names
end
local place = placesOf(flag)[1]
local element = openBox(place):CreateDropdown({
Name         = place.name or opts.Text or flag,
Flag         = flag,
Options      = values,
CurrentOption = default,
Multi         = opts.Multi == true,
Callback     = opts.Callback or function() end,
})
if default ~= nil and opts.Callback and (default ~= opts.Default or flag == "Select_Weapon"
or flag == "Select_Mob" or flag == "Select_Fishing_Rod") then
opts.Callback(default)
end
return element
end
VoidRuntime.QuickToggle = function(flag)
local place = placesOf("Quick " .. flag)[1]
local shown = false
local quick = openBox(place):CreateToggle({
Name         = place.name,
CurrentValue = false,
Callback     = function(enabled)
local handle = Window.Flags[flag]
shown = enabled
if handle and handle:Get() ~= enabled then
handle:Set(enabled)
end
end,
})
return function()
local handle = Window.Flags[flag]
local enabled = handle ~= nil and handle:Get() == true
if enabled ~= shown then
shown = enabled
quick:Set(enabled, true)
end
end
end
local _sliderCount = 0
function GroupboxHandle:AddSlider(opts)
local flag = opts.Flag
or (((opts.Text or "Slider"):gsub("%s+", "_"):gsub("[^%w_]", "")) .. "_s" .. (_sliderCount + 1))
_sliderCount = _sliderCount + 1
local place = placesOf(opts.Flag or opts.Text)[1]
return openBox(place):CreateSlider({
Name         = place.name or opts.Text or "Slider",
Flag         = flag,
Range        = { opts.Min or 0, opts.Max or 100 },
Increment    = (opts.Rounding == 0) and 1 or (opts.Increment or 1),
CurrentValue = opts.Default or opts.Min or 0,
Callback     = opts.Callback or function() end,
})
end
local ON_DOT  = "<Success>\u{25CF}</Success>"
local OFF_DOT = "<Error>\u{25CF}</Error>"
local function styleStatus(s)
s = tostring(s or "")
if s:find("Status: \u{274C}") then
return (s:gsub("\u{274C}", OFF_DOT .. "  <Muted>Not spawned</Muted>"))
end
if s:find("Status: \u{2705}") then
return (s:gsub("\u{2705}", ON_DOT .. "  <Success>Spawned</Success>"))
end
return (s:gsub("\u{2705}", ON_DOT):gsub("\u{274C}", OFF_DOT))
end
local function namedStatus(name, s)
s = tostring(s or "")
if not name then
return styleStatus(s)
end
local value = s:match("^%a[%a%s%-]*%d?%s*:%s*(.*)$") or s
if value == "" then
value = "-"
elseif value == "False" then
value = "\u{274C}"
elseif value == "True" then
value = "\u{2705}"
end
return name .. ": " .. (styleStatus("Status: " .. value):gsub("^Status: ", ""))
end
function GroupboxHandle:AddLabel(text)
_labelCount[self._name] = (_labelCount[self._name] or 0) + 1
local labels, shown = {}, nil
for index, place in ipairs(placesOf(self._name .. "#" .. _labelCount[self._name])) do
labels[index] = {
name = place.name,
element = openBox(place):CreateLabel({ Text = namedStatus(place.name, text) }),
}
end
return { SetText = function(_, s)
if s ~= shown then
shown = s
for _, label in ipairs(labels) do
label.element:Set(namedStatus(label.name, s))
end
end
end }
end
function GroupboxHandle:AddButton(opts)
do
local _R = getgenv().VoidRuntime or _G
local _t = getgenv().__VoidButtons or {}
getgenv().__VoidButtons = _t
_t[#_t+1] = { Group = self._name, Name = opts.Text or "Button", Func = opts.Func }
end
if PICKS[opts.Text] then
PICKS[opts.Text](opts.Func)
return
end
local place = placesOf(opts.Text)[1]
openBox(place):CreateButton({
Name     = place.name or opts.Text or "Button",
Callback = opts.Func or function() end,
})
end
function GroupboxHandle:AddInput(flag, opts)
local place = placesOf(flag)[1]
return openBox(place):CreateInput({
Name         = place.name or opts.Text or opts.Name or flag,
Placeholder  = opts.Placeholder or "",
CurrentValue = opts.Default or "",
Callback     = opts.Callback or function() end,
})
end
function GroupboxHandle:AddTable(opts)
return openBox(placesOf(opts.Name)[1]):CreateTable(opts)
end
local TabHandle = {}
TabHandle.__index = TabHandle
function TabHandle:AddLeftGroupbox(name)
return setmetatable({ _name = name }, GroupboxHandle)
end
TabHandle.AddRightGroupbox = TabHandle.AddLeftGroupbox
TabHandle.AddSection = TabHandle.AddLeftGroupbox
local WindowHandle = {}
WindowHandle.__index = WindowHandle
local function buildTabs()
if _tabsReady then return end
_tabsReady = true
for _, main in ipairs(TAB_LAYOUT) do
local isHome = main.Name == "Home"
local tab = isHome and Window.Home or Window:CreateTab({ Name = main.Name, Icon = main.Icon, Desc = main.Desc })
_tabCache[main.Name] = setmetatable({ _tab = tab }, TabHandle)
for _, sub in ipairs(main) do
task.wait()
local page = isHome and tab or tab:CreateSubTab({ Name = sub.Name, Icon = sub.Icon })
_subCache[sub.Key or sub.Name] = setmetatable({ _tab = page }, TabHandle)
buildBoxes(page, sub)
end
end
for _, key in ipairs({ "Info", "Main", "Settings", "Fish", "Quests", "SeaEvent", "Race", "Prehistoric", "Esp",
"Raids", "Combat", "Travel", "Servers", "Shop", "Misc", "FruitFarm", "Fruits", "Dungeon", "Items" }) do
_subCache[key] = _subCache[key] or setmetatable({}, TabHandle)
end
end
function WindowHandle:AddTab(name)
buildTabs()
if _tabCache[name] then return _tabCache[name] end
local tab = Window:CreateTab({ Name = name, Icon = TAB_ICONS[name] or "layout-grid" })
local h = setmetatable({ _tab = tab }, TabHandle)
_tabCache[name] = h
return h
end
function WindowHandle:CreateWindow(_)
return self
end
function WindowHandle:Notify(opts)
Window:Notify({
Title    = opts.Title or "Vanta Hub",
Content  = opts.Description or opts.Content or "",
Type     = opts.Type or "Success",
Duration = opts.Duration or 4,
})
end
function WindowHandle.ToggleUI() end
local lib = setmetatable({}, WindowHandle)
buildTabs()
local v237 = lib
local t15 = {
Info        = _subCache.Info,
Main        = _subCache.Main,
Settings    = _subCache.Settings,
Fish        = _subCache.Fish,
Quests      = _subCache.Quests,
SeaEvent    = _subCache.SeaEvent,
Race        = _subCache.Race,
Prehistoric = _subCache.Prehistoric,
Esp         = _subCache.Esp,
Raids       = _subCache.Raids,
Combat      = _subCache.Combat,
Travel      = _subCache.Travel,
Servers     = _subCache.Servers,
Shop        = _subCache.Shop,
Misc        = _subCache.Misc,
}
task.defer(function()
_subCache.Config._tab:CreateConfigManager({ Side = "Left" })
_subCache.Themes._tab:CreateThemeManager({ Side = "Left" })
pcall(function()
local set = _subCache.Themes._tab._columnSet
local boxes = {}
for _, frame in ipairs(set.Left:GetChildren()) do
if frame:IsA("GuiObject") then table.insert(boxes, frame) end
end
table.sort(boxes, function(x, y) return x.LayoutOrder < y.LayoutOrder end)
if boxes[2] then boxes[2].Parent = set.Right end
end)
while not VoidRuntime.Built do task.wait(0.2) end
pcall(function() Window:LoadAutoload() end)
pcall(function()
local marker = "VantaHub_BloxFruits/look27.txt"
if not isfile(marker) then
VoidRuntime.ApplyLook()
writefile(marker, "1")
end
end)
Window:Notify({
Title    = "Vanta Hub",
Content  = "Loaded  ·  RightShift to toggle",
Type     = "Success",
Duration = 5,
})
end)
do
local v239 = t15.Info:AddLeftGroupbox("Time Zone"):AddLabel("")
UpdateOS = function()
local v240 = os.date("*t")
local v241 = v240.hour % 24
local v242 = v241 < 12 and "AM"
local v243 = string.format("%02i:%02i %s", (v241 - 1) % 12 + 1, v240.min, v242 or "PM")
local v244 = string.format("%02d/%02d/%04d", v240.day, v240.month, v240.year)
local LocalizationService = game:GetService("LocalizationService")
local LocalPlayer = game:GetService("Players").LocalPlayer
local countryRegionCode
if getgenv().countryRegionCode then
countryRegionCode = getgenv().countryRegionCode
else
local ok
ok, countryRegionCode = pcall(function()
return LocalizationService:GetCountryRegionForPlayerAsync(LocalPlayer)
end)
if ok then
getgenv().countryRegionCode = countryRegionCode
else
getgenv().countryRegionCode = "Unknown"
end
end
v239:SetText(v244 .. " - " .. v243 .. " [ " .. countryRegionCode .. " ]")
end
end
spawn(function()
while true do
UpdateOS()
wait(1)
end
end)
do
local v249 = t15.Info:AddLeftGroupbox("Game Time"):AddLabel("")
UpdateGameTime = function()
local v250 = math.floor(workspace.DistributedGameTime + 0.5)
v249:SetText(("%dh %02dm"):format(v250 // 3600, v250 // 60 % 60))
end
end
spawn(function()
while true do
UpdateGameTime()
wait(1)
end
end)
do
local v251 = t15.Info:AddLeftGroupbox("Mirage Island"):AddLabel("Status: ")
local s1 = ""
spawn(function()
pcall(function()
while true do
wait(1)
local status = game.Workspace._WorldOrigin.Locations:FindFirstChild("Mirage Island") ~= nil and "✅" or "❌"
if status ~= s1 then
v251:SetText("Status: " .. status)
s1 = status
end
end
end)
end)
end
do
local v254 = t15.Info:AddLeftGroupbox("Kitsune Island"):AddLabel("Status: ")
local s2 = ""
spawn(function()
while task.wait(1) do
local status = game:GetService("Workspace").Map:FindFirstChild("KitsuneIsland") and "✅" or "❌"
if status ~= s2 then
v254:SetText("Status: " .. status)
s2 = status
end
end
end)
end
do
local v257 = t15.Info:AddLeftGroupbox("Prehistoric Island"):AddLabel("Status: ")
local s3 = ""
task.spawn(function()
while task.wait(1) do
local status = game.Workspace._WorldOrigin.Locations:FindFirstChild("Prehistoric Island") and "✅" or "❌"
if status ~= s3 then
v257:SetText("Status: " .. status)
s3 = status
end
end
end)
end
do
local v260 = t15.Info:AddLeftGroupbox("Frozen Dimension"):AddLabel("Status: ")
local s4 = ""
spawn(function()
while wait(1) do
local status = game.Workspace._WorldOrigin.Locations:FindFirstChild("Frozen Dimension") and "✅" or "❌"
if status ~= s4 then
v260:SetText("Status: " .. status)
s4 = status
end
end
end)
end
do
local v263 = t15.Info:AddLeftGroupbox("Cake Prince Status"):AddLabel("")
spawn(function()
while wait(1) do
local response = game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("CakePrinceSpawner")
local s5 = "Cake Prince: ✅"
if string.len(response) >= 86 then
s5 = (string.match(response, "%d+") or "?") .. " mobs left"
end
v263:SetText(s5)
end
end)
end
do
local v266 = t15.Info:AddLeftGroupbox("Rip Indra"):AddLabel("Status: ")
local s6 = ""
spawn(function()
while wait(1) do
local RipIndraTrueForm = game:GetService("ReplicatedStorage"):FindFirstChild("rip_indra True Form")
RipIndraTrueForm = (RipIndraTrueForm or game:GetService("Workspace").Enemies:FindFirstChild("rip_indra")) and "✅"
RipIndraTrueForm = RipIndraTrueForm or "❌"
if RipIndraTrueForm ~= s6 then
v266:SetText("Status: " .. RipIndraTrueForm)
s6 = RipIndraTrueForm
end
end
end)
end
do
local v269 = t15.Info:AddLeftGroupbox("Dough King"):AddLabel("Status: ")
local s7 = ""
spawn(function()
while wait(1) do
local status = (game:GetService("ReplicatedStorage"):FindFirstChild("Dough King") or game:GetService("Workspace").Enemies:FindFirstChild("Dough King")) and "✅" or "❌"
if status ~= s7 then
v269:SetText("Status: " .. status)
s7 = status
end
end
end)
end
do
local v272 = t15.Info:AddLeftGroupbox("Full Moon"):AddLabel("")
task.spawn(function()
while task.wait(1) do
local MoonTextureId = Getmoon()
local s8 = "Moon: 0/5"
if MoonTextureId == "http://www.roblox.com/asset/?id=9709149431" then
s8 = "Moon: 5/5 (Full Moon) ✅"
elseif MoonTextureId == "http://www.roblox.com/asset/?id=9709149052" then
s8 = "Moon: 4/5"
elseif MoonTextureId == "http://www.roblox.com/asset/?id=9709143733" then
s8 = "Moon: 3/5"
elseif MoonTextureId == "http://www.roblox.com/asset/?id=9709150401" then
s8 = "Moon: 2/5"
elseif MoonTextureId == "http://www.roblox.com/asset/?id=9709149680" then
s8 = "Moon: 1/5"
end
v272:SetText(s8)
end
end)
end
do
local quick = {}
for _, flag in ipairs({ "Auto_Farm_Level", "Candy_Farm", "Auto_Krampus", "FF_Master", "Auto_Raid_+_Next_Island" }) do
quick[#quick + 1] = VoidRuntime.QuickToggle(flag)
end
VoidRuntime.FruitsHere = function()
local names = {}
for _, child in ipairs(workspace:GetChildren()) do
if child:IsA("Tool") and child.Name:find("Fruit") and child:FindFirstChild("Handle") then
names[#names + 1] = child.Name
end
end
return names
end
local fruitsHere = t15.Info:AddLeftGroupbox("Fruits Here"):AddLabel("-")
local v275 = t15.Info:AddLeftGroupbox("Legendary Sword"):AddLabel("Status: ")
task.spawn(function()
while task.wait(1) do
for _, update in ipairs(quick) do
pcall(update)
end
local names = VoidRuntime.FruitsHere()
fruitsHere:SetText("Fruits: " .. (#names > 0 and table.concat(names, ", ") or "none"))
end
end)
spawn(function()
while wait(1) do
local s9 = "Not Found"
if game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("LegendarySwordDealer", "1") then
s9 = "Shisui ✅"
elseif game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("LegendarySwordDealer", "2") then
s9 = "Wando ✅"
elseif game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("LegendarySwordDealer", "3") then
s9 = "Saddi ✅"
end
VoidRuntime.SwordHere = s9 ~= "Not Found" and s9:match("^%a+") or nil
v275:SetText(s9)
end
end)
end
local v277 = t15.Info:AddLeftGroupbox("Bone"):AddLabel("")
GRP_Main_Select_Weapon = t15.Main:AddLeftGroupbox("Select Weapon")
GRP_Main_Select_Weapon:AddSlider({
Flag = "Skill_Hold",
Text = "Hold Skills For (seconds)",
Min = 0.1,
Max = 3,
Default = 0.1,
Increment = 0.05,
Callback = function(seconds)
VoidRuntime.SkillHold = seconds
end
})
WeaponDropdown = GRP_Main_Select_Weapon:AddDropdown("Select_Weapon", {
Text = "Select Weapon",
Values = {
"Melee",
"Sword",
"Blox Fruit",
"Gun"
},
Default = "Melee",
Callback = function(p62)
_G.ChooseWP = p62
end
})
do
spawn(function()
while task.wait(0.5) do
pcall(function()
if _G.ChooseWP == "Melee" then
for _, child in pairs(plr.Backpack:GetChildren()) do
if child.ToolTip == "Melee" then
_G.SelectWeapon = child.Name
end
end
elseif _G.ChooseWP == "Sword" then
for _, child in pairs(plr.Backpack:GetChildren()) do
if child.ToolTip == "Sword" then
_G.SelectWeapon = child.Name
end
end
elseif _G.ChooseWP == "Gun" then
for _, child in pairs(plr.Backpack:GetChildren()) do
if child.ToolTip == "Gun" then
_G.SelectWeapon = child.Name
end
end
elseif _G.ChooseWP == "Blox Fruit" then
for _, child in pairs(plr.Backpack:GetChildren()) do
if child.ToolTip == "Blox Fruit" then
_G.SelectWeapon = child.Name
end
end
end
end)
end
end)
end
GRP_Main_Farming = t15.Main:AddLeftGroupbox("Farming")
FarmLevel = GRP_Main_Farming:AddToggle("Auto_Farm_Level", {
Text = "Auto Farm Level",
Default = false,
Callback = function(p63)
_G.Level = p63
if not p63 then
alreadyTeleported = false
teleporting = false
end
end
})
do
VoidQuestTitle = function()
local gui = game.Players.LocalPlayer:FindFirstChild("PlayerGui")
local win = gui and gui:FindFirstChild("HUDRoot")
win = win and win:FindFirstChild("Root")
win = win and win:FindFirstChild("HUD")
win = win and win:FindFirstChild("CoreSafeArea")
win = win and win:FindFirstChild("QuestWindow")
local title = win and win:FindFirstChild("Title_1")
if title and title:IsA("TextLabel") and title.Text ~= "" then
return title.Text
end
return nil
end
do
local Main = plr.PlayerGui:FindFirstChild("Main")
local old = Main and Main:FindFirstChild("Quest")
if old and old:GetAttribute("VoidQuestShim") then
old:Destroy()
old = nil
end
if Main and not old then
local function ghost(className, name, parent)
local inst = Instance.new(className)
inst.Name = name
inst.Size = UDim2.new(0, 0, 0, 0)
inst.BackgroundTransparency = 1
inst.Parent = parent
return inst
end
local Quest = ghost("Frame", "Quest", nil)
Quest:SetAttribute("VoidQuestShim", true)
Quest.Visible = false
local Container = ghost("Frame", "Container", Quest)
local QuestTitle = ghost("Frame", "QuestTitle", Container)
local Title = ghost("TextLabel", "Title", QuestTitle)
Title.Text = ""
Quest.Parent = Main
spawn(function()
while task.wait(0.25) and Quest.Parent do
local windowTitle = VoidQuestTitle()
Quest.Visible = windowTitle ~= nil
Title.Text = windowTitle or ""
end
pcall(function() Quest:Destroy() end)
end)
end
end
_G.CheckQuestVisible = function(p64)
local LocalPlayer = p64 or game.Players.LocalPlayer
local windowTitle = VoidQuestTitle()
if windowTitle then
return true, windowTitle
end
local Quest = LocalPlayer.PlayerGui:FindFirstChild("Main") and LocalPlayer.PlayerGui.Main:FindFirstChild("Quest")
local TrackedQuestFrame = LocalPlayer.PlayerGui:FindFirstChild("TrackedQuestFrame")
if Quest and Quest.Visible then
local s10 = ""
pcall(function()
s10 = Quest.Container.QuestTitle.Title.Text
end)
return true, s10
end
if TrackedQuestFrame then
if TrackedQuestFrame.Enabled then
local s11 = ""
pcall(function()
s11 = TrackedQuestFrame.Frame.header.textLabel.Text
end)
if s11 == "" then
pcall(function()
s11 = TrackedQuestFrame.Frame.header.textLabel.textLabel.Text
end)
end
return true, s11
end
end
return false, ""
end
local function v293()
if not plr.Character then
return false
end
local HumanoidRootPart = plr.Character:FindFirstChild("HumanoidRootPart")
if not HumanoidRootPart then
return false
end
if HumanoidRootPart.Position.Y < -1000 then
return true
end
local vector3 = Vector3.new(10533.28, 0, 9940.48)
return (Vector3.new(HumanoidRootPart.Position.X, 0, HumanoidRootPart.Position.Z) - vector3).Magnitude < 4500
end
local function v296(...)
local Main = game.Players.LocalPlayer.PlayerGui:FindFirstChild("Main")
if not Main then
return nil
end
local v298 = Main
for _, v1 in ipairs({ ... }) do
if v298 then
v298 = v298:FindFirstChild(v1)
continue
end
return nil
end
return v298
end
local function v301(...)
if select("#", ...) == 1 and select(1, ...) == "Quest" then
if VoidQuestTitle() then
return true
end
local TrackedQuestFrame = game.Players.LocalPlayer.PlayerGui:FindFirstChild("TrackedQuestFrame")
if TrackedQuestFrame then
local Frame = TrackedQuestFrame:FindFirstChild("Frame")
if Frame then
return TrackedQuestFrame.Enabled and Frame.Visible
end
end
end
local v304 = v296(...)
return v304 ~= nil and v304.Visible == true
end
local function v305()
local windowTitle = VoidQuestTitle()
if windowTitle then
return windowTitle
end
local TrackedQuestFrame = game.Players.LocalPlayer.PlayerGui:FindFirstChild("TrackedQuestFrame")
if TrackedQuestFrame then
local Frame = TrackedQuestFrame:FindFirstChild("Frame")
if Frame and Frame.Visible then
local header = Frame:FindFirstChild("header")
local textLabel = header and header:FindFirstChild("textLabel")
if textLabel and textLabel:IsA("TextLabel") then
return tostring(textLabel.Text)
end
end
end
local Quest = v296("Quest", "Container", "QuestTitle", "Title")
if Quest then
return tostring(Quest.Text)
end
return ""
end
local function v311(p65)
if not p65 then
return false
end
if not v301("Quest") then
return false
end
local v312 = v305()
if v312 == "" then
return false
end
return string.find(string.lower(v312), string.lower(p65), 1, true) ~= nil
end
local function v313(p66, p67, p68)
if v311(p68) then
return true
end
local CommF_ = game:GetService("ReplicatedStorage"):FindFirstChild("Remotes") and game:GetService("ReplicatedStorage").Remotes:FindFirstChild("CommF_")
if not CommF_ then
return false
end
local function v315()
return CommF_:InvokeServer("StartQuest", p66, p67)
end
local ok = pcall(v315)
if not ok then
return false
end
local v318 = os.clock() + 3
repeat
if v311(p68) then
return true
end
task.wait(0.25)
until v318 <= os.clock()
return v311(p68)
end
task.spawn(function()
(function()
while task.wait(_G.Level and Sec or 0.5) do
if _G.Level and not VoidRuntime.RaidBusy() then
local exitTo
repeat
pcall(function()
local Character = plr.Character or plr.CharacterAdded:Wait()
local HumanoidRootPart = Character:WaitForChild("HumanoidRootPart")
if not HumanoidRootPart then
return
end
local Value = plr.Data.Level.Value
local v323 = v293()
v301("Quest")
v305()
if World3 and Value >= 2600 and not v323 then
local submarine = CFrame.new(-16269.7041, 25.2288494, 1373.65955)
if not VoidRuntime.Nav.Goto(submarine, function() return _G.Level end) then
return
end
local worker = replicated.Modules.Net:FindFirstChild("RF/SubmarineWorkerSpeak")
worker:InvokeServer("AskKilledTikiBoss")
task.wait(0.5)
worker:InvokeServer("TravelToSubmergedIsland")
local deadline = os.clock() + 15
repeat
task.wait(0.5)
until v293() or not _G.Level or os.clock() > deadline
elseif v323 or Value < 2600 or not World3 then
local v329 = QuestNeta()
if not v329 or not v329[1] then
task.wait(1)
return
end
local Quest = v301("Quest")
if Quest then
Quest = v311(v329[5] or v329[1])
end
if v301("Quest") and not Quest then
replicated.Remotes.CommF_:InvokeServer("AbandonQuest")
task.wait(0.2)
return
end
if not Quest then
if not v313(v329[3], v329[2], v329[5] or v329[1]) and v329[6]
and VoidRuntime.Nav.Goto(v329[6], function() return _G.Level end) then
v313(v329[3], v329[2], v329[5] or v329[1])
end
return
end
local v332 = v329[1]
local mob = VoidHelpers.nearestMob(v332, workspace.Enemies)
if mob then
repeat
t9.Kill(mob, _G.Level)
task.wait(Sec)
until not _G.Level or VoidRuntime.RaidBusy() or not mob.Parent or not t9.Alive(mob)
or not mob:FindFirstChild("HumanoidRootPart") or not v301("Quest")
return
end
local parked = VoidHelpers.nearestMob(v332, replicated)
if parked then
_tp(parked.HumanoidRootPart.CFrame * CFrame.new(0, 20, 0))
else
VoidHelpers.patrolSpawns(v332)
end
end
end)
exitTo = nil
;(function()
while task.wait(_G.Level and Sec or 0.5) do
if _G.Level and not VoidRuntime.RaidBusy() then
exitTo = 1
break
end
end
end)()
until exitTo ~= 1
return
end
end
end)()
end)
end
ClosetMons = GRP_Main_Farming:AddToggle("Auto_Farm_Nearest", {
Text = "Auto Farm Nearest",
Default = false,
Callback = function(p69)
_G.AutoFarmNear = p69
end
})
spawn(function()
while task.wait(_G.AutoFarmNear and Sec or 0.5) do
if _G.AutoFarmNear then
pcall(t9.FarmStep, nil, function() return _G.AutoFarmNear end)
end
end
end)
FactoryRaids = GRP_Main_Farming:AddToggle("Auto_Factory_Raid", {
Text = "Auto Factory Raid",
Default = false,
Callback = function(p70)
_G.AutoFactory = p70
end
})
GRP_Main_Farming:AddToggle("Factory_Hop", {
Text = "Hop When There Is No Factory",
Default = false,
Callback = function(enabled)
_G.FactoryHop = enabled
end
})
task.spawn(function()
local missing = 0
while task.wait(1) do
missing = _G.AutoFactory and _G.FactoryHop and World2 and not GetConnectionEnemies("Core") and missing + 1 or 0
if missing >= 25 then
missing = 0
pcall(VoidRuntime.Hop)
end
end
end)
spawn(function()
(function()
while wait(_G.AutoFactory and Sec or 0.5) do
pcall(function()
if _G.AutoFactory and World2 then
local Core = GetConnectionEnemies("Core")
if Core then
(function()
while true do
wait()
EquipWeapon(_G.SelectWeapon)
_tp(CFrame.new(448.46756, 199.356781, -441.389252))
if Core.Humanoid.Health <= 0 then
break
elseif _G.AutoFactory == false then
break
end
end
end)()
else
_tp(CFrame.new(448.46756, 199.356781, -441.389252))
end
end
end)
end
end)()
end)
do
CastleRaids = GRP_Main_Farming:AddToggle("Auto_Pirate_Raid", {
Text = "Auto Pirate Raid",
Default = false,
Callback = function(p71)
_G.AutoRaidCastle = p71
end
})
end
do
spawn(function()
(function()
while wait(_G.AutoRaidCastle and Sec or 0.5) do
if _G.AutoRaidCastle then
pcall(function()
local cFrame = CFrame.new(-5496.17432, 313.768921, -2841.53027, 0.924894512, 7.37058015e-09, 0.380223751, 3.5881019e-08, 1, -1.06665446e-07, -0.380223751, 1.12297109e-07, 0.924894512)
if (CFrame.new(-5539.3115234375, 313.800537109375, -2972.372314453125).Position - Root.Position).Magnitude <= 500 then
for _, child in pairs(workspace.Enemies:GetChildren()) do
if child:FindFirstChild("HumanoidRootPart") and child:FindFirstChild("Humanoid") and child.Humanoid.Health > 0 and child.Name and (child.HumanoidRootPart.Position - Root.Position).Magnitude <= 2000 then
(function()
while true do
wait()
t9.Kill(child, _G.AutoRaidCastle)
if _G.AutoRaidCastle and child.Parent and not (child.Humanoid.Health <= 0) then
if not workspace.Enemies:FindFirstChild(child.Name) then
break
end
else
break
end
end
end)()
end
end
else
local t16 = {
"Galley Pirate",
"Galley Captain",
"Raider",
"Mercenary",
"Vampire",
"Zombie",
"Snow Trooper",
"Winter Warrior",
"Lab Subordinate",
"Horned Warrior",
"Magma Ninja",
"Lava Pirate",
"Ship Deckhand",
"Ship Engineer",
"Ship Steward",
"Ship Officer",
"Arctic Warrior",
"Snow Lurker",
"Sea Soldier",
"Water Fighter"
}
for i = 1, #t16 do
if replicated:FindFirstChild(t16[i]) then
for _, child in pairs(replicated:GetChildren()) do
if table.find(t16, child.Name) then
_tp(cFrame)
end
end
end
end
end
end)
end
end
end)()
end)
end
Ecto = GRP_Main_Farming:AddToggle("Auto_Farm_Ectoplasm", {
Text = "Auto Farm Ectoplasm",
Default = false,
Callback = function(p72)
_G.AutoEctoplasm = p72
end
})
spawn(function()
while wait(_G.AutoEctoplasm and Sec or 0.5) do
if _G.AutoEctoplasm then
pcall(t9.FarmStep, { "Ship Deckhand", "Ship Engineer", "Ship Steward", "Ship Officer" }, function()
return _G.AutoEctoplasm
end)
end
end
end)
GRP_Main_Chest = t15.Main:AddLeftGroupbox("Chest")
do
ChestTW = GRP_Main_Chest:AddToggle("Auto_Farm_Chest", {
Text = "Auto Farm Chest",
Default = false,
Callback = function(p73)
_G.AutoFarmChest = p73
end
})
end
spawn(function()
(function()
while wait(_G.AutoFarmChest and Sec or 0.5) do
if _G.AutoFarmChest then
pcall(function()
local CollectionService = game:GetService("CollectionService")
local LocalPlayer = game:GetService("Players").LocalPlayer
local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
if not Character then
return
end
local Position = Character:GetPivot().Position
local tagged = CollectionService:GetTagged("_ChestTagged")
local huge = math.huge
local v369
for i = 1, #tagged do
local v371 = tagged[i]
local Magnitude = (v371:GetPivot().Position - Position).Magnitude
if (not SelectedIsland or v371:IsDescendantOf(SelectedIsland)) and not v371:GetAttribute("IsDisabled") and Magnitude < huge then
huge = Magnitude
v369 = v371
end
end
if v369 then
_tp(v369:GetPivot())
end
end)
end
end
end)()
end)
do
ChestBP = GRP_Main_Chest:AddToggle("Auto_Chest_Bypass", {
Text = "Auto Chest Bypass",
Default = false,
Callback = function(p74)
_G.AutoChestBP = p74
if p74 then
local LocalPlayer = game:GetService("Players").LocalPlayer
local u374 = false
local t17 = {}
local u376 = true
local function v377()
if not LocalPlayer.Character then
LocalPlayer.CharacterAdded:Wait()
end
LocalPlayer.Character:WaitForChild("HumanoidRootPart")
return LocalPlayer.Character
end
local function v378()
if u376 then
u376 = false
for _, descendant in pairs(game:GetDescendants()) do
if descendant.Name:find("Chest") and descendant.ClassName == "Part" then
table.insert(t17, descendant)
end
end
end
local t18 = {}
for _, v1 in pairs(t17) do
if v1:FindFirstChild("TouchInterest") then
table.insert(t18, v1)
end
end
local LowerTorso = v377().LowerTorso
table.sort(t18, function(p75, p76)
return (LowerTorso.Position - p75.Position).Magnitude < (LowerTorso.Position - p76.Position).Magnitude
end)
return t18
end
local function v385()
if u374 then
return
end
u374 = true
task.spawn(function()
while _G.AutoChestBP do
if not LocalPlayer.Character or not LocalPlayer.Character.Parent then
break
end
local v386 = v378()
if #v386 > 0 then
_tp(v386[1].CFrame)
end
task.wait(0.1)
end
u374 = false
end)
end
LocalPlayer.CharacterAdded:Connect(function()
v377()
task.wait(0.5)
if _G.AutoChestBP then
v385()
end
end)
v385()
end
end
})
end
do
StopI = GRP_Main_Chest:AddToggle("Stop_Items", {
Text = "Stop Items",
Default = false,
Callback = function(p77)
_G.StopWhenChalice = p77
end
})
end
do
spawn(function()
(function()
while wait(_G.StopWhenChalice and 0.2 or 0.5) do
if _G.StopWhenChalice and (_G.AutoFarmChest or _G.AutoChestBP) then
local exitTo
repeat
pcall(function()
if GetBP("God's Chalice") or GetBP("Sweet Chalice") then
_G.AutoFarmChest = false
_G.AutoChestBP = false
elseif GetBP("Fist of Darkness") then
_G.AutoFarmChest = false
_G.AutoChestBP = false
return
end
end)
exitTo = nil
;(function()
while wait(_G.StopWhenChalice and 0.2 or 0.5) do
if _G.StopWhenChalice and (_G.AutoFarmChest or _G.AutoChestBP) then
exitTo = 1
break
end
end
end)()
until exitTo ~= 1
return
end
end
end)()
end)
end
GRP_Main_Collect_Berry = t15.Main:AddLeftGroupbox("Collect Berry")
GRP_Main_Collect_Berry:AddDropdown("Select_Berry", {
Text = "Select Berry (empty = all)",
Values = {
"Blue Icicle Berry",
"Green Toad Berry",
"Orange Berry",
"Pink Pig Berry",
"Purple Jelly Berry",
"Red Cherry Berry",
"White Cloud Berry",
"Yellow Star Berry"
},
Multi = true,
Default = {},
Callback = function(selected)
_G.SelectedBerries = selected
end
})
Berry = GRP_Main_Collect_Berry:AddToggle("Auto_Farm_Berry", {
Text = "Auto Farm Berry",
Default = false,
Callback = function(p78)
_G.AutoBerry = p78
end
})
BerryH = GRP_Main_Collect_Berry:AddToggle("Auto_Farm_Berry_+_Hop", {
Text = "Auto Farm Berry + Hop",
Default = false,
Callback = function(p79)
_G.AutoBerryH = p79
end
})
do
local function berryWanted(name)
local selected = _G.SelectedBerries
if type(selected) ~= "table" or next(selected) == nil then
return true
end
return selected[name] == true or table.find(selected, name) ~= nil
end
local function nearestBerry(root)
local best, bestDistance
for _, bush in ipairs(game:GetService("CollectionService"):GetTagged("BerryBush")) do
local model = bush.Parent
if model then
for key, name in pairs(bush:GetAttributes()) do
local place = model:GetAttribute(key)
if type(name) == "string" and typeof(place) == "CFrame" and berryWanted(name) then
local distance = (place.Position - root.Position).Magnitude
if not best or distance < bestDistance then
best, bestDistance = { model = model, key = key, cframe = place }, distance
end
end
end
end
end
return best, bestDistance
end
local tour, tourAt
GRP_Main_Collect_Berry:AddToggle("Berry_Every_Island", {
Text = "Search Every Island For Berries",
Default = false,
Callback = function(enabled)
_G.BerryTour, tour = enabled, nil
end
})
local function berryTour()
local root = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
if not root then
return true
end
if not tour then
tour, tourAt = {}, nil
for _, name in ipairs(Location or {}) do
local location = workspace._WorldOrigin.Locations:FindFirstChild(name)
if location and location.Position.Y < 3000 and location.Position.Y > -1000 and location.Position.X < 20000 then
table.insert(tour, Vector3.new(location.Position.X, math.max(location.Position.Y, 60), location.Position.Z))
end
end
end
local best, bestDistance
for index, position in ipairs(tour) do
local distance = (position - root.Position).Magnitude
if not best or distance < bestDistance then
best, bestDistance = index, distance
end
end
if not best then
tourAt = tourAt or os.clock()
if os.clock() - tourAt > 60 then
tour = nil
end
return not _G.AutoBerryH
end
VoidRuntime.Nav.Goto(CFrame.new(tour[best] + Vector3.new(0, 60, 0)), function()
local body = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
return (_G.AutoBerry or _G.AutoBerryH) and _G.BerryTour and body and not nearestBerry(body)
end, 240)
if (tour[best] - root.Position).Magnitude < 150 then
table.remove(tour, best)
task.wait(1.5)
end
return true
end
spawn(function()
local emptySince
while wait(Sec) do
if _G.AutoBerry or _G.AutoBerryH then
pcall(function()
local root = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
if not root then
return
end
local berry, distance = nearestBerry(root)
if berry then
emptySince = nil
if distance > 12 then
_tp(berry.cframe * CFrame.new(0, 3, 0))
else
replicated.Modules.Net["RF/ClaimBerry"]:InvokeServer(berry.model.Name, berry.key)
task.wait(0.4)
end
elseif _G.BerryTour and berryTour() then
emptySince = nil
elseif _G.AutoBerryH then
emptySince = emptySince or os.clock()
if os.clock() - emptySince > 8 then
VoidRuntime.Hop()
end
end
end)
else
emptySince = nil
end
end
end)
end
GRP_Main_Farm_Mob = t15.Main:AddLeftGroupbox("Farm Mob")
do
local function mobList()
local levels, names = {}, {}
local origin = workspace:WaitForChild("_WorldOrigin", 10)
local spawns = origin and origin:WaitForChild("EnemySpawns", 10)
for _, spawnPart in ipairs(spawns and spawns:GetChildren() or {}) do
local name = spawnPart.Name:match("^(.-)%s*%[") or spawnPart.Name
if not levels[name] then
levels[name] = tonumber(spawnPart.Name:match("%[Lv%. (%d+)%]")) or 0
names[#names + 1] = name
end
end
table.sort(names, function(a, b)
if levels[a] == levels[b] then
return a < b
end
return levels[a] < levels[b]
end)
return names
end
local mobs = mobList()
local SelectMobDropdown = GRP_Main_Farm_Mob:AddDropdown("Select_Mob", {
Text = "Select Mob",
Values = mobs,
Default = mobs[1],
Callback = function(name)
getgenv().SelectMob = name
end
})
task.spawn(function()
local known = #mobs
while task.wait(10) do
local list = mobList()
if #list ~= known then
known = #list
SelectMobDropdown:SetOptions(list, { KeepSelection = true })
end
end
end)
end
GRP_Main_Farm_Mob:AddToggle("Auto_Kill_Mob", {
Text = "Auto Kill Mob",
Default = false,
Callback = function(p83)
_G.AutoKillMob = p83
end
})
spawn(function()
while wait(_G.AutoKillMob and Sec or 0.5) do
if _G.AutoKillMob and type(getgenv().SelectMob) == "string" then
pcall(function()
local name = getgenv().SelectMob
t9.FarmStep({ name }, function()
return _G.AutoKillMob and getgenv().SelectMob == name
end)
end)
end
end
end)
GRP_Main_Farm_All_Island = t15.Main:AddLeftGroupbox("Farm All Island")
do
local t20 = {
Pirates = {
CFrame = CFrame.new(-2709.67944, 24.5206585, 2104.24585, -0.744724929, -3.97967455e-08, -0.667371571, 4.32403588e-08, 1, -1.07884304e-07, 0.667371571, -1.09201515e-07, -0.744724929),
Mobs = { "Bandit" }
},
Marine = {
CFrame = CFrame.new(-2709.67944, 24.5206585, 2104.24585, -0.744724929, -3.97967455e-08, -0.667371571, 4.32403588e-08, 1, -1.07884304e-07, 0.667371571, -1.09201515e-07, -0.744724929),
Mobs = { "Trainee" }
},
Jungle = {
CFrame = CFrame.new(-1600, 36, 150),
Mobs = {
"Monkey",
"Gorilla"
}
},
["Pirate Village"] = {
CFrame = CFrame.new(-1100, 4, 3850),
Mobs = {
"Pirate",
"Brute"
}
},
Desert = {
CFrame = CFrame.new(1090, 7, 4370),
Mobs = {
"Desert Bandit",
"Desert Officer"
}
},
["Frozen Village"] = {
CFrame = CFrame.new(1200, 28, -1500),
Mobs = {
"Snow Bandit",
"Snowman"
}
},
["Marine Fortress"] = {
CFrame = CFrame.new(-4500, 20, 4250),
Mobs = { "Chief Petty Officer" }
},
["Skylands Lower"] = {
CFrame = CFrame.new(-5000, 700, -2500),
Mobs = {
"Sky Bandit",
"Dark Master"
}
},
Prison = {
CFrame = CFrame.new(4875, 6, 735),
Mobs = {
"Prisoner",
"Dangerous Prisoner"
}
},
Colosseum = {
CFrame = CFrame.new(-1500, 60, -290),
Mobs = {
"Toga Warrior",
"Gladiator"
}
},
["Magma Village"] = {
CFrame = CFrame.new(-5200, 8, 8400),
Mobs = {
"Military Soldier",
"Military Spy"
}
},
["Underwater City"] = {
CFrame = CFrame.new(61160, 5, 1819),
Mobs = {
"Fishman Warrior",
"Fishman Commando"
}
},
["Skylands Upper"] = {
CFrame = CFrame.new(-7880, 5545, -380),
Mobs = {
"Shanda",
"Royal Squad",
"Royal Soldier"
}
}
}
local t21 = {
["Kingdom of Rose"] = {
CFrame = CFrame.new(-321, 73, 297),
Mobs = {
"Raider",
"Mercenary",
"Swan Pirate",
"Factory Staff"
}
},
["Green Zone"] = {
CFrame = CFrame.new(-2447, 73, -3211),
Mobs = {
"Marine Lieutenant",
"Marine Captain"
}
},
["Graveyard Island"] = {
CFrame = CFrame.new(-5684, 52, -754),
Mobs = {
"Zombie",
"Vampire"
}
},
["Snow Mountain"] = {
CFrame = CFrame.new(561, 401, -5306),
Mobs = {
"Snow Trooper",
"Winter Warrior"
}
},
["Hot and Cold (Cold)"] = {
CFrame = CFrame.new(-5795, 83, -4452),
Mobs = {
"Lab Subordinate",
"Horned Warrior"
}
},
["Hot and Cold (Hot)"] = {
CFrame = CFrame.new(-5084, 29, -4970),
Mobs = {
"Magma Ninja",
"Lava Pirate"
}
},
["Cursed Ship"] = {
CFrame = CFrame.new(902, 126, 33071),
Mobs = {
"Ship Deckhand",
"Ship Engineer",
"Ship Steward",
"Ship Officer"
}
},
["Ice Castle"] = {
CFrame = CFrame.new(6137, 294, -6747),
Mobs = {
"Arctic Warrior",
"Snow Lurker"
}
},
["Forgotten Island"] = {
CFrame = CFrame.new(-3043, 238, -10191),
Mobs = {
"Sea Soldier",
"Water Fighter"
}
}
}
local t22 = {
["Port Town"] = {
CFrame = CFrame.new(-290, 44, 5450),
Mobs = {
"Pirate Millionaire",
"Pistol Billionaire"
}
},
["Hydra Island"] = {
CFrame = CFrame.new(5228, 604, 345),
Mobs = {
"Dragon Crew Warrior",
"Dragon Crew Archer",
"Female Islander",
"Giant Islander",
"Training Dummy"
}
},
["Great Tree"] = {
CFrame = CFrame.new(2682, 1682, -7190),
Mobs = {
"Marine Commodore",
"Marine Rear Admiral"
}
},
["Floating Turtle"] = {
CFrame = CFrame.new(-12000, 331, -8500),
Mobs = {
"Forest Pirate",
"Mythological Pirate",
"Jungle Pirate",
"Musketeer Pirate",
"Fishman Raider",
"Fishman Captain"
}
},
["Haunted Castle"] = {
CFrame = CFrame.new(-9515, 142, 5536),
Mobs = {
"Reborn Skeleton",
"Living Zombie",
"Demonic Soul",
"Posessed Mummy"
}
},
["Sea of Treats"] = {
CFrame = CFrame.new(-1145, 13, -14450),
Mobs = {
"Peanut Scout",
"Peanut President",
"Ice Cream Commander",
"Cookie Crafter",
"Cake Guard",
"Baking Staff",
"Head Baker",
"Cocoa Warrior",
"Chocolate Bar Battler",
"Sweet Thief",
"Candy Rebel"
}
},
["Tiki Outpost"] = {
CFrame = CFrame.new(-16200, 90, -17300),
Mobs = {
"Isle Outlaw",
"Island Boy",
"Sun-kissed Warrior",
"Isle Champion"
}
},
["Submerged Island"] = {
CFrame = CFrame.new(-3200, -10, -10000),
Mobs = {
"Reef Bandit",
"Coral Pirate",
"Sea Chanter",
"Ocean Prophet",
"High Disciple",
"Grand Devotee"
}
}
}
VoidRuntime.Islands = {}
do
for _, tbl in ipairs({ t20, t21, t22 }) do
for name, data in pairs(tbl) do
VoidRuntime.Islands[name] = data
end
end
end
if World1 then
GRP_Main_Farm_All_Island:AddDropdown("Select_Island", {
Text = "Select Island",
Values = {
"Pirates",
"Marine",
"Jungle",
"Pirate Village",
"Desert",
"Frozen Village",
"Marine Fortress",
"Skylands Lower",
"Prison",
"Colosseum",
"Magma Village",
"Underwater City",
"Skylands Upper"
},
Default = 1,
Callback = function(p84)
_G.SelectIsland = p84
end
})
end
if World2 then
GRP_Main_Farm_All_Island:AddDropdown("Select_Island", {
Text = "Select Island",
Values = {
"Kingdom of Rose",
"Green Zone",
"Graveyard Island",
"Snow Mountain",
"Hot and Cold (Cold)",
"Hot and Cold (Hot)",
"Cursed Ship",
"Ice Castle",
"Forgotten Island"
},
Default = 1,
Callback = function(p85)
_G.SelectIsland = p85
end
})
end
if World3 then
GRP_Main_Farm_All_Island:AddDropdown("Select_Island", {
Text = "Select Island",
Values = {
"Port Town",
"Hydra Island",
"Great Tree",
"Floating Turtle",
"Haunted Castle",
"Sea of Treats",
"Tiki Outpost",
"Submerged Island"
},
Default = 1,
Callback = function(p86)
_G.SelectIsland = p86
end
})
end
local v414
if World1 then
v414 = t20
elseif World2 then
v414 = t21
elseif World3 then
v414 = t22
end
GRP_Main_Farm_All_Island:AddToggle("Auto_Farm_All_Island", {
Text = "Auto Farm All Island",
Default = false,
Callback = function(p87)
_G.AutoFarmIsland = p87
end
})
task.spawn(function()
while task.wait(Sec) do
local island = _G.AutoFarmIsland and v414 and v414[_G.SelectIsland]
if island then
pcall(t9.FarmStep, island.Mobs, function()
return _G.AutoFarmIsland and v414[_G.SelectIsland] == island
end)
end
end
end)
end
GRP_Main_Farm_Elite_Hunter = t15.Main:AddLeftGroupbox("Farm Elite Hunter")
do
local v423 = GRP_Main_Farm_Elite_Hunter:AddLabel("Elite Progress : 0")
spawn(function()
(function()
while wait(10) do
pcall(function()
v423:SetText("Elite Progress : " .. replicated.Remotes.CommF_:InvokeServer("EliteHunter", "Progress"))
end)
end
end)()
end)
end
do
local v424 = GRP_Main_Farm_Elite_Hunter:AddLabel("Status: Not Found")
spawn(function()
local s12 = ""
while wait(1) do
local v426 = (game:GetService("ReplicatedStorage"):FindFirstChild("Diablo") or game:GetService("ReplicatedStorage"):FindFirstChild("Deandre") or game:GetService("ReplicatedStorage"):FindFirstChild("Urban") or game:GetService("Workspace").Enemies:FindFirstChild("Diablo") or game:GetService("Workspace").Enemies:FindFirstChild("Deandre") or game:GetService("Workspace").Enemies:FindFirstChild("Urban")) and "✅" or "❌"
local response = game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("EliteHunter", "Progress")
if v426 ~= s12 then
v424:SetText("Status: " .. v426 .. " | Killed: " .. tostring(response or 0))
s12 = v426
end
end
end)
end
do
EliteQ = GRP_Main_Farm_Elite_Hunter:AddToggle("Auto_Farm_Elite", {
Text = "Auto Farm Elite",
Default = false,
Callback = function(p88)
_G.FarmEliteHunt = p88
end
})
end
VoidRuntime.Elite = {}
VoidRuntime.Elite.Names = { "Diablo", "Urban", "Deandre" }
VoidRuntime.Elite.Live = function(only)
local en = workspace:FindFirstChild("Enemies")
if not en then return nil end
for _, name in ipairs(only and { only } or VoidRuntime.Elite.Names) do
local m = en:FindFirstChild(name)
if m and m.Parent == en then
local h = m:FindFirstChildOfClass("Humanoid")
if h and h.Health > 0 and m:FindFirstChild("HumanoidRootPart") then return m end
end
end
return nil
end
VoidRuntime.Elite.Seek = function(only, flagKey, waitSec)
local m = VoidRuntime.Elite.Live(only)
if m then return m end
for _, name in ipairs(only and { only } or VoidRuntime.Elite.Names) do
local t = replicated:FindFirstChild(name)
if t and t:FindFirstChild("HumanoidRootPart") then
pcall(function() _tp(t.HumanoidRootPart.CFrame * CFrame.new(0, 30, 0)) end)
break
end
end
local deadline = os.clock() + (waitSec or 20)
while os.clock() < deadline and VoidRuntime.Active do
if flagKey and not _G[flagKey] then return nil end
m = VoidRuntime.Elite.Live(only)
if m then return m end
task.wait(0.5)
end
return nil
end
local function voidEliteHuntRun(flagKey)
local function findElite()
return VoidRuntime.Elite.Live()
end
local elite = findElite()
if not elite then
local ok, response = pcall(function()
return replicated.Remotes.CommF_:InvokeServer("EliteHunter")
end)
if not ok or response == nil
or (type(response) == "string" and string.find(response, "Cooldown")) then
getgenv().OnFarm = false
return false
end
local place = type(response) == "string" and response:match("last seen near (.-)%.?$")
if place and VoidRuntime.Islands then
local island = VoidRuntime.Islands[place]
if not island then
for key, data in pairs(VoidRuntime.Islands) do
if key == place or string.find(place, key, 1, true)
or string.find(key, place, 1, true) then
island = data
break
end
end
end
if island and island.CFrame and plr.Character then
_tp(island.CFrame * CFrame.new(0, 30, 0))
end
end
local deadline = os.clock() + 25
while os.clock() < deadline do
if not _G[flagKey] then return false end
elite = findElite()
if elite then break end
task.wait(0.5)
end
end
if not elite then return false end
_tp(elite.HumanoidRootPart.CFrame * CFrame.new(0, 30, 0))
local savedSeriality = _G.Seriality
_G.Seriality = true
while _G[flagKey] do
pcall(function() t9.Kill(elite, true) end)
local h = elite:FindFirstChildOfClass("Humanoid")
if not elite.Parent or not h or h.Health <= 0 then break end
task.wait()
end
_G.Seriality = savedSeriality
getgenv().OnFarm = false
return true
end
do
spawn(function()
while wait(1) do
pcall(function()
if _G.FarmEliteHunt then
local Quest = plr.PlayerGui.Main.Quest
local Text = Quest.Container.QuestTitle.Title.Text
if Quest.Visible then
local v430
local v431, v432, v433 = pairs({
"Diablo",
"Urban",
"Deandre"
})
local v434 = geniter(v431, v432, v433)
;(function()
while true do
local v435 = table.pack(v434())
if not v435[1] then
break
end
local v436 = v435[3]
if string.find(Text, v436) then
v430 = v436
break
end
end
end)()
if v430 then
local v437
local v438, v439, v440 = pairs(replicated:GetChildren())
local v441 = geniter(v438, v439, v440)
;(function()
while true do
local v442 = table.pack(v441())
if not v442[1] then
break
end
local v443 = v442[3]
if v443.Name == v430 and v443:FindFirstChild("HumanoidRootPart") then
v437 = v443
break
end
end
end)()
local v444, v445, v446 = pairs(Enemies:GetChildren())
for _, v1 in v444, v445, v446 do
if v1.Name == v430 and t9.Alive(v1) then
v437 = v1
break
end
end
if v437 and v437:FindFirstChild("HumanoidRootPart") then
_tp(v437.HumanoidRootPart.CFrame * CFrame.new(0, 30, 0))
;(function()
while true do
wait()
t9.Kill(v437, _G.FarmEliteHunt)
if _G.FarmEliteHunt then
if not v437.Parent or v437.Humanoid.Health <= 0 or not Quest.Visible then
break
end
else
break
end
end
end)()
getgenv().OnFarm = false
else
wait(5)
end
else
replicated.Remotes.CommF_:InvokeServer("AbandonQuest")
end
else
if not voidEliteHuntRun("FarmEliteHunt") then
wait(5)
end
task.wait(1)
end
end
end)
end
end)
end
do
EliteH = GRP_Main_Farm_Elite_Hunter:AddToggle("Auto_Farm_Elite_+_Hop", {
Text = "Auto Farm Elite + Hop",
Default = false,
Callback = function(p89)
_G.FarmEliteH = p89
end
})
end
do
local v450 = VoidRuntime.Hop
spawn(function()
if task.wait(1) then
(function()
repeat
pcall(function()
if _G.FarmEliteH then
local Quest = plr.PlayerGui.Main.Quest
local Text = Quest.Container.QuestTitle.Title.Text
if Quest.Visible then
local v462
local v463, v464, v465 = pairs({
"Diablo",
"Urban",
"Deandre"
})
local v466 = geniter(v463, v464, v465)
;(function()
while true do
local v467 = table.pack(v466())
if not v467[1] then
break
end
local v468 = v467[3]
if string.find(Text, v468) then
v462 = v468
break
end
end
end)()
if v462 then
local v469 = VoidRuntime.Elite.Seek(v462, "FarmEliteH", 20)
if v469 and v469:FindFirstChild("HumanoidRootPart") then
_tp(v469.HumanoidRootPart.CFrame * CFrame.new(0, 30, 0))
;(function()
while true do
wait()
t9.Kill(v469, _G.FarmEliteH)
if _G.FarmEliteH then
if not v469.Parent or v469.Humanoid.Health <= 0 or not Quest.Visible then
break
end
else
break
end
end
end)()
else
task.wait(5)
v450()
end
else
replicated.Remotes.CommF_:InvokeServer("AbandonQuest")
task.wait(1)
v450()
end
else
if not voidEliteHuntRun("FarmEliteH") then
wait(5)
if _G.FarmEliteH and not plr.PlayerGui.Main.Quest.Visible
and not VoidRuntime.Elite.Live() then
v450()
wait(12)
end
end
task.wait(1)
end
end
end)
until not task.wait(_G.FarmEliteH and 1 or 0.5)
end)()
end
end)
end
GRP_Main_Farm_Rip_Indra = t15.Main:AddLeftGroupbox("Farm Rip Indra")
GRP_Main_Farm_Rip_Indra:AddToggle("Auto_Attack_Rip_Indra", {
Text = "Auto Attack Rip Indra",
Default = false,
Callback = function(p90)
_G.AutoRipIngay = p90
end
})
do
spawn(function()
(function()
while wait(_G.AutoRipIngay and Sec or 0.5) do
pcall(function()
if _G.AutoRipIngay then
local ripIndra = GetConnectionEnemies("rip_indra")
if GetWP("Dark Dagger") and (GetIn("Valkyrie") or not ripIndra) then
replicated.Remotes.CommF_:InvokeServer("requestEntrance", Vector3.new(-5097.93164, 316.447021, -3142.66602, -0.405007899, -4.31682743e-08, 0.914313197, -1.90943332e-08, 1, 3.8755779e-08, -0.914313197, -1.76180437e-09, -0.405007899))
wait(0.1)
_tp(CFrame.new(-5344.822265625, 423.98541259766, -2725.0930175781))
else
(function()
while true do
wait()
t9.Kill(ripIndra, _G.AutoRipIngay)
if _G.AutoRipIngay then
if not ripIndra or not ripIndra.Parent or ripIndra.Humanoid.Health <= 0 then
break
end
else
break
end
end
end)()
end
end
end)
end
end)()
end)
end
GRP_Main_Farm_Rip_Indra:AddToggle("Auto_Unlocked_Haki", {
Text = "Auto Unlocked Haki",
Default = false,
Callback = function(p91)
_G.AutoUnHaki = p91
end
})
do
local AURA_OF_BUTTON = {
["Really red"] = "Pure Red",
Oyster = "Snow White",
["Hot pink"] = "Winter Sky"
}
local function wearAura(name)
local id = require(replicated.Economy.ItemId).getId(name, "Skin"):unwrap()
replicated.Modules.Net["RF/ModificationFunction"]:InvokeServer({ Type = "SetEquip", ItemId = id, IsEquipped = true })
end
spawn(function()
while task.wait(0.5) do
if _G.AutoUnHaki then
pcall(function()
local summoner = workspace.Map["Boat Castle"]:FindFirstChild("Summoner")
local circle = summoner and summoner:FindFirstChild("Circle")
for _, button in ipairs(circle and circle:GetChildren() or {}) do
local lamp = button.Name == "Part" and button:FindFirstChild("Part")
local aura = lamp and AURA_OF_BUTTON[tostring(button.BrickColor)]
if aura and tostring(lamp.BrickColor) ~= "Lime green" then
wearAura(aura)
local deadline = os.clock() + 30
while _G.AutoUnHaki and tostring(lamp.BrickColor) ~= "Lime green" and os.clock() < deadline do
_tp(button.CFrame)
task.wait(0.2)
end
end
end
end)
end
end
end)
end
GRP_Main_Farming_Cake = t15.Main:AddLeftGroupbox("Farming Cake")
do
local v495 = GRP_Main_Farming_Cake:AddLabel("")
spawn(function()
(function()
while task.wait(5) do
pcall(function()
local v496 = string.match(replicated.Remotes.CommF_:InvokeServer("CakePrinceSpawner"), "%d+")
if v496 then
v495:SetText("Killed : " .. (500 - tonumber(v496) or 0))
end
end)
end
end)()
end)
end
Cake = GRP_Main_Farming_Cake:AddToggle("Auto_Farm_Cake_Prince", {
Text = "Auto Farm Cake Prince",
Default = false,
Callback = function(p95)
_G.Auto_Cake_Prince = p95
end
})
do
spawn(function()
(function()
while task.wait(_G.Auto_Cake_Prince and 0 or 0.5) do
if _G.Auto_Cake_Prince and not _G.AutoRaidCastle then
local exitTo
repeat
pcall(function()
local LocalPlayer = game.Players.LocalPlayer
local HumanoidRootPart = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
local CakeLoaf = workspace.Map:FindFirstChild("CakeLoaf")
local BigMirror = CakeLoaf and CakeLoaf:FindFirstChild("BigMirror")
if not HumanoidRootPart then
return
end
if _G.AcceptQuestC then
VoidHelpers.takeQuest({
{ "CakeQuest1", 1 },
{ "CakeQuest1", 2 },
{ "CakeQuest2", 1 },
{ "CakeQuest2", 2 }
})
end
if not CakeLoaf then
_tp(CFrame.new(-2077, 252, -12373))
task.wait(2)
return
end
if BigMirror and (BigMirror.Other.Transparency == 0 or workspace.Enemies:FindFirstChild("Cake Prince")) then
local v505 = GetConnectionEnemies("Cake Prince")
if v505 then
(function()
while true do
task.wait()
t9.Kill2(v505, _G.Auto_Cake_Prince)
if _G.Auto_Cake_Prince then
if not v505.Parent or v505.Humanoid.Health <= 0 then
break
end
else
break
end
end
end)()
else
_tp(CFrame.new(-2151.82, 149.32, -12404.91))
end
else
t9.FarmStep({
"Cookie Crafter",
"Cake Guard",
"Baking Staff",
"Head Baker"
}, function()
return _G.Auto_Cake_Prince and not (BigMirror and BigMirror.Other.Transparency == 0)
end)
end
end)
exitTo = nil
;(function()
while task.wait(_G.Auto_Cake_Prince and 0 or 0.5) do
if _G.Auto_Cake_Prince and not _G.AutoRaidCastle then
exitTo = 1
break
end
end
end)()
until exitTo ~= 1
return
end
end
end)()
end)
end
do
CakeQ = GRP_Main_Farming_Cake:AddToggle("Accept_Quests_Cake", {
Text = "Accept Quests",
Default = false,
Callback = function(p96)
_G.AcceptQuestC = p96
end
})
end
do
CakeSM = GRP_Main_Farming_Cake:AddToggle("Auto_Summon_Cake_Prince", {
Text = "Auto Summon Cake Prince",
Default = false,
Callback = function(p97)
_G.AutoSpawnCP = p97
end
})
end
spawn(function()
while task.wait(2) do
if _G.AutoSpawnCP then
pcall(function()
local CommF_ = game.ReplicatedStorage.Remotes.CommF_
local BigMirror = workspace.Map.CakeLoaf:FindFirstChild("BigMirror")
if not BigMirror then
return
end
if workspace.Enemies:FindFirstChild("Cake Prince") then
return
end
if BigMirror.Other.Transparency == 0 then
return
end
CommF_:InvokeServer("CakePrinceSpawner", true)
end)
end
end
end)
GRP_Main_Farming_Cake:AddToggle("Auto_Dough_King_[Fully]", {
Text = "Auto Dough King [Fully]",
Default = false,
Callback = function(p98)
_G.AutoDoughKing = p98
end
})
do
spawn(function()
(function()
while wait(_G.AutoDoughKing and 0 or 0.5) do
if _G.AutoDoughKing then
local exitTo
repeat
pcall(function()
if workspace.Map.CakeLoaf:FindFirstChild("RedDoor") then
if workspace.Map.CakeLoaf:FindFirstChild("RedDoor") then
if GetBP("Red Key") then
(function()
while true do
task.wait()
_tp(CFrame.new(-2681.97998, 64.3921585, -12853.7363, 0.149007782, -1.87902192e-08, 0.98883605, 3.60619588e-08, 1, 1.35681812e-08, -0.98883605, 3.36376011e-08, 0.149007782))
if _G.AutoDoughKing then
if (plr.Character.HumanoidRootPart.Position - Vector3.new(-2681.97998, 64.3921585, -12853.7363)).Magnitude <= 5 then
break
end
else
break
end
end
end)()
EquipWeapon("Red Key")
end
elseif GetConnectionEnemies("Dough King") then
local v510 = GetConnectionEnemies("Dough King")
if v510 then
(function()
while true do
task.wait()
t9.Kill(v510, _G.AutoDoughKing)
if _G.AutoDoughKing then
if not v510.Parent or v510.Humanoid.Health <= 0 then
break
end
else
break
end
end
end)()
else
t9.FarmStep(t5, function() return false end)
end
end
elseif GetBP("Red Key") then
replicated.Remotes.CommF_:InvokeServer("CakeScientist", "Check")
replicated.Remotes.CommF_:InvokeServer("RaidsNpc", "Check")
end
if GetBP("Sweet Chalice") then
replicated.Remotes.CommF_:InvokeServer("CakePrinceSpawner", true)
_G.AutoAttackDoughKing = true
else
_G.AutoAttackDoughKing = false
end
if GetBP("God's Chalice") and GetM("Conjured Cocoa") >= 10 then
replicated.Remotes.CommF_:InvokeServer("SweetChaliceNpc")
end
local ok = not plr.Backpack:FindFirstChild("God's Chalice")
if not ok then
ok = not not plr.Character:FindFirstChild("God's Chalice")
end
if ok then
_G.FarmEliteHunt = true
else
_G.FarmEliteHunt = false
end
if GetM("Conjured Cocoa") <= 10 then
local v512 = GetConnectionEnemies({
"Cocoa Warrior",
"Chocolate Bar Battler"
})
if v512 then
(function()
while true do
task.wait()
t9.Kill(v512, _G.AutoDoughKing)
if _G.AutoDoughKing == false then
break
elseif not v512.Parent or v512.Humanoid.Health <= 0 then
break
end
end
end)()
else
_tp(CFrame.new(402.71890258789062, 81.060501098632812, -12259.54296875))
end
end
end)
exitTo = nil
;(function()
while wait(_G.AutoDoughKing and 0 or 0.5) do
if _G.AutoDoughKing then
exitTo = 1
break
end
end
end)()
until exitTo ~= 1
return
end
end
end)()
end)
end
GRP_Main_Farming_Cake:AddToggle("Auto_Farm_Dough_King", {
Text = "Auto Farm Dough King",
Default = false,
Callback = function(p99)
_G.AutoAttackDoughKing = p99
end
})
spawn(function()
(function()
while wait(_G.AutoAttackDoughKing and 0 or 0.5) do
if _G.AutoAttackDoughKing then
local exitTo
repeat
pcall(function()
local v514 = GetConnectionEnemies("Dough King")
if v514 then
(function()
while true do
task.wait()
t9.Kill(v514, _G.AutoAttackDoughKing)
if _G.AutoAttackDoughKing then
if not v514.Parent or v514.Humanoid.Health <= 0 then
break
end
else
break
end
end
end)()
else
_tp(CFrame.new(-1943.6765, 251.5095, -12337.8809))
end
end)
exitTo = nil
;(function()
while wait(_G.AutoAttackDoughKing and 0 or 0.5) do
if _G.AutoAttackDoughKing then
exitTo = 1
break
end
end
end)()
until exitTo ~= 1
return
end
end
end)()
end)
do
GRP_Main_Farming_Cake:AddToggle("Auto_Farm_Dough_King_+_Hop", {
Text = "Auto Farm Dough King + Hop",
Default = false,
Callback = function(p100)
_G.AutoHop_Dough = p100
end
})
end
do
local v515 = VoidRuntime.Hop
spawn(function()
(function()
while task.wait(_G.AutoHop_Dough and 0 or 0.5) do
if _G.AutoHop_Dough then
local exitTo
repeat
pcall(function()
local v522 = GetConnectionEnemies("Dough King")
if v522 then
(function()
while true do
task.wait()
t9.Kill(v522, _G.AutoHop_Dough)
if _G.AutoHop_Dough then
if not v522.Parent or v522.Humanoid.Health <= 0 then
break
end
else
break
end
end
end)()
else
_tp(CFrame.new(-1943.6765, 251.5095, -12337.8809))
task.wait(2)
if not GetConnectionEnemies("Dough King") and _G.AutoHop_Dough then
v515()
end
end
end)
exitTo = nil
;(function()
while task.wait(_G.AutoHop_Dough and 0 or 0.5) do
if _G.AutoHop_Dough then
exitTo = 1
break
end
end
end)()
until exitTo ~= 1
return
end
end
end)()
end)
end
GRP_Main_Farming_Bone = t15.Main:AddLeftGroupbox("Farming Bone")
do
local v523 = GRP_Main_Farming_Bone:AddLabel("")
spawn(function()
while task.wait(5) do
local response = game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("Bones", "Check") or 0
v523:SetText("You Have: " .. tostring(response) .. " Bones")
v277:SetText("You Have: " .. tostring(response) .. " Bones")
end
end)
end
do
GRP_Main_Farming_Bone:AddToggle("Auto_Farm_Bone", {
Text = "Auto Farm Bone",
Default = false,
Callback = function(p101)
_G.AutoFarm_Bone = p101
end
})
end
do
spawn(function()
local BONE_MOBS = {
"Reborn Skeleton",
"Living Zombie",
"Demonic Soul",
"Possessed Mummy"
}
local BONE_QUESTS = {
{ "HauntedQuest1", 1 },
{ "HauntedQuest1", 2 },
{ "HauntedQuest2", 1 },
{ "HauntedQuest2", 2 }
}
while task.wait(_G.AutoFarm_Bone and Sec or 0.5) do
if _G.AutoFarm_Bone then
pcall(function()
if _G.AcceptQuestB then
VoidHelpers.takeQuest(BONE_QUESTS)
end
t9.FarmStep(BONE_MOBS, function() return _G.AutoFarm_Bone end)
end)
end
end
end)
end
do
BoneQ = GRP_Main_Farming_Bone:AddToggle("Accept_Quests_Bone", {
Text = "Accept Quests",
Default = false,
Callback = function(p102)
_G.AcceptQuestB = p102
end
})
end
GRP_Main_Farming_Bone:AddToggle("Auto_Soul_Reaper", {
Text = "Auto Soul Reaper",
Default = false,
Callback = function(p103)
_G.AutoHytHallow = p103
end
})
spawn(function()
(function()
while wait(_G.AutoHytHallow and Sec or 0.5) do
if _G.AutoHytHallow then
pcall(function()
local v533 = GetConnectionEnemies("Soul Reaper")
if v533 then
(function()
while true do
task.wait()
t9.Kill(v533, _G.AutoHytHallow)
if v533.Humanoid.Health <= 0 then
break
elseif _G.AutoHytHallow == false then
break
end
end
end)()
elseif GetBP("Hallow Essence") then
(function()
while true do
wait(0.1)
_tp(CFrame.new(-8932.322265625, 146.83154296875, 6062.55078125))
if _G.AutoHytHallow == false then
break
elseif plr:DistanceFromCharacter(Vector3.new(-8932.3, 146.8, 6062.6)) < 6 then
break
end
end
end)()
EquipWeapon("Hallow Essence")
else
(function()
while true do
local bones, _, triesLeft = replicated.Remotes.CommF_:InvokeServer("Bones", "Check")
if (tonumber(bones) or 0) >= 50 and (tonumber(triesLeft) or 1) > 0 then
replicated.Remotes.CommF_:InvokeServer("Bones", "Buy", 1, 1)
task.wait(1)
else
local untilTime = os.clock() + 20
repeat
t9.FarmStep({ "Reborn Skeleton", "Living Zombie", "Demonic Soul", "Posessed Mummy" }, function()
return _G.AutoHytHallow and os.clock() < untilTime
end)
task.wait(Sec)
until not _G.AutoHytHallow or os.clock() > untilTime
end
if _G.AutoHytHallow == false then
break
elseif GetBP("Hallow Essence") then
break
end
end
end)()
end
end)
end
end
end)()
end)
RanBone = GRP_Main_Farming_Bone:AddToggle("Auto_Random_Bones", {
Text = "Auto Random Bones",
Default = false,
Callback = function(p104)
_G.Auto_Random_Bone = p104
end
})
spawn(function()
if wait(Sec) then
(function()
repeat
pcall(function()
if _G.Auto_Random_Bone then
(function()
repeat
task.wait(1)
replicated.Remotes.CommF_:InvokeServer("Bones", "Buy", 1, 1)
until not _G.Auto_Random_Bone
end)()
end
end)
until not wait(_G.Auto_Random_Bone and Sec or 0.5)
end)()
end
end)
do
Lucky = GRP_Main_Farming_Bone:AddToggle("Auto_Try_Luck_Gravestone", {
Text = "Auto Try Luck Gravestone",
Default = false,
Callback = function(p105)
_G.TryLucky = p105
end
})
end
do
spawn(function()
(function()
while wait(_G.TryLucky and Sec or 0.5) do
if _G.TryLucky then
local cFrame = CFrame.new(-8761.3154296875, 164.85829162598, 6161.1567382813)
if plr:DistanceFromCharacter(cFrame.Position) >= 6 then
_tp(CFrame.new(-8761.3154296875, 164.85829162598, 6161.1567382813))
elseif plr:DistanceFromCharacter(cFrame.Position) < 6 then
replicated.Remotes.CommF_:InvokeServer("gravestoneEvent", 1)
end
end
end
end)()
end)
end
do
Pray = GRP_Main_Farming_Bone:AddToggle("Auto_Pray_Gravestone", {
Text = "Auto Pray Gravestone",
Default = false,
Callback = function(p106)
_G.Praying = p106
end
})
end
do
spawn(function()
(function()
while wait(_G.Praying and Sec or 0.5) do
if _G.Praying then
local cFrame = CFrame.new(-8761.3154296875, 164.85829162598, 6161.1567382813)
if plr:DistanceFromCharacter(cFrame.Position) >= 6 then
local exitTo
repeat
_tp(CFrame.new(-8761.3154296875, 164.85829162598, 6161.1567382813))
exitTo = nil
;(function()
while wait(_G.Praying and Sec or 0.5) do
if _G.Praying then
local cFrame2 = CFrame.new(-8761.3154296875, 164.85829162598, 6161.1567382813)
if plr:DistanceFromCharacter(cFrame2.Position) >= 6 then
exitTo = 1
break
elseif plr:DistanceFromCharacter(cFrame2.Position) < 6 then
replicated.Remotes.CommF_:InvokeServer("gravestoneEvent", 2)
end
end
end
end)()
until exitTo ~= 1
return
elseif plr:DistanceFromCharacter(cFrame.Position) < 6 then
replicated.Remotes.CommF_:InvokeServer("gravestoneEvent", 2)
end
end
end
end)()
end)
end
GRP_Main_Tyrant_of_the_Skies = t15.Main:AddLeftGroupbox("Tyrant of the Skies")
do
local v538 = GRP_Main_Tyrant_of_the_Skies:AddLabel("Tyrant of the Skies: ")
spawn(function()
pcall(function()
while wait(1) do
if workspace.Enemies:FindFirstChild("Tyrant of the Skies") then
v538:SetText("Tyrant of the Skies: ✅")
else
v538:SetText("Tyrant of the Skies: ❌")
end
end
end)
end)
end
do
local v539 = GRP_Main_Tyrant_of_the_Skies:AddLabel("Eyes: 0/4")
Check_Eye = function()
local outpost = workspace.Map:FindFirstChild("TikiOutpost")
local IslandModel = outpost and outpost:FindFirstChild("IslandModel")
if not IslandModel then
return 0, false
end
local n4 = 0
for index = 1, 4 do
local v1 = IslandModel:FindFirstChild("Eye" .. index, true)
if v1 and v1:IsA("BasePart") and v1.Transparency ~= 1 then
n4 += 1
end
end
return n4, n4 == 4
end
task.spawn(function()
local v544 = false
while task.wait(1) do
local ok, v545, v546 = pcall(Check_Eye)
v545, v546 = ok and v545 or 0, ok and v546
v539:SetText("Eyes: " .. v545 .. "/4")
if v546 and not v544 then
v544 = true
elseif not v546 then
v544 = false
end
end
end)
end
do
FarmTyrant = GRP_Main_Tyrant_of_the_Skies:AddToggle("Auto_Farm_Boss_TOTS", {
Text = "Auto Farm Boss TOTS",
Default = false,
Callback = function(p107)
_G.FarmTyrant = p107
end
})
end
do
spawn(function()
local TIKI_MOBS = { "Serpent Hunter", "Skull Slayer", "Isle Champion", "Sun-kissed Warrior" }
while task.wait(_G.FarmTyrant and Sec or 0.5) do
if _G.FarmTyrant then
pcall(function()
local boss = VoidHelpers.nearestMob("Tyrant of the Skies", workspace.Enemies)
or VoidHelpers.nearestMob("Tyrant of the Skies", replicated)
t9.FarmStep(boss and "Tyrant of the Skies" or TIKI_MOBS, function() return _G.FarmTyrant end)
end)
end
end
end)
end
FarmPhaBinh = GRP_Main_Tyrant_of_the_Skies:AddToggle("Auto_Summon_Boss", {
Text = "Auto Summon Tyrant",
Default = false,
Callback = function(p108)
_G.FarmPhaBinh = p108
end
})
do
local KNOWN_URNS = {
Vector3.new(-16332, 158, 1440), Vector3.new(-16289, 158, 1470), Vector3.new(-16245, 158, 1463), Vector3.new(-16212, 158, 1466),
Vector3.new(-16212, 158, 1322), Vector3.new(-16261, 155, 1324), Vector3.new(-16297, 159, 1317), Vector3.new(-16335, 159, 1325)
}
local function urnSpots()
local outpost = workspace.Map:FindFirstChild("TikiOutpost")
local arena = outpost and outpost:FindFirstChild("EagleBossArena", true)
local spots = {}
for _, part in ipairs(arena and arena:GetDescendants() or {}) do
if part:IsA("BasePart") and part.Name:lower():find("urn", 1, true) then
local known = false
for _, spot in ipairs(spots) do
known = known or (spot - part.Position).Magnitude < 18
end
if not known then
table.insert(spots, part.Position)
end
end
end
return #spots >= 4 and spots or KNOWN_URNS
end
local function boss()
return VoidHelpers.nearestMob("Tyrant of the Skies", workspace.Enemies) or VoidHelpers.nearestMob("Tyrant of the Skies", replicated)
end
local function isOn()
return _G.FarmPhaBinh and VoidRuntime.Active ~= false
end
local function breakUrn(spot)
if not VoidRuntime.Nav.Goto(CFrame.new(spot + Vector3.new(0, 5, 0)), isOn, 60) then
return
end
for _, group in ipairs({ { "Melee", "Z", "X", "C" }, { "Sword", "Z", "X" }, { "Blox Fruit", "Z", "X", "C" }, { "Gun", "Z", "X" } }) do
for index = 2, #group do
if not isOn() or boss() then
return
end
_tp(CFrame.new(spot + Vector3.new(0, 5, 0)))
MousePos = spot
if SkillReady(group[1], group[index]) then
Useskills(group[1], group[index])
task.wait(0.3)
end
end
end
end
spawn(function()
while task.wait(_G.FarmPhaBinh and Sec or 0.5) do
if _G.FarmPhaBinh then
local ok, err = pcall(function()
if boss() then
t9.FarmStep("Tyrant of the Skies", isOn)
return
end
local _, awake = Check_Eye()
if not awake then
t9.FarmStep({ "Serpent Hunter", "Skull Slayer", "Isle Champion", "Sun-kissed Warrior" }, function()
return isOn() and not select(2, Check_Eye()) and not boss()
end)
return
end
for _, spot in ipairs(urnSpots()) do
if not isOn() or boss() then
break
end
breakUrn(spot)
end
end)
if not ok then
VoidRuntime.LastError = "Tyrant: " .. tostring(err)
task.wait(1)
end
end
end
end)
end
GRP_Main_Farm_Material = t15.Main:AddLeftGroupbox("Farm Material")
do
Test = GRP_Main_Farm_Material:AddDropdown("Choose_Material", {
Text = "Choose Material",
Values = MaterialList,
Default = 1,
Callback = function(p111)
getgenv().SelectMaterial = p111
end
})
end
Toggle = GRP_Main_Farm_Material:AddToggle("Auto_Farm_Materials", {
Text = "Auto Farm Materials",
Default = false,
Callback = function(p112)
getgenv().AutoMaterial = p112
end
})
spawn(function()
while task.wait(getgenv().AutoMaterial and Sec or 0.5) do
if getgenv().AutoMaterial and getgenv().SelectMaterial then
pcall(function()
MMon = nil
MaterialMon(getgenv().SelectMaterial)
if MMon then
t9.FarmStep(MMon, function() return getgenv().AutoMaterial end)
end
end)
end
end
end)
GRP_Main_Farm_Boss = t15.Main:AddLeftGroupbox("Farm Boss")
BossDropdown = GRP_Main_Farm_Boss:AddDropdown("Select_Boss", {
Text = "Select Boss",
Values = BossList,
Default = 1,
Callback = function(p115)
_G.FindBoss = p115
end
})
FarmBoss = GRP_Main_Farm_Boss:AddToggle("Auto_Farm_Boss", {
Text = "Auto Farm Boss",
Default = false,
Callback = function(p116)
_G.FarmBoss = p116
spawn(function()
local bossQuestFails = 0
;(function()
while wait(_G.FarmBoss and Sec or 0.5) do
if _G.FarmBoss then
local exitTo
;(function()
repeat
pcall(function()
local v579 = QuestBeta()[2] ~= nil
v579 = v579 and QuestBeta()[3] ~= nil
local Text = plr.PlayerGui.Main.Quest.Container.QuestTitle.Title.Text
if _G.AcceptQuestBoss and v579 and bossQuestFails < 15 then
if plr.PlayerGui.Main.Quest.Visible == false then
do
replicated.Remotes.CommF_:InvokeServer("StartQuest", QuestBeta()[3], QuestBeta()[2])
task.wait(1)
bossQuestFails = bossQuestFails + 1
end
elseif plr.PlayerGui.Main.Quest.Visible == true then
bossQuestFails = 0
if workspace.Enemies:FindFirstChild(QuestBeta()[1]) then
for _, child in pairs(workspace.Enemies:GetChildren()) do
if t9.Alive(child) and child.Name == QuestBeta()[1] then
if true then -- FIXED: kill the boss even if the quest title text changed (game updates rename quests)
(function()
while true do
wait()
t9.Kill(child, _G.FarmBoss)
if _G.FarmBoss then
if child.Humanoid.Health <= 0 or not child.Parent or plr.PlayerGui.Main.Quest.Visible == false then
break
end
else
break
end
end
end)()
else
replicated.Remotes.CommF_:InvokeServer("AbandonQuest")
end
end
end
else
local parked = replicated:FindFirstChild(QuestBeta()[1])
_tp(parked and parked:FindFirstChild("HumanoidRootPart") and parked.HumanoidRootPart.CFrame * CFrame.new(0, 20, 0) or QuestBeta()[4])
end
end
elseif workspace.Enemies:FindFirstChild(QuestBeta()[1]) then
for _, child in pairs(workspace.Enemies:GetChildren()) do
if t9.Alive(child) and child.Name == QuestBeta()[1] then
(function()
while true do
wait()
t9.Kill(child, _G.FarmBoss)
if _G.FarmBoss then
if child.Humanoid.Health <= 0 or not child.Parent then
break
end
else
break
end
end
end)()
end
end
else
local parked = replicated:FindFirstChild(QuestBeta()[1])
_tp(parked and parked:FindFirstChild("HumanoidRootPart") and parked.HumanoidRootPart.CFrame * CFrame.new(0, 20, 0) or QuestBeta()[4])
end
end)
exitTo = nil
;(function()
while wait(_G.FarmBoss and Sec or 0.5) do
if _G.FarmBoss then
exitTo = 1
break
end
end
end)()
until exitTo ~= 1
end)()
return
end
end
end)()
end)
end
})
BossQ = GRP_Main_Farm_Boss:AddToggle("Accept_Quests", {
Text = "Accept Quests",
Default = false,
Callback = function(p117)
_G.AcceptQuestBoss = p117
end
})
FarmAllBoss = GRP_Main_Farm_Boss:AddToggle("Auto_Farm_All_Boss", {
Text = "Auto Farm All Boss",
Default = false,
Callback = function(p118)
_G.AutoFarmAllBoss = p118
end
})
task.spawn(function()
while task.wait(_G.AutoFarmAllBoss and Sec or 0.5) do
if _G.AutoFarmAllBoss then
pcall(t9.FarmStep, BossList, function() return _G.AutoFarmAllBoss end, nil, true)
end
end
end)
_G.MasteryHealthPct = 70
_G.SelectedMasterySkills = {
Z = true,
X = true,
C = true,
V = true,
F = true
}
do
local v595 = t15.Main:AddLeftGroupbox("Farming Mastery")
local place = "Cake"
local goal = 600
v595:AddDropdown("Choose_Island", {
Text = "Choose Island",
Values = {
"Cake",
"Bone",
"Nearest"
},
Default = 1,
Callback = function(name)
place = name
end
})
v595:AddSlider({
Text = "NPC Health % Switch to Weapon",
Min = 10,
Max = 95,
Default = 70,
Rounding = 1,
Callback = function(p120)
_G.MasteryHealthPct = p120
end
})
v595:AddSlider({
Text = "Stop At Mastery (All Sword / All Gun)",
Flag = "Mastery_Goal",
Min = 50,
Max = 600,
Default = 600,
Rounding = 0,
Callback = function(value)
goal = value
end
})
v595:AddDropdown("Select_Skills", {
Text = "Select Skills to Use",
Values = {
"Z",
"X",
"C",
"V",
"F",
"Y"
},
Multi = true,
Default = {
Z = true,
X = true,
C = true,
V = true,
F = true
},
Callback = function(selected)
_G.SelectedMasterySkills = selected
end
})
for _, toggle in ipairs({
{ "Auto_Mastery_Fruits", "Auto Mastery Fruits", "FarmMastery_Dev" },
{ "Auto_Mastery_Gun", "Auto Mastery Gun (equipped gun)", "FarmMastery_G" },
{ "Auto_Mastery_All_Gun", "Auto Mastery All Gun", "FarmMastery_AllG" },
{ "Auto_Mastery_All_Sword", "Auto Mastery All Sword", "FarmMastery_S" }
}) do
v595:AddToggle(toggle[1], {
Text = toggle[2],
Default = false,
Callback = function(enabled)
_G[toggle[3]] = enabled
end
})
end
local masteryLabel = v595:AddLabel("Mastery: -")
local function nextWeapon(kind)
local lowest
for _, item in ipairs(VoidRuntime.Inventory()) do
if item.Type == kind and item.Mastery < goal then
if GetBP(item.Name) then
masteryLabel:SetText(("Mastery: %s %d / %d"):format(item.Name, item.Mastery, goal))
return true
end
if not lowest or item.Mastery < lowest.Mastery then
lowest = item
end
end
end
if not lowest then
masteryLabel:SetText("Mastery: every " .. kind:lower() .. " is done")
return false
end
replicated.Remotes.CommF_:InvokeServer("LoadItem", lowest.Name)
task.wait(1)
return true
end
local function names()
if place == "Cake" then
return t5
elseif place == "Bone" then
return t6
end
local nearest = VoidHelpers.nearestMob(nil, workspace.Enemies)
return nearest and { nearest.Name } or {}
end
local function withSkills(attack, flag)
t9.FarmStep(names(), function()
return _G[flag]
end, function(mob)
HealthM = mob.Humanoid.MaxHealth * ((_G.MasteryHealthPct or 70) / 100)
MousePos = mob.HumanoidRootPart.Position
attack(mob, true)
end)
end
spawn(function()
while wait(_G.FarmMastery_Dev and Sec or 0.5) do
pcall(function()
if _G.FarmMastery_Dev then
withSkills(t9.Mas, "FarmMastery_Dev")
elseif _G.FarmMastery_G then
withSkills(t9.Masgun, "FarmMastery_G")
elseif _G.FarmMastery_AllG then
if nextWeapon("Gun") then
withSkills(t9.Masgun, "FarmMastery_AllG")
end
elseif _G.FarmMastery_S then
if nextWeapon("Sword") then
t9.FarmStep(names(), function()
return _G.FarmMastery_S
end, t9.Sword)
end
end
end)
end
end)
spawn(function()
while task.wait(0.5) do
if _G.FarmMastery_Dev or _G.FarmMastery_G or _G.FarmMastery_AllG or _G.FarmMastery_S then
pcall(function()
for _, child in ipairs(plr.PlayerGui.Notifications:GetChildren()) do
if child.Name == "NotificationTemplate" and child.Text:find("Skill locked!") then
child:Destroy()
end
end
end)
end
end
end)
end
GRP_Settings_Settings_Configure = t15.Settings:AddLeftGroupbox("Combat")
do
Initialize = GRP_Settings_Settings_Configure:AddToggle("Fast_Attack", {
Text = "Fast Attack",
Default = true,
Callback = function(p133)
_G.Seriality = p133
end
})
end
do
Bringmob = GRP_Settings_Settings_Configure:AddToggle("Bring_Mobs", {
Text = "Bring Mobs",
Default = true,
Callback = function(p134)
_B = p134
end
})
end
GRP_Settings_Settings_Configure = t15.Settings:AddLeftGroupbox("Server")
do
GRP_Settings_Settings_Configure:AddToggle("Auto_Hop_Server_with_time", {
Text = "Auto Hop Server with time",
Default = false,
Callback = function(p135)
_G.AutoHopServer = p135
if not p135 then
_G.HopTimer = nil
end
end
})
end
do
Spawn(function()
while Wait(1) do
if _G.AutoHopServer then
pcall(function()
if not _G.HopTimer then
_G.HopTimer = tick()
end
if (_G.HopDelay or 1800) <= tick() - _G.HopTimer then
_G.HopTimer = tick()
pcall(Hop)
end
end)
end
end
end)
end
do
GRP_Settings_Settings_Configure:AddSlider({
Text = "Hop Delay (Minutes)",
Min = 5,
Max = 120,
Default = 30,
Rounding = 0,
Callback = function(p136)
_G.HopDelay = p136 * 60
end
})
end
do
GRP_Settings_Settings_Configure:AddToggle("Auto_Set_Spawn_Point", {
Text = "Auto Set Spawn Point",
Default = false,
Callback = function(p137)
getgenv().Set = p137
if p137 then
pcall(function()
game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("SetSpawnPoint")
end)
end
end
})
end
GRP_Settings_Settings_Configure = t15.Settings:AddLeftGroupbox("Auras")
BusuAura = GRP_Settings_Settings_Configure:AddToggle("Auto_Turn_on_Buso", {
Text = "Auto Turn on Buso",
Default = false,
Callback = function(p138)
Boud = p138
end
})
do
spawn(function()
(function()
while wait(Sec) do
pcall(function()
if Boud then
local t36 = {
"HasBuso",
"Buso"
}
if not plr.Character:FindFirstChild(t36[1]) then
replicated.Remotes.CommF_:InvokeServer(t36[2])
end
end
end)
end
end)()
end)
end
do
GRP_Settings_Settings_Configure:AddToggle("Auto_Haki_Observation", {
Text = "Auto Haki Observation",
Default = true,
Callback = function(p139)
getgenv().Observation = p139
end
})
end
spawn(function()
(function()
while wait(0.5) do
if getgenv().Observation then
pcall(function()
game:GetService("ReplicatedStorage").Remotes.CommE:FireServer("Ken", true)
end)
end
end
end)()
end)
RaceV3Aura = GRP_Settings_Settings_Configure:AddToggle("AutoTurnonRaceV3", {
Text = "Auto Turn on Race V3",
Default = false,
Callback = function(p140)
_G.RaceClickAutov3 = p140
end
})
do
spawn(function()
(function()
while wait(_G.RaceClickAutov3 and 0.2 or 0.5) do
pcall(function()
if _G.RaceClickAutov3 then
repeat
replicated.Remotes.CommE:FireServer("ActivateAbility")
wait(30)
until not _G.RaceClickAutov3
end
end)
end
end)()
end)
end
do
RaceV4Aura = GRP_Settings_Settings_Configure:AddToggle("Auto_Turn_on_Race_V4", {
Text = "Auto Turn on Race V4",
Default = true,
Callback = function(p141)
_G.RaceClickAutov4 = p141
end
})
end
spawn(function()
(function()
while wait(_G.RaceClickAutov4 and 0.2 or 0.5) do
pcall(function()
if _G.RaceClickAutov4 then
local energy = plr.Character:FindFirstChild("RaceEnergy")
local transformed = plr.Character:FindFirstChild("RaceTransformed")
if energy and energy.Value >= 1 and not (transformed and transformed.Value) then
local awakening = plr.Backpack:FindFirstChild("Awakening") or plr.Character:FindFirstChild("Awakening")
local remote = awakening and awakening:FindFirstChild("RemoteFunction")
if remote then
remote:InvokeServer(true)
task.wait(1)
end
end
end
end)
end
end)()
end)
RandomAround = GRP_Settings_Settings_Configure:AddToggle("Auto_Turn_on_Spin__xyz", {
Text = "Orbit Around Mobs",
Default = true,
Callback = function(p142)
RandomCFrame = p142
end
})
GRP_Settings_Settings_Configure = t15.Settings:AddLeftGroupbox("Safety & Performance")
SafeModes = GRP_Settings_Settings_Configure:AddToggle("Safe_Mode", {
Text = "Safe Mode",
Default = false,
Callback = function(p143)
_G.Safemode = p143
end
})
spawn(function()
(function()
while task.wait(_G.Safemode and Sec or 0.5) do
pcall(function()
if _G.Safemode then
if plr.Character.Humanoid.Health / plr.Character.Humanoid.MaxHealth * 100 < Num_self then
shouldTween = true
_tp(Root.CFrame * CFrame.new(0, 500, 0))
else
shouldTween = false
end
end
end)
end
end)()
end)
do
DisableHitVFX = GRP_Settings_Settings_Configure:AddToggle("Remove_Hit_VFX", {
Text = "Remove Hit VFX",
Default = false,
Callback = function(p144)
_G.DestroyHit = p144
end
})
end
do
local t37 = {
"SlashHit",
"CurvedRing",
"SwordSlash",
"SlashTail"
}
task.spawn(function()
(function()
while task.wait(_G.DestroyHit and Sec or 0.5) do
if _G.DestroyHit then
pcall(function()
for _, child in pairs(workspace._WorldOrigin:GetChildren()) do
if table.find(t37, child.Name) then
child:Destroy()
end
end
end)
end
end
end)()
end)
end
RmvVFX = GRP_Settings_Settings_Configure:AddToggle("Remove_Death_&_Respawned_VFX", {
Text = "Remove Death & Respawned VFX",
Default = false,
Callback = function(p145)
RDeath = p145
end
})
do
spawn(function()
(function()
while wait(Sec) do
pcall(function()
if RDeath then
if replicated.Effect.Container:FindFirstChild("Death") then
replicated.Effect.Container.Death:Destroy()
end
if replicated.Effect.Container:FindFirstChild("Respawn") then
replicated.Effect.Container.Respawn:Destroy()
end
end
end)
end
end)()
end)
end
DisblesNotify = GRP_Settings_Settings_Configure:AddToggle("Disable_Notify", {
Text = "Disable Notify",
Default = false,
Callback = function(p146)
RemoveDamage = p146
end
})
spawn(function()
if wait(Sec) then
repeat
pcall(function()
if RemoveDamage then
replicated.Assets.GUI.DamageCounter.Enabled = false
plr.PlayerGui.Notifications.Enabled = false
else
replicated.Assets.GUI.DamageCounter.Enabled = true
plr.PlayerGui.Notifications.Enabled = true
end
end)
until not wait(Sec)
end
end)
GRP_Settings_Settings_Configure:AddToggle("Anti_AFK", {
Text = "Anti AFK",
Default = true,
Callback = function(p147)
local antiAfk = getgenv().VoidAntiAFK
if antiAfk then antiAfk.SetEnabled(p147) end
end
})
do
GRP_Settings_Settings_Configure:AddToggle("Auto_Anti_-_Admin_Join_Server", {
Text = "Auto Anti - Admin Join Server",
Default = false,
Callback = function(p148)
getgenv().HopServerAdmin = p148
end
})
end
spawn(function()
(function()
while wait(2) do
pcall(function()
if getgenv().HopServerAdmin then
for _, player in pairs(game.Players:GetPlayers()) do
if table.find({
"red_game43",
"rip_indra",
"Axiore",
"Polkster",
"wenlocktoad",
"Daigrock",
"toilamvidamme",
"oofficialnoobie",
"Uzoth",
"Azarth",
"arlthmetic",
"Death_King",
"Lunoven",
"TheGreateAced",
"rip_fud",
"drip_mama",
"layandikit12",
"Hingoi"
}, player.Name) then
Hop()
end
end
end
end)
end
end)()
end)
do
GRP_Settings_Settings_Configure:AddToggle("No_Clip", {
Text = "No Clip",
Default = false,
Callback = function(p149)
getgenv().NoClip = p149
end
})
end
do
spawn(function()
pcall(function()
VoidRuntime.Connect(game:GetService("RunService").Stepped, (function()
if getgenv().NoClip and game.Players.LocalPlayer.Character then
for _, descendant in pairs(game.Players.LocalPlayer.Character:GetDescendants()) do
if descendant:IsA("BasePart") or descendant:IsA("Part") then
descendant.CanCollide = false
end
end
end
end))
end)
end)
end
GRP_Esp_Stats_Upgrade = t15.Esp:AddLeftGroupbox("Stats Upgrade")
StatusSelect = GRP_Esp_Stats_Upgrade:AddSlider({
Text = "Stats Value",
Min = 0,
Max = 1000,
Default = 10,
Rounding = 0,
Callback = function(p150)
pSats = p150
end
})
StatsUpg = GRP_Esp_Stats_Upgrade:AddToggle("Auto_Melee", {
Text = "Auto Melee",
Default = false,
Callback = function(p151)
_G.Auto_Melee = p151
end
})
spawn(function()
(function()
while wait(_G.Auto_Melee and Sec or 0.5) do
pcall(function()
if _G.Auto_Melee then
statsSetings("Melee", pSats)
end
end)
end
end)()
end)
StatsUpg = GRP_Esp_Stats_Upgrade:AddToggle("Auto_Swords", {
Text = "Auto Swords",
Default = false,
Callback = function(p152)
_G.Auto_Sword = p152
end
})
spawn(function()
(function()
while wait(_G.Auto_Sword and Sec or 0.5) do
pcall(function()
if _G.Auto_Sword then
statsSetings("Sword", pSats)
end
end)
end
end)()
end)
do
StatsUpg = GRP_Esp_Stats_Upgrade:AddToggle("Auto_Gun", {
Text = "Auto Gun",
Default = false,
Callback = function(p153)
_G.Auto_Gun = p153
end
})
end
do
spawn(function()
(function()
while wait(_G.Auto_Gun and Sec or 0.5) do
pcall(function()
if _G.Auto_Gun then
statsSetings("Gun", pSats)
end
end)
end
end)()
end)
end
do
StatsUpg = GRP_Esp_Stats_Upgrade:AddToggle("Auto_Blox_Fruit", {
Text = "Auto Blox Fruit",
Default = false,
Callback = function(p154)
_G.Auto_DevilFruit = p154
end
})
end
spawn(function()
(function()
while wait(_G.Auto_DevilFruit and Sec or 0.5) do
pcall(function()
if _G.Auto_DevilFruit then
statsSetings("Devil", pSats)
end
end)
end
end)()
end)
do
StatsUpg = GRP_Esp_Stats_Upgrade:AddToggle("Auto_Defense", {
Text = "Auto Defense",
Default = false,
Callback = function(p155)
_G.Auto_Defense = p155
end
})
end
spawn(function()
(function()
while wait(_G.Auto_Defense and Sec or 0.5) do
pcall(function()
if _G.Auto_Defense then
statsSetings("Defense", pSats)
end
end)
end
end)()
end)
GRP_Fish_Fishing = t15.Fish:AddLeftGroupbox("Fishing")
GRP_Fish_Fishing:AddDropdown("Select_Fishing_Rod", {
Text = "Select Fishing Rod",
Values = {
"Fishing Rod",
"Gold Rod",
"Shark Rod",
"Shell Rod",
"Treasure Rod"
},
Default = "Fishing Rod",
Callback = function(p156)
_G.SelectedRod = p156
end
})
BaitDropdown = GRP_Fish_Fishing:AddDropdown("Select_Bait", {
Text = "Select Bait",
Values = {
"Basic Bait",
"Kelp Bait",
"Good Bait",
"Abyssal Bait",
"Frozen Bait",
"Epic Bait",
"Carnivore Bait"
},
Default = "Basic Bait",
Callback = function(p157)
_G.SelectedBait = p157
if _G.AutoBuyBait then
pcall(function()
t8.RFCraft:InvokeServer("Craft", _G.SelectedBait, {})
end)
end
end
})
BuyBaitToggle = GRP_Fish_Fishing:AddToggle("Auto_Buy_Bait", {
Text = "Auto Buy Bait",
Default = false,
Callback = function(p158)
_G.AutoBuyBait = p158
if p158 then
pcall(function()
t8.RFCraft:InvokeServer("Craft", _G.SelectedBait, {})
end)
end
end
})
task.spawn(function()
while task.wait(2) do
if _G.AutoBuyBait and _G.SelectedBait then
local exitTo
repeat
pcall(function()
t8.RFCraft:InvokeServer("Craft", _G.SelectedBait, {})
end)
exitTo = nil
while task.wait(2) do
if _G.AutoBuyBait and _G.SelectedBait then
exitTo = 1
break
end
end
until exitTo ~= 1
return
end
end
end)
FishingToggle = GRP_Fish_Fishing:AddToggle("Auto_Fishing", {
Text = "Auto Fishing",
Default = false,
Callback = function(p159)
_G.AutoFishing = p159
end
})
local Players = game:GetService("Players")
do
local LocalPlayer = Players.LocalPlayer
local Workspace = game:GetService("Workspace")
local ReplicatedStorage2 = game:GetService("ReplicatedStorage")
local FishReplicated = ReplicatedStorage2:WaitForChild("FishReplicated")
local FishingRequest = FishReplicated:WaitForChild("FishingRequest")
local Config = require(FishReplicated.FishingClient.Config)
local GetWaterHeightAtLocation = require(ReplicatedStorage2.Util.GetWaterHeightAtLocation)
local MaxLaunchDistance = Config.Rod.MaxLaunchDistance
task.spawn(function()
while task.wait(0.5) do
if _G.AutoFishing then
local exitTo
repeat
pcall(function()
local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local HumanoidRootPart = Character:FindFirstChild("HumanoidRootPart")
if not HumanoidRootPart then
return
end
local Tool = Character:FindFirstChildOfClass("Tool")
local wanted = _G.SelectedRod
if not wanted or not (LocalPlayer.Backpack:FindFirstChild(wanted) or Character:FindFirstChild(wanted)) then
for _, holder in ipairs({ LocalPlayer.Backpack, Character }) do
for _, item in ipairs(holder:GetChildren()) do
if item:IsA("Tool") and item.Name:find(" Rod$") then wanted = item.Name end
end
end
end
if wanted and (not Tool or Tool.Name ~= wanted) then
local _GSelectedRod = LocalPlayer.Backpack:FindFirstChild(wanted)
if _GSelectedRod then
Character.Humanoid:EquipTool(_GSelectedRod)
Tool = _GSelectedRod
end
end
if Tool then
local v751 = GetWaterHeightAtLocation(HumanoidRootPart.Position)
local _, v753 = Workspace:FindPartOnRayWithIgnoreList(Ray.new(Character.Head.Position, HumanoidRootPart.CFrame.LookVector * MaxLaunchDistance), {
Character,
Workspace.Characters,
Workspace.Enemies
})
local vector3 = v753 and Vector3.new(v753.X, math.max(v753.Y, v751), v753.Z)
local attribute = Tool:GetAttribute("State")
local attribute2 = Tool:GetAttribute("ServerState")
if vector3 and attribute2 ~= "Biting" and (attribute2 == "ReeledIn" or (attribute2 == nil and attribute == "ReeledIn")) then
FishingRequest:InvokeServer("StartCasting")
task.wait()
FishingRequest:InvokeServer("CastLineAtLocation", vector3, 100, true)
elseif attribute2 == "Biting" then
FishingRequest:InvokeServer("Catching", true)
task.wait(0.1)
FishingRequest:InvokeServer("Catch", 1)
end
end
end)
exitTo = nil
while task.wait(0.5) do
if _G.AutoFishing then
exitTo = 1
break
end
end
until exitTo ~= 1
return
end
end
end)
end
do
FishingQ = GRP_Fish_Fishing:AddToggle("Auto_Quest_Fishing", {
Text = "Auto Quest Fishing",
Default = false,
Callback = function(p160)
_G.AutoFishingQuest = p160
end
})
end
do
local LocalPlayer = game:GetService("Players").LocalPlayer
local RFJobsRemoteFunction = game:GetService("ReplicatedStorage").Modules.Net:WaitForChild("RF/JobsRemoteFunction")
local function v759()
local Quest = LocalPlayer.PlayerGui:FindFirstChild("Quest") or LocalPlayer.PlayerGui:FindFirstChild("QuestGui")
if Quest and Quest:FindFirstChild("Container") then
if Quest.Container:FindFirstChild("QuestTitle") then
return true
end
end
return false
end
task.spawn(function()
while task.wait(1) do
if _G.AutoFishingQuest then
local exitTo
repeat
pcall(function()
if not v759() then
RFJobsRemoteFunction:InvokeServer("FishingNPC", "Angler", "AskQuest")
end
end)
exitTo = nil
while task.wait(1) do
if _G.AutoFishingQuest then
exitTo = 1
break
end
end
until exitTo ~= 1
return
end
end
end)
end
QuestToggle = GRP_Fish_Fishing:AddToggle("Auto_Complete_Quest", {
Text = "Auto Complete Quest",
Default = false,
Callback = function(p161)
_G.AutoQuestComplete = p161
if p161 then
pcall(function()
t8.RFJobsRemoteFunction:InvokeServer("FishingNPC", "FinishQuest")
end)
end
end
})
do
task.spawn(function()
while task.wait(5) do
if _G.AutoQuestComplete then
pcall(function()
t8.RFJobsRemoteFunction:InvokeServer("FishingNPC", "FinishQuest")
end)
end
end
end)
end
SellFishToggle = GRP_Fish_Fishing:AddToggle("Auto_Sell_Fish", {
Text = "Auto Sell Fish",
Default = false,
Callback = function(p162)
_G.AutoSellFish = p162
if p162 then
pcall(function()
t8.RFJobsRemoteFunction:InvokeServer("FishingNPC", "SellFish")
end)
end
end
})
do
task.spawn(function()
while task.wait(5) do
if _G.AutoSellFish then
pcall(function()
t8.RFJobsRemoteFunction:InvokeServer("FishingNPC", "SellFish")
end)
end
end
end)
end
SpamSkillZ = GRP_Fish_Fishing:AddToggle("Auto_Spam_Skill_Z", {
Text = "Auto Spam Skill Z",
Default = false,
Callback = function(p163)
_G.AutoSkillZ = p163
end
})
do
local RFJobToolAbilities = game:GetService("ReplicatedStorage").Modules.Net:WaitForChild("RF/JobToolAbilities")
task.spawn(function()
while task.wait(0.5) do
if _G.AutoSkillZ then
pcall(function()
RFJobToolAbilities:InvokeServer("Z", true)
end)
end
end
end)
end
VoidRuntime.Secrets = { Status = "-", Args = {}, Quests = {}, Wait = {} }
do
local Secrets = VoidRuntime.Secrets
local Tags = game:GetService("CollectionService")
local Net = replicated.Modules.Net
local MomentEvent = replicated.Remotes:FindFirstChild("BonusMomentsRemoteEvent")
local MomentFunction = replicated.Remotes:FindFirstChild("BonusMomentsRemoteFunction")
local GLIDE_SPEED = 160
local holdAt
local function isOn()
return _G.AutoSecretQuests == true and VoidRuntime.Active ~= false
end
local function rootPart()
local char = plr.Character
local hum = char and char:FindFirstChildOfClass("Humanoid")
return hum and hum.Health > 0 and char:FindFirstChild("HumanoidRootPart") or nil
end
if MomentEvent then
VoidRuntime.Connect(MomentEvent.OnClientEvent, function(name, event, ...)
Secrets.Args[tostring(name) .. "/" .. tostring(event)] = table.pack(...)
end)
end
VoidRuntime.Connect(game:GetService("RunService").Heartbeat, function(step)
if not holdAt then return end
local root = isOn() and rootPart()
if not root then holdAt = nil return end
local gap = holdAt.Position - root.Position
if gap.Magnitude < 90 then
local reach = math.min(gap.Magnitude, GLIDE_SPEED * math.min(step, 0.1))
local spot = gap.Magnitude > 0.05 and root.Position + gap.Unit * reach or holdAt.Position
root.CFrame = CFrame.new(spot)
root.AssemblyLinearVelocity = Vector3.zero
end
end)
local function crossGate(gate)
if not gate then return false end
VoidRuntime.Nav.Goto(CFrame.new(gate.Position + Vector3.new(0, 6, 0)), isOn)
local root = rootPart()
if not root or (root.Position - gate.Position).Magnitude > 60 then return false end
holdAt = CFrame.new(gate.Position)
task.wait(0.4)
holdAt = nil
firetouchinterest(root, gate, 0)
task.wait(0.1)
firetouchinterest(root, gate, 1)
task.wait(4)
return true
end
function Secrets.Go(position)
holdAt = nil
local root = rootPart()
if not root then return false end
if (position.X > 50000) ~= (root.Position.X > 50000) then
local map = workspace.Map
local gates = map:FindFirstChild("TeleportSpawn")
crossGate(gates and gates:FindFirstChild(position.X > 50000 and "Entrance" or "Exit"))
root = rootPart()
if not root or (position.X > 50000) ~= (root.Position.X > 50000) then return false end
end
if (root.Position - position).Magnitude > 45 then
VoidRuntime.Nav.Goto(CFrame.new(position), isOn)
root = rootPart()
if not root or (root.Position - position).Magnitude > 45 then return false end
end
VoidRuntime.NavHoldUntil = os.clock() + 2
holdAt = CFrame.new(position)
local deadline = os.clock() + 1.5
repeat
task.wait()
root = rootPart()
until not root or not isOn() or os.clock() > deadline or (root.Position - position).Magnitude < 2
return root ~= nil
end
function Secrets.Release()
holdAt = nil
end
function Secrets.Fire(name, ...)
MomentEvent:FireServer(name, ...)
end
function Secrets.Invoke(name, ...)
local reply = table.pack(pcall(MomentFunction.InvokeServer, MomentFunction, name, ...))
if reply[1] then return table.unpack(reply, 2, reply.n) end
end
function Secrets.Last(name, event)
return Secrets.Args[name .. "/" .. event]
end
function Secrets.Equip(toolTip)
local char = plr.Character
local hum = char and char:FindFirstChildOfClass("Humanoid")
if not hum then return end
local held = char:FindFirstChildOfClass("Tool")
if held and held.ToolTip == toolTip then return end
for _, tool in ipairs(plr.Backpack:GetChildren()) do
if tool:IsA("Tool") and tool.ToolTip == toolTip then
hum:EquipTool(tool)
return
end
end
end
function Secrets.Hit(part)
Secrets.Equip("Melee")
Net["RE/RegisterAttack"]:FireServer(0.1)
Net["RE/RegisterHit"]:FireServer(part)
end
function Secrets.HitParts(filter)
local parts = {}
for _, part in ipairs(Tags:GetTagged("M1HitRegistry")) do
if part:IsA("BasePart") and part:IsDescendantOf(workspace) and filter(part) then
table.insert(parts, part)
end
end
return parts
end
function Secrets.Kill(name, center, range, seconds)
local deadline = os.clock() + seconds
while isOn() and os.clock() < deadline do
local targets = {}
for _, enemy in ipairs(workspace.Enemies:GetChildren()) do
local hum, head = enemy:FindFirstChildOfClass("Humanoid"), enemy:FindFirstChild("Head")
if hum and head and hum.Health > 0 and enemy.Name:find(name, 1, true)
and (head.Position - center).Magnitude < range then
table.insert(targets, { enemy, head })
end
end
if #targets == 0 then return true end
local first = table.remove(targets, 1)
Secrets.Go(first[2].Position + Vector3.new(0, 16, 0))
Secrets.Equip("Melee")
Net["RE/RegisterAttack"]:FireServer(0)
Net["RE/RegisterHit"]:FireServer(first[2], targets)
task.wait(0.12)
end
return false
end
function Secrets.Progress()
local ok, reply = pcall(function()
return Net["RF/RequestBonusMomentReplication"]:InvokeServer({ Type = "GetMomentProgress" })
end)
return ok and type(reply) == "table" and reply.Data or nil
end
local function finished(name)
local done = Secrets.Last(name, "Completed")
return done ~= nil and done[1] == true
end
local function add(quest)
table.insert(Secrets.Quests, quest)
end
add({
Island = "Desert", Name = "Archaeologist's Tablet",
Key = "DesertQuest", Giver = Vector3.new(920, 8, 4210), At = Vector3.new(1066, 60, 4430),
Solve = function(name)
local deadline = os.clock() + 40
while isOn() and not finished(name) and os.clock() < deadline do
local cleaned = {}
for _, tagged in ipairs(Tags:GetTagged("M1HitRegistry")) do
if not isOn() or finished(name) then break end
local pillar = tagged:FindFirstChild("SandLayer1") and tagged or tagged.Parent
if pillar and pillar:FindFirstChild("SandLayer1") and pillar:IsDescendantOf(workspace) and not cleaned[pillar] then
cleaned[pillar] = true
local layer = pillar:FindFirstChild("SandLayer" .. ((pillar:GetAttribute("NumHits") or 0) + 1))
if layer then
Secrets.Go(pillar:GetPivot().Position + Vector3.new(0, 12, 0))
task.wait(0.1)
Secrets.Hit(layer)
task.wait(0.12)
end
end
end
task.wait(0.1)
end
end
})
add({
Island = "Pirate Village", Name = "Windmill Maintenance",
Key = "BuggyQuest1", Giver = Vector3.new(-1151, 17, 3868), At = Vector3.new(-1245, 110, 4075),
Solve = function(name)
local deadline = os.clock() + 40
while isOn() and not finished(name) and os.clock() < deadline do
for _, rope in ipairs(Secrets.HitParts(function(p)
return p.Name:find("^Rope") ~= nil and p.Transparency < 1 and p:FindFirstAncestor("WindmillRig") ~= nil
end)) do
if not isOn() or finished(name) then break end
Secrets.Go(rope.Position + Vector3.new(0, 0, 8))
task.wait(0.12)
Secrets.Hit(rope)
task.wait(0.15)
end
task.wait(0.1)
end
end
})
add({
Island = "Middle Town", Name = "X Marks The Spot",
Key = "TravelDressrosa", Giver = Vector3.new(-1130, 12, 1720), At = Vector3.new(-826, 40, 1613),
Solve = function(name)
local deadline, lastPiece, pieceSince = os.clock() + 150, nil, 0
while isOn() and not finished(name) and os.clock() < deadline do
local state, dropped = Secrets.Last(name, "State"), Secrets.Last(name, "MapDropped")
local stage = state and state[1] or "Tree"
if stage == "Tree" and dropped then stage = "Pickup" end
if stage == "Tree" then
local wood = Secrets.HitParts(function(p)
return p:FindFirstAncestor("Tree") ~= nil and p:FindFirstAncestor("Town") ~= nil
end)[1]
if wood then
Secrets.Go(wood.Position + Vector3.new(0, 4, 9))
task.wait(0.15)
Secrets.Hit(wood)
task.wait(0.25)
end
elseif stage == "Pickup" then
local setup = Secrets.Last(name, "Setup")
local spot = dropped and dropped[2] or setup and setup[1]
if typeof(spot) == "CFrame" then
Secrets.Go(spot.Position + Vector3.new(0, 4, 0))
task.wait(1.2)
Secrets.Fire(name, "PickupMap")
task.wait(0.6)
end
elseif stage == "Map" and typeof(state[5]) == "CFrame" then
for _, tool in ipairs(plr.Backpack:GetChildren()) do
if tool:HasTag("XMarksTheSpotItem") and rootPart() then
plr.Character.Humanoid:EquipTool(tool)
end
end
local piece = state[5].Position
if piece ~= lastPiece then
lastPiece, pieceSince = piece, os.clock()
elseif os.clock() - pieceSince > 6 then
Secrets.Go(piece + Vector3.new(40, 35, 0))
task.wait(1)
Secrets.Go(piece + Vector3.new(0, 4, 0))
task.wait(2)
pieceSince = os.clock()
end
Secrets.Go(piece + Vector3.new(0, 4, 0))
task.wait(0.35)
Secrets.Fire(name, "CollectCheckpoint")
task.wait(0.3)
elseif stage == "Dig" and typeof(state[2]) == "CFrame" then
Secrets.Go(state[2].Position + Vector3.new(0, 6, 3))
task.wait(0.3)
for _, mound in ipairs(Secrets.HitParts(function(p)
return p:GetAttribute("XMarksTheSpotOwner") == plr.UserId
end)) do
Secrets.Hit(mound)
end
task.wait(0.3)
elseif stage == "Chest" then
for _, item in ipairs(workspace._WorldOrigin:GetDescendants()) do
local prompt = item.Name == "Buried Treasure" and item:FindFirstChildWhichIsA("ProximityPrompt", true)
if prompt then
Secrets.Go(item:GetPivot().Position + Vector3.new(0, 4, 2))
task.wait(1)
fireproximityprompt(prompt)
break
end
end
task.wait(1.5)
elseif stage == "Enemies" then
local root = rootPart()
if root then Secrets.Kill("Desert Skeleton", root.Position, 250, 30) end
task.wait(0.5)
end
task.wait(0.05)
end
end
})
add({
Island = "Middle Town", Name = "Lookout",
Key = "TravelDressrosa", Giver = Vector3.new(-1130, 12, 1720), At = Vector3.new(-1130, 12, 1720),
Solve = function(name)
if not Secrets.Go(Vector3.new(-1130, 12, 1720)) then return end
task.wait(1)
local progress = Secrets.Invoke(name, "GetProgress")
if type(progress) ~= "table" then return end
if not progress.Unlocked then
if progress.SecondsRemaining > 0 then
Secrets.Wait[name] = os.clock() + progress.SecondsRemaining
return
end
progress = Secrets.Invoke(name, "AdvanceIntroduction")
if type(progress) ~= "table" or not progress.Unlocked then
Secrets.Wait[name] = os.clock() + (type(progress) == "table" and progress.SecondsRemaining or 600)
return
end
end
local round = Secrets.Invoke(name, "StartAttempt")
while isOn() and type(round) == "table" and type(round.Token) == "string" and round.Manifest do
local question
for _ = 1, 40 do
question = Secrets.Invoke(name, "ObservationFinished", round.Token)
if type(question) ~= "table" or question.Ready ~= false or not isOn() then break end
task.wait(math.clamp(tonumber(question.RetryAfter) or 0.5, 0.1, 5))
end
if type(question) ~= "table" or not question.TargetBoat then return end
local count = 0
for _, ship in ipairs(round.Manifest) do
if ship.Boat == question.TargetBoat and ship.FlagColor == question.TargetFlagColor then
count = count + 1
end
end
local result = Secrets.Invoke(name, "SubmitAnswer", round.Token, count)
if type(result) ~= "table" then return end
if result.FinaleToken then
Secrets.Invoke(name, "FinishFinale", result.FinaleToken)
return
end
round = result.NextRound
end
end
})
add({
Island = "Jungle", Name = "Zipline Repair",
Key = "JungleQuest", Giver = Vector3.new(-1679, 52, 179), At = Vector3.new(-1237, 20, -287),
Solve = function(name)
local function hook()
return plr.Backpack:FindFirstChild("Grappling Hook") or plr.Character:FindFirstChild("Grappling Hook")
end
Secrets.Fire(name, "Initialize")
task.wait(1)
local setup = Secrets.Last(name, "Setup")
if not hook() and setup and typeof(setup[1]) == "CFrame" then
Secrets.Go(setup[1].Position + Vector3.new(0, 5, 0))
task.wait(1.2)
Secrets.Fire(name, "PickupTool")
task.wait(1.2)
end
local tool = hook()
local source = tool and tool:GetAttribute("SourcePosition")
local target = tool and tool:GetAttribute("TargetPosition")
if not (source and target) then return end
local trajectory = require(replicated.Util.Trajectory)
for _ = 1, 3 do
if finished(name) or not isOn() or not Secrets.Go(source + Vector3.new(0, 2, 0)) then return end
task.wait(1.2)
local root = rootPart()
if not root then return end
plr.Character.Humanoid:EquipTool(tool)
task.wait(0.4)
Secrets.Invoke(name, "Throw", "Grappling Hook", trajectory.getArcAim(root.Position, target))
task.wait(2)
end
end
})
add({
Island = "Marine Fortress", Name = "Fortress Flagpole",
Key = "MarineQuest2", Giver = Vector3.new(-4699, 8, 4231), At = Vector3.new(-4832, 238, 3855),
Solve = function(name)
Secrets.Fire(name, "Init")
task.wait(1)
local setup = Secrets.Last(name, "Setup")
if not setup or typeof(setup[1]) ~= "CFrame" then return end
Secrets.Fire(name, "Start")
task.wait(1.2)
local started = Secrets.Last(name, "Started")
local rope = started and started[1] or setup[2]
if typeof(rope) == "CFrame" then
if not Secrets.Go(rope.Position + Vector3.new(0, 4, 0)) then return end
task.wait(1.2)
Secrets.Fire(name, "TakeRope")
task.wait(1)
end
local deadline, lastHoist = os.clock() + 180, 0
while isOn() and not finished(name) and os.clock() < deadline do
Secrets.Go(setup[1].Position + Vector3.new(0, 3, 6))
local hoist = Secrets.Last(name, "Hoist")
if not (hoist and hoist[2]) and os.clock() - lastHoist > 3 then
lastHoist = os.clock()
Secrets.Fire(name, "Hoist")
end
task.wait(0.5)
end
end
})
local function skip(seconds)
local deadline = os.clock() + seconds
while isOn() and os.clock() < deadline do task.wait(0.1) end
end
local function moment(name)
local ok, loaded = pcall(function()
return require(replicated.Controllers.BonusMomentsController):GetLoadedMoments()[name]
end)
return ok and loaded or nil
end
add({
Island = "Prison", Name = "Don Megalo",
Key = "PrisonerQuest", Giver = Vector3.new(5208, 20, 740), At = Vector3.new(5685, 64, 749),
Solve = function(name)
Secrets.Fire(name, "Init")
task.wait(1)
if not Secrets.Go(Vector3.new(5685, 60, 749)) then return end
task.wait(1)
Secrets.Invoke(name, "TakeKey")
task.wait(0.5)
if not Secrets.Go(Vector3.new(5329, 197, 733)) then return end
task.wait(1)
Secrets.Invoke(name, "Unlock")
skip(3)
local cape = Vector3.new(5318, 279, 796)
if not Secrets.Go(cape) then return end
task.wait(1)
Secrets.Invoke(name, "TakeCape")
for _ = 1, 20 do
if Secrets.Last(name, "Bouncer") or not isOn() then break end
task.wait(0.25)
end
Secrets.Fire(name, "BouncerReady")
skip(1.5)
Secrets.Kill("Megalo Guard", cape, 300, 90)
if not Secrets.Go(cape) then return end
task.wait(1)
Secrets.Invoke(name, "ClaimCape")
end
})
add({
Island = "Prison", Name = "Escape from Alcatraz",
Key = "PrisonerQuest", Giver = Vector3.new(5208, 20, 740), At = Vector3.new(5208, 40, 740),
Solve = function(name)
local loaded = moment(name)
local prisoners = loaded and loaded.MiscData and loaded.MiscData.Prisoners
if type(prisoners) ~= "table" then return end
for id, prisoner in pairs(prisoners) do
if not isOn() or finished(name) then return end
local model = type(prisoner) == "table" and prisoner.Model
if model and model.Parent then
local spot = model:GetPivot().Position
if Secrets.Go(spot + Vector3.new(0, 3, 4)) then
task.wait(1)
Secrets.Invoke(name, "Provoke", id)
skip(1.5)
Secrets.Kill("", spot, 60, 45)
end
end
end
end
})
add({
Island = "Fountain", Name = "Fountain Pipe Repair",
Key = "FountainQuest", Giver = Vector3.new(5263, 79, 4092), At = Vector3.new(5263, 100, 4092),
Solve = function(name)
local nodes = workspace._WorldOrigin:WaitForChild("FountainPipeNodes", 8)
if not nodes then return end
for _, node in ipairs(nodes:GetDescendants()) do
local id = node:IsA("BasePart") and node:GetAttribute("FountainPipeRepairId")
local deadline = os.clock() + 20
while id and isOn() and not finished(name) and os.clock() < deadline do
local hit = Secrets.Last(name, "PipeHit")
if hit and hit[1] == id and hit[2] == 0 then break end
if not Secrets.Go(node.Position + Vector3.new(0, 10, 0)) then break end
task.wait(0.15)
Secrets.Hit(node)
task.wait(0.35)
end
end
local seat = workspace:FindFirstChild("Grand Brigade")
seat = seat and seat:FindFirstChild("FakeVehicleSeat")
if not seat then return end
local deadline = os.clock() + 60
while isOn() and not finished(name) and os.clock() < deadline do
if Secrets.Go(seat.Position + Vector3.new(0, 1, 0)) and rootPart() then
firetouchinterest(rootPart(), seat, 0)
task.wait(0.1)
firetouchinterest(rootPart(), seat, 1)
end
task.wait(1)
end
local hum = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
if hum and hum.Sit then
hum.Sit = false
hum:ChangeState(Enum.HumanoidStateType.Jumping)
end
end
})
add({
Island = "Frozen Village", Name = "Breaking the Ice",
Key = "SnowQuest", Giver = Vector3.new(1400, 81, -1307), At = Vector3.new(1450, 26, -1396),
Solve = function(name)
Secrets.Fire(name, "Init")
task.wait(1)
local iceberg = workspace:WaitForChild("Iceberg", 8)
local rock = iceberg and iceberg:FindFirstChild("IceRock")
if rock and rock:IsA("Model") then rock = rock.PrimaryPart or rock:FindFirstChildWhichIsA("BasePart", true) end
local deadline = os.clock() + 25
while rock and rock.Parent and isOn() and not finished(name) and os.clock() < deadline do
if not Secrets.Go(rock.Position + Vector3.new(0, 2, 10)) then return end
Secrets.Hit(rock)
task.wait(0.35)
end
end
})
add({
Island = "Colosseum", Name = "Legendary Creator Statues",
Key = "ColosseumQuest", Giver = Vector3.new(-1342, 15, -2924), At = Vector3.new(-1342, 40, -2924),
Solve = function(name)
local podiums = workspace.Map:FindFirstChild("Colosseum")
podiums = podiums and podiums:FindFirstChild("PodiumModels")
if not podiums then return end
local toolTips = { Melee = "Melee", Sword = "Sword", Fruit = "Blox Fruit", Gun = "Gun" }
for kind, toolTip in pairs(toolTips) do
local box = podiums:FindFirstChild(kind) and podiums[kind]:FindFirstChild("PodiumTouchBox")
Secrets.Args[name .. "/PodiumLit"] = nil
local deadline = os.clock() + 15
while box and isOn() and not finished(name) and not Secrets.Last(name, "PodiumLit") and os.clock() < deadline do
if not Secrets.Go(box.Position + Vector3.new(0, 4, 10)) then break end
Secrets.Equip(toolTip)
task.wait(0.3)
if kind == "Gun" then
VoidRuntime.Aim.ShootGun(box)
task.wait(0.5)
else
Net["RE/RegisterAttack"]:FireServer(0.1)
Net["RE/RegisterHit"]:FireServer(box)
task.wait(0.25)
end
end
end
end
})
add({
Island = "Magma Village", Name = "Evil Slimes",
Key = "MagmaQuest", Giver = Vector3.new(-5313, 21, 8486), At = Vector3.new(-5472, 40, 8310),
Solve = function(name)
local geyser = Vector3.new(-5472, 30, 8310)
local deadline = os.clock() + 150
while isOn() and not finished(name) and os.clock() < deadline do
Secrets.Kill("Evil Slime", geyser, 400, 60)
if Secrets.Last(name, "GeyserExposed") and not Secrets.Last(name, "BattleStarted") then
Secrets.Go(geyser + Vector3.new(0, 10, 0))
for _, part in ipairs(Secrets.HitParts(function(p) return (p.Position - geyser).Magnitude < 60 end)) do
Secrets.Hit(part)
task.wait(0.3)
end
end
task.wait(0.4)
end
end
})
add({
Island = "Sky", Name = "Electric Fighting Teacher",
Key = "SkyElectroTeacher", Giver = Vector3.new(-4628, 16, -350), At = Vector3.new(-4628, 16, -350),
Solve = function(name)
local commf = replicated.Remotes.CommF_
local state = commf:InvokeServer("ElectroQuestState")
if state == 0 or state == 5 then commf:InvokeServer("AcceptElectroQuest") end
local deadline = os.clock() + 240
local target
local watch = MomentEvent.OnClientEvent:Connect(function(from, event, first, second, third)
if from ~= name then return end
if event == "Charge" then target = second
elseif event == "Split" then target = third
elseif event == "Discharge" or event == "Break" then target = nil end
end)
while isOn() and os.clock() < deadline do
if target and target.Parent then
local part = target
local above = part:GetPivot().Position + Vector3.new(0, 8, 0)
if Secrets.Go(above) and target == part then
task.wait(0.12)
Secrets.Hit(part)
task.wait(0.3)
end
else
local broken = Secrets.Last(name, "Break")
if broken then
Secrets.Args[name .. "/Break"] = nil
task.wait(1)
state = commf:InvokeServer("ElectroQuestState")
if state == 3 or state == 4 then break end
end
task.wait(0.1)
end
end
watch:Disconnect()
if not isOn() or not Secrets.Go(Vector3.new(-4628, 16, -350)) then return end
task.wait(1)
commf:InvokeServer("DeliverLightningBolt")
end
})
add({
Island = "SkyArea2", Name = "Temple Intel",
Key = "SkyExp2Quest", Giver = Vector3.new(-7033, 5595, 1356), At = Vector3.new(-7033, 5595, 1356),
Solve = function(name)
if Secrets.Invoke(name, "QuestState") == 0 then Secrets.Invoke(name, "AcceptQuest") end
if Secrets.Invoke(name, "QuestState") ~= 2 then
if not Secrets.Go(Vector3.new(-7389.5, 5604, 347)) then return end
skip(4)
Secrets.Fire(name, "Solved")
for _ = 1, 6 do
skip(3)
if not isOn() or Secrets.Invoke(name, "TakeIntel") == true then break end
end
if not Secrets.Go(Vector3.new(-7033, 5595, 1356)) then return end
task.wait(1)
end
Secrets.Invoke(name, "DeliverIntel")
end
})
add({
Island = "Underwater City", Name = "Fishman Karate",
Key = "FishmanQuest", Giver = Vector3.new(61406, 28, 1627), At = Vector3.new(61651, 59, 1057),
Solve = function(name)
task.wait(1)
if Secrets.Invoke(name, "Initialize") then
task.wait(1)
Secrets.Invoke(name, "Complete")
end
end
})
add({
Island = "Underwater City", Name = "Beyond the Bubble",
Key = "FishmanQuest", Giver = Vector3.new(61406, 28, 1627), At = Vector3.new(61696, 532, -1417),
Solve = function(name)
local cave = Vector3.new(61696, 528, -1420)
local deadline = os.clock() + 120
while isOn() and not finished(name) and os.clock() < deadline do
if Secrets.Kill("Wraith", cave, 300, 30) then
Secrets.Go(cave + Vector3.new(0, 4, 4))
end
task.wait(0.5)
end
end
})
function Secrets.NextBoss()
local ok, hint = pcall(function()
return Net["RF/RequestNextRaidHint"]:InvokeServer()
end)
return ok and type(hint) == "table" and hint or nil
end
local function bossReady(island)
return function()
local hint = Secrets.NextBoss()
if not hint or hint.Island ~= island then return false end
return hint.State ~= "Dormant" or (tonumber(hint.Seconds) or 9999) < 120
end
end
local function wakeBoss(center, range, puzzle)
return function(name)
local hint = Secrets.NextBoss()
local boss = hint and hint.Boss
if not boss then return end
if plr.Character and not plr.Character:FindFirstChild("HasBuso") then
replicated.Remotes.CommF_:InvokeServer("Buso")
end
Secrets.Args[name .. "/BossAwakening"] = nil
Secrets.Args[name .. "/Awakened"] = nil
local deadline, wasActive = os.clock() + 600, false
while isOn() and not finished(name) and os.clock() < deadline do
local loaded = moment(name)
local active = loaded ~= nil and loaded.Active == true
if Secrets.Last(name, "BossAwakening") or Secrets.Last(name, "Awakened") or (wasActive and not active) then
Secrets.Kill(boss, center, range, 60)
elseif active then
wasActive = true
puzzle(name, center, range)
else
Secrets.Go(center + Vector3.new(0, 40, 0))
end
task.wait(0.5)
end
end
end
local function hitAround(filter)
return function(name, center, range)
for _, part in ipairs(Secrets.HitParts(function(p)
return (p.Position - center).Magnitude < range and (not filter or filter(p))
end)) do
if not isOn() or finished(name) or Secrets.Last(name, "BossAwakening") then return end
if Secrets.Go(part.Position + Vector3.new(0, 6, 10)) then
task.wait(0.15)
Secrets.Hit(part)
task.wait(0.35)
end
end
end
end
local function pullLevers(name, center)
if not Secrets.Go(center) then return end
task.wait(0.8)
local order, tried = Secrets.LeverOrder or {}, Secrets.LeverTried or {}
Secrets.LeverOrder, Secrets.LeverTried = order, tried
for _, lever in ipairs(order) do
Secrets.Invoke(name, "Pull", lever)
task.wait(0.4)
end
for _, lever in ipairs({ 2, 3, 4, 1 }) do
if not table.find(order, lever) and not tried[lever] then
local reply = Secrets.Invoke(name, "Pull", lever)
local result = type(reply) == "table" and reply.Result
if result == "Accepted" or result == "Solved" then
table.insert(order, lever)
Secrets.LeverTried = {}
elseif result == "Stuck" then
tried[lever] = true
skip(2.5)
end
return
end
end
Secrets.LeverOrder, Secrets.LeverTried = nil, nil
end
local function openClams(name)
for _, clam in ipairs(Tags:GetTagged("PearlClam")) do
if not isOn() or Secrets.Last(name, "BossAwakening") then return end
if clam:IsDescendantOf(workspace) and Secrets.Go(clam:GetPivot().Position + Vector3.new(0, 5, 0)) then
task.wait(0.4)
Secrets.Invoke(name, "OpenClam", clam)
task.wait(0.8)
if Secrets.Invoke(name, "ClaimPearl") == true then return end
end
end
end
local function cookStew(name, center)
if not Secrets.Go(center) then return end
task.wait(0.8)
local pot = Secrets.Invoke(name, "OpenCauldron")
if type(pot) ~= "table" or type(pot.Recipe) ~= "table" then return end
for _, material in ipairs(pot.Recipe) do
if not table.find(pot.Placed, material) then
if (pot.Owned[material] or 0) < 1 then
Secrets.Status = name .. ": you need " .. tostring(material)
else
Secrets.Invoke(name, "Insert", material)
task.wait(0.4)
end
end
end
Secrets.Invoke(name, "Cook")
skip(3)
end
local function ringBell(name, center)
local bell = Secrets.HitParts(function(p) return (p.Position - center).Magnitude < 120 end)[1]
if not bell or not Secrets.Go(bell.Position + Vector3.new(0, 0, 14)) then return end
local toolTips = { Melee = "Melee", Sword = "Sword", Fruit = "Blox Fruit", Gun = "Gun" }
Secrets.Args[name .. "/Listen"] = nil
Secrets.Hit(bell)
for _ = 1, 40 do
if Secrets.Last(name, "Listen") or not isOn() then break end
task.wait(0.1)
end
local tune = Secrets.Last(name, "Listen")
if not tune or type(tune[1]) ~= "table" then return end
for index, kind in ipairs(tune[1]) do
Secrets.Equip(toolTips[kind] or "Melee")
local beat = tune[2] + (index - 1) * tune[3]
while isOn() and workspace:GetServerTimeNow() < beat do task.wait() end
if kind == "Gun" then
VoidRuntime.Aim.ShootGun(bell)
else
Net["RE/RegisterAttack"]:FireServer(0.1)
Net["RE/RegisterHit"]:FireServer(bell)
end
end
skip(2)
end
add({
Island = "Frozen Village", Name = "Frozen Defense", Ready = bossReady("Frozen Village"),
Key = "SnowQuest", Giver = Vector3.new(1400, 81, -1307), At = Vector3.new(1394, 125, -1591),
Solve = wakeBoss(Vector3.new(1260, 80, -1770), 600, hitAround(function(p)
return p:GetAttribute("FrozenDefenseRockPresent") == true
end))
})
add({
Island = "Jungle", Name = "Banana Tree", Ready = bossReady("Jungle"),
Key = "JungleQuest", Giver = Vector3.new(-1679, 52, 179), At = Vector3.new(-1130, 90, -685),
Solve = wakeBoss(Vector3.new(-1130, 55, -685), 300, hitAround())
})
add({
Island = "Prison", Name = "Lever Jailbreak", Ready = bossReady("Prison"),
Key = "PrisonerQuest", Giver = Vector3.new(5208, 20, 740), At = Vector3.new(5328, 24, 842),
Solve = wakeBoss(Vector3.new(5328, 24, 842), 900, pullLevers)
})
add({
Island = "Underwater City", Name = "Pearl of the Deep", Ready = bossReady("Underwater City"),
Key = "FishmanQuest", Giver = Vector3.new(61406, 28, 1627), At = Vector3.new(61406, 60, 1627),
Solve = wakeBoss(Vector3.new(61406, 28, 1400), 2000, openClams)
})
add({
Island = "Magma Village", Name = "One Last Eruption", Ready = bossReady("Magma Village"),
Key = "MagmaQuest", Giver = Vector3.new(-5313, 21, 8486), At = Vector3.new(-5313, 60, 8486),
Solve = wakeBoss(Vector3.new(-5400, 40, 8500), 1200, hitAround())
})
add({
Island = "Fountain", Name = "Fountain Wire Repair", Ready = bossReady("Fountain City"),
Key = "FountainQuest", Giver = Vector3.new(5263, 79, 4092), At = Vector3.new(5263, 120, 4092),
Solve = wakeBoss(Vector3.new(5263, 79, 4092), 1800, hitAround(function(p)
return p:GetAttribute("FountainPipeRepairId") == nil
end))
})
add({
Island = "SkyArea2", Name = "Echoes Through the Clouds", Ready = bossReady("Upper Skylands"),
Key = "SkyExp2Quest", Giver = Vector3.new(-7033, 5595, 1356), At = Vector3.new(-7069, 5640, 510),
Solve = wakeBoss(Vector3.new(-7069, 5628, 488), 1500, ringBell)
})
add({
Island = "Pirate Village", Name = "Tavern Brawl", Timed = true,
Key = "BuggyQuest1", Giver = Vector3.new(-1151, 17, 3868), At = Vector3.new(-1123, 45, 4120),
Solve = function(name)
local setup = Secrets.Last(name, "Setup")
local door, bar = setup and setup[1], setup and setup[3]
if typeof(door) ~= "CFrame" or typeof(bar) ~= "CFrame" then return end
local function waitFor(event, seconds)
local deadline = os.clock() + seconds
while isOn() and not Secrets.Last(name, event) and os.clock() < deadline do task.wait(0.1) end
return Secrets.Last(name, event) ~= nil
end
if not setup[7] then
for _, event in ipairs({ "BreachStart", "FightStart", "BrawlersDefeated" }) do
Secrets.Args[name .. "/" .. event] = nil
end
if not Secrets.Go(door.Position - door.LookVector * 7 + Vector3.new(0, 1, 0)) then return end
task.wait(1)
Secrets.Fire(name, "Breach")
if not waitFor("BreachStart", 6) then return end
Secrets.Release()
Secrets.Fire(name, "TakeBreachSpot")
if not waitFor("FightStart", 30) then return end
local deadline = os.clock() + 90
while isOn() and not Secrets.Last(name, "BrawlersDefeated") and os.clock() < deadline do
Secrets.Kill("Tavern Pirate", door.Position, 200, 60)
task.wait(0.3)
end
if not Secrets.Last(name, "BrawlersDefeated") then return end
end
if not Secrets.Go(bar.Position + bar.LookVector * 5 + Vector3.new(0, 2, 0)) then return end
task.wait(1)
Secrets.Fire(name, "ClaimReward")
task.wait(2)
end
})
add({
Island = "Jungle", Name = "The Thieving Monkey", Timed = true,
Key = "JungleQuest", Giver = Vector3.new(-1679, 52, 179), At = Vector3.new(-1500, 40, 0),
Solve = function(name)
Secrets.Args[name .. "/MonkeyLanded"] = nil
Secrets.Args[name .. "/HatDropped"] = nil
local loaded = moment(name)
if loaded then loaded:FireServer("Initialize") end
task.wait(2)
local sent = Secrets.Last(name, "Footprints")
if not sent or type(sent[1]) ~= "table" then return end
local sum, count = Vector3.zero, 0
for _, cf in pairs(sent[1]) do
if typeof(cf) == "CFrame" then sum, count = sum + cf.Position, count + 1 end
end
if count == 0 then return end
local prints = sum / count
if not Secrets.Go(prints + Vector3.new(0, 6, 0)) then return end
task.wait(1)
local trees = Secrets.HitParts(function(p) return (p.Position - prints).Magnitude < 60 end)
table.sort(trees, function(a, b)
return (a.Position - prints).Magnitude < (b.Position - prints).Magnitude
end)
for _, tree in ipairs(trees) do
for _ = 1, 8 do
if not isOn() or Secrets.Last(name, "MonkeyFalling") or Secrets.Last(name, "MonkeyLanded") then break end
local side = Vector3.new(prints.X - tree.Position.X, 0, prints.Z - tree.Position.Z)
side = side.Magnitude > 0.1 and side.Unit or Vector3.new(0, 0, 1)
Secrets.Go(Vector3.new(tree.Position.X, prints.Y + 4, tree.Position.Z) + side * 8)
Secrets.Hit(tree)
task.wait(0.4)
end
end
local deadline = os.clock() + 60
while isOn() and not Secrets.Last(name, "HatDropped") and os.clock() < deadline do
Secrets.Kill("Monkey", prints, 70, 30)
task.wait(0.3)
end
local hat = Secrets.Last(name, "HatDropped")
if not hat or not Secrets.Go(hat[2].Position + Vector3.new(0, 3, 0)) then return end
task.wait(1)
Secrets.Fire(name, "ClaimHat")
task.wait(1)
if not Secrets.Go(Vector3.new(-1679, 52, 179)) then return end
task.wait(0.5)
Secrets.Invoke(name, "ReturnHat")
task.wait(1)
end
})
add({
Island = "Desert", Name = "Prickly Harvest", Timed = true,
Key = "DesertMerchant", Giver = Vector3.new(920, 8, 4210), At = Vector3.new(1066, 60, 4430),
Solve = function(name)
local deadline = os.clock() + 240
while isOn() and not finished(name) and os.clock() < deadline do
local cactus = Secrets.HitParts(function(p)
local model = p:FindFirstAncestorWhichIsA("Model")
while model and model:GetAttribute("TreeType") == nil do
model = model:FindFirstAncestorWhichIsA("Model")
end
return model ~= nil and model:GetAttribute("TreeType") == "Cactus"
end)
local root = rootPart()
if not root then return end
table.sort(cactus, function(a, b)
return (a.Position - root.Position).Magnitude < (b.Position - root.Position).Magnitude
end)
local part = cactus[1]
if part and Secrets.Go(part.Position + Vector3.new(0, 4, 8)) then
for _ = 1, 8 do
if not isOn() or not part:IsDescendantOf(workspace) then break end
Secrets.Hit(part)
task.wait(0.35)
end
end
task.wait(0.3)
end
end
})
add({
Island = "Sky", Name = "Unexpected Guest", Timed = true,
Key = "SkyQuest", Giver = Vector3.new(-5406, 414, -694), At = Vector3.new(-5036, 366, -1232),
Solve = function(name)
local castle = workspace.Map.Sky:FindFirstChild("SkyCastle")
if not castle then return end
local hall = Vector3.new(-5090, 280, -1200)
local function fightUntil(event, seconds)
local deadline = os.clock() + seconds
while isOn() and not Secrets.Last(name, event) and os.clock() < deadline do
Secrets.Kill("", hall, 130, 20)
task.wait(0.3)
end
return Secrets.Last(name, event) ~= nil
end
for _, event in ipairs({ "Cleared", "GuardsSpeak", "AmbushCleared", "VaultOpened" }) do
Secrets.Args[name .. "/" .. event] = nil
end
Secrets.Fire(name, "BreakDoor")
skip(3)
if not fightUntil("Cleared", 90) then return end
for _ = 1, 100 do
if not isOn() or Secrets.Last(name, "GuardsSpeak") then break end
task.wait(0.2)
end
task.wait(1)
Secrets.Fire(name, "CutsceneDone")
if not fightUntil("AmbushCleared", 90) then return end
local letter = castle:FindFirstChild("Letter", true)
if not letter or not Secrets.Go(letter:GetPivot().Position + Vector3.new(0, 4, 0)) then return end
task.wait(0.5)
local code = Secrets.Invoke(name, "ReadLetter")
if type(code) ~= "string" or not Secrets.Go(Vector3.new(-5110, 284, -1231)) then return end
task.wait(0.5)
Secrets.Invoke(name, "InspectVault")
if Secrets.Invoke(name, "TryCode", code) ~= true then return end
task.wait(2.5)
if not Secrets.Go(Vector3.new(-5122, 285, -1244)) then return end
task.wait(0.6)
Secrets.Invoke(name, "TakeChest")
task.wait(1)
end
})
function Secrets.Claim(quest)
if not Secrets.Go(quest.Giver) then return end
task.wait(0.8)
pcall(function()
Net["RF/BonusMomentsGuide"]:InvokeServer("InteractQuestGiver", quest.Key)
end)
end
function Secrets.Run(label)
local progress = Secrets.Progress()
if not progress then return end
local done, total = 0, 0
for _, value in pairs(progress) do
total = total + 1
if value then done = done + 1 end
end
label:SetText(("Secret quests done: %d / %d"):format(done, total))
for _, quest in ipairs(Secrets.Quests) do
if not isOn() then return end
local id = ("Sea1/%s/%s"):format(quest.Island, quest.Name)
if progress[id] == false and os.clock() > (Secrets.Wait[quest.Name] or 0)
and (not quest.Ready or quest.Ready()) then
Secrets.Status = quest.Name
label:SetText(("Secret quests done: %d / %d  |  %s"):format(done, total, quest.Name))
if Secrets.Go(quest.At) then
task.wait(2)
if quest.Timed then
local deadline = os.clock() + 5
while isOn() and not (moment(quest.Name) or {}).Active and os.clock() < deadline do task.wait(0.25) end
if not (moment(quest.Name) or {}).Active then
Secrets.Wait[quest.Name] = os.clock() + 600
Secrets.Release()
return
end
end
local ok, err = pcall(quest.Solve, quest.Name)
if not ok then warn("[Vanta Hub] " .. quest.Name .. ": " .. tostring(err)) end
task.wait(1)
local now = Secrets.Progress()
if now and now[id] then
Secrets.Claim(quest)
elseif not Secrets.Wait[quest.Name] or os.clock() > Secrets.Wait[quest.Name] then
Secrets.Wait[quest.Name] = os.clock() + 300
end
end
Secrets.Release()
return
end
end
if _G.SecretHop and isOn() then
if done >= total and total > 0 then
label:SetText(("Secret quests done: %d / %d  |  all done"):format(done, total))
else
label:SetText(("Secret quests done: %d / %d  |  nothing ready here, changing the server"):format(done, total))
task.wait(5)
if isOn() and _G.SecretHop then
VoidRuntime.Hop()
end
end
end
end
end
GRP_Quests_Secret = t15.Quests:AddLeftGroupbox("Sea 1 Secret Quests")
GRP_Quests_Secret:AddToggle("Auto_Secret_Quests", {
Text = "Auto Secret Quests",
Default = false,
Callback = function(enabled)
_G.AutoSecretQuests = enabled
if not enabled then VoidRuntime.Secrets.Release() end
end
})
GRP_Quests_Secret:AddToggle("Secret_Quest_Hop", {
Text = "Hop When No Quest Is Ready",
Default = false,
Callback = function(enabled)
_G.SecretHop = enabled
end
})
GRP_Quests_Secret:AddToggle("Auto_Close_Dialogue", {
Text = "Auto Close Dialogue",
Default = true,
Callback = function(enabled)
_G.AutoCloseDialogue = enabled
end
})
do
local secretLabel = GRP_Quests_Secret:AddLabel("Secret quests done: -")
spawn(function()
while VoidRuntime.Active ~= false do
task.wait(1)
if _G.AutoSecretQuests and World1 then
pcall(VoidRuntime.Secrets.Run, secretLabel)
end
end
end)
spawn(function()
local dialogue
while VoidRuntime.Active ~= false do
task.wait(0.4)
if _G.AutoCloseDialogue and _G.AutoSecretQuests then
pcall(function()
dialogue = dialogue or require(replicated.DialogueController)
if dialogue.Active then dialogue.close() end
end)
end
end
end)
local list = t15.Quests:AddLeftGroupbox("Quest List")
local todo = list:AddLabel("Ready to do: -")
local later = list:AddLabel("Waiting on a timer or boss: -")
local missing = list:AddLabel("Not in the script yet: -")
spawn(function()
while VoidRuntime.Active ~= false and World1 do
pcall(function()
local Secrets = VoidRuntime.Secrets
local progress = Secrets.Progress()
if not progress then return end
local done, total = 0, 0
for _, value in pairs(progress) do
total = total + 1
if value then done = done + 1 end
end
if not _G.AutoSecretQuests then
secretLabel:SetText(("Secret quests done: %d / %d"):format(done, total))
end
local known, ready, waiting, unknown = {}, {}, {}, {}
for _, quest in ipairs(Secrets.Quests) do
local id = ("Sea1/%s/%s"):format(quest.Island, quest.Name)
known[id] = true
if progress[id] == false then
local open = os.clock() > (Secrets.Wait[quest.Name] or 0) and (not quest.Ready or quest.Ready())
table.insert(open and ready or waiting, quest.Name)
end
end
for id, done in pairs(progress) do
if done == false and not known[id] then
table.insert(unknown, id:match("([^/]+)$"))
end
end
table.sort(unknown)
local function text(names)
return #names > 0 and table.concat(names, ", ") or "none"
end
todo:SetText("Ready to do: " .. text(ready))
later:SetText("Waiting on a timer or boss: " .. text(waiting))
missing:SetText("Not in the script yet: " .. text(unknown))
end)
task.wait(60)
end
end)
end
GRP_Quests_Auto_Quest_Sea_2 = t15.Quests:AddLeftGroupbox("Auto Quest Sea 2")
do
TravelDress = GRP_Quests_Auto_Quest_Sea_2:AddToggle("Auto_Quest_Sea_2", {
Text = "Auto Quest Sea 2",
Default = false,
Callback = function(p164)
_G.TravelDres = p164
end
})
end
spawn(function()
(function()
while wait(_G.TravelDres and Sec or 0.5) do
pcall(function()
if _G.TravelDres then
if plr.Data.Level.Value >= 700 then
if workspace.Map.Ice.Door.CanCollide == true and workspace.Map.Ice.Door.Transparency == 0 then
replicated.Remotes.CommF_:InvokeServer("DressrosaQuestProgress", "Detective")
EquipWeapon("Key")
;(function()
while true do
wait()
_tp(CFrame.new(1347.7124, 37.3751602, -1325.6488))
if _G.TravelDres then
if Root.Position == CFrame.new(1347.7124, 37.3751602, -1325.6488).Position then
break
end
else
break
end
end
end)()
else
if workspace.Map.Ice.Door.CanCollide ~= false then
replicated.Remotes.CommF_:InvokeServer("TravelDressrosa")
return
end
if workspace.Map.Ice.Door.Transparency == 1 then
if Enemies:FindFirstChild("Ice Admiral") then
for _, child in pairs(Enemies:GetChildren()) do
if child.Name == "Ice Admiral" and t9.Alive(child) then
(function()
while true do
task.wait()
t9.Kill(child, _G.TravelDres)
if _G.TravelDres == false then
break
elseif child.Humanoid.Health <= 0 then
break
end
end
end)()
replicated.Remotes.CommF_:InvokeServer("TravelDressrosa")
end
end
else
_tp(CFrame.new(1347.7124, 37.3751602, -1325.6488))
end
else
replicated.Remotes.CommF_:InvokeServer("TravelDressrosa")
end
end
end
end
end)
end
end)()
end)
Zou = GRP_Quests_Auto_Quest_Sea_2:AddToggle("Auto_Quest_Sea_3", {
Text = "Auto Quest Sea 3",
Default = false,
Callback = function(p165)
_G.AutoZou = p165
end
})
GRP_Trevor = t15.Quests:AddLeftGroupbox("Trevor")
GRP_Trevor:AddToggle("Give_Trevor_Fruit", {
Text = "Give Trevor A Fruit",
Default = false,
Callback = function(enabled)
_G.GiveTrevorFruit, VoidRuntime.TrevorTold = enabled, nil
end
})
spawn(function()
local isOn = function() return _G.AutoZou end
while wait(_G.AutoZou and Sec or 0.5) do
if _G.AutoZou and World2 and plr.Data.Level.Value >= 1500 then
pcall(function()
local remote = replicated.Remotes.CommF_
if remote:InvokeServer("BartiloQuestProgress", "Bartilo") ~= 3 then
VoidRuntime.BartiloStep(isOn)
return
elseif not remote:InvokeServer("GetUnlockables").FlamingoAccess and not _G.GiveTrevorFruit then
if not VoidRuntime.TrevorTold then
VoidRuntime.TrevorTold = true
lib:Notify({ Title = "Auto Quest Sea 3", Description = "Trevor wants a fruit worth 1,000,000 or more. Switch on Give Trevor A Fruit to let him have your cheapest one.", Type = "Error", Duration = 12 })
end
task.wait(5)
return
elseif not VoidRuntime.UnlockSwan(isOn) then
task.wait(10)
return
end
local progress = remote:InvokeServer("ZQuestProgress", "Check")
if progress == 1 then
remote:InvokeServer("TravelZou")
task.wait(5)
elseif progress ~= 0 then
t9.FarmBoss("Don Swan", isOn, CFrame.new(2288.8, 15.19, 863.03))
elseif VoidHelpers.nearestMob("rip_indra", workspace.Enemies) then
t9.FarmStep("rip_indra", isOn)
else
remote:InvokeServer("ZQuestProgress", "Begin")
task.wait(2)
end
end)
end
end
end)
GRP_Quests_Tushita_Yama = t15.Quests:AddLeftGroupbox("Tushita + Yama")
Q = GRP_Quests_Tushita_Yama:AddToggle("Auto_Tushita_Sword", {
Text = "Auto Tushita Sword",
Default = false,
Callback = function(p166)
_G.Auto_Tushita = p166
end
})
do
spawn(function()
(function()
while wait(_G.Auto_Tushita and Sec or 0.5) do
pcall(function()
if _G.Auto_Tushita then
if workspace.Map.Turtle:FindFirstChild("TushitaGate") then
if GetBP("Holy Torch") then
EquipWeapon("Holy Torch")
task.wait(1)
;(function()
while true do
task.wait()
_tp(CFrame.new(-10752, 417, -9366))
if _G.Auto_Tushita then
if (CFrame.new(-10752, 417, -9366).Position - plr.Character.HumanoidRootPart.Position).Magnitude <= 10 then
break
end
else
break
end
end
end)()
wait(0.7)
;(function()
while true do
task.wait()
_tp(CFrame.new(-11672, 334, -9474))
if _G.Auto_Tushita then
if (CFrame.new(-11672, 334, -9474).Position - plr.Character.HumanoidRootPart.Position).Magnitude <= 10 then
break
end
else
break
end
end
end)()
wait(0.7)
;(function()
while true do
task.wait()
_tp(CFrame.new(-12132, 521, -10655))
if _G.Auto_Tushita then
if (CFrame.new(-12132, 521, -10655).Position - plr.Character.HumanoidRootPart.Position).Magnitude <= 10 then
break
end
else
break
end
end
end)()
wait(0.7)
;(function()
while true do
task.wait()
_tp(CFrame.new(-13336, 486, -6985))
if _G.Auto_Tushita then
if (CFrame.new(-13336, 486, -6985).Position - plr.Character.HumanoidRootPart.Position).Magnitude <= 10 then
break
end
else
break
end
end
end)()
wait(0.7)
;(function()
while true do
task.wait()
_tp(CFrame.new(-13489, 332, -7925))
if _G.Auto_Tushita then
if (CFrame.new(-13489, 332, -7925).Position - plr.Character.HumanoidRootPart.Position).Magnitude <= 10 then
break
end
else
break
end
end
end)()
else
_tp(CFrame.new(5148.03613, 162.352493, 910.548218))
wait(0.7)
end
else
local Longma = GetConnectionEnemies("Longma")
if Longma then
(function()
while true do
task.wait()
t9.Kill(Longma, _G.Auto_Tushita)
if Longma.Humanoid.Health <= 0 then
break
elseif not _G.Auto_Tushita or not Longma.Parent then
break
end
end
end)()
elseif replicated:FindFirstChild("Longma") then
_tp(replicated:FindFirstChild("Longma").HumanoidRootPart.CFrame * CFrame.new(0, 40, 0))
end
end
end
end)
end
end)()
end)
end
do
Q = GRP_Quests_Tushita_Yama:AddToggle("Auto_Yama_Sword", {
Text = "Auto Yama Sword",
Default = false,
Callback = function(p167)
_G.Auto_Yama = p167
end
})
end
do
spawn(function()
(function()
while wait(_G.Auto_Yama and Sec or 0.5) do
pcall(function()
if _G.Auto_Yama then
if replicated.Remotes.CommF_:InvokeServer("EliteHunter", "Progress") < 30 then
_G.FarmEliteHunt = true
elseif replicated.Remotes.CommF_:InvokeServer("EliteHunter", "Progress") > 30 then
_G.FarmEliteHunt = false
if (workspace.Map.Waterfall.SealedKatana.Handle.Position - plr.Character.HumanoidRootPart.Position).Magnitude >= 20 then
_tp(workspace.Map.Waterfall.SealedKatana.Handle.CFrame)
local Ghost = GetConnectionEnemies("Ghost")
if Ghost then
(function()
while true do
wait()
t9.Kill(Ghost, _G.Auto_Yama)
if Ghost.Humanoid.Health <= 0 then
break
elseif not Ghost.Parent or not _G.Auto_Yama then
break
end
end
end)()
fireclickdetector(workspace.Map.Waterfall.SealedKatana.Handle.ClickDetector)
end
end
end
end
end)
end
end)()
end)
end
GRP_Quests_Skull_Guitars_Misc = t15.Quests:AddLeftGroupbox("Skull Guitars / Misc")
do
local v784 = GRP_Quests_Skull_Guitars_Misc:AddLabel("")
spawn(function()
(function()
while wait(1) do
pcall(function()
if Quest1 == true then
v784:SetText("Quest Number : Quest1")
elseif Quest2 == true then
v784:SetText("Quest Number : Quest2")
elseif Quest3 == true then
v784:SetText("Quest Number : Quest3")
elseif Quest4 == true then
v784:SetText("Quest Number : Quest4")
elseif GetWP("Skull Guitar") then
v784:SetText("Quest Number : Collect!!")
else
v784:SetText("Quest Number : No Quest!!")
end
end)
end
end)()
end)
end
do
GRP_Quests_Skull_Guitars_Misc:AddToggle("Auto_Skull_Guitar", {
Text = "Auto Skull Guitar",
Default = false,
Callback = function(p168)
_G.Auto_Soul_Guitar = p168
end
})
end
do
task.spawn(function()
(function()
while wait(_G.Auto_Soul_Guitar and 0 or 0.5) do
if _G.Auto_Soul_Guitar then
pcall(function()
local v785 = GetConnectionEnemies("Living Zombie")
if v785 then
v785.HumanoidRootPart.CFrame = CFrame.new(-10138.3974609375, 138.6524658203125, 5902.89208984375)
v785.Head.CanCollide = false
v785.Humanoid.Sit = false
v785.HumanoidRootPart.CanCollide = false
v785.Humanoid.JumpPower = 0
v785.Humanoid.WalkSpeed = 0
if v785.Humanoid:FindFirstChild("Animator") then
v785.Humanoid:FindFirstChild("Animator"):Destroy()
end
end
end)
end
end
end)()
end)
end
do
getT = function(p169)
local Rotation
if p169 == 1 then
Rotation = workspace.Map["Haunted Castle"].Tablet.Segment1.Line.Rotation
elseif p169 == 3 then
Rotation = workspace.Map["Haunted Castle"].Tablet.Segment3.Line.Rotation
elseif p169 == 4 then
Rotation = workspace.Map["Haunted Castle"].Tablet.Segment4.Line.Rotation
elseif p169 == 7 then
Rotation = workspace.Map["Haunted Castle"].Tablet.Segment7.Line.Rotation
elseif p169 == 10 then
Rotation = workspace.Map["Haunted Castle"].Tablet.Segment10.Line.Rotation
end
if Rotation then
return Rotation.Z
end
end
end
do
getRT = function(p170)
local Rotation
for _, child in pairs(workspace.Map["Haunted Castle"].Trophies.Quest:GetChildren()) do
if p170 == 1 and child.Name == "Trophy1" and child:FindFirstChild("Handle") then
Rotation = child.Handle.Rotation
elseif p170 == 2 and child.Name == "Trophy2" and child:FindFirstChild("Handle") then
Rotation = child.Handle.Rotation
elseif p170 == 3 and child.Name == "Trophy3" and child:FindFirstChild("Handle") then
Rotation = child.Handle.Rotation
elseif p170 == 4 and child.Name == "Trophy4" and child:FindFirstChild("Handle") then
Rotation = child.Handle.Rotation
elseif p170 == 5 and child.Name == "Trophy5" and child:FindFirstChild("Handle") then
Rotation = child.Handle.Rotation
end
if Rotation then
return Rotation.Z
end
end
end
end
do
GetFirePlacard = function(p171, p172)
if tostring(workspace.Map["Haunted Castle"]["Placard" .. p171][p172].Indicator.BrickColor) ~= "Pearl" then
fireclickdetector(workspace.Map["Haunted Castle"]["Placard" .. p171][p172].ClickDetector)
end
end
end
do
spawn(function()
(function()
repeat
task.wait()
until _G.Auto_Soul_Guitar
end)()
;(function()
while wait(_G.Auto_Soul_Guitar and Sec or 0.5) do
pcall(function()
if _G.Auto_Soul_Guitar and World3 then
replicated.Remotes.CommF_:InvokeServer("gravestoneEvent", 2)
replicated.Remotes.CommF_:InvokeServer("gravestoneEvent", 2, true)
if replicated.Remotes.CommF_:InvokeServer("GuitarPuzzleProgress", "Check") == nil then
_tp(CFrame.new(-8655.0166015625, 141.31669616699219, 6160.0224609375))
replicated.Remotes.CommF_:InvokeServer("gravestoneEvent", 2)
replicated.Remotes.CommF_:InvokeServer("gravestoneEvent", 2, true)
elseif replicated.Remotes.CommF_:InvokeServer("GuitarPuzzleProgress", "Check").Swamp == false then
Quest1 = true
Quest2 = false
Quest3 = false
Quest4 = false
local v790 = GetConnectionEnemies("Living Zombie")
if v790 then
(function()
while true do
task.wait()
t9.Kill(v790, _G.Auto_Soul_Guitar)
if _G.Auto_Soul_Guitar then
if v790.Humanoid.Health <= 0 or not v790.Parent or workspace.Map["Haunted Castle"].SwampWater.Color ~= Color3.fromRGB(117, 0, 0) then
break
end
else
break
end
end
end)()
else
_tp(CFrame.new(-10170.7275390625, 138.6524658203125, 5934.26513671875))
end
elseif replicated.Remotes.CommF_:InvokeServer("GuitarPuzzleProgress", "Check").Gravestones == false then
Quest1 = false
Quest2 = true
Quest3 = false
Quest4 = false
GetFirePlacard("7", "Left")
GetFirePlacard("6", "Left")
GetFirePlacard("5", "Left")
GetFirePlacard("4", "Right")
GetFirePlacard("3", "Left")
GetFirePlacard("2", "Right")
GetFirePlacard("1", "Right")
elseif replicated.Remotes.CommF_:InvokeServer("GuitarPuzzleProgress", "Check").Ghost == false then
replicated.Remotes.CommF_:InvokeServer("GuitarPuzzleProgress", "Ghost")
replicated.Remotes.CommF_:InvokeServer("GuitarPuzzleProgress", "Ghost", true)
elseif replicated.Remotes.CommF_:InvokeServer("GuitarPuzzleProgress", "Check").Trophies == false then
Quest1 = false
Quest2 = false
Quest3 = true
Quest4 = false
_tp(CFrame.new(-9532.8232421875, 6.4716677665710449, 6078.068359375))
local v791, v792
;(function()
repeat
wait()
v792 = getRT(1)
v791 = getT(1)
if v792 and v791 then
fireclickdetector(workspace.Map["Haunted Castle"].Tablet.Segment1:FindFirstChild("ClickDetector"))
end
until v792 == v791
end)()
local v793, v794
;(function()
repeat
wait()
v794 = getRT(2)
v793 = getT(3)
if v794 and v793 then
fireclickdetector(workspace.Map["Haunted Castle"].Tablet.Segment3:FindFirstChild("ClickDetector"))
end
until v794 == v793
end)()
local v795, v796
;(function()
repeat
wait()
v796 = getRT(3)
v795 = getT(4)
if v796 and v795 then
fireclickdetector(workspace.Map["Haunted Castle"].Tablet.Segment4:FindFirstChild("ClickDetector"))
end
until v796 == v795
end)()
local v797, v798
;(function()
repeat
wait()
v798 = getRT(4)
v797 = getT(7)
if v798 and v797 then
fireclickdetector(workspace.Map["Haunted Castle"].Tablet.Segment7:FindFirstChild("ClickDetector"))
end
until v798 == v797
end)()
local v799, v800
;(function()
repeat
wait()
v800 = getRT(5)
v799 = getT(10)
if v800 and v799 then
fireclickdetector(workspace.Map["Haunted Castle"].Tablet.Segment10:FindFirstChild("ClickDetector"))
end
until v800 == v799
end)()
;(function()
while true do
wait()
fireclickdetector(workspace.Map["Haunted Castle"].Tablet.Segment2:FindFirstChild("ClickDetector"))
fireclickdetector(workspace.Map["Haunted Castle"].Tablet.Segment5:FindFirstChild("ClickDetector"))
fireclickdetector(workspace.Map["Haunted Castle"].Tablet.Segment6:FindFirstChild("ClickDetector"))
fireclickdetector(workspace.Map["Haunted Castle"].Tablet.Segment8:FindFirstChild("ClickDetector"))
fireclickdetector(workspace.Map["Haunted Castle"].Tablet.Segment9:FindFirstChild("ClickDetector"))
if workspace.Map["Haunted Castle"].Tablet.Segment2.Line.Rotation.Z == 0 then
break
elseif workspace.Map["Haunted Castle"].Tablet.Segment5.Line.Rotation.Z == 0 or workspace.Map["Haunted Castle"].Tablet.Segment6.Line.Rotation.Z == 0 or workspace.Map["Haunted Castle"].Tablet.Segment8.Line.Rotation.Z == 0 or workspace.Map["Haunted Castle"].Tablet.Segment9.Line.Rotation.Z == 0 then
break
end
end
end)()
elseif replicated.Remotes.CommF_:InvokeServer("GuitarPuzzleProgress", "Check").Pipes == false then
Quest1 = false
Quest2 = false
Quest3 = false
Quest4 = true
_tp(workspace.Map["Haunted Castle"]["Lab Puzzle"].ColorFloor.Model.Part3.CFrame)
fireclickdetector(workspace.Map["Haunted Castle"]["Lab Puzzle"].ColorFloor.Model.Part3.ClickDetector)
_tp(workspace.Map["Haunted Castle"]["Lab Puzzle"].ColorFloor.Model.Part4.CFrame)
fireclickdetector(workspace.Map["Haunted Castle"]["Lab Puzzle"].ColorFloor.Model.Part4.ClickDetector)
fireclickdetector(workspace.Map["Haunted Castle"]["Lab Puzzle"].ColorFloor.Model.Part4.ClickDetector)
fireclickdetector(workspace.Map["Haunted Castle"]["Lab Puzzle"].ColorFloor.Model.Part4.ClickDetector)
_tp(workspace.Map["Haunted Castle"]["Lab Puzzle"].ColorFloor.Model.Part6.CFrame)
fireclickdetector(workspace.Map["Haunted Castle"]["Lab Puzzle"].ColorFloor.Model.Part6.ClickDetector)
fireclickdetector(workspace.Map["Haunted Castle"]["Lab Puzzle"].ColorFloor.Model.Part6.ClickDetector)
_tp(workspace.Map["Haunted Castle"]["Lab Puzzle"].ColorFloor.Model.Part8.CFrame)
fireclickdetector(workspace.Map["Haunted Castle"]["Lab Puzzle"].ColorFloor.Model.Part8.ClickDetector)
_tp(workspace.Map["Haunted Castle"]["Lab Puzzle"].ColorFloor.Model.Part10.CFrame)
fireclickdetector(workspace.Map["Haunted Castle"]["Lab Puzzle"].ColorFloor.Model.Part10.ClickDetector)
fireclickdetector(workspace.Map["Haunted Castle"]["Lab Puzzle"].ColorFloor.Model.Part10.ClickDetector)
fireclickdetector(workspace.Map["Haunted Castle"]["Lab Puzzle"].ColorFloor.Model.Part10.ClickDetector)
end
end
end)
end
end)()
end)
end
do
GRP_Quests_Skull_Guitars_Misc:AddToggle("Auto_Farm_Material_Skull_Guitar", {
Text = "Auto Farm Material Skull Guitar",
Default = false,
Callback = function(p173)
_G.AutoMatSoul = p173
end
})
end
spawn(function()
(function()
while wait(_G.AutoMatSoul and Sec or 0.5) do
pcall(function()
if _G.AutoMatSoul and GetWP("Skull Guitar") == false then
if GetM("Bones") >= 500 and GetM("Ectoplasm") >= 250 and GetM("Dark Fragment") >= 1 then
replicated.Remotes.CommF_:InvokeServer("soulGuitarBuy", true)
elseif not (GetM("Ectoplasm") <= 250) then
if GetM("Dark Fragment") < 1 then
if _G.AutoMatSoul and World2 then
local Darkbeard = GetConnectionEnemies("Darkbeard")
if Darkbeard then
(function()
while true do
task.wait()
t9.Kill(Darkbeard, _G.AutoMatSoul)
if _G.AutoMatSoul then
break
elseif Darkbeard.Humanoid.Health <= 0 then
break
end
end
end)()
else
_tp(CFrame.new(3798.4575195313, 13.826690673828, -3399.806640625))
end
else
replicated.Remotes.CommF_:InvokeServer("TravelDressrosa")
end
if not GetConnectionEnemies("Darkbeard") then
Hop()
end
elseif GetM("Bones") <= 500 then
if _G.AutoMatSoul and World3 then
local v802 = GetConnectionEnemies({
"Reborn Skeleton",
"Living Zombie",
"Demonic Soul",
"Posessed Mummy"
})
if v802 then
(function()
while true do
task.wait()
t9.Kill(v802, _G.AutoMatSoul)
if _G.AutoMatSoul then
if v802.Humanoid.Health <= 0 or not v802.Parent or v802.Humanoid.Health <= 0 then
break
end
else
break
end
end
end)()
else
_tp(CFrame.new(-9504.8564453125, 172.14292907714844, 6057.259765625))
end
else
replicated.Remotes.CommF_:InvokeServer("TravelZou")
end
end
elseif _G.AutoMatSoul and World2 then
t9.FarmStep({ "Ship Deckhand", "Ship Engineer", "Ship Steward", "Ship Officer" }, function()
return _G.AutoMatSoul
end)
else
replicated.Remotes.CommF_:InvokeServer("TravelDressrosa")
end
end
end)
end
end)()
end)
GRP_Quests_Cursed_Dual_Katana = t15.Quests:AddLeftGroupbox("Cursed Dual Katana")
do
local v804 = GRP_Quests_Cursed_Dual_Katana:AddLabel("Quest Numbers :")
spawn(function()
(function()
while wait(2) do
if QuestYama_1 == true then
v804:SetText("Quest Numbers : yama quest 1")
elseif QuestYama_2 == true then
v804:SetText("Quest Numbers : yama quest 2")
elseif QuestYama_3 == true then
v804:SetText("Quest Numbers : yama quest 3")
elseif QuestTushita_1 == true then
v804:SetText("Quest Numbers : tushita quest 1")
elseif QuestTushita_2 == true then
v804:SetText("Quest Numbers : tushita quest 2")
elseif GetWP("Cursed Dual Katana") then
v804:SetText("Quest Numbers : CDK done!!")
end
end
end)()
end)
end
do
Q = GRP_Quests_Cursed_Dual_Katana:AddToggle("Auto_Get_CDK_[_Last_Quest_]", {
Text = "Auto Get CDK [ Last Quest ]",
Default = false,
Callback = function(p174)
_G.CDK = p174
end
})
end
do
spawn(function()
if wait(Sec) then
(function()
repeat
pcall(function()
if _G.CDK then
replicated.Remotes.CommF_:InvokeServer("CDKQuest", "Progress", "Good")
replicated.Remotes.CommF_:InvokeServer("CDKQuest", "Progress", "Evil")
replicated.Remotes.CommF_:InvokeServer("CDKQuest", "StartTrial", "Boss")
local v805 = GetConnectionEnemies("Cursed Skeleton Boss")
if v805 then
(function()
repeat
wait()
if plr.Character:FindFirstChild("Yama") then
EquipWeapon("Yama")
else
if plr.Backpack:FindFirstChild("Yama") then
EquipWeapon("Yama")
_tp(v805.HumanoidRootPart.CFrame * CFrame.new(0, 20, 0))
if not _G.CDK or not v805.Parent or v805.Humanoid.Health <= 0 then
break
end
end
if plr.Character:FindFirstChild("Tushita") then
EquipWeapon("Tushita")
elseif plr.Backpack:FindFirstChild("Tushita") then
EquipWeapon("Tushita")
_tp(v805.HumanoidRootPart.CFrame * CFrame.new(0, 20, 0))
if not _G.CDK or not v805.Parent or v805.Humanoid.Health <= 0 then
break
end
end
end
_tp(v805.HumanoidRootPart.CFrame * CFrame.new(0, 20, 0))
until not _G.CDK or not v805.Parent or v805.Humanoid.Health <= 0
end)()
else
_tp(CFrame.new(-12318.193359375, 601.95184326171875, -6538.662109375))
wait(0.5)
_tp(workspace.Map.Turtle.Cursed.BossDoor.CFrame)
end
end
end)
until not wait(_G.CDK and Sec or 0.5)
end)()
end
end)
end
Q = GRP_Quests_Cursed_Dual_Katana:AddToggle("Auto_Yama_CDK", {
Text = "Auto Yama CDK",
Default = false,
Callback = function(p175)
_G.CDK_YM = p175
end
})
do
spawn(function()
(function()
while wait(_G.CDK_YM and 0 or 0.5) do
pcall(function()
if _G.CDK_YM then
if tostring(replicated.Remotes.CommF_:InvokeServer("CDKQuest", "OpenDoor")) ~= "opened" then
replicated.Remotes.CommF_:InvokeServer("CDKQuest", "OpenDoor")
replicated.Remotes.CommF_:InvokeServer("CDKQuest", "OpenDoor", true)
elseif replicated.Remotes.CommF_:InvokeServer("CDKQuest", "Progress").Finished == nil then
replicated.Remotes.CommF_:InvokeServer("CDKQuest", "StartTrial", "Evil")
replicated.Remotes.CommF_:InvokeServer("CDKQuest", "StartTrial", "Evil")
elseif replicated.Remotes.CommF_:InvokeServer("CDKQuest", "Progress").Finished == false then
if tonumber(replicated.Remotes.CommF_:InvokeServer("CDKQuest", "Progress").Evil) == -3 then
QuestYama_1 = true
QuestYama_2 = false
QuestYama_3 = false
;(function()
repeat
task.wait()
if workspace.Enemies:FindFirstChild("Forest Pirate") then
if GetConnectionEnemies("Forest Pirate") then
_tp(workspace.Enemies:FindFirstChild("Forest Pirate").HumanoidRootPart.CFrame)
end
else
_tp(CFrame.new(-13223.521484375, 428.19381713867188, -7766.06787109375))
end
until not (tonumber(replicated.Remotes.CommF_:InvokeServer("CDKQuest", "Progress").Evil) ~= 1 and _G.CDK_YM)
end)()
elseif tonumber(replicated.Remotes.CommF_:InvokeServer("CDKQuest", "Progress").Evil) == -4 then
QuestYama_1 = false
QuestYama_2 = true
QuestYama_3 = false
for _, child in pairs(game:GetService("Players").LocalPlayer.QuestHaze:GetChildren()) do
for k, v1 in pairs(t7) do
if string.find(k, child.Name) and child.Value > 0 then
if (v1.Position - Root.Position).Magnitude <= 1000 then
if workspace.Enemies:FindFirstChild(k) then
for _, child2 in pairs(workspace.Enemies:GetChildren()) do
if child2:FindFirstChild("HumanoidRootPart") and child2:FindFirstChild("Humanoid") and child2:FindFirstChild("Humanoid").Health > 0 and child2:FindFirstChild("HazeESP") then
(function()
while true do
wait()
t9.Kill(child2, _G.CDK_YM)
if _G.CDK_YM then
if tonumber(replicated.Remotes.CommF_:InvokeServer("CDKQuest", "Progress").Evil) == 2 or not child2:FindFirstChild("HazeESP") or child2.Humanoid.Health <= 0 then
break
end
else
break
end
end
end)()
end
end
continue
end
end
_tp(v1)
end
end
end
elseif tonumber(replicated.Remotes.CommF_:InvokeServer("CDKQuest", "Progress").Evil) == -5 then
QuestYama_1 = false
QuestYama_2 = false
QuestYama_3 = true
if workspace.Map:FindFirstChild("HellDimension") and (Root.Position - workspace.Map.HellDimension.Spawn.Position).Magnitude <= 1000 then
for k in pairs(workspace.Map.HellDimension.Exit:GetChildren()) do
if tonumber(k) == 2 then
(function()
while true do
task.wait()
Root.CFrame = workspace.Map.HellDimension.Exit.CFrame
if _G.CDK_YM then
if tonumber(replicated.Remotes.CommF_:InvokeServer("CDKQuest", "Progress").Evil) == 3 then
break
end
else
break
end
end
end)()
end
end
EquipWeapon(_G.SelectWeapon)
if tonumber(replicated.Remotes.CommF_:InvokeServer("CDKQuest", "Progress").Evil) ~= 3 then
(function()
while true do
task.wait()
;(function()
repeat
task.wait()
_tp(workspace.Map.HellDimension.Torch1.Particles.CFrame)
for _, descendant in pairs(workspace.Map.HellDimension:GetDescendants()) do
if descendant:IsA("ProximityPrompt") then
fireproximityprompt(descendant)
end
end
until (workspace.Map.HellDimension.Torch1.Particles.Position - Root.Position).Magnitude < 5
end)()
wait(2)
_G.T1Yama = true
if _G.CDK_YM and not _G.T1Yama then
if tonumber(replicated.Remotes.CommF_:InvokeServer("CDKQuest", "Progress").Evil) ~= 3 then
continue
end
end
break
end
end)()
;(function()
while true do
task.wait()
;(function()
repeat
task.wait()
_tp(workspace.Map.HellDimension.Torch2.Particles.CFrame)
for _, descendant in pairs(workspace.Map.HellDimension:GetDescendants()) do
if descendant:IsA("ProximityPrompt") then
fireproximityprompt(descendant)
end
end
until (workspace.Map.HellDimension.Torch2.Particles.Position - Root.Position).Magnitude < 5
end)()
wait(2)
_G.T2Yama = true
if not (_G.T2Yama or _G.CDK_YM == false) then
if tonumber(replicated.Remotes.CommF_:InvokeServer("CDKQuest", "Progress").Evil) ~= 3 then
continue
end
end
break
end
end)()
;(function()
while true do
wait()
;(function()
repeat
task.wait()
_tp(workspace.Map.HellDimension.Torch3.Particles.CFrame)
for _, descendant in pairs(workspace.Map.HellDimension:GetDescendants()) do
if descendant:IsA("ProximityPrompt") then
fireproximityprompt(descendant)
end
end
until (workspace.Map.HellDimension.Torch3.Particles.Position - Root.Position).Magnitude < 5
end)()
wait(2)
_G.T3Yama = true
if not (_G.T3Yama or _G.CDK_YM == false) then
if tonumber(replicated.Remotes.CommF_:InvokeServer("CDKQuest", "Progress").Evil) ~= 3 then
continue
end
end
break
end
end)()
end
for _, child in pairs(workspace.Enemies:GetChildren()) do
if (child:FindFirstChild("HumanoidRootPart").Position - workspace.Map.HellDimension.Spawn.Position).Magnitude <= 300 then
if child:FindFirstChild("HumanoidRootPart") and child:FindFirstChild("Humanoid") and child:FindFirstChild("Humanoid").Health > 0 then
(function()
while true do
task.wait()
t9.Kill(child, _G.CDK_YM)
if _G.CDK_YM and not (child.Humanoid.Health <= 0) and child.Parent then
if tonumber(replicated.Remotes.CommF_:InvokeServer("CDKQuest", "Progress").Evil) == 3 then
break
end
else
break
end
end
end)()
end
end
end
end
end
end
end
end)
end
end)()
end)
end
do
spawn(function()
(function()
while wait(_G.CDK_YM and 0 or 0.5) do
pcall(function()
if _G.CDK_YM then
if tonumber(replicated.Remotes.CommF_:InvokeServer("CDKQuest", "Progress").Evil) == -5 then
if not workspace.Map:FindFirstChild("HellDimension") or (Root.Position - workspace.Map.HellDimension.Spawn.Position).Magnitude > 1000 then
local v821 = GetConnectionEnemies("Soul Reaper")
if v821 then
(function()
while true do
task.wait()
_tp(v821.HumanoidRootPart.CFrame)
if not (v821.Humanoid.Health <= 0) and _G.CDK_YM and v821.Parent then
if tonumber(replicated.Remotes.CommF_:InvokeServer("CDKQuest", "Progress").Evil) ~= 3 then
if not workspace.Map:FindFirstChild("HellDimension") or not ((Root.Position - workspace.Map.HellDimension.Spawn.Position).Magnitude <= 1000) then
continue
end
end
break
end
break
end
end)()
elseif plr.Backpack:FindFirstChild("Hallow Essence") then
(function()
repeat
_tp(CFrame.new(-8932.322265625, 146.83154296875, 6062.55078125))
task.wait()
until (CFrame.new(-8932.322265625, 146.83154296875, 6062.55078125).Position - Root.Position).Magnitude <= 8
end)()
EquipWeapon("Hallow Essence")
else
if plr.Character:FindFirstChild("Hallow Essence") then
(function()
repeat
_tp(CFrame.new(-8932.322265625, 146.83154296875, 6062.55078125))
task.wait()
until (CFrame.new(-8932.322265625, 146.83154296875, 6062.55078125).Position - Root.Position).Magnitude <= 8
end)()
EquipWeapon("Hallow Essence")
return
end
local ok4 = not replicated:FindFirstChild("Soul Reaper")
if not ok4 then
ok4 = not (replicated:FindFirstChild("Soul Reaper").Humanoid.Health > 0)
end
if ok4 then
if not (replicated.Remotes.CommF_:InvokeServer("Bones", "Check") < 50) then
replicated.Remotes.CommF_:InvokeServer("Bones", "Buy", 1, 1)
return
end
if workspace.Enemies:FindFirstChild("Soul Reaper") then
replicated.Remotes.CommF_:InvokeServer("Bones", "Buy", 1, 1)
else
if replicated:FindFirstChild("Soul Reaper") then
replicated.Remotes.CommF_:InvokeServer("Bones", "Buy", 1, 1)
return
end
if workspace.Map:FindFirstChild("HellDimension") then
replicated.Remotes.CommF_:InvokeServer("Bones", "Buy", 1, 1)
return
end
local ok = workspace.Enemies:FindFirstChild("Reborn Skeleton")
if not ok then
ok = workspace.Enemies:FindFirstChild("Living Zombie")
end
local ok2 = ok
if not ok2 then
ok2 = workspace.Enemies:FindFirstChild("Domenic Soul")
end
local ok3 = ok2
if not ok3 then
ok3 = not not workspace.Enemies:FindFirstChild("Posessed Mummy")
end
if ok3 then
for _, child in pairs(workspace.Enemies:GetChildren()) do
if (child.Name == "Reborn Skeleton" or child.Name == "Living Zombie" or child.Name == "Demonic Soul" or child.Name == "Posessed Mummy") and child:FindFirstChild("HumanoidRootPart") and child:FindFirstChild("Humanoid") and child:FindFirstChild("Humanoid").Health > 0 then
(function()
while true do
task.wait()
t9.Kill(child, _G.CDK_YM)
if _G.CDK_YM then
if child.Humanoid.Health <= 0 or not child.Parent then
break
end
else
break
end
end
end)()
end
end
else
_tp(CFrame.new(-9515.2255859375, 164.0062255859375, 5785.38330078125))
end
end
else
_tp(replicated:FindFirstChild("Soul Reaper").HumanoidRootPart.CFrame)
end
end
end
end
end
end)
end
end)()
end)
end
Q = GRP_Quests_Cursed_Dual_Katana:AddToggle("Auto_Tushita_CDK", {
Text = "Auto Tushita CDK",
Default = false,
Callback = function(p176)
_G.CDK_TS = p176
end
})
spawn(function()
(function()
while wait(_G.CDK_TS and 0 or 0.5) do
pcall(function()
if _G.CDK_TS then
if tostring(replicated.Remotes.CommF_:InvokeServer("CDKQuest", "OpenDoor")) ~= "opened" then
wait(0.7)
replicated.Remotes.CommF_:InvokeServer("CDKQuest", "OpenDoor")
wait(0.3)
replicated.Remotes.CommF_:InvokeServer("CDKQuest", "OpenDoor", true)
elseif replicated.Remotes.CommF_:InvokeServer("CDKQuest", "Progress").Finished == nil then
replicated.Remotes.CommF_:InvokeServer("CDKQuest", "StartTrial", "Good")
elseif replicated.Remotes.CommF_:InvokeServer("CDKQuest", "Progress").Finished == false then
if tonumber(replicated.Remotes.CommF_:InvokeServer("CDKQuest", "Progress").Good) == -3 then
QuestTushita_1 = true
QuestTushita_2 = false
QuestTushita_3 = false
;(function()
while true do
wait()
_tp(CFrame.new(-4602.5107421875, 16.446542739868164, -2880.998046875))
if not ((CFrame.new(-4602.5107421875, 16.446542739868164, -2880.998046875).Position - game:GetService("Players").LocalPlayer.Character.HumanoidRootPart.Position).Magnitude <= 3) and _G.CDK_TS then
if tonumber(replicated.Remotes.CommF_:InvokeServer("CDKQuest", "Progress").Good) == 1 then
break
end
else
break
end
end
end)()
if (CFrame.new(-4602.5107421875, 16.446542739868164, -2880.998046875).Position - game:GetService("Players").LocalPlayer.Character.HumanoidRootPart.Position).Magnitude <= 10 then
wait(0.7)
replicated.Remotes.CommF_:InvokeServer("CDKQuest", "BoatQuest", workspace.NPCs:FindFirstChild("Luxury Boat Dealer"), "Check")
wait(0.5)
replicated.Remotes.CommF_:InvokeServer("CDKQuest", "BoatQuest", workspace.NPCs:FindFirstChild("Luxury Boat Dealer"))
end
wait(1)
;(function()
while true do
wait()
_tp(CFrame.new(4001.185302734375, 10.089399337768555, -2654.86328125))
if not ((CFrame.new(4001.185302734375, 10.089399337768555, -2654.86328125).Position - game:GetService("Players").LocalPlayer.Character.HumanoidRootPart.Position).Magnitude <= 3) and _G.CDK_TS then
if tonumber(replicated.Remotes.CommF_:InvokeServer("CDKQuest", "Progress").Good) == 1 then
break
end
else
break
end
end
end)()
if (CFrame.new(4001.185302734375, 10.089399337768555, -2654.86328125).Position - game:GetService("Players").LocalPlayer.Character.HumanoidRootPart.Position).Magnitude <= 10 then
wait(0.7)
replicated.Remotes.CommF_:InvokeServer("CDKQuest", "BoatQuest", workspace.NPCs:FindFirstChild("Luxury Boat Dealer"), "Check")
wait(0.5)
replicated.Remotes.CommF_:InvokeServer("CDKQuest", "BoatQuest", workspace.NPCs:FindFirstChild("Luxury Boat Dealer"))
end
wait(1)
;(function()
while true do
wait()
_tp(CFrame.new(-9530.763671875, 7.245208740234375, -8375.5087890625))
if not ((CFrame.new(-9530.763671875, 7.245208740234375, -8375.5087890625).Position - game:GetService("Players").LocalPlayer.Character.HumanoidRootPart.Position).Magnitude <= 3) and _G.CDK_TS then
if tonumber(replicated.Remotes.CommF_:InvokeServer("CDKQuest", "Progress").Good) == 1 then
break
end
else
break
end
end
end)()
if (CFrame.new(-9530.763671875, 7.245208740234375, -8375.5087890625).Position - game:GetService("Players").LocalPlayer.Character.HumanoidRootPart.Position).Magnitude <= 10 then
wait(0.7)
replicated.Remotes.CommF_:InvokeServer("CDKQuest", "BoatQuest", workspace.NPCs:FindFirstChild("Luxury Boat Dealer"), "Check")
wait(0.5)
replicated.Remotes.CommF_:InvokeServer("CDKQuest", "BoatQuest", workspace.NPCs:FindFirstChild("Luxury Boat Dealer"))
end
wait(1)
elseif tonumber(replicated.Remotes.CommF_:InvokeServer("CDKQuest", "Progress").Good) == -4 then
QuestTushita_1 = false
QuestTushita_2 = true
QuestTushita_3 = false
;(function()
while true do
wait()
_G.AutoRaidCastle = true
if _G.CDK_TS then
if tonumber(replicated.Remotes.CommF_:InvokeServer("CDKQuest", "Progress").Good) == 2 then
break
end
else
break
end
end
end)()
_G.AutoRaidCastle = false
elseif tonumber(replicated.Remotes.CommF_:InvokeServer("CDKQuest", "Progress").Good) == -5 then
QuestTushita_1 = false
QuestTushita_2 = false
QuestTushita_3 = true
if workspace.Enemies:FindFirstChild("Cake Queen") then
for _, child in pairs(workspace.Enemies:GetChildren()) do
if child.Name == "Cake Queen" and child:FindFirstChild("Humanoid") and child:FindFirstChild("HumanoidRootPart") and child.Humanoid.Health > 0 then
(function()
while true do
wait()
t9.Kill(child, _G.CDK_TS)
if _G.CDK_TS and child.Parent and not (child.Humanoid.Health <= 0) then
if tonumber(replicated.Remotes.CommF_:InvokeServer("CDKQuest", "Progress").Good) == 3 then
break
end
else
break
end
end
end)()
end
end
else
local ok = not replicated:FindFirstChild("Cake Queen")
if not ok then
ok = not (replicated:FindFirstChild("Cake Queen").Humanoid.Health > 0)
end
if ok then
if (game.Players.LocalPlayer.Character.HumanoidRootPart.Position - workspace.Map.HeavenlyDimension.Spawn.Position).Magnitude <= 1000 then
for k in pairs(workspace.Map.HeavenlyDimension.Exit:GetChildren()) do
Ex = k
end
if Ex == 2 then
(function()
while true do
wait()
game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = workspace.Map.HeavenlyDimension.Exit.CFrame
if _G.CDK_TS then
if tonumber(replicated.Remotes.CommF_:InvokeServer("CDKQuest", "Progress").Good) == 3 then
break
end
else
break
end
end
end)()
end
;(function()
repeat
wait()
;(function()
repeat
wait()
_tp(CFrame.new(-22529.6171875, 5275.77392578125, 3873.5712890625))
for _, descendant in pairs(workspace.Map.HeavenlyDimension:GetDescendants()) do
if descendant:IsA("ProximityPrompt") then
fireproximityprompt(descendant)
end
end
until (CFrame.new(-22529.6171875, 5275.77392578125, 3873.5712890625).Position - game.Players.LocalPlayer.Character.HumanoidRootPart.Position).Magnitude < 5
end)()
wait(2)
_G.DoneT1 = true
until not _G.CDK_TS or _G.DoneT1
end)()
;(function()
repeat
wait()
;(function()
repeat
wait()
_tp(CFrame.new(-22637.291015625, 5281.365234375, 3749.28857421875))
for _, descendant in pairs(workspace.Map.HeavenlyDimension:GetDescendants()) do
if descendant:IsA("ProximityPrompt") then
fireproximityprompt(descendant)
end
end
until (CFrame.new(-22637.291015625, 5281.365234375, 3749.28857421875).Position - game.Players.LocalPlayer.Character.HumanoidRootPart.Position).Magnitude < 5
end)()
wait(2)
_G.DoneT2 = true
until _G.DoneT2 or _G.CDK_TS == false
end)()
;(function()
repeat
wait()
;(function()
repeat
task.wait()
_tp(CFrame.new(-22791.14453125, 5277.16552734375, 3764.570068359375))
for _, descendant in pairs(workspace.Map.HeavenlyDimension:GetDescendants()) do
if descendant:IsA("ProximityPrompt") then
fireproximityprompt(descendant)
end
end
until (CFrame.new(-22791.14453125, 5277.16552734375, 3764.570068359375).Position - game.Players.LocalPlayer.Character.HumanoidRootPart.Position).Magnitude < 5
end)()
wait(2)
_G.DoneT3 = true
until _G.DoneT3 or _G.CDK_TS == false
end)()
for _, child in pairs(workspace.Enemies:GetChildren()) do
if (child:FindFirstChild("HumanoidRootPart").Position - CFrame.new(-22695.7012, 5270.93652, 3814.42847, 0.11794927, 3.32185834e-08, 0.99301964, -8.73070718e-08, 1, -2.30819008e-08, -0.99301964, -8.3975138e-08, 0.11794927).Position).Magnitude <= 300 and child:FindFirstChild("HumanoidRootPart") and child:FindFirstChild("Humanoid") and child:FindFirstChild("Humanoid").Health > 0 then
(function()
while true do
wait()
t9.Kill(child, _G.CDK_TS)
if _G.CDK_TS then
if child.Humanoid.Health <= 0 or not child.Parent then
break
end
else
break
end
end
end)()
end
end
end
else
_tp(replicated:FindFirstChild("Cake Queen").HumanoidRootPart.CFrame * CFrame.new(0, 30, 0))
end
end
end
end
end
end)
end
end)()
end)
GRP_Quests_True_Triple_Katana_Sword = t15.Quests:AddLeftGroupbox("True Triple Katana Sword")
do
GRP_Quests_True_Triple_Katana_Sword:AddButton({
Text = "Buy Legendary Sword",
Func = function()
for i = 1, 3 do
replicated.Remotes.CommF_:InvokeServer("LegendarySwordDealer", tostring(i))
task.wait(0.3)
end
end
})
end
do
GRP_Quests_True_Triple_Katana_Sword:AddButton({
Text = "Buy True Triple Katana Sword",
Func = function()
replicated.Remotes.CommF_:InvokeServer("MysteriousMan", "2")
end
})
end
do
Q = GRP_Quests_True_Triple_Katana_Sword:AddToggle("Tween_to_Legendary_Sword_Dealer", {
Text = "Tween to Legendary Sword Dealer",
Default = false,
Callback = function(p177)
_G.Tp_LgS = p177
end
})
end
spawn(function()
(function()
while wait(_G.Tp_LgS and Sec or 0.5) do
if _G.Tp_LgS then
pcall(function()
for _, child in pairs(replicated.NPCs:GetChildren()) do
if child.Name == "Legendary Sword Dealer " then
_tp(child.HumanoidRootPart.CFrame)
end
end
end)
end
end
end)()
end)
do
local SWORDS = { "Shisui", "Saddi", "Wando" }
local status = GRP_Quests_True_Triple_Katana_Sword:AddLabel("Status: Off")
local goneSince
GRP_Quests_True_Triple_Katana_Sword:AddToggle("Auto_True_Triple_Katana", {
Text = "Auto True Triple Katana",
Default = false,
Callback = function(enabled)
_G.AutoTTK, goneSince = enabled, nil
end
})
GRP_Quests_True_Triple_Katana_Sword:AddToggle("TTK_Hop", {
Text = "Hop When The Dealer Is Not Here",
Default = false,
Callback = function(enabled)
_G.TTKHop = enabled
end
})
local function isOn()
return _G.AutoTTK and VoidRuntime.Active ~= false
end
local function npcAt(start)
for _, folder in ipairs({ workspace.NPCs, replicated.NPCs }) do
for _, npc in ipairs(folder:GetChildren()) do
if npc:IsA("Model") and npc.Name:sub(1, #start) == start then
return npc:GetPivot().Position
end
end
end
end
local function owned()
local have = {}
for _, item in ipairs(VoidRuntime.Inventory()) do
have[item.Name] = item
end
return have
end
local function step()
if not World2 then
return "This only works in the Second Sea"
end
local have = owned()
if have["True Triple Katana"] then
return "Done, you own True Triple Katana"
end
local missing = {}
for _, name in ipairs(SWORDS) do
if not have[name] then
table.insert(missing, name)
end
end
if #missing == 0 then
local man = npcAt("Mysterious Man")
if man and VoidRuntime.Nav.Goto(CFrame.new(man + Vector3.new(0, 3, 0)), isOn, 240) then
local answer = replicated.Remotes.CommF_:InvokeServer("MysteriousMan", "1")
if answer == 0 then
answer = replicated.Remotes.CommF_:InvokeServer("MysteriousMan", "2")
VoidRuntime.InventoryCache = nil
task.wait(3)
return "The Mysterious Man says: " .. tostring(answer)
end
task.wait(20)
return answer == -1 and "Done, you own True Triple Katana" or "He says go away: train the mastery of Shisui, Saddi and Wando first"
end
return "Flying to the Mysterious Man"
end
local dealer = npcAt("Legendary Sword Dealer")
if not dealer then
goneSince = goneSince or os.clock()
if _G.TTKHop and os.clock() - goneSince > 8 then
VoidRuntime.Hop()
end
return "The dealer is not here. Still needed: " .. table.concat(missing, ", ")
end
goneSince = nil
if VoidRuntime.Nav.Goto(CFrame.new(dealer + Vector3.new(0, 3, 0)), isOn, 240) then
local offered = replicated.Remotes.CommF_:InvokeServer("LegendarySwordDealer", "1")
if type(offered) == "string" and not have[offered] then
local answer = replicated.Remotes.CommF_:InvokeServer("LegendarySwordDealer", "2")
VoidRuntime.InventoryCache = nil
task.wait(4)
return answer == 1 and "Bought " .. offered or answer == 0 and "Not enough Beli for " .. offered .. " ($2,000,000)" or "The dealer did not sell " .. offered
end
if _G.TTKHop then
VoidRuntime.Hop()
end
task.wait(10)
return offered and ("The dealer has %s, you own it already"):format(tostring(offered)) or "The dealer is gone"
end
return "Flying to the dealer"
end
task.spawn(function()
while VoidRuntime.Active ~= false do
if _G.AutoTTK then
local ok, text = pcall(step)
status:SetText("Status: " .. (ok and text or "Retrying"))
task.wait(1)
else
status:SetText("Status: Off")
task.wait(0.5)
end
end
end)
end
GRP_Quests_Pole_God_Enal_s = t15.Quests:AddLeftGroupbox("Pole / God Enal's")
Q = GRP_Quests_Pole_God_Enal_s:AddToggle("Auto_Pole_V1", {
Text = "Auto Pole V1",
Default = false,
Callback = function(p178)
_G.AutoPole = p178
end
})
spawn(function()
(function()
while wait(_G.AutoPole and Sec or 0.5) do
if _G.AutoPole then
pcall(function()
local v843 = GetConnectionEnemies("Thunder God")
if v843 then
(function()
while true do
task.wait()
t9.Kill(v843, _G.AutoPole)
if _G.AutoPole then
if not v843.Parent or v843.Humanoid.Health <= 0 then
break
end
else
break
end
end
end)()
else
_tp(CFrame.new(-7994.984375, 5761.025390625, -2088.6479492188))
end
end)
end
end
end)()
end)
Q = GRP_Quests_Pole_God_Enal_s:AddToggle("Auto_Pole_V2_[Beta]", {
Text = "Auto Pole V2 [Beta]",
Default = false,
Callback = function(p179)
_G.AutoPoleV2 = p179
end
})
do
spawn(function()
(function()
while wait(_G.AutoPoleV2 and Sec or 0.5) do
pcall(function()
if _G.AutoPoleV2 then
if not GetBP("Pole (1st Form)") then
replicated.Remotes.CommF_:InvokeServer("LoadItem", "Pole (1st Form)")
end
if not GetBP("Pole (2nd Form)") then
replicated.Remotes.CommF_:InvokeServer("LoadItem", "Pole (2nd Form)")
end
if GetBP("Pole (1st Form)") and GetBP("Pole (1st Form)").Level.Value <= 179 then
_G.Level = true
elseif GetBP("Pole (1st Form)") and GetBP("Pole (1st Form)").Level.Value >= 180 then
_G.Level = false
end
if not GetBP("Rumble Fruit") then
return
end
local ok2 = not GetBP("Rumble Fruit").AwakenedMoves:FindFirstChild("Z")
if not ok2 then
ok2 = not GetBP("Rumble Fruit").AwakenedMoves:FindFirstChild("X")
end
local ok3 = ok2
if not ok3 then
ok3 = not GetBP("Rumble Fruit").AwakenedMoves:FindFirstChild("C")
end
local ok4 = ok3
if not ok4 then
ok4 = not GetBP("Rumble Fruit").AwakenedMoves:FindFirstChild("V")
end
local ok5 = ok4
if not ok5 then
ok5 = not GetBP("Rumble Fruit").AwakenedMoves:FindFirstChild("F")
end
if ok5 then
local ok = replicated.Remotes.CommF_:InvokeServer("Awakener", "Check") == nil
if not ok then
ok = replicated.Remotes.CommF_:InvokeServer("Awakener", "Check") == 0
end
if ok then
_G.SelectChip = "Rumble"
local response = replicated.Remotes.CommF_:InvokeServer("RaidsNpc", "Select", _G.SelectChip)
if response then
response:Stop()
end
_G.Raiding = true
_G.Auto_Awakener = true
end
else
_G.SelectChip = nil
_G.Raiding = false
_G.Auto_Awakener = false
if plr.Data.Fragments.Value >= 5000 then
replicated.Remotes.CommF_:InvokeServer("Thunder God", "Talk")
wait(Sec)
replicated.Remotes.CommF_:InvokeServer("Thunder God", "Sure")
end
end
end
end)
end
end)()
end)
end
GRP_Quests_Pole_God_Enal_s:AddToggle("Auto_Saw_Sword", {
Text = "Auto Saw Sword",
Default = false,
Callback = function(p180)
_G.AutoSaw = p180
end
})
spawn(function()
(function()
while wait(_G.AutoSaw and 0.2 or 0.5) do
pcall(function()
if _G.AutoSaw then
local v850 = GetConnectionEnemies("The Saw")
if v850 then
(function()
while true do
task.wait()
t9.Kill(v850, _G.AutoSaw)
if _G.AutoSaw == false then
break
elseif v850.Humanoid.Health <= 0 then
break
end
end
end)()
else
_tp(CFrame.new(-784.89715576172, 72.427383422852, 1603.5822753906))
end
end
end)
end
end)()
end)
do
Q = GRP_Quests_Pole_God_Enal_s:AddToggle("Auto_Saber_Sword", {
Text = "Auto Saber Sword",
Default = false,
Callback = function(p181)
_G.AutoSaber = p181
end
})
end
spawn(function()
(function()
while wait(_G.AutoSaber and 0.2 or 0.5) do
pcall(function()
if _G.AutoSaber and plr.Data.Level.Value >= 200 then
if not plr.Backpack:FindFirstChild("Saber") then
if not plr.Character:FindFirstChild("Saber") then
if workspace.Map.Jungle.Final.Part.Transparency ~= 0 then
local ok2 = workspace.Enemies:FindFirstChild("Saber Expert")
if not ok2 then
ok2 = not not replicated:FindFirstChild("Saber Expert")
end
if ok2 then
for _, child in pairs(workspace.Enemies:GetChildren()) do
if child.Name == "Saber Expert" and t9.Alive(child) then
(function()
while true do
task.wait()
t9.Kill(child, _G.AutoSaber)
if child.Humanoid.Health <= 0 then
break
elseif _G.AutoSaber == false then
break
end
end
end)()
if child.Humanoid.Health <= 0 then
replicated.Remotes.CommF_:InvokeServer("ProQuestProgress", "PlaceRelic")
end
end
end
else
_tp(CFrame.new(-1401.85046, 29.9773273, 8.81916237, 0.85820812, 8.76083845e-08, 0.513301849, -8.55007443e-08, 1, -2.77243419e-08, -0.513301849, -2.00944328e-08, 0.85820812))
end
elseif workspace.Map.Jungle.QuestPlates.Door.Transparency == 0 then
if (CFrame.new(-1612.55884, 36.9774132, 148.719543, 0.37091279, 3.0717151e-09, -0.928667724, 3.97099491e-08, 1, 1.91679348e-08, 0.928667724, -4.39869794e-08, 0.37091279).Position - plr.Character.HumanoidRootPart.Position).Magnitude <= 100 then
_tp(plr.Character.HumanoidRootPart.CFrame)
wait(0.5)
plr.Character.HumanoidRootPart.CFrame = workspace.Map.Jungle.QuestPlates.Plate1.Button.CFrame
wait(0.5)
plr.Character.HumanoidRootPart.CFrame = workspace.Map.Jungle.QuestPlates.Plate2.Button.CFrame
wait(0.5)
plr.Character.HumanoidRootPart.CFrame = workspace.Map.Jungle.QuestPlates.Plate3.Button.CFrame
wait(0.5)
plr.Character.HumanoidRootPart.CFrame = workspace.Map.Jungle.QuestPlates.Plate4.Button.CFrame
wait(0.5)
plr.Character.HumanoidRootPart.CFrame = workspace.Map.Jungle.QuestPlates.Plate5.Button.CFrame
wait(0.5)
else
_tp(CFrame.new(-1612.55884, 36.9774132, 148.719543, 0.37091279, 3.0717151e-09, -0.928667724, 3.97099491e-08, 1, 1.91679348e-08, 0.928667724, -4.39869794e-08, 0.37091279))
end
elseif workspace.Map.Desert.Burn.Part.Transparency == 0 then
if plr.Backpack:FindFirstChild("Torch") then
EquipWeapon("Torch")
firetouchinterest(plr.Character.Torch.Handle, workspace.Map.Desert.Burn.Fire, 0)
firetouchinterest(plr.Character.Torch.Handle, workspace.Map.Desert.Burn.Fire, 1)
_tp(CFrame.new(1114.61475, 5.04679728, 4350.22803, -0.648466587, -1.28799094e-09, 0.761243105, -5.70652914e-10, 1, 1.20584542e-09, -0.761243105, 3.47544882e-10, -0.648466587))
else
if plr.Character:FindFirstChild("Torch") then
EquipWeapon("Torch")
firetouchinterest(plr.Character.Torch.Handle, workspace.Map.Desert.Burn.Fire, 0)
firetouchinterest(plr.Character.Torch.Handle, workspace.Map.Desert.Burn.Fire, 1)
_tp(CFrame.new(1114.61475, 5.04679728, 4350.22803, -0.648466587, -1.28799094e-09, 0.761243105, -5.70652914e-10, 1, 1.20584542e-09, -0.761243105, 3.47544882e-10, -0.648466587))
return
end
_tp(CFrame.new(-1610.00757, 11.5049858, 164.001587, 0.984807551, -0.167722285, -0.0449818149, 0.17364943, 0.951244235, 0.254912198, 3.42372805e-05, -0.258850515, 0.965917408))
end
elseif replicated.Remotes.CommF_:InvokeServer("ProQuestProgress", "SickMan") ~= 0 then
replicated.Remotes.CommF_:InvokeServer("ProQuestProgress", "GetCup")
wait(0.5)
EquipWeapon("Cup")
wait(0.5)
replicated.Remotes.CommF_:InvokeServer("ProQuestProgress", "FillCup", plr.Character.Cup)
wait(Sec)
replicated.Remotes.CommF_:InvokeServer("ProQuestProgress", "SickMan")
elseif replicated.Remotes.CommF_:InvokeServer("ProQuestProgress", "RichSon") == nil then
replicated.Remotes.CommF_:InvokeServer("ProQuestProgress", "RichSon")
elseif replicated.Remotes.CommF_:InvokeServer("ProQuestProgress", "RichSon") == 0 then
local ok = workspace.Enemies:FindFirstChild("Mob Leader")
if not ok then
ok = not not replicated:FindFirstChild("Mob Leader")
end
if ok then
_tp(CFrame.new(-2967.59521, -4.91089821, 5328.70703, 0.342208564, -0.0227849055, 0.939347804, 0.0251603816, 0.999569714, 0.0150796166, -0.939287126, 0.0184739735, 0.342634559))
for _, child in pairs(workspace.Enemies:GetChildren()) do
if child.Name == "Mob Leader" and t9.Alive(child) then
(function()
while true do
task.wait()
t9.Kill(child, _G.AutoSaber)
if child.Humanoid.Health <= 0 then
break
elseif _G.AutoSaber == false then
break
end
end
end)()
end
end
end
elseif replicated.Remotes.CommF_:InvokeServer("ProQuestProgress", "RichSon") == 1 then
replicated.Remotes.CommF_:InvokeServer("ProQuestProgress", "RichSon")
EquipWeapon("Relic")
_tp(CFrame.new(-1404.91504, 29.9773273, 3.80598116, 0.876514494, 5.66906877e-09, 0.481375456, 2.53851997e-08, 1, -5.79995607e-08, -0.481375456, 6.30572643e-08, 0.876514494))
end
end
end
end
end)
end
end)()
end)
Q = GRP_Quests_Pole_God_Enal_s:AddToggle("Auto_Cybrog", {
Text = "Auto Cybrog",
Default = false,
Callback = function(p182)
_G.AutoColShad = p182
end
})
do
spawn(function()
(function()
while wait(_G.AutoColShad and 0.2 or 0.5) do
if _G.AutoColShad then
pcall(function()
local Cyborg = GetConnectionEnemies("Cyborg")
if Cyborg then
(function()
while true do
task.wait()
t9.Kill(Cyborg, _G.AutoColShad)
if _G.AutoColShad == false then
break
elseif not Cyborg.Parent or Cyborg.Humanoid.Health <= 0 then
break
end
end
end)()
else
_tp(CFrame.new(6094.0249023438, 73.770050048828, 3825.7348632813))
end
end)
end
end
end)()
end)
end
do
Q = GRP_Quests_Pole_God_Enal_s:AddToggle("Auto_Usoap's_Hat", {
Text = "Auto Usoap's Hat",
Default = false,
Callback = function(p183)
_G.AutoGetUsoap = p183
end
})
end
do
spawn(function()
(function()
while task.wait(_G.AutoGetUsoap and Sec or 0.5) do
pcall(function()
if _G.AutoGetUsoap then
for _, child in pairs(workspace.Characters:GetChildren()) do
if child.Name ~= plr.Name and child.Humanoid.Health > 0 and child:FindFirstChild("HumanoidRootPart") and child.Parent and (Root.Position - child.HumanoidRootPart.Position).Magnitude <= 230 then
(function()
while true do
task.wait()
EquipWeapon(_G.SelectWeapon)
_tp(child.HumanoidRootPart.CFrame * CFrame.new(1, 1, 2))
if _G.AutoGetUsoap == false then
break
elseif child.Humanoid.Health <= 0 or not child.Parent or not child:FindFirstChild("HumanoidRootPart") or not child:FindFirstChild("Humanoid") then
break
end
end
end)()
end
end
end
end)
end
end)()
end)
end
Q = GRP_Quests_Pole_God_Enal_s:AddToggle("Auto_Bisento_V2", {
Text = "Auto Bisento V2",
Default = false,
Callback = function(p184)
_G.Greybeard = p184
end
})
do
spawn(function()
(function()
while wait(_G.Greybeard and Sec or 0.5) do
if _G.Greybeard then
pcall(function()
if GetWP("Bisento") then
if GetWP("Bisento") then
replicated.Remotes.CommF_:InvokeServer("LoadItem", "Bisento")
local Greybeard = GetConnectionEnemies("Greybeard")
if Greybeard then
(function()
while true do
wait()
t9.Kill(Greybeard, _G.Greybeard)
if _G.Greybeard == false then
break
elseif not Greybeard.Parent or Greybeard.Humanoid.Health <= 0 then
break
end
end
end)()
else
_tp(CFrame.new(-5023.38330078125, 28.652032852172852, 4332.3818359375))
end
end
else
replicated.Remotes.CommF_:InvokeServer("BuyItem", "Bisento")
end
end)
end
end
end)()
end)
end
Q = GRP_Quests_Pole_God_Enal_s:AddToggle("Auto_Warden_Sword", {
Text = "Auto Warden Sword",
Default = false,
Callback = function(p185)
_G.WardenBoss = p185
end
})
do
spawn(function()
(function()
while wait(_G.WardenBoss and 0.1 or 0.5) do
if _G.WardenBoss then
pcall(function()
local v861 = GetConnectionEnemies("Chief Warden")
if v861 then
(function()
while true do
wait()
t9.Kill(v861, _G.WardenBoss)
if _G.WardenBoss == false then
break
elseif not v861.Parent or v861.Humanoid.Health <= 0 then
break
end
end
end)()
else
_tp(CFrame.new(5206.92578, 0.997753382, 814.976746, 0.342041343, -0.00062915677, 0.939684749, 0.00191645394, 0.999998152, -2.80422337e-05, -0.939682961, 0.00181045406, 0.342041939))
end
end)
end
end
end)()
end)
end
do
Q = GRP_Quests_Pole_God_Enal_s:AddToggle("Auto_Marine_Coat", {
Text = "Auto Marine Coat",
Default = false,
Callback = function(p186)
_G.MarinesCoat = p186
end
})
end
do
spawn(function()
(function()
while wait(_G.MarinesCoat and 0.1 or 0.5) do
if _G.MarinesCoat then
pcall(function()
local v862 = GetConnectionEnemies("Vice Admiral")
if v862 then
(function()
while true do
wait()
t9.Kill(v862, _G.MarinesCoat)
if _G.MarinesCoat == false then
break
elseif not v862.Parent or v862.Humanoid.Health <= 0 then
break
end
end
end)()
else
_tp(CFrame.new(-5006.5454101563, 88.032081604004, 4353.162109375))
end
end)
end
end
end)()
end)
end
Q = GRP_Quests_Pole_God_Enal_s:AddToggle("Auto_Swan_Coat", {
Text = "Auto Swan Coat",
Default = false,
Callback = function(p187)
_G.SwanCoat = p187
end
})
do
spawn(function()
(function()
while wait(_G.SwanCoat and 0.1 or 0.5) do
if _G.SwanCoat then
pcall(function()
local Swan = GetConnectionEnemies("Swan")
if Swan then
(function()
while true do
wait()
t9.Kill(Swan, _G.SwanCoat)
if _G.SwanCoat == false then
break
elseif not Swan.Parent or Swan.Humanoid.Health <= 0 then
break
end
end
end)()
else
_tp(CFrame.new(5325.09619, 7.03906584, 719.570679, -0.309060812, 0, 0.951042235, 0, 1, 0, -0.951042235, 0, -0.309060812))
end
end)
end
end
end)()
end)
end
GRP_Quests_Rengoku_Sword = t15.Quests:AddLeftGroupbox("Rengoku Sword")
Q = GRP_Quests_Rengoku_Sword:AddToggle("Auto_Rengoku_Sword", {
Text = "Auto Rengoku Sword",
Default = false,
Callback = function(p188)
_G.IceBossRen = p188
end
})
do
spawn(function()
while wait(_G.IceBossRen and 0.1 or 0.5) do
if _G.IceBossRen then
pcall(t9.FarmBoss, "Awakened Ice Admiral", function() return _G.IceBossRen end, CFrame.new(6552, 323, -6990))
end
end
end)
end
do
Q = GRP_Quests_Rengoku_Sword:AddToggle("Auto_Key_Rengoku", {
Text = "Auto Key Rengoku",
Default = false,
Callback = function(p189)
_G.KeysRen = p189
end
})
end
spawn(function()
(function()
while wait(_G.KeysRen and 0.1 or 0.5) do
pcall(function()
if _G.KeysRen then
if plr.Backpack:FindFirstChild(t1[3]) then
EquipWeapon(t1[3])
wait(0.1)
_tp(CFrame.new(6571.1201171875, 299.23028564453, -6967.841796875))
else
if plr.Character:FindFirstChild(t1[3]) then
EquipWeapon(t1[3])
wait(0.1)
_tp(CFrame.new(6571.1201171875, 299.23028564453, -6967.841796875))
return
end
local v865 = GetConnectionEnemies(t1)
if v865 then
(function()
while true do
task.wait()
t9.Kill(v865, _G.KeysRen)
if plr.Backpack:FindFirstChild(t1[3]) then
break
elseif _G.KeysRen == false or not v865.Parent or v865.Humanoid.Health <= 0 then
break
end
end
end)()
else
_tp(CFrame.new(5439.716796875, 84.420944213867, -6715.1635742188))
end
end
end
end)
end
end)()
end)
do
Q = GRP_Quests_Rengoku_Sword:AddToggle("Auto_Dragon_Trident", {
Text = "Auto Dragon Trident",
Default = false,
Callback = function(p190)
_G.AutoTridentW2 = p190
end
})
end
spawn(function()
while wait(_G.AutoTridentW2 and 0.1 or 0.5) do
if _G.AutoTridentW2 then
pcall(t9.FarmBoss, "Tide Keeper", function() return _G.AutoTridentW2 end, CFrame.new(-3795.64, 105.89, -11421.31))
end
end
end)
Q = GRP_Quests_Rengoku_Sword:AddToggle("Auto_Long_Sword", {
Text = "Auto Long Sword",
Default = false,
Callback = function(p191)
_G.LongsWord = p191
end
})
spawn(function()
while wait(_G.LongsWord and 0.1 or 0.5) do
if _G.LongsWord then
pcall(t9.FarmBoss, "Diamond", function() return _G.LongsWord end, CFrame.new(-1711, 206, -97))
end
end
end)
Q = GRP_Quests_Rengoku_Sword:AddToggle("Auto_Black_Spikey", {
Text = "Auto Black Spikey",
Default = false,
Callback = function(p192)
_G.BlackSpikey = p192
end
})
spawn(function()
while wait(_G.BlackSpikey and 0.1 or 0.5) do
if _G.BlackSpikey then
pcall(t9.FarmBoss, "Jeremy", function() return _G.BlackSpikey end, CFrame.new(2338, 451, 700))
end
end
end)
do
Q = GRP_Quests_Rengoku_Sword:AddToggle("Auto_Dark_Blade_V3", {
Text = "Auto Dark Blade V3",
Default = false,
Callback = function(p193)
_G.DarkBladev3 = p193
end
})
end
spawn(function()
(function()
while wait(_G.DarkBladev3 and Sec or 0.5) do
pcall(function()
if _G.DarkBladev3 and World2 then
if not GetBP("Dark Blade") then
replicated.Remotes.CommF_:InvokeServer("LoadItem", "Dark Blade")
end
if not GetBP("Fist of Darkness") then
_G.AutoFarmChest = true
elseif not workspace.Enemies:FindFirstChild("Darkbeard") then
_tp(CFrame.new(3677.08203125, 62.751937866211, -3144.8332519531))
elseif GetConnectionEnemies("Darkbeard") then
if GetBP("Fist of Darkness") then
(function()
while true do
wait()
_tp(CFrame.new(-5719.36376953125, 48.505905151367188, -782.9759521484375))
if _G.DarkBladev3 then
if Root.Position == CFrame.new(-5719.36376953125, 48.505905151367188, -782.9759521484375).Position then
break
end
else
break
end
end
end)()
fireclickdetector(workspace.Map.GraveIsland.Mountain.Rocks.Button.ClickDetector)
end
end
end
end)
end
end)()
end)
Q = GRP_Quests_Rengoku_Sword:AddToggle("Auto_Midnight_Blade", {
Text = "Auto Midnight Blade",
Default = false,
Callback = function(p194)
_G.AutoEcBoss = p194
end
})
spawn(function()
while wait(_G.AutoEcBoss and Sec or 0.5) do
if _G.AutoEcBoss and World2 and not GetWP("Midnight Blade") then
pcall(function()
if GetM("Ectoplasm") >= 100 then
replicated.Remotes.CommF_:InvokeServer("Ectoplasm", "Buy", 3)
task.wait(2)
else
t9.FarmStep({ "Cursed Captain", "Ship Deckhand", "Ship Engineer", "Ship Steward", "Ship Officer" }, function()
return _G.AutoEcBoss
end)
end
end)
end
end
end)
Q = GRP_Quests_Rengoku_Sword:AddToggle("Auto_Darkbeard", {
Text = "Auto Darkbeard",
Default = false,
Callback = function(p195)
_G.Auto_Def_DarkCoat = p195
end
})
do
spawn(function()
while wait(_G.Auto_Def_DarkCoat and 0.1 or 0.5) do
if _G.Auto_Def_DarkCoat and World2 then
pcall(function()
local isOn = function() return _G.Auto_Def_DarkCoat end
if VoidHelpers.nearestMob("Darkbeard", workspace.Enemies) then
t9.FarmStep("Darkbeard", isOn)
elseif GetBP("Fist of Darkness") then
EquipWeapon("Fist of Darkness")
_tp(CFrame.new(3677.08, 62.75, -3144.83))
else
_G.AutoFarmChest = true
repeat
task.wait(0.1)
until not isOn() or GetBP("Fist of Darkness") or workspace.Enemies:FindFirstChild("Darkbeard")
_G.AutoFarmChest = false
end
end)
end
end
end)
end
do
Q = GRP_Quests_Rengoku_Sword:AddToggle("Auto_Unlocked_DonSwan", {
Text = "Auto Unlocked DonSwan",
Default = false,
Callback = function(p196)
_G.Auto_DonAcces = p196
end
})
end
VoidRuntime.UnlockSwan = function(isOn)
local remote = replicated.Remotes.CommF_
if remote:InvokeServer("GetUnlockables").FlamingoAccess then
return true
end
local price, cheapest = {}, nil
for _, fruit in pairs(remote:InvokeServer("GetFruits")) do
price[fruit.Name] = fruit.Price
end
for _, fruit in pairs(VoidRuntime.StoredFruits()) do
local cost = price[fruit.Name]
if cost and cost >= 1000000 and (not cheapest or cost < price[cheapest]) then
cheapest = fruit.Name
end
end
if not cheapest or not isOn() then
return false
end
local autoStore = _G.StoreF
_G.StoreF = false
remote:InvokeServer("LoadFruit", cheapest)
task.wait(1)
for step = 1, 3 do
remote:InvokeServer("TalkTrevor", tostring(step))
task.wait(0.3)
end
_G.StoreF = autoStore
return remote:InvokeServer("GetUnlockables").FlamingoAccess ~= nil
end
spawn(function()
while wait(1) do
if _G.Auto_DonAcces and World2 and plr.Data.Level.Value >= 1500 then
pcall(function()
if VoidRuntime.UnlockSwan(function() return _G.Auto_DonAcces end) then
_G.Auto_DonAcces = false
else
task.wait(10)
end
end)
end
end
end)
do
Q = GRP_Quests_Rengoku_Sword:AddToggle("Auto_Swan_Glasses", {
Text = "Auto Swan Glasses",
Default = false,
Callback = function(p197)
_G.Auto_SwanGG = p197
end
})
end
do
spawn(function()
while wait(_G.Auto_SwanGG and 0.1 or 0.5) do
if _G.Auto_SwanGG then
pcall(t9.FarmBoss, "Don Swan", function() return _G.Auto_SwanGG end, CFrame.new(2286.2, 15.18, 863.84))
end
end
end)
end
GRP_Quests_Cavender_Twin_Hooks_Bigmom = t15.Quests:AddLeftGroupbox("Cavender + Twin Hooks + Bigmom")
do
Q = GRP_Quests_Cavender_Twin_Hooks_Bigmom:AddToggle("Auto_Bigmom", {
Text = "Auto Bigmom",
Default = false,
Callback = function(p198)
_G.AutoBigmom = p198
end
})
end
do
spawn(function()
(function()
while wait(_G.AutoBigmom and Sec or 0.5) do
if _G.AutoBigmom then
pcall(function()
local v886 = GetConnectionEnemies("Cake Queen")
if v886 then
(function()
while true do
task.wait()
t9.Kill(v886, _G.AutoBigmom)
if _G.AutoBigmom then
if not v886.Parent or v886.Humanoid.Health <= 0 then
break
end
else
break
end
end
end)()
else
_tp(CFrame.new(-709.31329345703125, 381.6005859375, -11011.396484375))
end
end)
end
end
end)()
end)
end
do
Q = GRP_Quests_Cavender_Twin_Hooks_Bigmom:AddToggle("Auto_Canvendish_Sword", {
Text = "Auto Canvendish Sword",
Default = false,
Callback = function(p199)
_G.Auto_Cavender = p199
ender = v
end
})
end
spawn(function()
(function()
while wait(_G.Auto_Cavender and Sec or 0.5) do
pcall(function()
if _G.Auto_Cavender then
local v887 = GetConnectionEnemies("Beautiful Pirate")
if v887 then
(function()
while true do
wait()
t9.Kill(v887, _G.Auto_Cavender)
if _G.Auto_Cavender then
if v887.Humanoid.Health <= 0 then
break
end
else
break
end
end
end)()
else
_tp(CFrame.new(5283.609375, 22.56223487854, -110.78285217285))
end
end
end)
end
end)()
end)
do
Q = GRP_Quests_Cavender_Twin_Hooks_Bigmom:AddToggle("Auto_Twin_Hooks", {
Text = "Auto Twin Hooks",
Default = false,
Callback = function(p200)
_G.TwinHook = p200
end
})
end
do
spawn(function()
(function()
while wait(_G.TwinHook and Sec or 0.5) do
pcall(function()
if _G.TwinHook then
local v888 = GetConnectionEnemies("Captain Elephant")
if v888 then
(function()
while true do
wait()
t9.Kill(v888, _G.TwinHook)
if _G.TwinHook then
if v888.Humanoid.Health <= 0 then
break
end
else
break
end
end
end)()
else
replicated.Remotes.CommF_:InvokeServer("requestEntrance", Vector3.new(-12471.169921875, 374.94024658203, -7551.677734375))
wait(0.2)
_tp(CFrame.new(-13376.7578125, 433.28689575195, -8071.392578125))
end
end
end)
end
end)()
end)
end
Q = GRP_Quests_Cavender_Twin_Hooks_Bigmom:AddToggle("Auto_Serpent_Bow", {
Text = "Auto Serpent Bow",
Default = false,
Callback = function(p201)
_G.AutoSerpentBow = p201
end
})
spawn(function()
(function()
while wait(_G.AutoSerpentBow and Sec or 0.5) do
if _G.AutoSerpentBow then
local v889 = GetConnectionEnemies("Hydra Leader")
if v889 then
(function()
while true do
wait()
t9.Kill(v889, _G.AutoSerpentBow)
if _G.AutoSerpentBow then
if not v889.Parent or v889.Humanoid.Health <= 0 then
break
end
else
break
end
end
end)()
else
_tp(CFrame.new(5821.89794921875, 1019.0950927734375, -73.719230651855469))
end
end
end
end)()
end)
do
Q = GRP_Quests_Cavender_Twin_Hooks_Bigmom:AddToggle("Auto_Lei_Accessory", {
Text = "Auto Lei Accessory",
Default = false,
Callback = function(p202)
_G.AutoKilo = p202
end
})
end
spawn(function()
(function()
while wait(_G.AutoKilo and 0.2 or 0.5) do
if _G.AutoKilo then
pcall(function()
local v890 = GetConnectionEnemies("Kilo Admiral")
if v890 then
(function()
while true do
task.wait()
t9.Kill(v890, _G.AutoKilo)
if _G.AutoKilo then
if not v890.Parent or v890.Humanoid.Health <= 0 then
break
end
else
break
end
end
end)()
else
_tp(CFrame.new(2764.2233886719, 432.46154785156, -7144.4580078125))
end
end)
end
end
end)()
end)
GRP_Quests_Buso_Aura_Colours = t15.Quests:AddLeftGroupbox("Buso/Aura Colours")
Q = GRP_Quests_Buso_Aura_Colours:AddToggle("Auto_Teleport_Barista_Cousin", {
Text = "Auto Teleport Barista Cousin",
Default = false,
Callback = function(p203)
_G.Tp_MasterA = p203
end
})
do
spawn(function()
(function()
while wait(_G.Tp_MasterA and 0 or 0.5) do
if _G.Tp_MasterA then
pcall(function()
for _, child in pairs(replicated.NPCs:GetChildren()) do
if child.Name == "Barista Cousin" then
_tp(child.HumanoidRootPart.CFrame)
end
end
end)
end
end
end)()
end)
end
do
GRP_Quests_Buso_Aura_Colours:AddButton({
Text = "Buy Buso Colors",
Func = function()
replicated.Remotes.CommF_:InvokeServer("ColorsDealer", "2")
end
})
end
Q = GRP_Quests_Buso_Aura_Colours:AddToggle("Auto_Rainbow_Colors", {
Text = "Auto Rainbow Colors",
Default = false,
Callback = function(p204)
_G.Auto_Rainbow_Haki = p204
end
})
spawn(function()
pcall(function()
(function()
while wait(_G.Auto_Rainbow_Haki and Sec or 0.5) do
if _G.Auto_Rainbow_Haki then
if plr.PlayerGui.Main.Quest.Visible == false then
if _G.GetQFast then
if plr.PlayerGui.Main.Quest.Visible == false then
replicated.Remotes.CommF_:InvokeServer("HornedMan", "Bet")
end
else
Rainbow1 = CFrame.new(-11892.0703125, 930.57672119141, -8760.1591796875)
if plr:DistanceFromCharacter(Rainbow1.Position) >= 6 then
_tp(Rainbow1)
elseif plr:DistanceFromCharacter(Rainbow1.Position) < 6 then
wait(1)
replicated.Remotes.CommF_:InvokeServer("HornedMan", "Bet")
end
end
elseif plr.PlayerGui.Main.Quest.Visible == true and string.find(plr.PlayerGui.Main.Quest.Container.QuestTitle.Title.Text, "Stone") then
local Stone = GetConnectionEnemies("Stone")
if Stone then
(function()
while true do
wait()
t9.Kill(Stone, _G.Auto_Rainbow_Haki)
if _G.Auto_Rainbow_Haki == false then
break
elseif Stone.Humanoid.Health <= 0 or not Stone.Parent or plr.PlayerGui.Main.Quest.Visible == false then
break
end
end
end)()
else
_tp(CFrame.new(-1086.11621, 38.8425903, 6768.71436, 0.0231462717, -0.592676699, 0.805107772, 2.03251839e-05, 0.805323839, 0.592835128, -0.999732077, -0.0137055516, 0.0186523199))
end
elseif plr.PlayerGui.Main.Quest.Visible == true and string.find(plr.PlayerGui.Main.Quest.Container.QuestTitle.Title.Text, "Hydra Leader") then
local v894 = GetConnectionEnemies("Hydra Leader")
if v894 then
(function()
while true do
task.wait()
t9.Kill(v894, _G.Auto_Rainbow_Haki)
if _G.Auto_Rainbow_Haki == false then
break
elseif v894.Humanoid.Health <= 0 or not v894.Parent or plr.PlayerGui.Main.Quest.Visible == false then
break
end
end
end)()
else
replicated.Remotes.CommF_:InvokeServer("requestEntrance", Vector3.new(5643.45263671875, 1013.0858154296875, -340.51025390625))
local vector3 = Vector3.new(5643.45263671875, 1013.0858154296875, -340.51025390625)
local cFrame = CFrame.new(5821.89794921875, 1019.0950927734375, -73.719230651855469)
if plr.Character.HumanoidRootPart.CFrame.Position == vector3 then
_tp(cFrame)
end
end
elseif plr.PlayerGui.Main.Quest.Visible == true and string.find(plr.PlayerGui.Main.Quest.Container.QuestTitle.Title.Text, "Kilo Admiral") then
local v897 = GetConnectionEnemies("Kilo Admiral")
if v897 then
(function()
while true do
task.wait()
t9.Kill(v897, _G.Auto_Rainbow_Haki)
if _G.Auto_Rainbow_Haki == false then
break
elseif v897.Humanoid.Health <= 0 or not v897.Parent or plr.PlayerGui.Main.Quest.Visible == false then
break
end
end
end)()
else
_tp(CFrame.new(2877.61743, 423.558685, -7207.31006, -0.989591599, -0, -0.143904909, -0, 1.00000012, -0, 0.143904924, 0, -0.989591479))
end
elseif plr.PlayerGui.Main.Quest.Visible == true and string.find(plr.PlayerGui.Main.Quest.Container.QuestTitle.Title.Text, "Captain Elephant") then
local v898 = GetConnectionEnemies("Captain Elephant")
if v898 then
(function()
while true do
task.wait()
t9.Kill(v898, _G.Auto_Rainbow_Haki)
if _G.Auto_Rainbow_Haki == false then
break
elseif v898.Humanoid.Health <= 0 or not v898.Parent or plr.PlayerGui.Main.Quest.Visible == false then
break
end
end
end)()
else
local vector3 = Vector3.new(-12471.169921875, 374.94024658203, -7551.677734375)
local cFrame = CFrame.new(-13376.7578125, 433.28689575195, -8071.392578125)
if plr.Character.HumanoidRootPart.CFrame.Position ~= vector3 then
replicated.Remotes.CommF_:InvokeServer("requestEntrance", Vector3.new(-12471.169921875, 374.94024658203, -7551.677734375))
elseif plr.Character.HumanoidRootPart.CFrame.Position == vector3 then
_tp(cFrame)
end
end
elseif plr.PlayerGui.Main.Quest.Visible == true and string.find(plr.PlayerGui.Main.Quest.Container.QuestTitle.Title.Text, "Beautiful Pirate") then
local v901 = GetConnectionEnemies("Captain Elephant")
if v901 then
(function()
while true do
task.wait()
t9.Kill(v901, _G.Auto_Rainbow_Haki)
if _G.Auto_Rainbow_Haki == false then
break
elseif v901.Humanoid.Health <= 0 or not v901.Parent or plr.PlayerGui.Main.Quest.Visible == false then
break
end
end
end)()
else
replicated.Remotes.CommF_:InvokeServer("requestEntrance", Vector3.new(5314.54638671875, 22.562219619750977, -127.06755065917969))
end
end
end
end
end)()
end)
end)
do
Q = GRP_Quests_Buso_Aura_Colours:AddToggle("Accept_Rainbow_Quest_Faster", {
Text = "Accept Rainbow Quest Faster",
Default = false,
Callback = function(p205)
_G.GetQFast = p205
end
})
end
GRP_Quests_Instinct_Observation = t15.Quests:AddLeftGroupbox("Instinct / Observation")
do
Q = GRP_Quests_Instinct_Observation:AddToggle("Auto_Farm_Observation", {
Text = "Auto Farm Observation",
Default = false,
Callback = function(p206)
_G.obsFarm = p206
end
})
end
spawn(function()
(function()
while wait(_G.obsFarm and 0.2 or 0.5) do
pcall(function()
if _G.obsFarm then
replicated.Remotes.CommE:FireServer("Ken", true)
if plr:GetAttribute("KenDodgesLeft") == 0 then
KenTest = false
elseif plr:GetAttribute("KenDodgesLeft") > 0 then
replicated.Remotes.CommE:FireServer("Ken", true)
KenTest = true
end
end
end)
end
end)()
end)
do
local DODGE_MOB = World1 and "Galley Captain" or World2 and "Lava Pirate" or "Venomous Assailant"
local function stand(mob)
_tp(mob.HumanoidRootPart.CFrame * (KenTest and CFrame.new(3, 0, 0) or CFrame.new(0, 50, 0)))
end
spawn(function()
while wait(_G.obsFarm and 0.2 or 0.5) do
if _G.obsFarm then
pcall(t9.FarmStep, DODGE_MOB, function() return _G.obsFarm end, stand)
end
end
end)
end
Q = GRP_Quests_Instinct_Observation:AddToggle("Auto_Observation_V2", {
Text = "Auto Observation V2",
Default = false,
Callback = function(p207)
_G.AutoKenVTWO = p207
end
})
do
local toggle = Q
local CITIZEN = CFrame.new(-12441, 333, -7676)
local HUNGRY_MAN = CFrame.new(-10921, 623, -10270)
local TREASURE = CFrame.new(-12513.52, 340.11, -9873.05)
local ENEMIES = {
[0] = { "Forest Pirate", CFrame.new(-13277.57, 370.34, -7821.16) },
[1] = { "Captain Elephant", CFrame.new(-13493.13, 318.90, -8373.79) }
}
local function reach(goal)
local root = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
if root and (root.Position - goal.Position).Magnitude < 12 then
return true
end
_tp(goal)
end
local function pickUpFruit(name)
local spawner = workspace:FindFirstChild(name .. "Spawner")
local fruit = spawner and spawner:FindFirstChild(name)
local handle = fruit and fruit:FindFirstChild("Handle")
if handle and reach(handle.CFrame) then
firetouchinterest(plr.Character.HumanoidRootPart, handle, 0)
firetouchinterest(plr.Character.HumanoidRootPart, handle, 1)
task.wait(0.5)
end
end
local function step()
local remote = replicated.Remotes.CommF_
local hungry = remote:InvokeServer("KenTalk2", "Start")
if hungry == 0 then
toggle:Set(false)
lib:Notify({ Title = "Observation V2", Description = "You already have Instinct V2", Duration = 5 })
return
elseif hungry == 1 or hungry == 4 then
if reach(HUNGRY_MAN) then
remote:InvokeServer("KenTalk2", "Buy")
end
return
end
local progress = remote:InvokeServer("CitizenQuestProgress", "Citizen")
local target = ENEMIES[progress]
if target then
if progress == 0 and not plr.PlayerGui.Main.Quest.Visible then
if reach(CITIZEN) then
remote:InvokeServer("StartQuest", "CitizenQuest", 1)
end
return
end
local enemy = GetConnectionEnemies(target[1])
if not enemy then
_tp(target[2])
return
end
repeat
task.wait()
t9.Kill(enemy, _G.AutoKenVTWO)
until not _G.AutoKenVTWO or not enemy.Parent or enemy.Humanoid.Health <= 0
elseif progress == 2 then
_tp(TREASURE)
elseif GetBP("Fruit Bowl") then
reach(HUNGRY_MAN)
else
for _, name in ipairs({ "Apple", "Banana", "Pineapple" }) do
if not GetBP(name) then
return pickUpFruit(name)
end
end
if reach(CITIZEN) then
remote:InvokeServer("CitizenQuestProgress", "Citizen")
end
end
end
spawn(function()
while task.wait(_G.AutoKenVTWO and 0.3 or 0.5) do
if _G.AutoKenVTWO then
pcall(step)
end
end
end)
end
Bartilo = GRP_Quests_Instinct_Observation:AddToggle("Auto_Done_Bartilo_Quest", {
Text = "Auto Done Bartilo Quest",
Default = false,
Callback = function(p208)
_G.Bartilo_Quest = p208
end
})
do
VoidRuntime.BartiloStep = function(isOn)
local remote = replicated.Remotes.CommF_
local stage = remote:InvokeServer("BartiloQuestProgress", "Bartilo")
local Quest = plr.PlayerGui.Main.Quest
if stage == 0 then
if not Quest.Visible then
if VoidRuntime.Nav.Goto(CFrame.new(-461.53, 72.35, 300.31), isOn) then
remote:InvokeServer("StartQuest", "BartiloQuest", 1)
task.wait(0.5)
end
elseif not Quest.Container.QuestTitle.Title.Text:find("Swan Pirate") then
remote:InvokeServer("AbandonQuest")
task.wait(0.5)
else
t9.FarmStep("Swan Pirate", function() return isOn() and Quest.Visible end)
end
elseif stage == 1 then
t9.FarmBoss("Jeremy", isOn, CFrame.new(2338, 451, 700))
elseif stage == 2 then
local plates = workspace.Map.Dressrosa:FindFirstChild("BartiloPlates")
if not plates then
VoidRuntime.Nav.Goto(CFrame.new(-1830.84, 10.56, 1680.6), isOn)
return
end
for index = 1, 8 do
if not VoidRuntime.Nav.Goto(plates["Plate" .. index].CFrame, isOn) then
return
end
task.wait(0.5)
end
task.wait(2)
end
end
spawn(function()
while wait(_G.Bartilo_Quest and 0.1 or 0.5) do
if _G.Bartilo_Quest and World2 and plr.Data.Level.Value >= 850 then
_G.Level = false
pcall(VoidRuntime.BartiloStep, function() return _G.Bartilo_Quest end)
end
end
end)
end
CitizenQ = GRP_Quests_Instinct_Observation:AddToggle("Auto_Done_Citizen_Quest", {
Text = "Auto Done Citizen Quest",
Default = false,
Callback = function(p209)
_G.CitizenQuest = p209
end
})
spawn(function()
(function()
while wait(_G.CitizenQuest and Sec or 0.5) do
pcall(function()
if _G.CitizenQuest then
local ok2 = not (Lv >= 1800)
if not ok2 then
ok2 = replicated.Remotes.CommF_:InvokeServer("CitizenQuestProgress").KilledBandits ~= false
end
if ok2 then
local ok = not (Lv >= 1800)
if not ok then
ok = replicated.Remotes.CommF_:InvokeServer("CitizenQuestProgress").KilledBoss ~= false
end
if not ok then
local v924 = GetConnectionEnemies("Captain Elephant")
if plr.PlayerGui.Main.Quest.Visible and string.find(plr.PlayerGui.Main.Quest.Container.QuestTitle.Title.Text, "Captain Elephant") and plr.PlayerGui.Main.Quest.Visible == true then
if v924 then
(function()
while true do
task.wait()
t9.Kill(v924, _G.CitizenQuest)
if _G.CitizenQuest == false then
break
elseif v924.Humanoid.Health <= 0 or not v924.Parent or plr.PlayerGui.Main.Quest.Visible == false then
break
end
end
end)()
else
_tp(CFrame.new(-13374.889648438, 421.27752685547, -8225.208984375))
end
else
_tp(CFrame.new(-12443.8671875, 332.40396118164, -7675.4892578125))
if (CFrame.new(-12443.8671875, 332.40396118164, -7675.4892578125).Position - plr.Character.HumanoidRootPart.Position).Magnitude <= 4 then
wait(1.5)
replicated.Remotes.CommF_:InvokeServer("CitizenQuestProgress", "Citizen")
end
end
elseif Lv >= 1800 then
if replicated.Remotes.CommF_:InvokeServer("CitizenQuestProgress", "Citizen") == 2 then
_tp(CFrame.new(-12512.138671875, 340.39279174805, -9872.8203125))
end
end
elseif string.find(plr.PlayerGui.Main.Quest.Container.QuestTitle.Title.Text, "Forest Pirate") and string.find(plr.PlayerGui.Main.Quest.Container.QuestTitle.Title.Text, "50") and plr.PlayerGui.Main.Quest.Visible == true then
local v925 = GetConnectionEnemies("Forest Pirate")
if v925 then
(function()
while true do
task.wait()
t9.Kill(v925, _G.CitizenQuest)
if _G.CitizenQuest == false then
break
elseif not v925.Parent or v925.Humanoid.Health <= 0 or plr.PlayerGui.Main.Quest.Visible == false then
break
end
end
end)()
else
_tp(CFrame.new(-13206.452148438, 425.89199829102, -7964.5537109375))
end
else
_tp(CFrame.new(-12443.8671875, 332.40396118164, -7675.4892578125))
if (Vector3.new(-12443.8671875, 332.40396118164, -7675.4892578125) - plr.Character.HumanoidRootPart.Position).Magnitude <= 30 then
wait(1.5)
replicated.Remotes.CommF_:InvokeServer("StartQuest", "CitizenQuest", 1)
end
end
end
end)
end
end)()
end)
Q = GRP_Quests_Instinct_Observation:AddToggle("Auto_Training_Dummy", {
Text = "Auto Training Dummy",
Default = false,
Callback = function(p210)
_G.DummyMan = p210
end
})
do
spawn(function()
(function()
while wait(_G.DummyMan and Sec or 0.5) do
if _G.DummyMan then
pcall(function()
if plr.PlayerGui.Main.Quest.Visible == false then
replicated:WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer(unpack({ "ArenaTrainer" }))
else
local v926 = GetConnectionEnemies("Training Dummy")
if v926 then
(function()
while true do
wait()
t9.Kill(v926, _G.DummyMan)
if _G.DummyMan then
if not v926.Parent or v926.Humanoid.Health <= 0 then
break
end
else
break
end
end
end)()
else
_tp(CFrame.new(3688.005126953125, 12.746943473815918, 170.20953369140625))
end
end
end)
end
end
end)()
end)
end
GRP_Quests_Fighting_Melee_Styles = t15.Quests:AddLeftGroupbox("Fighting Melee Styles")
do
local BUY = {
["Black Leg"] = { "BuyBlackLeg" },
Electro = { "BuyElectro" },
["Fishman Karate"] = { "BuyFishmanKarate" },
["Dragon Claw"] = { "BlackbeardReward", "DragonClaw", "2" },
Superhuman = { "BuySuperhuman" },
["Death Step"] = { "BuyDeathStep" },
["Sharkman Karate"] = { "BuySharkmanKarate" },
["Electric Claw"] = { "BuyElectricClaw" },
["Dragon Talon"] = { "BuyDragonTalon" },
Godhuman = { "BuyGodhuman" },
["Sanguine Art"] = { "BuySanguineArt" }
}
local STYLES = {
{
name = "Superhuman",
id = "Auto_Superhuman",
flag = "Auto_SuperHuman",
mastery = { { "Black Leg", 300 }, { "Electro", 300 }, { "Fishman Karate", 300 }, { "Dragon Claw", 300 } }
},
{
name = "Death Step",
id = "Auto_DeathStep",
flag = "AutoDeathStep",
mastery = { { "Black Leg", 400 } },
key = {
item = "Library Key",
boss = "Awakened Ice Admiral",
bossAt = CFrame.new(6552, 323, -6990),
door = CFrame.new(6371.2, 296.634, -6841.181)
}
},
{
name = "Sharkman Karate",
id = "Auto_Sharkman_Karate",
flag = "Auto_SharkMan_Karate",
mastery = { { "Fishman Karate", 400 } },
key = {
item = "Water Key",
boss = "Tide Keeper",
bossAt = CFrame.new(-3795.64, 105.89, -11421.31),
door = CFrame.new(-2604.696, 239.433, -10315.198)
}
},
{ name = "Electric Claw", id = "Auto_ElectricClaw", flag = "Auto_Electric_Claw", mastery = { { "Electro", 400 } } },
{ name = "Dragon Talon", id = "Auto_DragonTalon", flag = "AutoDragonTalon", mastery = { { "Dragon Claw", 400 } } },
{
name = "Godhuman",
id = "Auto_Godhuman",
flag = "Auto_God_Human",
mastery = { { "Superhuman", 400 }, { "Death Step", 400 }, { "Sharkman Karate", 400 }, { "Electric Claw", 400 }, { "Dragon Talon", 400 } },
materials = { { "Dragon Scale", 10, 3 }, { "Fish Tail", 20, 3 }, { "Mystic Droplet", 10, 2 }, { "Magma Ore", 20, 2 } }
},
{
name = "Sanguine Art",
id = "Auto_SanguineArt",
flag = "Snaguine",
mastery = {},
materials = { { "Vampire Fang", 20, 2 }, { "Demonic Wisp", 20, 3 }, { "Dark Fragment", 2, 2, "Darkbeard", CFrame.new(3798.458, 13.827, -3399.807) }, { "Leviathan Heart", 1, 3 } }
}
}
local levelling = false
local lastBuy = 0
local function masteryOf(style)
for _, item in ipairs(VoidRuntime.Inventory()) do
if item.Type == "Fighting Style" and item.Name == style then
return item.Mastery
end
end
end
local function buy(style)
if os.clock() - lastBuy > 3 then
lastBuy = os.clock()
replicated.Remotes.CommF_:InvokeServer(table.unpack(BUY[style]))
end
end
local function train(enabled)
if enabled and not _G.Level then
levelling = true
_G.Level = true
elseif not enabled and levelling then
levelling = false
_G.Level = false
end
end
local function inSea(sea)
if sea == 2 and not World2 then
replicated.Remotes.CommF_:InvokeServer("TravelDressrosa")
task.wait(5)
return false
elseif sea == 3 and not World3 then
replicated.Remotes.CommF_:InvokeServer("TravelZou")
task.wait(5)
return false
end
return true
end
local function hunt(boss, at, isOn)
if not t9.FarmStep({ boss }, isOn, nil, true) then
_tp(at)
end
end
local function collect(materials, isOn)
for _, material in ipairs(materials or {}) do
local name, amount, sea, boss, bossAt = table.unpack(material)
if (GetM(name) or 0) < amount then
if not inSea(sea) then
return true
elseif boss then
hunt(boss, bossAt, isOn)
elseif name == "Leviathan Heart" then
VoidRuntime.Sail.Cruise(VoidRuntime.Sail.SearchRoute())
else
getgenv().SelectMaterial = name
MMon = nil
MaterialMon(name)
if MMon then
t9.FarmStep(MMon, isOn)
end
end
return true
end
end
return false
end
local function step(style)
local function isOn()
return _G[style.flag]
end
for _, requirement in ipairs(style.mastery) do
local base, needed = requirement[1], requirement[2]
local mastery = masteryOf(base)
if not mastery or mastery < needed then
if not mastery then
train(false)
buy(base)
else
if not GetBP(base) then
buy(base)
end
_G.SelectWeapon = base
train(true)
end
return
end
end
train(false)
if collect(style.materials, isOn) then
return
end
if style.key and inSea(2) then
local base = style.mastery[1][1]
if not GetBP(base) then
buy(base)
end
buy(style.name)
if masteryOf(style.name) then
return
elseif GetBP(style.key.item) then
if VoidRuntime.Nav.Goto(style.key.door, isOn) then
replicated.Remotes.CommF_:InvokeServer(table.unpack(BUY[style.name]))
end
else
hunt(style.key.boss, style.key.bossAt, isOn)
end
return
end
if style.name == "Electric Claw" and inSea(3) then
if replicated.Remotes.CommF_:InvokeServer("BuyElectricClaw", "Start") == nil then
VoidRuntime.Nav.Goto(CFrame.new(-12548, 337, -7481), isOn)
end
elseif style.name == "Dragon Talon" and inSea(3) then
replicated.Remotes.CommF_:InvokeServer("Bones", "Buy", 1, 1)
task.wait(1)
end
buy(style.name)
end
for _, style in ipairs(STYLES) do
GRP_Quests_Fighting_Melee_Styles:AddToggle(style.id, {
Text = "Auto " .. style.name,
Default = false,
Callback = function(enabled)
_G[style.flag] = enabled
if not enabled then
train(false)
end
end
})
end
spawn(function()
while task.wait(0.5) do
for _, style in ipairs(STYLES) do
if _G[style.flag] then
if masteryOf(style.name) then
train(false)
_G[style.flag] = false
Library:Notify({ Title = style.name, Description = "Unlocked", Duration = 5 })
else
pcall(step, style)
end
break
end
end
end
end)
end
GRP_Race_Mystic_Island_Full_Moon = t15.Race:AddLeftGroupbox("Mystic Island / Full Moon")
do
local v933 = GRP_Race_Mystic_Island_Full_Moon:AddLabel("")
local v934 = GRP_Race_Mystic_Island_Full_Moon:AddLabel("")
spawn(function()
(function()
while wait(1) do
if not workspace.Map:FindFirstChild("MysticIsland") then
if not workspace._WorldOrigin.Locations:FindFirstChild("Mirage Island") then
v934:SetText("Mirage Island : False")
continue
end
end
v934:SetText("Mirage Island : True")
end
end)()
end)
spawn(function()
(function()
while wait(2) do
pcall(function()
local v935 = Getmoon()
if v935 == "http://www.roblox.com/asset/?id=9709135895" then
v933:SetText("Moon : 0 / 8")
elseif v935 == "http://www.roblox.com/asset/?id=9709139597" then
v933:SetText("Moon : 1 / 8")
elseif v935 == "http://www.roblox.com/asset/?id=9709143733" then
v933:SetText("Moon : 2 / 8")
elseif v935 == "http://www.roblox.com/asset/?id=9709149052" then
v933:SetText("Moon : 3 / 8 [ Next Night ]")
elseif v935 == "http://www.roblox.com/asset/?id=9709149431" then
v933:SetText("Moon : 4 / 8 [ Full Moon ]")
elseif v935 == "http://www.roblox.com/asset/?id=9709149680" then
v933:SetText("Moon : 5 / 8 [ Last Night ]")
elseif v935 == "http://www.roblox.com/asset/?id=9709150086" then
v933:SetText("Moon : 6 / 8")
elseif v935 == "http://www.roblox.com/asset/?id=9709150401" then
v933:SetText("Moon : 7 / 8")
end
end)
end
end)()
end)
end
GRP_Race_Mystic_Island_Full_Moon:AddToggle("Auto_Find_Mirage_Island", {
Text = "Auto Find Mirage Island",
Default = false,
Callback = function(p218)
_G.FindMirage = p218
end
})
spawn(function()
while wait(_G.FindMirage and Sec or 0.5) do
if _G.FindMirage then
pcall(function()
local island = VoidRuntime.Sail.Search(function()
return workspace._WorldOrigin.Locations:FindFirstChild("Mirage Island", true)
end, "MysticIsland")
if island then
local map = workspace.Map:FindFirstChild("MysticIsland")
local center = map and map:FindFirstChild("Center") or island
_tp(center.CFrame * CFrame.new(0, 300, 0))
end
end)
end
end
end)
UpdateIslandMirageESP = function()
local Locations = workspace._WorldOrigin:FindFirstChild("Locations")
local island = Locations and Locations:FindFirstChild("Mirage Island")
if not island then return end
local gui = island:FindFirstChild("NameEspMirage")
if not MirageIslandESP then
if gui then gui:Destroy() end
return
end
local head = plr.Character and plr.Character:FindFirstChild("Head")
local text = "Mirage Island   \n" .. (head and math.floor((head.Position - island.Position).Magnitude / 3) or 0) .. " M"
if gui and gui:FindFirstChild("TextLabel") then
gui.TextLabel.Text = text
return
end
local BillboardGui = Instance.new("BillboardGui", island)
BillboardGui.Name = "NameEspMirage"
BillboardGui.ExtentsOffset = Vector3.new(0, 1, 0)
BillboardGui.Size = UDim2.new(1, 200, 1, 30)
BillboardGui.Adornee = island
BillboardGui.AlwaysOnTop = true
local TextLabel = Instance.new("TextLabel", BillboardGui)
TextLabel.Font = Enum.Font.Code
TextLabel.TextWrapped = true
TextLabel.TextSize = 14
TextLabel.Size = UDim2.new(1, 0, 1, 0)
TextLabel.TextYAlignment = Enum.TextYAlignment.Top
TextLabel.BackgroundTransparency = 1
TextLabel.TextStrokeTransparency = 0.5
TextLabel.TextColor3 = Color3.fromRGB(80, 245, 245)
TextLabel.Text = text
end
GRP_Race_Mystic_Island_Full_Moon:AddToggle("Esp_Mirage_Island", {
Text = "Esp Mirage Island",
Default = false,
Callback = function(p219)
MirageIslandESP = p219
if MirageIslandESP then
task.spawn(function()
while MirageIslandESP do
UpdateIslandMirageESP()
task.wait(1)
end
end)
else
UpdateIslandMirageESP()
end
end
})
do
GRP_Race_Mystic_Island_Full_Moon:AddToggle("Auto_Tween_To_Mirage_Island", {
Text = "Auto Tween To Mirage Island",
Default = false,
Callback = function(p220)
_G.AutoMysticIsland = p220
end
})
end
spawn(function()
(function()
while task.wait(_G.AutoMysticIsland and 0.1 or 0.5) do
pcall(function()
if _G.AutoMysticIsland then
for _, child in pairs(game:GetService("Workspace")._WorldOrigin.Locations:GetChildren()) do
if child.Name == "Mirage Island" then
_tp(child.CFrame * CFrame.new(0, 333, 0))
end
end
end
end)
end
end)()
end)
GRP_Race_Mystic_Island_Full_Moon:AddToggle("Auto_Tween_To_Highest_Point", {
Text = "Auto Tween To Highest Point",
Default = false,
Callback = function(p221)
_G.HighestMirage = p221
end
})
spawn(function()
(function()
while wait(_G.HighestMirage and Sec or 0.5) do
if _G.HighestMirage then
pcall(function()
if workspace._WorldOrigin.Locations:FindFirstChild("Mirage Island", true) then
_tp(workspace.Map:FindFirstChild("MysticIsland").Center.CFrame * CFrame.new(0, 400, 0))
end
end)
end
end
end)()
end)
GRP_Race_Mystic_Island_Full_Moon:AddToggle("Auto_Collect_Gear", {
Text = "Auto Collect Gear",
Default = false,
Callback = function(p222)
_G.TPGEAR = p222
end
})
spawn(function()
pcall(function()
(function()
while wait(_G.TPGEAR and 0.1 or 0.5) do
local MysticIsland = workspace.Map:FindFirstChild("MysticIsland")
if _G.TPGEAR and MysticIsland then
for _, child in pairs(MysticIsland:GetChildren()) do
if child.Name == "Part" and child.ClassName == "MeshPart" then
_tp(child.CFrame)
end
end
end
end
end)()
end)
end)
do
GRP_Race_Mystic_Island_Full_Moon:AddToggle("Change_Transparency_can_see", {
Text = "Change Transparency can see",
Default = false,
Callback = function(p223)
_G.can = p223
end
})
end
spawn(function()
pcall(function()
(function()
while wait(_G.can and Sec or 0.5) do
local MysticIsland = workspace.Map:FindFirstChild("MysticIsland")
if _G.can and MysticIsland then
for _, child in pairs(MysticIsland:GetChildren()) do
if child.Name == "Part" then
if child.ClassName == "MeshPart" then
child.Transparency = 0
else
child.Transparency = 1
end
end
end
end
end
end)()
end)
end)
do
GRP_Race_Mystic_Island_Full_Moon:AddToggle("Auto_Tween_Advanced_Fruit_Dealer", {
Text = "Auto Tween Advanced Fruit Dealer",
Default = false,
Callback = function(p224)
_G.Addealer = p224
end
})
end
do
spawn(function()
(function()
while wait(_G.Addealer and 0 or 0.5) do
if _G.Addealer then
pcall(function()
for _, child in pairs(replicated.NPCs:GetChildren()) do
if child.Name == "Advanced Fruit Dealer" then
_tp(child.HumanoidRootPart.CFrame)
end
end
end)
end
end
end)()
end)
end
do
GRP_Race_Mystic_Island_Full_Moon:AddToggle("Auto_Collect_Mirage_Chest", {
Text = "Auto Collect Mirage Chest",
Default = false,
Callback = function(p225)
_G.FarmChestM = p225
end
})
end
do
spawn(function()
(function()
while wait(_G.FarmChestM and 0.2 or 0.5) do
if _G.FarmChestM then
pcall(function()
local island = workspace.Map:FindFirstChild("MysticIsland")
local chests = island and island:FindFirstChild("Chests")
local position = plr.Character:GetPivot().Position
local nearest, nearestDistance
for _, chest in ipairs(chests and chests:GetChildren() or {}) do
local distance = (chest:GetPivot().Position - position).Magnitude
if not chest:GetAttribute("IsDisabled") and (not nearest or distance < nearestDistance) then
nearest, nearestDistance = chest, distance
end
end
if nearest then
_tp(nearest:GetPivot() + Vector3.new(0, nearestDistance < 9 and os.clock() % 1 < 0.5 and 7 or 0, 0))
end
end)
end
end
end)()
end)
end
GRP_Race_Mystic_Island_Full_Moon:AddButton({
Text = "Talk With Stone",
Func = function()
local CommF_ = replicated:WaitForChild("Remotes"):WaitForChild("CommF_")
CommF_:InvokeServer("RaceV4Progress", "Begin")
CommF_:InvokeServer("RaceV4Progress", "Check")
CommF_:InvokeServer("RaceV4Progress", "Teleport")
end
})
GRP_Race_Mystic_Island_Full_Moon:AddToggle("Auto_Look_At_Moon", {
Text = "Auto Look At Moon",
Default = false,
Callback = function(p226)
LookM = p226
end
})
MoveCamtoMoon = function()
workspace.CurrentCamera.CFrame = CFrame.new(workspace.CurrentCamera.CFrame.Position, Lighting:GetMoonDirection() + workspace.CurrentCamera.CFrame.Position)
plr.Character.HumanoidRootPart.CFrame = CFrame.new(plr.Character.HumanoidRootPart.Position, Lighting:GetMoonDirection() + plr.Character.HumanoidRootPart.CFrame.Position)
end
do
task.spawn(function()
(function()
while task.wait() do
if LookM then
MoveCamtoMoon()
wait(0.1)
replicated.Remotes.CommE:FireServer("ActivateAbility")
end
end
end)()
end)
end
do
GRP_Race_Mystic_Island_Full_Moon:AddToggle("Look_Moon_+_Auto_V3", {
Text = "Look Moon + Auto V3",
Default = false,
Callback = function(p227)
LookMV3 = p227
end
})
end
MoveCamtoMoon = function()
local moonDirection = Lighting:GetMoonDirection()
workspace.CurrentCamera.CFrame = CFrame.new(workspace.CurrentCamera.CFrame.Position, workspace.CurrentCamera.CFrame.Position + moonDirection)
plr.Character.HumanoidRootPart.CFrame = CFrame.new(plr.Character.HumanoidRootPart.Position, plr.Character.HumanoidRootPart.Position + moonDirection)
end
task.spawn(function()
(function()
while task.wait(0.1) do
if LookMV3 then
MoveCamtoMoon()
replicated.Remotes.CommE:FireServer("ActivateAbility")
vim1:SendKeyEvent(true, "T", true, game)
wait(0.5)
vim1:SendKeyEvent(false, "T", true, game)
end
end
end)()
end)
GRP_Race_Upgrade_Races_V2_And_V3 = t15.Race:AddLeftGroupbox("Upgrade Races V2 And V3")
do
RaceMink = GRP_Race_Upgrade_Races_V2_And_V3:AddToggle("Auto_Upgrade_Mink", {
Text = "Auto Upgrade Mink",
Default = false,
Callback = function(p228)
_G.Auto_Mink = p228
end
})
end
do
spawn(function()
(function()
while wait(_G.Auto_Mink and Sec or 0.5) do
pcall(function()
if _G.Auto_Mink then
if replicated.Remotes.CommF_:InvokeServer("Alchemist", "1") ~= 2 then
if replicated.Remotes.CommF_:InvokeServer("Alchemist", "1") == 0 then
replicated.Remotes.CommF_:InvokeServer("Alchemist", "2")
elseif replicated.Remotes.CommF_:InvokeServer("Alchemist", "1") == 1 then
local ok2 = plr.Backpack:FindFirstChild("Flower 1")
if not ok2 then
ok2 = plr.Character:FindFirstChild("Flower 1")
end
if ok2 then
local ok = plr.Backpack:FindFirstChild("Flower 2")
if not ok then
ok = plr.Character:FindFirstChild("Flower 2")
end
if not ok then
_tp(workspace.Flower2.CFrame)
elseif not plr.Backpack:FindFirstChild("Flower 3") then
if not plr.Character:FindFirstChild("Flower 3") then
local v971 = GetConnectionEnemies("Swan Pirate")
if v971 then
(function()
while true do
wait()
t9.Kill(v971, _G.Auto_Mink)
if GetBP("Flower 3") then
break
elseif not v971.Parent or v971.Humanoid.Health <= 0 or _G.Auto_Mink == false then
break
end
end
end)()
else
_tp(CFrame.new(980.0985107421875, 121.331298828125, 1287.2093505859375))
end
end
end
else
_tp(workspace.Flower1.CFrame)
end
elseif replicated.Remotes.CommF_:InvokeServer("Alchemist", "1") == 2 then
replicated.Remotes.CommF_:InvokeServer("Alchemist", "3")
end
elseif replicated.Remotes.CommF_:InvokeServer("Wenlocktoad", "1") == 0 then
replicated.Remotes.CommF_:InvokeServer("Wenlocktoad", "2")
elseif replicated.Remotes.CommF_:InvokeServer("Wenlocktoad", "1") == 1 then
_G.AutoFarmChest = true
else
_G.AutoFarmChest = false
end
end
end)
end
end)()
end)
end
RaceHuman = GRP_Race_Upgrade_Races_V2_And_V3:AddToggle("Auto_Upgrade_Human", {
Text = "Auto Upgrade Human",
Default = false,
Callback = function(p229)
_G.Auto_Human = p229
end
})
spawn(function()
(function()
while wait(_G.Auto_Human and Sec or 0.5) do
pcall(function()
if _G.Auto_Human then
if replicated.Remotes.CommF_:InvokeServer("Alchemist", "1") ~= -2 then
if replicated.Remotes.CommF_:InvokeServer("Alchemist", "1") == 0 then
replicated.Remotes.CommF_:InvokeServer("Alchemist", "2")
elseif replicated.Remotes.CommF_:InvokeServer("Alchemist", "1") == 1 then
local ok2 = plr.Backpack:FindFirstChild("Flower 1")
if not ok2 then
ok2 = plr.Character:FindFirstChild("Flower 1")
end
if ok2 then
local ok = plr.Backpack:FindFirstChild("Flower 2")
if not ok then
ok = plr.Character:FindFirstChild("Flower 2")
end
if not ok then
_tp(workspace.Flower2.CFrame)
elseif not plr.Backpack:FindFirstChild("Flower 3") then
if not plr.Character:FindFirstChild("Flower 3") then
local v974 = GetConnectionEnemies("Swan Pirate")
if v974 then
(function()
while true do
wait()
t9.Kill(v974, _G.Auto_Human)
if plr.Backpack:FindFirstChild("Flower 3") then
break
elseif not v974.Parent or v974.Humanoid.Health <= 0 or _G.Auto_Human == false then
break
end
end
end)()
else
_tp(CFrame.new(980.0985107421875, 121.331298828125, 1287.2093505859375))
end
end
end
else
_tp(workspace.Flower1.CFrame)
end
elseif replicated.Remotes.CommF_:InvokeServer("Alchemist", "1") == 2 then
replicated.Remotes.CommF_:InvokeServer("Alchemist", "3")
end
elseif replicated.Remotes.CommF_:InvokeServer("Wenlocktoad", "1") == 0 then
replicated.Remotes.CommF_:InvokeServer("Wenlocktoad", "2")
elseif replicated.Remotes.CommF_:InvokeServer("Wenlocktoad", "1") == 1 then
local v975 = GetConnectionEnemies(t4[1])
local v976
if v975 then
(function()
while true do
wait()
t9.Kill(v975, _G.Auto_Human)
if v975.Humanoid.Health <= 0 then
break
elseif not v975.Parent or not _G.Auto_Human then
break
end
end
end)()
v976 = GetConnectionEnemies(t4[2])
if v976 then
(function()
while true do
wait()
t9.Kill(v976, _G.Auto_Human)
if v976.Humanoid.Health <= 0 then
break
elseif not v976.Parent or not _G.Auto_Human then
break
end
end
end)()
else
_tp(CFrame.new(2338, 451, 700))
end
else
_tp(CFrame.new(-2138, 75, -4326))
v976 = GetConnectionEnemies(t4[2])
if v976 then
(function()
while true do
wait()
t9.Kill(v976, _G.Auto_Human)
if v976.Humanoid.Health <= 0 then
break
elseif not v976.Parent or not _G.Auto_Human then
break
end
end
end)()
else
_tp(CFrame.new(2338, 451, 700))
end
end
local v977 = GetConnectionEnemies(t4[3])
if v977 then
(function()
while true do
wait()
t9.Kill(v977, _G.Auto_Human)
if v977.Humanoid.Health <= 0 then
break
elseif not v977.Parent or not _G.Auto_Human then
break
end
end
end)()
else
_tp(CFrame.new(-1711, 206, -97))
end
end
end
end)
end
end)()
end)
RaceSky = GRP_Race_Upgrade_Races_V2_And_V3:AddToggle("Auto_Upgrade_Angel", {
Text = "Auto Upgrade Angel",
Default = false,
Callback = function(p230)
_G.Auto_Skypiea = p230
end
})
spawn(function()
(function()
while wait(_G.Auto_Skypiea and Sec or 0.5) do
pcall(function()
if _G.Auto_Skypiea then
if replicated.Remotes.CommF_:InvokeServer("Alchemist", "1") ~= -2 then
if replicated.Remotes.CommF_:InvokeServer("Alchemist", "1") == 0 then
replicated.Remotes.CommF_:InvokeServer("Alchemist", "2")
elseif replicated.Remotes.CommF_:InvokeServer("Alchemist", "1") == 1 then
local ok2 = plr.Backpack:FindFirstChild("Flower 1")
if not ok2 then
ok2 = plr.Character:FindFirstChild("Flower 1")
end
if ok2 then
local ok = plr.Backpack:FindFirstChild("Flower 2")
if not ok then
ok = plr.Character:FindFirstChild("Flower 2")
end
if not ok then
_tp(workspace.Flower2.CFrame)
elseif not plr.Backpack:FindFirstChild("Flower 3") then
if not plr.Character:FindFirstChild("Flower 3") then
local v980 = GetConnectionEnemies("Swan Pirate")
if v980 then
(function()
while true do
wait()
t9.Kill(v980, _G.Auto_Skypiea)
if plr.Backpack:FindFirstChild("Flower 3") then
break
elseif not v980.Parent or v980.Humanoid.Health <= 0 or _G.Auto_Skypiea == false then
break
end
end
end)()
else
_tp(CFrame.new(980.0985107421875, 121.331298828125, 1287.2093505859375))
end
end
end
else
_tp(workspace.Flower1.CFrame)
end
elseif replicated.Remotes.CommF_:InvokeServer("Alchemist", "1") == 2 then
replicated.Remotes.CommF_:InvokeServer("Alchemist", "3")
end
elseif replicated.Remotes.CommF_:InvokeServer("Wenlocktoad", "1") == 0 then
replicated.Remotes.CommF_:InvokeServer("Wenlocktoad", "2")
elseif replicated.Remotes.CommF_:InvokeServer("Wenlocktoad", "1") == 1 then
for _, child in pairs(game.Players:GetChildren()) do
if child.Name ~= plr.Name and tostring(child.Data.Race.Value) == "Skypiea" then
(function()
while true do
task.wait()
_tp(child.HumanoidRootPart.CFrame * CFrame.new(0, 8, 0) * CFrame.Angles(math.rad(-45), 0, 0))
if child.Humanoid.Health <= 0 then
break
elseif _G.Auto_Skypiea == false then
break
end
end
end)()
end
end
end
end
end)
end
end)()
end)
do
RaceFish = GRP_Race_Upgrade_Races_V2_And_V3:AddToggle("Auto_Upgrade_FishMan", {
Text = "Auto Upgrade FishMan",
Default = false,
Callback = function(p231)
_G.Auto_Fish = p231
end
})
end
spawn(function()
(function()
while wait(_G.Auto_Fish and Sec or 0.5) do
pcall(function()
if _G.Auto_Fish then
if replicated.Remotes.CommF_:InvokeServer("Alchemist", "1") ~= -2 then
if replicated.Remotes.CommF_:InvokeServer("Alchemist", "1") == 0 then
replicated.Remotes.CommF_:InvokeServer("Alchemist", "2")
elseif replicated.Remotes.CommF_:InvokeServer("Alchemist", "1") == 1 then
local ok2 = plr.Backpack:FindFirstChild("Flower 1")
if not ok2 then
ok2 = plr.Character:FindFirstChild("Flower 1")
end
if ok2 then
local ok = plr.Backpack:FindFirstChild("Flower 2")
if not ok then
ok = plr.Character:FindFirstChild("Flower 2")
end
if not ok then
_tp(workspace.Flower2.CFrame)
elseif not plr.Backpack:FindFirstChild("Flower 3") then
if not plr.Character:FindFirstChild("Flower 3") then
local v985 = GetConnectionEnemies("Swan Pirate")
if v985 then
(function()
while true do
wait()
t9.Kill(v985, _G.Auto_Fish)
if plr.Backpack:FindFirstChild("Flower 3") then
break
elseif not v985.Parent or v985.Humanoid.Health <= 0 or _G.Auto_Fish == false then
break
end
end
end)()
else
_tp(CFrame.new(980.0985107421875, 121.331298828125, 1287.2093505859375))
end
end
end
else
_tp(workspace.Flower1.CFrame)
end
elseif replicated.Remotes.CommF_:InvokeServer("Alchemist", "1") == 2 then
replicated.Remotes.CommF_:InvokeServer("Alchemist", "3")
end
elseif replicated.Remotes.CommF_:InvokeServer("Wenlocktoad", "1") == 0 then
replicated.Remotes.CommF_:InvokeServer("Wenlocktoad", "2")
elseif replicated.Remotes.CommF_:InvokeServer("Wenlocktoad", "1") == 1 then
warn("Sea Beast Soon")
end
end
end)
end
end)()
end)
GRP_Race_Trials_Quest_V4 = t15.Race:AddLeftGroupbox("Trials Quest V4")
do
local v986 = GRP_Race_Trials_Quest_V4:AddLabel("")
spawn(function()
pcall(function()
(function()
while wait(0.2) do
v986:SetText("Tiers - V4 : " .. " " .. plr.Data.Race.C.Value)
end
end)()
end)
end)
end
local leverToggle = GRP_Race_Trials_Quest_V4:AddToggle("Auto_Pull_Lever", {
Text = "Auto Pull Lever",
Default = false,
Callback = function(enabled)
_G.Lver = enabled
end
})
spawn(function()
local LEVER = Vector3.new(28576, 14937, 76) -- place version 475
while task.wait(1) do
if _G.Lver then
pcall(function()
if replicated.Remotes.CommF_:InvokeServer("CheckTempleDoor") == true then
leverToggle:Set(false)
lib:Notify({ Title = "Temple of Time", Description = "The lever is already pulled", Duration = 5 })
return
end
local temple = workspace.Map:FindFirstChild("Temple of Time")
local lever = temple and temple:FindFirstChild("Lever")
if not lever or plr:DistanceFromCharacter(lever.Prompt.Position) > 3000 then
_tp(CFrame.new(LEVER))
return
end
local prompt = lever.Prompt:FindFirstChildOfClass("ProximityPrompt")
if prompt then
VoidRuntime.Nav.Goto(lever.Prompt.CFrame, function() return _G.Lver end)
fireproximityprompt(prompt)
end
end)
end
end
end)
do
Train = GRP_Race_Trials_Quest_V4:AddToggle("Auto_Train_V4", {
Text = "Auto Train V4",
Default = false,
Callback = function(p233)
_G.AcientOne = p233
end
})
end
do
spawn(function()
(function()
while wait(_G.AcientOne and Sec or 0.5) do
pcall(function()
if _G.AcientOne then
local t38 = {
"Reborn Skeleton",
"Living Zombie",
"Demonic Soul",
"Posessed Mummy"
}
local v990 = #t38
local n6 = 1
local v992 = v990 + 0
local v993 = 1 - n6
local exitTo
for i = 1, v990 do
if plr.Character:FindFirstChild("RaceEnergy").Value ~= 1 then
if plr.Character:FindFirstChild("RaceTransformed").Value == false then
local v996 = GetConnectionEnemies(t38)
if not v996 then
t9.FarmStep(t6, function() return false end)
continue
end
;(function()
while true do
wait()
t9.Kill(v996, _G.AcientOne)
if _G.AcientOne == false then
break
elseif v996.Humanoid.Health <= 0 or not v996.Parent then
break
end
end
end)()
end
continue
end
;(function()
repeat
vim1:SendKeyEvent(true, "Y", true, game)
replicated.Remotes.CommF_:InvokeServer("UpgradeRace", "Buy")
vim1:SendKeyEvent(false, "Y", true, game)
_tp(CFrame.new(-8987.041015625, 215.862060546875, 5886.71044921875))
exitTo = nil
local exitTo2
local Character, Character2, v1000
;(function()
while true do
v993 += n6
if not (n6 <= 0) then
exitTo2 = 1
break
end
if not (v993 >= v992) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo2 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value ~= false then
continue
end
v1000 = GetConnectionEnemies(t38)
if not v1000 then
exitTo2 = 3
break
end
;(function()
while true do
wait()
t9.Kill(v1000, _G.AcientOne)
if _G.AcientOne == false then
break
elseif v1000.Humanoid.Health <= 0 or not v1000.Parent then
break
end
end
end)()
end
end)()
if exitTo2 == 1 then
if v993 <= v992 then
(function()
while true do
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo = 1
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1000 = GetConnectionEnemies(t38)
if not v1000 then
exitTo = 2
break
end
local exitTo3
;(function()
while true do
wait()
t9.Kill(v1000, _G.AcientOne)
if _G.AcientOne == false then
break
elseif v1000.Humanoid.Health <= 0 or not v1000.Parent then
exitTo3 = 1
break
end
end
end)()
if exitTo3 == 1 then
local exitTo4
;(function()
while true do
v993 += n6
if not (n6 <= 0) then
exitTo4 = 1
break
end
if not (v993 >= v992) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo4 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value ~= false then
continue
end
v1000 = GetConnectionEnemies(t38)
if not v1000 then
exitTo4 = 3
break
end
;(function()
while true do
wait()
t9.Kill(v1000, _G.AcientOne)
if _G.AcientOne == false then
break
elseif v1000.Humanoid.Health <= 0 or not v1000.Parent then
break
end
end
end)()
end
end)()
if exitTo4 == 1 then
if v993 <= v992 then
continue
end
else
if exitTo4 == 2 then
exitTo = 1
elseif exitTo4 == 3 then
exitTo = 2
end
break
end
else
local exitTo5
;(function()
while true do
v993 += n6
if not (n6 <= 0) then
exitTo5 = 1
break
end
if not (v993 >= v992) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo5 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value ~= false then
continue
end
v1000 = GetConnectionEnemies(t38)
if not v1000 then
exitTo5 = 3
break
end
;(function()
while true do
wait()
t9.Kill(v1000, _G.AcientOne)
if _G.AcientOne == false then
break
elseif v1000.Humanoid.Health <= 0 or not v1000.Parent then
break
end
end
end)()
end
end)()
if exitTo5 == 1 then
if v993 <= v992 then
continue
end
else
if exitTo5 == 2 then
exitTo = 1
elseif exitTo5 == 3 then
exitTo = 2
end
break
end
end
else
local exitTo6
;(function()
while true do
v993 += n6
if not (n6 <= 0) then
exitTo6 = 1
break
end
if not (v993 >= v992) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo6 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value ~= false then
continue
end
v1000 = GetConnectionEnemies(t38)
if not v1000 then
exitTo6 = 3
break
end
;(function()
while true do
wait()
t9.Kill(v1000, _G.AcientOne)
if _G.AcientOne == false then
break
elseif v1000.Humanoid.Health <= 0 or not v1000.Parent then
break
end
end
end)()
end
end)()
if exitTo6 == 1 then
if v993 <= v992 then
continue
end
else
if exitTo6 == 2 then
exitTo = 1
elseif exitTo6 == 3 then
exitTo = 2
end
break
end
end
break
end
end)()
end
elseif exitTo2 == 2 then
exitTo = 1
elseif exitTo2 == 3 then
exitTo = 2
end
until exitTo ~= 1
end)()
if exitTo == 2 then
t9.FarmStep(t6, function() return false end)
continue
end
break
end
end
end)
end
end)()
end)
end
do
GRP_Race_Trials_Quest_V4:AddButton({
Text = "Teleport to Temple of Time",
Func = function()
if plr.Character then
if plr.Character:FindFirstChild("HumanoidRootPart") then
local cFrame = CFrame.new(-7754.033203125, 2998.953857421875, -404.75357055664062)
_tp(cFrame)
end
end
end
})
end
GRP_Race_Trials_Quest_V4:AddButton({
Text = "Teleport to Ancient One",
Func = function()
if plr.Character then
if plr.Character:FindFirstChild("HumanoidRootPart") then
local cFrame = CFrame.new(-5071.541015625, 314.5412902832, -3151.1098632812)
_tp(cFrame)
end
end
end
})
do
GRP_Race_Trials_Quest_V4:AddButton({
Text = "Teleport to Ancient Clock",
Func = function()
if plr.Character then
if plr.Character:FindFirstChild("HumanoidRootPart") then
local cFrame = CFrame.new(-12471.169921875, 374.94024658203, -7551.677734375)
_tp(cFrame)
end
end
end
})
end
do
Doors = GRP_Race_Trials_Quest_V4:AddToggle("Auto_Teleport_to_Race_Doors", {
Text = "Auto Teleport to Race Doors",
Default = false,
Callback = function(p234)
_G.TPDoor = p234
end
})
end
do
spawn(function()
(function()
while wait(_G.TPDoor and Sec or 0.5) do
pcall(function()
if _G.TPDoor then
if tostring(plr.Data.Race.Value) == "Mink" then
_tp(CFrame.new(29020.66015625, 14889.4267578125, -379.26828002929688))
elseif tostring(plr.Data.Race.Value) == "Fishman" then
_tp(CFrame.new(28224.056640625, 14889.4267578125, -210.58720397949219))
elseif tostring(plr.Data.Race.Value) == "Cyborg" then
_tp(CFrame.new(28492.4140625, 14894.4267578125, -422.11001586914062))
elseif tostring(plr.Data.Race.Value) == "Skypiea" then
_tp(CFrame.new(28967.408203125, 14918.0751953125, 234.31198120117188))
elseif tostring(plr.Data.Race.Value) == "Ghoul" then
_tp(CFrame.new(28672.720703125, 14889.1279296875, 454.59616088867188))
elseif tostring(plr.Data.Race.Value) == "Human" then
_tp(CFrame.new(29237.294921875, 14889.4267578125, -206.94955444335938))
end
end
end)
end
end)()
end)
end
Trials = GRP_Race_Trials_Quest_V4:AddToggle("Auto_Complete_Trial_Race", {
Text = "Auto Complete Trial Race",
Default = false,
Callback = function(p235)
_G.Complete_Trials = p235
end
})
GetSeaBeastTrial = function()
if not workspace.Map:FindFirstChild("FishmanTrial") then
return nil
end
if workspace._WorldOrigin.Locations:FindFirstChild("Trial of Water") then
FishmanTrial = workspace._WorldOrigin.Locations:FindFirstChild("Trial of Water")
end
if FishmanTrial then
local next_ = next
local children, v1010 = workspace.SeaBeasts:GetChildren()
for _, v1 in next_, children, v1010 do
if v1:FindFirstChild("HumanoidRootPart") and (v1.HumanoidRootPart.Position - FishmanTrial.Position).Magnitude <= 1500 and v1.Health.Value > 0 then
return v1
end
end
end
end
spawn(function()
(function()
while wait(_G.Complete_Trials and Sec or 0.5) do
pcall(function()
if _G.Complete_Trials and tostring(plr.Data.Race.Value) == "Mink" then
notween(workspace.Map.MinkTrial.Ceiling.CFrame * CFrame.new(0, -20, 0))
end
end)
end
end)()
end)
do
spawn(function()
(function()
while wait(_G.Complete_Trials and Sec or 0.5) do
pcall(function()
if _G.Complete_Trials and tostring(plr.Data.Race.Value) == "Fishman" and GetSeaBeastTrial() then
(function()
while true do
task.wait()
spawn(function()
_tp(CFrame.new(GetSeaBeastTrial().HumanoidRootPart.Position.X, game:GetService("Workspace").Map["WaterBase-Plane"].Position.Y + 300, GetSeaBeastTrial().HumanoidRootPart.Position.Z))
end)
MousePos = GetSeaBeastTrial().HumanoidRootPart.Position
Useskills("Melee", "Z")
Useskills("Melee", "X")
Useskills("Melee", "C")
wait(0.1)
Useskills("Sword", "Z")
Useskills("Sword", "X")
wait(0.1)
Useskills("Blox Fruit", "Z")
Useskills("Blox Fruit", "X")
Useskills("Blox Fruit", "C")
wait(0.1)
Useskills("Gun", "Z")
Useskills("Gun", "X")
if _G.Complete_Trials == false then
break
elseif not GetSeaBeastTrial() then
break
end
end
end)()
end
end)
end
end)()
end)
end
spawn(function()
(function()
while wait(_G.Complete_Trials and Sec or 0.5) do
pcall(function()
if _G.Complete_Trials and tostring(plr.Data.Race.Value) == "Cyborg" then
_tp(workspace.Map.CyborgTrial.Floor.CFrame * CFrame.new(0, 500, 0))
end
end)
end
end)()
end)
do
spawn(function()
(function()
while wait(_G.Complete_Trials and Sec or 0.5) do
pcall(function()
if _G.Complete_Trials and tostring(plr.Data.Race.Value) == "Skypiea" then
notween(workspace.Map.SkyTrial.Model.FinishPart.CFrame)
end
end)
end
end)()
end)
end
spawn(function()
(function()
while wait(_G.Complete_Trials and 0.1 or 0.5) do
pcall(function()
if _G.Complete_Trials and (tostring(plr.Data.Race.Value) == "Human" or tostring(plr.Data.Race.Value) == "Ghoul") then
local v1013 = GetConnectionEnemies({
"Ancient Vampire",
"Ancient Zombie"
})
if v1013 then
(function()
while true do
wait()
t9.Kill(v1013, _G.Complete_Trials)
if _G.Complete_Trials == false then
break
elseif not v1013.Parent or v1013.Humanoid.Health <= 0 then
break
end
end
end)()
end
end
end)
end
end)()
end)
do
AutoKill = GRP_Race_Trials_Quest_V4:AddToggle("Auto_Kill_Player_After_Trial", {
Text = "Auto Kill Player After Trial",
Default = false,
Callback = function(p236)
_G.Defeating = p236
end
})
end
do
spawn(function()
(function()
while task.wait(_G.Defeating and Sec or 0.5) do
pcall(function()
if _G.Defeating then
for _, child in pairs(workspace.Characters:GetChildren()) do
if child.Name ~= plr.Name and child.Humanoid.Health > 0 and child:FindFirstChild("HumanoidRootPart") and child.Parent and (Root.Position - child.HumanoidRootPart.Position).Magnitude <= 250 then
(function()
while true do
task.wait()
EquipWeapon(_G.SelectWeapon)
_tp(child.HumanoidRootPart.CFrame * CFrame.new(0, 0, 15))
sethiddenproperty(plr, "SimulationRadius", math.huge)
if _G.Defeating == false then
break
elseif child.Humanoid.Health <= 0 or not child.Parent or not child:FindFirstChild("HumanoidRootPart") or not child:FindFirstChild("Humanoid") then
break
end
end
end)()
end
end
end
end)
end
end)()
end)
end
GRP_Prehistoric_Dojo_Quest = t15.Prehistoric:AddLeftGroupbox("Dojo Quest")
do
GRP_Prehistoric_Dojo_Quest:AddButton({
Text = "Dojo Quest",
Func = function()
replicated.Remotes.CommF_:InvokeServer("requestEntrance", Vector3.new(5661.5322265625, 1013.0907592773438, -334.96499633789062))
_tp(CFrame.new(5814.42724609375, 1208.3267822265625, 884.57855224609375))
end
})
end
GRP_Prehistoric_Dojo_Quest:AddToggle("Auto_Dojo_Trainer", {
Text = "Auto Dojo Trainer (not Orange / Blue belt)",
Default = false,
Callback = function(enabled)
_G.Dojoo = enabled
end
})
do
local dojoLabel = GRP_Prehistoric_Dojo_Quest:AddLabel("Dojo: -")
local DOJO = CFrame.new(5865.0234375, 1208.3154296875, 871.15185546875)
local BELT_FEATURES = {
Yellow = { "SeaBeast1", "TerrorShark", "Shark", "Piranha", "MobCrew", "FishBoat", "SailBoats" },
Green = { "SailBoats" },
Purple = { "FarmEliteHunt" },
Red = { "FishBoat", "SailBoats" },
Black = { "FullPrehistoric" }
}
local active
local function setFeatures(belt)
if active == belt then
return
end
for _, flag in ipairs(BELT_FEATURES[active] or {}) do
_G[flag] = false
end
active = belt
for _, flag in ipairs(BELT_FEATURES[belt] or {}) do
_G[flag] = true
end
end
local function dojo(command)
return replicated.Modules.Net["RF/InteractDragonQuest"]:InvokeServer({ NPC = "Dojo Trainer", Command = command })
end
local function atDojo()
local root = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
if root and (root.Position - DOJO.Position).Magnitude < 50 then
return true
end
_tp(DOJO)
end
spawn(function()
local quest, checked = nil, 0
while wait(_G.Dojoo and 0.2 or 0.5) do
if _G.Dojoo then
pcall(function()
if not quest or os.clock() - checked > 10 then
checked = os.clock()
local response = dojo("RequestQuest")
if response == false then
checked = 0
setFeatures(nil)
dojoLabel:SetText("Dojo: flying to the trainer")
atDojo()
return
end
quest = type(response) == "table" and response.Quest or nil
if not quest then
setFeatures(nil)
dojoLabel:SetText("Dojo: " .. (type(response) ~= "table" and (GetIn("Dojo Belt (Black)") and "all belts done" or "locked (needs the Dragon Talon style first)")
or response.Completed and "all belts done"
or response.Timeout and "done for today, come back tomorrow"
or "no quest"))
return
end
dojoLabel:SetText(("Dojo: %s belt, %s / %s"):format(quest.BeltName, tostring(quest.Progress), tostring(quest.Goal)))
end
if not quest then
return
end
if quest.Progress >= quest.Goal then
setFeatures(nil)
if atDojo() then
dojo("ClaimQuest")
quest = nil
task.wait(1)
end
elseif quest.BeltName == "White" then
t9.FarmStep({ "Skull Slayer" }, function()
return _G.Dojoo and os.clock() - checked < 10
end)
else
setFeatures(quest.BeltName)
end
end)
elseif active or quest then
setFeatures(nil)
quest = nil
end
end
end)
end
GRP_Prehistoric_Dojo_Quest:AddToggle("Auto_Dragon_Hunter", {
Text = "Auto Dragon Hunter (Blaze Ember)",
Default = false,
Callback = function(p238)
_G.FarmBlazeEM = p238
end
})
do
local trees, listed, listedMap = {}, 0, nil
local hitAt = {}
local score = {}
function VoidRuntime.BreakTrees(map, isOn)
local root = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
if not root then
return
end
if listedMap ~= map or os.clock() - listed > 10 then
trees, listed, listedMap = {}, os.clock(), map
for _, descendant in ipairs(map:GetDescendants()) do
if descendant:IsA("Model") and descendant.Name == "Tree" then
local position = descendant:GetPivot().Position
local part = descendant:FindFirstChildWhichIsA("BasePart", true)
if part and (score[part.Name] or 0) > -3 then
table.insert(trees, { Model = descendant, Kind = part.Name, Position = position, Key = ("%d %d"):format(position.X, position.Z) })
end
end
end
end
local nearest
local nearestDistance = math.huge
for _, tree in ipairs(trees) do
local distance = (tree.Position - root.Position).Magnitude
if distance < nearestDistance and tree.Model.Parent and os.clock() - (hitAt[tree.Key] or -math.huge) > 15 then
nearest, nearestDistance = tree, distance
end
end
local part = nearest and nearest.Model:FindFirstChildWhichIsA("BasePart", true)
if not part then
listed = 0
task.wait(0.5)
return
end
_tp(CFrame.new(nearest.Position + Vector3.new(0, 28, 0)))
if nearestDistance > 35 then
return
end
if not GetBP("Skull Guitar") and GetWP("Skull Guitar") then
replicated.Remotes.CommF_:InvokeServer("LoadItem", "Skull Guitar")
task.wait(1)
end
local guitar = GetBP("Skull Guitar")
if guitar then
if guitar.Parent ~= plr.Character then
plr.Character.Humanoid:EquipTool(guitar)
task.wait(0.4)
end
if not VoidRuntime.Aim.ShootGun(part) then
return
end
local deadline = os.clock() + 1.2
repeat
task.wait(0.1)
until not nearest.Model.Parent or os.clock() > deadline
else
VoidRuntime.Sail.Skills(part, function()
return isOn() and nearest.Model.Parent ~= nil
end)
end
local kind = nearest.Kind
score[kind] = math.min((score[kind] or 0) + (nearest.Model.Parent and -1 or 2), 10)
if score[kind] == -3 then
listed = 0
end
for _, tree in ipairs(trees) do
if (tree.Position - nearest.Position).Magnitude < 25 then
hitAt[tree.Key] = os.clock()
end
end
end
end
do
local hunterLabel = GRP_Prehistoric_Dojo_Quest:AddLabel("Dragon Hunter: -")
local HUNTER = CFrame.new(5862, 1208, 811)
local MOBS = { "Hydra Enforcer", "Venomous Assailant" }
local text -- current quest, nil = has to be asked for
local askedAt = 0
local left = 0 -- embers still to come from it
local function hunter(context)
return replicated.Modules.Net["RF/DragonHunter"]:InvokeServer({ Context = context })
end
VoidRuntime.Connect(replicated.Modules.Net["RE/DragonDojoEmber"].OnClientEvent, function(data)
if not _G.FarmBlazeEM or type(data) ~= "table" or data.Context ~= "SpawnEmber" then
return
end
left -= #data.Embers
if left <= 0 then
text = nil
end
task.wait(2)
for _ = 1, #data.Embers do
task.wait(0.3)
replicated.Modules.Net["RE/DragonDojoEmber"]:FireServer()
end
end)
local function askForQuest(root)
if (root.Position - HUNTER.Position).Magnitude > 20 then
hunterLabel:SetText("Dragon Hunter: flying to the NPC")
_tp(HUNTER)
return
end
local response = hunter("Check")
if response == "Locked" then
hunterLabel:SetText("Dragon Hunter: locked (needs dojo belts first)")
task.wait(5)
elseif type(response) == "table" then
text = response.Text or (hunter("RequestQuest") or {}).Text
askedAt = os.clock()
local done, goal = tostring(text):match("(%d+)/(%d+)")
goal = tonumber(goal or tostring(text):match("%d+")) or 1
left = tostring(text):find("tree") and 1 or goal - (tonumber(done) or 0)
else
task.wait(1)
end
end
local function step()
local root = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
if not root then
return
end
if not text or os.clock() - askedAt > 120 then
text = nil
askForQuest(root)
return
end
hunterLabel:SetText("Dragon Hunter: " .. text:gsub("<.->", ""))
for _, name in ipairs(MOBS) do
if text:find(name, 1, true) then
t9.FarmStep({ name }, function()
return _G.FarmBlazeEM and text ~= nil
end)
return
end
end
if text:find("tree") then
VoidRuntime.BreakTrees(workspace.Map.Waterfall, function()
return _G.FarmBlazeEM and text ~= nil
end)
end
end
spawn(function()
while task.wait(_G.FarmBlazeEM and 0.1 or 0.5) do
if _G.FarmBlazeEM then
pcall(step)
else
text = nil
end
end
end)
end
GRP_Prehistoric_Drago_Trial = t15.Prehistoric:AddLeftGroupbox("Drago Trial")
do
GetQuestDracoLevel = function()
return replicated.Modules.Net:FindFirstChild("RF/InteractDragonQuest"):InvokeServer(unpack({ {
NPC = "Dragon Wizard",
Command = "Upgrade"
} }))
end
end
Toggle = GRP_Prehistoric_Drago_Trial:AddToggle("Tween_To_Upgrade_Droco_Trial", {
Text = "Tween To Upgrade Droco Trial",
Default = false,
Callback = function(p242)
_G.UPGDrago = p242
end
})
do
spawn(function()
(function()
while wait(_G.UPGDrago and Sec or 0.5) do
pcall(function()
if _G.UPGDrago then
if GetQuestDracoLevel() == false then
return nil
end
if GetQuestDracoLevel() == true then
if (CFrame.new(5814.42724609375, 1208.3267822265625, 884.57855224609375).Position - Root.Position).Magnitude >= 300 then
_tp(CFrame.new(5814.42724609375, 1208.3267822265625, 884.57855224609375))
else
_tp(CFrame.new(5814.42724609375, 1208.3267822265625, 884.57855224609375))
replicated.Modules.Net:FindFirstChild("RF/InteractDragonQuest"):InvokeServer(unpack({ {
NPC = "Dragon Wizard",
Command = "Upgrade"
} }))
end
end
end
end)
end
end)()
end)
end
do
Toggle = GRP_Prehistoric_Drago_Trial:AddToggle("Auto_Drago_(V1)", {
Text = "Auto Drago (V1)",
Default = false,
Callback = function(p243)
_G.DragoV1 = p243
end
})
end
do
spawn(function()
(function()
while wait(_G.DragoV1 and Sec or 0.5) do
pcall(function()
if _G.DragoV1 and GetM("Dragon Egg") <= 0 then
(function()
while true do
wait()
_G.Prehis_Find = true
_G.Prehis_Skills = true
_G.Prehis_DE = true
if _G.DragoV1 then
if GetM("Dragon Egg") >= 1 then
break
end
else
break
end
end
end)()
_G.Prehis_Find = false
_G.Prehis_Skills = false
_G.Prehis_DE = false
end
end)
end
end)()
end)
end
do
fireflower = GRP_Prehistoric_Drago_Trial:AddToggle("Auto_Drago_(V2)", {
Text = "Auto Drago (V2)",
Default = false,
Callback = function(p244)
_G.AutoFireFlowers = p244
end
})
end
do
spawn(function()
(function()
while wait(_G.AutoFireFlowers and Sec or 0.5) do
if _G.AutoFireFlowers then
local FireFlowers = workspace:FindFirstChild("FireFlowers")
local v1041 = GetConnectionEnemies("Forest Pirate")
if v1041 then
(function()
while true do
wait()
t9.Kill(v1041, _G.AutoFireFlowers)
if _G.AutoFireFlowers then
if not v1041.Parent or v1041.Humanoid.Health <= 0 or FireFlowers then
break
end
else
break
end
end
end)()
else
_tp(CFrame.new(-13206.452148438, 425.89199829102, -7964.5537109375))
end
if FireFlowers then
for _, child in pairs(FireFlowers:GetChildren()) do
if child:IsA("Model") and child.PrimaryPart then
local Position = child.PrimaryPart.Position
if (Position - game.Players.LocalPlayer.Character.HumanoidRootPart.Position).Magnitude <= 100 then
vim1:SendKeyEvent(true, "E", true, game)
wait(1.5)
vim1:SendKeyEvent(false, "E", true, game)
else
_tp(CFrame.new(Position))
end
end
end
end
end
end
end)()
end)
end
Toggle = GRP_Prehistoric_Drago_Trial:AddToggle("Auto_Drago_(V3)", {
Text = "Auto Drago (V3)",
Default = false,
Callback = function(p245)
_G.DragoV3 = p245
end
})
do
spawn(function()
(function()
while wait(_G.DragoV3 and Sec or 0.5) do
pcall(function()
if _G.DragoV3 then
(function()
repeat
wait()
_G.DangerSc = "Lv Infinite"
_G.SailBoats = true
_G.TerrorShark = true
until not _G.DragoV3
end)()
_G.DangerSc = "Lv 1"
_G.SailBoats = false
_G.TerrorShark = false
end
end)
end
end)()
end)
end
do
Toggle = GRP_Prehistoric_Drago_Trial:AddToggle("Auto_Relic_Drago_Trial_[Beta]", {
Text = "Auto Relic Drago Trial [Beta]",
Default = false,
Callback = function(p246)
_G.Relic123 = p246
end
})
end
do
spawn(function()
(function()
while wait(_G.Relic123 and Sec or 0.5) do
if _G.Relic123 then
pcall(function()
if workspace.Map:FindFirstChild("DracoTrial") then
replicated.Remotes.DracoTrial:InvokeServer()
wait(0.5)
;(function()
while true do
wait()
_tp(CFrame.new(-39934.9765625, 10685.359375, 22999.34375))
if _G.Relic123 then
if Root.Position == CFrame.new(-39934.9765625, 10685.359375, 22999.34375).Position then
break
end
else
break
end
end
end)()
;(function()
while true do
wait()
_tp(CFrame.new(-40511.25390625, 9376.4013671875, 23458.37890625))
if _G.Relic123 then
if Root.Position == CFrame.new(-40511.25390625, 9376.4013671875, 23458.37890625).Position then
break
end
else
break
end
end
end)()
wait(2.5)
;(function()
while true do
wait()
_tp(CFrame.new(-39914.65625, 10685.384765625, 23000.177734375))
if _G.Relic123 then
if Root.Position == CFrame.new(-39914.65625, 10685.384765625, 23000.177734375).Position then
break
end
else
break
end
end
end)()
;(function()
while true do
wait()
_tp(CFrame.new(-40045.83203125, 9376.3984375, 22791.287109375))
if _G.Relic123 then
if Root.Position == CFrame.new(-40045.83203125, 9376.3984375, 22791.287109375).Position then
break
end
else
break
end
end
end)()
wait(2.5)
;(function()
while true do
wait()
_tp(CFrame.new(-39908.5, 10685.4052734375, 22990.04296875))
if _G.Relic123 then
if Root.Position == CFrame.new(-39908.5, 10685.4052734375, 22990.04296875).Position then
break
end
else
break
end
end
end)()
;(function()
while true do
wait()
_tp(CFrame.new(-39609.5, 9376.400390625, 23472.94335975))
if _G.Relic123 then
if Root.Position == CFrame.new(-39609.5, 9376.400390625, 23472.94335975).Position then
break
end
else
break
end
end
end)()
else
local TrialTeleport = (workspace.Map:FindFirstChild("PrehistoricIsland") and workspace.Map.PrehistoricIsland:FindFirstChild("TrialTeleport"))
if TrialTeleport then
if TrialTeleport:IsA("Part") then
_tp(CFrame.new(TrialTeleport.Position))
end
end
end
end)
end
end
end)()
end)
end
Toggle = GRP_Prehistoric_Drago_Trial:AddToggle("Auto_Train_Drago_v4", {
Text = "Auto Train Drago v4",
Default = false,
Callback = function(p247)
_G.TrainDrago = p247
end
})
do
spawn(function()
(function()
while wait(_G.TrainDrago and Sec or 0.5) do
pcall(function()
if _G.TrainDrago then
local t40 = {
"Venomous Assailant",
"Hydra Enforcer"
}
local v1047 = #t40
local n8 = 1
local v1049 = v1047 + 0
local v1050 = 1 - n8
local exitTo
for i = 1, v1047 do
if plr.Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo = 1
break
end
if plr.Character:FindFirstChild("RaceTransformed").Value == false then
local v1053 = GetConnectionEnemies(t40)
if not v1053 then
exitTo = 2
break
end
;(function()
while true do
wait()
t9.Kill(v1053, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1053.Humanoid.Health <= 0 or not v1053.Parent then
break
end
end
end)()
end
end
local exitTo2, exitTo5, Character, Character2, v1058, exitTo6, exitTo7, exitTo8, exitTo9, exitTo10, exitTo19
if exitTo == 1 then
vim1:SendKeyEvent(true, "Y", true, game)
replicated.Remotes.CommF_:InvokeServer("UpgradeRace", "Buy", 2)
vim1:SendKeyEvent(false, "Y", true, game)
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo2 = nil
exitTo5 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo5 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo5 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo5 == 1 then
if v1050 <= v1049 then
local exitTo18
;(function()
while true do
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo18 = 1
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
exitTo6 = nil
;(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
exitTo6 = 1
break
end
end
end)()
if exitTo6 == 1 then
exitTo7 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo7 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo7 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo7 == 1 then
if v1050 <= v1049 then
continue
end
exitTo18 = 8
break
end
exitTo18 = 7
break
end
exitTo8 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo8 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo8 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo8 == 1 then
if v1050 <= v1049 then
continue
end
exitTo18 = 6
break
end
exitTo18 = 5
break
end
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo9 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo9 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo9 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo9 == 1 then
if v1050 <= v1049 then
continue
end
exitTo18 = 4
break
end
exitTo18 = 3
break
end
exitTo10 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo10 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo10 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo10 == 1 then
if v1050 <= v1049 then
continue
end
exitTo18 = 2
break
end
break
end
end)()
if exitTo18 == 1 then
exitTo2 = 1
if exitTo2 == 1 then
(function()
while true do
vim1:SendKeyEvent(true, "Y", true, game)
replicated.Remotes.CommF_:InvokeServer("UpgradeRace", "Buy", 2)
vim1:SendKeyEvent(false, "Y", true, game)
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo2 = nil
exitTo5 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo5 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo5 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo5 == 1 then
if v1050 <= v1049 then
exitTo19 = nil
;(function()
while true do
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo19 = 1
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
exitTo6 = nil
;(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
exitTo6 = 1
break
end
end
end)()
if exitTo6 == 1 then
exitTo7 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo7 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo7 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo7 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 8
break
end
exitTo19 = 7
break
end
exitTo8 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo8 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo8 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo8 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 6
break
end
exitTo19 = 5
break
end
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo9 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo9 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo9 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo9 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 4
break
end
exitTo19 = 3
break
end
exitTo10 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo10 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo10 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo10 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 2
break
end
break
end
end)()
if exitTo19 == 1 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 2 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 3 then
if exitTo9 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 4 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 5 then
if exitTo8 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 6 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 7 then
if exitTo7 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 8 then
if exitTo2 == 1 then
continue
end
elseif exitTo10 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo5 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
break
end
end)()
end
elseif exitTo18 == 2 then
if exitTo2 == 1 then
(function()
while true do
vim1:SendKeyEvent(true, "Y", true, game)
replicated.Remotes.CommF_:InvokeServer("UpgradeRace", "Buy", 2)
vim1:SendKeyEvent(false, "Y", true, game)
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo2 = nil
exitTo5 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo5 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo5 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo5 == 1 then
if v1050 <= v1049 then
exitTo19 = nil
;(function()
while true do
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo19 = 1
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
exitTo6 = nil
;(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
exitTo6 = 1
break
end
end
end)()
if exitTo6 == 1 then
exitTo7 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo7 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo7 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo7 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 8
break
end
exitTo19 = 7
break
end
exitTo8 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo8 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo8 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo8 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 6
break
end
exitTo19 = 5
break
end
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo9 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo9 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo9 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo9 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 4
break
end
exitTo19 = 3
break
end
exitTo10 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo10 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo10 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo10 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 2
break
end
break
end
end)()
if exitTo19 == 1 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 2 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 3 then
if exitTo9 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 4 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 5 then
if exitTo8 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 6 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 7 then
if exitTo7 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 8 then
if exitTo2 == 1 then
continue
end
elseif exitTo10 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo5 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
break
end
end)()
end
elseif exitTo18 == 3 then
if exitTo9 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
(function()
while true do
vim1:SendKeyEvent(true, "Y", true, game)
replicated.Remotes.CommF_:InvokeServer("UpgradeRace", "Buy", 2)
vim1:SendKeyEvent(false, "Y", true, game)
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo2 = nil
exitTo5 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo5 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo5 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo5 == 1 then
if v1050 <= v1049 then
exitTo19 = nil
;(function()
while true do
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo19 = 1
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
exitTo6 = nil
;(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
exitTo6 = 1
break
end
end
end)()
if exitTo6 == 1 then
exitTo7 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo7 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo7 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo7 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 8
break
end
exitTo19 = 7
break
end
exitTo8 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo8 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo8 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo8 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 6
break
end
exitTo19 = 5
break
end
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo9 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo9 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo9 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo9 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 4
break
end
exitTo19 = 3
break
end
exitTo10 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo10 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo10 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo10 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 2
break
end
break
end
end)()
if exitTo19 == 1 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 2 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 3 then
if exitTo9 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 4 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 5 then
if exitTo8 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 6 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 7 then
if exitTo7 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 8 then
if exitTo2 == 1 then
continue
end
elseif exitTo10 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo5 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
break
end
end)()
end
elseif exitTo2 == 1 then
(function()
while true do
vim1:SendKeyEvent(true, "Y", true, game)
replicated.Remotes.CommF_:InvokeServer("UpgradeRace", "Buy", 2)
vim1:SendKeyEvent(false, "Y", true, game)
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo2 = nil
exitTo5 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo5 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo5 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo5 == 1 then
if v1050 <= v1049 then
exitTo19 = nil
;(function()
while true do
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo19 = 1
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
exitTo6 = nil
;(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
exitTo6 = 1
break
end
end
end)()
if exitTo6 == 1 then
exitTo7 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo7 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo7 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo7 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 8
break
end
exitTo19 = 7
break
end
exitTo8 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo8 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo8 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo8 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 6
break
end
exitTo19 = 5
break
end
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo9 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo9 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo9 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo9 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 4
break
end
exitTo19 = 3
break
end
exitTo10 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo10 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo10 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo10 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 2
break
end
break
end
end)()
if exitTo19 == 1 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 2 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 3 then
if exitTo9 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 4 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 5 then
if exitTo8 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 6 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 7 then
if exitTo7 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 8 then
if exitTo2 == 1 then
continue
end
elseif exitTo10 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo5 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
break
end
end)()
end
elseif exitTo18 == 4 then
if exitTo2 == 1 then
(function()
while true do
vim1:SendKeyEvent(true, "Y", true, game)
replicated.Remotes.CommF_:InvokeServer("UpgradeRace", "Buy", 2)
vim1:SendKeyEvent(false, "Y", true, game)
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo2 = nil
exitTo5 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo5 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo5 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo5 == 1 then
if v1050 <= v1049 then
exitTo19 = nil
;(function()
while true do
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo19 = 1
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
exitTo6 = nil
;(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
exitTo6 = 1
break
end
end
end)()
if exitTo6 == 1 then
exitTo7 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo7 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo7 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo7 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 8
break
end
exitTo19 = 7
break
end
exitTo8 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo8 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo8 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo8 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 6
break
end
exitTo19 = 5
break
end
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo9 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo9 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo9 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo9 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 4
break
end
exitTo19 = 3
break
end
exitTo10 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo10 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo10 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo10 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 2
break
end
break
end
end)()
if exitTo19 == 1 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 2 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 3 then
if exitTo9 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 4 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 5 then
if exitTo8 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 6 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 7 then
if exitTo7 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 8 then
if exitTo2 == 1 then
continue
end
elseif exitTo10 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo5 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
break
end
end)()
end
elseif exitTo18 == 5 then
if exitTo8 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
(function()
while true do
vim1:SendKeyEvent(true, "Y", true, game)
replicated.Remotes.CommF_:InvokeServer("UpgradeRace", "Buy", 2)
vim1:SendKeyEvent(false, "Y", true, game)
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo2 = nil
exitTo5 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo5 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo5 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo5 == 1 then
if v1050 <= v1049 then
exitTo19 = nil
;(function()
while true do
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo19 = 1
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
exitTo6 = nil
;(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
exitTo6 = 1
break
end
end
end)()
if exitTo6 == 1 then
exitTo7 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo7 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo7 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo7 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 8
break
end
exitTo19 = 7
break
end
exitTo8 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo8 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo8 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo8 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 6
break
end
exitTo19 = 5
break
end
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo9 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo9 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo9 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo9 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 4
break
end
exitTo19 = 3
break
end
exitTo10 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo10 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo10 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo10 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 2
break
end
break
end
end)()
if exitTo19 == 1 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 2 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 3 then
if exitTo9 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 4 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 5 then
if exitTo8 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 6 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 7 then
if exitTo7 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 8 then
if exitTo2 == 1 then
continue
end
elseif exitTo10 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo5 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
break
end
end)()
end
elseif exitTo2 == 1 then
(function()
while true do
vim1:SendKeyEvent(true, "Y", true, game)
replicated.Remotes.CommF_:InvokeServer("UpgradeRace", "Buy", 2)
vim1:SendKeyEvent(false, "Y", true, game)
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo2 = nil
exitTo5 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo5 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo5 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo5 == 1 then
if v1050 <= v1049 then
exitTo19 = nil
;(function()
while true do
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo19 = 1
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
exitTo6 = nil
;(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
exitTo6 = 1
break
end
end
end)()
if exitTo6 == 1 then
exitTo7 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo7 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo7 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo7 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 8
break
end
exitTo19 = 7
break
end
exitTo8 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo8 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo8 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo8 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 6
break
end
exitTo19 = 5
break
end
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo9 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo9 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo9 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo9 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 4
break
end
exitTo19 = 3
break
end
exitTo10 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo10 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo10 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo10 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 2
break
end
break
end
end)()
if exitTo19 == 1 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 2 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 3 then
if exitTo9 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 4 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 5 then
if exitTo8 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 6 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 7 then
if exitTo7 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 8 then
if exitTo2 == 1 then
continue
end
elseif exitTo10 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo5 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
break
end
end)()
end
elseif exitTo18 == 6 then
if exitTo2 == 1 then
(function()
while true do
vim1:SendKeyEvent(true, "Y", true, game)
replicated.Remotes.CommF_:InvokeServer("UpgradeRace", "Buy", 2)
vim1:SendKeyEvent(false, "Y", true, game)
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo2 = nil
exitTo5 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo5 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo5 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo5 == 1 then
if v1050 <= v1049 then
exitTo19 = nil
;(function()
while true do
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo19 = 1
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
exitTo6 = nil
;(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
exitTo6 = 1
break
end
end
end)()
if exitTo6 == 1 then
exitTo7 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo7 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo7 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo7 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 8
break
end
exitTo19 = 7
break
end
exitTo8 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo8 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo8 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo8 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 6
break
end
exitTo19 = 5
break
end
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo9 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo9 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo9 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo9 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 4
break
end
exitTo19 = 3
break
end
exitTo10 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo10 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo10 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo10 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 2
break
end
break
end
end)()
if exitTo19 == 1 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 2 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 3 then
if exitTo9 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 4 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 5 then
if exitTo8 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 6 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 7 then
if exitTo7 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 8 then
if exitTo2 == 1 then
continue
end
elseif exitTo10 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo5 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
break
end
end)()
end
elseif exitTo18 == 7 then
if exitTo7 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
(function()
while true do
vim1:SendKeyEvent(true, "Y", true, game)
replicated.Remotes.CommF_:InvokeServer("UpgradeRace", "Buy", 2)
vim1:SendKeyEvent(false, "Y", true, game)
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo2 = nil
exitTo5 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo5 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo5 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo5 == 1 then
if v1050 <= v1049 then
exitTo19 = nil
;(function()
while true do
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo19 = 1
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
exitTo6 = nil
;(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
exitTo6 = 1
break
end
end
end)()
if exitTo6 == 1 then
exitTo7 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo7 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo7 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo7 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 8
break
end
exitTo19 = 7
break
end
exitTo8 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo8 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo8 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo8 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 6
break
end
exitTo19 = 5
break
end
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo9 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo9 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo9 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo9 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 4
break
end
exitTo19 = 3
break
end
exitTo10 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo10 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo10 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo10 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 2
break
end
break
end
end)()
if exitTo19 == 1 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 2 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 3 then
if exitTo9 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 4 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 5 then
if exitTo8 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 6 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 7 then
if exitTo7 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 8 then
if exitTo2 == 1 then
continue
end
elseif exitTo10 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo5 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
break
end
end)()
end
elseif exitTo2 == 1 then
(function()
while true do
vim1:SendKeyEvent(true, "Y", true, game)
replicated.Remotes.CommF_:InvokeServer("UpgradeRace", "Buy", 2)
vim1:SendKeyEvent(false, "Y", true, game)
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo2 = nil
exitTo5 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo5 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo5 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo5 == 1 then
if v1050 <= v1049 then
exitTo19 = nil
;(function()
while true do
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo19 = 1
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
exitTo6 = nil
;(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
exitTo6 = 1
break
end
end
end)()
if exitTo6 == 1 then
exitTo7 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo7 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo7 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo7 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 8
break
end
exitTo19 = 7
break
end
exitTo8 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo8 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo8 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo8 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 6
break
end
exitTo19 = 5
break
end
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo9 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo9 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo9 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo9 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 4
break
end
exitTo19 = 3
break
end
exitTo10 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo10 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo10 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo10 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 2
break
end
break
end
end)()
if exitTo19 == 1 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 2 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 3 then
if exitTo9 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 4 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 5 then
if exitTo8 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 6 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 7 then
if exitTo7 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 8 then
if exitTo2 == 1 then
continue
end
elseif exitTo10 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo5 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
break
end
end)()
end
elseif exitTo18 == 8 then
if exitTo2 == 1 then
(function()
while true do
vim1:SendKeyEvent(true, "Y", true, game)
replicated.Remotes.CommF_:InvokeServer("UpgradeRace", "Buy", 2)
vim1:SendKeyEvent(false, "Y", true, game)
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo2 = nil
exitTo5 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo5 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo5 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo5 == 1 then
if v1050 <= v1049 then
exitTo19 = nil
;(function()
while true do
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo19 = 1
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
exitTo6 = nil
;(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
exitTo6 = 1
break
end
end
end)()
if exitTo6 == 1 then
exitTo7 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo7 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo7 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo7 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 8
break
end
exitTo19 = 7
break
end
exitTo8 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo8 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo8 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo8 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 6
break
end
exitTo19 = 5
break
end
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo9 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo9 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo9 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo9 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 4
break
end
exitTo19 = 3
break
end
exitTo10 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo10 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo10 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo10 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 2
break
end
break
end
end)()
if exitTo19 == 1 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 2 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 3 then
if exitTo9 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 4 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 5 then
if exitTo8 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 6 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 7 then
if exitTo7 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 8 then
if exitTo2 == 1 then
continue
end
elseif exitTo10 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo5 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
break
end
end)()
end
elseif exitTo10 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
(function()
while true do
vim1:SendKeyEvent(true, "Y", true, game)
replicated.Remotes.CommF_:InvokeServer("UpgradeRace", "Buy", 2)
vim1:SendKeyEvent(false, "Y", true, game)
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo2 = nil
exitTo5 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo5 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo5 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo5 == 1 then
if v1050 <= v1049 then
exitTo19 = nil
;(function()
while true do
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo19 = 1
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
exitTo6 = nil
;(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
exitTo6 = 1
break
end
end
end)()
if exitTo6 == 1 then
exitTo7 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo7 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo7 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo7 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 8
break
end
exitTo19 = 7
break
end
exitTo8 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo8 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo8 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo8 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 6
break
end
exitTo19 = 5
break
end
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo9 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo9 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo9 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo9 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 4
break
end
exitTo19 = 3
break
end
exitTo10 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo10 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo10 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo10 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 2
break
end
break
end
end)()
if exitTo19 == 1 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 2 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 3 then
if exitTo9 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 4 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 5 then
if exitTo8 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 6 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 7 then
if exitTo7 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 8 then
if exitTo2 == 1 then
continue
end
elseif exitTo10 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo5 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
break
end
end)()
end
elseif exitTo2 == 1 then
(function()
while true do
vim1:SendKeyEvent(true, "Y", true, game)
replicated.Remotes.CommF_:InvokeServer("UpgradeRace", "Buy", 2)
vim1:SendKeyEvent(false, "Y", true, game)
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo2 = nil
exitTo5 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo5 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo5 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo5 == 1 then
if v1050 <= v1049 then
exitTo19 = nil
;(function()
while true do
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo19 = 1
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
exitTo6 = nil
;(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
exitTo6 = 1
break
end
end
end)()
if exitTo6 == 1 then
exitTo7 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo7 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo7 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo7 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 8
break
end
exitTo19 = 7
break
end
exitTo8 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo8 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo8 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo8 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 6
break
end
exitTo19 = 5
break
end
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo9 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo9 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo9 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo9 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 4
break
end
exitTo19 = 3
break
end
exitTo10 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo10 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo10 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo10 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 2
break
end
break
end
end)()
if exitTo19 == 1 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 2 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 3 then
if exitTo9 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 4 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 5 then
if exitTo8 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 6 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 7 then
if exitTo7 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 8 then
if exitTo2 == 1 then
continue
end
elseif exitTo10 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo5 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
break
end
end)()
end
elseif exitTo2 == 1 then
(function()
while true do
vim1:SendKeyEvent(true, "Y", true, game)
replicated.Remotes.CommF_:InvokeServer("UpgradeRace", "Buy", 2)
vim1:SendKeyEvent(false, "Y", true, game)
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo2 = nil
exitTo5 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo5 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo5 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo5 == 1 then
if v1050 <= v1049 then
exitTo19 = nil
;(function()
while true do
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo19 = 1
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
exitTo6 = nil
;(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
exitTo6 = 1
break
end
end
end)()
if exitTo6 == 1 then
exitTo7 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo7 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo7 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo7 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 8
break
end
exitTo19 = 7
break
end
exitTo8 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo8 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo8 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo8 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 6
break
end
exitTo19 = 5
break
end
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo9 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo9 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo9 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo9 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 4
break
end
exitTo19 = 3
break
end
exitTo10 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo10 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo10 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo10 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 2
break
end
break
end
end)()
if exitTo19 == 1 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 2 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 3 then
if exitTo9 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 4 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 5 then
if exitTo8 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 6 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 7 then
if exitTo7 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 8 then
if exitTo2 == 1 then
continue
end
elseif exitTo10 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo5 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
break
end
end)()
end
elseif exitTo5 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
(function()
while true do
vim1:SendKeyEvent(true, "Y", true, game)
replicated.Remotes.CommF_:InvokeServer("UpgradeRace", "Buy", 2)
vim1:SendKeyEvent(false, "Y", true, game)
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo2 = nil
exitTo5 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo5 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo5 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo5 == 1 then
if v1050 <= v1049 then
exitTo19 = nil
;(function()
while true do
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo19 = 1
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
exitTo6 = nil
;(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
exitTo6 = 1
break
end
end
end)()
if exitTo6 == 1 then
exitTo7 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo7 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo7 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo7 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 8
break
end
exitTo19 = 7
break
end
exitTo8 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo8 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo8 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo8 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 6
break
end
exitTo19 = 5
break
end
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo9 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo9 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo9 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo9 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 4
break
end
exitTo19 = 3
break
end
exitTo10 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo10 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo10 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo10 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 2
break
end
break
end
end)()
if exitTo19 == 1 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 2 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 3 then
if exitTo9 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 4 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 5 then
if exitTo8 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 6 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 7 then
if exitTo7 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 8 then
if exitTo2 == 1 then
continue
end
elseif exitTo10 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo5 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
break
end
end)()
end
elseif exitTo2 == 1 then
(function()
while true do
vim1:SendKeyEvent(true, "Y", true, game)
replicated.Remotes.CommF_:InvokeServer("UpgradeRace", "Buy", 2)
vim1:SendKeyEvent(false, "Y", true, game)
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo2 = nil
exitTo5 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo5 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo5 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo5 == 1 then
if v1050 <= v1049 then
exitTo19 = nil
;(function()
while true do
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo19 = 1
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
exitTo6 = nil
;(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
exitTo6 = 1
break
end
end
end)()
if exitTo6 == 1 then
exitTo7 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo7 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo7 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo7 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 8
break
end
exitTo19 = 7
break
end
exitTo8 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo8 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo8 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo8 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 6
break
end
exitTo19 = 5
break
end
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo9 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo9 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo9 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo9 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 4
break
end
exitTo19 = 3
break
end
exitTo10 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo10 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo10 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo10 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 2
break
end
break
end
end)()
if exitTo19 == 1 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 2 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 3 then
if exitTo9 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 4 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 5 then
if exitTo8 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 6 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 7 then
if exitTo7 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 8 then
if exitTo2 == 1 then
continue
end
elseif exitTo10 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo5 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
break
end
end)()
end
elseif exitTo == 2 then
local exitTo4
;(function()
while true do
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
local exitTo3
local exitTo11
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo11 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo11 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value ~= false then
continue
end
v1058 = GetConnectionEnemies(t40)
if not v1058 then
exitTo11 = 3
break
end
;(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
end
end)()
if exitTo11 == 1 then
if v1050 <= v1049 then
(function()
while true do
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo3 = 1
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if not v1058 then
exitTo3 = 2
break
end
local exitTo12
;(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
exitTo12 = 1
break
end
end
end)()
if exitTo12 == 1 then
local exitTo13
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo13 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo13 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value ~= false then
continue
end
v1058 = GetConnectionEnemies(t40)
if not v1058 then
exitTo13 = 3
break
end
;(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
end
end)()
if exitTo13 == 1 then
if v1050 <= v1049 then
continue
end
else
if exitTo13 == 2 then
exitTo3 = 1
elseif exitTo13 == 3 then
exitTo3 = 2
end
break
end
else
local exitTo14
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo14 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo14 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value ~= false then
continue
end
v1058 = GetConnectionEnemies(t40)
if not v1058 then
exitTo14 = 3
break
end
;(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
end
end)()
if exitTo14 == 1 then
if v1050 <= v1049 then
continue
end
else
if exitTo14 == 2 then
exitTo3 = 1
elseif exitTo14 == 3 then
exitTo3 = 2
end
break
end
end
else
local exitTo15
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo15 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo15 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value ~= false then
continue
end
v1058 = GetConnectionEnemies(t40)
if not v1058 then
exitTo15 = 3
break
end
;(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
end
end)()
if exitTo15 == 1 then
if v1050 <= v1049 then
continue
end
else
if exitTo15 == 2 then
exitTo3 = 1
elseif exitTo15 == 3 then
exitTo3 = 2
end
break
end
end
break
end
end)()
end
elseif exitTo11 == 2 then
exitTo3 = 1
elseif exitTo11 == 3 then
exitTo3 = 2
end
if exitTo3 == 1 then
exitTo4 = 1
break
elseif exitTo3 == 2 then
continue
end
break
end
end)()
if exitTo4 == 1 then
local exitTo17
;(function()
while true do
vim1:SendKeyEvent(true, "Y", true, game)
replicated.Remotes.CommF_:InvokeServer("UpgradeRace", "Buy", 2)
vim1:SendKeyEvent(false, "Y", true, game)
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo2 = nil
local exitTo16
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo16 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo16 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo16 ~= 1 then
if exitTo16 == 2 then
exitTo2 = 1
end
if exitTo2 ~= 1 then
break
end
elseif v1050 <= v1049 then
exitTo17 = 1
break
elseif exitTo2 == 1 then
continue
end
break
end
end)()
if exitTo17 == 1 then
local exitTo20
;(function()
while true do
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo20 = 1
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
exitTo6 = nil
;(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
exitTo6 = 1
break
end
end
end)()
if exitTo6 == 1 then
exitTo7 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo7 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo7 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo7 == 1 then
if v1050 <= v1049 then
continue
end
exitTo20 = 8
break
end
exitTo20 = 7
break
end
exitTo8 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo8 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo8 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo8 == 1 then
if v1050 <= v1049 then
continue
end
exitTo20 = 6
break
end
exitTo20 = 5
break
end
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo9 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo9 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo9 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo9 == 1 then
if v1050 <= v1049 then
continue
end
exitTo20 = 4
break
end
exitTo20 = 3
break
end
exitTo10 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo10 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo10 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo10 == 1 then
if v1050 <= v1049 then
continue
end
exitTo20 = 2
break
end
break
end
end)()
if exitTo20 == 1 then
exitTo2 = 1
if exitTo2 == 1 then
(function()
while true do
vim1:SendKeyEvent(true, "Y", true, game)
replicated.Remotes.CommF_:InvokeServer("UpgradeRace", "Buy", 2)
vim1:SendKeyEvent(false, "Y", true, game)
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo2 = nil
exitTo5 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo5 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo5 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo5 == 1 then
if v1050 <= v1049 then
exitTo19 = nil
;(function()
while true do
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo19 = 1
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
exitTo6 = nil
;(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
exitTo6 = 1
break
end
end
end)()
if exitTo6 == 1 then
exitTo7 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo7 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo7 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo7 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 8
break
end
exitTo19 = 7
break
end
exitTo8 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo8 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo8 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo8 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 6
break
end
exitTo19 = 5
break
end
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo9 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo9 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo9 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo9 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 4
break
end
exitTo19 = 3
break
end
exitTo10 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo10 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo10 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo10 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 2
break
end
break
end
end)()
if exitTo19 == 1 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 2 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 3 then
if exitTo9 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 4 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 5 then
if exitTo8 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 6 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 7 then
if exitTo7 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 8 then
if exitTo2 == 1 then
continue
end
elseif exitTo10 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo5 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
break
end
end)()
end
elseif exitTo20 == 2 then
if exitTo2 == 1 then
(function()
while true do
vim1:SendKeyEvent(true, "Y", true, game)
replicated.Remotes.CommF_:InvokeServer("UpgradeRace", "Buy", 2)
vim1:SendKeyEvent(false, "Y", true, game)
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo2 = nil
exitTo5 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo5 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo5 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo5 == 1 then
if v1050 <= v1049 then
exitTo19 = nil
;(function()
while true do
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo19 = 1
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
exitTo6 = nil
;(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
exitTo6 = 1
break
end
end
end)()
if exitTo6 == 1 then
exitTo7 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo7 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo7 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo7 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 8
break
end
exitTo19 = 7
break
end
exitTo8 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo8 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo8 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo8 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 6
break
end
exitTo19 = 5
break
end
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo9 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo9 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo9 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo9 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 4
break
end
exitTo19 = 3
break
end
exitTo10 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo10 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo10 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo10 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 2
break
end
break
end
end)()
if exitTo19 == 1 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 2 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 3 then
if exitTo9 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 4 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 5 then
if exitTo8 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 6 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 7 then
if exitTo7 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 8 then
if exitTo2 == 1 then
continue
end
elseif exitTo10 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo5 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
break
end
end)()
end
elseif exitTo20 == 3 then
if exitTo9 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
(function()
while true do
vim1:SendKeyEvent(true, "Y", true, game)
replicated.Remotes.CommF_:InvokeServer("UpgradeRace", "Buy", 2)
vim1:SendKeyEvent(false, "Y", true, game)
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo2 = nil
exitTo5 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo5 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo5 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo5 == 1 then
if v1050 <= v1049 then
exitTo19 = nil
;(function()
while true do
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo19 = 1
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
exitTo6 = nil
;(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
exitTo6 = 1
break
end
end
end)()
if exitTo6 == 1 then
exitTo7 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo7 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo7 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo7 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 8
break
end
exitTo19 = 7
break
end
exitTo8 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo8 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo8 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo8 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 6
break
end
exitTo19 = 5
break
end
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo9 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo9 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo9 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo9 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 4
break
end
exitTo19 = 3
break
end
exitTo10 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo10 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo10 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo10 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 2
break
end
break
end
end)()
if exitTo19 == 1 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 2 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 3 then
if exitTo9 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 4 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 5 then
if exitTo8 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 6 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 7 then
if exitTo7 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 8 then
if exitTo2 == 1 then
continue
end
elseif exitTo10 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo5 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
break
end
end)()
end
elseif exitTo2 == 1 then
(function()
while true do
vim1:SendKeyEvent(true, "Y", true, game)
replicated.Remotes.CommF_:InvokeServer("UpgradeRace", "Buy", 2)
vim1:SendKeyEvent(false, "Y", true, game)
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo2 = nil
exitTo5 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo5 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo5 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo5 == 1 then
if v1050 <= v1049 then
exitTo19 = nil
;(function()
while true do
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo19 = 1
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
exitTo6 = nil
;(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
exitTo6 = 1
break
end
end
end)()
if exitTo6 == 1 then
exitTo7 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo7 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo7 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo7 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 8
break
end
exitTo19 = 7
break
end
exitTo8 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo8 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo8 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo8 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 6
break
end
exitTo19 = 5
break
end
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo9 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo9 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo9 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo9 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 4
break
end
exitTo19 = 3
break
end
exitTo10 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo10 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo10 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo10 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 2
break
end
break
end
end)()
if exitTo19 == 1 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 2 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 3 then
if exitTo9 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 4 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 5 then
if exitTo8 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 6 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 7 then
if exitTo7 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 8 then
if exitTo2 == 1 then
continue
end
elseif exitTo10 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo5 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
break
end
end)()
end
elseif exitTo20 == 4 then
if exitTo2 == 1 then
(function()
while true do
vim1:SendKeyEvent(true, "Y", true, game)
replicated.Remotes.CommF_:InvokeServer("UpgradeRace", "Buy", 2)
vim1:SendKeyEvent(false, "Y", true, game)
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo2 = nil
exitTo5 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo5 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo5 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo5 == 1 then
if v1050 <= v1049 then
exitTo19 = nil
;(function()
while true do
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo19 = 1
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
exitTo6 = nil
;(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
exitTo6 = 1
break
end
end
end)()
if exitTo6 == 1 then
exitTo7 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo7 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo7 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo7 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 8
break
end
exitTo19 = 7
break
end
exitTo8 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo8 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo8 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo8 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 6
break
end
exitTo19 = 5
break
end
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo9 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo9 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo9 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo9 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 4
break
end
exitTo19 = 3
break
end
exitTo10 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo10 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo10 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo10 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 2
break
end
break
end
end)()
if exitTo19 == 1 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 2 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 3 then
if exitTo9 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 4 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 5 then
if exitTo8 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 6 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 7 then
if exitTo7 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 8 then
if exitTo2 == 1 then
continue
end
elseif exitTo10 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo5 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
break
end
end)()
end
elseif exitTo20 == 5 then
if exitTo8 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
(function()
while true do
vim1:SendKeyEvent(true, "Y", true, game)
replicated.Remotes.CommF_:InvokeServer("UpgradeRace", "Buy", 2)
vim1:SendKeyEvent(false, "Y", true, game)
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo2 = nil
exitTo5 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo5 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo5 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo5 == 1 then
if v1050 <= v1049 then
exitTo19 = nil
;(function()
while true do
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo19 = 1
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
exitTo6 = nil
;(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
exitTo6 = 1
break
end
end
end)()
if exitTo6 == 1 then
exitTo7 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo7 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo7 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo7 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 8
break
end
exitTo19 = 7
break
end
exitTo8 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo8 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo8 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo8 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 6
break
end
exitTo19 = 5
break
end
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo9 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo9 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo9 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo9 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 4
break
end
exitTo19 = 3
break
end
exitTo10 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo10 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo10 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo10 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 2
break
end
break
end
end)()
if exitTo19 == 1 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 2 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 3 then
if exitTo9 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 4 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 5 then
if exitTo8 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 6 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 7 then
if exitTo7 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 8 then
if exitTo2 == 1 then
continue
end
elseif exitTo10 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo5 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
break
end
end)()
end
elseif exitTo2 == 1 then
(function()
while true do
vim1:SendKeyEvent(true, "Y", true, game)
replicated.Remotes.CommF_:InvokeServer("UpgradeRace", "Buy", 2)
vim1:SendKeyEvent(false, "Y", true, game)
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo2 = nil
exitTo5 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo5 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo5 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo5 == 1 then
if v1050 <= v1049 then
exitTo19 = nil
;(function()
while true do
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo19 = 1
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
exitTo6 = nil
;(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
exitTo6 = 1
break
end
end
end)()
if exitTo6 == 1 then
exitTo7 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo7 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo7 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo7 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 8
break
end
exitTo19 = 7
break
end
exitTo8 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo8 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo8 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo8 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 6
break
end
exitTo19 = 5
break
end
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo9 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo9 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo9 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo9 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 4
break
end
exitTo19 = 3
break
end
exitTo10 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo10 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo10 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo10 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 2
break
end
break
end
end)()
if exitTo19 == 1 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 2 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 3 then
if exitTo9 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 4 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 5 then
if exitTo8 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 6 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 7 then
if exitTo7 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 8 then
if exitTo2 == 1 then
continue
end
elseif exitTo10 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo5 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
break
end
end)()
end
elseif exitTo20 == 6 then
if exitTo2 == 1 then
(function()
while true do
vim1:SendKeyEvent(true, "Y", true, game)
replicated.Remotes.CommF_:InvokeServer("UpgradeRace", "Buy", 2)
vim1:SendKeyEvent(false, "Y", true, game)
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo2 = nil
exitTo5 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo5 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo5 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo5 == 1 then
if v1050 <= v1049 then
exitTo19 = nil
;(function()
while true do
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo19 = 1
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
exitTo6 = nil
;(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
exitTo6 = 1
break
end
end
end)()
if exitTo6 == 1 then
exitTo7 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo7 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo7 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo7 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 8
break
end
exitTo19 = 7
break
end
exitTo8 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo8 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo8 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo8 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 6
break
end
exitTo19 = 5
break
end
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo9 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo9 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo9 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo9 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 4
break
end
exitTo19 = 3
break
end
exitTo10 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo10 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo10 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo10 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 2
break
end
break
end
end)()
if exitTo19 == 1 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 2 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 3 then
if exitTo9 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 4 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 5 then
if exitTo8 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 6 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 7 then
if exitTo7 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 8 then
if exitTo2 == 1 then
continue
end
elseif exitTo10 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo5 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
break
end
end)()
end
elseif exitTo20 == 7 then
if exitTo7 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
(function()
while true do
vim1:SendKeyEvent(true, "Y", true, game)
replicated.Remotes.CommF_:InvokeServer("UpgradeRace", "Buy", 2)
vim1:SendKeyEvent(false, "Y", true, game)
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo2 = nil
exitTo5 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo5 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo5 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo5 == 1 then
if v1050 <= v1049 then
exitTo19 = nil
;(function()
while true do
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo19 = 1
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
exitTo6 = nil
;(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
exitTo6 = 1
break
end
end
end)()
if exitTo6 == 1 then
exitTo7 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo7 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo7 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo7 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 8
break
end
exitTo19 = 7
break
end
exitTo8 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo8 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo8 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo8 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 6
break
end
exitTo19 = 5
break
end
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo9 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo9 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo9 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo9 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 4
break
end
exitTo19 = 3
break
end
exitTo10 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo10 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo10 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo10 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 2
break
end
break
end
end)()
if exitTo19 == 1 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 2 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 3 then
if exitTo9 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 4 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 5 then
if exitTo8 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 6 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 7 then
if exitTo7 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 8 then
if exitTo2 == 1 then
continue
end
elseif exitTo10 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo5 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
break
end
end)()
end
elseif exitTo2 == 1 then
(function()
while true do
vim1:SendKeyEvent(true, "Y", true, game)
replicated.Remotes.CommF_:InvokeServer("UpgradeRace", "Buy", 2)
vim1:SendKeyEvent(false, "Y", true, game)
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo2 = nil
exitTo5 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo5 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo5 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo5 == 1 then
if v1050 <= v1049 then
exitTo19 = nil
;(function()
while true do
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo19 = 1
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
exitTo6 = nil
;(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
exitTo6 = 1
break
end
end
end)()
if exitTo6 == 1 then
exitTo7 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo7 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo7 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo7 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 8
break
end
exitTo19 = 7
break
end
exitTo8 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo8 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo8 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo8 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 6
break
end
exitTo19 = 5
break
end
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo9 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo9 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo9 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo9 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 4
break
end
exitTo19 = 3
break
end
exitTo10 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo10 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo10 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo10 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 2
break
end
break
end
end)()
if exitTo19 == 1 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 2 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 3 then
if exitTo9 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 4 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 5 then
if exitTo8 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 6 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 7 then
if exitTo7 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 8 then
if exitTo2 == 1 then
continue
end
elseif exitTo10 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo5 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
break
end
end)()
end
elseif exitTo20 == 8 then
if exitTo2 == 1 then
(function()
while true do
vim1:SendKeyEvent(true, "Y", true, game)
replicated.Remotes.CommF_:InvokeServer("UpgradeRace", "Buy", 2)
vim1:SendKeyEvent(false, "Y", true, game)
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo2 = nil
exitTo5 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo5 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo5 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo5 == 1 then
if v1050 <= v1049 then
exitTo19 = nil
;(function()
while true do
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo19 = 1
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
exitTo6 = nil
;(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
exitTo6 = 1
break
end
end
end)()
if exitTo6 == 1 then
exitTo7 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo7 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo7 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo7 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 8
break
end
exitTo19 = 7
break
end
exitTo8 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo8 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo8 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo8 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 6
break
end
exitTo19 = 5
break
end
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo9 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo9 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo9 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo9 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 4
break
end
exitTo19 = 3
break
end
exitTo10 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo10 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo10 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo10 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 2
break
end
break
end
end)()
if exitTo19 == 1 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 2 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 3 then
if exitTo9 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 4 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 5 then
if exitTo8 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 6 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 7 then
if exitTo7 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 8 then
if exitTo2 == 1 then
continue
end
elseif exitTo10 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo5 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
break
end
end)()
end
elseif exitTo10 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
(function()
while true do
vim1:SendKeyEvent(true, "Y", true, game)
replicated.Remotes.CommF_:InvokeServer("UpgradeRace", "Buy", 2)
vim1:SendKeyEvent(false, "Y", true, game)
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo2 = nil
exitTo5 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo5 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo5 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo5 == 1 then
if v1050 <= v1049 then
exitTo19 = nil
;(function()
while true do
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo19 = 1
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
exitTo6 = nil
;(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
exitTo6 = 1
break
end
end
end)()
if exitTo6 == 1 then
exitTo7 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo7 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo7 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo7 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 8
break
end
exitTo19 = 7
break
end
exitTo8 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo8 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo8 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo8 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 6
break
end
exitTo19 = 5
break
end
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo9 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo9 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo9 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo9 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 4
break
end
exitTo19 = 3
break
end
exitTo10 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo10 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo10 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo10 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 2
break
end
break
end
end)()
if exitTo19 == 1 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 2 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 3 then
if exitTo9 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 4 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 5 then
if exitTo8 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 6 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 7 then
if exitTo7 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 8 then
if exitTo2 == 1 then
continue
end
elseif exitTo10 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo5 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
break
end
end)()
end
elseif exitTo2 == 1 then
(function()
while true do
vim1:SendKeyEvent(true, "Y", true, game)
replicated.Remotes.CommF_:InvokeServer("UpgradeRace", "Buy", 2)
vim1:SendKeyEvent(false, "Y", true, game)
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo2 = nil
exitTo5 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo5 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo5 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo5 == 1 then
if v1050 <= v1049 then
exitTo19 = nil
;(function()
while true do
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo19 = 1
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
exitTo6 = nil
;(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
exitTo6 = 1
break
end
end
end)()
if exitTo6 == 1 then
exitTo7 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo7 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo7 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo7 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 8
break
end
exitTo19 = 7
break
end
exitTo8 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo8 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo8 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo8 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 6
break
end
exitTo19 = 5
break
end
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
exitTo9 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo9 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo9 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo9 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 4
break
end
exitTo19 = 3
break
end
exitTo10 = nil
;(function()
while true do
v1050 += n8
if not (n8 <= 0) then
exitTo10 = 1
break
end
if not (v1050 >= v1049) then
break
end
Character = plr.Character
if Character:FindFirstChild("RaceEnergy").Value == 1 then
exitTo10 = 2
break
end
Character2 = plr.Character
if Character2:FindFirstChild("RaceTransformed").Value == false then
v1058 = GetConnectionEnemies(t40)
if v1058 then
(function()
while true do
wait()
t9.Kill(v1058, _G.TrainDrago)
if _G.TrainDrago == false then
break
elseif v1058.Humanoid.Health <= 0 or not v1058.Parent then
break
end
end
end)()
else
_tp(CFrame.new(4620.61572265625, 1002.2954711914062, 399.08688354492188))
end
end
end
end)()
if exitTo10 == 1 then
if v1050 <= v1049 then
continue
end
exitTo19 = 2
break
end
break
end
end)()
if exitTo19 == 1 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 2 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 3 then
if exitTo9 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 4 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 5 then
if exitTo8 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 6 then
if exitTo2 == 1 then
continue
end
elseif exitTo19 == 7 then
if exitTo7 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo19 == 8 then
if exitTo2 == 1 then
continue
end
elseif exitTo10 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
elseif exitTo5 == 2 then
exitTo2 = 1
if exitTo2 == 1 then
continue
end
elseif exitTo2 == 1 then
continue
end
break
end
end)()
end
end
end
end
end
end)
end
end)()
end)
end
dragoTpVolcano = GRP_Prehistoric_Drago_Trial:AddToggle("Tween_to_Drago_Trials", {
Text = "Tween to Drago Trials",
Default = false,
Callback = function(p248)
_G.TpDrago_Prehis = p248
end
})
spawn(function()
local lastIssue = 0
while task.wait(0.3) do
pcall(function()
if not _G.TpDrago_Prehis then return end
local map = workspace:FindFirstChild("Map")
local isl = map and map:FindFirstChild("PrehistoricIsland")
local tt = isl and isl:FindFirstChild("TrialTeleport")
if not (tt and tt:IsA("BasePart")) then
return
end
local root = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
if not root then return end
if (root.Position - tt.Position).Magnitude > 6 and os.clock() - lastIssue > 2.5 then
lastIssue = os.clock()
_tp(CFrame.new(tt.Position))
end
end)
end
end)
do
bdrago = GRP_Prehistoric_Drago_Trial:AddToggle("Swap_Drago_Race", {
Text = "Swap Drago Race",
Default = false,
Callback = function(p249)
_G.BuyDrago = p249
end
})
end
do
spawn(function()
(function()
while wait(_G.BuyDrago and Sec or 0.5) do
if _G.BuyDrago then
pcall(function()
if (CFrame.new(5814.42724609375, 1208.3267822265625, 884.57855224609375).Position - Root.Position).Magnitude >= 300 then
_tp(CFrame.new(5814.42724609375, 1208.3267822265625, 884.57855224609375))
else
_tp(CFrame.new(5814.42724609375, 1208.3267822265625, 884.57855224609375))
replicated.Modules.Net:FindFirstChild("RF/InteractDragonQuest"):InvokeServer(unpack({ {
NPC = "Dragon Wizard",
Command = "DragonRace"
} }))
end
end)
end
end
end)()
end)
end
do
UpTalon = GRP_Prehistoric_Drago_Trial:AddToggle("Upgrade_Dragon_Talon_With_Uzoth", {
Text = "Upgrade Dragon Talon With Uzoth",
Default = false,
Callback = function(p250)
_G.DT_Uzoth = p250
end
})
end
do
spawn(function()
(function()
while wait(_G.DT_Uzoth and Sec or 0.5) do
if _G.DT_Uzoth then
local cFrame = CFrame.new(5661.89014, 1211.31909, 864.836731, 0.811413169, -1.36805838e-08, -0.584473014, 4.75227395e-08, 1, 4.25682458e-08, 0.584473014, -6.23161966e-08, 0.811413169)
_tp(cFrame)
if (cFrame.Position - plr.Character.HumanoidRootPart.Position).Magnitude <= 25 then
replicated.Modules.Net["RF/InteractDragonQuest"]:InvokeServer({
NPC = "Uzoth",
Command = "Upgrade"
})
end
end
end
end)()
end)
end
GRP_Prehistoric_Volcanic_Crafting = t15.Prehistoric:AddLeftGroupbox("Volcanic Crafting")
GRP_Prehistoric_Volcanic_Crafting:AddButton({
Text = "Craft Dragonheart",
Func = function()
replicated.Remotes.CommF_:InvokeServer("CraftItem", "Craft", "Dragonheart")
end
})
do
GRP_Prehistoric_Volcanic_Crafting:AddButton({
Text = "Craft Dragonstorm",
Func = function()
replicated.Remotes.CommF_:InvokeServer("CraftItem", "Craft", "Dragonstorm")
end
})
end
GRP_Prehistoric_Volcanic_Crafting:AddButton({
Text = "Craft Dino Hood",
Func = function()
replicated.Remotes.CommF_:InvokeServer("CraftItem", "Craft", "DinoHood")
end
})
do
GRP_Prehistoric_Volcanic_Crafting:AddButton({
Text = "Craft T-Rex Skull",
Func = function()
replicated.Remotes.CommF_:InvokeServer("CraftItem", "Craft", "TRexSkull")
end
})
end
GRP_Prehistoric_Prehistoric_Island = t15.Prehistoric:AddLeftGroupbox("Prehistoric Island")
do
local v1079 = GRP_Prehistoric_Prehistoric_Island:AddLabel("")
spawn(function()
(function()
while wait(1) do
if not workspace.Map:FindFirstChild("PrehistoricIsland") then
if not workspace._WorldOrigin.Locations:FindFirstChild("Prehistoric Island") then
v1079:SetText("Prehistoric Island : False")
continue
end
end
v1079:SetText("Prehistoric Island : True")
end
end)()
end)
end
do
GRP_Prehistoric_Prehistoric_Island:AddButton({
Text = "Craft Volcanic Magnet",
Func = function()
replicated.Modules.Net["RF/Craft"]:InvokeServer("PossibleHardcode", "Volcanic Magnet")
end
})
end
do
GRP_Prehistoric_Prehistoric_Island:AddToggle("Craft_Volcanic_Magnet", {
Text = "Craft Volcanic Magnet",
Default = false,
Callback = function(p251)
getgenv().AutoCraftVolcanic = p251
end
})
end
do
task.spawn(function()
local rfCraft = game:GetService("ReplicatedStorage").Modules.Net["RF/Craft"]
;(function()
while task.wait(getgenv().AutoCraftVolcanic and 0.3 or 0.5) do
if getgenv().AutoCraftVolcanic then
pcall(function()
rfCraft:InvokeServer("PossibleHardcode", "Volcanic Magnet")
end)
getgenv().AutoCraftVolcanic = false
end
end
end)()
end)
end
GRP_Prehistoric_Prehistoric_Island:AddToggle("Full_Auto_Prehistoric", {
Text = "Full Auto Prehistoric (find, start, defend, collect)",
Default = false,
Callback = function(enabled)
_G.FullPrehistoric = enabled
end
})
GRP_Prehistoric_Prehistoric_Island:AddToggle("Auto_Find_Prehistoric_Island", {
Text = "Auto Find Prehistoric Island",
Default = false,
Callback = function(p252)
_G.Prehis_Find = p252
end
})
GRP_Prehistoric_Prehistoric_Island:AddToggle("Auto_Start_Prehistoric_Event", {
Text = "Auto Start Prehistoric Event",
Default = false,
Callback = function(p253)
_G.AutoStartPrehistoric = p253
end
})
GRP_Prehistoric_Prehistoric_Island:AddToggle("Auto_Patch_Prehistoric_Event", {
Text = "Auto Patch Prehistoric Event",
Default = false,
Callback = function(p254)
_G.Prehis_Skills = p254
end
})
GRP_Prehistoric_Prehistoric_Island:AddToggle("Kill_Aura", {
Text = "Kill Aura",
Default = false,
Callback = function(p255)
_G.KillAuraFull = p255
end
})
GRP_Prehistoric_Prehistoric_Island:AddToggle("Auto_Collect_Dino_Bones", {
Text = "Auto Collect Dino Bones",
Default = false,
Callback = function(p256)
_G.Prehis_DB = p256
end
})
GRP_Prehistoric_Prehistoric_Island:AddToggle("Auto_Collect_Dragon_Eggs", {
Text = "Auto Collect Dragon Eggs",
Default = false,
Callback = function(p257)
_G.Prehis_DE = p257
end
})
GRP_Prehistoric_Prehistoric_Island:AddToggle("Auto_Reset_When_Complete_Volcano", {
Text = "Auto Reset When Complete Volcano",
Default = false,
Callback = function(p258)
_G.ResetPH = p258
end
})
do
local function island()
return workspace.Map:FindFirstChild("PrehistoricIsland")
end
local function wants(flag)
return _G.FullPrehistoric or _G[flag]
end
local function find()
local location = VoidRuntime.Sail.Search(function()
return workspace._WorldOrigin.Locations:FindFirstChild("Prehistoric Island", true)
end, "PrehistoricIsland")
if location and not island() then
_tp(location.CFrame * CFrame.new(0, 60, 0))
end
end
local function startEvent(core)
local activation = core:FindFirstChild("ActivationPrompt", true)
local prompt = activation and activation:FindFirstChildWhichIsA("ProximityPrompt", true)
if not prompt then
return false
end
if wants("AutoStartPrehistoric") then
_tp(activation.CFrame)
if plr:DistanceFromCharacter(activation.CFrame.Position) <= 15 then
fireproximityprompt(prompt)
task.wait(1)
end
elseif _G.Prehis_Find then
_tp(activation.CFrame * CFrame.new(0, 20, 0))
end
return true
end
local function leakingRock(core)
local rocks = core:FindFirstChild("VolcanoRocks")
local root = plr.Character.HumanoidRootPart
local best, bestDistance, bestGlow
for _, rock in ipairs(rocks and rocks:GetChildren() or {}) do
local layer = rock:FindFirstChild("VFXLayer")
local attachment = layer and layer:FindFirstChild("At0")
local glow = attachment and attachment:FindFirstChild("Glow")
if glow and glow.Enabled then
local distance = (layer.Position - root.Position).Magnitude
if not best or distance < bestDistance then
best, bestDistance, bestGlow = layer, distance, glow
end
end
end
return best, bestGlow
end
local STANDS = {
function(rock, out) return rock + out * 30 + Vector3.new(0, 10, 0) end,
function(rock) return rock + Vector3.new(0, 35, 0) end,
function(rock, out) return rock + out * 60 + Vector3.new(0, 25, 0) end,
function(rock) return rock end
}
local stand, standSince, standRock = 1, 0, nil
local function defend(core)
local relic = core:FindFirstChild("PrehistoricRelic")
local center = relic and relic:GetPivot().Position
local golem = VoidHelpers.nearestMob({ "Lava Golem" }, workspace.Enemies)
for _, model in ipairs(center and workspace.Enemies:GetChildren() or {}) do
if model.Name == "Lava Golem" and t9.Alive(model) and (model:GetPivot().Position - center).Magnitude < 200 then
t9.Kill(model, true)
return true
end
end
local layer, glow = leakingRock(core)
if layer then
if standRock ~= layer then
standRock, standSince = layer, os.clock()
elseif os.clock() - standSince > 6 then
stand, standSince = stand % #STANDS + 1, os.clock()
end
local out = center and (layer.Position - center) * Vector3.new(1, 0, 1) or Vector3.zero
out = out.Magnitude > 1 and out.Unit or Vector3.xAxis
local spot = STANDS[stand](layer.Position, out)
_tp(CFrame.new(spot))
if plr:DistanceFromCharacter(spot) <= 20 then
MousePos = layer.Position
VoidRuntime.Sail.Click(layer)
local started = os.clock()
VoidRuntime.Sail.Skills(layer, function()
return wants("Prehis_Skills") and glow.Enabled and os.clock() - started < 3
end)
else
standSince = os.clock()
end
return true
end
if golem then
t9.Kill(golem, true)
return true
end
return false
end
local function collect(core)
if wants("Prehis_DE") then
local eggs = core:FindFirstChild("SpawnedDragonEggs")
for _, egg in ipairs(eggs and eggs:GetChildren() or {}) do
local prompt = egg:FindFirstChildWhichIsA("ProximityPrompt", true)
if prompt then
_tp(egg:GetPivot())
if plr:DistanceFromCharacter(egg:GetPivot().Position) <= 15 then
fireproximityprompt(prompt)
task.wait(0.5)
end
return true
end
end
end
if wants("Prehis_DB") or _G.ResetPH then
local bone = workspace:FindFirstChild("DinoBone")
if bone then
_tp(bone.CFrame)
return true
end
end
return false
end
spawn(function()
local clearSince
while wait(Sec) do
pcall(function()
local map = island()
local core = map and map:FindFirstChild("Core")
if not core then
clearSince = nil
if wants("Prehis_Find") then
find()
end
return
end
if startEvent(core) then
return
end
if wants("Prehis_Skills") and defend(core) then
return
end
if collect(core) then
clearSince = nil
return
end
if _G.FullPrehistoric and not _G.ResetPH and not map:GetAttribute("IsMinigameActive") then
clearSince = clearSince or os.clock()
if os.clock() - clearSince > 15 then
VoidRuntime.Sail.Cruise(VoidRuntime.Sail.SearchRoute())
end
return
end
local trial = map:FindFirstChild("TrialTeleport")
if _G.ResetPH and trial and trial:FindFirstChild("TouchInterest") then
plr.Character.Humanoid.Health = 0
task.wait(8)
end
end)
end
end)
spawn(function()
while wait(2) do
if wants("Prehis_Skills") then
pcall(function()
local map = island()
if not map then
return
end
local trial = map:FindFirstChild("TrialTeleport")
for _, descendant in ipairs(map:GetDescendants()) do
if descendant:IsA("BasePart") and descendant.Name:lower():find("lava") then
descendant:Destroy()
elseif descendant.Name == "TouchInterest" and descendant.Parent and not (trial and descendant:IsDescendantOf(trial)) then
descendant.Parent:Destroy()
end
end
end)
end
end
end)
spawn(function()
while task.wait(2) do
if _G.KillAuraFull then
pcall(function()
sethiddenproperty(plr, "SimulationRadius", math.huge)
local root = plr.Character.HumanoidRootPart
for _, child in ipairs(workspace.Enemies:GetChildren()) do
local mobRoot = t9.Alive(child) and child:FindFirstChild("HumanoidRootPart")
if mobRoot and (mobRoot.Position - root.Position).Magnitude <= 500 then
mobRoot.CanCollide = false
child.Humanoid.Health = 0
child:BreakJoints()
end
end
end)
end
end
end)
end
GRP_SeaEvent_Sea_Event_Setting_Sail = t15.SeaEvent:AddLeftGroupbox("Sea Event / Setting Sail")
GRP_SeaEvent_Sea_Event_Setting_Sail:AddButton({
Text = "Remove Lighting Effect",
Func = function()
pcall(function()
game.Lighting.BaseAtmosphere:Destroy()
end)
end
})
do
GRP_SeaEvent_Sea_Event_Setting_Sail:AddToggle("Auto_Press_W", {
Text = "Auto Press W",
Default = false,
Callback = function(p261)
getgenv().AutoPressW = p261
end
})
end
do
spawn(function()
(function()
while wait(getgenv().AutoPressW and 0 or 0.5) do
pcall(function()
if getgenv().AutoPressW then
if game.Players.LocalPlayer.Character:WaitForChild("Humanoid").Sit == true then
game:GetService("VirtualInputManager"):SendKeyEvent(true, "W", true, game)
task.wait(0.1)
game:GetService("VirtualInputManager"):SendKeyEvent(false, "W", true, game)
end
end
end)
end
end)()
end)
end
GRP_SeaEvent_Crafting_Items = t15.SeaEvent:AddLeftGroupbox("Crafting Items")
do
GRP_SeaEvent_Crafting_Items:AddButton({
Text = "Craft SharkTooth",
Func = function()
replicated.Remotes.CommF_:InvokeServer("CraftItem", "Craft", "SharkTooth")
end
})
end
GRP_SeaEvent_Crafting_Items:AddButton({
Text = "Craft TerrorJaw",
Func = function()
replicated.Remotes.CommF_:InvokeServer("CraftItem", "Craft", "TerrorJaw")
end
})
do
GRP_SeaEvent_Crafting_Items:AddButton({
Text = "Craft SharkAnchor",
Func = function()
replicated.Remotes.CommF_:InvokeServer("CraftItem", "Craft", "SharkAnchor")
end
})
end
GRP_SeaEvent_Crafting_Items:AddButton({
Text = "Craft LeviathanCrown",
Func = function()
replicated.Remotes.CommF_:InvokeServer("CraftItem", "Craft", "LeviathanCrown")
end
})
GRP_SeaEvent_Crafting_Items:AddButton({
Text = "Craft LeviathanShield",
Func = function()
replicated.Remotes.CommF_:InvokeServer("CraftItem", "Craft", "LeviathanShield")
end
})
do
GRP_SeaEvent_Crafting_Items:AddButton({
Text = "Craft LeviathanBoat",
Func = function()
replicated.Remotes.CommF_:InvokeServer("CraftItem", "Craft", "LeviathanBoat")
end
})
end
GRP_SeaEvent_Crafting_Items:AddButton({
Text = "Craft LegendaryScroll",
Func = function()
replicated.Remotes.CommF_:InvokeServer("CraftItem", "Craft", "LegendaryScroll")
end
})
do
GRP_SeaEvent_Crafting_Items:AddButton({
Text = "Craft MythicalScroll",
Func = function()
replicated.Remotes.CommF_:InvokeServer("CraftItem", "Craft", "MythicalScroll")
end
})
end
GRP_SeaEvent_Choose_Sea_Event = t15.SeaEvent:AddLeftGroupbox("Choose Sea Event")
do
Q = GRP_SeaEvent_Choose_Sea_Event:AddDropdown("Select_Boats", {
Text = "Select Boats",
Values = {
"Guardian",
"PirateGrandBrigade",
"MarineGrandBrigade",
"PirateBrigade",
"MarineBrigade",
"PirateSloop",
"MarineSloop",
"Beast Hunter"
},
Default = 1,
Callback = function(p263)
_G.SelectedBoat = p263
end
})
end
GRP_SeaEvent_Choose_Sea_Event:AddButton({
Text = "Buy Boats",
Func = function()
replicated.Remotes.CommF_:InvokeServer("BuyBoat", _G.SelectedBoat)
end
})
Q = GRP_SeaEvent_Choose_Sea_Event:AddDropdown("Select_Sea_Level", {
Text = "Select Sea Level",
Values = {
"Lv 1",
"Lv 2",
"Lv 3",
"Lv 4",
"Lv 5",
"Lv 6",
"Lv Infinite"
},
Default = 1,
Callback = function(p264)
_G.DangerSc = p264
end
})
Q = GRP_SeaEvent_Choose_Sea_Event:AddToggle("Auto_Sail_Boat", {
Text = "Auto Sail Boat",
Default = false,
Callback = function(p265)
_G.SailBoats = p265
end
})
spawn(function()
while wait((_G.SailBoats or _G.FindLair or _G.ChefMeat or VoidRuntime.Sail.LairForShards) and Sec or 0.5) do
local Sail = VoidRuntime.Sail
local tree, chef = VoidRuntime.SkillTree, VoidRuntime.Chef
local shards = tree and tree.WantLairs == true
if shards and not _G.SeaDungeon then
_G.SeaDungeon, Sail.LairForShards = true, true
elseif not shards and Sail.LairForShards then
local handle = VoidRuntime.Window and VoidRuntime.Window.Flags.Auto_Sea_Dungeon
_G.SeaDungeon, Sail.LairForShards = handle ~= nil and handle:Get() == true, false
end
local searching = (_G.FindLair or shards) and not Sail.LairsEnough and not Sail.AtDungeon
local meat = _G.ChefMeat and _G.ChefCook and chef and chef.WantMeat
if meat and not _G.SeaAnimals then
_G.SeaAnimals, Sail.HuntForMeat = true, true
elseif not meat and Sail.HuntForMeat then
local handle = VoidRuntime.Window and VoidRuntime.Window.Flags.Auto_Sea_Animals
_G.SeaAnimals, Sail.HuntForMeat = handle ~= nil and handle:Get() == true, false
end
if (_G.SailBoats or searching or meat) and not _G.FindMirage and not VoidRuntime.Sail.Fighting and not VoidRuntime.Sail.Visiting and not VoidRuntime.Sail.Paused then
pcall(function()
if searching or meat then
VoidRuntime.Sail.Cruise(VoidRuntime.Sail.SearchRoute())
else
VoidRuntime.Sail.Cruise(VoidRuntime.Sail.Route())
end
end)
end
end
end)
do
local label = GRP_SeaEvent_Choose_Sea_Event:AddLabel("In sight: nothing")
local doing = GRP_SeaEvent_Choose_Sea_Event:AddLabel("Now: nothing")
task.spawn(function()
local shown, shownAt = "nothing", 0
while task.wait(1) do
local ok, sights = pcall(VoidRuntime.Sail.Sights)
local words = {}
for index, sight in ipairs(ok and sights or {}) do
if index <= 5 then
table.insert(words, ("%s (%d)"):format(sight.name, sight.distance))
end
end
label:SetText("In sight: " .. (#words > 0 and table.concat(words, ", ") or "nothing"))
if VoidRuntime.Sail.Status then
shown, shownAt = VoidRuntime.Sail.Status, os.clock()
elseif os.clock() - shownAt > 5 then
shown = "nothing"
end
doing:SetText("Now: " .. shown)
VoidRuntime.Sail.Status = nil
end
end)
end
do
local CLEAR = { REACH = 72000, FOG_FROM = 10, FOG_TO = 11 }
local ROCK_TEXEL = 100
local ROCK_LEAST = 160
local LISTED = 5000
local ROCK_SQUARE = 4000
local settings, original, logic, gameRocks, isles, gameIsles, rockSettings
local remembered = {}
local farList, farSquare
local function findSettings(value, depth, seen)
if depth > 7 or seen[value] then
return
end
seen[value] = true
local inner = value
if type(value) == "function" then
local ok, upvalues = pcall(debug.getupvalues, value)
inner = ok and upvalues or {}
elseif rawget(value, "FOG_FROM") and rawget(value, "REACH") then
return value
end
for _, item in pairs(inner) do
local found = (type(item) == "table" or type(item) == "function" and islclosure(item)) and findSettings(item, depth + 1, seen)
if found then
return found
end
end
end
local function apply(values, texel)
setreadonly(settings, false)
setreadonly(rockSettings, false)
for name, value in pairs(values) do
settings[name] = value
end
rockSettings.TEXEL = texel
setreadonly(settings, true)
setreadonly(rockSettings, true)
end
local function farRocks(x, z)
local square = math.round(x / ROCK_SQUARE) .. " " .. math.round(z / ROCK_SQUARE)
if square == farSquare then
return farList
end
local rocks = gameRocks(x, z, rockSettings.SIDE * ROCK_TEXEL / 2)
for _, rock in ipairs(rocks) do
rock.width, rock.depth = math.max(rock.width, ROCK_LEAST), math.max(rock.depth, ROCK_LEAST)
end
farList, farSquare = rocks, #rocks > 0 and square or nil
return rocks
end
local function allIsles(x, z, reach)
local list = gameIsles(x, z, reach)
local listed = {}
for _, isle in ipairs(list) do
listed[isle.id], remembered[isle.id] = true, isle
end
for id, isle in pairs(remembered) do
if not listed[id] then
if (isle.x - x) ^ 2 + (isle.z - z) ^ 2 < LISTED ^ 2 then
remembered[id] = nil
else
table.insert(list, isle)
end
end
end
return list
end
VoidRuntime.ClearSeaMap = function(enabled)
if not enabled then
if original then
apply(original, original.TEXEL)
logic.rocks, isles.get = gameRocks, gameIsles
original, farSquare = nil, nil
end
return
end
local controller = replicated.Controllers.UI:FindFirstChild("SeaChart")
if original or not controller then
return
end
settings = settings or findSettings(require(controller), 0, {})
if not settings then
return
end
local chart = replicated.React.Components.SeaChart
logic, isles, rockSettings = require(chart.Logic), require(chart.Isles), require(chart.Rock).SETTINGS
gameRocks, gameIsles = logic.rocks, isles.get
original = { REACH = settings.REACH, FOG_FROM = settings.FOG_FROM, FOG_TO = settings.FOG_TO, TEXEL = rockSettings.TEXEL }
logic.rocks, isles.get = farRocks, allIsles
apply(CLEAR, ROCK_TEXEL)
end
end
GRP_SeaEvent_Choose_Sea_Event:AddToggle("Clear_Sea_Map", {
Text = "Clear Sea Map Fog",
Default = false,
Callback = function(enabled)
pcall(VoidRuntime.ClearSeaMap, enabled)
end
})
GRP_SeaEvent_Choose_Sea_Event:AddToggle("Auto_Sea_Dungeon", {
Text = "Auto Lair",
Default = false,
Callback = function(enabled)
_G.SeaDungeon = enabled
end
})
GRP_SeaEvent_Choose_Sea_Event:AddToggle("Lair_Pick_Up", {
Text = "Take Bags And Plants In Lairs",
Default = true,
Callback = function(enabled)
_G.LairPickUp = enabled
end
})
_G.LairPickUp = true
GRP_SeaEvent_Choose_Sea_Event:AddDropdown("Lair_Transform", {
Text = "Transform In Lairs",
Values = { "Boss Finish", "Boss Only", "Whole Lair", "Off" },
Default = 1,
Callback = function(value)
_G.LairTransform = value
end
})
_G.LairTransform = "Boss Finish"
GRP_SeaEvent_Choose_Sea_Event:AddToggle("Lair_Fruit_Finish", {
Text = "Kill Lair Boss With Fruit",
Default = true,
Callback = function(enabled)
_G.LairFruitFinish = enabled
end
})
_G.LairFruitFinish = true
do
local GRP = t15.SeaEvent:AddLeftGroupbox("Lair Options")
local Sail = VoidRuntime.Sail
for _, entry in ipairs({
{ "Auto_Find_Lair", "Auto Find Lair", "FindLair", false },
{ "Lair_Seal", "Open The Seal", "LairSeal", true },
{ "Lair_Join", "Join Lairs Of Others", "LairJoin", true },
{ "Lair_Dodge", "Auto Dodge In Lairs", "LairDodge", true },
{ "Lair_Safe_Mode", "Safe Mode With My Health Limits", "LairSafeMode", false },
{ "Lair_Campfires", "Rest At Campfires", "LairCampfires", true },
{ "Lair_Clear", "Clear Lair Before Boss", "LairClear", false },
{ "Lair_Messages", "Lair Messages", "LairMessages", false },
{ "Ship_All_Skills", "All Skills On Ships", "ShipSkills", true },
{ "Escape_Rough_Sea", "Escape Rough Sea", "EscapeRough", false }
}) do
_G[entry[3]] = entry[4]
GRP:AddToggle(entry[1], {
Text = entry[2],
Default = entry[4],
Callback = function(enabled)
_G[entry[3]] = enabled
end
})
end
for _, entry in ipairs({
{ "Lair_Max_Distance", "Max Distance (studs)", 2000, 60000, 60000, function(value)
Sail.LairDistance = value < 60000 and value or nil
end },
{ "Lair_Stop_After", "Stop After Lairs (0 = never)", 0, 50, 0, function(value)
_G.LairStopAfter, Sail.LairsDone = value, 0
end },
{ "Lair_Rest_Below", "Rest Below Health %", 20, 90, 55, function(value)
_G.LairRestBelow = value
end },
{ "Lair_Back_At", "Fight Again At Health %", 40, 100, 90, function(value)
_G.LairBackAt = value
end }
}) do
GRP:AddSlider({ Flag = entry[1], Text = entry[2], Min = entry[3], Max = entry[4], Default = entry[5], Rounding = 0, Callback = entry[6] })
end
local all = {}
for _, name in ipairs(Sail.LairKindNames) do
all[name] = true
end
GRP:AddDropdown("Lair_Kinds", {
Text = "Lairs To Enter",
Values = Sail.LairKindNames,
Multi = true,
Default = all,
Callback = function(selected)
Sail.LairKinds = VoidRuntime.PickedSet(selected)
end
})
end
do
local lairs = t15.SeaEvent:AddLeftGroupbox("Lairs"):AddLabel("Lair: not in one")
task.spawn(function()
while task.wait(1) do
lairs:SetText("Lair: " .. (VoidRuntime.Sail.LairStatus or "not in one"))
end
end)
end
GRP_SeaEvent_Choose_Sea_Event:AddToggle("Dodge_Sea_Enemies", {
Text = "Dodge Sea Beasts And Terrorsharks",
Default = false,
Callback = function(enabled)
_G.DodgeSea = enabled
end
})
GRP_SeaEvent_Choose_Sea_Event:AddToggle("Sea_M1", {
Text = "Normal Attacks Between Skills",
Default = true,
Callback = function(enabled)
_G.SeaM1 = enabled
end
})
GRP_SeaEvent_Choose_Sea_Event:AddToggle("Auto_Sea_Animals", {
Text = "Auto Boar And Crab Islands",
Default = false,
Callback = function(enabled)
_G.SeaAnimals = enabled
end
})
GRP_SeaEvent_Choose_Sea_Event:AddToggle("Auto_Treasure_Island", {
Text = "Auto Treasure Island And Shipwreck",
Default = false,
Callback = function(enabled)
_G.TreasureIsland = enabled
end
})
GRP_SeaEvent_Choose_Sea_Event:AddSlider({
Text = "Sail Forward Before Turning (studs)",
Flag = "Sail_Turn_After",
Min = 5000,
Max = 60000,
Default = 15000,
Rounding = 0,
Callback = function(distance)
VoidRuntime.Sail.TurnAfter = distance
end
})
GRP_SeaEvent_Choose_Sea_Event:AddToggle("Protect_Boat", {
Text = "Protect Boat (parks it out of range before a fight)",
Default = true,
Callback = function(enabled)
VoidRuntime.Sail.Protect = enabled
end
})
VoidRuntime.Sail.Protect = true
GRP_SeaEvent_Choose_Sea_Event:AddDropdown("Sea_Skill_Keys", {
Text = "Sea Skill Keys",
Values = { "Z", "X", "C", "V", "F" },
Multi = true,
Default = { Z = true, X = true, C = true, V = true },
Callback = function(selected)
VoidRuntime.Sail.SkillKeys = VoidRuntime.PickedSet(selected)
end
})
GRP_SeaEvent_Choose_Sea_Event:AddDropdown("Sea_Skill_Weapons", {
Text = "Sea Skill Weapons",
Values = { "Blox Fruit", "Melee", "Sword", "Gun" },
Multi = true,
Default = { ["Blox Fruit"] = true, Melee = true, Sword = true, Gun = true },
Callback = function(selected)
VoidRuntime.Sail.SkillWeapons = VoidRuntime.PickedSet(selected)
end
})
GRP_SeaEvent_Choose_Sea_Event:AddToggle("Replace_Damaged_Boat", {
Text = "Get A New Boat When Damaged",
Default = true,
Callback = function(enabled)
VoidRuntime.Sail.ReplaceDamaged = enabled
end
})
VoidRuntime.Sail.ReplaceDamaged = true
GRP_SeaEvent_Choose_Sea_Event:AddSlider({
Text = "New Boat Below Health %",
Flag = "Replace_Boat_Below",
Min = 5,
Max = 90,
Default = 30,
Rounding = 0,
Callback = function(value)
VoidRuntime.Sail.ReplaceBelow = value
end
})
GRP_SeaEvent_Choose_Sea_Event:AddToggle("Auto_Repair_Ship", {
Text = "Auto Repair Ship (Repair Hammer)",
Description = "Below 80% health and with nothing to fight, stands on the deck and repairs. Needs the Shipwright's hammer and wood.",
Default = false,
Callback = function(enabled)
_G.RepairShip = enabled
end
})
task.spawn(function()
repeat
task.wait(1)
until VoidRuntime.Glide and VoidRuntime.Glide.Fly
local Sail, Glide, Helm = VoidRuntime.Sail, VoidRuntime.Glide, VoidRuntime.Helm
local function hammerOf(character)
for _, holder in ipairs({ character, plr.Backpack }) do
for _, tool in ipairs(holder:GetChildren()) do
if tool.Name == "_RepairHammer" or tool:FindFirstChild("M1Down") and tool:FindFirstChild("M1UP") then
return tool
end
end
end
end
local nextRepair = 0
local function repair()
if os.clock() < nextRepair then
return
end
local root, humanoid = Glide.Body()
local boat = root and CheckBoat()
local seat = boat and Helm.Seat(boat)
local health = boat and boat:FindFirstChild("Humanoid")
local full = boat and boat:GetAttribute("OriginalMaxHealth") or 0
if not seat or not health or full <= 0 or health.Value <= 0 or health.Value > full * 0.8 then
return
end
if Sail.Fighting or Sail.Visiting or Sail.AtDungeon or Sail.Target(true) or Sail.DodgePoint(root.Position) or (seat.Position - root.Position).Magnitude > 60 then
return
end
local subclass = require(replicated.Controllers.SubclassController)
local record = subclass:GetSubclassData()
if not record or record.Equipped ~= "Shipwright" then
VoidRuntime.RepairStatus = "Switch to the Shipwright class at its teacher in Tiki Outpost"
return
end
local filter = RaycastParams.new()
filter.FilterType = Enum.RaycastFilterType.Include
filter.FilterDescendantsInstances = { boat }
filter.RespectCanCollide = true
Sail.Visiting = true
VoidRuntime.Repairing = true
local ride
local ok, err = pcall(function()
humanoid.Sit = false
task.wait(0.5)
local still = os.clock() + 6
while seat.AssemblyLinearVelocity.Magnitude > 5 and os.clock() < still do
task.wait(0.2)
end
local spot
for _, offset in ipairs({ 10, 14, 6, 18 }) do
local hit = not spot and workspace:Raycast((seat.CFrame * CFrame.new(0, 8, offset)).Position, seat.CFrame.UpVector * -20, filter)
spot = spot or hit and seat.CFrame:PointToObjectSpace(hit.Position) + Vector3.new(0, 3.4, 0)
end
if not spot then
VoidRuntime.RepairStatus = "No free spot on the deck"
return
end
Glide.Fly(seat.Position + Vector3.new(0, 8, 0), function()
return _G.RepairShip
end, 10)
Glide.Release()
for _, child in ipairs(root:GetChildren()) do
if child:IsA("BodyMover") then
child:Destroy()
end
end
ride = game:GetService("RunService").Heartbeat:Connect(function()
root.CFrame = seat.CFrame * CFrame.new(spot)
root.AssemblyLinearVelocity = seat.AssemblyLinearVelocity
end)
task.wait(1.2)
local hammer, why
for _ = 1, 7 do
local given
given, why = subclass:UseSubclass({ Action = "RequestHammer" })
local arrive = os.clock() + (given and 4 or 0.8)
repeat
task.wait(0.2)
hammer = hammerOf(plr.Character)
until os.clock() > arrive or hammer and hammer:FindFirstChild("M1Down") and hammer:FindFirstChild("M1UP")
if hammer or given then
break
end
end
if not hammer or not hammer:FindFirstChild("M1Down") then
VoidRuntime.RepairStatus = "No hammer: " .. tostring(why)
return
end
local script_ = require(replicated.ClientComponents.RepairHammer):FromInstance(hammer)
ride:Disconnect()
task.wait(0.3)
local before, last, deadline = health.Value, health.Value, os.clock() + 90
local pressed = 0
local function release()
script_.holding, script_.down = false, false
if hammer:FindFirstChild("M1UP") then
hammer.M1UP:FireServer()
end
end
while _G.RepairShip and script_ and os.clock() < deadline and hammer.Parent == plr.Character and hammer:FindFirstChild("M1Down") and health.Parent and health.Value < full do
if Sail.Target(true) or Sail.DodgePoint(seat.Position) or health.Value < last - 30 or (root.Position - seat.Position).Magnitude > 40 then
break
end
last = math.max(last, health.Value)
if not hammer:GetAttribute("Repairing") and os.clock() - pressed > 2 then
pressed = os.clock()
script_.holding, script_.down = true, true
hammer.M1Down:FireServer("Default")
end
VoidRuntime.RepairStatus = "Repairing, " .. math.floor(health.Value) .. " of " .. math.floor(full)
Sail.Status = VoidRuntime.RepairStatus
task.wait(0.25)
end
if script_ then
release()
end
task.wait(0.4)
if health.Value > before then
nextRepair = os.clock() + 60
end
VoidRuntime.RepairStatus = "Repaired " .. math.floor(health.Value - before) .. " health"
if hammer.Parent then
subclass:UseSubclass({ Action = "RequestHammer" })
end
end)
if ride then
ride:Disconnect()
end
Sail.Visiting = false
VoidRuntime.Repairing = false
if not ok then
VoidRuntime.LastError = "Repair: " .. tostring(err)
end
end
while task.wait(5) do
if _G.RepairShip then
pcall(repair)
end
end
end)
GRP_SeaEvent_Choose_Sea_Event:AddToggle("Auto_Farm_Planks", {
Text = "Auto Farm Wooden Planks (Shipwright)",
Default = false,
Callback = function(enabled)
_G.FarmPlanks = enabled
end
})
task.spawn(function()
while task.wait(_G.FarmPlanks and 0.1 or 0.5) do
if _G.FarmPlanks then
pcall(VoidRuntime.BreakTrees, workspace.Map, function()
return _G.FarmPlanks
end)
end
end
end)
GRP_SeaEvent_Choose_Sea_Event:AddToggle("Reset_When_Boat_Lost", {
Text = "Reset When Boat Is Destroyed",
Default = true,
Callback = function(enabled)
VoidRuntime.Sail.ResetWhenLost = enabled
end
})
VoidRuntime.Sail.ResetWhenLost = true
GRP_SeaEvent_Choose_Sea_Event:AddToggle("Skip_Ship_Raids", {
Text = "Skip Ships That Come In Groups Of 3",
Default = true,
Callback = function(enabled)
VoidRuntime.Sail.SkipRaids = enabled
end
})
VoidRuntime.Sail.SkipRaids = true
GRP_SeaEvent_Entity_Sea_Event = t15.SeaEvent:AddLeftGroupbox("Entity Sea Event")
GRP_SeaEvent_Entity_Sea_Event:AddToggle("Auto_Shark", {
Text = "Auto Shark",
Default = false,
Callback = function(p266)
_G.Shark = p266
end
})
GRP_SeaEvent_Entity_Sea_Event:AddToggle("Auto_Piranha", {
Text = "Auto Piranha",
Default = false,
Callback = function(p267)
_G.Piranha = p267
end
})
GRP_SeaEvent_Entity_Sea_Event:AddToggle("Auto_Terror_Shark", {
Text = "Auto Terror Shark",
Default = false,
Callback = function(p268)
_G.TerrorShark = p268
end
})
GRP_SeaEvent_Entity_Sea_Event:AddToggle("Auto_Fish_Crew_Member", {
Text = "Auto Fish Crew Member",
Default = false,
Callback = function(p269)
_G.MobCrew = p269
end
})
do
GRP_SeaEvent_Entity_Sea_Event:AddToggle("Auto_Haunted_Crew_Member", {
Text = "Auto Haunted Crew Member",
Default = false,
Callback = function(p270)
_G.HCM = p270
end
})
end
do
GRP_SeaEvent_Entity_Sea_Event:AddToggle("Auto_Attack_PirateGrandBrigade", {
Text = "Auto Attack PirateGrandBrigade",
Default = false,
Callback = function(p271)
_G.PGB = p271
end
})
end
GRP_SeaEvent_Entity_Sea_Event:AddToggle("Auto_Attack_Ghost_Ship", {
Text = "Auto Attack Ghost Ship",
Default = false,
Callback = function(enabled)
_G.GhostShip = enabled
end
})
GRP_SeaEvent_Entity_Sea_Event:AddToggle("Auto_Attack_Fish_Boat", {
Text = "Auto Attack Fish Boat",
Default = false,
Callback = function(p272)
_G.FishBoat = p272
end
})
do
GRP_SeaEvent_Entity_Sea_Event:AddToggle("Auto_Attack_Sea_Beast", {
Text = "Auto Attack Sea Beast",
Default = false,
Callback = function(p273)
_G.SeaBeast1 = p273
end
})
end
GRP_SeaEvent_Entity_Sea_Event:AddToggle("Sea_Beast_M1", {
Text = "Also M1 The Sea Beast (flies close)",
Default = true,
Callback = function(enabled)
_G.SeaBeastM1 = enabled
end
})
_G.SeaBeastM1 = true
GRP_SeaEvent_Kitsune_Island_Event = t15.SeaEvent:AddLeftGroupbox("Kitsune Island / Event")
do
local v1159 = GRP_SeaEvent_Kitsune_Island_Event:AddLabel("")
spawn(function()
(function()
while wait(1) do
if not workspace.Map:FindFirstChild("KitsuneIsland") then
if not workspace._WorldOrigin.Locations:FindFirstChild("Kitsune Island") then
v1159:SetText("Kitsune Island : False")
continue
end
end
v1159:SetText("Kitsune Island : True")
end
end)()
end)
end
GRP_SeaEvent_Kitsune_Island_Event:AddToggle("Full_Auto_Kitsune", {
Text = "Full Auto Kitsune (find, start, embers, trade)",
Default = false,
Callback = function(enabled)
_G.FullKitsune = enabled
end
})
GRP_SeaEvent_Kitsune_Island_Event:AddToggle("Auto_Find_Kitsune_Island", {
Text = "Auto Find Kitsune Island",
Default = false,
Callback = function(enabled)
_G.AutofindKitIs = enabled
end
})
GRP_SeaEvent_Kitsune_Island_Event:AddToggle("Auto_Teleport_to_Shrine_Actived", {
Text = "Auto Start Shrine",
Default = false,
Callback = function(enabled)
_G.tweenShrine = enabled
end
})
GRP_SeaEvent_Kitsune_Island_Event:AddToggle("Auto_Collect_Azure_Ember", {
Text = "Auto Collect Azure Ember",
Default = false,
Callback = function(enabled)
_G.Collect_Ember = enabled
end
})
GRP_SeaEvent_Kitsune_Island_Event:AddToggle("Auto_Trade_Azure_Ember", {
Text = "Auto Trade Azure Ember",
Default = false,
Callback = function(enabled)
_G.Trade_Ember = enabled
end
})
do
local tradeAt = 20
local net = replicated.Modules.Net
GRP_SeaEvent_Kitsune_Island_Event:AddSlider({
Text = "Trade When You Have Embers",
Flag = "Trade_Embers_At",
Min = 1,
Max = 50,
Default = 20,
Rounding = 0,
Callback = function(count)
tradeAt = count
end
})
GRP_SeaEvent_Kitsune_Island_Event:AddButton({
Text = "Trade Embers Now",
Func = function()
net["RF/KitsuneStatuePray"]:InvokeServer()
end
})
GRP_SeaEvent_Kitsune_Island_Event:AddButton({
Text = "Touch Statue Now",
Func = function()
net["RE/TouchKitsuneStatue"]:FireServer()
end
})
local function wants(flag)
return _G.FullKitsune or _G[flag]
end
local timeLeft = math.huge
VoidRuntime.Connect(net["RE/BlueMoonTimerTick"].OnClientEvent, function(left)
timeLeft = tonumber(left) or math.huge
end)
local function collectEmbers(root)
local Glide = VoidRuntime.Glide
local best, bestDistance
for _, child in ipairs(workspace:GetChildren()) do
local part = child.Name == "EmberTemplate" and child:FindFirstChildWhichIsA("BasePart", true)
local distance = part and (part.Position - root.Position).Magnitude
if distance and distance < (bestDistance or 1500) then
best, bestDistance = part, distance
end
end
if not best then
return false
end
local ember, deadline = best.Parent, os.clock() + 8
while ember.Parent and best.Parent and os.clock() < deadline and wants("Collect_Ember") do
Glide.Fly(best.Position, function()
return ember.Parent ~= nil and wants("Collect_Ember")
end, 0.1)
end
Glide.Release()
return true
end
local function shrinePart(island)
return island:FindFirstChild("ShrineDialogPart") or island:FindFirstChild("ShrineActive"):FindFirstChildWhichIsA("BasePart", true)
end
local function step()
local root = plr.Character.HumanoidRootPart
local location = workspace._WorldOrigin.Locations:FindFirstChild("Kitsune Island")
if not location then
if wants("AutofindKitIs") then
VoidRuntime.Sail.Search(function()
return workspace._WorldOrigin.Locations:FindFirstChild("Kitsune Island")
end, "KitsuneIsland")
end
return
end
if plr.Character.Humanoid.Sit then
plr.Character.Humanoid.Sit = false
end
local island = workspace.Map:FindFirstChild("KitsuneIsland")
if not island then
_tp(location.CFrame * CFrame.new(0, 100, 0))
return
end
local shrine = shrinePart(island)
local lighting = game:GetService("Lighting")
if lighting:GetAttribute("IsBlueMoon") then
local embers = GetM("Azure Ember")
if wants("Trade_Ember") and embers > 0 and (embers >= tradeAt or timeLeft <= 20) then
_tp(shrine.CFrame * CFrame.new(0, 3, 0))
if plr:DistanceFromCharacter(shrine.Position) < 15 then
net["RF/KitsuneStatuePray"]:InvokeServer()
task.wait(1)
end
return
end
if wants("Collect_Ember") and collectEmbers(root) then
return
end
elseif wants("tweenShrine") and lighting:GetAttribute("MoonPhase") == 5 and plr:DistanceFromCharacter(shrine.Position) < 15 then
net["RE/TouchKitsuneStatue"]:FireServer()
task.wait(2)
end
_tp(shrine.CFrame * CFrame.new(0, 3, 0))
end
spawn(function()
while task.wait(0.1) do
if _G.FullKitsune or _G.AutofindKitIs or _G.tweenShrine or _G.Collect_Ember or _G.Trade_Ember then
pcall(step)
end
end
end)
end
GRP_SeaEvent_Frozen_Dimension_Event = t15.SeaEvent:AddLeftGroupbox("Frozen Dimension Event")
do
local v1172 = GRP_SeaEvent_Frozen_Dimension_Event:AddLabel("")
spawn(function()
pcall(function()
(function()
while wait(0.2) do
if workspace._WorldOrigin.Locations:FindFirstChild("Frozen Dimension") then
v1172:SetText("Frozen Dimension : True")
else
v1172:SetText("Frozen Dimension : False")
end
end
end)()
end)
end)
end
do
local v1173 = GRP_SeaEvent_Frozen_Dimension_Event:AddLabel("")
spawn(function()
(function()
while wait(10) do
pcall(function()
local v1174 = string.match(replicated.Remotes.CommF_:InvokeServer("InfoLeviathan", "1"), "%d+")
if v1174 then
v1173:SetText("Spy Leviathan : " .. tostring(v1174))
if tonumber(v1174) == 5 then
v1173:SetText("Spy Leviathan : Already Done!!")
end
end
end)
end
end)()
end)
end
GRP_SeaEvent_Frozen_Dimension_Event:AddButton({
Text = "Buy Spy",
Func = function()
replicated.Remotes.CommF_:InvokeServer("InfoLeviathan", "2")
end
})
GRP_SeaEvent_Frozen_Dimension_Event:AddToggle("Auto_Teleport_Frozen_Dimension", {
Text = "Auto Teleport Frozen Dimension",
Default = false,
Callback = function(p278)
_G.FrozenTP = p278
end
})
spawn(function()
(function()
while wait(_G.FrozenTP and 0.1 or 0.5) do
if _G.FrozenTP then
pcall(function()
if workspace.Map:FindFirstChild("LeviathanGate") then
_tp(workspace.Map.LeviathanGate.CFrame)
replicated:WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer("OpenLeviathanGate")
end
end)
end
end
end)()
end)
do
GRP_SeaEvent_Frozen_Dimension_Event:AddToggle("Auto_Drive_To_Hydra_Island", {
Text = "Auto Drive To Hydra Island",
Default = false,
Callback = function(p279)
_G.SailBoat_Hydra = p279
end
})
end
spawn(function()
while wait(_G.SailBoat_Hydra and Sec or 0.5) do
if _G.SailBoat_Hydra then
pcall(function()
local boat = VoidRuntime.Sail.Board()
if boat then
VoidRuntime.Helm.Go(boat, Vector3.new(5433, 0, 290))
end
end)
end
end
end)
do
GRP_SeaEvent_Frozen_Dimension_Event:AddToggle("Auto_Attack_Leviathan", {
Text = "Auto Attack Leviathan",
Default = false,
Callback = function(p280)
_G.Leviathan1 = p280
end
})
end
VoidRuntime.Glide = {}
do
local Glide = VoidRuntime.Glide
local SPEED = 150
local goal, wanted
local groundFilter = RaycastParams.new()
groundFilter.FilterType = Enum.RaycastFilterType.Exclude
groundFilter.RespectCanCollide = true
function Glide.Body()
local character = plr.Character
local humanoid = character and character:FindFirstChildOfClass("Humanoid")
if humanoid and humanoid.Health > 0 then
return character:FindFirstChild("HumanoidRootPart"), humanoid
end
end
function Glide.Holding()
return goal ~= nil
end
function Glide.Release()
goal, wanted = nil, nil
VoidRuntime.Nav.Release()
end
function Glide.Fly(position, isOn, seconds)
local deadline = os.clock() + (seconds or 30)
goal, wanted = position, isOn
while isOn() and os.clock() < deadline do
local root = Glide.Body()
if not root then
return false
elseif (root.Position - position).Magnitude < 2.5 then
return true
end
goal, wanted = position, isOn
task.wait()
end
return false
end
VoidRuntime.Connect(game:GetService("RunService").Heartbeat, function(step)
if not goal then
return
end
local root = Glide.Body()
if not root or not wanted() then
Glide.Release()
return
end
VoidRuntime.NavHoldUntil = 0
for _, part in ipairs(plr.Character:GetChildren()) do
if part:IsA("BasePart") then
part.CanCollide = false
end
end
local way = Glide.Route and Glide.Route(root.Position, goal) or goal
local gap = way - root.Position
local reach = (Glide.Speed or SPEED) * math.min(step, 0.1)
local spot = gap.Magnitude > reach and root.Position + gap.Unit * reach or way
if Glide.Route then
groundFilter.FilterDescendantsInstances = { plr.Character, workspace.Enemies, workspace.Characters }
local above = workspace:Raycast(root.Position, Vector3.new(0, 60, 0), groundFilter)
local lift = above and math.max(above.Distance - 2, 0) or 60
local ground = workspace:Raycast(Vector3.new(spot.X, root.Position.Y + lift, spot.Z), Vector3.new(0, -lift - 40, 0), groundFilter)
if ground and ground.Normal.Y > 0.3 and spot.Y < ground.Position.Y + 7 then
spot = Vector3.new(spot.X, math.min(ground.Position.Y + 7, root.Position.Y + math.max(reach * 2, 2)), spot.Z)
end
end
root.CFrame = CFrame.new(spot) * root.CFrame.Rotation
root.AssemblyLinearVelocity = Vector3.zero
end)
function Glide.Go(position, isOn, seconds)
local root = Glide.Body()
if not root then
return false
end
VoidRuntime.Christmas.Idle = false
if (root.Position - position).Magnitude > 120 then
goal = nil
VoidRuntime.Nav.Goto(CFrame.new(position), isOn, 240)
root = Glide.Body()
if not root or not isOn() or (root.Position - position).Magnitude > 120 then
return false
end
end
goal, wanted = position, isOn
local deadline = os.clock() + (seconds or 4)
repeat
task.wait()
root = Glide.Body()
until not root or not isOn() or os.clock() > deadline or (root.Position - position).Magnitude < 1.5
return root ~= nil and isOn() and (root.Position - position).Magnitude < 6
end
function Glide.Equip(chosen)
local _, humanoid = Glide.Body()
local held = humanoid and plr.Character:FindFirstChildOfClass("Tool")
if not humanoid then
return
end
for _, kind in ipairs({ chosen or _G.ChooseWP == "Gun" and "Melee" or _G.ChooseWP or "Melee", "Melee", "Sword" }) do
if held and held.ToolTip == kind then
return
end
for _, tool in ipairs(plr.Backpack:GetChildren()) do
if tool:IsA("Tool") and tool.ToolTip == kind then
humanoid:EquipTool(tool)
return
end
end
end
end
function Glide.Hit(part)
Glide.Equip("Melee")
replicated.Modules.Net["RE/RegisterAttack"]:FireServer(0)
require(replicated.Global).SendHitsToServer(part, {})
end
local SKILL_HEALTH = 9000
local shooting = false
local function shoot(humanoid, body, isOn)
if shooting or _G.ChristmasSkills == false or humanoid.Health < SKILL_HEALTH then
return
end
shooting = true
task.spawn(function()
VoidRuntime.GlideAimUntil = os.clock() + 12
pcall(VoidRuntime.Sail.Skills, body, function()
return isOn() and Glide.Body() ~= nil and humanoid.Health > SKILL_HEALTH
end)
VoidRuntime.GlideAimUntil = os.clock() + 12
shooting = false
end)
end
function Glide.Kill(enemy, isOn, seconds)
local deadline = os.clock() + (seconds or 60)
local humanoid, body = enemy:FindFirstChildOfClass("Humanoid"), enemy:FindFirstChild("HumanoidRootPart")
while isOn() and humanoid and body and body.Parent and enemy.Parent and humanoid.Health > 0 and os.clock() < deadline do
if not Glide.Body() then
return false
end
local above = body.Position + Vector3.new(0, Glide.Height or 14, 0)
local escape = Glide.Evade and Glide.Evade(body.Position)
if escape then
goal, wanted = escape, isOn
elseif Glide.Direct then
goal, wanted = above, isOn
if (Glide.Body().Position - above).Magnitude < 60 then
shoot(humanoid, body, isOn)
end
elseif (Glide.Body().Position - above).Magnitude > 120 then
Glide.Go(above, isOn)
else
goal, wanted = above, isOn
shoot(humanoid, body, isOn)
end
if VoidRuntime.IsTransformed() or Glide.OnlyFruit then
Glide.Equip("Blox Fruit")
elseif not shooting then
Glide.Equip()
end
pcall(FastAttackStep)
task.wait(0.1)
end
return humanoid ~= nil and humanoid.Health <= 0
end
end
VoidRuntime.Christmas = { Status = "Off", Log = {}, Idle = true }
do
local Christmas = VoidRuntime.Christmas
local Glide = VoidRuntime.Glide
local Tags = game:GetService("CollectionService")
local Remotes = replicated.Remotes
local event = Remotes:FindFirstChild("ChristmasEvent")
local santa = Remotes:FindFirstChild("ChristmasSanta")
local treeElf = Remotes:FindFirstChild("ChristmasTreeElf")
local krampusGate = Remotes:FindFirstChild("ChristmasKrampusGate")
local NORTH_POLE = World1 and {
["Santa Claus"] = Vector3.new(455, 24, -3635),
["Tree Elf"] = Vector3.new(186, 34, -3818)
} or World2 and {
["Santa Claus"] = Vector3.new(-5445, 24, 1215),
["Tree Elf"] = Vector3.new(-5714, 34, 1032)
} or World3 and {
["Santa Claus"] = Vector3.new(-1042, 24, -14505),
["Tree Elf"] = Vector3.new(-1311, 34, -14688)
} or {}
Christmas.Spot = function(name)
local npc = workspace.NPCs:FindFirstChild(name) or replicated.NPCs:FindFirstChild(name)
return npc and npc:IsA("Model") and npc:GetPivot().Position + Vector3.new(0, 2, 0) or NORTH_POLE[name]
or error(name .. " is not in this sea", 0)
end
Christmas.Gate = function()
local ok, frame = pcall(function()
local config = require(plr.PlayerScripts.ChristmasLocal.KrampusGate.Config)
return config.frame(workspace.Map[config.ISLAND])
end)
if ok and typeof(frame) == "CFrame" then
return frame.Position + Vector3.new(0, 2, 0)
end
return World3 and Vector3.new(-1284.2, 44, -14689.1) or nil
end
local HOUSE_SECONDS = 90
local HOUSE_LIMIT = 480
local RING_TRIES = 3
local room = {}
local restUntil = {}
local badBoxes = {}
local function anyOn()
return VoidRuntime.Active ~= false
and (_G.ChristmasAll or _G.CandyFarm or _G.AutoChimneys or _G.AutoGiftBoxes or _G.AutoKrampus or _G.AutoPresents or _G.AutoGacha or _G.AutoCandySpill or _G.AutoGifts) == true
end
local function note(...)
local parts = {}
for _, value in ipairs({ ... }) do
parts[#parts + 1] = typeof(value) == "Instance" and value.Name or tostring(value)
end
table.insert(Christmas.Log, table.concat(parts, " | "))
if #Christmas.Log > 300 then
table.remove(Christmas.Log, 1)
end
end
Christmas.Note = note
Christmas.Session = { Boxes = 0, Deliveries = 0, Wins = 0, Rolls = 0, Start = {} }
Christmas.Loot = function()
local loot = { Candy = Christmas.Candies }
for _, item in ipairs(type(Christmas.Tree) == "table" and Christmas.Tree.Items or {}) do
loot[item.Item == "Christmas Stocking" and "Stockings" or "Ornaments"] = item.Have
end
for name, amount in pairs(loot) do
Christmas.Session.Start[name] = Christmas.Session.Start[name] or amount
end
return loot, Christmas.Session.Start
end
local function ask(remote, command)
if not remote then
return nil
end
local ok, reply = pcall(remote.InvokeServer, remote, command)
return ok and reply or nil
end
local function closeDialogue()
local window = plr.PlayerGui:FindFirstChild("DialogueGui")
window = window and window:FindFirstChild("DialogueWindow")
local page = window and window.Visible and window:FindFirstChild("PageButton", true)
if page and page.Visible then
for _, connection in ipairs(getconnections(page.Activated)) do
connection:Fire()
end
end
local list = window and window.Visible and window:FindFirstChild("Scroller", true)
local first = list and list:FindFirstChild("Option1")
local button = first and first.Visible and first:FindFirstChild("Button")
if button then
for _, connection in ipairs(getconnections(button.Activated)) do
connection:Fire()
end
end
end
if event then
VoidRuntime.Connect(event.OnClientEvent, function(kind, a, b, c, d, e, f)
note(kind, a, b, c, d, e, f)
if kind == "ChimneyArrive" and a == "Ride" then
room = { inside = true, since = os.clock(), entered = os.clock(), exit = c, tries = {} }
elseif kind == "ChimneyArrive" then
room = {}
elseif kind == "ChimneyRest" and typeof(a) == "Instance" then
restUntil[a] = b
elseif kind == "ChimneyCancel" then
room.cancelled = true
elseif kind == "RoomScene" then
if a == "Objective" then
if b ~= nil and b ~= room.objective then
room.since, room.tries = os.clock(), {}
end
room.objective = b
elseif a == "Ring" then
room.rings = room.rings or {}
room.rings[b] = c
if c == nil then
room.since, room.guide = os.clock(), nil
end
elseif a == "Finish" then
if not room.done then
Christmas.Session.Deliveries = Christmas.Session.Deliveries + 1
end
room.done, room.exit = true, b or room.exit
elseif a == "Free" then
room.free, room.exit = b, c or room.exit
elseif a == "End" then
room = {}
end
elseif kind == "RoomHouse" then
room.house = a
if b == "Guide" and type(d) == "table" then
room.guide = d
elseif b == "Errand" then
room.since, room.tries = os.clock(), {}
elseif b == "Rob" and typeof(d) == "Instance" then
room.robbed = d
elseif b == "Pick" and type(c) == "number" then
room.pick = { token = c, bins = d }
end
if (b == "Say" or b == "Reply") and type(c) == "number" then
local here = room
task.delay(0.15, function()
if room == here and room.inside then
event:FireServer("RoomHouse", c, true)
end
end)
end
end
end)
end
local function mouthFor(root)
local best, gap
local now = workspace:GetServerTimeNow()
for _, mouth in ipairs(Tags:GetTagged("ChristmasChimneyMouth")) do
if mouth:IsA("BasePart") and mouth:IsDescendantOf(workspace) and mouth:GetAttribute("Open") == true
and now >= (restUntil[mouth] or 0) then
local distance = (mouth.Position - root.Position).Magnitude
if not gap or distance < gap then
best, gap = mouth, distance
end
end
end
return best
end
local function transformedFruit()
for _, holder in ipairs({ plr.Character, plr.Backpack }) do
for _, tool in ipairs(holder:GetChildren()) do
local form = tool:IsA("Tool") and tool:FindFirstChild("Transformed")
if form and form:IsA("BoolValue") and form.Value then
return tool, form
end
end
end
end
local function isTransformed()
return transformedFruit() ~= nil or plr.Character ~= nil and plr.Character:GetAttribute("FULL_TRANSFORMATIONServer") == 1
end
VoidRuntime.IsTransformed = isTransformed
local triedAt = -math.huge
function VoidRuntime.Transform()
local _, humanoid = Glide.Body()
if isTransformed() then
return true
elseif not humanoid or os.clock() - triedAt < 12 then
return false
end
local fruit
for _, holder in ipairs({ plr.Character, plr.Backpack }) do
for _, tool in ipairs(holder:GetChildren()) do
if tool:IsA("Tool") and tool.ToolTip == "Blox Fruit" and (tool:FindFirstChild("Transformed") or tool.Name == "Dragon-Dragon") then
fruit = tool
end
end
end
if not fruit then
return false
end
triedAt = os.clock()
humanoid:EquipTool(fruit)
task.wait(0.4)
if not SkillReady("Blox Fruit", "V") then
return false
end
vim1:SendKeyEvent(true, "V", false, game)
task.wait(0.1)
vim1:SendKeyEvent(false, "V", false, game)
local deadline = os.clock() + 4
repeat
task.wait(0.1)
until isTransformed() or os.clock() > deadline
return isTransformed()
end
local function turnBack()
local _, humanoid = Glide.Body()
local tool = transformedFruit()
if humanoid and not tool and isTransformed() then
for _, holder in ipairs({ plr.Character, plr.Backpack }) do
for _, item in ipairs(holder:GetChildren()) do
if item:IsA("Tool") and item.ToolTip == "Blox Fruit" then
tool = item
end
end
end
end
if not humanoid or not tool then
return true
end
Christmas.Status = "Turning back to normal"
humanoid:EquipTool(tool)
task.wait(0.4)
vim1:SendKeyEvent(true, "V", false, game)
task.wait(0.1)
vim1:SendKeyEvent(false, "V", false, game)
local deadline = os.clock() + 4
repeat
task.wait(0.1)
until not isTransformed() or os.clock() > deadline
return not isTransformed()
end
VoidRuntime.TurnBack = turnBack
local function jump(mouth, isOn)
if not turnBack() then
return
end
local above = mouth.Position + Vector3.new(0, 14, 0)
if not Glide.Go(above + Vector3.new(12, 0, 0), isOn) then
return
end
task.wait(0.1)
if not Glide.Go(above, isOn) then
return
end
task.wait(0.15)
room.cancelled = nil
Glide.Release()
local deadline = os.clock() + 9
repeat
task.wait()
until room.inside or room.cancelled or not isOn() or os.clock() > deadline
if not room.inside then
restUntil[mouth] = workspace:GetServerTimeNow() + 60
end
end
local function nearestEnemy(range)
local root = Glide.Body()
local best, gap
for _, enemy in ipairs(root and workspace.Enemies:GetChildren() or {}) do
local humanoid, body = enemy:FindFirstChildOfClass("Humanoid"), enemy:FindFirstChild("HumanoidRootPart")
if humanoid and body and humanoid.Health > 0 then
local distance = (body.Position - root.Position).Magnitude
if distance < (gap or range) then
best, gap = enemy, distance
end
end
end
return best
end
local function talkRing()
local folder = workspace:FindFirstChild("ChristmasTalkRings")
local ring = folder and folder:FindFirstChildWhichIsA("Model")
return ring and ring:GetPivot().Position
end
local function roomFolder()
return workspace.Map:FindFirstChild("ChristmasChimneyRooms")
end
local function roomPrompt()
local root, folder = Glide.Body(), roomFolder()
local best, gap
for _, prompt in ipairs(root and folder and folder:QueryDescendants("ProximityPrompt") or {}) do
local part = prompt.Enabled and prompt.Parent and (prompt:FindFirstAncestorWhichIsA("BasePart") or prompt:FindFirstAncestorWhichIsA("Model"))
if part then
local position = part:GetPivot().Position
local distance = (position - root.Position).Magnitude
if distance < (gap or 150) then
best, gap = prompt, distance
room.promptAt = position
end
end
end
return best
end
local function roomTarget()
local root = Glide.Body()
local best, gap
for _, part in ipairs(root and Tags:GetTagged("M1HitRegistry") or {}) do
if part:IsA("BasePart") and part:IsDescendantOf(workspace) and part.Transparency < 1 then
local distance = (part.Position - root.Position).Magnitude
if distance < (gap or 120) then
best, gap = part, distance
end
end
end
return best
end
local function houseState(module, method, key)
local script = plr.PlayerScripts:FindFirstChild("ChristmasLocal")
for _, name in ipairs(("HouseFx." .. module):split(".")) do
script = script and script:FindFirstChild(name)
end
local handler = script and require(script)[method]
for _, value in pairs(handler and debug.getupvalues(handler) or {}) do
if type(value) == "table" and type(rawget(value, key)) == "table" then
return value[key]
end
end
end
local function snowGlobe(inside)
local show = houseState("SnowGlobe", "Open", "Show")
local deck = show and show.Deck
local folder = roomFolder()
local seat = folder and folder:FindFirstChild("CannonSeat", true)
if deck and not deck.Running and seat and tostring(room.objective):find("cannon") and (room.boards or 0) < 6 then
room.boards = (room.boards or 0) + 1
Christmas.Status = "House: getting on the cannon"
if Glide.Go(seat.Position + Vector3.new(0, 14, 0), inside) and Glide.Go(seat.Position + Vector3.new(0, 4, 0), inside) then
Glide.Release()
local deadline = os.clock() + 4
repeat
task.wait(0.1)
until deck.Running or not inside() or os.clock() > deadline
end
return true
end
if not deck or not deck.Running then
return false
end
local glass = require(plr.PlayerScripts.ChristmasLocal.HouseFx.SnowGlobe.Glass)
if (room.gun == nil or room.gun.Left) and (room.gunScans or 0) < 5 then
room.gun, room.gunScans = nil, (room.gunScans or 0) + 1
for _, value in ipairs(getgc(true)) do
if type(value) == "table" and rawget(value, "Deck") == deck and typeof(rawget(value, "Cursor")) == "Vector2" then
room.gun = value
end
end
end
local gun = room.gun
Christmas.Status = "House: shooting the snow globe"
if gun and gun.Shown and not gun.Flying and gun.Ready <= os.clock() and inside() then
local spot = workspace.CurrentCamera:WorldToViewportPoint(glass.spot(deck.Glass, deck.Hits + 1))
gun.Cursor = Vector2.new(spot.X, spot.Y)
task.wait(0.25)
if gun.Aim and gun.Aim.Sure then
gun.Fired = true
room.since = os.clock()
task.wait(1)
end
end
task.wait(0.2)
return true
end
local function nutcracker(inside)
local bout = houseState("Nutcracker.Volley", "tap", "Bout")
if not bout or not bout.Nut then
return false
end
Christmas.Status = "House: cracking the nut"
bout.Immune = math.huge
if Glide.Go(bout.Nut:GetPivot().Position + Vector3.new(0, 4, 0), inside) and bout.Open then
bout.Whacked = true
room.since = os.clock()
end
task.wait(0.1)
return true
end
local function inspector(inside)
local course = houseState("Inspector.Swing", "answer", "Course")
if not course or not course.Button then
return false
end
Christmas.Status = "House: pressing the button"
course.Immune = math.huge
if Glide.Go(course.Button:GetPivot().Position + Vector3.new(0, 4, 0), inside) then
course.Pressed = true
room.since = os.clock()
end
task.wait(0.5)
return true
end
local function shafi(inside)
local swarm = houseState("Shafi.Dupes", "clear", "Swarm")
if not swarm or not swarm.Hunted then
return false
end
local copy = swarm.Copies[1]
Christmas.Status = "House: deleting the copies"
if copy then
Glide.Go(copy.Model:GetPivot().Position + Vector3.new(0, 3, 0), inside, 1.5)
room.since = os.clock()
else
task.wait(0.1)
end
return true
end
local function decoy()
local pick = room.pick
if not pick or type(pick.bins) ~= "table" then
return false
end
room.pick, room.since = nil, os.clock()
Christmas.Status = "House: picking the bin"
task.wait(1.2)
event:FireServer("RoomHouse", pick.token, table.find(pick.bins, room.robbed) or 1)
pcall(require(plr.PlayerScripts.ChristmasLocal.HouseFx.Decoy.Picker).clear)
return true
end
local function richMan(inside)
local folder = roomFolder()
local show = houseState("RichMan", "Open", "Show")
local vase = show and show.Props and show.Props.Ming
if show and show.Mode == "Errand" and typeof(show.Origin) == "CFrame" then
local layout = require(plr.PlayerScripts.ChristmasLocal.HouseFx.RichMan.Book).LAYOUT
Christmas.Status = "House: sneaking past the butler"
room.since = os.clock()
Glide.Go(show.Origin:PointToWorldSpace(layout.Near.At), inside)
task.wait(0.05)
return true
end
if not vase or show.Mode ~= "Guard" or not folder then
return false
end
local part = vase:IsA("BasePart") and vase or vase:FindFirstChildWhichIsA("BasePart", true)
if not part or (room.vaseHits or 0) > 25 then
return false
end
room.vaseHits = (room.vaseHits or 0) + 1
Christmas.Status = "House: hitting the vase"
Glide.Go(vase:GetPivot().Position + Vector3.new(0, 4, 0), inside)
Glide.Hit(part)
task.wait(0.35)
return true
end
local function snowballFight(inside)
local battle = require(plr.PlayerScripts.ChristmasLocal.HouseFx.SnowballFight.Battle)
local root = Glide.Body()
local mode
for _, value in pairs(debug.getupvalues(battle.stare)) do
if type(value) == "table" and rawget(value, "Queue") then
mode = value.Mode
end
end
if mode ~= "Naughty" or not root then
return false
end
room.hover = room.hover or root.Position + Vector3.new(0, 14, 0)
room.since = os.clock()
Christmas.Status = "House: staying above the snowballs"
Glide.Go(room.hover, inside)
task.wait(0.1)
return true
end
local MINIGAMES = {
SnowballFight = snowballFight, SnowGlobe = snowGlobe, Nutcracker = nutcracker, Inspector = inspector, Shafi = shafi, Decoy = decoy, RichMan = richMan
}
local function guided(inside)
local folder = roomFolder()
local name = room.guide and room.guide[#room.guide]
local mark = type(name) == "string" and folder and folder:FindFirstChild(name, true)
if not mark then
return false
end
Christmas.Status = "House: " .. tostring(room.objective or "going to the marked spot")
Glide.Go(mark:GetPivot().Position + Vector3.new(0, 4.5, 0), inside)
Glide.Release()
task.wait(1.5)
return true
end
local function houseStep(isOn)
local inside = function()
return room.inside == true and isOn()
end
if room.done or os.clock() - room.since > HOUSE_SECONDS or os.clock() - room.entered > HOUSE_LIMIT then
if not room.done and not room.gaveUp then
room.gaveUp = true
note("GAVE UP", room.house, room.objective)
end
if typeof(room.exit) == "CFrame" then
Glide.Go(room.exit.Position + Vector3.new(0, 3, 0), inside)
Glide.Release()
local deadline = os.clock() + 5
repeat
task.wait()
until not inside() or os.clock() > deadline
else
task.wait(0.2)
end
return
end
closeDialogue()
local minigame = MINIGAMES[room.house]
if minigame then
local ok, busy = pcall(minigame, inside)
if not ok and not room.minigameError then
room.minigameError = true
note("ERROR", room.house, busy)
end
if ok and busy then
return
end
end
local enemy = nearestEnemy(150)
if enemy then
Christmas.Status = "House: fighting " .. enemy.Name
room.since = os.clock()
Glide.Kill(enemy, inside, 40)
return
end
if guided(inside) then
return
end
local ring = talkRing()
local fresh = false
for id in pairs(room.rings or {}) do
fresh = fresh or (room.tries[id] or 0) < RING_TRIES
end
if ring and fresh then
Christmas.Status = "House: talking"
Glide.Go(ring + Vector3.new(0, 3, 0), inside)
for id in pairs(room.rings or {}) do
room.tries[id] = (room.tries[id] or 0) + 1
event:FireServer("RoomRing", id)
end
task.wait(0.8)
return
end
local prompt = roomPrompt()
if prompt then
Christmas.Status = "House: " .. (prompt.ActionText ~= "" and prompt.ActionText or "using something")
Glide.Go(room.promptAt + Vector3.new(0, 3, 0), inside)
task.wait(0.2)
fireproximityprompt(prompt)
task.wait(0.4)
return
end
local target = roomTarget()
if target then
Christmas.Status = "House: " .. tostring(room.objective or "hitting something")
Glide.Go(target.Position + Vector3.new(0, 4, 0), inside)
Glide.Hit(target)
task.wait(0.35)
return
end
Christmas.Status = "House: " .. tostring(room.objective or "waiting")
if typeof(room.free) == "Vector3" and Glide.Body() and (Glide.Body().Position - room.free).Magnitude > 60 then
Glide.Go(room.free + Vector3.new(0, 4, 0), inside)
end
if ring and os.clock() - (room.reset or room.entered) > 10 then
room.reset, room.tries = os.clock(), {}
end
task.wait(0.3)
end
local function boxFor(root)
local folder = workspace:FindFirstChild("ChristmasGiftBoxes")
local best, gap
for _, box in ipairs(folder and folder:GetChildren() or {}) do
if box:GetAttribute("GiftBoxState") == "Idle" and os.clock() >= (badBoxes[box] or 0) and box:FindFirstChild("BoxBody", true) then
local distance = (box:GetPivot().Position - root.Position).Magnitude
if not gap or distance < gap then
best, gap = box, distance
end
end
end
return best
end
local emptySince
local function boxStep(isOn)
for _, thief in ipairs(Tags:GetTagged("ChristmasGiftMob")) do
local humanoid, root = thief:FindFirstChildOfClass("Humanoid"), Glide.Body()
local height = thief:GetPivot().Position.Y
if humanoid and humanoid.Health > 0 and root and not (height < -8 and height > -1000) and os.clock() >= (badBoxes[thief] or 0) and (thief:GetPivot().Position - root.Position).Magnitude < 600 then
Christmas.Status = "Fighting the " .. thief.Name .. " from the box"
local before = humanoid.Health
if not Glide.Kill(thief, isOn, 25) and humanoid.Health >= before then
badBoxes[thief] = os.clock() + 60
end
return
end
end
local root = Glide.Body()
local box = root and boxFor(root)
if not box then
Christmas.Status = "Waiting for new gift boxes"
Christmas.Idle = true
emptySince = emptySince or os.clock()
if _G.GiftHop and os.clock() - emptySince > 10 then
Christmas.Status = "All gift boxes are broken, changing the server"
VoidRuntime.Hop()
task.wait(5)
end
task.wait(1)
return
end
emptySince = nil
Christmas.Status = "Flying to a gift box"
local function waiting()
return isOn() and box.Parent ~= nil and box:GetAttribute("GiftBoxState") == "Idle"
end
if not Glide.Go(box:GetPivot().Position + Vector3.new(0, 6, 0), waiting) then
if waiting() then
badBoxes[box] = os.clock() + 60
end
return
end
Christmas.Status = "Opening a gift box"
for _ = 1, 14 do
local body = box:FindFirstChild("BoxBody", true)
if box:GetAttribute("GiftBoxState") == "Broken" then
Christmas.Session.Boxes = Christmas.Session.Boxes + 1
end
if not isOn() or not body or not box.Parent or box:GetAttribute("GiftBoxState") ~= "Idle" then
task.wait(0.6)
return
end
Glide.Hit(body)
task.wait(0.3)
end
badBoxes[box] = os.clock() + 300
end
local function krampusStep(isOn)
local map = workspace.Map:FindFirstChild("KrampusArena")
local center = map and map:GetAttribute("KrampusArenaCenter")
local root = Glide.Body()
if typeof(center) == "Vector3" and root and (root.Position - center).Magnitude < 700 then
local boss = workspace.Enemies:FindFirstChild("Krampus")
Christmas.Status = boss and "Fighting Krampus" or "Waiting for Krampus"
if boss then
if Glide.Kill(boss, isOn, 20) then
Christmas.Session.Wins = Christmas.Session.Wins + 1
end
else
task.wait(0.5)
end
return true
end
local fight = workspace:GetAttribute("ChristmasKrampusFight")
if fight == "Open" then
Christmas.Status = "Joining Krampus"
local gate = Glide.Go(Christmas.Spot("Tree Elf"), isOn) and Christmas.Gate()
if gate then
Glide.Go(gate, isOn)
krampusGate:FireServer("Enter")
Glide.Release()
local deadline = os.clock() + 30
repeat
task.wait(0.5)
local body, arena = Glide.Body(), workspace.Map:FindFirstChild("KrampusArena")
local middle = arena and arena:GetAttribute("KrampusArenaCenter")
until not isOn() or os.clock() > deadline
or body and typeof(middle) == "Vector3" and (body.Position - middle).Magnitude < 700
end
return true
end
if fight then
return false
end
if os.clock() < (Christmas.KrampusCheck or 0) then
return false
end
Christmas.KrampusCheck = os.clock() + 20
local status = ask(treeElf, "Status")
if type(status) ~= "table" or not status.Open then
return false
end
Christmas.Tree = status
Christmas.NeedsItems = false
for _, item in ipairs(status.Items or {}) do
if item.Have < item.Need then
Christmas.NeedsItems = true
return false
end
end
Christmas.Status = "Summoning Krampus"
if Glide.Go(Christmas.Spot("Tree Elf"), isOn) then
note("Summon", ask(treeElf, "Summon"))
Christmas.KrampusCheck = 0
task.wait(3)
end
return true
end
Christmas.CallSleigh = function()
local sleigh = Remotes:FindFirstChild("ChristmasSleigh")
if sleigh then
Glide.Release()
sleigh:FireServer("Call")
end
end
local GACHA_PRICE = 250
Christmas.Spendable = function()
return (Christmas.Candies or 0) - (_G.CandyToKeep or 0)
end
Christmas.RollGacha = function(isOn)
local gacha = replicated.Modules.Net["RF/GachaNetworkRF"]
local dealer = replicated.NPCs:FindFirstChild("Blox Fruit Gacha") or workspace.NPCs:FindFirstChild("Blox Fruit Gacha")
if not dealer then
return false, "The gacha seller Zioles is not in this server"
end
if not Glide.Go(dealer:GetPivot().Position + Vector3.new(0, 4, 0), isOn or function() return VoidRuntime.Active ~= false end) then
return false, "Could not reach the Blox Fruit Gacha NPC"
end
task.wait(0.5)
local bought, reply = gacha:InvokeServer({ Context = "Purchase", BoxName = "Winter26Gacha" })
if bought then
Christmas.Session.Rolls = Christmas.Session.Rolls + 1
return true, "Rolled the Festive Gacha"
end
return false, type(reply) == "table" and tostring(reply.ErrorMessage) or "The gacha did not answer"
end
local function gachaStep(isOn)
if Christmas.Spendable() < GACHA_PRICE then
Christmas.GachaNote = ("waiting for candy, %d more needed"):format(GACHA_PRICE - Christmas.Spendable())
return false
elseif os.clock() < (Christmas.GachaCheck or 0) then
Christmas.GachaNote = ("%s, next try in %d s"):format(Christmas.GachaReason or "waiting", Christmas.GachaCheck - os.clock())
return false
end
Christmas.Status = "Rolling the Festive Gacha"
local rolled, message = Christmas.RollGacha(isOn)
note("Gacha", rolled, message)
Christmas.GachaReason, Christmas.GachaNote = message, message
if not rolled then
Christmas.GachaCheck = os.clock() + (message:find("not in this server") and 60 or 600)
end
task.wait(1)
if not Christmas.Shop() then
Christmas.GachaCheck = os.clock() + 60
end
return true
end
local function santaStatus()
if os.clock() >= (Christmas.SantaCheck or 0) then
Christmas.SantaCheck = os.clock() + 10
Christmas.Santa = ask(santa, "Status") or Christmas.Santa
end
return Christmas.Santa
end
local function chimneyStep(isOn)
local status = santaStatus()
if type(status) ~= "table" or not status.Round then
return false
end
if (status.Left or 0) <= 0 then
local keep = math.max(_G.StockingsToKeep or 0, (_G.AutoKrampus or _G.ChristmasAll) and 10 or 0)
if (_G.TradeStockings or _G.ChristmasAll) and (status.Owned or 0) >= 10 + keep and Glide.Go(Christmas.Spot("Santa Claus"), isOn) then
note("Restock", ask(santa, "Restock"))
Christmas.SantaCheck = 0
return true
end
return false
end
local spent = plr:GetAttribute("ChristmasDeliveriesSpent")
if type(spent) == "number" and spent > workspace:GetServerTimeNow() then
return false
end
local root = Glide.Body()
local mouth = root and mouthFor(root)
if root and not mouth and (root.Position - Christmas.Spot("Santa Claus")).Magnitude > 1500 then
Christmas.Status = "Flying to the North Pole"
Glide.Go(Christmas.Spot("Santa Claus"), isOn)
return true
end
if not mouth then
if _G.ChristmasAll or _G.CandyFarm or _G.AutoGiftBoxes then
return false
end
Christmas.Status = "Waiting above the island for a free chimney"
Glide.Go(Christmas.Spot("Santa Claus") + Vector3.new(0, 110, 0), isOn)
task.wait(1)
return true
end
Christmas.Status = ("Chimney delivery, %d left"):format(status.Left)
jump(mouth, isOn)
Christmas.SantaCheck = 0
return true
end
local SLEIGH_SECONDS = 25
local SLEIGH_RANGE = 1000
local leftGifts = setmetatable({}, { __mode = "k" })
local function heldGift()
for _, holder in ipairs({ plr.Character, plr.Backpack }) do
for _, tool in ipairs(holder:GetChildren()) do
if tool:IsA("Tool") and tool:GetAttribute("ToolType") == "HolidayGift" and not leftGifts[tool] then
return tool
end
end
end
end
local function newFruit(known)
for _, holder in ipairs({ plr.Character, plr.Backpack }) do
for _, tool in ipairs(holder:GetChildren()) do
if tool:IsA("Tool") and not known[tool] and tool:FindFirstChild("EatRemote", true) then
return tool
end
end
end
end
local function storeFruit(fruit)
local _, humanoid = Glide.Body()
local stored = replicated.Remotes.CommF_:InvokeServer("StoreFruit", fruit:GetAttribute("OriginalName"), fruit)
if stored == true then
note("PRESENT", fruit.Name .. " stored")
elseif type(stored) == "number" and _G.ResetWhenFull ~= false and humanoid then
note("PRESENT", fruit.Name .. " storage is full, resetting")
humanoid.Health = 0
end
end
local function giftStep(gift, isOn)
local _, humanoid = Glide.Body()
Christmas.Status = "Opening the present"
Christmas.Idle = false
humanoid:EquipTool(gift)
task.wait(0.6)
if _G.PresentAction == "Store The Present" then
if not replicated.Remotes.CommF_:InvokeServer("StoreHolidayGift") then
leftGifts[gift] = true
note("PRESENT", "The present could not be stored")
end
return
end
local known = {}
for _, holder in ipairs({ plr.Character, plr.Backpack }) do
for _, tool in ipairs(holder:GetChildren()) do
known[tool] = true
end
end
leftGifts[gift] = true
gift.ConsumeEvent:InvokeServer("Use")
local deadline = os.clock() + 15
local fruit
repeat
task.wait(0.5)
fruit = newFruit(known)
until fruit or not isOn() or os.clock() > deadline
if fruit then
task.wait(0.5)
storeFruit(fruit)
end
end
local presentTries = setmetatable({}, { __mode = "k" })
local function landedPresent()
for _, model in ipairs(workspace._WorldOrigin:GetChildren()) do
local prompt = model.Name == "Present" and model:FindFirstChildWhichIsA("ProximityPrompt", true)
if prompt and prompt.Enabled and prompt.Parent:IsA("BasePart") and (presentTries[model] or 0) < 3 then
return prompt, model
end
end
end
local function presentStep(isOn)
local now = workspace:GetServerTimeNow()
local at = workspace:GetAttribute("ChristmasPresentsAt")
if type(at) == "number" and at - now <= 90 then
Christmas.PresentAt = at
end
local left = Christmas.PresentAt and Christmas.PresentAt - now
local gift = heldGift()
local landed, present
if not gift then
landed, present = landedPresent()
end
if gift then
giftStep(gift, isOn)
return true
elseif landed then
Christmas.Status = "Picking up the present"
presentTries[present] = (presentTries[present] or 0) + 1
if Glide.Go(landed.Parent.Position + Vector3.new(0, 3, 4), isOn) then
fireproximityprompt(landed)
task.wait(1.5 + landed.HoldDuration)
end
return true
end
if not left or left < -60 then
if Christmas.EffectsBack then
Christmas.EffectsBack = nil
VoidRuntime.RemoveEffects(true)
end
return false
end
if VoidRuntime.EffectsOff and not Christmas.EffectsBack then
Christmas.EffectsBack = true
VoidRuntime.RemoveEffects(false)
end
local pad = workspace:FindFirstChild("PresentPad")
local spot = pad and pad:GetPivot().Position or Christmas.Spot("Tree Elf")
local root = Glide.Body()
local gap = (root.Position - spot).Magnitude
local flight = gap / math.max(tonumber(getgenv().TweenSpeedFar) or 150, 30)
if gap > SLEIGH_RANGE and left > 0 and flight + SLEIGH_SECONDS > left and Christmas.SleighFor ~= Christmas.PresentAt then
Christmas.SleighFor = Christmas.PresentAt
Christmas.Status = "Taking the sleigh to the present"
Christmas.Idle = false
local _, humanoid = Glide.Body()
if humanoid and humanoid.Sit then
humanoid.Sit = false
task.wait(0.5)
end
Christmas.CallSleigh()
local deadline = os.clock() + SLEIGH_SECONDS + 5
repeat
task.wait(0.5)
root = Glide.Body()
until not isOn() or not root or os.clock() > deadline or (root.Position - spot).Magnitude < 300
task.wait(2)
return true
end
Christmas.Status = "Waiting at the tree for the present"
Glide.Go(spot + Vector3.new(0, 6, 0), isOn)
task.wait(1)
return true
end
local SPILL_TAGS = { "HolidayRewardSpill", "HalloweenCandySpill" }
local skipPiece = {}
local function nearestPiece(root)
local best, gap
for _, tag in ipairs(SPILL_TAGS) do
for _, folder in ipairs(Tags:GetTagged(tag)) do
local owner = folder:GetAttribute("SpillOwner")
if folder:IsDescendantOf(game) and (owner == nil or owner == plr.UserId) then
for name, spot in pairs(folder:GetAttributes()) do
local id = folder:GetDebugId() .. name
if typeof(spot) == "Vector3" and (name:find("^Candy_") or name:find("^Chest_")) and os.clock() >= (skipPiece[id] or 0) then
local distance = (spot - root.Position).Magnitude
if distance < (gap or 6000) then
best, gap = { folder = folder, name = name, spot = spot, id = id }, distance
end
end
end
end
end
end
return best
end
local function spillStep(isOn)
local root = Glide.Body()
local piece = root and nearestPiece(root)
if not piece then
return false
end
Christmas.Status = "Picking up spilled candy"
if Glide.Go(piece.spot + Vector3.new(0, 3, 0), isOn) then
local deadline = os.clock() + 1.5
while piece.folder:GetAttribute(piece.name) ~= nil and os.clock() < deadline do
task.wait(0.05)
end
end
if piece.folder:GetAttribute(piece.name) == nil then
Christmas.Session.Pieces = (Christmas.Session.Pieces or 0) + 1
else
skipPiece[piece.id] = os.clock() + 20
end
return true
end
Christmas.Step = function(isOn)
if not Glide.Body() then
Christmas.Status = "Waiting to respawn"
room = {}
task.wait(1)
elseif room.inside then
houseStep(isOn)
elseif spillStep(isOn) then
return
elseif (_G.AutoGifts or _G.AutoPresents or _G.ChristmasAll) and heldGift() then
giftStep(heldGift(), isOn)
elseif (_G.AutoPresents or _G.ChristmasAll) and presentStep(isOn) then
return
elseif (_G.AutoKrampus or _G.ChristmasAll) and krampusStep(isOn) then
return
elseif _G.AutoGacha and gachaStep(isOn) then
return
elseif (_G.CandyFarm or _G.AutoChimneys or _G.ChristmasAll) and chimneyStep(isOn) then
return
elseif _G.CandyFarm or _G.AutoGiftBoxes or _G.ChristmasAll or _G.AutoKrampus and Christmas.NeedsItems then
boxStep(isOn)
else
Christmas.Status = "Waiting for the next deliveries"
Christmas.Idle = true
if Glide.Holding() then
Glide.Release()
end
task.wait(1)
end
end
Christmas.Busy = function()
return anyOn() and not Christmas.Idle
end
Christmas.Refresh = function()
santaStatus()
Christmas.Tree = ask(treeElf, "Status") or Christmas.Tree
Christmas.Shop()
end
Christmas.Shop = function()
local ok, candies, shops = pcall(function()
return replicated.Remotes.CommF_:InvokeServer("Candies", "Check")
end)
if ok and type(shops) == "table" then
Christmas.Candies = tonumber(candies) or 0
return candies, shops
end
end
task.spawn(function()
while task.wait(0.1) do
if anyOn() then
local ok, err = pcall(Christmas.Step, anyOn)
if not ok then
note("ERROR", err)
Christmas.Status = "Retrying"
task.wait(1)
end
if not anyOn() then
Glide.Release()
Christmas.Status = "Off"
end
end
end
end)
end
do
local Christmas = VoidRuntime.Christmas
local Glide = VoidRuntime.Glide
local GRP = t15.SeaEvent:AddLeftGroupbox("Christmas")
local function flagToggle(id, text, flag)
GRP:AddToggle(id, {
Text = text,
Default = false,
Callback = function(enabled)
_G[flag] = enabled
end
})
end
GRP:AddToggle("Candy_Farm", {
Text = "Candy Farm",
Default = false,
Callback = function(enabled)
_G.CandyFarm = enabled
end
})
flagToggle("Auto_Christmas_Event", "Auto Christmas Event", "ChristmasAll")
flagToggle("Hop_When_Gifts_Broken", "Hop When All Gifts Are Broken", "GiftHop")
flagToggle("Auto_Holiday_Gifts", "Auto Holiday Gifts In The Backpack", "AutoGifts")
flagToggle("Auto_Chimneys", "Auto Chimney Deliveries", "AutoChimneys")
flagToggle("Auto_Gift_Boxes", "Auto Gift Boxes", "AutoGiftBoxes")
flagToggle("Auto_Krampus", "Auto Krampus", "AutoKrampus")
GRP:AddToggle("Christmas_Skills", {
Text = "Use Skills In Christmas Fights",
Default = true,
Callback = function(enabled)
_G.ChristmasSkills = enabled
end
})
flagToggle("Auto_Presents", "Auto Free Presents", "AutoPresents")
GRP:AddDropdown("Present_Action", {
Text = "What To Do With The Present",
Values = { "Open It And Store The Fruit", "Store The Present" },
Default = 1,
Callback = function(value)
_G.PresentAction = value
end
})
GRP:AddToggle("Reset_When_Full", {
Text = "Reset If That Fruit's Storage Is Full",
Default = true,
Callback = function(enabled)
_G.ResetWhenFull = enabled
end
})
flagToggle("Auto_Candy_Spill", "Auto Candy Spills", "AutoCandySpill")
flagToggle("Trade_Stockings", "Trade Stockings For Deliveries", "TradeStockings")
local status = GRP:AddLabel("Status: Off")
local wallet = GRP:AddLabel("Candy: -")
local deliveries = GRP:AddLabel("Deliveries: -")
local krampus = GRP:AddLabel("Krampus: -")
local present = GRP:AddLabel("Free fruit drop: -")
local stockings = GRP:AddLabel("Stockings: -")
local ornaments = GRP:AddLabel("Ornaments: -")
local session = GRP:AddLabel("This session: -")
local gacha = GRP:AddLabel("Festive Gacha: -")
local function clock(seconds)
seconds = math.max(math.floor(seconds), 0)
if seconds >= 3600 then
return ("%dh %dm"):format(seconds // 3600, seconds % 3600 // 60)
end
return ("%dm %ds"):format(seconds // 60, seconds % 60)
end
local PRODUCTS = {
"2x EXP (15 mins.)", "Stats Refund", "Race Reroll", "200 Fragments", "500 Fragments", "Elf Hat", "Santa Hat", "Sleigh"
}
local product = PRODUCTS[1]
local autoItems, boughtTimes = { [product] = true }, {}
local function buy(name, keep)
local candies, shops = Christmas.Shop()
if not candies then
return false, "The candy shop did not answer"
end
for shopIndex, shop in ipairs(shops) do
for itemIndex, item in ipairs(shop) do
if item[1] == name then
local budget = (tonumber(candies) or 0) - (keep or 0)
if budget < item[2] then
return false, ("%s costs %d Candy, you have %s"):format(name, item[2], tostring(candies))
end
local reply = replicated.Remotes.CommF_:InvokeServer("Candies", "Buy", shopIndex, itemIndex)
if reply == 1 then
return true, "Bought " .. name
elseif reply == 3 then
return false, "You already own " .. name
end
return false, reply == 2 and "Not enough Candy" or tostring(reply)
end
end
end
return false, name .. " is not in the shop"
end
GRP:AddDropdown("Candy_Product", {
Text = "Candy Shop Item",
Values = PRODUCTS,
Default = 1,
Callback = function(value)
product = value
end
})
GRP:AddButton({
Text = "Buy With Candy",
Func = function()
local bought, message = buy(product)
lib:Notify({ Title = "Candy Shop", Description = message, Type = bought and "Success" or "Error", Duration = 5 })
end
})
GRP:AddToggle("Auto_Buy_Candy", {
Text = "Auto Buy With Candy",
Default = false,
Callback = function(enabled)
_G.AutoBuyCandy = enabled
boughtTimes = {}
end
})
GRP:AddDropdown("Auto_Candy_Items", {
Text = "Auto Buy These",
Values = PRODUCTS,
Multi = true,
Default = { [PRODUCTS[1]] = true },
Callback = function(selected)
autoItems = VoidRuntime.PickedSet(selected)
end
})
GRP:AddSlider({
Flag = "Candy_Times",
Text = "Times Per Thing (0 = no limit)",
Min = 0,
Max = 50,
Default = 0,
Rounding = 0,
Callback = function(value)
_G.CandyTimes = value
end
})
GRP:AddToggle("Candy_Exp_When_Out", {
Text = "2x EXP Only When It Ran Out",
Default = true,
Callback = function(enabled)
_G.CandyExpWhenOut = enabled
end
})
flagToggle("Auto_Gacha", "Auto Festive Gacha", "AutoGacha")
for _, slider in ipairs({
{ "Candy_To_Keep", "Candy To Keep", "CandyToKeep", 5000, 0 },
{ "Stockings_To_Keep", "Stockings To Keep When Trading", "StockingsToKeep", 50, 10 }
}) do
_G[slider[3]] = slider[5]
GRP:AddSlider({
Flag = slider[1],
Text = slider[2],
Min = 0,
Max = slider[4],
Default = slider[5],
Rounding = 0,
Callback = function(value)
_G[slider[3]] = value
end
})
end
local rolling = false
GRP:AddButton({
Text = "Roll Festive Gacha",
Func = function()
if rolling then
return
end
rolling = true
local ran, rolled, message = pcall(Christmas.RollGacha)
Glide.Release()
rolling = false
lib:Notify({ Title = "Festive Gacha", Description = tostring(ran and message or rolled), Type = ran and rolled and "Success" or "Error", Duration = 5 })
end
})
GRP:AddButton({
Text = "Sleigh To North Pole",
Func = Christmas.CallSleigh
})
for name, npc in pairs({ ["Go To Santa"] = "Santa Claus", ["Go To Tree Elf"] = "Tree Elf" }) do
GRP:AddButton({
Text = name,
Func = function()
VoidRuntime.Nav.Goto(CFrame.new(Christmas.Spot(npc) + Vector3.new(0, 2, 0)), function()
return VoidRuntime.Active
end, 240)
end
})
end
spawn(function()
while task.wait(1) do
pcall(function()
status:SetText("Status: " .. Christmas.Status)
local now = workspace:GetServerTimeNow()
local santa = Christmas.Santa
local loot, start = Christmas.Loot()
for name, label in pairs({ Candy = wallet, Stockings = stockings, Ornaments = ornaments }) do
if loot[name] then
label:SetText(("%s: %d (%+d this session)"):format(name, loot[name], loot[name] - start[name]))
end
end
local done = Christmas.Session
session:SetText(("This session: %d boxes, %d deliveries, %d Krampus wins, %d rolls"):format(done.Boxes, done.Deliveries, done.Wins, done.Rolls))
if type(santa) == "table" then
deliveries:SetText(("Deliveries: %d left, new ones in %s"):format(santa.Left or 0, clock((santa.Reset or now) - now)))
end
local tree = Christmas.Tree
if type(tree) == "table" and type(tree.Items) == "table" then
local parts = {}
for _, item in ipairs(tree.Items) do
parts[#parts + 1] = ("%s %d/%d"):format(tostring(item.Item):gsub("^Christmas ", "") .. "s", item.Have or 0, item.Need or 0)
end
krampus:SetText("Krampus: " .. table.concat(parts, ", "))
end
local at = workspace:GetAttribute("ChristmasPresentsAt")
gacha:SetText("Festive Gacha: " .. (_G.AutoGacha and (Christmas.GachaNote or "busy with something else first") or "off"))
present:SetText("Free fruit drop: " .. (type(at) == "number" and at > now and "in " .. clock(at - now) or "-"))
end)
end
end)
spawn(function()
while task.wait(1) do
if Christmas.Busy() or not Christmas.Candies then
pcall(Christmas.Refresh)
if _G.AutoBuyCandy then
for _, name in ipairs(PRODUCTS) do
local boost = name:find("2x EXP", 1, true) and _G.CandyExpWhenOut ~= false and (tonumber(plr:GetAttribute("ExpBoost")) or 0) > 0
local limit = _G.CandyTimes or 0
if autoItems[name] and not boost and (limit == 0 or (boughtTimes[name] or 0) < limit) then
local ok, bought = pcall(buy, name, _G.CandyToKeep)
if ok and bought then
boughtTimes[name] = (boughtTimes[name] or 0) + 1
end
task.wait(0.5)
end
end
end
task.wait(20)
end
end
end)
end
do
local Glide = VoidRuntime.Glide
local Tags = game:GetService("CollectionService")
local Net = replicated.Modules.Net
local CommF = replicated.Remotes.CommF_
local function on(flag)
return _G[flag] == true and VoidRuntime.Active ~= false
end
local function busy()
local Sail = VoidRuntime.Sail
return Sail.Fighting or Sail.AtDungeon or Sail.Paused
end
local function toggle(grp, flag, text, key, default)
_G[key] = default or false
grp:AddToggle(flag, {
Text = text,
Default = default or false,
Callback = function(enabled)
_G[key] = enabled
end
})
end
local function slider(grp, flag, text, key, low, high, default)
_G[key] = default
grp:AddSlider({
Flag = flag,
Text = text,
Min = low,
Max = high,
Default = default,
Rounding = 0,
Callback = function(value)
_G[key] = value
end
})
end
local function goNear(position, isOn, range)
local root = Glide.Body()
if not root then
return false
elseif (root.Position - position).Magnitude <= range then
return true
end
if (root.Position - position).Magnitude > 400 then
VoidRuntime.Nav.Goto(CFrame.new(position), isOn, 240)
end
return isOn() and Glide.Fly(position, isOn, 20)
end
local Relics = { Status = "Off" }
VoidRuntime.Relics = Relics
do
local GRP = t15.Misc:AddLeftGroupbox("Relics")
local RARITIES = { "Common", "Uncommon", "Rare", "Legendary", "Mythical" }
local WEAPONS = { Melee = "Melee", Sword = "Sword", Gun = "Gun", ["Blox Fruit"] = "Fruit" }
local interact = replicated.Remotes:FindFirstChild("AccessoryInteract")
local triedChest = setmetatable({}, { __mode = "k" })
local wear, setName = "Best For Weapon", "Any"
local salvageTypes = { Common = true, Uncommon = true }
local lib_ = replicated.Modules:FindFirstChild("Relics") and require(replicated.Modules.Relics)
function Relics.All()
local accessories = require(replicated.Util.PlayerAccessories)
local levels = accessories.getLevels()
local list = {}
for uid, item in pairs(accessories.getItems()) do
local base = lib_ and lib_.get(item.Name)
if base then
local level = lib_.levelOf({ Name = item.Name, Level = levels[uid] })
table.insert(list, { uid = uid, name = item.Name, base = base, item = item, level = level, roll = lib_.roll(item.Name, uid, level), worn = item.Equipped == true })
end
end
return list
end
local function worth(relic, kind)
local total = 0
local stats = type(relic.roll) == "table" and relic.roll.Stats or {}
for key, value in pairs(stats) do
if type(value) == "number" then
if key:find(kind, 1, true) == 1 then
total = total + value * 3
elseif key:find("Resist", 1, true) or key == "Defense" then
total = total + value * 0.5
elseif not (key:find("^Melee") or key:find("^Sword") or key:find("^Gun") or key:find("^Fruit")) then
total = total + value
end
end
end
return total
end
local function setOf(relic)
return tostring(relic.base.Set)
end
local function gradeOf(relic)
return tostring(relic.base.Rarity)
end
Relics.Worth = worth
function Relics.NearestChest(range)
local root = Glide.Body()
local best, bestDistance
for _, chest in ipairs(root and Tags:GetTagged("RelicChest") or {}) do
local owner = chest:GetAttribute("RelicChestOwner")
if chest:IsDescendantOf(workspace) and chest:GetAttribute("RelicChestId") and (triedChest[chest] or 0) < 3 and (owner == nil or owner == plr.UserId) then
local distance = (chest:GetPivot().Position - root.Position).Magnitude
if distance < (bestDistance or range) then
best, bestDistance = chest, distance
end
end
end
return best
end
function Relics.TakeChest(chest, isOn)
local remote = Net:FindFirstChild("RF/RelicLoot")
triedChest[chest] = (triedChest[chest] or 0) + 1
if not remote or not Glide.Fly(chest:GetPivot().Position + Vector3.new(0, 4, 0), isOn, 15) then
return false
end
local id = chest:GetAttribute("RelicChestId")
local opened = remote:InvokeServer({ Action = "Open", Chest = id })
task.wait(1.1)
local taken = remote:InvokeServer({ Action = "TakeAll", Chest = id })
Relics.LastChest = { opened = opened, taken = taken }
triedChest[chest] = 9
Relics.Status = "Opened a relic chest"
return true
end
local function equipBest()
local kind = WEAPONS[_G.ChooseWP] or "Melee"
local list = Relics.All()
local slots = lib_ and lib_.SLOTS or 4
local names, best = {}, {}
table.sort(list, function(a, b)
local inA, inB = wear == "A Set" and setOf(a) == setName, wear == "A Set" and setOf(b) == setName
if inA ~= inB then
return inA
end
return worth(a, kind) > worth(b, kind)
end)
for _, relic in ipairs(list) do
if #best < slots and not names[relic.name] then
names[relic.name] = true
table.insert(best, relic)
end
end
local want = {}
for _, relic in ipairs(best) do
want[relic.uid] = true
end
for _, relic in ipairs(list) do
if relic.worn and not want[relic.uid] then
CommF:InvokeServer("StoreItem", relic.uid)
task.wait(0.6)
end
end
for _, relic in ipairs(best) do
if not relic.worn then
CommF:InvokeServer("LoadItem", relic.uid)
Relics.Status = "Put on " .. relic.name
task.wait(0.6)
end
end
end
local function polish()
local dust = 0
for _, item in ipairs(VoidRuntime.Inventory()) do
if item.Name == "Simulation Data" or item.Name == "Relic Dust" then
dust = tonumber(item.Count) or 0
end
end
for _, relic in ipairs(Relics.All()) do
if relic.worn and relic.level < (lib_.POLISH_MAX_LEVEL or 50) and dust - (_G.RelicDustKeep or 0) >= 10 then
local step = math.min(dust - (_G.RelicDustKeep or 0), 100)
interact:InvokeServer("h", relic.uid, step)
Relics.Status = ("Polished %s with %d dust"):format(relic.name, step)
task.wait(0.8)
return
end
end
end
local function salvage()
local uids = {}
local isLocked = require(replicated.React.Components.Inventory.RelicSalvage).isLocked
for _, relic in ipairs(Relics.All()) do
if not relic.worn and salvageTypes[gradeOf(relic)] and gradeOf(relic) ~= "Mythical" and not isLocked(relic.uid, relic.item) and #uids < 20 then
table.insert(uids, relic.uid)
end
end
if #uids > 0 then
interact:InvokeServer("b", uids)
Relics.Status = ("Turned %d relics into dust"):format(#uids)
end
end
toggle(GRP, "Auto_Relic_Chest", "Auto Relic Chests", "RelicChests")
toggle(GRP, "Auto_Relic_Equip", "Auto Equip Best Relics", "RelicEquip")
GRP:AddDropdown("Relic_Wear", {
Text = "Wear",
Values = { "Best For Weapon", "A Set" },
Default = 1,
Callback = function(value)
wear = value
end
})
GRP:AddDropdown("Relic_Set", {
Text = "Set",
Values = { "Ninja", "Earthbound", "Martial Artist", "Evil Eye", "Dragon", "Full Power", "Hunter", "Excitement", "Combo Breaker", "Honorbound", "Prismatic Genes", "Shark" },
Default = 1,
Callback = function(value)
setName = value
end
})
toggle(GRP, "Auto_Relic_Polish", "Auto Polish Worn Relics", "RelicPolish")
slider(GRP, "Relic_Dust_Keep", "Relic Dust To Keep", "RelicDustKeep", 0, 5000, 0)
toggle(GRP, "Auto_Relic_Salvage", "Auto Salvage", "RelicSalvage")
GRP:AddDropdown("Relic_Salvage_Rarity", {
Text = "Salvage These Rarities",
Values = { "Common", "Uncommon", "Rare", "Legendary" },
Multi = true,
Default = { Common = true, Uncommon = true },
Callback = function(selected)
salvageTypes = VoidRuntime.PickedSet(selected)
end
})
local owned = GRP:AddLabel("Relics: -")
local status = GRP:AddLabel("Relic status: Off")
task.spawn(function()
while task.wait(5) do
pcall(function()
local list = Relics.All()
local worn = 0
for _, relic in ipairs(list) do
worn = worn + (relic.worn and 1 or 0)
end
owned:SetText(("Relics: %d owned, %d worn"):format(#list, worn))
end)
for _, job in ipairs({ { "RelicEquip", equipBest }, { "RelicPolish", polish }, { "RelicSalvage", salvage } }) do
if on(job[1]) then
local ok, err = pcall(job[2])
if not ok then
VoidRuntime.LastError = "Relics: " .. tostring(err)
end
end
end
if on("RelicChests") and not busy() then
local chest = Relics.NearestChest(600)
if chest then
pcall(Relics.TakeChest, chest, function()
return on("RelicChests")
end)
Glide.Release()
end
end
status:SetText("Relic status: " .. Relics.Status)
end
end)
end
local Tree = { Status = "Off" }
VoidRuntime.SkillTree = Tree
do
local GRP = t15.Misc:AddLeftGroupbox("Fruit Skill Tree")
local EXPERT = Vector3.new(-12646, 375, -7551) -- Third Sea, the tree only answers next to the Awakenings Expert
local FORMS = { ["Dragon-Dragon"] = "NorthDragon", ["Venom-Venom"] = "Crawler" }
local progression
local keys = { TAP = true, Z = true, X = true, C = true, V = true, F = true }
local cached, nextVisit = nil, 0
local function module()
progression = progression or require(replicated.Modules.AbilityProgression)
return progression
end
local function held()
return tostring(plr.Data.DevilFruit.Value)
end
function Tree.Shards(fruit)
local short = fruit:match("^[^%-]+") or fruit
local have = {}
for _, value in ipairs(plr.Data.FruitShards:GetChildren()) do
local colour, name = value.Name:match("^(.-):(.+)$")
if name == short then
have[colour] = value.Value
end
end
return have
end
local function lacking(level, fruit)
local have = Tree.Shards(fruit)
local short = fruit:match("^[^%-]+")
local missing = {}
for colour, need in pairs(level.Requires and level.Requires.Shards or {}) do
local own = have[colour] or colour == short and have.Prismatic or 0
if own < need then
table.insert(missing, ("%d more %s"):format(need - own, colour == short and "Prismatic" or colour))
end
end
table.sort(missing)
return missing
end
local function readView(fruit)
for _, view in pairs(module().fruits().Views or {}) do
if view.Tool == fruit then
return view
end
end
end
local function session(isOn, job)
if not World3 then
Tree.Status = "The Awakenings Expert spot is only known in the Third Sea"
return
end
if not goNear(EXPERT, isOn, 12) then
return
end
local stay = true
task.spawn(function()
while stay do
Glide.Fly(EXPERT, function()
return stay
end, 1)
task.wait()
end
end)
local deadline = os.clock() + 12
local opened
repeat
opened = module().open("Awakenings Expert")
task.wait(1.2)
until opened.Type == "View" or os.clock() > deadline
deadline = os.clock() + 8
local fruit, view = held(), nil
repeat
view = readView(fruit)
task.wait(1.2)
until view or os.clock() > deadline
if view then
pcall(job, view, fruit)
cached = { fruit = fruit, view = readView(fruit) or view }
else
Tree.Status = fruit .. " has no skill tree, or the Expert did not answer"
end
pcall(module().close)
stay = false
Glide.Release()
VoidRuntime.Nav.Release()
end
Tree.Session = session
local function nodes(view)
local all, list = {}, {}
for _, slot in ipairs(view.Slots) do
for _, variant in ipairs(slot.Variants) do
for _, level in ipairs(variant.Levels) do
local node = { key = slot.Key, level = level }
all[level.Id] = node
table.insert(list, node)
end
end
end
return all, list
end
local function stepTo(all, id, seen)
local node = all[id]
seen = seen or {}
if not node or node.level.Reached or seen[id] then
return nil
end
seen[id] = true
local earlier = node.level.Requires and node.level.Requires.EarlierIds or {}
for _, name in ipairs(earlier) do
if all[name] and all[name].level.Reached then
return node
end
end
return #earlier > 0 and stepTo(all, earlier[1], seen) or node
end
Tree.StepTo = stepTo
local function form()
return on("UnlockNorthDragon") and "Dragon-Dragon" or on("UnlockVenomCrawler") and "Venom-Venom" or nil
end
local function wanted(view, fruit)
local all, list = nodes(view)
if form() == fruit then
local step = stepTo(all, FORMS[fruit])
return step and { step } or {}
end
local todo = {}
for _, node in ipairs(list) do
if keys[node.key] and not node.level.Reached then
local step = stepTo(all, node.level.Id)
if step and not table.find(todo, step) and keys[step.key] then
table.insert(todo, step)
end
end
end
return todo
end
local function eat(fruit)
for _, item in ipairs(VoidRuntime.StoredFruits()) do
if item.Name == fruit then
Tree.Status = "Eating the " .. fruit:match("^[^%-]+") .. " fruit"
CommF:InvokeServer("LoadFruit", fruit)
task.wait(1.5)
for _, holder in ipairs({ plr.Character, plr.Backpack }) do
for _, tool in ipairs(holder:GetChildren()) do
local remote = tool:IsA("Tool") and tool:FindFirstChild("EatRemote", true)
if remote then
local _, humanoid = Glide.Body()
humanoid:EquipTool(tool)
task.wait(0.5)
remote:InvokeServer()
task.wait(3)
return held() == fruit
end
end
end
end
end
Tree.Status = "No " .. fruit:match("^[^%-]+") .. " fruit in the storage, eat one first"
return false
end
local function step()
local goal = form()
local fruit = held()
Tree.WantLairs = false
if goal and fruit ~= goal and not eat(goal) then
return
end
fruit = held()
local isOn = function()
return (on("SkillTree") or form() ~= nil) and not busy()
end
if not cached or cached.fruit ~= fruit then
Tree.Status = "Reading the skill tree at the Awakenings Expert"
session(isOn, function() end)
return
end
local todo = wanted(cached.view, fruit)
if #todo == 0 then
if goal and _G.SkillTree ~= true then
Tree.Status = (goal == "Dragon-Dragon" and "North Dragon" or "Venom Crawler") .. " is unlocked"
elseif _G.TreeReset then
Tree.Status = "Every picked skill is upgraded"
else
Tree.Status = "Every picked skill is upgraded"
end
return
end
local mastery = tonumber(cached.view.Mastery) or 0
local ready, short = nil, nil
for _, node in ipairs(todo) do
local missing = lacking(node.level, fruit)
local need = node.level.Requires and node.level.Requires.Mastery or 0
if mastery < need then
table.insert(missing, 1, ("mastery %d (now %d)"):format(need, mastery))
end
if #missing == 0 then
ready = node
break
elseif not short then
short = { node = node, missing = missing, mastery = mastery < need }
end
end
if not ready then
Tree.Status = ("%s needs %s"):format(short.node.level.DisplayName, table.concat(short.missing, ", "))
Tree.WantLairs = goal ~= nil and _G.TreeFarmLairs ~= false
return
end
if os.clock() < nextVisit then
return
end
nextVisit = os.clock() + 30
Tree.Status = "Buying " .. ready.level.DisplayName
session(isOn, function(view, name)
local node = nodes(view)[ready.level.Id]
if node and node.level.Unlockable and name == fruit then
local fragments = plr.Data.Fragments.Value
if fragments < (_G.TreeKeepFragments or 0) then
Tree.Status = "Keeping the last Fragments"
return
end
local answer = module().unlockLevel(node.level.Id)
task.wait(1.5)
if answer.Success then
Tree.Status = "Bought " .. ready.level.DisplayName
module().equipLevel(node.level.Id, true)
task.wait(1.5)
else
Tree.Status = ready.level.DisplayName .. " was refused: " .. tostring(answer.Error)
end
else
Tree.Status = ready.level.DisplayName .. " cannot be bought yet"
end
end)
end
toggle(GRP, "Auto_Skill_Tree", "Auto Skill Tree", "SkillTree")
GRP:AddDropdown("Tree_Skills", {
Text = "Skills To Upgrade",
Values = { "TAP", "Z", "X", "C", "V", "F" },
Multi = true,
Default = { TAP = true, Z = true, X = true, C = true, V = true, F = true },
Callback = function(selected)
keys = VoidRuntime.PickedSet(selected)
end
})
slider(GRP, "Tree_Keep_Fragments", "Keep Fragments", "TreeKeepFragments", 0, 50000, 0)
toggle(GRP, "Unlock_North_Dragon", "Auto Unlock North Dragon", "UnlockNorthDragon")
toggle(GRP, "Unlock_Venom_Crawler", "Auto Unlock Venom Crawler", "UnlockVenomCrawler")
toggle(GRP, "Tree_Farm_Lairs", "Do Lairs For Missing Shards", "TreeFarmLairs", true)
local status = GRP:AddLabel("Skill tree: Off")
local bag = GRP:AddLabel("Shards: -")
task.spawn(function()
while task.wait(3) do
local ok, err = true, nil
if on("SkillTree") or form() then
if not busy() then
ok, err = pcall(step)
end
else
Tree.Status, Tree.WantLairs = "Off", false
end
if not ok then
Tree.Status = "Retrying"
VoidRuntime.LastError = "Skill tree: " .. tostring(err)
end
status:SetText("Skill tree: " .. Tree.Status)
pcall(function()
local parts = {}
for colour, amount in pairs(Tree.Shards(held())) do
table.insert(parts, amount .. " " .. colour)
end
table.sort(parts)
bag:SetText("Shards: " .. (#parts > 0 and table.concat(parts, ", ") or "none for this fruit"))
end)
end
end)
end
local Chef = { Status = "Off" }
VoidRuntime.Chef = Chef
do
local GRP = t15.Misc:AddLeftGroupbox("Chef")
local TRAINER = Vector3.new(-16409, 88, 1645) -- Tiki Outpost
local MEALS = { "Kebab", "SpicyKebabs", "CoconutCandy", "HoneyCandy", "FlankSteak", "CoconutIceCream", "Cheeseburger" }
local meal = "Kebab"
local lastCook, lastEat, lastPoint = 0, 0, 0
local controller
local function subclass()
controller = controller or require(replicated.Controllers.SubclassController)
return controller
end
local function data()
return subclass():GetSubclassData()
end
local function act(action, value)
return Net["RF/SubclassAction"]:InvokeServer(action, value)
end
function Chef.Owned()
local record = data()
return record ~= nil and record.Subclasses ~= nil and record.Subclasses.Chef ~= nil, record
end
local function getClass()
local owned, record = Chef.Owned()
if owned then
if record.Equipped ~= "Chef" then
subclass():Equip("Chef")
task.wait(1)
end
Chef.Status = "You are a Chef"
return
end
local isOn = function()
return on("ChefClass") and not busy()
end
if os.clock() < (Chef.NextVisit or 0) then
return
end
Chef.Status = "Going to the Chef Trainer"
if not goNear(TRAINER, isOn, 8) then
return
end
local answer, count = subclass():VisitTeacher("Chef")
Chef.NextVisit = os.clock() + 60
if not answer then
Chef.NextVisit = os.clock() + 3
Chef.Status = "Asking the trainer again"
return
end
if answer == "Locked" then
Chef.Status = "The trainer wants another subclass first (Shipwright)"
elseif answer == "Offer" then
subclass():AcceptQuest("Chef")
Chef.Status = "Quest taken: beat 3 Sea Beasts"
elseif answer == "Hunting" then
Chef.Status = ("Quest: %s of 3 Sea Beasts, switch on Sea Beast and Auto Sail"):format(tostring(count or 0))
elseif answer == "Rewarded" or answer == "Open" then
if (record and record.Fragments or 0) >= 3000 then
Chef.LastUnlock = { subclass():Unlock("Chef") }
task.wait(1.5)
subclass():Equip("Chef")
Chef.Status = "Bought the Chef class"
else
Chef.Status = "3,000 Fragments are needed for the class"
end
else
Chef.Status = "The trainer said: " .. tostring(answer)
end
Glide.Release()
VoidRuntime.Nav.Release()
end
local function upgrade()
local owned, record = Chef.Owned()
if not owned or record.Equipped ~= "Chef" or os.clock() - lastPoint < 5 then
return
end
lastPoint = os.clock()
local progress = require(replicated.Modules.Data.Subclasses.Progress)
local definition = require(replicated.Definitions.Subclass)
local chef = definition.getSubclass("Chef")
for _, branch in pairs(definition.getBranches(chef)) do
if progress.canSpend(chef, record.Subclasses.Chef, branch, record.Fragments, record.Valor) == "Ok" then
local address = definition.getAddress(branch)
Chef.LastPoint = { subclass():SpendPoint(address) }
Chef.Status = "Upgraded " .. tostring(address)
return
end
end
end
local function pantry()
local ok, stock = pcall(function()
return Net["RF/ChefPantry"]:InvokeServer()
end)
return ok and type(stock) == "table" and stock or {}
end
local function nearCampfire(root)
for _, fire in ipairs(Tags:GetTagged("CaveCampfire")) do
if fire:IsDescendantOf(workspace) and (fire:GetPivot().Position - root.Position).Magnitude < 40 then
return true
end
end
return false
end
local function slice(character)
local cooking = require(replicated.Modules.Data.Subclasses.Cooking)
local chart = require(replicated.Modules.Data.Subclasses.CookChart)
local recipes = require(replicated.Modules.Data.Subclasses.Recipes)
local key, start, seed = cooking.read(character)
local recipe = key and recipes.get(key)
if not recipe then
return false
end
local build = chart.build(seed, recipe.Time, recipe.Flood)
local done, stroke = {}, 0
local ends = os.clock() + (recipe.Time or 30) + 5
while on("ChefCook") and os.clock() < ends and character:GetAttribute("ChefCooking") do
local elapsed = workspace:GetServerTimeNow() - start
local hits = {}
for _, note in ipairs(build.Notes) do
if not done[note.Index] and not note.Trap and not note.Bomb and #hits < 6 and chart.inAir(note, elapsed) then
done[note.Index] = true
if #hits % 3 == 0 then
stroke = stroke + 1
end
table.insert(hits, { Index = note.Index, At = elapsed, Stroke = stroke, Angle = math.random(20, 60) })
end
end
if #hits > 0 then
Chef.LastHits = act("Hits", hits)
end
task.wait(0.3)
end
Chef.Meals = (Chef.Meals or 0) + 1
return true
end
local function eatMeal(close)
local character = plr.Character
local root = Glide.Body()
local now = workspace:GetServerTimeNow()
if not root or not on("ChefEat") or os.clock() - lastEat < 3 then
return
end
local ends = tonumber(plr:GetAttribute("ChefMealEnds")) or 0
if plr:GetAttribute("ChefMeal") == meal and ends - now > 30 then
return
end
local platter = require(replicated.Modules.Data.Subclasses.Platter)
local folder = replicated:FindFirstChild("ChefPlatters")
for _, holder in ipairs(folder and folder:GetChildren() or {}) do
local plate = platter.read(holder)
if plate and plate.left > 0 and not plate.eaten[plr.UserId] then
local spot = plate.boat and plate.boat:GetPivot() * plate.spot or plate.spot
if close and (spot.Position - root.Position).Magnitude < 80 then
Glide.Fly(spot.Position + Vector3.new(0, 5, 0), function()
return on("ChefEat")
end, 8)
Glide.Release()
root = Glide.Body() or root
end
if (spot.Position - root.Position).Magnitude < 14 then
lastEat = os.clock()
Chef.LastEat = Net["RF/ChefPlatter"]:InvokeServer(plate.id)
Chef.Status = "Ate a " .. plate.recipe.Name
return
end
end
end
end
local function cook()
local root = Glide.Body()
local character = plr.Character
if not root or character:GetAttribute("ChefCooking") then
if root then
Chef.Status = "Slicing for the " .. meal
slice(character)
end
return
end
if os.clock() - lastCook < 8 then
return
end
if on("ChefEat") and plr:GetAttribute("ChefMeal") == meal and (tonumber(plr:GetAttribute("ChefMealEnds")) or 0) - workspace:GetServerTimeNow() > 60 then
Chef.Status = "The " .. meal .. " still works"
return
end
local owned, record = Chef.Owned()
if not owned or record.Equipped ~= "Chef" then
Chef.Status = "Cooking needs the Chef class"
return
end
local recipes = require(replicated.Modules.Data.Subclasses.Recipes)
local missing = recipes.unpaid(pantry(), recipes.get(meal))
if #missing > 0 then
local parts = {}
for _, item in ipairs(missing) do
table.insert(parts, recipes.price(item))
end
Chef.Status = "Missing for the " .. meal .. ": " .. table.concat(parts, ", ")
Chef.WantMeat = Chef.Status:find("Meat") ~= nil
return
end
Chef.WantMeat = false
lastCook = os.clock()
local Sail = VoidRuntime.Sail
local seat = VoidRuntime.Helm.Seat(CheckBoat())
local _, humanoid = Glide.Body()
if nearCampfire(root) then
seat = nil
elseif not seat or (seat.Position - root.Position).Magnitude > 1500 or Sail.Fighting or Sail.AtDungeon then
Chef.Status = "Cooking works on your boat or at a Lair campfire"
return
end
local wasVisiting = Sail.Visiting
Sail.Visiting = true
local ok, err = pcall(function()
if seat then
humanoid.Sit = false
task.wait(0.5)
local filter = RaycastParams.new()
filter.FilterType = Enum.RaycastFilterType.Include
filter.FilterDescendantsInstances = { CheckBoat() }
local deck
for _, offset in ipairs({ 6, -6, 14, -14 }) do
deck = deck or workspace:Raycast((seat.CFrame * CFrame.new(0, 12, offset)).Position, Vector3.new(0, -40, 0), filter)
end
if not deck then
Chef.Status = "No free spot on the deck"
return
end
Glide.Fly(deck.Position + Vector3.new(0, 3.2, 0), function()
return on("ChefCook")
end, 20)
Glide.Release()
task.wait(1)
end
local cooking, reason = act("Cook", meal)
if cooking then
Chef.Status = "Cooking a " .. meal
local deadline = os.clock() + 5
repeat
task.wait(0.1)
until character:GetAttribute("ChefCookServe") or os.clock() > deadline
slice(character)
task.wait(1.5)
eatMeal(true)
task.wait(3.5)
else
Chef.Status = tostring(reason or "The game refused to cook")
end
end)
Sail.Visiting = wasVisiting
if not ok then
error(err, 0)
end
end
toggle(GRP, "Chef_Class", "Auto Get Chef Class", "ChefClass")
toggle(GRP, "Chef_Skills", "Auto Upgrade Chef Skills", "ChefSkills")
toggle(GRP, "Chef_Cook", "Auto Cook", "ChefCook")
GRP:AddDropdown("Chef_Meal", {
Text = "Meal",
Values = MEALS,
Default = 1,
Callback = function(value)
meal = value
end
})
toggle(GRP, "Chef_Eat", "Auto Eat Meals", "ChefEat")
toggle(GRP, "Chef_Meat", "Sail For Mystery Meat", "ChefMeat")
local status = GRP:AddLabel("Chef: Off")
local stock = GRP:AddLabel("Pantry: -")
local checked = 0
task.spawn(function()
while task.wait(1) do
for _, job in ipairs({ { "ChefClass", getClass }, { "ChefSkills", upgrade }, { "ChefEat", function() eatMeal() end }, { "ChefCook", cook } }) do
if on(job[1]) and (job[1] ~= "ChefClass" or not busy()) then
local ok, err = pcall(job[2])
if not ok then
VoidRuntime.LastError = "Chef: " .. tostring(err)
Chef.Status = "Retrying"
end
end
end
if not (on("ChefClass") or on("ChefSkills") or on("ChefEat") or on("ChefCook")) then
Chef.Status = "Off"
elseif os.clock() - checked > 20 then
checked = os.clock()
local parts = {}
for name, amount in pairs(pantry()) do
if type(amount) == "number" and amount > 0 then
table.insert(parts, amount .. " " .. tostring(name))
end
end
table.sort(parts)
stock:SetText("Pantry: " .. (#parts > 0 and table.concat(parts, ", ") or "empty"))
end
status:SetText("Chef: " .. Chef.Status)
end
end)
end
end
GRP_Esp_Esp = t15.Esp:AddLeftGroupbox("Esp")
local LocalPlayer = game:GetService("Players").LocalPlayer
local ReplicatedStorage2 = game:GetService("ReplicatedStorage")
do
local CollectionService = game:GetService("CollectionService")
local STUDS_PER_METER = 3 -- same scale the game shows distances in
local REFRESH = 0.3
local function basePart(instance)
return instance:IsA("BasePart") and instance or instance:IsA("Model") and (instance.PrimaryPart or instance:FindFirstChildWhichIsA("BasePart", true))
end
local function locations(add, names)
for _, location in ipairs(workspace._WorldOrigin.Locations:GetChildren()) do
if location.Name ~= "Sea" and (not names or names[location.Name]) then
add(location, location, location.Name)
end
end
end
local function npc(add, name)
for _, holder in ipairs({ workspace:FindFirstChild("NPCs"), ReplicatedStorage2:FindFirstChild("NPCs") }) do
local model = holder and holder:FindFirstChild(name)
local root = model and model:FindFirstChild("HumanoidRootPart")
if root then
add(name, root.Position, name)
return
end
end
end
local KINDS = {
{ "Esp_Player", "Esp Player", Color3.fromRGB(255, 90, 90), function(add)
for _, player in ipairs(Players:GetPlayers()) do
local character = player ~= LocalPlayer and player.Character
local head = character and character:FindFirstChild("Head")
local humanoid = character and character:FindFirstChildOfClass("Humanoid")
if head and humanoid and humanoid.Health > 0 then
local color = player.Team == LocalPlayer.Team and Color3.fromRGB(90, 160, 255) or nil
local health = math.floor(humanoid.Health / math.max(humanoid.MaxHealth, 1) * 100 + 0.5)
add(player, head, player.Name .. "  " .. health .. "%", color, "rbxthumb://type=AvatarHeadShot&id=" .. player.UserId .. "&w=48&h=48")
end
end
end },
{ "Esp_Fruit", "Esp Fruit", Color3.fromRGB(255, 255, 255), function(add)
for _, child in ipairs(workspace:GetChildren()) do
local handle = child.Name:find("Fruit") and child:FindFirstChild("Handle")
if handle then
add(child, handle, child.Name)
end
end
end },
{ "Esp_Chest", "Esp Chest", Color3.fromRGB(255, 215, 80), function(add)
for _, chest in ipairs(CollectionService:GetTagged("_ChestTagged")) do
local part = chest:IsDescendantOf(workspace) and not chest:GetAttribute("IsDisabled") and basePart(chest)
if part then
add(chest, part, chest.Name)
end
end
end },
{ "Esp_Berry", "Esp Berry", Color3.fromRGB(200, 120, 255), function(add)
for _, bush in ipairs(CollectionService:GetTagged("BerryBush")) do
local names = {}
for _, berry in pairs(bush:GetAttributes()) do
if type(berry) == "string" and berry ~= "" then
table.insert(names, berry)
end
end
if #names > 0 and bush.Parent and bush:IsDescendantOf(workspace) then
add(bush, bush.Parent:GetPivot().Position, table.concat(names, ", "))
end
end
end },
{ "Esp_Flower", "Esp Flower", Color3.fromRGB(255, 130, 130), function(add)
for _, name in ipairs({ "Flower1", "Flower2" }) do
local flower = workspace:FindFirstChild(name)
local part = flower and basePart(flower)
if part then
add(flower, part, name == "Flower1" and "Blue Flower" or "Red Flower", name == "Flower1" and Color3.fromRGB(90, 140, 255) or nil)
end
end
end },
{ "Esp_Island", "Esp Island", Color3.fromRGB(98, 252, 252), locations },
{ "Esp_SeaEvent_Island", "Esp Sea Event Island", Color3.fromRGB(80, 245, 245), function(add)
locations(add, { ["Mirage Island"] = true, ["Prehistoric Island"] = true, ["Kitsune Island"] = true, ["Frozen Dimension"] = true })
end },
{ "Esp_Gear", "Esp Gear", Color3.fromRGB(80, 245, 245), function(add)
local island = workspace.Map:FindFirstChild("MysticIsland")
for _, descendant in ipairs(island and island:GetDescendants() or {}) do
if descendant.Name == "Part" and descendant:IsA("BasePart") and descendant.Material == Enum.Material.Neon then
add(descendant, descendant, "Gear")
end
end
end },
{ "Esp_Legendary_Sword", "Esp Legendary Sword", Color3.fromRGB(255, 170, 60), function(add)
npc(add, "Legendary Sword Dealer")
end },
{ "Esp_Haki_Color", "Esp Haki Color", Color3.fromRGB(255, 120, 220), function(add)
npc(add, "Barista Cousin")
end },
{ "Esp_Advanced_Dealer", "Esp Advanced Dealer", Color3.fromRGB(140, 255, 140), function(add)
npc(add, "Advanced Fruit Dealer")
end }
}
local gui = Instance.new("Folder")
gui.Name = "VantaHubEsp"
gui.Parent = gethui and gethui() or game:GetService("CoreGui")
VoidRuntime.EspFolder = gui
local function createTag()
local billboard = Instance.new("BillboardGui")
billboard.Size = UDim2.fromOffset(180, 34)
billboard.StudsOffset = Vector3.new(0, 2.5, 0)
billboard.AlwaysOnTop = true
local icon = Instance.new("ImageLabel")
icon.AnchorPoint = Vector2.new(0.5, 0)
icon.Position = UDim2.fromScale(0.5, 0)
icon.BorderSizePixel = 0
icon.Parent = billboard
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(1, 0)
corner.Parent = icon
local label = Instance.new("TextLabel")
label.AnchorPoint = Vector2.new(0.5, 1)
label.Position = UDim2.fromScale(0.5, 1)
label.Size = UDim2.new(1, 0, 0, 14)
label.BackgroundTransparency = 1
label.Font = Enum.Font.GothamBold
label.TextSize = 11
label.TextStrokeTransparency = 0.4
label.Parent = billboard
billboard.Parent = gui
return { billboard = billboard, icon = icon, label = label }
end
local function updateTag(tag, target, text, color, image)
if typeof(target) == "Vector3" then
if not tag.anchor then
tag.anchor = Instance.new("Attachment")
tag.anchor.Name = "VantaHubEspAnchor"
tag.anchor.Parent = workspace.Terrain
end
tag.anchor.WorldPosition = target
tag.billboard.Adornee = tag.anchor
else
tag.billboard.Adornee = target
end
local position = typeof(target) == "Vector3" and target or target.Position
local size = image and 20 or 8
tag.icon.Image = image or ""
tag.icon.Size = UDim2.fromOffset(size, size)
tag.icon.BackgroundColor3 = color
tag.icon.BackgroundTransparency = image and 0.6 or 0
tag.label.TextColor3 = color
tag.label.Text = text .. "  " .. math.floor(plr:DistanceFromCharacter(position) / STUDS_PER_METER) .. " M"
tag.billboard.Size = UDim2.fromOffset(220, size + 16)
end
local function removeTag(tags, key)
tags[key].billboard:Destroy()
if tags[key].anchor then
tags[key].anchor:Destroy()
end
tags[key] = nil
end
for _, kind in ipairs(KINDS) do
local flag, text, color, find = table.unpack(kind)
local running = 0
GRP_Esp_Esp:AddToggle(flag, {
Text = text,
Default = false,
Callback = function(enabled)
running += 1
if not enabled then
return
end
local run = running
task.spawn(function()
local tags = {}
while running == run and VoidRuntime.Active do
local seen = {}
pcall(find, function(key, target, name, ownColor, image)
seen[key] = true
tags[key] = tags[key] or createTag()
updateTag(tags[key], target, name, ownColor or color, image)
end)
for key in pairs(tags) do
if not seen[key] then
removeTag(tags, key)
end
end
task.wait(REFRESH)
end
for key in pairs(tags) do
removeTag(tags, key)
end
end)
end
})
end
end
Raids_Sub_FruitFarm = _subCache.FruitFarm
Raids_Sub_Fruits    = _subCache.Fruits
Raids_Sub_Dungeon   = _subCache.Dungeon
Raids_Sub_Items     = _subCache.Items
local FF_RARITY_NAMES = { "Common", "Uncommon", "Rare", "Legendary", "Mythical" }
local FF_FALLBACK = {
["Blade"] = 0, ["Bomb"] = 0, ["Rocket"] = 0, ["Smoke"] = 0, ["Spike"] = 0,
["Spin"] = 0, ["Spring"] = 0,
["Dark"] = 1, ["Diamond"] = 1, ["Eagle"] = 1, ["Flame"] = 1, ["Ice"] = 1,
["Sand"] = 1,
["Ghost"] = 2, ["Light"] = 2, ["Magma"] = 2, ["Rubber"] = 2,
["Blizzard"] = 3, ["Buddha"] = 3, ["Creation"] = 3, ["Lightning"] = 3,
["Love"] = 3, ["Pain"] = 3, ["Phoenix"] = 3, ["Portal"] = 3, ["Quake"] = 3,
["Sound"] = 3, ["Spider"] = 3,
["Control"] = 4, ["Dough"] = 4, ["Dragon"] = 4, ["Gas"] = 4,
["Gravity"] = 4, ["Kitsune"] = 4,
["Magnet"] = 4, ["Mammoth"] = 4, ["Shadow"] = 4, ["Spirit"] = 4,
["T-Rex"] = 4, ["Tiger"] = 4, ["Venom"] = 4, ["Yeti"] = 4,
}
local FF_FRUITS = nil
local function ffFruitTable()
if FF_FRUITS then return FF_FRUITS end
local ok, info = pcall(function()
return require(game.ReplicatedStorage.FruitInfo)
end)
if ok and type(info) == "table" and type(info.DATA) == "table" then
local t = {}
for k, v in pairs(info.DATA) do
if type(v) == "table" and type(v.Rarity) == "table" then
local rar = tonumber(v.Rarity.Value)
local name = tostring(k):sub(1, math.floor(#tostring(k) / 2))
if name ~= "" and not name:find("(", 1, true) then
t[name] = rar or 0
end
end
end
if next(t) then
FF_FRUITS = t
return FF_FRUITS
end
end
FF_FRUITS = FF_FALLBACK
return FF_FRUITS
end
local function ffRarity(name)
local t = ffFruitTable()
return t[name]
end
local function ffFruitLabels()
local t = ffFruitTable()
local list = {}
for name, rar in pairs(t) do
list[#list + 1] = { Name = name, Rarity = rar or 0 }
end
table.sort(list, function(a, b)
if a.Rarity ~= b.Rarity then return a.Rarity > b.Rarity end
return a.Name:lower() < b.Name:lower()
end)
local labels = {}
for _, f in ipairs(list) do
labels[#labels + 1] = f.Name .. " (" .. (FF_RARITY_NAMES[f.Rarity + 1] or "?") .. ")"
end
return labels
end
local function ffLabelName(label)
return (tostring(label):gsub("%s*%([^)]*%)%s*$", ""))
end
local FF_STATE = {
active    = false,
targets   = {},   -- set of base fruit names chosen in the dropdown
minRarity = 0,    -- 0 = no rarity floor
autoStore = true,
autoHop   = true,
sea       = "Auto",
side      = "None",
minPlayers = 0,
maxPlayers = 12,
collected = 0,
hops      = 0,
status    = "Idle",
hopping   = false,
hopDelay     = 5,    -- grace period with no fruit before a serverhop
noFruitSince = nil, -- os.clock() when the server was last seen fruitless
}
local FF_SEA_LEVEL  = { [2] = 700, [3] = 1500 }         -- level needed to ENTER each sea
local FF_SEA_REMOTE = { [1] = "TravelMain", [2] = "TravelDressrosa", [3] = "TravelZou" }
local function ffLevel()
local ok, v = pcall(function()
return game.Players.LocalPlayer.Data.Level.Value
end)
return ok and v or 0
end
local function ffCurrentSea()
if World1 then return 1 end
if World2 then return 2 end
if World3 then return 3 end
return 0
end
local function ffSeasUnlocked()
local lv = ffLevel()
local out = { 1 }
if lv >= 700 then table.insert(out, 2) end
if lv >= 1500 then table.insert(out, 3) end
return out
end
local function ffStatus(s)
FF_STATE.status = tostring(s)
if FFStatusLabel then
pcall(function() FFStatusLabel:SetText(tostring(s)) end)
end
end
local function ffSeaLabel()
local sea = ffCurrentSea()
if sea == 0 then return "?" end
return "Sea " .. sea
end
GRP_FF_Farm = Raids_Sub_FruitFarm:AddSection("Fruit Farm")
do
GRP_FF_Farm:AddToggle("FF_Master", {
Text = "Fruit Farm (Master)",
Default = false,
Callback = function(v)
FF_STATE.active = v == true
if v then
ffStatus("Fruit Farm running in " .. ffSeaLabel() .. " (level " .. ffLevel() .. ")")
else
ffStatus("Idle")
end
end,
})
FF_FruitDropdown = GRP_FF_Farm:AddDropdown("FF_Fruits", {
Text = "Fruits To Farm (empty = rarity only)",
Values = {},
Multi = true,
Callback = function(v)
FF_STATE.targets = {}
if type(v) == "table" then
for _, label in ipairs(v) do
FF_STATE.targets[ffLabelName(label)] = true
end
end
end,
})
GRP_FF_Farm:AddDropdown("FF_Rarity", {
Text = "Rarity Filter (minimum)",
Values = {
"All", "Common+", "Uncommon+", "Rare+", "Legendary+", "Mythical only",
},
Default = "All",
Callback = function(v)
local map = {
["All"] = 0, ["Common+"] = 0, ["Uncommon+"] = 1, ["Rare+"] = 2,
["Legendary+"] = 3, ["Mythical only"] = 4,
}
FF_STATE.minRarity = map[tostring(v)] or 0
end,
})
GRP_FF_Farm:AddToggle("FF_Skip_Stored", {
Text = "Skip Fruits I Have Stored",
Default = false,
Callback = function(v)
FF_STATE.skipStored = v == true
end,
})
GRP_FF_Farm:AddToggle("FF_Auto_Store", {
Text = "Auto Store After Pickup",
Default = false,
Callback = function(v)
FF_STATE.autoStore = v ~= false
end,
})
GRP_FF_Farm:AddDropdown("FF_Side", {
Text = "Join Side (Marine / Pirate)",
Values = { "None", "Marines", "Pirates" },
Default = "None",
Callback = function(v)
FF_STATE.side = tostring(v or "None")
end,
})
FF_LevelLabel = GRP_FF_Farm:AddLabel("Level: ? · Seas: ?")
FFStatusLabel = GRP_FF_Farm:AddLabel("Idle")
end
GRP_FF_Hop = Raids_Sub_FruitFarm:AddSection("Server Hop / Sea")
do
GRP_FF_Hop:AddDropdown("FF_Sea", {
Text = "Farm In Sea",
Values = { "Auto", "Sea 1", "Sea 2", "Sea 3" },
Default = "Auto",
Callback = function(v)
FF_STATE.sea = tostring(v or "Auto")
end,
})
GRP_FF_Hop:AddSlider({
Flag = "FF_Min_Players",
Text = "Min Players (server)",
Min = 0,
Max = 12,
Default = 0,
Rounding = 0,
Callback = function(v)
FF_STATE.minPlayers = math.floor(tonumber(v) or 0)
end,
})
GRP_FF_Hop:AddSlider({
Flag = "FF_Max_Players",
Text = "Max Players (server)",
Min = 0,
Max = 12,
Default = 12,
Rounding = 0,
Callback = function(v)
FF_STATE.maxPlayers = math.floor(tonumber(v) or 12)
end,
})
GRP_FF_Hop:AddToggle("FF_Auto_Hop", {
Text = "Auto Hop When No Fruit",
Default = false,
Callback = function(v)
FF_STATE.autoHop = v ~= false
end,
})
GRP_FF_Hop:AddSlider({
Flag = "FF_Hop_Delay",
Text = "Wait Before Hop (s)",
Min = 0,
Max = 60,
Default = 5,
Rounding = 0,
Callback = function(v)
FF_STATE.hopDelay = math.floor(tonumber(v) or 5)
end,
})
GRP_FF_Hop:AddButton({
Text = "Hop Server Now",
Func = function()
task.spawn(function()
ffHop()
end)
end,
})
GRP_FF_Hop:AddButton({
Text = "Travel To Selected Sea",
Func = function()
task.spawn(function()
ffTravelToSea()
end)
end,
})
FF_CounterLabel = GRP_FF_Hop:AddLabel("Collected: 0 · Hops: 0")
end
local FF_CONFIG_FLAGS = {
"FF_Master", "FF_Fruits", "FF_Rarity", "FF_Skip_Stored", "FF_Auto_Store", "FF_Side",
"FF_Sea", "FF_Min_Players", "FF_Max_Players", "FF_Auto_Hop", "FF_Hop_Delay",
}
local FF_CONFIG_FOLDER = "VantaHub_FruitFarm"
local FF_CONFIG_FILE   = FF_CONFIG_FOLDER .. "/config.json"
FF_ConfigLabel = nil
function ffConfigStatus(s)
if FF_ConfigLabel then
pcall(function()
FF_ConfigLabel:SetText(tostring(s))
end)
end
end
local function ffFsReady()
local ok, ready = pcall(function()
return type(writefile) == "function" and type(readfile) == "function"
and type(isfile) == "function" and type(makefolder) == "function"
end)
return ok and ready == true
end
local function ffConfigCollect()
local data = {}
for _, flag in ipairs(FF_CONFIG_FLAGS) do
local el = Window.Flags and Window.Flags[flag]
if el and not el._destroyed then
local ok, v = pcall(function()
return el:Get()
end)
if ok then
data[flag] = v
end
end
end
return data
end
local function ffConfigSave()
if not ffFsReady() then
ffConfigStatus("Config: this executor has no file system - cannot save")
return
end
pcall(function()
if not isfile(FF_CONFIG_FILE) then
makefolder(FF_CONFIG_FOLDER)
end
end)
local ok, err = pcall(function()
writefile(FF_CONFIG_FILE, game:GetService("HttpService"):JSONEncode(ffConfigCollect()))
end)
if ok then
FF_STATE.lastConfigSave = os.date("%H:%M:%S")
ffConfigStatus("Config: saved " .. FF_STATE.lastConfigSave)
else
ffConfigStatus("Config: save failed - " .. tostring(err))
end
end
local function ffConfigApplyValue(flag, value)
local el = Window.Flags and Window.Flags[flag]
if not el or el._destroyed then return false end
if flag == "FF_Fruits" then
if type(value) ~= "table" then return false end
local labels = ffFruitLabels()
if #labels == 0 then return false end
local valid = {}
for _, want in ipairs(value) do
for _, lbl in ipairs(labels) do
if lbl == want then
valid[#valid + 1] = lbl
break
end
end
end
value = valid
end
return pcall(function()
el:Set(value)
end)
end
local function ffConfigLoad()
if not ffFsReady() then
ffConfigStatus("Config: this executor has no file system - cannot load")
return
end
if not isfile(FF_CONFIG_FILE) then
ffConfigStatus("Config: no saved config yet - hit Save first")
return
end
local ok, data = pcall(function()
return game:GetService("HttpService"):JSONDecode(readfile(FF_CONFIG_FILE))
end)
if not ok or type(data) ~= "table" then
ffConfigStatus("Config: saved file is unreadable")
return
end
local applied = 0
for _, flag in ipairs(FF_CONFIG_FLAGS) do
if flag ~= "FF_Fruits" and data[flag] ~= nil then
if ffConfigApplyValue(flag, data[flag]) then
applied = applied + 1
end
end
end
if data.FF_Fruits ~= nil then
task.spawn(function()
for _ = 1, 40 do
if ffConfigApplyValue("FF_Fruits", data.FF_Fruits) then break end
task.wait(0.5)
end
end)
end
ffConfigStatus("Config: loaded " .. tostring(applied) .. " settings")
end
GRP_FF_Config = Raids_Sub_FruitFarm:AddSection("Fruit Farm Config")
do
GRP_FF_Config:AddToggle("FF_Config_AutoLoad", {
Text = "Auto Load Config On Join",
Default = false,
Callback = function(v)
FF_STATE.autoLoadConfig = v ~= false
end,
})
GRP_FF_Config:AddButton({
Text = "Save Fruit Farm Config",
Func = function()
task.spawn(ffConfigSave)
end,
})
GRP_FF_Config:AddButton({
Text = "Load Fruit Farm Config",
Func = function()
task.spawn(ffConfigLoad)
end,
})
FF_ConfigLabel = GRP_FF_Config:AddLabel("Config: -")
task.spawn(function()
task.wait(1)
local el = Window.Flags and Window.Flags.FF_Config_AutoLoad
local on = true
if el and not el._destroyed then
local ok, v = pcall(function()
return el:Get()
end)
if ok then on = v ~= false and v ~= nil end
end
if on then ffConfigLoad() end
end)
end
local function ffMissingMessage()
local names = {}
for n in pairs(FF_STATE.targets) do
names[#names + 1] = n
end
table.sort(names)
if #names == 0 then
return "No " .. (FF_RARITY_NAMES[FF_STATE.minRarity + 1] or "matching") .. "+ fruit in this server"
end
return "No " .. table.concat(names, " / ") .. " in this server"
end
local ffStored, ffStoredAt = {}, -math.huge
local function ffIsStored(baseName)
if os.clock() - ffStoredAt > 20 then
ffStoredAt = os.clock()
local ok, fruits = pcall(VoidRuntime.StoredFruits)
if ok then
ffStored = {}
for _, fruit in ipairs(fruits) do
ffStored[fruit.Name:sub(1, #fruit.Name // 2)] = true
end
end
end
return ffStored[baseName] == true
end
local function ffWanted(baseName)
if FF_STATE.skipStored and ffIsStored(baseName) then
return false
end
local rar = ffRarity(baseName)
if rar == nil then
return next(FF_STATE.targets) == nil
end
if FF_STATE.minRarity == 4 then
if rar ~= 4 then return false end
else
if rar < FF_STATE.minRarity then return false end
end
if next(FF_STATE.targets) ~= nil then
for name in pairs(FF_STATE.targets) do
if name == baseName or name:find(baseName, 1, true) or baseName:find(name, 1, true) then
return true
end
end
return false
end
return true
end
local function ffFindTarget()
local root = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
if not root then return nil end
local best, bestDist = nil, math.huge
for _, c in ipairs(workspace:GetChildren()) do
if c:IsA("Tool") and c.Name:find("Fruit") and c:FindFirstChild("Handle") then
local base = c.Name:gsub("%s*Fruit%s*$", "")
if ffWanted(base) then
local d = (c.Handle.Position - root.Position).Magnitude
if d < bestDist then
best, bestDist = c, d
end
end
end
end
if best then
return best, bestDist
end
return nil
end
local function ffUpdateCounters()
pcall(function()
FF_CounterLabel:SetText(("Collected: %d · Hops: %d"):format(FF_STATE.collected, FF_STATE.hops))
end)
end
function ffTravelToSea()
local want = tonumber(tostring(FF_STATE.sea):match("(%d)"))
if not want then
ffStatus("Sea is on Auto - staying in " .. ffSeaLabel())
return
end
local current = ffCurrentSea()
if want == current then
ffStatus("Already in Sea " .. want)
return
end
local lv = ffLevel()
local req = FF_SEA_LEVEL[want] or 0
if lv < req then
ffStatus(("Level %d+ needed for Sea %d (you: %d)"):format(req, want, lv))
return
end
ffStatus("Traveling to Sea " .. want .. "...")
local ok, err = pcall(function()
replicated.Remotes.CommF_:InvokeServer(FF_SEA_REMOTE[want])
end)
if not ok then
ffStatus("Travel failed: " .. tostring(err))
end
end
function ffHop()
if FF_STATE.hopping then return end
FF_STATE.hopping = true
ffStatus("Finding a server to hop to...")
task.spawn(function()
local myJobAtStart = game.JobId
local remote = game.ReplicatedStorage:FindFirstChild("__ServerBrowser")
if not remote or not remote:IsA("RemoteFunction") then
FF_STATE.hopping = false
ffStatus("Server browser remote not found")
return
end
local myJob = nil
pcall(function()
myJob = remote:InvokeServer("getjob")
end)
local candidates = {}
local done = 0
for page = 1, 100 do
task.delay(page * 0.02, function()
local ok, res = pcall(function()
return remote:InvokeServer(page)
end)
if ok and type(res) == "table" then
for job, info in pairs(res) do
if job ~= myJob then
local count = tonumber(info.Count) or -1
if count >= FF_STATE.minPlayers and count <= FF_STATE.maxPlayers then
table.insert(candidates, { Job = job, Count = count, Region = tostring(info.Region or "?") })
end
end
end
end
done = done + 1
end)
end
local t0 = os.clock()
while done < 100 and os.clock() - t0 < 20 do
task.wait(0.1)
end
if #candidates == 0 then
ffStatus("Native list empty - using web server list...")
for _, s in ipairs(voidHTTPServers(5)) do
if s.Job ~= myJobAtStart
and s.Count >= FF_STATE.minPlayers
and s.Count <= FF_STATE.maxPlayers then
table.insert(candidates, { Job = s.Job, Count = s.Count, Region = s.Region })
end
end
end
FF_STATE.hopping = false
if #candidates == 0 then
ffStatus("No servers matched the player filters")
return
end
local pick = candidates[math.random(1, #candidates)]
FF_STATE.hops = FF_STATE.hops + 1
ffUpdateCounters()
ffStatus(("Hopping to %s (%d players, %s)..."):format(
tostring(pick.Job):sub(1, 8), pick.Count, pick.Region))
local ok, err = pcall(function()
remote:InvokeServer("teleport", pick.Job)
end)
if not ok then
ffStatus("Native teleport failed - using TeleportService...")
pcall(function()
VoidRuntime.NativeJoin(pick.Job)
end)
else
task.delay(5, function()
if game.JobId == myJobAtStart then
pcall(function()
VoidRuntime.NativeJoin(pick.Job)
end)
end
end)
end
end)
end
spawn(function()
while task.wait(0.5) do
pcall(function()
if not FF_STATE.active then return end
if FF_STATE.side == "Marines" or FF_STATE.side == "Pirates" then
local team = plr.Team and plr.Team.Name
if team ~= FF_STATE.side then
ffStatus("Switching to " .. FF_STATE.side .. "...")
pcall(function()
replicated.Remotes.CommF_:InvokeServer("SetTeam", FF_STATE.side)
end)
task.wait(1)
return
end
end
local want = tonumber(tostring(FF_STATE.sea):match("(%d)"))
if want and want ~= ffCurrentSea() then
ffTravelToSea()
task.wait(3)
return
end
local target, dist = ffFindTarget()
if target then
FF_STATE.noFruitSince = nil
ffStatus(("Tweening to %s (%d studs)"):format(target.Name, math.floor(dist)))
local okTween, tween = pcall(function()
return _tp(target.Handle.CFrame * CFrame.new(0, 0, 3))
end)
if okTween and tween then
pcall(function()
VoidRuntime.Nav.WaitTween(tween)
end)
end
task.wait(0.4)
local root = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
if root and target.Parent and target:FindFirstChild("Handle") then
pcall(function()
target.Handle.CFrame = root.CFrame
end)
task.wait(0.8)
end
if FF_STATE.autoStore then
pcall(function()
UpdStFruit()
end)
ffStatus("Stored fruit from " .. target.Name)
FF_STATE.collected = FF_STATE.collected + 1
ffUpdateCounters()
else
FF_STATE.collected = FF_STATE.collected + 1
ffUpdateCounters()
end
else
if FF_STATE.autoHop then
if not FF_STATE.noFruitSince then
FF_STATE.noFruitSince = os.clock()
ffStatus(ffMissingMessage() .. " - hop in " .. FF_STATE.hopDelay .. "s")
task.wait(0.5)
elseif os.clock() - FF_STATE.noFruitSince >= FF_STATE.hopDelay then
FF_STATE.noFruitSince = nil
ffHop()
task.wait(5)
else
ffStatus(ffMissingMessage() .. " - hop in "
.. math.ceil(FF_STATE.hopDelay - (os.clock() - FF_STATE.noFruitSince)) .. "s")
task.wait(0.5)
end
else
ffStatus("No target fruit in " .. ffSeaLabel() .. " - waiting...")
end
end
end)
end
end)
spawn(function()
while task.wait(2) do
pcall(function()
local seas = table.concat(ffSeasUnlocked(), ", ")
FF_LevelLabel:SetText(("Level: %d · Seas unlocked: %s · In: %s")
:format(ffLevel(), seas, ffSeaLabel()))
end)
end
end)
task.defer(function()
task.wait(0.5)
pcall(function()
local labels = ffFruitLabels()
FF_FruitDropdown:SetOptions(labels, { KeepSelection = true, Silent = true })
end)
end)
GRP_Raids_Fruits_Options = Raids_Sub_Fruits:AddLeftGroupbox("Fruits Options")
do
local function v1280(p294)
local v1281 = tostring(p294)
local v1282
repeat
v1281, v1282 = v1281:gsub("^(-?%d+)(%d%d%d)", "%1,%2")
until v1282 == 0
return v1281
end
local function v1283()
local s18 = "Advance Fruit Stock\n"
local ok, result = pcall(function()
return game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("GetFruits", true)
end)
if ok and result then
local v1287 = false
for _, v1 in pairs(result) do
if v1.OnSale then
v1287 = true
s18 ..= v1.Name .. " - $" .. v1280(v1.Price) .. "\n"
end
end
if not v1287 then
s18 ..= "- No fruit.\n"
end
else
s18 ..= "- Error while retrieving data.\n"
end
local v1290 = s18 .. "\nNormal Fruit Stock\n"
local ok2, result2 = pcall(function()
return game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("GetFruits", false)
end)
if ok2 and result2 then
local v1293 = false
for _, v1 in pairs(result2) do
if v1.OnSale then
v1293 = true
v1290 ..= v1.Name .. " - $" .. v1280(v1.Price) .. "\n"
end
end
if not v1293 then
v1290 ..= "- No fruit.\n"
end
else
v1290 ..= "- Error while retrieving data.\n"
end
return v1290
end
local v1296 = GRP_Raids_Fruits_Options:AddLabel("Loading...")
local stockBusy = false
local function stockRefresh()
if stockBusy then return end
stockBusy = true
task.spawn(function()
pcall(function()
v1296:SetText(v1283())
end)
stockBusy = false
end)
end
stockRefresh()
task.spawn(function()
while task.wait(60) do
stockRefresh()
end
end)
end
function VoidRollGacha(boxName, isEnabled)
if boxName ~= "ZiolesGacha" then
return "Unsupported gacha; no purchase sent", false
end
local environment = getgenv()
environment.VoidGachaRequests = environment.VoidGachaRequests or {}
local state = environment.VoidGachaRequests[boxName]
if not state then
state = { Busy = false, NextAttempt = 0, LastResult = "Ready" }
environment.VoidGachaRequests[boxName] = state
end
if state.Busy then
return "Waiting for an existing " .. boxName .. " request", false
end
if os.clock() < state.NextAttempt then
return state.LastResult .. " | Retry in " .. math.ceil(state.NextAttempt - os.clock()) .. "s", false
end
local storage = game:GetService("ReplicatedStorage")
local modules = storage:FindFirstChild("Modules")
local net = modules and modules:FindFirstChild("Net")
local remote = net and net:FindFirstChild("RF/GachaNetworkRF")
if not remote or not remote:IsA("RemoteFunction") then
return "Waiting for Modules.Net.RF/GachaNetworkRF", false
end
state.Busy = true
local retryDelay = 30
local ok, message, confirmed = pcall(function()
local check = remote:InvokeServer({
Context = "Check",
BoxName = boxName,
SpokeNPC = "Blox Fruit Gacha",
})
if type(check) ~= "table" then
return "Eligibility check returned no usable result; no purchase sent", false
end
local restriction = check.PaidRandomItemsRestricted
if type(restriction) == "table" and restriction.Value == true then
return tostring(restriction.ErrorMessage or "Gacha unavailable in this region"), false
end
for _, key in ipairs({ "Level", "Cooldown", "Price" }) do
local requirement = check[key]
if type(requirement) == "table" and requirement.RequirementMet == false then
if key == "Cooldown" and type(requirement.TimeEnds) == "number" then
retryDelay = math.max(30, requirement.TimeEnds - workspace:GetServerTimeNow() + 1)
end
return tostring(requirement.ErrorMessage or (key .. " requirement not met")), false
end
end
if check.RequirementsMet ~= true then
return tostring(check.ErrorMessage or "Server requirements not met; no purchase sent"), false
end
if isEnabled and not isEnabled() then
return "Cancelled before purchase", false
end
local purchased, details = remote:InvokeServer({
Context = "Purchase",
BoxName = boxName,
})
if purchased == true then
return "Roll confirmed by server", true
end
if type(details) == "table" and details.ErrorMessage then
return tostring(details.ErrorMessage), false
end
if type(purchased) == "string" then
return purchased, false
end
return "Server did not confirm a roll; no immediate retry", false
end)
state.Busy = false
state.NextAttempt = os.clock() + retryDelay
state.LastResult = ok and tostring(message) or ("Request failed: " .. tostring(message))
state.LastResult = state.LastResult:gsub("[%c]", " "):sub(1, 260)
return state.LastResult, ok and confirmed == true
end
do
local environment = getgenv()
local stateKey = "VantaHubFruitRollState"
local state = environment[stateKey]
if type(state) ~= "table" or state.Version ~= 1 then
state = {
Version = 1,
Generation = 0,
InFlight = false,
NextAttempt = 0,
LastResult = "No request sent yet",
}
environment[stateKey] = state
end
state.Generation = state.Generation + 1
local generation = state.Generation
local retrySeconds = 30
local statusLabel = GRP_Raids_Fruits_Options:AddLabel("Fruit roll: Off")
local lastStatus
local function isCurrent()
return environment[stateKey] == state and state.Generation == generation
end
local function showStatus(message)
if not isCurrent() or message == lastStatus then
return
end
local ok = pcall(function()
statusLabel:SetText("Fruit roll: " .. message)
end)
if ok then
lastStatus = message
end
end
local function describeResponse(response)
if response == nil then
return "Server returned no result; roll not confirmed"
end
local text
if type(response) == "table" then
local ok, encoded = pcall(function()
return game:GetService("HttpService"):JSONEncode(response)
end)
text = ok and encoded or tostring(response)
else
text = tostring(response)
end
text = text:gsub("[%c]", " ")
return "Server: " .. text:sub(1, 220)
end
RandomFF = GRP_Raids_Fruits_Options:AddToggle("Auto_Random_Fruit", {
Text = "Auto Random Fruit",
Default = false,
Callback = function(p295)
if not isCurrent() then
return
end
_G.Random_Auto = p295 == true
if _G.Random_Auto then
showStatus("Enabled; waiting for next eligible attempt")
else
showStatus(state.InFlight and "Off; already-sent request still pending" or "Off")
end
end
})
task.spawn(function()
while isCurrent() do
if not _G.Random_Auto then
showStatus(state.InFlight and "Off; already-sent request still pending" or "Off")
elseif state.InFlight then
showStatus("Waiting for server; no duplicate request will be sent")
elseif os.clock() < state.NextAttempt then
showStatus(state.LastResult .. " | Retry in " .. math.ceil(state.NextAttempt - os.clock()) .. "s")
else
local player = game:GetService("Players").LocalPlayer
local character = player and player.Character
local humanoid = character and character:FindFirstChildOfClass("Humanoid")
local storage = game:GetService("ReplicatedStorage")
local modules = storage:FindFirstChild("Modules")
local net = modules and modules:FindFirstChild("Net")
local remote = net and net:FindFirstChild("RF/GachaNetworkRF")
if not player or not player:FindFirstChild("Data") then
showStatus("Waiting for player data")
elseif not humanoid or humanoid.Health <= 0 then
showStatus("Waiting for character to respawn")
elseif not remote or not remote:IsA("RemoteFunction") then
showStatus("Waiting for Modules.Net.RF/GachaNetworkRF")
elseif isCurrent() and _G.Random_Auto then
state.InFlight = true
showStatus("Request sent; waiting for server")
local ok, response = pcall(function()
return VoidRollGacha("ZiolesGacha", function()
return isCurrent() and _G.Random_Auto
end)
end)
state.NextAttempt = os.clock() + retrySeconds
state.InFlight = false
if ok then
state.LastResult = describeResponse(response)
else
state.LastResult = "Request failed: " .. tostring(response):gsub("[%c]", " "):sub(1, 180)
warn("[Vanta Hub Fruit Roll] " .. state.LastResult)
end
if isCurrent() and _G.Random_Auto then
showStatus(state.LastResult .. " | Retry in " .. retrySeconds .. "s")
end
end
end
task.wait(0.5)
end
end)
end
do
DropF = GRP_Raids_Fruits_Options:AddToggle("Auto_Drop_Fruit", {
Text = "Auto Drop Fruit",
Default = false,
Callback = function(p296)
_G.DropFruit = p296
end
})
end
do
spawn(function()
(function()
while wait(_G.DropFruit and Sec or 0.5) do
if _G.DropFruit then
pcall(function()
DropFruits()
end)
end
end
end)()
end)
end
StoredF = GRP_Raids_Fruits_Options:AddToggle("Auto_Store_Fruit", {
Text = "Auto Store Fruit",
Default = false,
Callback = function(p297)
_G.StoreF = p297
end
})
do
spawn(function()
(function()
while wait(Sec) do
if _G.StoreF and not getgenv().AutoGetFruit and not (_G.AutoChipFruit and not GetBP("Special Microchip")) then
pcall(function()
UpdStFruit()
end)
end
end
end)()
end)
end
TwF = GRP_Raids_Fruits_Options:AddToggle("Auto_Tween_to_Fruit", {
Text = "Auto Tween to Fruit",
Default = false,
Callback = function(p298)
_G.TwFruits = p298
end
})
do
spawn(function()
(function()
while wait(_G.TwFruits and Sec or 0.5) do
if _G.TwFruits then
pcall(function()
for _, child in pairs(workspace:GetChildren()) do
if string.find(child.Name, "Fruit") then
_tp(child.Handle.CFrame)
end
end
end)
end
end
end)()
end)
end
do
BringF = GRP_Raids_Fruits_Options:AddToggle("Auto_Collect_Fruit", {
Text = "Auto Collect Fruit",
Default = false,
Callback = function(p299)
_G.InstanceF = p299
end
})
end
spawn(function()
(function()
while wait(_G.InstanceF and Sec or 0.5) do
if _G.InstanceF then
pcall(function()
collectFruits(_G.InstanceF)
end)
end
end
end)()
end)
do
local shopFruits = GRP_Raids_Fruits_Options:AddDropdown("Select_Fruit_Shop", {
Text = "Select Fruit Shop",
Values = {
"Rocket-Rocket",
"Spin-Spin",
"Blade-Blade",
"Spring-Spring",
"Bomb-Bomb",
"Smoke-Smoke",
"Spike-Spike",
"Flame-Flame",
"Ice-Ice",
"Sand-Sand",
"Dark-Dark",
"Eagle-Eagle",
"Diamond-Diamond",
"Light-Light",
"Rubber-Rubber",
"Ghost-Ghost",
"Magma-Magma",
"Quake-Quake",
"Buddha-Buddha",
"Love-Love",
"Creation-Creation",
"Spider-Spider",
"Sound-Sound",
"Phoenix-Phoenix",
"Portal-Portal",
"Lightning-Lightning",
"Pain-Pain",
"Blizzard-Blizzard",
"Gravity-Gravity",
"T-Rex-T-Rex",
"Mammoth-Mammoth",
"Dough-Dough",
"Shadow-Shadow",
"Venom-Venom",
"Gas-Gas",
"Control-Control",
"Spirit-Spirit",
"Leopard-Leopard",
"Yeti-Yeti",
"Kitsune-Kitsune",
"Dragon-Dragon"
},
Default = 1,
Callback = function(p300)
getgenv().SelectFruit = p300
end
})
task.spawn(function()
local ok, fruits = pcall(replicated.Remotes.CommF_.InvokeServer, replicated.Remotes.CommF_, "GetFruits")
local names = {}
if ok and type(fruits) == "table" then
local list = {}
for _, fruit in pairs(fruits) do
if type(fruit) == "table" and type(fruit.Name) == "string" and tonumber(fruit.Price) then
list[#list + 1] = fruit
end
end
table.sort(list, function(a, b)
return a.Price < b.Price
end)
for index, fruit in ipairs(list) do
names[index] = fruit.Name
end
end
if #names > 0 then
shopFruits:SetOptions(names, { KeepSelection = true })
end
end)
end
GRP_Raids_Fruits_Options:AddToggle("Auto_Buy_Fruit_Shop", {
Text = "Auto Buy Fruit Shop",
Default = false,
Callback = function(p301)
getgenv().AutoBuyFruitSniper = p301
end
})
do
spawn(function()
pcall(function()
(function()
while wait(getgenv().AutoBuyFruitSniper and 0 or 0.5) do
if getgenv().AutoBuyFruitSniper then
game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("GetFruits")
game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("PurchaseRawFruit", getgenv().SelectFruit)
end
end
end)()
end)
end)
end
GRP_Raids_Dungeon_Event_Raiding = Raids_Sub_Dungeon:AddLeftGroupbox("Dungeon Event / Raiding")
do
Q = GRP_Raids_Dungeon_Event_Raiding:AddDropdown("Select_Chip", {
Text = "Select Chip",
Values = {
"Flame",
"Ice",
"Quake",
"Light",
"Dark",
"String",
"Rumble",
"Magma",
"Human: Buddha",
"Sand",
"Bird: Phoenix",
"Dough"
},
Default = 1,
Callback = function(p302)
_G.SelectChip = p302
end
})
end
Q = GRP_Raids_Dungeon_Event_Raiding:AddToggle("Auto_Select_Dungeon_Chip", {
Text = "Auto Select Dungeon Chip",
Default = false,
Callback = function(p303)
_G.AutoSelectDungeon = p303
end
})
GRP_Raids_Dungeon_Event_Raiding:AddToggle("Get_Fruit_In_Inventory_Below_1M", {
Text = "Get Fruit In Inventory Below 1M",
Default = false,
Callback = function(p304)
getgenv().AutoGetFruit = p304
end
})
do
spawn(function()
(function()
while wait(getgenv().AutoGetFruit and 0 or 0.5) do
pcall(function()
if getgenv().AutoGetFruit then
for _, v1 in ipairs({
"Rocket-Rocket",
"Spin-Spin",
"Chop-Chop",
"Spring-Spring",
"Bomb-Bomb",
"Smoke-Smoke",
"Spike-Spike",
"Flame-Flame",
"Falcon-Falcon",
"Ice-Ice",
"Sand-Sand",
"Dark-Dark",
"Ghost-Ghost",
"Diamond-Diamond",
"Light-Light",
"Rubber-Rubber",
"Barrier-Barrier"
}) do
game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer(unpack({
"LoadFruit",
v1
}))
end
end
end)
end
end)()
end)
end
GRP_Raids_Dungeon_Event_Raiding:AddButton({
Text = "Buy Dungeon Chips [Beli]",
Func = function()
pcall(function() game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("RaidsNpc", "Select", _G.SelectChip) end)
end
})
GRP_Raids_Dungeon_Event_Raiding:AddButton({
Text = "Buy Dungeon Chips [Devil Fruit]",
Func = function()
pcall(function()
local Name
local cheapest = VoidRuntime.StoredFruits()[1]
if cheapest and cheapest.Price < 1000000 then Name = cheapest.Name end
if Name then
game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("LoadFruit", tostring(Name))
game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("RaidsNpc", "Select", _G.SelectChip)
end
end)
end
})
do
AutoChipBeli = GRP_Raids_Dungeon_Event_Raiding:AddToggle("Auto_Buy_Chip_[Beli]", {
Text = "Auto Buy Chip [Beli]",
Default = false,
Callback = function(enabled)
_G.AutoChipBeli = enabled
end
})
end
do
task.spawn(function()
while task.wait(1) do
if _G.AutoChipBeli then
pcall(function()
if not GetBP("Special Microchip") and not plr.PlayerGui.Main.TopHUDList.RaidTimer.Visible then
ReplicatedStorage2.Remotes.CommF_:InvokeServer("RaidsNpc", "Select", _G.SelectChip)
end
end)
end
end
end)
end
AutoChipFruit = GRP_Raids_Dungeon_Event_Raiding:AddToggle("Auto_Buy_Chip_[Devil_Fruit]", {
Text = "Auto Buy Chip [Devil Fruit]",
Default = false,
Callback = function(p305)
_G.AutoChipFruit = p305
end
})
task.spawn(function()
while task.wait(1) do
if _G.AutoChipFruit then
pcall(function()
if not GetBP("Special Microchip") and not plr.PlayerGui.Main.TopHUDList.RaidTimer.Visible then
local cheapest = VoidRuntime.StoredFruits()[1]
local Name = cheapest and cheapest.Price < 1000000 and cheapest.Name
if Name then
ReplicatedStorage2.Remotes.CommF_:InvokeServer("LoadFruit", tostring(Name))
ReplicatedStorage2.Remotes.CommF_:InvokeServer("RaidsNpc", "Select", _G.SelectChip)
end
end
end)
end
end
end)
do
StartR = GRP_Raids_Dungeon_Event_Raiding:AddToggle("Auto_Start_Raid", {
Text = "Auto Start Raid",
Default = false,
Callback = function(p306)
_G.Auto_StartRaid = p306
end
})
end
VoidRuntime.RaidBusy = function()
local timer = plr.PlayerGui.Main.TopHUDList.RaidTimer.Visible
return timer and (_G.Raiding or _G.Auto_StartRaid) or not timer and _G.Auto_StartRaid and GetBP("Special Microchip") ~= nil
end
VoidRuntime.RaidButton = function()
local best, bestDistance
for _, model in ipairs(workspace.Map.CircleIsland:GetChildren()) do
local button = model.Name == "RaidSummon2" and model:FindFirstChild("Button") and model.Button:FindFirstChild("Main")
local distance = button and plr:DistanceFromCharacter(button.Position)
if distance and (not best or distance < bestDistance) then
best, bestDistance = button, distance
end
end
return best
end
VoidRuntime.ButtonSpot = function(button)
return CFrame.new((button.CFrame * CFrame.new(0, 3, -5)).Position)
end
task.spawn(function()
while task.wait(_G.Auto_StartRaid and Sec or 0.5) do
if _G.Auto_StartRaid and not LocalPlayer.PlayerGui.Main.TopHUDList.RaidTimer.Visible and GetBP("Special Microchip") then
pcall(function()
local button
if World2 then
button = VoidRuntime.RaidButton()
elseif World3 then
button = workspace.Map["Boat Castle"].RaidSummon2.Button.Main
end
if not button then
return
end
local spot = World2 and VoidRuntime.ButtonSpot(button) or CFrame.new(-5046, 314, -2960)
plr.Character.Humanoid.Sit = false
_tp(spot)
if plr:DistanceFromCharacter(spot.Position) < 15 then
fireclickdetector(button.ClickDetector)
task.wait(2)
end
end)
end
end
end)
Raiding = GRP_Raids_Dungeon_Event_Raiding:AddToggle("Auto_Raid_+_Next_Island", {
Text = "Auto Raid + Next Island",
Default = false,
Callback = function(p307)
_G.Raiding = p307
end
})
spawn(function()
local function currentIsland(root)
for index = 5, 1, -1 do
local best, bestDistance
for _, location in ipairs(workspace._WorldOrigin.Locations:GetChildren()) do
if location.Name == "Island " .. index then
local distance = (location.Position - root.Position).Magnitude
if distance < 4500 and (not best or distance < bestDistance) then
best, bestDistance = location, distance
end
end
end
if best then
return best
end
end
end
while wait(_G.Raiding and Sec or 0.5) do
if _G.Raiding then
pcall(function()
local root = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
if not root or not plr.PlayerGui.Main.TopHUDList.RaidTimer.Visible then
return
end
local target, targetDistance
for _, mob in ipairs(workspace.Enemies:GetChildren()) do
local mobRoot = t9.Alive(mob) and mob:FindFirstChild("HumanoidRootPart")
local distance = mobRoot and (mobRoot.Position - root.Position).Magnitude
if distance and distance < 1500 and (not target or distance < targetDistance) then
target, targetDistance = mob, distance
end
end
if target then
repeat
t9.Kill(target, true)
task.wait()
until not _G.Raiding or not target.Parent or not t9.Alive(target)
return
end
local island = currentIsland(root)
if island then
_tp(island.CFrame * CFrame.new(0, 70, 0))
end
end)
end
end
end)
GRP_Raids_Dungeon_Event_Raiding:AddToggle("Auto_Awakening", {
Text = "Auto Awakening",
Default = false,
Callback = function(p308)
_G.Auto_Awakener = p308
end
})
spawn(function()
(function()
while wait(_G.Auto_Awakener and Sec or 0.5) do
pcall(function()
if _G.Auto_Awakener then
ReplicatedStorage2.Remotes.CommF_:InvokeServer("Awakener", "Check")
ReplicatedStorage2.Remotes.CommF_:InvokeServer("Awakener", "Awaken")
end
end)
end
end)()
end)
GRP_Raids_Dungeon_Event_Raiding:AddToggle("Auto_Teleport_To_Lab", {
Text = "Auto Teleport To Lab",
Default = false,
Callback = function(p309)
_G.TpLab = p309
if p309 then task.spawn(function() while _G.TpLab do
wait()
if _G.TpLab then
if World2 and _G.TpLab then
_tp(VoidRuntime.ButtonSpot(VoidRuntime.RaidButton()))
elseif World3 and _G.TpLab then
_tp(CFrame.lookAt(Vector3.new(-5046, 314, -2960), Vector3.new(-5055, 314, -2957)))
end
end
end end) end
end
})
GRP_Raids_Items_Law_Order_Sword = Raids_Sub_Items:AddLeftGroupbox("Items Law/Order Sword")
GRP_Raids_Items_Law_Order_Sword:AddButton({
Text = "Buy Microchip Law",
Func = function()
pcall(function() game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("BlackbeardReward", "Microchip", "2") end)
end
})
local lawButton = function()
return workspace.Map.CircleIsland.RaidSummon.Button.Main
end
local startLaw = function(isOn)
local button = lawButton()
if VoidRuntime.Nav.Goto(VoidRuntime.ButtonSpot(button), isOn) then
fireclickdetector(button.ClickDetector)
end
end
do
GRP_Raids_Items_Law_Order_Sword:AddButton({
Text = "Start Law Raids",
Func = function()
task.spawn(pcall, startLaw)
end
})
end
GRP_Raids_Items_Law_Order_Sword:AddToggle("Auto_Buy_Microchip_Law", {
Text = "Auto Buy Microchip Law",
Default = false,
Callback = function(p310)
getgenv().AutoBuyMicrochipLaw = p310
end
})
do
spawn(function()
while task.wait(1) do
if getgenv().AutoBuyMicrochipLaw then
pcall(function()
game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("BlackbeardReward", "Microchip", "2")
end)
end
end
end)
end
GRP_Raids_Items_Law_Order_Sword:AddToggle("Auto_Start_Law_Raids", {
Text = "Auto Start Law Raids",
Default = false,
Callback = function(p311)
getgenv().AutoStartLawRaids = p311
end
})
do
spawn(function()
while task.wait(1) do
if getgenv().AutoStartLawRaids and World2 and not VoidHelpers.nearestMob("Order", workspace.Enemies) then
pcall(startLaw, function() return getgenv().AutoStartLawRaids end)
task.wait(20) -- a raid that just started needs time to bring Order in
end
end
end)
end
GRP_Raids_Items_Law_Order_Sword:AddToggle("Auto_Kill_Law", {
Text = "Auto Kill Law",
Default = false,
Callback = function(p312)
_G.AutoLawKak = p312
end
})
do
spawn(function()
while wait(_G.AutoLawKak and Sec or 0.5) do
if _G.AutoLawKak and World2 then
pcall(function()
t9.FarmStep("Order", function() return _G.AutoLawKak end, nil, true)
end)
end
end
end)
end
GRP_Raids_Raids_Dungeons = Raids_Sub_Dungeon:AddLeftGroupbox("Raids Dungeons")
local LocalPlayer2 = game.Players.LocalPlayer
do
local dungeonShared = replicated:FindFirstChild("DungeonShared")
local Dungeon = { Difficulty = "Normal", Cards = {}, Destination = "Any" }
VoidRuntime.Dungeon = Dungeon
local RARITY = { Common = 1, Uncommon = 2, Rare = 3, Epic = 4, Legendary = 5 }
local cards = {} -- display name -> buff name
local rarities = {} -- buff name -> rarity rank
local cardNames = {}
pcall(function()
for name, card in pairs(require(dungeonShared.ExplorerBuffs).ExplorerBuffs) do
local display = tostring(card.DisplayName):gsub("<[^>]+>", "")
cards[display] = name
rarities[name] = RARITY[card.Rarity.Name] or 0
table.insert(cardNames, display)
end
table.sort(cardNames)
end)
local function pads()
local found = {}
for _, descendant in ipairs(workspace:GetDescendants()) do
if descendant.Name == "DungeonSettingsChanged" and descendant:IsA("RemoteEvent") then
table.insert(found, descendant.Parent)
end
end
return found
end
function Dungeon.PickCard(offers)
local best, bestScore
for _, offer in pairs(offers or {}) do
local score = (rarities[offer.buffName] or 0) + (Dungeon.Cards[offer.buffName] and 100 or 0)
if not bestScore or score > bestScore then
best, bestScore = offer.buffName, score
end
end
return best
end
GRP_Raids_Raids_Dungeons:AddToggle("Auto_Join_Dungeon", {
Text = "Auto Join Dungeon",
Default = false,
Callback = function(enabled)
_G.AutoJoinDungeon = enabled
end
})
GRP_Raids_Raids_Dungeons:AddDropdown("Dungeon_Difficulty", {
Text = "Dungeon Difficulty",
Values = { "Normal", "Hard", "Challenge" },
Default = "Normal",
Callback = function(difficulty)
Dungeon.Difficulty = difficulty
end
})
GRP_Raids_Raids_Dungeons:AddToggle("Auto_Farm_Dungeon", {
Text = "Auto Farm Dungeon",
Default = false,
Callback = function(enabled)
_G.AutoFarmDungeon = enabled
end
})
GRP_Raids_Raids_Dungeons:AddToggle("Auto_Dungeon_Exit", {
Text = "Auto Go To Next Floor",
Default = true,
Callback = function(enabled)
_G.AutoDungeonExit = enabled
end
})
_G.AutoDungeonExit = true
GRP_Raids_Raids_Dungeons:AddToggle("Auto_Dungeon_Card", {
Text = "Auto Select Card",
Default = false,
Callback = function(enabled)
_G.AutoDungeonCard = enabled
end
})
GRP_Raids_Raids_Dungeons:AddDropdown("Dungeon_Cards", {
Text = "Cards To Take First",
Values = cardNames,
Multi = true,
Default = {},
Callback = function(selected)
local chosen = {}
for key, value in pairs(selected or {}) do
local display = value == true and key or value
if cards[display] then
chosen[cards[display]] = true
end
end
Dungeon.Cards = chosen
end
})
GRP_Raids_Raids_Dungeons:AddButton({
Text = "Leave Dungeon / Back To Sea",
Func = function()
replicated.Modules.Net["RF/DungeonNPCNetworkFunction"]:InvokeServer("TeleportBack")
end
})
task.spawn(function()
local selector = dungeonShared and dungeonShared:WaitForChild("BuffSelector", 99999)
if not selector or not getcallbackvalue then
return
end
local original
while not original do
original = getcallbackvalue(selector, "OnClientInvoke")
task.wait(1)
end
selector.OnClientInvoke = function(offers)
local pick = _G.AutoDungeonCard and Dungeon.PickCard(offers)
return pick or original(offers)
end
end)
task.spawn(function()
while task.wait(2) do
if _G.AutoJoinDungeon then
pcall(function()
if workspace:GetAttribute("IsDungeonInstance") then
return
end
if not workspace:GetAttribute("IsDungeonHub") then
replicated.Modules.Net["RF/DungeonNPCNetworkFunction"]:InvokeServer("TeleportToDungeonHub", false)
task.wait(15)
return
end
local reference = plr:FindFirstChild("TeleporterPadObjectReference")
local pad = reference and reference.Value
if pad then
pad.DungeonSettingsChanged:FireServer("Difficulty", Dungeon.Difficulty)
task.wait(1)
pad.DungeonSettingsChanged:FireServer("Start")
task.wait(10)
return
end
local root = plr.Character.HumanoidRootPart
local nearest
local nearestDistance = math.huge
for _, candidate in ipairs(pads()) do
local distance = (candidate:GetPivot().Position - root.Position).Magnitude
if distance < nearestDistance then
nearest, nearestDistance = candidate, distance
end
end
if nearest then
_tp(nearest:GetPivot() * CFrame.new(0, 3, 0))
end
end)
end
end
end)
local clearSince
local function openDoor(root)
local current
local currentDistance = 1200
for _, room in ipairs(workspace.Map.Dungeon:GetChildren()) do
local center = room:FindFirstChild("Root")
local distance = center and (center.Position - root.Position).Magnitude
if distance and distance < currentDistance then
current, currentDistance = room, distance
end
end
local exit = current and current:FindFirstChild("ExitTeleporter")
local part = exit and exit:FindFirstChild("Root")
return part and part:FindFirstChildOfClass("TouchTransmitter") and part
end
local RETREAT_HEIGHT = 160
local retreating = false
local shooting = false
local function retreat(enemy)
local part = enemy.HumanoidRootPart
_tp(CFrame.new(part.Position + Vector3.new(0, RETREAT_HEIGHT, 0)))
if not shooting then
shooting = true
task.spawn(function()
pcall(VoidRuntime.Sail.Skills, part, function()
return retreating and _G.AutoFarmDungeon and t9.Alive(enemy)
end)
shooting = false
end)
end
end
local function nearestEnemy(root)
local nearest
local nearestDistance = 5000
for _, enemy in ipairs(workspace.Enemies:GetChildren()) do
local part = enemy:FindFirstChild("HumanoidRootPart")
local distance = part and t9.Alive(enemy) and (part.Position - root.Position).Magnitude
if distance and distance < nearestDistance then
nearest, nearestDistance = enemy, distance
end
end
return nearest
end
task.spawn(function()
while task.wait(_G.AutoFarmDungeon and 0 or 0.5) do
if _G.AutoFarmDungeon and workspace.Map:FindFirstChild("Dungeon") then
pcall(function()
local root = plr.Character.HumanoidRootPart
local enemy = nearestEnemy(root)
if enemy then
clearSince = nil
local humanoid = plr.Character:FindFirstChildOfClass("Humanoid")
local health = humanoid.Health / humanoid.MaxHealth
if health < 0.45 then
retreating = true
elseif health > 0.8 then
retreating = false
end
if retreating then
retreat(enemy)
else
t9.Kill(enemy, true)
end
return
end
clearSince = clearSince or os.clock()
local door = _G.AutoDungeonExit and os.clock() - clearSince > 2 and openDoor(root)
if door then
_tp(door.CFrame)
end
end)
end
end
end)
end
GRP_Combat_Combat_AimBot = t15.Combat:AddLeftGroupbox("Combat / AimBot")
do
local v1367 = GRP_Combat_Combat_AimBot:AddLabel("")
spawn(function()
(function()
while wait(2) do
pcall(function()
local v1368 = #game:GetService("Players"):GetPlayers()
if v1368 == 12 then
v1367:SetText("All Players : " .. v1368 .. " / 12 [Max]")
else
v1367:SetText("All Players : " .. v1368 .. " / 12")
end
end)
end
end)()
end)
end
do
local v1369 = GRP_Combat_Combat_AimBot:AddLabel("")
spawn(function()
while wait(0.5) do
local modes = {}
for flag, name in pairs({ AimMethod = "Skills", AimCam = "Camera", AimbotGun = "Guns" }) do
if _G[flag] then
table.insert(modes, name)
end
end
v1369:SetText("Aimbot : " .. (#modes > 0 and table.concat(modes, ", ") or "Off"))
end
end)
end
do
local t47 = {}
local Players2 = game:GetService("Players")
for _, child in pairs(Players2:GetChildren()) do
table.insert(t47, child.Name)
end
local selDropdown = GRP_Combat_Combat_AimBot:AddDropdown("Select_Players", {
Text = "Select Players",
Values = t47,
Default = 1,
Callback = function(p318)
_G.PlayersList = p318
end
})
local function refreshPlayersDropdown()
local names = {}
for _, child in pairs(Players2:GetChildren()) do
table.insert(names, child.Name)
end
local picked = _G.PlayersList
if picked and not table.find(names, picked) then
_G.PlayersList = nil
pcall(function()
selDropdown:Set(nil, true)
end)
selDropdown:SetOptions(names, { KeepSelection = false, Silent = true })
else
pcall(function()
selDropdown:SetOptions(names)
end)
end
end
VoidRuntime.Connect(Players2.PlayerAdded, function()
task.spawn(refreshPlayersDropdown)
end)
VoidRuntime.Connect(Players2.PlayerRemoving, function()
task.defer(refreshPlayersDropdown)
end)
spawn(function()
while task.wait(5) do
pcall(refreshPlayersDropdown)
end
end)
end
GRP_Combat_Combat_AimBot:AddToggle("Teleport_To_Select_Players", {
Text = "Teleport To Select Players",
Default = false,
Callback = function(p319)
_G.TpPly = p319
spawn(function()
pcall(function()
while _G.TpPly do
wait()
local target = _G.PlayersList and game:GetService("Players"):FindFirstChild(_G.PlayersList)
if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
_tp(target.Character.HumanoidRootPart.CFrame)
end
end
end)
end)
end
})
GRP_Combat_Combat_AimBot:AddToggle("Spectate_Select_Players", {
Text = "Spectate Select Players",
Default = false,
Callback = function(p320)
SpectatePlys = p320
spawn(function()
(function()
repeat
task.wait(0.1)
if _G.PlayersList then
if game:GetService("Players"):FindFirstChild(_G.PlayersList) then
workspace.Camera.CameraSubject = game:GetService("Players"):FindFirstChild(_G.PlayersList).Character.Humanoid
end
end
until not SpectatePlys
end)()
workspace.Camera.CameraSubject = LocalPlayer2.Character.Humanoid
end)
end
})
do
GRP_Combat_Combat_AimBot:AddDropdown("Select_Aim_Method", {
Text = "Select Aim Method",
Values = {
"Aim Player",
"Nearest Aim"
},
Default = 1,
Callback = function(p321)
ABmethod = p321
end
})
end
GRP_Combat_Combat_AimBot:AddToggle("Aimbot_Method_Skills", {
Text = "Aimbot Method Skills",
Default = false,
Callback = function(p322)
_G.AimMethod = p322
end
})
GRP_Combat_Combat_AimBot:AddToggle("Aimbot_Guns", {
Text = "Aimbot Guns",
Default = false,
Callback = function(enabled)
_G.AimbotGun = enabled
end
})
GRP_Combat_Combat_AimBot:AddToggle("Aimbot_Camera_Closet_Players", {
Text = "Aimbot Camera",
Default = false,
Callback = function(enabled)
_G.AimCam = enabled
end
})
do
local Aim = { Radius = 150, Speed = 12 }
VoidRuntime.Aim = Aim
GRP_Combat_Combat_AimBot:AddSlider({
Text = "Camera Aim Speed",
Flag = "Aim_Speed",
Min = 1,
Max = 40,
Default = 12,
Rounding = 0,
Callback = function(value)
Aim.Speed = value
end
})
GRP_Combat_Combat_AimBot:AddToggle("Aim_FOV_Circle", {
Text = "FOV Circle (only aim inside it)",
Default = false,
Callback = function(enabled)
Aim.UseCircle = enabled
end
})
GRP_Combat_Combat_AimBot:AddSlider({
Text = "FOV Circle Size (pixels)",
Flag = "Aim_FOV_Radius",
Min = 30,
Max = 500,
Default = 150,
Rounding = 0,
Callback = function(value)
Aim.Radius = value
end
})
local function hostileRoot(player)
local character = player ~= plr and player.Character
local humanoid = character and character:FindFirstChildOfClass("Humanoid")
local allies = plr.Team and plr.Team.Name == "Marines" and player.Team == plr.Team
return humanoid and humanoid.Health > 0 and not allies and character:FindFirstChild("HumanoidRootPart")
end
local function screenCenter(camera)
return Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
end
function Aim.Target()
if ABmethod == "Aim Player" then
local player = _G.PlayersList and Players:FindFirstChild(_G.PlayersList)
return player and hostileRoot(player)
end
local camera = workspace.CurrentCamera
local origin = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
local best
local bestScore = math.huge
for _, player in ipairs(origin and Players:GetPlayers() or {}) do
local root = hostileRoot(player)
local score
if root and Aim.UseCircle then
local point = camera:WorldToViewportPoint(root.Position)
local offset = (Vector2.new(point.X, point.Y) - screenCenter(camera)).Magnitude
score = point.Z > 0 and offset <= Aim.Radius and offset
elseif root then
score = (root.Position - origin.Position).Magnitude
end
if score and score < bestScore then
best, bestScore = root, score
end
end
return best
end
local gui = Instance.new("ScreenGui")
gui.Name = "VantaHubFov"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.Enabled = false
gui.Parent = gethui and gethui() or game:GetService("CoreGui")
local circle = Instance.new("Frame")
circle.AnchorPoint = Vector2.new(0.5, 0.5)
circle.Position = UDim2.fromScale(0.5, 0.5)
circle.BackgroundTransparency = 1
circle.Parent = gui
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(1, 0)
corner.Parent = circle
local outline = Instance.new("UIStroke")
outline.Color = Color3.new(1, 1, 1)
outline.Thickness = 1.5
outline.Parent = circle
VoidRuntime.FovGui = gui
local wasAiming = false
VoidRuntime.Connect(game:GetService("RunService").RenderStepped, function(deltaTime)
gui.Enabled = Aim.UseCircle == true
circle.Size = UDim2.fromOffset(Aim.Radius * 2, Aim.Radius * 2)
local aiming = _G.AimMethod or _G.AimCam or _G.AimbotGun
local ok, target = pcall(Aim.Target)
target = aiming and ok and target or nil
Aim.GunPart = _G.AimbotGun and target or nil
if _G.AimMethod then
MousePos = target and target.Position
wasAiming = true
elseif wasAiming then
MousePos = nil
wasAiming = false
end
if _G.AimCam and target then
local camera = workspace.CurrentCamera
local goal = CFrame.lookAt(camera.CFrame.Position, target.Position)
camera.CFrame = camera.CFrame:Lerp(goal, 1 - math.exp(-deltaTime * Aim.Speed))
end
end)
local controller = replicated:FindFirstChild("Controllers") and replicated.Controllers:FindFirstChild("CombatController")
local ok, assist = pcall(function()
return require(controller.AimAssist)
end)
if ok and type(assist) == "table" and assist.getTargetInfo then
local original = getgenv().VoidAimAssist or assist.getTargetInfo
getgenv().VoidAimAssist = original
assist.getTargetInfo = function(...)
local part = VoidRuntime.Active and (Aim.ShootPart or Aim.GunPart)
if part and part.Parent then
return { Part = part, Position = part.Position, ScreenDistance = 0, WorldDistance = 0, Strength = 1, Score = 0 }
end
return original(...)
end
end
local lastShot = setmetatable({}, { __mode = "k" })
function Aim.ShootGun(part)
local gun = plr.Character and plr.Character:FindFirstChildOfClass("Tool")
if not gun or gun.ToolTip ~= "Gun" or not controller then
return false
end
if gun:GetAttribute("IsReloading_Client") then
if os.clock() - (lastShot[gun] or 0) < 3 then
return false
end
gun:SetAttribute("IsReloading_Client", nil)
gun.Enabled = true
end
lastShot[gun] = os.clock()
Aim.ShootPart = part
pcall(function()
require(controller):Attack(gun, { UserInputType = Enum.UserInputType.MouseButton1, UserInputState = Enum.UserInputState.End })
end)
Aim.ShootPart = nil
return true
end
end
GRP_Combat_Quests_Players = t15.Combat:AddLeftGroupbox("Quests Players")
do
GRP_Combat_Quests_Players:AddButton({
Text = "Get player quests",
Func = function()
pcall(function() game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("PlayerHunter") end)
end
})
end
do
GRP_Combat_Quests_Players:AddToggle("Auto_Get_PlayerQuest", {
Text = "Auto Get PlayerQuest",
Default = false,
Callback = function(p324)
_G.AutoReceivePlayerQuest = p324
end
})
end
spawn(function()
while task.wait(1) do
if _G.AutoReceivePlayerQuest then
local exitTo
repeat
pcall(function()
game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("PlayerHunter")
end)
exitTo = nil
while task.wait(1) do
if _G.AutoReceivePlayerQuest then
exitTo = 1
break
end
end
until exitTo ~= 1
return
end
end
end)
do
GRP_Combat_Quests_Players:AddToggle("Auto_Kill_Player_Quest", {
Text = "Auto Kill Player Quest",
Default = false,
Callback = function(p325)
_G.AutoPlayerHunter = p325
end
})
end
spawn(function()
(function()
while task.wait(_G.AutoPlayerHunter and 0 or 0.5) do
if _G.AutoPlayerHunter then
if game.Players.LocalPlayer.PlayerGui.Main.Quest.Visible == false then
task.wait(0.5)
game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("PlayerHunter")
else
for _, child in pairs(game:GetService("Workspace").Characters:GetChildren()) do
if string.find(game.Players.LocalPlayer.PlayerGui.Main.Quest.Container.QuestTitle.Title.Text, child.Name) then
(function()
repeat
task.wait()
if AutoHaki then
AutoHaki()
end
if EquipWeapon then
EquipWeapon(_G.SelectWeapon)
end
Useskill = true
_tp(child.HumanoidRootPart.CFrame * CFrame.new(1, 7, 3))
child.HumanoidRootPart.Size = Vector3.new(60, 60, 60)
game:GetService("VirtualUser"):CaptureController()
game:GetService("VirtualUser"):Button1Down(Vector2.new(1280, 672))
until _G.AutoPlayerHunter == false or child.Humanoid.Health <= 0
end)()
Useskill = false
game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("AbandonQuest")
end
end
end
end
end
end)()
end)
do
GRP_Combat_Quests_Players:AddToggle("Auto_Enable_PvP", {
Text = "Auto Enable PvP",
Default = false,
Callback = function(p326)
_G.AutoPvP = p326
end
})
end
spawn(function()
while task.wait(0.5) do
if _G.AutoPvP then
local PlayerGui = game.Players.LocalPlayer.PlayerGui
if PlayerGui and PlayerGui.Main then
if PlayerGui.Main:FindFirstChild("PvpDisabled") and PlayerGui.Main.PvpDisabled.Visible then
pcall(function()
game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("EnablePvp")
end)
end
end
end
end
end)
do
GRP_Combat_Quests_Players:AddToggle("Auto_Safe_Mode", {
Text = "Auto Safe Mode",
Default = false,
Callback = function(p327)
_G.SafeMode = p327
end
})
end
spawn(function()
(function()
while task.wait(_G.SafeMode and 0.1 or 0.5) do
if _G.SafeMode then
local Character = game.Players.LocalPlayer.Character
if Character then
local exitTo2
;(function()
repeat
local HumanoidRootPart = Character:FindFirstChild("HumanoidRootPart")
exitTo2 = nil
;(function()
while true do
if HumanoidRootPart then
_tp(HumanoidRootPart.CFrame * CFrame.new(0, 1000, 0))
end
local exitTo
;(function()
while task.wait(_G.SafeMode and 0.1 or 0.5) do
if _G.SafeMode then
exitTo = 1
break
end
end
end)()
if exitTo ~= 1 then
break
end
Character = game.Players.LocalPlayer.Character
HumanoidRootPart = Character
if HumanoidRootPart then
exitTo2 = 1
break
end
end
end)()
until exitTo2 ~= 1
end)()
return
end
end
end
end)()
end)
GRP_Combat_LocalPlayer_Settings = t15.Combat:AddLeftGroupbox("LocalPlayer Settings")
do
local Players2 = game:GetService("Players")
game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local LocalPlayer3 = Players2.LocalPlayer
local u1398 = false
local n10 = 50
local connection
local t48 = {
f = 0,
b = 0,
l = 0,
r = 0
}
local BodyGyro
local BodyVelocity
local function v1404()
local function v1405()
local Character = LocalPlayer3.Character
if not Character then
return
end
local Humanoid = Character:FindFirstChildOfClass("Humanoid")
if not Humanoid then
return
end
local MoveDirection = Humanoid.MoveDirection
t48.f = 0
t48.b = 0
t48.l = 0
t48.r = 0
if MoveDirection.Z < -0.1 then
t48.f = 1
elseif MoveDirection.Z > 0.1 then
t48.b = 1
end
if MoveDirection.X < -0.1 then
t48.l = 1
elseif MoveDirection.X > 0.1 then
t48.r = 1
end
end
local connection2
connection2 = RunService.Heartbeat:Connect((function()
if u1398 then
v1405()
elseif connection2 then
connection2:Disconnect()
end
end))
end
local function v1410(p328)
u1398 = p328
if u1398 then
if not LocalPlayer3.Character then
return
end
local Humanoid = LocalPlayer3.Character:FindFirstChildOfClass("Humanoid")
local Torso
if LocalPlayer3.Character:FindFirstChild("Torso") then
Torso = LocalPlayer3.Character.Torso
else
Torso = LocalPlayer3.Character.UpperTorso
end
if not Humanoid or not Torso then
return
end
for _, descendant in ipairs(LocalPlayer3.Character:GetDescendants()) do
if descendant:IsA("BasePart") then
descendant.CanCollide = false
descendant.Massless = true
end
end
LocalPlayer3.Character.DescendantAdded:Connect(function(descendant)
if u1398 and descendant:IsA("BasePart") then
descendant.CanCollide = false
descendant.Massless = true
end
end)
BodyGyro = Instance.new("BodyGyro", Torso)
BodyGyro.P = 90000
BodyGyro.maxTorque = Vector3.new(9e9, 9e9, 9e9)
BodyGyro.cframe = Torso.CFrame
BodyVelocity = Instance.new("BodyVelocity", Torso)
BodyVelocity.velocity = Vector3.new(0, 0, 0)
BodyVelocity.maxForce = Vector3.new(9e9, 9e9, 9e9)
Humanoid.PlatformStand = true
v1404()
connection = RunService.Heartbeat:Connect((function()
if not u1398 or not LocalPlayer3.Character then
return
end
for _, descendant in ipairs(LocalPlayer3.Character:GetDescendants()) do
if descendant:IsA("BasePart") and descendant.CanCollide then
descendant.CanCollide = false
end
end
if t48.l + t48.r == 0 and t48.f + t48.b == 0 then
BodyVelocity.velocity = Vector3.new(0, 0, 0)
else
BodyVelocity.velocity = (workspace.CurrentCamera.CoordinateFrame.lookVector * (t48.f + t48.b) + (workspace.CurrentCamera.CoordinateFrame * CFrame.new(t48.l + t48.r, (t48.f + t48.b) * 0.2, 0).p - workspace.CurrentCamera.CoordinateFrame.p)) * n10
end
BodyGyro.cframe = workspace.CurrentCamera.CoordinateFrame
end))
else
if connection then
connection:Disconnect()
connection = nil
end
if LocalPlayer3.Character then
local Humanoid = LocalPlayer3.Character:FindFirstChildOfClass("Humanoid")
if Humanoid then
Humanoid.PlatformStand = false
end
for _, descendant in ipairs(LocalPlayer3.Character:GetDescendants()) do
if descendant:IsA("BasePart") then
descendant.CanCollide = true
descendant.Massless = false
end
end
if BodyGyro then
BodyGyro:Destroy()
end
if BodyVelocity then
BodyVelocity:Destroy()
end
end
t48 = {
f = 0,
b = 0,
l = 0,
r = 0
}
end
end
local function v1420(p329)
n10 = p329
end
GRP_Combat_LocalPlayer_Settings:AddToggle("Enable_Fly", {
Text = "Enable Fly",
Default = false,
Callback = function(p330)
v1410(p330)
end
})
GRP_Combat_LocalPlayer_Settings:AddSlider({
Text = "Speed Fly Mode",
Min = 10,
Max = 200,
Default = 50,
Rounding = 0,
Callback = function(p331)
v1420(p331)
end
})
end
GRP_Combat_LocalPlayer_Settings:AddToggle("Dash_No_Cooldown", {
Text = "Dash No Cooldown",
Default = false,
Callback = function(p332)
getgenv().DodgeNoCD = p332
end
})
do
local function v1421()
local Dodge = game.Players.LocalPlayer.Character:WaitForChild("Dodge")
local v1423, v1424 = getgc()
for _, v1 in next, v1423, v1424 do
if typeof(v1) == "function" and getfenv(v1).script == Dodge then
local next_ = next
local v1428, v1429 = getupvalues(v1)
for k, v2 in next_, v1428, v1429 do
if tostring(v2) == "0.4" then
setupvalue(v1, k, 0)
end
end
end
end
end
end
do
GRP_Combat_LocalPlayer_Settings:AddToggle("Instance_Mink_V3_[_INF_]", {
Text = "Instance Mink V3 [ INF ]",
Default = false,
Callback = function(p333)
InfAblities = p333
end
})
end
spawn(function()
(function()
while wait(0.2) do
pcall(function()
if InfAblities then
if not LocalPlayer2.Character.HumanoidRootPart:FindFirstChild("Agility") then
local clone = ReplicatedStorage2.FX.Agility:Clone()
clone.Name = "Agility"
clone.Parent = LocalPlayer2.Character.HumanoidRootPart
end
else
local agility = LocalPlayer2.Character and LocalPlayer2.Character:FindFirstChild("HumanoidRootPart") and LocalPlayer2.Character.HumanoidRootPart:FindFirstChild("Agility")
if agility then
agility:Destroy()
end
end
end)
end
end)()
end)
do
GRP_Combat_LocalPlayer_Settings:AddToggle("Instance_Energy_[_INF_]", {
Text = "Instance Energy [ INF ]",
Default = false,
Callback = function(p334)
infEnergy = p334
if p334 then
getInfinity_Ability("Energy", infEnergy)
end
end
})
end
GRP_Combat_LocalPlayer_Settings:AddToggle("Instance_Soru_[_INF_]", {
Text = "Instance Soru [ INF ]",
Default = false,
Callback = function(p335)
_G.InfSoru = p335
if p335 then
getInfinity_Ability("Soru", _G.InfSoru)
end
end
})
do
GRP_Combat_LocalPlayer_Settings:AddToggle("Instance_Observation_Range_[_INF_]", {
Text = "Instance Observation Range [ INF ]",
Default = false,
Callback = function(p336)
_G.InfiniteObRange = p336
if p336 then
getInfinity_Ability("Observation", _G.InfiniteObRange)
end
end
})
end
GRP_Combat_LocalPlayer_Settings:AddToggle("Ignore_Same_Teams", {
Text = "Ignore Same Teams",
Default = false,
Callback = function(p337)
_G.NoAimTeam = p337
end
})
do
GRP_Combat_LocalPlayer_Settings:AddToggle("Accept_Allies", {
Text = "Accept Allies",
Default = false,
Callback = function(p338)
_G.AcceptAlly = p338
end
})
end
spawn(function()
(function()
while wait(_G.AcceptAlly and Sec or 0.5) do
if _G.AcceptAlly then
pcall(function()
for _, child in pairs(ply:GetChildren()) do
if child.Name ~= LocalPlayer2.Name and child:FindFirstChild("Humanoid") and child:FindFirstChild("HumanoidRootPart") then
ReplicatedStorage2:WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer("AcceptAlly", child.Name)
end
end
end)
end
end
end)()
end)
GRP_Travel_Travel_Worlds = t15.Travel:AddLeftGroupbox("Travel - Worlds")
do
GRP_Travel_Travel_Worlds:AddButton({
Text = "Travel East Blue (World 1)",
Func = function()
pcall(function() game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("TravelMain") end)
end
})
end
do
GRP_Travel_Travel_Worlds:AddButton({
Text = "Travel Dressrosa (World 2)",
Func = function()
pcall(function() game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("TravelDressrosa") end)
end
})
end
do
GRP_Travel_Travel_Worlds:AddButton({
Text = "Travel Zou (World 3)",
Func = function()
pcall(function() game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("TravelZou") end)
end
})
end
GRP_Travel_Travel_Island = t15.Travel:AddLeftGroupbox("Travel - Island")
Location = {}
do
local HIDDEN = {
["Sea"] = true, ["Sealed Cavern"] = true, ["Sea of Treats"] = true, ["Heavenly Dimension"] = true, ["Hell Dimension"] = true,
["Friendly Arena"] = true, ["Ancient Clock"] = true, ["Secret Temple"] = true
}
local BY_SPAWN = {
["Peanut Island"] = "Peanut Scout", ["Ice Cream Island"] = "Ice Cream Chef", ["Cake Island"] = "Cookie Crafter",
["Chocolate Island"] = "Cocoa Warrior"
}
local BY_NPC = {
["Peanut Island"] = "Peanut Quest Giver", ["Ice Cream Island"] = "Ice Cream Quest Giver", ["Cake Island"] = "Cake Quest Giver 1",
["Chocolate Island"] = "Chocolate Quest Giver 1"
}
local function npcSpot(start)
for _, folder in ipairs({ workspace.NPCs, replicated.NPCs }) do
for _, npc in ipairs(folder:GetChildren()) do
if npc:IsA("Model") and npc.Name:sub(1, #start) == start then
return CFrame.new(npc:GetPivot().Position + Vector3.new(0, 4, 0))
end
end
end
end
local function markSpot(name)
local start = BY_SPAWN[name] .. " ["
for _, mark in ipairs(workspace._WorldOrigin.EnemySpawns:GetChildren()) do
if mark:IsA("BasePart") and mark.Name:sub(1, #start) == start then
return CFrame.new(mark.Position + Vector3.new(0, 5, 0))
end
end
end
local seen = {}
for _, child in ipairs(workspace._WorldOrigin.Locations:GetChildren()) do
if not seen[child.Name] and not HIDDEN[child.Name] and child:GetAttribute("Group") == "Island" and not child.Name:find("^Trial of") then
seen[child.Name] = true
table.insert(Location, child.Name)
end
end
for name, npc in pairs(BY_NPC) do
if not seen[name] and (npcSpot(npc) or markSpot(name)) then
table.insert(Location, name)
end
end
if not seen["North Pole"] and replicated.Remotes:FindFirstChild("ChristmasEvent") then
table.insert(Location, "North Pole")
end
table.sort(Location)
VoidRuntime.IslandSpot = function(name, landingSpot)
if name == "North Pole" and VoidRuntime.Christmas and VoidRuntime.Christmas.Spot then
local ok, spot = pcall(VoidRuntime.Christmas.Spot, "Santa Claus")
if ok then
return CFrame.new(spot)
end
end
if BY_NPC[name] then
return npcSpot(BY_NPC[name]) or markSpot(name)
end
local location = workspace._WorldOrigin.Locations:FindFirstChild(name or "")
return location and landingSpot(location)
end
end
do
Travelllll = GRP_Travel_Travel_Island:AddDropdown("Select_Travelling", {
Text = "Select Travelling",
Values = Location,
Default = 1,
Callback = function(p339)
_G.Island = p339
end
})
end
local function landingSpot(location)
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Include
params.FilterDescendantsInstances = { workspace.Map }
if not workspace:Raycast(location.Position, Vector3.new(0, -400, 0), params) then
local best, bestDistance = nil, 1500
for _, folder in ipairs({ workspace.NPCs, ReplicatedStorage2.NPCs }) do
for _, npc in ipairs(folder:GetChildren()) do
local distance = npc.Name == "Set Home Point" and (npc:GetPivot().Position - location.Position).Magnitude
if distance and distance < bestDistance then
best, bestDistance = npc, distance
end
end
end
if best then
return CFrame.new(best:GetPivot().Position + Vector3.new(0, 4, 0))
end
end
return location.CFrame * CFrame.new(0, 30, 0)
end
do
GoIsland = GRP_Travel_Travel_Island:AddToggle("Auto_Travel", {
Text = "Auto Travel",
Default = false,
Callback = function(p340)
_G.Teleport = p340
if p340 then
task.spawn(function()
local goal = VoidRuntime.IslandSpot(_G.Island, landingSpot)
while goal and _G.Teleport and VoidRuntime.Active ~= false do
if VoidRuntime.Nav.Goto(goal, function() return _G.Teleport end, 240) then
break
end
task.wait(0.5)
end
if _G.Teleport then
VoidRuntime.Nav.Release()
GoIsland:Set(false)
end
end)
end
end
})
end
GRP_Travel_Travel_Island:AddSlider({
Text = "Fly Speed (studs per second)",
Flag = "Fly_Speed",
Min = 100,
Max = 350,
Default = 150,
Rounding = 0,
Callback = function(speed)
getgenv().TweenSpeedFar = speed
end
})
GRP_Travel_Travel_Portal = t15.Travel:AddLeftGroupbox("Travel - Portal")
if World1 then
Location_Portal = {
"Sky",
"UnderWater"
}
elseif World2 then
Location_Portal = {
"SwanRoom",
"Cursed Ship"
}
elseif World3 then
Location_Portal = {
"Castle On The Sea",
"Mansion Cafe",
"Hydra Teleport",
"Canvendish Room",
"Temple of Time"
}
end
PortalTP = GRP_Travel_Travel_Portal:AddDropdown("Select_Portal", {
Text = "Select Portal",
Values = Location_Portal,
Default = 1,
Callback = function(p341)
_G.Island_PT = p341
end
})
do
local WALK_IN = {
["SwanRoom"] = CFrame.new(2285, 15, 890),
["Cursed Ship"] = CFrame.new(923, 126, 32890),
["Castle On The Sea"] = CFrame.new(-5036, 315, -3179),
["Mansion Cafe"] = CFrame.new(-12462, 375, -7552),
["Hydra Teleport"] = CFrame.new(5657.9, 1013.1, -335.5),
["Canvendish Room"] = CFrame.new(5314.5, 22.6, -127.1),
["Temple of Time"] = CFrame.new(28286, 14897, 103)
}
GRP_Travel_Travel_Portal:AddButton({
Text = "Teleport To Portal",
Func = function()
task.spawn(function()
if not World1 then
VoidRuntime.Nav.Goto(WALK_IN[_G.Island_PT or Location_Portal[1]])
return
end
local selection = _G.Island_PT or "UnderWater"
local PORTALS = {
["UnderWater"] = {
src = Vector3.new(4050, -2, -1815),          -- whirlpool Entrance
dst = Vector3.new(61163.85, 11.68, 1819.78), -- city EntrancePoint
},
["Sky"] = {
src = Vector3.new(-4209, 1089, -374),         -- sky portal Entrance
dst = Vector3.new(-6024, 5469, 2203),        -- Upper Skylands EntrancePoint
},
["Cursed Ship"]       = { key = "Cursed" },
["SwanRoom"]          = { key = "Swan" },
["Castle On The Sea"] = { key = "Castle", sea3gate = true },
["Mansion Cafe"]     = { key = "Mansion", sea3gate = true },
["Hydra Teleport"]   = { key = "Hydra", sea3gate = true },
["Canvendish Room"]  = { key = "Canvendish" },
["Temple of Time"]   = { key = "Temple", sea3gate = true },
}
local function findPart(name, hint, maxDist)
local map = workspace:FindFirstChild("Map")
if not map then return nil end
local best, bd = nil, maxDist or 400
for _, d in ipairs(map:GetDescendants()) do
if d:IsA("BasePart") and d.Name == name then
local dist = (d.Position - hint).Magnitude
if dist < bd then best, bd = d, dist end
end
end
return best
end
local function findLocation(key)
local wo = workspace:FindFirstChild("_WorldOrigin")
local locs = wo and wo:FindFirstChild("Locations")
if not locs then return nil end
local keyL = tostring(key):lower()
for _, l in ipairs(locs:GetChildren()) do
if l.Name:lower():find(keyL, 1, true) then
local p = l:IsA("BasePart") and l.Position
if not p and l.PrimaryPart then p = l.PrimaryPart.Position end
if not p then
for _, d in ipairs(l:GetDescendants()) do
if d:IsA("BasePart") then p = d.Position break end
end
end
if p then return p end
end
end
return nil
end
local conf = PORTALS[selection] or PORTALS["UnderWater"]
local approach, arrival, entrancePos
if conf.src and conf.dst then
local ent = findPart("Entrance", conf.src, 250)
local arr = findPart("EntrancePoint", conf.dst, 250)
entrancePos = ent and ent.Position or conf.src
approach = entrancePos + Vector3.new(-50, 6, 0)
arrival = arr and arr.Position or conf.dst
else
local area = findLocation(conf.key or selection)
if not area then
_G.RequestEntranceStatus = "Could not find the " .. selection .. " area in this sea"
return
end
local function findPad(hint, maxDist)
local map = workspace:FindFirstChild("Map")
if not map then return nil end
local best, bd = nil, maxDist or 4000
for _, d in ipairs(map:GetDescendants()) do
if d:IsA("BasePart") then
local n = d.Name:lower()
local isPad = n == "entrance" or n == "entrancepoint"
or n:find("teleport", 1, true) or n:find("entrancetouch", 1, true)
or n:find("plates_", 1, true)
local dist = (d.Position - hint).Magnitude
if isPad and dist < bd then
best, bd = d, dist
end
end
end
return best, bd
end
local unlockOK = true
pcall(function()
local unl = ReplicatedStorage2.Remotes.CommF_:InvokeServer("GetUnlockables")
if type(unl) == "table" and conf.sea3gate and unl.DefeatedIndraTrueForm ~= true then
unlockOK = false
end
end)
if not unlockOK then
_G.RequestEntranceStatus = "Blocked by the GAME: defeat Rip Indra's True Form to unlock Third Sea portals"
return
end
local ent, entDist = findPad(area, 4000)
if not ent then
_G.RequestEntranceStatus = "No " .. selection .. " portal pad found in this sea (area is ~" .. math.floor((area - (plr.Character and plr.Character.PrimaryPart and plr.Character.PrimaryPart.Position or area)).Magnitude) .. " studs away)"
return
end
entrancePos = ent.Position
approach = entrancePos + Vector3.new(0, 6, 0)
arrival = ent.Position -- the pad itself carries the game's own wiring
_G.RequestEntranceStatus = "Found " .. selection .. " pad: " .. ent.Name .. " (" .. math.floor(entDist) .. " studs from the area)"
end
_G.RequestEntranceTravel = true
_G.RequestEntranceStatus = "Traveling to " .. selection .. " entrance"
_G.RequestEntranceResult = nil
local ok, err = pcall(function()
local root = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
if not root then
_G.RequestEntranceStatus = "No character"
return
end
local tween = _tp(CFrame.new(approach))
if not tween then
_G.RequestEntranceStatus = "Travel failed"
return
end
pcall(function()
VoidRuntime.Nav.WaitTween(tween)
end)
root = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
if not root or (root.Position - approach).Magnitude > 120 then
_G.RequestEntranceStatus = "Could not reach the entrance"
return
end
_G.RequestEntranceStatus = "Requesting entrance: " .. selection
local ok2, res = pcall(function()
return ReplicatedStorage2.Remotes.CommF_:InvokeServer("requestEntrance", arrival)
end)
_G.RequestEntranceResult = tostring(res)
task.wait(1)
root = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
local entered = root and (root.Position - arrival).Magnitude < 300
if not entered and tostring(res) == "nil" then
_G.RequestEntranceStatus = "Remote rejected - touching the pad (game handler)"
local rootT = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
if rootT then
rootT.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
rootT.CFrame = CFrame.new(entrancePos)
end
task.wait(0.4)
local rootT2 = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
if rootT2 then
rootT2.CFrame = CFrame.new(entrancePos + Vector3.new(0, 2, 0))
end
task.wait(2)
root = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
entered = root and (root.Position - arrival).Magnitude < 300
end
_G.RequestEntranceStatus = (entered and "Entered " or "Failed to enter ") .. selection
end)
if not ok then
_G.RequestEntranceStatus = "Error: " .. tostring(err):sub(1, 150)
end
_G.RequestEntranceTravel = false
end)
end
})
end
GRP_Travel_Travel_NPCs = t15.Travel:AddLeftGroupbox("Travel - NPCs")
for _, child in pairs(ReplicatedStorage2.NPCs:GetChildren()) do
table.insert(NPCList, child.Name)
end
do
NPCsPos = GRP_Travel_Travel_NPCs:AddDropdown("Select_NPCs", {
Text = "Select NPCs",
Values = NPCList,
Default = 1,
Callback = function(p342)
_G.SelectedNPC = p342
end
})
end
do
GoNPCs = GRP_Travel_Travel_NPCs:AddToggle("Auto_Tween_to_NPC", {
Text = "Auto Tween to NPC",
Default = false,
Callback = function(p343)
_G.TPNpc = p343
end
})
end
spawn(function()
(function()
while wait(_G.TPNpc and Sec or 0.5) do
if _G.TPNpc == true then
pcall(function()
local want = _G.SelectedNPC
if type(want) ~= "string" then return end
local npc
local wn = workspace:FindFirstChild("NPCs")
if wn then npc = wn:FindFirstChild(want) end
npc = npc or ReplicatedStorage2.NPCs:FindFirstChild(want)
local hrp = npc and (npc:FindFirstChild("HumanoidRootPart") or npc.PrimaryPart)
if hrp then _tp(hrp.CFrame) end
end)
end
end
end)()
end)
GRP_Shop_Shop_Options = t15.Shop:AddLeftGroupbox("Shop Options")
GRP_Shop_Shop_Options:AddButton({
Text = "Buy Buso",
Func = function()
ReplicatedStorage2.Remotes.CommF_:InvokeServer("BuyHaki", "Buso")
end
})
do
GRP_Shop_Shop_Options:AddButton({
Text = "Buy Geppo",
Func = function()
ReplicatedStorage2.Remotes.CommF_:InvokeServer("BuyHaki", "Geppo")
end
})
end
GRP_Shop_Shop_Options:AddButton({
Text = "Buy Soru",
Func = function()
ReplicatedStorage2.Remotes.CommF_:InvokeServer("BuyHaki", "Soru")
end
})
GRP_Shop_Shop_Options:AddButton({
Text = "Buy Ken",
Func = function()
ReplicatedStorage2.Remotes.CommF_:InvokeServer("KenTalk", "Buy")
end
})
GRP_Shop_Fighting_Style = t15.Shop:AddLeftGroupbox("Fighting - Style")
do
GRP_Shop_Fighting_Style:AddButton({
Text = "Buy Black Leg",
Func = function()
ReplicatedStorage2.Remotes.CommF_:InvokeServer("BuyBlackLeg")
end
})
end
GRP_Shop_Fighting_Style:AddButton({
Text = "Buy Electro",
Func = function()
ReplicatedStorage2.Remotes.CommF_:InvokeServer("BuyElectro")
end
})
GRP_Shop_Fighting_Style:AddButton({
Text = "Buy Fishman Karate",
Func = function()
ReplicatedStorage2.Remotes.CommF_:InvokeServer("BuyFishmanKarate")
end
})
do
GRP_Shop_Fighting_Style:AddButton({
Text = "Buy DragonClaw",
Func = function()
ReplicatedStorage2.Remotes.CommF_:InvokeServer("BlackbeardReward", "DragonClaw", "2")
end
})
end
do
GRP_Shop_Fighting_Style:AddButton({
Text = "Buy Superhuman",
Func = function()
ReplicatedStorage2.Remotes.CommF_:InvokeServer("BuySuperhuman")
end
})
end
GRP_Shop_Fighting_Style:AddButton({
Text = "Buy Death Step",
Func = function()
ReplicatedStorage2.Remotes.CommF_:InvokeServer("BuyDeathStep")
end
})
do
GRP_Shop_Fighting_Style:AddButton({
Text = "Buy Sharkman Karate",
Func = function()
ReplicatedStorage2.Remotes.CommF_:InvokeServer("BuySharkmanKarate")
end
})
end
do
GRP_Shop_Fighting_Style:AddButton({
Text = "Buy ElectricClaw",
Func = function()
ReplicatedStorage2.Remotes.CommF_:InvokeServer("BuyElectricClaw")
end
})
end
GRP_Shop_Fighting_Style:AddButton({
Text = "Buy DragonTalon",
Func = function()
ReplicatedStorage2.Remotes.CommF_:InvokeServer("BuyDragonTalon")
end
})
GRP_Shop_Fighting_Style:AddButton({
Text = "Buy Godhuman",
Func = function()
ReplicatedStorage2.Remotes.CommF_:InvokeServer("BuyGodhuman")
end
})
GRP_Shop_Fighting_Style:AddButton({
Text = "Buy SanguineArt",
Func = function()
ReplicatedStorage2.Remotes.CommF_:InvokeServer("BuySanguineArt")
end
})
GRP_Shop_Accessory = t15.Shop:AddLeftGroupbox("Accessory")
do
GRP_Shop_Accessory:AddButton({
Text = "Buy Tomoe Ring",
Func = function()
ReplicatedStorage2.Remotes.CommF_:InvokeServer("BuyItem", "Tomoe Ring")
end
})
end
GRP_Shop_Accessory:AddButton({
Text = "Buy Black Cape",
Func = function()
ReplicatedStorage2.Remotes.CommF_:InvokeServer("BuyItem", "Black Cape")
end
})
do
GRP_Shop_Accessory:AddButton({
Text = "Buy Swordsman Hat",
Func = function()
ReplicatedStorage2.Remotes.CommF_:InvokeServer("BuyItem", "Swordsman Hat")
end
})
end
GRP_Shop_Accessory:AddButton({
Text = "Buy Bizarre Rifle",
Func = function()
ReplicatedStorage2.Remotes.CommF_:InvokeServer("Ectoplasm", "Buy", 1)
end
})
do
GRP_Shop_Accessory:AddButton({
Text = "Buy Ghoul Mask",
Func = function()
ReplicatedStorage2.Remotes.CommF_:InvokeServer("Ectoplasm", "Buy", 2)
end
})
end
GRP_Shop_Weapon_World1 = t15.Shop:AddLeftGroupbox("Weapon World1")
do
GRP_Shop_Weapon_World1:AddButton({
Text = "Buy Cutlass",
Func = function()
ReplicatedStorage2.Remotes.CommF_:InvokeServer("BuyItem", "Cutlass")
end
})
end
GRP_Shop_Weapon_World1:AddButton({
Text = "Buy Katana",
Func = function()
ReplicatedStorage2.Remotes.CommF_:InvokeServer("BuyItem", "Katana")
end
})
do
GRP_Shop_Weapon_World1:AddButton({
Text = "Buy Iron Mace",
Func = function()
ReplicatedStorage2.Remotes.CommF_:InvokeServer("BuyItem", "Iron Mace")
end
})
end
do
GRP_Shop_Weapon_World1:AddButton({
Text = "Buy Duel Katana",
Func = function()
ReplicatedStorage2.Remotes.CommF_:InvokeServer("BuyItem", "Duel Katana")
end
})
end
do
GRP_Shop_Weapon_World1:AddButton({
Text = "Buy Triple Katana",
Func = function()
ReplicatedStorage2.Remotes.CommF_:InvokeServer("BuyItem", "Triple Katana")
end
})
end
GRP_Shop_Weapon_World1:AddButton({
Text = "Buy Pipe",
Func = function()
ReplicatedStorage2.Remotes.CommF_:InvokeServer("BuyItem", "Pipe")
end
})
do
GRP_Shop_Weapon_World1:AddButton({
Text = "Buy Dual-Headed Blade",
Func = function()
ReplicatedStorage2.Remotes.CommF_:InvokeServer("BuyItem", "Dual-Headed Blade")
end
})
end
do
GRP_Shop_Weapon_World1:AddButton({
Text = "Buy Bisento",
Func = function()
ReplicatedStorage2.Remotes.CommF_:InvokeServer("BuyItem", "Bisento")
end
})
end
GRP_Shop_Weapon_World1:AddButton({
Text = "Buy Soul Cane",
Func = function()
ReplicatedStorage2.Remotes.CommF_:InvokeServer("BuyItem", "Soul Cane")
end
})
do
GRP_Shop_Weapon_World1:AddButton({
Text = "Buy Slingshot",
Func = function()
ReplicatedStorage2.Remotes.CommF_:InvokeServer("BuyItem", "Slingshot")
end
})
end
do
GRP_Shop_Weapon_World1:AddButton({
Text = "Buy Musket",
Func = function()
ReplicatedStorage2.Remotes.CommF_:InvokeServer("BuyItem", "Musket")
end
})
end
GRP_Shop_Weapon_World1:AddButton({
Text = "Buy Dual Flintlock",
Func = function()
ReplicatedStorage2.Remotes.CommF_:InvokeServer("BuyItem", "Dual Flintlock")
end
})
do
GRP_Shop_Weapon_World1:AddButton({
Text = "Buy Flintlock",
Func = function()
ReplicatedStorage2.Remotes.CommF_:InvokeServer("BuyItem", "Flintlock")
end
})
end
do
GRP_Shop_Weapon_World1:AddButton({
Text = "Buy Refined Flintlock",
Func = function()
ReplicatedStorage2.Remotes.CommF_:InvokeServer("BuyItem", "Refined Flintlock")
end
})
end
GRP_Shop_Weapon_World1:AddButton({
Text = "Buy Cannon",
Func = function()
ReplicatedStorage2.Remotes.CommF_:InvokeServer("BuyItem", "Cannon")
end
})
GRP_Shop_Weapon_World1:AddButton({
Text = "Buy Kabucha",
Func = function()
ReplicatedStorage2.Remotes.CommF_:InvokeServer("BlackbeardReward", "Slingshot", "2")
end
})
GRP_Shop_Fragments_shop = t15.Shop:AddLeftGroupbox("Fragments shop")
GRP_Shop_Fragments_shop:AddButton({
Text = "Buy Refund Stats",
Func = function()
ReplicatedStorage2.Remotes.CommF_:InvokeServer("BlackbeardReward", "Refund", "2")
end
})
do
GRP_Shop_Fragments_shop:AddButton({
Text = "Buy Reroll Race",
Func = function()
ReplicatedStorage2.Remotes.CommF_:InvokeServer("BlackbeardReward", "Reroll", "2")
end
})
end
GRP_Shop_Fragments_shop:AddButton({
Text = "Buy Ghoul Race",
Func = function()
ReplicatedStorage2.Remotes.CommF_:InvokeServer("Ectoplasm", " Change", 4)
end
})
GRP_Shop_Fragments_shop:AddButton({
Text = "Buy Cyborg Race (2.5k)",
Func = function()
ReplicatedStorage2.Remotes.CommF_:InvokeServer("CyborgTrainer", " Buy")
end
})
GRP_Shop_Fragments_shop:AddButton({
Text = "Buy Draco Race",
Func = function()
task.spawn(function()
_tp(CFrame.new(5814.42724609375, 1208.3267822265625, 884.57855224609375))
local vector3 = Vector3.new(5814.42724609375, 1208.3267822265625, 884.57855224609375)
;(function()
while true do
task.wait()
if not LocalPlayer2.Character then
continue
end
if LocalPlayer2.Character.HumanoidRootPart and (LocalPlayer2.Character.HumanoidRootPart.Position - vector3).Magnitude < 1 then
break
end
end
end)()
ReplicatedStorage2.Modules.Net:FindFirstChild("RF/InteractDragonQuest"):InvokeServer(unpack({ {
NPC = "Dragon Wizard",
Command = "DragonRace"
} }))
end)
end
})
GRP_Misc_Server_Function = t15.Misc:AddLeftGroupbox("Server - Function")
GRP_Misc_Server_Function:AddButton({
Text = "Redeem All Codes",
Func = function()
local t49 = {
"EASTEREXP",
"LIGHTNINGABUSE",
"SUB2GAMERROBOT_RESET1",
"KITT_RESET",
"Bignews",
"CHANDLER",
"Fudd10",
"fudd10_v2",
"Sub2UncleKizaru",
"kittgaming",
"Sub2CaptainMaui",
"Sub2Fer999",
"Enyu_is_Pro",
"Magicbus",
"JCWK",
"Starcodeheo",
"Bluxxy",
"SUB2GAMERROBOT_EXP1",
"Sub2NoobMaster123",
"Sub2Daigrock",
"Axiore",
"TantaiGaming",
"StrawHatMaine",
"Sub2OfficialNoobie",
"TheGreatAce"
}
local Redeem = game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):FindFirstChild("Redeem")
if not Redeem then
return
end
for _, v1 in ipairs(t49) do
task.wait(0)
pcall(function()
if Redeem.InvokeServer then
Redeem:InvokeServer(v1)
else
Redeem:FireServer(v1)
end
end)
end
end
})
GRP_Misc_Server_Function:AddButton({
Text = "Rejoin Server",
Func = function()
VoidRuntime.NativeJoin(game.JobId)
end
})
GRP_Misc_Server_Function:AddToggle("Auto_Rejoin", {
Text = "Rejoin If Kicked",
Default = false,
Callback = function(enabled)
VoidRuntime.AutoRejoin = enabled
end
})
GRP_Misc_Server_Function:AddToggle("Resume_After_Rejoin", {
Text = "Resume Farm After Rejoin / Hop",
Default = false,
Callback = function(enabled)
VoidRuntime.ResumeEnabled = enabled
end
})
do
local rejoining = false
VoidRuntime.Connect(game:GetService("GuiService").ErrorMessageChanged, function(message)
if not VoidRuntime.AutoRejoin or rejoining or not message or message == "" then
return
end
rejoining = true
VoidRuntime.PrepareResume()
local place = game.PlaceId
local firstSea = game.GameId == 994732206 and 2753915549 or place
for attempt = 1, 20 do
task.wait(attempt == 1 and 3 or 10)
pcall(function()
game:GetService("TeleportService"):Teleport(attempt % 2 == 1 and place or firstSea, plr)
end)
end
rejoining = false
end)
end
GRP_Misc_Server_Function:AddButton({
Text = "Hop Server",
Func = function()
task.spawn(VoidRuntime.Hop)
end
})
GRP_Misc_Server_Function:AddButton({
Text = "Hop to Lowest Players",
Func = function()
task.spawn(VoidRuntime.Hop, true)
end
})
local ReplicatedStorage3 = game:GetService("ReplicatedStorage")
GRP_Misc_Server_Function:AddButton({
Text = "Hop to Lowest Pings Server",
Func = function()
local HttpService = game:GetService("HttpService")
local TeleportService_ = game:GetService("TeleportService")
local Stats_ = game:GetService("Stats")
local function v1469(p345, p346)
local v1470 = string.format("https://games.roblox.com/v1/games/%d/servers/Public?limit=%d", p345, p346)
local ok, result = pcall(function()
return HttpService:JSONDecode(game:HttpGet(v1470))
end)
if ok and result and result.data then
return result.data
end
return nil
end
local v1473 = v1469(game.PlaceId, 100)
if not v1473 then
return
end
local v1474 = v1473[1]
for _, v1 in pairs(v1473) do
if v1.ping < v1474.ping and v1.playing < v1.maxPlayers then
v1474 = v1
end
end
if tonumber(Stats_.Network.ServerStatsItem["Data Ping"]:GetValueString():match("(%d+)")) >= 100 then
VoidRuntime.NativeJoin(v1474.id)
end
end
})
do
local GRP = t15.Misc:AddLeftGroupbox("Alerts")
local WEBHOOK_FILE = "VantaHub_BloxFruits/webhook.txt"
local on, webhook, last = {}, isfile(WEBHOOK_FILE) and readfile(WEBHOOK_FILE) or "", {}
local function alert(title, text)
lib:Notify({ Title = title, Description = text, Type = "Info", Duration = 8 })
if webhook:match("^https://[%w%.]*discord[app]*%.com/api/webhooks/%d+/") and type(request) == "function" then
task.spawn(pcall, request, {
Url = webhook,
Method = "POST",
Headers = { ["Content-Type"] = "application/json" },
Body = game:GetService("HttpService"):JSONEncode({
username = "Vanta Hub",
allowed_mentions = { parse = {} },
embeds = { { title = title, description = text, color = 16751938 } }
})
})
end
end
VoidRuntime.Alert = alert
local WATCH = {
Alert_Fruit = { "Fruit on the map", function()
local names = VoidRuntime.FruitsHere()
return #names > 0 and table.concat(names, ", ") or nil
end },
Alert_Sword = { "Legendary Sword Dealer", function()
return VoidRuntime.SwordHere and "The dealer is here and sells " .. VoidRuntime.SwordHere
end },
Alert_Krampus = { "Krampus", function()
local tree = VoidRuntime.Christmas and VoidRuntime.Christmas.Tree
if workspace:GetAttribute("ChristmasKrampusFight") == "Open" then
return "The portal to Krampus is open"
elseif type(tree) == "table" and tree.Open and type(tree.Items) == "table" and #tree.Items > 0 then
for _, item in ipairs(tree.Items) do
if item.Have < item.Need then
return nil
end
end
return "You have everything to spawn Krampus"
end
end }
}
for flag, watch in pairs(WATCH) do
GRP:AddToggle(flag, {
Text = watch[1],
Default = false,
Callback = function(enabled)
on[flag], last[flag] = enabled, nil
end
})
end
GRP:AddInput("Alert_Webhook", {
Text = "Discord Webhook",
Placeholder = "https://discord.com/api/webhooks/...",
Default = webhook,
Callback = function(value)
webhook = tostring(value or "")
pcall(writefile, WEBHOOK_FILE, webhook)
end
})
GRP:AddButton({
Text = "Test Alert",
Func = function()
alert("Vanta Hub", "Alerts work")
end
})
task.spawn(function()
while task.wait(3) do
for flag, watch in pairs(WATCH) do
if on[flag] then
local ok, text = pcall(watch[2])
text = ok and text or nil
if text and text ~= last[flag] then
alert(watch[1], text)
end
last[flag] = text
end
end
end
end)
end
do
GRP_Misc_Server_Function:AddInput("Input_Job_Id", {
Text = "Input Job Id",
Default = "",
Placeholder = "Job ID",
Callback = function(p347)
_G.Rechat = p347
end
})
end
GRP_Misc_Server_Function:AddButton({
Text = "Teleport [Job ID]",
Func = function()
if _G.Rechat and _G.Rechat ~= "" then
VoidRuntime.NativeJoin(_G.Rechat)
end
end
})
do
GRP_Misc_Server_Function:AddButton({
Text = "Copy JobID",
Func = function()
setclipboard(tostring(game.JobId))
end
})
end
GRP_Misc_Player_Gui_Others = t15.Misc:AddLeftGroupbox("Player Gui / Others")
GRP_Misc_Player_Gui_Others:AddButton({
Text = "Open Awakenings Expert",
Func = function()
local _m = LocalPlayer2.PlayerGui:FindFirstChild("Main")
local _g = _m and (_m:FindFirstChild("AwakeningToggler") or _m:FindFirstChild("Awakening"))
if _g then pcall(function() _g.Visible = true end) else warn("[Void] Awakening GUI not present in this game version") end
end
})
GRP_Misc_Player_Gui_Others:AddButton({
Text = "Open Title Selection",
Func = function()
pcall(function() ReplicatedStorage3.Remotes.CommF_:InvokeServer("getTitles", true) end)
local _m = LocalPlayer2.PlayerGui:FindFirstChild("Main")
local _g = _m and _m:WaitForChild("Titles", 3)
if _g then pcall(function() _g.Visible = true end) else warn("[Void] Titles GUI not present in this game version") end
end
})
DisbleChat = GRP_Misc_Player_Gui_Others:AddToggle("Disable_Chat_GUI", {
Text = "Disable Chat GUI",
Default = false,
Callback = function(p348)
_G.Rechat = p348
if _G.Rechat == true then
game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.Chat, false)
elseif _G.Rechat == false then
game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.Chat, true)
end
end
})
do
DisbleLeaderB = GRP_Misc_Player_Gui_Others:AddToggle("Disable_Leader_Board_GUI", {
Text = "Disable Leader Board GUI",
Default = false,
Callback = function(p349)
ReLeader = p349
if ReLeader == true then
game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
elseif ReLeader == false then
game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, true)
end
end
})
end
GRP_Misc_Player_Gui_Others:AddButton({
Text = "Set Pirate Team",
Func = function()
ReplicatedStorage3.Remotes.CommF_:InvokeServer("SetTeam", "Pirates")
end
})
do
GRP_Misc_Player_Gui_Others:AddButton({
Text = "Set Marine Team",
Func = function()
ReplicatedStorage3.Remotes.CommF_:InvokeServer("SetTeam", "Marines")
end
})
end
GRP_Misc_Graphics_Haki_Stats = t15.Misc:AddLeftGroupbox("Graphics / Haki Stats")
HakiSt = {
"State 0",
"State 1",
"State 2",
"State 3",
"State 4",
"State 5"
}
HakiStat = GRP_Misc_Graphics_Haki_Stats:AddDropdown("Select_Haki_States", {
Text = "Select Haki States",
Values = HakiSt,
Default = 1,
Callback = function(p351)
_G.SelectStateHaki = p351
end
})
do
GRP_Misc_Graphics_Haki_Stats:AddButton({
Text = "ChangeBusoStage",
Func = function()
if _G.SelectStateHaki == "State 0" then
ReplicatedStorage3.Remotes.CommF_:InvokeServer("ChangeBusoStage", 0)
elseif _G.SelectStateHaki == "State 1" then
ReplicatedStorage3.Remotes.CommF_:InvokeServer("ChangeBusoStage", 1)
elseif _G.SelectStateHaki == "State 2" then
ReplicatedStorage3.Remotes.CommF_:InvokeServer("ChangeBusoStage", 2)
elseif _G.SelectStateHaki == "State 3" then
ReplicatedStorage3.Remotes.CommF_:InvokeServer("ChangeBusoStage", 3)
elseif _G.SelectStateHaki == "State 4" then
ReplicatedStorage3.Remotes.CommF_:InvokeServer("ChangeBusoStage", 4)
elseif _G.SelectStateHaki == "State 5" then
ReplicatedStorage3.Remotes.CommF_:InvokeServer("ChangeBusoStage", 5)
end
end
})
end
do
rtxM = GRP_Misc_Graphics_Haki_Stats:AddToggle("Turn_on_RTX_Mode", {
Text = "Turn on RTX Mode",
Default = false,
Callback = function(p352)
_G.RTXMode = p352
for _, child in pairs(game.Lighting:GetChildren()) do
if child.Name == "RTXColorCorrection" or child.Name == "RTXTint" then
child:Destroy()
end
end
if _G.RTXMode then
local ColorCorrectionEffect = Instance.new("ColorCorrectionEffect", game.Lighting)
ColorCorrectionEffect.Name = "RTXColorCorrection"
local ColorCorrectionEffect2 = Instance.new("ColorCorrectionEffect", game.Lighting)
ColorCorrectionEffect2.Name = "RTXTint"
OldAmbient = game.Lighting.Ambient
OldFogEnd = game.Lighting.FogEnd
OldBrightness = game.Lighting.Brightness
OldColorShift_Top = game.Lighting.ColorShift_Top
OldBrightnessc = ColorCorrectionEffect.Brightness
OldContrastc = ColorCorrectionEffect.Contrast
OldTintColorc = ColorCorrectionEffect.TintColor
OldTintColore = ColorCorrectionEffect2.TintColor
ColorCorrectionEffect.Brightness = 0.176
ColorCorrectionEffect.Contrast = 0.39
ColorCorrectionEffect.TintColor = Color3.fromRGB(217, 145, 57)
ColorCorrectionEffect2.TintColor = Color3.fromRGB(217, 145, 57)
game.Lighting.FogEnd = 999
spawn(function()
while _G.RTXMode do
wait()
game.Lighting.Ambient = Color3.fromRGB(33, 33, 33)
game.Lighting.Brightness = 0.3
if not _G.RTXMode then
break
end
if LocalPlayer2.Character then
if LocalPlayer2.Character:FindFirstChild("HumanoidRootPart") then
if not LocalPlayer2.Character.HumanoidRootPart:FindFirstChild("RTXPointLight") then
local PointLight = Instance.new("PointLight")
PointLight.Name = "RTXPointLight"
PointLight.Parent = LocalPlayer2.Character.HumanoidRootPart
PointLight.Range = 15
PointLight.Color = Color3.fromRGB(217, 145, 57)
end
end
end
end
end)
else
pcall(function()
if OldAmbient then
game.Lighting.Ambient = OldAmbient
end
if OldBrightness then
game.Lighting.Brightness = OldBrightness
end
if OldColorShift_Top then
game.Lighting.ColorShift_Top = OldColorShift_Top
end
game.Lighting.FogEnd = OldFogEnd or game.Lighting.FogEnd
task.delay(0.2, function()
if _G.RTXMode then return end
if OldAmbient then game.Lighting.Ambient = OldAmbient end
if OldBrightness then game.Lighting.Brightness = OldBrightness end
end)
end)
for _, child in pairs(game.Lighting:GetChildren()) do
if child.Name == "RTXColorCorrection" or child.Name == "RTXTint" then
child:Destroy()
end
end
if LocalPlayer2.Character then
if LocalPlayer2.Character:FindFirstChild("HumanoidRootPart") then
local RTXPointLight = LocalPlayer2.Character.HumanoidRootPart:FindFirstChild("RTXPointLight")
if RTXPointLight then
RTXPointLight:Destroy()
end
end
end
end
end
})
end
GRP_Misc_Graphics_Haki_Stats:AddButton({
Text = "Turn on Fast Mode",
Func = function()
local descendants, v1486 = workspace:GetDescendants()
for _, v1 in next, descendants, v1486 do
if table.find(t2, v1.ClassName) then
v1.Material = "Plastic"
end
end
end
})
GRP_Misc_Graphics_Haki_Stats:AddButton({
Text = "Turn on Low CPU",
Func = function()
LowCpu()
end
})
do
local gameMaxZoom = plr.CameraMaxZoomDistance
local infiniteZoom = false
local function applyZoom()
if infiniteZoom and plr.CameraMaxZoomDistance < 100000 then
gameMaxZoom = plr.CameraMaxZoomDistance
plr.CameraMaxZoomDistance = 100000
end
end
VoidRuntime.Connect(plr:GetPropertyChangedSignal("CameraMaxZoomDistance"), applyZoom)
GRP_Misc_Graphics_Haki_Stats:AddToggle("Infinite_Zoom", {
Text = "Infinite Zoom Out",
Default = true,
Callback = function(enabled)
infiniteZoom = enabled
VoidRuntime.RestoreZoom = enabled and function()
infiniteZoom = false
plr.CameraMaxZoomDistance = gameMaxZoom
end or nil
if enabled then
applyZoom()
elseif plr.CameraMaxZoomDistance >= 100000 then
plr.CameraMaxZoomDistance = gameMaxZoom
end
end
})
end
GRP_Misc_Graphics_Haki_Stats:AddToggle("Remove_Fog", {
Text = "Remove Fog",
Default = false,
Callback = function(enabled)
VoidRuntime.RemoveFog(enabled)
end
})
do
local muted = {}
VoidRuntime.RemoveEffects = function(enabled)
for _, connection in ipairs(muted) do
connection:Enable()
end
table.clear(muted)
VoidRuntime.EffectsOff = enabled
if not enabled then
return
end
for _, signal in ipairs({ replicated.Effect.Bindable.Event, replicated.Remotes.FX.OnClientEvent }) do
for _, connection in ipairs(getconnections(signal)) do
local source = connection.Function and debug.info(connection.Function, "s")
if source and source:find("ReplicatedStorage.Effect.", 1, true) then
connection:Disable()
table.insert(muted, connection)
end
end
end
end
GRP_Misc_Graphics_Haki_Stats:AddToggle("Remove_Effects", {
Text = "Remove Skill Effects (more FPS)",
Default = false,
Callback = function(enabled)
VoidRuntime.RemoveEffects(enabled)
end
})
end
GRP_Misc_Graphics_Haki_Stats:AddToggle("Performance_FFlags", {
Text = "Performance FFlags",
Default = false,
Callback = function(enabled)
VoidRuntime.PerformanceFFlags(enabled)
end
})
do
local Lighting = game:GetService("Lighting")
local CLEAR = { Density = 0, Haze = 0, Glare = 0 }
local fogConnections = {}
local fogOriginals = {}
local function clearAtmosphere(atmosphere)
local original = {}
fogOriginals[atmosphere] = original
for property, value in pairs(CLEAR) do
original[property] = atmosphere[property]
atmosphere[property] = value
table.insert(fogConnections, atmosphere:GetPropertyChangedSignal(property):Connect(function()
if atmosphere[property] ~= value then
atmosphere[property] = value
end
end))
end
end
local gameBanks
local function clearFogBanks(enabled)
local waves = replicated.Modules:FindFirstChild("World") and replicated.Modules.World:FindFirstChild("SeaWaves")
local module = waves and waves:FindFirstChild("Fog")
if not module or enabled == (gameBanks ~= nil) then
return
end
local fog = require(module)
local banks = gameBanks or fog.getBanks
setreadonly(fog, false)
fog.getBanks = enabled and function()
return {}
end or banks
setreadonly(fog, true)
gameBanks = enabled and banks or nil
end
VoidRuntime.RemoveFog = function(enabled)
pcall(clearFogBanks, enabled == true)
for _, connection in ipairs(fogConnections) do
connection:Disconnect()
end
table.clear(fogConnections)
for instance, properties in pairs(fogOriginals) do
for property, value in pairs(properties) do
instance[property] = value
end
end
table.clear(fogOriginals)
if not enabled then
return
end
fogOriginals[Lighting] = { FogEnd = Lighting.FogEnd }
Lighting.FogEnd = 1e6
table.insert(fogConnections, Lighting:GetPropertyChangedSignal("FogEnd"):Connect(function()
if Lighting.FogEnd < 1e6 then
Lighting.FogEnd = 1e6
end
end))
for _, descendant in ipairs(Lighting:GetDescendants()) do
if descendant:IsA("Atmosphere") then
clearAtmosphere(descendant)
end
end
table.insert(fogConnections, Lighting.DescendantAdded:Connect(function(descendant)
if descendant:IsA("Atmosphere") then
clearAtmosphere(descendant)
end
end))
end
local FFLAGS = {
DebugFRMQualityLevelOverride = "1",
DebugTextureManagerSkipMips = "2",
FRMMinGrassDistance = "0",
FRMMaxGrassDistance = "0",
RenderLocalLightUpdatesMax = "1",
RenderLocalLightUpdatesMin = "1",
CSGLevelOfDetailSwitchingDistance = "0",
CSGLevelOfDetailSwitchingDistanceL12 = "0",
CSGLevelOfDetailSwitchingDistanceL23 = "0",
CSGLevelOfDetailSwitchingDistanceL34 = "0",
DebugPauseVoxelizer = "true",
TaskSchedulerTargetFps = "120"
}
local fflagOriginals = {}
VoidRuntime.PerformanceFFlags = function(enabled)
if not (getfflag and setfflag) then
return
end
for name, value in pairs(FFLAGS) do
local ok, current = pcall(getfflag, name)
if ok and current ~= nil then
if enabled then
fflagOriginals[name] = fflagOriginals[name] or tostring(current)
pcall(setfflag, name, value)
elseif fflagOriginals[name] then
pcall(setfflag, name, fflagOriginals[name])
end
end
end
if setfpscap then
setfpscap(enabled and 120 or 60)
end
end
end
do
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local DECORATION = {
"ChristmasLocal.IslandMood", "RooftopElves", "TreeShow", "GiftBoxView", "RoomLighting", "SleighRide", "HalloweenLocal",
"AuraVisuals", "SwimTrails", "WaterCFrame.SeaSky", "WaterCFrame.Whiteout", "WeatherController", "WeatherStuff",
"SeaLifeController", "CaveDungeonController.Campfire", "CaveDungeonController.BuffLights", "IslandView", "CannonVolley",
"DarkbeardLighting", "EffectContainer"
}
local enabled = false
local links, lighting = {}, {}
local env = getgenv()
local saved = env.VoidFpsSaved or setmetatable({}, { __mode = "k" })
env.VoidFpsSaved = saved
local muted = env.VoidFpsMuted
local queue, head = {}, 1
local quality
local function set(instance, property, value)
local current = instance[property]
if current == value then
return
end
local old = saved[instance]
if not old then
old = {}
saved[instance] = old
end
if old[property] == nil then
old[property] = current
end
instance[property] = value
end
local function strip(instance)
if instance:IsA("BasePart") then
if not instance:IsA("Terrain") then
set(instance, "Material", Enum.Material.SmoothPlastic)
set(instance, "CastShadow", false)
end
elseif instance:IsA("Decal") then
set(instance, "Transparency", 1)
elseif instance:IsA("ParticleEmitter") or instance:IsA("Trail") or instance:IsA("Beam") or instance:IsA("Smoke")
or instance:IsA("Fire") or instance:IsA("Sparkles") or instance:IsA("Light") then
set(instance, "Enabled", false)
end
end
local function add(instance)
queue[#queue + 1] = instance
end
local function work()
local stop = os.clock() + 0.005
while os.clock() < stop do
for _ = 1, 25 do
local instance = queue[head]
if not instance then
table.clear(queue)
head = 1
return
end
queue[head] = false
head = head + 1
pcall(strip, instance)
end
end
end
local function restore()
local stop = os.clock() + 0.005
while os.clock() < stop do
local instance, properties = next(saved)
if not instance then
env.VoidFpsRestore:Disconnect()
env.VoidFpsRestore = nil
return
end
for property, value in pairs(properties) do
pcall(function()
instance[property] = value
end)
end
saved[instance] = nil
end
end
VoidRuntime.FpsBoost = function(on)
if on == enabled then
return
end
enabled = on
if not on then
for _, link in ipairs(links) do
link:Disconnect()
end
for _, connection in ipairs(muted or {}) do
pcall(connection.Enable, connection)
end
table.clear(links)
table.clear(queue)
head = 1
env.VoidFpsRestore = RunService.Heartbeat:Connect(restore)
for instance, properties in pairs(lighting) do
for property, value in pairs(properties) do
instance[property] = value
end
end
table.clear(lighting)
if quality then
settings().Rendering.QualityLevel = quality
end
return
end
if env.VoidFpsRestore then
env.VoidFpsRestore:Disconnect()
env.VoidFpsRestore = nil
end
if muted then
for _, connection in ipairs(muted) do
pcall(connection.Disable, connection)
end
else
muted = {}
env.VoidFpsMuted = muted
for _, signal in ipairs({ RunService.Heartbeat, RunService.RenderStepped, RunService.Stepped, RunService.PreRender, RunService.PreSimulation, RunService.PostSimulation }) do
for _, connection in ipairs(getconnections and getconnections(signal) or {}) do
local source = connection.Function and debug.info(connection.Function, "s")
for _, name in ipairs(type(source) == "string" and DECORATION or {}) do
if source:find(name, 1, true) then
connection:Disable()
table.insert(muted, connection)
break
end
end
end
end
end
lighting[Lighting] = { GlobalShadows = Lighting.GlobalShadows }
Lighting.GlobalShadows = false
for _, effect in ipairs(Lighting:GetDescendants()) do
if effect:IsA("PostEffect") then
lighting[effect] = { Enabled = effect.Enabled }
effect.Enabled = false
end
end
pcall(function()
quality = settings().Rendering.QualityLevel
settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
end)
for _, instance in ipairs(workspace:GetDescendants()) do
add(instance)
end
table.insert(links, workspace.DescendantAdded:Connect(add))
table.insert(links, RunService.Heartbeat:Connect(work))
end
GRP_Misc_Graphics_Haki_Stats:AddToggle("FPS_Boost", {
Text = "FPS Boost",
Default = false,
Callback = function(on)
VoidRuntime.FpsBoost(on)
end
})
end
do
local RunService = game:GetService("RunService")
local LocalPlayer = game:GetService("Players").LocalPlayer
local FIGHT_RANGE = 200
local HOLD = 3 -- seconds without an enemy before the picture comes back, so it does not flicker between two enemies
local gui, card
local lastFight = -math.huge
local highest = setmetatable({}, { __mode = "k" }) -- most health seen, for enemies that do not say their maximum
local shown -- the model in the picture
local function comma(number)
local digits = tostring(number)
return (digits:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", ""))
end
local function make(class, properties, parent)
local instance = Instance.new(class)
for property, value in pairs(properties) do
instance[property] = value
end
instance.Parent = parent
return instance
end
local function corner(parent, radius)
make("UICorner", { CornerRadius = UDim.new(0, radius) }, parent)
end
local function text(parent, y, size, color, font)
return make("TextLabel", {
Position = UDim2.new(0, 152, 0, y), Size = UDim2.new(1, -168, 0, size + 4), BackgroundTransparency = 1, Font = font or Enum.Font.GothamMedium,
TextSize = size, TextColor3 = color, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = ""
}, parent)
end
local function bar(parent, y, color)
local title = text(parent, y, 13, Color3.fromRGB(205, 205, 215))
local numbers = text(parent, y, 13, Color3.fromRGB(205, 205, 215))
local back = make("Frame", { Position = UDim2.new(0, 152, 0, y + 20), Size = UDim2.new(1, -168, 0, 10), BackgroundColor3 = Color3.fromRGB(42, 42, 50), BorderSizePixel = 0 }, parent)
local fill = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = color, BorderSizePixel = 0 }, back)
numbers.TextXAlignment = Enum.TextXAlignment.Right
corner(back, 5)
corner(fill, 5)
return function(name, value, maximum)
title.Text = name
numbers.Text = maximum > 0 and ("%s / %s"):format(comma(math.floor(value)), comma(math.floor(maximum))) or "-"
fill.Size = UDim2.fromScale(maximum > 0 and math.clamp(value / maximum, 0, 1) or 0, 1)
end
end
local function build()
gui = make("ScreenGui", { Name = "VantaHubBlackScreen", IgnoreGuiInset = true, ResetOnSpawn = false, DisplayOrder = -1000 })
local cover = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(), BorderSizePixel = 0, Active = false }, gui)
card = { Idle = make("TextLabel", {
AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(0.8, 0, 0, 40), BackgroundTransparency = 1,
Font = Enum.Font.GothamMedium, TextSize = 16, TextColor3 = Color3.fromRGB(150, 150, 160), Text = "Black screen is on"
}, cover) }
local frame = make("Frame", {
AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(430, 176),
BackgroundColor3 = Color3.fromRGB(18, 18, 23), BorderSizePixel = 0, Visible = false
}, cover)
corner(frame, 12)
make("UIStroke", { Color = Color3.fromRGB(58, 58, 70), Thickness = 1 }, frame)
card.Frame = frame
card.Picture = make("ViewportFrame", {
Position = UDim2.fromOffset(14, 14), Size = UDim2.fromOffset(124, 148), BackgroundColor3 = Color3.fromRGB(28, 28, 36), BorderSizePixel = 0,
Ambient = Color3.fromRGB(190, 190, 200), LightColor = Color3.fromRGB(255, 255, 255)
}, frame)
corner(card.Picture, 10)
card.Name = text(frame, 14, 18, Color3.fromRGB(255, 255, 255), Enum.Font.GothamBold)
card.Enemy = bar(frame, 42, Color3.fromRGB(226, 74, 74))
card.Me = bar(frame, 80, Color3.fromRGB(80, 200, 120))
card.Boat = bar(frame, 118, Color3.fromRGB(84, 150, 240))
card.Info = text(frame, 152, 12, Color3.fromRGB(140, 140, 152))
gui.Parent = gethui and gethui() or game:GetService("CoreGui")
end
local function portrait(model)
if shown == model then
return
end
shown = model
card.Picture:ClearAllChildren()
corner(card.Picture, 10)
local archivable = model.Archivable
model.Archivable = true
local copy = model:Clone()
model.Archivable = archivable
if not copy then
return
end
for _, part in ipairs(copy:GetDescendants()) do
if part:IsA("BasePart") then
part.Anchored = true
elseif not (part:IsA("DataModelMesh") or part:IsA("Decal") or part:IsA("Model") or part:IsA("SurfaceAppearance") or part:IsA("Clothing") or part:IsA("Accessory") or part:IsA("Humanoid")) then
part:Destroy()
end
end
local camera = make("Camera", { FieldOfView = 40 }, card.Picture)
local frame, size = copy:GetBoundingBox()
local distance = math.max(size.X, size.Y, size.Z) * 0.5 / math.tan(math.rad(20)) * 1.05
camera.CFrame = CFrame.lookAt(frame.Position + (frame.LookVector * 1 + frame.RightVector * 0.7 + Vector3.new(0, 0.35, 0)).Unit * distance, frame.Position)
card.Picture.CurrentCamera = camera
copy.Parent = card.Picture
end
local function healthOf(model)
local humanoid = model:FindFirstChildOfClass("Humanoid")
if humanoid then
return humanoid.Health, humanoid.MaxHealth
end
local value = model:FindFirstChild("Health") or model:FindFirstChild("Humanoid")
value = value and value:IsA("ValueBase") and value.Value or 0
highest[model] = math.max(highest[model] or 0, value)
return value, highest[model]
end
local function show(on, enemy)
if on and not gui then
build()
RunService:Set3dRenderingEnabled(false)
elseif not on and gui then
gui:Destroy()
gui, card, shown = nil, nil, nil
RunService:Set3dRenderingEnabled(true)
end
if not gui then
return
end
card.Frame.Visible = enemy ~= nil
card.Idle.Visible = enemy == nil
if not enemy then
return
end
local character = LocalPlayer.Character
local humanoid = character and character:FindFirstChildOfClass("Humanoid")
local boat = CheckBoat()
local boatHealth = boat and boat:FindFirstChild("Humanoid")
local names = { SeaBeast1 = "Sea Beast", FishBoat = "Fish Boat", PirateBrigade = "Pirate Brigade", PirateGrandBrigade = "Pirate Grand Brigade" }
card.Name.Text = names[enemy.Name] or enemy.Name
card.Enemy("Enemy", healthOf(enemy))
card.Me("You", humanoid and humanoid.Health or 0, humanoid and humanoid.MaxHealth or 0)
card.Boat("Boat", boatHealth and boatHealth.Value or 0, boat and boat:GetAttribute("OriginalMaxHealth") or 0)
card.Info.Text = ("%d studs away"):format(LocalPlayer:DistanceFromCharacter(enemy:GetPivot().Position))
pcall(portrait, enemy)
end
local function fighting()
local sail = VoidRuntime.Sail
if sail and sail.Fighting then
return sail.Enemy
end
local character = LocalPlayer.Character
local root = character and character:FindFirstChild("HumanoidRootPart")
local enemies = workspace:FindFirstChild("Enemies")
local hover = VoidRuntime.Hover
if not root or not enemies or not hover or os.clock() > hover.Until + 1 then
return nil
end
local nearest, nearestDistance = nil, FIGHT_RANGE
for _, enemy in ipairs(enemies:GetChildren()) do
local humanoid = enemy:FindFirstChildOfClass("Humanoid")
local part = enemy:FindFirstChild("HumanoidRootPart")
local distance = part and (part.Position - root.Position).Magnitude
if humanoid and distance and humanoid.Health > 0 and distance < nearestDistance then
nearest, nearestDistance = enemy, distance
end
end
return nearest
end
VoidRuntime.BlackScreenOff = function()
show(false)
end
GRP_Misc_Graphics_Haki_Stats:AddToggle("Black_Screen_Fight", {
Text = "Black Screen While Farming",
Default = false,
Callback = function(on)
_G.BlackScreenFight = on
end
})
GRP_Misc_Graphics_Haki_Stats:AddToggle("Black_Screen_Always", {
Text = "Black Screen All The Time",
Default = false,
Callback = function(on)
_G.BlackScreenAlways = on
end
})
task.spawn(function()
while task.wait(0.5) do
local target = _G.BlackScreenFight and fighting()
if target then
lastFight = os.clock()
show(true, target)
elseif _G.BlackScreenAlways then
show(true)
elseif gui and not (_G.BlackScreenFight and os.clock() - lastFight < HOLD) then
show(false)
end
end
end)
end
GRP_Misc_Configure_God = t15.Misc:AddLeftGroupbox("Configure - God")
GRP_Misc_Configure_God:AddButton({
Text = "Unload Vanta Hub",
Func = function()
VoidRuntime.Unload()
end
})
GRP_Misc_Configure_God:AddButton({
Text = "Rain Fruits (Client)",
Func = function()
if ReplicatedStorage3:FindFirstChild("Assets") then
if ReplicatedStorage3.Assets:FindFirstChild("Models") then
local children = ReplicatedStorage3.Assets.Models:GetChildren()
for _, child in pairs(children) do
if child:IsA("Model") and child.Name ~= "IceSpikes4" then
local clone = child:Clone()
clone.Parent = workspace
if clone:FindFirstChild("Float") then
clone.Float:Destroy()
end
pcall(function() clone:PivotTo(CFrame.new(LocalPlayer2.Character.HumanoidRootPart.Position + Vector3.new(math.random(-50, 50), 100, math.random(-50, 50)))) end)
end
end
end
end
end
})
briggt1 = GRP_Misc_Configure_God:AddToggle("Turn_on_Full_Bright", {
Text = "Turn on Full Bright",
Default = false,
Callback = function(p353)
VoidRuntime.FullBright(p353)
end
})
DayN = GRP_Misc_Configure_God:AddDropdown("Select_Time", {
Text = "Select Time",
Values = {
"Day",
"Night"
},
Default = 1,
Callback = function(p354)
_G.SelectDN = p354
end
})
dayornight = GRP_Misc_Configure_God:AddToggle("Turn_on_Time", {
Text = "Turn on Time",
Default = false,
Callback = function(p355)
_G.daylightN = p355
end
})
do
task.spawn(function()
(function()
while task.wait(_G.daylightN and 0 or 0.5) do
if _G.daylightN then
if _G.SelectDN == "Day" then
Lighting.ClockTime = 12
elseif _G.SelectDN == "Night" then
Lighting.ClockTime = 0
end
end
end
end)()
end)
end
walkWater = GRP_Misc_Configure_God:AddToggle("Turn_on_Walk_on_Water", {
Text = "Turn on Walk on Water",
Default = true,
Callback = function(p356)
_G.WalkWater_Part = p356
end
})
_G.WalkWater_Part = true
do
local WATER_LEVEL = -4
local plate
VoidRuntime.Connect(game:GetService("RunService").Heartbeat, function()
local character = _G.WalkWater_Part and plr.Character
local root = character and character:FindFirstChild("HumanoidRootPart")
local humanoid = character and character:FindFirstChildOfClass("Humanoid")
if not root or not humanoid or humanoid.Sit or root.Position.Y < WATER_LEVEL - 1 then
if plate then
plate:Destroy()
plate = nil
end
return
end
if not plate or not plate.Parent then
plate = Instance.new("Part")
plate.Name = "VoidWater"
plate.Size = Vector3.new(60, 1, 60)
plate.Anchored = true
plate.Transparency = 1
plate.CanQuery = false
plate.CastShadow = false
plate.Parent = workspace
end
plate.CFrame = CFrame.new(root.Position.X, WATER_LEVEL - 0.5, root.Position.Z)
end)
end
do
iceWalk = GRP_Misc_Configure_God:AddToggle("Turn_on_Ice_Walk", {
Text = "Turn on Ice Walk",
Default = false,
Callback = function(p357)
_G.WalkWater = p357
end
})
end
do
spawn(function()
(function()
while task.wait(_G.WalkWater and 0 or 0.5) do
if _G.WalkWater then
pcall(function()
if LocalPlayer2.Character then
if LocalPlayer2.Character:FindFirstChild("LeftFoot") then
local clone = ReplicatedStorage3.Assets.Models.IceSpikes4:Clone()
clone.Parent = workspace
clone.Size = Vector3.new(3 + math.random(10, 12), 1.7, 3 + math.random(10, 12))
clone.Color = Color3.fromRGB(128, 187, 219)
clone.CFrame = CFrame.new(LocalPlayer2.Character.Head.Position.X, -3.8, LocalPlayer2.Character.Head.Position.Z) * CFrame.Angles((math.random() - 0.5) * 0.06, math.random() * 7, (math.random() - 0.5) * 0.07)
local t50 = {
Size = Vector3.new(0, 0.3, 0)
}
local tween = TW:Create(clone, TweenInfo.new(2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), t50)
tween.Completed:Connect(function()
clone:Destroy()
end)
tween:Play()
end
end
end)
end
end
end)()
end)
end
CameraShakerR = require(game.ReplicatedStorage.Util.CameraShaker)
CameraShakerR:Stop()
do
local MELEE_RANGE = 60
local FRUIT_RANGE = 42
local VENOM_RANGE = 55
local DRAGON_RANGE = 50 -- Dragon in human form
local DRAGON_FORM_RANGE = 80 -- the big dragon, it still hit at 100 studs and missed at 130 (place version 478)
local VENOM_INTERVAL = 0.35
local ATTACK_INTERVAL = 0.1
local combatGlobal = require(replicated:WaitForChild("Global"))
local registerAttack = replicated.Modules.Net:WaitForChild("RE/RegisterAttack")
local function targetsNear(character, position, reach)
local targets = {}
for _, folder in ipairs({ workspace.Enemies, workspace.Characters }) do
for _, model in ipairs(folder:GetChildren()) do
local humanoid = model ~= character and model:FindFirstChildOfClass("Humanoid")
local root = humanoid and humanoid.Health > 0 and model:FindFirstChild("HumanoidRootPart")
if root then
local distance = (root.Position - position).Magnitude
if distance <= reach then
table.insert(targets, { model = model, part = model:FindFirstChild("Head") or root, root = root, distance = distance })
end
end
end
end
table.sort(targets, function(a, b)
return a.distance < b.distance
end)
return targets
end
local function findFruit(character)
for _, holder in ipairs({ character, plr.Backpack }) do
for _, tool in ipairs(holder:GetChildren()) do
if tool:IsA("Tool") and tool.ToolTip == "Blox Fruit" then
return tool:FindFirstChild("LeftClickRemote")
end
end
end
end
local venomCombo, venomNext = 0, 0
local function venomClick(tool, click, from, aim)
if os.clock() < venomNext then
return
end
local transformed = tool:FindFirstChild("Transformed")
venomNext = os.clock() + VENOM_INTERVAL
if transformed and transformed.Value then
local flat = (aim - from) * Vector3.new(1, 0, 1)
local direction = flat.Magnitude > 0.1 and flat.Unit or Vector3.zAxis
venomCombo = venomCombo % 4 + 1
if venomCombo == 4 then
click:FireServer(direction, 4, true, aim, game:GetService("HttpService"):GenerateGUID(false), 1)
else
click:FireServer(direction, venomCombo, true, aim)
end
else
venomCombo = venomCombo % 3 + 1
click:FireServer("Hold", venomCombo)
task.wait(0.05)
click:FireServer("Release", aim)
end
end
FastAttackStep = function()
local character = plr.Character
local root = character and character:FindFirstChild("HumanoidRootPart")
local humanoid = character and character:FindFirstChildOfClass("Humanoid")
local tool = character and character:FindFirstChildOfClass("Tool")
local dragon = character and (character:FindFirstChild("WesternDragonRig") or character:FindFirstChild("EasternBloxfruitsDragon")) ~= nil
if not root or not humanoid or humanoid.Health <= 0 or not (tool or dragon) then
return
end
local targets = targetsNear(character, root.Position, dragon and DRAGON_FORM_RANGE or MELEE_RANGE)
local nearest = targets[1]
if not nearest then
return
end
if tool and (tool.ToolTip == "Melee" or tool.ToolTip == "Sword"
or (tool.ToolTip == "Blox Fruit" and not tool:FindFirstChild("LeftClickRemote"))) then
local hits = {}
for _, target in ipairs(targets) do
table.insert(hits, { target.model, target.root })
end
registerAttack:FireServer(0)
combatGlobal.SendHitsToServer(nearest.part, hits)
end
if tool and tool.Name == "Venom-Venom" then
local click = tool:FindFirstChild("LeftClickRemote")
if click and nearest.distance <= VENOM_RANGE then
venomClick(tool, click, root.Position, nearest.root.Position)
end
elseif nearest.distance <= (dragon and DRAGON_FORM_RANGE or tool and tool.Name == "Dragon-Dragon" and DRAGON_RANGE or FRUIT_RANGE) then
local click = findFruit(character)
if click then
local direction = nearest.root.Position - root.Position
click:FireServer(direction.Magnitude > 0.1 and direction.Unit or root.CFrame.LookVector, 1, true)
end
end
end
local input = game:GetService("UserInputService")
local PASSIVE = { "ESP", "Esp", "Hide", "Remove", "Infinite", "Notif", "Boost", "FPS", "Turn_on", "Haki", "Anti", "Walk", "Jump", "Speed", "Screen", "Turnon", "Show", "Rejoin", "Fog", "Clear", "Keep", "Stop", "Skip", "Mute", "Alert", "Give" }
local tappedAt, touchAt, touchFrom = -math.huge, 0, nil
local working, workingAt = false, 0
VoidRuntime.Connect(input.InputBegan, function(object, taken)
if not taken and object.UserInputType == Enum.UserInputType.Touch then
touchAt, touchFrom = os.clock(), object.Position
end
end)
VoidRuntime.Connect(input.InputEnded, function(object)
if touchFrom and object.UserInputType == Enum.UserInputType.Touch then
if os.clock() - touchAt < 0.3 and (object.Position - touchFrom).Magnitude < 14 then
tappedAt = os.clock()
end
touchFrom = nil
end
end)
function VoidRuntime.FeatureOn()
if os.clock() - workingAt > 1 then
workingAt, working = os.clock(), false
for name, handle in pairs(VoidRuntime.Window and VoidRuntime.Window.Flags or {}) do
local ok, value = pcall(function()
return handle:Get()
end)
if ok and value == true and not VoidRuntime.OnByDefault[name] then
local passive = false
for _, word in ipairs(PASSIVE) do
passive = passive or name:find(word, 1, true) ~= nil
end
if not passive then
working = name
break
end
end
end
end
return working
end
task.spawn(function()
while task.wait(_G.Seriality and ATTACK_INTERVAL or 0.5) do
if _G.Seriality and (VoidRuntime.FeatureOn() or os.clock() - tappedAt < 0.8
or not input.TouchEnabled and input:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)) then
pcall(FastAttackStep)
end
end
end)
end
local SERVERS_STATE = {
servers   = {},
jobs      = {},   -- label -> jobId
myJob     = nil,
fetching  = false,
hideFull  = true,
minPlayers = 0,
region    = "All",
sortBy    = "Players (High to Low)",
autoRef   = false,
}
local SERVER_ADJ = {
"Big", "Small", "Large", "Strong", "Powerful", "Weak", "Overpowered",
"Bad", "Odd", "Rich", "Short", "Adorable", "Alive", "Colorful", "Angry",
"Good", "Beautiful", "Ugly", "Hot", "Cold", "Evil", "Famous", "Original",
"Unoriginal", "Kind", "Nice", "Real", "Expensive", "Wild", "Wide", "Fake",
"Proud", "Super", "Strange", "Wrong", "Right", "Talented", "Complex",
"Pure", "Fancy", "Lucky", "Fresh", "Fantastic", "Dull", "Dizzy", "Eternal",
"Mental", "Infinite", "Rogue",
}
local SERVER_NOUN = {
"TAWG", "Robson", "Krazy", "Fruit", "Realm", "World", "Place", "Experience",
"Dog", "Cat", "Guy", "Bird", "Legion", "Gank", "Family", "Sun", "Moon",
"Gun", "Sword", "Melee", "Defense", "Bomb", "Spike", "Chop", "Spring",
"Smoke", "Flame", "Ice", "Sand", "Dark", "Light", "Rubber", "Barrier",
"Magma", "Tiger", "Quake", "Buddha", "Spider", "Phoenix", "Rumble", "Love",
"Door", "Paw", "Gravity", "Dough", "Venom", "Control", "Dragon", "Falcon",
"Diamond", "Kilo", "Shark", "Human", "Angel", "Rabbit", "Spin", "Topic",
"Red", "Blue", "Green", "Yellow", "Soul", "Shadow",
}
local function serversName(job)
local hex = "0x" .. tostring(job):gsub("-", ""):sub(1, 7)
local rng = Random.new(tonumber(hex) or 0)
return SERVER_ADJ[rng:NextInteger(1, #SERVER_ADJ)] .. " "
.. SERVER_NOUN[rng:NextInteger(1, #SERVER_NOUN)]
.. " #" .. string.format("%04d", rng:NextInteger(1, 9999))
end
local function serversComma(n)
local s = tostring(math.floor(tonumber(n) or 0))
;(function()
while true do
local k
s, k = s:gsub("^(-?%d+)(%d%d%d)", "%1,%2")
if k == 0 then break end
end
end)()
return s
end
do
local HUNT_FILE = "VantaHub/event-hunt.json"
local HUNT_MAX = 40
local function huntRemote(...)
local ok, res = pcall(function(...)
return game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer(...)
end, ...)
return ok and res or nil
end
local function huntLocation(name)
local locations = workspace:FindFirstChild("_WorldOrigin") and workspace._WorldOrigin:FindFirstChild("Locations")
return locations ~= nil and locations:FindFirstChild(name) ~= nil
end
local function huntBoss(name)
local rs = game:GetService("ReplicatedStorage"):FindFirstChild(name)
local enemies = workspace:FindFirstChild("Enemies")
local mob = enemies and enemies:FindFirstChild(name)
if mob then
local hum = mob:FindFirstChildOfClass("Humanoid")
return hum == nil or hum.Health > 0
end
return rs ~= nil
end
local HUNT_EVENTS = {
{ "Full Moon", function()
return Getmoon() == "http://www.roblox.com/asset/?id=9709149431"
end },
{ "Mirage Island", function() return huntLocation("Mirage Island") end },
{ "Kitsune Island", function()
local map = workspace:FindFirstChild("Map")
return map ~= nil and map:FindFirstChild("KitsuneIsland") ~= nil
end },
{ "Prehistoric Island", function() return huntLocation("Prehistoric Island") end },
{ "Frozen Dimension", function() return huntLocation("Frozen Dimension") end },
{ "Rip Indra", function()
local enemies = workspace:FindFirstChild("Enemies")
return game:GetService("ReplicatedStorage"):FindFirstChild("rip_indra True Form") ~= nil
or (enemies ~= nil and enemies:FindFirstChild("rip_indra") ~= nil)
end },
{ "Dough King", function() return huntBoss("Dough King") end },
{ "Cake Prince", function()
local res = huntRemote("CakePrinceSpawner")
return type(res) == "string" and #res < 86
end },
{ "Legendary Sword Dealer", function()
return huntRemote("LegendarySwordDealer", "1") or huntRemote("LegendarySwordDealer", "2")
or huntRemote("LegendarySwordDealer", "3") and true or false
end },
}
for _, boss in ipairs(BossList or {}) do
local name = boss
table.insert(HUNT_EVENTS, { "Boss: " .. name, function() return huntBoss(name) end })
end
local HUNT_NAMES, HUNT_CHECK = { "Any (fullest server)" }, {}
for _, ev in ipairs(HUNT_EVENTS) do
table.insert(HUNT_NAMES, ev[1])
HUNT_CHECK[ev[1]] = ev[2]
end
local function huntHere(name)
local check = HUNT_CHECK[name]
if not check then return false end
local ok, res = pcall(check)
return ok and res and true or false
end
local function huntRead()
local ok, data = pcall(function()
return isfile(HUNT_FILE) and game:GetService("HttpService"):JSONDecode(readfile(HUNT_FILE))
end)
return ok and type(data) == "table" and data or nil
end
local function huntWrite(data)
pcall(function()
if not isfolder("VantaHub") then makefolder("VantaHub") end
if data then
writefile(HUNT_FILE, game:GetService("HttpService"):JSONEncode(data))
elseif isfile(HUNT_FILE) then
delfile(HUNT_FILE)
end
end)
end
SERVERS_STATE.event = "Any (fullest server)"
local function huntPick(skip)
local best, bestCount = nil, -1
local maxP = game.Players.MaxPlayers or 12
for job, info in pairs(SERVERS_STATE.servers) do
local count = tonumber(info.Count) or 0
if job ~= SERVERS_STATE.myJob and job ~= game.JobId and not (skip and skip[job])
and count < maxP - 1 and count > bestCount then
best, bestCount = job, count
end
end
return best
end
local function huntStatus(text)
if HuntLabel then HuntLabel:SetText(text) end
end
local huntStep
function huntStep(hunt)
if huntHere(hunt.event) then
huntWrite(nil)
huntStatus(("<Success>\u{25CF}</Success>  Found %s here after %d server(s)"):format(hunt.event, hunt.checked))
pcall(function()
lib:Notify({ Title = "Event found", Description = hunt.event .. " is in this server", Duration = 8 })
end)
return
end
if hunt.checked >= HUNT_MAX then
huntWrite(nil)
huntStatus(("<Error>\u{25CF}</Error>  No %s in %d servers - stopped"):format(hunt.event, hunt.checked))
return
end
hunt.tried = hunt.tried or {}
hunt.tried[game.JobId] = true
local job = huntPick(hunt.tried)
if not job then
huntStatus("Waiting for the server list...")
return
end
hunt.checked += 1
hunt.tried[job] = true
huntWrite(hunt)
VoidRuntime.QueueLoader()
huntStatus(("Searching %s - server %d/%d, hopping..."):format(hunt.event, hunt.checked, HUNT_MAX))
serversJoin(job)
task.delay(45, function()
if huntRead() then huntStep(hunt) end
end)
end
local function huntStart(name)
if name == "Any (fullest server)" then
local job = huntPick()
if job then serversJoin(job) else ServersStatus:SetText("No open servers - hit Refresh") end
return
end
local hunt = { event = name, checked = 0 }
huntWrite(hunt)
huntStep(hunt)
end
GRP_Servers_Browser = t15.Servers:AddLeftGroupbox("Server Browser")
do
ServersStatus = GRP_Servers_Browser:AddLabel("Status: loading servers...")
EventDropdown = GRP_Servers_Browser:AddDropdown("Servers_Event", {
Text = "Event Filter",
Values = HUNT_NAMES,
Default = "Any (fullest server)",
Callback = function(v)
SERVERS_STATE.event = (type(v) == "string" and v ~= "") and v or "Any (fullest server)"
local name = SERVERS_STATE.event
if HUNT_CHECK[name] then
huntStatus(huntHere(name) and ("<Success>\u{25CF}</Success>  " .. name .. " is in this server")
or ("<Error>\u{25CF}</Error>  " .. name .. " is not in this server"))
else
huntStatus("Joins the fullest open server")
end
end,
})
GRP_Servers_Browser:AddButton({
Text = "Join Best Server",
Func = function()
huntStart(SERVERS_STATE.event)
end,
})
GRP_Servers_Browser:AddButton({
Text = "Stop Event Search",
Func = function()
huntWrite(nil)
huntStatus("Event search stopped")
end,
})
GRP_Servers_Browser:AddButton({
Text = "Refresh Server List",
Func = function()
serversFetch()
end,
})
HuntLabel = GRP_Servers_Browser:AddLabel("Pick an event, then Join Best Server hops until it is found")
ServersTable = GRP_Servers_Browser:AddTable({
Name = "Live Servers",
Desc = "Click a row to join that server",
Columns = {
{ Name = "SERVER", Key = "Server", Width = 150 },
{ Name = "REGION", Key = "Region", Width = 70 },
{ Name = "PLAYERS", Key = "Players", Width = 64, Align = "center",
Format = function(v)
return tostring(v) .. "/" .. tostring(game.Players.MaxPlayers or 12)
end },
{ Name = "BOUNTY", Key = "Bounty", Width = 70, Align = "right" },
{ Name = "JOB", Key = "JobShort", Width = 76, Align = "right" },
},
Rows = {},
MaxRows = 12,
SortBy = "Players",
SortDescending = true,
EmptyText = "No servers - hit Refresh",
SearchPlaceholder = "Filter by server, region or job id...",
Callback = function(row)
serversJoin(row and row.Job)
end,
})
end
GRP_Servers_Filters = t15.Servers:AddRightGroupbox("Filters")
do
GRP_Servers_Filters:AddToggle("Servers_Auto_Refresh", {
Text = "Auto Refresh (60s)",
Default = false,
Callback = function(v)
SERVERS_STATE.autoRef = v
end,
})
RegionDropdown = GRP_Servers_Filters:AddDropdown("Servers_Region", {
Text = "Region Filter",
Values = { "All" },
Default = "All",
Callback = function(v)
SERVERS_STATE.region = (type(v) == "string" and v ~= "") and v or "All"
serversRender()
end,
})
GRP_Servers_Filters:AddToggle("Servers_Hide_Full", {
Text = "Hide Full Servers",
Default = false,
Callback = function(v)
SERVERS_STATE.hideFull = v ~= false
serversRender()
end,
})
GRP_Servers_Filters:AddSlider({
Text = "Min Players",
Min = 0,
Max = math.max(game.Players.MaxPlayers or 60, 12),
Default = 0,
Rounding = 0,
Callback = function(v)
SERVERS_STATE.minPlayers = math.floor(tonumber(v) or 0)
serversRender()
end,
})
ServersCurrent = GRP_Servers_Filters:AddLabel("Current server: ?")
ServersPing = GRP_Servers_Filters:AddLabel("Your Ping: ...")
spawn(function()
while task.wait(2) do
pcall(function()
local stats = game:GetService("Stats")
local item = stats.Network:FindFirstChild("ServerStatsItem")
local net = item and item:FindFirstChild("Network Ping")
local data = item and item:FindFirstChild("Data Ping")
if net then
ServersPing:SetText(("Your Ping: %d ms (data: %d ms)")
:format(math.floor(tonumber(net:GetValue()) or 0),
math.floor(tonumber(data and data:GetValue()) or 0)))
end
end)
end
end)
end
task.defer(function()
local hunt = huntRead()
if not hunt or type(hunt.event) ~= "string" or not HUNT_CHECK[hunt.event] then
return
end
hunt.checked = tonumber(hunt.checked) or 0
huntStatus(("Checking this server for %s..."):format(hunt.event))
local t0 = os.clock()
while os.clock() - t0 < 12 do
if huntHere(hunt.event) then break end
task.wait(1)
end
local t1 = os.clock()
while next(SERVERS_STATE.servers) == nil and os.clock() - t1 < 25 do
task.wait(0.5)
end
if huntRead() then
huntStep(hunt)
end
end)
end
function serversRender()
local st = SERVERS_STATE
local maxP = game.Players.MaxPlayers or 60
local regions = {}
for _, info in pairs(st.servers) do
local r = tostring(info.Region or "?")
regions[r] = true
end
local regionList = { "All" }
for r in pairs(regions) do
table.insert(regionList, r)
end
table.sort(regionList, function(a, b)
if a == "All" then return true end
if b == "All" then return false end
return a:lower() < b:lower()
end)
RegionDropdown:SetOptions(regionList, { KeepSelection = true, Silent = true })
local selRegion = RegionDropdown:Get()
if type(selRegion) ~= "string" or selRegion == "" then selRegion = "All" end
st.region = selRegion
local list = {}
for job, info in pairs(st.servers) do
local count = tonumber(info.Count) or 0
local region = tostring(info.Region or "?")
if st.region == "All" or region == st.region then
if not (st.hideFull and count >= maxP) then
if count >= st.minPlayers then
table.insert(list, { Job = job, Region = region, Count = count, Bounty = tonumber(info.Bounty) or 0 })
end
end
end
end
local sortBy = st.sortBy
table.sort(list, function(a, b)
if sortBy == "Players (Low to High)" then return a.Count < b.Count end
if sortBy == "Bounty (High to Low)" then return a.Bounty > b.Bounty end
if sortBy == "Bounty (Low to High)" then return a.Bounty < b.Bounty end
if sortBy == "Region (A to Z)" then
if a.Region:lower() ~= b.Region:lower() then return a.Region:lower() < b.Region:lower() end
return a.Count > b.Count
end
if sortBy == "Region (Z to A)" then
if a.Region:lower() ~= b.Region:lower() then return a.Region:lower() > b.Region:lower() end
return a.Count > b.Count
end
return a.Count > b.Count
end)
local rows = {}
st.jobs = {}
local shown = math.min(#list, 500)
for i = 1, shown do
local s = list[i]
rows[#rows + 1] = {
Server  = ((s.Job == st.myJob) and "[YOU] " or "") .. serversName(s.Job),
Region  = s.Region,
Players = s.Count,
Bounty  = s.Bounty,
Job     = s.Job,
JobShort = tostring(s.Job):sub(1, 8),
}
end
ServersTable:SetRows(rows, true)
ServersStatus:SetText(("Status: <Success>%d live servers</Success> <Muted>(showing %d, %d regions) - updated %s</Muted>")
:format(#list, #rows, #regionList - 1, os.date("%H:%M:%S")))
if st.myJob then
local mine = st.servers[st.myJob]
if mine then
ServersCurrent:SetText(("Current: %s | %s | %d/%d players")
:format(serversName(st.myJob), tostring(mine.Region or "?"),
tonumber(mine.Count) or 0, maxP))
else
ServersCurrent:SetText("Current: " .. serversName(st.myJob))
end
end
end
function serversFetch()
local st = SERVERS_STATE
if st.fetching then return end
local remote = game.ReplicatedStorage:FindFirstChild("__ServerBrowser")
if not remote or not remote:IsA("RemoteFunction") then
ServersStatus:SetText("Server browser remote not found")
return
end
st.fetching = true
ServersStatus:SetText("Fetching servers...")
task.spawn(function()
local okJob, myJob = pcall(function()
return remote:InvokeServer("getjob")
end)
st.myJob = okJob and myJob or nil
local merged, done = {}, 0
for page = 1, 100 do
task.delay(page * 0.02, function()
local ok, res = pcall(function()
return remote:InvokeServer(page)
end)
if ok and type(res) == "table" then
for job, info in pairs(res) do
merged[job] = info
end
end
done = done + 1
end)
end
local t0 = os.clock()
while done < 100 and os.clock() - t0 < 20 do
task.wait(0.1)
end
if next(merged) == nil then
ServersStatus:SetText("Native list empty - using web list...")
for _, s in ipairs(voidHTTPServers(5)) do
merged[s.Job] = { Count = s.Count, Region = s.Region }
end
end
st.servers = merged
st.fetching = false
serversRender()
end)
end
function serversJoin(job)
local st = SERVERS_STATE
if type(job) ~= "string" or job == "" then
ServersStatus:SetText("Pick a server from the list first")
return
end
if st.myJob and job == st.myJob then
ServersStatus:SetText("You are already on that server")
return
end
ServersStatus:SetText("Joining " .. serversName(job) .. "...")
local remote = game.ReplicatedStorage:FindFirstChild("__ServerBrowser")
local joined = false
if remote then
local ok, err = pcall(function()
remote:InvokeServer("teleport", job)
end)
if not ok then
ServersStatus:SetText("Native join failed - using TeleportService...")
pcall(function()
VoidRuntime.NativeJoin(job)
end)
else
joined = true
task.delay(5, function()
if game.JobId == (SERVERS_STATE.myJob or game.JobId) then
pcall(function()
VoidRuntime.NativeJoin(job)
end)
end
end)
end
end
if not joined and not remote then
pcall(function()
VoidRuntime.NativeJoin(job)
end)
end
end
spawn(function()
while task.wait(1) do
pcall(function()
if SERVERS_STATE.autoRef and not SERVERS_STATE.fetching then
local last = SERVERS_STATE._lastAuto or 0
if os.clock() - last >= 60 then
SERVERS_STATE._lastAuto = os.clock()
serversFetch()
end
end
end)
end
end)
task.defer(function()
task.wait(1)
VoidRuntime.LoadResume()
serversFetch()
end)
lib:Notify({
Title = "Vanta Hub",
Description = "Loaded. The floating button hides and shows this menu.",
Icon = "rbxassetid://101833678008843",
Duration = 5
})
VoidRuntime.Built = true
task.delay(1.5, VoidRuntime.PlayOpening)
