-- MISTERIOS DA FLORESTA
-- Protótipo de progressão, classes, fome e coleta de alimentos.
-- Instale como Script em ServerScriptService.
-- ClassCatalog.lua deve estar em ServerScriptService/Modules.
-- Dados ficam apenas na memória nesta versão; DataStore virá após os testes.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local ServerStorage = game:GetService("ServerStorage")
local ClassCatalog = require(script.Parent:WaitForChild("Modules"):WaitForChild("ClassCatalog"))

local REMOTES_NAME = "MDF_Remotes"
local FOOD_FOLDER_NAME = "MDF_Alimentos"
local HUNGER_MAX, HUNGER_INTERVAL, HUNGER_LOSS = 100, 60, 2

local remotes = ReplicatedStorage:FindFirstChild(REMOTES_NAME) or Instance.new("Folder")
remotes.Name = REMOTES_NAME
remotes.Parent = ReplicatedStorage

local function remoteFunction(name)
    local remote = remotes:FindFirstChild(name) or Instance.new("RemoteFunction")
    remote.Name = name
    remote.Parent = remotes
    return remote
end

local purchaseClass = remoteFunction("ComprarClasse")
local equipClass = remoteFunction("EquiparClasse")
local consumeFood = remoteFunction("ConsumirAlimento")
local queryState = remoteFunction("ConsultarEstado")
local playerState = {}

local function stat(player, name)
    local leaderstats = player:FindFirstChild("leaderstats")
    return leaderstats and leaderstats:FindFirstChild(name)
end

-- Outros scripts do servidor podem conceder recompensas por atividades validadas.
-- Clientes nao recebem acesso direto a este BindableEvent.
local awardEvent = ServerStorage:FindFirstChild("MDF_AwardCurrency")
if not awardEvent then
    awardEvent = Instance.new("BindableEvent")
    awardEvent.Name = "MDF_AwardCurrency"
    awardEvent.Parent = ServerStorage
end

awardEvent.Event:Connect(function(player, coinAmount, diamondAmount)
    if not player or not player:IsA("Player") or not playerState[player] then return end
    local coins, diamonds = stat(player, "Moedas"), stat(player, "Diamantes")
    if not coins or not diamonds then return end
    if typeof(coinAmount) == "number" then
        coins.Value += math.clamp(math.floor(coinAmount), 0, 10000)
    end
    if typeof(diamondAmount) == "number" then
        diamonds.Value += math.clamp(math.floor(diamondAmount), 0, 1000)
    end
end)

local function setHunger(player, value)
    local hunger = math.clamp(value, 0, HUNGER_MAX)
    player:SetAttribute("Fome", hunger)
    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        local data = ClassCatalog.Get(player:GetAttribute("ClasseAtual") or ClassCatalog.StarterClass)
        local normalSpeed = 16 + (data and data.WalkSpeedBonus or 0)
        humanoid.WalkSpeed = hunger <= 0 and math.max(10, normalSpeed - 4) or normalSpeed
    end
end

local function createStats(player, transferred)
    transferred = typeof(transferred) == "table" and transferred or {}
    local leaderstats = Instance.new("Folder")
    leaderstats.Name = "leaderstats"
    leaderstats.Parent = player
    local defaults = {
        {"Moedas", math.clamp(math.floor(tonumber(transferred.Coins) or 2000), 0, 1000000)},
        {"Diamantes", math.clamp(math.floor(tonumber(transferred.Diamonds) or 10), 0, 100000)},
        {"Alimentos", math.clamp(math.floor(tonumber(transferred.Food) or 0), 0, 1000)},
    }
    for _, entry in ipairs(defaults) do
        local value = Instance.new("IntValue")
        value.Name = entry[1]
        value.Value = entry[2]
        value.Parent = leaderstats
    end
end

local function createClassWeapon(player, classId)
    local classData = ClassCatalog.Get(classId)
    if not classData or not classData.Weapon then return end
    local backpack = player:FindFirstChildOfClass("Backpack")
    if not backpack then return end

    for _, container in ipairs({backpack, player.Character}) do
        if container then
            for _, item in ipairs(container:GetChildren()) do
                if item:IsA("Tool") and item:GetAttribute("MDF_ClassWeapon") then
                    item:Destroy()
                end
            end
        end
    end

    local weapon = classData.Weapon
    local tool = Instance.new("Tool")
    tool.Name = weapon.DisplayName
    tool.RequiresHandle = true
    tool.CanBeDropped = true
    tool:SetAttribute("MDF_ClassWeapon", true)
    tool:SetAttribute("MDF_ClassId", classId)
    tool:SetAttribute("MDF_WeaponId", weapon.Id)
    tool:SetAttribute("MDF_Damage", weapon.Damage or 0)
    tool:SetAttribute("MDF_FireRate", weapon.FireRate or weapon.Cooldown or 1)
    tool:SetAttribute("MDF_Range", weapon.Range or 8)
    tool:SetAttribute("MDF_InfiniteAmmo", weapon.InfiniteAmmo == true)
    tool:SetAttribute("MDF_CooksMeatOnDefeat", weapon.CooksMeatOnDefeat == true)
    tool:SetAttribute("MDF_HealOnHit", weapon.HealOnHit or 0)

    local handle = Instance.new("Part")
    handle.Name = "Handle"
    handle.Size = Vector3.new(1, 3, 1)
    handle.Color = classId == "Infernal" and Color3.fromRGB(235, 85, 35)
        or classId == "Alien" and Color3.fromRGB(80, 220, 150)
        or classId == "Cyborg" and Color3.fromRGB(110, 155, 210)
        or classId == "Vampire" and Color3.fromRGB(125, 35, 55)
        or Color3.fromRGB(170, 155, 105)
    handle.Material = classId == "Infernal" and Enum.Material.Neon or Enum.Material.Metal
    handle.Parent = tool
    tool.Parent = backpack
