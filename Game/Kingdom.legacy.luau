local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local WIN = 5
local over = false
local kingdoms, villages = {}, {}
local rgb, V = Color3.fromRGB, Vector3.new
local STONE, WOOD, IRON = rgb(125, 122, 118), rgb(95, 65, 40), rgb(75, 78, 85)
local M = Enum.Material

local function make(size, pos, color, material, parent)
	local p = Instance.new("Part")
	p.Size, p.Position, p.Color = size, pos, color
	p.Material = material or M.SmoothPlastic
	p.Anchored = true
	p.Parent = parent or workspace
	return p
end

local function label(part, text)
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(150, 22)
	gui.StudsOffsetWorldSpace = V(0, 7, 0)
	gui.MaxDistance = 70
	gui.Parent = part
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.TextColor3 = Color3.new(1, 1, 1)
	t.TextStrokeTransparency = 0.3
	t.Font = Enum.Font.GothamBold
	t.TextSize = 13
	t.Text = text
	t.Parent = gui
	return t
end

local function prompt(part, text, key, lift, action)
	local p = Instance.new("ProximityPrompt")
	p.ActionText = text
	p.KeyboardKeyCode = key
	p.UIOffset = Vector2.new(0, lift)
	p.HoldDuration = 0.6
	p.MaxActivationDistance = 14
	p.RequiresLineOfSight = false
	p.Parent = part
	p.Triggered:Connect(action)
end

local function soldier(color)
	local m = Instance.new("Model")
	m.WorldPivot = CFrame.new()
	for _, x in ipairs({ -0.5, 0.5 }) do
		make(V(0.8, 2, 0.8), V(x, 1, 0), IRON, M.Metal, m)
	end
	make(V(2, 2, 1), V(0, 3, 0), color, M.Fabric, m)
	make(V(1.1, 1.1, 1.1), V(0, 4.55, 0), rgb(225, 180, 140), nil, m)
	make(V(1.3, 0.6, 1.3), V(0, 5.3, 0), IRON, M.Metal, m)
	make(V(0.2, 7, 0.2), V(1.3, 3.5, -0.3), WOOD, M.Wood, m)
	make(V(0.3, 2, 1.5), V(-1.2, 3, -0.3), color, M.Metal, m)
	for _, p in ipairs(m:GetChildren()) do p.CanCollide = false end
	m.Parent = workspace
	return m
end

local function troops(list, amount, color)
	while #list < amount do table.insert(list, soldier(color)) end
	while #list > amount do table.remove(list):Destroy() end
end

local function count(k)
	local n = 0
	for _, v in ipairs(villages) do
		if v.owner == k then n += 1 end
	end
	return n
end

local function kingdomOf(player)
	for _, k in ipairs(kingdoms) do
		if k.player == player then return k end
	end
end

local function refresh()
	for _, v in ipairs(villages) do
		local color = v.owner and v.owner.color or rgb(170, 170, 170)
		v.text.Text = v.res .. " · " .. (v.owner and v.owner.name or "Free") .. " · " .. v.guards
		v.flag.Color = color
		troops(v.men, math.min(6, v.guards), color)
		for i, m in ipairs(v.men) do
			m:PivotTo(CFrame.new(v.pos + V(-10 + i * 3, 0, -7)))
			for _, p in ipairs(m:GetChildren()) do
				if p.Material == M.Fabric then p.Color = color end
			end
		end
	end
	for _, k in ipairs(kingdoms) do
		troops(k.men, k.player and math.min(12, k.army) or 0, k.color)
		local hud = k.player and k.player:FindFirstChild("PlayerGui") and k.player.PlayerGui:FindFirstChild("Hud")
		if hud then
			hud.Info.Text = string.format("%s\n🌾 %d   🥈 %d   🥇 %d   💎 %d   ⚔ %d   🏘 %d/%d",
				k.name, k.Wheat, k.Silver, k.Gold, k.Diamond, k.army, count(k), WIN)
		end
		if count(k) >= WIN and not over then
			over = true
			local msg = Instance.new("Message")
			msg.Text = k.name .. " takes the throne!"
			msg.Parent = workspace
		end
	end
