-- Copyright The Sippy Cup Authors
-- SPDX-License-Identifier: GPL-3.0-or-later


---@class SippyCupCheckbox:SippyCupButton
---@field CheckTexture Texture
SippyCup_CheckboxMixin = {};

function SippyCup_CheckboxMixin:OnLoad()
	self.CheckTexture:SetTexture(SC.UITemplates.TextureFile);
	self.CheckTexture:SetTexCoord(328/1024, 376/1024, 200/1024, 248/1024);
	self:SetDisabledTextures(self.CheckTexture);
	self:SetChecked(true);
end

function SippyCup_CheckboxMixin:SetChecked(checked)
	self.checked = checked;
	self.CheckTexture:SetShown(checked);
end

function SippyCup_CheckboxMixin:GetChecked()
	return self.checked;
end

function SippyCup_CheckboxMixin:UpdateVisual()
	if self.enabled and self.over then
		self.Center:SetTexCoord(320/1024, 384/1024, 128/1024, 192/1024);
	else
		self.Center:SetTexCoord(320/1024, 384/1024, 64/1024, 128/1024);
	end
end

function SippyCup_CheckboxMixin:OnClick()
	local newState = not self:GetChecked();
	self:SetChecked(newState);
	if self.data then
		if type(self.data.get) == "function" and newState ~= self.data.get() then
			self.data.set(newState, self);
			self:Refresh();
		end
	end
end

function SippyCup_CheckboxMixin:PostClick()
	if self:GetChecked() then
		PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON);
	else
		PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_OFF);
	end
end

function SippyCup_CheckboxMixin:OnEnter()
	self:ShowTooltip();
end

function SippyCup_CheckboxMixin:OnLeave()
	self:HideTooltip();
end

function SippyCup_CheckboxMixin:SetData(data)
	self.data = data;
	self:Refresh();
	SC.UITemplates.AttachTooltip(self, data.label, data.tooltip);
end

function SippyCup_CheckboxMixin:Refresh()
	if self.data and self.data.get then
		self:SetChecked(self.data.get());
		if self.data.disabled then
			self:SetEnabled(not self.data.disabled());
		end
	end
	if self.childWidget and self.childWidget.Refresh then
		self.childWidget:Refresh();
	end
end

--- "childWidget" can be disabled by this checkbox.
function SippyCup_CheckboxMixin:SetChildWidget(childWidget)
	self.childWidget = childWidget;
end

SC.UITemplates.SetWidgetInfo("checkbox", "SippyCupButton", "SippyCup_CheckboxTemplate", nil, true);

local function CreateChildWidget(checkbox, childWidgetType, parent, childWidgetData, width)
	local checkboxWidth = 24;
	local gap = 12;
	local childWidgetWidth = width - gap - checkboxWidth;
	local widget = SC.UITemplates.CreateWidgetByType(childWidgetType, parent, childWidgetData, childWidgetWidth);
	widget:SetPoint("LEFT", checkbox, "RIGHT", gap, 0);
	checkbox:SetChildWidget(widget);
	return widget;
end

local function Initializer_CheckboxSlider(checkbox, parent, data, width)
	CreateChildWidget(checkbox, "slider", parent, data.sliderData, width);
end
SC.UITemplates.SetWidgetInfo("checkbox_slider", "SippyCupButton", "SippyCup_CheckboxTemplate", Initializer_CheckboxSlider, true);

local function Initializer_CheckboxDropdown(checkbox, parent, data, width)
	CreateChildWidget(checkbox, "dropdown", parent, data.dropdownData, width);
end
SC.UITemplates.SetWidgetInfo("checkbox_dropdown", "SippyCupButton", "SippyCup_CheckboxTemplate", Initializer_CheckboxDropdown, true);
