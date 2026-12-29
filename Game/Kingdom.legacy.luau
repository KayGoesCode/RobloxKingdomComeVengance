local Players = game:GetService("Players")

local WIN = 5
local gameOver = false
local kingdoms, villages = {}, {}

local function make(size, pos, color, material, parent)
	local p = Instance.new("Part")
	p.Size, p.Position, p.Color = size, pos, color
	p.Material = material or Enum.Material.SmoothPlastic
	p.Anchored = true
	p.Parent = parent or workspace
	return p
end

local function label(part, text)
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(220, 50)
	gui.StudsOffset = Vector3.new(0, 8, 0)
	gui.MaxDistance = 250
	gui.Parent = part
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.TextColor3 = Color3.new(1, 1, 1)
	t.TextStrokeTransparency = 0
	t.TextScaled = true
	t.Text = text
	t.Parent = gui
	return t
end

local function prompt(part, text, action)
	local p = Instance.new("ProximityPrompt")
	p.ActionText = text
	p.HoldDuration = 1
	p.MaxActivationDistance = 14
	p.RequiresLineOfSight = false
	p.Parent = part
	p.Triggered:Connect(action)
end

local function house(pos, roof)
	make(Vector3.new(8, 6, 8), pos + Vector3.new(0, 3, 0), Color3.fromRGB(190, 160, 120), Enum.Material.WoodPlanks)
	make(Vector3.new(10, 2, 10), pos + Vector3.new(0, 7, 0), roof, Enum.Material.Slate)
end

local function kingdomOf(player)
	for _, k in ipairs(kingdoms) do
		if k.player == player then return k end
	end
end

local function villageCount(k)
	local n = 0
	for _, v in ipairs(villages) do
		if v.owner == k then n += 1 end
	end
	return n
end

local function refresh()
	for _, v in ipairs(villages) do
		v.text.Text = v.res .. " village | " .. (v.owner and v.owner.name or "Free") .. " | Guards: " .. v.guards
		v.flag.Color = v.owner and v.owner.color or Color3.new(1, 1, 1)
	end
	for _, k in ipairs(kingdoms) do
		local p = k.player
		if p and p:FindFirstChild("PlayerGui") and p.PlayerGui:FindFirstChild("Hud") then
			p.PlayerGui.Hud.Info.Text = string.format("%s | Wheat %d  Silver %d  Gold %d  Diamond %d | Army %d | Villages %d/%d",
				k.name, k.Wheat, k.Silver, k.Gold, k.Diamond, k.army, villageCount(k), WIN)
		end
		if villageCount(k) >= WIN and not gameOver then
			gameOver = true
			local m = Instance.new("Message")
			m.Text = k.name .. " takes the throne!"
			m.Parent = workspace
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

local info = {
	{ "Blue Kingdom", Color3.fromRGB(40, 100, 220), Vector3.new(-150, 0, -150) },
	{ "Red Kingdom", Color3.fromRGB(200, 50, 50), Vector3.new(150, 0, 150) },
	{ "Green Kingdom", Color3.fromRGB(40, 150, 70), Vector3.new(150, 0, -150) },
	{ "Purple Kingdom", Color3.fromRGB(130, 60, 180), Vector3.new(-150, 0, 150) },
}

for _, data in ipairs(info) do
	local k = { name = data[1], color = data[2], pos = data[3], Wheat = 40, Silver = 20, Gold = 0, Diamond = 0, army = 10 }
	table.insert(kingdoms, k)

	local keep = make(Vector3.new(20, 24, 20), k.pos + Vector3.new(0, 12, 0), Color3.fromRGB(140, 140, 145), Enum.Material.Brick)
	label(keep, k.name)
	for _, x in ipairs({ -13, 13 }) do
		for _, z in ipairs({ -13, 13 }) do
			make(Vector3.new(7, 32, 7), k.pos + Vector3.new(x, 16, z), Color3.fromRGB(120, 120, 125), Enum.Material.Cobblestone)
			make(Vector3.new(9, 3, 9), k.pos + Vector3.new(x, 33, z), k.color)
		end
	end

	local toCentre = -k.pos.Unit
	local barracks = make(Vector3.new(6, 4, 6), k.pos + toCentre * 30 + Vector3.new(0, 2, 0), k.color, Enum.Material.Wood)
	label(barracks, "Barracks: 20 wheat + 10 silver = 5 soldiers")
	prompt(barracks, "Recruit", function(player)
		if not gameOver and k.player == player then
			recruit(k)
			refresh()
		end
	end)

	local side = Vector3.new(-toCentre.Z, 0, toCentre.X)
	local tent = make(Vector3.new(6, 4, 6), k.pos + toCentre * 30 + side * 14 + Vector3.new(0, 2, 0), Color3.fromRGB(120, 220, 230), Enum.Material.Fabric)
	label(tent, "Royal Guard: 5 diamonds = 10 soldiers")
	prompt(tent, "Hire", function(player)
		if not gameOver and k.player == player and k.Diamond >= 5 then
			k.Diamond -= 5
			k.army += 10
			refresh()
		end
	end)
end

local spots = {
	{ -70, -150, "Wheat" }, { 70, 150, "Wheat" }, { 150, -70, "Wheat" }, { -150, 70, "Wheat" },
	{ 70, -150, "Silver" }, { -70, 150, "Silver" }, { 150, 70, "Silver" }, { -150, -70, "Silver" },
	{ -60, 0, "Gold" }, { 60, 0, "Gold" }, { 0, -60, "Diamond" }, { 0, 60, "Diamond" },
}

