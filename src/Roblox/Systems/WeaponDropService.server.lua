-- MISTERIOS DA FLORESTA
-- Servico de soltar e recolher armas de classe.
-- Instale como Script em ServerScriptService.
-- A interface do jogador deve chamar MDF_Remotes.SoltarArma:FireServer(tool).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")

local REMOTES_NAME = "MDF_Remotes"
local remotes = ReplicatedStorage:FindFirstChild(REMOTES_NAME)
if not remotes then
    remotes = Instance.new("Folder")
    remotes.Name = REMOTES_NAME
    remotes.Parent = ReplicatedStorage
end

local dropRemote = remotes:FindFirstChild("SoltarArma")
if not dropRemote then
    dropRemote = Instance.new("RemoteEvent")
    dropRemote.Name = "SoltarArma"
    dropRemote.Parent = remotes
end

local function isPlayersTool(player, tool)
    if typeof(tool) ~= "Instance" or not tool:IsA("Tool") then
        return false
    end
    if tool:GetAttribute("MDF_ClassWeapon") ~= true then
        return false
    end
    local backpack = player:FindFirstChildOfClass("Backpack")
    return tool.Parent == backpack or tool.Parent == player.Character
end

dropRemote.OnServerEvent:Connect(function(player, tool)
    if not isPlayersTool(player, tool) then
        return
    end

    local handle = tool:FindFirstChild("Handle")
    local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if not handle or not handle:IsA("BasePart") or not root then
        return
    end

    -- Move o mesmo Tool; nao cria copia, evitando duplicacao por pedido repetido.
    handle.CFrame = root.CFrame * CFrame.new(0, 0, -4)
    handle.Anchored = true
    tool:SetAttribute("MDF_Dropped", true)
    tool.Parent = Workspace

    local prompt = Instance.new("ProximityPrompt")
    prompt.Name = "RecolherArma"
    prompt.ActionText = "Pegar"
    prompt.ObjectText = tool.Name
    prompt.HoldDuration = 0.35
    prompt.MaxActivationDistance = 10
    prompt.RequiresLineOfSight = false
    prompt.Parent = handle

    local claimed = false
    prompt.Triggered:Connect(function(otherPlayer)
        if claimed or tool.Parent ~= Workspace then
            return
        end
        local backpack = otherPlayer:FindFirstChildOfClass("Backpack")
        if not backpack then
            return
        end
        claimed = true
        prompt.Enabled = false
        prompt:Destroy()
        tool:SetAttribute("MDF_Dropped", false)
        handle.Anchored = false
        tool.Parent = backpack
    end)
end)

Players.PlayerRemoving:Connect(function(player)
    -- Armas ja soltas continuam no mundo e podem ser recolhidas por outros jogadores.
end)

print("Mistérios da Floresta: soltura e recolha de armas carregada.")
