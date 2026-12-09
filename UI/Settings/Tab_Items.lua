-- Copyright The Sippy Cup Authors
-- SPDX-License-Identifier: GPL-3.0-or-later

local L = SC.Localization;

---@class SippyCupNewSettings
local NewSettings = SC.NewSettings;

local ItemUtil = NewSettings.ItemUtil;

local ItemButtonConstant = {
	paddingLeft = 16,
	paddingRight = 16,
	paddingTop = 112,
	paddingBottom = 32,
	paddingH = 24,
	paddingV = 48,
	entryWidth = 180,
	entryHeight = 84,
	numCols = 3,
	numRows = 4,
};
NewSettings.ItemButtonConstant = ItemButtonConstant;


---Scrollbox is derived from Blizzard_HousingCatalogTemplates.lua

local function HideAndClearAnchors(region)
	region:Hide();
	region:ClearAllPoints();
end

local function ItemSwitch_Init(button, elementData)
	button:SetSize(ItemButtonConstant.entryWidth, ItemButtonConstant.entryHeight);
	button:SetOption(elementData.optionData);
end

local function ItemFrame_Reset(pool, button)
	HideAndClearAnchors(button);
end

local function CategoryHeader_Init(header, elementData)
	header.Text:SetText(elementData.text);
	if elementData.huge then
		header.Text:SetFontObject("SippyCup_Font_Huge");
	else
		header.Text:SetFontObject("SippyCup_Font_Large");
	end
	header.Text:SetTextColor(0.88, 0.88, 0.88);
end

local function CategoryHeader_Reset(pool, header)
	header.Text:SetText("");
	HideAndClearAnchors(header);
end

local Templates = {
	ITEM_FRAME = { template = "SippyCup_SettingsItemFrameTemplate", initFunc = ItemSwitch_Init, resetFunc = ItemFrame_Reset },
	CATEGORY_HEADER = { template = "SippyCup_SettingsDividerTemplate", initFunc = CategoryHeader_Init, resetFunc = CategoryHeader_Reset },
};

local TemplateHeightAdjust = {};

local FullWidthTemplateKeySet = {
	CATEGORY_HEADER = true,
};


local ItemsTab;

local function ItemsTab_OnShow(self)
	self:RegisterEvent("BAG_UPDATE_DELAYED");
end

local function ItemsTab_OnHide(self)
	self:UnregisterEvent("BAG_UPDATE_DELAYED");
end

local function ItemsTab_OnEvent(self, event, ...)
	if event == "BAG_UPDATE_DELAYED" then
		ItemsTab:RefreshItems();
	end
end


---We will override the tabName to Appearance/Effect/... later
local ItemsTabInfo = NewSettings.CreateTabInfo("Items", L.OPTIONS_GENERAL_HEADER);
ItemsTabInfo.isItemCategory = true;
ItemsTabInfo.showTopBar = true;

