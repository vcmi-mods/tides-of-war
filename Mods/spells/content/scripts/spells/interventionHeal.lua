-- Keep the core heal effect's target filtering, preview, application and battle log.
local Base = require("spells/heal")
local Script = setmetatable({}, {__index = Base})
Script.__index = Script

function Script:getHealAmount(mechanics, unit, server)
    local value = Base.getHealAmount(self, mechanics, unit, server)
    -- Original army ownership, not temporary Hypnotize control.
    if unit:getOwner() == mechanics:getCasterColor() then return value end
    return math.floor(value * (self.enemyPercent or 100) / 100)
end

function Script:isValidTarget(mechanics, unit)
    if not Base.isValidTarget(self, mechanics, unit) then return false end
    -- Core heal checks the unscaled value. Enforce minFullUnits on the
    -- actual, side-adjusted pool as well (including completely dead stacks).
    local minUnits = self:getMinFullUnits()
    if minUnits <= 0 then return true end
    local injuries = unit:getTotalHealth() - unit:getAvailableHealth()
    return math.min(self:getHealAmount(mechanics, unit, nil), injuries)
        >= minUnits * unit:getMaxHealth()
end

return Script
