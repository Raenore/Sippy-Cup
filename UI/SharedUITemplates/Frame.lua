-- Copyright The Sippy Cup Authors
-- SPDX-License-Identifier: GPL-3.0-or-later

local ThemeLayout = {
	FrameBorder = {
		canvasWidth = 512,
		canvasHeight = 512,
		sliceInfo = {
			TopLeftCorner = {width = 140, height = 96, left = 0, right = 140, top = 0, bottom = 96},
			TopRightCorner = {width = 158, height = 96, left = 204, right = 362, top = 0, bottom = 96},
			BottomLeftCorner = {width = 140, height = 96, left = 0, right = 140, top = 224, bottom = 320},
			BottomRightCorner = {width = 158, height = 96, left = 204, right = 362, top = 224, bottom = 320},
			TopEdge = {width = 64, height = 96, left = 140, right = 204, top = 0, bottom = 96, tileHorizontal = true},
			BottomEdge = {width = 64, height = 96, left = 140, right = 204, top = 224, bottom = 320},
			LeftEdge = {width = 140, height = 128, left = 0, right = 140, top = 96, bottom = 224},
			RightEdge = {width = 158, height = 128, left = 204, right = 362, top = 96, bottom = 224},
			Center = {width = 64, height = 128, left = 140, right = 204, top = 96, bottom = 224},
		},
	},

	FrameBackground = {
		canvasWidth = 512,
		canvasHeight = 512,
		sliceInfo = {
			TopLeftCorner = {width = 96, height = 96, left = 0, right = 96, top = 0, bottom = 96},
			TopRightCorner = {width = 96, height = 96, left = 224, right = 320, top = 0, bottom = 96},
			BottomLeftCorner = {width = 96, height = 96, left = 0, right = 96, top = 224, bottom = 320},
			BottomRightCorner = {width = 96, height = 96, left = 224, right = 320, top = 224, bottom = 320},
			TopEdge = {width = 128, height = 96, left = 96, right = 224, top = 0, bottom = 96},
			BottomEdge = {width = 128, height = 96, left = 96, right = 224, top = 224, bottom = 320},
			LeftEdge = {width = 96, height = 128, left = 0, right = 96, top = 96, bottom = 224},
			RightEdge = {width = 96, height = 128, left = 224, right = 320, top = 96, bottom = 224},
			Center = {width = 128, height = 128, left = 96, right = 224, top = 96, bottom = 224},
		},
	},

	TopBarBackground = {
		canvasWidth = 128,
		canvasHeight = 128,
		sliceInfo = {
			TopLeftCorner = {width = 32, height = 32, left = 0, right = 32, top = 0, bottom = 32},
			TopRightCorner = {width = 32, height = 32, left = 96, right = 128, top = 0, bottom = 32},
			BottomLeftCorner = {width = 32, height = 32, left = 0, right = 32, top = 96, bottom = 128},
			BottomRightCorner = {width = 32, height = 32, left = 96, right = 128, top = 96, bottom = 128},
			TopEdge = {width = 64, height = 32, left = 32, right = 96, top = 0, bottom = 32},
			BottomEdge = {width = 64, height = 32, left = 32, right = 96, top = 96, bottom = 128},
			LeftEdge = {width = 32, height = 64, left = 0, right = 96, top = 32, bottom = 96},
			RightEdge = {width = 32, height = 64, left = 96, right = 128, top = 32, bottom = 96},
			Center = {width = 64, height = 64, left = 32, right = 96, top = 32, bottom = 96},
		},
	},
};
ThemeLayout.LeftTabBackground = ThemeLayout.FrameBackground;

---@alias FrameTheme
---| "FrameBorder"
---| "FrameBackground"
---| "LeftTabBackground"
---| "TopBarBackground"

---@class SippyCupNineSliceFrame:Frame
---@field isBorder boolean?
---@field themeName string?
SippyCup_NineSliceFrameMixin = {};