end

local function applyClass(player, classId)
    local data = ClassCatalog.Get(classId)
    if not data then return false, "Classe invalida." end
    player:SetAttribute("ClasseAtual", classId)
    createClassWeapon(player, classId)
    setHunger(player, player:GetAttribute("Fome") or HUNGER_MAX)
    return true, "Classe equipada: " .. data.DisplayName
end

purchaseClass.OnServerInvoke = function(player, classId)
    if player:GetAttribute("MDF_InMatch") == true then
        return false, "As classes só podem ser compradas no lobby."
    end
    if typeof(classId) ~= "string" then return false, "Pedido invalido." end
    local data = ClassCatalog.Get(classId)
    local state = playerState[player]
    if not data then return false, "Essa classe nao existe." end
    if not state then return false, "Dados ainda nao estao prontos." end
    if state.OwnedClasses[classId] then return false, "Voce ja possui essa classe." end

    local coins, diamonds = stat(player, "Moedas"), stat(player, "Diamantes")
    if not coins or not diamonds then return false, "Carteira indisponivel." end
    if coins.Value < data.CostCoins or diamonds.Value < data.CostDiamonds then
        return false, "Moedas ou diamantes insuficientes."
    end
    coins.Value -= data.CostCoins
    diamonds.Value -= data.CostDiamonds
    state.OwnedClasses[classId] = true
    return true, "Classe desbloqueada: " .. data.DisplayName
end

equipClass.OnServerInvoke = function(player, classId)
    if player:GetAttribute("MDF_InMatch") == true then
        return false, "As classes só podem ser escolhidas no lobby."
    end
    local state = playerState[player]
    if not state or not state.OwnedClasses[classId] then
        return false, "Voce ainda nao desbloqueou essa classe."
    end
    return applyClass(player, classId)
end


queryState.OnServerInvoke = function(player)
    local state = playerState[player]
    if not state then return nil end
    local coins, diamonds, food = stat(player, "Moedas"), stat(player, "Diamantes"), stat(player, "Alimentos")
    local classId = player:GetAttribute("ClasseAtual") or ClassCatalog.StarterClass
    local classData = ClassCatalog.Get(classId)
    local owned = {}
    for id, isOwned in pairs(state.OwnedClasses) do
        owned[id] = isOwned == true
    end
    return {
        ClassId = classId,
        ClassName = classData and classData.DisplayName or classId,
        Hunger = player:GetAttribute("Fome") or HUNGER_MAX,
        Coins = coins and coins.Value or 0,
        Diamonds = diamonds and diamonds.Value or 0,
        Food = food and food.Value or 0,
        Bandages = player:GetAttribute("MDF_Bandagens") or 0,
        Capacity = classData and classData.BackpackCapacity or 12,
        Owned = owned,
    }
end

consumeFood.OnServerInvoke = function(player)
    local food = stat(player, "Alimentos")
    if not food or food.Value <= 0 then return false, "Voce nao tem alimentos." end
    local hunger = player:GetAttribute("Fome") or HUNGER_MAX
    if hunger >= HUNGER_MAX then return false, "Voce nao esta com fome." end
    food.Value -= 1
    setHunger(player, hunger + 25)
    return true, "Voce comeu e recuperou um pouco de fome."
end

local function makeFoodPickup(parent, name, position)
    local part = Instance.new("Part")
    part.Name = name
    part.Shape = Enum.PartType.Ball
    part.Size = Vector3.new(2, 2, 2)
    part.Position = position
    part.Anchored = true
    part.CanCollide = false
    part.Material = Enum.Material.Neon
    part.Color = name == "FrutaDaFloresta" and Color3.fromRGB(190, 70, 75)
        or Color3.fromRGB(190, 160, 90)
    part.Parent = parent

    local prompt = Instance.new("ProximityPrompt")
    prompt.ActionText = "Coletar"
    prompt.ObjectText = name == "FrutaDaFloresta" and "Fruta da floresta" or "Cogumelo"
    prompt.HoldDuration = 0.25
    prompt.MaxActivationDistance = 10
    prompt.Parent = part

    local collected = false
    prompt.Triggered:Connect(function(player)
        if collected then return end
        local food = stat(player, "Alimentos")
        if not food then return end
        local classData = ClassCatalog.Get(player:GetAttribute("ClasseAtual") or ClassCatalog.StarterClass)
        local capacity = classData and classData.BackpackCapacity or 12
        if food.Value >= capacity then return end
        collected = true
        food.Value += 1
        local coins = stat(player, "Moedas")
        if coins then coins.Value += 5 end
        part:Destroy()
    end)
