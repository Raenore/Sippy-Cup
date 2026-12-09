-- Copyright The Sippy Cup Authors
-- SPDX-License-Identifier: GPL-3.0-or-later


local NewSettings = SC.NewSettings;
local DragController = NewSettings.DragController;
local RoundToStep = SC.Utils.RoundToStep;


---This is the icon and border
---@class SippyCupIconFrame:Frame
---@field Border Texture
---@field BorderHighlight Texture
---@field Background Texture
---@field Icon Texture
---@field IconMask Texture
SippyCup_SettingsItemIconMixin = {};

function SippyCup_SettingsItemIconMixin:OnLoad()
	self.Border:SetTexture(NewSettings.GetTextureFile("SettingsUI.png"));
	self.BorderHighlight:SetTexture(NewSettings.GetTextureFile("SettingsUI.png"));
	self.Background:SetTexture(NewSettings.GetTextureFile("SettingsUI.png"));
	self:SetShapeSquare();
end

function SippyCup_SettingsItemIconMixin:SetShapeCircle()
	self.isCircle = true;
	self.Border:SetTexCoord(96/1024, 192/1024, 0, 96/1024);
	self.BorderHighlight:SetTexCoord(96/1024, 192/1024, 288/1024, 384/1024);
	self.Background:SetTexCoord(288/1024, 384/1024, 0, 96/1024);
	self.IconMask:SetTexture(NewSettings.GetTextureFile("IconMask-Circle"));
end

function SippyCup_SettingsItemIconMixin:SetShapeSquare()
	self.isCircle = false;
	self.Border:SetTexCoord(0, 96/1024, 0, 96/1024);
	self.BorderHighlight:SetTexCoord(0, 96/1024, 288/1024, 384/1024);
	self.Background:SetTexCoord(192/1024, 288/1024, 0, 96/1024);
	self.IconMask:SetTexture(NewSettings.GetTextureFile("IconMask-Square"));
end

function SippyCup_SettingsItemIconMixin:SetIcon(icon)
	self.Icon:SetTexture(icon);
end

function SippyCup_SettingsItemIconMixin:SetVisualNotOwned()
	self.Icon:SetDesaturation(1);
	self.Icon:SetVertexColor(0.4, 0.4, 0.4);
	if self.isCircle then
		self.Border:SetTexCoord(96/1024, 192/1024, 192/1024, 288/1024);
	else
		self.Border:SetTexCoord(0, 96/1024, 192/1024, 288/1024);
	end
end

function SippyCup_SettingsItemIconMixin:SetVisualDisabled()
	self.Icon:SetDesaturation(0);
	self.Icon:SetVertexColor(1, 1, 1);
	if self.isCircle then
		self.Border:SetTexCoord(96/1024, 192/1024, 0, 96/1024);
	else
		self.Border:SetTexCoord(0, 96/1024, 0, 96/1024);
	end
end

function SippyCup_SettingsItemIconMixin:SetVisualEnabled()
	self.Icon:SetDesaturation(0);
	self.Icon:SetVertexColor(1, 1, 1);
	if self.isCircle then
		self.Border:SetTexCoord(96/1024, 192/1024, 96/1024, 192/1024);
	else
		self.Border:SetTexCoord(0, 96/1024, 96/1024, 192/1024);
	end
end

function SippyCup_SettingsItemIconMixin:OnUpdate_FadeHighlight(elapsed)
	self.finished = nil;
	if self.delta > 0 then
		self.alpha = self.alpha + 8 * elapsed;
		if self.alpha >= 1 then
			self.alpha = 1;
			self.finished = true;
		end
	else
		self.alpha = self.alpha - 5 * elapsed;
		if self.alpha <= 0 then
			self.alpha = 0;
			self.finished = true;
		end
	end
	if self.finished then
		self:SetScript("OnUpdate", nil);
	end
	self.BorderHighlight:SetAlpha(self.alpha);
end

function SippyCup_SettingsItemIconMixin:ShowBorderHighlight()
	self.alpha = self.BorderHighlight:GetAlpha();
	self.delta = 1;
	self:SetScript("OnUpdate", self.OnUpdate_FadeHighlight);
end

function SippyCup_SettingsItemIconMixin:HideBorderHighlight(noFadeOut)
	self.alpha = self.BorderHighlight:GetAlpha();
	self.delta = -1;
	if noFadeOut then
		self.alpha = 0;
		self.BorderHighlight:SetAlpha(0);
		self:SetScript("OnUpdate", nil);
	else
		self:SetScript("OnUpdate", self.OnUpdate_FadeHighlight);
	end
