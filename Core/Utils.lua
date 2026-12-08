-- Copyright The Sippy Cup Authors
-- SPDX-License-Identifier: GPL-3.0-or-later
---@class SippyCupUtils
local Utils = {};

-- ============================================================
-- Build info
-- ============================================================

---FormatBuild formats an interface number into the major.minor.patch format (120100 is 12.1.0, 16001 is 1.60.1).
---@param build string The raw interface number; only the first number is used.
---@return string formattedBuild The formatted build version in the format "major.minor.patch".
local function FormatBuild(build)
	local interface = tonumber(string.match(tostring(build), "%d+"));
	if not interface then return tostring(build); end

	local major = math.floor(interface / 10000);
	local minor = math.floor(interface / 100) % 100;
	local patch = interface % 100;

	return major .. "." .. minor .. "." .. patch;
end

---ValidateLatestBuild compares the live game build with the addon's build version.
---@return boolean isLatestBuild True if the live build matches the addon's build, false otherwise.
function Utils.ValidateLatestBuild()
	local liveBuild = tostring(select(4, GetBuildInfo()));
	local addonBuild = SC.Globals.addon_build;

	if not addonBuild then
		return false;
	end

	for token in string.gmatch(addonBuild, "[^,%s]+") do
		if token == liveBuild then
			return true;
		end
	end

	return false;
end

---GetBuildString formats the addon's build version, optionally colorized based on whether it matches the live build.
---@param colorized boolean If true, the build version will be colorized based on whether it matches the live build.
---@return string formattedBuild The formatted build version, colorized if requested.
function Utils.GetBuildString(colorized)
	local liveBuild = tostring(select(4, GetBuildInfo()));
	local addonBuild = SC.Globals.addon_build;

	if not addonBuild then
		return "Unknown Build";
	end

	local output;

	-- Try to find a match in addonBuild
	for token in string.gmatch(addonBuild, "[^,%s]+") do
		if token == liveBuild then
			output = FormatBuild(token);
			break;
		end
	end

	-- Fallback if no match was found
	if not output then
		output = FormatBuild(addonBuild);
	end

	if colorized then
		local color = Utils.ValidateLatestBuild() and "|cnGREEN_FONT_COLOR:" or "|cnWARNING_FONT_COLOR:";
		output = color .. output .. "|r";
	end

	return output;
end

---CheckNewlyAdded checks whether a feature was added in the current addon/build version.
---@param buildAdded string The version string in "addonVersion|blizzardBuild" format; one build per flavor is allowed (e.g. "0.9.0|120105,120100,16001").
---@return boolean?
function Utils.CheckNewlyAdded(buildAdded)
	-- Pips are now always created, but their visibility is still controlled by "NewFeatureNotification"
	--if not SC.Database:GetGlobalSetting("NewFeatureNotification") then
	--	return;
	--end

	local featureAddonVersion, featureBlizzardBuild = string.match(buildAdded, "([^|]+)|([^|]+)");

	if not featureAddonVersion then
		return false;
	end

	if SC.Globals.addon_version == "@project-version@" then
		local liveBuild = tostring(select(4, GetBuildInfo()));

		for token in string.gmatch(featureBlizzardBuild, "[^,%s]+") do
			if token == liveBuild then
				return true;
			end
		end

		return false;
	end

	local featureMajor, featureMinor, featurePatch = featureAddonVersion:match("^(%d+)%.(%d+)%.(%d+)$");
	local addonMajor, addonMinor, addonPatch = SC.Globals.addon_version:match("^(%d+)%.(%d+)%.(%d+)$");

	if not featureMajor or not addonMajor then
		return false;
	end

	featureMajor, featureMinor, featurePatch = tonumber(featureMajor), tonumber(featureMinor), tonumber(featurePatch);
	addonMajor, addonMinor, addonPatch = tonumber(addonMajor), tonumber(addonMinor), tonumber(addonPatch);

	-- Same major & minor, and current patch >= added patch
	if addonMajor == featureMajor and addonMinor == featureMinor and addonPatch >= featurePatch then
		return true;
	end

	return false;
end

-- ============================================================
-- Output
-- ============================================================

local function Print(msg)
	print(SC.Globals.addon_title .. ": " .. tostring(msg));
end

