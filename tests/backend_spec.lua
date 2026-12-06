local HOST = "127.0.0.1"

--- Run `define` and wait for its callback. Returns how many times `cb` ran,
--- the arguments of the last call, and whether that call was in a fast event.
local function define(word, dbs, host)
  local calls, err, text, fast = 0, nil, nil, nil
  require("dict.backend").new(host or HOST).define(word, dbs, function(e, t)
    calls = calls + 1
    err, text, fast = e, t, vim.in_fast_event()
  end)
  vim.wait(5000, function()
    return calls > 0
  end)
  -- Give a second, wrong call the chance to happen before counting.
  vim.wait(100)
  return { calls = calls, err = err, text = text, fast = fast }
end

local function server_is_up()
  local ok, proc = pcall(vim.system, { "dict", "-h", HOST, "-D" }, { text = true })
  return ok and proc:wait(2000).code == 0
end

describe("backend.define without the server", function()
  it("calls cb once with no text for no databases", function()
    local r = define("hello", {})
    assert.are.equal(1, r.calls)
    assert.is_nil(r.err)
    assert.are.equal("", r.text)
    assert.is_false(r.fast)
  end)

  it("passes a missing dict to cb as an error", function()
    local path = vim.env.PATH
    vim.env.PATH = "/nonexistent"
    local r = define("hello", { "wn", "wiktionary" })
    vim.env.PATH = path
    assert.are.equal(1, r.calls)
    assert.matches("ENOENT", r.err)
    assert.is_nil(r.text)
    assert.is_false(r.fast)
  end)

  it("passes an unreachable server to cb as an error", function()
    -- .invalid never resolves, so dict exits 41.
    local r = define("hello", { "wn" }, "nonexistent.invalid")
    assert.are.equal(1, r.calls)
    assert.matches("Cannot connect", r.err)
    assert.is_nil(r.text)
  end)
end)

describe("backend.define against the server", function()
  local maybe = server_is_up() and it or pending

  maybe("calls cb once with every database's text, in order", function()
    local r = define("hello", { "wn", "wiktionary" })
    assert.are.equal(1, r.calls)
    assert.is_nil(r.err)
    assert.is_false(r.fast)
    local wn, wikt = r.text:find("[wn]", 1, true), r.text:find("[wiktionary]", 1, true)
    assert.is_truthy(wn and wikt and wn < wikt)
  end)

  maybe("keeps the order of dbs when it is reversed", function()
    local r = define("hello", { "wiktionary", "wn" })
    local wn, wikt = r.text:find("[wn]", 1, true), r.text:find("[wiktionary]", 1, true)
    assert.is_truthy(wn and wikt and wikt < wn)
  end)

  maybe("treats no match as no text, not an error", function()
    local r = define("qzxqzx", { "wn", "wiktionary" })
    assert.are.equal(1, r.calls)
    assert.is_nil(r.err)
    assert.are.equal("", r.text)
  end)

  maybe("passes an unknown database to cb as an error", function()
    local r = define("hello", { "wn", "nosuchdb" })
    assert.are.equal(1, r.calls)
    assert.matches("nosuchdb", r.err)
    assert.is_nil(r.text)
  end)
end)
