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


---@class SippyCupSettingsCategoryList:Frame
SippyCup_SettingsCategoryListMixin = {};

function SippyCup_SettingsCategoryListMixin:OnLoad()
	---@type SippyCupTabInfo[]
	self.categories = {};
	self.layoutIndex = 0;
	self.categoryLayout = {};
end

---Add a tab. No frame is created until you select a tab.
---@param tabInfo SippyCupTabInfo
---@param overrideTabKey string?
---@param overrideTabName string?
---@param overrideTabTooltip string|function?
function SippyCup_SettingsCategoryListMixin:AddTab(tabInfo, overrideTabKey, overrideTabName, overrideTabTooltip)
	local newTabInfo;
	if overrideTabKey or overrideTabName or overrideTabTooltip then
		newTabInfo = CreateFromMixins(tabInfo);
		if overrideTabKey then
			newTabInfo.tabKey = overrideTabKey;
		end
		if overrideTabName then
			newTabInfo.tabName = overrideTabName;
		end
		if overrideTabTooltip then
			newTabInfo.tooltip = overrideTabTooltip;
		end
	else
		newTabInfo = tabInfo;
	end

	local tabKey = newTabInfo.tabKey;

	if self.categories[tabKey] then
		SC.Utils.Write(string.format("A category with the tabKey %s already exists.", tabKey));
		return;
	end

	self.layoutIndex = self.layoutIndex + 1;
	self.categoryLayout[self.layoutIndex] = {tabKey = tabKey};

	self.categories[tabKey] = newTabInfo;
end

function SippyCup_SettingsCategoryListMixin:AddDivider()
	self.layoutIndex = self.layoutIndex + 1;
	self.categoryLayout[self.layoutIndex] = {divider = true};
end

function SippyCup_SettingsCategoryListMixin:Init()
	if self.categoryListButtons then return; end

	local dividers = {};
	local categoryListButtons = {};
	self.categoryListButtons = categoryListButtons;

	local categoryButtonGap = 12;
	local cateogryButtonHeight = 24;
	local totalHeight = 0;
	local maxButtonWidth = 0;
	local categoryIndex = 0;
	local numBottomButton = 0;

	for _, v in pairs(self.categoryLayout) do
		if v.tabKey then
			local info = self.categories[v.tabKey];
			categoryIndex = categoryIndex + 1;
			info.categoryIndex = categoryIndex;

			local button = CreateFrame("SippyCupButton", nil, self, "SippyCup_SettingsCategoryListButtonTemplate");
			table.insert(categoryListButtons, button);
			info.button = button;
			button:SetCategoryList(self);
			button:SetTabKey(v.tabKey);
			button:SetText(info.tabName);
			button.isItemCategory = info.isItemCategory;
			totalHeight = totalHeight + categoryButtonGap;
			if info.addToBottom then
				numBottomButton = numBottomButton + 1;
				button:SetPoint("BOTTOMLEFT", self, "BOTTOMLEFT", 0, 16 + (numBottomButton - 1) * (cateogryButtonHeight + categoryButtonGap));
			else
				button:SetPoint("TOPLEFT", self, "TOPLEFT", 0, -totalHeight);
			end
			totalHeight = totalHeight + cateogryButtonHeight;
			local buttonWidth = button:GetLayoutWidth();
			if maxButtonWidth < buttonWidth then
				maxButtonWidth = buttonWidth;
			end
		elseif v.divider then
			totalHeight = totalHeight + categoryButtonGap;
			local divider = self:CreateTexture(nil, "ARTWORK");
			table.insert(dividers, divider);
			divider:SetSize(192, 16);
			divider:SetPoint("LEFT", self, "TOPLEFT", 0, -totalHeight);
			divider:SetTexture(NewSettings.GetTextureFile("SettingsUI.png"));
			divider:SetTexCoord(576/1024, 832/1024, 64/1024, 96/1024);
		end
	end

	-- Adjust button width based on text width
	for _, object in ipairs(categoryListButtons) do
		object:SetWidth(maxButtonWidth);
	end
	for _, object in ipairs(dividers) do
		object:SetWidth(maxButtonWidth + 4);
	end

	local fitToButtonWidth = true;
	if fitToButtonWidth then
		self:SetWidth(math.ceil(maxButtonWidth));
	end