function ItemsTabInfo.onInit(container)
	if ItemsTab then return; end

	ItemsTab = CreateFrame("Frame", nil, container);
	ItemsTab:SetAllPoints(container);
	NewSettings.ItemsTab = ItemsTab;

	local ScrollBox = CreateFrame("Frame", nil, ItemsTab, "WowScrollBoxList");
	ItemsTab.ScrollBox = ScrollBox;
	ScrollBox:SetPoint("TOPLEFT", ItemsTab, "TOPLEFT", 0, -49);
	ScrollBox:SetPoint("BOTTOMRIGHT", ItemsTab, "BOTTOMRIGHT", 0, 0);
	ScrollBox.wheelPanScalar = 1;
	ScrollBox.canInterpolateScroll = true;

	local ScrollBar = CreateFrame("EventFrame", nil, ItemsTab, "MinimalScrollBar");
	ItemsTab.ScrollBar = ScrollBar;
	ScrollBar:SetPoint("TOPLEFT", ScrollBox, "TOPRIGHT", -24, -16);
	ScrollBar:SetPoint("BOTTOMLEFT", ScrollBox, "BOTTOMRIGHT", -24, 16);
	ScrollBar.canInterpolateScroll = true;

	-- Disable mouseover tooltip while scrolling
	local MouseBlocker = CreateFrame("Frame", nil, ItemsTab);
	MouseBlocker:Hide();
	MouseBlocker:EnableMouse(true);
	MouseBlocker:EnableMouseMotion(true);
	MouseBlocker:SetPoint("TOPLEFT", ScrollBox, "TOPLEFT", 0, 0);
	MouseBlocker:SetPoint("BOTTOMRIGHT", ScrollBox, "BOTTOMRIGHT", -28, 0);
	MouseBlocker:SetFrameLevel(ScrollBox:GetFrameLevel() + 100);

	local NoMatchAlert = ScrollBox:CreateFontString(nil, "OVERLAY", "SippyCup_Font_Large");
	NoMatchAlert:Hide();
	NoMatchAlert:SetPoint("CENTER", ScrollBox, "CENTER", 0, 0);
	NoMatchAlert:SetTextColor(0.5, 0.5, 0.5);
	NoMatchAlert:SetText(L.NO_MATCH_ALERT);

	local horizontalSpacing = ItemButtonConstant.paddingH;
	local verticalSpacing = ItemButtonConstant.paddingV;
	local topPadding = 24;
	local bottomPadding = verticalSpacing;
	local leftPadding = horizontalSpacing;
	local rightPadding = leftPadding;

	local view = CreateScrollBoxListSequenceView(topPadding, bottomPadding, leftPadding, rightPadding, horizontalSpacing, verticalSpacing);

	view:SetElementFactory(function(factory, elementData)
		local templateEntry = Templates[elementData.templateKey];
		if templateEntry then
			factory(templateEntry.template, templateEntry.initFunc);
		end
	end);

	view:SetElementSizeCalculator(function(_dataIndex, elementData)
		local templateKey = elementData.templateKey;

		local heightAdjust = TemplateHeightAdjust[templateKey] or 0;

		if FullWidthTemplateKeySet[templateKey] then
			local template = Templates[elementData.templateKey].template;
			local templateInfo = C_XMLUtil.GetTemplateInfo(template);
			return 0, templateInfo.height + heightAdjust;
		end

		local templateWidth = ItemButtonConstant.entryWidth;
		local templateHeight = ItemButtonConstant.entryHeight;

		return templateWidth, templateHeight + heightAdjust;
	end);

	view:SetFrameFactoryResetter(function(pool, frame, new)
		if not new then
			local elementData = frame:GetElementData();
			local templateEntry = Templates[elementData.templateKey];
			if templateEntry then
				templateEntry.resetFunc(pool, frame);
			end
		end
	end);

	ScrollUtil.InitScrollBoxListWithScrollBar(ScrollBox, ScrollBar, view);
	ScrollBox:SetPanExtent(ItemButtonConstant.entryHeight);

	-- Disable interpolation for scroll bar
	ScrollBar.canInterpolateScroll = false;

	-- Adjust scroll box interpolation behavior
	local function onInterpolationFininshed()
		MouseBlocker:Hide();
	end

	function ScrollBox:Interpolate(scrollPercentage, setter)
		local time = 0.2; -- 0.11
		local interpolator = self:GetScrollInterpolator();
		MouseBlocker:Show();
		interpolator:Interpolate(self:GetScrollPercentage(), scrollPercentage, time, setter, onInterpolationFininshed);
	end

	local edgeFade = CreateVector2D(0, 32);
	for i = 0, 1 do
		ScrollBox:SetAlphaGradient(i, edgeFade);
	end

	function ItemsTab:SetElements(elements, retainCurrentPosition)
		local dataProvider = CreateDataProvider(elements);
		ScrollBox:SetDataProvider(dataProvider, retainCurrentPosition);
		NoMatchAlert:SetShown(#elements <= 0);
	end

	function ItemsTab:RefreshItems()
		ScrollBox:ForEachFrame(function(frame)
			if frame.RefreshState then
				frame:RefreshState();
			end
		end);
	end

	-- Create Header Widgets
	local TopBar = container:GetParent().TopBar;
	local frameLevel = TopBar:GetFrameLevel() + 10;

	-- Left 1: Legends
	local LegendenFrame = CreateFrame("Frame", nil, ItemsTab, "SippyCup_SettingsIconTrayTemplate");
	LegendenFrame:SetPoint("LEFT", TopBar, "LEFT", 16, 0);
	LegendenFrame:SetLegenden({preExpiration = true}, true);
	LegendenFrame:SetLegenden({unrefreshable = true}, true);
	LegendenFrame:SetLegenden({stacks = true}, true);
	LegendenFrame:SetLegenden({noAura = true}, true);
	LegendenFrame:SetLegenden({cooldownMismatch = true}, true);
	LegendenFrame:Layout();
	LegendenFrame:SetFrameLevel(frameLevel);

	-- Right 1: Filter
	local FilterButton = SC.UITemplates.CreateWidgetByType("filter", ItemsTab, nil, 120);
	ItemsTab.FilterButton = FilterButton;
	FilterButton:SetPoint("RIGHT", TopBar, "RIGHT", -14, 0);
	FilterButton:SetFrameLevel(frameLevel);

	-- Right 2: Search Box
	local SearchBox = SC.UITemplates.CreateWidgetByType("searchbox", ItemsTab, nil, 216);
	ItemsTab.SearchBox = SearchBox;
	ItemUtil.AssignSearchBox(SearchBox);
	SearchBox:SetPoint("RIGHT", FilterButton, "LEFT", -16, 0);
	SearchBox:SetMaxLetters(32);
	SearchBox:SetFrameLevel(frameLevel);

	-- Delay by one frame to avoid triggering OnTextChanged when the editbox is created.
	RunNextFrame(function()
		function SearchBox:OnSearchTextChanged()
			NewSettings.ShowItemsByKeyword(SearchBox:GetText());
		end
	end);

	-- ItemsTab listen to certain events to update item count and toy collection status.
	ItemsTab:SetScript("OnShow", ItemsTab_OnShow);
	ItemsTab:SetScript("OnHide", ItemsTab_OnHide);
	ItemsTab:SetScript("OnEvent", ItemsTab_OnEvent);
	ItemsTab_OnShow(ItemsTab);
end

local currentTabKey;
local secondCategoryDataIndex;

---[tabKey] = offset
local LastTabScrollOffset = {};

---@return boolean? scrollBoxUpdated
local function ShowItemsByTab(tabKey, retainCurrentPosition)
	currentTabKey = tabKey;

	-- When search is active, clicking a category button will not show all items in that category.
	-- We will do that after the search box is cleared.
	if ItemUtil.IsSearchMode() then return; end

	local tabData = ItemUtil.GetFilteredDataForTab(tabKey);
	local n = 0;
	local elements = {};

	local function PopulateElement(title, dataList)
		if dataList then
			n = n + 1;
			elements[n] = {
				templateKey = "CATEGORY_HEADER",
				text = title,
			};

			for i, optionData in ipairs(dataList) do
				n = n + 1;
				elements[n] = {
					templateKey = "ITEM_FRAME",
					optionData = optionData,
				};
			end
		end
	end

	PopulateElement(BAG_FILTER_CONSUMABLES, tabData.consumable);
	PopulateElement(TOY_BOX, tabData.toy);

	if tabData.consumable and tabData.toy then
		secondCategoryDataIndex = #tabData.consumable + 2;
	else
		secondCategoryDataIndex = nil;
	end

	ItemsTab:SetElements(elements, retainCurrentPosition);

	return true;
end

local function ShowItemsByKeyword(keyword)
	if not (ItemsTab and ItemsTab:IsShown()) then return; end

	-- Wipe saved scroll offsets when using search
	LastTabScrollOffset = {};

	local retainCurrentPosition = keyword ~= "";

	-- If the search box only contains space or nothing, revert to the current tab items.
	if (not ItemUtil.IsValidSearchString(keyword)) and currentTabKey then
		ItemUtil.ResetSearch();
		ShowItemsByTab(currentTabKey, retainCurrentPosition);
		return;
	end

	local result = ItemUtil.SearchItem(keyword) or {};

	local n = 0;
	local elements = {};

	local function PopulateElement(title, dataList)
		if dataList then
			n = n + 1;
			elements[n] = {
				templateKey = "CATEGORY_HEADER",
				text = title,
			};

			for i, optionData in ipairs(dataList) do
				n = n + 1;
				elements[n] = {
					templateKey = "ITEM_FRAME",
					optionData = optionData,
				};
			end
		end
	end

	for index, tabData in ipairs(result) do
		local tabName = ItemUtil.GetItemTabName(tabData.tabKey);
		n = n + 1;
		tabData.fromDataIndex = n;
		elements[n] = {
			templateKey = "CATEGORY_HEADER",
			text = tabName,
			huge = true,
		};
		PopulateElement(BAG_FILTER_CONSUMABLES, tabData.consumable);
		PopulateElement(TOY_BOX, tabData.toy);
	end

	ItemsTab:SetElements(elements, retainCurrentPosition);

	SC.NewSettings.SettingsFrame.CategoryList:SetSearchResult(result);
end
NewSettings.ShowItemsByKeyword = ShowItemsByKeyword;

local function ScrollToElementDataIndex(dataIndex, noInterpolation)
	local offset = 24;
	ItemsTab.ScrollBox:ScrollToElementDataIndex(dataIndex, ScrollBoxConstants.AlignBegin, offset, noInterpolation);
end

local function ScrollToSearchResult(fromDataIndex, noInterpolation)
	if ItemsTab and ItemsTab:IsShown() then
		noInterpolation = false;
		ScrollToElementDataIndex(fromDataIndex, noInterpolation);
	end
end
NewSettings.ScrollToSearchResult = ScrollToSearchResult;

function ItemsTabInfo.onRefresh(fullUpdate)
	if currentTabKey and ItemsTab:IsShown() then
		if ItemUtil.IsSearchMode() then
			-- Do nothing for now
		else
			if fullUpdate then
				-- This updates the dataProvider. Required after changing a filter.
				ItemsTabInfo.onSelected(currentTabKey);
			else
				-- This update the current view (like item count)
				ItemsTab:RefreshItems();
			end
		end
	end
end

function ItemsTabInfo.onSelected(tabKey)
	local isSameCategory = currentTabKey == tabKey;

	ItemsTab:Show();
	ItemUtil.SetupFilterButton(ItemsTab.FilterButton);

	if ShowItemsByTab(tabKey) then
		-- Clicking the same category button resets the scroll offset.
		-- Otherwise restores the previous scroll offset.
		if LastTabScrollOffset[currentTabKey] and not isSameCategory then
			local noInterpolation = true;
			ItemsTab.ScrollBox:ScrollToOffset(LastTabScrollOffset[currentTabKey], noInterpolation);
		end
	end
end

function ItemsTabInfo.onDeselected(newTabKey)
	-- All item categories share the same ItemsTab
	-- So we don't hide the ItemsTab here

	if currentTabKey then
		-- Store scroll offset
		LastTabScrollOffset[currentTabKey] = ItemsTab.ScrollBox:GetDerivedScrollOffset();

		-- When selecting a non-item category, clear the "currentTabKey",
		-- So the previous scroll offset can be restored when selecting a item category next time.
		if not ItemUtil.IsItemTabKey(newTabKey) then
			currentTabKey = nil;
		end
	end
end

function ItemsTabInfo.onReselected(tabKey)
	if not ItemUtil.IsSearchMode() then
		local noInterpolation = false;
		if ItemsTab.ScrollBox:IsAtBegin() then
			if secondCategoryDataIndex then
				ScrollToElementDataIndex(secondCategoryDataIndex);
			end
		else
			ItemsTab.ScrollBox:ScrollToBegin(noInterpolation);
		end
	end
end

NewSettings.ItemsTabInfo = ItemsTabInfo;