end

local function recruit(k)
	if k.Wheat >= 20 and k.Silver >= 10 then
		k.Wheat -= 20
		k.Silver -= 10
		k.army += 5
	end
end

local function attack(k, v)
	if k.army > v.guards then
		k.army -= v.guards
		v.owner = k
		v.guards = math.min(3, k.army)
		k.army -= v.guards
	else
		v.guards -= math.floor(k.army / 2)
		k.army = math.floor(k.army / 2)
	end
end

local function castle(k)
	local s = V(math.sign(k.pos.X), 0, math.sign(k.pos.Z))
	local function block(x, y, z, sx, sy, sz, color, material)
		return make(V(sx, sy, sz), k.pos + V(x * s.X, y, z * s.Z), color or STONE, material or M.Cobblestone)
	end
	-- outer walls, gate faces the middle on the x side
	block(50, 9, 0, 4, 18, 100)
	block(0, 9, 50, 100, 18, 4)
	block(0, 9, -50, 100, 18, 4)
	for _, z in ipairs({ -31, 31 }) do block(-50, 9, z, 4, 18, 38) end
	block(-50, 20, 0, 6, 4, 26)
	for i = -48, 48, 8 do
		block(50, 19.5, i, 4, 3, 4)
		block(i, 19.5, 50, 4, 3, 4)
		block(i, 19.5, -50, 4, 3, 4)
	end
	-- round towers with roofs
	for _, c in ipairs({ { 50, 50 }, { 50, -50 }, { -50, 50 }, { -50, -50 }, { -50, 16 }, { -50, -16 } }) do
		local t = block(c[1], 14, c[2], 28, 12, 12)
		t.Shape = Enum.PartType.Cylinder
		t.Orientation = V(0, 0, 90)
		for i = 0, 3 do
			block(c[1], 29 + i * 2, c[2], 13 - i * 3, 2, 13 - i * 3, k.color, M.Slate)
		end
		block(c[1], 40, c[2], 0.5, 8, 0.5, WOOD, M.Wood)
		block(c[1], 42, c[2] + 2.5, 0.3, 3, 5, k.color, M.Fabric)
	end
	-- great hall with a wide door
	block(22, 0.3, 0, 36, 0.6, 40, WOOD, M.WoodPlanks)
	block(40, 10, 0, 2, 20, 40)
	block(22, 10, 20, 36, 20, 2)
	block(22, 10, -20, 36, 20, 2)
	for _, z in ipairs({ -13, 13 }) do block(4, 10, z, 2, 20, 14) end
	block(4, 17, 0, 2, 6, 12)
	label(block(22, 21, 0, 40, 2, 44, k.color, M.Slate), k.name)
	block(36, 3, 0, 4, 5, 5, rgb(200, 160, 50), M.Metal)
	block(39, 6, 0, 1, 11, 5, rgb(200, 160, 50), M.Metal)
	block(20, 0.7, 0, 30, 0.2, 6, k.color, M.Fabric)
end

local houses = {
	{ "House Frostmere", rgb(120, 160, 210), V(-350, 0, -350) },
	{ "House Emberlyn", rgb(170, 35, 30), V(350, 0, 350) },
	{ "House Thornwood", rgb(40, 110, 55), V(350, 0, -350) },
	{ "House Duskvale", rgb(95, 45, 130), V(-350, 0, 350) },
}

for _, h in ipairs(houses) do
	local k = { name = h[1], color = h[2], pos = h[3], Wheat = 40, Silver = 20, Gold = 0, Diamond = 0, army = 10, men = {} }
	table.insert(kingdoms, k)
	castle(k)
	local s = V(math.sign(k.pos.X), 0, math.sign(k.pos.Z))
	local function station(z, text, action)
		local p = make(V(5, 3, 5), k.pos + V(-s.X * 20, 1.5, z), WOOD, M.WoodPlanks)
		label(p, text)
		prompt(p, text, Enum.KeyCode.E, 0, function(player)
			if not over and k.player == player then
				action()
				refresh()
			end
		end)
	end
	station(28, "Recruit 5 (20🌾 10🥈)", function() recruit(k) end)
	station(-28, "Royal Guard 10 (5💎)", function()
		if k.Diamond >= 5 then
			k.Diamond -= 5
			k.army += 10
		end
	end)
