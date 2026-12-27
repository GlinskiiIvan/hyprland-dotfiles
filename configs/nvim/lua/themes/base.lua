-- ═══════════════════════════════════════════════════════════════
--  Neovim color layer.
--
--  Translates the active palette's semantic tokens into highlight
--  groups and terminal colors.  Imports themes/palette.lua (the
--  palette switch), so never import a palette directly.
--
--  Colors only: startup, caching and the file watcher live in
--  themes/init.lua.
-- ═══════════════════════════════════════════════════════════════

local p = require("themes.palette")

local function rgb(hex)
    hex = hex:gsub("#", "")
    return tonumber(hex:sub(1, 2), 16), tonumber(hex:sub(3, 4), 16), tonumber(hex:sub(5, 6), 16)
end

-- Blend `color` over `base`; used for soft diff/diagnostic surfaces
-- that the palettes deliberately do not list.
local function blend(color, base, alpha)
    local r1, g1, b1 = rgb(color)
    local r2, g2, b2 = rgb(base)
    return string.format(
        "#%02x%02x%02x",
        math.floor(r1 * alpha + r2 * (1 - alpha) + 0.5),
        math.floor(g1 * alpha + g2 * (1 - alpha) + 0.5),
        math.floor(b1 * alpha + b2 * (1 - alpha) + 0.5)
    )
end

local function tint(color, alpha)
    return blend(color, p.bg, alpha)
end

-- Syntax accents; fall back to semantic tokens so a palette that
-- omits them still loads.
local red = p.red or p.urgent
local orange = p.orange or p.warning
local yellow = p.yellow or p.warning
local green = p.green or p.success
local cyan = p.cyan or p.accent
local blue = p.blue or p.info
local purple = p.purple or p.accent_alt

local groups = {}
local function hl(name, spec)
    groups[name] = spec
end
local function link(name, target)
    groups[name] = { link = target }
end

-- ── Editor UI ────────────────────────────────────────────────
hl("Normal", { fg = p.fg, bg = p.bg })
hl("NormalNC", { fg = p.fg, bg = p.bg })
hl("NormalFloat", { fg = p.fg, bg = p.bg_alt })
hl("NormalSB", { fg = p.fg, bg = p.bg_alt })
hl("FloatBorder", { fg = p.stroke, bg = p.bg_alt })
hl("FloatTitle", { fg = p.accent, bg = p.bg_alt, bold = true })
hl("FloatFooter", { fg = p.fg_muted, bg = p.bg_alt })
hl("EndOfBuffer", { fg = p.bg })
hl("Cursor", { fg = p.bg, bg = p.fg })
hl("lCursor", { fg = p.bg, bg = p.fg })
hl("CursorIM", { fg = p.bg, bg = p.fg })
hl("TermCursor", { fg = p.bg, bg = p.fg })
hl("TermCursorNC", { fg = p.bg, bg = p.bg_muted })
hl("CursorLine", { bg = p.bg_alt })
hl("CursorColumn", { bg = p.bg_alt })
hl("ColorColumn", { bg = p.bg_alt })
hl("CursorLineNr", { fg = p.accent, bold = true })
hl("LineNr", { fg = p.fg_muted })
hl("LineNrAbove", { fg = p.fg_muted })
hl("LineNrBelow", { fg = p.fg_muted })
hl("SignColumn", { fg = p.fg_muted, bg = p.bg })
hl("CursorLineSign", { bg = p.bg_alt })
hl("FoldColumn", { fg = p.fg_muted, bg = p.bg })
hl("CursorLineFold", { bg = p.bg_alt })
hl("Visual", { bg = p.bg_muted })
hl("VisualNOS", { bg = p.bg_muted })
hl("Search", { fg = p.bg, bg = p.warning })
hl("IncSearch", { fg = p.bg, bg = orange })
hl("CurSearch", { link = "IncSearch" })
hl("Substitute", { fg = p.bg, bg = p.urgent })
hl("MatchParen", { fg = p.accent, bg = p.bg_muted, bold = true })

-- ── Popups ───────────────────────────────────────────────────
hl("Pmenu", { fg = p.fg, bg = p.bg_alt })
hl("PmenuSel", { fg = p.bg, bg = p.accent })
hl("PmenuKind", { fg = p.accent, bg = p.bg_alt })
hl("PmenuKindSel", { fg = p.bg, bg = p.accent })
hl("PmenuExtra", { fg = p.fg_muted, bg = p.bg_alt })
hl("PmenuExtraSel", { fg = p.bg, bg = p.accent })
hl("PmenuSbar", { bg = p.bg_elevated })
hl("PmenuThumb", { bg = p.bg_muted })
hl("PmenuBorder", { fg = p.stroke, bg = p.bg_alt })
hl("PmenuMatch", { fg = p.accent, bg = p.bg_alt, bold = true })
hl("PmenuMatchSel", { fg = p.bg, bg = p.accent, bold = true })

