--[[
  MIST\u{C9}RIOS DA FLORESTA - Mapa completo (script \u{FA}nico)
  Como usar: apague os scripts antigos (mapa e ciclo). Crie UM Script
  (n\u{E3}o LocalScript) em ServerScriptService, cole tudo e aperte Play.
  A gera\u{E7}\u{E3}o do terreno demora alguns segundos (no celular, at\u{E9} ~40s).
  TAMANHO precisa ser m\u{FA}ltiplo de 64.
]]

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Terrain = Workspace.Terrain

Players.CharacterAutoLoads = false

---------------------------------------------------------------- TELA DE CARREGAMENTO
local guisStatus = {}
local function criarStatusGui(plr)
  local g = Instance.new("ScreenGui")
  g.Name = "CarregandoMapa"
  g.ResetOnSpawn = false
  g.IgnoreGuiInset = true
  g.DisplayOrder = 100
  local f = Instance.new("Frame", g)
  f.Size = UDim2.new(1, 0, 1, 0)
  f.BackgroundColor3 = Color3.fromRGB(12, 16, 14)
  local t = Instance.new("TextLabel", f)
  t.Name = "T"
  t.Size = UDim2.new(0.84, 0, 0.5, 0)
  t.Position = UDim2.new(0.08, 0, 0.25, 0)
  t.BackgroundTransparency = 1
  t.TextScaled = true
  t.TextWrapped = true
  t.Font = Enum.Font.GothamBold
  t.TextColor3 = Color3.fromRGB(235, 225, 190)
  t.Text = "Gerando a floresta..."
  g.Parent = plr:WaitForChild("PlayerGui")
  table.insert(guisStatus, g)
end
local statusAtual = "Gerando a floresta..."
local function setStatus(txt, erro)
  statusAtual = txt
  print("[Misterios] " .. txt)
  for _, g in ipairs(guisStatus) do
    local t = g.Parent and g:FindFirstChild("T", true)
    if t then
      t.Text = txt
      t.TextColor3 = erro and Color3.fromRGB(255, 120, 110) or Color3.fromRGB(235, 225, 190)
    end
  end
end
local function fecharStatus()
  for _, g in ipairs(guisStatus) do g:Destroy() end
  guisStatus = {}
end
Players.PlayerAdded:Connect(function(plr)
  task.spawn(function()
    criarStatusGui(plr)
    setStatus(statusAtual)
  end)
end)
for _, plr in ipairs(Players:GetPlayers()) do
  task.spawn(function()
    criarStatusGui(plr)
    setStatus(statusAtual)
  end)
end

---------------------------------------------------------------- CONFIG
local CONFIG = {
  SEMENTE = 7,
  TAMANHO = 704,
  QTD_ARVORES = 190,
  QTD_PEDRAS = 70,
  QTD_ARBUSTOS = 80,
  QTD_SAMAMBAIAS = 35,
  QTD_TRONCOS = 22,
  QTD_FLORES = 90,
  QTD_COGUMELOS = 24,
  QTD_VAGALUMES = 22,
  DURACAO_DIA_SEG = 180,   -- ciclo completo: 90s de dia + 90s de noite
  JOGADORES_MIN = 1,
  TEMPO_CONTAGEM = 12,
  RESPAWN_CRIATURA = 90,
  HORA_LOBBY = 17.4,       -- luz do lobby (fim de tarde)
}


---------------------------------------------------------------- CATALOGO DE CLASSES (EMBUTIDO)
-- Dados de progressao e habilidades passivas. Nenhum modulo externo e necessario.
local ClassCatalog = {
  StarterClass = "Explorador",
  Classes = {
    Explorador = {
      DisplayName = "Explorador",
      Description = "Classe inicial equilibrada, voltada a descoberta.",
      CostCoins = 0, CostDiamonds = 0, BackpackCapacity = 12,
      WalkSpeedBonus = 0, Passive = "Nenhum bonus especial."
    },
    Alien = {
      DisplayName = "Alien",
      Description = "Especialista em exploracao noturna.",
      CostCoins = 1200, CostDiamonds = 5, BackpackCapacity = 12,
      WalkSpeedBonus = 0, Passive = "Visao de exploracao."
    },
    Ciborgue = {
      DisplayName = "Ciborgue",
      Description = "Sobrevivente tecnologico com maior capacidade.",
      CostCoins = 1800, CostDiamonds = 8, BackpackCapacity = 14,
      WalkSpeedBonus = 0, Passive = "Capacidade ampliada."
    },
    SoldadoInfernal = {
      DisplayName = "Soldado Infernal",
      Description = "Resistente a condicoes extremas da floresta.",
      CostCoins = 1500, CostDiamonds = 6, BackpackCapacity = 24,
      WalkSpeedBonus = 0, Passive = "Resistencia ambiental."
    },
    Vampiro = {
      DisplayName = "Vampiro",
      Description = "Sobrevivente agil e veloz.",
      CostCoins = 1400, CostDiamonds = 6, BackpackCapacity = 12,
      WalkSpeedBonus = 2, Passive = "Velocidade aumentada."
    }
  }
}

local function obterClasse(classId)
  return ClassCatalog.Classes[classId] or ClassCatalog.Classes[ClassCatalog.StarterClass]
end

---------------------------------------------------------------- AJUDANTES
local V = Vector3.new
local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end
local function suave(t) return t * t * (3 - 2 * t) end
local rng = Random.new(CONFIG.SEMENTE)
local SO = CONFIG.SEMENTE * 7.31

local function ruido(x, z, escala, amp, off)
  off = off or 0
  return math.noise(x / escala + 0.371 + SO + off, z / escala + 0.719 + SO, 0.5 + off * 0.1) * amp
end

local contaPartes, construindo = 0, true
local function novo(pai, tam, pos, cor, mat, forma, rot)
  contaPartes = contaPartes + 1
  if construindo and contaPartes % 150 == 0 then task.wait() end
  local p = Instance.new("Part")
  p.Anchored = true
  p.Size = tam
  p.Color = cor
  p.Material = mat or Enum.Material.Plastic
  p.Shape = forma or Enum.PartType.Block
  p.TopSurface = Enum.SurfaceType.Smooth
  p.BottomSurface = Enum.SurfaceType.Smooth
  p.CFrame = CFrame.new(pos) * (rot or CFrame.new())
  p.Parent = pai
  return p
end

local function vertical(pai, x, yBase, z, h, d, cor, mat)
  return novo(pai, V(h, d, d), V(x, yBase + h / 2, z), cor, mat or Enum.Material.Wood,
    Enum.PartType.Cylinder, CFrame.Angles(0, 0, math.pi / 2))
end

local function entre(pai, a, b, d, cor, mat)
  local len = (b - a).Magnitude
  local p = novo(pai, V(len, d, d), (a + b) / 2, cor, mat or Enum.Material.Wood, Enum.PartType.Cylinder)
  p.CFrame = CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.pi / 2, 0)
  return p
end

local function textoNa(parte, txt, cor, fonte, face)
  local g = Instance.new("SurfaceGui")
  g.Face = face or Enum.NormalId.Front
  g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
  g.PixelsPerStud = 40
  g.Parent = parte
  local t = Instance.new("TextLabel")
  t.Size = UDim2.new(1, 0, 1, 0)
  t.BackgroundTransparency = 1
  t.Text = txt
  t.TextScaled = true
  t.TextWrapped = true
  t.Font = fonte or Enum.Font.Fondamento
  t.TextColor3 = cor or rgb(235, 220, 180)
  t.Parent = g
  return t
end

local COR_MAD = rgb(88, 60, 38)
local COR_MAD_ESC = rgb(62, 42, 28)

---------------------------------------------------------------- GEOGRAFIA
local T = CONFIG.TAMANHO
local MET = T / 2
local NIVEL_AGUA = -3
local LOBBY = Vector3.new(-1000, 0, 0)
local LADO_LOBBY = 320
local lagos = { { x = -150, z = 120, r = 42 }, { x = 175, z = 205, r = 30 } }
local lagoLobby = { x = LOBBY.X + 105, z = LOBBY.Z + 20, r = 34 }
local plataformas = {}

local function alturaBase(x, z)
  local n = ruido(x, z, 110, 34)
  if n < 0 then n = n * 0.08 end
  local h = n + ruido(x, z, 45, 9, 3) + ruido(x, z, 16, 1.4, 7)
  h = math.max(h, -1.8)
  local d = math.max(math.abs(x), math.abs(z)) / MET
  local b = math.clamp((d - 0.74) / 0.26, 0, 1)
  h = h + b * b * 72 + b * 10
  local dc = math.sqrt(x * x + z * z)
  h = h * suave(math.clamp((dc - 34) / 50, 0, 1))
  for _, l in ipairs(lagos) do
    local dl = math.sqrt((x - l.x) ^ 2 + (z - l.z) ^ 2)
    local w = 1 - suave(math.clamp((dl - l.r * 0.55) / (l.r * 0.75), 0, 1))
    h = h * (1 - w) + (-9) * w
  end
  return h
end

local function plataforma(x, z, r)
  local p = { x = x, z = z, r = r, h = math.max(alturaBase(x, z), 0.5) }
  table.insert(plataformas, p)
  return p
end

local function altura(x, z)
  local h = alturaBase(x, z)
  for _, p in ipairs(plataformas) do
    local d = math.sqrt((x - p.x) ^ 2 + (z - p.z) ^ 2)
    if d < p.r * 1.8 then
      local w = 1 - suave(math.clamp((d - p.r) / (p.r * 0.8), 0, 1))
      h = h * (1 - w) + p.h * w
    end
  end
  return h
end

local function alturaLobby(x, z)
  local lx, lz = x - LOBBY.X, z - LOBBY.Z
  local n = ruido(lx, lz, 70, 22, 11)
  if n < 0 then n = n * 0.08 end
  local h = math.max(n + ruido(lx, lz, 25, 3, 13), -1.8)
  local d = math.max(math.abs(lx), math.abs(lz)) / (LADO_LOBBY / 2)
  local b = math.clamp((d - 0.72) / 0.28, 0, 1)
  h = h + b * b * 60 + b * 8
  local dc = math.sqrt(lx * lx + lz * lz)
  h = h * suave(math.clamp((dc - 62) / 45, 0, 1))
  local dl = math.sqrt((x - lagoLobby.x) ^ 2 + (z - lagoLobby.z) ^ 2)
  local w = 1 - suave(math.clamp((dl - lagoLobby.r * 0.55) / (lagoLobby.r * 0.75), 0, 1))
  return h * (1 - w) + (-8) * w
end

local function terrenoY(x, z)
  if x < -600 then return alturaLobby(x, z) end
  return altura(x, z)
end

local function pendente(x, z)
  local a = math.abs(terrenoY(x + 4, z) - terrenoY(x - 4, z))
  local b = math.abs(terrenoY(x, z + 4) - terrenoY(x, z - 4))
  return math.max(a, b) / 8
end

local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Include
rp.FilterDescendantsInstances = { Terrain }
rp.IgnoreWater = true
local function chaoRay(x, z)
  local r = Workspace:Raycast(V(x, 300, z), V(0, -500, 0), rp)
  return r and r.Position.Y or terrenoY(x, z)
end

---------------------------------------------------------------- TRILHAS
local trilhas = {}
local function addTrilha(px, pz)
  local a, b = Vector2.new(0, 0), Vector2.new(px, pz)
  local dir = (b - a).Unit
  local perp = Vector2.new(-dir.Y, dir.X)
  local mid = (a + b) / 2 + perp * rng:NextNumber(-25, 25)
  table.insert(trilhas, { a, mid, b })
end
local function distSeg(p, a, b)
  local ab = b - a
  local t = math.clamp((p - a):Dot(ab) / ab:Dot(ab), 0, 1)
  return (p - (a + ab * t)).Magnitude
end
local function distTrilha(x, z)
  local p, m = Vector2.new(x, z), 1e9
  for _, t in ipairs(trilhas) do
    m = math.min(m, distSeg(p, t[1], t[2]), distSeg(p, t[2], t[3]))
  end
  return m
end

---------------------------------------------------------------- MATERIAIS
local function matFloresta(x, z, h)
  if h < NIVEL_AGUA + 1.6 then return Enum.Material.Sand end
  if h > 66 then return Enum.Material.Snow end
  local s = pendente(x, z)
  if h > 44 or s > 1.0 then return Enum.Material.Rock end
  if s > 0.62 then return Enum.Material.Slate end
  if math.sqrt(x * x + z * z) < 28 or distTrilha(x, z) < 3.4 then return Enum.Material.Ground end
  local n = math.noise(x / 22 + 5.3, z / 22 + 1.9, 0.9)
  if n > 0.3 then return Enum.Material.Ground end
  if n < -0.25 then return Enum.Material.LeafyGrass end
  return Enum.Material.Grass
end

local function matLobby(x, z, h)
  if h < NIVEL_AGUA + 1.6 then return Enum.Material.Sand end
  if h > 40 then return Enum.Material.Snow end
  local s = pendente(x, z)
  if h > 26 or s > 1.0 then return Enum.Material.Rock end
  if s > 0.62 then return Enum.Material.Slate end
  local lx, lz = x - LOBBY.X, z - LOBBY.Z
  if math.sqrt(lx * lx + lz * lz) < 60 then return Enum.Material.Ground end
  local n = math.noise(x / 22 + 5.3, z / 22 + 1.9, 0.9)
  if n < -0.25 then return Enum.Material.LeafyGrass end
  return Enum.Material.Grass
end

