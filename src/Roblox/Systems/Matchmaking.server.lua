-- MISTERIOS DA FLORESTA
-- Salas com código e encaminhamento para servidor reservado.
-- Instale como Script em ServerScriptService/Matchmaking.
-- Configure Max Players = 12 nas configurações do Place.
-- O código público nunca contém o ReservedServerAccessCode.
-- O código só é publicado quando o anfitrião inicia a partida.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MemoryStoreService = game:GetService("MemoryStoreService")
local TeleportService = game:GetService("TeleportService")
local ServerStorage = game:GetService("ServerStorage")

local MAX_PARTY_SIZE = 12
local CODE_LENGTH = 6
local CODE_TTL_SECONDS = 4 * 60 * 60
local CODE_ALPHABET = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
local CODE_MAP = MemoryStoreService:GetHashMap("MDF_MatchCodes_v1")

local remotes = ReplicatedStorage:WaitForChild("MDF_Remotes")
local function getRemote(name)
    local remote = remotes:FindFirstChild(name)
    if not remote then
        remote = Instance.new("RemoteFunction")
        remote.Name = name
        remote.Parent = remotes
    end
    return remote
end

local createRoom = getRemote("MDF_CriarSala")
local startMatch = getRemote("MDF_IniciarPartida")
local joinByCode = getRemote("MDF_EntrarPorCodigo")
local getRoomState = getRemote("MDF_ConsultarSala")

local room = {HostUserId = nil, Code = nil, Started = false, Starting = false}

