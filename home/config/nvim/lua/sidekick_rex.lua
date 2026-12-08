local M = {}

function M.setup()
  if not vim.env.REX_BLOCK or not vim.api.nvim_ui_send then return end

  local group = vim.api.nvim_create_augroup("sidekick_rex", { clear = true })
  local buffers = {}
  local prefix = "sidekick-" .. vim.fn.getpid() .. "/"

  local function report(buf, body) vim.api.nvim_ui_send("\027]7501;" .. body .. ":id=" .. prefix .. buf .. "\027\\") end

  local function clear(buf)
    if not buffers[buf] then return end
    report(buf, "state=clear")
    buffers[buf] = nil
  end

  vim.api.nvim_create_autocmd("TermOpen", {
    group = group,
    callback = function(ev)
      local tool = vim.b[ev.buf].sidekick_cli
      if not tool then return end
      buffers[ev.buf] = true
      report(ev.buf, "state=idle:app=sidekick")
    end,
  })

  vim.api.nvim_create_autocmd("TermRequest", {
    group = group,
    callback = function(ev)
      if not buffers[ev.buf] then return end
      local body = ev.data.sequence:match "^\027%]7501;(.*)$"
      if not body then return end
      if body == "?" then
        vim.api.nvim_chan_send(
          vim.bo[ev.buf].channel,
          "\027]7501;?:states=idle,working,done,blocked,error:kinds=permission,question,auth\027\\"
        )
        return
      end
      if #body > 3500 then return end

      local pairs, id = {}, nil
      for pair in (body .. ":"):gmatch "(.-):" do
        local key, value = pair:match "^([a-z]+)=([A-Za-z0-9_.,+/=%-]*)$"
        if not key then return end
        if key == "id" then
          id = value
        else
          pairs[#pairs + 1] = pair
        end
      end

      -- Namespace child records so clear never removes another session's status.
      local root = prefix .. ev.buf
      local target = id and (root .. "/" .. id) or root
      vim.api.nvim_ui_send("\027]7501;" .. table.concat(pairs, ":") .. ":id=" .. target .. "\027\\")
    end,
  })

  vim.api.nvim_create_autocmd({ "TermClose", "BufWipeout" }, {
    group = group,
    callback = function(ev) clear(ev.buf) end,
  })

  vim.api.nvim_create_autocmd("VimLeavePre", {
    group = group,
    callback = function()
      for buf in pairs(buffers) do
        clear(buf)
      end
    end,
  })
end

return M
