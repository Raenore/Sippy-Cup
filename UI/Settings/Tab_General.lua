-- Copyright The Sippy Cup Authors
-- SPDX-License-Identifier: GPL-3.0-or-later

local L = SC.Localization;

---@class SippyCupNewSettings
local NewSettings = SC.NewSettings;

local GeneralTab;

local GeneralTabInfo = NewSettings.CreateTabInfo("General", L.OPTIONS_GENERAL_HEADER);


local WelcomeMessage = {
	type = "checkbox",
	label = L.OPTIONS_GENERAL_WELCOME_NAME,
	tooltip = L.OPTIONS_GENERAL_WELCOME_DESC,
	get = function()
		return SC.Database:GetGlobalSetting("WelcomeMessage");
	end,
	set = function(val)
		SC.Database:SetGlobalSetting("WelcomeMessage", val);
	end,
};

local NewFeatureNotification = {
	type = "checkbox",
	label = L.OPTIONS_GENERAL_NEW_FEATURE_NOTIFICATION_NAME,
	tooltip = L.OPTIONS_GENERAL_NEW_FEATURE_NOTIFICATION_DESC,
	buildAdded = "0.8.1|120107",
	get = function()
		return SC.Database:GetGlobalSetting("NewFeatureNotification");
	end,
	set = function(val)
		SC.Database:SetGlobalSetting("NewFeatureNotification", val);
		SC.UITemplates.SetAllPipsShown(val);
	end,
};

local InsufficientReminder = {
	type = "checkbox",
	label = L.OPTIONS_GENERAL_POPUPS_INSUFFICIENT_REMINDER_ENABLE,
	tooltip = L.OPTIONS_GENERAL_POPUPS_INSUFFICIENT_REMINDER_ENABLE_DESC,
	get = function()
		return SC.Database:GetGlobalSetting("InsufficientReminder");
	end,
	set = function(val)
		SC.Database:SetGlobalSetting("InsufficientReminder", val);
	end,
};

local UseToyCooldown = {
	type = "checkbox",
	label = L.OPTIONS_GENERAL_POPUPS_TRACK_TOY_ITEM_CD_ENABLE,
	tooltip = L.OPTIONS_GENERAL_POPUPS_TRACK_TOY_ITEM_CD_ENABLE_DESC,
	buildAdded = "0.6.0|120000",
	get = function()
		return SC.Database:GetGlobalSetting("UseToyCooldown");
	end,
	set = function(val)
		SC.Database:SetGlobalSetting("UseToyCooldown", val);
	end,
};

local DisableInCombatInstances = {
	type = "checkbox",
	label = L.OPTIONS_GENERAL_REMINDER_DISABLE_COMBAT_INSTANCE,
	tooltip = L.OPTIONS_GENERAL_REMINDER_DISABLE_COMBAT_INSTANCE_DESC,
	buildAdded = "0.8.1|120007",
	get = function()
		return SC.Database:GetGlobalSetting("DisableInCombatInstances");
	end,
	set = function(val)
		SC.Database:SetGlobalSetting("DisableInCombatInstances", val);
		if SC.Utils.EvaluateSippyCupRestricted() then
			SC.Popups.HideAllRefreshPopups();
		else
			SC.Options.RefreshStackSizes();
		end
	end,
};

local ShowAuraIcon = {
	type = "checkbox",
	label = L.OPTIONS_GENERAL_POPUPS_SHOW_AURA_ICON,
	tooltip = L.OPTIONS_GENERAL_POPUPS_SHOW_AURA_ICON_DESC,
	buildAdded = "0.8.1|120007",
	get = function()
		return SC.Database:GetGlobalSetting("ShowAuraIcon");
	end,
	set = function(val)
		SC.Database:SetGlobalSetting("ShowAuraIcon", val);
		SC.Options.RefreshStackSizes();
	end,
};

