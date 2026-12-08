-- Copyright The Sippy Cup Authors
-- SPDX-License-Identifier: GPL-3.0-or-later


local _, addon = ...

local L = SC.Localization;

---@class SippyCupNewSettings
local NewSettings = SC.NewSettings;

---@class SippyCupSettingsFrame:SippyCupUIFrame
---@field CategoryList SippyCupSettingsCategoryList
---@field ContentFrame Frame
---@field TopBar Frame
local SettingsFrameMixin = {};

function SettingsFrameMixin:SelectTab(tabKey)
	return self.CategoryList:SelectTab(tabKey);
end

---Refresh the currently selected tab, triggering its "onRefresh".
function SettingsFrameMixin:RefreshCurrentTab(fullUpdate)
	self.CategoryList:RefreshCurrentTab(fullUpdate);
end

function SettingsFrameMixin:OnShow()
	PlaySound(SOUNDKIT.IG_CHARACTER_INFO_OPEN);
	self:RefreshCurrentTab();
end

function SettingsFrameMixin:OnHide()
	PlaySound(SOUNDKIT.IG_CHARACTER_INFO_CLOSE);
end

local frameName = "SippyCup_NewSettingsFrame";

local function CreateSettingsFrame()
	NewSettings.UpdateFontSize();

	-- If true, scale the frame up to pixel-perfect and make it orphaned so it remains visible after Alt+Z
	local screenshotMode = false;

	---@type SippyCupSettingsFrame
	local SettingsFrame = CreateFrame("Frame", frameName, (not screenshotMode and UIParent) or nil, "SippyCup_NewSettingsTemplate");
	Mixin(SettingsFrame, SettingsFrameMixin);
	NewSettings.SettingsFrame = SettingsFrame;
	SettingsFrame:ClearAllPoints();
	SettingsFrame:SetPoint("CENTER", UIParent, "CENTER", 0, 0);
	SettingsFrame:EnableMouse(true);
	SettingsFrame:EnableMouseMotion(true);
	SettingsFrame:SetClampedToScreen(true);
	SettingsFrame:SetTitle(SC.Globals.addon_title .. " " .. MAIN_MENU);
	SettingsFrame:SetScript("OnShow", SettingsFrameMixin.OnShow);
	SettingsFrame:SetScript("OnHide", SettingsFrameMixin.OnHide);
	SettingsFrame:Show();

	if screenshotMode then
		NewSettings.ScaleFrameToPixelPerfect(SettingsFrame);
	else
		table.insert(UISpecialFrames, frameName);
	end

	-- Create Categories
	local CategoryList = SettingsFrame.CategoryList;

	CategoryList:AddTab(NewSettings.GeneralTabInfo);
	CategoryList:AddDivider();

	local itemCategories = NewSettings.ItemUtil.GetItemTabKeys();
	for _, tabKey in ipairs(itemCategories) do
		local tabName = L["OPTIONS_TAB_" .. string.upper(tabKey) .. "_TITLE"] or tabKey;
		local tooltip = L["OPTIONS_TAB_" .. string.upper(tabKey) .. "_INSTRUCTION"];
		CategoryList:AddTab(NewSettings.ItemsTabInfo, tabKey, tabName, tooltip);
	end

	CategoryList:AddDivider();
	CategoryList:AddTab(NewSettings.ProfilesTabInfo);
	CategoryList:AddTab(NewSettings.AboutTabInfo);
	CategoryList:Init();

	local cateWidth = SettingsFrame.CategoryList:GetWidth();
	local C = NewSettings.ItemButtonConstant;
	local scrollbarWidth = 24;
	local rightSectionWidth = scrollbarWidth + C.paddingH + (C.paddingH + C.entryWidth) * C.numCols;
	local rightSectionHeight = C.paddingTop + (C.paddingV + C.entryHeight) * C.numRows - C.paddingV + C.paddingBottom;

	SettingsFrame:SetWidth(2 + cateWidth + rightSectionWidth);
	SettingsFrame:SetHeight(23 + rightSectionHeight);
	SettingsFrame:SelectTab("General");
end

C_Timer.After(2, CreateSettingsFrame);

function NewSettings.ToggleSettings()
	local frame = _G[frameName];
	if frame then
		frame:SetShown(not frame:IsShown())
	else
		CreateSettingsFrame();
	end
end