end


---Show a highlight when the cursor approach the slider track,
---hinting where the value will land when clicking the slider.
local TrackHighlight;

local function TrackHighlight_Hide(noFadeOut)
	if TrackHighlight and TrackHighlight:IsShown() then
		if noFadeOut then
			TrackHighlight:Hide();
		else
			TrackHighlight:FadeOut();
		end
	end
end

local function TrackHighlight_Show(itemFrame)
	if not TrackHighlight then
		-- Initialize
		TrackHighlight = CreateFrame("Frame", nil, itemFrame);
		--TrackHighlight:SetUsingParentLevel(true);
		TrackHighlight:SetSize(144, 24);
		local textureSubLevel = 1;

		local Texture = TrackHighlight:CreateTexture(nil, "OVERLAY", nil, textureSubLevel);
		Texture:SetAllPoints(TrackHighlight);
		Texture:SetBlendMode("ADD");
		Texture:SetTexture(NewSettings.GetTextureFile("SettingsUI.png"));
		Texture:SetTexCoord(384/1024, 576/1024, 112/1024, 144/1024);

		local Mask = TrackHighlight:CreateMaskTexture(nil, "OVERLAY", nil, textureSubLevel);
		Mask:SetTexture(NewSettings.GetTextureFile("Mask-TrackHighlight"), "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE");
		Mask:SetSize(24, 24);
		Mask:SetPoint("CENTER", TrackHighlight, "CENTER", 0, 0);
		Texture:AddMaskTexture(Mask);

		local fadeInMultiplier = 8;
		local fadeOutMultiplier = 5;
		local range = 60;
		local GetCursorPosition = GetCursorPosition;

		function TrackHighlight:OnUpdate_FollowCursor(elapsed)
			self.x = GetCursorPosition() / self.scale;
			self.offset = self.x - self.x0;
			if self.offset > range then
				self.offset = range;
				if self.valuePercentage and self.valuePercentage >= 1 then
					self.targetAlpha = 0;
				else
					self.targetAlpha = 1;
				end
			elseif self.offset < -range then
				self.offset = -range;
				if self.valuePercentage and self.valuePercentage <= 0 then
					self.targetAlpha = 0;
				else
					self.targetAlpha = 1;
				end
			else
				self.targetAlpha = 1;
			end
			if self.alpha < self.targetAlpha then
				self.alpha = self.alpha + fadeInMultiplier * elapsed;
				if self.alpha > self.targetAlpha then
					self.alpha = self.targetAlpha;
				end
			elseif self.alpha > self.targetAlpha then
				self.alpha = self.alpha - fadeOutMultiplier * elapsed;
				if self.alpha < self.targetAlpha then
					self.alpha = self.targetAlpha;
				end
			end
			self:SetAlpha(self.alpha);
			Mask:SetPoint("CENTER", self, "CENTER", self.offset, 0);
		end

		function TrackHighlight:OnUpdate_FadeOut(elapsed)
			self.alpha = self.alpha - fadeOutMultiplier * elapsed;
			if self.alpha <= 0 then
				self.alpha = 0;
				self:SetScript("OnUpdate", nil);
				self:Hide();
			end
			self:SetAlpha(self.alpha);
		end

		function TrackHighlight:FadeOut()
			self.alpha = self:GetAlpha();
			self:SetScript("OnUpdate", self.OnUpdate_FadeOut);
		end

		function TrackHighlight:SnapshotValues()
			self.alpha = self:GetAlpha();
			self.x0 = self:GetCenter();
			self.scale = self:GetEffectiveScale();
		end

		TrackHighlight:SetScript("OnHide", function(self)
			self:Hide();
			self:SetAlpha(0);
			self:SetScript("OnUpdate", nil);
			self:ClearAllPoints();
		end);
		TrackHighlight:Hide();
	end

	TrackHighlight:ClearAllPoints();
	TrackHighlight:SetParent(itemFrame);
	TrackHighlight:SetPoint("CENTER", itemFrame.Track, "CENTER", 0, 0);
	TrackHighlight:SnapshotValues();
	TrackHighlight.valuePercentage = itemFrame.valuePercentage;
	TrackHighlight.targetAlpha = 1;
	TrackHighlight:SetScript("OnUpdate", TrackHighlight.OnUpdate_FollowCursor);
	TrackHighlight:Show();
end


