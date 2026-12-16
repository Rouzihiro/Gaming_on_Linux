-- zDecurse.lua
-- Minimal zUI-style decursive component for mage curse removal.
-- Scans party/raid, shows cursed players, click an entry to target + cast.
-- Does not auto-cast. Extend CURSES / CFG.spell for other classes.

zUI:RegisterComponent("zDecurse", function ()

-------------------------------==[[ Config ]]==-------------------------->

local CFG = {
    spell         = "Remove Lesser Curse", -- change to localized spell name if needed
    scanInterval  = 0.25,
    hideWhenEmpty = true,
    maxEntries    = 10,
    panelWidth    = 220,
    titleHeight   = 22,
    entryHeight   = 20,
}

local CURSES = { Curse = true } -- only handle curses for now

-------------------------------==[[ Helpers ]]==-------------------------->

local function IsDeadOrGhost(unit)
    return UnitIsDead(unit) or UnitIsGhost(unit)
end

local function GetGroupUnits()
    local units = { "player" }

    local n = GetNumPartyMembers()
    if n > 0 then
        for i = 1, n do tinsert(units, "party" .. i) end
    end

    local r = GetNumRaidMembers()
    if r > 0 then
        for i = 1, r do tinsert(units, "raid" .. i) end
    end

    return units
end

-- Vanilla 1.12 usually returns: icon, applications, debuffType
-- Some backports return: name, icon, count, debuffType
-- This handles both signatures.
local function GetDebuffInfo(unit, i)
    local a, b, c, d = UnitDebuff(unit, i)
    if not a then return nil end

    local icon, debuffType
    if type(a) == "string" and string.find(a, "Interface\\", 1, true) then
        icon = a
        debuffType = c
    elseif type(b) == "string" and string.find(b, "Interface\\", 1, true) then
        icon = b
        debuffType = d
    else
        icon = a
        debuffType = c
    end

    return icon, debuffType
end

local function UnitNeedsDecurse(unit)
    if not UnitExists(unit) or IsDeadOrGhost(unit) then return false end

    for i = 1, 20 do
        local icon, debuffType = GetDebuffInfo(unit, i)
        if not icon then break end
        if CURSES[debuffType] then
            return true, icon
        end
    end

    return false
end

-------------------------------==[[ Panel ]]==-------------------------->

local panel = CreateFrame("Frame", "zDecursePanel", UIParent)
panel:SetWidth(CFG.panelWidth)
panel:SetHeight(100)
panel:SetPoint("CENTER", UIParent, "CENTER", 0, 100)
panel:SetFrameStrata("DIALOG")
panel:SetBackdrop({
    bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    tile = true, tileSize = 16, edgeSize = 12,
    insets = { left = 3, right = 3, top = 3, bottom = 3 },
})
panel:SetBackdropColor(0, 0, 0, 0.85)
panel:SetMovable(true)
panel:EnableMouse(true)
panel:RegisterForDrag("LeftButton")
panel:SetScript("OnDragStart", function() this:StartMoving() end)
panel:SetScript("OnDragStop", function() this:StopMovingOrSizing() end)
panel:Hide()

panel.title = panel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
panel.title:SetPoint("TOP", panel, "TOP", 0, -5)
panel.title:SetText("zDecurse - Curses")

panel.close = CreateFrame("Button", nil, panel, "UIPanelCloseButton")
panel.close:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -2, -2)
panel.close:SetScript("OnClick", function() panel:Hide() end)

panel.content = CreateFrame("Frame", nil, panel)
panel.content:SetPoint("TOPLEFT", panel, "TOPLEFT", 6, -CFG.titleHeight - 2)
panel.content:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", -6, 6)

-------------------------------==[[ Entry pool ]]==-------------------------->

local entries = {}
local entryCount = 0

