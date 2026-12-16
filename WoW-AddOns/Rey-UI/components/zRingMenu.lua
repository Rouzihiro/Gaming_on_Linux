BINDING_HEADER_RINGMENU = "RingMenu"
BINDING_NAME_RINGMENU_TOGGLE = "Open / Close RingMenu"

-- Default Settings
RingMenu_defaultSettings = {
    startPageID = 13,
    numButtons = 12,
    radius = 100.0,
    angleOffset = 0.0,
    animationSpeedOpen = 4.0,
    animationSpeedClose = 3.0,
    backdropScale = 1.5,
    colorR = 0.0,
    colorG = 0.0,
    colorB = 0.0,
    colorAlpha = 0.5
}

function RingMenu_CopyTable(source)
    local copy = {}
    for k, v in pairs(source) do
        copy[k] = v
    end
    return copy
end

RingMenu_settings = RingMenu_CopyTable(RingMenu_defaultSettings)

-- Runtime variables
RingMenu_currentSize = 0.0
RingMenu_targetSize = 0.0
RingMenu_currentX = -1.0
RingMenu_targetX = -1.0
RingMenu_currentY = -1.0
RingMenu_targetY = -1.0
RingMenu_isOpen = false
RingMenu_usedButtons = {}

-- Main frame
RingMenuFrame = CreateFrame("Frame", "zRingMenu", UIParent)
RingMenuFrame:SetWidth(300)
RingMenuFrame:SetHeight(300)
RingMenuFrame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
RingMenuFrame:SetFrameStrata("MEDIUM")

-- Background texture
RingMenuTextureShadow = RingMenuFrame:CreateTexture(nil, "BACKGROUND")
RingMenuTextureShadow:SetTexture("Interface\\AddOns\\RingMenu\\RingMenuBackdrop.tga")
RingMenuTextureShadow:SetPoint("TOPLEFT", RingMenuFrame, "TOPLEFT", 0, 0)
RingMenuTextureShadow:SetPoint("BOTTOMRIGHT", RingMenuFrame, "BOTTOMRIGHT", 0, 0)

-- Button callbacks
function RingMenuButton_OnClick()
    if IsShiftKeyDown() or CursorHasSpell() or CursorHasItem() then
        this:oldScriptOnClick()
    else
        this:oldScriptOnClick()
        RingMenu_Close()
    end
end

function RingMenuButton_OnEnter()
    if RingMenu_isOpen and this.oldScriptOnEnter then
        this:oldScriptOnEnter()
    end
end

-- Button configuration
function RingMenuFrame_ConfigureButtons()

    -- Hide previously created buttons
    for _, button in ipairs(RingMenu_usedButtons) do
        button:Hide()
        button:Disable()
        button:ClearAllPoints()
        button:SetPoint("CENTER", UIParent, "BOTTOMLEFT", -1000, -1000)
    end

    RingMenu_usedButtons = {}

    for i = 1, RingMenu_settings.numButtons do
        local buttonName = "RingMenuButton" .. i
        local button = getglobal(buttonName)

        if not button then
            button = CreateFrame(
                "CheckButton",
                buttonName,
                RingMenuFrame,
                "BonusActionButtonTemplate"
            )

            local hotkey = getglobal(buttonName .. "HotKey")
            if hotkey then
                hotkey:Hide()
            end

            button.oldScriptOnClick = button:GetScript("OnClick")
            button:SetScript("OnClick", RingMenuButton_OnClick)

            button.oldScriptOnEnter = button:GetScript("OnEnter")
            button:SetScript("OnEnter", RingMenuButton_OnEnter)
        end

        button:SetParent(RingMenuFrame)
        button:SetID(i)
        button.isRingMenu = true
        button.isBonus = true
        button.buttonType = "RING_MENU"

        button:ClearAllPoints()
        button:SetPoint("CENTER", RingMenuFrame, "CENTER", 0, 0)

        table.insert(RingMenu_usedButtons, button)

        button:Enable()

        -- Update action button before showing it.
        this = button
        ActionButton_Update()

        -- ActionButton_Update hides custom buttons.
        button:Show()
        button:SetAlpha(RingMenu_currentSize)
    end

    RingMenu_UpdateButtonPositions()
end

-- Linear interpolation
function RingMenu_Lerp(a, b, alpha)
    return a * (1 - alpha) + b * alpha
end

