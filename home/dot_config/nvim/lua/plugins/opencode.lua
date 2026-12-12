return {
  {
    "nickjvandyke/opencode.nvim",
    -- Pin to latest stable release (OpenCode v1 support); `"*"`/`main` pulls the v2 rewrite.
    version = "v1.0.2",
    dependencies = { { "folke/snacks.nvim", optional = true } },
    -- init = function()
    --   vim.g.opencode_opts = vim.tbl_deep_extend("force", vim.g.opencode_opts or {}, {
    --     server = {
    --       start = function()
    --         require("snacks.terminal").open("opencode --auto --port", { win = { position = "right", enter = false } })
    --       end,
    --     },
    --   })
    -- end,
    keys = {
      {
        "<leader>ot",
        function()
          require("opencode").ask("@this: ")
        end,
        mode = { "n", "x" },
        desc = "Review context in opencode",
      },
      {
        "<leader>oa",
        function()
          require("opencode").ask()
        end,
        mode = { "n", "x" },
        desc = "Draft opencode prompt",
      },
      {
        "<leader>oc",
        function()
          require("opencode").command("agent.cycle")
        end,
        mode = { "n", "x" },
        desc = "Cycle opencode agent",
      },
      {
        "<leader>ox",
        function()
          require("opencode").select()
        end,
        mode = { "n", "x" },
        desc = "Execute opencode action",
      },
      {
        "<leader>oo",
        function()
          require("snacks.terminal").toggle("opencode --auto --port", { win = { position = "right", enter = false } })
        end,
        mode = { "n", "t" },
        desc = "Toggle opencode",
      },
      {
        "<leader>or",
        function()
          return require("opencode").operator("@this ")
        end,
        mode = { "n", "x" },
        expr = true,
        desc = "Add range to opencode",
      },
      {
        "<leader>ol",
        function()
          return require("opencode").operator("@this ") .. "_"
        end,
        expr = true,
        desc = "Add line to opencode",
      },
      {
        "<leader>ob",
        function()
          require("opencode").prompt("@buffer ")
        end,
        desc = "Add buffer to opencode",
      },
      {
        "<C-M-u>",
        function()
          require("opencode").command("session.half.page.up")
        end,
        desc = "Scroll opencode up",
      },
      {
        "<C-M-d>",
        function()
          require("opencode").command("session.half.page.down")
        end,
        desc = "Scroll opencode down",
      },
    },
  },
}
