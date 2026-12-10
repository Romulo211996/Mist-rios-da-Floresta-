--[[
    Mistérios da Floresta
    Protótipo 01: Clareira inicial

    Como usar:
    - Se o Studio Lite permitir criar um Script do servidor, coloque este
      conteúdo em um Script dentro de ServerScriptService.
    - Execute a experiência para gerar a clareira.
    - O script cria apenas peças básicas e não usa plugins ou serviços externos.

    Observação:
    - Confirme primeiro se a ferramenta Studio Lite permite inserir e executar
      Scripts. Se não permitir, use o guia de montagem manual.
]]

local Workspace = game:GetService("Workspace")

local ROOT_NAME = "MisteriosDaFloresta_Prototipo"

local oldRoot = Workspace:FindFirstChild(ROOT_NAME)
if oldRoot then
    oldRoot:Destroy()
end

local root = Instance.new("Folder")
root.Name = ROOT_NAME
root.Parent = Workspace

local function makePart(name, size, position, color, material)
    local part = Instance.new("Part")
    part.Name = name
    part.Size = size
    part.Position = position
    part.Anchored = true
    part.TopSurface = Enum.SurfaceType.Smooth
    part.BottomSurface = Enum.SurfaceType.Smooth
    part.Color = color
    part.Material = material or Enum.Material.SmoothPlastic
    part.Parent = root
    return part
end

local grass = Color3.fromRGB(83, 126, 69)
local darkGrass = Color3.fromRGB(57, 94, 55)
local bark = Color3.fromRGB(103,  seventy,  fifty)
