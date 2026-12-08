-- Copyright The Sippy Cup Authors
-- SPDX-License-Identifier: GPL-3.0-or-later

---@class SippyCupPopups
local Popups = {};

local L = SC.Localization;
local SharedMedia = LibStub("LibSharedMedia-3.0");

---@alias PopupReminderBehaviorEnum
---| 0 -- Disabled
---| 1 -- IC
---| 2 -- Smart
---| 3 -- Always

---@class PopupReminderBehaviorTable
---@field Disabled 0
---@field IC 1
---@field Smart 2
---@field Always 3

---@type PopupReminderBehaviorTable
Popups.PopupReminderBehavior = {
	Disabled = 0,
	IC = 1,
	Smart = 2,
	Always = 3,
};

Popups.Reason = {
	ADDITION = 0,
	REMOVAL = 1,
	PRE_EXPIRATION = 2,
	TOGGLE = 3,
	STARTUP = 4,
};

Popups.BlockReason = {
	BAG        = "bag",
	COMBAT     = "combat",
	LOADING    = "loading",
	INSTANCED  = "instanced", -- unused for now
	RESTRICTED = "restricted", -- unused for now
};

---PlayPopupSound plays the chosen alert sound during a popup.
---@return nil
local function PlayPopupSound()
	local soundPath = SharedMedia:Fetch("sound", SC.Database:GetGlobalSetting("AlertSoundID"));
	if soundPath then
		PlaySoundFile(soundPath, "Master");
	end
end

local alertThrottle = false;
local lastProfileAlert;

---HandleAlerts handles playing a popup sound and/or flashing the taskbar.
---Ensures only one alert is triggered per frame to prevent spamming,
---especially during situations where many popups appear at once (e.g. startup).
---@return nil
local function HandleAlerts()
	if alertThrottle then
		return;
	end
	alertThrottle = true;

	if SC.Database:GetGlobalSetting("AlertSound") then
		PlayPopupSound();
	end
	if SC.Database:GetGlobalSetting("FlashTaskbar") then
		FlashClientIcon();
	end

	-- We save the last profile an alert played for, so we can play a new
	-- alert for cases where a popup exists on both profiles when it is switched.
	lastProfileAlert = SC.Database:GetProfileName();

	RunNextFrame(function()
		alertThrottle = false;
	end);
end

local sessionData = {};

---ResetIgnored clears all the session-based option popups.
---@return nil
function Popups.ResetIgnored()
	for auraID in pairs(sessionData) do
		local profileOptionData = SC.Database.auraToProfile[auraID];
		Popups.Toggle(nil, auraID, profileOptionData and profileOptionData.enable or false);
	end

	wipe(sessionData);
end

---IsEmpty returns true if no options are currently ignored in the session.
---@return boolean isEmpty True if SessionData is empty, otherwise false.
function Popups.IsEmpty()
	return next(sessionData) == nil;
end

---IsIgnored checks if the given profile is marked as ignored for this session.
---@param profile string The profile key to check.
---@return boolean isIgnored True if the profile is ignored, otherwise false.
function Popups.IsIgnored(profile)
	return sessionData[profile] == true;
end

local popupPool = {};
local activePopups = {};
local popupQueue = {};
local MAX_POPUPS = 5;

-- Hold deferred popups (for item counts)
Popups.deferredActions = Popups.deferredActions or {};
local deferredActions = Popups.deferredActions;

---RemoveDeferredActionsByLoc removes all deferred popup actions for a given loc key.
---@param loc string The loc key identifier to remove.
---@return nil
local function RemoveDeferredActionsByLoc(loc)
	for i = #deferredActions, 1, -1 do
		if deferredActions[i].loc == loc then
			tremove(deferredActions, i);
		end
	end
end

-- Track active popups by loc
Popups.activeByLoc = Popups.activeByLoc or {};
local activePopupByLoc = Popups.activeByLoc;

---CalculatePopupOffset determines the vertical position and anchor for stacked popups.
---@param index number The 1-based index of the popup in the stack.
---@return number offsetY Calculated vertical offset.
---@return string anchorPoint Screen anchor ("TOP", "BOTTOM", or "CENTER").
local function CalculatePopupOffset(index)
	local position = "TOP"; -- default fallback

	if SC and SC.Database then
		position = SC.Database:GetGlobalSetting("PopupPosition");
	end

	if position == "BOTTOM" then
		return 100 + ((index - 1) * 120), "BOTTOM";
	elseif position == "CENTER" then
		return ((index - 1) * -120), "CENTER";
	else -- default to TOP
		return -100 - ((index - 1) * 120), "TOP";
	end
end

