local palette = require('cutiepro.palette')
local eq = MiniTest.expect.equality

local T = MiniTest.new_set()

local function readme()
	local lines = vim.fn.readfile('README.md')
	return table.concat(lines, '\n'):lower()
end

T['every palette hex appears in README.md'] = function()
	local text = readme()
	local missing = {}
	local function check(hex)
		if not text:find(hex:lower(), 1, true) then
			table.insert(missing, hex)
		end
	end
	for _, value in pairs(palette) do
		if type(value) == 'string' then
			check(value)
		end
	end
	for _, value in ipairs(palette.terminal_colors) do
		check(value)
	end
	eq(missing, {})
end

return T
