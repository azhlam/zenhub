-- AzhLam Key System v7.0 (Ultra VIP Gaming GUI - Red/Black/White + All Visual FX + 15h Session Timer)
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local DISCORD_LINK = "https://discord.gg/qycypeyTDG"
local GET_KEY_LINK = "https://layma.net/XrZjd1FdJ"
local REQUIRED_KEY = "-AZHLAM-FREE-FJNK7A28-"

local KEY_DURATION_SECONDS = 15 * 3600 -- 15 tiếng
local SESSION_FILE = "AzhLam_KeySession_v1.json"

local function runMainScript()
	-- Gắn code chính của hub vào đây, ví dụ:
	loadstring(game:HttpGet("https://www.zenhubdev.cv/api/loader/bloxfruitmainhub"))()
end

local function hasFileApi()
	return type(isfile) == "function" and type(readfile) == "function" and type(writefile) == "function"
end

local function saveKeySession(keyStr)
	if not hasFileApi() then return false end
	local expiresAt = os.time() + KEY_DURATION_SECONDS
	local payload = string.format('{"key":"%s","expires":%d}', tostring(keyStr), expiresAt)
	local ok = pcall(function()
		writefile(SESSION_FILE, payload)
	end)
	return ok
end

local function clearKeySession()
	if not hasFileApi() then return end
	pcall(function()
		if isfile(SESSION_FILE) and type(delfile) == "function" then
			delfile(SESSION_FILE)
		elseif isfile(SESSION_FILE) then
			writefile(SESSION_FILE, "")
		end
	end)
end

local function getRemainingSessionSeconds()
	if not hasFileApi() then return 0 end
	local ok, content = pcall(function()
		if isfile(SESSION_FILE) then
			return readfile(SESSION_FILE)
		end
		return nil
	end)
	if not ok or type(content) ~= "string" or content == "" then
		return 0
	end

	local savedKey = content:match('"key"%s*:%s*"([^"]*)"')
	local expiresAt = tonumber(content:match('"expires"%s*:%s*(%d+)'))
	if not savedKey or not expiresAt then
		clearKeySession()
		return 0
	end

	if savedKey ~= REQUIRED_KEY then
		clearKeySession()
		return 0
	end

	local remaining = expiresAt - os.time()
	if remaining <= 0 then
		clearKeySession()
		return 0
	end

	return remaining
end

local function formatCountdown(sec)
	sec = math.max(0, math.floor(sec))
	local h = math.floor(sec / 3600)
	local m = math.floor((sec % 3600) / 60)
	local s = sec % 60
	return string.format("%02dh:%02dm:%02ds", h, m, s)
end

-- Tự động vào thẳng nếu còn hạn 15h
local initialRemaining = getRemainingSessionSeconds()
if initialRemaining > 0 then
	task.defer(function()
		runMainScript()
	end)
	return
end

-- Xóa UI cũ nếu chạy lại
local oldGui = LocalPlayer:FindFirstChild("PlayerGui") and LocalPlayer.PlayerGui:FindFirstChild("AzhLam_Glow_KeyUI")
if oldGui then oldGui:Destroy() end
pcall(function()
	local core = game:GetService("CoreGui")
	if core:FindFirstChild("AzhLam_Glow_KeyUI") then
		core.AzhLam_Glow_KeyUI:Destroy()
	end
end)

local sg = Instance.new("ScreenGui")
sg.Name = "AzhLam_Glow_KeyUI"
sg.ResetOnSpawn = false
sg.IgnoreGuiInset = true
sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local parentOk = pcall(function()
	sg.Parent = game:GetService("CoreGui")
end)
if not parentOk or not sg.Parent then
	sg.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

local rng = Random.new()

local function addCorner(inst, px)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, px)
	c.Parent = inst
	return c
end

local function addStroke(inst, px, color, transparency)
	local s = Instance.new("UIStroke")
	s.Thickness = px
	s.Color = color
	s.Transparency = transparency or 0
	s.Parent = inst
	return s
end

-- Vòng sáng tỏa tâm khi bấm nút (Click Shockwave / Ring Pulse)
local function spawnClickShockwave(parentBtn, color)
	local ring = Instance.new("Frame")
	ring.AnchorPoint = Vector2.new(0.5, 0.5)
	ring.Position = UDim2.new(0.5, 0, 0.5, 0)
	ring.Size = UDim2.new(0, 12, 0, 12)
	ring.BackgroundTransparency = 1
	ring.BorderSizePixel = 0
	ring.ZIndex = (parentBtn.ZIndex or 7) + 2
	ring.Parent = parentBtn
	addCorner(ring, 999)
	local rStroke = addStroke(ring, 2.2, color or Color3.fromRGB(255, 255, 255), 0.1)

	local maxDim = math.max(parentBtn.AbsoluteSize.X, parentBtn.AbsoluteSize.Y) * 1.45
	if maxDim < 40 then maxDim = 140 end

	local twSize = TweenService:Create(ring, TweenInfo.new(0.36, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = UDim2.new(0, maxDim, 0, maxDim)
	})
	local twFade = TweenService:Create(rStroke, TweenInfo.new(0.36, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Transparency = 1,
		Thickness = 0.6
	})
	twSize:Play()
	twFade:Play()
	twFade.Completed:Connect(function()
		if ring then ring:Destroy() end
	end)
