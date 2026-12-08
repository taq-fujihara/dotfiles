-- Run with: nvim --clean -l tests/sidekick_rex.lua
local output = {}
vim.api.nvim_ui_send = function(data) output[#output + 1] = data end
local relay = dofile "lua/sidekick_rex.lua"

local existing = #vim.api.nvim_get_autocmds { event = "TermRequest" }
vim.env.REX_BLOCK = nil
relay.setup()
assert(#vim.api.nvim_get_autocmds { event = "TermRequest" } == existing)
vim.env.REX_BLOCK = "test"
relay.setup()

local function terminal(sidekick)
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_set_current_buf(buf)
  if sidekick then vim.b[buf].sidekick_cli = { name = "test" } end
  local job = vim.fn.jobstart(
    { "sh", "-c", "printf '%s' " .. vim.fn.shellescape "\027]7501;state=working:app=test\027\\" .. "; sleep 30" },
    { term = true }
  )
  assert(job > 0)
  return buf, job
end

local normal, normal_job = terminal(false)
vim.wait(100)
assert(#output == 0, "unrelated terminals must be ignored")

local buf, job = terminal(true)
assert(vim.wait(2000, function() return #output == 2 end), "OSC was not relayed")
local root = "sidekick-" .. vim.fn.getpid() .. "/" .. buf
assert(output[1] == "\027]7501;state=idle:app=sidekick:id=" .. root .. "\027\\")
assert(output[2] == "\027]7501;state=working:app=test:id=" .. root .. "\027\\")

local function request(sequence)
  vim.api.nvim_exec_autocmds("TermRequest", { buffer = buf, data = { sequence = sequence } })
end

request "\027]7501;state=blocked:kind=permission:id=worker"
assert(output[#output] == "\027]7501;state=blocked:kind=permission:id=" .. root .. "/worker\027\\")
request "\027]7501;state=clear"
assert(output[#output] == "\027]7501;state=clear:id=" .. root .. "\027\\")

local count = #output
request "\027]52;clipboard"
request "\027]7501;state=working\007"
request("\027]7501;state=working:msg=" .. string.rep("a", 3500))
assert(#output == count, "unrelated, unsafe, or oversized sequences must be ignored")

local response
local send = vim.api.nvim_chan_send
vim.api.nvim_chan_send = function(channel, data)
  assert(channel == job)
  response = data
end
request "\027]7501;?"
assert(response:find("states=idle,working,done,blocked,error", 1, true))
assert(#output == count, "feature queries must stay inside the child terminal")
vim.api.nvim_chan_send = send

vim.fn.jobstop(job)
assert(vim.wait(2000, function() return #output == count + 1 end))
assert(output[#output] == "\027]7501;state=clear:id=" .. root .. "\027\\")
vim.api.nvim_buf_delete(buf, { force = true })
assert(#output == count + 1, "cleanup must not run twice")

local live, live_job = terminal(true)
vim.wait(100)
vim.api.nvim_exec_autocmds("VimLeavePre", {})
assert(output[#output] == "\027]7501;state=clear:id=sidekick-" .. vim.fn.getpid() .. "/" .. live .. "\027\\")
vim.fn.jobstop(live_job)
vim.fn.jobstop(normal_job)
vim.api.nvim_buf_delete(normal, { force = true })
print "sidekick_rex: OK"
