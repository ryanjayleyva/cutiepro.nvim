-- Generates the terminal extras from lua/cutiepro/palette.lua
--   nvim --headless -u NONE --cmd 'set rtp^=.' \
--     -c "lua require('cutiepro.extra').build()" -c qa
-- Each generator module in this directory returns { [path] = content }, with
-- paths relative to the repo root. To add a target, create a module and list
-- it below.

local util = require('cutiepro.extra.util')

local M = {}

local generators = {
	'ghostty',
	'wezterm',
	'rex',
	'zsh',
	'terminal',
}

---Every generated file, as { [path relative to the repo root] = content }
---@return table<string, string>
local function generate()
	local files = {}
	for _, name in ipairs(generators) do
		for path, content in pairs(require('cutiepro.extra.' .. name)) do
			files[path] = content
		end
	end
	return files
end

---Write every generated file that differs from what is on disk
function M.build()
	for path, content in vim.spairs(generate()) do
		local full_path = util.repo_root .. '/' .. path
		if util.read_file(full_path) ~= content then
			util.write_file(full_path, content)
			print('wrote ' .. path)
		end
	end
end

---List the files that are out of date and exit 1 if there are any
function M.check()
	local stale = {}
	for path, content in vim.spairs(generate()) do
		if util.read_file(util.repo_root .. '/' .. path) ~= content then
			table.insert(stale, path)
		end
	end
	if #stale > 0 then
		io.stderr:write(
			'out of date, run make extras:\n  ' .. table.concat(stale, '\n  ') .. '\n'
		)
		vim.cmd('cquit 1')
	end
end

return M
