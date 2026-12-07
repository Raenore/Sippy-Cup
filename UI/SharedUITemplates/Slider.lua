-- Copyright The Sippy Cup Authors
-- SPDX-License-Identifier: GPL-3.0-or-later


---The Left(Back) Right(Forward) arrows on the side
---@class SippyCupSliderStepper:SippyCupButton
---@field delta number `-1` for Left Arrow (Back), `+1` for Right Arrow (Forward)
SippyCup_StepperMixin = {};

function SippyCup_StepperMixin:OnLoad()
	self:SetDisabledColor(0.5);
	if self.delta < 0 then
		self.Center:SetPoint("CENTER", self, "CENTER", -3*0.75, 0);
		self.UpdateVisual = self.UpdateVisual_Left;
	else
		self.Center:SetPoint("CENTER", self, "CENTER", 3*0.75, 0);
		self.UpdateVisual = self.UpdateVisual_Right;
	end
end

function SippyCup_StepperMixin:OnClick()
	self.owner:OnStepperClicked(self.delta);
end

function SippyCup_StepperMixin:OnEnter()
	self.owner:ShowTooltip();
end

function SippyCup_StepperMixin:OnLeave()
	self.owner:HideTooltip();
end

function SippyCup_StepperMixin:SetOwner(slider)
	self.owner = slider;
end

function SippyCup_StepperMixin:UpdateVisual_Left()
	if self.enabled and self.down and self.over then
		self.Center:SetTexCoord(368/1024, 400/1024, 320/1024, 384/1024);
	elseif self.enabled and self.over then
		self.Center:SetTexCoord(368/1024, 400/1024, 256/1024, 320/1024);
	else
		self.Center:SetTexCoord(336/1024, 368/1024, 256/1024, 320/1024);
	end
end

function SippyCup_StepperMixin:UpdateVisual_Right()
	if self.enabled and self.down and self.over then
		self.Center:SetTexCoord(336/1024, 368/1024, 320/1024, 384/1024);
	elseif self.enabled and self.over then
		self.Center:SetTexCoord(304/1024, 336/1024, 320/1024, 384/1024);
	else
		self.Center:SetTexCoord(272/1024, 304/1024, 320/1024, 384/1024);
	end
end


local SliderMethods = {
	"GetMinMaxValues",
	"GetObeyStepOnDrag",
	"GetValue",
	"GetValueStep",
	"IsDraggingThumb",
	"SetMinMaxValues",
	"SetObeyStepOnDrag",
	"SetStepsPerPage",
	"SetValue",
	"SetValueStep",
};

local function SetThumbVisual(texture, enabled, down, over)
	if enabled and down and over then
		texture:SetTexCoord(368/1024, 416/1024, 384/1024, 448/1024);
	elseif enabled and over then
		texture:SetTexCoord(320/1024, 368/1024, 384/1024, 448/1024);
	else
		texture:SetTexCoord(272/1024, 320/1024, 384/1024, 448/1024);
	end
end


---This is the real slider (frameType: Slider)
---@class SippyCupSliderSlider:Slider, SippyCupThreeSliceFrame
---@field ThumbTexture Texture
---@field Thumb any This is Slider's own <ThumbTexture>. We don't change its texture, only use it as the relativeTo.

---Consists of a Slider and Back/Forward buttons.
---@class SippyCupSlider:SippyCupButton, Slider
---@field Slider SippyCupSliderSlider
---@field Back SippyCupSliderStepper
---@field Forward SippyCupSliderStepper
---@field ValueText FontString
SippyCup_SliderMixin = CreateFromMixins(SippyCup_ButtonIntrinsicMixin);

function SippyCup_SliderMixin:OnLoad()
	self:SetMouseClickEnabled(false);
	self.disableSharpening = true;
	self.Slider.Left:SetTexCoord(0, 32/1024, 384/1024, 448/1024);
	self.Slider.Center:SetTexCoord(32/1024, 224/1024, 384/1024, 448/1024);
	self.Slider.Right:SetTexCoord(224/1024, 256/1024, 384/1024, 448/1024);
	self.Slider.ThumbTexture:SetTexture(SC.UITemplates.TextureFile);
	SetThumbVisual(self.Slider.ThumbTexture);
	self:SetDisabledTextures(self.Slider.Left, self.Slider.Center, self.Slider.Right, self.Slider.ThumbTexture);
	self.Back:SetOwner(self);
	self.Forward:SetOwner(self);
	self:ShowSteppers(true);

	for _, method in ipairs(SliderMethods) do
		self[method] = function(_, ...)
			return self.Slider[method](self.Slider, ...);
		end
	end

	self.Slider:SetScript("OnValueChanged", function(_, ...)
		self:OnValueChanged(...);
	end);

	self.Slider:SetScript("OnEnter", function()
		SetThumbVisual(self.Slider.ThumbTexture, self:IsEnabled(), self.Slider:IsDraggingThumb(), true);
		self:ShowTooltip();
	end);

	self.Slider:SetScript("OnLeave", function()
		SetThumbVisual(self.Slider.ThumbTexture, self:IsEnabled(), self.Slider:IsDraggingThumb(), self.Slider:IsDraggingThumb());
		self:HideTooltip();
	end);

	self.Slider:SetScript("OnMouseDown", function()
		SetThumbVisual(self.Slider.ThumbTexture, self:IsEnabled(), true, true);
		if self:IsEnabled() then
			PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON);
		end
	end);

	self.Slider:SetScript("OnMouseUp", function()
		SetThumbVisual(self.Slider.ThumbTexture, self:IsEnabled(), false, self.Slider:IsMouseMotionFocus());
	end);

	self:SetMinMaxValues(0, 10);
	self:SetValue(0);
	self:SetValueStep(1);
	self:SetObeyStepOnDrag(true);

	self.Slider.ThumbTexture:ClearAllPoints();
	self.Slider.ThumbTexture:SetPoint("CENTER", self.Slider.Thumb, "CENTER", 0, 0);