local FlashTaskbar = {
	type = "checkbox",
	label = L.OPTIONS_GENERAL_POPUPS_FLASHTASKBAR_ENABLE,
	tooltip = L.OPTIONS_GENERAL_POPUPS_FLASHTASKBAR_ENABLE_DESC,
	get = function()
		return SC.Database:GetGlobalSetting("FlashTaskbar");
	end,
	set = function(val)
		SC.Database:SetGlobalSetting("FlashTaskbar", val);
	end,
};

local MinimapOptions = {
	type = "dropdown",
	label = L.OPTIONS_GENERAL_MINIMAP_NAME,
	tooltip = L.OPTIONS_GENERAL_MINIMAP_DESC,
	overrideText = L.OPTIONS_GENERAL_MINIMAP_NAME,
	style = "checkbox",
	buildAdded = "0.8.1|120007",
	values = {
		["MINIMAPBUTTON"] = {
			L.OPTIONS_GENERAL_MINIMAPBUTTON_NAME,
			L.OPTIONS_GENERAL_MINIMAPBUTTON_DESC,
			function()
				return not SC.Database:GetGlobalSetting("MinimapButton").Hide;
			end,
			function(val)
				-- Update with inversion: save 'Hide' as NOT val
				local minimapSettings = SC.Database:GetGlobalSetting("MinimapButton");
				minimapSettings.Hide = not val;
				SC.Database:SetGlobalSetting("MinimapButton", minimapSettings);
				SC.Minimap:UpdateMinimapButtons();
			end,
		},
		["ADDONCOMPARTMENT"] = {
			L.OPTIONS_GENERAL_ADDONCOMPARTMENT_NAME,
			L.OPTIONS_GENERAL_ADDONCOMPARTMENT_DESC,
			function()
				return SC.Database:GetGlobalSetting("MinimapButton").ShowAddonCompartmentButton;
			end,
			function(val)
				local minimapSettings = SC.Database:GetGlobalSetting("MinimapButton");
				minimapSettings.ShowAddonCompartmentButton = val;
				SC.Database:SetGlobalSetting("MinimapButton", minimapSettings);
				SC.Minimap:UpdateMinimapButtons();
			end,
			disabled = function() return SC.Database:GetGlobalSetting("MinimapButton").Hide end,
		},
	},
	sorting = {
		"MINIMAPBUTTON",
		"ADDONCOMPARTMENT",
	},
	get = function() end,
	set = function() end,
};

local ReminderBehavior = {
	type = "dropdown",
	label = L.OPTIONS_GENERAL_REMINDER_BEHAVIOR,
	tooltip = L.OPTIONS_GENERAL_REMINDER_BEHAVIOR_DESC,
	buildAdded = "0.8.1|120007",
	values = {
		[SC.Popups.PopupReminderBehavior.Disabled] = { L.OPTIONS_GENERAL_REMINDER_BEHAVIOR_DISABLED, L.OPTIONS_GENERAL_REMINDER_BEHAVIOR_DISABLED_DESC },
		[SC.Popups.PopupReminderBehavior.IC] = { L.OPTIONS_GENERAL_REMINDER_BEHAVIOR_IC, L.OPTIONS_GENERAL_REMINDER_BEHAVIOR_IC_DESC, disabled = function() return not SC.MSP.IsEnabled(); end },
		[SC.Popups.PopupReminderBehavior.Smart] = { L.OPTIONS_GENERAL_REMINDER_BEHAVIOR_SMART, L.OPTIONS_GENERAL_REMINDER_BEHAVIOR_SMART_DESC },
		[SC.Popups.PopupReminderBehavior.Always] = { L.OPTIONS_GENERAL_REMINDER_BEHAVIOR_ALWAYS, L.OPTIONS_GENERAL_REMINDER_BEHAVIOR_ALWAYS_DESC },
	},
	sorting = {
		SC.Popups.PopupReminderBehavior.Disabled,
		SC.Popups.PopupReminderBehavior.IC,
		SC.Popups.PopupReminderBehavior.Smart,
		SC.Popups.PopupReminderBehavior.Always
	},
	get = function()
		return SC.Database:GetGlobalSetting("PopupReminderBehavior");
	end,
	set = function(val)
		SC.Database:SetGlobalSetting("PopupReminderBehavior", val);
		if val == 2 then
			SC.Popups.HideAllRefreshPopups();
			return;
		elseif val == 0 then
			SC.MSP.CheckRPStatus();
		end
		SC.Options.RefreshStackSizes();
	end,
};