-- ── Bars ─────────────────────────────────────────────────────
hl("StatusLine", { fg = p.fg_alt, bg = p.bg_alt })
hl("StatusLineNC", { fg = p.fg_muted, bg = p.bg_alt })
hl("StatusLineTerm", { fg = p.fg_alt, bg = p.bg_alt })
hl("StatusLineTermNC", { fg = p.fg_muted, bg = p.bg_alt })
hl("WinBar", { fg = p.fg, bg = p.bg, bold = true })
hl("WinBarNC", { fg = p.fg_muted, bg = p.bg })
hl("TabLine", { fg = p.fg_muted, bg = p.bg_alt })
hl("TabLineFill", { fg = p.fg_muted, bg = p.bg_alt })
hl("TabLineSel", { fg = p.bg, bg = p.accent, bold = true })
hl("VertSplit", { fg = p.stroke, bg = p.bg })
hl("WinSeparator", { fg = p.stroke, bg = p.bg })

-- ── Messages ─────────────────────────────────────────────────
hl("Title", { fg = p.accent, bold = true })
hl("Directory", { fg = p.accent })
hl("ErrorMsg", { fg = p.urgent, bold = true })
hl("WarningMsg", { fg = p.warning })
hl("MoreMsg", { fg = p.success })
hl("ModeMsg", { fg = p.fg, bold = true })
hl("MsgArea", { fg = p.fg_alt, bg = p.bg })
hl("MsgSeparator", { fg = p.stroke, bg = p.bg_alt })
hl("Question", { fg = p.success })
hl("NonText", { fg = p.bg_muted })
hl("SpecialKey", { fg = p.fg_muted })
hl("Whitespace", { fg = p.bg_elevated })
hl("Conceal", { fg = p.fg_muted, bg = p.bg })
hl("QuickFixLine", { bg = p.bg_alt })
hl("WildMenu", { fg = p.bg, bg = p.accent })

-- ── Spelling ─────────────────────────────────────────────────
hl("SpellBad", { undercurl = true, sp = p.urgent })
hl("SpellCap", { undercurl = true, sp = p.warning })
hl("SpellLocal", { undercurl = true, sp = p.info })
hl("SpellRare", { undercurl = true, sp = purple })

-- ── Diff / git hunks ─────────────────────────────────────────
local diff_add = tint(green, 0.15)
local diff_change = tint(blue, 0.15)
local diff_delete = tint(red, 0.15)
local diff_text = tint(p.accent, 0.35)

hl("DiffAdd", { bg = diff_add })
hl("DiffChange", { bg = diff_change })
hl("DiffDelete", { fg = red, bg = diff_delete })
hl("DiffText", { bg = diff_text })
hl("diffAdded", { fg = green })
hl("diffRemoved", { fg = red })
hl("diffChanged", { fg = blue })
hl("diffOldFile", { fg = yellow })
hl("diffNewFile", { fg = green })
hl("diffFile", { fg = p.accent })
hl("diffLine", { fg = p.fg_muted })
hl("diffIndexLine", { fg = purple })
hl("Added", { fg = green })
hl("Changed", { fg = blue })
hl("Removed", { fg = red })

-- ── Diagnostics ──────────────────────────────────────────────
for kind, color in pairs({
    Error = red,
    Warn = yellow,
    Info = blue,
    Hint = p.accent_alt,
    Ok = green,
}) do
    hl("Diagnostic" .. kind, { fg = color })
    hl("DiagnosticSign" .. kind, { fg = color, bg = p.bg })
    hl("DiagnosticVirtualText" .. kind, { fg = color, bg = tint(color, 0.1) })
    hl("DiagnosticUnderline" .. kind, { undercurl = true, sp = color })
    hl("DiagnosticFloating" .. kind, { fg = color, bg = p.bg_alt })
end
hl("DiagnosticUnnecessary", { fg = p.fg_muted })
hl("DiagnosticDeprecated", { fg = p.fg_muted, strikethrough = true })

