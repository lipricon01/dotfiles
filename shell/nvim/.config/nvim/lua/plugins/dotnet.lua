return {
  {
    "mason-org/mason.nvim",
    opts = function(_, opts)
      opts.ensure_installed = opts.ensure_installed or {}
      table.insert(opts.ensure_installed, "csharp-language-server")
    end,
  },
  {
    "Decodetalkers/csharpls-extended-lsp.nvim",
    lazy = true,
  },
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        omnisharp = { enabled = false },
        csharp_ls = {
          cmd = function(dispatchers, config)
            return vim.lsp.rpc.start({ "csharp-ls", "--features", "metadata-uris" }, dispatchers, {
              cwd = config.cmd_cwd or config.root_dir,
              env = config.cmd_env,
              detached = config.detached,
            })
          end,
          handlers = {
            ["textDocument/definition"] = function(...)
              return require("csharpls_extended").handler(...)
            end,
          },
          keys = {
            {
              "gd",
              function()
                require("csharpls_extended").lsp_definitions()
              end,
              desc = "Goto Definition",
            },
          },
        },
      },
    },
  },
}
