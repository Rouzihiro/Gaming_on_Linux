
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
	["replaceIcon"] = 1,
	["wordWrap"] = 0,
	["tabShown"] = "regular",
	["macroTip2"] = 0,
}
SM_EXTEND = {
	["1"] = "function UseFirstSurvivalItem(items)\n for _,item in ipairs(items) do\n  for bag=0,4 do\n   for slot=1,GetContainerNumSlots(bag) do\n    local link=GetContainerItemLink(bag,slot)\n    if link and string.find(link,item,1,true) then\n     UseContainerItem(bag,slot)\n     return true\n    end\n   end\n  end\n end\n return false\nend\n\nfunction ArcanePowerActive()\n for i=1,16 do\n  local b=UnitBuff(\"player\",i)\n  if not b then break end\n  if string.find(b,\"ArcanePower\") or string.find(b,\"Spell_Nature_Lightning\") then return true end\n end\n return false\nend\n\nfunction SurvivalFrost()\n if not UnitAffectingCombat(\"player\") then return false end\n\n local hp=UnitHealth(\"player\")/UnitHealthMax(\"player\")*100\n local mp=UnitMana(\"player\")/UnitManaMax(\"player\")*100\n\n if hp<35 then\n  if UseFirstSurvivalItem({\n   \"Major Healing Potion\",\"Major Healthstone\",\n   \"Superior Healing Potion\",\"Greater Healthstone\",\n   \"Greater Healing Potion\",\"Healthstone\",\n   \"Healing Potion\",\"Lesser Healing Potion\"\n  }) then return true end\n end\n\n if ArcanePowerActive() and mp<30 then\n  if UseFirstSurvivalItem({\n   \"Mana Ruby\",\"Mana Citrine\",\"Mana Jade\",\"Mana Agate\"\n  }) then return true end\n  if UseFirstSurvivalItem({\n   \"Major Mana Potion\",\"Superior Mana Potion\",\n   \"Greater Mana Potion\",\"Mana Potion\",\"Lesser Mana Potion\"\n  }) then return true end\n end\n\n if mp<5 then\n  if UseFirstSurvivalItem({\n   \"Mana Ruby\",\"Mana Citrine\",\"Mana Jade\",\"Mana Agate\"\n  }) then return true end\n  if UseFirstSurvivalItem({\n   \"Major Mana Potion\",\"Superior Mana Potion\",\n   \"Greater Mana Potion\",\"Mana Potion\",\"Lesser Mana Potion\"\n  }) then return true end\n end\n\n return false\nend\n\nSLOT_CACHE = {}\n\nfunction GetSlot(name)\n local s = SLOT_CACHE[name]\n if s and GetSpellName(s,BOOKTYPE_SPELL)==name then return s end\n SLOT_CACHE[name] = nil\n for i=1,180 do\n  if GetSpellName(i,BOOKTYPE_SPELL)==name then\n   SLOT_CACHE[name] = i\n   return i\n  end\n end\nend",
	["burst"] = "function Burst2()\n if not BurstStep or BurstStep==0 then\n  CastSpellByName(\"Berserking\")\n  BurstStep=1\n elseif BurstStep==1 then\n  CastSpellByName(\"Presence of Mind\")\n  BurstStep=2\n else\n  CastSpellByName(\"Fireball\")\n  BurstStep=0\n end\nend",
	["shield"] = "\nfunction ShieldFocus()\n if IsAltKeyDown() then\n  if LunaUF and LunaUF.focusGUID then\n   RunMacroText(\"/clearfocus\")\n  else\n   ShieldToggle=not ShieldToggle\n   if ShieldToggle then\n    CastSpellByName(\"Mana Shield\")\n   else\n    RunMacroText(\"/cancelaura Mana Shield\")\n   end\n  end\n elseif UnitAffectingCombat(\"player\") then\n  CastSpellByName(\"Fire Ward\")\n else\n  RunMacroText(\"/clearfocus\")\n\n  local hp=UnitHealth(\"player\")/UnitHealthMax(\"player\")\n\n  if hp<0.80 then\n   UseItemByName(\"Conjured Cinnamon Roll\")\n  end\n\n  UseItemByName(\"Conjured Crystal Water\")\n end\nend\n",
	["Pump"] = "function Pump()\n    local start, duration, enabled = GetInventoryItemCooldown(\"player\", 14)\n    if enabled == 1 and (duration == 0 or start + duration <= GetTime()) then\n        UseInventoryItem(14)\n        return\n    end\n\n    for i = 1, 16 do\n        local buff = UnitBuff(\"player\", i)\n        if not buff then break end\n        if string.find(buff, \"Berserking\") then\n            return\n        end\n    end\n\n    CastSpellByName(\"Berserking\")\nend",
	["chat"] = "function ToggleWorldChat()\n if WorldChatEnabled == nil then\n  WorldChatEnabled = true\n end\n\n if WorldChatEnabled then\n  LeaveChannelByName(\"World\")\n  WorldChatEnabled = false\n  DEFAULT_CHAT_FRAME:AddMessage(\"World chat: OFF\")\n else\n  JoinChannelByName(\"World\")\n  WorldChatEnabled = true\n  DEFAULT_CHAT_FRAME:AddMessage(\"World chat: ON\")\n end\nend",
	["frost"] = "function FrostRotation()\n local slot=GetSlot(\"Frost Nova\")\n if slot then\n  local start,duration,enabled=GetSpellCooldown(slot,BOOKTYPE_SPELL)\n  local ready=enabled==1 and (duration==0 or duration<=1.5 or start+duration<=GetTime())\n  if ready then\n   CastSpellByName(\"Frost Nova(Rank 1)\")\n   return\n  end\n end\n\n CastSpellByName(\"Cone of Cold(Rank 1)\")\nend",
	["arc"] = "function TemporalRotation()\n local temporal=false\n\n for i=1,40 do\n  local b=UnitBuff(\"player\",i)\n  if b and strfind(b,\"Spell_Nature_StormReach\") then\n   temporal=true\n   break\n  end\n end\n\n local slot=GetSlot(\"Arcane Rupture\")\n if slot then\n  local start,duration,enabled=GetSpellCooldown(slot,BOOKTYPE_SPELL)\n  local ready=enabled==1 and (duration==0 or start+duration<=GetTime())\n\n  if temporal or ready then\n   if CastingBarFrame.channeling then\n    SpellStopCasting()\n   end\n   CastSpellByName(\"Arcane Rupture\")\n   return\n  end\n end\n\n if not CastingBarFrame.channeling then\n  CastSpellByName(\"Arcane Missiles\")\n end\nend",
	["fire"] = "function SmartFire2()\n if not UnitAffectingCombat(\"player\") then\n  CastSpellByName(\"Fireball\")\n  return\n end\n\n local s=false\n for i=1,16 do\n  local d=UnitDebuff(\"target\",i)\n  if not d then break end\n  if string.find(d,\"Polymorph\") or string.find(d,\"FrostNova\") then\n   s=true\n   break\n  end\n end\n\n if s then\n  CastSpellByName(\"Fireball\")\n  return\n end\n\n local slot=GetSlot(\"Fire Blast\")\n if slot then\n  local start,duration=GetSpellCooldown(slot,BOOKTYPE_SPELL)\n  if duration>0 then\n   CastSpellByName(\"Scorch\")\n  else\n   CastSpellByName(\"Fire Blast\")\n  end\n  return\n end\n\n CastSpellByName(\"Scorch\")\nend",
	["1b"] = "function SmartFrostbolt()\n    if not IsAltKeyDown() then\n        CastSpellByName(\"Frostbolt\")\n        return\n    end\n\n    if activeSurge then\n        CastSpellByName(\"Arcane Surge\")\n    else\n        CastSpellByName(\"Frostbolt(Rank 1)\")\n    end\nend",
	["surv"] = "\nfunction SmartSurvival()\n if IsAltKeyDown() then\n  CastSpellByName(\"Remove Lesser Curse\")\n  if UnitExists(\"mouseover\") and UnitIsFriend(\"player\",\"mouseover\") then\n   SpellTargetUnit(\"mouseover\")\n  else\n   SpellTargetUnit(\"player\")\n  end\n  return\n end\n if not UnitAffectingCombat(\"player\") then return end\n local hp=UnitHealth(\"player\")/UnitHealthMax(\"player\")\n local mp=UnitMana(\"player\")/UnitManaMax(\"player\")\n if hp<=0.35 then\n  local bands={\n   \"Heavy Runecloth Bandage\",\n   \"Runecloth Bandage\",\n   \"Heavy Mageweave Bandage\",\n   \"Mageweave Bandage\",\n   \"Heavy Silk Bandage\",\n   \"Silk Bandage\",\n   \"Heavy Wool Bandage\",\n   \"Wool Bandage\",\n   \"Heavy Linen Bandage\",\n   \"Linen Bandage\"\n  }\n  for i=1,table.getn(bands) do\n   for b=0,4 do\n    for s=1,GetContainerNumSlots(b) do\n     local link=GetContainerItemLink(b,s)\n     if link and string.find(link,bands[i],1,true) then\n      UseContainerItem(b,s)\n      return\n     end\n    end\n   end\n  end\n end\n if mp<=0.30 then\n  CastSpellByName(\"Evocation\")\n end\nend\n",
}
SM_ACTION_SUPER = {
	["Reymage of N'Zoth"] = {
	},
}
SM_SUPER = {
}
