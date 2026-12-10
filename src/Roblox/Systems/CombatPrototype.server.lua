-- MISTERIOS DA FLORESTA
-- Combate de teste sem gore: dano validado no servidor, recompensas e carne.
-- Instale como Script em ServerScriptService.
-- Requer ClassCatalog.lua e MDF_Remotes criados pelo PlayerProgression.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local ServerStorage = game:GetService("ServerStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local ClassCatalog = require(ServerScriptService:WaitForChild("Modules"):WaitForChild("ClassCatalog"))
local remotes = ReplicatedStorage:WaitForChild("MDF_Remotes")
local attackRemote = remotes:FindFirstChild("AtacarCriatura") or Instance.new("RemoteEvent")
attackRemote.Name = "AtacarCriatura"
attackRemote.Parent = remotes

local awardEvent = ServerStorage:WaitForChild("MDF_AwardCurrency")
local lastAttack = {}
local CREATURE_FOLDER = "MDF_CriaturasDeTeste"
local MAX_MELEE_RANGE = 11

local function createCreature(name, position, maxHealth, reward)
    local model = Instance.new("Model")
    model.Name = name
    model:SetAttribute("MDF_Creature", true)
    model:SetAttribute("MDF_CoinReward", reward)
    model.Parent = Workspace:FindFirstChild(CREATURE_FOLDER)

    local root = Instance.new("Part")
    root.Name = "HumanoidRootPart"
    root.Size = Vector3.new(3, 4, 2)
    root.Position = position
    root.Anchored = true
    root.CanCollide = true
    root.Color = Color3.fromRGB(105, 125, 83)
    root.Parent = model
    model.PrimaryPart = root

    local head = Instance.new("Part")
    head.Name = "Head"
    head.Shape = Enum.PartType.Ball
    head.Size = Vector3.new(2, 2, 2)
    head.Position = position + Vector3.new(0, 3, 0)
    head.Anchored = true
    head.CanCollide = false
    head.Color = Color3.fromRGB(145, 165, 104)
    head.Parent = model

    local humanoid = Instance.new("Humanoid")
    humanoid.MaxHealth = maxHealth
    humanoid.Health = maxHealth
    humanoid.DisplayName = name
    humanoid.Parent = model

    humanoid.Died:Connect(function()
        local tag = humanoid:FindFirstChild("MDF_LastAttacker")
        local player = tag and Players:GetPlayerByUserId(tag.Value)
        if player then
            awardEvent:Fire(player, reward, 0)
            local cooked = tag:GetAttribute("Cozida") == true
            local drop = Instance.new("Part")
            drop.Name = cooked and "CarneCozida" or "CarneCrua"
            drop.Shape = Enum.PartType.Ball
            drop.Size = Vector3.new(1.5, 1, 1.5)
            drop.Position = position + Vector3.new(0, 1, 0)
            drop.Anchored = true
            drop.CanCollide = false
            drop.Color = cooked and Color3.fromRGB(145, 91, 52) or Color3.fromRGB(190, 110, 105)
            drop.Parent = Workspace
            local prompt = Instance.new("ProximityPrompt")
            prompt.ActionText = "Coletar"
            prompt.ObjectText = cooked and "Carne cozida" or "Carne crua"
            prompt.HoldDuration = 0.3
            prompt.Parent = drop
            local claimed = false
            prompt.Triggered:Connect(function(otherPlayer)
                if claimed then return end
                local stats = otherPlayer:FindFirstChild("leaderstats")
                local food = stats and stats:FindFirstChild("Alimentos")
                local classId = otherPlayer:GetAttribute("ClasseAtual") or "Explorador"
                local classData = ClassCatalog.Get(classId)
                local capacity = classData and classData.BackpackCapacity or 12
                if not food or food.Value >= capacity then return end
                claimed = true
                food.Value += 1
                drop:Destroy()
            end)
        end
        task.delay(12, function()
            if model.Parent then model:Destroy() end
            createCreature(name, position, maxHealth, reward)
        end)
    end)
end

local folder = Workspace:FindFirstChild(CREATURE_FOLDER)
if folder then folder:Destroy() end
folder = Instance.new("Folder")
folder.Name = CREATURE_FOLDER
folder.Parent = Workspace
createCreature("Lobo da Clareira", Vector3.new(0, 3, 18), 80, 35)
createCreature("Guardiao Musgoso", Vector3.new(18, 3, 18), 180, 80)

local function getEquippedClassWeapon(player, tool)
    if typeof(tool) ~= "Instance" or not tool:IsA("Tool") then return nil end
    if tool.Parent ~= player.Character or tool:GetAttribute("MDF_ClassWeapon") ~= true then return nil end
    local classId = tool:GetAttribute("MDF_ClassId")
    local classData = ClassCatalog.Get(classId)
    if not classData then return nil end
    return classData.Weapon
end

attackRemote.OnServerEvent:Connect(function(player, tool)
    local weapon = getEquippedClassWeapon(player, tool)
    if not weapon then return end
    local now = os.clock()
    local cooldown = weapon.FireRate or weapon.Cooldown or 1
    if now - (lastAttack[player] or 0) < cooldown then return end
    lastAttack[player] = now

    local character = player.Character
    local playerRoot = character and character:FindFirstChild("HumanoidRootPart")
    if not playerRoot then return end

    local targetModel, targetHumanoid, bestDistance
    for _, model in ipairs(folder:GetChildren()) do
        local humanoid = model:FindFirstChildOfClass("Humanoid")
        local root = model.PrimaryPart
        if humanoid and humanoid.Health > 0 and root then
            local distance = (root.Position - playerRoot.Position).Magnitude
            local range = weapon.Type == "Ranged" and (weapon.Range or 100) or MAX_MELEE_RANGE
            if distance <= range and (not bestDistance or distance < bestDistance) then
                targetModel, targetHumanoid, bestDistance = model, humanoid, distance
            end
        end
    end
    if not targetHumanoid then return end

    local tag = targetHumanoid:FindFirstChild("MDF_LastAttacker") or Instance.new("IntValue")
    tag.Name = "MDF_LastAttacker"
    tag.Value = player.UserId
    tag:SetAttribute("Cozida", weapon.CooksMeatOnDefeat == true)
    tag.Parent = targetHumanoid
    targetHumanoid:TakeDamage(weapon.Damage or 5)

    local heal = weapon.HealOnHit or 0
    local playerHumanoid = character:FindFirstChildOfClass("Humanoid")
    if heal > 0 and playerHumanoid and playerHumanoid.Health > 0 then
        playerHumanoid.Health = math.min(playerHumanoid.MaxHealth, playerHumanoid.Health + heal)
    end
end)

Players.PlayerRemoving:Connect(function(player)
    lastAttack[player] = nil
end)

print("Mistérios da Floresta: combate de teste carregado.")
