local eq = MiniTest.expect.equality

local T = MiniTest.new_set()

T['generated extras are up to date'] = function()
	-- check() builds every file in memory and exits 1 if one differs on disk
	local res = vim
		.system({
			vim.v.progpath,
			'--headless',
			'-u',
			'NONE',
			'--cmd',
			'set rtp^=.',
			'-c',
			"lua require('cutiepro.extra').check()",
			'-c',
			'qa',
		}, { text = true })
		:wait()
	eq(res.code, 0, res.stderr)
end

return T