end

-- Hiệu ứng vỡ hạt / phân tán khi mở hoặc đóng (Burst / Scatter Transition)
local function spawnBurstParticles(centerPos, count, isExplode)
	for i = 1, count do
		local b = Instance.new("Frame")
		local sz = rng:NextInteger(4, 9)
		b.Size = UDim2.new(0, sz, 0, sz)
		b.AnchorPoint = Vector2.new(0.5, 0.5)
		b.Position = centerPos
		b.BackgroundColor3 = (i % 2 == 0) and Color3.fromRGB(239, 68, 68) or Color3.fromRGB(255, 255, 255)
		b.BackgroundTransparency = 0.05
		b.BorderSizePixel = 0
		b.ZIndex = 20
		b.Parent = sg
		addCorner(b, 99)

		local angle = rng:NextNumber(0, math.pi * 2)
		local dist = isExplode and rng:NextNumber(70, 220) or rng:NextNumber(50, 150)
		local dx = math.cos(angle) * dist
		local dy = math.sin(angle) * dist

		local target = isExplode
			and UDim2.new(centerPos.X.Scale, centerPos.X.Offset + dx, centerPos.Y.Scale, centerPos.Y.Offset + dy)
			or centerPos

		if not isExplode then
			b.Position = UDim2.new(centerPos.X.Scale, centerPos.X.Offset + dx, centerPos.Y.Scale, centerPos.Y.Offset + dy)
		end

		local tw = TweenService:Create(b, TweenInfo.new(rng:NextNumber(0.35, 0.65), Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Position = target,
			BackgroundTransparency = 1,
			Size = UDim2.new(0, 1, 0, 1)
		})
		tw:Play()
		tw.Completed:Connect(function()
			if b then b:Destroy() end
		end)
	end
end

local function attachPressEffect(btn, stroke, defaultStrokeTransparency)
	local baseSize = btn.Size
	local pressedSize = UDim2.new(
		baseSize.X.Scale,
		baseSize.X.Offset - 5,
		baseSize.Y.Scale,
		baseSize.Y.Offset - 4
	)

	btn.MouseButton1Down:Connect(function()
		spawnClickShockwave(btn, Color3.fromRGB(255, 255, 255))
		TweenService:Create(btn, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = pressedSize
		}):Play()
		if stroke then
			TweenService:Create(stroke, TweenInfo.new(0.08), { Transparency = 0.02, Color = Color3.fromRGB(255, 255, 255) }):Play()
		end
	end)

	btn.MouseButton1Up:Connect(function()
		TweenService:Create(btn, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Size = baseSize
		}):Play()
		if stroke then
			TweenService:Create(stroke, TweenInfo.new(0.16), { Transparency = defaultStrokeTransparency or 0.3, Color = Color3.fromRGB(220, 38, 38) }):Play()
		end
	end)

	btn.MouseLeave:Connect(function()
		TweenService:Create(btn, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = baseSize
		}):Play()
		if stroke then
			TweenService:Create(stroke, TweenInfo.new(0.16), { Transparency = defaultStrokeTransparency or 0.3, Color = Color3.fromRGB(220, 38, 38) }):Play()
		end
	end)
end

local function copyText(txt)
	local ok = pcall(function()
		if setclipboard then
			setclipboard(txt)
		elseif toclipboard then
			toclipboard(txt)
		else
			error("no clipboard")
		end
	end)
	return ok
end

-- 1. Nền tối sâu + gradient đỏ đen trắng
local DimBackdrop = Instance.new("Frame")
DimBackdrop.Name = "DimBackdrop"
DimBackdrop.Size = UDim2.new(1, 0, 1, 0)
DimBackdrop.BackgroundColor3 = Color3.fromRGB(6, 4, 6)
DimBackdrop.BackgroundTransparency = 1
DimBackdrop.BorderSizePixel = 0
DimBackdrop.ZIndex = 1
DimBackdrop.Parent = sg

local BackdropGrad = Instance.new("UIGradient")
BackdropGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(10, 10, 12)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(45, 8, 14)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(8, 8, 10))
})
BackdropGrad.Rotation = 35
BackdropGrad.Parent = DimBackdrop

TweenService:Create(DimBackdrop, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
	BackgroundTransparency = 0.32
}):Play()

