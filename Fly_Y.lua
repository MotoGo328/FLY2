local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer

local flying = false
local speed = 200
local MAX_SPEED = 500
local panelOpen = true

local character
local humanoid
local root
local bodyVelocity
local bodyGyro
local flyConnection

local keys = {
	W = false,
	A = false,
	S = false,
	D = false,
	Space = false,
	Ctrl = false
}

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "SimpleFly by Diego"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 250, 0, 150)
frame.Position = UDim2.new(0, 20, 0, 100)
frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
frame.BorderSizePixel = 0
frame.Parent = gui

-- TÍTULO / ZONA PARA ARRASTRAR
local title = Instance.new("TextButton")
title.Size = UDim2.new(1, 0, 0, 35)
title.BackgroundTransparency = 1
title.Text = "Simple Fly by Diego"
title.TextColor3 = Color3.new(1, 1, 1)
title.TextSize = 20
title.Font = Enum.Font.GothamBold
title.AutoButtonColor = false
title.Parent = frame

-- VELOCIDAD
local speedLabel = Instance.new("TextLabel")
speedLabel.Size = UDim2.new(1, -30, 0, 25)
speedLabel.Position = UDim2.new(0, 15, 0, 42)
speedLabel.BackgroundTransparency = 1
speedLabel.Text = "Velocidad: 200 / 500"
speedLabel.TextColor3 = Color3.new(1, 1, 1)
speedLabel.TextSize = 16
speedLabel.Font = Enum.Font.Gotham
speedLabel.Parent = frame

-- BARRA
local slider = Instance.new("TextButton")
slider.Size = UDim2.new(0, 210, 0, 8)
slider.Position = UDim2.new(0, 20, 0, 75)
slider.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
slider.Text = ""
slider.AutoButtonColor = false
slider.Parent = frame

local fill = Instance.new("Frame")
fill.Size = UDim2.new(speed / MAX_SPEED, 0, 1, 0)
fill.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
fill.BorderSizePixel = 0
fill.Parent = slider

local knob = Instance.new("Frame")
knob.Size = UDim2.new(0, 14, 0, 14)
knob.AnchorPoint = Vector2.new(0.5, 0.5)
knob.Position = UDim2.new(speed / MAX_SPEED, 0, 0.5, 0)
knob.BackgroundColor3 = Color3.new(1, 1, 1)
knob.BorderSizePixel = 0
knob.Parent = slider

-- BOTÓN FLY
local flyButton = Instance.new("TextButton")
flyButton.Size = UDim2.new(0, 210, 0, 35)
flyButton.Position = UDim2.new(0, 20, 0, 100)
flyButton.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
flyButton.TextColor3 = Color3.new(1, 1, 1)
flyButton.Text = "Fly: OFF [Y]"
flyButton.TextSize = 16
flyButton.Font = Enum.Font.Gotham
flyButton.Parent = frame

-- CAMBIAR VELOCIDAD
local function setSpeed(value)
	speed = math.clamp(
		math.floor(value + 0.5),
		1,
		MAX_SPEED
	)

	local percentage = speed / MAX_SPEED

	fill.Size = UDim2.new(
		percentage,
		0,
		1,
		0
	)

	knob.Position = UDim2.new(
		percentage,
		0,
		0.5,
		0
	)

	speedLabel.Text =
		"Velocidad: " .. speed .. " / " .. MAX_SPEED
end

-- SLIDER
local draggingSlider = false

local function updateSlider(input)

	local x = input.Position.X
	local start = slider.AbsolutePosition.X
	local width = slider.AbsoluteSize.X

	local percentage =
		math.clamp(
			(x - start) / width,
			0,
			1
		)

	setSpeed(
		percentage * MAX_SPEED
	)

end

slider.MouseButton1Down:Connect(function()
	draggingSlider = true

	updateSlider({
		Position = UserInputService:GetMouseLocation()
	})
end)

UserInputService.InputChanged:Connect(function(input)

	if draggingSlider
		and input.UserInputType ==
			Enum.UserInputType.MouseMovement then

		updateSlider(input)

	end

end)

UserInputService.InputEnded:Connect(function(input)

	if input.UserInputType ==
		Enum.UserInputType.MouseButton1 then

		draggingSlider = false

	end

end)

-- ARRASTRAR PANEL
local draggingPanel = false
local dragStart
local startPosition

title.MouseButton1Down:Connect(function()

	draggingPanel = true

	dragStart =
		UserInputService:GetMouseLocation()

	startPosition =
		frame.Position

end)

UserInputService.InputChanged:Connect(function(input)

	if draggingPanel
		and input.UserInputType ==
			Enum.UserInputType.MouseMovement then

		local currentPosition =
			UserInputService:GetMouseLocation()

		local delta =
			currentPosition - dragStart

		frame.Position =
			UDim2.new(
				startPosition.X.Scale,
				startPosition.X.Offset + delta.X,

				startPosition.Y.Scale,
				startPosition.Y.Offset + delta.Y
			)

	end

end)

