local function java_home(root)
  if vim.fn.executable(root .. "/bin/java") == 1 then
    return root
  end

  local macos_home = root .. "/Contents/Home"
  if vim.fn.executable(macos_home .. "/bin/java") == 1 then
    return macos_home
  end
end

local function mise_java_runtimes()
  local runtimes = {}
  local install_root = vim.fn.expand("~/.local/share/mise/installs/java")

  for _, major in ipairs({ 21, 25 }) do
    local candidates = vim.fn.glob(install_root .. "/temurin-" .. major .. "*", false, true)
    for _, candidate in ipairs(candidates) do
      local home = java_home(candidate)
      if home then
        table.insert(runtimes, {
          name = "JavaSE-" .. major,
          path = home,
          default = major == 25,
        })
        break
      end
    end
  end

  return runtimes
end

local function lombok_agent()
  local candidates = {}

  local mise_lombok = vim.fn.systemlist({ "mise", "where", "http:lombok" })[1]
  if mise_lombok then
    table.insert(candidates, mise_lombok .. "/lombok.jar")
  end

  table.insert(candidates, vim.fn.expand("$MASON/share/jdtls/lombok.jar"))

  local maven_jars = vim.fn.glob(vim.fn.expand("~/.m2/repository/org/projectlombok/lombok/*/lombok-*.jar"), false, true)
  vim.list_extend(candidates, maven_jars)

  for _, candidate in ipairs(candidates) do
    if vim.fn.filereadable(candidate) == 1 then
      return candidate
    end
  end

  vim.notify("Lombok JAR not found; add Lombok to the Maven/Gradle project first", vim.log.levels.WARN)
end

return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        jdtls = {
          mason = false,
        },
      },
    },
  },
  {
    "mfussenegger/nvim-jdtls",
    opts = function(_, opts)
      local cmd = { vim.fn.exepath("jdtls") }
      local lombok = lombok_agent()
      if lombok then
        table.insert(cmd, "--jvm-arg=-javaagent:" .. lombok)
      end

      opts.cmd = cmd
      opts.dap_main = false
      opts.settings = vim.tbl_deep_extend("force", opts.settings or {}, {
        java = {
          configuration = {
            runtimes = mise_java_runtimes(),
          },
          import = {
            maven = {
              enabled = true,
            },
            gradle = {
              enabled = true,
            },
          },
          inlayHints = {
            parameterNames = {
              enabled = "all",
            },
          },
        },
      })

      return opts
    end,
  },
  {
    "stevearc/conform.nvim",
    opts = function(_, opts)
      opts.formatters = opts.formatters or {}
      opts.formatters["open-java-format"] = {
        command = "open-java-format",
        args = { "-" },
        stdin = true,
      }
      opts.formatters_by_ft = opts.formatters_by_ft or {}
      opts.formatters_by_ft.java = { "open-java-format" }
    end,
  },
}
