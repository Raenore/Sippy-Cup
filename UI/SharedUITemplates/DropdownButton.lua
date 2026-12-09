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

function SippyCup_DropdownButtonMixin:SetData(data)
	self.data = data;
	if not data then return; end

	local function IsSelected(index)
		if type(data.get) == "function" then
			return index == data.get();
		end
		return false;
	end

	local function SetSelected(index)
		if type(data.set) == "function" then
			data.set(index);
		end
	end

	local L = SC.Localization;

	self:SetupMenu(function(_, root)
		local values = type(data.values) == "function" and data.values() or data.values or {};
		local sorting = data.sorting or {};

		root:CreateTitle(data.label);
		root:CreateDivider();

		-- Make the dropdown list have a scrollbar on mainline.
		if root.SetScrollMode then
			local optionHeight = 20; -- 20 is the default height.
			local maxLines = 20;
			local maxScrollExtent = optionHeight * maxLines;
			root:SetScrollMode(maxScrollExtent);
		end

		local entries = {};

		---Unpacks a values entry into (label, desc, getter, setter, disabled), supporting string and {label, desc, getter, setter, disabled = fn} formats.
		local function UnpackValue(v)
			if type(v) == "table" then
				return v[1], v[2], v[3], v[4], v.disabled;
			end
			return v, nil, nil, nil, nil;
		end

		if #sorting > 0 then
			for _, key in ipairs(sorting) do
				if values[key] then
					local label, desc, getter, setter, disabled = UnpackValue(values[key]);
					table.insert(entries, {label, key, desc, getter, setter, disabled});
				end
			end
		else
			local temp = {};
			for key, v in pairs(values) do
				local label, desc, getter, setter, disabled = UnpackValue(v);
				table.insert(temp, {key = key, label = label, desc = desc, getter = getter, setter = setter, disabled = disabled});
			end
			table.sort(temp, function(a, b) return a.label < b.label end);
			for _, item in ipairs(temp) do
				table.insert(entries, {item.label, item.key, item.desc, item.getter, item.setter, item.disabled});
			end
		end

		-- Show Play on the right when choosing a sound (Assuming the every entry is about sound).
		local showPlayButton = data.showPlayButton;

		for _, entry in ipairs(entries) do
			local label, value, desc, getter, setter, disabled = entry[1], entry[2], entry[3], entry[4], entry[5], entry[6];
			local dropdownButton;
			if data.style == "button" then
				dropdownButton = root:CreateButton(label, SetSelected, value);
			elseif data.style == "checkbox" then
				dropdownButton = root:CreateCheckbox(label, getter, function() setter(not getter()); end);
				dropdownButton:SetResponse(data.dropdownButtonResponse ~= nil and data.dropdownButtonResponse or MenuResponse.Refresh);
			else
				dropdownButton = root:CreateRadio(label, IsSelected, SetSelected, value);
			end

			if disabled then
				dropdownButton:AddInitializer(function(_, description)
					description:SetEnabled(not disabled());
				end);
			end

			if desc then
				local function OnTooltipShow(tooltip)
					local tooltipTitle = MenuUtil.GetElementText(dropdownButton);

					GameTooltip_SetTitle(tooltip, tooltipTitle);
					GameTooltip_AddNormalLine(tooltip, desc, true);
				end

				dropdownButton:SetTooltip(OnTooltipShow);
			end

			if data.gearButton and label ~= "Default" then
				dropdownButton:AddInitializer(function(button, description, menu) -- luacheck: no unused (description)
					local gearButton = MenuTemplates.AttachAutoHideGearButton(button);
					gearButton:SetPoint("RIGHT");
					gearButton:SetScript("OnClick", function()
						menu:Close();
						StaticPopupDialogs["SIPPYCUP_RENAME_PROFILE"].text = L.POPUP_RENAME_PROFILE:format(label);
						StaticPopup_Show("SIPPYCUP_RENAME_PROFILE", nil, nil, { oldName = label });
					end);

					MenuUtil.HookTooltipScripts(gearButton, function(tooltip)
						GameTooltip_SetTitle(tooltip, L.OPTIONS_PROFILES_RENAMEPROFILE_NAME);
						GameTooltip_AddNormalLine(tooltip, L.OPTIONS_PROFILES_RENAMEPROFILE_DESC);
					end);

					-- Perhaps one day, this is the Block/Cancel button
					-- local cancelButton = MenuTemplates.AttachAutoHideCancelButton(button);
					-- cancelButton:SetPoint("RIGHT", gearButton, "LEFT", -3, 0);
				end);
			elseif showPlayButton and value ~= "None" then
				dropdownButton:AddInitializer(function(button, description, menu)
					local buttonSize = 20;
					local playButton = MenuTemplates.AttachUtilityButton(button, SC.NewSettings.GetTextureFile("PlayButton"), buttonSize, buttonSize);
					MenuTemplates.SetUtilityButtonLockedEnabledState(playButton, true);
					MenuTemplates.SetUtilityButtonAnchor(playButton, MenuVariants.GearButtonAnchor, button);
					MenuTemplates.SetUtilityButtonClickHandler(playButton, function()
						local SharedMedia = LibStub("LibSharedMedia-3.0");
						local soundPath = SharedMedia:Fetch("sound", value);
						if soundPath then
							PlaySoundFile(soundPath, "Master");
						end
					end);
					MenuUtil.HookTooltipScripts(playButton, function(tooltip)
						GameTooltip_SetTitle(tooltip, L.OPTIONS_GENERAL_POPUPS_ALERT_SOUND_TEST);
					end);
				end);
			end
		end

		if data.overrideText then
			self:OverrideText(data.overrideText);
		end
	end);

	self:Refresh();

	self.useOptionTooltip = data.tooltip ~= nil;
	SC.UITemplates.AttachTooltip(self, data.label, data.tooltip);
end

function SippyCup_DropdownButtonMixin:Refresh()
	if self.data then
		if self.data.disabled then
			self:SetEnabled(not self.data.disabled());
		end
	end
end

SC.UITemplates.SetWidgetInfo("dropdown", "SippyCupButton", "SippyCup_DropdownButtonTemplate");
SC.UITemplates.SetWidgetInfo("filter", "SippyCupButton", "SippyCup_FilterButtonTemplate");
