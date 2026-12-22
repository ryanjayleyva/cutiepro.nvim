local palette = require('cutiepro.palette')
local eq = MiniTest.expect.equality

local T = MiniTest.new_set()

-- WCAG relative luminance of a #rrggbb color
local function luminance(hex)
	local lum = 0
	for i, weight in ipairs({ 0.2126, 0.7152, 0.0722 }) do
		local c = tonumber(hex:sub(2 * i, 2 * i + 1), 16) / 255
		c = c <= 0.03928 and c / 12.92 or ((c + 0.055) / 1.055) ^ 2.4
		lum = lum + weight * c
	end
	return lum
end

local function is_hex(value)
	return type(value) == 'string' and value:match('^#%x%x%x%x%x%x$') ~= nil
end

T['every color is #rrggbb'] = function()
	for name, value in pairs(palette) do
		if name ~= 'terminal_colors' then
			eq(is_hex(value), true, name .. ' = ' .. vim.inspect(value))
		end
	end
end

T['terminal_colors has 16 valid entries'] = function()
	eq(#palette.terminal_colors, 16)
	for i, value in ipairs(palette.terminal_colors) do
		eq(is_hex(value), true, 'terminal_colors ' .. i)
	end
end

T['foreground on background meets WCAG AA (4.5:1)'] = function()
	local a, b = luminance(palette.foreground), luminance(palette.background)
	local ratio = (math.max(a, b) + 0.05) / (math.min(a, b) + 0.05)
	eq(ratio >= 4.5, true, ('contrast ratio %.2f'):format(ratio))
end

return T