-- 2. Lưới Cyber / Radar đỏ - đen (Grid Overlay) trên nền
local GridLayer = Instance.new("Frame")
GridLayer.Name = "GridLayer"
GridLayer.Size = UDim2.new(1, 0, 1, 0)
GridLayer.BackgroundTransparency = 1
GridLayer.ZIndex = 1
GridLayer.Parent = sg

for gx = 0.08, 0.92, 0.08 do
	local vLine = Instance.new("Frame")
	vLine.Size = UDim2.new(0, 1, 1, 0)
	vLine.Position = UDim2.new(gx, 0, 0, 0)
	vLine.BackgroundColor3 = Color3.fromRGB(220, 38, 38)
	vLine.BackgroundTransparency = 0.91
	vLine.BorderSizePixel = 0
	vLine.ZIndex = 1
	vLine.Parent = GridLayer
end
for gy = 0.1, 0.9, 0.1 do
	local hLine = Instance.new("Frame")
	hLine.Size = UDim2.new(1, 0, 0, 1)
	hLine.Position = UDim2.new(0, 0, gy, 0)
	hLine.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	hLine.BackgroundTransparency = 0.94
	hLine.BorderSizePixel = 0
	hLine.ZIndex = 1
	hLine.Parent = GridLayer
end

-- 3. Lớp hạt ember đỏ & trắng bay lên + tuyết rơi
local ParticleLayer = Instance.new("Frame")
ParticleLayer.Name = "ParticleLayer"
ParticleLayer.Size = UDim2.new(1, 0, 1, 0)
ParticleLayer.BackgroundTransparency = 1
ParticleLayer.ZIndex = 2
ParticleLayer.Parent = sg

for i = 1, 44 do
	local p = Instance.new("Frame")
	local isEmber = (i <= 26)
	local sz = isEmber and rng:NextInteger(3, 7) or rng:NextInteger(2, 5)
	local startX = rng:NextNumber(0.02, 0.98)
	local driftX = rng:NextNumber(-0.09, 0.09)
	local dur = isEmber and rng:NextNumber(3.0, 6.0) or rng:NextNumber(4.0, 7.0)

	p.Size = UDim2.new(0, sz, 0, sz)
	p.Position = UDim2.new(startX, 0, rng:NextNumber(0.05, 0.95), 0)
	p.BackgroundColor3 = (i % 3 == 0) and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(239, 68, 68)
	p.BackgroundTransparency = rng:NextNumber(0.18, 0.68)
	p.BorderSizePixel = 0
	p.ZIndex = 2
	p.Parent = ParticleLayer
	addCorner(p, 99)

	task.spawn(function()
		task.wait(rng:NextNumber(0, 1.8))
		while p.Parent do
			local x0 = rng:NextNumber(0.02, 0.98)
			local x1 = math.clamp(x0 + driftX, 0.01, 0.99)
			local y0 = isEmber and 1.06 or -0.05
			local y1 = isEmber and -0.06 or 1.06

			p.Position = UDim2.new(x0, 0, y0, 0)
			p.BackgroundTransparency = rng:NextNumber(0.15, 0.5)

			local tw = TweenService:Create(
				p,
				TweenInfo.new(dur, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut),
				{
					Position = UDim2.new(x1, 0, y1, 0),
					BackgroundTransparency = rng:NextNumber(0.45, 0.88)
				}
			)
			tw:Play()
			tw.Completed:Wait()
		end
	end)
end

-- 4. Vệt sao băng / tia lửa bay chéo (Shooting Sparks) trên nền
for sIdx = 1, 5 do
	task.spawn(function()
		while sg.Parent do
			task.wait(rng:NextNumber(2.2, 5.0))
			if not sg.Parent then break end
			local spark = Instance.new("Frame")
			spark.Size = UDim2.new(0, rng:NextInteger(45, 95), 0, 2)
			spark.Rotation = 28
			spark.Position = UDim2.new(rng:NextNumber(-0.1, 0.7), 0, rng:NextNumber(-0.1, 0.5), 0)
			spark.BackgroundColor3 = (sIdx % 2 == 0) and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(239, 68, 68)
			spark.BackgroundTransparency = 0.15
			spark.BorderSizePixel = 0
			spark.ZIndex = 2
			spark.Parent = ParticleLayer
			addCorner(spark, 99)

			local tw = TweenService:Create(spark, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Position = UDim2.new(spark.Position.X.Scale + 0.35, 0, spark.Position.Y.Scale + 0.35, 0),
				BackgroundTransparency = 1
			})
			tw:Play()
			tw.Completed:Wait()
			if spark then spark:Destroy() end
		end
	end)
end

-- 5. Hào quang đỏ phía sau khung (AuraGlow)
local AuraGlow = Instance.new("Frame")
AuraGlow.Name = "AuraGlow"
AuraGlow.AnchorPoint = Vector2.new(0.5, 0.5)
AuraGlow.Position = UDim2.new(0.5, 0, 0.52, 0)
AuraGlow.Size = UDim2.new(0, 404, 0, 336)
AuraGlow.BackgroundColor3 = Color3.fromRGB(220, 38, 38)
AuraGlow.BackgroundTransparency = 0.76
AuraGlow.BorderSizePixel = 0
AuraGlow.ZIndex = 3
AuraGlow.Parent = sg
addCorner(AuraGlow, 36)

