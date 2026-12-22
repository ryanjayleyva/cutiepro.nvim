local eq = MiniTest.expect.equality
local config = require('cutiepro.config')
local theme = require('cutiepro.theme')

local T = MiniTest.new_set()

local function options(user)
	return config.extend(config.defaults, user)
end

T['on_colors override takes effect'] = function()
	local cached = require('cutiepro.palette').background
	local palette, groups = theme.setup(options({
		on_colors = function(c)
			c.background = '#000000'
		end,
	}))
	eq(palette.background, '#000000')
	eq(groups.Normal.bg, '#000000')
	-- the module's cached table is untouched
	eq(require('cutiepro.palette').background, cached)
end

T['on_highlights can replace and add groups'] = function()
	local palette = require('cutiepro.palette')
	local _, groups = theme.setup(options({
		on_highlights = function(hl, c)
			hl.Normal = { fg = c.foreground }
			hl.MyGroup = { bold = true }
		end,
	}))
	eq(groups.Normal, { fg = palette.foreground })
	eq(groups.MyGroup, { bold = true })
end

T['bad option types raise'] = function()
	for _, bad in ipairs({
		{ transparent = 'yes' },
		{ on_colors = 1 },
		{ on_highlights = 'nope' },
	}) do
		eq(pcall(options, bad), false, vim.inspect(bad))
	end
	eq(pcall(options, 'nope'), false)
end

T['transparent drops Normal bg but keeps TreesitterContext opaque'] = function()
	local _, groups = theme.setup(options({ transparent = true }))
	eq(groups.Normal.bg, 'NONE')
	eq(groups.TreesitterContext.bg, require('cutiepro.palette').background)
end

return T