local PopupPosition = {
	type = "dropdown",
	label = L.OPTIONS_GENERAL_POPUPS_POSITION_NAME,
	tooltip = L.OPTIONS_GENERAL_POPUPS_POSITION_DESC,
	values = {
		["TOP"] = L.OPTIONS_GENERAL_POPUPS_POSITION_TOP,
		["CENTER"] = L.OPTIONS_GENERAL_POPUPS_POSITION_CENTER,
		["BOTTOM"] = L.OPTIONS_GENERAL_POPUPS_POSITION_BOTTOM,
	},
	sorting = {
		"TOP",
		"CENTER",
		"BOTTOM",
	},
	get = function()
		return SC.Database:GetGlobalSetting("PopupPosition");
	end,
	set = function(val)
		SC.Database:SetGlobalSetting("PopupPosition", val);
	end,
};

local PreExpirationData = {
	type = "checkbox_slider",
	label = L.OPTIONS_GENERAL_POPUPS_PRE_EXPIRATION_CHECKS_ENABLE,
	tooltip = L.OPTIONS_GENERAL_POPUPS_PRE_EXPIRATION_CHECKS_ENABLE_DESC,
	get = function()
		return SC.Database:GetGlobalSetting("PreExpirationChecks");
	end,
	set = function(val)
		SC.Database:SetGlobalSetting("PreExpirationChecks", val);
		if val then
			SC.Options.RefreshStackSizes(
				false,
				true
			);
		else
			local reason = SC.Popups.Reason.PRE_EXPIRATION;
			SC.Auras.CancelAllPreExpirationTimers();
			SC.Items.CancelAllItemTimers(reason);
			SC.Popups.HideAllRefreshPopups(reason);
		end
	end,

	sliderData = {
		label = L.OPTIONS_GENERAL_POPUPS_PRE_EXPIRATION_LEAD_TIMER,
		tooltip = L.OPTIONS_GENERAL_POPUPS_PRE_EXPIRATION_LEAD_TIMER_TEXT,
		min = 1,
		max = 5,
		step = 1,
		valueFormatter = function(val)
			return string.format(MINUTES_ABBR, val);
		end,
		disabled = function()
			return not SC.Database:GetGlobalSetting("PreExpirationChecks");
		end,
		get = function()
			return SC.Database:GetGlobalSetting("PreExpirationLeadTimer");
		end,
		set = function(val)
			SC.Database:SetGlobalSetting("PreExpirationLeadTimer", val);
			local reason = SC.Popups.Reason.PRE_EXPIRATION;
			SC.Auras.CancelAllPreExpirationTimers();
			SC.Items.CancelAllItemTimers(reason);
			SC.Popups.HideAllRefreshPopups(reason);
			SC.Options.RefreshStackSizes(
				false,
				true
			);
		end,
	},
};


---@type table
local SharedMedia = LibStub("LibSharedMedia-3.0");

local defaultSounds = {
	{ key = "aggro_enter_warning_state", fid = 567401 },
	{ key = "belltollhorde", fid = 565853 },
	{ key = "belltolltribal", fid = 566027 },
	{ key = "belltollnightelf", fid = 566558 },
	{ key = "belltollalliance", fid = 566564 },
	{ key = "fx_darkmoonfaire_bell", fid = 1100031 },
	{ key = "fx_ship_bell_chime_01", fid = 1129273 },
	{ key = "fx_ship_bell_chime_02", fid = 1129274 },
	{ key = "fx_ship_bell_chime_03", fid = 1129275 },
	{ key = "raidwarning", fid = 567397 },
};

-- Register default sounds
for _, sound in ipairs(defaultSounds) do
	SharedMedia:Register("sound", sound.key, sound.fid);
end

