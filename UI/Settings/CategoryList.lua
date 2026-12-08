-- Copyright The Sippy Cup Authors
-- SPDX-License-Identifier: GPL-3.0-or-later


local NewSettings = SC.NewSettings;
local ItemUtil = NewSettings.ItemUtil;

local TEXT_PADDING = 24; -- Distance between the text and the button's left/right edge
local BUTTON_MIN_WIDTH = 192;
local BUTTON_HEIGHT = 24;


---@class SippyCupSettingsCategoryListButton:SippyCupButton
---@field Highlight Texture
---@field Text FontString
---@field RightText FontString
---@field isItemCategory boolean?
SippyCup_SettingsCategoryListButtonMixin = {};

function SippyCup_SettingsCategoryListButtonMixin:OnLoad()
	self.Highlight:SetTexture(SC.UITemplates.TextureFile);
	self.Highlight:SetTexelSnappingBias(0);
	self.Highlight:SetSnapToPixelGrid(false);
end

---@param categoryList SippyCupSettingsCategoryList
function SippyCup_SettingsCategoryListButtonMixin:SetCategoryList(categoryList)
	self.categoryList = categoryList;
end

---@return SippyCupSettingsCategoryList
function SippyCup_SettingsCategoryListButtonMixin:GetCategoryList()
	return self.categoryList;
end

function SippyCup_SettingsCategoryListButtonMixin:OnEnter()
	self:GetCategoryList():ShowTabTooltip(self, self.tabKey);
end

function SippyCup_SettingsCategoryListButtonMixin:OnLeave()
	self:GetCategoryList():HideTabTooltip();
end

function SippyCup_SettingsCategoryListButtonMixin:OnClick()
	local success;
	if self.isItemCategory and ItemUtil.IsSearchMode() then
		if self.dataIndex then
			NewSettings.ScrollToSearchResult(self.dataIndex, true);
			self:GetCategoryList():SelectTab(self.tabKey);
			success = true;
		end
	elseif self:GetCategoryList():SelectTab(self.tabKey) then
		success = true;
	end
	if success then
		PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON);
		self:GetCategoryList():HideTabTooltip();
	end
end

function SippyCup_SettingsCategoryListButtonMixin:SetText(text)
	self.Text:SetText(text);
end

function SippyCup_SettingsCategoryListButtonMixin:SetTabKey(tabKey)
	self.tabKey = tabKey;
end

function SippyCup_SettingsCategoryListButtonMixin:SetSelected(isSelected)
	self.isSelected = isSelected;
	self:UpdateVisual();
end

function SippyCup_SettingsCategoryListButtonMixin:UpdateVisual()
	if self.enabled then
		if self.isSelected or self.over then
			self.Text:SetTextColor(1, 1, 1);
			if self.isSelected then
				self.Highlight:SetTexCoord(512/1024, 768/1024, 0, 64/1024);
			else
				self.Highlight:SetTexCoord(512/1024, 768/1024, 64/1024, 128/1024);
			end
			self.Highlight:Show();
		else
			self.Text:SetTextColor(1, 0.82, 0);
			self.Highlight:Hide();
		end
		if self.down then
			self.Text:SetPointsOffset(TEXT_PADDING + 1, -1);
		else
			self.Text:SetPointsOffset(TEXT_PADDING, 0);
		end
	else
		self.Text:SetTextColor(0.5, 0.5, 0.5);
		self.Text:SetPointsOffset(TEXT_PADDING, 0);
		self.Highlight:Hide();
	end
end

function SippyCup_SettingsCategoryListButtonMixin:GetLayoutWidth()
	return math.max(BUTTON_MIN_WIDTH, 2 * TEXT_PADDING + self.Text:GetWrappedWidth() + BUTTON_HEIGHT + self.RightText:GetWrappedWidth());
end

function SippyCup_SettingsCategoryListButtonMixin:SetRightText(rightText)
	self.RightText:SetText(rightText);
	if rightText then
		self.RightText:Show();
	else
		self.RightText:Hide();
	end
end

function SippyCup_SettingsCategoryListButtonMixin:SetDataIndex(dataIndex)
	self.dataIndex = dataIndex;
end

