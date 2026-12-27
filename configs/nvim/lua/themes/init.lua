-- ═══════════════════════════════════════════════════════════════
--  Neovim theme loader.
--
--  Applies themes/base.lua, reloads it when palette.lua changes,
--  and exposes a small API used by LazyVim and the file watcher.
--
--  The palette switch point is themes/palette.lua; the rofi theme
--  switcher rewrites it, and this module notices the change and
--  re-themes running instances.
-- ═══════════════════════════════════════════════════════════════

local M = {}

local uv = vim.uv or vim.loop
local watcher
local pending_reload = false

local function themes_dir()
    return vim.fn.stdpath("config") .. "/lua/themes"
end

local function active_name()
    local ok, lines = pcall(vim.fn.readfile, themes_dir() .. "/palette.lua")
    if ok then
        for _, line in ipairs(lines) do
            local name = line:match('^%s*return%s+require%("themes%.palettes%.([%w_%-]+)"%)')
            if name then
                return name
            end
        end
    end
    return "nord"
end

local function clear_cache()
    for name in pairs(package.loaded) do
        if name == "themes.palette" or name == "themes.base" or name:match("^themes%.palettes%.") then
            package.loaded[name] = nil
        end
    end
end

-- ── Watcher ──────────────────────────────────────────────────
local function schedule_reload()
    if pending_reload then
        return
    end
    pending_reload = true
    vim.defer_fn(function()
        pending_reload = false
        M.reload()
    end, 60)
end

local function start_watcher()
    if watcher then
        return
    end
    watcher = uv.new_fs_event()
    if not watcher then
        return
    end

    local ok = pcall(function()
        watcher:start(themes_dir(), {}, function(err, filename)
            -- The switch is written atomically (tmp + rename), so the
            -- directory watch is what sees it; filter on the file name
            -- because editors also write swap/backup files here.
            if err then
                return
            end
            if filename and filename ~= "palette.lua" then
                return
            end
            schedule_reload()
        end)
    end)
    if not ok then
        pcall(function()
            watcher:stop()
        end)
        watcher = nil
    end
end

-- ── Public API ───────────────────────────────────────────────
function M.load()
    local name = active_name()
    clear_cache()

    local ok_palette, palette = pcall(require, "themes.palette")
    if not ok_palette then
        vim.notify("Theme: failed to load palette " .. name .. "\n" .. tostring(palette), vim.log.levels.ERROR)
        return
    end
    if type(palette) ~= "table" or type(palette.bg) ~= "string" then
        vim.notify("Theme: palette " .. name .. " is not a color table", vim.log.levels.ERROR)
        return
    end

    local ok_base, base = pcall(require, "themes.base")
    if not ok_base then
        vim.notify("Theme: failed to build highlights for " .. name .. "\n" .. tostring(base), vim.log.levels.ERROR)
        return
    end

    vim.o.termguicolors = true
    vim.o.background = "dark"
    vim.cmd("highlight clear")
    if vim.fn.exists("syntax_on") == 1 then
        vim.cmd("syntax reset")
    end

    for group, spec in pairs(base.groups) do
        vim.api.nvim_set_hl(0, group, spec)
    end
    for i, color in ipairs(base.ansi) do
        vim.g["terminal_color_" .. (i - 1)] = color
    end

    vim.g.colors_name = name
    vim.api.nvim_exec_autocmds("ColorScheme", { modeline = false })

    start_watcher()
end

function M.reload()
    M.load()
end

function M.name()
    return active_name()
end

return M
