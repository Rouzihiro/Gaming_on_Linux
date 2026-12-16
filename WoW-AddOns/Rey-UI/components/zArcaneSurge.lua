-- zArcaneSurge.lua
-- Arcane Surge proc warning icon with surge duration bar and cooldown bar/text.
-- Ported from the standalone ArcaneSurgeWarning addon into zUI.
-- /lockicon toggles moving (then hold Shift + drag). The position is saved in the zUI config.
zUI:RegisterComponent("zArcaneSurge", function ()

local ICON = "Interface\\Icons\\INV_Enchant_EssenceMysticalLarge"
local SURGE_TIME = 4 -- seconds the surge stays active

activeSurge = false
setglobal("activeSurge", false)
local surgeTimer = 0
local actionSlot = nil

-------------------------------==[[ Frames ]]==-------------------------->

local warningFrame = CreateFrame("Button", "zArcaneSurgeFrame", UIParent)
warningFrame:SetWidth(40)
warningFrame:SetHeight(40)
warningFrame:SetFrameStrata("HIGH")
warningFrame:SetMovable(false)
warningFrame:EnableMouse(false)
warningFrame:RegisterForClicks("LeftButtonUp", "RightButtonUp")

-- load saved position (falls back to the old addon's saved variable, then to the screen center)
local x, y = tonumber(C.aura.arcane_x), tonumber(C.aura.arcane_y)
if not x and ICON_POSITION then
	x, y = ICON_POSITION.x, ICON_POSITION.y
end
if x and y then
	warningFrame:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x, y)
else
	warningFrame:SetPoint("CENTER", UIParent, "CENTER")
end

warningFrame:SetScript("OnMouseDown", function()
	if IsShiftKeyDown() then
		warningFrame:StartMoving()
	end
end)

warningFrame:SetScript("OnMouseUp", function()
	warningFrame:StopMovingOrSizing()
	C.aura.arcane_x = tostring(warningFrame:GetLeft())
	C.aura.arcane_y = tostring(warningFrame:GetTop())
end)

local warningIcon = warningFrame:CreateTexture(nil, "OVERLAY")
warningIcon:SetAllPoints(warningFrame)
warningIcon:SetTexture(ICON)

-- cooldown bar (above the icon)
local cooldownBar = CreateFrame("StatusBar", nil, warningFrame)
cooldownBar:SetWidth(40)
cooldownBar:SetHeight(5)
cooldownBar:SetPoint("BOTTOM", warningFrame, "TOP", 0, 2)
cooldownBar:SetStatusBarTexture("Interface\\TARGETINGFRAME\\UI-StatusBar")
cooldownBar:SetStatusBarColor(0, 0.6, 1)
cooldownBar:SetMinMaxValues(0, 1)
cooldownBar:SetValue(0)

-- cooldown text (on the icon)
local cooldownText = warningFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
cooldownText:SetPoint("CENTER", warningFrame, "CENTER")
cooldownText:SetFont("Fonts\\FRIZQT__.TTF", 16, "OUTLINE")
cooldownText:SetTextColor(1, 1, 1, 1)

-- surge duration bar (below the icon)
local surgeBar = CreateFrame("StatusBar", nil, warningFrame)
surgeBar:SetWidth(40)
surgeBar:SetHeight(5)
surgeBar:SetPoint("TOP", warningFrame, "BOTTOM", 0, -2)
surgeBar:SetStatusBarTexture("Interface\\TARGETINGFRAME\\UI-StatusBar")
surgeBar:SetStatusBarColor(1, 0.4, 0.4)
surgeBar:SetMinMaxValues(0, SURGE_TIME)
surgeBar:SetValue(0)

-------------------------------==[[ Helpers ]]==-------------------------->

-- find the action bar slot that holds Arcane Surge, by its icon
local function FindActionSlotByTexture(texture)
	for slot = 1, 120 do
		if GetActionTexture(slot) == texture then
			return slot
		end
	end
	return nil
end

local function IsActionUsable()
	local isUsable, notEnoughMana = IsUsableAction(actionSlot)
	return isUsable and not notEnoughMana
end

local function GetCooldown()
	local start, duration, enable = GetActionCooldown(actionSlot)
	if enable == 1 then
		return start, duration
	end
	return 0, 0
end

local function ActivateIcon()
	activeSurge = true
	setglobal("activeSurge", true)
	surgeTimer = SURGE_TIME -- always reset the timer
end

local function DeactivateIcon()
	activeSurge = false
	setglobal("activeSurge", false)
	surgeBar:SetValue(0)
end

local function HideAll()
	warningIcon:Hide()
	surgeBar:Hide()
	cooldownText:Hide()
	cooldownBar:Hide()
end

-------------------------------==[[ Update ]]==-------------------------->

warningFrame:SetScript("OnUpdate", function()
	if activeSurge then
		surgeTimer = surgeTimer - arg1
		if surgeTimer <= 0 then
			DeactivateIcon()
		else
			surgeBar:SetValue(surgeTimer)
		end
	end

	-- no Arcane Surge on your action bars (yet)
	if not actionSlot then
		if not activeSurge then HideAll() end
		return
	end

	-- cooldown tracking
	local start, duration = GetCooldown()
	local remaining = (start + duration) - GetTime()
	if duration > 0 then
		cooldownBar:SetMinMaxValues(0, duration)
		cooldownBar:SetValue(remaining)
		cooldownText:SetText(string.format("%.1f", remaining))
	else
		cooldownBar:SetValue(0)
		cooldownText:SetText("")
	end

	-- show while usable and the cooldown ends before the surge does
	if IsActionUsable() and remaining < surgeTimer then
		warningIcon:SetDesaturated(false)
		warningIcon:Show()
		surgeBar:Show()
		cooldownBar:Show()
		cooldownText:Show()
	else
		warningIcon:SetDesaturated(true)
		if not activeSurge then
			HideAll()
		end
	end
end)

-------------------------------==[[ Events ]]==-------------------------->

local events = CreateFrame("Frame")
events:RegisterEvent("COMBAT_TEXT_UPDATE")
events:RegisterEvent("CHAT_MSG_SPELL_SELF_DAMAGE")
events:RegisterEvent("PLAYER_ENTERING_WORLD")
events:RegisterEvent("ACTIONBAR_SLOT_CHANGED")
events:SetScript("OnEvent", function()
	if event == "COMBAT_TEXT_UPDATE" and arg1 == "SPELL_ACTIVE" and arg2 == "Arcane Surge" then
		ActivateIcon()
	elseif event == "PLAYER_ENTERING_WORLD" or event == "ACTIONBAR_SLOT_CHANGED" then
		actionSlot = FindActionSlotByTexture(ICON)
	elseif event == "CHAT_MSG_SPELL_SELF_DAMAGE" and arg1 then
		if string.find(arg1, "resist") or string.find(arg1, "Resist") then
			ActivateIcon()
		end
		if string.find(arg1, "Your Arcane Surge") then
			DeactivateIcon()
		end
	end
end)

-- the action bars may already be filled when the component loads
actionSlot = FindActionSlotByTexture(ICON)

-------------------------------==[[ Lock / unlock ]]==-------------------------->

SLASH_LOCKICON1 = "/lockicon"
SlashCmdList["LOCKICON"] = function(msg)
	if warningFrame:IsMovable() then
		warningFrame:EnableMouse(false)
		warningFrame:SetMovable(false)
		DEFAULT_CHAT_FRAME:AddMessage("Icon locked.")
	else
		warningFrame:EnableMouse(true)
		warningFrame:SetMovable(true)
		DEFAULT_CHAT_FRAME:AddMessage("Icon unlocked. Hold Shift + Drag to move.")
	end
end

end)
