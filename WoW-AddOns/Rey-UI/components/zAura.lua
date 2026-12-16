-- zAura.lua (modified)
-- * Player BUFFS under the player frame (default BuffFrame hidden)
-- * Player buffs + debuffs: own timer text (color/size configurable), flash when about to expire,
--   tooltip, right-click on a buff cancels it
-- * Target debuff timer throttled
-- * Everything below is configurable in game: zUI options > "Buffs & Debuffs"
--   (values live in C.aura, defaults are created here)
zUI:RegisterComponent("zAura", function ()

local maxBuffs = 32;
local flashBelow = 5; -- seconds left before an icon starts flashing

-------------------------------==[[ Config helpers ]]==-------------------------->

-- numeric setting from C.aura, creates the default on first use so the options GUI can show it
local function cfgNum(key, default)
	if C.aura[key] == nil then C.aura[key] = tostring(default) end
	local v = tonumber(C.aura[key])
	if v then return v end
	return default
end

-- "r,g,b,a" string setting -> r, g, b
local function cfgColor(key, default)
	if C.aura[key] == nil then C.aura[key] = default end
	local _, _, r, g, b = string.find(C.aura[key], "([%d%.]+),([%d%.]+),([%d%.]+)")
	if r then return tonumber(r), tonumber(g), tonumber(b) end
	return 1, 1, 1
end

-- create all defaults once
cfgNum("buff_size", 30);
cfgNum("buff_per_row", 6);
cfgNum("buff_x", 40);
cfgNum("buff_y", 14);
cfgNum("debuff_size", 30);
cfgNum("debuff_x", -5);
cfgNum("debuff_y", 106);
cfgNum("timer_size", 10);
cfgColor("timer_color", "1,0.9,0,1");
cfgNum("target_size", 18);
cfgNum("target_x", 5);
cfgNum("target_y", 106);
cfgNum("target_timer_size", 12);

local ApplyPlayer -- assigned below when player auras are enabled

-----------------------------==[[ TargetofTarget Stuff ]]==-------------------------->

local OnUpdate = function()
	for i = 1, 4 do
		local f = 'TargetofTargetFrameDebuff'..i
		local d = _G[f..'Border']
		local icon = _G[f..'Icon']
		if d then
			local r, g, b = d:GetVertexColor()
			zSkinColor(_G[f], r*1.5, g*1.5, b*1.5)
			d:SetAlpha(0)
			icon:SetTexCoord(.1, .9, .1, .9)
		end
	end
end

local OnEvent = function()
	for i = 2, 4 do
		local bu = _G['TargetofTargetFrameDebuff'..i]
		bu:ClearAllPoints()
		if i == 2 then
			bu:SetPoint('LEFT', _G['TargetofTargetFrameDebuff1'], 'RIGHT', 4, 0)
		elseif i == 3 then
			bu:SetPoint('TOPLEFT', _G['TargetofTargetFrameDebuff1'], 'BOTTOMLEFT', 0, -4)
		else
			bu:SetPoint('LEFT', _G['TargetofTargetFrameDebuff3'], 'RIGHT', 4, 0)
		end
	end

	for i = 1, 4 do zStyle_Button(_G['TargetofTargetFrameDebuff'..i], 0) end
end

local e = CreateFrame('Frame', 'zToT', TargetofTargetTextureFrame)
e:RegisterEvent'PLAYER_LOGIN'
e:SetScript('OnEvent', OnEvent)
e:SetScript('OnUpdate', OnUpdate)

-------------------------------==[[ PlayerFrame Buff & Debuffs ]]==-------------------------->

if (C.aura.player == "1") then

	local function FormatTime(secs)
		if secs >= 3600 then
			return math.floor(secs / 3600 + 0.5) .. "h"
		elseif secs >= 60 then
			return math.floor(secs / 60 + 0.5) .. "m"
		end
		return math.floor(secs + 0.5) .. ""
	end

	-- Own timer text (outlined) on its own frame above the icon.
	-- Size and color are set in ApplyPlayer().
	local function CreateTimerText(bu)
		local tf = CreateFrame("Frame", nil, bu)
		tf:SetAllPoints(bu)
		tf:SetFrameLevel(bu:GetFrameLevel() + 3)
		bu.Timer = tf:CreateFontString(nil, "OVERLAY")
		bu.Timer:SetFont(STANDARD_TEXT_FONT, 10, "OUTLINE")
		bu.Timer:SetPoint("CENTER", tf, "CENTER", 0, 0)
	end

	-- Shared per-icon update: timer text + flash when about to expire.
	-- filter is "HARMFUL" (debuffs) or "HELPFUL" (buffs). bu.id is the 1-based slot.
	local function AuraTick(bu, filter)
		local now = GetTime()

		-- poll the real time left a few times per second
		if (bu.tick or 0) <= now then
			bu.tick = now + .4
			local idx = GetPlayerBuff(bu.id - 1, filter)
			local timeleft = 0
			if idx and idx >= 0 then
				timeleft = GetPlayerBuffTimeLeft(idx) or 0
			end
			bu.expire = now + timeleft
		end

		local remain = (bu.expire or 0) - now

		if remain > 0 then
			if (C.aura.timers == "1") then
				local text = FormatTime(remain)
				if text ~= bu.lastText then
					bu.lastText = text
					bu.Timer:SetText(text)
				end
				bu.Timer:Show()
			end

			if remain < flashBelow then
				bu:SetAlpha(.55 + .45 * math.abs(math.sin(now * 6)))
			else
				bu:SetAlpha(1)
			end
		else
			bu.Timer:Hide()
			bu:SetAlpha(1)
		end
	end

	------------------------------==[[ Debuffs (above the frame) ]]==------------------------>

	zUI.PlayerDebuffs = {};

	for i = 1, 16 do
		if (i == 1) then
			zUI.PlayerDebuffs[i] = CreateFrame('Button', 'zPlayerFrameDebuff'..i, PlayerFrame);
		elseif (i == 9) then
			zUI.PlayerDebuffs[i] = CreateFrame('Button', 'zPlayerFrameDebuff'..i, zUI.PlayerDebuffs[1]);
		else
			zUI.PlayerDebuffs[i] = CreateFrame('Button', 'zPlayerFrameDebuff'..i, zUI.PlayerDebuffs[i - 1]);
		end

		local bu = zUI.PlayerDebuffs[i]

		bu.Count = bu:CreateFontString("zPlayerFrameDebuff"..i.."Count", "OVERLAY", "NumberFontNormalSmall");
		bu.Count:SetPoint("BOTTOMRIGHT", bu, -1, 0);

		bu.Icon = bu:CreateTexture("zPlayerFrameDebuff"..i.."Icon", "ARTWORK");
		bu.Icon:SetTexCoord(.1, .9, .1, .9);
		bu.Icon:SetAllPoints();

		CreateTimerText(bu);

		bu.id = i;

		zSkin(bu, 0);
		zSkinColor(bu, 0, 1, 0);
		bu:Hide();

		bu:SetScript("OnUpdate", function()
			AuraTick(this, "HARMFUL")
		end)

		bu:SetScript("OnEnter", function()
			GameTooltip:SetOwner(this, "ANCHOR_TOPRIGHT");
			GameTooltip:SetPlayerBuff(GetPlayerBuff(this.id - 1, "HARMFUL"));
		end)

		bu:SetScript("OnLeave", function()
			GameTooltip:Hide();
		end)
	end

	function zPlayerDebuffs_Event()
		for i = 1, 16 do
			local icon, stack, dtype = UnitDebuff('player', i)
			local bu = zUI.PlayerDebuffs[i]

			if bu and icon then
				local colour = DebuffTypeColor[dtype] or DebuffTypeColor["none"]

				if stack and stack > 1 then
					bu.Count:SetText(stack)
					bu.Count:Show()
				else
					bu.Count:Hide()
				end

				bu.Icon:SetTexture(icon)
				zSkinColor(bu, colour.r*1.4, colour.g*1.4, colour.b*1.4)

				bu.id = i
				bu.tick = 0
				bu:Show()
			else
				if bu then
					bu:SetAlpha(1)
					bu:Hide()
				end
			end
		end
	end

	local f = CreateFrame('Frame', 'zPlayerDebuffs')
	f:RegisterEvent("PLAYER_ENTERING_WORLD");
	f:RegisterEvent("PLAYER_AURAS_CHANGED");
	f:SetScript('OnEvent', zPlayerDebuffs_Event);

	------------------------------==[[ Buffs (under the frame) ]]==------------------------>

	zUI.PlayerBuffs = {};

	for i = 1, maxBuffs do
		local bu = CreateFrame('Button', 'zPlayerFrameBuff'..i, PlayerFrame);
		zUI.PlayerBuffs[i] = bu

		bu.Count = bu:CreateFontString("zPlayerFrameBuff"..i.."Count", "OVERLAY", "NumberFontNormalSmall");
		bu.Count:SetPoint("BOTTOMRIGHT", bu, -1, 0);

		bu.Icon = bu:CreateTexture("zPlayerFrameBuff"..i.."Icon", "ARTWORK");
		bu.Icon:SetTexCoord(.1, .9, .1, .9);
		bu.Icon:SetAllPoints();

		CreateTimerText(bu);

		bu.id = i;

		zSkin(bu, 0);
		zSkinColor(bu, .6, .6, .6);
		bu:Hide();

		bu:SetScript("OnUpdate", function()
			AuraTick(this, "HELPFUL")
		end)

		bu:SetScript("OnEnter", function()
			GameTooltip:SetOwner(this, "ANCHOR_BOTTOMRIGHT");
			GameTooltip:SetPlayerBuff(GetPlayerBuff(this.id - 1, "HELPFUL"));
		end)

		bu:SetScript("OnLeave", function()
			GameTooltip:Hide();
		end)

		-- right click cancels the buff
		bu:RegisterForClicks("RightButtonUp");
		bu:SetScript("OnClick", function()
			CancelPlayerBuff(GetPlayerBuff(this.id - 1, "HELPFUL"));
		end)
	end

	function zPlayerBuffs_Event()
		for i = 1, maxBuffs do
			local bu = zUI.PlayerBuffs[i]
			local idx = GetPlayerBuff(i - 1, "HELPFUL")

			if idx and idx >= 0 then
				local stack = GetPlayerBuffApplications(idx)

				if stack and stack > 1 then
					bu.Count:SetText(stack)
					bu.Count:Show()
				else
					bu.Count:Hide()
				end

				bu.Icon:SetTexture(GetPlayerBuffTexture(idx))
				bu.id = i
				bu.tick = 0
				bu:Show()
			else
				bu:SetAlpha(1)
				bu:Hide()
			end
		end
	end

	local fb = CreateFrame('Frame', 'zPlayerBuffs')
	fb:RegisterEvent("PLAYER_ENTERING_WORLD");
	fb:RegisterEvent("PLAYER_AURAS_CHANGED");
	fb:SetScript('OnEvent', zPlayerBuffs_Event);

	------------------------------==[[ Size / position / text style from config ]]==------------------------>

	ApplyPlayer = function()
		local ds = math.max(8, cfgNum("debuff_size", 30))
		local dx = cfgNum("debuff_x", -5)
		local dy = cfgNum("debuff_y", 106)
		local bs = math.max(8, cfgNum("buff_size", 30))
		local perRow = math.max(1, math.floor(cfgNum("buff_per_row", 6)))
		local bx = cfgNum("buff_x", 40)
		local by = cfgNum("buff_y", 14)
		local fs = math.max(6, cfgNum("timer_size", 10))
		local r, g, b = cfgColor("timer_color", "1,0.9,0,1")

		-- debuffs: grow to the left, second row above the first
		for i = 1, 16 do
			local bu = zUI.PlayerDebuffs[i]
			bu:ClearAllPoints()
			bu:SetWidth(ds)
			bu:SetHeight(ds)

			if i == 1 then
				bu:SetPoint("TOPRIGHT", PlayerFrame, "BOTTOMRIGHT", dx, dy)
			elseif i == 9 then
				bu:SetPoint("TOPRIGHT", zUI.PlayerDebuffs[1], "BOTTOMRIGHT", 0, ds * 2 + 4)
			else
				bu:SetPoint("RIGHT", zUI.PlayerDebuffs[i - 1], "LEFT", -4, 0)
			end

			bu.Timer:SetFont(STANDARD_TEXT_FONT, fs, "OUTLINE")
			bu.Timer:SetTextColor(r, g, b)
			bu.lastText = nil
		end

		-- buffs: grow to the right, new rows go down
		for i = 1, maxBuffs do
			local bu = zUI.PlayerBuffs[i]
			bu:ClearAllPoints()
			bu:SetWidth(bs)
			bu:SetHeight(bs)

			if i == 1 then
				bu:SetPoint("TOPLEFT", PlayerFrame, "BOTTOMLEFT", bx, by)
			elseif mod(i - 1, perRow) == 0 then
				bu:SetPoint("TOPLEFT", zUI.PlayerBuffs[i - perRow], "BOTTOMLEFT", 0, -4)
			else
				bu:SetPoint("LEFT", zUI.PlayerBuffs[i - 1], "RIGHT", 4, 0)
			end

			bu.Timer:SetFont(STANDARD_TEXT_FONT, fs, "OUTLINE")
			bu.Timer:SetTextColor(r, g, b)
			bu.lastText = nil
		end
	end

	ApplyPlayer()

	-- Hide the default buff display at the top right of the screen
	if BuffFrame then
		BuffFrame:Hide()
		BuffFrame:SetScript("OnShow", function() this:Hide() end)
	end

end

-------------------------------==[[ TargetFrame Buff & Debuffs ]]==-------------------------->

local function AddAllTargetBuffs()
	local numBuffs, numDebuffs = 0, 0
	local size = math.max(8, cfgNum("target_size", 18))

	for i=1, MAX_TARGET_BUFFS do
		local bu = _G['TargetFrameBuff'..i]
		local icon = UnitBuff('target', i)

		if bu and icon then
			_G['TargetFrameBuff'..i..'Icon']:SetTexture(icon)
			bu.id = i
			numBuffs = numBuffs + 1;
			bu:Show()
		else
			if bu then bu:Hide() end
		end
	end

	for i = 1, 16 do
		local icon, stack, dtype = UnitDebuff('target', i)
		local bu = _G['TargetFrameDebuff'..i]

		if bu and icon then
			local count = _G['TargetFrameDebuff'..i..'Count']
			local border = _G['TargetFrameDebuff'..i..'Border']
			local colour = DebuffTypeColor[dtype] or DebuffTypeColor['none']

			zSkin(bu,0);

			if stack and stack > 1 then
				count:ClearAllPoints();
				count:SetPoint("BOTTOM",bu, 1, -5);
				count:SetJustifyH("CENTER");
				count:SetFont("Fonts\\ARIALN.TTF", 10, "OUTLINE");
				count:SetText(stack)
				count:Show()
			else
				count:Hide()
			end

			border:SetAlpha(0)
			border:Hide()

			_G['TargetFrameDebuff'..i..'Icon']:SetTexture(icon)
			_G['TargetFrameDebuff'..i..'Icon']:SetTexCoord(.1, .9, .1, .9)

			zSkinColor(bu, colour.r*1.4, colour.g*1.4, colour.b*1.4)

			bu.id = i
			numDebuffs = numDebuffs + 1;
			bu:Show()
		else
			if bu then
				bu:Hide()
			end
		end
	end

	----------------------==[[ Anchor ABOVE Frame 8 + 8 ]]==------------------------>

	if (C.aura.above == "1") then
		local tx = cfgNum("target_x", 5)
		local ty = cfgNum("target_y", 106)

		TargetFrameDebuff1:ClearAllPoints();
		TargetFrameDebuff1:SetPoint("TOPLEFT", "TargetFrame", "BOTTOMLEFT", tx, ty);

		for i = 2, 8 do
			local bu = _G['TargetFrameDebuff'..i]
			bu:ClearAllPoints();
			local z = i - 1;
			bu:SetPoint("LEFT", _G['TargetFrameDebuff'..z], "RIGHT", 4, 0);
		end

		TargetFrameDebuff9:ClearAllPoints();
		TargetFrameDebuff9:SetPoint("TOPLEFT", TargetFrameDebuff1, "BOTTOMLEFT", 0, size * 2 + 4);

		for i = 10, 16 do
			local bu = _G['TargetFrameDebuff'..i]
			bu:ClearAllPoints();
			local z = i - 1;
			bu:SetPoint("LEFT", _G['TargetFrameDebuff'..z], "RIGHT", 4, 0);
		end
	end

	-- resize Debuffs
	for i=1, 16 do
		local button = _G["TargetFrameDebuff"..i]
		local debuffFrame = _G["TargetFrameDebuff"..i.."Border"];

		if ( debuffFrame ) then
			debuffFrame:Hide();
		end

		button:SetWidth(size);
		button:SetHeight(size);
	end
end

hooksecurefunc("TargetDebuffButton_Update", AddAllTargetBuffs,true)

if (C.aura.timers == "1") then
	local f = CreateFrame('Frame', 'zTargetDebuffs')

	f:SetScript('OnUpdate', function()
		-- throttled, was running every frame
		if (this.t or 0) > GetTime() then return end
		this.t = GetTime() + .2

		local textSize = cfgNum("target_timer_size", 12)

		for i = 1, 16 do
			local icon = UnitDebuff('target', i)
			local bu = _G['TargetFrameDebuff'..i]

			if bu and icon then
				bu.cd = bu.cd or CreateFrame("Model", nil, bu, "CooldownFrameTemplate")
				bu.cd.zCooldownType = "ALL"
				bu.cd.zTextSize = textSize

				local name, rank, texture, stacks, dtype, duration, timeleft = libdebuff:UnitDebuff("target", i)

				if duration and timeleft then
					bu.cd:SetAlpha(0)
					CooldownFrame_SetTimer(bu.cd, GetTime() + timeleft - duration, duration, 1)
				end
			end
		end
	end);
end

-------------------------------==[[ Called by the options GUI ]]==-------------------------->

-- Re-applies size/position/colors immediately after a setting is changed in the GUI
function zUI_AuraUpdate()
	if ApplyPlayer then ApplyPlayer() end
	AddAllTargetBuffs()
end

end)
