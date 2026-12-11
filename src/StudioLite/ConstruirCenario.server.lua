-- MISTERIOS DA FLORESTA
-- Cenario completo: acampamento, fogueira evolutiva, bancada,
-- floresta, lago, montanhas com terreno esculpido e caverna.
-- Instalar como Script em Workspace/Mapas/ConstruirCenario.

local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local Terrain = Workspace.Terrain

-- Oculta a placa padrao para nao cobrir o terreno natural.
for _, plateName in ipairs({"Baseplate", "Placa de Base"}) do
    local plate = Workspace:FindFirstChild(plateName)
    if plate and plate:IsA("BasePart") then
        plate.Transparency = 1
        plate.CanCollide = false
    end
end

local ROOT_NAME = "MDF_Mapa"
local old = Workspace:FindFirstChild(ROOT_NAME)
if old then old:Destroy() end

local root = Instance.new("Folder")
root.Name = ROOT_NAME
root.Parent = Workspace

local function part(parent, name, size, cf, color, material, shape)
    local p = Instance.new("Part")
    p.Name = name
    p.Size = size
    p.CFrame = cf
    p.Anchored = true
    p.TopSurface = Enum.SurfaceType.Smooth
    p.BottomSurface = Enum.SurfaceType.Smooth
    p.Color = color
    p.Material = material or Enum.Material.Wood
    if shape then p.Shape = shape end
    p.Parent = parent or root
    return p
end

local function ball(parent, name, size, pos, color, material)
    return part(parent, name, size, CFrame.new(pos), color, material, Enum.PartType.Ball)
end

local function folder(name, parent)
    local f = Instance.new("Folder")
    f.Name = name
    f.Parent = parent or root
    return f
end

-- Iluminacao e atmosfera.
Lighting.ClockTime = 16.2
Lighting.Brightness = 2
Lighting.Ambient = Color3.fromRGB(100, 112, 99)
Lighting.OutdoorAmbient = Color3.fromRGB(132, 145, 126)
Lighting.FogColor = Color3.fromRGB(151, 169, 150)
Lighting.FogStart = 230
Lighting.FogEnd = 590

local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
if not atmosphere then
    atmosphere = Instance.new("Atmosphere")
    atmosphere.Parent = Lighting
end
atmosphere.Density = 0.25
atmosphere.Offset = 0.1
atmosphere.Color = Color3.fromRGB(195, 208, 188)
atmosphere.Decay = Color3.fromRGB(88, 109, 91)
atmosphere.Haze = 2

-- Area reservada para o mapa. Limpa somente o volume deste cenario.
Terrain:FillBlock(CFrame.new(0, -7, 0), Vector3.new(680, 18, 680), Enum.Material.Air)
Terrain:FillBlock(CFrame.new(0, -7, 0), Vector3.new(680, 18, 680), Enum.Material.Grass)

-- Colinas de contorno para esconder a borda do terreno.
for i = 1, 24 do
    local a = math.rad(i * 15)
    local r = 300 + (i % 3) * 8
    local x, z = math.cos(a) * r, math.sin(a) * r
    Terrain:FillBall(Vector3.new(x, 8, z), 48, Enum.Material.Grass)
    Terrain:FillBall(Vector3.new(x, 17, z), 32, Enum.Material.LeafyGrass)
end

-- Trilha radial.
local paths = folder("Trilhas")
local function path(name, x, z, length, width, yaw)
    local p = part(paths, name, Vector3.new(width, 0.18, length),
        CFrame.new(x, 0.08, z) * CFrame.Angles(0, math.rad(yaw or 0), 0),
        Color3.fromRGB(119, 91, 59), Enum.Material.Ground)
    p.CanCollide = true
end
path("Trilha Norte", 0, -72, 135, 10, 0)
path("Trilha Sul", 0, 72, 135, 10, 0)
path("Trilha Leste", 72, 0, 135, 10, 90)
path("Trilha Oeste", -72, 0, 135, 10, 90)
path("Trilha Lago", 100, -92, 120, 8, 42)
path("Trilha Montanhas", -100, -92, 120, 8, -42)

-- Acampamento.
local camp = folder("AcampamentoCentral")
local stone = Color3.fromRGB(83, 84, 77)
for i = 1, 12 do
    local a = math.rad(i * 30)
    ball(camp, "Pedra da Fogueira", Vector3.new(2.3, 1.4, 2.3),
        Vector3.new(math.cos(a) * 5, 0.8, math.sin(a) * 5), stone, Enum.Material.Slate)