---Write prints formatted output with an optional command prefix.
---@param output string|table The output to be printed, either a string or a table.
---@param command? string The optional command prefix to display before the output.
function Utils.Write(output, command)
	if not output then
		return;
	end

	if type(output) == "table" then
		output = table.concat(output, "|n");
	end

	local formattedOutput = ("|cnGREEN_FONT_COLOR:%s|r|cnTRANSMOGRIFY_FONT_COLOR:%s|r"):format(command and (command .. " ") or "", output);

	Print(formattedOutput);
end

local function FormatValue(val, isTop)
	if type(val) == "table" then
		local isArray = (#val > 0);
		if isArray then
			local items = {};
			for _, v in ipairs(val) do
				table.insert(items, FormatValue(v));
			end
			return "{" .. table.concat(items, ",") .. "}";
		else
			local items = {};
			for k, v in pairs(val) do
				table.insert(items, tostring(k) .. ": " .. FormatValue(v));
			end
			if isTop then
				return table.concat(items, ", ");
			else
				return "{" .. table.concat(items, ", ") .. "}";
			end
		end
	else
		return tostring(val);
	end
end

---Log prints formatted output respecting configured log levels.
---First argument may optionally be a log level string (TRACE, DEBUG, INFO, WARN, ERROR).
---@param ... any Values to print (strings, numbers, tables, etc.)
function Utils.Log(...)
	if not SC.Globals.IS_DEV_BUILD then return; end

	local args = {...};
	local logLevels = SC.Globals.LogLevels;

	local levelName = "DEBUG"; -- Default level if none is set
	local logLevel = logLevels.DEBUG;
	local startIndex = 1;

	if type(args[1]) == "string" then
		local candidateName = string.upper(args[1]);
		local candidateLevel = logLevels[candidateName];
		if candidateLevel then
			levelName = candidateName;
			logLevel = candidateLevel;
			startIndex = 2;
		end
	end

	local activeLevel = SC.Globals.log_level or logLevels.DEBUG;
	if logLevel < activeLevel then return; end

	local outputLines = {};
	for i = startIndex, #args do
		table.insert(outputLines, FormatValue(args[i], true));
	end

	local finalOutput = table.concat(outputLines, " ");
	Print("[" .. levelName .. "] " .. "|cnTRANSMOGRIFY_FONT_COLOR:" .. finalOutput .. "|r");
end

-- ============================================================
-- Text
-- ============================================================

---Normalize replaces accented and special characters in a string with their ASCII equivalents.
---@param str string
---@return string
function Utils.Normalize(str)
	return str
		:gsub("á", "a"):gsub("à", "a"):gsub("ã", "a"):gsub("ä", "a"):gsub("â", "a")
		:gsub("é", "e"):gsub("è", "e"):gsub("ê", "e"):gsub("ë", "e")
		:gsub("í", "i"):gsub("ì", "i"):gsub("î", "i"):gsub("ï", "i")
		:gsub("ó", "o"):gsub("ò", "o"):gsub("õ", "o"):gsub("ö", "o"):gsub("ô", "o")
		:gsub("ú", "u"):gsub("ù", "u"):gsub("û", "u"):gsub("ü", "u")
		:gsub("ç", "c"):gsub("ñ", "n")
		:gsub("Á", "A"):gsub("À", "A"):gsub("Ã", "A"):gsub("Ä", "A"):gsub("Â", "A")
		:gsub("É", "E"):gsub("È", "E"):gsub("Ê", "E"):gsub("Ë", "E")
		:gsub("Í", "I"):gsub("Ì", "I"):gsub("Î", "I"):gsub("Ï", "I")
		:gsub("Ó", "O"):gsub("Ò", "O"):gsub("Õ", "O"):gsub("Ö", "O"):gsub("Ô", "O")
		:gsub("Ú", "U"):gsub("Ù", "U"):gsub("Û", "U"):gsub("Ü", "U")
		:gsub("Ç", "C"):gsub("Ñ", "N");
end

-- ============================================================
-- UI UTILITIES
-- ============================================================

---Emulate tooltipInfo
local PseudoTooltipInfoMixin = {};

function PseudoTooltipInfoMixin:AddBlankLine()
	table.insert(self.tooltipData.lines, {
		leftText = " ",
		wrapText = true,
	});
end

function PseudoTooltipInfoMixin:AddLine(text, r, g, b, wrapText)
	local color = CreateColor(r, g, b);
	if wrapText == nil then
		wrapText = true;
	end

	table.insert(self.tooltipData.lines, {
		leftText = text,
		leftColor = color,
		wrapText = wrapText,
	});
end

function PseudoTooltipInfoMixin:AddDoubleLine(leftText, rightText, leftR, leftG, leftB, rightR, rightG, rightB)
	local leftColor = CreateColor(leftR, leftG, leftB);
	local rightColor = CreateColor(rightR, rightG, rightB);
	table.insert(self.tooltipData.lines, {
		leftText = leftText,
		leftColor = leftColor,
		rightText = rightText,
		rightColor = rightColor,
	});
end

local function CreateAppendTooltipInfo()
	local info = {};
	info.append = true;
	info.tooltipData = {};
	info.tooltipData.lines = {};
	Mixin(info, PseudoTooltipInfoMixin);
	return info;
end

---Used to add lines to an item's tooltip, and the new lines will survive a tooltip rebuild caused by TOOLTIP_DATA_UPDATE.
---@param tooltip GameTooltip
---@param tooltipFunc function Call tooltipFunc(tooltip) Supports methods in PseudoTooltipInfoMixin
function Utils.AppendTooltip(tooltip, tooltipFunc)
	if not tooltip:IsShown() then return; end
	local info = CreateAppendTooltipInfo();
	if tooltipFunc(info) then
		tooltip:ProcessInfo(info);
		tooltip:Show();
	end
end

-- ============================================================
-- MATH, YEAH!
-- ============================================================

---Round a slider value to its step
function Utils.RoundToStep(val, stepVal)
	return math.floor(val / stepVal + 0.5) * stepVal;
end

-- ============================================================
-- General utilities
-- ============================================================

---GetUnitName returns the player's full name with realm if available.
---@return string? fullName Full player name in "Name-Realm" format, or nil if unavailable.
function Utils.GetUnitName()
	local playerName, realm = UnitNameUnmodified("player");

	if not canaccessvalue(playerName) or not playerName or playerName == UNKNOWNOBJECT or playerName:len() == 0 then
		return nil;
	end

	if not realm or realm:len() == 0 then
		realm = GetNormalizedRealmName();
	end

	if realm and realm:len() > 0 then
		return playerName .. "-" .. realm;
	end

	return nil;
end

---IsInCombatInstance returns whether the player is inside a combat-relevant instance.
---@return boolean inCombatInstance True if inside an instance other than a neighborhood or interior.
function Utils.IsInCombatInstance()
	local inInstance, instanceType = IsInInstance();
	return inInstance and instanceType ~= "neighborhood" and instanceType ~= "interior";
end

---ShouldCheckCombatInstance returns whether combat instances should currently restrict Sippy Cup, per the DisableInCombatInstances setting.
---@return boolean shouldCheck True if the setting is enabled and the player is inside a combat instance.
function Utils.ShouldCheckCombatInstance()
	if not SC.Database:GetGlobalSetting("DisableInCombatInstances") then
		return false;
	end

	return Utils.IsInCombatInstance();
end

---EvaluateSippyCupRestricted evaluates and updates the current PvP/combat-instance restriction state.
---@return boolean inSippyCupRestricted True if Sippy Cup is currently restricted (PvP match or, if enabled, a combat instance).
function Utils.EvaluateSippyCupRestricted()
	local inPvp = C_RestrictedActions.IsAddOnRestrictionActive(Enum.AddOnRestrictionType.PvPMatch)
		or C_PvP.IsActiveBattlefield();

	if inPvp or Utils.ShouldCheckCombatInstance() then
		SC.Globals.States.inSippyCupRestricted = true;
	else
		SC.Globals.States.inSippyCupRestricted = false;
	end

	return SC.Globals.States.inSippyCupRestricted;
end

-- We prefer WOW_PROJECT_MAINLINE over WOW_PROJECT_CAMELOT, which might not be on Standard yet.
local IS_MAINLINE = WOW_PROJECT_ID == WOW_PROJECT_MAINLINE;

---GetFlavor returns the game flavor, from the client's project ID.
---@return "Retail"|"Forever" flavor
function Utils.GetFlavor()
	return IS_MAINLINE and "Retail" or "Forever";
end

SC.Utils = Utils;
