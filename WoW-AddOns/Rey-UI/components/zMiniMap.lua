zUI:RegisterComponent("zMiniMap", function()

--zUI.zMiniMap = CreateFrame("Frame", nil, UIParent);
--zUI.zMiniMap:RegisterEvent("CHAT_MSG_CHANNEL_NOTICE")

GameTimeFrame:Hide()

if (C.global.darkmode == "1") then
    MinimapBorder:SetTexture("Interface\\Addons\\Rey-UI\\img\\MiniMapDark.tga")
else
    MinimapBorder:SetTexture("Interface\\Addons\\Rey-UI\\img\\MiniMapLight.tga")
end

MinimapBorderTop:SetTexture("Interface\\Addons\\Rey-UI\\img\\MiniMapZoneFlag.tga")
MinimapBorderTop:SetWidth(256)
MinimapBorderTop:SetTexCoord(1, 0, 0, 1)
MinimapBorderTop:ClearAllPoints()
MinimapBorderTop:SetPoint('TOP', Minimap, 0, 23)

if not C.position["zMinimapSquared"] then
    C.position["zMinimapSquared"] = { alpha = 1.0, scale = 1.0 }
end

local minimap_settings = C.position["zMinimapSquared"]

local modZoom = function()
    if not arg1 then return end

    if (arg1 > 0 and Minimap:GetZoom() < 5) then
        Minimap:SetZoom(Minimap:GetZoom() + 1)
    elseif arg1 < 0 and Minimap:GetZoom() > 0 then
        Minimap:SetZoom(Minimap:GetZoom() - 1)
    end
end

local f = CreateFrame('Frame', nil, Minimap)
f:EnableMouse(false)
f:SetPoint('TOPLEFT', Minimap)
f:SetPoint('BOTTOMRIGHT', Minimap)
f:EnableMouseWheel(true)
f:SetScript('OnMouseWheel', modZoom)

for _, v in pairs({
    MinimapToggleButton,
    MinimapZoomIn,
    MinimapZoomOut
}) do
    v:Hide()
end

MiniMapMailFrame:ClearAllPoints()
MiniMapMailFrame:SetPoint('TOPRIGHT', 0, -10)

MinimapZoneText:ClearAllPoints()
MinimapZoneText:SetPoint('TOP', Minimap, 0, 17)
MinimapZoneText:SetFont(STANDARD_TEXT_FONT, 10, 'OUTLINE')

zUI.zClock = CreateFrame("Frame", nil, UIParent)
zClockText = zUI.zClock:CreateFontString("zClockText", "BACKGROUND")
zClockText:SetFont(STANDARD_TEXT_FONT, 10, 'OUTLINE')
zClockText:SetTextColor(1, 1, 1)
zClockText:SetPoint('BOTTOM', Minimap, -2, -8)

local zdeltaTime = 6

zUI.zClock:SetScript("OnUpdate", function()
    local elapsed = arg1
    zdeltaTime = zdeltaTime + elapsed

    if (zdeltaTime >= 6.0) then
        zClockText:SetText(date("%H:%M"))
        zdeltaTime = 0
    end
end)

function zClock_GetTimeText()
    local iHour, iMinute = GetGameTime()
    local time = date("%I:%M %p")

    if (iMinute > 59) then
        iMinute = iMinute - 60
        iHour = iHour + 1
    elseif (iMinute < 0) then
        iMinute = 60 + iMinute
        iHour = iHour - 1
    end

    if (iHour > 23) then
        iHour = iHour - 24
    elseif (iHour < 0) then
        iHour = 24 + iHour
    end

    return format(TIME_TWENTYFOURHOURS, iHour, iMinute)
end

if (C.minimap.square == "1") then

    MinimapBorder:SetTexture(nil)

    zUI.squaredminimap = CreateFrame("Frame", "zMinimapSquared", UIParent)

    if (zUI_config["position"]["zMinimapSquared"]) then

        if zUI_config["position"]["zMinimapSquared"]["scale"] then
            zUI.squaredminimap:SetScale(zUI_config["position"]["zMinimapSquared"].scale)
        end

        if zUI_config["position"]["zMinimapSquared"]["xpos"] then
            zUI.squaredminimap:ClearAllPoints()
            zUI.squaredminimap:SetPoint(
                "CENTER",
                UIParent,
                "BOTTOMLEFT",
                zUI_config["position"]["zMinimapSquared"].xpos,
                zUI_config["position"]["zMinimapSquared"].ypos
            )
        end
    end

    zUI.squaredminimap:SetPoint("TOPRIGHT", UIParent, -10, -10)
    zUI.squaredminimap:SetMovable(true)
    zUI.squaredminimap:EnableMouse(true)
    zUI.squaredminimap:EnableMouseWheel(true)
    zUI.squaredminimap:SetUserPlaced(true)
    zUI.squaredminimap:SetClampedToScreen(true)

    zUI.squaredminimap:SetScript("OnDragStart", function()
        if IsShiftKeyDown() then
            this:StartMoving()
        end
    end)

    zUI.squaredminimap:SetScript('OnMouseWheel', modZoom)

    zUI.squaredminimap:SetScript("OnDragStop", function()
        this:StopMovingOrSizing()

        if not C.position["zMinimapSquared"] then
            C.position["zMinimapSquared"] = {}
        end

        local x, y = this:GetCenter()

        C.position["zMinimapSquared"]["xpos"] = x
        C.position["zMinimapSquared"]["ypos"] = y

        this:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x, y)
    end)

    zUI.squaredminimap:RegisterForDrag("LeftButton")

    zUI.squaredminimap:SetWidth(140)
    zUI.squaredminimap:SetHeight(140)
    zUI.squaredminimap:SetFrameStrata("BACKGROUND")

    zSkin(zUI.squaredminimap, 0)
    zSkinColor(zUI.squaredminimap, 0.3, 0.3, 0.3)

    Minimap:SetParent(zUI.squaredminimap)
    Minimap:SetPoint("CENTER", zUI.squaredminimap, "CENTER", 1, -1)
    Minimap:SetFrameLevel(1)

    Minimap:SetMaskTexture("Interface\\Addons\\Rey-UI\\img\\minimap")

    zClockText:SetPoint('BOTTOM', Minimap, 0, 3)
    MinimapZoneText:SetPoint('TOP', Minimap, 0, -2)
    MinimapZoneText:SetDrawLayer("OVERLAY")
    MinimapZoneText:SetNonSpaceWrap(false)
    MinimapZoneText:SetWidth(120)

    MinimapBorderTop:Hide()

else

    Minimap:SetMaskTexture("Interface\\Addons\\Rey-UI\\img\\RoundMask5")

end

end)
