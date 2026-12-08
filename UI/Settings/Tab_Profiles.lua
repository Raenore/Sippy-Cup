-- Copyright The Sippy Cup Authors
-- SPDX-License-Identifier: GPL-3.0-or-later

---@class SippyCupNewSettings
local NewSettings = SC.NewSettings;

local ProfilesTab;

local ProfilesTabInfo = NewSettings.CreateTabInfo("Profiles", SC.Localization.OPTIONS_PROFILES_HEADER);

function ProfilesTabInfo.onInit(container)
	if ProfilesTab then return; end

	ProfilesTab = CreateFrame("Frame", nil, container);
	ProfilesTab:SetAllPoints(container);
end

function ProfilesTabInfo.onSelected()

end

function ProfilesTabInfo.onDeselected()
	ProfilesTab:Hide();
end

NewSettings.ProfilesTabInfo = ProfilesTabInfo;
