local M = { priority = 50 }
M.__index = M

local function core(args)
  local out = vim.fn.system(vim.list_extend({ "herdr-core" }, args))
  if vim.v.shell_error ~= 0 then return end
  local ok, result = pcall(vim.json.decode, out)
  if ok and type(result) == "table" then return result end
end

function M:is_running()
  local term = self.mux_session and core { "get", "--json", self.mux_session }
  return term ~= nil and term.state == "live"
end

function M:attach() return { cmd = { "herdr-core", "attach", self.mux_session } } end

function M:start()
  local args = {
    "run",
    "--bg",
    "--json",
    "--outlive-parent",
    "--no-notify",
    "--cwd",
    self.cwd,
    "--label",
    "sidekick=1",
    "--label",
    "sidekick.tool=" .. self.tool.name,
    "--",
  }
  if next(self.tool.env or {}) then
    args[#args + 1] = "env"
    for key, value in pairs(self.tool.env) do
      if value == false then vim.list_extend(args, { "-u", key }) end
    end
    for key, value in pairs(self.tool.env) do
      if value ~= false then args[#args + 1] = key .. "=" .. value end
    end
  end

  local cmd = vim.deepcopy(self.tool.cmd)
  if vim.fs.basename(cmd[1]) == "codex" and not vim.tbl_contains(cmd, "--no-daemon") then
    table.insert(cmd, 2, "--no-daemon")
  end

  local term = core(vim.list_extend(args, cmd))
  if not (term and type(term.address) == "string" and term.state == "live") then
    require("sidekick.util").error "herdr-core: failed to start terminal"
    return
  end

  self.id = "herdr-app: " .. term.address
  self.mux_session = term.address
  self.started = true
  return self:attach()
end

-- Sidekickの接続先ターミナルが入力を処理する。起動失敗時は送信しない。
function M:send() end
function M:submit() end

function M.sessions()
  local list = core { "ls", "--json", "--label", "sidekick=1" }
  if not (list and type(list.terminals) == "table") then return {} end

  local tools = require("sidekick.config").tools()
  local ret = {}
  for _, entry in ipairs(list.terminals) do
    local address = entry.address
    if address and address ~= vim.env.HC_TERMINAL_ID then
      local term = core { "get", "--json", address }
      local tool = term and term.labels and tools[term.labels["sidekick.tool"]]
      if tool and term.state == "live" then
        ret[#ret + 1] = {
          id = "herdr-app: " .. address,
          cwd = term.cwd,
          tool = tool,
          mux_session = address,
        }
      end
    end
  end
  return ret
end

return M
