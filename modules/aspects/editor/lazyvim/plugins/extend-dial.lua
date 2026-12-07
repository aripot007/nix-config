return {
  "monaqa/dial.nvim",

  opts = function(_, opts)
    local augend = require("dial.augend")

    local log_level = augend.constant.new({
      elements = { "LOG_TRACE", "LOG_DEBUG", "LOG_INFO", "LOG_WARN", "LOG_ERROR", "LOG_CRITICAL", "LOG_FATAL" },
      word = true,
      cyclic = false,
    })

    opts.groups = opts.groups or {}
    opts.groups.default = opts.groups.default or {}
    opts.dials_by_ft = opts.groups.dials_by_ft or {}

    table.insert(opts.groups.default, log_level)
  end,
}
