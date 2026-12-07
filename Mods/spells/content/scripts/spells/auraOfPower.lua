-- QA04: cumulative battle-owned aura; specialty supplied by hero JSON.
local Base = require("spells/spellEffect")
local Script = setmetatable({}, {__index = Base})
Script.__index = Script

local function heroSource(bearer)
    if not bearer then return nil end
    local list = bearer:getBonuses({
        type = "PRIMARY_SKILL", subtype = "attack",
        sourceType = ENUM.BonusSource.heroBaseSkill
    })
    if list:size() ~= 1 then return nil end
    local sid = list:getBonus(1):getSourceID()
    if not tonumber(sid) or tonumber(sid) < 0 then return nil end
    return sid
end

local function recipient(mechanics)
    local hero = mechanics:getHeroCaster()
    if hero then return heroSource(hero), hero end
    -- Preserve the existing automatic ENCHANTER pathway. The unit identifies
    -- the owner at cast time only; it never stores the Aura bonus.
    local unit = mechanics:getUnitCaster()
    if not unit or unit:getOwner() ~= mechanics:getCasterColor() then return nil end
    return heroSource(unit), nil
end

function Script:applicableGeneral(mechanics, problem)
    local sid = recipient(mechanics)
    if sid then return true end
    problem:addStandard(mechanics, ENUM.SpellCastProblem.noAppropriateTarget)
    return false
end

function Script:applicableTarget(mechanics, problem, target)
    return self:applicableGeneral(mechanics, problem)
end

function Script:apply(mechanics, server, target)
    local sid, hero = recipient(mechanics)
    if not sid then return end
    local percent = 0
    if hero then
        local scaling = hero:getBonusesValue({
            type = "SPECIAL_SPELL_SCALING", subtype = mechanics:getSpell():getJsonKey()
        })
        percent = scaling * hero:getLevel()
    end
    for _, b in pairs(self.bonus or {}) do
        local nb = {}
        for k, v in pairs(b) do nb[k] = v end
        nb.val = math.floor(nb.val * (100 + percent) / 100)
        nb.duration = "ONE_BATTLE"
        nb.sourceType = "SPELL_EFFECT"
        nb.sourceID = mechanics:getSpell():getJsonKey()
        nb.sourceSecondaryID = mechanics:getEffectLevel()
        nb.propagator = nil
        nb.stacking = "ALWAYS"
        nb.limiters = {
            type = "HAS_ANOTHER_BONUS_LIMITER",
            bonusType = "PRIMARY_SKILL", bonusSubtype = "attack",
            bonusSourceType = "HERO_BASE_SKILL", bonusSourceID = sid
        }
        server:addBattleBonus(mechanics:getBattle(), nb)
    end
end
return Script
