local _, ns = ...

-- The layouts, in the order the settings list them. anchor is the corner of the group that stays put
-- when frames come and go, and when switching layouts.
ns.Layouts = {
	{ key = "down", label = "Vertical, grow down", anchor = "TOPLEFT", axis = "vertical", sign = -1 },
	{ key = "up", label = "Vertical, grow up", anchor = "BOTTOMLEFT", axis = "vertical", sign = 1 },
	{ key = "right", label = "Horizontal, grow right", anchor = "TOPLEFT", axis = "horizontal", sign = 1 },
	{ key = "left", label = "Horizontal, grow left", anchor = "TOPRIGHT", axis = "horizontal", sign = -1 },
	{ key = "center", label = "Horizontal, centered", anchor = "TOP", axis = "horizontal", sign = 0 },
}

ns.LayoutsByKey = {}
for _, layout in ipairs(ns.Layouts) do
	ns.LayoutsByKey[layout.key] = layout
end

-- What each member's buffs and debuffs show. "Yours": buffs from spells you know, whoever cast them, and
-- debuffs you can remove. They come first, at full size; "larger" shrinks the rest (Auras.lua).
ns.BuffFilters = {
	{ key = "all", label = "All buffs", description = "Every buff, yours first." },
	{ key = "larger", label = "All buffs, yours larger", description = "Every buff. Buffs you can cast are larger, and come first." },
	{ key = "castable", label = "Only buffs you can cast", description = "Buffs from spells you know, whoever cast them." },
}
ns.DebuffFilters = {
	{ key = "all", label = "All debuffs", description = "Every debuff, the ones you can remove first." },
	{ key = "larger", label = "All, removable larger", description = "Every debuff. The ones you can remove are larger, and come first." },
	{ key = "removable", label = "Only debuffs you can remove", description = "Only debuffs you can dispel or cure." },
}
ns.BuffFiltersByKey, ns.DebuffFiltersByKey = {}, {}
for _, filter in ipairs(ns.BuffFilters) do
	ns.BuffFiltersByKey[filter.key] = filter
end
for _, filter in ipairs(ns.DebuffFilters) do
	ns.DebuffFiltersByKey[filter.key] = filter
end

ns.ScaleRange = { min = 0.5, max = 2, step = 0.05 }
-- Width 1 draws the bars' fill 1.5 times DibsUI's, wide enough for "First Last". Before 2026-11-19 width 1
-- was DibsUI's own length, so a saved width is converted once (CleanSettings). Shorter than 0.5 leaves no
-- room for "84% - 12.4k" and the name.
ns.WIDTH_BASE = 1.5
ns.WidthRange = { min = 0.5, max = 1.3, step = 0.05 }

-- The party settings: DibsUI-Party's table in the DibsUI-Options profile this character uses.
local DEFAULTS = {
	showBuffs = true,
	showDebuffs = true,
	buffFilter = "castable", -- a key of ns.BuffFilters
	debuffFilter = "all", -- a key of ns.DebuffFilters
	showPlayer = false,
	classIcons = false,
	showSurnames = false, -- first time, copied from DibsUI's Last names (SeedSurnames)
	healthMouseover = false,
	hideTooltipInCombat = false, -- hovering a frame shows its unit's tooltip, except in combat with this on
	layout = "down",
	scale = 1,
	width = 1, -- the health and pet bars' length; times WIDTH_BASE, a multiple of DibsUI's
	theme = "default", -- border art, a key of ns.Themes (Core.lua)
	locked = true,
	-- The layout's anchor corner, relative to the same corner of the screen, in UIParent units.
	point = "TOPLEFT",
	x = 24,
	y = -200,
}

local VALID_POINTS = {
	TOPLEFT = true, TOP = true, TOPRIGHT = true, LEFT = true, CENTER = true, RIGHT = true,
	BOTTOMLEFT = true, BOTTOM = true, BOTTOMRIGHT = true,
}

-- Last names used to follow DibsUI's switch. A profile from before the party frames had their own takes
-- DibsUI's value once, so nobody's names change on update.
local function SeedSurnames(settings)
	if type(settings.showSurnames) == "boolean" or not C_AddOns.IsAddOnLoaded("DibsUI") then
		return
	end
	local ok, dibs = pcall(DibsUIOptions.GetProfile, DibsUIOptions, "DibsUI")
	if ok and type(dibs) == "table" then
		settings.showSurnames = dibs.showSurnames == true
	end
end

-- widthBase is the WIDTH_BASE a profile's width was saved with; profiles from before have none (base 1).
-- The bars keep their length, except that the old default (1) moves to the new one, also 1.
local function ConvertWidth(settings)
	local oldBase = type(settings.widthBase) == "number" and settings.widthBase or 1
	if oldBase ~= ns.WIDTH_BASE and type(settings.width) == "number" and not (oldBase == 1 and settings.width == 1) then
		local step = ns.WidthRange.step
		settings.width = math.floor(settings.width * oldBase / ns.WIDTH_BASE / step + 0.5) * step
	end
	settings.widthBase = ns.WIDTH_BASE
	settings.wideDefault = nil -- from a build that tested a 1.5 default, 2026-11-19
end

function ns.CleanSettings(settings)
	if type(settings) ~= "table" then
		settings = {}
	end
	SeedSurnames(settings)
	ConvertWidth(settings)
	for key, default in pairs(DEFAULTS) do
		if type(settings[key]) ~= type(default) then
			settings[key] = default
		end
	end
	settings.scale = math.min(math.max(settings.scale, ns.ScaleRange.min), ns.ScaleRange.max)
	settings.width = math.min(math.max(settings.width, ns.WidthRange.min), ns.WidthRange.max)
	if not ns.BuffFiltersByKey[settings.buffFilter] then
		settings.buffFilter = DEFAULTS.buffFilter
	end
	if not ns.DebuffFiltersByKey[settings.debuffFilter] then
		settings.debuffFilter = DEFAULTS.debuffFilter
	end
	if not ns.ThemesByKey[settings.theme] then
		settings.theme = DEFAULTS.theme
	end
	if not ns.LayoutsByKey[settings.layout] then
		settings.layout = DEFAULTS.layout
	end
	if not VALID_POINTS[settings.point] then
		settings.point, settings.x, settings.y = DEFAULTS.point, DEFAULTS.x, DEFAULTS.y
	end
	return settings
end

ns.MODULE_KEY = "DibsUI-Party"

-- Registers with DibsUI-Options, which holds the profiles and the settings window. The Party Frames
-- tab is built by Config.lua. Called at ADDON_LOADED, once every file has loaded.
function ns.LoadSettings()
	local options = DibsUIOptions
	options:RegisterModule({
		key = ns.MODULE_KEY,
		addon = ns.ADDON_TITLE,
		title = ns.ADDON_TITLE,
		order = 20,
		slash = "party", -- /dui party
		cleanProfile = ns.CleanSettings,
		tabs = { { label = "Party Frames", build = ns.BuildPartyPage } },
		onProfileChanged = function(settings)
			ns.db = settings
			ns.ApplyProfile()
		end,
		isLocked = function()
			return ns.IsLocked()
		end,
		setLocked = function(locked)
			ns.SetLocked(locked)
		end,
	})
	ns.ListenForThemeRequests()
	ns.db = options:GetProfile(ns.MODULE_KEY)
end

-- After a profile switch (never in combat): every size, place and look from the new settings.
function ns.ApplyProfile()
	ns.LayoutAllBars()
	ns.RequestLayout()
	ns.ApplyPlacement()
	ns.UpdateLook()
	ns.UpdateTheme()
	ns.ApplyAuraFilters()
end
