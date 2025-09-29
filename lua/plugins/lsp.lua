---@diagnostic disable: missing-fields
local lsp_servers = {}

-- 获取当前目录下的所有 .lua 文件
local files = vim.fn.glob(vim.fn.stdpath("config") .. "/lua/lsp/*.lua", false, true)

for _, file in ipairs(files) do
  -- 排除 init.lua 自身
  if not file:match("init.lua$") then
    -- 提取文件名作为服务器名称（如 lua_ls.lua → lua_ls）
    local server_name = vim.fn.fnamemodify(file, ":t:r")
    -- 导入配置并添加到服务器列表
    lsp_servers[server_name] = require("lsp." .. server_name)
  end
end

return {
  -- lsp servers
  {
    "neovim/nvim-lspconfig",
    opts = {
      diagnostics = { virtual_text = { prefix = "icons" } },
      capabilities = {
        workspace = {
          didChangeWatchedFiles = {
            dynamicRegistration = false,
          },
        },
      },
      servers = {
        servers = lsp_servers,
      },
    },
  },

  {
    "stevearc/conform.nvim",
    optional = true,
    opts = {
      formatters_by_ft = {
        ["javascript"] = { "dprint", "prettier" },
        ["javascriptreact"] = { "dprint" },
        ["typescript"] = { "dprint", "prettier" },
        ["typescriptreact"] = { "dprint" },
      },
      format_on_save = nil,
      formatters = {
        dprint = {
          condition = function(_, ctx)
            return vim.fs.find({ "dprint.json" }, { path = ctx.filename, upward = true })[1]
          end,
        },
      },
    },
  },
  {
    "mfussenegger/nvim-lint",
    opts = {
      linters_by_ft = {
        lua = { "selene", "luacheck" },
      },
      linters = {
        selene = {
          condition = function(ctx)
            local root = LazyVim.root.get({ normalize = true })
            if root ~= vim.uv.cwd() then
              return false
            end
            return vim.fs.find({ "selene.toml" }, { path = root, upward = true })[1]
          end,
        },
        luacheck = {
          condition = function(ctx)
            local root = LazyVim.root.get({ normalize = true })
            if root ~= vim.uv.cwd() then
              return false
            end
            return vim.fs.find({ ".luacheckrc" }, { path = root, upward = true })[1]
          end,
        },
      },
    },
  },
}
