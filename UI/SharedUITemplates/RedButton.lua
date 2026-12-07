-- Copyright The Sippy Cup Authors
-- SPDX-License-Identifier: GPL-3.0-or-later


---@class SippyCupRedButton:SippyCupResizableButtonText, SippyCupButton
---@field Text FontString
SippyCup_RedButtonMixin = {};

function SippyCup_RedButtonMixin:OnLoad()
	self:SetDisabledColor(0.75);
end

function SippyCup_RedButtonMixin:UpdateVisual()
	if self.enabled then
		if self.over then
			self.Text:SetTextColor(1, 1, 1);
		else
			self.Text:SetTextColor(1, 0.82, 0);
		end
	else
		self.Text:SetTextColor(0.5, 0.5, 0.5);
	end

	if self.enabled and self.down then
		--self.Text:SetPointsOffset(1.5, -1.5);
		self.Text:SetPointsOffset(1.5, -0.5);
	else
		--self.Text:ClearPointsOffset();
		self.Text:SetPointsOffset(0, 1);
	end

	if self.enabled and self.down then
		if self.over then
			self.Left:SetTexCoord(0, 32/1024, 640/1024, 704/1024);
			self.Center:SetTexCoord(32/1024, 224/1024, 640/1024, 704/1024);
			self.Right:SetTexCoord(224/1024, 256/1024, 640/1024, 704/1024);
		else
			self.Left:SetTexCoord(0, 32/1024, 512/1024, 576/1024);
			self.Center:SetTexCoord(32/1024, 224/1024, 512/1024, 576/1024);
			self.Right:SetTexCoord(224/1024, 256/1024, 512/1024, 576/1024);
		end
	elseif self.enabled and self.over then
		self.Left:SetTexCoord(0, 32/1024, 576/1024, 640/1024);
		self.Center:SetTexCoord(32/1024, 224/1024, 576/1024, 640/1024);
		self.Right:SetTexCoord(224/1024, 256/1024, 576/1024, 640/1024);
	else
		self.Left:SetTexCoord(0, 32/1024, 448/1024, 512/1024);
		self.Center:SetTexCoord(32/1024, 224/1024, 448/1024, 512/1024);
		self.Right:SetTexCoord(224/1024, 256/1024, 448/1024, 512/1024);
	end
end

function SippyCup_RedButtonMixin:OnClick(button)
	if self.data and self.data.func then
		self.data.func(self, button);
		self:Refresh();
	end
end

function SippyCup_RedButtonMixin:PostClick()
	PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON);
end

function SippyCup_RedButtonMixin:OnEnter()
	self:ShowTooltip();
end

function SippyCup_RedButtonMixin:OnLeave()
	self:HideTooltip();
end

function SippyCup_RedButtonMixin:SetData(data)
	self.data = data;
	self:SetText(data.label);
	self:Refresh();
	SC.UITemplates.AttachTooltip(self, data.label, data.tooltip);
end

function SippyCup_RedButtonMixin:Refresh()
	if self.data then
		local disabled = self.data.disabled and self.data.disabled() or false;
		self:SetEnabled(not disabled);
	end
end

SC.UITemplates.SetWidgetInfo("button", "SippyCupButton", "SippyCup_RedButtonTemplate");
SC.UITemplates.SetWidgetInfo("redbutton", "SippyCupButton", "SippyCup_RedButtonTemplate");
