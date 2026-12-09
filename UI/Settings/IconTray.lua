-- Copyright The Sippy Cup Authors
-- SPDX-License-Identifier: GPL-3.0-or-later


local L = SC.Localization;


---The icon and an optional label
local IconFrameMixin = {};

function IconFrameMixin:OnEnter()
	local name, desc;

	if self.legendaType == "preExpiration" then
		name = L.OPTIONS_LEGENDA_PRE_EXPIRATION_NAME;
		desc = L.OPTIONS_LEGENDA_PRE_EXPIRATION_DESC;
	elseif self.legendaType == "unrefreshable" then
		name = L.OPTIONS_LEGENDA_NON_REFRESHABLE_NAME;
		desc = L.OPTIONS_LEGENDA_NON_REFRESHABLE_DESC;
	elseif self.legendaType == "stacks" then
		name = L.OPTIONS_LEGENDA_STACKS_NAME;
		desc = L.OPTIONS_LEGENDA_STACKS_DESC;
	elseif self.legendaType == "noAura" then
		name = L.OPTIONS_LEGENDA_NO_AURA_NAME;
		desc = L.OPTIONS_LEGENDA_NO_AURA_DESC;
	elseif self.legendaType == "cooldownMismatch" then
		name = L.OPTIONS_LEGENDA_COOLDOWN_NAME;
		desc = L.OPTIONS_LEGENDA_COOLDOWN_DESC;
	end

	if name and desc then
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT");
		GameTooltip:SetText(name, 1, 1, 1);
		GameTooltip:AddLine(desc, 1, 0.82, 0, true);
		GameTooltip:Show();
		self.Icon:SetVertexColor(1, 1, 1);
	end
end

function IconFrameMixin:OnLeave()
	GameTooltip:Hide();
	self.Icon:SetVertexColor(173/255, 171/255, 164/255);
end

function IconFrameMixin:SetText(text)
	if text then
		if not self.Text then
			self.Text = self:CreateFontString(nil, "OVERLAY", "SippyCup_Font_Small");
			self.Text:SetPoint("LEFT", self.Icon, "RIGHT", 0, 0);
			self.Text:SetTextColor(173/255, 171/255, 164/255);
		end
		self.Text:SetText(text);
		self.Text:Show();
	elseif self.Text then
		self.Text:Hide();
	end
end


---This shows item count, and legends
---@class SippyCupIconTray:Frame
SippyCup_SettingsIconTrayMixin = {};

function SippyCup_SettingsIconTrayMixin:OnLoad()
	local function CreateIconFrame()
		local obj = CreateFrame("Frame", nil, self);
		Mixin(obj, IconFrameMixin);
		obj:SetSize(24, 24);
		obj.Icon = obj:CreateTexture(nil, "OVERLAY");
		obj.Icon:SetTexture(SC.NewSettings.GetTextureFile("SettingsUI.png"));
		obj.Icon:SetAllPoints(obj);
		obj:SetScript("OnEnter", obj.OnEnter);
		obj:SetScript("OnLeave", obj.OnLeave);
		obj:EnableMouseMotion(false);
		return obj;
	end

	local function RemoveIconFrame(pool, obj)
		obj:Hide();
		obj:ClearAllPoints();
		if obj.Text then
			obj.Text:Hide();
		end
	end

	self.iconFramePool = CreateObjectPool(CreateIconFrame, RemoveIconFrame);
end

function SippyCup_SettingsIconTrayMixin:Wipe()
	self.iconFramePool:ReleaseAll();
	self.itemCountWidget = nil;
	self.activeObjects = nil;
end

function SippyCup_SettingsIconTrayMixin:SetItemCount(count)
	if count and count > 0 then
		local iconFrame = self.itemCountWidget;
		if not iconFrame then
			iconFrame = self:AcquireAndSetIconFrame(0, 832/1024, 864/1024, 0, 32/1024) -- Bag
			iconFrame.legendaType = "count";
			self.itemCountWidget = iconFrame;
		end
		iconFrame.isLegenda = nil;
		if count > 99 then
			iconFrame:SetText("99+");
		else
			iconFrame:SetText(count);
		end
	else
		if self.itemCountWidget then
			self.itemCountWidget:SetText(0);
		end
	end
