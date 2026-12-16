-- Folds treesitter + folds manuels (zf) qui cohabitent en foldmethod=expr.
-- Chaque zf pose une extmark sur la plage : elle suit les éditions, et le foldexpr
-- ajoute +1 niveau aux lignes qu'elle couvre.
-- shortcut: les folds manuels vivent tant que le buffer est chargé (mkview ne les sauve pas)
local M = {}
local ns = vim.api.nvim_create_namespace "manual_folds"

-- {[buf] = {key = tick, ranges = {{s, e}, ...}}} (lignes 1-based), recalculé quand le buffer ou les marks changent
local cache, version = {}, 0

local function ranges(buf)
    local key = vim.b[buf].changedtick .. ":" .. version
    local c = cache[buf]
    if c and c.key == key then
        return c.ranges
    end
    local r = {}
    for _, m in ipairs(vim.api.nvim_buf_get_extmarks(buf, ns, 0, -1, { details = true })) do
        local d = m[4]
        if not d.invalid and d.end_row and d.end_row >= m[2] then
            r[#r + 1] = { m[2] + 1, d.end_row + 1, id = m[1] }
        end
    end
    cache[buf] = { key = key, ranges = r }
    return r
end

function M.expr()
    local lnum = vim.v.lnum
    local ts = vim.treesitter.foldexpr(lnum)
    local r = ranges(vim.api.nvim_get_current_buf())
    if #r == 0 then
        return ts
    end
    local prefix, lvl = ts:match "^([<>]?)(%d+)$"
    if not lvl then
        return ts
    end
    local n, starts = 0, false
    for _, x in ipairs(r) do
        if x[1] <= lnum and lnum <= x[2] then
            n = n + 1
            starts = starts or x[1] == lnum
        end
    end
    return (starts and ">" or prefix) .. (tonumber(lvl) + n)
end

local function refresh(close_at)
    version = version + 1
    vim.wo.foldmethod = "expr" -- réaffecter force le recalcul des folds
    if close_at then
        vim.api.nvim_win_set_cursor(0, { close_at, 0 })
        vim.cmd "silent! normal! zc"
    end
end

local function add(s, e)
    vim.api.nvim_buf_set_extmark(0, ns, s - 1, 0, { end_row = e - 1, invalidate = true })
    refresh(s)
end

-- operatorfunc de zf : marche avec un mouvement (zfap, zfj) et en visuel
function M.op()
    add(vim.fn.line "'[", vim.fn.line "']")
end

function M.zF()
    local s = vim.fn.line "."
    add(s, math.min(s + vim.v.count1 - 1, vim.fn.line "$"))
end

-- zd : supprime le plus petit fold manuel sous le curseur
function M.delete()
    local lnum, best = vim.fn.line ".", nil
    for _, x in ipairs(ranges(0)) do
        if x[1] <= lnum and lnum <= x[2] and (not best or x[2] - x[1] < best[2] - best[1]) then
            best = x
        end
    end
    if not best then
        return vim.notify("pas de fold manuel ici", vim.log.levels.WARN)
    end
    vim.api.nvim_buf_del_extmark(0, ns, best.id)
    refresh()
end

function M.clear()
    vim.api.nvim_buf_clear_namespace(0, ns, 0, -1)
    refresh()
end

return M
