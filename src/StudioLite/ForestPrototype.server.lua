--[[
    MISTERIOS DA FLORESTA
    Prototipo 01: Clareira inicial

    Instalacao pretendida:
    - Criar um Script em ServerScriptService e colar este codigo.
    - Iniciar a experiencia para gerar a clareira de teste.

    O Studio Lite pode ter limitacoes para inserir Scripts. Se esta opcao
    nao estiver disponivel, use o arquivo docs/FLUXO-STUDIO-LITE.md.
    Este prototipo nao salva progresso entre sessoes.
]]

local Workspace = game:GetService("Workspace")

local ROOT_NAME = "MisteriosDaFloresta_Prototipo"

local previous = Workspace:FindFirstChild(ROOT_NAME)
if previous then
    previous:Destroy()
end

local root = Instance.new("Folder")
root.Name = ROOT_NAME
root.Parent = Workspace

local COLORS = {
    grass = Color3.fromRGB(83, 126, 69),
    path = Color3.fromRGB(151, 128, 91),
    bark = Color3.fromRGB(103, 70, 50),
    leaves = Color3.fromRGB(48, 105, 62),
    stone = Color3.fromRGB(112, 119, 113),
    gold = Color3.fromRGB(235, 190, 82),
}

local function makePart(name, size, position, color, material, shape)
    local part = Instance.new("Part")
    part.Name = name
    part.Size = size
    part.Position = position
    part.Anchored = true
    part.TopSurface = Enum.SurfaceType.Smooth
    part.BottomSurface = Enum.SurfaceType.Smooth
    part.Color = color
    part.Material = material or Enum.Material.SmoothPlastic
    if shape then
        part.Shape = shape
    end
    part.Parent = root
    return part
end

-- Chao principal da clareira.
makePart(
    "Chao_Clareira",
    Vector3.new(100, 2, 100),
    Vector3.new(0, -1, 0),
    COLORS.grass,
    Enum.Material.Grass
)

-- Caminho simples levando do ponto inicial ao local de descoberta.
for index = 1, 5 do
    local z = 34 - (index * 11)
    makePart(
        "Trilha_" .. index,
        Vector3.new(9, 0.18, 10),
        Vector3.new(0, 0.08, z),
        COLORS.path,
        Enum.Material.Ground
    )
end

-- Arvores estilizadas, distribuidas ao redor da clareira.
local treePositions = {
    Vector3.new(-35, 0, -30),
    Vector3.new(-39, 0, 0),
    Vector3.new(-34, 0, 31),
    Vector3.new(35, 0, -32),
    Vector3.new(39, 0, 2),
    Vector3.new(34, 0, 32),
    Vector3.new(-18, 0, -42),
    Vector3.new(19, 0, -43),
    Vector3.new(-20, 0, 43),
    Vector3.new(21, 0, 43),
}

for index, position in ipairs(treePositions) do
    makePart(
        "Tronco_" .. index,
        Vector3.new(3, 13, 3),
        position + Vector3.new(0, 6.5, 0),
        COLORS.bark,
        Enum.Material.Wood
    )

    local crown = makePart(
        "Copa_" .. index,
        Vector3.new(12, 12, 12),
        position + Vector3.new(0, 15, 0),
        COLORS.leaves,
        Enum.Material.Grass,
        Enum.PartType.Ball
    )
    crown.CanCollide = true
end

-- Pedras decorativas proximas a trilha.
for index = 1, 6 do
    local side = (index % 2 == 0) and 1 or -1
    local z = 24 - (index * 8)
    makePart(
        "Pedra_" .. index,
        Vector3.new(3, 2, 3),
        Vector3.new(side * 9, 1, z),
        COLORS.stone,
        Enum.Material.Slate,
        Enum.PartType.Ball
    )
end

-- Ponto de surgimento do jogador.
local spawn = Instance.new("SpawnLocation")
spawn.Name = "Inicio_Da_Aventura"
spawn.Size = Vector3.new(7, 1, 7)
spawn.Position = Vector3.new(0, 0.7, 39)
spawn.Anchored = true
spawn.Neutral = true
spawn.Duration = 0
spawn.Color = Color3.fromRGB(111, 157, 99)
spawn.Material = Enum.Material.Grass
spawn.Parent = root

-- Marco de descoberta: primeira interacao do prototipo.
local marker = makePart(
    "Marco_Da_Descoberta",
    Vector3.new(3, 4, 3),
    Vector3.new(0, 2, -31),
    COLORS.gold,
    Enum.Material.Neon,
    Enum.PartType.Ball
)
marker.CanCollide = false

local prompt = Instance.new("ProximityPrompt")
prompt.Name = "InvestigarMarco"
prompt.ActionText = "Investigar"
prompt.ObjectText = "Marca misteriosa"
prompt.HoldDuration = 0.5
prompt.MaxActivationDistance = 12
prompt.RequiresLineOfSight = false
prompt.Parent = marker

local investigated = {}

prompt.Triggered:Connect(function(player)
    if investigated[player.UserId] then
        return
    end

    investigated[player.UserId] = true
    prompt.ActionText = "Descoberto"

    local playerGui = player:FindFirstChildOfClass("PlayerGui")
    if not playerGui then
        return
    end

    local screen = Instance.new("ScreenGui")
    screen.Name = "AvisoDescoberta"
    screen.ResetOnSpawn = false
    screen.Parent = playerGui

    local message = Instance.new("TextLabel")
    message.Name = "Mensagem"
    message.Size = UDim2.new(0.82, 0, 0, 64)
    message.Position = UDim2.new(0.09, 0, 0.78, 0)
    message.BackgroundColor3 = Color3.fromRGB(31, 54, 38)
    message.BackgroundTransparency = 0.12
    message.TextColor3 = Color3.fromRGB(255, 245, 210)
    message.TextScaled = true
    message.Font = Enum.Font.GothamBold
    message.Text = "Voce encontrou um antigo sinal da floresta!"
    message.Parent = screen

    task.delay(4, function()
        if screen.Parent then
            screen:Destroy()
        end
    end)
end)

print("Mistérios da Floresta: Clareira inicial criada.")