end

local spots = {
	{ -70, -150, "Wheat" }, { 70, 150, "Wheat" }, { 150, -70, "Wheat" }, { -150, 70, "Wheat" },
	{ 70, -150, "Silver" }, { -70, 150, "Silver" }, { 150, 70, "Silver" }, { -150, -70, "Silver" },
	{ -60, 0, "Gold" }, { 60, 0, "Gold" }, { 0, -60, "Diamond" }, { 0, 60, "Diamond" },
}

for _, sp in ipairs(spots) do
	local pos = V(sp[1], 0, sp[2]) * 2.3
	local well = make(V(4, 3, 4), pos + V(0, 1.5, 0), STONE, M.Cobblestone)
	make(V(0.5, 14, 0.5), pos + V(-3, 7, 0), WOOD, M.Wood)
	local flag = make(V(5, 3, 0.3), pos + V(-0.3, 12, 0), STONE, M.Fabric)
	for _, o in ipairs({ V(18, 0, 8), V(-18, 0, 8), V(0, 0, 20) }) do
		make(V(10, 7, 9), pos + o + V(0, 3.5, 0), rgb(200, 180, 140), M.WoodPlanks)
		for i = 0, 2 do
			make(V(12, 1.5, 11 - i * 4), pos + o + V(0, 7.7 + i * 1.5, 0), rgb(110, 70, 40), M.Slate)
		end
		make(V(2.5, 4, 0.4), pos + o + V(0, 2, -4.6), WOOD, M.Wood)
	end
	local v = { res = sp[3], pos = pos, guards = (sp[3] == "Gold" or sp[3] == "Diamond") and 12 or 6, flag = flag, text = label(well, ""), men = {}, burnAt = 0 }
	table.insert(villages, v)

	prompt(well, "Attack / Reinforce", Enum.KeyCode.E, 0, function(player)
		local k = kingdomOf(player)
		if over or not k then return end
		if v.owner ~= k then
			attack(k, v)
		elseif k.Gold >= 10 then
			k.Gold -= 10
			v.guards += 5
		end
		refresh()
	end)
	prompt(well, "Dragon fire", Enum.KeyCode.F, 80, function(player)
		local k = kingdomOf(player)
		if over or not k or not k.dragon or v.owner == k or os.clock() < v.burnAt then return end
		v.burnAt = os.clock() + 60
		v.guards = math.max(0, v.guards - 10)
		local fire = Instance.new("Fire")
		fire.Size = 30
		fire.Parent = well
		task.delay(4, function() fire:Destroy() end)
		refresh()
	end)
end

local altar = make(V(12, 3, 12), V(0, 1.5, 0), rgb(60, 20, 20), M.Basalt)
label(altar, "Dragon Altar (10💎)")
prompt(altar, "Tame dragon", Enum.KeyCode.E, 0, function(player)
	local k = kingdomOf(player)
	if over or not k or k.dragon or k.Diamond < 10 then return end
	k.Diamond -= 10
	k.dragon = true
	local top = k.pos + V(0, 60, 0)
	make(V(14, 11, 40), top, k.color, M.Slate)
	make(V(10, 8, 16), top + V(0, 8, -26), k.color, M.Slate)
	make(V(90, 1.5, 24), top, k.color, M.Slate)
	refresh()
end)

local function horse(char, hum)
	local root = char:FindFirstChild("HumanoidRootPart")
	local m = Instance.new("Model")
	m.Name = "Horse"
	local function add(size, offset, color)
		local p = make(size, V(0, 0, 0), color or rgb(110, 70, 40), M.SmoothPlastic, m)
		p.Anchored, p.CanCollide, p.Massless = false, false, true
		p.CFrame = root.CFrame * offset
		local w = Instance.new("WeldConstraint")
		w.Part0, w.Part1, w.Parent = root, p, p
	end
	add(V(2.2, 2.2, 5), CFrame.new(0, -2, 0))
	add(V(1.2, 2.8, 1.4), CFrame.new(0, -0.6, -2.7) * CFrame.Angles(math.rad(-30), 0, 0))
	add(V(1.2, 1.2, 2.2), CFrame.new(0, 0.7, -3.9))
	add(V(0.5, 2.5, 0.6), CFrame.new(0, -2.2, 2.9), rgb(40, 25, 15))
	for _, x in ipairs({ -0.8, 0.8 }) do
		for _, z in ipairs({ -2, 2 }) do
			add(V(0.6, 2.6, 0.6), CFrame.new(x, -4.2, z))
		end
	end
	m.Parent = char
	hum.HipHeight += 2.5
	hum.WalkSpeed = 60
	return m
