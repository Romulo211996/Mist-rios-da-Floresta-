-- MISTERIOS DA FLORESTA
-- Protótipo server-authoritative de bandagens e resgate sem prazo.
-- Instale como Script em ServerScriptService/BandageRescue.
-- Requer MDF_Remotes criado por PlayerProgression.
-- A detecção de vida baixa é experimental; centralizar todo dano antes de produção.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")

local MAX_BANDAGES = 5
local SELF_HEAL = 25
local REVIVE_HEALTH_FRACTION = 0.35
local PICKUP_FOLDER_NAME = "MDF_BandagensNoMapa"
local DOWN_EVENT_NAME = "MDF_ForcarEstadoCaido"
local IS_RESERVED_MATCH = game.PrivateServerId ~= "" and game.PrivateServerOwnerId == 0

local remotes = ReplicatedStorage:WaitForChild("MDF_Remotes")
local useBandage = remotes:FindFirstChild("MDF_UsarBandagem")
if not useBandage then
    useBandage = Instance.new("RemoteFunction")
    useBandage.Name = "MDF_UsarBandagem"
    useBandage.Parent = remotes
end

local forceDown = ServerStorage:FindFirstChild(DOWN_EVENT_NAME)
if not forceDown then
    forceDown = Instance.new("BindableEvent")
    forceDown.Name = DOWN_EVENT_NAME
    forceDown.Parent = ServerStorage
end

local downed = {}
local healCooldown = {}
local revivePrompts = {}

local function getHumanoid(player)
    local character = player.Character
    return character and character:FindFirstChildOfClass("Humanoid")
end

local function setBandages(player, amount)
    player:SetAttribute("MDF_Bandagens", math.clamp(math.floor(amount), 0, MAX_BANDAGES))
end

local function removeRevivePrompt(player)
    local prompt = revivePrompts[player]
    if prompt then
        prompt:Destroy()
        revivePrompts[player] = nil
    end
end

local function activePlayers()
    local result = {}
    for _, player in ipairs(Players:GetPlayers()) do
        if player:GetAttribute("MDF_InMatch") == true then
            table.insert(result, player)
        end
    end
    if #result == 0 then result = Players:GetPlayers() end
    return result
end

local function checkTeamWipe()
    local participants = activePlayers()
    if #participants == 0 then return end
    for _, player in ipairs(participants) do
        if not downed[player] then
            for _, member in ipairs(participants) do
                member:SetAttribute("MDF_DerrotaColetiva", false)
            end
            return
        end
    end
    for _, player in ipairs(participants) do
        player:SetAttribute("MDF_DerrotaColetiva", true)
    end
end

local function setDowned(player)
    if downed[player] then return end
    local character = player.Character
    local humanoid = getHumanoid(player)
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not character or not humanoid or not root then return end

    downed[player] = true
    player:SetAttribute("MDF_Caido", true)
    humanoid.Health = 1
    humanoid.WalkSpeed = 0
    humanoid.JumpPower = 0
    humanoid.AutoRotate = false
    humanoid.PlatformStand = true

    local prompt = Instance.new("ProximityPrompt")
    prompt.Name = "MDF_ReviverCompanheiro"
    prompt.ActionText = "Reviver"
    prompt.ObjectText = "Companheiro caído"
    prompt.HoldDuration = 3
    prompt.MaxActivationDistance = 9
    prompt.RequiresLineOfSight = false
    prompt.Parent = root
    revivePrompts[player] = prompt

    prompt.Triggered:Connect(function(helper)
        if helper == player or not downed[player] then return end
        if helper:GetAttribute("MDF_InMatch") ~= player:GetAttribute("MDF_InMatch") then return end
        local count = helper:GetAttribute("MDF_Bandagens") or 0
        if count < 1 then return end
        local helperRoot = helper.Character and helper.Character:FindFirstChild("HumanoidRootPart")
        if not helperRoot or (helperRoot.Position - root.Position).Magnitude > 12 then return end

        setBandages(helper, count - 1)
        downed[player] = nil
        player:SetAttribute("MDF_Caido", false)
        removeRevivePrompt(player)
        humanoid.PlatformStand = false
        humanoid.AutoRotate = true
        humanoid.WalkSpeed = 16
        humanoid.JumpPower = 50
        humanoid.Health = math.max(1, humanoid.MaxHealth * REVIVE_HEALTH_FRACTION)
        player:SetAttribute("MDF_DerrotaColetiva", false)
        checkTeamWipe()
    end)

    checkTeamWipe()
