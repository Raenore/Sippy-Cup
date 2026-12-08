-- Copyright The Sippy Cup Authors
-- SPDX-License-Identifier: GPL-3.0-or-later

---@class SippyCupNewSettings
local NewSettings = SC.NewSettings;

local L = SC.Localization;

local version = SC.Globals.addon_version;
local versionTextColor = SC.Utils.ValidateLatestBuild() and "COMMON_GRAY_COLOR" or "WARNING_FONT_COLOR";
if string.find(version, "project-version", 1, true) then
	version = "Dev"; -- Show "Dev" for internal build
end
local versionText = string.format("%s  |cn%s:%s|r", L.ABOUT_TITLE, versionTextColor, version);

local AboutTab;

local AboutTabInfo = NewSettings.CreateTabInfo("About", versionText, nil, true);
AboutTabInfo.showTopBar = true;

function AboutTabInfo.setupTooltip(tooltip)
	tooltip:AddDoubleLine(L.ADDONINFO_VERSION:format(version), L.OPTIONS_GENERAL_ADDONINFO_BUILD:format(SC.Utils.GetBuildString(true)), 1, 1, 1, 1, 1, 1);

	if SC.Utils.ValidateLatestBuild() then
		tooltip:AddLine(L.OPTIONS_GENERAL_ADDONINFO_BUILD_CURRENT, 1, 1, 1, true);
	else
		tooltip:AddLine(L.OPTIONS_GENERAL_ADDONINFO_BUILD_OUTDATED, 1, 1, 1, true);
	end

	return true;
end

function AboutTabInfo.onInit(container)
	if AboutTab then return; end

	AboutTab = CreateFrame("Frame", nil, container);
	AboutTab:SetAllPoints(container);
end

function AboutTabInfo.onSelected()

end

function AboutTabInfo.onDeselected()
	AboutTab:Hide();
end

NewSettings.AboutTabInfo = AboutTabInfo;
