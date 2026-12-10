-- MISTERIOS DA FLORESTA
-- Especies de teste. Nomes, raridades e valores ainda podem mudar.

local CreatureCatalog = {
    Dragoes = {
        DracoDaNevoa = {
            DisplayName = "Draco da Nevoa",
            Rarity = "Raro",
            Stage = "Jovem",
            TrustRequired = 2,
            Color = Color3.fromRGB(115, 190, 205),
            Description = "Um pequeno dragao curioso que observa os visitantes a distancia.",
        },
        DragaoMusgoso = {
            DisplayName = "Dragao Musgoso",
            Rarity = "Incomum",
            Stage = "Adulto",
            TrustRequired = 4,
            Color = Color3.fromRGB(95, 145, 85),
            Description = "Um dragao adulto cauteloso que precisa confiar no jogador.",
        },
    },
}

function CreatureCatalog.Get(dragonId)
    return CreatureCatalog.Dragoes[dragonId]
end

return CreatureCatalog