-- Position and appearance
function RingMenu_UpdateButtonPositions()

    local radius = RingMenu_settings.radius * RingMenu_currentSize
    local angleOffsetRadians = RingMenu_settings.angleOffset / 180.0 * math.pi

    for i = 1, RingMenu_settings.numButtons do
        local button = RingMenu_usedButtons[i]

        if button then
            local angle = angleOffsetRadians +
                2.0 * math.pi * (i - 1) / RingMenu_settings.numButtons

            local buttonX = radius * math.sin(angle)
            local buttonY = radius * math.cos(angle)

            button:ClearAllPoints()
            button:SetPoint("CENTER", RingMenuFrame, "CENTER", buttonX, buttonY)

            button:SetAlpha(RingMenu_currentSize)

            -- Keep buttons visible while the menu is open.
            if RingMenu_isOpen then
                button:Show()
            end
        end
    end

    -- Background appearance
    local backdropAlpha = RingMenu_currentSize * RingMenu_settings.colorAlpha

    RingMenuTextureShadow:SetVertexColor(
        RingMenu_settings.colorR,
        RingMenu_settings.colorG,
        RingMenu_settings.colorB,
        backdropAlpha
    )

    -- Ring size
    local size = RingMenu_currentSize * 2 *
        RingMenu_settings.radius * RingMenu_settings.backdropScale

    RingMenuFrame:SetWidth(size)
    RingMenuFrame:SetHeight(size)

    -- Ring position
    RingMenuFrame:ClearAllPoints()
    RingMenuFrame:SetPoint(
        "CENTER",
        UIParent,
        "BOTTOMLEFT",
        RingMenu_currentX,
        RingMenu_currentY
    )
end

-- Mouse position
function RingMenu_GetMousePosition()
    local mouseX, mouseY = GetCursorPosition()
    local uiScale = RingMenuFrame:GetParent():GetEffectiveScale()

    mouseX = mouseX / uiScale
    mouseY = mouseY / uiScale

    return mouseX, mouseY
end

-- Open menu
function RingMenu_Open()

    local mouseX, mouseY = RingMenu_GetMousePosition()

    RingMenu_targetSize = 1.0
    RingMenu_targetX = mouseX
    RingMenu_targetY = mouseY

    if RingMenu_currentSize == 0.0 then
        RingMenu_currentX = RingMenu_targetX
        RingMenu_currentY = RingMenu_targetY
    end

    RingMenu_isOpen = true
    RingMenuFrame:Show()

    -- Ensure buttons are visible when opening.
    for i = 1, table.getn(RingMenu_usedButtons) do
        RingMenu_usedButtons[i]:Show()
    end
end

-- Close menu
function RingMenu_Close()

    local mouseX, mouseY = RingMenu_GetMousePosition()

    RingMenu_targetSize = 0.0
    RingMenu_targetX = mouseX
    RingMenu_targetY = mouseY

    RingMenu_isOpen = false
end

-- Toggle menu
function RingMenu_Toggle()
    if RingMenu_isOpen then
        RingMenu_Close()
    else
        RingMenu_Open()
    end
end

-- Reset settings
function RingMenu_ResetDefaultSettings()
    RingMenu_settings = RingMenu_CopyTable(RingMenu_defaultSettings)
end

-- Action button page hook
local ActionButton_GetPagedID_Old = ActionButton_GetPagedID

function RingMenuButton_GetPagedID(button)
    if button.isRingMenu then
        return RingMenu_settings.startPageID + button:GetID() - 1
    else
        return ActionButton_GetPagedID_Old(button)
    end
end

ActionButton_GetPagedID = RingMenuButton_GetPagedID

-- Initialize
RingMenu_Close()
RingMenuFrame_ConfigureButtons()

-- Animation
RingMenuFrame:SetScript("OnUpdate", function()

    if RingMenu_currentSize ~= RingMenu_targetSize then

        if math.abs(RingMenu_currentSize - RingMenu_targetSize) < 0.001 then
            RingMenu_currentSize = RingMenu_targetSize
        end

        local animationSpeed

        if RingMenu_isOpen then
            animationSpeed = RingMenu_settings.animationSpeedOpen
        else
            animationSpeed = RingMenu_settings.animationSpeedClose
        end

        local elapsed = arg1 or 0
        local alpha = math.pow(0.001, elapsed * animationSpeed)

        RingMenu_currentSize = RingMenu_Lerp(
            RingMenu_targetSize,
            RingMenu_currentSize,
            alpha
        )

        RingMenu_currentX = RingMenu_Lerp(
            RingMenu_targetX,
            RingMenu_currentX,
            alpha
        )

        RingMenu_currentY = RingMenu_Lerp(
            RingMenu_targetY,
            RingMenu_currentY,
            alpha
        )

        RingMenu_UpdateButtonPositions()
    end

    -- Hide frame when closing animation finishes.
    if not RingMenu_isOpen and RingMenu_currentSize == RingMenu_targetSize then
        RingMenuFrame:Hide()
    end
end)
