-- Palette for cutiepro.nvim
-- Every color comes from the original theme (github.com/cutiepro/cutiepro)
-- Do not add colors that are not in it, reuse one of the 16 terminal colors
-- - Background, foreground and selection are the theme's own
-- - The names follow the Helix port (github.com/cutiepro/helix) where its
--   hex matches, and the ANSI slot is noted where the name is not obvious
---@class cutiepro.Palette
---@field black string
---@field accent string
---@field strawberry string
---@field sour_apple string
---@field sand string
---@field blue string
---@field magenta string
---@field cyan string
---@field honeycomb string
---@field bright_yellow string
---@field bright_blue string
---@field bright_magenta string
---@field bright_cyan string
---@field background string
---@field background_selection string
---@field foreground string
---@field foreground_bright string
---@field foreground_muted string
---@field border string
---@field color_names table<string, string> maps each hex back to its name
---@field terminal_colors string[] the 16 ANSI colors, entry n is terminal color n - 1
local M = {
	black = '#000000',
	accent = '#e5a1a3',
	strawberry = '#f56e7f',
	sour_apple = '#bec975',
	sand = '#f58669',
	blue = '#42d9c5',
	magenta = '#d286b7',
	cyan = '#37cb8a',
	honeycomb = '#e8d6a7',

	-- The remaining bright terminal colors
	bright_yellow = '#f3b061',
	bright_blue = '#80c5de',
	bright_magenta = '#c3a6cb',
	bright_cyan = '#9ed7a8',

	background = '#181818',
	background_selection = '#383838',

	foreground = '#d5d0c9',
	foreground_bright = '#d7c3ba',
	foreground_muted = '#88847f',
	border = '#2e2a27',
}

-- The 16 terminal colors, in order. Lua lists start at 1, so entry n is
-- terminal color n - 1
local terminal_names = {
	'black',
	'strawberry',
	'sour_apple',
	'sand',
	'blue',
	'magenta',
	'cyan',
	'foreground_muted',
	'border',
	'accent',
	'honeycomb',
	'bright_yellow',
	'bright_blue',
	'bright_magenta',
	'bright_cyan',
	'foreground_bright',
}

M.terminal_colors = {}
for index, name in ipairs(terminal_names) do
	M.terminal_colors[index] = M[name]
end

-- Maps each hex above back to its name, for docs and generators (removed in Phase 4)
M.color_names = {}
for name, hex in pairs(M) do
	if type(hex) == 'string' then
		M.color_names[hex] = name
	end
end

return M
