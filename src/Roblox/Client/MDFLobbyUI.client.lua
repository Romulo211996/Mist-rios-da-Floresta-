-- MISTERIOS DA FLORESTA
-- Lobby mobile: classes, criar sala, iniciar partida e entrar por codigo.
-- Instale como LocalScript em StarterPlayer/StarterPlayerScripts.
-- Depende de Matchmaking.server.lua e PlayerProgression.server.lua.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("MDF_Remotes")

local createRoom = remotes:WaitForChild("MDF_CriarSala")
local startMatch = remotes:WaitForChild("MDF_IniciarPartida")
local joinByCode = remotes:WaitForChild("MDF_EntrarPorCodigo")
local roomState = remotes:WaitForChild("MDF_ConsultarSala")
local buyClass = remotes:WaitForChild("ComprarClasse")
local equipClass = remotes:WaitForChild("EquiparClasse")
local playerState = remotes:WaitForChild("ConsultarEstado")

local classOrder = {"Explorador", "Alien", "Cyborg", "Infernal", "Vampire"}
local classNames = {
    Explorador = "Explorador",
    Alien = "Alien",
    Cyborg = "Ciborgue",
    Infernal = "Soldado Infernal",
    Vampire = "Vampiro",
}
local classDetails = {
    Explorador = "Classe inicial equilibrada.",
    Alien = "Disparos rápidos e energia infinita.",
    Cyborg = "Canhão de alto dano e disparos lentos.",
    Infernal = "Espada flamejante e mochila maior.",
    Vampire = "Velocidade e recuperação ao acertar.",
}
local classCosts = {
    Explorador = "Gratuita",
    Alien = "1.200 moedas + 5 diamantes",
    Cyborg = "1.800 moedas + 8 diamantes",
    Infernal = "1.500 moedas + 6 diamantes",
    Vampire = "1.400 moedas + 6 diamantes",
}

local gui = Instance.new("ScreenGui")
gui.Name = "MDF_Lobby"
gui.ResetOnSpawn = false
gui.DisplayOrder = 20
gui.Parent = player:WaitForChild("PlayerGui")

local panel = Instance.new("Frame")
panel.Name = "PainelLobby"
panel.Size = UDim2.new(0.94, 0, 0.96, 0)
panel.Position = UDim2.new(0.03, 0, 0.02, 0)
panel.BackgroundColor3 = Color3.fromRGB(24, 35, 28)
panel.BorderSizePixel = 0
panel.Parent = gui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 16)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -20, 0, 38)
title.Position = UDim2.fromOffset(10, 6)
title.BackgroundTransparency = 1
title.Text = "MISTÉRIOS DA FLORESTA"
title.TextColor3 = Color3.fromRGB(240, 218, 160)
title.Font = Enum.Font.GothamBold
title.TextSize = 18
title.Parent = panel

local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(1, -20, 0, 24)
subtitle.Position = UDim2.fromOffset(10, 43)
subtitle.BackgroundTransparency = 1
subtitle.Text = "LOBBY • ESCOLHA SUA CLASSE E FORME SUA EQUIPE"
subtitle.TextColor3 = Color3.fromRGB(204, 218, 196)
subtitle.Font = Enum.Font.GothamSemibold
subtitle.TextSize = 10
subtitle.Parent = panel

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -20, 0, 38)
status.Position = UDim2.fromOffset(10, 68)
status.BackgroundTransparency = 1
status.Text = "Carregando sala..."
status.TextColor3 = Color3.fromRGB(255, 255, 255)
status.TextWrapped = true
status.Font = Enum.Font.Gotham
status.TextSize = 12
status.Parent = panel

local classHeading = Instance.new("TextLabel")
classHeading.Size = UDim2.new(1, -20, 0, 22)
classHeading.Position = UDim2.fromOffset(10, 105)
classHeading.BackgroundTransparency = 1
classHeading.Text = "ESCOLHA SUA CLASSE"
classHeading.TextColor3 = Color3.fromRGB(240, 218, 160)
classHeading.Font = Enum.Font.GothamBold
classHeading.TextSize = 13
classHeading.TextXAlignment = Enum.TextXAlignment.Left
classHeading.Parent = panel

local classScroll = Instance.new("ScrollingFrame")
classScroll.Name = "Classes"
classScroll.Size = UDim2.new(1, -20, 0, 90)
classScroll.Position = UDim2.fromOffset(10, 130)
classScroll.BackgroundColor3 = Color3.fromRGB(34, 48, 38)
classScroll.BorderSizePixel = 0
classScroll.ScrollBarThickness = 4
classScroll.CanvasSize = UDim2.fromOffset(0, 0)
classScroll.Parent = panel
Instance.new("UICorner", classScroll).CornerRadius = UDim.new(0, 10)

local grid = Instance.new("UIGridLayout")
grid.CellSize = UDim2.new(0.48, 0, 0, 78)
grid.CellPadding = UDim2.fromOffset(6, 6)
grid.SortOrder = Enum.SortOrder.LayoutOrder
grid.Parent = classScroll

local classButtons = {}
local selectedClass = "Explorador"
local refreshClasses