-- ── LSP ──────────────────────────────────────────────────────
hl("LspReferenceText", { bg = p.bg_muted })
hl("LspReferenceRead", { bg = p.bg_muted })
hl("LspReferenceWrite", { bg = p.bg_muted })
hl("LspReferenceTarget", { bg = p.bg_muted })
hl("LspInlayHint", { fg = p.fg_muted, bg = p.bg_alt, italic = true })
hl("LspCodeLens", { fg = p.fg_muted })
hl("LspCodeLensSeparator", { fg = p.bg_muted })
hl("LspSignatureActiveParameter", { fg = orange, bg = tint(orange, 0.15) })
link("LspInfoBorder", "FloatBorder")

-- ── Legacy syntax ────────────────────────────────────────────
hl("Comment", { fg = p.fg_muted, italic = true })
hl("Constant", { fg = orange })
hl("String", { fg = green })
hl("Character", { fg = green })
hl("Number", { fg = purple })
hl("Boolean", { fg = orange })
hl("Float", { fg = purple })
hl("Identifier", { fg = p.fg })
hl("Function", { fg = p.accent })
hl("Statement", { fg = blue })
hl("Conditional", { fg = blue })
hl("Repeat", { fg = blue })
hl("Label", { fg = blue })
hl("Operator", { fg = p.accent_alt })
hl("Keyword", { fg = blue })
hl("Exception", { fg = red })
hl("PreProc", { fg = p.accent_alt })
hl("Include", { fg = blue })
hl("Define", { fg = blue })
hl("Macro", { fg = purple })
hl("PreCondit", { fg = p.accent_alt })
hl("Type", { fg = p.accent_alt })
hl("StorageClass", { fg = blue })
hl("Structure", { fg = p.accent_alt })
hl("Typedef", { fg = p.accent_alt })
hl("Special", { fg = cyan })
hl("SpecialChar", { fg = orange })
hl("Tag", { fg = blue })
hl("Delimiter", { fg = p.fg_alt })
hl("SpecialComment", { fg = p.fg_muted, italic = true })
hl("Debug", { fg = red })
hl("Underlined", { fg = p.accent, underline = true })
hl("Ignore", { fg = p.fg_muted })
hl("Error", { fg = red })
hl("Todo", { fg = p.bg, bg = yellow, bold = true })

-- ── Treesitter ───────────────────────────────────────────────
hl("@variable", { fg = p.fg })
hl("@variable.builtin", { fg = orange, italic = true })
hl("@variable.parameter", { fg = p.fg_alt })
hl("@variable.member", { fg = p.accent })
hl("@constant", { fg = orange })
hl("@constant.builtin", { fg = orange, italic = true })
hl("@constant.macro", { fg = purple })
hl("@module", { fg = p.accent_alt })
hl("@label", { fg = blue })
hl("@string", { fg = green })
hl("@string.documentation", { fg = green, italic = true })
hl("@string.regexp", { fg = yellow })
hl("@string.escape", { fg = orange })
hl("@string.special", { fg = green })
hl("@string.special.symbol", { fg = orange })
hl("@string.special.path", { fg = green })
hl("@string.special.url", { fg = p.accent, underline = true })
hl("@character", { fg = green })
hl("@character.special", { fg = orange })
hl("@boolean", { fg = orange })
hl("@number", { fg = purple })
hl("@number.float", { fg = purple })
hl("@type", { fg = p.accent_alt })
hl("@type.builtin", { fg = p.accent_alt, italic = true })
hl("@type.definition", { fg = p.accent_alt })
hl("@attribute", { fg = blue })
hl("@property", { fg = p.accent })
hl("@function", { fg = p.accent })
hl("@function.builtin", { fg = p.accent, italic = true })
hl("@function.call", { fg = p.accent })
hl("@function.macro", { fg = purple })
hl("@function.method", { fg = p.accent })
hl("@function.method.call", { fg = p.accent })
hl("@constructor", { fg = p.accent })
hl("@operator", { fg = p.accent_alt })
hl("@keyword", { fg = blue })
hl("@keyword.coroutine", { fg = blue, italic = true })
hl("@keyword.function", { fg = blue })
hl("@keyword.operator", { fg = blue })
hl("@keyword.import", { fg = blue })
hl("@keyword.type", { fg = blue })
hl("@keyword.modifier", { fg = blue })
hl("@keyword.repeat", { fg = blue })
hl("@keyword.return", { fg = blue, italic = true })
hl("@keyword.debug", { fg = red })
hl("@keyword.exception", { fg = red })
hl("@keyword.conditional", { fg = blue })
hl("@keyword.conditional.ternary", { fg = blue })
hl("@keyword.directive", { fg = blue })
hl("@keyword.directive.define", { fg = blue })
hl("@punctuation.delimiter", { fg = p.fg_alt })
hl("@punctuation.bracket", { fg = p.fg_alt })
hl("@punctuation.special", { fg = orange })
hl("@comment", { fg = p.fg_muted, italic = true })
hl("@comment.documentation", { fg = p.fg_muted, italic = true })
hl("@comment.error", { fg = p.bg, bg = red })
hl("@comment.warning", { fg = p.bg, bg = yellow })
hl("@comment.todo", { fg = p.bg, bg = orange, bold = true })
hl("@comment.note", { fg = p.bg, bg = cyan })