end

function SippyCup_SettingsCategoryListMixin:SelectTab(tabKey)
	if not self.categoryListButtons then return; end

	for key, info in pairs(self.categories) do
		if info.button then
			info.button:SetSelected(key == tabKey);
		end
	end

	local newTabInfo = self.categories[tabKey];
	local isSameCategory = newTabInfo and newTabInfo == self.currentTabInfo;

	if self.currentTabInfo and not isSameCategory then
		if self.currentTabInfo.onDeselected then
			self.currentTabInfo.onDeselected(tabKey);
		end
	end

	self.currentTabInfo = newTabInfo;

	if newTabInfo then
		local SettingsFrame = NewSettings.SettingsFrame;

		SettingsFrame.TopBar:SetShown(newTabInfo.showTopBar);
		if NewSettings.ItemsTab then
			NewSettings.ItemsTab:SetShown(newTabInfo.isItemCategory);
		end

		if newTabInfo.onInit then
			local onInit = newTabInfo.onInit;
			newTabInfo.onInit = nil;
			local container = SettingsFrame.ContentFrame;
			onInit(container);
		end

		if isSameCategory then
			newTabInfo.onReselected(tabKey);
		else
			newTabInfo.onSelected(tabKey);
		end

		-- Reset search if clicking a non-item category.
		if not newTabInfo.isItemCategory then
			ItemUtil.ResetSearch(true);
		end

		return true;
	end
end

function SippyCup_SettingsCategoryListMixin:RefreshCurrentTab(fullUpdate)
	if not self.currentTabInfo then return; end

	if self.currentTabInfo.onRefresh then
		self.currentTabInfo.onRefresh(fullUpdate);
	end
end

function SippyCup_SettingsCategoryListMixin:ShowTabTooltip(owner, tabKey)
	local tabInfo = self.categories[tabKey];
	if tabInfo and (tabInfo.tooltip or tabInfo.setupTooltip) then
		GameTooltip:SetOwner(owner, "ANCHOR_RIGHT", -12, 0);
		if tabInfo.tooltip then
			GameTooltip:SetText(tabInfo.tabName, 1, 1, 1);
			if type(tabInfo.tooltip) == "function" then
				GameTooltip:AddLine(tabInfo.tooltip(), 1, 0.82, 0, true);
			else
				GameTooltip:AddLine(tabInfo.tooltip, 1, 0.82, 0, true);
			end
			GameTooltip:Show();
		else
			if tabInfo.setupTooltip(GameTooltip) then
				GameTooltip:Show();
			else
				GameTooltip:Hide();
			end
		end
	end
end

function SippyCup_SettingsCategoryListMixin:HideTabTooltip()
	GameTooltip:Hide();
end

---@param searchResult SippyCupItemTabData[]?
function SippyCup_SettingsCategoryListMixin:SetSearchResult(searchResult)
	if searchResult then
		local categoryInfo = {};

		for _, tabData in ipairs(searchResult) do
			categoryInfo[tabData.tabKey] = {
				fromDataIndex = tabData.fromDataIndex,
				total = tabData.total,
			};
		end

		for key, info in pairs(self.categories) do
			if info.button and info.isItemCategory then
				if categoryInfo[key] then
					info.button:SetAlpha(1);
					info.button:SetRightText(categoryInfo[key].total);
					info.button:SetDataIndex(categoryInfo[key].fromDataIndex);
				else
					info.button:SetAlpha(0.4);
					info.button:SetRightText();
					info.button:SetDataIndex();
				end
			end
		end
	else
		for key, info in pairs(self.categories) do
			if info.button and info.isItemCategory then
				info.button:SetRightText(nil);
				info.button:SetAlpha(1);
			end
		end
	end
end