task.spawn(function()
	while AuraGlow.Parent do
		local tOut = TweenService:Create(AuraGlow, TweenInfo.new(1.35, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
			Size = UDim2.new(0, 420, 0, 350),
			BackgroundTransparency = 0.68
		})
		tOut:Play()
		tOut.Completed:Wait()

		local tIn = TweenService:Create(AuraGlow, TweenInfo.new(1.35, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
			Size = UDim2.new(0, 396, 0, 328),
			BackgroundTransparency = 0.80
		})
		tIn:Play()
		tIn.Completed:Wait()
	end
end)

-- 6. Khung chính cao cấp (Card)
local Card = Instance.new("Frame")
Card.Name = "KeyCard"
Card.AnchorPoint = Vector2.new(0.5, 0.5)
Card.Position = UDim2.new(0.5, 0, 0.52, 0)
Card.Size = UDim2.new(0, 290, 0, 220)
Card.BackgroundColor3 = Color3.fromRGB(14, 14, 17)
Card.ClipsDescendants = true
Card.Active = true
Card.ZIndex = 5
Card.Parent = sg
addCorner(Card, 26)

TweenService:Create(Card, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
	Size = UDim2.new(0, 368, 0, 298)
}):Play()

task.defer(function()
	spawnBurstParticles(Card.Position, 16, false)
end)

-- Viền chính + ánh sáng viền đuổi 2 chiều (Dual Chase Glow)
local CardStroke = addStroke(Card, 2.2, Color3.fromRGB(255, 255, 255), 0)
local CardGlowGrad = Instance.new("UIGradient")
CardGlowGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(239, 68, 68)),
	ColorSequenceKeypoint.new(0.25, Color3.fromRGB(255, 255, 255)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(153, 27, 27)),
	ColorSequenceKeypoint.new(0.75, Color3.fromRGB(255, 255, 255)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(239, 68, 68))
})
CardGlowGrad.Parent = CardStroke

local CounterStroke = addStroke(Card, 1.2, Color3.fromRGB(255, 255, 255), 0.55)
local CounterGrad = Instance.new("UIGradient")
CounterGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(239, 68, 68)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255))
})
CounterGrad.Parent = CounterStroke

-- 7. Đường quét ngang kiểu Scanline & Radar Sweep
local ScanlineBar = Instance.new("Frame")
ScanlineBar.Name = "ScanlineBar"
ScanlineBar.Size = UDim2.new(1, 0, 0, 3)
ScanlineBar.Position = UDim2.new(0, 0, 0, 0)
ScanlineBar.BackgroundColor3 = Color3.fromRGB(239, 68, 68)
ScanlineBar.BackgroundTransparency = 0.65
ScanlineBar.BorderSizePixel = 0
ScanlineBar.ZIndex = 8
ScanlineBar.Parent = Card

local ScanGrad = Instance.new("UIGradient")
ScanGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(239, 68, 68)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(239, 68, 68))
})
ScanGrad.Parent = ScanlineBar

task.spawn(function()
	while ScanlineBar.Parent do
		ScanlineBar.Position = UDim2.new(0, 0, -0.02, 0)
		local tw = TweenService:Create(ScanlineBar, TweenInfo.new(2.4, Enum.EasingStyle.Linear), {
			Position = UDim2.new(0, 0, 1.02, 0)
		})
		tw:Play()
		tw.Completed:Wait()
		task.wait(0.6)
	end
end)

-- 8. Lớp kính phản quang chuyển động (Glass Reflection Sweep) & Tia chớp cắt chéo (Diagonal Slash)
local GlassSweep = Instance.new("Frame")
GlassSweep.Name = "GlassSweep"
GlassSweep.Size = UDim2.new(0.32, 0, 1.9, 0)
GlassSweep.Position = UDim2.new(-0.45, 0, -0.45, 0)
GlassSweep.Rotation = 24
GlassSweep.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
GlassSweep.BackgroundTransparency = 0.88
GlassSweep.BorderSizePixel = 0
GlassSweep.ZIndex = 8
GlassSweep.Parent = Card

task.spawn(function()
	while GlassSweep.Parent do
		GlassSweep.Position = UDim2.new(-0.45, 0, -0.45, 0)
		local tw = TweenService:Create(GlassSweep, TweenInfo.new(1.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
			Position = UDim2.new(1.35, 0, -0.45, 0)
		})
		tw:Play()
		tw.Completed:Wait()
		task.wait(2.1)
	end
end)

