-- Copyright The Sippy Cup Authors
-- SPDX-License-Identifier: GPL-3.0-or-later

local L = SC.Localization;

---@class SippyCupNewSettings
local NewSettings = SC.NewSettings;

---@class SippyCupSettingsItemUtil
local ItemUtil = {};
NewSettings.ItemUtil = ItemUtil;

local PlayerHasToy = PlayerHasToy;
local GetItemCount = C_Item.GetItemCount;

---@class SippyCupItemTabData
---@field tabKey SippyCupItemTabKey
---@field consumable SippyCupItemWidgetData[]?
---@field toy SippyCupItemWidgetData[]?
---@field total number Total number of consumable + toy in this tab.
---@field fromDataIndex number? Used in search result to scroll to the beginning to this category.

-- Store sorted data here
---@type table<SippyCupItemTabKey, SippyCupItemTabData>
local ItemDataByTab = {};

local FilterFlags = {
	showConsumable = true,
	showToy = true,
	enabledOnly = false, -- Disabling an item while this filter is ON will not make the item immediately disappear.
	ownedOnly = false, -- Item count > 0 or owns the toy.
};

-- ============================================================================
-- Data Building Stuff
-- ============================================================================

---@alias SippyCupItemTabKey
---| "Appearance"
---| "Effect"
---| "Handheld"
---| "Placement"
---| "Prism"
---| "Size"

local ItemTabKeys = {"Appearance", "Effect", "Handheld", "Placement", "Prism", "Size"};

function ItemUtil.GetItemTabKeys()
	return ItemTabKeys;
end

function ItemUtil.IsItemTabKey(tabKey)
	if tabKey then
		for _, key in ipairs(ItemTabKeys) do
			if key == tabKey then
				return true;
			end
		end
	end
end

function ItemUtil.GetItemTabName(tabKey)
	return L["OPTIONS_TAB_" .. string.upper(tabKey) .. "_TITLE"] or tabKey;
end

---This type of data will be used by SippyCupItemFrame
---@class SippyCupItemWidgetData
---@field dataType number Whether this option is a consumable (0) or toy (1).
---@field label string? Item name. Can be nil if the item doesn't exist.
---@field icon number|string?
---@field itemID number|table item ID(s)
---@field firstItemID number
---@field auraID number
---@field preExpiration boolean?
---@field unrefreshable boolean?
---@field noAura boolean?
---@field cooldownMismatch boolean?
---@field stacks boolean?
---@field buildAdded string?
---@field type "checkbox"|"slider"
---@field min number? Min Stack, always 1 for slider
---@field max number? Max Stack
---@field step number? Slider's step, always 1
---@field tooltip string? Override
---@field get function GetValue
---@field set function SetValue

-- Utility to get the first valid itemID from number or table
local function GetFirstItemID(itemID)
	if type(itemID) == "table" then
		for _, id in ipairs(itemID) do
			if id and id > 0 then
				return id;
			end
		end
		return nil;
	else
		return itemID;
	end
end

---@param optionData SippyCupOption
---@return SippyCupItemWidgetData widgetData
local function ConvertOptionDataToWidgetData(optionData)
	local auraID = optionData.auraID;
	local name = optionData.name;

	local widgetData = {
		dataType = optionData.type,
		label = name,
		icon = optionData.icon,
		itemID = optionData.itemID,
		firstItemID = GetFirstItemID(optionData.itemID),
		auraID = auraID,
		preExpiration = optionData.preExpiration,
		unrefreshable = optionData.unrefreshable,
		noAura = optionData.itemTrackable or optionData.spellTrackable,
		cooldownMismatch = optionData.cooldownMismatch,
		stacks = optionData.stacks,
		buildAdded = optionData.buildAdded,
	};

	local checkboxProfileKey = auraID;

	if optionData.stacks then
		local sliderProfileKey = auraID;
		widgetData.type = "slider";
		widgetData.min = 1;
		widgetData.max = optionData.maxStacks;
		widgetData.step = 1;
		--widgetData.tooltip = L.OPTIONS_SLIDER_TEXT and L.OPTIONS_SLIDER_TEXT:format(name) or nil;
		widgetData.get = function()
			local enabled = SC.Database:GetProfileSetting(checkboxProfileKey, "enable");
			if enabled == false then
				return 0;
			end
			return SC.Database:GetProfileSetting(sliderProfileKey, "desiredStacks");
		end;
		widgetData.set = function(val)
			local enabled = val > 0;
			SC.Database:SetProfileSetting(sliderProfileKey, "desiredStacks", val);
			SC.Database:SetProfileSetting(checkboxProfileKey, "enable", enabled);
			SC.Popups.Toggle(name, auraID, enabled);
		end;
	else
		widgetData.type = "checkbox";
		widgetData.get = function()
			return SC.Database:GetProfileSetting(checkboxProfileKey, "enable");
		end;
		widgetData.set = function(val)
			SC.Database:SetProfileSetting(checkboxProfileKey, "enable", val);
			SC.Popups.Toggle(name, auraID, val);
		end;
	end
	return widgetData;