---@param theme FrameTheme?
function SippyCup_NineSliceFrameMixin:SetTheme(theme)
	local layout = ThemeLayout[theme];
	if not layout then return; end

	local sizeScale = 0.5;
	local path = "Interface/AddOns/SippyCup/Resources/Settings/"..theme;
	local canvasWidth, canvasHeight = layout.canvasWidth, layout.canvasHeight;

	for pieceName, info in pairs(layout.sliceInfo) do
		local piece = self[pieceName];
		if piece then
			piece:SetSize(info.width * sizeScale, info.height * sizeScale);

			local texture;
			local wrapModeHorizontal;
			local wrapModeVertical;

			if info.tileHorizontal then
				texture = path.."-Horizontal.png";
				wrapModeHorizontal = "REPEAT";
				piece:SetTexCoord(0, 1, info.top / canvasHeight, info.bottom / canvasHeight);
			elseif info.tileVertical then
				texture = path.."-Vertical.png";
				wrapModeVertical = "REPEAT";
				piece:SetTexCoord(info.left / canvasWidth, info.right / canvasWidth, 0, 1);
			elseif info.tileBoth then
				texture = path.."-Center.png";
				wrapModeHorizontal = "REPEAT";
				wrapModeVertical = "REPEAT";
				piece:SetTexCoord(0, 1, 0, 1);
			else
				texture = path..".png";
				piece:SetTexCoord(info.left / canvasWidth, info.right / canvasWidth, info.top / canvasHeight, info.bottom / canvasHeight);
			end

			piece:SetTexture(texture, wrapModeHorizontal, wrapModeVertical);

			piece:SetHorizTile(info.tileHorizontal or info.tileBoth);
			piece:SetVertTile(info.tileVertical or info.tileBoth);

			-- DisableSharpening
			piece:SetTexelSnappingBias(0);
			piece:SetSnapToPixelGrid(false);
		end
	end

	self.theme = theme;
end

---@param offset number Positive value expands the frame
function SippyCup_NineSliceFrameMixin:SetOffset(offset)
	self:ClearAllPoints();
	self:SetPoint("TOPLEFT", self:GetParent(), "TOPLEFT", -offset, offset);
	self:SetPoint("BOTTOMRIGHT", self:GetParent(), "BOTTOMRIGHT", offset, -offset);
end

function SippyCup_NineSliceFrameMixin:OnLoad()
	self:SetOffset(8);
	if self.isBorder then
		self:SetTheme("FrameBorder");
		local CloseButton = self:GetParent().CloseButton;
		if CloseButton then
			CloseButton:ClearAllPoints();
			CloseButton:SetPoint("TOPRIGHT", self:GetParent(), "TOPRIGHT", 1, 1);
			CloseButton:SetScript("OnClick", function()
				self:GetParent():Hide();
			end);
		end
	elseif self.themeName then
		self:SetTheme(self.themeName);
	end
end


---For widgets with fixed height and dynamic width:
---search box, dropdown button, grey/red buttons
---@class SippyCupThreeSliceFrame
---@field Left Texture
---@field Center Texture
---@field Right Texture
SippyCup_ThreeSliceFrameMixin = {};

function SippyCup_ThreeSliceFrameMixin:OnLoad()
	self.Left:SetTexture(SC.UITemplates.TextureFile);
	self.Center:SetTexture(SC.UITemplates.TextureFile);
	self.Right:SetTexture(SC.UITemplates.TextureFile);
end


---@class SippyCupUIFrame:Frame
---@field CloseButton Button
---@field BorderFrame SippyCupNineSliceFrame
---@field BackgroundFrame SippyCupNineSliceFrame
---@field DraggableArea Frame
---@field movable boolean?
SippyCup_UIFrameMixin = {};

function SippyCup_UIFrameMixin:SetTitle(text)
	self.BorderFrame.TitleText:SetText(text);
end

---Make the frame movable when dragging the header area.
---@param movable boolean
function SippyCup_UIFrameMixin:SetFrameMovable(movable)
	movable = movable or false;
	self:SetMovable(movable);
	self.DraggableArea:SetShown(movable);
	if movable then
		self.DraggableArea:RegisterForDrag("LeftButton");
		self.DraggableArea:SetScript("OnDragStart", function()
			self:StartMoving(true);
		end);
		self.DraggableArea:SetScript("OnDragStop", function()
			self:StopMovingOrSizing();
		end)
	else
		self.DraggableArea:RegisterForDrag(nil);
		self:StopMovingOrSizing();
	end
end

function SippyCup_UIFrameMixin:OnLoad_Intrinsic()
	self:SetFrameMovable(self.movable);
end