end

function SippyCup_SliderMixin:UpdateVisual()

end

function SippyCup_SliderMixin:OnMouseDown()
	PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON);
end

function SippyCup_SliderMixin:OnEnter()
	self:ShowTooltip();
end

function SippyCup_SliderMixin:OnLeave()
	self:HideTooltip();
end

function SippyCup_SliderMixin:ShowTooltip()
	-- Override
end

function SippyCup_SliderMixin:HideTooltip()
	GameTooltip:Hide();
end

function SippyCup_SliderMixin:UpdateStepperStates()
	if not self.showSteppers then return; end

	local value = self.Slider:GetValue();
	local minValue, maxValue = self.Slider:GetMinMaxValues();
	self.Back:SetEnabled(value >= minValue + 0.001);
	self.Forward:SetEnabled(value <= maxValue - 0.001);
end

function SippyCup_SliderMixin:ShowSteppers(showSteppers)
	if showSteppers == self.showSteppers then return; end
	self.showSteppers = showSteppers;

	local trackOffset;

	if showSteppers then
		self:UpdateStepperStates();
		self.Back:Show();
		self.Forward:Show();
		trackOffset = 20;
	else
		self.Back:Hide();
		self.Forward:Hide();
		trackOffset = 0;
	end

	self.Slider:SetPoint("LEFT", self, "LEFT", trackOffset, 0);
	self.Slider:SetPoint("RIGHT", self, "RIGHT", -trackOffset, 0);
end

function SippyCup_SliderMixin:OnEnable()
	self.ValueText:SetTextColor(1, 0.82, 0);
	self.Slider:Enable();
	self:UpdateStepperStates();
end

function SippyCup_SliderMixin:OnDisable()
	self.ValueText:SetTextColor(0.5, 0.5, 0.5);
	self.Slider:Disable();
	self.Back:Disable();
	self.Forward:Disable();
	SetThumbVisual(self.Slider.ThumbTexture, false);
end

function SippyCup_SliderMixin:OnStepperClicked(delta)
	local value = self.Slider:GetValue();
	local step = self.Slider:GetValueStep();
	self:SetValue(value + (delta > 0 and step or -step), true);
	PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON);
end

local RoundToStep = SC.Utils.RoundToStep;

function SippyCup_SliderMixin:OnValueChanged(value, userInput)
	if self.step then
		value = RoundToStep(value, self.step);
		if value ~= self.value then
			self.value = value;
		else
			return;
		end
	end

	self:FormatValue(value);
	self:UpdateStepperStates();

	if userInput and self.data and self.data.set then
		self.data.set(value);
	end
end

---@param valueFormatter function? formatter(value) return text
function SippyCup_SliderMixin:SetValueFormatter(valueFormatter)
	self.valueFormatter = valueFormatter;
end

function SippyCup_SliderMixin:FormatValue(value)
	if self.valueFormatter then
		value = self.valueFormatter(value);
	end
	self.ValueText:SetText(value);
end

function SippyCup_SliderMixin:SetData(data)
	self.data = data;
	self.step = data.step;
	self:SetMinMaxValues(data.min, data.max);
	if data.step then
		self:SetValueStep(data.step);
		self:SetObeyStepOnDrag(true);
	else
		self:SetObeyStepOnDrag(false);
	end
	self:SetValueFormatter(data.valueFormatter);
	self:Refresh();
	SC.UITemplates.AttachTooltip(self, data.label, data.tooltip);
end

function SippyCup_SliderMixin:Refresh()
	if self.data and self.data.get then
		local value = self.data.get();
		if self.step then
			value = RoundToStep(value, self.step);
		end
		self:SetValue(value);
		self:FormatValue(value);
		self:UpdateStepperStates();

		if self.data.disabled then
			self:SetEnabled(not self.data.disabled());
		end
	end
end

SC.UITemplates.SetWidgetInfo("slider", "Button", "SippyCup_SliderTemplate");
