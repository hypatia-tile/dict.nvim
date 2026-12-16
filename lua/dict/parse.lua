---@class dict.Section
---@field db string     the database identifier, e.g. "wn"
---@field name string   the database's name, e.g. "WordNet (r) 2.1 (2005)"
---@field lines string[]

local P = {}

---@param line string
---@return boolean
local function is_blank(line)
  return line:match("^%s*$") ~= nil
end

--- Drop blank lines at both ends, keep everything in between.
---@param lines string[]
---@return string[]
local function trim_blank_edges(lines)
  local first, last = 1, #lines
  while first <= last and is_blank(lines[first]) do
    first = first + 1
  end
  while last >= first and is_blank(lines[last]) do
    last = last - 1
  end
  return vim.list_slice(lines, first, last)
end

--- Split `dict`'s output into one section per definition. Each definition
--- starts with a `From <name> [<db>]:` line; the `N definitions found` lines
--- that start each database's output are dropped.
---@param text string
---@return dict.Section[]
function P.sections(text)
  local sections = {}
  local current
  for _, line in ipairs(vim.split(text, "\n", { plain = true })) do
    local name, db = line:match("^From (.+) %[([^%]]+)%]:$")
    if name then
      current = { db = db, name = name, lines = {} }
      table.insert(sections, current)
    elseif current and not line:match("^%d+ definitions? found$") then
      table.insert(current.lines, line)
    end
  end
  for _, section in ipairs(sections) do
    section.lines = trim_blank_edges(section.lines)
  end
  return sections
end

return P
