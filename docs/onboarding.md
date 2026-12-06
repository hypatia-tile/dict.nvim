# Onboarding

A map for someone new to Neovim plugins who wants to work on dict.nvim. It
does not teach; it says what to learn for what you want to do, and links to
where it is explained well. Read a section when you need it, not front to
back.

Inside Neovim, every `:help` link below is also `:help <topic>`, which is
usually the faster way.

## Find your way around this repository

| I want to… | Look at |
|---|---|
| know what the plugin will do and in what order it is built | [`docs/roadmap.md`](roadmap.md): the design decisions, then the steps |
| run the tests | `make test`. It clones plenary.nvim into `.tests/` the first time |
| try `:Dict` without touching my own config | `make dict search_word=hello` |
| know how a step is started, checked and merged | [`step-start`](../.claude/skills/step-start/SKILL.md) and [`step-review`](../.claude/skills/step-review/SKILL.md) |
| look a word up by hand, to see what the plugin receives | `dict -h 127.0.0.1 -d wn hello`; [`dict(1)`](https://linux.die.net/man/1/dict), exit codes under EXIT STATUS |

```text
lua/dict/init.lua      setup(), :Dict, what the user touches
lua/dict/backend.lua   runs `dict`; the only file that knows about it
lua/dict/default.lua   option defaults
tests/*_spec.lua       plenary busted specs
tests/minimal_init.lua the Neovim config `make test` starts with
```

## Lua

Neovim runs LuaJIT, which is Lua 5.1 plus a few extensions. Lua is small:
an afternoon covers what this plugin uses.

| I want to… | Learn | Where |
|---|---|---|
| read Lua at all | syntax, `local`, tables, functions | [Learn Lua in Y minutes](https://learnxinyminutes.com/lua/) |
| understand `{}` as both list and record, and why lists start at 1 | tables | [Programming in Lua, ch. 2–3](https://www.lua.org/pil/contents.html) |
| understand a function that remembers a variable (`B.new(host)`) | closures | [PiL 6.1](https://www.lua.org/pil/6.1.html) |
| split code into files and `require` them | modules | [`:help lua-module-load`](https://neovim.io/doc/user/lua/#lua-module-load), [`:help lua-guide-modules`](https://neovim.io/doc/user/lua-guide/#lua-guide-modules) |
| catch an error instead of crashing | `pcall` | [PiL 8.4](https://www.lua.org/pil/8.4.html) |
| know what `__index` and `setmetatable` are about | metatables (not used yet) | [PiL ch. 13](https://www.lua.org/pil/13.html) |
| look up the exact rules | the reference manual | [Lua 5.1 manual](https://www.lua.org/manual/5.1/), [`:help luaref`](https://neovim.io/doc/user/luaref/) |

## Neovim from Lua

| I want to… | Learn | Where |
|---|---|---|
| get the overall picture first | Lua in Neovim | [`:help lua-guide`](https://neovim.io/doc/user/lua-guide/) (read this one whole) |
| know which functions exist | `vim.*` and `vim.api` | [`:help lua-vim`](https://neovim.io/doc/user/lua/#lua-vim), [`:help vim.api`](https://neovim.io/doc/user/lua/#vim.api) |
| see what a value holds while debugging | `vim.inspect`, `print` | [`:help vim.inspect()`](https://neovim.io/doc/user/lua/#vim.inspect()) |
| show the user a message | `vim.notify` and its levels | [`:help vim.notify()`](https://neovim.io/doc/user/lua/#vim.notify()) |
| read the help itself well | tags, `CTRL-]`, `:helpgrep` | [`:help helphelp`](https://neovim.io/doc/user/helphelp/) |

## What makes a plugin

| I want to… | Learn | Where |
|---|---|---|
| know how Neovim finds `lua/dict/*.lua` | `runtimepath` | [`:help 'runtimepath'`](https://neovim.io/doc/user/options/#%27runtimepath%27) |
| know what runs at startup, and in what order | initialization, `plugin/` | [`:help initialization`](https://neovim.io/doc/user/starting/#initialization), [`:help load-plugins`](https://neovim.io/doc/user/starting/#load-plugins) |
| decide what `setup()` should and should not do | plugin conventions | [`:help lua-plugin`](https://neovim.io/doc/user/lua-plugin/), especially [`lua-plugin-init`](https://neovim.io/doc/user/lua-plugin/#lua-plugin-init) and [`lua-plugin-defer-require`](https://neovim.io/doc/user/lua-plugin/#lua-plugin-defer-require) |
| see the same conventions with reasons | best practices | [nvim-best-practices](https://github.com/nvim-neorocks/nvim-best-practices) |
| add a command like `:Dict` | user commands | [`:help lua-guide-commands-create`](https://neovim.io/doc/user/lua-guide/#lua-guide-commands-create), [`:help nvim_create_user_command()`](https://neovim.io/doc/user/api/#nvim_create_user_command()) |
| know how users will load it | plugin specs (Step 9) | [lazy.nvim spec](https://lazy.folke.io/spec) |

## Running `dict` without freezing the editor (Step 1)

The one idea to get: `vim.system` returns at once and calls you back later,
and that callback runs at a moment when most of the API is off limits.

| I want to… | Learn | Where |
|---|---|---|
| run an external command | `vim.system` and its result | [`:help vim.system()`](https://neovim.io/doc/user/lua/#vim.system()) |
| understand E5560, "not allowed in a fast event" | fast events | [`:help lua-loop-callbacks`](https://neovim.io/doc/user/lua/#lua-loop-callbacks), [`:help vim.in_fast_event()`](https://neovim.io/doc/user/lua/#vim.in_fast_event()) |
| get back to where the API is allowed | `vim.schedule` | [`:help vim.schedule()`](https://neovim.io/doc/user/lua/#vim.schedule()), [`:help vim.schedule_wrap()`](https://neovim.io/doc/user/lua/#vim.schedule_wrap()) |
| wait for a callback in a test or a headless run | `vim.wait` | [`:help vim.wait()`](https://neovim.io/doc/user/lua/#vim.wait()) |
| know what a DICT server actually speaks | the protocol (for a later TCP backend) | [RFC 2229](https://www.rfc-editor.org/rfc/rfc2229) |

## Buffers, windows and floats (Steps 3–5)

| I want to… | Learn | Where |
|---|---|---|
| know the difference between a buffer and a window | the model | [`:help windows`](https://neovim.io/doc/user/windows/) (the intro) |
| make a buffer that is not a file | scratch buffers, `buftype` | [`:help scratch-buffer`](https://neovim.io/doc/user/windows/#scratch-buffer), [`:help nvim_create_buf()`](https://neovim.io/doc/user/api/#nvim_create_buf()) |
| put text in it | `nvim_buf_set_lines` | [`:help nvim_buf_set_lines()`](https://neovim.io/doc/user/api/#nvim_buf_set_lines()) |
| open a float, and later a split | `nvim_open_win` | [`:help api-floatwin`](https://neovim.io/doc/user/api/#api-floatwin), [`:help nvim_open_win()`](https://neovim.io/doc/user/api/#nvim_open_win()) |
| give the buffer its own filetype | `filetype` | [`:help 'filetype'`](https://neovim.io/doc/user/options/#%27filetype%27) |

## Keys (Steps 4–6)

| I want to… | Learn | Where |
|---|---|---|
| map a key from Lua | `vim.keymap.set` | [`:help lua-guide-mappings`](https://neovim.io/doc/user/lua-guide/#lua-guide-mappings), [`:help vim.keymap.set()`](https://neovim.io/doc/user/lua/#vim.keymap.set()) |
| map it in one buffer only | buffer-local mappings | [`:help :map-<buffer>`](https://neovim.io/doc/user/map/#%3Amap-%3Cbuffer%3E) |
| know why plugins should not map global keys | conventions | [`:help lua-plugin-keymaps`](https://neovim.io/doc/user/lua-plugin/#lua-plugin-keymaps) |

## Tests

| I want to… | Learn | Where |
|---|---|---|
| write a spec | `describe`, `it`, `assert` | [busted](https://lunarmodules.github.io/busted/) (plenary implements a subset) |
| know what plenary's runner supports | plenary.test_harness | [plenary.nvim README](https://github.com/nvim-lua/plenary.nvim#plenarytest_harness) |
| skip a spec when the server is down | `pending` | `tests/backend_spec.lua` does it |
| run Neovim without a UI | `--headless` | [`:help --headless`](https://neovim.io/doc/user/starting/#--headless) |

## Types and editor help

| I want to… | Learn | Where |
|---|---|---|
| see hover docs and type errors for this plugin | LuaLS annotations (`---@param`, `---@class`) | [LuaLS annotations](https://luals.github.io/wiki/annotations/), [`:help lua-plugin-type-safety`](https://neovim.io/doc/user/lua-plugin/#lua-plugin-type-safety) |
| get the `vim.*` types in my editor | lazydev.nvim | [lazydev.nvim](https://github.com/folke/lazydev.nvim) |
| write `doc/dict.txt` (Step 9) | help files | [`:help help-writing`](https://neovim.io/doc/user/helphelp/#help-writing) |

## git and GitHub

| I want to… | Where |
|---|---|
| understand commits, branches and merges | [Pro Git, ch. 1–3](https://git-scm.com/book/en/v2) |
| understand pull requests | [GitHub docs: pull requests](https://docs.github.com/en/pull-requests) |
