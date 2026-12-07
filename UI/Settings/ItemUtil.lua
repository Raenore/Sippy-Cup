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
	ownedOnly = false,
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

