-- Copyright The Sippy Cup Authors
-- SPDX-License-Identifier: GPL-3.0-or-later


---Similar to ButtonStateBehaviorMixin

---@class SippyCupButton:Button
---@field Left Texture?
---@field Center Texture?
---@field Right Texture?
---@field disableSharpening boolean?
---@field enabled boolean? Enabled
---@field over boolean? Mouse Over
---@field down boolean? Mouse Down
SippyCup_ButtonIntrinsicMixin = {};

function SippyCup_ButtonIntrinsicMixin:OnLoad_Intrinsic()
	self.enabled = true;
	self.desaturateIfDisabled = true;
	self:SetDisabledTextures(self.Left, self.Center, self.Right);
	self:OnLoad();

	local pieces = {self.Left, self.Center, self.Right};
	for _, piece in pairs(pieces) do
		if piece then
			piece:SetTexture(SC.UITemplates.TextureFile);
			if self.disableSharpening then
				piece:SetTexelSnappingBias(0);
				piece:SetSnapToPixelGrid(false);
			end
		end
	end

	self:UpdateVisual();
end

function SippyCup_ButtonIntrinsicMixin:OnEnable_Intrinsic()
	self.enabled = true;

	if self.desaturateIfDisabled then
		self:DesaturateHierarchy(0);
	end

	if self.disabledTextures then
		for texture in pairs(self.disabledTextures) do
			texture:SetVertexColor(1, 1, 1);
		end
	end

	self:UpdateVisual();
	self:OnEnable();
end

function SippyCup_ButtonIntrinsicMixin:OnDisable_Intrinsic()
	self.enabled = nil;
	self.over = nil;
	self.down = nil;

	if self.desaturateIfDisabled then
		self:DesaturateHierarchy(1);
	end

	if self.disabledTextures then
		local disabledColor = self.disabledColor or 0.6;
		for texture in pairs(self.disabledTextures) do
			texture:SetVertexColor(disabledColor, disabledColor, disabledColor);
		end
	end

	self:UpdateVisual();
	self:OnDisable();
end

function SippyCup_ButtonIntrinsicMixin:OnClick_Intrinsic(...)
	self:OnClick(...);
end

function SippyCup_ButtonIntrinsicMixin:PostClick_Intrinsic(...)
	self:PostClick(...);
end

function SippyCup_ButtonIntrinsicMixin:OnEnter_Intrinsic(...)
	self.over = true;
	self:UpdateVisual();
	self:OnEnter(...);
end

function SippyCup_ButtonIntrinsicMixin:OnLeave_Intrinsic(...)
	self.over = nil;
	self:UpdateVisual();
	self:OnLeave(...);
end

function SippyCup_ButtonIntrinsicMixin:OnMouseDown_Intrinsic(...)
	self.down = true;
	self:UpdateVisual();
	self:OnMouseDown(...);
end

function SippyCup_ButtonIntrinsicMixin:OnMouseUp_Intrinsic(...)
	self.down = nil;
	self:UpdateVisual();
	self:OnMouseUp(...);
end

---These textures will become darker (SetVertexColor) when the button is disabled.
---This is action is "additive": new textures will be added to the exisiting table
function SippyCup_ButtonIntrinsicMixin:SetDisabledTextures(...)
	if not self.disabledTextures then
		self.disabledTextures = {};
	end
	for _, texture in pairs({...}) do
		if texture then
			self.disabledTextures[texture] = true;
		end
	end
end

---@param brightness number? 0-1
function SippyCup_ButtonIntrinsicMixin:SetDisabledColor(brightness)
	self.disabledColor = brightness or 0.6;
end

function SippyCup_ButtonIntrinsicMixin:OnLoad()
	-- Override
end

function SippyCup_ButtonIntrinsicMixin:OnEnable()
	-- Override
end

function SippyCup_ButtonIntrinsicMixin:OnDisable()
	-- Override
end

function SippyCup_ButtonIntrinsicMixin:OnClick(...)
	-- Override
end

function SippyCup_ButtonIntrinsicMixin:PostClick(...)
	-- Override
end

function SippyCup_ButtonIntrinsicMixin:OnEnter(...)
	-- Override
end

function SippyCup_ButtonIntrinsicMixin:OnLeave(...)
	-- Override
end

function SippyCup_ButtonIntrinsicMixin:OnMouseDown(...)
	-- Override
end

function SippyCup_ButtonIntrinsicMixin:OnMouseUp(...)
	-- Override
end

function SippyCup_ButtonIntrinsicMixin:UpdateVisual()
	-- Override
end

function SippyCup_ButtonIntrinsicMixin:ShowTooltip()
	-- Override
end

function SippyCup_ButtonIntrinsicMixin:HideTooltip()
	-- Override
	GameTooltip:Hide();
end