end

local function giveHorse(player, char)
	local hum = char:WaitForChild("Humanoid")
	local tool = Instance.new("Tool")
	tool.Name = "Horse"
	tool.RequiresHandle = false
	local mount
	tool.Equipped:Connect(function()
		if not mount then mount = horse(char, hum) end
	end)
	tool.Unequipped:Connect(function()
		if mount then
			mount:Destroy()
			mount = nil
			hum.HipHeight -= 2.5
			hum.WalkSpeed = 16
		end
	end)
	tool.Parent = player:WaitForChild("Backpack")
end

local function join(player)
	local gui = Instance.new("ScreenGui")
	gui.Name = "Hud"
	gui.ResetOnSpawn = false
	local t = Instance.new("TextLabel")
	t.Name = "Info"
	t.AnchorPoint = Vector2.new(0.5, 0)
	t.Position = UDim2.new(0.5, 0, 0, 8)
	t.Size = UDim2.fromOffset(430, 48)
	t.BackgroundColor3 = rgb(25, 20, 15)
	t.BackgroundTransparency = 0.2
	t.TextColor3 = rgb(240, 220, 170)
	t.Font = Enum.Font.GothamBold
	t.TextSize = 15
	t.Text = "Spectating"
	Instance.new("UICorner", t)
	Instance.new("UIStroke", t).ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	t.Parent = gui
	gui.Parent = player:WaitForChild("PlayerGui")

	for _, k in ipairs(kingdoms) do
		if not k.player then
			k.player = player
			local function spawned(char)
				task.wait(0.5)
				local gate = k.pos + V(-math.sign(k.pos.X) * 70, 5, 0)
				char:PivotTo(CFrame.lookAt(gate, V(k.pos.X, 5, k.pos.Z)))
				giveHorse(player, char)
			end
			player.CharacterAdded:Connect(spawned)
			if player.Character then task.spawn(spawned, player.Character) end
			break
		end
	end
	refresh()
end

Players.PlayerAdded:Connect(join)
for _, p in ipairs(Players:GetPlayers()) do task.spawn(join, p) end
Players.PlayerRemoving:Connect(function(player)
	local k = kingdomOf(player)
	if k then
		k.player = nil
		refresh()
	end
end)

RunService.Heartbeat:Connect(function(dt)
	for _, k in ipairs(kingdoms) do
		local root = k.player and k.player.Character and k.player.Character:FindFirstChild("HumanoidRootPart")
		if root then
			for i, m in ipairs(k.men) do
				local spot = root.CFrame * V(((i - 1) % 4 - 1.5) * 4, 0, 7 + math.floor((i - 1) / 4) * 4)
				local goal = CFrame.new(spot.X, 0, spot.Z) * root.CFrame.Rotation
				m:PivotTo(m:GetPivot():Lerp(goal, math.min(1, dt * 6)))
			end
		end
	end
end)

refresh()
while not over do
	task.wait(5)
	for _, v in ipairs(villages) do
		if v.owner then
			v.owner[v.res] += v.res == "Diamond" and 1 or 10
		end
	end
	for _, k in ipairs(kingdoms) do
		k.Wheat += 5
		k.Silver += 3
		if not k.player and not over and math.random() < 0.3 then
			recruit(k)
			local targets = {}
			for _, v in ipairs(villages) do
				if v.owner ~= k and k.army > v.guards then table.insert(targets, v) end
			end
			if #targets > 0 then attack(k, targets[math.random(#targets)]) end
		end
	end
	refresh()
end