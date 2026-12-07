-- Copyright The Sippy Cup Authors
-- SPDX-License-Identifier: GPL-3.0-or-later

---@class SippyCupUITemplates
local UITemplates = {};
SC.UITemplates = UITemplates;

UITemplates.TextureFile = "Interface/AddOns/SippyCup/Resources/Settings/SharedUITemplates.png";


local Pips = {};

function UITemplates.CreateNewPip(parent)
	local newPip = parent:CreateTexture(nil, "OVERLAY");
	newPip:SetSize(16, 16);
	newPip:SetTexture(UITemplates.TextureFile);
	newPip:SetTexCoord(368/1024, 400/1024, 0, 32/1024);
	table.insert(Pips, newPip);
	return newPip;
end

---Show/Hide all existed pips.
function UITemplates.SetAllPipsShown(showNewPip)
	for _, newPip in ipairs(Pips) do
		newPip:SetShown(showNewPip);
	end
end


---Attaches a standard settings tooltip to a widget.
---@param frame frame|SippyCupButton|SippyCupSlider
---@param title string
---@param tooltip string|function
---@param anchorFrame frame|SippyCupButton|SippyCupSlider?
---@param anchor string?
---@param isFocused function?
---@param wrap boolean?
function UITemplates.AttachTooltip(frame, title, tooltip, anchorFrame, anchor, isFocused, wrap)
	if not (title and tooltip) then return; end
	anchor = anchor or "ANCHOR_RIGHT";
	local target = anchorFrame or frame;

	frame.ShowTooltip = function()
		local tooltipText;
		if type(tooltip) == "function" then
			tooltipText = tooltip();
		else
			tooltipText = tooltip;
		end
		if tooltipText then
			GameTooltip:SetOwner(target, anchor);
			GameTooltip:SetText(title, WHITE_FONT_COLOR:GetRGB());
			GameTooltip:AddLine(tooltipText, nil, nil, nil, wrap ~= false);
			GameTooltip:Show();
		end
	end;

	frame.HideTooltip = function()
		if isFocused and isFocused() then return; end
		GameTooltip:Hide();
	end;
end


---@alias SippyCupWidgetType
---| "button"
---| "checkbox"
---| "checkbox_dropdown" checkbox + dropdown
---| "checkbox_slider" checkbox + slider
---| "dropdown"
---| "editbox"
---| "filter"
---| "redbutton" same as button
---| "searchbox"
---| "slider"


local WidgetInfo = {
	-- [widgetType] = {frameType = string, template = string, initializer = function?, hasFixedWidth = boolean?}
};

---Assign widget/template info so we can later create them by `UITemplates.CreateWidgetByType`.
---@param widgetType SippyCupWidgetType
---@param frameType string
---@param template string
---@param initializer function?
---@param hasFixedWidth boolean? If true, don't change the widget width. Example: Checkbox.
function UITemplates.SetWidgetInfo(widgetType, frameType, template, initializer, hasFixedWidth)
	if WidgetInfo[widgetType] then
		SC.Utils.Write(string.format("UITemplates.SetWidgetInfo failed. %s already exists.", widgetType));
		return;
	end
	WidgetInfo[widgetType] = {
		frameType = frameType,
		template = template,
		initializer = initializer,
		hasFixedWidth = hasFixedWidth,
	};
end

---@param widgetType SippyCupWidgetType
---@param parent frame
---@param data table?
---@param width number? Adjust widget width.
function UITemplates.CreateWidgetByType(widgetType, parent, data, width)
	local info = WidgetInfo[widgetType];
	if info then
		local widget = CreateFrame(info.frameType, nil, parent, info.template);
		if width and widget.SetWidth and not info.hasFixedWidth then
			widget:SetWidth(width);
		end
		if info.initializer then
			info.initializer(widget, parent, data, width);
		end
		if data and widget.SetData then
			widget:SetData(data);
		end
		return widget;
	else
		SC.Utils.Write(string.format("UITemplates.CreateWidgetByType failed. %s doesn't exist.", widgetType));
	end
end