local function makeClassButton(classId, index)
    local button = Instance.new("TextButton")
    button.Name = "Classe_" .. classId
    button.LayoutOrder = index
    button.BackgroundColor3 = Color3.fromRGB(63, 82, 62)
    button.TextColor3 = Color3.new(1, 1, 1)
    button.TextWrapped = true
    button.TextSize = 10
    button.Font = Enum.Font.GothamSemibold
    button.BorderSizePixel = 0
    button.Parent = classScroll
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 8)
    button.Activated:Connect(function()
        local ok, message = equipClass:InvokeServer(classId)
        if not ok then
            local bought, buyMessage = buyClass:InvokeServer(classId)
            if bought then
                ok, message = equipClass:InvokeServer(classId)
            else
                message = buyMessage
            end
        end
        if ok then
            selectedClass = classId
        end
        status.Text = tostring(message)
        task.defer(function()
            local success, data = pcall(function() return playerState:InvokeServer() end)
            if success and data then
                refreshClasses(data)
            end
        end)
    end)
    classButtons[classId] = button
end

refreshClasses = function(data)
    for _, classId in ipairs(classOrder) do
        local button = classButtons[classId]
        if button then
            local owned = data.Owned and data.Owned[classId] == true
            local equipped = data.ClassId == classId
            local label = classNames[classId] .. "\n" .. classDetails[classId]
            if equipped then
                label = label .. "\n✓ EQUIPADA"
                button.BackgroundColor3 = Color3.fromRGB(91, 119, 69)
            elseif owned then
                label = label .. "\nTOQUE PARA EQUIPAR"
                button.BackgroundColor3 = Color3.fromRGB(63, 92, 72)
            else
                label = label .. "\n" .. classCosts[classId]
                button.BackgroundColor3 = Color3.fromRGB(63, 72, 82)
            end
            button.Text = label
        end
    end
end

for index, classId in ipairs(classOrder) do
    makeClassButton(classId, index)
end
task.defer(function()
    task.wait()
    classScroll.CanvasSize = UDim2.fromOffset(0, grid.AbsoluteContentSize.Y + 8)
end)
grid:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    classScroll.CanvasSize = UDim2.fromOffset(0, grid.AbsoluteContentSize.Y + 8)
end)

local function makeActionButton(label, position, size, callback)
    local button = Instance.new("TextButton")
    button.Size = size
    button.Position = position
    button.BackgroundColor3 = Color3.fromRGB(91, 116, 73)
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Text = label
    button.TextSize = 12
    button.TextWrapped = true
    button.Font = Enum.Font.GothamBold
    button.BorderSizePixel = 0
    button.Parent = panel
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 9)
    button.Activated:Connect(callback)
    return button
end

local createButton = makeActionButton("CRIAR SALA", UDim2.new(0, 10, 0, 226), UDim2.new(0.48, -6, 0, 36), function()
    local ok, result = createRoom:InvokeServer()
    if ok and typeof(result) == "table" then
        status.Text = "Código da sala: " .. tostring(result.Code) .. "  •  " ..
            tostring(result.PlayerCount) .. "/" .. tostring(result.MaxPlayers) .. " jogadores"
    else
        status.Text = tostring(result)
    end
end)

local startButton = makeActionButton("INICIAR PARTIDA", UDim2.new(0.52, -4, 0, 226), UDim2.new(0.48, -6, 0, 36), function()
    local ok, message = startMatch:InvokeServer()
    status.Text = tostring(message)
end)

local codeBox = Instance.new("TextBox")
codeBox.Name = "CodigoSala"
codeBox.Size = UDim2.new(1, -20, 0, 34)
codeBox.Position = UDim2.fromOffset(10, 267)
codeBox.BackgroundColor3 = Color3.fromRGB(43, 54, 47)
codeBox.TextColor3 = Color3.new(1, 1, 1)
codeBox.PlaceholderText = "Digite o código de 6 caracteres"
codeBox.PlaceholderColor3 = Color3.fromRGB(190, 198, 186)
codeBox.Text = ""
codeBox.ClearTextOnFocus = false
codeBox.MaxVisibleGraphemes = 6
codeBox.Font = Enum.Font.Gotham
codeBox.TextSize = 14
codeBox.Parent = panel
Instance.new("UICorner", codeBox).CornerRadius = UDim.new(0, 8)

local joinButton = makeActionButton("ENTRAR POR CÓDIGO", UDim2.fromOffset(10, 307), UDim2.new(1, -20, 0, 34), function()
    local ok, message = joinByCode:InvokeServer(codeBox.Text)
    status.Text = tostring(message)
end)

local function refreshLobby()
    if game.PrivateServerId ~= "" then
        gui.Enabled = false
        return
    end
    gui.Enabled = true
    local roomOk, state = pcall(function() return roomState:InvokeServer() end)
    local dataOk, data = pcall(function() return playerState:InvokeServer() end)
    if dataOk and data then refreshClasses(data) end
    if roomOk and state then
        local codeText = state.Code and (" • Código " .. state.Code) or ""
        status.Text = string.format("%s • %d/%d jogadores%s",
            tostring(state.Status), state.PlayerCount or 0, state.MaxPlayers or 12, codeText)
    end
end

task.spawn(function()
    while gui.Parent do
        refreshLobby()
        task.wait(3)
    end
end)

print("MDF: interface inicial do lobby carregada.")
