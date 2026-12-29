local RunService = game:GetService("RunService")
local land = workspace.Terrain

local base = workspace:FindFirstChild("Baseplate")
if base then base:Destroy() end

local function fill(x, y, z, sx, sy, sz, material)
	land:FillBlock(CFrame.new(x, y, z), Vector3.new(sx, sy, sz), material)
end

fill(0, -10, 0, 600, 20, 600, Enum.Material.Grass)
fill(0, -10, -250, 600, 20, 100, Enum.Material.Snow)
fill(0, -10, 250, 600, 20, 100, Enum.Material.Sand)
fill(30, -2, 0, 12, 4, 600, Enum.Material.Water)

for i = -300, 300, 50 do
	for _, p in ipairs({ { i, -300 }, { i, 300 }, { -300, i }, { 300, i } }) do
		local material = p[2] < -200 and Enum.Material.Glacier or Enum.Material.Rock
		land:FillBall(Vector3.new(p[1], 0, p[2]), math.random(35, 60), material)
	end
end

local function dragon(color, radius, height, start)
	local pieces = {}
	local function add(size, offset, wing)
		local p = Instance.new("Part")
		p.Size = size
		p.Color = color
		p.Material = Enum.Material.Slate
		p.Anchored = true
		p.CanCollide = false
		p.Parent = workspace
		table.insert(pieces, { part = p, offset = offset, wing = wing })
	end
	add(Vector3.new(5, 4, 14), CFrame.new(0, 0, 0))
	add(Vector3.new(3, 3, 7), CFrame.new(0, 2, -9))
	add(Vector3.new(4, 3, 5), CFrame.new(0, 3, -14))
	add(Vector3.new(2, 2, 14), CFrame.new(0, 0, 13))
	add(Vector3.new(16, 0.5, 9), CFrame.new(8, 0, 0), -1)
	add(Vector3.new(16, 0.5, 9), CFrame.new(-8, 0, 0), 1)

	RunService.Heartbeat:Connect(function()
		local t = os.clock()
		local a = t * 0.25 + start
		local body = CFrame.new(math.cos(a) * radius, height, math.sin(a) * radius) * CFrame.Angles(0, -a + math.pi, 0)
		local flap = math.sin(t * 4) * 0.5
		for _, d in ipairs(pieces) do
			local cf = body * d.offset
			if d.wing then
				cf = body * CFrame.Angles(0, 0, -d.wing * flap) * d.offset
			end
			d.part.CFrame = cf
		end
	end)
end

dragon(Color3.fromRGB(150, 30, 20), 120, 80, 0)
dragon(Color3.fromRGB(40, 40, 50), 180, 100, 2)
dragon(Color3.fromRGB(190, 220, 240), 220, 90, 4)