end

forceDown.Event:Connect(function(player)
    if typeof(player) == "Instance" and player:IsA("Player") then setDowned(player) end
end)

useBandage.OnServerInvoke = function(player)
    if not IS_RESERVED_MATCH then return false, "Bandagens só podem ser usadas durante a partida." end
    if downed[player] or player:GetAttribute("MDF_Caido") == true then
        return false, "Você precisa ser revivido por outro jogador."
    end
    local now = os.clock()
    if now - (healCooldown[player] or 0) < 1.5 then return false, "Aguarde um instante." end
    local count = player:GetAttribute("MDF_Bandagens") or 0
    if count < 1 then return false, "Você não tem bandagens." end
    local humanoid = getHumanoid(player)
    if not humanoid or humanoid.Health <= 0 then return false, "Personagem indisponível." end
    if humanoid.Health >= humanoid.MaxHealth then return false, "Sua vida já está cheia." end

    healCooldown[player] = now
    setBandages(player, count - 1)
    humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + SELF_HEAL)
    return true, "Bandagem utilizada."
end

local function createPickup(parent, position, index)
    local item = Instance.new("Part")
    item.Name = "Bandagem_" .. tostring(index)
    item.Shape = Enum.PartType.Block
    item.Size = Vector3.new(1.5, 0.5, 1)
    item.Position = position
    item.Anchored = true
    item.CanCollide = false
    item.Material = Enum.Material.Fabric
    item.Color = Color3.fromRGB(230, 225, 205)
    item.Parent = parent

    local prompt = Instance.new("ProximityPrompt")
    prompt.ActionText = "Coletar"
    prompt.ObjectText = "Bandagem"
    prompt.HoldDuration = 0.35
    prompt.MaxActivationDistance = 9
    prompt.Parent = item

    local collected = false
    prompt.Triggered:Connect(function(player)
        if collected then return end
        local count = player:GetAttribute("MDF_Bandagens") or 0
        if count >= MAX_BANDAGES then return end
        collected = true
        setBandages(player, count + 1)
        item:Destroy()
    end)
end

local function createPickups()
    local old = Workspace:FindFirstChild(PICKUP_FOLDER_NAME)
    if old then old:Destroy() end
    local folder = Instance.new("Folder")
    folder.Name = PICKUP_FOLDER_NAME
    folder.Parent = Workspace
    createPickup(folder, Vector3.new(-10, 1.5, 12), 1)
    createPickup(folder, Vector3.new(14, 1.5, -9), 2)
    createPickup(folder, Vector3.new(28, 1.5, 16), 3)
    createPickup(folder, Vector3.new(-24, 1.5, -18), 4)
    createPickup(folder, Vector3.new(4, 1.5, 34), 5)
end

local function watchCharacter(player, character)
    local humanoid = character:WaitForChild("Humanoid", 10)
    if not humanoid then return end
    downed[player] = nil
    player:SetAttribute("MDF_Caido", false)
    player:SetAttribute("MDF_DerrotaColetiva", false)
    removeRevivePrompt(player)
    humanoid.HealthChanged:Connect(function(health)
        if health <= 1 and not downed[player] then setDowned(player) end
    end)
end

if IS_RESERVED_MATCH then
    Players.PlayerAdded:Connect(function(player)
        setBandages(player, 0)
        player:SetAttribute("MDF_Caido", false)
        player:SetAttribute("MDF_DerrotaColetiva", false)
        player.CharacterAdded:Connect(function(character) watchCharacter(player, character) end)
        if player.Character then watchCharacter(player, player.Character) end
    end)

    Players.PlayerRemoving:Connect(function(player)
        downed[player] = nil
        healCooldown[player] = nil
        removeRevivePrompt(player)
        task.defer(checkTeamWipe)
    end)

    for _, player in ipairs(Players:GetPlayers()) do
        setBandages(player, player:GetAttribute("MDF_Bandagens") or 0)
        if player.Character then watchCharacter(player, player.Character) end
    end

    createPickups()
end
print("MDF: protótipo de bandagens e resgate carregado.")
