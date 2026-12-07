-- Copyright The Sippy Cup Authors
-- SPDX-License-Identifier: GPL-3.0-or-later


---Can be applied to SippyCupDropdownButton or SippyCupRedButton to change its style.
---@class SippyCupGreyButton:SippyCupButton
---@field Text FontString
---@field showRightArrow boolean? Only true for Filters
SippyCup_GreyButtonMixin = {};

function SippyCup_GreyButtonMixin:SetShowRightArrow(showRightArrow)
	self.showRightArrow = showRightArrow;
end

function SippyCup_GreyButtonMixin:UpdateVisual()
	if self.enabled then
		self.Text:SetTextColor(1, 0.82, 0);
	else
		self.Text:SetTextColor(0.5, 0.5, 0.5);
	end

	if self.enabled and self.down then
		--self.Text:SetPointsOffset(1.5, -1.5);
		self.Text:SetPointsOffset(1.5, -1);
	else
		--self.Text:ClearPointsOffset();
		self.Text:SetPointsOffset(0, 0.5);
	end

	if self.enabled and self.down then
		self.Left:SetTexCoord(0, 32/1024, 128/1024, 192/1024);
		self.Center:SetTexCoord(32/1024, 224/1024, 128/1024, 192/1024);
		if self.showRightArrow then
			self.Right:SetTexCoord(272/1024, 304/1024, 128/1024, 192/1024);
		else
			self.Right:SetTexCoord(224/1024, 256/1024, 128/1024, 192/1024);
		end
	elseif self.enabled and self.over then
		self.Left:SetTexCoord(0, 32/1024, 192/1024, 256/1024);
		self.Center:SetTexCoord(32/1024, 224/1024, 192/1024, 256/1024);
		if self.showRightArrow then
			self.Right:SetTexCoord(272/1024, 304/1024, 192/1024, 256/1024);
		else
			self.Right:SetTexCoord(224/1024, 256/1024, 192/1024, 256/1024);
		end
	else
		self.Left:SetTexCoord(0, 32/1024, 64/1024, 128/1024);
		self.Center:SetTexCoord(32/1024, 224/1024, 64/1024, 128/1024);
		if self.showRightArrow then
			self.Right:SetTexCoord(272/1024, 304/1024, 64/1024, 128/1024);
		else
			self.Right:SetTexCoord(224/1024, 256/1024, 64/1024, 128/1024);
		end
	end
end
