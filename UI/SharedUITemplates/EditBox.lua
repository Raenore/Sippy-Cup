-- Copyright The Sippy Cup Authors
-- SPDX-License-Identifier: GPL-3.0-or-later


---@class SippyCupEditBoxClearButton:Button
---@field Texture Texture

local function ClearButton_OnEnter(self)
	self.Texture:SetTexCoord(256/1024, 288/1024, 32/1024, 64/1024);
end

local function ClearButton_OnLeave(self)
	self.Texture:SetTexCoord(256/1024, 288/1024, 0, 32/1024);
end

local function ClearButton_OnClick(self)
	self:GetParent():ClearText();
	PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON);
end

local function ClearButton_OnMouseDown(self)
	self.Texture:SetScale(0.9);
end

local function ClearButton_OnMouseUp(self)
	self.Texture:SetScale(1);
end


---@class SippyCupEditBox:EditBox, SippyCupThreeSliceFrame
---@field Icon Texture Magnifier, shown if needed.
---@field isSearchBox boolean? If true, run "OnSearchTextChanged" after OnTextChanged.
---@field autoSelectText boolean? If true, select all text when gaining focus.
---@field textLeftInset number
---@field textRightInset number
---@field Instructions FontString Shown if box is empty.
---@field ClearButton SippyCupEditBoxClearButton
SippyCup_EditBoxMixin = CreateFromMixins(SippyCup_ThreeSliceFrameMixin);

function SippyCup_EditBoxMixin:OnLoad()
	SippyCup_ThreeSliceFrameMixin.OnLoad(self);
	self.Left:SetTexCoord(0, 32/1024, 0, 64/1024);
	self.Center:SetTexCoord(32/1024, 224/1024, 0, 64/1024);
	self.Right:SetTexCoord(224/1024, 256/1024, 0, 64/1024);
	self.Icon:SetTexture(SC.UITemplates.TextureFile);
	self.Icon:SetTexCoord(304/1024, 336/1024, 0, 32/1024);
	self.Icon:SetVertexColor(0.5, 0.5, 0.5);
	self.Icon:SetShown(self.isSearchBox);

	self.ClearButton.Texture:SetTexture(SC.UITemplates.TextureFile);
	self.ClearButton:SetScript("OnEnter", ClearButton_OnEnter);
	self.ClearButton:SetScript("OnLeave", ClearButton_OnLeave);
	self.ClearButton:SetScript("OnClick", ClearButton_OnClick);
	self.ClearButton:SetScript("OnMouseDown", ClearButton_OnMouseDown);
	self.ClearButton:SetScript("OnMouseUp", ClearButton_OnMouseUp);
	ClearButton_OnLeave(self.ClearButton);

	self:SetTextInsets(self.textLeftInset, self.textRightInset, 0, 0);
	self.Instructions:ClearAllPoints();
	self.Instructions:SetPoint("LEFT", self, "LEFT", self.textLeftInset, 0);
	self.Instructions:SetPoint("RIGHT", self, "RIGHT", -self.textRightInset, 0);
end

function SippyCup_EditBoxMixin:ClearText()
	self:SetText("");
end

function SippyCup_EditBoxMixin:OnEditFocusGained()
	if self.autoSelectText then
		self:HighlightText();
	end
end

function SippyCup_EditBoxMixin:OnEditFocusLost()
	self:ClearHighlightText();
end

function SippyCup_EditBoxMixin:OnEscapePressed()
	self:ClearFocus();
end

function SippyCup_EditBoxMixin:OnEnterPressed()
	self:ClearFocus();
end

function SippyCup_EditBoxMixin:OnTextChanged(userInput)
	if self:HasText() then
		self.Instructions:Hide();
		self.ClearButton:Show();
		self.Icon:SetVertexColor(0.8, 0.8, 0.8);
	else
		self.Instructions:Show();
		self.ClearButton:Hide();
		self.Icon:SetVertexColor(0.5, 0.5, 0.5);
	end

	if self.isSearchBox then
		if self:HasText() then
			-- Search after delay
			self:RequestUpdate();
		else
			-- Run the callback immediately if the searchbox is empty
			self.t = nil;
			self:SetScript("OnUpdate", nil);
			self:OnSearchTextChanged();
		end
	else
		self:OnTextChangedCallback(userInput);
	end
end

function SippyCup_EditBoxMixin:RequestUpdate()
	self.t = 0;
	self:SetScript("OnUpdate", self.OnUpdate);
end

function SippyCup_EditBoxMixin:OnUpdate(elapsed)
	self.t = self.t + elapsed;
	if self.t >= 0.1 then
		self.t = nil;
		self:SetScript("OnUpdate", nil);
		if self.isSearchBox then
			self:OnSearchTextChanged();
		end
	end
end

function SippyCup_EditBoxMixin:OnTextChangedCallback(userInput)
	-- Override
end

function SippyCup_EditBoxMixin:OnSearchTextChanged()
	-- Override
end

SC.UITemplates.SetWidgetInfo("editbox", "EditBox", "SippyCup_EditBoxTemplate");
SC.UITemplates.SetWidgetInfo("searchbox", "EditBox", "SippyCup_SearchBoxTemplate");