-- Thanh Header bên trong Card
local HeaderBar = Instance.new("Frame")
HeaderBar.Name = "HeaderBar"
HeaderBar.Size = UDim2.new(1, 0, 0, 68)
HeaderBar.Position = UDim2.new(0, 0, 0, 0)
HeaderBar.BackgroundColor3 = Color3.fromRGB(22, 11, 14)
HeaderBar.BorderSizePixel = 0
HeaderBar.ZIndex = 6
HeaderBar.Parent = Card

local HeaderGrad = Instance.new("UIGradient")
HeaderGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(56, 10, 15)),
	ColorSequenceKeypoint.new(0.6, Color3.fromRGB(20, 12, 15)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(14, 14, 17))
})
HeaderGrad.Parent = HeaderBar

-- Thanh năng lượng / nhịp đập (Pulse Bar / Heartbeat Line) ngay dưới Header
local PulseLine = Instance.new("Frame")
PulseLine.Size = UDim2.new(1, 0, 0, 2)
PulseLine.Position = UDim2.new(0, 0, 1, -2)
PulseLine.BackgroundColor3 = Color3.fromRGB(239, 68, 68)
PulseLine.BorderSizePixel = 0
PulseLine.ZIndex = 7
PulseLine.Parent = HeaderBar

task.spawn(function()
	while PulseLine.Parent do
		local p1 = TweenService:Create(PulseLine, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = UDim2.new(1, 0, 0, 3),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		})
		local p2 = TweenService:Create(PulseLine, TweenInfo.new(0.48, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
			Size = UDim2.new(1, 0, 0, 2),
			BackgroundColor3 = Color3.fromRGB(239, 68, 68)
		})
		p1:Play(); p1.Completed:Wait()
		p2:Play(); p2.Completed:Wait()
		task.wait(0.55)
	end
end)

-- Huy hiệu ZL nhấp nháy/thở viền đỏ - trắng
local Badge = Instance.new("Frame")
Badge.Size = UDim2.new(0, 40, 0, 40)
Badge.Position = UDim2.new(0, 14, 0.5, 0)
Badge.AnchorPoint = Vector2.new(0, 0.5)
Badge.BackgroundColor3 = Color3.fromRGB(220, 38, 38)
Badge.ZIndex = 7
Badge.Parent = HeaderBar
addCorner(Badge, 13)
local BadgeStroke = addStroke(Badge, 1.6, Color3.fromRGB(255, 255, 255), 0.15)

local BadgeTxt = Instance.new("TextLabel")
BadgeTxt.Size = UDim2.new(1, 0, 1, 0)
BadgeTxt.BackgroundTransparency = 1
BadgeTxt.Font = Enum.Font.GothamBlack
BadgeTxt.Text = "ZL"
BadgeTxt.TextColor3 = Color3.fromRGB(255, 255, 255)
BadgeTxt.TextSize = 17
BadgeTxt.ZIndex = 8
BadgeTxt.Parent = Badge

task.spawn(function()
	while Badge.Parent do
		local bOut = TweenService:Create(BadgeStroke, TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
			Transparency = 0.02,
			Color = Color3.fromRGB(255, 255, 255)
		})
		local bIn = TweenService:Create(BadgeStroke, TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
			Transparency = 0.55,
			Color = Color3.fromRGB(239, 68, 68)
		})
		bOut:Play(); bOut.Completed:Wait()
		bIn:Play(); bIn.Completed:Wait()
	end
end)

-- Tiêu đề chính + glitch nhẹ & chữ lướt ánh sáng
local MainTitle = Instance.new("TextLabel")
MainTitle.BackgroundTransparency = 1
MainTitle.Position = UDim2.new(0, 62, 0, 10)
MainTitle.Size = UDim2.new(1, -76, 0, 26)
MainTitle.Font = Enum.Font.GothamBlack
MainTitle.Text = "AZHLAM HUB"
MainTitle.TextXAlignment = Enum.TextXAlignment.Left
MainTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
MainTitle.TextSize = 21
MainTitle.ZIndex = 7
MainTitle.Parent = HeaderBar

local TitleGrad = Instance.new("UIGradient")
TitleGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(239, 68, 68)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255))
})
TitleGrad.Parent = MainTitle

task.spawn(function()
	local baseTitlePos = MainTitle.Position
	while MainTitle.Parent do
		task.wait(rng:NextNumber(2.8, 5.2))
		if not MainTitle.Parent then break end
		MainTitle.Position = baseTitlePos + UDim2.fromOffset(rng:NextInteger(-2, 2), 0)
		MainTitle.TextColor3 = Color3.fromRGB(239, 68, 68)
		task.wait(0.05)
		MainTitle.Position = baseTitlePos + UDim2.fromOffset(rng:NextInteger(-1, 2), 0)
		MainTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
		task.wait(0.05)
		MainTitle.Position = baseTitlePos
		MainTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
	end
end)

