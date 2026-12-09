-- Copyright The Sippy Cup Authors
-- Inspired by Eavesdropper
-- SPDX-License-Identifier: GPL-3.0-or-later

local title = C_AddOns.GetAddOnMetadata("SippyCup", "Title");
local L;

---@class SC.Locale.enUS
L = {
	--/ Welcome message /--
	WELCOMEMSG_VERSION = "Prepared with |cnGREEN_FONT_COLOR:%s|r flavor (|cnWHITE_FONT_COLOR:%s|r)!",
	WELCOMEMSG_OPTIONS = "Options available through |cnGREEN_FONT_COLOR:/sc|r or |cnGREEN_FONT_COLOR:/sippycup|r",
	STARTUPMSG_REMINDER_BEHAVIOR_DISABLED = "Reminder behavior set to |cnGREEN_FONT_COLOR:Disabled|r, reminder popups will not be shown!",

	--/ Popup dialog /--
	POPUP_ON_COOLDOWN_TEXT = "On Cooldown",
	POPUP_IN_FLIGHT_TEXT = "Disabled to prevent dismount during flight.",
	POPUP_NOT_IN_PARTY_TEXT = "Disabled as item requires a party.",
	POPUP_FOOD_BUFF_TEXT = "Disappears once food buff is applied. Do not move!",
	POPUP_NOT_IN_INVENTORY_TEXT = "Not in Inventory",
	POPUP_NOT_ENOUGH_IN_INVENTORY_TEXT = "Not Enough (%d Missing)",
	POPUP_INSUFFICIENT_NEXT_REFRESH_TEXT = "insufficient (%d / %d) for next refresh.",
	POPUP_LOW_STACK_COUNT_TEXT = "Low Stack Count!",
	POPUP_NOT_ACTIVE_TEXT = "Not Active!",
	POPUP_EXPIRING_SOON_TEXT = "Expiring Soon!",
	POPUP_IGNORE_TT = "Blocks reminders for this consumable/toy until your next session.",
	POPUP_LINK = "|n|nPress |cnGREEN_FONT_COLOR:CTRL-C|r to copy the highlighted, then paste it in your web browser with |cnGREEN_FONT_COLOR:CTRL-V|r.",
	COPY_SYSTEM_MESSAGE = "Copied to clipboard.",
	POPUP_RELOAD_TITLE = "Reload Interface",
	POPUP_RELOAD_WARNING = "Reload the interface now to apply changes?",
	POPUP_RENAME_PROFILE = "Rename profile '%s'.|nEnter to confirm.",

	--/ Options /--

	-- General options
	OPTIONS_GENERAL_HEADER = "General",
	OPTIONS_GENERAL_WELCOME_NAME = "Startup message",
	OPTIONS_GENERAL_WELCOME_DESC = "Toggles the display of the welcome message.",
	OPTIONS_GENERAL_MINIMAP_NAME = "Minimap Options",
	OPTIONS_GENERAL_MINIMAP_DESC = "Toggles the display of Sippy Cup's minimap options.",
	OPTIONS_GENERAL_MINIMAPBUTTON_NAME = "Minimap button",
	OPTIONS_GENERAL_MINIMAPBUTTON_DESC = "Toggles the display of the minimap button.",
	OPTIONS_GENERAL_ADDONCOMPARTMENT_NAME = "Addon compartment",
	OPTIONS_GENERAL_ADDONCOMPARTMENT_DESC = "Toggles the display of the addon compartment button.|n|n|cnWARNING_FONT_COLOR:Note: This requires the 'Minimap Button' option to be enabled.|r",
	OPTIONS_GENERAL_NEW_FEATURE_NOTIFICATION_NAME = "New Indicator",
	OPTIONS_GENERAL_NEW_FEATURE_NOTIFICATION_DESC = "Toggles whether new features are indicated by an icon.|n|nThe icon will remain until the next minor version; for example, a feature added in 0.6.1 will retain its indicator until 0.7.0.|n|n|cnWARNING_FONT_COLOR:This option requires a UI reload to take effect.|r",

	OPTIONS_GENERAL_POPUPS_HEADER = "Popup Behavior",
	OPTIONS_GENERAL_POPUPS_PRE_EXPIRATION_CHECKS_ENABLE = "Pre-Expiration Reminder",
	OPTIONS_GENERAL_POPUPS_PRE_EXPIRATION_CHECKS_ENABLE_DESC = "Toggles showing pre-expiration reminders shortly before the consumable/toy expires.|n|n|cnWARNING_FONT_COLOR:Not all options support this; see the tooltip when enabled.|r",
	OPTIONS_GENERAL_POPUPS_PRE_EXPIRATION_LEAD_TIMER = "Pre-Expiration Lead Time",
	OPTIONS_GENERAL_POPUPS_PRE_EXPIRATION_LEAD_TIMER_TEXT = "Set the desired time, in minutes, before the pre-expiration reminder popup should be shown (default: 1 minute).|n|n|cnWARNING_FONT_COLOR:If an option does not support the chosen time, it will default to 1 minute, or 15 seconds if 1 minute is not supported.|r",
	OPTIONS_GENERAL_POPUPS_INSUFFICIENT_REMINDER_ENABLE = "Insufficient Reminder",
	OPTIONS_GENERAL_POPUPS_INSUFFICIENT_REMINDER_ENABLE_DESC = "Toggles showing a popup when there is insufficient quantity for the next refresh.",
	OPTIONS_GENERAL_POPUPS_TRACK_TOY_ITEM_CD_ENABLE = "Use Toy Cooldown",
	OPTIONS_GENERAL_POPUPS_TRACK_TOY_ITEM_CD_ENABLE_DESC = "Toggles tracking toy cooldowns from the toy itself instead of its effect, ensuring the popup only appears when the toy can be used.|n|n|cnWARNING_FONT_COLOR:This only affects 'Cooldown Mismatch' toys.|r",
	OPTIONS_GENERAL_POPUPS_IGNORES = "Reset ignored popups",
	OPTIONS_GENERAL_POPUPS_IGNORES_TEXT = "Resets all reminder popups ignored during this session, making them visible again.",

	OPTIONS_GENERAL_REMINDER_BEHAVIOR = "Reminder Behavior",
	OPTIONS_GENERAL_REMINDER_BEHAVIOR_DESC = "Configures the specific conditions under which Sippy Cup displays reminder popups.|n|nAn option is |cnHIGHLIGHT_FONT_COLOR:enabled|r once you've toggled it on in one of the option tabs (Appearance, Effect, Handheld, etc.), and |cnGREEN_FONT_COLOR:active|r while its aura/buff is currently present on your character.",
	OPTIONS_GENERAL_REMINDER_BEHAVIOR_DISABLED = "Disabled",
	OPTIONS_GENERAL_REMINDER_BEHAVIOR_DISABLED_DESC = "Disables all reminder popups entirely; none will ever show.",
	OPTIONS_GENERAL_REMINDER_BEHAVIOR_IC = "In Character Only",
	OPTIONS_GENERAL_REMINDER_BEHAVIOR_IC_DESC = "Triggers reminder popups for every |cnHIGHLIGHT_FONT_COLOR:enabled|r option while your status is |cnGREEN_FONT_COLOR:In Character|r, regardless of whether it's currently active.|n|n|cnWARNING_FONT_COLOR:Note: Requires an RP addon (TRP/MRP/XRP). If none are found, this defaults to 'Always'.|r",
	OPTIONS_GENERAL_REMINDER_BEHAVIOR_SMART = "Smart (Active Only)",
	OPTIONS_GENERAL_REMINDER_BEHAVIOR_SMART_DESC = "Only triggers reminder popups for |cnHIGHLIGHT_FONT_COLOR:enabled|r options that are currently |cnGREEN_FONT_COLOR:active|r.|n|nThis limits alerts to relevant notifications, preventing unnecessary noise.",
	OPTIONS_GENERAL_REMINDER_BEHAVIOR_ALWAYS = "Always (All Options)",
	OPTIONS_GENERAL_REMINDER_BEHAVIOR_ALWAYS_DESC = "Triggers reminder popups for every |cnHIGHLIGHT_FONT_COLOR:enabled|r option, regardless of whether it's currently |cnGREEN_FONT_COLOR:active|r.|n|n|cnWARNING_FONT_COLOR:Note: This can be very frequent, as it evaluates every enabled option.|r",

	OPTIONS_GENERAL_REMINDER_DISABLE_COMBAT_INSTANCE = "Disable in Combat Instances",
	OPTIONS_GENERAL_REMINDER_DISABLE_COMBAT_INSTANCE_DESC = "Combat instances (Dungeons, Raids, etc.) can hide aura information necessary for tracking consumables and toys, making these zones officially unsupported.|n|n|cnWARNING_FONT_COLOR:Note: Issues with popup reminders occurring in these zones while this setting is turned off will not be fixed.|r",

	OPTIONS_GENERAL_LAYOUT_NOTIFICATIONS_HEADER = "Layout & Notifications",
	OPTIONS_GENERAL_LAYOUT_HEADER = "Popup Layout",
	OPTIONS_GENERAL_NOTIFICATIONS_HEADER = "Notifications",
	OPTIONS_GENERAL_POPUPS_POSITION_NAME = "Position",
	OPTIONS_GENERAL_POPUPS_POSITION_DESC = "Select where reminder popups appear on your screen.",
	OPTIONS_GENERAL_POPUPS_POSITION_TOP = "Top (Default)",
	OPTIONS_GENERAL_POPUPS_POSITION_CENTER = "Center",
	OPTIONS_GENERAL_POPUPS_POSITION_BOTTOM = "Bottom",
	OPTIONS_GENERAL_POPUPS_SHOW_AURA_ICON = "Show Aura Icon",
	OPTIONS_GENERAL_POPUPS_SHOW_AURA_ICON_DESC = "Toggles showing the aura's icon on the right side of the popup, separate from the consumable/toy's own icon on the left.|n|nA consumable/toy's link doesn't always represent the aura it actually grants, so this can help confirm the effect that's really being tracked.|n|n|cnWARNING_FONT_COLOR:Disabled by default.|r",
	OPTIONS_GENERAL_POPUPS_ALERT_SOUND_DESC = "Choose the sound to play when a reminder popup appears.",
	OPTIONS_GENERAL_POPUPS_ALERT_SOUND_TEST = "Play"; -- Play the sound without selecting it.
	OPTIONS_GENERAL_POPUPS_SOUND_ENABLE = "Play Sound",
	OPTIONS_GENERAL_POPUPS_SOUND_ENABLE_DESC = "Toggles playing a sound when a reminder popup appears.",
	OPTIONS_GENERAL_POPUPS_FLASHTASKBAR_ENABLE = "Flash Taskbar",
	OPTIONS_GENERAL_POPUPS_FLASHTASKBAR_ENABLE_DESC = "Toggles flashing the taskbar when a reminder popup appears.",

	OPTIONS_GENERAL_ADDONINFO_HEADER = "Addon Info",
	OPTIONS_GENERAL_ADDONINFO_VERSION = "|cnNORMAL_FONT_COLOR:Version:|r %s",
	OPTIONS_GENERAL_ADDONINFO_AUTHOR = "|cnNORMAL_FONT_COLOR:Author:|r %s",
	OPTIONS_GENERAL_ADDONINFO_BUILD = "|cnNORMAL_FONT_COLOR:Build:|r %s",
	OPTIONS_GENERAL_ADDONINFO_BUILD_OUTDATED = title .. " is not optimized for this game build.|n|n|cnWARNING_FONT_COLOR:This may cause unexpected behavior.|r",
	OPTIONS_GENERAL_ADDONINFO_BUILD_CURRENT = title .. " is optimized for your current game build.|n|n|cnGREEN_FONT_COLOR:All features should work as expected.|r",
	OPTIONS_GENERAL_BLUESKY_SHILL_DESC = "Follow me on Bluesky!",

	-- Generic
	OPTIONS_SLIDER_TEXT = "Set the desired stack count for |cnGREEN_FONT_COLOR:%s|r.|n|nReminders will continue until the desired stack count is reached.",
	OPTIONS_DESIRED_STACKS = "Desired stacks",
	OPTIONS_TITLE_EXTRA = "|n|nOn login, a popup will appear for tracked consumables/toys with active stacks. If the 'Only when \"In Character\"' option is enabled, it will also remind you about inactive stacks.",
	OPTIONS_LEGENDA_PRE_EXPIRATION_NAME = "Pre-Expiration Support",
	OPTIONS_LEGENDA_PRE_EXPIRATION_DESC = "This consumable/toy supports pre-expiration reminders and will notify you shortly before it expires when the pre-expiration reminder option is enabled.",
	OPTIONS_LEGENDA_NON_REFRESHABLE_NAME = "Non-Refreshable",
	OPTIONS_LEGENDA_NON_REFRESHABLE_DESC = "Refreshing this consumable/toy early will waste the stack without renewing its effect or timer.",
	OPTIONS_LEGENDA_STACKS_NAME = "Stack Count Support",
	OPTIONS_LEGENDA_STACKS_DESC = "This consumable/toy supports setting a desired stack count and will remind you when your current stacks are below that number.",
	OPTIONS_LEGENDA_NO_AURA_NAME = "Tracking Limitations",
	OPTIONS_LEGENDA_NO_AURA_DESC = "This consumable/toy is harder to track and may occasionally cause irregularities.",
	OPTIONS_LEGENDA_COOLDOWN_NAME = "Cooldown Mismatch",
	OPTIONS_LEGENDA_COOLDOWN_DESC = "This consumable/toy has a longer cooldown than its effect duration, which may cause the reminder popup to appear while the refresh button is still on cooldown.|n|n|cnWARNING_FONT_COLOR:This can be mitigated by enabling 'Use Toy Cooldown' in the General menu.|r",

	-- Appearance
	OPTIONS_TAB_APPEARANCE_TITLE = "Appearance",
	OPTIONS_TAB_APPEARANCE_INSTRUCTION = "These options control all reminders for consumables/toys that alter your appearance.",

	-- Effect
	OPTIONS_TAB_EFFECT_TITLE = "Effect",
	OPTIONS_TAB_EFFECT_INSTRUCTION = "These options control all reminders for consumables/toys that apply a visual.",

	-- Handheld
	OPTIONS_TAB_HANDHELD_TITLE = "Handheld",
	OPTIONS_TAB_HANDHELD_INSTRUCTION = "These options control all reminders for consumables/toys that make your character hold an item.",

	-- Placement
	OPTIONS_TAB_PLACEMENT_TITLE = "Placement",
	OPTIONS_TAB_PLACEMENT_INSTRUCTION = "These options control all reminders for consumables/toys that are placed on the ground.",

	-- Prism
	OPTIONS_TAB_PRISM_TITLE = "Prism",
	OPTIONS_TAB_PRISM_INSTRUCTION = "These options control all reminders for prism consumables/toys that change your appearance.",
	OPTIONS_TAB_PRISM_TIMER = "%s - Timer",
	OPTIONS_TAB_PRISM_TIMER_TEXT = "Set the desired time, in minutes, before the prism pre-expiration reminder popup should be shown (default: %d minutes).|n|n|cnWARNING_FONT_COLOR:If an option does not support the chosen time, it will default to %d minutes.|r",

	-- Size
	OPTIONS_TAB_SIZE_TITLE = "Size",
	OPTIONS_TAB_SIZE_INSTRUCTION = "These options control all reminders for consumables/toys that change your character's size.",

	-- Shared
	OPTIONS_TAB_EMPTY_TOOLTIP = "There are no items for this category in this WoW flavor.",

	--/ Addon Compartment /--
	ADDON_COMPARTMENT_DESC = "|cnGREEN_FONT_COLOR:Left-Click: Open options|nRight-Click: Open profiles|r",

	-- Profiles
	OPTIONS_PROFILES_HEADER = "Profiles",
	OPTIONS_PROFILES_INSTRUCTION = "Settings under the General tab are global, while all consumable/toys settings are profile-specific.",
	OPTIONS_PROFILES_RESETBUTTON_NAME = "Reset Profile",
	OPTIONS_PROFILES_RESETBUTTON_DESC = "Reset the current profile to its default settings.",
	OPTIONS_PROFILES_RESETBUTTON_CONFIRM = "Are you sure you want to reset the current profile to its original defaults?",
	OPTIONS_PROFILES_CURRENTPROFILE = "Current Profile: %s",
	OPTIONS_PROFILES_EXISTINGPROFILES_NAME = "Existing Profiles",
	OPTIONS_PROFILES_EXISTINGPROFILES_DESC = "Select or rename one of your available profiles.",
	OPTIONS_PROFILES_NEWPROFILE_NAME = "New Profile",
	OPTIONS_PROFILES_NEWPROFILE_DESC = "Enter a name for the new profile and press Enter.",
	OPTIONS_PROFILES_NEWPROFILE_CONFIRM = "Are you sure you want to create the profile '%s'?",
	OPTIONS_PROFILES_COPYFROM_NAME = "Copy From",
	OPTIONS_PROFILES_COPYFROM_DESC = "Copy settings from the selected profile into your current profile.",
	OPTIONS_PROFILES_COPYFROM_CONFIRM = "Are you sure you want to copy all settings from '%s'? This will overwrite your current configuration.",
	OPTIONS_PROFILES_DELETEPROFILE_NAME = "Delete Profile",
	OPTIONS_PROFILES_DELETEPROFILE_DESC = "Delete the selected profile from the database.",
	OPTIONS_PROFILES_DELETEPROFILE_CONFIRM = "Are you sure you want to permanently delete the profile '%s'?",
	OPTIONS_PROFILES_RENAMEPROFILE_NAME = "Rename Profile",
	OPTIONS_PROFILES_RENAMEPROFILE_DESC = "Choose a new name for the current profile.",

	-- About Tab
	ABOUT_TITLE = "About",
	ADDONINFO_VERSION = "|cnNORMAL_FONT_COLOR:Version:|r %s",

	-- Search / Filter
	NO_MATCH_ALERT = "No matches found",
	OWNED_ITEMS_ONLY = "Owned Only",
	ENABLED_ITEMS_ONLY = "Enabled Only",
	FILTER_DISABLED_DURING_SEARCH = "The filter is disabled while searching.";

	-- Instruction
	INSTRUCTION_CLICK_TO_TOGGLE_REMINDER = "Click to toggle the reminder.";
	INSTRUCTION_CLICK_TO_CHANGE_STACK = "Click to change the desired stack.";
};

---@class SC.L : SC.Locale.enUS, SC.Localization
SC.Localization = SC.LocalizationClass:New(L);
SC.Localization:RegisterNewLocale("enUS", "English", L);