for _, s in ipairs(spots) do
	local pos = Vector3.new(s[1], 0, s[2])
	local well = make(Vector3.new(4, 3, 4), pos + Vector3.new(0, 1.5, 0), Color3.fromRGB(110, 110, 110), Enum.Material.Cobblestone)
	local flag = make(Vector3.new(5, 3, 0.4), pos + Vector3.new(0, 12, 0), Color3.new(1, 1, 1), Enum.Material.Fabric)
	make(Vector3.new(0.5, 14, 0.5), pos + Vector3.new(-2.7, 7, 0), Color3.fromRGB(90, 60, 40), Enum.Material.Wood)
	for _, offset in ipairs({ Vector3.new(14, 0, 8), Vector3.new(-14, 0, 6), Vector3.new(2, 0, -15) }) do
		house(pos + offset, Color3.fromRGB(120, 70, 50))
	end
	if s[3] == "Wheat" then
		for i = 0, 5 do
			make(Vector3.new(14, 2, 1.5), pos + Vector3.new(0, 1, 12 + i * 3), Color3.fromRGB(220, 190, 80), Enum.Material.Grass)
		end
	end

	local v = { res = s[3], guards = (s[3] == "Gold" or s[3] == "Diamond") and 12 or 6, flag = flag, text = label(well, "") }
	table.insert(villages, v)

	prompt(well, "Attack / Reinforce", function(player)
		local k = kingdomOf(player)
		if gameOver or not k then return end
		if v.owner ~= k then
			attack(k, v)
		elseif k.Gold >= 10 then
			k.Gold -= 10
			v.guards += 5
		end
		refresh()
	end)
end

-- DRAGON TAMING
local altar = make(Vector3.new(10, 3, 10), Vector3.new(0, 1.5, 0), Color3.fromRGB(60, 20, 20), Enum.Material.Basalt)
label(altar, "Dragon Altar: 10 diamonds")

prompt(altar, "Tame dragon", function(player)
	local k = kingdomOf(player)
	if gameOver or not k or k.dragon or k.Diamond < 10 then return end
	k.Diamond -= 10
	k.dragon = true

	local top = k.pos + Vector3.new(0, 45, 0)
	make(Vector3.new(5, 4, 14), top, k.color, Enum.Material.Slate)
	make(Vector3.new(4, 3, 5), top + Vector3.new(0, 3, -9), k.color, Enum.Material.Slate)
	make(Vector3.new(30, 0.5, 8), top, k.color, Enum.Material.Slate)
	refresh()
end)

for _, v in ipairs(villages) do
	local well = v.text.Parent.Parent
	local ready = 0

	local burn = Instance.new("ProximityPrompt")
	burn.ActionText = "Dragon fire"
	burn.KeyboardKeyCode = Enum.KeyCode.F
	burn.UIOffset = Vector2.new(0, 80)
	burn.HoldDuration = 1
	burn.MaxActivationDistance = 14
	burn.RequiresLineOfSight = false
	burn.Parent = well

	burn.Triggered:Connect(function(player)
		local k = kingdomOf(player)
		if gameOver or not k or not k.dragon or v.owner == k or os.clock() < ready then return end
		ready = os.clock() + 60
		v.guards = math.max(0, v.guards - 10)

		local fire = Instance.new("Fire")
		fire.Size = 20
		fire.Parent = well
		task.delay(4, function() fire:Destroy() end)
		refresh()
	end)
end

local function join(player)
	local gui = Instance.new("ScreenGui")
	gui.Name = "Hud"
	gui.ResetOnSpawn = false
	local t = Instance.new("TextLabel")
	t.Name = "Info"
	t.Size = UDim2.new(0.9, 0, 0, 36)
	t.Position = UDim2.fromScale(0.05, 0.02)
	t.BackgroundTransparency = 0.3
	t.BackgroundColor3 = Color3.new(0, 0, 0)
	t.TextColor3 = Color3.new(1, 1, 1)
	t.TextScaled = true
	t.Text = "Spectating"
	t.Parent = gui
	gui.Parent = player:WaitForChild("PlayerGui")

	for _, k in ipairs(kingdoms) do
		if not k.player then
			k.player = player
			local function toCastle(char)
				task.wait(0.5)
				char:PivotTo(CFrame.new(k.pos - k.pos.Unit * 45 + Vector3.new(0, 5, 0)))
			end
			player.CharacterAdded:Connect(toCastle)
			if player.Character then task.spawn(toCastle, player.Character) end
			break
		end
	end
	refresh()
end

Players.PlayerAdded:Connect(join)
for _, p in ipairs(Players:GetPlayers()) do task.spawn(join, p) end
Players.PlayerRemoving:Connect(function(player)
	local k = kingdomOf(player)
	if k then k.player = nil end
end)

refresh()
while not gameOver do
	task.wait(5)
	if gameOver then break end
	for _, v in ipairs(villages) do
		if v.owner then
			v.owner[v.res] += (v.res == "Diamond") and 1 or 10
		end
	end
	for _, k in ipairs(kingdoms) do
		k.Wheat += 5
		k.Silver += 3
		if not k.player and math.random() < 0.3 then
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