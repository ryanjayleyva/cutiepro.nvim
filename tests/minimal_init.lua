-- Test bootstrap, used by `make test`. On first run it clones mini.nvim
-- (needs git and network) into .tests/, which is gitignored.
local root = vim.fn.fnamemodify(debug.getinfo(1, 'S').source:sub(2), ':p:h:h')
local mini = root .. '/.tests/mini.nvim'

if not vim.uv.fs_stat(mini) then
	vim.fn.system({
		'git',
		'clone',
		'--depth',
		'1',
		'https://github.com/echasnovski/mini.nvim',
		mini,
	})
	assert(vim.v.shell_error == 0, 'could not clone mini.nvim into ' .. mini)
end

vim.opt.runtimepath:prepend(root)
vim.opt.runtimepath:prepend(mini)
require('mini.test').setup()
