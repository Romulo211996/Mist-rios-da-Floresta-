--[[
    MISTERIOS DA FLORESTA
    Prototipo 01: Clareira inicial

    Instale como Script de servidor em ServerScriptService, se o Studio Lite
    oferecer essa opcao. Ao iniciar, o script cria uma pequena area exploravel.

    O prototipo usa somente Instances e servicos basicos do Roblox.
    Ele nao salva progresso entre sessoes; isso sera implementado depois.
]]

local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")

local ROOT_NAME = "MisteriosDaFloresta_Prototipo"

local oldRoot = Workspace:FindFirstChild(ROOT_NAME)
if oldRoot then
    oldRoot:Destroy()
end

local root = Instance.new("Folder")
root.Name = ROOT_NAME
root.Parent = Workspace

local COLORS = {
    grass = Color3.fromRGB(83, 126, 69),
    path = Color3.fromRGB(151, 128, 91),
    bark = Color3.fromRGB(103,  seventy,  fifty),
    leaves = Color3.fromRGB(48, 105, 62),
    stone = Color3.fromRGB(112, 119, 113),
    gold = Color3.fromRGB(235, 190, 82),
}

-- Corrige a cor da madeira com valores RGB validos.
COLORS.bark = Color3.fromRGB(103,  seventy,  fifty)