end

-- Lenha cruzada no centro.
part(camp, "Lenha A", Vector3.new(8, 1.1, 1.1),
    CFrame.new(0, 1.1, 0) * CFrame.Angles(0, 0, math.rad(90)),
    Color3.fromRGB(83, 49, 29), Enum.Material.Wood)
part(camp, "Lenha B", Vector3.new(8, 1.1, 1.1),
    CFrame.new(0, 1.5, 0) * CFrame.Angles(0, 0, math.rad(90)) * CFrame.Angles(math.rad(90), 0, 0),
    Color3.fromRGB(105, 65, 37), Enum.Material.Wood)

local fireAnchor = part(camp, "Ponto da Fogueira", Vector3.new(1, 1, 1),
    CFrame.new(0, 2.3, 0), Color3.new(1, 1, 1), Enum.Material.SmoothPlastic)
fireAnchor.Transparency = 1
fireAnchor.CanCollide = false
local fire = Instance.new("Fire")
fire.Name = "Chama"
fire.Enabled = false
fire.Size = 5
fire.Heat = 5
fire.Parent = fireAnchor
local fireLight = Instance.new("PointLight")
fireLight.Name = "LuzDaFogueira"
fireLight.Enabled = false
fireLight.Color = Color3.fromRGB(255, 143, 65)
fireLight.Brightness = 0
fireLight.Range = 0
fireLight.Parent = fireAnchor

local smoke = Instance.new("Smoke")
smoke.Name = "Fumaca"
smoke.Enabled = true
smoke.Color = Color3.fromRGB(75, 75, 75)
smoke.Opacity = 0.18
smoke.RiseVelocity = 3
smoke.Size = 4
smoke.Parent = fireAnchor

local firePrompt = Instance.new("ProximityPrompt")
firePrompt.Name = "InteragirFogueira"
firePrompt.ActionText = "Acender"
firePrompt.ObjectText = "Fogueira - apagada"
firePrompt.HoldDuration = 0.5
firePrompt.MaxActivationDistance = 12
firePrompt.RequiresLineOfSight = false
firePrompt.Parent = fireAnchor

local fireLevel = 0
local fireSizes = {5, 7, 9, 11, 13}
local fireHeats = {5, 7, 9, 11, 13}
local lightBrightness = {1, 1.7, 2.4, 3.1, 4}
local lightRanges = {18, 24, 30, 36, 44}

local function updateFire()
    fire.Enabled = fireLevel > 0
    fireLight.Enabled = fireLevel > 0
    smoke.Enabled = fireLevel == 0
    fireAnchor:SetAttribute("NivelFogueira", fireLevel)
    if fireLevel > 0 then
        fire.Size = fireSizes[fireLevel]
        fire.Heat = fireHeats[fireLevel]
        fireLight.Brightness = lightBrightness[fireLevel]
        fireLight.Range = lightRanges[fireLevel]
        firePrompt.ActionText = fireLevel < 5 and "Melhorar" or "Nivel maximo"
        firePrompt.ObjectText = "Fogueira - nivel " .. fireLevel .. "/5"
    else
        firePrompt.ActionText = "Acender"
        firePrompt.ObjectText = "Fogueira - apagada"
    end
end

firePrompt.Triggered:Connect(function(player)
    if fireLevel < 5 then
        fireLevel += 1
        updateFire()
    end
end)
updateFire()

-- Bancada de construcoes.
local bench = folder("BancadaDeConstrucoes")
part(bench, "Tampo da Bancada", Vector3.new(12, 1, 5),
    CFrame.new(0, 4, 25), Color3.fromRGB(111, 75, 43), Enum.Material.WoodPlanks)
for _, x in ipairs({-5, 5}) do
    for _, z in ipairs({23, 27}) do
        part(bench, "Perna da Bancada", Vector3.new(0.9, 4, 0.9),
            CFrame.new(x, 2, z), Color3.fromRGB(68, 45, 29), Enum.Material.Wood)
    end
end
part(bench, "Prateleira", Vector3.new(10, 0.5, 2),
    CFrame.new(0, 1.5, 25), Color3.fromRGB(83, 54, 33), Enum.Material.Wood)
