-- MISTERIOS DA FLORESTA
-- Encontros iniciais com um dragao jovem e um adulto.
-- Instale como Script em ServerScriptService.
-- CreatureCatalog.lua deve ficar em ServerScriptService/Modules.
-- Este prototipo registra vinculos apenas durante a sessao.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ServerScriptService = game:GetService("ServerScriptService")

local CreatureCatalog = require(ServerScriptService:WaitForChild("Modules"):WaitForChild("CreatureCatalog"))
local ROOT_NAME = "MDF_EncontrosDeDragoes"
local trustByPlayer = {}
local lastInteraction = {}
local INTERACTION_COOLDOWN = 8

local previous = Workspace:FindFirstChild(ROOT_NAME)
if previous then previous:Destroy() end

local root = Instance.new("Folder")
root.Name = ROOT_NAME
root.Parent = Workspace

local function makePart(model, name, size, offset, color, shape)
    local part = Instance.new("Part")
    part.Name = name
    part.Size = size
    part.Shape = shape or Enum.PartType.Block
    part.Color = color
    part.Material = Enum.Material.SmoothPlastic
    part.Anchored = true
    part.CanCollide = false
    part.CFrame = model.PrimaryPart.CFrame * CFrame.new(offset)
    part.Parent = model
    return part
end

local function createDragon(dragonId, position)
    local data = CreatureCatalog.Get(dragonId)
    if not data then return end

    local model = Instance.new("Model")
    model.Name = dragonId
    model:SetAttribute("MDF_DragonId", dragonId)
    model:SetAttribute("MDF_Rarity", data.Rarity)
    model:SetAttribute("MDF_Stage", data.Stage)
    model.Parent = root

    local body = Instance.new("Part")
    body.Name = "Corpo"
    body.Shape = Enum.PartType.Ball
    body.Size = data.Stage == "Jovem" and Vector3.new(4, 3, 5) or Vector3.new(7, 5, 9)
    body.Position = position
    body.Color = data.Color
    body.Material = Enum.Material.SmoothPlastic
    body.Anchored = true
    body.CanCollide = false
    body.Parent = model
    model.PrimaryPart = body

    makePart(model, "Cabeca", Vector3.new(2.5, 2.2, 2.5), Vector3.new(0, 0.5, -2.5), data.Color, Enum.PartType.Ball)
    makePart(model, "AsaEsquerda", Vector3.new(0.5, 0.25, 4), Vector3.new(-2.4, 0.4, 0), data.Color)
    makePart(model, "AsaDireita", Vector3.new(0.5, 0.25, 4), Vector3.new(2.4, 0.4, 0), data.Color)

    local prompt = Instance.new("ProximityPrompt")
    prompt.Name = "CriarConfianca"
    prompt.ActionText = data.Stage == "Jovem" and "Aproximar com cuidado" or "Ganhar confianca"
    prompt.ObjectText = data.DisplayName .. " - " .. data.Rarity
    prompt.HoldDuration = 0.8
    prompt.MaxActivationDistance = 10
    prompt.RequiresLineOfSight = false
    prompt.Parent = body

    trustByPlayer[dragonId] = trustByPlayer[dragonId] or {}
    prompt.Triggered:Connect(function(player)
        local collection = player:FindFirstChild("ColecaoDeDragoes")
        if not collection then
            collection = Instance.new("Folder")
            collection.Name = "ColecaoDeDragoes"
            collection.Parent = player
        end

        if collection:FindFirstChild(dragonId) then
            prompt.ActionText = "Confianca conquistada"
            return
        end

        local now = os.clock()
        lastInteraction[player] = lastInteraction[player] or {}
        local last = lastInteraction[player][dragonId] or 0
        if now - last < INTERACTION_COOLDOWN then return end
        lastInteraction[player][dragonId] = now

        local currentTrust = (trustByPlayer[dragonId][player.UserId] or 0) + 1
        trustByPlayer[dragonId][player.UserId] = currentTrust
        local remaining = math.max(0, data.TrustRequired - currentTrust)

        if remaining > 0 then
            prompt.ActionText = "Conquistar confianca (" .. remaining .. " interacoes)"
            return
        end

        local record = Instance.new("StringValue")
        record.Name = dragonId
        record.Value = data.Stage
        record:SetAttribute("Nome", data.DisplayName)
        record:SetAttribute("Raridade", data.Rarity)
        record.Parent = collection
        prompt.ActionText = "Vinculo criado"
    end)
end

createDragon("DracoDaNevoa", Vector3.new(-7, 3, -24))
createDragon("DragaoMusgoso", Vector3.new(10, 4, -27))

Players.PlayerRemoving:Connect(function(player)
    trustByPlayer.DracoDaNevoa[player.UserId] = nil
    trustByPlayer.DragaoMusgoso[player.UserId] = nil
    lastInteraction[player] = nil
end)

print("Mistérios da Floresta: encontros de dragoes de teste carregados.")