---------------------------------------------------------------- ESCRITOR DE TERRENO (voxels suaves)
local function escreverTerreno(cx, cz, lado, fAlt, fMat, rotulo)
  local YMIN, NY, vox, chunk = -28, 34, 4, 16
  local n = lado / vox
  local x0, z0 = cx - lado / 2, cz - lado / 2
  local topo = YMIN + NY * vox - 4
  for cxi = 0, n / chunk - 1 do
    setStatus(string.format("%s: %d%%", rotulo or "Gerando terreno", math.floor(cxi / (n / chunk) * 100)))
    for czi = 0, n / chunk - 1 do
      local col, mats, occs = {}, {}, {}
      for ix = 1, chunk do
        col[ix] = {}
        for iz = 1, chunk do
          local wx = x0 + (cxi * chunk + ix - 0.5) * vox
          local wz = z0 + (czi * chunk + iz - 0.5) * vox
          local h = math.clamp(fAlt(wx, wz), YMIN + 4, topo)
          col[ix][iz] = { h, fMat(wx, wz, h) }
        end
      end
      for ix = 1, chunk do
        mats[ix], occs[ix] = {}, {}
        for iy = 1, NY do
          mats[ix][iy], occs[ix][iy] = {}, {}
          local y0 = YMIN + (iy - 1) * vox
          for iz = 1, chunk do
            local h, mat = col[ix][iz][1], col[ix][iz][2]
            local occ = math.clamp((h - y0) / vox, 0, 1)
            if occ > 0 then
              mats[ix][iy][iz], occs[ix][iy][iz] = mat, occ
            elseif y0 < NIVEL_AGUA then
              mats[ix][iy][iz] = Enum.Material.Water
              occs[ix][iy][iz] = math.clamp((NIVEL_AGUA - y0) / vox, 0, 1)
            else
              mats[ix][iy][iz], occs[ix][iy][iz] = Enum.Material.Air, 0
            end
          end
        end
      end
      local mn = V(x0 + cxi * chunk * vox, YMIN, z0 + czi * chunk * vox)
      Terrain:WriteVoxels(Region3.new(mn, mn + V(chunk * vox, NY * vox, chunk * vox)), vox, mats, occs)
      task.wait()
    end
  end
end

---------------------------------------------------------------- PASTAS / ESTADO GLOBAL
local mapa = Instance.new("Folder")
mapa.Name = "MisteriosDaFloresta"
local pastaLobby = Instance.new("Folder", mapa); pastaLobby.Name = "Lobby"
local pastaFloresta = Instance.new("Folder", mapa); pastaFloresta.Name = "Floresta"
local pastaDinamica = Instance.new("Folder", mapa); pastaDinamica.Name = "Dinamico"

local luzesNoite = {}   -- { luz = PointLight, parte = Part, forca = n }
local vagaPartes = {}   -- emissores de vagalumes (s\u{F3} de noite)

local function registrarLuz(parte, luz)
  table.insert(luzesNoite, { parte = parte, luz = luz, forca = luz.Brightness, cor = parte.Color, mat = parte.Material })
end

---------------------------------------------------------------- \u{C1}RVORES (4 esp\u{E9}cies)
local function folhas(pai, x, y, z, r, cor)
  local p = novo(pai, V(r * 2, r * rng:NextNumber(1.1, 1.5), r * 2), V(x, y, z), cor,
    Enum.Material.Grass, Enum.PartType.Ball)
  p.CanCollide = false
  p.CastShadow = false
  return p
end

local function arvore(pai, x, z, tipo, esc)
  esc = esc or 1
  local y = chaoRay(x, z)
  local giro = rng:NextNumber(0, math.pi * 2)
  if tipo == "pinheiro" then
    local h = rng:NextNumber(28, 44) * esc
    local d = rng:NextNumber(2, 3.2) * esc
    vertical(pai, x, y - 1.5, z, h * 0.55, d * 1.15, COR_MAD_ESC)
    vertical(pai, x, y - 1.5 + h * 0.55, z, h * 0.45, d * 0.7, COR_MAD_ESC)
    local verde = rgb(rng:NextInteger(18, 30), rng:NextInteger(52, 74), rng:NextInteger(30, 44))
    local n = 6
    for i = 1, n do
      local t = (i - 1) / (n - 1)
      local r = (9.5 * (1 - t) + 2) * esc
      folhas(pai, x + rng:NextNumber(-0.4, 0.4), y + h * (0.22 + t * 0.78), z + rng:NextNumber(-0.4, 0.4), r, verde)
    end
  elseif tipo == "carvalho" then
    local h = rng:NextNumber(15, 22) * esc
    local d = rng:NextNumber(3, 4.4) * esc
    vertical(pai, x, y - 1.5, z, 3.5, d * 1.45, COR_MAD)
    vertical(pai, x, y + 1.5, z, h, d, COR_MAD)
    local topo = V(x, y + h, z)
    for i = 1, 3 do
      local a = giro + i * 2.1
      local fim = topo + V(math.cos(a) * 6 * esc, 4 * esc, math.sin(a) * 6 * esc)
      entre(pai, topo - V(0, 2, 0), fim, d * 0.45, COR_MAD)
    end
    local verde = rgb(rng:NextInteger(40, 70), rng:NextInteger(96, 125), rng:NextInteger(36, 52))
    for i = 1, 7 do
      local a = i / 7 * math.pi * 2
      folhas(pai, x + math.cos(a) * 6 * esc, y + h + rng:NextNumber(0, 5) * esc, z + math.sin(a) * 6 * esc,
        rng:NextNumber(5.5, 7.5) * esc, verde:Lerp(rgb(80, 130, 50), rng:NextNumber(0, 0.4)))
    end
    folhas(pai, x, y + h + 5 * esc, z, 8 * esc, verde)
  elseif tipo == "betula" then
    local h = rng:NextNumber(17, 26) * esc
    local d = rng:NextNumber(1.2, 1.8) * esc
    vertical(pai, x, y - 1.2, z, h, d, rgb(228, 226, 214), Enum.Material.SmoothPlastic)
    for i = 1, 5 do
      novo(pai, V(d * 1.05, 0.35, d * 1.05), V(x, y + i * h / 6.5, z), rgb(40, 38, 34), Enum.Material.SmoothPlastic,
        Enum.PartType.Cylinder, CFrame.Angles(0, 0, math.pi / 2)).CanCollide = false
    end
    local verde = rgb(rng:NextInteger(120, 150), rng:NextInteger(155, 180), rng:NextInteger(50, 70))
    for i = 1, 4 do
      folhas(pai, x + rng:NextNumber(-2.5, 2.5), y + h * 0.8 + i * 1.6 * esc, z + rng:NextNumber(-2.5, 2.5),
        rng:NextNumber(3.5, 5) * esc, verde)
    end
  else -- morta
    local h = rng:NextNumber(14, 24) * esc
    local d = rng:NextNumber(1.8, 2.6) * esc
    local cor = rgb(70, 62, 56)
    vertical(pai, x, y - 1.5, z, h, d, cor)
    for i = 1, 4 do
      local a = giro + i * 1.6
      local base = V(x, y + h * rng:NextNumber(0.45, 0.9), z)
      entre(pai, base, base + V(math.cos(a) * 5, rng:NextNumber(2, 5), math.sin(a) * 5), d * 0.3, cor)
    end
  end
end

---------------------------------------------------------------- ROCHAS E PLANTAS
local function pedra(pai, x, z, escala)
  local y = chaoRay(x, z)
  local s = rng:NextNumber(2, 7) * (escala or 1)
  local cinza = rng:NextInteger(78, 112)
  local cor = rgb(cinza, cinza, cinza + 5)
  local p = novo(pai, V(s * rng:NextNumber(1, 1.7), s * rng:NextNumber(0.7, 1.1), s * rng:NextNumber(1, 1.6)),
    V(x, y + s * 0.2, z), cor, Enum.Material.Rock, nil,
    CFrame.Angles(rng:NextNumber(-0.3, 0.3), rng:NextNumber(0, 6.28), rng:NextNumber(-0.3, 0.3)))
  if rng:NextNumber() < 0.45 then
    local m = novo(pai, V(s * 1.1, s * 0.3, s * 1.0), V(x, y + s * 0.62, z), rgb(60, 92, 44), Enum.Material.Grass)
    m.CanCollide = false
    m.CFrame = p.CFrame * CFrame.new(0, p.Size.Y * 0.42, 0)
  end
  return p
end

local function arbusto(pai, x, z, bagas)
  local y = chaoRay(x, z)
  local base = rgb(rng:NextInteger(34, 56), rng:NextInteger(78, 104), rng:NextInteger(32, 46))
  local centro
  local lista = {}
  for i = 1, 3 do
    local s = rng:NextNumber(2.6, 4.2)
    local b = novo(pai, V(s * 1.4, s, s * 1.4), V(x + rng:NextNumber(-1.4, 1.4), y + s * 0.3, z + rng:NextNumber(-1.4, 1.4)),
      base, Enum.Material.Grass, Enum.PartType.Ball)
    b.CanCollide = false
    b.CastShadow = false
    centro = centro or b
  end
  if bagas then
    for i = 1, 6 do
      local bb = novo(pai, V(0.7, 0.7, 0.7), V(x + rng:NextNumber(-2, 2), y + rng:NextNumber(1.2, 2.2), z + rng:NextNumber(-2, 2)),
        rgb(210, 30, 60), Enum.Material.SmoothPlastic, Enum.PartType.Ball)
      bb.CanCollide = false
      bb.Name = "Baga"
      table.insert(lista, bb)
    end
  end
  return centro, lista
end

local function samambaia(pai, x, z)
  local y = chaoRay(x, z)
  local cor = rgb(rng:NextInteger(40, 60), rng:NextInteger(100, 130), rng:NextInteger(40, 55))
  for i = 1, 6 do
    local a = i / 6 * math.pi * 2 + rng:NextNumber(0, 1)
    local f = novo(pai, V(0.25, 0.15, 4.2), V(x + math.cos(a) * 1.6, y + 1.2, z + math.sin(a) * 1.6), cor, Enum.Material.Grass)
    f.CFrame = CFrame.new(f.Position) * CFrame.Angles(0, -a + math.pi / 2, 0) * CFrame.Angles(math.rad(-35), 0, 0)
    f.CanCollide = false
    f.CastShadow = false
  end
end

