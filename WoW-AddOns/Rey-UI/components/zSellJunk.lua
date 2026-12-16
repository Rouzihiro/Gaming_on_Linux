-- zSellJunk.lua
-- Adds a "Sell Grey Items" button to every merchant window.
-- Idea and logic based on the Sell Junk module of ShaguTweaks (credits to Shagu).
-- Difference: the gold earned is measured from your actual money, so no item price database is needed.
zUI:RegisterComponent("zSellJunk", function ()

local processed = {}

local function CreateGoldString(money)
	if type(money) ~= "number" then return "-" end

	local gold = floor(money / 100 / 100)
	local silver = floor(mod((money / 100), 100))
	local copper = floor(mod(money, 100))

	local text = ""
	if gold > 0 then text = text .. "|cffffffff" .. gold .. "|cffffd700g" end
	if silver > 0 or gold > 0 then text = text .. "|cffffffff " .. silver .. "|cffc7c7cfs" end
	text = text .. "|cffffffff " .. copper .. "|cffeda55fc"

	return text
end

local function IsGrey(link)
	return link and string.find(link, "ff9d9d9d")
end

local function HasGreyItems()
	for bag = 0, 4, 1 do
		for slot = 1, GetContainerNumSlots(bag), 1 do
			if IsGrey(GetContainerItemLink(bag, slot)) then return true end
		end
	end
	return nil
end

local function GetNextGreyItem()
	for bag = 0, 4, 1 do
		for slot = 1, GetContainerNumSlots(bag), 1 do
			if IsGrey(GetContainerItemLink(bag, slot)) and not processed[bag.."x"..slot] then
				processed[bag.."x"..slot] = true
				return bag, slot
			end
		end
	end

	return nil, nil
end

-- prints the result a moment after selling is done, so the server has updated your money
local report = CreateFrame("Frame", nil, nil)
report:Hide()
report:SetScript("OnUpdate", function()
	if GetTime() < this.at then return end
	this:Hide()

	local earned = GetMoney() - this.startMoney
	if earned > 0 then
		DEFAULT_CHAT_FRAME:AddMessage("Your vendor trash has been sold and you earned " .. CreateGoldString(earned))
	else
		DEFAULT_CHAT_FRAME:AddMessage("Your vendor trash has been sold.")
	end
end)

local autovendor = CreateFrame("Frame", nil, nil)
autovendor:Hide()

autovendor:SetScript("OnShow", function()
	processed = {}
	this.count = 0
	this.startMoney = GetMoney()
end)

autovendor:SetScript("OnHide", function()
	if this.count > 0 then
		report.startMoney = this.startMoney
		report.at = GetTime() + 1
		report:Show()
	end
end)

autovendor:SetScript("OnUpdate", function()
	-- throttle to one item per .1 second
	if (this.tick or 1) > GetTime() then return else this.tick = GetTime() + .1 end

	-- abort if the merchant window disappeared
	if not this.merchant then
		this:Hide()
		return
	end

	-- scan for the next grey item
	local bag, slot = GetNextGreyItem()
	if not bag or not slot then
		this:Hide()
		return
	end

	-- double check to only sell grey
	if not IsGrey(GetContainerItemLink(bag, slot)) then return end

	-- clear cursor and sell the item
	ClearCursor()
	UseContainerItem(bag, slot)
	this.count = this.count + 1
end)

-- Autosell button
autovendor.button = CreateFrame("Button", nil, MerchantFrame)
autovendor.button:SetWidth(36)
autovendor.button:SetHeight(36)
autovendor.button:SetNormalTexture("Interface\\Icons\\Spell_Shadow_SacrificialShield")
autovendor.button:GetNormalTexture():SetTexCoord(.1, .9, .1, .9)
zSkin(autovendor.button, 0)
zSkinColor(autovendor.button, .6, .6, .6)

autovendor.button:SetScript("OnEnter", function()
	GameTooltip:SetOwner(this, "ANCHOR_RIGHT")
	GameTooltip:SetText("Sell Grey Items")
	GameTooltip:Show()
end)

autovendor.button:SetScript("OnLeave", function()
	GameTooltip:Hide()
end)

autovendor.button:SetScript("OnClick", function()
	autovendor:Show()
end)

autovendor.button.Update = function()
	if not autovendor:IsVisible() and HasGreyItems() then
		autovendor.button:Enable()
		autovendor.button:GetNormalTexture():SetDesaturated(false)
	else
		autovendor.button:Disable()
		autovendor.button:GetNormalTexture():SetDesaturated(true)
	end
end

autovendor:RegisterEvent("MERCHANT_SHOW")
autovendor:RegisterEvent("MERCHANT_CLOSED")
autovendor:RegisterEvent("MERCHANT_UPDATE")
autovendor:SetScript("OnEvent", function()
	if event == "MERCHANT_CLOSED" then
		autovendor.merchant = nil
		autovendor:Hide()
	elseif event == "MERCHANT_SHOW" then
		autovendor.merchant = true
		autovendor.button:Show()
	end

	autovendor.button:Update()

	MerchantRepairText:SetText("")
	autovendor.button:ClearAllPoints()
	if MerchantRepairItemButton:IsShown() then
		autovendor.button:SetPoint("RIGHT", MerchantRepairItemButton, "LEFT", -4, 0)
	else
		autovendor.button:SetPoint("RIGHT", MerchantBuyBackItemItemButton, "LEFT", -14, 0)
	end
end)

-- only show the button on the merchant tab, not on the buyback tab
hooksecurefunc("MerchantFrame_Update", function()
	if MerchantFrame.selectedTab == 1 then
		autovendor.button:Show()
	else
		autovendor.button:Hide()
	end
end, true)

end)