local SubTitle = Instance.new("TextLabel")
SubTitle.BackgroundTransparency = 1
SubTitle.Position = UDim2.new(0, 62, 0, 36)
SubTitle.Size = UDim2.new(1, -76, 0, 18)
SubTitle.Font = Enum.Font.GothamBold
SubTitle.Text = "CRIMSON GAMING • KEY HẠN 15H"
SubTitle.TextXAlignment = Enum.TextXAlignment.Left
SubTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
SubTitle.TextSize = 11
SubTitle.ZIndex = 7
SubTitle.Parent = HeaderBar

-- Bụi sáng lấp lánh bên trong Card
local SparkleLayer = Instance.new("Frame")
SparkleLayer.BackgroundTransparency = 1
SparkleLayer.Size = UDim2.new(1, 0, 1, 0)
SparkleLayer.ZIndex = 6
SparkleLayer.Parent = Card

for i = 1, 18 do
	local dot = Instance.new("Frame")
	local sz = rng:NextInteger(3, 5)
	dot.Size = UDim2.new(0, sz, 0, sz)
	dot.Position = UDim2.new(rng:NextNumber(0.05, 0.95), 0, rng:NextNumber(0.24, 0.95), 0)
	dot.BackgroundColor3 = (i % 2 == 0) and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(239, 68, 68)
	dot.BackgroundTransparency = rng:NextNumber(0.2, 0.85)
	dot.BorderSizePixel = 0
	dot.ZIndex = 6
	dot.Parent = SparkleLayer
	addCorner(dot, 99)

	task.spawn(function()
		while dot.Parent do
			local targetPos = UDim2.new(rng:NextNumber(0.05, 0.95), 0, rng:NextNumber(0.24, 0.95), 0)
			local t1 = TweenService:Create(dot, TweenInfo.new(rng:NextNumber(1.2, 2.3), Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
				Position = targetPos,
				BackgroundTransparency = rng:NextNumber(0.15, 0.35)
			})
			t1:Play()
			t1.Completed:Wait()

			local t2 = TweenService:Create(dot, TweenInfo.new(rng:NextNumber(1.0, 1.9), Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
				BackgroundTransparency = 0.95
			})
			t2:Play()
			t2.Completed:Wait()
		end
	end)
end

-- Kéo di chuyển + nghiêng nhẹ khi kéo/chạm (Tilt / Lean Effect & Parallax nhẹ)
local dragging, dragStart, startPos = false, nil, nil
local baseHeaderPos = HeaderBar.Position

Card.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = Card.Position
		TweenService:Create(Card, TweenInfo.new(0.12), { Rotation = -1.2 }):Play()
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
				TweenService:Create(Card, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Rotation = 0 }):Play()
				TweenService:Create(HeaderBar, TweenInfo.new(0.18), { Position = baseHeaderPos }):Play()
			end
		end)
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		local delta = input.Position - dragStart
		local nextPos = UDim2.new(
			startPos.X.Scale,
			startPos.X.Offset + delta.X,
			startPos.Y.Scale,
			startPos.Y.Offset + delta.Y
		)
		Card.Position = nextPos
		AuraGlow.Position = nextPos
		local leanAngle = math.clamp(delta.X * 0.04, -3.2, 3.2)
		Card.Rotation = leanAngle
		HeaderBar.Position = baseHeaderPos + UDim2.fromOffset(math.clamp(delta.X * 0.05, -4, 4), 0)
	end
end)

-- Ô nhập Key phát sáng viền đỏ - trắng khi gõ
local InputBoxWrap = Instance.new("Frame")
InputBoxWrap.Position = UDim2.new(0.5, 0, 0, 86)
InputBoxWrap.AnchorPoint = Vector2.new(0.5, 0)
InputBoxWrap.Size = UDim2.new(0, 324, 0, 46)
InputBoxWrap.BackgroundColor3 = Color3.fromRGB(10, 10, 12)
InputBoxWrap.ZIndex = 7
InputBoxWrap.Parent = Card
addCorner(InputBoxWrap, 15)

local InputStroke = addStroke(InputBoxWrap, 1.6, Color3.fromRGB(220, 38, 38), 0.2)

local KeyBox = Instance.new("TextBox")
KeyBox.BackgroundTransparency = 1
KeyBox.Size = UDim2.new(1, -22, 1, 0)
KeyBox.Position = UDim2.new(0, 11, 0, 0)
KeyBox.Font = Enum.Font.GothamBold
KeyBox.PlaceholderText = "Nhập Key tại đây..."
KeyBox.PlaceholderColor3 = Color3.fromRGB(180, 180, 190)
KeyBox.Text = ""
KeyBox.TextColor3 = Color3.fromRGB(255, 255, 255)
KeyBox.TextSize = 14
KeyBox.ClearTextOnFocus = false
KeyBox.ZIndex = 8
KeyBox.Parent = InputBoxWrap