end

---Get a list of item data (see ItemDataByTab).
---@param tabKey SippyCupItemTabKey
---@return SippyCupItemTabData tabData This is the unfiltered data which will never change.
function ItemUtil.GetDataForTab(tabKey)
	if ItemDataByTab[tabKey] then return ItemDataByTab[tabKey]; end

	local tabData = {};
	ItemDataByTab[tabKey] = tabData;
	tabData.tabKey = tabKey;

	local categoryName = string.upper(tabKey);

	---@type SippyCupItemWidgetData[]
	local categoryConsumablesData = {};

	local function InsertData(category, type, targetTable, optionData)
		if optionData.category == category and optionData.type == type then
			targetTable[#targetTable + 1] = ConvertOptionDataToWidgetData(optionData);
		end
	end

	for _, optionData in ipairs(SC.Options.Data) do
		InsertData(categoryName, SC.Options.Type.CONSUMABLE, categoryConsumablesData, optionData);
	end

	if false and categoryName == "PRISM" then -- debug / skip
		-- Either prism may be pruned (e.g. on Forever).
		local projectionPrism = SC.Options.ByItemID[193031];
		local reflectingPrism = SC.Options.ByItemID[112384];
		local prismWidgetData = {};

		if projectionPrism then
			prismWidgetData[#prismWidgetData + 1] = {
				type = "slider",
				label = L.OPTIONS_TAB_PRISM_TIMER:format(projectionPrism.name),
				tooltip = L.OPTIONS_TAB_PRISM_TIMER_TEXT:format(5, 5),
				buildAdded = "0.7.0|120001",
				min = 1,
				max = 7,
				step = 1,
				height = 35,
				disabled = function()
					return not SC.Database:GetGlobalSetting("ProjectionPrismPreExpirationLeadTimer");
				end,
				get = function()
					return SC.Database:GetGlobalSetting("ProjectionPrismPreExpirationLeadTimer");
				end,
				set = function(val)
					SC.Database:SetGlobalSetting("ProjectionPrismPreExpirationLeadTimer", val);
					local reason = SC.Popups.Reason.PRE_EXPIRATION;
					SC.Auras.CancelAllPreExpirationTimers();
					SC.Items.CancelAllItemTimers(reason);
					SC.Popups.HideAllRefreshPopups(reason);
					SC.Options.RefreshStackSizes(
						false,
						true
					);
				end,
			};
		end

		if reflectingPrism then
			prismWidgetData[#prismWidgetData + 1] = {
				type = "slider",
				label = L.OPTIONS_TAB_PRISM_TIMER:format(reflectingPrism.name),
				tooltip = L.OPTIONS_TAB_PRISM_TIMER_TEXT:format(3, 3),
				buildAdded = "0.7.0|120001",
				min = 1,
				max = 5,
				step = 1,
				height = 35,
				disabled = function()
					return not SC.Database:GetGlobalSetting("ReflectingPrismPreExpirationLeadTimer");
				end,
				get = function()
					return SC.Database:GetGlobalSetting("ReflectingPrismPreExpirationLeadTimer");
				end,
				set = function(val)
					SC.Database:SetGlobalSetting("ReflectingPrismPreExpirationLeadTimer", val);
					local reason = SC.Popups.Reason.PRE_EXPIRATION;
					SC.Auras.CancelAllPreExpirationTimers();
					SC.Items.CancelAllItemTimers(reason);
					SC.Popups.HideAllRefreshPopups(reason);
					SC.Options.RefreshStackSizes(
						false,
						true
					);
				end,
			};
		end

		if #prismWidgetData > 0 then

		end
	end

	if #categoryConsumablesData > 0 then
		tabData.consumable = categoryConsumablesData;
	end

	local categoryToysData = {};

	for _, optionData in ipairs(SC.Options.Data) do
		InsertData(categoryName, SC.Options.Type.TOY, categoryToysData, optionData);
	end

	if #categoryToysData > 0 then
		tabData.toy = categoryToysData;
	end

	local total = #categoryConsumablesData + #categoryToysData;
	tabData.total = total;

	return tabData;
end

local Database = SC.Database;

---@param data SippyCupItemWidgetData
local function IsItemEnabled(data)
	return Database:GetProfileSetting(data.auraID, "enable");
end

---@param data SippyCupItemWidgetData
local function IsConsumableOwned(data)
	return data.firstItemID and GetItemCount(data.firstItemID) > 0;
end

---@param data SippyCupItemWidgetData
local function IsToyOwned(data)
	return data.firstItemID and PlayerHasToy(data.firstItemID);
end

---Get a list of filtered item data.
---@param tabKey SippyCupItemTabKey
---@return SippyCupItemTabData
function ItemUtil.GetFilteredDataForTab(tabKey)
	local tabData = ItemUtil.GetDataForTab(tabKey);
	if ItemUtil.IsAnyFilterApplied() then
		local IsConsumableCriteriaMet, IsToyCriteriaMet;

		if FilterFlags.ownedOnly and FilterFlags.enabledOnly then
			function IsConsumableCriteriaMet(data)
				return IsConsumableOwned(data) and IsItemEnabled(data);
			end
			function IsToyCriteriaMet(data)
				return IsToyOwned(data) and IsItemEnabled(data);
			end
		elseif FilterFlags.ownedOnly then
			IsConsumableCriteriaMet = IsConsumableOwned;
			IsToyCriteriaMet = IsToyOwned;
		elseif FilterFlags.enabledOnly then
			IsConsumableCriteriaMet = IsItemEnabled;
			IsToyCriteriaMet = IsItemEnabled;
		end

		---@type SippyCupItemTabData
		local tbl = {
			tabKey = tabKey,
			total = 0;
		};

		local n = 0;

		if FilterFlags.showConsumable and tabData.consumable then
			if IsConsumableCriteriaMet then
				local items = {};
				local m = 0;
				for _, data in ipairs(tabData.consumable) do
					if IsConsumableCriteriaMet(data) then
						m = m + 1;
						items[m] = data;
					end
				end
				if m > 0 then
					tbl.consumable = items;
				end
			else
				tbl.consumable = tabData.consumable;
			end
		end

		if FilterFlags.showToy and tabData.toy then
			if IsToyCriteriaMet then
				local items = {};
				local m = 0;
				for _, data in ipairs(tabData.toy) do
					if IsToyCriteriaMet(data) then
						m = m + 1;
						items[m] = data;
					end
				end
				if m > 0 then
					tbl.toy = items;
				end
			else
				tbl.toy = tabData.toy;
			end
		end

		tbl.total = n;

		return tbl;
	else
		return tabData;
	end
end

-- ============================================================================
-- Filter Stuff
-- ============================================================================

local FilterFlagDefaultValues = {};
for k, v in pairs(FilterFlags) do
	FilterFlagDefaultValues[k] = v;
end

local FilterButtonLayout = {
	{flag = "showConsumable", name = BAG_FILTER_CONSUMABLES},
	{flag = "showToy", name = TOY_BOX},
	{isDivider = true},
	{flag = "enabledOnly", name = L.ENABLED_ITEMS_ONLY},
	{flag = "ownedOnly", name = L.OWNED_ITEMS_ONLY},
};

local FilterButton;

function ItemUtil.IsAnyFilterApplied()
	for k, v in pairs(FilterFlags) do
		if v ~= FilterFlagDefaultValues[k] then
			return true;
		end
	end
	return false;
end

function ItemUtil.ResetFilter()
	if ItemUtil.IsAnyFilterApplied() then
		for k, v in pairs(FilterFlagDefaultValues) do
			FilterFlags[k] = v;
		end
		ItemUtil.UpdateFilterButton();
	end
end

function ItemUtil.UpdateFilterButton()
	if FilterButton and FilterButton.ResetButton then
		FilterButton.ResetButton:SetShown(ItemUtil.IsAnyFilterApplied());
	end
end

function ItemUtil.SetupFilterButton(dropdownButton)
	if not FilterButton then
		FilterButton = dropdownButton;
		FilterButton.ResetButton:SetScript("OnClick", function()
			ItemUtil.ResetFilter();
			NewSettings.SettingsFrame:RefreshCurrentTab(true);
		end);
	end

	dropdownButton:SetupMenu(function(_, root)
		for _, v in ipairs(FilterButtonLayout) do
			if v.isDivider then
				root:CreateDivider();
			else
				local function GetChecked()
					return FilterFlags[v.flag];
				end

				local function SetChecked(checked)
					FilterFlags[v.flag] = not FilterFlags[v.flag];
					ItemUtil.UpdateFilterButton();
					NewSettings.SettingsFrame:RefreshCurrentTab(true);
				end

				root:CreateCheckbox(v.name, GetChecked, SetChecked);
			end
		end
	end);
end

-- ============================================================================
-- Search Stuff
-- ============================================================================

local oldKeyword;

---@type SippyCupItemTabData[]?
local oldSearchResult;

---@type SippyCupEditBox?
local SearchBox;

function ItemUtil.IsSearchMode()
	return oldKeyword ~= nil;
end

function ItemUtil.AssignSearchBox(searchbox)
	SearchBox = searchbox;
end

function ItemUtil.ResetSearch(clearSearchBox)
	oldKeyword = nil;
	oldSearchResult = nil;
	if FilterButton then
		FilterButton:Enable();
	end
	SC.NewSettings.SettingsFrame.CategoryList:SetSearchResult(nil);
	if clearSearchBox and SearchBox then
		SearchBox:ClearText();
	end
end

---Trim all spaces in the front and excessive spaces at the end (one space is okay)
---@param keyword string?
local function FormatKeyword(keyword)
	if keyword then
		keyword = string.gsub(keyword, "^%s+", "");
		keyword = string.gsub(keyword, "%s%s+$", " ");
		keyword = string.lower(keyword);
		if keyword ~= "" and keyword ~= " " and strlenutf8(keyword) >= 3 then
			return keyword;
		end
	end
end

---@param keyword string?
function ItemUtil.IsValidSearchString(keyword)
	return FormatKeyword(keyword) ~= nil;
end

---@param keyword string?
---@return SippyCupItemTabData[]?
function ItemUtil.SearchItem(keyword)
	local lower = string.lower;

	keyword = FormatKeyword(keyword);

	if not keyword then
		ItemUtil.ResetSearch();
		return;
	end

	ItemUtil.ResetFilter();
	-- Disable Filter when searching
	if FilterButton then
		FilterButton:Disable();
		FilterButton:SetDisabledTooltip(L.FILTER_DISABLED_DURING_SEARCH);
	end

	local find = string.find;

	if keyword == oldKeyword then
		return oldSearchResult;
	end

	local searchScope;

	if oldKeyword and oldSearchResult and find(keyword, oldKeyword, 1, true) then
		searchScope = oldSearchResult;
	else
		oldKeyword = nil;
		oldSearchResult = nil;
		searchScope = {};
		for index, tabKey in ipairs(ItemTabKeys) do
			searchScope[index] = ItemUtil.GetDataForTab(tabKey);
		end
	end

	oldKeyword = keyword;

	local result = {};
	local numCategoies = 1;
	local totalMatches = 0;

	local function InsertMatches(tabData, tabKey, category)
		local dataList = tabData[category];
		if not dataList then return; end

		local n = 0;
		local matches = {};

		for _, data in ipairs(dataList) do
			if data.label then
				if not data.lowercaseName then
					data.lowercaseName = lower(data.label);
				end
				if find(data.lowercaseName, keyword, 1, true) then
					n = n + 1;
					totalMatches = totalMatches + 1;
					matches[n] = data;
				end
			end
		end

		if n > 0 then
			local data = result[numCategoies];
			if not data then
				data = {
					tabKey = tabKey,
					total = 0, -- Total matches in a category. The number will be displayed on the CategoryListButton as RightText.
				};
				result[numCategoies] = data;
			end
			data[category] = matches;
			data.total = data.total + n;
			return true;
		end
	end

	for index, tabData in ipairs(searchScope) do
		local anyMatch = InsertMatches(tabData, tabData.tabKey, "consumable");
		anyMatch = InsertMatches(tabData, tabData.tabKey, "toy") or anyMatch;
		if anyMatch then
			numCategoies = numCategoies + 1;
		end
	end

	oldSearchResult = result;

	return result;
end