UserInputService.InputEnded:Connect(function(input)

	if input.UserInputType ==
		Enum.UserInputType.MouseButton1 then

		draggingPanel = false

	end

end)

-- PERSONAJE
local function updateCharacter()

	character =
		player.Character
		or player.CharacterAdded:Wait()

	humanoid =
		character:WaitForChild("Humanoid")

	root =
		character:WaitForChild(
			"HumanoidRootPart"
		)

end

-- ACTIVAR FLY
local function startFly()

	if flying then
		return
	end

	updateCharacter()

	flying = true

	flyButton.Text =
		"Fly: ON [Y]"

	humanoid.PlatformStand = true

	bodyVelocity =
		Instance.new("BodyVelocity")

	bodyVelocity.MaxForce =
		Vector3.new(
			math.huge,
			math.huge,
			math.huge
		)

	bodyVelocity.Velocity =
		Vector3.zero

	bodyVelocity.Parent =
		root

	bodyGyro =
		Instance.new("BodyGyro")

	bodyGyro.MaxTorque =
		Vector3.new(
			math.huge,
			math.huge,
			math.huge
		)

	bodyGyro.P = 10000

	bodyGyro.Parent =
		root

	flyConnection =
		RunService.RenderStepped:Connect(function()

			if not flying then
				return
			end

			local camera =
				workspace.CurrentCamera

			local direction =
				Vector3.zero

			if keys.W then
				direction +=
					camera.CFrame.LookVector
			end

			if keys.S then
				direction -=
					camera.CFrame.LookVector
			end

			if keys.A then
				direction -=
					camera.CFrame.RightVector
			end

			if keys.D then
				direction +=
					camera.CFrame.RightVector
			end

			if keys.Space then
				direction +=
					Vector3.new(0, 1, 0)
			end

			if keys.Ctrl then
				direction -=
					Vector3.new(0, 1, 0)
			end

			if direction.Magnitude > 0 then

				direction =
					direction.Unit *
					speed

			end

			bodyVelocity.Velocity =
				direction

			bodyGyro.CFrame =
				CFrame.new(
					root.Position,
					root.Position +
						camera.CFrame.LookVector
				)

		end)

end

-- DESACTIVAR FLY
local function stopFly()

	if not flying then
		return
	end

	flying = false

	flyButton.Text =
		"Fly: OFF [Y]"

	if flyConnection then

		flyConnection:Disconnect()
		flyConnection = nil

	end

	if bodyVelocity then

		bodyVelocity:Destroy()
		bodyVelocity = nil

	end

	if bodyGyro then

		bodyGyro:Destroy()
		bodyGyro = nil

	end

	if humanoid then
		humanoid.PlatformStand = false
	end

end

-- BOTÓN
flyButton.MouseButton1Click:Connect(function()

	if flying then
		stopFly()
	else
		startFly()
	end

end)

-- TECLADO
UserInputService.InputBegan:Connect(function(input, processed)

	if processed then
		return
	end

	if input.KeyCode ==
		Enum.KeyCode.T then

		panelOpen =
			not panelOpen

		frame.Visible =
			panelOpen

	elseif input.KeyCode ==
		Enum.KeyCode.Y then

		if flying then
			stopFly()
		else
			startFly()
		end

	elseif input.KeyCode ==
		Enum.KeyCode.W then

		keys.W = true

	elseif input.KeyCode ==
		Enum.KeyCode.A then

		keys.A = true

	elseif input.KeyCode ==
		Enum.KeyCode.S then

		keys.S = true

	elseif input.KeyCode ==
		Enum.KeyCode.D then

		keys.D = true

	elseif input.KeyCode ==
		Enum.KeyCode.Space then

		keys.Space = true

	elseif input.KeyCode ==
		Enum.KeyCode.LeftControl then

		keys.Ctrl = true

	end

end)

UserInputService.InputEnded:Connect(function(input)

	if input.KeyCode ==
		Enum.KeyCode.W then

		keys.W = false

	elseif input.KeyCode ==
		Enum.KeyCode.A then

		keys.A = false

	elseif input.KeyCode ==
		Enum.KeyCode.S then

		keys.S = false

	elseif input.KeyCode ==
		Enum.KeyCode.D then

		keys.D = false

	elseif input.KeyCode ==
		Enum.KeyCode.Space then

		keys.Space = false

	elseif input.KeyCode ==
		Enum.KeyCode.LeftControl then

		keys.Ctrl = false

	end

end)

-- RESPAWN
player.CharacterAdded:Connect(function()

	if flying then
		stopFly()
	end

end)