---CreatePopup creates a new popup frame of the specified template type,
---sets up its scripts, skins it via ElvUI, and adds it to the popup pool.
---@param templateType string? The popup frame template to use. Defaults to "SippyCup_RefreshPopupTemplate".
---@return Frame popup The newly created popup frame.
local function CreatePopup(templateType)
	templateType = templateType or "SippyCup_RefreshPopupTemplate";
	local popup = CreateFrame("Frame", nil, UIParent, templateType);
	popup.templateType = templateType;

	popup:SetScript("OnHide", function(self)
		if not UIParent:IsShown() then
			-- Don't hide popups when UIParent is hidden (ALT+Z / ElvUI AFK mode) so positions don't get broken.
			return;
		end

		-- Remove from activePopups
		for i, frame in ipairs(activePopups) do
			if frame == self then
				tremove(activePopups, i);
				break;
			end
		end

		-- Clear loc mapping if it exists
		local loc = self.popupData and self.popupData.optionData and self.popupData.optionData.loc;
		if loc then
			activePopupByLoc[loc] = nil;
		end

		-- Reposition remaining popups
		for i, frame in ipairs(activePopups) do
			local offsetY, anchorPoint = CalculatePopupOffset(i);
			frame:ClearAllPoints();
			frame:SetPoint(anchorPoint, UIParent, anchorPoint, 0, offsetY);
		end

		-- Show next in queue if any
		if #popupQueue > 0 then
			local nextData = tremove(popupQueue, 1);
			Popups.HandleReminderPopup(nextData);
		end

		GameTooltip:Hide(); -- Hide any tooltip lingering from this popup
	end);

	SC.ElvUI.RegisterSkinnableElement(popup, "frame", true);

	if not popup.isScriptSetup then -- Use a flag to ensure this runs only once per popup instance
		popup.ItemIcon:SetScript("OnEnter", function(self)
			local currentPopup = self:GetParent();
			local data = currentPopup and currentPopup.popupData;
			local itemID = data and data.optionData and data.optionData.itemID;
			if not itemID then return; end

			-- Normalize to single ID if a table
			if type(itemID) == "table" then
				itemID = itemID[1]; -- use the first ID for tooltip
			end

			local item = Item:CreateFromItemID(itemID);

			item:ContinueOnItemLoad(function()
				local itemLink = item:GetItemLink();
				GameTooltip:SetOwner(self, "ANCHOR_RIGHT");
				GameTooltip:SetHyperlink(itemLink);
				GameTooltip:Show();
			end);
		end);

		popup.AuraIcon:SetScript("OnEnter", function(self)
			local currentPopup = self:GetParent();
			local data = currentPopup and currentPopup.popupData;
			if not SC.Database:GetGlobalSetting("ShowAuraIcon") then return; end
			local auraID = data and data.optionData and data.optionData.auraID;
			if not auraID then return; end

			local spell = Spell:CreateFromSpellID(auraID);
			spell:ContinueOnSpellLoad(function()
				GameTooltip:SetOwner(self, "ANCHOR_RIGHT");
				GameTooltip:SetHyperlink("spell:" .. spell:GetSpellID());
				GameTooltip:Show();
			end);
		end);

		popup.ItemIcon:SetScript("OnLeave", function()
			GameTooltip:Hide();
		end);

		popup.AuraIcon:SetScript("OnLeave", function()
			GameTooltip:Hide();
		end);

		if templateType == "SippyCup_RefreshPopupTemplate" then
			popup.RefreshButton:HookScript("OnEnter", function(self)
				local isFlying = IsFlying();
				local tooltipText;
				local currentPopup = self:GetParent();
				local popupData = currentPopup and currentPopup.popupData;
				local optionData = popupData.optionData;

				if isFlying then
					popupData.isFlying = true;
					self:Disable();
				end

				if optionData.requiresGroup then
					if popupData.isNotinGroupButRequired and UnitInParty("player") and GetNumSubgroupMembers() > 0 then
						popupData.isNotinGroupButRequired = false;
						self:Enable();
					elseif not UnitInParty("player") or GetNumSubgroupMembers() == 0 then
						popupData.isNotinGroupButRequired = true;
						self:Disable();
					end
				end

				if not self:IsEnabled() then
					if isFlying then
						tooltipText = "|cnWARNING_FONT_COLOR:" .. L.POPUP_IN_FLIGHT_TEXT .. "|r";
					elseif popupData.isNotinGroupButRequired then
						tooltipText = "|cnWARNING_FONT_COLOR:" .. L.POPUP_NOT_IN_PARTY_TEXT .. "|r";
					elseif popupData and popupData.optionData and popupData.optionData.delayedAura then
						tooltipText = "|cnWARNING_FONT_COLOR:" .. L.POPUP_FOOD_BUFF_TEXT .. "|r";
					else
						tooltipText = "|cnWARNING_FONT_COLOR:" .. L.POPUP_ON_COOLDOWN_TEXT .. "|r";
					end
				else
					if optionData.type == SC.Options.Type.CONSUMABLE then
						local profileOptionData = popupData.profileOptionData;

						local itemCount = 0;
						if type(optionData.itemID) == "table" then
							for _, id in ipairs(optionData.itemID) do
								itemCount = itemCount + C_Item.GetItemCount(id);
							end
						else
							itemCount = C_Item.GetItemCount(optionData.itemID);
						end
						local maxCount = itemCount + profileOptionData.currentStacks;

						if itemCount == 0 then
							tooltipText = "|cnWARNING_FONT_COLOR:" .. L.POPUP_NOT_IN_INVENTORY_TEXT .. "|r";
						elseif maxCount < profileOptionData.desiredStacks then
							tooltipText = "|cnWARNING_FONT_COLOR:" .. L.POPUP_NOT_ENOUGH_IN_INVENTORY_TEXT:format(profileOptionData.desiredStacks - maxCount);
						end
					end
				end
				if tooltipText then
					GameTooltip:SetOwner(self, "ANCHOR_BOTTOM", 0, -5);
					GameTooltip:SetText(tooltipText, nil, nil, nil, nil, true);
					GameTooltip:Show();
				end
			end);

			popup.RefreshButton:HookScript("OnLeave", function(self)
				local currentPopup = self:GetParent();
				local popupData = currentPopup and currentPopup.popupData;

				-- We re-enable the button always and account for potential isFlying left-overs during landing.
				if IsFlying() or (not IsFlying() and popupData.isFlying) then
					popupData.isFlying = false;
					self:Enable();
				end

				local optionData = popupData.optionData;
				if optionData.requiresGroup and popupData.isNotinGroupButRequired and UnitInParty("player") and GetNumSubgroupMembers() > 0 then
					self:Enable();
				end
				GameTooltip:Hide();
			end);

			popup.RefreshButton:HookScript("OnClick", function(self)
				-- Prevent spam; resets when next charge is ready.
				local currentPopup = self:GetParent();
				local popupData = currentPopup and currentPopup.popupData;
				local optionData = popupData.optionData;

				-- Sum counts if multiple item IDs
				local itemCount = 0;
				if type(optionData.itemID) == "table" then
					for _, id in ipairs(optionData.itemID) do
						itemCount = itemCount + C_Item.GetItemCount(id);
					end
				else
					itemCount = C_Item.GetItemCount(optionData.itemID);
				end

				-- If no more charges, don't disable as next charge doesn't exist to re-enable.
				if itemCount > 0 then
					self:Disable();
				else
					self:Enable();
				end
			end);

			popup.IgnoreButton:HookScript("OnEnter", function()
				GameTooltip:SetOwner(popup.IgnoreButton, "ANCHOR_BOTTOM", 0, -5);
				GameTooltip:SetText(IGNORE, 1, 1, 1);
				GameTooltip:AddLine(L.POPUP_IGNORE_TT, nil, nil, nil, true);
				GameTooltip:Show();
			end);

			popup.IgnoreButton:HookScript("OnLeave", function()
				GameTooltip:Hide();
			end);

			popup.IgnoreButton:SetScript("OnClick", function()
				if sessionData and popup.popupData and popup.popupData.optionData then
					sessionData[popup.popupData.optionData.auraID] = true;
					if SC.SettingsFrame then
						SC.SettingsFrame:RefreshWidgets();
					end
					if SC.NewSettings then
						SC.NewSettings.RefreshWidgetByKey("ResetIgnoredPopups");
					end
				end
				popup:Hide();
			end);
		elseif templateType == "SippyCup_MissingPopupTemplate" then
			popup.OkayButton:SetScript("OnClick", function()
				popup:Hide();
			end);
		end

		popup.CloseButton:SetScript("OnClick", function()
			popup:Hide();
		end);

		popup.isScriptSetup = true;
	end

	popupPool[#popupPool + 1] = popup;
	return popup;
end

---CreateReloadPopup shows a confirmation popup asking the user to reload the UI.
---Optional callbacks allow callers to handle accept and cancel actions.
---@param onAccept fun()? Called when the Accept button is clicked.
---@param onCancel fun()? Called when the Cancel button is clicked.
---@return nil
function Popups.CreateReloadPopup(onAccept, onCancel)
	if Popups.ReloadPopup then
		Popups.ReloadPopup:Show();
		return;
	end

	local popup = CreateFrame("Frame", nil, UIParent, "SippyCup_ConfirmPopupTemplate");
	Popups.ReloadPopup = popup;

	popup.Title:SetText(SC.Globals.addon_title);
	popup.Text:SetText(L.POPUP_RELOAD_WARNING);

	popup.AcceptButton:SetText(ACCEPT);
	popup.CancelButton:SetText(CANCEL);

	popup.AcceptButton:SetScript("OnClick", function()
		popup:Hide();
		if onAccept then
			onAccept();
		end
	end);

	popup.CancelButton:SetScript("OnClick", function()
		popup:Hide();
		if onCancel then
			onCancel();
		end
	end);

	popup:ClearAllPoints();
	popup:SetPoint("CENTER", UIParent, "CENTER");
	popup:Show();
end

---GetPopup returns an available popup frame of the specified template type.
---It reuses inactive popups from the pool or creates a new one if under the max limit.
---@param templateType string? The optional popup template type, defaults to "SippyCup_RefreshPopupTemplate".
---@return Frame? popup The popup frame or nil if the max popup count is reached.
local function GetPopup(templateType)
	templateType = templateType or "SippyCup_RefreshPopupTemplate";

	for _, popup in ipairs(popupPool) do
		if not popup:IsShown() and popup.templateType == templateType then
			return popup;
		end
	end

	if #popupPool < MAX_POPUPS then
		return CreatePopup(templateType);
	end

	return nil;
end

---UpdatePopupVisuals updates the popup frame visuals based on the given data.
---@param popup Frame The popup frame to update.
---@param data ReminderPopupData Table containing all necessary information about the option and profile.
---@return nil
local function UpdatePopupVisuals(popup, data)
	local optionData = data.optionData;
	local profileOptionData = data.profileOptionData;
	local auraID = data and data.optionData and data.optionData.auraID;

	-- Determine which itemID to use for tooltip/icon/cooldown
	local itemID;
	if type(optionData.itemID) == "table" then
		itemID = nil;
		for _, id in ipairs(optionData.itemID) do
			if C_Item.GetItemCount(id) > 0 then
				itemID = id;
				break;
			end
		end
		-- fallback to first ID if none have count > 0
		if not itemID then
			itemID = optionData.itemID[1];
		end
	else
		itemID = optionData.itemID;
	end

	local itemName, itemLink = C_Item.GetItemInfo(itemID);
	itemName = itemName or optionData.name;

	local item = Item:CreateFromItemID(itemID);

	item:ContinueOnItemLoad(function()
		local icon = item:GetItemIcon();
		if SC.Database:GetGlobalSetting("ShowAuraIcon") then
			local spell = Spell:CreateFromSpellID(auraID);
			popup.AuraIcon:SetTexture(spell:GetSpellTexture());
			popup.AuraIcon:Show();
		else
			popup.AuraIcon:Hide();
		end
		-- If for some reason itemName or itemLink is still not valid by now, pull it again.
		if not itemName or not itemLink then
			itemName = item:GetItemName();
			itemLink = item:GetItemLink();
			-- Save it for good measure
			optionData.name = itemName;
		end

		popup.Title:SetText(SC.Globals.addon_title);
		if #itemName > 30 then
			itemName = string.sub(itemName, 1, 27) .. "...";
		end
		popup.Name:SetText("|cnGREEN_FONT_COLOR:" .. itemName .. "|r");
		popup.ItemIcon:SetTexture(icon);

		if popup.templateType == "SippyCup_RefreshPopupTemplate" then
			local text = L.POPUP_LOW_STACK_COUNT_TEXT;
			if data.reason == Popups.Reason.PRE_EXPIRATION then
				text = L.POPUP_EXPIRING_SOON_TEXT;
			elseif not optionData.stacks then
				text = L.POPUP_NOT_ACTIVE_TEXT;
			end

			popup.Text:SetText((text or ""));
			popup.Counter:SetText(profileOptionData.currentStacks .. " / " .. profileOptionData.desiredStacks);

			popup.RefreshButton:SetText(REFRESH);
			popup.RefreshButton:SetAttribute("type", "item");
			popup.RefreshButton:SetAttribute("item", itemLink or itemID); -- should be item name/link
			popup.RefreshButton:SetAttribute("useOnKeyDown", false); -- Only use on key up
			popup.RefreshButton:RegisterForClicks("AnyUp"); -- Only register for "AnyUp" clicks

			popup.IgnoreButton:SetText(IGNORE);

			-- Handle cooldown for RefreshButton
			local startTimeSeconds, durationSeconds = C_Container.GetItemCooldown(itemID);
			local remaining = 0;
			if durationSeconds and durationSeconds > 0 then
				remaining = (startTimeSeconds + durationSeconds) - GetTime();
			end

			if remaining > 0 then
				popup.cooldownActive = true;
				popup.RefreshButton:Disable();
				popup.RefreshButton:EnableMouse(true); -- Keep mouse enabled for tooltip
				GameTooltip:Hide(); -- Hide any active tooltip immediately
				C_Timer.After(remaining, function()
					if popup.RefreshButton and popup.RefreshButton:IsShown() then
						GameTooltip:Hide();
						popup.cooldownActive = false;
						popup.RefreshButton:Enable();
					end
				end);
			else
				popup.cooldownActive = false;
				popup.RefreshButton:Enable();
			end
		elseif popup.templateType == "SippyCup_MissingPopupTemplate" then
			-- Sum item counts if multiple IDs
			local itemCount = 0;
			if type(optionData.itemID) == "table" then
				for _, id in ipairs(optionData.itemID) do
					itemCount = itemCount + C_Item.GetItemCount(id);
				end
			else
				itemCount = C_Item.GetItemCount(optionData.itemID);
			end

			local text = L.POPUP_INSUFFICIENT_NEXT_REFRESH_TEXT:format(itemCount, profileOptionData.desiredStacks);
			popup.Text:SetText(text or "");
			popup.OkayButton:SetText(OKAY);

			if ElvUI and ElvUI[1] and popup.SetBackdropBorderColor then
				popup:SetBackdropBorderColor(1, 0, 0);
			end
		end
	end);
end

---@class ReminderPopupData
---@field active boolean Whether the option is considered active (false = inactive, true = active).
---@field optionData table Contains the option's data (e.g. itemID, loc, profile, etc.).
---@field itemCount number Number of matching items in the player's inventory when the popup is created.
---@field profileOptionData table Profile-related data for the option (e.g. enabled state, currentInstanceID, etc.).
---@field reason number Why the popup was triggered. (0 - add/update, 1 = removal, 2 = pre-expire, 3 = toggle)
---@field requiredStacks number Number of item stacks required for the reminder to be satisfied.

---HandleReminderPopup handles whether a popup with reminder and item interaction options should be displayed or not.
---@param data ReminderPopupData Table containing all necessary information about the option and profile.
---@param templateTypeID? number What kind of template to create (0 = reminder, 1 = missing); defaults to 0.
function Popups.HandleReminderPopup(data, templateTypeID)
	if not SC.Globals.States.addonReady then
		return;
	end

	-- Safety check in case of missing data, specifically loc-based data.
	if not data or not data.profileOptionData or not data.optionData or not data.optionData.loc then
		return;
	end

	data.isFlying = false;
	local loc = data.optionData.loc;
	templateTypeID = templateTypeID or 0;  -- default to 0 if nil
	local templateType = (templateTypeID == 1) and "SippyCup_MissingPopupTemplate" or "SippyCup_RefreshPopupTemplate";
	local popup = activePopupByLoc[loc];
	local popupInstance = popup and popup:IsShown();

	-- If missing popup is still shown, we remove that first before showing new ones.
	if popup and popup.templateType == "SippyCup_MissingPopupTemplate" then
		if popupInstance then
			popup:Hide();
		end

		Popups.HandleReminderPopup(data, 0);
		return;
	end

	if templateTypeID == 0 then
		-- Popup request for addition or toggle, but we already have enough (or too many) required stacks?
		if (data.reason == Popups.Reason.ADDITION or data.reason == Popups.Reason.TOGGLE) and data.requiredStacks <= 0 then
			-- If a popup is currently shown, we bail out.
			if popupInstance then
				popup:Hide();
			end

			-- If user wants a missing reminder, we'll do that now (unless it's a toy as that has no item counts).
			if data.itemCount < data.profileOptionData.desiredStacks and SC.Database:GetGlobalSetting("InsufficientReminder") and data.optionData.type ~= SC.Options.Type.TOY then
				Popups.HandleReminderPopup(data, 1);
			end
			return;
		end
	end

	if not popupInstance then
		popup = GetPopup(templateType);
		-- Nil when the queue is full (5 popups shown).
		if not popup then
			popupQueue[#popupQueue + 1] = data;
			return;
		end
	end

	-- Common data setup for both existing and new popups
	popup.popupData = data;

	-- Position the popup only if it's a new instance being added to the active list
	-- or if it was previously hidden and is now being re-shown.
	if not popupInstance then
		local index = #activePopups + 1;
		local offsetY, anchor = CalculatePopupOffset(index);
		popup:ClearAllPoints();
		popup:SetPoint(anchor, UIParent, anchor, 0, offsetY);
	end

	-- Update all visual elements and button states (common logic)
	UpdatePopupVisuals(popup, data);

	-- Show the popup and manage active lists
	if not popup:IsShown() then
		popup:Show();
	end

	local shouldPlayAlert = false;
	if not popupInstance then
		activePopups[#activePopups + 1] = popup; -- Add to active list only if it's a new instance
		activePopupByLoc[loc] = popup; -- Store in lookup for loc-based replacement
		shouldPlayAlert = true;
	elseif lastProfileAlert ~= SC.Database:GetProfileName() then
		-- If profile change happens, fire an alert as-is for popups (throttle will still hold them)
		shouldPlayAlert = true;
	elseif data.reason == Popups.Reason.REMOVAL then
		-- Removal popups should always fire an alert, because they might come after pre-expiration
		shouldPlayAlert = true;
	end

	if shouldPlayAlert then
		HandleAlerts();
	end
end

---Toggle handles what should happen after an option is enabled or disabled in regards to popup logic.
---@param itemName string? The toggled option's name.
---@param auraID number? The aura ID of the option.
---@param enabled boolean Whether the option tracking is enabled or disabled.
---@return nil
function Popups.Toggle(itemName, auraID, enabled)
	-- Bail out entirely when in instanced content (if chosen) & PvP Matches, we do not show popups.
	if SC.Globals.States.inSippyCupRestricted then
		return;
	end

	-- Grab the right option by name, and check if aura exists.
	local optionData;

	if itemName then
		optionData = SC.Options.ByName[itemName];
	elseif auraID then
		optionData = SC.Options.ByAuraID[auraID];
	end

	if not optionData then
		return;
	end

	local profileOptionData = SC.Database:GetOption(optionData.auraID);
	if not profileOptionData then
		return;
	end

	-- Update aura map incrementally for this option
	SC.Database:UpdateAuraMapForOption(profileOptionData, enabled);

	-- If the option is not enabled, kill all its associated popups and timers!
	if not enabled then
		RemoveDeferredActionsByLoc(optionData.loc);
		local existingPopup = Popups.activeByLoc[optionData.loc];

		if existingPopup and existingPopup:IsShown() then
			existingPopup:Hide();
		end

		if profileOptionData.untrackableByAura then
			SC.Items.CancelItemTimer(nil, optionData.auraID);
		else
			SC.Auras.CancelPreExpirationTimer(nil, optionData.auraID);
		end

		return;
	end

	-- For the enabled case: we need to check auraInfo and possibly cooldown. We'll define continuation logic.
	local auraInfo = C_UnitAuras.GetPlayerAuraBySpellID(optionData.auraID);
	local active = false;
	local startTime = 0;
	local trackBySpell, trackByItem = SC.Options.ResolveTrackingMethod(optionData);

	-- If item can only be tracked by the item cooldown (worst)
	if trackByItem then
		local itemIDs = type(optionData.itemID) == "table" and optionData.itemID or { optionData.itemID };
		for _, id in ipairs(itemIDs) do
			local startTimeSeconds = C_Item.GetItemCooldown(id);
			if startTimeSeconds and startTimeSeconds > 0 then
				startTime = startTimeSeconds;
				break;
			end
		end
	-- If item can be tracked through the spell cooldown (fine).
	elseif trackBySpell then
		local spellCooldownInfo = C_Spell.GetSpellCooldown(optionData.auraID);
		if canaccessvalue(spellCooldownInfo) then
			startTime = spellCooldownInfo and spellCooldownInfo.startTime;
		end
		if startTime and startTime > 0 then
			active = true;
		end
	end

	local preExpireFired;
	if profileOptionData.untrackableByAura then
		preExpireFired = SC.Items.CheckNoAuraSingleOption(profileOptionData, optionData.auraID, nil, startTime);
	else
		preExpireFired = SC.Auras.CheckPreExpirationForSingleOption(profileOptionData);
	end

	-- Only queue popup if no pre-expiration has already fired
	if not preExpireFired then
		local data = {
			active = auraInfo and true or active,
			auraID = optionData.auraID,
			auraInfo = auraInfo,
			optionData = optionData,
			profileOptionData = profileOptionData,
			reason = Popups.Reason.TOGGLE,
		};

		-- auraInfo may be truthy/table; active is boolean from cooldown check
		Popups.QueuePopupAction(data, "Toggle");
	end
end

local DEBOUNCE_DELAY = 0.05;
local pendingCalls = {};

---@class PopupActionData
---@field active boolean Whether the option is considered active (false = inactive, true = active).
---@field auraID number The aura ID.
---@field auraInfo table? Aura information for the popup action.
---@field optionData table? option item data.
---@field profileOptionData table? Profile-specific option item data.
---@field reason number Reason for triggering the popup action. (0 - add/update, 1 = removal, 2 = pre-expire, 3 = toggle)

---QueuePopupAction queues up popup action calls, adding a debounce to avoid repeated calls (UNIT_AURA & COMBAT_LOG_EVENT_UNFILTERED).
---@param data PopupActionData Data bundle containing aura and option context for the popup action.
---@param caller string What function called the popup action.
---@return nil
function Popups.QueuePopupAction(data, caller)
	SC.Utils.Log("DEBUG", "QueuePopupAction -", caller);
	local PopupReminderBehavior = SC.Database:GetGlobalSetting("PopupReminderBehavior");
	if PopupReminderBehavior == SC.Popups.PopupReminderBehavior.Disabled then
		return;
	end

	-- Bail out entirely when in instanced content (if chosen) & PvP Matches, we do not show popups.
	if SC.Globals.States.inSippyCupRestricted then
		return;
	end

	-- If MSP status checks are on and the character is currently OOC, we skip everything.
	if SC.MSP.IsEnabled() and PopupReminderBehavior == Popups.PopupReminderBehavior.IC then
		local _, _, isIC = SC.MSP.CheckRPStatus();
		if not isIC then
			return;
		end
	end

	-- Use a composite key of auraID and reason so different reasons don't collide
	local key = tostring(data.auraID) .. "-" .. tostring(data.reason);
	local args = { data, caller };

	if pendingCalls[key] then
		-- Update the existing entry with the latest arguments for this auraID+reason
		pendingCalls[key].args = args;
		return;
	end

	-- first call for this auraID+reason: store args and schedule
	pendingCalls[key] = { args = args };
	C_Timer.After(DEBOUNCE_DELAY, function()
		local entry = pendingCalls[key];
		pendingCalls[key] = nil;

		if not entry or not entry.args then
			return;
		end

		local d, c = unpack(entry.args);
		Popups.HandlePopupAction(d, c);
	end);
end

---HandlePopupAction executes the popup action for an option aura.
---@param data PopupActionData Data bundle containing aura and option context for the popup action.
---@param caller string What function called the popup action.
---@return nil
function Popups.HandlePopupAction(data, caller)
	SC.Utils.Log("DEBUG", "HandlePopupAction -", caller);

	local optionData = data.optionData or SC.Options.ByAuraID[data.auraID];
	local isFallback = data.profileOptionData == nil;
	local profileOptionData = data.profileOptionData or SC.Database:GetOption(data.auraID);

	if not optionData or not profileOptionData or Popups.IsIgnored(optionData.auraID) then
		return;
	end

	-- If user has disabled an option before it's shown (due to deferring or something else), remove it.
	if not profileOptionData.enable then
		RemoveDeferredActionsByLoc(optionData.loc);
		local existingPopup = Popups.activeByLoc[optionData.loc];

		if existingPopup and existingPopup:IsShown() then
			existingPopup:Hide();
		end

		if profileOptionData.untrackableByAura then
			SC.Items.CancelItemTimer(nil, optionData.auraID);
		else
			SC.Auras.CancelPreExpirationTimer(nil, optionData.auraID);
		end

		return;
	end

	local optionType = optionData.type;
	local isToy = optionType == SC.Options.Type.TOY;
	local isConsumable = optionType == SC.Options.Type.CONSUMABLE;

	SC.Utils.Log("DEBUG", "name:", optionData.name);
	-- Check for a dirty bag state, if so then defer until it is no longer.
	if isConsumable and data.needsBagCheck then
		if SC.Bags.bagGeneration < data.auraGeneration then
			SC.Utils.Log("DEBUG", "Reached HandlePopupAction, but bag state is dirty");

			deferredActions[#deferredActions + 1] = {
				data = data,
				caller = caller,
				blockedBy = {
					[Popups.BlockReason.BAG] = true,
				},
			};
			return;
		end
		SC.Utils.Log("DEBUG", "Reached HandlePopupAction, bag state is fine so continue.");
	end

	local itemIDs = type(optionData.itemID) == "table" and optionData.itemID or { optionData.itemID };
	local usableItemID;
	local itemCount = 0;
	local now = GetTime();

	-- Track which itemIDs are depleted
	local depleted = {};

	for _, id in ipairs(itemIDs) do
		local count = isToy and (PlayerHasToy(id) and 1 or 0) or C_Item.GetItemCount(id);
		if count > 0 then
			usableItemID = usableItemID or id; -- pick the first usable
			itemCount = itemCount + count; -- sum counts across all items
		else
			depleted[id] = true;
		end
	end

	-- Only update the *current usable item*
	if usableItemID then
		profileOptionData.currentItemID = usableItemID;
	else
		-- No usable item available, popup can report zero count
		profileOptionData.currentItemID = itemIDs[#itemIDs];
		SC.Utils.Log("DEBUG", "No usable item, reporting last itemID:", profileOptionData.currentItemID);
	end

	-- Always update last known count
	profileOptionData.lastItemCount = itemCount;

	-- Unnecessary for now, keep it here in case it might become so.
	-- local currentItemID = profileOptionData.currentItemID or optionData.itemID;
	-- local lastCount = profileOptionData.lastItemCount or itemCount;

	local reason = data.reason;
	local active = data.active;

	local auraID = data.auraID;
	local auraInfo = data.auraInfo;
	local currentInstanceID = profileOptionData.currentInstanceID;

	-- We defer popups in three situations:
	-- > Bag data is desynch'd from UNIT_AURA. (Already done).
	-- > We're in combat (or aura data is otherwise secret, e.g. Challenge Mode).
	-- > We're in a loading screen.
	-- This should be handled before any other logic, as there's no point to calculate deferred logic.
	if InCombatLockdown() or (C_Secrets and C_Secrets.ShouldAurasBeSecret()) then
		deferredActions[#deferredActions + 1] = {
			data = data,
			caller = caller,
			blockedBy = {
				[Popups.BlockReason.COMBAT] = true,
			},
		};
		return;
	elseif SC.Globals.States.loadingScreen then
		deferredActions[#deferredActions + 1] = {
			data = data,
			caller = caller,
			blockedBy = {
				[Popups.BlockReason.LOADING] = true,
			},
		};
		return;
	end

	-- At this point, we're certain that we're safe to execute further!

	-- Recover auraInfo if possible (perhaps triggered through combat or other means)
	local auraInfoAccessible = auraInfo and canaccessvalue(auraInfo);

	if auraInfo == nil or not auraInfoAccessible then
		if currentInstanceID then
			auraInfo = C_UnitAuras.GetAuraDataByAuraInstanceID("player", currentInstanceID);

			if not auraInfo then
				SC.Database.instanceToProfile[currentInstanceID] = nil;
				profileOptionData.currentInstanceID = nil;
			end
		else
			auraInfo = C_UnitAuras.GetPlayerAuraBySpellID(auraID);

			if auraInfo then
				local auraInstanceID = auraInfo.auraInstanceID;
				SC.Database.instanceToProfile[auraInstanceID] = profileOptionData;
				profileOptionData.currentInstanceID = auraInstanceID;
			end
		end
	end

	if auraInfo then
		-- Do not change reason if pre-expiration
		if reason ~= Popups.Reason.PRE_EXPIRATION then
			reason = Popups.Reason.TOGGLE;
		end
		active = true;
	end

	local trackBySpell, trackByItem = SC.Options.ResolveTrackingMethod(optionData);

	-- Extra check because toys have longer cooldowns than option tend to, so don't fire if cd is still up.
	if isToy and reason == Popups.Reason.REMOVAL then
		local cooldownActive = false;
		if trackByItem then
			for _, id in ipairs(itemIDs) do
				local startTimeSeconds, durationSeconds = C_Container.GetItemCooldown(id);
				if startTimeSeconds and durationSeconds and durationSeconds > 0 and (startTimeSeconds + durationSeconds - now > 0) then
					cooldownActive = true;
					break;
				end
			end
		elseif trackBySpell then
			local spellCooldownInfo = C_Spell.GetSpellCooldown(optionData.auraID);
			local startTime;
			if canaccessvalue(spellCooldownInfo) then
				startTime = spellCooldownInfo and spellCooldownInfo.startTime;
			end
			if startTime and startTime > 0 then
				cooldownActive = true;
			end
		end
		if cooldownActive then
			return;
		end
	end

	SC.Utils.Log("DEBUG", { caller = caller, auraID = optionData.auraID, itemID = optionData.itemID, name = optionData.name });

	-- Remove depleted items from optionData.itemID, but always keep at least the last one
	local newItemIDs = {};
	local lastIndex = #itemIDs;
	for i, id in ipairs(itemIDs) do
		if not depleted[id] or i == lastIndex then
			newItemIDs[#newItemIDs + 1] = id;
		end
	end
	optionData.itemID = newItemIDs;

	local auraInstanceID = auraInfo and auraInfo.auraInstanceID;
	-- First, let's grab the latest currentInstanceID (or have it be nil if none which is fine).
	profileOptionData.currentInstanceID = auraInstanceID;

	if isConsumable then
		profileOptionData.currentStacks = SC.Auras.CalculateCurrentStacks(auraInfo, auraID, reason, active);
	elseif isToy then
		if auraInfo then
			profileOptionData.currentStacks = SC.Auras.CalculateCurrentStacks(auraInfo, auraID, reason, active);
		else
			profileOptionData.currentStacks = active and 1 or 0;
		end
	end

	local requiredStacks = profileOptionData.desiredStacks - profileOptionData.currentStacks;

	if isFallback then
		-- Temporary GetOption copy; commit to both lookup tables and charDB.
		SC.Database:CommitFullState(auraID, profileOptionData);
	else
		SC.Database:CommitCharState(auraID, profileOptionData);
	end

	Popups.HandleReminderPopup({
		active = active,
		auraID = auraID,
		auraInfo = auraInfo,
		optionData = optionData,
		profileOptionData = profileOptionData,
		reason = reason,
		requiredStacks = requiredStacks,
		itemCount = itemCount,
	});
end

---HideAllRefreshPopups cleans up all visible and queued popups.
---@param reason number? Optional reason for hiding popups. (0 - add/update, 1 = removal, 2 = pre-expire, 3 = toggle)
---@return nil
function Popups.HideAllRefreshPopups(reason)
	if not reason then
		-- Clear the popup queue entirely
		wipe(popupQueue);
	else
		for i = #popupQueue, 1, -1 do
			local popup = popupQueue[i];

			if popup.popupData.reason == reason then
				table.remove(popupQueue, i);
			end
		end
	end

	-- Hide and remove all active popups
	for i = #activePopups, 1, -1 do
		local popup = activePopups[i];

		if not reason or popup.popupData.reason == reason then
			popup:Hide(); -- Cleans up activePopupByLoc and other stuff.
		end
	end
end

---@alias SippyCupBlockReason
---|"bag"
---|"combat"
---|"loading"

---DeferAllRefreshPopups defers all active and queued popups to be processed later.
---Typically called when popups cannot be shown due to bags, combat, or loading screen.
---@param reasonKey SippyCupBlockReason The gate reason being deferred.
---@return nil
function Popups.DeferAllRefreshPopups(reasonKey)
	if not reasonKey then
		return;
	end

	local blockedBy = {};
	blockedBy[reasonKey] = true;

	local function MakeDeferredData(popup)
		local d = popup.popupData;
		return {
			active = d.active,
			auraID = d.optionData.auraID,
			auraInfo = nil, -- Cannot query at this point (e.g. combat lockdown)
			optionData = d.optionData,
			profileOptionData = d.profileOptionData,
			reason = d.reason,
		};
	end

	-- Defer queued popups
	for i = #popupQueue, 1, -1 do
		local popup = popupQueue[i];
		deferredActions[#deferredActions + 1] = {
			data = MakeDeferredData(popup),
			caller = "DeferAllRefreshPopups - popupQueue",
			blockedBy = blockedBy,
		};
		table.remove(popupQueue, i);
	end

	-- Defer and hide active popups
	for i = #activePopups, 1, -1 do
		local popup = activePopups[i];
		-- Preserves order of active popups
		table.insert(deferredActions, 1, {
			data = MakeDeferredData(popup),
			caller = "DeferAllRefreshPopups - activePopups",
			blockedBy = blockedBy,
		});
		popup:Hide(); -- Also removes from activePopups and activePopupByLoc
	end
end

---ForEachActivePopup iterates over all currently shown popups and calls a handler function.
---@param handler fun(popup: Frame) Callback to execute on each active popup.
---@return nil
function Popups.ForEachActivePopup(handler)
	if not handler then return; end

	for _, popup in ipairs(activePopups) do
		if popup and popup:IsShown() then
			handler(popup);
		end
	end
end

---HandleDeferredActions resolves and processes deferred popup actions for a specific gate.
---Removes the given reasonKey blocker from deferred entries and executes those
---that are no longer blocked and whose bag generation requirement is satisfied.
---@param reasonKey SippyCupBlockReason The gate reason being cleared.
---@return nil
function Popups.HandleDeferredActions(reasonKey)
	if not deferredActions or #deferredActions == 0 then
		return;
	end

	local i = 1;
	while i <= #deferredActions do
		local action = deferredActions[i];

		-- Remove the specified blocker from this action
		if action.blockedBy and action.blockedBy[reasonKey] then
			action.blockedBy[reasonKey] = nil;
		end

		-- Check if any blockers remain
		local stillBlocked = action.blockedBy and next(action.blockedBy) ~= nil;

		if not stillBlocked then
			-- Final bag ordering safety check
			local gen = action.data.auraGeneration or 0;

			if SC.Bags.bagGeneration >= gen then
				Popups.QueuePopupAction(
					action.data,
					action.caller
				);
				tremove(deferredActions, i);
			else
				i = i + 1;
			end
		else
			i = i + 1;
		end
	end
end

SC.Popups = Popups;
