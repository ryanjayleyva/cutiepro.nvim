NVIM ?= nvim
EXTRA = $(NVIM) --headless -u NONE --cmd 'set rtp^=.'

.PHONY: test lint extras extras-check

test:
	$(NVIM) --headless -u tests/minimal_init.lua -c "lua MiniTest.run({ collect = { find_files = function() return vim.fn.globpath('tests', '*_spec.lua', true, true) end } })"

lint: export VIMRUNTIME := $(shell $(NVIM) --headless -u NONE +'echo $$VIMRUNTIME' +q 2>&1)
lint:
	stylua --check lua tests
	lua-language-server --check . --checklevel=Warning

extras:
	$(EXTRA) -c "lua require('cutiepro.extra').build()" -c qa

extras-check:
	$(EXTRA) -c "lua require('cutiepro.extra').check()" -c qa