---This is the icon, track, and name
---@class SippyCupItemFrame:Frame
---@field backGlowAlpha number The alpha of the BackGlow texture (hinting the item is enabled)
---@field IconFrame SippyCupIconFrame
---@field IconTray SippyCupIconTray
---@field ClickableArea Button
---@field Occlusion Frame
---@field Track Texture
---@field BackGlow Texture
---@field Fill Texture
---@field FillMask MaskTexture
---@field StackText FontString
---@field Name FontString
SippyCup_SettingsItemFrameMixin = {};

function SippyCup_SettingsItemFrameMixin:OnLoad()
	self.backGlowAlpha = 0.15;

	self:SetSize(216, 84);
	self.Track:SetTexture(NewSettings.GetTextureFile("SettingsUI.png"));
	self.Track:SetPoint("CENTER", self, "BOTTOM", 0, 21);

	self.IconTray:SetPoint("TOP", self, "TOP", 0, -12);
	self.Occlusion.GreyTexture:SetTexture(NewSettings.GetTextureFile("FrameBackground-Center.png"));
	self.BackGlow:SetTexture(NewSettings.GetTextureFile("BackGlow.png"));
	self.Fill:SetTexture(NewSettings.GetTextureFile("SettingsUI.png"));
	self.Fill:SetSize(144, 12);
	self.Fill:SetTexCoord(384/1024, 576/1024, 96/1024, 112/1024);
	self.FillMask:SetTexture(NewSettings.GetTextureFile("Mask-Empty"), "CLAMPTOBLACK", "CLAMPTOBLACK");
	self:SetModeCheckbox();

	---@type SippyCupIconFrame
	self.IconFrame:SetScript("OnEnter", function()
		self:OnMouseMotionChanged();
	end);

	self.IconFrame:SetScript("OnLeave", function()
		self:OnMouseMotionChanged();
	end);

	self.ClickableArea:SetScript("OnEnter", function()
		self:OnEnter();
	end);

	self.ClickableArea:SetScript("OnLeave", function()
		self:OnLeave();
	end);

	local baseFrameLevel = self:GetFrameLevel();
	self.IconFrame:SetFrameLevel(baseFrameLevel + 3);
	self.ClickableArea:SetFrameLevel(baseFrameLevel + 1);
end

function SippyCup_SettingsItemFrameMixin:SetModeCheckbox()
	if self.isCheckbox == true then return; end
	self.isCheckbox = true;
	self.isSlider = nil;
	self.Fill:Hide();
	self.StackText:Hide();
	self.Track:SetSize(96, 36);
	self.Track:SetTexCoord(384/1024, 512/1024, 0, 48/1024);
	self:SetChecked(false);

	self.ClickableArea:SetWidth(120);
	self.ClickableArea:SetScript("OnClick", function(_, button)
		self:OnClick(button);
	end);
	self.ClickableArea:SetScript("OnMouseDown", nil);

	self.IconFrame:SetShapeSquare();
	self.IconFrame:SetScript("OnClick", function(_, button)
		self:OnClick(button);
	end);
	self.IconFrame:SetScript("OnMouseDown", nil);
end

function SippyCup_SettingsItemFrameMixin:SetChecked(checked)
	if not self.isCheckbox then return; end
	self.isChecked = checked;
	self.IconFrame:ClearAllPoints();
	if checked then
		self.IconFrame:SetPoint("CENTER", self.Track, "CENTER", 15, 0);
		self.BackGlow:Show();
		self.BackGlow:SetAlpha(self.backGlowAlpha);
	else
		self.IconFrame:SetPoint("CENTER", self.Track, "CENTER", -15, 0);
		self.BackGlow:Hide();
	end
end

function SippyCup_SettingsItemFrameMixin:SetModeSlider()
	if self.isSlider == true then return; end
	self.isCheckbox = nil;
	self.isSlider = true;
	self.Fill:Show();
	self.StackText:Show();
	self.Track:SetSize(144, 36);
	self.Track:SetTexCoord(384/1024, 576/1024, 48/1024, 96/1024);
	self:SetSliderValue(0);

	self.ClickableArea:SetWidth(180);
	self.ClickableArea:SetScript("OnClick", nil);
	self.ClickableArea:SetScript("OnMouseDown", function(_, button)
		if self.clickable and button == "LeftButton" then
			self:OnClick();
			DragController:SetOwningWidget(self, self.IconFrame);
			DragController:PreDrag();
		end
	end);

	self.IconFrame:SetShapeCircle();
	self.IconFrame:SetScript("OnClick", nil);
	self.IconFrame:SetScript("OnMouseDown", function(_, button)
		if self.clickable and button == "LeftButton" then
			DragController:SetOwningWidget(self, self.IconFrame);
			DragController:PreDrag();
		end
	end);
end