end

local function createFoodField()
    local old = Workspace:FindFirstChild(FOOD_FOLDER_NAME)
    if old then old:Destroy() end
    local folder = Instance.new("Folder")
    folder.Name = FOOD_FOLDER_NAME
    folder.Parent = Workspace
    makeFoodPickup(folder, "FrutaDaFloresta", Vector3.new(-14, 2, 8))
    makeFoodPickup(folder, "Cogumelo", Vector3.new(16, 2, -12))
    makeFoodPickup(folder, "FrutaDaFloresta", Vector3.new(24, 2, 22))
    makeFoodPickup(folder, "Cogumelo", Vector3.new(-25, 2, -22))
end

local function onCharacterAdded(player, character)
    local humanoid = character:WaitForChild("Humanoid", 10)
    if humanoid then
        setHunger(player, player:GetAttribute("Fome") or HUNGER_MAX)
        task.wait(0.5)
        createClassWeapon(player, player:GetAttribute("ClasseAtual") or ClassCatalog.StarterClass)
    end
end

local function readMatchTransfer(player)
    local joinData
    pcall(function() joinData = player:GetJoinData() end)
    local teleportData = joinData and joinData.TeleportData
    if typeof(teleportData) ~= "table" or teleportData.MDFMatchStarted ~= true then
        return nil, false
    end
    local playersData = teleportData.MDF_Players
    local transfer = typeof(playersData) == "table" and playersData[tostring(player.UserId)] or nil
    return typeof(transfer) == "table" and transfer or nil, true
end

local function cleanOwnedClasses(rawOwned)
    local owned = {[ClassCatalog.StarterClass] = true}
    if typeof(rawOwned) == "table" then
        for classId, isOwned in pairs(rawOwned) do
            if typeof(classId) == "string" and isOwned == true and ClassCatalog.Get(classId) then
                owned[classId] = true
            end
        end
    end
    return owned
end

local matchDataFunction = ServerStorage:FindFirstChild("MDF_GetMatchPlayerData")
if not matchDataFunction then
    matchDataFunction = Instance.new("BindableFunction")
    matchDataFunction.Name = "MDF_GetMatchPlayerData"
    matchDataFunction.Parent = ServerStorage
end
matchDataFunction.OnInvoke = function(player)
    local state = playerState[player]
    if not state then return nil end
    local coins, diamonds, food = stat(player, "Moedas"), stat(player, "Diamantes"), stat(player, "Alimentos")
    local owned = {}
    for classId, isOwned in pairs(state.OwnedClasses) do
        if isOwned then owned[classId] = true end
    end
    return {
        ClassId = player:GetAttribute("ClasseAtual") or ClassCatalog.StarterClass,
        OwnedClasses = owned,
        Coins = coins and coins.Value or 0,
        Diamonds = diamonds and diamonds.Value or 0,
        Food = food and food.Value or 0,
    }
end

Players.PlayerAdded:Connect(function(player)
    local transfer, joinedMatch = readMatchTransfer(player)
    if joinedMatch and not transfer then
        transfer = {Coins = 0, Diamonds = 0, Food = 0}
    end
    local ownedClasses = cleanOwnedClasses(transfer and transfer.OwnedClasses)
    local selectedClass = transfer and transfer.ClassId
    if not ownedClasses[selectedClass] then selectedClass = ClassCatalog.StarterClass end
    player:SetAttribute("MDF_InMatch", joinedMatch)
    player:SetAttribute("MDF_LateJoin", joinedMatch and transfer == nil)
    createStats(player, transfer)
    playerState[player] = {OwnedClasses = ownedClasses}
    player:SetAttribute("ClasseAtual", selectedClass or ClassCatalog.StarterClass)
    setHunger(player, HUNGER_MAX)
    player.CharacterAdded:Connect(function(character) onCharacterAdded(player, character) end)

    task.spawn(function()
        while player.Parent do
            task.wait(HUNGER_INTERVAL)
            if player.Parent then
                setHunger(player, (player:GetAttribute("Fome") or HUNGER_MAX) - HUNGER_LOSS)
            end
        end
    end)
end)

Players.PlayerRemoving:Connect(function(player)
    playerState[player] = nil
end)

createFoodField()
print("Mistérios da Floresta: progressao e sobrevivencia inicial carregadas.")