KeyBox.Focused:Connect(function()
	TweenService:Create(InputBoxWrap, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = UDim2.new(0, 328, 0, 48),
		BackgroundColor3 = Color3.fromRGB(26, 10, 14)
	}):Play()
	TweenService:Create(InputStroke, TweenInfo.new(0.16), {
		Thickness = 2.2,
		Transparency = 0.05,
		Color = Color3.fromRGB(255, 255, 255)
	}):Play()
end)

KeyBox.FocusLost:Connect(function()
	TweenService:Create(InputBoxWrap, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = UDim2.new(0, 324, 0, 46),
		BackgroundColor3 = Color3.fromRGB(10, 10, 12)
	}):Play()
	TweenService:Create(InputStroke, TweenInfo.new(0.16), {
		Thickness = 1.6,
		Transparency = 0.2,
		Color = Color3.fromRGB(220, 38, 38)
	}):Play()
end)

-- Nút XÁC MINH KEY đỏ rực + tia sáng quét ngang
local VerifyBtn = Instance.new("TextButton")
VerifyBtn.Position = UDim2.new(0.5, 0, 0, 144)
VerifyBtn.AnchorPoint = Vector2.new(0.5, 0)
VerifyBtn.Size = UDim2.new(0, 324, 0, 48)
VerifyBtn.BackgroundColor3 = Color3.fromRGB(220, 38, 38)
VerifyBtn.AutoButtonColor = false
VerifyBtn.Font = Enum.Font.GothamBlack
VerifyBtn.Text = "XÁC MINH KEY"
VerifyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
VerifyBtn.TextSize = 15
VerifyBtn.ClipsDescendants = true
VerifyBtn.ZIndex = 7
VerifyBtn.Parent = Card
addCorner(VerifyBtn, 15)

local VerifyGrad = Instance.new("UIGradient")
VerifyGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(153, 27, 27)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(239, 68, 68)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255))
})
VerifyGrad.Parent = VerifyBtn

local VerifyStroke = addStroke(VerifyBtn, 1.5, Color3.fromRGB(255, 255, 255), 0.3)
attachPressEffect(VerifyBtn, VerifyStroke, 0.3)

local ShineBar = Instance.new("Frame")
ShineBar.Size = UDim2.new(0.28, 0, 1.8, 0)
ShineBar.Position = UDim2.new(-0.35, 0, -0.4, 0)
ShineBar.Rotation = 22
ShineBar.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
ShineBar.BackgroundTransparency = 0.68
ShineBar.BorderSizePixel = 0
ShineBar.ZIndex = 8
ShineBar.Parent = VerifyBtn

task.spawn(function()
	while ShineBar.Parent do
		ShineBar.Position = UDim2.new(-0.35, 0, -0.4, 0)
		local tw = TweenService:Create(ShineBar, TweenInfo.new(1.15, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
			Position = UDim2.new(1.25, 0, -0.4, 0)
		})
		tw:Play()
		tw.Completed:Wait()
		task.wait(0.95)
	end
end)

-- Hàng 2 nút phụ: GET KEY & VÀO DISCORD
local GetKeyBtn = Instance.new("TextButton")
GetKeyBtn.Position = UDim2.new(0, 22, 0, 204)
GetKeyBtn.Size = UDim2.new(0, 156, 0, 42)
GetKeyBtn.BackgroundColor3 = Color3.fromRGB(22, 22, 26)
GetKeyBtn.AutoButtonColor = false
GetKeyBtn.Font = Enum.Font.GothamBold
GetKeyBtn.Text = "🔑  GET KEY"
GetKeyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
GetKeyBtn.TextSize = 12
GetKeyBtn.ClipsDescendants = true
GetKeyBtn.ZIndex = 7
GetKeyBtn.Parent = Card
addCorner(GetKeyBtn, 14)

local GetKeyStroke = addStroke(GetKeyBtn, 1.3, Color3.fromRGB(220, 38, 38), 0.35)
attachPressEffect(GetKeyBtn, GetKeyStroke, 0.35)

local DiscordBtn = Instance.new("TextButton")
DiscordBtn.Position = UDim2.new(1, -22, 0, 204)
DiscordBtn.AnchorPoint = Vector2.new(1, 0)
DiscordBtn.Size = UDim2.new(0, 156, 0, 42)
DiscordBtn.BackgroundColor3 = Color3.fromRGB(22, 22, 26)
DiscordBtn.AutoButtonColor = false
DiscordBtn.Font = Enum.Font.GothamBold
DiscordBtn.Text = "💬  VÀO DISCORD"
DiscordBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
DiscordBtn.TextSize = 12
DiscordBtn.ClipsDescendants = true
DiscordBtn.ZIndex = 7
DiscordBtn.Parent = Card
addCorner(DiscordBtn, 14)

local DiscordStroke = addStroke(DiscordBtn, 1.3, Color3.fromRGB(220, 38, 38), 0.35)
attachPressEffect(DiscordBtn, DiscordStroke, 0.35)

