---@alias dict.DefineCallback fun(err: string?, text: string?)

---@class dict.Backend
---@field define fun(word: string, dbs: string[], cb: dict.DefineCallback)

local B = {}

--- Turn one `dict` run into an error or the text it contributes.
--- Exit 20 means no match, which is not an error: the database adds no text.
---@param db string
---@param r vim.SystemCompleted
---@return string? err
---@return string text
local function read_result(db, r)
  if r.code == 0 then
    return nil, r.stdout or ""
  elseif r.code == 20 then
    return nil, ""
  end
  return ("%s: %s"):format(db, vim.trim(r.stderr or "")), ""
end

---@param host string
---@return dict.Backend
function B.new(host)
  local backend = {}

  --- Look `word` up in every database of `dbs`, one `dict` process each.
  --- `cb` is called once, outside a fast event, with the first error in the
  --- order of `dbs`, or with every database's text joined in that order.
  ---@param word string
  ---@param dbs string[]
  ---@param cb dict.DefineCallback
  function backend.define(word, dbs, cb)
    local errs, texts = {}, {}
    local remaining = #dbs

    local function finish()
      local found = {}
      for i = 1, #dbs do
        if errs[i] then
          return cb(errs[i], nil)
        end
        if texts[i] ~= "" then
          table.insert(found, texts[i])
        end
      end
      cb(nil, table.concat(found, "\n"))
    end

    local function done(i, err, text)
      errs[i], texts[i] = err, text
      remaining = remaining - 1
      if remaining == 0 then
        vim.schedule(finish)
      end
    end

    if remaining == 0 then
      vim.schedule(finish)
      return
    end

    for i, db in ipairs(dbs) do
      local cmd = { "dict", "-h", host, "-d", db, word }
      local ok, spawn_err = pcall(vim.system, cmd, { text = true }, function(r)
        done(i, read_result(db, r))
      end)
      if not ok then
        done(i, tostring(spawn_err), "")
      end
    end
  end

  return backend
end

return B