-- Markup / text
hl("@markup.heading", { fg = p.accent, bold = true })
for level = 1, 6 do
    link("@markup.heading." .. level, "@markup.heading")
end
hl("@markup.strong", { fg = p.fg_bright, bold = true })
hl("@markup.italic", { fg = p.fg, italic = true })
hl("@markup.strikethrough", { strikethrough = true })
hl("@markup.underline", { underline = true })
hl("@markup.link", { fg = p.accent })
hl("@markup.link.label", { fg = p.accent_alt })
hl("@markup.link.url", { fg = p.accent, underline = true })
hl("@markup.raw", { fg = orange })
hl("@markup.raw.block", { fg = p.fg })
hl("@markup.list", { fg = orange })
hl("@markup.list.checked", { fg = green })
hl("@markup.list.unchecked", { fg = p.fg_muted })
hl("@markup.quote", { fg = p.fg_muted, italic = true })
hl("@markup.environment", { fg = blue })
hl("@markup.environment.name", { fg = p.accent })
hl("@markup.math", { fg = p.accent_alt })
hl("@markup.diff.add", { fg = green })
hl("@markup.diff.delete", { fg = red })
hl("@diff.plus", { fg = green })
hl("@diff.minus", { fg = red })
hl("@diff.delta", { fg = blue })
link("@text", "Normal")
link("@text.strong", "@markup.strong")
link("@text.emphasis", "@markup.italic")
link("@text.underline", "@markup.underline")
link("@text.strike", "@markup.strikethrough")
link("@text.title", "@markup.heading")
link("@text.literal", "@markup.raw")
link("@text.uri", "@markup.link.url")
link("@text.todo", "@comment.todo")
link("@text.note", "@comment.note")
link("@text.warning", "@comment.warning")
link("@text.danger", "@comment.error")
link("@text.diff.add", "@markup.diff.add")
link("@text.diff.delete", "@markup.diff.delete")
hl("@conceal", { fg = p.fg_muted })

-- ── Git signs ────────────────────────────────────────────────
for kind, color in pairs({
    Add = green,
    Change = blue,
    Delete = red,
    Topdelete = red,
    Changedelete = purple,
    Untracked = p.fg_muted,
}) do
    hl("GitSigns" .. kind, { fg = color })
    hl("GitSigns" .. kind .. "Nr", { fg = color })
    hl("GitSigns" .. kind .. "Ln", { fg = color, bg = tint(color, 0.15) })
    hl("GitSigns" .. kind .. "Inline", { bg = tint(color, 0.25) })
end
hl("GitGutterAdd", { fg = green })
hl("GitGutterChange", { fg = blue })
hl("GitGutterDelete", { fg = red })
hl("GitGutterChangeDelete", { fg = purple })

-- ── Plugin surfaces that do not link to standard groups ──────
hl("DashboardHeader", { fg = p.accent, bold = true })
hl("DashboardCenter", { fg = p.fg })
hl("DashboardShortCut", { fg = purple })
hl("DashboardFooter", { fg = p.fg_muted, italic = true })

hl("WhichKey", { fg = p.accent })
hl("WhichKeyGroup", { fg = blue })
hl("WhichKeyDesc", { fg = p.fg })
hl("WhichKeySeparator", { fg = p.fg_muted })
hl("WhichKeyFloat", { bg = p.bg_alt })
hl("WhichKeyBorder", { fg = p.stroke, bg = p.bg_alt })
hl("WhichKeyValue", { fg = p.fg_muted })
hl("WhichKeyTitle", { fg = p.accent, bold = true })

return {
    groups = groups,
    -- ANSI 0–15, matching the Kitty palette's color0…color15
    ansi = {
        p.bg_alt, -- black
        red, -- red
        green, -- green
        yellow, -- yellow
        blue, -- blue
        purple, -- magenta
        p.accent, -- cyan
        p.fg_alt, -- white
        p.bg_muted, -- bright black
        red, -- bright red
        green, -- bright green
        yellow, -- bright yellow
        blue, -- bright blue
        purple, -- bright magenta
        p.accent_alt, -- bright cyan
        p.fg_bright, -- bright white
    },
}