local function makeCode()
    local result = {}
    for index = 1, CODE_LENGTH do
        local position = math.random(1, #CODE_ALPHABET)
        result[index] = string.sub(CODE_ALPHABET, position, position)
    end
    return table.concat(result)
end

local function createUniqueCode()
    for _ = 1, 12 do
        local code = makeCode()
        local ok, existing = pcall(function() return CODE_MAP:GetAsync(code) end)
        if ok and existing == nil then return code end
    end
    return nil
end

local function isLobbyServer()
    return game.PrivateServerId == ""
end

createRoom.OnServerInvoke = function(player)
    if not isLobbyServer() then return false, "As salas devem ser criadas no lobby." end
    if room.Started or room.Starting then return false, "Esta sala já iniciou." end
    if room.HostUserId and room.HostUserId ~= player.UserId then
        return false, "Esta sala já tem anfitrião."
    end
    if #Players:GetPlayers() > MAX_PARTY_SIZE then
        return false, "A sala excedeu a capacidade configurada."
    end
    if not room.Code then
        room.Code = createUniqueCode()
        if not room.Code then return false, "Não foi possível gerar um código." end
        room.HostUserId = player.UserId
    end
    return true, {
        Code = room.Code,
        HostUserId = room.HostUserId,
        PlayerCount = #Players:GetPlayers(),
        MaxPlayers = MAX_PARTY_SIZE,
        Status = "Lobby",
    }
end

getRoomState.OnServerInvoke = function()
    return {
        HostUserId = room.HostUserId,
        Code = room.Code,
        PlayerCount = #Players:GetPlayers(),
        MaxPlayers = MAX_PARTY_SIZE,
        Status = room.Started and "Em andamento"
            or room.Starting and "Preparando" or "Lobby",
    }
end

startMatch.OnServerInvoke = function(player)
    if not isLobbyServer() then return false, "A partida já está em um servidor de jogo." end
    if not room.Code or room.HostUserId ~= player.UserId then
        return false, "Somente o anfitrião pode iniciar a partida."
    end
    if room.Started or room.Starting then return false, "A partida já foi iniciada." end

    local participants = Players:GetPlayers()
    if #participants < 1 or #participants > MAX_PARTY_SIZE then
        return false, "Quantidade de jogadores inválida."
    end

    local dataProvider = ServerStorage:WaitForChild("MDF_GetMatchPlayerData", 15)
    if not dataProvider or not dataProvider:IsA("BindableFunction") then
        return false, "O sistema de progressão ainda não está pronto."
    end
    local playersSnapshot = {}
    for _, participant in ipairs(participants) do
        local snapshotOk, snapshot = pcall(function()
            return dataProvider:Invoke(participant)
        end)
        if not snapshotOk or typeof(snapshot) ~= "table" then
            return false, "Não foi possível preparar os dados de todos os jogadores."
        end
        playersSnapshot[tostring(participant.UserId)] = snapshot
    end

    room.Starting = true
    local reserveOk, accessCode = pcall(function()
        return TeleportService:ReserveServerAsync(game.PlaceId)
    end)
    if not reserveOk or typeof(accessCode) ~= "string" then
        room.Starting = false
        return false, "Não foi possível reservar o servidor. Tente novamente."
    end

    local stored, storeError = pcall(function()
        CODE_MAP:SetAsync(room.Code, {
            AccessCode = accessCode,
            PlaceId = game.PlaceId,
            HostUserId = room.HostUserId,
            CreatedAt = os.time(),
        }, CODE_TTL_SECONDS)
    end)
    if not stored then
        room.Starting = false
        warn("MDF: falha ao registrar código: " .. tostring(storeError))
        return false, "Não foi possível publicar o código da sala."
    end

    local options = Instance.new("TeleportOptions")
    options.ReservedServerAccessCode = accessCode
    options:SetTeleportData({
        MDFMatchCode = room.Code,
        MDFMatchStarted = true,
        MDFHostUserId = room.HostUserId,
        MDF_Players = playersSnapshot,
    })

    local teleportOk, teleportError = pcall(function()
        TeleportService:TeleportAsync(game.PlaceId, participants, options)
    end)
    if not teleportOk then
        pcall(function() CODE_MAP:RemoveAsync(room.Code) end)
        room.Starting = false
        warn("MDF: falha ao encaminhar grupo: " .. tostring(teleportError))
        return false, "O Roblox não conseguiu iniciar o teleporte."
    end

    room.Started = true
    room.Starting = false
    return true, "Partida iniciada. Código: " .. room.Code
end

joinByCode.OnServerInvoke = function(player, rawCode)
    if typeof(rawCode) ~= "string" then return false, "Digite um código válido." end
    local code = string.upper(string.gsub(rawCode, "%s+", ""))
    if #code ~= CODE_LENGTH or string.find(code, "[^A-Z2-9]") then
        return false, "Código inválido."
    end

    local ok, record = pcall(function() return CODE_MAP:GetAsync(code) end)
    if not ok then
        warn("MDF: falha ao consultar código: " .. tostring(record))
        return false, "Não foi possível consultar o código agora."
    end
    if typeof(record) ~= "table" or typeof(record.AccessCode) ~= "string"
        or typeof(record.PlaceId) ~= "number" then
        return false, "Sala não encontrada ou código expirado."
    end

    local options = Instance.new("TeleportOptions")
    options.ReservedServerAccessCode = record.AccessCode
    options:SetTeleportData({
        MDFMatchCode = code,
        MDFMatchStarted = true,
        MDFLateJoin = true,
    })

    local teleportOk, teleportError = pcall(function()
        TeleportService:TeleportAsync(record.PlaceId, {player}, options)
    end)
    if not teleportOk then
        warn("MDF: falha no teleporte por código: " .. tostring(teleportError))
        return false, "Não foi possível entrar. A partida pode estar cheia ou indisponível."
    end
    return true, "Solicitação de entrada enviada."
end

Players.PlayerRemoving:Connect(function(player)
    if room.HostUserId == player.UserId and not room.Started then
        local nextHost = nil
        for _, candidate in ipairs(Players:GetPlayers()) do
            if candidate ~= player then
                nextHost = candidate
                break
            end
        end
        room.HostUserId = nextHost and nextHost.UserId or nil
        if not room.HostUserId then room.Code = nil end
    end
end)

Players.PlayerAdded:Connect(function(player)
    local joinData
    pcall(function() joinData = player:GetJoinData() end)
    local teleportData = joinData and joinData.TeleportData
    if typeof(teleportData) == "table" and teleportData.MDFMatchStarted == true then
        player:SetAttribute("MDF_InMatch", true)
        player:SetAttribute("MDF_MatchCode", tostring(teleportData.MDFMatchCode or ""))
        player:SetAttribute("MDF_LateJoin", teleportData.MDFLateJoin == true)
    else
        player:SetAttribute("MDF_InMatch", false)
        player:SetAttribute("MDF_LateJoin", false)
    end
end)

print("MDF: serviço inicial de salas e códigos carregado.")