local function CreateEntry(index)
    local entry = CreateFrame("Button", "zDecurseEntry" .. index, panel.content)
    entry:SetHeight(CFG.entryHeight)
    entry:SetPoint("TOPLEFT", panel.content, "TOPLEFT", 0, -(index - 1) * CFG.entryHeight)
    entry:SetPoint("TOPRIGHT", panel.content, "TOPRIGHT", 0, -(index - 1) * CFG.entryHeight)
    entry:RegisterForClicks("LeftButtonUp")

    entry.name = entry:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    entry.name:SetPoint("LEFT", entry, "LEFT", 2, 0)
    entry.name:SetJustifyH("LEFT")

    entry.icon = entry:CreateTexture(nil, "OVERLAY")
    entry.icon:SetWidth(14)
    entry.icon:SetHeight(14)
    entry.icon:SetPoint("RIGHT", entry, "RIGHT", -2, 0)
    entry.icon:SetTexCoord(0.1, 0.9, 0.1, 0.9)

    entry.unit = nil

    entry:SetScript("OnClick", function()
        if not this.unit then return end
        if not UnitExists(this.unit) or IsDeadOrGhost(this.unit) then return end

        TargetUnit(this.unit)
        CastSpellByName(CFG.spell)
    end)

    entry:SetScript("OnEnter", function()
        if this.unit then
            GameTooltip:SetOwner(this, "ANCHOR_RIGHT")
            GameTooltip:SetUnit(this.unit)
            GameTooltip:Show()
        end
    end)

    entry:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    return entry
end

local function GetEntry(index)
    if not entries[index] then
        entries[index] = CreateEntry(index)
    end
    return entries[index]
end

-------------------------------==[[ Scan and update ]]==-------------------------->

local currentAfflicted = {}

local function ScanGroup()
    local newAfflicted = {}

    for _, unit in ipairs(GetGroupUnits()) do
        if UnitExists(unit) and not IsDeadOrGhost(unit) then
            local needs, icon = UnitNeedsDecurse(unit)
            if needs then
                newAfflicted[unit] = icon
            end
        end
    end

    currentAfflicted = newAfflicted
end

local function UpdatePanel()
    local sorted = {}

    for unit, icon in pairs(currentAfflicted) do
        local name = UnitName(unit)
        if name then
            local _, class = UnitClass(unit)
            local priority = (unit == "player") and 1 or 2
            tinsert(sorted, {
                unit = unit,
                name = name,
                class = class,
                icon = icon,
                priority = priority,
            })
        end
    end

    table.sort(sorted, function(a, b)
        if a.priority ~= b.priority then
            return a.priority < b.priority
        end
        return a.name < b.name
    end)

    local count = #sorted
    if count > CFG.maxEntries then count = CFG.maxEntries end

    for i = 1, entryCount do
        if i > count then entries[i]:Hide() end
    end

    for i = 1, count do
        local entry = GetEntry(i)
        local data = sorted[i]

        entry.unit = data.unit

        local color = RAID_CLASS_COLORS and RAID_CLASS_COLORS[data.class]
        if color then
            entry.name:SetTextColor(color.r, color.g, color.b)
        else
            entry.name:SetTextColor(1, 1, 1)
        end

        entry.name:SetText(data.name)
        entry.icon:SetTexture(data.icon)
        entry:Show()
    end

    if count > entryCount then
        entryCount = count
    end

    if count == 0 and CFG.hideWhenEmpty then
        panel:Hide()
    else
        panel:Show()
    end

    local h = CFG.titleHeight + count * CFG.entryHeight + 12
    if h < 60 then h = 60 end
    panel:SetHeight(h)
end

local function Refresh()
    ScanGroup()
    UpdatePanel()
end

-------------------------------==[[ Events and ticker ]]==-------------------------->

local driver = CreateFrame("Frame")
driver:RegisterEvent("PLAYER_ENTERING_WORLD")
driver:RegisterEvent("PARTY_MEMBERS_CHANGED")
driver:RegisterEvent("RAID_ROSTER_UPDATE")
driver:RegisterEvent("UNIT_AURA")

driver:SetScript("OnEvent", function()
    if event == "UNIT_AURA" then
        if arg1 and (
            arg1 == "player"
            or string.find(arg1, "party", 1, true)
            or string.find(arg1, "raid", 1, true)
        ) then
            Refresh()
        end
    else
        Refresh()
    end
end)

local ticker = CreateFrame("Frame")
ticker:SetScript("OnUpdate", function()
    this.elapsed = (this.elapsed or 0) + (arg1 or 0)

    if this.elapsed >= CFG.scanInterval then
        this.elapsed = 0
        if panel:IsShown() or not CFG.hideWhenEmpty then
            Refresh()
        end
    end
end)

Refresh()

end)