---@param value number
---@param ignoreStepForPosition boolean? If true, the Icon's position ignore slider step (moving smoothly).
---@param fromMouseDragging boolean? True if the value changed because user is dragging it.
function SippyCup_SettingsItemFrameMixin:SetSliderValue(value, ignoreStepForPosition, fromMouseDragging)
	local effectiveValue = RoundToStep(value, 1);

	local percentage;

	if self.maxVal and self.maxVal > 0 then
		if ignoreStepForPosition then
			percentage = value / self.maxVal;
		else
			percentage = effectiveValue / self.maxVal;
		end
		if percentage < 0 then
			percentage = 0;
			value = 0;
			effectiveValue = 0;
		elseif percentage > 1 then
			percentage = 1;
			value = self.maxVal;
			effectiveValue = self.maxVal;
		end
	else
		percentage = 0;
	end

	if self.effectiveValue ~= effectiveValue then
		self.effectiveValue = effectiveValue;
		if fromMouseDragging then
			if effectiveValue <= 0 then
				PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_OFF);
			else
				PlaySound(SOUNDKIT.SCROLLBAR_STEP);
			end
		end
	end

	self.valuePercentage = percentage;
	self.IconFrame:SetPoint("CENTER", self.Track, "CENTER", -39 + 78 * percentage, 0);
	self.StackText:SetText(effectiveValue);

	self.BackGlow:SetShown(effectiveValue > 0);
	local alphaMultiplier = percentage / 0.5;
	if alphaMultiplier > 1 then
		alphaMultiplier = 1;
	end
	self.BackGlow:SetAlpha(self.backGlowAlpha * alphaMultiplier);

	if effectiveValue > 0 then
		self.StackText:SetTextColor(0.88, 0.88, 0.88);
	else
		self.StackText:SetTextColor(0.5, 0.5, 0.5);
	end
end

function SippyCup_SettingsItemFrameMixin:GetSliderRealValue()
	local val = self.get and self.get() or 0;
	if type(val) ~= "number" then
		val = 0;
	end
	return val;
end

function SippyCup_SettingsItemFrameMixin:GetSliderEffectiveValuePerUnit()
	if self.maxVal and self.maxVal > 0 then
		return self.maxVal / 78;
	else
		return 0;
	end
end

function SippyCup_SettingsItemFrameMixin:CommitSliderValue()
	if self.isSlider and self.set and self.effectiveValue then
		self.set(self.effectiveValue);
		if self.effectiveValue > 0 then
			self:SetVisualEnabled();
		else
			self:SetVisualDisabled();
		end
	end
end

---@param widgetData SippyCupItemWidgetData
function SippyCup_SettingsItemFrameMixin:SetOption(widgetData)
	local itemID = widgetData.itemID;

	if type(itemID) == "table" then
		itemID = itemID[1];
	end

	local icon, name;
	self.firstItemID = itemID;

	if widgetData.label then
		icon = widgetData.icon;
		name = widgetData.label;
	else
		icon = 134400;
		name = "Unknown";
	end

	if widgetData.type == "slider" then
		self:SetModeSlider();
		self.maxVal = widgetData.max;
	else
		self:SetModeCheckbox();
		self.maxVal = nil;
	end

	self.IconFrame:SetIcon(icon);
	self.Name:SetText(name);

	self.get = widgetData.get;
	self.set = widgetData.set;
	self.optionType = widgetData.dataType;
	self.IconTray:Wipe();
	self.IconTray:SetLegenden(widgetData);
	self:RefreshState();
	self.IconTray:Layout();
end

function SippyCup_SettingsItemFrameMixin:RefreshCollected()
	local clickable;
	local playerHasItem;
	if self.firstItemID then
		if self.optionType == SC.Options.Type.TOY then
			playerHasItem = PlayerHasToy(self.firstItemID);
			clickable = playerHasItem;
		else
			clickable = true;
			local itemCount = C_Item.GetItemCount(self.firstItemID);
			playerHasItem = itemCount > 0;
			self.IconTray:SetItemCount(itemCount);
			self.IconTray:Layout();
		end
	else
		clickable = false;
		playerHasItem = false;
	end
	self.clickable = clickable;
	self.playerHasItem = playerHasItem;
end

function SippyCup_SettingsItemFrameMixin:RefreshState()
	self:RefreshCollected();
	if self.clickable then
		if self.get then
			if self.isCheckbox then
				local checked = self.get();
				if checked then
					self:SetVisualEnabled();
				else
					self:SetVisualDisabled();
				end
			elseif self.isSlider then
				local val = self.get() or 0;
				self:SetSliderValue(val);
				if val > 0 then
					self:SetVisualEnabled();
				else
					self:SetVisualDisabled();
				end
			end
		end
	else
		self:SetVisualNotOwned();
	end
