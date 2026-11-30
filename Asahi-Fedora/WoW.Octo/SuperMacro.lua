
SM_VARS = {
	["windowHeight"] = 600,
	["monoFont"] = 0,
	["macroTip1"] = 1,
	["printColor"] = {
		["r"] = 1,
		["g"] = 1,
		["b"] = 1,
	},
	["showMenu"] = 1,
	["minimap"] = 1,
	["windowWidth"] = 800,
	["checkCooldown"] = 1,
	["hideAction"] = 0,
	["editBoxFontSize"] = 12,
	["wordWrap"] = 0,
	["replaceIcon"] = 1,
	["tabShown"] = "regular",
	["macroTip2"] = 0,
}
SM_EXTEND = {
	["1"] = "\nfunction UseFirstSurvivalItem(items)\n for _,item in ipairs(items) do\n  for bag=0,4 do\n   for slot=1,GetContainerNumSlots(bag) do\n    local link=GetContainerItemLink(bag,slot)\n    if link and string.find(link,item,1,true) then\n     UseContainerItem(bag,slot)\n     return true\n    end\n   end\n  end\n end\n return false\nend\n\nfunction ArcanePowerActive()\n for i=1,16 do\n  local b=UnitBuff(\"player\",i)\n  if not b then break end\n  if string.find(b,\"ArcanePower\") or string.find(b,\"Spell_Nature_Lightning\") then return true end\n end\n return false\nend\n\nfunction SurvivalFrost()\n if not UnitAffectingCombat(\"player\") then return false end\n\n local hp=UnitHealth(\"player\")/UnitHealthMax(\"player\")*100\n local mp=UnitMana(\"player\")/UnitManaMax(\"player\")*100\n\n if hp<35 then\n  if UseFirstSurvivalItem({\n   \"Major Healing Potion\",\"Major Healthstone\",\n   \"Superior Healing Potion\",\"Greater Healthstone\",\n   \"Greater Healing Potion\",\"Healthstone\",\n   \"Healing Potion\",\"Lesser Healing Potion\"\n  }) then return true end\n end\n\n if ArcanePowerActive() and mp<30 then\n  if UseFirstSurvivalItem({\n   \"Mana Ruby\",\"Mana Citrine\",\"Mana Jade\",\"Mana Agate\"\n  }) then return true end\n  if UseFirstSurvivalItem({\n   \"Major Mana Potion\",\"Superior Mana Potion\",\n   \"Greater Mana Potion\",\"Mana Potion\",\"Lesser Mana Potion\"\n  }) then return true end\n end\n\n if mp<5 then\n  if UseFirstSurvivalItem({\n   \"Mana Ruby\",\"Mana Citrine\",\"Mana Jade\",\"Mana Agate\"\n  }) then return true end\n  if UseFirstSurvivalItem({\n   \"Major Mana Potion\",\"Superior Mana Potion\",\n   \"Greater Mana Potion\",\"Mana Potion\",\"Lesser Mana Potion\"\n  }) then return true end\n end\n\n return false\nend\n",
	["burst"] = "function ArcanePowerActive()\n for i=1,16 do\n  local b=UnitBuff(\"player\",i)\n  if not b then break end\n  if string.find(b,\"Spell_Nature_Lightning\") then return true end\n end\n return false\nend\n\nfunction SpellReady(slot)\n local s=GetSpellCooldown(slot,BOOKTYPE_SPELL)\n return s==0\nend\n\nfunction BurstSequence()\n if not BurstStep or BurstStep==0 then\n  local hp=UnitHealth(\"player\")/UnitHealthMax(\"player\")\n  local apReady=SpellReady(35)\n  local berReady=SpellReady(4)\n\n  if not ArcanePowerActive() then\n   if hp<=0.5 and berReady then\n    CastSpellByName(\"Berserking\")\n   elseif apReady then\n    CastSpellByName(\"Arcane Power\")\n   elseif berReady then\n    CastSpellByName(\"Berserking\")\n   end\n  end\n\n  BurstStep=1\n\n elseif BurstStep==1 then\n  CastSpellByName(\"Presence of Mind\")\n  BurstStep=2\n\n else\n  CastSpellByName(\"Fireball\")\n  BurstStep=0\n end\nend",
	["shield"] = "function ClearMyFocus()\n ClearFocus()\n SlashCmdList[\"CLEARFOCUS\"]()\nend",
	["poly"] = "function SmartPoly()\n if not UnitExists(\"focus\") then\n  FocusUnit(\"target\")\n  SlashCmdList[\"FOCUS\"](\"target\")\n end\n TargetUnit(\"focus\")\n CastSpellByName(\"Polymorph\")\nend",
	["detect"] = "\nfunction UseBestBandage()\n local b={\n  \"Heavy Runecloth Bandage\",\n  \"Runecloth Bandage\",\n  \"Heavy Mageweave Bandage\",\n  \"Mageweave Bandage\",\n  \"Heavy Silk Bandage\",\n  \"Silk Bandage\",\n  \"Heavy Wool Bandage\",\n  \"Wool Bandage\",\n  \"Heavy Linen Bandage\",\n  \"Linen Bandage\"\n }\n for _,item in ipairs(b) do\n  for bag=0,4 do\n   for slot=1,GetContainerNumSlots(bag) do\n    local link=GetContainerItemLink(bag,slot)\n    if link and string.find(link,item,1,true) then\n     UseContainerItem(bag,slot)\n     return true\n    end\n   end\n  end\n end\n return false\nend\n",
	["fire"] = "function SmartFire()\n if not UnitAffectingCombat(\"player\") then\n  CastSpellByName(\"Fireball\")\n  return\n end\n local s=false\n for i=1,16 do\n  local d=UnitDebuff(\"target\",i)\n  if not d then break end\n  if string.find(d,\"Polymorph\") or string.find(d,\"FrostNova\") then s=true break end\n end\n CastSpellByName(s and \"Fireball\" or \"Fire Blast\")\nend",
	["frost"] = "\nfunction UseFirstSurvivalItem(items)\n for _,item in ipairs(items) do\n  for bag=0,4 do\n   for slot=1,GetContainerNumSlots(bag) do\n    local link=GetContainerItemLink(bag,slot)\n    if link and string.find(link,item,1,true) then\n     UseContainerItem(bag,slot)\n     return true\n    end\n   end\n  end\n end\n return false\nend\n\nfunction ArcanePowerActive()\n for i=1,16 do\n  local b=UnitBuff(\"player\",i)\n  if not b then break end\n  if string.find(b,\"ArcanePower\") or string.find(b,\"Spell_Nature_Lightning\") then return true end\n end\n return false\nend\n\nfunction SurvivalFrost()\n if not UnitAffectingCombat(\"player\") then return false end\n\n local hp=UnitHealth(\"player\")/UnitHealthMax(\"player\")*100\n local mp=UnitMana(\"player\")/UnitManaMax(\"player\")*100\n\n if hp<35 then\n  if UseFirstSurvivalItem({\n   \"Major Healing Potion\",\"Major Healthstone\",\n   \"Superior Healing Potion\",\"Greater Healthstone\",\n   \"Greater Healing Potion\",\"Healthstone\",\n   \"Healing Potion\",\"Lesser Healing Potion\"\n  }) then return true end\n end\n\n if ArcanePowerActive() and mp<30 then\n  if UseFirstSurvivalItem({\n   \"Mana Ruby\",\"Mana Citrine\",\"Mana Jade\",\"Mana Agate\"\n  }) then return true end\n  if UseFirstSurvivalItem({\n   \"Major Mana Potion\",\"Superior Mana Potion\",\n   \"Greater Mana Potion\",\"Mana Potion\",\"Lesser Mana Potion\"\n  }) then return true end\n end\n\n if mp<5 then\n  if UseFirstSurvivalItem({\n   \"Mana Ruby\",\"Mana Citrine\",\"Mana Jade\",\"Mana Agate\"\n  }) then return true end\n  if UseFirstSurvivalItem({\n   \"Major Mana Potion\",\"Superior Mana Potion\",\n   \"Greater Mana Potion\",\"Mana Potion\",\"Lesser Mana Potion\"\n  }) then return true end\n end\n\n return false\nend\n",
	["arc"] = "\nlocal AR_SLOT\n\nfunction TemporalRotation()\n\n    if not AR_SLOT then\n        for i=1,180 do\n            if GetSpellName(i,BOOKTYPE_SPELL)==\"Arcane Rupture\" then\n                AR_SLOT=i\n                break\n            end\n        end\n    end\n\n    local temporal=false\n\n    for i=1,40 do\n        local b=UnitBuff(\"player\",i)\n        if b and strfind(b,\"Spell_Nature_StormReach\") then\n            temporal=true\n            break\n        end\n    end\n\n    if AR_SLOT then\n        local start,duration,enabled =\n            GetSpellCooldown(AR_SLOT,BOOKTYPE_SPELL)\n\n        local ready=enabled==1 and\n            (duration==0 or start+duration<=GetTime())\n\n        if temporal or ready then\n            if CastingBarFrame.channeling then\n                SpellStopCasting()\n            end\n            CastSpellByName(\"Arcane Rupture\")\n            return\n        end\n    end\n\n    if not CastingBarFrame.channeling then\n        CastSpellByName(\"Arcane Missiles\")\n    end\nend\n",
}
SM_ACTION_SUPER = {
	["Reymage of N'Zoth"] = {
	},
}
SM_SUPER = {
}
