-- Copyright The Sippy Cup Authors
-- SPDX-License-Identifier: GPL-3.0-or-later

---@class SippyCupResizableButtonText:Frame
---@field Text FontString
---@field fitToText boolean?
SippyCup_ResizableButtonTextMixin = {};

local BUTTON_MIN_WIDTH = 64;

---Set button text. If button's `fitToText` is true, adjust the button width.
function SippyCup_ResizableButtonTextMixin:SetText(text)
	self.Text:SetText(text);
	if self.fitToText then
		self.Text:SetWidth(0);
		local textPadding = self:GetTextPadding();
		local textWidth = self.Text:GetUnboundedStringWidth();
		local buttonWidth = math.max(BUTTON_MIN_WIDTH, textWidth + 2 * textPadding);
		self:SetWidth(buttonWidth);
	end
end

function SippyCup_ResizableButtonTextMixin:SetFitToText(fitToText)
	self.fitToText = fitToText;
end

function SippyCup_ResizableButtonTextMixin:UpdateTextWidth()
	if self.fitToText then return; end
	local textPadding = self:GetTextPadding();
	local buttonWidth = self:GetWidth();
	self.Text:SetWidth(buttonWidth - 2 * textPadding);
end

---@param textPadding number The distance between the FontString and the button's left/right edge
function SippyCup_ResizableButtonTextMixin:SetTextPadding(textPadding)
	self.textPadding = textPadding;
end

function SippyCup_ResizableButtonTextMixin:GetTextPadding()
	return self.textPadding or 0;
end