end

function SippyCup_SettingsItemFrameMixin:SetVisualNotOwned()
	self.IconFrame:SetVisualNotOwned();
	self.Track:SetVertexColor(0.8, 0.8, 0.8);
	self.Name:SetTextColor(0.6, 0.6, 0.6);
	self.Occlusion:Show();
	self:SetChecked(false);
end

function SippyCup_SettingsItemFrameMixin:SetVisualEnabled()
	self.IconFrame:SetVisualEnabled();
	self.Track:SetVertexColor(1, 1, 1);
	self.Name:SetTextColor(1, 1, 1);
	self.Occlusion:Hide();
	self:SetChecked(true);
end

function SippyCup_SettingsItemFrameMixin:SetVisualDisabled()
	self.IconFrame:SetVisualDisabled();
	self.Track:SetVertexColor(1, 1, 1);
	self.Name:SetTextColor(0.72, 0.72, 0.72);
	self.Occlusion:Hide();
	self:SetChecked(false);
end

function SippyCup_SettingsItemFrameMixin:OnEnter()
	if not self.firstItemID then return; end
	GameTooltip:SetOwner(self.ClickableArea, "ANCHOR_RIGHT");
	--GameTooltip:SetItemByID(self.firstItemID); -- This one shows sell price
	local hideVendorPrice = true;
	GameTooltip:SetHyperlink("item:"..self.firstItemID, nil, nil, hideVendorPrice);
	if self.clickable then
		SC.Utils.AppendTooltip(GameTooltip, function(tooltip)
			tooltip:AddBlankLine();
			if self.isCheckbox then
				tooltip:AddLine(SC.Localization.INSTRUCTION_CLICK_TO_TOGGLE_REMINDER, 0, 0.8, 1);
			elseif self.isSlider then
				tooltip:AddLine(SC.Localization.INSTRUCTION_CLICK_TO_CHANGE_STACK, 0, 0.8, 1);
			else
				return;
			end
			return true;
		end);
	end
	self:ShowHoverWidgets(true);
	self:OnMouseMotionChanged();
end

function SippyCup_SettingsItemFrameMixin:OnLeave()
	GameTooltip:Hide();
	self:ShowHoverWidgets(false);
	self:OnMouseMotionChanged();
end

function SippyCup_SettingsItemFrameMixin:ShowHoverWidgets(show)
	if show and self.isSlider then

	else

	end
end

function SippyCup_SettingsItemFrameMixin:OnMouseMotionChanged()
	if self.clickable then
		if self.isCheckbox then
			if self.ClickableArea:IsMouseMotionFocus() or self.IconFrame:IsMouseMotionFocus() then
				self.IconFrame:ShowBorderHighlight();
			else
				self.IconFrame:HideBorderHighlight();
			end
			TrackHighlight_Hide(true);
		elseif self.isSlider then
			if self.IconFrame:IsMouseMotionFocus() or DragController:IsDraggingObject(self.IconFrame) then
				self.IconFrame:ShowBorderHighlight();
				TrackHighlight_Hide();
			elseif self.ClickableArea:IsMouseMotionFocus() then
				self.IconFrame:HideBorderHighlight();
				TrackHighlight_Show(self);
			else
				self.IconFrame:HideBorderHighlight();
				TrackHighlight_Hide();
			end
		end
	else
		self.IconFrame:HideBorderHighlight(true);
		TrackHighlight_Hide(true);
	end
end

function SippyCup_SettingsItemFrameMixin:CalculateClickPercentage()
	local center = self:GetCenter();
	if not center then return; end
	local scale = self:GetEffectiveScale();
	local x = GetCursorPosition() / scale;
	local fullLength = 120;
	if x < center - 0.5 * fullLength then
		return 0;
	elseif x > center + 0.5 * fullLength then
		return 1;
	else
		return (x - center + 0.5 * fullLength) / fullLength;
	end
end

function SippyCup_SettingsItemFrameMixin:OnClick(button)
	if not self.clickable then return; end

	if self.isCheckbox then
		if self.get and self.set then
			local newState = not self.get();
			self.set(newState);
			self:RefreshState();
		end
	elseif self.isSlider then
		if self.get and self.set then
			local percentage = self:CalculateClickPercentage();
			if percentage then
				local val = RoundToStep(percentage * self.maxVal, 1);
				self.set(val);
				self:RefreshState();
				self:OnMouseMotionChanged();
			end
		end
	end
end
