local Base = require("spells/timed")
local Script = setmetatable({}, {__index = Base})
Script.__index = Script

function Script:applyHeroSpecialty(mechanics, buffer, unit)
    local hero = mechanics:getHeroCaster()
    if not hero then return end
    if hero:getHeroType():getJsonKey() ~= "tides-of-war.heroes:mdtHokori" then return end
    local extra = 5 * math.floor(hero:getLevel() / 5)
    for _, bonus in pairs(buffer) do
        bonus.val = bonus.val + extra
    end
end

-- Refresh the battle bonus tree after adding propagated bonuses.
-- The hidden zero-value marker does not alter combat stats and expires with the battle.
function Script:apply(mechanics, server, target)
    Base.apply(self, mechanics, server, target)
    server:addBattleBonus(mechanics:getBattle(), {
        type = "PRIMARY_SKILL", subtype = "attack", val = 0,
        valueType = "ADDITIVE_VALUE", duration = "ONE_BATTLE",
        hidden = true, stacking = "tides-of-war.auraOfPower.cacheRefresh"
    })
end

return Script