local benchPromptPart = part(bench, "Ponto de Interacao", Vector3.new(2, 2, 2),
    CFrame.new(0, 5, 22), Color3.new(1, 1, 1), Enum.Material.SmoothPlastic)
benchPromptPart.Transparency = 1
benchPromptPart.CanCollide = false
local benchPrompt = Instance.new("ProximityPrompt")
benchPrompt.ActionText = "Consultar"
benchPrompt.ObjectText = "Bancada de construcoes"
benchPrompt.HoldDuration = 0.4
benchPrompt.MaxActivationDistance = 10
benchPrompt.RequiresLineOfSight = false
benchPrompt.Parent = benchPromptPart
benchPrompt.Triggered:Connect(function(player)
    player:SetAttribute("MDF_BancadaVisitada", true)
end)

-- Bancos orientados para o centro da fogueira.
local function makeBench(name, x, z)
    local origin = Vector3.new(x, 0, z)
    local cf = CFrame.lookAt(origin, Vector3.new(0, 0, 0))
    part(camp, name .. " Assento", Vector3.new(9, 1, 3),
        cf * CFrame.new(0, 2, 0), Color3.fromRGB(111, 72, 42), Enum.Material.WoodPlanks)
    part(camp, name .. " Encosto", Vector3.new(9, 3, 0.8),
        cf * CFrame.new(0, 4, 1.25), Color3.fromRGB(82, 51, 31), Enum.Material.Wood)
    for _, side in ipairs({-3.5, 3.5}) do
        part(camp, name .. " Pe", Vector3.new(0.8, 2, 0.8),
            cf * CFrame.new(side, 1, 0), Color3.fromRGB(68, 43, 27), Enum.Material.Wood)
    end
end
makeBench("Banco Norte", 0, -18)
makeBench("Banco Sul", 0, 18)
makeBench("Banco Leste", 18, 0)
makeBench("Banco Oeste", -18, 0)

-- Cabana com paredes e telhado inclinado.
local function cabin(name, x, z, yaw)
    local f = folder(name)
    local base = CFrame.new(x, 0, z) * CFrame.Angles(0, math.rad(yaw or 0), 0)
    local function piece(n, size, offset, color, material, rot)
        return part(f, n, size, base * CFrame.new(offset) * (rot or CFrame.new()),
            color, material or Enum.Material.Wood)
    end
    local wood = Color3.fromRGB(99, 62, 37)
    local roof = Color3.fromRGB(54, 43, 35)
    piece("Piso", Vector3.new(18, 1, 20), Vector3.new(0, 0.5, 0), Color3.fromRGB(103, 78, 52), Enum.Material.WoodPlanks)
    piece("Parede Esquerda", Vector3.new(1, 9, 20), Vector3.new(-8.5, 5, 0), wood)
    piece("Parede Direita", Vector3.new(1, 9, 20), Vector3.new(8.5, 5, 0), wood)
    piece("Parede Fundo", Vector3.new(18, 9, 1), Vector3.new(0, 5, 9.5), wood)
    piece("Frente Esquerda", Vector3.new(5, 9, 1), Vector3.new(-6.5, 5, -9.5), wood)
    piece("Frente Direita", Vector3.new(5, 9, 1), Vector3.new(6.5, 5, -9.5), wood)
    piece("Porta", Vector3.new(4, 7, 0.5), Vector3.new(0, 3.5, -10), Color3.fromRGB(54, 34, 23))
    piece("Telhado Esquerdo", Vector3.new(11, 1, 23), Vector3.new(-4.3, 11, 0), roof, Enum.Material.WoodPlanks, CFrame.Angles(0, 0, math.rad(-35)))
    piece("Telhado Direito", Vector3.new(11, 1, 23), Vector3.new(4.3, 11, 0), roof, Enum.Material.WoodPlanks, CFrame.Angles(0, 0, math.rad(35)))
    piece("Cumeeira", Vector3.new(1, 1, 24), Vector3.new(0, 14, 0), Color3.fromRGB(74, 46, 28))
    piece("Chamine", Vector3.new(2, 5, 2), Vector3.new(5, 14, 4), Color3.fromRGB(76, 73, 67), Enum.Material.Rock)
    for _, side in ipairs({-1, 1}) do
        local w = piece("Janela", Vector3.new(0.35, 3, 4), Vector3.new(side * 8.8, 5, 2), Color3.fromRGB(255, 205, 125), Enum.Material.Glass)
        w.Transparency = 0.25
    end
