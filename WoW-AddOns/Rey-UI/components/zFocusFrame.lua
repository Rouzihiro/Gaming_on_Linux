-- zFocusFrame.lua
-- Skins the FocusFrame addon (wardz) so it looks like the zUI target frame:
-- zUI frame textures (dark/light, compact/extended, elite/rare), taller bars, name + value text,
-- flat bar texture, class colored health bar, class portraits, bordered buffs/debuffs.
-- Does nothing if FocusFrame is not installed.
zUI:RegisterComponent("zFocusFrame", function ()

local Focus = _G.FocusCore
if not FocusFrame or not Focus then return end

local compact = (C.unitframes.compactmode == "1")
local dark = (C.global.darkmode == "1")

local iconPath = "Interface\\Addons\\Rey-UI\\img\\UI-CLASSES-CIRCLES.tga"
local CLASS_BUTTONS = {
	["HUNTER"] = {0,0.25,0.25,0.5}, ["WARRIOR"] = {0,0.25,0,0.25}, ["ROGUE"] = {0.49609375,0.7421875,0,0.25},
	["MAGE"] = {0.25,0.49609375,0,0.25}, ["PRIEST"] = {0.49609375,0.7421875,0.25,0.5}, ["WARLOCK"] = {0.7421875,0.98828125,0.25,0.5},
	["DRUID"] = {0.7421875,0.98828125,0,0.25}, ["SHAMAN"] = {0.25,0.49609375,0.25,0.5}, ["PALADIN"] = {0,0.25,0.5,0.75}
}

local function num(v, default)
	return tonumber(v) or default
end

-------------------------------==[[ Frame texture ]]==-------------------------->

local function GetTexturePath()
	local prefix
	if dark then
		prefix = compact and "DarkCompactUI" or "darkUI"
	else
		prefix = compact and "compactUI" or "UI"
	end

	local ok, classification = pcall(Focus.GetData, Focus, "unitClassification")
	local suffix = ""
	if ok then
		if classification == "worldboss" or classification == "elite" then
			suffix = "-Elite"
		elseif classification == "rareelite" then
			suffix = "-Rare-Elite"
		elseif classification == "rare" then
			suffix = "-Rare"
		end
	end
  return "Interface\\Addons\\Rey-UI\\img\\unitframe\\" .. prefix .. "-TargetingFrame" .. suffix
end

local function ApplyTexture()
	local path = GetTexturePath()
	local current = FocusFrameTexture:GetTexture()
	if not current or strlower(current) ~= strlower(path) then
		FocusFrameTexture:SetTexture(path)
	end
end

-------------------------------==[[ Bars, name and text ]]==-------------------------->

local function SetFontOutlined(fontstring, font, size)
	if C.unitframes.nameoutline == "1" then
		fontstring:SetFont(font, size, "OUTLINE")
	else
		fontstring:SetFont(font, size)
	end
end

local function StyleFrame()
	local hb = FocusFrameHealthBar
	local mb = FocusFrameManaBar

	FocusFrameNameBackground:Hide()

	hb:ClearAllPoints()
	hb:SetPoint("TOPLEFT", FocusFrame, "TOPLEFT", 6, -22)
	hb:SetWidth(119)

	mb:ClearAllPoints()
	mb:SetWidth(119)
	mb:SetHeight(12)

	if compact then
		FocusFrameBackground:SetHeight(30)
		hb:SetHeight(20)
		mb:SetPoint("TOPRIGHT", FocusFrame, "TOPRIGHT", -106, -42)
	else
		hb:SetHeight(29)
		mb:SetPoint("TOPLEFT", FocusFrame, "TOPLEFT", 6, -51)
	end

	-- flat bar textures if enabled in zUI
	if C.unitframes.healthtexture == "1" and ZUI_FLAT_TEXTURE then
		hb:SetStatusBarTexture(ZUI_FLAT_TEXTURE)
		mb:SetStatusBarTexture(ZUI_FLAT_TEXTURE)
		FocusFrameTargetofTargetHealthBar:SetStatusBarTexture(ZUI_FLAT_TEXTURE)
		FocusFrameTargetofTargetManaBar:SetStatusBarTexture(ZUI_FLAT_TEXTURE)
	end

	-- name, same placement as the zUI target name
	local nx = num(C.unitframes.nametextx, 0)
	local ny = num(C.unitframes.nametexty, 0)
	FocusName:ClearAllPoints()
	FocusName:SetPoint("CENTER", hb, "CENTER", -nx + 3, ny + (compact and 6 or 1))
	SetFontOutlined(FocusName, "Fonts\\FRIZQT__.TTF", num(C.unitframes.namefontsize, 10))

	-- hp / mana text, same placement as the zUI target text
	local vs = num(C.unitframes.valuefontsize, 10)
	FocusFrameHealthBarText:ClearAllPoints()
	FocusFrameHealthBarText:SetPoint("CENTER", hb, "CENTER", 0, compact and -2 or -8)
	SetFontOutlined(FocusFrameHealthBarText, STANDARD_TEXT_FONT, vs)

	FocusFrameManaBarText:ClearAllPoints()
	FocusFrameManaBarText:SetPoint("CENTER", mb, "CENTER", 0, compact and 1 or -1)
	SetFontOutlined(FocusFrameManaBarText, STANDARD_TEXT_FONT, vs)

	FocusDeadText:ClearAllPoints()
	FocusDeadText:SetPoint("CENTER", hb, "CENTER", 0, compact and 4 or 6)
end

-------------------------------==[[ Health color + class portrait ]]==-------------------------->

local function StyleUnit(event, unit)
	if not unit or not UnitExists(unit) then return end

	-- class / reaction colored health bar like the target frame
	if UnitColor then
		FocusFrameHealthBar:SetStatusBarColor(UnitColor(unit))
	end

	if C.unitframes.classportraits == "1" then
		local _, class = UnitClass(unit)
		if UnitIsPlayer(unit) and class and CLASS_BUTTONS[class] then
			FocusPortrait:SetTexture(iconPath)
			FocusPortrait:SetTexCoord(unpack(CLASS_BUTTONS[class]))
		else
			FocusPortrait:SetTexCoord(0, 1, 0, 1)
		end
	end
end

-------------------------------==[[ Buffs & debuffs ]]==-------------------------->

local function StyleAuras()
	for i = 1, 16 do
		local bu = _G["FocusFrameDebuff"..i]
		if bu and bu:IsShown() then
			local border = _G["FocusFrameDebuff"..i.."Border"]
			local r, g, b = border:GetVertexColor()
			zSkin(bu, 0)
			zSkinColor(bu, r*1.4, g*1.4, b*1.4)
			border:SetAlpha(0)
			_G["FocusFrameDebuff"..i.."Icon"]:SetTexCoord(.1, .9, .1, .9)
		end
	end

	for i = 1, 5 do
		local bu = _G["FocusFrameBuff"..i]
		if bu and bu:IsShown() then
			zSkin(bu, 0)
			zSkinColor(bu, .6, .6, .6)
			_G["FocusFrameBuff"..i.."Icon"]:SetTexCoord(.1, .9, .1, .9)
		end
	end
end

-------------------------------==[[ Hooks ]]==-------------------------->

StyleFrame()

-- Handlers registered after FocusFrame's own, so they run after them
Focus:OnEvent("FOCUS_SET", function(event, unit)
	StyleFrame()
	ApplyTexture()
	StyleUnit(event, unit)
	StyleAuras()
end)
Focus:OnEvent("FOCUS_UNITID_EXISTS", StyleUnit)
Focus:OnEvent("UNIT_PORTRAIT_UPDATE", StyleUnit)
Focus:OnEvent("UNIT_CLASSIFICATION_CHANGED", ApplyTexture)
Focus:OnEvent("UNIT_AURA", StyleAuras)

hooksecurefunc("FocusFrame_OnShow", function()
	StyleFrame()
	ApplyTexture()
end, true)

-- Safety net: FocusFrame resets the Blizzard texture on classification changes,
-- make sure ours is back within half a second whatever the event order was.
local guard = CreateFrame("Frame")
guard:SetScript("OnUpdate", function()
	if (this.t or 0) > GetTime() then return end
	this.t = GetTime() + .5
	if FocusFrame:IsShown() then ApplyTexture() end
end)

-------------------------------==[[ Debuff timers ]]==-------------------------->

-- FocusFrame itself has no debuff timers. libdebuff records every debuff you cast
-- (start + duration) per mob name and level, so we read the focus' timers from there
-- and match them to the debuff icons by spell icon. Works for your own debuffs
-- (Polymorph etc.), like the timers on the target frame.

local spellTex = {}

local function ScanSpells()
	local tex = {}
	local book = BOOKTYPE_SPELL or "spell"
	local i = 1
	while true do
		local spell = GetSpellName(i, book)
		if not spell then break end
		tex[spell] = GetSpellTexture(i, book)
		i = i + 1
	end
	spellTex = tex
end

ScanSpells()
local scanner = CreateFrame("Frame")
scanner:RegisterEvent("SPELLS_CHANGED")
scanner:RegisterEvent("PLAYER_ENTERING_WORLD")
scanner:SetScript("OnEvent", ScanSpells)

-- Make sure libdebuff knows about debuffs cast with /fcast: record them for the focus
-- (name + level), whatever the target was at the time.
local function NoteFocusCast(msg)
	if not libdebuff or type(msg) ~= "string" then return end

	local spell = string.gsub(msg, "%-target%s*$", "")
	spell = string.gsub(spell, "%s*%(.-%)%s*$", "")
	spell = string.gsub(spell, "^%s+", "")
	spell = string.gsub(spell, "%s+$", "")
	if spell == "" then return end

	local okName, name = pcall(Focus.GetName, Focus)
	local okLevel, level = pcall(Focus.GetData, Focus, "unitLevel")
	if not okName or not name then return end
	if not okLevel or not level then level = 0 end

	libdebuff:AddPending(name, level, spell, libdebuff:GetDuration(spell))
end

if SlashCmdList and SlashCmdList.FCAST then
	local origFcast = SlashCmdList.FCAST
	SlashCmdList.FCAST = function(msg)
		origFcast(msg)
		NoteFocusCast(msg)
	end
end

if _G.fcast then
	local origShort = _G.fcast
	_G.fcast = function(spell)
		origShort(spell)
		NoteFocusCast(spell)
	end
end

-- icon (lowercase path) -> seconds left, for the current focus
local function GetTimers()
	local timers = {}
	if not libdebuff or not libdebuff.objects then return timers end

	local okName, name = pcall(Focus.GetName, Focus)
	if not okName or not name then return timers end
	local okLevel, level = pcall(Focus.GetData, Focus, "unitLevel")
	if not okLevel or not level then level = 0 end

	local byName = libdebuff.objects[name]
	if not byName then return timers end

	local now = GetTime()
	for _, lvl in ipairs({ level, 0 }) do
		local effects = byName[lvl]
		if effects then
			for effect, data in pairs(effects) do
				local tex = spellTex[effect]
				if tex and data.start and data.duration then
					local left = data.start + data.duration - now
					local key = strlower(tex)
					if left > 0 and (not timers[key] or left > timers[key]) then
						timers[key] = left
					end
				end
			end
		end
	end

	return timers
end

local function FormatTime(secs)
	if secs >= 3600 then
		return math.floor(secs / 3600 + 0.5) .. "h"
	elseif secs >= 60 then
		return math.floor(secs / 60 + 0.5) .. "m"
	end
	return math.floor(secs + 0.5) .. ""
end

local function GetTimerText(bu)
	if not bu.zTimer then
		local tf = CreateFrame("Frame", nil, bu)
		tf:SetAllPoints(bu)
		tf:SetFrameLevel(bu:GetFrameLevel() + 3)
		bu.zTimer = tf:CreateFontString(nil, "OVERLAY")
		bu.zTimer:SetPoint("CENTER", tf, "CENTER", 0, 0)
		bu.zTimer:SetFont(STANDARD_TEXT_FONT, 12, "OUTLINE")
		bu.zTimer.size = 12
	end
	return bu.zTimer
end

local function RefreshTimers()
	local timers = GetTimers()
	local now = GetTime()

	for i = 1, 16 do
		local bu = _G["FocusFrameDebuff"..i]
		local icon = _G["FocusFrameDebuff"..i.."Icon"]
		if bu then
			local left = nil
			if bu:IsShown() and icon then
				local tex = icon:GetTexture()
				if tex then left = timers[strlower(tex)] end
			end
			bu.zExpire = left and (now + left) or nil
		end
	end
end

local function DrawTimers()
	local now = GetTime()
	local size = num(C.aura.target_timer_size, 12)

	-- same color as the timer text on your own buffs/debuffs
	local r, g, b = 1, .9, 0
	if C.aura.timer_color then
		local _, _, cr, cg, cb = string.find(C.aura.timer_color, "([%d%.]+),([%d%.]+),([%d%.]+)")
		if cr then r, g, b = tonumber(cr), tonumber(cg), tonumber(cb) end
	end

	for i = 1, 16 do
		local bu = _G["FocusFrameDebuff"..i]
		if bu then
			local fs = GetTimerText(bu)
			local remain = bu.zExpire and (bu.zExpire - now) or 0

			if bu:IsShown() and remain > 0 then
				if fs.size ~= size then
					fs:SetFont(STANDARD_TEXT_FONT, size, "OUTLINE")
					fs.size = size
				end
				fs:SetTextColor(r, g, b)

				local text = FormatTime(remain)
				if text ~= bu.zText then
					bu.zText = text
					fs:SetText(text)
				end
				fs:Show()

				-- pulse during the last seconds, so you don't miss the break of a polymorph
				if remain < 5 then
					bu:SetAlpha(.55 + .45 * math.abs(math.sin(now * 6)))
				else
					bu:SetAlpha(1)
				end
			else
				fs:Hide()
				bu:SetAlpha(1)
			end
		end
	end
end

if (C.aura.timers == "1") then
	local timerFrame = CreateFrame("Frame")
	timerFrame:SetScript("OnUpdate", function()
		if not FocusFrame:IsShown() then return end

		local now = GetTime()
		if (this.t or 0) <= now then
			this.t = now + .3
			RefreshTimers()
		end

		DrawTimers()
	end)
end

end)