local function flor(pai, x, z)
  local y = chaoRay(x, z)
  local cores = { rgb(245, 245, 240), rgb(250, 215, 70), rgb(170, 110, 220), rgb(240, 130, 160) }
  novo(pai, V(1.4, 0.12, 0.12), V(x, y + 0.7, z), rgb(60, 110, 50), Enum.Material.Grass, Enum.PartType.Cylinder,
    CFrame.Angles(0, 0, math.pi / 2)).CanCollide = false
  local f = novo(pai, V(0.6, 0.3, 0.6), V(x, y + 1.45, z), cores[rng:NextInteger(1, #cores)], Enum.Material.SmoothPlastic, Enum.PartType.Ball)
  f.CanCollide = false
  f.CastShadow = false
end

local function tronco(pai, x, z)
  local y = chaoRay(x, z)
  local c = rng:NextNumber(10, 20)
  local t = novo(pai, V(c, 2.3, 2.3), V(x, y + 0.9, z), COR_MAD, Enum.Material.Wood, Enum.PartType.Cylinder,
    CFrame.Angles(0, rng:NextNumber(0, 6.28), math.rad(rng:NextNumber(-5, 5))))
  local m = novo(pai, V(c * 0.6, 0.35, 1.8), t.Position + V(0, 1.1, 0), rgb(60, 92, 44), Enum.Material.Grass)
  m.CFrame = t.CFrame * CFrame.new(0, 1.15, 0)
  m.CanCollide = false
end

local function cogumelo(pai, x, z)
  local y = chaoRay(x, z)
  local cor = rng:NextNumber() > 0.5 and rgb(90, 200, 255) or rgb(255, 120, 200)
  novo(pai, V(1.2, 0.3, 0.3), V(x, y + 0.6, z), rgb(225, 220, 205), Enum.Material.SmoothPlastic, Enum.PartType.Cylinder,
    CFrame.Angles(0, 0, math.pi / 2)).CanCollide = false
  local topo = novo(pai, V(1.6, 0.8, 1.6), V(x, y + 1.3, z), cor, Enum.Material.Neon, Enum.PartType.Ball)
  topo.CanCollide = false
  local l = Instance.new("PointLight", topo)
  l.Color = cor; l.Range = 8; l.Brightness = 0.7
  registrarLuz(topo, l)
end

local function vagalume(pai, x, z)
  local y = chaoRay(x, z)
  local p = novo(pai, V(1, 1, 1), V(x, y + rng:NextNumber(4, 9), z), rgb(255, 240, 150))
  p.Transparency = 1
  p.CanCollide = false
  local e = Instance.new("ParticleEmitter", p)
  e.Rate = 5
  e.Lifetime = NumberRange.new(4, 8)
  e.Speed = NumberRange.new(0.5, 2)
  e.SpreadAngle = Vector2.new(180, 180)
  e.Size = NumberSequence.new(0.28)
  e.LightEmission = 1
  e.Color = ColorSequence.new(rgb(255, 240, 140))
  e.Enabled = false
  table.insert(vagaPartes, e)
end

---------------------------------------------------------------- FOGUEIRA / BARRACA / LAMPI\u{C3}O / PLACA
local function fogueira(pai, cx, cz, escala)
  escala = escala or 1
  local y = chaoRay(cx, cz)
  for i = 1, 12 do
    local a = i / 12 * math.pi * 2
    novo(pai, V(2.2, 1.5, 2.2) * escala, V(cx + math.cos(a) * 3.6 * escala, y + 0.6, cz + math.sin(a) * 3.6 * escala),
      rgb(95, 95, 100), Enum.Material.Slate, nil, CFrame.Angles(0, a, 0))
  end
  for i = 1, 4 do
    novo(pai, V(4.5, 0.8, 0.8) * escala, V(cx, y + 0.6 + (i % 2) * 0.6, cz), COR_MAD,
      Enum.Material.Wood, Enum.PartType.Cylinder, CFrame.Angles(0, i * 0.8, math.pi / 2)).CanCollide = false
  end
  local base = novo(pai, V(1, 1, 1), V(cx, y + 1.8, cz), rgb(255, 120, 30))
  base.Transparency = 1
  base.CanCollide = false
  base.Name = "BaseFogo"
  local fogo = Instance.new("Fire", base)
  fogo.Size = 9 * escala; fogo.Heat = 10
  fogo.Color = rgb(255, 150, 40); fogo.SecondaryColor = rgb(255, 60, 20)
  local fumaca = Instance.new("Smoke", base)
  fumaca.Size = 4; fumaca.Opacity = 0.18; fumaca.RiseVelocity = 4; fumaca.Color = rgb(90, 90, 95)
  local luz = Instance.new("PointLight", base)
  luz.Color = rgb(255, 165, 85); luz.Range = 48; luz.Brightness = 2.2
  for i = 1, 4 do
    local a = i / 4 * math.pi * 2 + 0.4
    novo(pai, V(7, 1.5, 1.5), V(cx + math.cos(a) * 10 * escala, y + 0.85, cz + math.sin(a) * 10 * escala),
      COR_MAD, Enum.Material.Wood, Enum.PartType.Cylinder, CFrame.Angles(0, -a + math.pi / 2, math.pi / 2))
  end
  task.spawn(function()
    while base.Parent do
      luz.Brightness = (base:GetAttribute("Forca") or 1) * (1.8 + rng:NextNumber(0, 0.9))
      task.wait(0.12)
    end
  end)
  return { base = base, fogo = fogo, luz = luz, fumaca = fumaca, tam = 9 * escala }
end

local function barraca(pai, cx, cz, cor, giroY)
  local y = chaoRay(cx, cz)
  local h, w, prof = 5, 3.8, 10
  local L = math.sqrt(h * h + w * w)
  local th = math.atan2(h, w)
  local g = CFrame.Angles(0, giroY or 0, 0)
  local base = CFrame.new(cx, y, cz) * g
  for _, s in ipairs({ -1, 1 }) do
    local p = Instance.new("Part")
    p.Anchored = true
    p.Size = V(L, 0.4, prof)
    p.Color = cor
    p.Material = Enum.Material.Fabric
    p.CFrame = base * CFrame.new(s * w / 2, h / 2, 0) * CFrame.Angles(0, 0, -s * th)
    p.Parent = pai
  end
  novo(pai, V(w * 2, 0.3, prof), V(cx, y + 0.15, cz), rgb(50, 45, 40), Enum.Material.Fabric, nil, g)
  -- fundo fechado
  local f = novo(pai, V(w * 2, h, 0.3), V(cx, y + h / 2, cz), cor:Lerp(rgb(0, 0, 0), 0.25), Enum.Material.Fabric)
  f.CFrame = base * CFrame.new(0, h / 2, -prof / 2)
  f.CanCollide = false
  f.Size = V(w * 1.9, h * 0.9, 0.3)
end

local function lampiao(pai, x, z, altura)
  local y = chaoRay(x, z)
  altura = altura or 11
  vertical(pai, x, y - 0.5, z, altura, 0.7, COR_MAD_ESC)
  local braco = novo(pai, V(2.4, 0.4, 0.4), V(x + 1.2, y + altura - 0.4, z), COR_MAD_ESC, Enum.Material.Wood)
  local lamp = novo(pai, V(1.3, 1.8, 1.3), V(x + 2.3, y + altura - 1.6, z), rgb(255, 190, 110), Enum.Material.Neon, Enum.PartType.Ball)
  lamp.CanCollide = false
  local l = Instance.new("PointLight", lamp)
  l.Color = rgb(255, 180, 100); l.Range = 30; l.Brightness = 1.7
  registrarLuz(lamp, l)
  return lamp
end

local function placa(pai, pos, texto, larg, alt, giro)
  local g = CFrame.Angles(0, giro or 0, 0)
  local base = CFrame.new(pos) * g
  for _, s in ipairs({ -1, 1 }) do
    local p = novo(pai, V(0.9, alt + 6, 0.9), pos, COR_MAD_ESC, Enum.Material.Wood)
    p.CFrame = base * CFrame.new(s * (larg / 2 + 0.3), (alt + 6) / 2 - 3, 0)
  end
  local tabua = novo(pai, V(larg, alt, 0.8), pos, COR_MAD, Enum.Material.WoodPlanks)
  tabua.CFrame = base * CFrame.new(0, alt / 2 + 3, 0)
  textoNa(tabua, texto)
  return tabua
end

local function lenhaPickup(x, z)
  local y = chaoRay(x, z)
  local m = Instance.new("Model")
  m.Name = "Lenha"
  local a = novo(m, V(4, 0.9, 0.9), V(x, y + 0.6, z), COR_MAD, Enum.Material.Wood, Enum.PartType.Cylinder,
    CFrame.Angles(0, rng:NextNumber(0, 6.28), math.pi / 2))
  novo(m, V(4, 0.9, 0.9), V(x, y + 0.6, z) + V(0.4, 0.9, 0.3), COR_MAD, Enum.Material.Wood, Enum.PartType.Cylinder,
    a.CFrame.Rotation).CanCollide = false
  a.CanCollide = false
  local pr = Instance.new("ProximityPrompt", a)
  pr.ActionText = "Pegar lenha"; pr.ObjectText = "Lenha seca"
  pr.HoldDuration = 0.6; pr.MaxActivationDistance = 9; pr.RequiresLineOfSight = false
  m.Parent = pastaDinamica
  return m, pr
end

---------------------------------------------------------------- CRIATURAS M\u{CD}TICAS (modelos)
local criarSuprimento, spawnSelvagem   -- definidos na parte do jogo

local function P(m, tam, pos, cor, mat, forma, rot)
  local p = Instance.new("Part")
  p.Anchored = true
  p.CanCollide = false
  p.Size = tam
  p.Color = cor
  p.Material = mat or Enum.Material.SmoothPlastic
  p.Shape = forma or Enum.PartType.Block
  p.TopSurface = Enum.SurfaceType.Smooth
  p.BottomSurface = Enum.SurfaceType.Smooth
  p.CFrame = CFrame.new(pos) * (rot or CFrame.new())
  p.Parent = m
  return p
end
local BALL, CYL = Enum.PartType.Ball, Enum.PartType.Cylinder
local function pernas(m, xs, zs, h, d, cor, mat)
  for _, x in ipairs(xs) do
    for _, z in ipairs(zs) do
      P(m, V(h, d, d), V(x, h / 2, z), cor, mat, CYL, CFrame.Angles(0, 0, math.pi / 2))
    end
  end
end

local function modeloDragao(m)
  local verde, barriga, osso = rgb(52, 112, 72), rgb(205, 190, 130), rgb(235, 228, 205)
  P(m, V(6, 5.5, 12), V(0, 4.8, 0), verde, Enum.Material.Slate, BALL)
  P(m, V(4.6, 3.4, 10), V(0, 3.8, 0.3), barriga, nil, BALL)
  P(m, V(3.2, 3.2, 3.6), V(0, 6.4, -5.6), verde, Enum.Material.Slate, BALL)
  P(m, V(2.8, 2.8, 3), V(0, 7.8, -7), verde, Enum.Material.Slate, BALL)
  P(m, V(2.5, 2.5, 3), V(0, 9, -8.2), verde, Enum.Material.Slate, BALL)
  P(m, V(3.2, 2.8, 4.2), V(0, 9.5, -10.2), verde, Enum.Material.Slate, BALL)
  local boca = P(m, V(2, 1.6, 2.8), V(0, 9, -12.2), verde:Lerp(rgb(0, 0, 0), 0.1), Enum.Material.Slate, BALL)
  boca.Name = "Boca"
  for _, s in ipairs({ -1, 1 }) do
    P(m, V(0.6, 0.6, 0.6), V(s * 1.2, 10.2, -10.9), rgb(255, 220, 40), Enum.Material.Neon, BALL)
    P(m, V(0.5, 0.5, 2.6), V(s * 1, 11, -9.6), osso, nil, nil, CFrame.Angles(math.rad(-40), 0, 0))
    local asa = P(m, V(10, 0.3, 7), V(s * 6.6, 9.2, 0.5), rgb(135, 52, 52), Enum.Material.Fabric, nil, CFrame.Angles(0, 0, s * 0.45))
    P(m, V(10, 0.6, 0.6), V(s * 6.6, 9.4, -2.6), osso, nil, nil, CFrame.Angles(0, 0, s * 0.45))
    P(m, V(1.3, 1.8, 1.3), V(s * 2.6, 1.9, 3.6), verde, Enum.Material.Slate, CYL, CFrame.Angles(0, 0, math.pi / 2))
  end
  pernas(m, { -2.6, 2.6 }, { -3.5, 3.6 }, 3.6, 1.7, verde, Enum.Material.Slate)
  for i, d in ipairs({ { 3.6, 3.4, 3.6 }, { 2.7, 2.5, 3.2 }, { 1.9, 1.8, 3 }, { 1.1, 1.1, 2.6 } }) do
    P(m, V(d[1], d[2], d[3]), V(0, 4 - i * 0.3, 5.5 + i * 2.5), verde, Enum.Material.Slate, BALL)
  end
  for i = 0, 6 do
    P(m, V(0.5, 1.5, 0.5), V(0, 7.6 - math.abs(i - 2) * 0.1, -3.6 + i * 1.7), osso, nil, nil, CFrame.Angles(0.3, 0, 0))
  end
  local f = Instance.new("Fire", boca)
  f.Size = 6; f.Heat = 8; f.Enabled = false
  f.Name = "Sopro"
end

local function modeloUnicornio(m)
  local branco = rgb(250, 250, 255)
  P(m, V(3.2, 3.4, 6.6), V(0, 4.9, 0), branco, nil, BALL)
  pernas(m, { -1, 1 }, { -2.2, 2.4 }, 3.4, 0.85, branco, nil)
  P(m, V(1.8, 3.4, 2), V(0, 6.8, -3.2), branco, nil, BALL, CFrame.Angles(math.rad(25), 0, 0))
  P(m, V(1.5, 1.6, 2.8), V(0, 8.1, -4.5), branco, nil, BALL)
  local chifre = P(m, V(0.4, 0.4, 3), V(0, 9.9, -5.4), rgb(255, 225, 120), Enum.Material.Neon, nil, CFrame.Angles(math.rad(-38), 0, 0))
  local l = Instance.new("PointLight", chifre)
  l.Color = rgb(255, 225, 140); l.Range = 22; l.Brightness = 1.6
  for _, s in ipairs({ -1, 1 }) do
    P(m, V(0.3, 0.3, 0.3), V(s * 0.65, 8.4, -5.1), rgb(20, 20, 30), nil, BALL)
    P(m, V(0.3, 0.9, 0.4), V(s * 0.5, 9, -3.9), branco, nil)
  end
  for i = 1, 5 do
    P(m, V(0.8, 1, 1.2), V(0, 9.2 - i * 0.6, -3.4 + i * 0.45), i % 2 == 0 and rgb(255, 140, 220) or rgb(120, 220, 255), Enum.Material.Neon, BALL)
  end
  for i = 1, 4 do
    P(m, V(0.9, 1.2, 1.4), V(0, 5.4 - i * 0.55, 3.6 + i * 0.9), i % 2 == 0 and rgb(255, 140, 220) or rgb(120, 220, 255), Enum.Material.Neon, BALL)
  end
end

local function modeloFenix(m)
  local laranja, ouro = rgb(255, 112, 30), rgb(255, 205, 60)
  local corpo = P(m, V(2.8, 3, 5.2), V(0, 3.2, 0), laranja, Enum.Material.Neon, BALL)
  P(m, V(1.7, 1.7, 1.9), V(0, 4.9, -2.8), laranja, Enum.Material.Neon, BALL)
  P(m, V(0.5, 0.5, 1.1), V(0, 4.7, -4), ouro, nil)
  for _, s in ipairs({ -1, 1 }) do
    P(m, V(9, 0.25, 4.4), V(s * 5.4, 4.1, 0.2), rgb(255, 70, 25), Enum.Material.Neon, nil, CFrame.Angles(0, 0, s * 0.4))
    P(m, V(5, 0.2, 2.8), V(s * 11, 5.6, 0.5), ouro, Enum.Material.Neon, nil, CFrame.Angles(0, 0, s * 0.4))
    P(m, V(0.3, 0.3, 0.3), V(s * 0.6, 5.2, -3.4), rgb(20, 20, 20), nil, BALL)
  end
  for i = -2, 2 do
    P(m, V(0.7, 0.2, 8), V(i * 0.9, 2.6, 6), (i % 2 == 0) and rgb(255, 60, 30) or ouro, Enum.Material.Neon, nil, CFrame.Angles(0, i * 0.12, 0))
  end
  local f = Instance.new("Fire", corpo)
  f.Size = 7; f.Heat = 6; f.Color = rgb(255, 150, 40)
  local l = Instance.new("PointLight", corpo)
  l.Color = rgb(255, 150, 60); l.Range = 36; l.Brightness = 2
end

local function modeloGrifo(m)
  local pelo, pena, bico = rgb(190, 148, 88), rgb(245, 242, 232), rgb(245, 190, 50)
  P(m, V(3.6, 3.8, 6.8), V(0, 4, 0), pelo, Enum.Material.Fabric, BALL)
  P(m, V(2.8, 3, 2.6), V(0, 5, -3), pena, Enum.Material.Fabric, BALL)
  P(m, V(2.1, 2.1, 2.5), V(0, 6.5, -3.9), pena, Enum.Material.Fabric, BALL)
  P(m, V(0.7, 0.7, 1.6), V(0, 6.2, -5.3), bico, nil, nil, CFrame.Angles(math.rad(20), 0, 0))
  pernas(m, { -1.1, 1.1 }, { -2.2 }, 3, 0.9, bico, nil)
  pernas(m, { -1.2, 1.2 }, { 2.4 }, 3, 1.1, pelo, Enum.Material.Fabric)
  for _, s in ipairs({ -1, 1 }) do
    P(m, V(9, 0.4, 4.6), V(s * 6, 6.4, 0.3), rgb(150, 112, 70), Enum.Material.Fabric, nil, CFrame.Angles(0, 0, s * 0.3))
    P(m, V(5, 0.3, 3), V(s * 11.5, 7.6, 0.8), pena, Enum.Material.Fabric, nil, CFrame.Angles(0, 0, s * 0.3))
    P(m, V(0.35, 0.35, 0.35), V(s * 0.9, 6.8, -5), rgb(10, 10, 10), nil, BALL)
  end
  P(m, V(0.9, 0.9, 4.5), V(0, 4, 5), pelo, Enum.Material.Fabric)
  P(m, V(1.6, 1.8, 2), V(0, 3.9, 7.6), rgb(120, 85, 50), Enum.Material.Fabric, BALL)
end

local function modeloLobo(m)
  local azul = rgb(130, 180, 255)
  local function Q(tam, pos, forma, rot)
    local p = P(m, tam, pos, azul, Enum.Material.Neon, forma, rot)
    p.Transparency = 0.35
    return p
  end
  Q(V(2.8, 3, 5.6), V(0, 3.6, 0), BALL)
  Q(V(2, 2, 2.4), V(0, 5, -3.6), BALL)
  Q(V(1, 0.9, 1.8), V(0, 4.6, -5), BALL)
  for _, s in ipairs({ -1, 1 }) do
    Q(V(0.4, 1.1, 0.6), V(s * 0.7, 6.1, -3.3))
    local o = P(m, V(0.3, 0.3, 0.3), V(s * 0.7, 5.3, -4.5), rgb(255, 255, 255), Enum.Material.Neon, BALL)
  end
  for _, x in ipairs({ -0.9, 0.9 }) do
    for _, z in ipairs({ -2, 2 }) do
      local p = Q(V(3, 0.9, 0.9), V(x, 1.5, z), CYL, CFrame.Angles(0, 0, math.pi / 2))
    end
  end
  Q(V(1, 1, 3.6), V(0, 4.1, 4), BALL, CFrame.Angles(math.rad(-25), 0, 0))
  local l = Instance.new("PointLight", m:FindFirstChildWhichIsA("BasePart"))
  l.Color = azul; l.Range = 24; l.Brightness = 1.4
end

local CRIATURAS = {
  dragao = { nome = "Drag\u{E3}o Esmeralda", custo = 8, build = modeloDragao, voa = 0, buff = "Sopro de fogo queima as Sombras" },
  unicornio = { nome = "Unic\u{F3}rnio Lunar", custo = 4, build = modeloUnicornio, voa = 0, buff = "Cura voc\u{EA} aos poucos" },
  fenix = { nome = "F\u{EA}nix Solar", custo = 6, build = modeloFenix, voa = 8, buff = "Revive voc\u{EA} uma vez" },
  grifo = { nome = "Grifo Dourado", custo = 5, build = modeloGrifo, voa = 0, buff = "Voc\u{EA} corre mais r\u{E1}pido" },
  lobo = { nome = "Lobo Espectral", custo = 3, build = modeloLobo, voa = 0, buff = "Ataca as Sombras" },
}

local function novoModeloCriatura(tipo)
  local m = Instance.new("Model")
  m.Name = tipo
  CRIATURAS[tipo].build(m)
  local raiz = Instance.new("Part")
  raiz.Name = "Raiz"
  raiz.Anchored = true
  raiz.CanCollide = false
  raiz.Transparency = 1
  raiz.Size = V(1, 1, 1)
  raiz.CFrame = CFrame.new(0, 4, 0)
  raiz.Parent = m
  m.PrimaryPart = raiz
  return m
end

---------------------------------------------------------------- S\u{CD}TIOS DAS CRIATURAS
local SITIOS = {
  { id = "dragao", nome = "Ninho do Drag\u{E3}o", x = -205, z = -185, r = 24 },
  { id = "unicornio", nome = "Clareira do Unic\u{F3}rnio", x = 205, z = -30, r = 22 },
  { id = "fenix", nome = "Altar da F\u{EA}nix", x = -50, z = -235, r = 18 },
  { id = "grifo", nome = "Penhasco do Grifo", x = 70, z = 235, r = 18 },
  { id = "lobo", nome = "C\u{ED}rculo do Lobo Espectral", x = -235, z = 40, r = 20 },
}
local CABANA = { x = 120, z = -95 }

local function decorDragao(pai, x, z)
  for i = 1, 8 do
    local a = i / 8 * math.pi * 2
    local t = novo(pai, V(11, 1.8, 1.8), V(x + math.cos(a) * 9, chaoRay(x, z) + 0.9, z + math.sin(a) * 9), COR_MAD_ESC,
      Enum.Material.Wood, CYL, CFrame.Angles(0, -a, math.rad(rng:NextNumber(-4, 4))))
  end
  local y = chaoRay(x, z - 16)
  for _, s in ipairs({ -1, 1 }) do
    novo(pai, V(7, 18, 7), V(x + s * 9, y + 8, z - 16), rgb(70, 68, 72), Enum.Material.Rock, nil, CFrame.Angles(0, rng:NextNumber(0, 3), 0.05 * s))
  end
  novo(pai, V(26, 6, 8), V(x, y + 17, z - 16), rgb(64, 62, 66), Enum.Material.Rock)
  novo(pai, V(12, 14, 2), V(x, y + 7, z - 18), rgb(8, 8, 10), Enum.Material.SmoothPlastic)
  local ly = chaoRay(x + 13, z + 7)
  local lava = novo(pai, V(0.6, 15, 15), V(x + 13, ly + 0.3, z + 7), rgb(255, 90, 20), Enum.Material.Neon, CYL, CFrame.Angles(0, 0, math.pi / 2))
  lava.CanCollide = false
  local fl = Instance.new("Fire", lava); fl.Size = 5; fl.Heat = 4
  local ll = Instance.new("PointLight", lava); ll.Color = rgb(255, 110, 40); ll.Range = 40; ll.Brightness = 1.6
  for i = 1, 26 do
    local a, r = rng:NextNumber(0, 6.28), rng:NextNumber(0, 7)
    local px, pz = x - 13 + math.cos(a) * r, z + 8 + math.sin(a) * r
    local m = novo(pai, V(1.1, 0.35, 1.1), V(px, chaoRay(px, pz) + 0.3, pz), rgb(255, 200, 40), Enum.Material.Metal, CYL,
      CFrame.Angles(rng:NextNumber(0, 1), 0, math.pi / 2))
    m.CanCollide = false
  end
  local sk = novo(pai, V(3, 2.6, 3.4), V(x - 4, chaoRay(x - 4, z + 14) + 1.2, z + 14), rgb(235, 228, 205), Enum.Material.SmoothPlastic, BALL)
  for i = 1, 5 do
    novo(pai, V(0.6, 0.6, 6), V(x - 18 + i * 2, chaoRay(x, z + 12) + 1, z + 15), rgb(235, 228, 205), Enum.Material.SmoothPlastic,
      nil, CFrame.Angles(0, 0, 0.9)).CanCollide = false
  end
  for i = 1, 7 do
    local a = rng:NextNumber(0, 6.28)
    arvore(pai, x + math.cos(a) * rng:NextNumber(28, 50), z + math.sin(a) * rng:NextNumber(28, 50), "morta", 1.1)
  end
end

local function decorUnicornio(pai, x, z)
  for i = 1, 40 do
    local a = i / 40 * math.pi * 2
    flor(pai, x + math.cos(a) * 15, z + math.sin(a) * 15)
    flor(pai, x + math.cos(a) * 12, z + math.sin(a) * 12)
  end
  for i = 1, 7 do
    local a = i / 7 * math.pi * 2 + 0.3
    local px, pz = x + math.cos(a) * 22, z + math.sin(a) * 22
    arvore(pai, px, pz, "betula", 1.2)
  end
  for i = 1, 8 do
    local a = i / 8 * math.pi * 2
    local px, pz = x + math.cos(a) * 9, z + math.sin(a) * 9
    local c = novo(pai, V(1.6, 5 + (i % 3) * 2, 1.6), V(px, chaoRay(px, pz) + 3, pz), i % 2 == 0 and rgb(255, 150, 230) or rgb(130, 230, 255),
      Enum.Material.Neon, nil, CFrame.Angles(rng:NextNumber(-0.2, 0.2), a, rng:NextNumber(-0.2, 0.2)))
    c.Transparency = 0.2
    c.CanCollide = false
    local l = Instance.new("PointLight", c); l.Color = c.Color; l.Range = 18; l.Brightness = 1.2
    registrarLuz(c, l)
  end
  local py = chaoRay(x - 4, z + 4)
  local lagoa = novo(pai, V(0.5, 10, 10), V(x - 4, py + 0.25, z + 4), rgb(140, 230, 255), Enum.Material.Glass, CYL, CFrame.Angles(0, 0, math.pi / 2))
  lagoa.Transparency = 0.35
  lagoa.CanCollide = false
  for _, s in ipairs({ -1, 1 }) do
    novo(pai, V(2, 14, 2), V(x + s * 7, chaoRay(x, z - 14) + 7, z - 14), rgb(245, 245, 250), Enum.Material.Marble)
  end
  novo(pai, V(18, 2, 2.4), V(x, chaoRay(x, z - 14) + 14, z - 14), rgb(245, 245, 250), Enum.Material.Marble)
end

local function decorFenix(pai, x, z)
  local y = chaoRay(x, z)
  novo(pai, V(1.6, 22, 22), V(x, y + 0.8, z), rgb(90, 86, 84), Enum.Material.Slate, CYL, CFrame.Angles(0, 0, math.pi / 2))
  novo(pai, V(1.6, 14, 14), V(x, y + 2.2, z), rgb(60, 56, 54), Enum.Material.Basalt, CYL, CFrame.Angles(0, 0, math.pi / 2))
  for i = 1, 4 do
    local a = i / 4 * math.pi * 2 + 0.78
    local px, pz = x + math.cos(a) * 11, z + math.sin(a) * 11
    local c = novo(pai, V(7, 2, 2), V(px, y + 3.5, pz), rgb(70, 66, 64), Enum.Material.Slate, CYL, CFrame.Angles(0, 0, math.pi / 2))
    local fire = novo(pai, V(1, 1, 1), V(px, y + 7.6, pz), rgb(255, 120, 30), Enum.Material.Neon, BALL)
    fire.CanCollide = false
    local f = Instance.new("Fire", fire); f.Size = 6; f.Heat = 6
    local l = Instance.new("PointLight", fire); l.Color = rgb(255, 140, 50); l.Range = 28; l.Brightness = 1.5
  end
  for i = 1, 6 do
    local a = rng:NextNumber(0, 6.28)
    local px, pz = x + math.cos(a) * rng:NextNumber(24, 44), z + math.sin(a) * rng:NextNumber(24, 44)
    arvore(pai, px, pz, "morta", 1.15)
  end
  local cz = novo(pai, V(1, 1, 1), V(x, y + 2, z), rgb(255, 120, 30), Enum.Material.Neon)
  cz.Transparency = 1
  local e = Instance.new("ParticleEmitter", cz)
  e.Rate = 14; e.Lifetime = NumberRange.new(3, 6); e.Speed = NumberRange.new(2, 6)
  e.SpreadAngle = Vector2.new(60, 60); e.Size = NumberSequence.new(0.35); e.LightEmission = 1
  e.Color = ColorSequence.new(rgb(255, 160, 50)); e.Acceleration = V(0, 3, 0)
end

local function decorGrifo(pai, x, z)
  for i = 1, 6 do
    local a = i / 6 * math.pi * 2
    local px, pz = x + math.cos(a) * rng:NextNumber(11, 17), z + math.sin(a) * rng:NextNumber(11, 17)
    local h = rng:NextNumber(20, 36)
    novo(pai, V(rng:NextNumber(5, 8), h, rng:NextNumber(5, 8)), V(px, chaoRay(px, pz) + h / 2 - 1, pz),
      rgb(112, 106, 100), Enum.Material.Rock, nil, CFrame.Angles(0, rng:NextNumber(0, 3), rng:NextNumber(-0.05, 0.05)))
    if i == 1 then
      local ty = chaoRay(px, pz) + h
      for k = 1, 8 do
        local b = k / 8 * math.pi * 2
        novo(pai, V(5, 0.8, 0.8), V(px + math.cos(b) * 3, ty + 0.5, pz + math.sin(b) * 3), COR_MAD, Enum.Material.Wood, CYL,
          CFrame.Angles(0, -b, 0)).CanCollide = false
      end
      for k = 1, 3 do
        novo(pai, V(1.3, 1.7, 1.3), V(px + (k - 2) * 1.2, ty + 1.2, pz), rgb(245, 240, 225), Enum.Material.SmoothPlastic, BALL).CanCollide = false
      end
    end
  end
  for i = 1, 30 do
    local a, r = rng:NextNumber(0, 6.28), rng:NextNumber(3, 22)
    local px, pz = x + math.cos(a) * r, z + math.sin(a) * r
    novo(pai, V(0.2, 0.1, 2.6), V(px, chaoRay(px, pz) + 0.2, pz), rgb(245, 240, 225), Enum.Material.Fabric,
      nil, CFrame.Angles(0, rng:NextNumber(0, 6.28), 0)).CanCollide = false
  end
  for i = 1, 8 do pedra(pai, x + rng:NextNumber(-24, 24), z + rng:NextNumber(-24, 24), 1.3) end
end

local function decorLobo(pai, x, z)
  for i = 1, 10 do
    local a = i / 10 * math.pi * 2
    local px, pz = x + math.cos(a) * 14, z + math.sin(a) * 14
    local py = chaoRay(px, pz)
    local h = rng:NextNumber(8, 11)
    local s = novo(pai, V(3, h, 1.8), V(px, py + h / 2 - 0.5, pz), rgb(100, 100, 108), Enum.Material.Rock, nil,
      CFrame.Angles(rng:NextNumber(-0.06, 0.06), -a + math.pi / 2, rng:NextNumber(-0.06, 0.06)))
    local runa = novo(pai, V(1.4, 2.6, 0.2), V(px, py + h * 0.55, pz), rgb(110, 170, 255), Enum.Material.Neon)
    runa.CFrame = s.CFrame * CFrame.new(0, h * 0.05, -0.95)
    runa.CanCollide = false
    runa.Transparency = 0.2
    local l = Instance.new("PointLight", runa); l.Color = runa.Color; l.Range = 14; l.Brightness = 1
    registrarLuz(runa, l)
  end
  local py = chaoRay(x, z)
  novo(pai, V(0.8, 10, 10), V(x, py + 0.4, z), rgb(130, 130, 140), Enum.Material.Marble, CYL, CFrame.Angles(0, 0, math.pi / 2))
  local lua = novo(pai, V(0.3, 7, 7), V(x, py + 0.9, z), rgb(150, 200, 255), Enum.Material.Neon, CYL, CFrame.Angles(0, 0, math.pi / 2))
  lua.CanCollide = false
  lua.Transparency = 0.4
  for i = 1, 8 do
    local a = rng:NextNumber(0, 6.28)
    arvore(pai, x + math.cos(a) * rng:NextNumber(26, 42), z + math.sin(a) * rng:NextNumber(26, 42), "pinheiro", 1.2)
  end
end

local DECOR = { dragao = decorDragao, unicornio = decorUnicornio, fenix = decorFenix, grifo = decorGrifo, lobo = decorLobo }

---------------------------------------------------------------- CABANA ABANDONADA
local aoPegarLenha, aoColherBagas   -- definidos na parte do jogo
local fogoCampo, fogoLobby, quadroLabel, padPronto

local function cabana(pai, cx, cz)
  local y = chaoRay(cx, cz)
  local W, D, H, E = 22, 16, 9, 1
  local mad = rgb(74, 54, 38)
  novo(pai, V(W, 1, D), V(cx, y + 0.5, cz), rgb(60, 44, 32), Enum.Material.WoodPlanks)
  novo(pai, V(W, H, E), V(cx, y + 1 + H / 2, cz - D / 2), mad, Enum.Material.WoodPlanks)
  novo(pai, V(E, H, D), V(cx - W / 2, y + 1 + H / 2, cz), mad, Enum.Material.WoodPlanks)
  novo(pai, V(E, H, D), V(cx + W / 2, y + 1 + H / 2, cz), mad, Enum.Material.WoodPlanks)
  novo(pai, V(8, H, E), V(cx - 7, y + 1 + H / 2, cz + D / 2), mad, Enum.Material.WoodPlanks)
  novo(pai, V(8, H, E), V(cx + 7, y + 1 + H / 2, cz + D / 2), mad, Enum.Material.WoodPlanks)
  novo(pai, V(6, 3.5, E), V(cx, y + 1 + H - 1.75, cz + D / 2), mad, Enum.Material.WoodPlanks)
  local h, w = 5, W / 2 + 1
  local L = math.sqrt(h * h + w * w)
  local th = math.atan2(h, w)
  for _, s in ipairs({ -1, 1 }) do
    local p = Instance.new("Part")
    p.Anchored = true
    p.Size = V(L, 0.6, D + 2)
    p.Color = rgb(52, 38, 28)
    p.Material = Enum.Material.Wood
    p.CFrame = CFrame.new(cx, y + 1 + H, cz) * CFrame.new(s * w / 2, h / 2, 0) * CFrame.Angles(0, 0, -s * th)
    p.Parent = pai
  end
  local lamp = novo(pai, V(1, 1.4, 1), V(cx - 7, y + 5, cz - 5), rgb(255, 170, 90), Enum.Material.Neon)
  lamp.CanCollide = false
  local l = Instance.new("PointLight", lamp)
  l.Color = rgb(255, 160, 80); l.Range = 20; l.Brightness = 1
  registrarLuz(lamp, l)
  novo(pai, V(5, 0.4, 3), V(cx + 6, y + 3, cz - 4), COR_MAD, Enum.Material.Wood)
  novo(pai, V(0.5, 2, 0.5), V(cx + 4, y + 2, cz - 3), COR_MAD, Enum.Material.Wood)
  novo(pai, V(0.5, 2, 0.5), V(cx + 8, y + 2, cz - 5), COR_MAD, Enum.Material.Wood)
  criarSuprimento(V(cx - 6, y + 2.5, cz - 5))
end

---------------------------------------------------------------- LOBBY
local function montarLobby()
  local c = LOBBY
  local y0 = chaoRay(c.X, c.Z)
  local madeira = rgb(105, 72, 48)
  local madeiraEscura = rgb(48, 38, 32)
  local pedraClara = rgb(112, 116, 116)
  local metal = rgb(42, 48, 54)
  local dourado = rgb(255, 190, 95)
  local azul = rgb(90, 190, 225)

  local function parte(sz, dx, dy, dz, cor, mat, forma)
    return novo(pastaLobby, sz, V(c.X + dx, y0 + dy, c.Z + dz), cor, mat, forma)
  end

  local function luzDecorativa(p, cor, alcance, brilho)
    p.CanCollide = false
    local l = Instance.new("PointLight")
    l.Color = cor
    l.Range = alcance
    l.Brightness = brilho
    l.Parent = p
    registrarLuz(p, l)
  end

  local function placaLobby(x, z, largura, titulo, corTexto)
    local gy = chaoRay(x, z)
    local p = novo(pastaLobby, V(largura, 4.2, 0.8), V(x, gy + 7.2, z),
      madeiraEscura, Enum.Material.WoodPlanks)
    textoNa(p, titulo, corTexto or rgb(255, 226, 175), Enum.Font.GothamBold)
    local moldura = novo(pastaLobby, V(largura + 1.2, 0.35, 1),
      V(x, gy + 9.45, z), dourado, Enum.Material.Metal)
    moldura.CanCollide = false
    return p
  end

  local function construirLoja(x, z, titulo, largura, profundidade, corLuz)
    local gy = chaoRay(x, z)
    local h = 13
    local function bloco(sz, dx, dy, dz, cor, mat)
      return novo(pastaLobby, sz, V(x + dx, gy + dy, z + dz), cor, mat)
    end

    bloco(V(largura, 1, profundidade), 0, 0.5, 0, pedraClara, Enum.Material.Slate)
    bloco(V(largura, h, 1.2), 0, h / 2 + 1, -profundidade / 2, madeira, Enum.Material.WoodPlanks)
    bloco(V(1.2, h, profundidade), -largura / 2, h / 2 + 1, 0, madeira, Enum.Material.WoodPlanks)
    bloco(V(1.2, h, profundidade), largura / 2, h / 2 + 1, 0, madeira, Enum.Material.WoodPlanks)
    bloco(V(1.2, h, profundidade), -largura / 2 + 3, h / 2 + 1, profundidade / 2, madeira, Enum.Material.WoodPlanks)
    bloco(V(1.2, h, profundidade), largura / 2 - 3, h / 2 + 1, profundidade / 2, madeira, Enum.Material.WoodPlanks)

    local vidro = bloco(V(largura - 8, 8, 0.45), 0, 6.2, profundidade / 2 - 0.15,
      corLuz, Enum.Material.Glass)
    vidro.Transparency = 0.38
    vidro.CanCollide = false

    bloco(V(largura + 5, 1.2, profundidade + 5), 0, h + 2, 0,
      metal, Enum.Material.Metal)
    bloco(V(largura + 2, 0.45, 1), 0, h + 2.8, profundidade / 2 + 2,
      dourado, Enum.Material.Neon).CanCollide = false

    local letreiro = novo(pastaLobby, V(largura - 5, 3.8, 0.8),
      V(x, gy + h + 1.1, z + profundidade / 2 + 0.65),
      madeiraEscura, Enum.Material.Wood)
    textoNa(letreiro, titulo, rgb(255, 226, 175), Enum.Font.GothamBold)

    for _, lado in ipairs({ -1, 1 }) do
      local pilar = novo(pastaLobby, V(1.4, h + 1, 1.4),
        V(x + lado * (largura / 2 - 2), gy + (h + 1) / 2 + 1, z + profundidade / 2),
        madeiraEscura, Enum.Material.Wood)
      local lamp = novo(pastaLobby, V(1.25, 1.25, 1.25),
        V(pilar.Position.X, gy + h + 2.4, z + profundidade / 2),
        corLuz, Enum.Material.Neon, Enum.PartType.Ball)
      luzDecorativa(lamp, corLuz, 18, 1)
    end
    -- Balcão visível dentro da loja; a fachada permanece aberta para o centro.
    bloco(V(largura - 12, 2, 3), 0, 2, profundidade / 2 - 5,
      madeira, Enum.Material.WoodPlanks)
    bloco(V(largura - 10, 0.35, 3.4), 0, 3.1, profundidade / 2 - 5,
      metal, Enum.Material.Metal)
  end

  -- Praça pavimentada: espaço central livre para os jogadores se reunirem.
  parte(V(132, 0.8, 124), 0, 0.1, 0, pedraClara, Enum.Material.Slate)
  for i = -5, 5 do
    parte(V(1.1, 0.12, 116), i * 11, 0.58, 0,
      i % 2 == 0 and rgb(145, 148, 145) or rgb(91, 99, 101), Enum.Material.Concrete).CanCollide = false
  end
  for i = -4, 4 do
    parte(V(126, 0.12, 0.8), 0, 0.59, i * 13,
      rgb(82, 91, 91), Enum.Material.Concrete).CanCollide = false
  end

  -- Spawn no lado de entrada da praça.
  local spawn = Instance.new("SpawnLocation")
  spawn.Name = "SpawnLobbyMDF"
  spawn.Anchored = true
  spawn.Size = V(12, 1, 12)
  spawn.Position = V(c.X, y0 + 1.1, c.Z + 34)
  spawn.Transparency = 1
  spawn.CanCollide = false
  spawn.Neutral = true
  spawn.Duration = 0
  spawn.Parent = pastaLobby

  -- Ponto de encontro central.
  fogoLobby = fogueira(pastaLobby, c.X, c.Z - 5, 1.35)
  for _, p in ipairs({ { -13, 1 }, { 13, 1 }, { -13, -17 }, { 13, -17 } }) do
    local bx, bz = c.X + p[1], c.Z + p[2]
    local by = chaoRay(bx, bz)
    novo(pastaLobby, V(10, 0.7, 3.2), V(bx, by + 2.2, bz), madeira, Enum.Material.WoodPlanks)
    for _, side in ipairs({ -1, 1 }) do
      novo(pastaLobby, V(0.7, 2.2, 3), V(bx + side * 4.2, by + 1.1, bz),
        madeiraEscura, Enum.Material.Wood)
    end
  end

  -- Três edifícios de serviço com fachadas distintas.
  construirLoja(c.X - 48, c.Z - 43, "CENTRAL DE CLASSES", 34, 25, rgb(115, 195, 235))
  construirLoja(c.X + 48, c.Z - 43, "SUPRIMENTOS", 32, 25, rgb(255, 190, 105))
  construirLoja(c.X - 48, c.Z + 43, "BESTIÁRIO", 30, 24, rgb(160, 220, 150))

  -- Letreiro principal e painel de orientação.
  local titulo = novo(pastaLobby, V(42, 6, 1.2),
    V(c.X, y0 + 19, c.Z - 77), madeiraEscura, Enum.Material.WoodPlanks)
  textoNa(titulo, "MISTÉRIOS DA FLORESTA", rgb(255, 226, 175), Enum.Font.GothamBold)
  local subtitulo = novo(pastaLobby, V(32, 2.4, 0.8),
    V(c.X, y0 + 14.2, c.Z - 77), metal, Enum.Material.Metal)
  textoNa(subtitulo, "ACAMPAMENTO DE EXPEDIÇÃO", rgb(160, 220, 235), Enum.Font.GothamBold)

  -- Painel de expedição e área de prontidão. Mantém as referências usadas
  -- pelo fluxo de partida existente no restante do script.
  local py = chaoRay(c.X + 31, c.Z + 34)
  local qx, qz = c.X + 31, c.Z + 34
  for _, side in ipairs({ -1, 1 }) do
    novo(pastaLobby, V(0.9, 12, 0.9), V(qx + side * 9, py + 6, qz),
      madeiraEscura, Enum.Material.Wood)
  end
  local quadro = novo(pastaLobby, V(18, 8, 0.8), V(qx, py + 9, qz),
    metal, Enum.Material.Metal)
  quadroLabel = textoNa(quadro, "EXPEDIÇÃO\nProntos: 0\nAguardando jogadores...",
    rgb(155, 225, 245), Enum.Font.GothamBold)

  local padX, padZ = c.X + 31, c.Z + 16
  local padY = chaoRay(padX, padZ)
  padPronto = novo(pastaLobby, V(0.7, 16, 16), V(padX, padY + 0.5, padZ),
    rgb(54, 63, 72), Enum.Material.Concrete, CYL, CFrame.Angles(0, 0, math.pi / 2))
  local aro = novo(pastaLobby, V(0.35, 17.2, 17.2), V(padX, padY + 0.42, padZ),
    azul, Enum.Material.Neon, CYL, CFrame.Angles(0, 0, math.pi / 2))
  aro.CanCollide = false
  local placaPronto = novo(pastaLobby, V(15, 3.2, 0.7),
    V(padX, padY + 4.2, padZ + 10), madeiraEscura, Enum.Material.Wood)
  textoNa(placaPronto, "ENTRAR NA EXPEDIÇÃO", rgb(170, 235, 255), Enum.Font.GothamBold)

  -- Caminho de pedra aberto ligando a praça à mata, sem portal ou barreira.
  for i = 0, 13 do
    local z = c.Z + 66 + i * 6
    local x = c.X + math.sin(i * 0.34) * 2.8
    local gy = chaoRay(x, z)
    local pedraTrilha = novo(pastaLobby, V(8, 0.35, 5.5), V(x, gy + 0.2, z),
      i % 2 == 0 and rgb(112, 108, 98) or rgb(88, 91, 88), Enum.Material.Slate)
    pedraTrilha.CFrame = pedraTrilha.CFrame * CFrame.Angles(0, math.rad((i % 3 - 1) * 6), 0)
  end
  placaLobby(c.X, c.Z + 145, 24, "TRILHA DA EXPEDIÇÃO", rgb(238, 215, 170))

  -- Postes baixos e iluminação quente contornando a praça.
  for _, pos in ipairs({
    { -62, -48 }, { 62, -48 }, { -62, 48 }, { 62, 48 },
    { -28, 58 }, { 28, 58 }, { -28, -58 }, { 28, -58 }
  }) do
    local x, z = c.X + pos[1], c.Z + pos[2]
    local gy = chaoRay(x, z)
    novo(pastaLobby, V(0.8, 5.5, 0.8), V(x, gy + 2.75, z),
      madeiraEscura, Enum.Material.Wood)
    local lamp = novo(pastaLobby, V(1.15, 1.15, 1.15), V(x, gy + 5.8, z),
      dourado, Enum.Material.Neon, Enum.PartType.Ball)
    luzDecorativa(lamp, dourado, 16, 0.8)
  end

  -- Pequeno cais junto ao lago, preservando a área natural.
  local lx0 = lagoLobby.x - 44
  for i = 0, 12 do
    local px = lx0 + i * 2.4
    novo(pastaLobby, V(2.2, 0.5, 6), V(px, 1.6, lagoLobby.z),
      madeira, Enum.Material.WoodPlanks)
    if i % 3 == 0 then
      for _, side in ipairs({ -1, 1 }) do
        vertical(pastaLobby, px, -6, lagoLobby.z + side * 2.8, 8.2, 0.8, madeiraEscura)
      end
    end
  end
  lampiao(pastaLobby, lx0 + 12 * 2.4, lagoLobby.z + 3, 8)

  -- Vegetação concentrada nas bordas, deixando a praça e os acessos livres.
  local n, tent = 0, 0
  while n < 78 and tent < 650 do
    tent = tent + 1
    local a, r = rng:NextNumber(0, 6.28), rng:NextNumber(78, 148)
    local x, z = c.X + math.cos(a) * r, c.Z + math.sin(a) * r
    local dl = math.sqrt((x - lagoLobby.x) ^ 2 + (z - lagoLobby.z) ^ 2)
    local h = terrenoY(x, z)
    local pertoPraca = math.abs(x - c.X) < 72 and math.abs(z - c.Z) < 70
    if dl > lagoLobby.r + 7 and h > NIVEL_AGUA + 1.5 and pendente(x, z) < 1.4
      and not pertoPraca then
      local sorte = rng:NextNumber()
      arvore(pastaLobby, x, z,
        sorte < 0.55 and "pinheiro" or (sorte < 0.82 and "carvalho" or "betula"),
        rng:NextNumber(0.9, 1.25))
      n = n + 1
    end
  end
  for i = 1, 28 do
    local a, r = rng:NextNumber(0, 6.28), rng:NextNumber(68, 142)
    local x, z = c.X + math.cos(a) * r, c.Z + math.sin(a) * r
    if terrenoY(x, z) > NIVEL_AGUA + 1.5 then pedra(pastaLobby, x, z) end
  end
  for i = 1, 34 do
    local a, r = rng:NextNumber(0, 6.28), rng:NextNumber(58, 140)
    local x, z = c.X + math.cos(a) * r, c.Z + math.sin(a) * r
    if terrenoY(x, z) > NIVEL_AGUA + 1.5 and pendente(x, z) < 1.2 then
      if i % 2 == 0 then arbusto(pastaLobby, x, z) else samambaia(pastaLobby, x, z) end
    end
  end
  for i = 1, 40 do
    local a, r = rng:NextNumber(0, 6.28), rng:NextNumber(55, 132)
    local x, z = c.X + math.cos(a) * r, c.Z + math.sin(a) * r
    if terrenoY(x, z) > NIVEL_AGUA + 1.5 and pendente(x, z) < 0.5 then flor(pastaLobby, x, z) end
  end

  -- Limites invisíveis do terreno do lobby.
  local b = LADO_LOBBY / 2 - 4
  for _, d in ipairs({ { 0, b }, { 0, -b }, { b, 0 }, { -b, 0 } }) do
    local horizontal = d[1] == 0
    local parede = novo(pastaLobby,
      horizontal and V(LADO_LOBBY, 120, 2) or V(2, 120, LADO_LOBBY),
      c + V(d[1], 60, d[2]), rgb(0, 0, 0))
    parede.Transparency = 1
  end
end
---------------------------------------------------------------- FLORESTA DA PARTIDA
local function montarFloresta()
  fogoCampo = fogueira(pastaFloresta, 0, 0, 1.2)
  fogoCampo.base:SetAttribute("Forca", 1)
  barraca(pastaFloresta, -17, 15, rgb(70, 95, 70), math.rad(70))
  barraca(pastaFloresta, 18, 13, rgb(120, 85, 55), math.rad(-70))
  barraca(pastaFloresta, 0, -22, rgb(75, 80, 105), math.rad(0))
  for _, p in ipairs({ { -24, 4 }, { 24, 2 }, { 0, 26 }, { 10, -12 } }) do lampiao(pastaFloresta, p[1], p[2], 10) end
  placa(pastaFloresta, V(0, chaoRay(0, 30), 30), "ACAMPAMENTO BASE", 14, 3, 0)

  cabana(pastaFloresta, CABANA.x, CABANA.z)

  for _, s in ipairs(SITIOS) do
    local sy = chaoRay(s.x, s.z)
    DECOR[s.id](pastaFloresta, s.x, s.z)
    local pl = placa(pastaFloresta, V(s.x * 0.86, chaoRay(s.x * 0.86, s.z * 0.86), s.z * 0.86), s.nome, 14, 3.4,
      math.atan2(-s.x, -s.z) + math.pi)
    spawnSelvagem(s.id, CFrame.new(s.x, sy, s.z) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0))
  end

  local function livre(raioTrilha, inclinacao)
    for _ = 1, 30 do
      local x = rng:NextNumber(-MET + 14, MET - 14)
      local z = rng:NextNumber(-MET + 14, MET - 14)
      local ok = math.sqrt(x * x + z * z) > 40 and terrenoY(x, z) > NIVEL_AGUA + 1.5
        and distTrilha(x, z) > raioTrilha and pendente(x, z) < inclinacao
      if ok then
        for _, l in ipairs(lagos) do
          if math.sqrt((x - l.x) ^ 2 + (z - l.z) ^ 2) < l.r + 6 then ok = false end
        end
      end
      if ok then
        for _, s in ipairs(SITIOS) do
          if math.sqrt((x - s.x) ^ 2 + (z - s.z) ^ 2) < s.r + 6 then ok = false end
        end
        if math.sqrt((x - CABANA.x) ^ 2 + (z - CABANA.z) ^ 2) < 22 then ok = false end
      end
      if ok then return x, z end
    end
  end

  for _ = 1, CONFIG.QTD_ARVORES do
    local x, z = livre(5.5, 1.5)
    if x then
      local s = rng:NextNumber()
      arvore(pastaFloresta, x, z, s < 0.42 and "pinheiro" or (s < 0.72 and "carvalho" or (s < 0.88 and "betula" or "morta")),
        rng:NextNumber(0.85, 1.3))
    end
  end
  for _ = 1, CONFIG.QTD_PEDRAS do local x, z = livre(2, 2); if x then pedra(pastaFloresta, x, z) end end
  for _ = 1, CONFIG.QTD_ARBUSTOS do local x, z = livre(2, 1.2); if x then arbusto(pastaFloresta, x, z) end end
  for _ = 1, CONFIG.QTD_SAMAMBAIAS do local x, z = livre(2, 1.0); if x then samambaia(pastaFloresta, x, z) end end
  for _ = 1, CONFIG.QTD_TRONCOS do local x, z = livre(4, 0.6); if x then tronco(pastaFloresta, x, z) end end
  for _ = 1, CONFIG.QTD_FLORES do local x, z = livre(1, 0.5); if x then flor(pastaFloresta, x, z) end end
  for _ = 1, CONFIG.QTD_COGUMELOS do local x, z = livre(1, 0.8); if x then cogumelo(pastaFloresta, x, z) end end
  for _ = 1, CONFIG.QTD_VAGALUMES do local x, z = livre(1, 1.2); if x then vagalume(pastaFloresta, x, z) end end

  for _ = 1, 16 do
    local x, z = livre(3, 0.8)
    if x then
      local centro, lista = arbusto(pastaFloresta, x, z, true)
      aoColherBagas(centro, lista)
    end
  end
  for _ = 1, 42 do
    local x, z = livre(1, 0.8)
    if x then aoPegarLenha(x, z) end
  end

  for _, d in ipairs({ { 0, MET }, { 0, -MET }, { MET, 0 }, { -MET, 0 } }) do
    local hz = d[1] == 0
    local m = novo(pastaFloresta, hz and V(T, 160, 2) or V(2, 160, T), V(d[1], 80, d[2]), rgb(0, 0, 0))
    m.Transparency = 1
  end
end

---------------------------------------------------------------- ILUMINA\u{C7}\u{C3}O / DIA E NOITE
local DIA = {
  Brightness = 2.7, Ambient = rgb(112, 120, 134), OutdoorAmbient = rgb(150, 160, 176),
  AtmColor = rgb(199, 215, 235), AtmDecay = rgb(165, 178, 198), Density = 0.26, Haze = 1.1,
  Contrast = 0.06, Saturation = 0.08, Tint = rgb(255, 250, 240),
}
local NOITE = {
  Brightness = 0.9, Ambient = rgb(52, 60, 88), OutdoorAmbient = rgb(70, 80, 110),
  AtmColor = rgb(100, 112, 145), AtmDecay = rgb(60, 70, 98), Density = 0.34, Haze = 1.9,
  Contrast = 0.1, Saturation = -0.08, Tint = rgb(215, 228, 255),
}
local atm, cc, bloom
local luzesLigadas = nil

local function prepararLuz()
  for _, v in ipairs(Lighting:GetChildren()) do
    if v:IsA("Atmosphere") or v:IsA("ColorCorrectionEffect") or v:IsA("BloomEffect") or v:IsA("SunRaysEffect") then
      v:Destroy()
    end
  end
  atm = Instance.new("Atmosphere", Lighting); atm.Offset = 0.25; atm.Glare = 0
  cc = Instance.new("ColorCorrectionEffect", Lighting)
  bloom = Instance.new("BloomEffect", Lighting); bloom.Size = 22; bloom.Threshold = 1.6
  local sr = Instance.new("SunRaysEffect", Lighting); sr.Intensity = 0.05; sr.Spread = 0.6
  Lighting.GlobalShadows = true
  Lighting.EnvironmentDiffuseScale = 0.7
  Lighting.EnvironmentSpecularScale = 0.5
end

local function mix(a, b, t) return a + (b - a) * t end

local function aplicarLuz(hora)
  Lighting.ClockTime = hora
  local sol = math.sin((hora - 6) / 24 * 2 * math.pi)
  local f = math.clamp(sol * 1.6 + 0.35, 0, 1)
  Lighting.Brightness = mix(NOITE.Brightness, DIA.Brightness, f)
  Lighting.Ambient = NOITE.Ambient:Lerp(DIA.Ambient, f)
  Lighting.OutdoorAmbient = NOITE.OutdoorAmbient:Lerp(DIA.OutdoorAmbient, f)
  atm.Color = NOITE.AtmColor:Lerp(DIA.AtmColor, f)
  atm.Decay = NOITE.AtmDecay:Lerp(DIA.AtmDecay, f)
  atm.Density = mix(NOITE.Density, DIA.Density, f)
  atm.Haze = mix(NOITE.Haze, DIA.Haze, f)
  cc.Contrast = mix(NOITE.Contrast, DIA.Contrast, f)
  cc.Saturation = mix(NOITE.Saturation, DIA.Saturation, f)
  cc.TintColor = NOITE.Tint:Lerp(DIA.Tint, f)
  bloom.Intensity = mix(0.45, 0.2, f)
  local noite = f < 0.5
  if noite ~= luzesLigadas then
    luzesLigadas = noite
    for _, it in ipairs(luzesNoite) do it.luz.Enabled = noite end
    for _, e in ipairs(vagaPartes) do e.Enabled = noite end
  end
end

---------------------------------------------------------------- ESTADO DO JOGO
local estado = {
  fase = "lobby", noite = 0, hora = CONFIG.HORA_LOBBY, combustivel = 100,
  contagem = 0, prontos = {}, jogadores = {}, emNoite = false, ultimoSpawn = 0,
}
local inimigos = {}      -- [model] = { hum, root, ataque }
local pets = {}          -- [player] = { {tipo, modelo, slot, usada} }
local selvagens = {}     -- lista de { modelo, base, voa, tipo, fase }
local suprimentos = {}
local huds = {}

---------------------------------------------------------------- HUD
local function criarHUD(plr)
  local gui = Instance.new("ScreenGui")
  gui.Name = "HUD"
  gui.ResetOnSpawn = false
  gui.Parent = plr:WaitForChild("PlayerGui")
  local function caixa(pos, tam, anc, transp)
    local f = Instance.new("Frame", gui)
    f.Position = pos; f.Size = tam; f.AnchorPoint = anc
    f.BackgroundColor3 = rgb(18, 20, 24); f.BackgroundTransparency = transp or 0.4
    f.BorderSizePixel = 0
    Instance.new("UICorner", f).CornerRadius = UDim.new(0, 8)
    return f
  end
  local function texto(pai, pos, tam, sz, cor)
    local t = Instance.new("TextLabel", pai)
    t.BackgroundTransparency = 1; t.Position = pos; t.Size = tam
    t.TextScaled = true; t.Font = Enum.Font.GothamBold; t.TextColor3 = cor or rgb(255, 255, 255)
    t.Text = ""
    return t
  end
  local topo = caixa(UDim2.new(0.5, 0, 0, 8), UDim2.new(0, 250, 0, 52), Vector2.new(0.5, 0))
  local tempo = texto(topo, UDim2.new(0, 6, 0, 4), UDim2.new(1, -12, 0, 24))
  local fundo = Instance.new("Frame", topo)
  fundo.Position = UDim2.new(0, 10, 0, 34); fundo.Size = UDim2.new(1, -20, 0, 10)
  fundo.BackgroundColor3 = rgb(50, 50, 55); fundo.BorderSizePixel = 0
  local barra = Instance.new("Frame", fundo)
  barra.Size = UDim2.new(1, 0, 1, 0); barra.BackgroundColor3 = rgb(255, 150, 50); barra.BorderSizePixel = 0
  local inv = caixa(UDim2.new(0, 10, 1, -14), UDim2.new(0, 190, 0, 60), Vector2.new(0, 1))
  local invT = texto(inv, UDim2.new(0, 8, 0, 4), UDim2.new(1, -16, 1, -8))
  invT.TextXAlignment = Enum.TextXAlignment.Left
  local msgF = caixa(UDim2.new(0.5, 0, 0.2, 0), UDim2.new(0, 440, 0, 46), Vector2.new(0.5, 0.5), 0.3)
  local msg = texto(msgF, UDim2.new(0, 8, 0, 4), UDim2.new(1, -16, 1, -8))
  msgF.Visible = false
  local petF = caixa(UDim2.new(1, -10, 0.45, 0), UDim2.new(0, 190, 0, 70), Vector2.new(1, 0.5))
  local petT = texto(petF, UDim2.new(0, 8, 0, 4), UDim2.new(1, -16, 1, -8))
  petT.TextXAlignment = Enum.TextXAlignment.Left
  petF.Visible = false
  huds[plr] = { gui = gui, topo = topo, tempo = tempo, barra = barra, inv = inv, invT = invT, msgF = msgF, msg = msg,
    petF = petF, petT = petT, token = 0 }
end

local function avisar(plr, txt)
  local h = huds[plr]
  if not h then return end
  h.token = h.token + 1
  local t = h.token
  h.msg.Text = txt
  h.msgF.Visible = true
  task.delay(3.5, function()
    if huds[plr] and huds[plr].token == t then huds[plr].msgF.Visible = false end
  end)
end

local function avisarTodos(txt)
  for plr in pairs(estado.jogadores) do avisar(plr, txt) end
end

local function atualizarHUD()
  for plr, h in pairs(huds) do
    local emPartida = estado.fase == "partida" and estado.jogadores[plr]
    h.topo.Visible = emPartida and true or false
    h.inv.Visible = emPartida and true or false
    if emPartida then
      local hh = math.floor(estado.hora)
      local mm = math.floor((estado.hora - hh) * 60 / 10) * 10
      h.tempo.Text = string.format("Noite %d  -  %02d:%02d", math.max(estado.noite, 1), hh, mm)
      h.barra.Size = UDim2.new(math.clamp(estado.combustivel / 100, 0, 1), 0, 1, 0)
      h.invT.Text = string.format("Lenha: %d\nFrutas: %d", plr:GetAttribute("Lenha") or 0, plr:GetAttribute("Frutas") or 0)
      local lista = pets[plr]
      if lista and #lista > 0 then
        local s = "Criaturas:"
        for _, p in ipairs(lista) do s = s .. "\n" .. CRIATURAS[p.tipo].nome end
        h.petT.Text = s
        h.petF.Size = UDim2.new(0, 190, 0, 28 + #lista * 22)
        h.petF.Visible = true
      else
        h.petF.Visible = false
      end
    else
      h.petF.Visible = false
    end
  end
end

---------------------------------------------------------------- PERSONAGEM
local function chaoCampo(dx, dz)
  return V(dx, chaoRay(dx, dz) + 4, dz)
end

local function darTocha(plr)
  local bp = plr:FindFirstChildOfClass("Backpack")
  if not bp or bp:FindFirstChild("Tocha") then return end
  local tool = Instance.new("Tool")
  tool.Name = "Tocha"
  tool.ToolTip = "Toque para queimar as Sombras"
  tool.GripPos = V(0, -1.2, 0)
  local h = Instance.new("Part")
  h.Name = "Handle"
  h.Size = V(0.6, 3.2, 0.6)
  h.Color = COR_MAD
  h.Material = Enum.Material.Wood
  h.Parent = tool
  local f = Instance.new("Fire", h); f.Size = 4; f.Heat = 5; f.Color = rgb(255, 150, 40)
  local l = Instance.new("PointLight", h); l.Color = rgb(255, 170, 90); l.Range = 22; l.Brightness = 1.4
  local ultimo = 0
  tool.Activated:Connect(function()
    if os.clock() - ultimo < 0.55 then return end
    ultimo = os.clock()
    local char = plr.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    for m, d in pairs(inimigos) do
      if d.root.Parent then
        local off = d.root.Position - hrp.Position
        if off.Magnitude < 10 and off.Unit:Dot(hrp.CFrame.LookVector) > 0.1 then
          d.hum:TakeDamage(32)
        end
      end
    end
  end)
  tool.Parent = bp
end

local lobbyPos = function() return V(LOBBY.X, chaoRay(LOBBY.X, LOBBY.Z + 22) + 4, LOBBY.Z + 22) end

local ligarMorte

local function carregar(plr, destino)
  if not plr.Parent then return end
  plr:LoadCharacter()
  local char = plr.Character or plr.CharacterAdded:Wait()
  local hrp = char:WaitForChild("HumanoidRootPart", 5)
  if not hrp then return end
  task.wait(0.1)
  if destino == "campo" then
    char:PivotTo(CFrame.new(chaoCampo(math.random(-8, 8), math.random(12, 20))))
    darTocha(plr)
  else
    char:PivotTo(CFrame.new(lobbyPos() + V(math.random(-6, 6), 0, math.random(-3, 3))))
  end
  ligarMorte(plr, char)
end

---------------------------------------------------------------- RECURSOS
aoPegarLenha = function(x, z)
  local m, pr = lenhaPickup(x, z)
  pr.Triggered:Connect(function(plr)
    if estado.fase ~= "partida" or not estado.jogadores[plr] then return end
    plr:SetAttribute("Lenha", (plr:GetAttribute("Lenha") or 0) + 1)
    m:Destroy()
    task.delay(75, function() aoPegarLenha(x, z) end)
  end)
end

aoColherBagas = function(centro, lista)
  local pr = Instance.new("ProximityPrompt", centro)
  pr.ActionText = "Colher frutas"; pr.ObjectText = "Frutinhas vermelhas"
  pr.HoldDuration = 0.8; pr.MaxActivationDistance = 10; pr.RequiresLineOfSight = false
  pr.Triggered:Connect(function(plr)
    if estado.fase ~= "partida" or not estado.jogadores[plr] then return end
    plr:SetAttribute("Frutas", (plr:GetAttribute("Frutas") or 0) + 2)
    pr.Enabled = false
    for _, b in ipairs(lista) do b.Transparency = 1 end
    task.delay(90, function()
      pr.Enabled = true
      for _, b in ipairs(lista) do b.Transparency = 0 end
    end)
  end)
end

criarSuprimento = function(pos)
  local caixa = novo(pastaFloresta, V(3, 3, 3), pos, COR_MAD, Enum.Material.WoodPlanks)
  local pr = Instance.new("ProximityPrompt", caixa)
  pr.ActionText = "Abrir caixa"; pr.ObjectText = "Suprimentos"
  pr.HoldDuration = 1; pr.MaxActivationDistance = 10; pr.RequiresLineOfSight = false
  local item = { pr = pr }
  pr.Triggered:Connect(function(plr)
    if estado.fase ~= "partida" or not estado.jogadores[plr] then return end
    plr:SetAttribute("Lenha", (plr:GetAttribute("Lenha") or 0) + 3)
    plr:SetAttribute("Frutas", (plr:GetAttribute("Frutas") or 0) + 4)
    pr.Enabled = false
    avisar(plr, "Voc\u{EA} achou 3 lenhas e 4 frutas!")
  end)
  table.insert(suprimentos, item)
end

---------------------------------------------------------------- CRIATURAS: DOMESTICAR E SEGUIR
local function temPet(plr, tipo)
  for _, p in ipairs(pets[plr] or {}) do
    if p.tipo == tipo then return p end
  end
end

local function domesticar(plr, entrada)
  if estado.fase ~= "partida" or not estado.jogadores[plr] or entrada.tomada then return end
  local cr = CRIATURAS[entrada.tipo]
  pets[plr] = pets[plr] or {}
  if #pets[plr] >= 2 then avisar(plr, "Voc\u{EA} j\u{E1} tem 2 criaturas!") return end
  local frutas = plr:GetAttribute("Frutas") or 0
  if frutas < cr.custo then
    avisar(plr, string.format("%s quer %d frutas (voc\u{EA} tem %d)", cr.nome, cr.custo, frutas))
    return
  end
  plr:SetAttribute("Frutas", frutas - cr.custo)
  entrada.tomada = true
  for i, e in ipairs(selvagens) do if e == entrada then table.remove(selvagens, i) break end end
  local pr = entrada.modelo.PrimaryPart:FindFirstChildOfClass("ProximityPrompt")
  if pr then pr:Destroy() end
  local slot = (#pets[plr] % 2 == 0) and 1 or -1
  table.insert(pets[plr], { tipo = entrada.tipo, modelo = entrada.modelo, slot = slot, voa = cr.voa, usada = false })
  avisar(plr, cr.nome .. " domesticado! " .. cr.buff)
  task.delay(CONFIG.RESPAWN_CRIATURA, function()
    if estado.fase == "partida" then spawnSelvagem(entrada.tipo, entrada.base) end
  end)
end

spawnSelvagem = function(tipo, cf)
  local cr = CRIATURAS[tipo]
  local m = novoModeloCriatura(tipo)
  m.Parent = pastaDinamica
  local entrada = { modelo = m, base = cf, voa = cr.voa, tipo = tipo, fase = rng:NextNumber(0, 6) }
  m:PivotTo(cf * CFrame.new(0, 4 + cr.voa, 0))
  local pr = Instance.new("ProximityPrompt", m.PrimaryPart)
  pr.ActionText = "Domesticar (" .. cr.custo .. " frutas)"
  pr.ObjectText = cr.nome
  pr.HoldDuration = 2.5
  pr.MaxActivationDistance = 18
  pr.RequiresLineOfSight = false
  pr.Triggered:Connect(function(plr) domesticar(plr, entrada) end)
  table.insert(selvagens, entrada)
  return entrada
end

local function limparPets()
  for plr, lista in pairs(pets) do
    for _, p in ipairs(lista) do p.modelo:Destroy() end
  end
  pets = {}
end

RunService.Heartbeat:Connect(function(dt)
  local t = os.clock()
  for _, e in ipairs(selvagens) do
    local oscil = math.sin(t * 1.4 + e.fase) * (e.voa > 0 and 0.5 or 0.12)
    e.modelo:PivotTo(e.base * CFrame.new(0, 4 + e.voa + oscil, 0))
  end
  local a = 1 - math.exp(-dt * 6)
  for plr, lista in pairs(pets) do
    local char = plr.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if hrp then
      for _, p in ipairs(lista) do
        local alvo = CFrame.new(hrp.Position) * hrp.CFrame.Rotation * CFrame.new(p.slot * 8, -3 + 4 + p.voa + math.sin(t * 2 + p.slot) * 0.3, 8)
        local atual = p.modelo:GetPivot()
        if (atual.Position - alvo.Position).Magnitude > 70 then
          p.modelo:PivotTo(alvo)
        else
          p.modelo:PivotTo(atual:Lerp(alvo, a))
        end
      end
    end
  end
end)

---------------------------------------------------------------- INIMIGOS: AS SOMBRAS
local function criarSombra(pos)
  local m = Instance.new("Model")
  m.Name = "Sombra"
  local root = Instance.new("Part")
  root.Name = "HumanoidRootPart"
  root.Size = V(3.2, 5.6, 2)
  root.Color = rgb(14, 12, 22)
  root.Material = Enum.Material.SmoothPlastic
  root.Transparency = 0.1
  root.CFrame = CFrame.new(pos)
  root.Parent = m
  local function anexo(tam, off, cor, mat, forma)
    local p = Instance.new("Part")
    p.Size = tam; p.Color = cor; p.Material = mat or Enum.Material.SmoothPlastic
    p.Shape = forma or Enum.PartType.Block
    p.CanCollide = false; p.Massless = true
    p.CFrame = root.CFrame * CFrame.new(off)
    p.Parent = m
    local w = Instance.new("WeldConstraint")
    w.Part0 = root; w.Part1 = p; w.Parent = p
    return p
  end
  anexo(V(3.4, 3.4, 3.4), V(0, 4.2, 0), rgb(10, 8, 16), nil, Enum.PartType.Ball)
  for _, s in ipairs({ -1, 1 }) do
    anexo(V(0.7, 0.7, 0.7), V(s * 0.8, 4.5, -1.5), rgb(255, 40, 40), Enum.Material.Neon, Enum.PartType.Ball)
    anexo(V(1, 5.2, 1), V(s * 2.3, 0.4, -0.6), rgb(14, 12, 22))
  end
  local hum = Instance.new("Humanoid")
  hum.HipHeight = 0
  hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
  local n = math.min(math.max(estado.noite - 1, 0), 6)
  hum.MaxHealth = 45 + n * 10
  hum.Health = hum.MaxHealth
  hum.WalkSpeed = math.min(10 + n * 1.2, 17)
  hum.Parent = m
  m.PrimaryPart = root
  m.Parent = pastaDinamica
  pcall(function() root:SetNetworkOwner(nil) end)
  inimigos[m] = { hum = hum, root = root, ataque = 0 }
  hum.Died:Connect(function()
    inimigos[m] = nil
    task.delay(1.2, function() if m.Parent then m:Destroy() end end)
  end)
end

local function spawnSombra()
  for _ = 1, 10 do
    local a, r = rng:NextNumber(0, 6.28), rng:NextNumber(105, 150)
    local x, z = math.cos(a) * r, math.sin(a) * r
    if math.abs(x) < MET - 24 and math.abs(z) < MET - 24 and terrenoY(x, z) > NIVEL_AGUA + 1.5 and pendente(x, z) < 1.3 then
      criarSombra(V(x, chaoRay(x, z) + 3.5, z))
      return
    end
  end
end

local function limparInimigos()
  for m in pairs(inimigos) do if m.Parent then m:Destroy() end end
  inimigos = {}
end

local function contarInimigos()
  local n = 0
  for _ in pairs(inimigos) do n = n + 1 end
  return n
end

local function alvoMaisPerto(pos)
  local melhor, md, mh
  for plr in pairs(estado.jogadores) do
    local char = plr.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hrp and hum and hum.Health > 0 then
      local d = (hrp.Position - pos).Magnitude
      if not md or d < md then melhor, md, mh = hrp, d, hum end
    end
  end
  return melhor, md, mh
end

task.spawn(function()
  while true do
    task.wait(0.25)
    for m, d in pairs(inimigos) do
      if not m.Parent or d.hum.Health <= 0 then
        inimigos[m] = nil
      else
        local pos = d.root.Position
        local hrp, dist, hum = alvoMaisPerto(pos)
        if hrp and dist < 170 then
          d.hum:MoveTo(hrp.Position)
          if dist < 6 and os.clock() - d.ataque > 1.2 then
            d.ataque = os.clock()
            hum:TakeDamage(math.min(18, 8 + math.max(0, estado.noite - 1) * 2) * (estado.combustivel <= 0 and 1.4 or 1))
          end
        else
          d.hum:MoveTo(V(0, pos.Y, 0))
        end
        if d.root.AssemblyLinearVelocity.Magnitude < 1.2 then d.hum.Jump = true end
        if estado.combustivel > 0 and V(pos.X, 0, pos.Z).Magnitude < 20 then
          d.hum:TakeDamage(7)
        end
      end
    end
  end
end)

---------------------------------------------------------------- PODERES DAS CRIATURAS
task.spawn(function()
  while true do
    task.wait(1)
    if estado.fase == "partida" then
      for plr, lista in pairs(pets) do
        local char = plr.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum and hum.Health > 0 then
          local veloz = false
          for _, p in ipairs(lista) do
            local pos = p.modelo:GetPivot().Position
            if p.tipo == "unicornio" and hum.Health < hum.MaxHealth then
              hum.Health = math.min(hum.MaxHealth, hum.Health + 4)
            elseif p.tipo == "lobo" then
              for _, d in pairs(inimigos) do
                if (d.root.Position - pos).Magnitude < 16 then d.hum:TakeDamage(16) end
              end
            elseif p.tipo == "dragao" then
              local boca = p.modelo:FindFirstChild("Boca")
              local sopro = boca and boca:FindFirstChild("Sopro")
              local algum = false
              for _, d in pairs(inimigos) do
                if (d.root.Position - pos).Magnitude < 30 then
                  d.hum:TakeDamage(24)
                  algum = true
                end
              end
              if sopro then sopro.Enabled = algum end
            elseif p.tipo == "grifo" then
              veloz = true
            end
          end
          hum.WalkSpeed = veloz and 24 or 16
        end
      end
    end
  end
end)

---------------------------------------------------------------- MORTE E RENASCIMENTO
ligarMorte = function(plr, char)
  local hum = char:FindFirstChildOfClass("Humanoid")
  if not hum then return end
  hum.Died:Connect(function()
    if estado.fase ~= "partida" or not estado.jogadores[plr] then
      task.delay(3, function()
        if plr.Parent and not (estado.fase == "partida" and estado.jogadores[plr]) then carregar(plr, "lobby") end
      end)
      return
    end
    local f = temPet(plr, "fenix")
    if f and not f.usada then
      f.usada = true
      avisar(plr, "A F\u{EA}nix vai te reviver...")
      task.delay(2.5, function()
        if estado.fase == "partida" and estado.jogadores[plr] and plr.Parent then
          for i, p in ipairs(pets[plr] or {}) do
            if p == f then table.remove(pets[plr], i) break end
          end
          f.modelo:Destroy()
          carregar(plr, "campo")
          avisar(plr, "A F\u{EA}nix te reviveu!")
        end
      end)
    else
      estado.jogadores[plr] = nil
      for _, p in ipairs(pets[plr] or {}) do p.modelo:Destroy() end
      pets[plr] = nil
      avisar(plr, "Voc\u{EA} caiu... voltando ao lobby")
      task.delay(4, function() if plr.Parent then carregar(plr, "lobby") end end)
    end
  end)
end

---------------------------------------------------------------- FLUXO DA PARTIDA
local function atualizarFogo()
  local f = math.clamp(estado.combustivel / 100, 0, 1)
  fogoCampo.fogo.Enabled = estado.combustivel > 0
  fogoCampo.fogo.Size = fogoCampo.tam * (0.45 + 0.55 * f)
  fogoCampo.luz.Range = 16 + 34 * f
  fogoCampo.base:SetAttribute("Forca", estado.combustivel > 0 and (0.4 + 0.6 * f) or 0.1)
end

local function avisarGeral(txt)
  for plr in pairs(huds) do avisar(plr, txt) end
end

local function fimPartida(vitoria, texto)
  if estado.fase ~= "partida" then return end
  estado.fase = "fim"
  avisarGeral(texto)
  task.delay(6, function()
    limparInimigos()
    limparPets()
    for _, e in ipairs(selvagens) do e.modelo:Destroy() end
    selvagens = {}
    local lista = {}
    for plr in pairs(estado.jogadores) do table.insert(lista, plr) end
    estado.jogadores = {}
    for _, plr in ipairs(lista) do task.spawn(carregar, plr, "lobby") end
    estado.fase = "lobby"
    estado.hora = CONFIG.HORA_LOBBY
    aplicarLuz(estado.hora)
  end)
end

local function iniciarPartida()
  estado.jogadores = {}
  for plr in pairs(estado.prontos) do
    if plr.Parent then estado.jogadores[plr] = true end
  end
  estado.prontos = {}
  if next(estado.jogadores) == nil then return false end
  limparPets()
  limparInimigos()
  for _, e in ipairs(selvagens) do e.modelo:Destroy() end
  selvagens = {}
  for _, s in ipairs(SITIOS) do
    spawnSelvagem(s.id, CFrame.new(s.x, chaoRay(s.x, s.z), s.z) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0))
  end
  for _, it in ipairs(suprimentos) do it.pr.Enabled = true end
  estado.noite, estado.hora, estado.combustivel, estado.emNoite = 0, 8, 100, false
  atualizarFogo()
  for plr in pairs(estado.jogadores) do
    plr:SetAttribute("Lenha", 2)
    plr:SetAttribute("Frutas", 2)
  end
  estado.fase = "partida"
  for plr in pairs(estado.jogadores) do task.spawn(carregar, plr, "campo") end
  task.delay(1.5, function()
    avisarTodos("A expedi\u{E7}\u{E3}o come\u{E7}ou! Junte lenha e frutas antes do anoitecer.")
  end)
  return true
end

local function tickPartida(dt)
  estado.hora = (estado.hora + 24 / CONFIG.DURACAO_DIA_SEG * dt) % 24
  local noite = estado.hora >= 18 or estado.hora < 6
  if noite and not estado.emNoite then
    estado.emNoite = true
    estado.noite = estado.noite + 1
    avisarTodos("Noite " .. estado.noite .. " come\u{E7}ou! Mantenha a fogueira acesa!")
  elseif not noite and estado.emNoite then
    estado.emNoite = false
    limparInimigos()
    avisarTodos("Amanheceu! Voc\u{EA} sobreviveu \u{E0} noite " .. estado.noite .. ".")
    for plr in pairs(estado.jogadores) do
      local h = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
      if h and h.Health > 0 then h.Health = h.MaxHealth end
    end
  end
  aplicarLuz(estado.hora)
  estado.combustivel = math.max(0, estado.combustivel - (noite and 0.9 or 0.35) * dt)
  atualizarFogo()
  if noite then
    local np = 0
    for _ in pairs(estado.jogadores) do np = np + 1 end
    local nivel = math.min(math.max(estado.noite - 1, 0), 4)
    local cap = math.min(10, 3 + nivel + 2 * (np - 1) + (estado.combustivel <= 0 and 2 or 0))
    local intervalo = math.max(2.8, 5 - nivel * 0.45)
    if os.clock() - estado.ultimoSpawn > intervalo and contarInimigos() < cap then
      estado.ultimoSpawn = os.clock()
      spawnSombra()
    end
  end
  if next(estado.jogadores) == nil then
    fimPartida(false, "A expedi\u{E7}\u{E3}o falhou... A floresta venceu desta vez.")
  end
end

local function textoQuadro()
  local n = 0
  for plr in pairs(estado.prontos) do if plr.Parent then n = n + 1 end end
  if estado.fase == "lobby" then
    return "EXPEDI\u{C7}\u{C3}O\nProntos: " .. n .. "\nFique no c\u{ED}rculo e toque no bot\u{E3}o"
  elseif estado.fase == "contagem" then
    return "Partindo em " .. math.ceil(estado.contagem) .. "s\nProntos: " .. n
  elseif estado.fase == "partida" then
    return "Expedi\u{E7}\u{E3}o em andamento\nNoite " .. math.max(estado.noite, 1)
  end
  return "Expedi\u{E7}\u{E3}o encerrada..."
end

---------------------------------------------------------------- INICIAR TUDO
local function principal()
  local antigo = Workspace:FindFirstChild("MisteriosDaFloresta")
  if antigo then antigo:Destroy() end
  local base = Workspace:FindFirstChild("Baseplate")
  if base then base:Destroy() end
  for _, v in ipairs(Workspace:GetChildren()) do
    if v:IsA("SpawnLocation") then v:Destroy() end
  end
  Terrain:Clear()
  prepararLuz()
  aplicarLuz(CONFIG.HORA_LOBBY)
  Terrain.WaterColor = rgb(48, 118, 132)
  Terrain.WaterTransparency = 0.82
  Terrain.WaterReflectance = 0.35
  Terrain.WaterWaveSize = 0.15

  for _, s in ipairs(SITIOS) do
    plataforma(s.x, s.z, s.r)
    addTrilha(s.x, s.z)
  end
  plataforma(CABANA.x, CABANA.z, 16)
  addTrilha(CABANA.x, CABANA.z)

  escreverTerreno(0, 0, T, altura, matFloresta, "Gerando a floresta")
  escreverTerreno(LOBBY.X, LOBBY.Z, LADO_LOBBY, alturaLobby, matLobby, "Gerando o lobby")

  mapa.Parent = Workspace
  setStatus("Plantando \u{E1}rvores e montando a floresta...")
  montarFloresta()
  setStatus("Montando o lobby...")
  montarLobby()
  construindo = false
  luzesLigadas = nil
  aplicarLuz(CONFIG.HORA_LOBBY)

  local pf = Instance.new("ProximityPrompt", fogoCampo.base)
  pf.ActionText = "Alimentar fogueira"; pf.ObjectText = "Gasta 1 lenha"
  pf.HoldDuration = 0.4; pf.MaxActivationDistance = 16; pf.RequiresLineOfSight = false
  pf.Triggered:Connect(function(plr)
    if estado.fase ~= "partida" or not estado.jogadores[plr] then return end
    local l = plr:GetAttribute("Lenha") or 0
    if l < 1 then avisar(plr, "Voc\u{EA} precisa de lenha! Procure pela floresta.") return end
    plr:SetAttribute("Lenha", l - 1)
    estado.combustivel = math.min(100, estado.combustivel + 22)
    atualizarFogo()
  end)

  local pp = Instance.new("ProximityPrompt", padPronto)
  pp.ActionText = "Pronto para a expedi\u{E7}\u{E3}o"; pp.ObjectText = "Port\u{E3}o"
  pp.HoldDuration = 0.3; pp.MaxActivationDistance = 14; pp.RequiresLineOfSight = false
  pp.Triggered:Connect(function(plr)
    if estado.fase == "partida" or estado.fase == "fim" then
      avisar(plr, "Expedi\u{E7}\u{E3}o em andamento. Aguarde a pr\u{F3}xima!")
      return
    end
    estado.prontos[plr] = (not estado.prontos[plr]) or nil
    avisar(plr, estado.prontos[plr] and "Voc\u{EA} est\u{E1} pronto!" or "Voc\u{EA} saiu da fila.")
  end)

  local function entrar(plr)
    local classeInicial = obterClasse(ClassCatalog.StarterClass)
    plr:SetAttribute("MDF_Classe", ClassCatalog.StarterClass)
    plr:SetAttribute("MDF_CapacidadeMochila", classeInicial.BackpackCapacity)
    plr:SetAttribute("MDF_BonusVelocidade", classeInicial.WalkSpeedBonus)
    criarHUD(plr)
    task.spawn(carregar, plr, "lobby")
  end
  Players.PlayerAdded:Connect(entrar)
  for _, plr in ipairs(Players:GetPlayers()) do task.spawn(entrar, plr) end
  Players.PlayerRemoving:Connect(function(plr)
    estado.prontos[plr] = nil
    estado.jogadores[plr] = nil
    for _, p in ipairs(pets[plr] or {}) do p.modelo:Destroy() end
    pets[plr] = nil
    huds[plr] = nil
  end)

  local ultimoQ, ultimoH, horaLuz = 0, 0, -1
  print("Mist\u{E9}rios da Floresta: mapa pronto!")
  fecharStatus()
  while true do
    local dt = task.wait(0.1)
    if estado.fase == "lobby" or estado.fase == "contagem" then
      local n = 0
      for plr in pairs(estado.prontos) do
        if plr.Parent then n = n + 1 else estado.prontos[plr] = nil end
      end
      if horaLuz ~= CONFIG.HORA_LOBBY then
        horaLuz = CONFIG.HORA_LOBBY
        aplicarLuz(CONFIG.HORA_LOBBY)
      end
      if estado.fase == "lobby" then
        if n >= CONFIG.JOGADORES_MIN and n > 0 then
          estado.fase = "contagem"
          estado.contagem = CONFIG.TEMPO_CONTAGEM
        end
      elseif n == 0 then
        estado.fase = "lobby"
      else
        estado.contagem = estado.contagem - dt
        if estado.contagem <= 0 then
          horaLuz = -1
          if not iniciarPartida() then estado.fase = "lobby" end
        end
      end
    elseif estado.fase == "partida" then
      tickPartida(dt)
    end
    local agora = os.clock()
    if agora - ultimoQ > 0.5 and quadroLabel then
      ultimoQ = agora
      quadroLabel.Text = textoQuadro()
    end
    if agora - ultimoH > 0.3 then
      ultimoH = agora
      atualizarHUD()
    end
  end
end

local ok, err = xpcall(principal, function(e) return tostring(e) .. "\n" .. debug.traceback() end)
if not ok then
  setStatus("ERRO NO SCRIPT:\n" .. tostring(err), true)
  warn(err)
end
