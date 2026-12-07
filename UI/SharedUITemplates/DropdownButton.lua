-- Copyright The Sippy Cup Authors
-- SPDX-License-Identifier: GPL-3.0-or-later


---@class SippyCupDropdownResetButton:Button
---@field Texture Texture

local function ResetButton_OnEnter(self)
	self.Texture:SetTexCoord(336/1024, 368/1024, 32/1024, 64/1024);
end

local function ResetButton_OnLeave(self)
	self.Texture:SetTexCoord(304/1024, 336/1024, 32/1024, 64/1024);
end

local function ResetButton_OnMouseDown(self)
	self.Texture:SetScale(0.9);
end

local function ResetButton_OnMouseUp(self)
	self.Texture:SetScale(1);
end

local function ResetButton_PostClick(self)
	PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON);
end

---@class SippyCupDropdownButton:SippyCupResizableButtonText, SippyCupButton
---@field style "grey"? Currently only filteres use this style
---@field isFilter boolean?
---@field Text FontString
---@field ResetButton SippyCupDropdownResetButton
---@field OverrideText function From DropdownSelectionTextMixin
---@field SetMenuOpen function From DropdownButtonMixin
---@field IsMenuOpen function From DropdownButtonMixin
---@field SetupMenu function from DropdownButtonMixin
SippyCup_DropdownButtonMixin = CreateFromMixins(DropdownButtonMixin, ButtonStateBehaviorMixin, SippyCup_ButtonIntrinsicMixin, SippyCup_ResizableButtonTextMixin, DropdownSelectionTextMixin);

function SippyCup_DropdownButtonMixin:OnLoad()
	self.Text:ClearAllPoints();
	if self.style == "grey" or self.isFilter then
		SippyCup_GreyButtonMixin.SetShowRightArrow(self, self.isFilter);
		local textPadding;
		if self.isFilter then
			textPadding = 12;
			self:OverrideText(FILTER);
			if self.ResetButton then
				self.ResetButton:SetScript("OnEnter", ResetButton_OnEnter);
				self.ResetButton:SetScript("OnLeave", ResetButton_OnLeave);
				self.ResetButton:SetScript("OnMouseDown", ResetButton_OnMouseDown);
				self.ResetButton:SetScript("OnMouseUp", ResetButton_OnMouseUp);
				self.ResetButton:SetScript("PostClick", ResetButton_PostClick);
				self.ResetButton.Texture:SetTexture(SC.UITemplates.TextureFile);
				ResetButton_OnLeave(self.ResetButton);
			end
		else
			textPadding = 8;
		end
		self.Text:SetPoint("CENTER", self, "CENTER", 0, 0);
		self.Text:SetJustifyH("CENTER");
		self:SetTextPadding(textPadding);
		self:UpdateTextWidth();
		self.UpdateVisual = SippyCup_GreyButtonMixin.UpdateVisual;
		self:UpdateVisual();
	else
		self.Text:SetPoint("LEFT", self, "LEFT", 8, 0);
		self.Text:SetPoint("RIGHT", self, "RIGHT", -24, 0);
		self.Text:SetJustifyH("LEFT");
		self.Right:SetSize(36, 48);
	end

	DropdownButtonMixin.OnLoad_Intrinsic(self);
	DropdownSelectionTextMixin.OnLoad(self);
end

function SippyCup_DropdownButtonMixin:UpdateVisual()
	if self.enabled and self.over and not self.down then
		self.Left:SetTexCoord(0, 32/1024, 320/1024, 384/1024);
		self.Center:SetTexCoord(32/1024, 208/1024, 320/1024, 384/1024);
		self.Right:SetTexCoord(208/1024, 256/1024, 320/1024, 384/1024);
	else
		self.Left:SetTexCoord(0, 32/1024, 256/1024, 320/1024);
		self.Center:SetTexCoord(32/1024, 208/1024, 256/1024, 320/1024);
		if self.enabled and self.down then
			self.Right:SetTexCoord(272/1024, 320/1024, 256/1024, 320/1024);
		else
			self.Right:SetTexCoord(208/1024, 256/1024, 256/1024, 320/1024);
		end
	end

	if self.enabled then
		self.Text:SetTextColor(1, 1, 1);
	else
		self.Text:SetTextColor(0.5, 0.5, 0.5);
	end
end

function SippyCup_DropdownButtonMixin:OnMouseDown()
	self:SetMenuOpen(not self:IsMenuOpen());
end

function SippyCup_DropdownButtonMixin:OnEnter()
	if self.useOptionTooltip then
		self:ShowTooltip();
	else
		self:ShowDefaultTooltip();
	end
end

function SippyCup_DropdownButtonMixin:OnLeave()
	if self.useOptionTooltip then
		self:HideTooltip();
	else
		GameTooltip:Hide();
	end
end

function SippyCup_DropdownButtonMixin:ShowDefaultTooltip()
	local isDisabled = not self:IsEnabled();
	local tooltipText = isDisabled and self.disabledTooltip;
	if tooltipText then
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT");
		local r, g, b;
		if isDisabled then
			r, g, b = 1, 0.125, 0.125;
		else
			r, g, b = 1, 0.82, 0;
		end
		GameTooltip:SetText(self.Text:GetText(), 1, 1, 1, 1, true);
		GameTooltip:AddLine(tooltipText, r, g, b, true);
		GameTooltip:Show();
	elseif self.Text:IsTruncated() then
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT");
		GameTooltip:SetText(self.Text:GetText(), 1, 1, 1, 1, true);
		GameTooltip:Show();
	end
end

---@param disabledTooltip string? Tooltip Text when the button is disabled.
function SippyCup_DropdownButtonMixin:SetDisabledTooltip(disabledTooltip)
	self.disabledTooltip = disabledTooltip;
end

function SippyCup_DropdownButtonMixin:ShowTooltip()
	-- Override by option data
end

function SippyCup_DropdownButtonMixin:HideTooltip()
	-- Override by option data
end


SC.UITemplates.SetWidgetInfo("dropdown", "SippyCupButton", "SippyCup_DropdownButtonTemplate");
SC.UITemplates.SetWidgetInfo("filter", "SippyCupButton", "SippyCup_FilterButtonTemplate");
