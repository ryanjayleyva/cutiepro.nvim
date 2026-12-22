local palette = require('cutiepro.palette')
local eq = MiniTest.expect.equality

-- Colors that are not in the palette, so a match proves the theme set them
local plugin_default_color = '#123456'
local plugin_stale_color = '#00ff00'

local function to_hex(color)
	return color and string.format('#%06x', color) or 'NONE'
end

local function fg(name)
	return to_hex(vim.api.nvim_get_hl(0, { name = name, link = false }).fg)
end

local function bg(name)
	return to_hex(vim.api.nvim_get_hl(0, { name = name, link = false }).bg)
end

local function defined(name)
	return not vim.tbl_isempty(vim.api.nvim_get_hl(0, { name = name }))
end

local T = MiniTest.new_set({
	hooks = {
		pre_case = function()
			vim.cmd.colorscheme('cutiepro')
		end,
		post_case = function()
			require('cutiepro').setup({ transparent = false })
		end,
	},
})

T['colorscheme is active'] = function()
	eq(vim.g.colors_name, 'cutiepro')
end

T['highlight groups resolve palette values'] = function()
	eq(bg('Normal'), palette.background)
	eq(fg('Normal'), palette.foreground)
	eq(fg('Comment'), palette.foreground_muted)
	eq(fg('String'), palette.sour_apple)
	eq(fg('Function'), palette.bright_magenta)
	eq(fg('@keyword'), palette.strawberry)
	eq(bg('Visual'), palette.background_selection)
	eq(vim.g.terminal_color_0, palette.terminal_colors[1])
	eq(vim.g.terminal_color_11, palette.bright_yellow)
end

T['ANSI-derived groups use the intended entries'] = function()
	eq(fg('DiagnosticWarn'), palette.bright_yellow)
	eq(fg('DiagnosticInfo'), palette.bright_blue)
end

T['every group keeps at least one attribute'] = function()
	for name, definition in
		---@diagnostic disable-next-line: missing-fields
		pairs(require('cutiepro.groups').get(palette, { transparent = false }))
	do
		eq(next(definition) ~= nil, true, name .. ' has attributes')
	end
end

T['palette exposes 16 ANSI colors'] = function()
	eq(#palette.terminal_colors, 16)
end

T['re-applying is idempotent'] = function()
	local before = vim.api.nvim_get_hl(0, {})
	vim.cmd.colorscheme('cutiepro')
	eq(vim.deep_equal(before, vim.api.nvim_get_hl(0, {})), true)
end

T['plugin groups are defined without the plugins'] = function()
	for _, name in ipairs({
		'TelescopeSelection',
		'TelescopePromptCounter',
		'GitSignsAdd',
		'CmpItemKind',
		'IblIndent',
		'TreesitterContext',
		'DapBreakpoint',
		'NeotestPassed',
		'NeotestTest',
		'NeotestFocused',
		'NeotestBorder',
		'MasonHeader',
		'KulalaOpenAPIMethodGet',
		'dbui_connection_ok',
	}) do
		eq(defined(name), true, name .. ' defined')
	end
end

T['lualine theme loads independently of lualine'] = function()
	local lualine = require('lualine.themes.cutiepro')
	eq(lualine.normal.a.bg, palette.accent)
	eq(lualine.visual.a.bg, palette.bright_blue)
	eq(lualine.command.a.bg, palette.bright_yellow)
end

T['switching away and back works'] = function()
	vim.cmd.colorscheme('default')
	vim.cmd.colorscheme('cutiepro')
	eq(vim.g.colors_name, 'cutiepro')
end

T['transparent applies and reverts'] = function()
	require('cutiepro').setup({ transparent = true })
	eq(bg('Normal'), 'NONE')
	eq(bg('NormalFloat'), 'NONE')
	-- The sticky context stays opaque so scrolling code does not show through
	eq(bg('TreesitterContext'), palette.background)
	require('cutiepro').setup({ transparent = false })
	eq(bg('Normal'), palette.background)
	eq(bg('NormalFloat'), palette.border)
end

T['ColorScheme autocmd defaults survive reload'] = function()
	local id = vim.api.nvim_create_autocmd('ColorScheme', {
		callback = function()
			vim.cmd(
				'highlight default SmokePluginDefault guifg=' .. plugin_default_color
			)
		end,
	})
	require('cutiepro').setup({ transparent = false })
	vim.api.nvim_del_autocmd(id)
	eq(fg('SmokePluginDefault'), plugin_default_color)
	eq(defined('NeotestFocused'), true)
end

T['dbui colors are reapplied when its buffer opens'] = function()
	vim.api.nvim_set_hl(0, 'dbui_connection_ok', { fg = plugin_stale_color })
	vim.bo.filetype = 'dbui'
	vim.wait(200, function()
		return fg('dbui_connection_ok') == palette.sour_apple
	end)
	eq(fg('dbui_connection_ok'), palette.sour_apple)
	vim.bo.filetype = ''
end

return T