end
cabin("Cabana do Acampamento", -45, -34, 0)
cabin("Cabana Abandonada", 48, 38, 180)

-- Arvores: troncos verticais e copas em camadas irregulares.
local trees = folder("Floresta")
local function tree(x, z, h, radius)
    local f = folder("Arvore", trees)
    part(f, "Tronco", Vector3.new(radius, h, radius),
        CFrame.new(x, h / 2, z), Color3.fromRGB(82, 52, 31), Enum.Material.Wood)
    local green = {
        Color3.fromRGB(34, 76, 39),
        Color3.fromRGB(42, 91, 45),
        Color3.fromRGB(51, 101, 49)
    }
    ball(f, "Copa inferior", Vector3.new(h * 0.58, h * 0.42, h * 0.58),
        Vector3.new(x, h * 0.82, z), green[1], Enum.Material.LeafyGrass)
    ball(f, "Copa lateral A", Vector3.new(h * 0.42, h * 0.36, h * 0.42),
        Vector3.new(x - h * 0.16, h * 0.94, z + h * 0.1), green[2], Enum.Material.LeafyGrass)
    ball(f, "Copa lateral B", Vector3.new(h * 0.40, h * 0.35, h * 0.40),
        Vector3.new(x + h * 0.17, h * 0.98, z - h * 0.12), green[3], Enum.Material.LeafyGrass)
    ball(f, "Copa superior", Vector3.new(h * 0.34, h * 0.36, h * 0.34),
        Vector3.new(x, h * 1.12, z), green[2], Enum.Material.LeafyGrass)
end

for i = 1, 28 do
    local a = math.rad(i * (360 / 28))
    local r = 100 + (i % 4) * 11
    tree(math.cos(a) * r, math.sin(a) * r, 25 + (i % 4) * 3, 3.2)
end
for i = 1, 52 do
    local a = math.rad(i * (360 / 52))
    local r = 190 + (i % 5) * 14
    tree(math.cos(a) * r, math.sin(a) * r, 28 + (i % 5) * 2, 3.8)
end

-- Pedras e arbustos decorativos.
for i = 1, 48 do
    local a = math.rad(i * 47)
    local r = 55 + (i % 8) * 17
    ball(root, "Rocha", Vector3.new(3 + (i % 3), 2, 3 + (i % 4)),
        Vector3.new(math.cos(a) * r, 1, math.sin(a) * r),
        Color3.fromRGB(91, 94, 85), Enum.Material.Rock)
end
for i = 1, 36 do
    local a = math.rad(i * 53)
    local r = 70 + (i % 7) * 20
    ball(root, "Arbusto", Vector3.new(5, 3, 5),
        Vector3.new(math.cos(a) * r, 1.5, math.sin(a) * r),
        Color3.fromRGB(39, 83, 42), Enum.Material.LeafyGrass)
end

-- Lago feito com Terrain Water para evitar a aparencia de esfera de vidro.
local lakeX, lakeZ = 170, -155
Terrain:FillBall(Vector3.new(lakeX, -2, lakeZ), 50, Enum.Material.Air)
-- Fatias de agua sobrepostas criam um contorno oval e uma superficie nivelada.
for offset = -36, 36, 6 do
    local factor = math.sqrt(math.max(0, 1 - (offset / 42) ^ 2))
    local width = math.max(8, 94 * factor)
    Terrain:FillBlock(
        CFrame.new(lakeX, -2, lakeZ + offset),
        Vector3.new(width, 4, 8),
        Enum.Material.Water
    )
end
for i = 1, 16 do
    local a = math.rad(i * 22.5)
    local r = 47 + (i % 3) * 4
    Terrain:FillBall(Vector3.new(lakeX + math.cos(a) * r, 0, lakeZ + math.sin(a) * r), 12, Enum.Material.Rock)
end