-- Build soundList with keys = values for quick lookup/use
local soundList = {};
for _, soundName in ipairs(SharedMedia:List("sound")) do
	soundList[soundName] = soundName;
end

local AlertSound = {
	type = "checkbox_dropdown",
	label = L.OPTIONS_GENERAL_POPUPS_SOUND_ENABLE,
	tooltip = L.OPTIONS_GENERAL_POPUPS_SOUND_ENABLE_DESC,
	get = function()
		return SC.Database:GetGlobalSetting("AlertSound");
	end,
	set = function(val)
		SC.Database:SetGlobalSetting("AlertSound", val);
	end,

	dropdownData = {
		type = "dropdown",
		label = SOUND,
		tooltip = L.OPTIONS_GENERAL_POPUPS_ALERT_SOUND_DESC,
		values = soundList,
		showPlayButton = true,
		disabled = function()
			return not SC.Database:GetGlobalSetting("AlertSound");
		end,
		get = function()
			return SC.Database:GetGlobalSetting("AlertSoundID");
		end,
		set = function(val)
			local soundPath = SharedMedia:Fetch("sound", val);
			if soundPath then
				PlaySoundFile(soundPath, "Master");
				SC.Database:SetGlobalSetting("AlertSoundID", val);
			end
		end,
	};
};


local ResetIgnoredPopups = {
	type = "button",
	label = L.OPTIONS_GENERAL_POPUPS_IGNORES,
	tooltip = L.OPTIONS_GENERAL_POPUPS_IGNORES_TEXT,
	settingKey = "ResetIgnoredPopups",
	disabled = function()
		return SC.Popups.IsEmpty();
	end,
	func = function()
		SC.Popups.ResetIgnored();
	end,
};

