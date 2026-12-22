local config = require('cutiepro.config')

local M = {}

---Build the palette and highlight groups for `options`. Pure: nothing is
---applied and the cached `cutiepro.palette` table is never mutated.
---@param options? cutiepro.Config defaults when omitted
---@return cutiepro.Palette palette
---@return table<string, vim.api.keyset.highlight> groups
function M.setup(options)
	options = options or config.defaults
	local palette = vim.deepcopy(require('cutiepro.palette'))
	options.on_colors(palette)
	local groups = require('cutiepro.groups').get(palette, options)
	options.on_highlights(groups, palette)
	return palette, groups
end

return M