end

---`left, right, top, bottom` are the texture coords
---@param uiOrder number Affect sorting.
---@param left number texCoord
---@param right number textCoord
---@param top number textCoord
---@param bottom number textCoord
---@param isLegenda boolean? True for legends. False for item count.
---@param enableMouseMotion boolean? Only the legends on the top bar respond to mouse over.
function SippyCup_SettingsIconTrayMixin:AcquireAndSetIconFrame(uiOrder, left, right, top, bottom, isLegenda, enableMouseMotion)
	if not self.activeObjects then
		self.activeObjects = {};
	end
	local iconFrame = self.iconFramePool:Acquire();
	table.insert(self.activeObjects, iconFrame);
	iconFrame.uiOrder = uiOrder;
	iconFrame.Icon:SetTexCoord(left, right, top, bottom);
	iconFrame.isLegenda = isLegenda;
	if isLegenda then
		iconFrame.Icon:SetVertexColor(173/255, 171/255, 164/255);
	else
		iconFrame.Icon:SetVertexColor(1, 1, 1);
	end
	iconFrame:Show();
	iconFrame:EnableMouseMotion(enableMouseMotion or false);
	self.orderDirty = true;
	return iconFrame;
end

---@param widgetData SippyCupItemWidgetData
function SippyCup_SettingsIconTrayMixin:SetLegenden(widgetData, enableMouseMotion)
	if widgetData.preExpiration then
		local iconFrame = self:AcquireAndSetIconFrame(1, 864/1024, 896/1024, 0, 32/1024, true, enableMouseMotion); -- Refresh
		iconFrame.legendaType = "preExpiration";

	end
	if widgetData.unrefreshable then
		local iconFrame = self:AcquireAndSetIconFrame(2, 896/1024, 928/1024, 0, 32/1024, true, enableMouseMotion); -- X
		iconFrame.legendaType = "unrefreshable";
	end
	if widgetData.stacks then
		local iconFrame = self:AcquireAndSetIconFrame(3, 928/1024, 960/1024, 0, 32/1024, true, enableMouseMotion); -- +
		iconFrame.legendaType = "stacks";
	end
	if widgetData.noAura and not widgetData.cooldownMismatch then
		local iconFrame = self:AcquireAndSetIconFrame(4, 960/1024, 992/1024, 0, 32/1024, true, enableMouseMotion); -- -
		iconFrame.legendaType = "noAura";
	end
	if widgetData.cooldownMismatch then
		local iconFrame = self:AcquireAndSetIconFrame(5, 992/1024, 1, 0, 32/1024, true, enableMouseMotion); -- ≠
		iconFrame.legendaType = "cooldownMismatch";
	end
end

local function SortFunc_IconUIOrder(l, r)
	return l.uiOrder < r.uiOrder;
end

function SippyCup_SettingsIconTrayMixin:Layout()
	if not self.activeObjects then return; end

	if self.orderDirty then
		self.orderDirty = nil;
		table.sort(self.activeObjects, SortFunc_IconUIOrder);
	end

	local totalWidth = 0;
	local extraSpacing = 0;
	for _, iconFrame in ipairs(self.activeObjects) do
		totalWidth = totalWidth + extraSpacing;
		extraSpacing = 0;
		iconFrame:SetPoint("LEFT", self, "LEFT", totalWidth, 0);
		totalWidth = totalWidth + iconFrame:GetWidth();
		-- if the previous icon has text, increase the spacing
		if iconFrame.Text and iconFrame.Text:IsShown() then
			totalWidth = totalWidth + iconFrame.Text:GetWrappedWidth();
			extraSpacing = 6;
		end
	end
	self:SetWidth(totalWidth);
end