function GeneralTabInfo.onInit(container)
	if GeneralTab then return; end

	GeneralTab = CreateFrame("ScrollFrame", "SippyCup_GeneralTab", container, "SippyCup_SettingsScrollFrameTemplate");
	GeneralTab:SetAllPoints(container);
	NewSettings.GeneralTab = GeneralTab;

	local ScrollBox = CreateFrame("Frame", nil, GeneralTab, "WowScrollBox");
	GeneralTab.ScrollBox = ScrollBox;
	ScrollBox:SetPoint("TOPLEFT", GeneralTab, "TOPLEFT", 0, 0);
	ScrollBox:SetPoint("BOTTOMRIGHT", GeneralTab, "BOTTOMRIGHT", 0, 0);
	ScrollBox.wheelPanScalar = 1;
	ScrollBox.canInterpolateScroll = true;

	local ScrollBar = CreateFrame("EventFrame", nil, GeneralTab, "MinimalScrollBar");
	GeneralTab.ScrollBar = ScrollBar;
	ScrollBar:SetPoint("TOPLEFT", ScrollBox, "TOPRIGHT", -24, -16);
	ScrollBar:SetPoint("BOTTOMLEFT", ScrollBox, "BOTTOMRIGHT", -24, 16);
	ScrollBar.canInterpolateScroll = true;

	local ScrollChild = CreateFrame("Frame", nil, ScrollBox);
	ScrollChild.scrollable = true; -- Essential for ScrollBox to recognize scrollable object

	local widgetLayout = {
		{type = "title", label = L.OPTIONS_GENERAL_HEADER},
		WelcomeMessage,
		NewFeatureNotification,
		MinimapOptions,

		{type = "title", label = L.OPTIONS_GENERAL_POPUPS_HEADER},
		PreExpirationData,
		InsufficientReminder,
		UseToyCooldown,
		ReminderBehavior,
		DisableInCombatInstances,
		ResetIgnoredPopups,

		{type = "title", label = L.OPTIONS_GENERAL_LAYOUT_HEADER},
		PopupPosition,
		ShowAuraIcon,
		{type = "title", label = L.OPTIONS_GENERAL_NOTIFICATIONS_HEADER},
		AlertSound,
		FlashTaskbar,
	}

	local topPadding = 24;
	local leftPadding = 24;
	local optionOffsetY = topPadding;
	local optionSpacing = 16;
	local widgetOffsetX = 192;
	local titleHeight = 14;
	local spacingAboveTitle = 24;
	local spacingBelowTitle = 24;
	local widgetHeight = 24;
	local widgetWidth = 216;
	local perLevelOffsetX = 24;
	local labelWidth = widgetOffsetX - 12;

	-- For newly added features, newPip is always created, but we use this to control its visibility
	local showNewPip = SC.Database:GetGlobalSetting("NewFeatureNotification");

	for index, data in ipairs(widgetLayout) do
		if data.type == "title" then
			if index ~= 1 then
				-- No extra spacing for the first element.
				optionOffsetY = optionOffsetY + spacingAboveTitle;
			end
			local title = ScrollChild:CreateFontString(nil, "OVERLAY", "SippyCup_Font_Large");
			title:SetTextColor(1, 0.82, 0);
			title:SetTextColor(0.88, 0.88, 0.88);
			title:SetText(data.label);
			title:SetPoint("TOPLEFT", ScrollChild, "TOPLEFT", leftPadding, -optionOffsetY);
			optionOffsetY = optionOffsetY + titleHeight + spacingBelowTitle;
		else
			local optionFrame = CreateFrame("Button", nil, ScrollChild, "SippyCup_OptionFrameTemplate");
			optionFrame:SetPoint("TOPLEFT", ScrollChild, "TOPLEFT", leftPadding + perLevelOffsetX, -optionOffsetY);
			optionOffsetY = optionOffsetY + widgetHeight + optionSpacing;
			optionFrame.Label:SetWidth(labelWidth);
			optionFrame.Label:SetText(data.label);
			if data.subOption then
				optionFrame.Label:SetPoint("LEFT", optionFrame, "LEFT", perLevelOffsetX, 0);
			end
			local b = 0.88;
			optionFrame.Label:SetTextColor(b, b, b);
			optionFrame.Label:SetTextColor(1, 0.82, 0);

			local widget = SC.UITemplates.CreateWidgetByType(data.type, optionFrame, data, widgetWidth);
			widget:SetPoint("LEFT", optionFrame, "LEFT", widgetOffsetX, 0);
			optionFrame.widget = widget;

			if data.settingKey then
				NewSettings.AssignWidgetToKey(widget, data.settingKey);
			end

			local isNewFeature = data.buildAdded and SC.Utils.CheckNewlyAdded(data.buildAdded);
			if isNewFeature then
				local newPip = SC.UITemplates.CreateNewPip(optionFrame);
				optionFrame.newPip = newPip;
				newPip:SetPoint("RIGHT", optionFrame.Label, "LEFT", -2, -0.5);
				newPip:SetShown(showNewPip);
			end
		end
	end

	-- Increase scroll range
	local rangeDummy = CreateFrame("Frame", nil, ScrollChild);
	rangeDummy:SetSize(24, titleHeight + 24);
	rangeDummy:SetPoint("TOPLEFT", ScrollChild, "TOPLEFT", leftPadding, -optionOffsetY);

	ScrollChild:SetSize(ScrollBox:GetWidth(), optionOffsetY + optionSpacing + widgetHeight);
	ScrollUtil.InitScrollBoxWithScrollBar(ScrollBox, ScrollBar, CreateScrollBoxLinearView());

	local edgeFade = CreateVector2D(0, 24);
	for i = 0, 1 do
		ScrollBox:SetAlphaGradient(i, edgeFade);
	end

	ScrollBox:SetPanExtent(2 * (widgetHeight + optionSpacing));
	ScrollBox:FullUpdate(ScrollBoxConstants.UpdateImmediately);
end

function GeneralTabInfo.onRefresh()

end

function GeneralTabInfo.onSelected()
	GeneralTab:Show();
end

function GeneralTabInfo.onReselected()
	GeneralTab.ScrollBox:ScrollToBegin();
end

function GeneralTabInfo.onDeselected()
	GeneralTab:Hide();
end

NewSettings.GeneralTabInfo = GeneralTabInfo;