-- Cadeia de montanhas esculpida em terreno, com cristas e encostas.
local mountains = folder("MontanhasECaverna")
local function mountain(x, z, sx, sy, sz, seed)
    Terrain:FillBall(Vector3.new(x, sy * 0.28, z), sx, Enum.Material.Rock)
    Terrain:FillWedge(CFrame.new(x - sx * 0.25, sy * 0.34, z - sz * 0.18) * CFrame.Angles(0, math.rad(seed), 0),
        Vector3.new(sx * 1.1, sy * 1.25, sz * 0.8), Enum.Material.Rock)
    Terrain:FillWedge(CFrame.new(x + sx * 0.22, sy * 0.27, z + sz * 0.2) * CFrame.Angles(0, math.rad(-seed), 0),
        Vector3.new(sx * 0.9, sy * 1.05, sz * 0.9), Enum.Material.Rock)
    Terrain:FillBall(Vector3.new(x - sx * 0.12, sy * 0.72, z), sx * 0.48, Enum.Material.Rock)
end
mountain(-175, -165, 62, 105, 78, 18)
mountain(-245, -110, 55, 125, 70, 31)
mountain(-215, -235, 66, 92, 82, 12)
mountain(-115, -215, 42, 72, 65, 24)

-- Abertura escavada na montanha.
Terrain:FillBall(Vector3.new(-175, 9, -91), 15, Enum.Material.Air)
Terrain:FillBall(Vector3.new(-175, 8, -78), 12, Enum.Material.Air)
Terrain:FillBall(Vector3.new(-175, 7, -64), 10, Enum.Material.Air)
local caveGlow = part(mountains, "Luz interna da caverna", Vector3.new(1, 1, 1),
    CFrame.new(-175, 7, -70), Color3.new(1, 1, 1), Enum.Material.SmoothPlastic)
caveGlow.Transparency = 1
caveGlow.CanCollide = false
local caveLight = Instance.new("PointLight")
caveLight.Color = Color3.fromRGB(95, 142, 166)
caveLight.Brightness = 0.8
caveLight.Range = 18
caveLight.Parent = caveGlow

-- Habitats marcados para futura implementacao das criaturas.
local habitats = folder("HabitatsDosDragoes")
for _, item in ipairs({
    {"Habitat do Dragao da Floresta", 210, 145, Color3.fromRGB(48, 94, 48)},
    {"Habitat do Dragao das Montanhas", -260, -250, Color3.fromRGB(99, 78, 66)},
    {"Habitat do Dragao do Lago", 245, -190, Color3.fromRGB(49, 100, 119)}
}) do
    ball(habitats, item[1], Vector3.new(12, 7, 12),
        Vector3.new(item[2], 3.5, item[3]), item[4], Enum.Material.Rock)
end

-- Spawn perto do acampamento, sem criar outro se ja houver.
local spawn = Workspace:FindFirstChildOfClass("SpawnLocation")
if not spawn then
    spawn = Instance.new("SpawnLocation")
    spawn.Name = "MDF_Inicio"
    spawn.Parent = root
end
spawn.Anchored = true
spawn.Neutral = true
spawn.Size = Vector3.new(6, 1, 6)
spawn.Position = Vector3.new(0, 1, 39)
spawn.Transparency = 1
spawn.CanCollide = true

-- Servico de corrida: o servidor controla a velocidade real.
local remotes = ReplicatedStorage:FindFirstChild("MDF_Remotes")
if not remotes then
    remotes = Instance.new("Folder")
    remotes.Name = "MDF_Remotes"
    remotes.Parent = ReplicatedStorage
end
local sprintRemote = remotes:FindFirstChild("MDF_Correr")
if not sprintRemote then
    sprintRemote = Instance.new("RemoteEvent")
    sprintRemote.Name = "MDF_Correr"
    sprintRemote.Parent = remotes
end

local WALK_SPEED = 16
local RUN_SPEED = 24
local function setCharacterSpeed(player, running)
    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not humanoid then return end
    humanoid.WalkSpeed = running and RUN_SPEED or WALK_SPEED
    player:SetAttribute("MDF_Correndo", running)
end

sprintRemote.OnServerEvent:Connect(function(player, running)
    if typeof(running) ~= "boolean" then return end
    setCharacterSpeed(player, running)
end)

local function setupPlayer(player)
    player:SetAttribute("MDF_Correndo", false)
    player.CharacterAdded:Connect(function()
        task.wait(0.25)
        setCharacterSpeed(player, false)
    end)
end
Players.PlayerAdded:Connect(setupPlayer)
for _, player in ipairs(Players:GetPlayers()) do setupPlayer(player) end

print("MDF: mapa, fogueira nivel 0-5, bancada e corrida carregados.")
