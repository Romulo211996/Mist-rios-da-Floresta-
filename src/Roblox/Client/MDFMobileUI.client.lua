-- MISTERIOS DA FLORESTA
-- Interface mobile inicial: loja, fome, inventario, ataque e soltar arma.
-- Instale como LocalScript em StarterPlayer/StarterPlayerScripts.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("MDF_Remotes")
local buyRemote = remotes:WaitForChild("ComprarClasse")
local equipRemote = remotes:WaitForChild("EquiparClasse")
local eatRemote = remotes:WaitForChild("ConsumirAlimento")
local stateRemote = remotes:WaitForChild("ConsultarEstado")
local dropRemote = remotes:WaitForChild("SoltarArma")
local attackRemote = remotes:WaitForChild("AtacarCriatura")
local bandageRemote = remotes:WaitForChild("MDF_UsarBandagem")

local classOrder = {"Explorador", "Alien", "Cyborg", "Infernal", "Vampire"}
local classNames = {
    Explorador = "Explorador",
    Alien = "Alien",
    Cyborg = "Ciborgue",
    Infernal = "Soldado Infernal",
    Vampire = "Vampiro",
}
local classCosts = {
    Explorador = "Gratuita", Alien = "1.200 moedas + 5 diamantes",
    Cyborg = "1.800 moedas + 8 diamantes", Infernal = "1.500 moedas + 6 diamantes",
    Vampire = "1.400 moedas + 6 diamantes",
}
local classDescriptions = {
    Explorador = "Equilibrado para comecar.",
    Alien = "Disparos rapidos e energia infinita.",
    Cyborg = "Disparos fortes e mais lentos.",
    Infernal = "Espada de fogo e mochila maior.",
    Vampire = "Velocidade e recuperacao ao acertar.",
}

local gui = Instance.new("ScreenGui")
gui.Name = "MDF_Interface"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.Parent = player:WaitForChild("PlayerGui")
-- A interface de sobrevivência só aparece no servidor reservado da partida.
gui.Enabled = game.PrivateServerId ~= "" and game.PrivateServerOwnerId == 0

local panel = Instance.new("Frame")
panel.Name = "Painel"
panel.Size = UDim2.new(0, 270, 0, 310)
panel.Position = UDim2.new(0, 12, 0.5, -150)
panel.BackgroundColor3 = Color3.fromRGB(28, 39, 31)
panel.BackgroundTransparency = 0.08
panel.BorderSizePixel = 0
panel.Parent = gui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 14)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -18, 0, 34)
title.Position = UDim2.fromOffset(9, 5)
title.BackgroundTransparency = 1
title.Text = "MISTERIOS DA FLORESTA"
title.TextColor3 = Color3.fromRGB(239, 224, 174)
title.Font = Enum.Font.GothamBold
title.TextSize = 15
title.Parent = panel

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -18, 0, 48)
status.Position = UDim2.fromOffset(9, 39)
status.BackgroundTransparency = 1
status.TextColor3 = Color3.new(1, 1, 1)
status.TextWrapped = true
status.TextXAlignment = Enum.TextXAlignment.Left
status.Font = Enum.Font.Gotham
status.TextSize = 12
status.Parent = panel

local function makeButton(text, x, y, width, callback)
    local button = Instance.new("TextButton")
    button.Size = UDim2.fromOffset(width, 34)
    button.Position = UDim2.fromOffset(x, y)
    button.BackgroundColor3 = Color3.fromRGB(75, 105, 73)
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Text = text
    button.TextSize = 12
    button.Font = Enum.Font.GothamSemibold
    button.TextWrapped = true
    button.BorderSizePixel = 0
    button.Parent = panel
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 8)
    button.Activated:Connect(callback)
    return button
end

local shopTitle = Instance.new("TextLabel")
shopTitle.Size = UDim2.new(1, -18, 0, 20)
shopTitle.Position = UDim2.fromOffset(9, 91)
shopTitle.BackgroundTransparency = 1
shopTitle.Text = "LOJA DE CLASSES"
shopTitle.TextColor3 = Color3.fromRGB(239, 224, 174)
shopTitle.Font = Enum.Font.GothamBold
shopTitle.TextSize = 12
shopTitle.TextXAlignment = Enum.TextXAlignment.Left
shopTitle.Parent = panel

local buttons = {}
for index, classId in ipairs(classOrder) do
    local column = (index - 1) % 2
    local row = math.floor((index - 1) / 2)
    local button = makeButton(classNames[classId], 9 + column * 128, 114 + row * 38, 122, function()
        local ok, message = buyRemote:InvokeServer(classId)
        if ok then
            status.Text = message .. "\nToque novamente para equipar se ja desbloqueada."
        else
            local equipped, equipMessage = equipRemote:InvokeServer(classId)
            status.Text = equipped and equipMessage or message .. " " .. tostring(equipMessage)
        end
    end)
    buttons[classId] = button
end

local eatButton = makeButton("Comer", 9, 229, 78, function()
    local ok, message = eatRemote:InvokeServer()
    status.Text = message
end)
local dropButton = makeButton("Soltar arma", 94, 229, 82, function()
    local character = player.Character
    local tool = character and character:FindFirstChildOfClass("Tool")
    if tool and tool:GetAttribute("MDF_ClassWeapon") then
        dropRemote:FireServer(tool)
        status.Text = "Arma colocada no chao."
    else
        status.Text = "Equipe uma arma de classe primeiro."
    end
end)
local attackButton = makeButton("Atacar", 183, 229, 78, function()
    local character = player.Character
    local tool = character and character:FindFirstChildOfClass("Tool")
    if tool and tool:GetAttribute("MDF_ClassWeapon") then
        attackRemote:FireServer(tool)
    else
        status.Text = "Equipe uma arma para atacar."
    end
end)

local bandageButton = makeButton("Usar bandagem", 9, 267, 252, function()
    local ok, message = bandageRemote:InvokeServer()
    status.Text = tostring(message)
end)

local function refresh()
    local ok, data = pcall(function() return stateRemote:InvokeServer() end)
    if not ok or not data then return end
    status.Text = string.format("Classe: %s  |  Fome: %d/100\nMoedas: %d  |  Diamantes: %d  |  Alimentos: %d/%d  |  Bandagens: %d",
        tostring(data.ClassName), data.Hunger or 0, data.Coins or 0, data.Diamonds or 0,
        data.Food or 0, data.Capacity or 0, data.Bandages or 0)
    for classId, button in pairs(buttons) do
        local owned = data.Owned and data.Owned[classId]
        button.Text = classNames[classId] .. (owned and "  [EQUIPAR]" or "\n" .. classCosts[classId])
    end
end

task.spawn(function()
    while gui.Parent do
        refresh()
        task.wait(3)
    end
end)
player:GetAttributeChangedSignal("Fome"):Connect(refresh)
