-- zUrlCopy.lua
-- Turns URLs in all chat windows into clickable links. Clicking a link opens a small
-- window with the URL selected, so you can copy it with Ctrl+C. (Idea from pfUI's chat url copy.)
zUI:RegisterComponent("zUrlCopy", function ()

local LINKCOLOR = "4da6ff"

-------------------------------==[[ Copy window ]]==-------------------------->

local frame = CreateFrame("Frame", "zUrlCopy", UIParent)
frame:SetWidth(440)
frame:SetHeight(76)
frame:SetPoint("CENTER", UIParent, "CENTER", 0, 150)
frame:SetFrameStrata("DIALOG")
frame:SetBackdrop({
	bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
	edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
	tile = true, tileSize = 16, edgeSize = 12,
	insets = { left = 3, right = 3, top = 3, bottom = 3 }
})
frame:SetBackdropColor(0, 0, 0, .9)
frame:SetMovable(true)
frame:EnableMouse(true)
frame:RegisterForDrag("LeftButton")
frame:SetScript("OnDragStart", function() this:StartMoving() end)
frame:SetScript("OnDragStop", function() this:StopMovingOrSizing() end)
frame:Hide()

frame.title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
frame.title:SetPoint("TOP", frame, "TOP", 0, -10)
frame.title:SetText("Press Ctrl+C to copy the link, then Esc")

frame.close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
frame.close:SetPoint("TOPRIGHT", frame, "TOPRIGHT", 2, 2)

frame.edit = CreateFrame("EditBox", "zUrlCopyEdit", frame)
frame.edit:SetFontObject(ChatFontNormal) -- font must be set before any text
frame.edit:SetFont(STANDARD_TEXT_FONT, 12)
frame.edit:SetTextColor(1, 1, 1, 1)
frame.edit:SetWidth(410)
frame.edit:SetHeight(20)
frame.edit:SetPoint("BOTTOM", frame, "BOTTOM", 0, 14)
frame.edit:SetAutoFocus(false)
frame.edit:SetMaxLetters(2048)
frame.edit:SetTextInsets(4, 4, 0, 0)

-- background lives on the parent frame, behind the edit box and its text
frame.editbg = frame:CreateTexture(nil, "ARTWORK")
frame.editbg:SetTexture(0, 0, 0, .6)
frame.editbg:SetPoint("TOPLEFT", frame.edit, "TOPLEFT", 0, 0)
frame.editbg:SetPoint("BOTTOMRIGHT", frame.edit, "BOTTOMRIGHT", 0, 0)

-- keep the text intact (copy only)
frame.edit:SetScript("OnTextChanged", function()
	if frame.url and this:GetText() ~= frame.url then
		this:SetText(frame.url)
		this:HighlightText()
	end
end)
frame.edit:SetScript("OnEscapePressed", function() frame:Hide() end)
frame.edit:SetScript("OnEnterPressed", function() frame:Hide() end)

-- Esc closes the window when the edit box has no focus
tinsert(UISpecialFrames, "zUrlCopy")

local function ShowUrl(url)
	frame.url = url
	frame:Show()
	frame.edit:SetText(url)
	frame.edit:HighlightText()
	frame.edit:SetFocus()
end

-------------------------------==[[ Make URLs clickable ]]==-------------------------->

-- splits trailing punctuation off the link ("see http://a.com." -> link without the dot)
local function Replace(pre, url)
	local _, _, core, tail = string.find(url, "^(.-)([%.,;:!%?%)]*)$")
	if not core or core == "" then return pre .. url end
	return pre .. "|cff" .. LINKCOLOR .. "|Hurl:" .. core .. "|h[" .. core .. "]|h|r" .. tail
end

local function LinkUrls(text)
	-- quick exit for most messages
	if not string.find(text, "://", 1, true) and not string.find(text, "www.", 1, true) then return text end
	-- already contains a url link from somewhere else
	if string.find(text, "|Hurl:", 1, true) then return text end

	text = " " .. text
	text = string.gsub(text, "(%s)(%a[%w%+%.%-]*://[^%s|]+)", Replace)
	text = string.gsub(text, "(%s)(www%.[%w_%-]+%.[^%s|]+)", Replace)
	return string.sub(text, 2)
end

local function HookChatFrame(chat)
	if not chat or chat.zUrlHooked then return end
	chat.zUrlHooked = true

	local orig = chat.AddMessage
	chat.AddMessage = function(self, text, a1, a2, a3, a4, a5)
		if type(text) == "string" then text = LinkUrls(text) end
		return orig(self, text, a1, a2, a3, a4, a5)
	end
end

for i = 1, NUM_CHAT_WINDOWS do
	HookChatFrame(_G["ChatFrame"..i])
end

-------------------------------==[[ Handle the click ]]==-------------------------->

-- 1) Hook the chat frames' own click script. This runs before any SetItemRef hook of other
--    addons, so nothing can grab the click first.
local function InstallClickHooks()
	for i = 1, NUM_CHAT_WINDOWS do
		local chat = _G["ChatFrame"..i]
		if chat then
			local current = chat:GetScript("OnHyperlinkClick")
			if current ~= chat.zUrlClick then
				chat.zUrlClick = function()
					if arg1 and string.sub(arg1, 1, 4) == "url:" then
						ShowUrl(string.sub(arg1, 5))
						return
					end
					if current then current() end
				end
				pcall(chat.SetScript, chat, "OnHyperlinkClick", chat.zUrlClick)
			end
		end
	end
end

InstallClickHooks()

-- install again once every addon is loaded, so ours is the outermost handler
local late = CreateFrame("Frame")
late:RegisterEvent("PLAYER_ENTERING_WORLD")
late:SetScript("OnEvent", function() InstallClickHooks() end)

-- 2) Fallback for links that reach SetItemRef some other way
local SetItemRef_orig = _G.SetItemRef
_G.SetItemRef = function(link, text, button)
	if link and string.sub(link, 1, 4) == "url:" then
		ShowUrl(string.sub(link, 5))
		return
	end
	return SetItemRef_orig(link, text, button)
end

end)
