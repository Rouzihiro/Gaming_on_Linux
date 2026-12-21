-- Credist to Modernist, modUI
-- Patched: every frame/region lookup is nil-guarded so missing frames
-- (e.g. UIOptionsFrame on Turtle WoW) no longer throw errors.
zUI:RegisterSkin("Theme", function () --modui inspired

	ZUI_COLOURELEMENTS_FOR_UI = {}
	ZUI_COLOURELEMENTS_BORDER_FOR_UI = {}

	-- Helpers ---------------------------------------------------------------
	local function add(v)
		if v then table.insert(ZUI_COLOURELEMENTS_FOR_UI, v) end
	end

	local function addBorder(v)
		if v then table.insert(ZUI_COLOURELEMENTS_BORDER_FOR_UI, v) end
	end

	-- Adds the regions of `frame` found at the given indices (skips missing ones)
	-- Returns the list of added regions
	local function addRegions(frame, idx)
		local added = {}
		if not frame or not frame.GetRegions then return added end
		local r = { frame:GetRegions() }
		for _, i in ipairs(idx) do
			if r[i] then
				table.insert(ZUI_COLOURELEMENTS_FOR_UI, r[i])
				table.insert(added, r[i])
			end
		end
		return added
	end

	-- Same as addRegions but also darkens immediately (used for LoD addons)
	local function addRegionsDark(frame, idx)
		local added = addRegions(frame, idx)
		for _, v in ipairs(added) do v:SetVertexColor(0.4, 0.4, 0.4) end
	end

	local function getFaction()
		local faction = UnitFactionGroup("player")
		if faction then return faction end
		return "Horde"
	end
	--------------------------------------------------------------------------

	if (C.global.darkmode == "1") then
		local zTOOLTIP_DEFAULT_COLOR = { r = 0, g = 0, b = 0 };
		local zTOOLTIP_DEFAULT_BACKGROUND_COLOR = { r = 0.0, g = 0.0, b = 0.0 };

		if ItemRefTooltip then
			ItemRefTooltip:SetBackdropColor(zTOOLTIP_DEFAULT_BACKGROUND_COLOR.r, zTOOLTIP_DEFAULT_BACKGROUND_COLOR.g, zTOOLTIP_DEFAULT_BACKGROUND_COLOR.b);
		end

		hooksecurefunc("GameTooltip_OnLoad", function()
			this:SetBackdropColor(zTOOLTIP_DEFAULT_BACKGROUND_COLOR.r, zTOOLTIP_DEFAULT_BACKGROUND_COLOR.g, zTOOLTIP_DEFAULT_BACKGROUND_COLOR.b,1);
		end,true)

		hooksecurefunc("GameTooltip_OnShow", function()
			this:SetBackdropColor(zTOOLTIP_DEFAULT_BACKGROUND_COLOR.r, zTOOLTIP_DEFAULT_BACKGROUND_COLOR.g, zTOOLTIP_DEFAULT_BACKGROUND_COLOR.b,1);
		end,true)

		hooksecurefunc("GameTooltip_OnHide", function()
			this:SetBackdropColor(zTOOLTIP_DEFAULT_BACKGROUND_COLOR.r, zTOOLTIP_DEFAULT_BACKGROUND_COLOR.g, zTOOLTIP_DEFAULT_BACKGROUND_COLOR.b,1);
		end,true)
	end

	-- UIOptionsFrame does not exist on every client (removed on Turtle WoW)
	if UIOptionsFrame then
		UIOptionsFrame:SetScript("OnShow", function() -- Move to style?
			-- default events
			if UIOptionsFrame_Load then UIOptionsFrame_Load(); end
			if MultiActionBar_Update then MultiActionBar_Update(); end
			if MultiActionBar_ShowAllGrids then MultiActionBar_ShowAllGrids(); end
			if Disable_BagButtons then Disable_BagButtons(); end
			if UpdateMicroButtons then UpdateMicroButtons(); end

			-- Turtle WoW has removed this frame, causing errors if playing on another server
			if (not Turtle_ChallengesCache) and UIOptionsBlackground then
				UIOptionsBlackground:Hide() -- removes black sideos for UIOptions (Interface)
			end

			-- customize
			UIOptionsFrame:SetMovable(true)
			UIOptionsFrame:EnableMouse(true)
			UIOptionsFrame:SetScale(.8)
			UIOptionsFrame:SetScript("OnMouseDown",function()
				UIOptionsFrame:StartMoving()
			end)

			UIOptionsFrame:SetScript("OnMouseUp",function()
				UIOptionsFrame:StopMovingOrSizing()
			end)
		end)
	end

	for _, v in pairs({
			-- MINIMAP CLUSTER
		--MinimapBorder,

		MiniMapMailBorder,
		MiniMapTrackingBorder,
		MiniMapMeetingStoneBorder,
		MiniMapBattlefieldBorder,

			-- UNIT & CASTBAR
		--PlayerFrameTexture,
		--TargetFrameTexture,
		PetFrameTexture,
		PartyMemberFrame1Texture,
		PartyMemberFrame2Texture,
		PartyMemberFrame3Texture,
		PartyMemberFrame4Texture,
		PartyMemberFrame1PetFrameTexture,
		PartyMemberFrame2PetFrameTexture,
		PartyMemberFrame3PetFrameTexture,
		PartyMemberFrame4PetFrameTexture,
		TargetofTargetTexture,
		CastingBarBorder,
			-- MAIN MENU BAR
		MainMenuBarTexture0,
		MainMenuBarTexture1,
		MainMenuBarTexture2,
		MainMenuBarTexture3,
		MainMenuMaxLevelBar0,
		MainMenuMaxLevelBar1,
		MainMenuMaxLevelBar2,
		MainMenuMaxLevelBar3,
		MainMenuXPBarTextureLeftCap,
		MainMenuXPBarTextureRightCap,
		MainMenuXPBarTextureMid,
		BonusActionBarTexture0,
		BonusActionBarTexture1,
		ReputationWatchBarTexture0,
		ReputationWatchBarTexture1,
		ReputationWatchBarTexture2,
		ReputationWatchBarTexture3,
		ReputationXPBarTexture0,
		ReputationXPBarTexture1,
		ReputationXPBarTexture2,
		ReputationXPBarTexture3,
		ShapeshiftBarLeft,
		ShapeshiftBarMiddle,
		ShapeshiftBarRight,
		SlidingActionBarTexture0,
		SlidingActionBarTexture1,
		MainMenuBarLeftEndCap,
		MainMenuBarRightEndCap,
	}) do add(v) end

	if ExhaustionTick and ExhaustionTick.GetNormalTexture then
		add(ExhaustionTick:GetNormalTexture())
	end

	if (C.actionbars.endcap == "0") then
		if MainMenuBarLeftEndCap then MainMenuBarLeftEndCap:Hide(); end
		if MainMenuBarRightEndCap then MainMenuBarRightEndCap:Hide(); end
	end

	if (zActionBarArtSmallLeft ~= nil) then
		for _, v in pairs({
			zActionBarArtSmallLeft,
			zActionBarArtSmallRight,
			zActionBarArtLargeLeft,
			zActionBarArtLargeRight,
		}) do add(v) end
	end

	if (zActionBarTexture1) then
		for _, v in pairs({
			zActionBarTexture1,
			zActionBarTexture2,
			zActionBarTexture3,
			zActionBarTexture4,
			zActionBarEndCapLeft,
			zActionBarEndCapRight,
		}) do add(v) end
	end

	-- BAGS
	if C.skins.bags == "1" then
		for i = 1, 12 do
			addRegions(_G['ContainerFrame'..i], {2, 3, 5, 7})
		end
	end

	-- BANK
	if C.skins.bank == "1" then
		addRegions(BankFrame, {2})
	end

	-- HELP
	addRegions(HelpFrame, {1, 2, 3, 4, 5, 6, 7})

	--------------------------------------------------------------------------->
	-- PAPERDOLL
	if C.skins.paperdoll == "1" then
		addRegions(PaperDollFrame, {1, 2, 3, 4, 6})
	end

	-- REPUTATION
	if C.skins.reputation == "1" then
		addBorder(ReputationDetailFrame)
		addRegions(ReputationFrame, {1, 2, 3, 4})
		for i = 1, 15 do
			addRegions(_G['ReputationBar'..i], {1, 2})
		end
	end

	-- SKILL
	if C.skins.skills == "1" then
		addRegions(SkillFrame, {1, 2, 3, 4})
		add(ReputationDetailCorner)
		add(ReputationDetailDivider)
	end

	-- HONOR
	if C.skins.honor == "1" then
		addRegions(HonorFrame, {1, 2, 3, 4})
	end

	--------------------------------------------------------------------------->

	-- MERCHANT
	if C.skins.merchant == "1" then
		addRegions(MerchantFrame, {2, 3, 4, 5, 9, 10, 11, 12, 13, 14})
		add(MerchantBuyBackItemNameFrame)
	end

	-- LETTER
	addRegions(ItemTextFrame, {2, 3, 4, 5})

	local f = CreateFrame'Frame'
	f:RegisterEvent'PLAYER_ENTERING_WORLD'

	-- If we run code that want to know FACTION we need to wait until Entering World etc..
	f:SetScript('OnEvent', function()

		if event == 'PLAYER_ENTERING_WORLD' then
			for _, v in pairs({
				ItemTextFrame}) do

				-- It seems like the order in which this happens is very important!
				--> CreateTexture
				--> SetTexture
				--> SetWidth .....
				v.Material = v:CreateTexture(nil, 'OVERLAY', nil, 7)

				v.Material:SetTexture("Interface\\AddOns\\Rey-UI\\img\\QuestBG_" .. getFaction())

				v.Material:SetWidth(512)
				v.Material:SetHeight(446)
				v.Material:SetPoint('TOPLEFT', v, 22, -74)
				v.Material:SetVertexColor(.9, .9, .9)
			end
		end

	end)

	-- MAIL
	if C.skins.mail == "1" and MailFrame then
		addRegions(OpenMailFrame, {2, 3, 4, 5})
		addRegions(MailFrame, {2, 3, 4, 5})

		MailFrame.Material = MailFrame:CreateTexture(nil, 'OVERLAY', nil, 7)
		MailFrame.Material:SetWidth(551) MailFrame.Material:SetHeight(450)
		MailFrame.Material:SetPoint('TOPLEFT', MailFrame, 23, -74)
		MailFrame.Material:SetVertexColor(.9, .9, .9)

		MailFrame:SetScript('OnShow', function()
			MailFrame.Material:SetTexture("Interface\\AddOns\\Rey-UI\\img\\QuestBG_" .. getFaction())
		end)

		if SendMailPackageButton then
			SendMailPackageButton:SetScript('OnShow', function()
				if MailFrame.Material:IsShown() then MailFrame.Material:Hide() end
			end)
			SendMailPackageButton:SetScript('OnHide', function()
				if MailFrame:IsShown() then MailFrame.Material:Show() end
			end)
		end
	end

	-- BREATH TIMER, EXHAUSTION etc... (MirrorTimer)
	for i = 1, (MIRRORTIMER_NUMTIMERS or 3) do
		addRegions(_G['MirrorTimer'..i], {3})
	end

	-- POPUP
	for i = 1, 4 do
		addBorder(_G['StaticPopup'..i])
	end

	-- QUEST
	if C.skins.quest == "1" then

		for _, v in pairs({
			QuestFrameGreetingPanel,
			QuestFrameDetailPanel,
			QuestFrameProgressPanel,
			QuestFrameRewardPanel,
			GossipFrameGreetingPanel}) do

			addRegions(v, {1, 2, 3, 4})

			if v == GossipFrameGreetingPanel or v == QuestFrameGreetingPanel then
				v.Corner = v:CreateTexture(nil, 'OVERLAY', nil, 7)
				v.Corner:SetTexture[[Interface\QuestFrame\UI-Quest-BotLeftPatch]]
				v.Corner:SetWidth(132)
				v.Corner:SetHeight(64)
				v.Corner:SetPoint('BOTTOMLEFT', v, 21, 68)
				add(v.Corner)
			end
		end

		local f = CreateFrame'Frame'
		f:RegisterEvent'PLAYER_ENTERING_WORLD'

		-- If we run code that want to know FACTION we need to wait until Entering World etc..
		f:SetScript('OnEvent', function()

			if event == 'PLAYER_ENTERING_WORLD' then
				for _, v in pairs({
					QuestFrameGreetingPanel,
					QuestFrameDetailPanel,
					QuestFrameProgressPanel,
					QuestFrameRewardPanel,
					GossipFrameGreetingPanel}) do

					-- It seems like the order in which this happens is very important!
					--> CreateTexture
					--> SetTexture
					--> SetWidth .....
					v.Material = v:CreateTexture(nil, 'OVERLAY', nil, 7)

					v.Material:SetTexture("Interface\\AddOns\\Rey-UI\\img\\QuestBG_" .. getFaction())

					v.Material:SetWidth(511)
					v.Material:SetHeight(418)
					v.Material:SetPoint('TOPLEFT', v, 24, -82)
					v.Material:SetVertexColor(.9, .9, .9)
				end
			end

		end)

		-- QUEST LOG
		addRegions(QuestLogFrame, {3, 4, 5, 6})

		if QuestLogDetailScrollFrame and QuestLogDetailScrollChildFrame then
			local qlMaterial = QuestLogDetailScrollFrame.Material or QuestLogDetailScrollFrame:CreateTexture(nil, "BACKGROUND")

			-- zUI QuestLog texture transparency size: x-211, y-103
			-- See SetPoint() below. Shorten height by 2px
			local qlFrameX = QuestLogDetailScrollChildFrame:GetWidth() + 211
			local qlFrameY = QuestLogDetailScrollChildFrame:GetHeight() + 101

			QuestLogDetailScrollFrame:SetScript('OnShow', function()
				qlMaterial:SetTexture("Interface\\AddOns\\Rey-UI\\img\\QuestBG_" .. getFaction())
			end)

			qlMaterial:SetWidth(qlFrameX)
			qlMaterial:SetHeight(qlFrameY)
			qlMaterial:SetPoint("TOPLEFT", 0, 2) -- offset 2px for better alignment
			qlMaterial:SetVertexColor(.9, .9, .9)
		end
	end

	-- QUEST TIMER
	addBorder(QuestTimerFrame)
	add(QuestTimerHeader)

	-- RAIDINFO
	if C.skins.raidinfo == "1" then
		addRegions(RaidInfoFrame, {3})
	end

	-- SOCIAL
	if C.skins.social == "1" then
		addRegions(FriendsFrame, {2, 3, 4, 5})
	end

	if C.skins.guild == "1" then
		addRegions(GuildMemberDetailFrame, {20})
		addBorder(GuildMemberDetailFrame)
		add(GuildMemberDetailCorner)
	end

	-- SPELLBOOK
	if C.skins.spellbook == "1" then

		addRegions(SpellBookFrame, {2, 3, 4, 5})

		-- TODO once again find that texture... Found an old blizzard test image lol,

		local f = CreateFrame'Frame'

		f:RegisterEvent'PLAYER_ENTERING_WORLD'

		-- If we run code that want to know FACTION we need to wait until Entering World etc..
		f:SetScript('OnEvent', function()

			if event == 'PLAYER_ENTERING_WORLD' and SpellBookFrame then

				SpellBookFrame.Material = SpellBookFrame:CreateTexture(nil, 'OVERLAY', nil, 7)

				SpellBookFrame.Material:SetTexture("Interface\\AddOns\\Rey-UI\\img\\QuestBG_" .. getFaction())
				SpellBookFrame.Material:SetWidth(544) -- 300
				SpellBookFrame.Material:SetHeight(445) -- 336
				SpellBookFrame.Material:SetPoint('TOPLEFT', SpellBookFrame, 22, -74)
				SpellBookFrame.Material:SetVertexColor(.9, .9, .9)
			end
		end)
	end

	-- TABARD
	if C.skins.tabard == "1" then
		addRegions(TabardFrame, {2, 3, 4, 5})
	end

	-- TAXI
	if C.skins.taxi == "1" then
		addRegions(TaxiFrame, {2, 3, 4, 5})
	end

	-- TRADE
	if C.skins.trade == "1" then
		addRegions(TradeFrame, {3, 4, 5, 6})
	end

	-- WARDROBE
	if C.skins.wardrobe == "1" then
		addRegions(DressUpFrame, {2, 3, 4, 5})
	end

	-- WORLDMAP
	addRegions(WorldMapFrame, {2, 3, 4, 5, 6, 9, 10, 11, 12, 13})

	-- COLOUR PICKER
	addBorder(ColorPickerFrame)
	add(ColorPickerFrameHeader)

	-- MENU
	addBorder(GameMenuFrame)
	add(GameMenuFrameHeader)

	-- GRAPHICS MENU
	addBorder(OptionsFrame)
	add(OptionsFrameHeader)

	-- SOUND MENU
	addBorder(SoundOptionsFrame)
	add(SoundOptionsFrameHeader)

	-- ADDONS
	local f = CreateFrame'Frame'
	f:RegisterEvent'ADDON_LOADED'
	f:SetScript('OnEvent', function()

		if arg1 == 'Blizzard_AuctionUI' then            -- AUCTION
			addRegionsDark(AuctionFrame, {2, 3, 4, 5, 6, 7})
			addRegionsDark(AuctionDressUpFrame, {1, 2})
			addRegionsDark(AuctionDressUpFrameCloseButton, {4})
			for i = 1, 15 do
				local btn = _G['AuctionFilterButton'..i]
				local tex = btn and btn:GetNormalTexture()
				if tex then
					add(tex)
					tex:SetVertexColor(0.4, 0.4, 0.4)
				end
			end
		elseif arg1 == 'Blizzard_CraftUI' then          -- CRAFT
			addRegionsDark(CraftFrame, {2, 3, 4, 5})
		elseif arg1 == 'Blizzard_InspectUI' then        -- INSPECT
			addRegionsDark(InspectPaperDollFrame, {1, 2, 3, 4})
			addRegionsDark(InspectHonorFrame, {1, 2, 3, 4})
		elseif arg1 == 'Blizzard_MacroUI' then          -- MACRO
			addRegionsDark(MacroFrame, {2, 3, 4, 5})
			addRegionsDark(MacroPopupFrame, {1, 2, 3, 4})
		elseif arg1 == 'Blizzard_RaidUI' then
			addRegionsDark(ReadyCheckFrame, {2})        -- READYCHECK
		elseif arg1 == 'Blizzard_TalentUI' then         -- TALENTS
			addRegionsDark(TalentFrame, {2, 3, 4, 5})
		elseif arg1 == 'Blizzard_TradeSkillUI' then     -- TRADESKILL
			addRegionsDark(TradeSkillFrame, {2, 3, 4, 5})
		elseif arg1 == 'Blizzard_TrainerUI' then        -- TRAINER
			addRegionsDark(ClassTrainerFrame, {2, 3, 4, 5})
		end
	end)

	-- Execute
	for _, v in pairs(ZUI_COLOURELEMENTS_FOR_UI) do
		if v and v.SetVertexColor and (C.global.darkmode == "1") then v:SetVertexColor(0.4, 0.4, 0.4); end
	end
	for _, v in pairs(ZUI_COLOURELEMENTS_BORDER_FOR_UI) do
		if v and v.SetBackdropBorderColor and (C.global.darkmode == "1") then v:SetBackdropBorderColor(0.4, 0.4, 0.4); end
	end
end)
