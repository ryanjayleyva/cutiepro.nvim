-- Characterization test: `nvim -l tests/snapshot.lua [--update]`
-- Dumps every highlight cutiepro defines (default and transparent config) and
-- compares it with tests/snapshot/highlights.lua. Each variant runs in a fresh
-- child Neovim, so no state leaks between them. Only groups that differ from
-- Neovim's own pre-colorscheme defaults are recorded, which keeps the snapshot
-- stable across Neovim versions.
local root = vim.fs.dirname(vim.fs.dirname(vim.fn.fnamemodify(arg[0], ':p')))
local snapshot_path = root .. '/tests/snapshot/highlights.lua'
local variants = { 'default', 'transparent' }

-- Child mode: print one variant as JSON on stdout.
if arg[1] == '--child' then
	vim.opt.runtimepath:prepend(root)
	local before = vim.api.nvim_get_hl(0, {})
	if arg[2] == 'transparent' then
		require('cutiepro').setup({ transparent = true })
	end
	vim.cmd.colorscheme('cutiepro')
	local groups = {}
	for name, def in pairs(vim.api.nvim_get_hl(0, {})) do
		if not vim.deep_equal(def, before[name]) then
			groups[name] = def
		end
	end
	local terminal = {}
	for i = 0, 15 do
		terminal[i + 1] = vim.g['terminal_color_' .. i] or vim.NIL
	end
	io.stdout:write(vim.json.encode({
		colors_name = vim.g.colors_name,
		background = vim.o.background,
		termguicolors = vim.o.termguicolors,
		terminal = terminal,
		groups = groups,
	}))
	os.exit(0)
end

local function inspect(v)
	return vim.inspect(v, { newline = ' ', indent = '' })
end

local function dump()
	local data = {}
	for _, variant in ipairs(variants) do
		local res = vim
			.system({
				vim.v.progpath,
				'--clean',
				'-l',
				root .. '/tests/snapshot.lua',
				'--child',
				variant,
			}, { text = true })
			:wait()
		if res.code ~= 0 then
			io.stderr:write(('variant %s failed:\n%s\n'):format(variant, res.stderr))
			os.exit(2)
		end
		data[variant] = vim.json.decode(res.stdout, { luanil = { object = false } })
	end
	return data
end

local function serialize(data)
	local out = { 'return {' }
	for _, variant in ipairs(variants) do
		local d = data[variant]
		table.insert(out, ('\t%s = {'):format(variant))
		for _, k in ipairs({ 'colors_name', 'background', 'termguicolors' }) do
			table.insert(out, ('\t\t%s = %s,'):format(k, inspect(d[k])))
		end
		table.insert(out, ('\t\tterminal = %s,'):format(inspect(d.terminal)))
		table.insert(out, '\t\tgroups = {')
		for name, def in vim.spairs(d.groups) do
			table.insert(out, ('\t\t\t[%q] = %s,'):format(name, inspect(def)))
		end
		table.insert(out, '\t\t},')
		table.insert(out, '\t},')
	end
	table.insert(out, '}')
	return table.concat(out, '\n') .. '\n'
end

local function diff(old, new)
	local lines = {}
	local function cmp(label, a, b)
		if not vim.deep_equal(a, b) then
			table.insert(
				lines,
				('  ~ %s: %s -> %s'):format(label, inspect(a), inspect(b))
			)
		end
	end
	for _, variant in ipairs(variants) do
		local o, n = old[variant] or {}, new[variant]
		table.insert(lines, variant .. ':')
		local start = #lines
		for _, k in ipairs({
			'colors_name',
			'background',
			'termguicolors',
			'terminal',
		}) do
			cmp(k, o[k], n[k])
		end
		local og = o.groups or {}
		for name, def in vim.spairs(n.groups) do
			if og[name] == nil then
				table.insert(lines, ('  + %s = %s'):format(name, inspect(def)))
			else
				cmp(name, og[name], def)
			end
		end
		for name, def in vim.spairs(og) do
			if n.groups[name] == nil then
				table.insert(lines, ('  - %s = %s'):format(name, inspect(def)))
			end
		end
		if #lines == start then
			table.remove(lines)
		end
	end
	return lines
end

local new = dump()

if vim.tbl_contains(arg, '--update') then
	vim.fn.mkdir(vim.fs.dirname(snapshot_path), 'p')
	local f = assert(io.open(snapshot_path, 'w'))
	f:write(serialize(new))
	f:close()
	local count = {}
	for _, v in ipairs(variants) do
		table.insert(count, ('%s=%d'):format(v, vim.tbl_count(new[v].groups)))
	end
	print('snapshot written (groups: ' .. table.concat(count, ', ') .. ')')
	os.exit(0)
end

local chunk = loadfile(snapshot_path)
if not chunk then
	io.stderr:write('missing ' .. snapshot_path .. ', run with --update\n')
	os.exit(1)
end
local lines = diff(chunk(), new)
if #lines > 0 then
	io.stderr:write(
		'highlight snapshot differs:\n' .. table.concat(lines, '\n') .. '\n'
	)
	os.exit(1)
end
print('snapshot ok')
