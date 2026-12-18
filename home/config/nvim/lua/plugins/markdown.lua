local job_id = nil

local function start()
  if job_id then
    vim.notify "MkSlides is already running"
    return
  end

  local addr = "127.0.0.1:18473"
  local id = vim.fn.jobstart({
    "mkslides",
    "serve",
    vim.fn.expand "%:p",
    "--dev-addr",
    addr,
    "--open",
  }, {
    detach = false,
    on_exit = function(id)
      if job_id == id then job_id = nil end
    end,
  })

  if id > 0 then
    job_id = id
    vim.notify("MkSlides started on " .. addr, vim.log.levels.INFO)
  else
    vim.notify("Failed to start MkSlides", vim.log.levels.ERROR)
  end
end

local function stop()
  if job_id then
    vim.fn.jobstop(job_id)
    job_id = nil
    vim.notify("MkSlides stopped", vim.log.levels.INFO)
  else
    vim.notify("MkSlides is not running", vim.log.levels.ERROR)
  end
end

vim.api.nvim_create_user_command("MkSlidesStart", start, {})
vim.api.nvim_create_user_command("MkSlidesStop", stop, {})
vim.api.nvim_create_user_command("MkSlidesToggle", function()
  if job_id then
    stop()
  else
    start()
  end
end, {})

return {
  {
    "MeanderingProgrammer/render-markdown.nvim",
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    ft = { "markdown" },
    keys = {
      { "<Leader>mt", ":RenderMarkdown toggle<CR>", desc = "Toggle RenderMarkdown" },
    },
    init = function()
      -- Disable render-markdown by default, since it tends to break hovers provided by LSP
      require("render-markdown").disable()
    end,
    ---@module "render-markdown"
    ---@type render.md.UserConfig
    opts = {
      blink = { enabled = true },
      completions = { lsp = { enabled = true } },
      render_modes = true,
      win_options = {
        showbreak = {
          default = "",
          rendered = "  ",
        },
        breakindent = {
          default = false,
          rendered = true,
        },
        breakindentopt = {
          default = "",
          rendered = "",
        },
      },
      heading = {
        width = { "full", "block" },
        icons = { "", "", "", "", "", "" },
        min_width = 60,
        right_pad = 2,
        left_pad = 0,
      },
      code = {
        sign = false,
        width = "block",
        min_width = 80,
        right_pad = 2,
        left_pad = 2,
        position = "right",
        border = "thick",
      },
      checkbox = {
        unchecked = {
          icon = " ",
        },
        checked = {
          icon = " ",
          scope_highlight = "@markup.strikethrough",
        },
        custom = {
          cancel = {
            raw = "[~]",
            rendered = "󰜺 ",
            scope_highlight = "@markup.strikethrough",
          },
        },
      },
      quote = {
        repeat_linebreak = true,
      },
      pipe_table = {
        preset = "round",
      },
    },
  },
  {
    "ywsrock/nvim-md-preview",
    build = ":MdPreviewInstall",
    keys = {
      { "<Leader>mp", ":MarkdownPreview<CR>", desc = "Preview Markdown" },
    },
    config = function() require("md_preview").setup {} end,
  },
}
