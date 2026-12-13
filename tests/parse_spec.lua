local sections = require("dict.parse").sections

---@param name string
---@return string
local function fixture(name)
  local file = assert(io.open("tests/fixtures/" .. name, "r"))
  local text = file:read("*a")
  file:close()
  return text
end

local WN = fixture("wn-hello.txt")
local WIKT = fixture("wiktionary-mouse.txt")

describe("parse.sections", function()
  it("gives an empty list for an empty text", function()
    assert.are.same({}, sections(""))
  end)

  it("reads WordNet's single definition", function()
    local s = sections(WN)
    assert.are.equal(1, #s)
    assert.are.equal("wn", s[1].db)
    assert.are.equal("WordNet (r) 2.1 (2005)", s[1].name)
    assert.are.same({
      "  hello",
      '      n 1: an expression of greeting; "every morning they exchanged',
      '           polite hellos" [syn: {hello}, {hullo}, {hi}, {howdy}, {how-',
      "           do-you-do}]",
    }, s[1].lines)
  end)

  it("reads both of Wiktionary's definitions, in order", function()
    local s = sections(WIKT)
    assert.are.equal(2, #s)
    for _, section in ipairs(s) do
      assert.are.equal("wiktionary", section.db)
      assert.are.equal("English Wiktionary (2024-09-01)", section.name)
    end
    assert.are.equal(87, #s[1].lines)
    assert.are.equal("  mouse", s[1].lines[1])
    assert.are.equal("  Ref: http://en.wiktionary.org/wiki/mouse", s[1].lines[87])
    assert.are.equal(25, #s[2].lines)
    assert.are.equal("  Mouse", s[2].lines[1])
    assert.are.equal("  Ref: http://en.wiktionary.org/wiki/Mouse", s[2].lines[25])
  end)

  it("keeps lines of only spaces inside a definition", function()
    local spaces = 0
    for _, line in ipairs(sections(WIKT)[1].lines) do
      if line ~= "" and line:match("^ +$") then
        spaces = spaces + 1
      end
    end
    assert.are.equal(8, spaces)
  end)

  it("reads the combined text of several databases as define joins it", function()
    local s = sections(WN .. "\n" .. WIKT)
    assert.are.same({ "wn", "wiktionary", "wiktionary" }, vim.tbl_map(function(x)
      return x.db
    end, s))
    assert.are.same(sections(WN)[1].lines, s[1].lines)
    assert.are.same(sections(WIKT)[2].lines, s[3].lines)
  end)

  it("drops the 'definitions found' lines", function()
    for _, section in ipairs(sections(WN .. "\n" .. WIKT)) do
      for _, line in ipairs(section.lines) do
        assert.is_nil(line:match("definitions? found"))
      end
    end
  end)
end)
