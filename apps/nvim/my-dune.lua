-- Sand by day, moonlight by night: whichever the shell last wrote into terminal/live.conf, read when Neovim starts.
local here = vim.uv.fs_realpath(debug.getinfo(1, "S").source:sub(2))
local live = io.open(vim.fs.dirname(here) .. "/../../terminal/live.conf")
local night = live ~= nil and live:read("a"):find("night.conf", 1, true) ~= nil
if live then live:close() end

local c = night
  and { ground = "#0b0f18", raised = "#111724", dusk = "#1a2230", edge = "#2c3a50", faint = "#5f6f88", dust = "#8292ab", sand = "#d5deec", spice = "#9db8dc", gold = "#e0dcc0" }
  or { ground = "#14100c", raised = "#1c1610", dusk = "#2a2018", edge = "#4a3a2a", faint = "#8a7760", dust = "#a08a6e", sand = "#e6d5b8", spice = "#d9772f", gold = "#f0c890" }
c.blue, c.red, c.green, c.amber, c.rose, c.teal = "#4a9fe0", "#e0563a", "#c2bf78", "#d9a04a", "#d8a090", "#a4ccc0"

vim.cmd("highlight clear")
vim.o.termguicolors = true
vim.g.colors_name = "my-dune"

local groups = {
  Normal = { fg = c.sand, bg = c.ground }, NormalFloat = { fg = c.sand, bg = c.raised }, FloatBorder = { fg = c.edge, bg = c.raised }, FloatTitle = { fg = c.spice, bg = c.raised },
  Cursor = { fg = c.ground, bg = c.blue }, CursorLine = { bg = c.dusk }, CursorLineNr = { fg = c.sand, bold = true }, LineNr = { fg = c.faint }, SignColumn = {},
  Visual = { bg = "#24425c" }, Search = { fg = c.ground, bg = c.amber }, IncSearch = { fg = c.ground, bg = c.spice }, CurSearch = { link = "IncSearch" }, MatchParen = { fg = c.blue, bold = true },
  Pmenu = { fg = c.sand, bg = c.raised }, PmenuSel = { bg = c.edge }, PmenuSbar = { bg = c.dusk }, PmenuThumb = { bg = c.faint }, WinSeparator = { fg = c.edge }, NonText = { fg = c.edge }, Folded = { fg = c.dust, bg = c.dusk },
  StatusLine = { fg = c.sand, bg = c.dusk }, StatusLineNC = { fg = c.dust, bg = c.raised }, TabLine = { fg = c.dust, bg = c.raised }, TabLineSel = { fg = c.sand, bg = c.ground }, TabLineFill = { bg = c.raised },
  Directory = { fg = c.blue }, Title = { fg = c.spice, bold = true }, ErrorMsg = { fg = c.red }, WarningMsg = { fg = c.amber }, MoreMsg = { fg = c.green }, Question = { fg = c.blue },
  Comment = { fg = c.faint, italic = true }, String = { fg = c.green }, Constant = { fg = c.rose }, Number = { fg = c.rose }, Boolean = { fg = c.rose },
  Identifier = { fg = c.sand }, Function = { fg = c.blue }, Statement = { fg = c.spice }, Keyword = { fg = c.spice }, Operator = { fg = c.dust }, Delimiter = { fg = c.dust },
  PreProc = { fg = c.spice }, Type = { fg = c.gold }, Special = { fg = c.teal }, Underlined = { fg = c.blue, underline = true }, Error = { fg = c.red }, Todo = { fg = c.ground, bg = c.amber, bold = true },
  ["@variable"] = { fg = c.sand }, ["@variable.parameter"] = { fg = c.teal }, ["@variable.member"] = { fg = c.teal }, ["@property"] = { fg = c.teal }, ["@attribute"] = { fg = c.teal }, ["@tag"] = { fg = c.spice },
  DiagnosticError = { fg = c.red }, DiagnosticWarn = { fg = c.amber }, DiagnosticInfo = { fg = c.blue }, DiagnosticHint = { fg = c.teal }, DiagnosticOk = { fg = c.green },
  Added = { fg = c.green }, Changed = { fg = c.blue }, Removed = { fg = c.red }, DiffAdd = { bg = "#2c2f16" }, DiffChange = { bg = "#16293a" }, DiffDelete = { fg = c.red, bg = "#3a1810" }, DiffText = { bg = "#24425c" },
  SnacksDashboardHeader = { fg = c.spice }, SnacksDashboardIcon = { fg = c.blue }, SnacksDashboardDesc = { fg = c.sand }, SnacksDashboardKey = { fg = c.gold }, SnacksDashboardFooter = { fg = c.dust }, SnacksIndent = { fg = c.dusk }, SnacksIndentScope = { fg = c.faint },
}
for name, look in pairs(groups) do vim.api.nvim_set_hl(0, name, look) end
for n, colour in ipairs({ c.dusk, c.red, "#a3a05a", c.amber, c.blue, "#b87a6a", "#7aa89c", c.sand, c.faint, "#f07a5c", c.green, c.gold, "#86c4f2", c.rose, c.teal, "#fff2dc" }) do
  vim.g["terminal_color_" .. n - 1] = colour
end
