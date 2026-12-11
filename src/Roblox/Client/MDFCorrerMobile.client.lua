-- MISTERIOS DA FLORESTA
-- Botao de correr para celular.
-- Instalar como LocalScript em StarterPlayer/StarterPlayerScripts.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("MDF_Remotes")
local sprintRemote = remotes:WaitForChild("MDF_Correr")

local gui = Instance.new("ScreenGui")
gui.Name = "MDF_BotaoCorrer"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = player:WaitForChild("PlayerGui")

local button = Instance.new("TextButton")
button.Name = "Correr"
button.Size = UDim2.fromOffset(118, 52)
button.Position = UDim2.new(1, -142, 1, -205)
button.BackgroundColor3 = Color3.fromRGB(48, 75, 51)
button.BackgroundTransparency = 0.12
button.BorderSizePixel = 0
button.Text = "CORRER"
button.TextColor3 = Color3.fromRGB(255, 255, 255)
button.TextSize = 17
button.Font = Enum.Font.GothamBold
button.AutoButtonColor = true
button.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 13)
corner.Parent = button

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(190, 211, 163)
stroke.Thickness = 1.5
stroke.Parent = button

local running = false
local function update()
    button.Text = running and "ANDANDO" or "CORRER"
    button.BackgroundColor3 = running
        and Color3.fromRGB(126, 91, 45)
        or Color3.fromRGB(48, 75, 51)
end

button.Activated:Connect(function()
    running = not running
    update()
    sprintRemote:FireServer(running)
end)

player:GetAttributeChangedSignal("MDF_Correndo"):Connect(function()
    running = player:GetAttribute("MDF_Correndo") == true
    update()
end)

player.CharacterAdded:Connect(function()
    running = false
    update()
    sprintRemote:FireServer(false)
end)

update()
