-- Run with: nvim --clean -l tests/sidekick_herdr_app.lua
local dir = vim.fn.tempname()
vim.fn.mkdir(dir, "p", tonumber("700", 8))
vim.env.XDG_CONFIG_HOME = dir .. "/config"
vim.env.XDG_DATA_HOME = dir .. "/data"
vim.env.XDG_STATE_HOME = dir .. "/state"
vim.env.XDG_RUNTIME_DIR = dir
vim.env.HC_SESSION = "sidekick-test-" .. vim.fn.getpid()
vim.env.HC_SOCKET = nil
vim.env.HC_TERMINAL_ID = nil

local tool = {
  name = "test",
  cmd = { "sh", "-c", [[echo ready; while IFS= read -r line; do printf '%s: %s\n' "$SIDEKICK_TEST" "$line"; done]] },
  env = { SIDEKICK_TEST = "received" },
}
package.loaded["sidekick.config"] = { tools = function() return { test = tool } end }
package.loaded["sidekick.util"] = { error = error }
local backend = dofile "lua/sidekick_herdr_app.lua"

local function core(...)
  local out = vim.fn.system { "herdr-core", ... }
  assert(vim.v.shell_error == 0, out)
  return out
end

local ok, err = xpcall(function()
  local session = setmetatable({ cwd = dir, tool = tool }, backend)
  local cmd = assert(session:start()).cmd
  assert(session:is_running())
  local sessions = backend.sessions()
  assert(#sessions == 1 and sessions[1].id == session.id and sessions[1].cwd == dir)
  assert(sessions[1].tool == tool)
  assert(vim.deep_equal(setmetatable(sessions[1], backend):attach().cmd, cmd))

  local job = vim.fn.jobstart(cmd, { term = true })
  assert(job > 0)
  assert(vim.wait(2000, function() return vim.fn.getline(1):find("ready", 1, true) end))
  vim.api.nvim_chan_send(job, "hello\r")
  assert(
    vim.wait(
      2000,
      function() return table.concat(vim.api.nvim_buf_get_lines(0, 0, -1, false), "\n"):find("received: hello", 1, true) end
    ),
    "attached terminal did not receive input"
  )
  vim.fn.jobstop(job)
  assert(session:is_running())

  core("kill", session.mux_session)
  assert(not session:is_running() and #backend.sessions() == 0)
end, debug.traceback)
vim.fn.system { "herdr-core", "server", "stop" }
vim.fn.delete(dir, "rf")
assert(ok, err)
print "sidekick_herdr_app: OK"
