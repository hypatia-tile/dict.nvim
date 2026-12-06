---@class dict.Opts
---@field databases? string[]
---@field host? string

---@class dict.Main
---@field databases string[]
---@field backend dict.Backend
local dict = {}

---@param word string
---@param err string?
---@param text string?
local function show(word, err, text)
  if err then
    vim.notify(err, vim.log.levels.ERROR)
  elseif text == "" then
    vim.notify(('No definitions found for "%s"'):format(word), vim.log.levels.WARN)
  else
    vim.notify(text, vim.log.levels.INFO)
  end
end

---@param opts? dict.Opts
function dict.setup(opts)
  local databases, host = require("dict.default").set_opts(opts or {})
  dict.databases = databases
  dict.backend = require("dict.backend").new(host)
  vim.api.nvim_create_user_command("Dict", function(args)
    local word = args.fargs[1]
    dict.backend.define(word, dict.databases, function(err, text)
      show(word, err, text)
    end)
  end, { nargs = 1, desc = "Look a word up in the dictionary" })
end

return dict
