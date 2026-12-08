-- Copyright The Sippy Cup Authors
-- SPDX-License-Identifier: GPL-3.0-or-later

---@class SippyCupNewSettings
local NewSettings = {};
SC.NewSettings = NewSettings;

local FontHeights = {
	Huge = 16,
	Large = 14,
	Medium = 12,
	Small = 10,
	ItemStackNumber = 13,
};

function NewSettings.GetTextureFile(fileName)
	return "Interface/AddOns/SippyCup/Resources/Settings/"..fileName;
end

function NewSettings.UpdateFontSize()
	for sizePostfix, fontHeight in pairs(FontHeights) do
		local fontObject = _G["SippyCup_Font_"..sizePostfix];
		if fontObject then
			local font, _, flag = fontObject:GetFont();
			fontObject:SetFont(font, fontHeight, flag);
		end
	end
end

function NewSettings.ScaleFrameToPixelPerfect(settingsFrame)
	local layoutScale = 0.75; -- Our texture pixel -> WoW unit scale
	local _, height = GetPhysicalScreenSize();
	local pixelPerfectScale = 768 / height / layoutScale;
	settingsFrame:SetIgnoreParentScale(true);
	settingsFrame:SetScale(pixelPerfectScale);
end


local KeyToWidget = {};

function NewSettings.AssignWidgetToKey(widget, settingKey)
	KeyToWidget[settingKey] = widget;
end

function NewSettings.RefreshWidgetByKey(settingKey)
	if KeyToWidget[settingKey] and KeyToWidget[settingKey].Refresh then
		KeyToWidget[settingKey]:Refresh();
	end
end


---@class SippyCupTabInfo
---@field tabKey string Used to select a tab by its key, like "general".
---@field tabName string Displayed on the CategoryListButton.
---@field tooltip string|function? Show tooltip when hovering over the CategoryListButton.
---@field setupTooltip function? Call setupTooltip(GameTooltip) when hovering over the CategoryListButton.
---@field addToBottom boolean? If true, the category button will be placed to the bottom of the list.
---@field isItemCategory boolean? True for Appearance, Effect...
---@field showTopBar boolean? True to show Top Bar (the background for widgets like Search Box and Filter).
---@field onInit function Run once when the tab is selected for the first time.
---@field onSelected function Triggered when the tab is selected.
---@field onReselected function Triggered when a selected tab is being selected again. Can be used for scrolling to top.
---@field onDeselected function Triggered when the tab is deselected (example: you click another category).
---@field onRefresh function Triggerd by SettingsFrame:RefreshCurrentTab()
---@field button SippyCupSettingsCategoryListButton? This tab button will be created after `CategoryListMixin:Init()`
---@field categoryIndex number? This is the ui order, assigned after `CategoryListMixin:Init()`
local SippyCupTabInfo = {};

function SippyCupTabInfo.onInit(frameContainer)
end

function SippyCupTabInfo.onSelected(tabKey)
end

function SippyCupTabInfo.onReselected(tabKey)
end

---@param newTabKey string This is the newly selected tabKey.
function SippyCupTabInfo.onDeselected(newTabKey)
end

---@param fullUpdate boolean?
function SippyCupTabInfo.onRefresh(fullUpdate)
end

---Create a tabInfo to be used by `SippyCupSettingsCategoryList:AddTab()`
---@param tabKey string
---@param tabName string
---@param tooltip string|function?
---@param addToBottom boolean?
---@return SippyCupTabInfo
function NewSettings.CreateTabInfo(tabKey, tabName, tooltip, addToBottom)
	local tabInfo = CreateFromMixins(SippyCupTabInfo);
	tabInfo.tabKey = tabKey;
	tabInfo.tabName = tabName;
	tabInfo.tooltip = tooltip;
	tabInfo.addToBottom = addToBottom;
	return tabInfo;
end