-- Dòng trạng thái phía dưới
local StatusLbl = Instance.new("TextLabel")
StatusLbl.BackgroundTransparency = 1
StatusLbl.Position = UDim2.new(0.5, 0, 0, 254)
StatusLbl.AnchorPoint = Vector2.new(0.5, 0)
StatusLbl.Size = UDim2.new(1, -28, 0, 34)
StatusLbl.Font = Enum.Font.GothamBold
StatusLbl.Text = "Kéo khung để di chuyển • Hạn key 15 tiếng"
StatusLbl.TextColor3 = Color3.fromRGB(235, 235, 240)
StatusLbl.TextSize = 11
StatusLbl.TextWrapped = true
StatusLbl.ZIndex = 7
StatusLbl.Parent = Card

RunService.Heartbeat:Connect(function(dt)
	if not sg.Parent then return end
	CardGlowGrad.Rotation = (CardGlowGrad.Rotation + dt * 75) % 360
	CounterGrad.Rotation = (CounterGrad.Rotation - dt * 65) % 360
	VerifyGrad.Rotation = (VerifyGrad.Rotation + dt * 100) % 360
	TitleGrad.Rotation = (TitleGrad.Rotation + dt * 50) % 360
end)

GetKeyBtn.MouseButton1Click:Connect(function()
	if copyText(GET_KEY_LINK) then
		StatusLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		StatusLbl.Text = "Đã copy link Get Key! Dán vào trình duyệt."
	else
		StatusLbl.TextColor3 = Color3.fromRGB(239, 68, 68)
		StatusLbl.Text = "Link Get Key: " .. GET_KEY_LINK
	end
end)

DiscordBtn.MouseButton1Click:Connect(function()
	if copyText(DISCORD_LINK) then
		StatusLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		StatusLbl.Text = "Đã copy link Discord AzhLam!"
	else
		StatusLbl.TextColor3 = Color3.fromRGB(239, 68, 68)
		StatusLbl.Text = "Discord: " .. DISCORD_LINK
	end
end)

VerifyBtn.MouseButton1Click:Connect(function()
	local entered = KeyBox.Text:gsub("^%s+", ""):gsub("%s+$", "")
	if entered == REQUIRED_KEY then
		saveKeySession(entered)
		local left = getRemainingSessionSeconds()
		StatusLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		StatusLbl.Text = left > 0
			and ("Hợp lệ (còn " .. formatCountdown(left) .. ")! Đang mở...")
			or "Key hợp lệ! Đang mở AzhLam Hub..."

		spawnBurstParticles(Card.Position, 28, true)
		AuraGlow.BackgroundColor3 = Color3.fromRGB(239, 68, 68)
		TweenService:Create(AuraGlow, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = UDim2.new(0, 480, 0, 400),
			BackgroundTransparency = 0.5
		}):Play()
		TweenService:Create(DimBackdrop, TweenInfo.new(0.26, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			BackgroundTransparency = 1
		}):Play()
		local fadeOut = TweenService:Create(Card, TweenInfo.new(0.26, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			Size = UDim2.new(0, 10, 0, 10),
			BackgroundTransparency = 1
		})
		fadeOut:Play()
		fadeOut.Completed:Wait()
		sg:Destroy()
		runMainScript()
	else
		InputStroke.Color = Color3.fromRGB(255, 50, 50)
		AuraGlow.BackgroundColor3 = Color3.fromRGB(255, 30, 30)
		TweenService:Create(AuraGlow, TweenInfo.new(0.12), {
			BackgroundTransparency = 0.62
		}):Play()
		StatusLbl.TextColor3 = Color3.fromRGB(239, 68, 68)
		StatusLbl.Text = "Sai key rồi! Bấm GET KEY hoặc VÀO DISCORD."

		local baseCardPos = Card.Position
		local shakeA = TweenService:Create(Card, TweenInfo.new(0.06), { Position = baseCardPos + UDim2.fromOffset(-9, 0), Rotation = -2.0 })
		local shakeB = TweenService:Create(Card, TweenInfo.new(0.06), { Position = baseCardPos + UDim2.fromOffset(9, 0), Rotation = 2.0 })
		local shakeC = TweenService:Create(Card, TweenInfo.new(0.06), { Position = baseCardPos, Rotation = 0 })
		shakeA:Play(); shakeA.Completed:Wait()
		shakeB:Play(); shakeB.Completed:Wait()
		shakeC:Play()

		task.delay(1.2, function()
			if InputStroke then
				InputStroke.Color = Color3.fromRGB(220, 38, 38)
			end
			if AuraGlow then
				AuraGlow.BackgroundColor3 = Color3.fromRGB(220, 38, 38)
				TweenService:Create(AuraGlow, TweenInfo.new(0.25), {
					BackgroundTransparency = 0.76
				}):Play()
			end
		end)
	end
end)
