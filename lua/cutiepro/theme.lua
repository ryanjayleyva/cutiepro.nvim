local config = require('cutiepro.config')

local M = {}

local highlight_modules = { 'highlights', 'syntax', 'plugins' }

---Build the palette and highlight groups for `options`. Pure: nothing is
---applied and the cached `cutiepro.palette` table is never mutated.
---@param options? cutiepro.Config defaults when omitted
---@return cutiepro.Palette palette
---@return table<string, vim.api.keyset.highlight> groups
function M.setup(options)
	options = options or config.defaults
	local palette = vim.deepcopy(require('cutiepro.palette'))
	options.on_colors(palette)
	-- shortcut: modules still return list-of-pairs until P3; last write wins
	local groups = {}
	for _, module_name in ipairs(highlight_modules) do
		for _, group in
			ipairs(require('cutiepro.' .. module_name).get(palette, options))
		do
			groups[group[1]] = group[2]
		end
	end
	options.on_highlights(groups, palette)
	return palette, groups
end

return M
