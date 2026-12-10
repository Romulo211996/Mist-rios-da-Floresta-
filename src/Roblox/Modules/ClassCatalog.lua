-- MISTERIOS DA FLORESTA
-- Catalogo inicial de classes. Valores provisorios para testes.
-- Instale como ModuleScript em ServerScriptService/Modules/ClassCatalog.

local ClassCatalog = {}

ClassCatalog.StarterClass = "Explorador"

ClassCatalog.Classes = {
    Explorador = {
        DisplayName = "Explorador",
        Description = "Classe inicial, equilibrada e voltada a descoberta.",
        CostCoins = 0, CostDiamonds = 0, BackpackCapacity = 12,
        Weapon = { Id = "ExplorerStaff", DisplayName = "Bastao de Explorador",
            Type = "Melee", Damage = 8, Cooldown = 1.0 },
    },
    Alien = {
        DisplayName = "Alien",
        Description = "Dispara energia rapidamente e nunca precisa recarregar.",
        CostCoins = 1200, CostDiamonds = 5, BackpackCapacity = 12,
        Weapon = { Id = "AlienBlaster", DisplayName = "Disparador Alienigena",
            Type = "Ranged", Damage = 12, FireRate = 0.2, Range = 160, InfiniteAmmo = true },
    },
    Cyborg = {
        DisplayName = "Ciborgue",
        Description = "Arma tecnologica de alto dano e disparos mais lentos.",
        CostCoins = 1800, CostDiamonds = 8, BackpackCapacity = 14,
        Weapon = { Id = "CyborgCannon", DisplayName = "Canhao Ciborgue",
            Type = "Ranged", Damage = 48, FireRate = 1.1, Range = 180, InfiniteAmmo = true },
    },
    Infernal = {
        DisplayName = "Soldado Infernal",
        Description = "Espada flamejante e mochila com capacidade ampliada.",
        CostCoins = 1500, CostDiamonds = 6, BackpackCapacity = 24,
        Weapon = { Id = "InfernalSword", DisplayName = "Espada de Fogo",
            Type = "Melee", Damage = 28, Cooldown = 0.8, CooksMeatOnDefeat = true },
    },
    Vampire = {
        DisplayName = "Vampiro",
        Description = "Lutador veloz que recupera um pouco de vida ao acertar.",
        CostCoins = 1400, CostDiamonds = 6, BackpackCapacity = 12, WalkSpeedBonus = 2,
        Weapon = { Id = "VampireDagger", DisplayName = "Adaga Vampirica",
            Type = "Melee", Damage = 16, Cooldown = 0.45, HealOnHit = 5 },
    },
}

function ClassCatalog.Get(classId)
    return ClassCatalog.Classes[classId]
end

return ClassCatalog
