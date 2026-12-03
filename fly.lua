-- Mobile Fly GUI
-- Flight mechanic for your own Roblox experience

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local speed = 60
local flying = false
local rising = false
local falling = false

local gui = Instance.new("ScreenGui")
gui.Name = "MobileFlyGUI"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local function createButton(name, position, size)
    local button = Instance.new("TextButton")
    button.Name = name
    button.Text = name
    button.Size = size
    button.Position = position
    button.TextScaled = true
    button.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Parent = gui
    return button
end

local toggle = createButton(
    "FLY",
    UDim2.new(1, -130, 0.5, -90),
    UDim2.fromOffset(110, 50)
)

local up = createButton(
    "UP",
    UDim2.new(1, -130, 0.5, -30),
    UDim2.fromOffset(50, 50)
)

local down = createButton(
    "DOWN",
    UDim2.new(1, -75, 0.5, -30),
    UDim2.fromOffset(50, 50)
)

local attachment
local velocity
local connection

local function stopFlying()
    flying = false
    rising = false
    falling = false

    if connection then
        connection:Disconnect()
        connection = nil
    end

    if velocity then
        velocity:Destroy()
        velocity = nil
    end

    if attachment then
        attachment:Destroy()
        attachment = nil
    end

    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")

    if humanoid then
        humanoid.PlatformStand = false
    end

    toggle.Text = "FLY"
end

local function startFlying()
    local character = player.Character
    if not character then return end

    local root = character:FindFirstChild("HumanoidRootPart")
    local humanoid = character:FindFirstChildOfClass("Humanoid")

    if not root or not humanoid then return end

    flying = true
    humanoid.PlatformStand = true
    toggle.Text = "UNFLY"

    attachment = Instance.new("Attachment")
    attachment.Parent = root

    velocity = Instance.new("LinearVelocity")
    velocity.Attachment0 = attachment
    velocity.MaxForce = math.huge
    velocity.Parent = root

    connection = RunService.RenderStepped:Connect(function()
        local direction = humanoid.MoveDirection
        local vertical = 0

        if rising then vertical += 1 end
        if falling then vertical -= 1 end

        velocity.VectorVelocity =
            direction * speed + Vector3.new(0, vertical * speed, 0)
    end)
end

toggle.Activated:Connect(function()
    if flying then
        stopFlying()
    else
        startFlying()
    end
end)

up.MouseButton1Down:Connect(function()
    rising = true
end)

up.MouseButton1Up:Connect(function()
    rising = false
end)

down.MouseButton1Down:Connect(function()
    falling = true
end)

down.MouseButton1Up:Connect(function()
    falling = false
end)

player.CharacterAdded:Connect(stopFlying)
