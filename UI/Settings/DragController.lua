-- Copyright The Sippy Cup Authors
-- SPDX-License-Identifier: GPL-3.0-or-later


---@class SippyCupNewSettings
local NewSettings = SC.NewSettings;


local GetCursorPosition = GetCursorPosition;


---@alias DragState
---| 1 PreDrag
---| 2 Drag

---For SippyCupItemFrame Slider Mode:
---Click and drag the icon, or click on the track to adjust values.
---@class SippyCupItemFrameDragController:Frame
---@field x0 number? The cursor's starting position when MouseDown.
---@field x number? x coord from GetCursorPosition.
---@field owner SippyCupItemFrame? The ItemFrame.
---@field object SippyCupIconFrame? Used to update the icon visual.
---@field dragState DragState?
local DragController = CreateFrame("Frame");
NewSettings.DragController = DragController;

DragController:Hide();

---@param itemFrame SippyCupItemFrame
---@param iconFrame SippyCupIconFrame
function DragController:SetOwningWidget(itemFrame, iconFrame)
	self:SetParent(itemFrame);
	self.owner = itemFrame;
	self.object = iconFrame;
end

function DragController:SnapshotValues()
	self.scale = self.owner:GetEffectiveScale();
	self.x0 = GetCursorPosition() / self.scale;
	self.sliderFromValue = self.owner:GetSliderRealValue();
	self.valuePerUnit = self.owner:GetSliderEffectiveValuePerUnit();
end

function DragController:ListenMouseEvent(state)
	if state then
		self:RegisterEvent("GLOBAL_MOUSE_UP");
		self:SetScript("OnEvent", self.OnEvent);
	else
		self:UnregisterEvent("GLOBAL_MOUSE_UP");
		self:SetScript("OnEvent", nil);
	end
end

function DragController:OnEvent()
	self:Stop();
end

local DRAG_START_MIN_DISTANCE = 4;

---Check the horizontal offset before treating it as mouse dragging
function DragController:PreDrag()
	self.dragState = 1;
	self:Show();
	self:SnapshotValues();
	self:ListenMouseEvent(true);
	self:SetScript("OnUpdate", self.OnUpdate_PreDrag);
end

function DragController:OnUpdate_PreDrag(elapsed)
	self.x = GetCursorPosition() / self.scale;
	if (self.x - self.x0)^2 > DRAG_START_MIN_DISTANCE then
		self:StartDragging();
	end
end

function DragController:StartDragging()
	if not (self.owner:IsVisible() and self.owner.isSlider) then
		self:Stop();
		return;
	end
	self.dragState = 2;
	self:Show();
	self:SnapshotValues();
	self:ListenMouseEvent(true);
	self:SetScript("OnUpdate", self.OnUpdate_Dragging);
end

function DragController:OnUpdate_Dragging(elapsed)
	self.x = GetCursorPosition() / self.scale;
	local value = self.sliderFromValue + self.valuePerUnit * (self.x - self.x0);
	-- Only changed the displayed value here; it doesn't change the setting.
	self.owner:SetSliderValue(value, true, true);
end

function DragController:Stop()
	self:SetScript("OnUpdate", nil);
	self:ListenMouseEvent(false);
	self.x0 = nil;
	self.scale = nil;
	local dragState = self.dragState;
	self.dragState = nil;
	if self.owner then
		self.owner:OnMouseMotionChanged();
		if dragState == 2 then
			-- Save the value when dragging stops.
			self.owner:CommitSliderValue();
		end
	end
end

function DragController:IsDraggingObject(object)
	return self.dragState ~= nil and self.object == object;
end

function DragController:OnHide()
	self:Hide();
	self.dragState = nil;
	self:Stop();
end
DragController:SetScript("OnHide", DragController.OnHide);
