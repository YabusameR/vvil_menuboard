local L = Config.Limits
local last = {}

local function trim(s) return (type(s) == 'string' or type(s) == 'number') and tostring(s):match('^%s*(.-)%s*$') or '' end

local function imageOk(url)
    local host = #url <= 500 and not url:find('[%s"\'<>\\]') and url:match('^https://([%w%.%-]+)/')
    if not host then return false end
    for _, d in ipairs(Config.ImageHosts) do
        if host == d or host:sub(-#d - 1) == '.' .. d then return true end
    end
    return false
end

CreateThread(function()
    MySQL.query.await([[CREATE TABLE IF NOT EXISTS vvil_menuboard (
        job VARCHAR(64) NOT NULL PRIMARY KEY, data LONGTEXT NULL, edit_grade INT NULL, updated INT NOT NULL DEFAULT 0, updated_by VARCHAR(100) NULL
    ) DEFAULT CHARSET=utf8mb4]])
    MySQL.query.await([[CREATE TABLE IF NOT EXISTS vvil_menuboard_history (
        id INT NOT NULL AUTO_INCREMENT PRIMARY KEY, job VARCHAR(64) NOT NULL, data LONGTEXT NOT NULL, saved INT NOT NULL, saved_by VARCHAR(100) NULL, INDEX (job, id)
    ) DEFAULT CHARSET=utf8mb4]])
end)

local function rowOf(job) return MySQL.single.await('SELECT * FROM vvil_menuboard WHERE job = ?', { job }) end
local function known(job) return type(job) == 'string' and not Config.HiddenJobs[job] and Bridge.Jobs()[job] or nil end

-- edit, manage
local function rights(src, job, row)
    if IsPlayerAceAllowed(src, Config.AdminAce) then return true, true end
    local j = Bridge.GetJob(src)
    if not j or j.name ~= job then return false, false end
    return j.isboss or (row ~= nil and row.edit_grade ~= nil and j.grade >= row.edit_grade), j.isboss
end

local function has(list, v)
    for _, x in ipairs(list or {}) do if x == v then return true end end
    return false
end

lib.callback.register('vvil_menuboard:open', function(src)
    if not Bridge.Identifier(src) then return false end
    local rows, list, mine, cats = {}, {}, Bridge.GetJob(src), {}
    for _, r in ipairs(MySQL.query.await('SELECT job, data, edit_grade, updated FROM vvil_menuboard') or {}) do rows[r.job] = r end
    for i, c in ipairs(Config.Categories) do cats[i] = c.label end
    cats[#cats + 1] = Config.OtherCategory
    for name, j in pairs(Bridge.Jobs()) do
        if not Config.HiddenJobs[name] then
            local r, cat = rows[name], #cats
            for i, c in ipairs(Config.Categories) do
                if has(c.jobs, name) or has(c.types, j.type) then cat = i break end
            end
            local sheet = r and r.data and json.decode(r.data)
            local edit = rights(src, name, r)
            if sheet or edit then
                list[#list + 1] = { job = name, label = j.label, cat = cat, title = sheet and sheet.title, has = sheet ~= nil and sheet ~= false, updated = r and r.updated or 0, edit = edit, mine = mine ~= nil and mine.name == name }
            end
        end
    end
    table.sort(list, function(a, b) return a.label < b.label end)
    return { cats = cats, jobs = list, limits = L }
end)

lib.callback.register('vvil_menuboard:sheet', function(src, job)
    local j = known(job)
    if not j then return false end
    local r = rowOf(job)
    local edit, manage = rights(src, job, r)
    return { job = job, label = j.label, sheet = r and r.data and json.decode(r.data) or nil, updated = r and r.updated, by = r and r.updated_by, edit = edit, manage = manage, grade = r and r.edit_grade }
end)

-- Returns a clean copy, or nil and the reason
local function clean(d)
    if type(d) ~= 'table' then return nil, T('うまくいきませんでした') end
    local bad
    local function text(v, max, name)
        v = trim(v)
        local n = utf8.len(v)
        if not n or n > max then bad = bad or T('%s は %d文字までです'):format(name, max) return '' end
        return v
    end
    local out = { title = text(d.title, L.title, T('題名')), description = text(d.description, L.description, T('説明')), sections = {} }
    if type(d.sections) ~= 'table' or #d.sections > L.sections then return nil, T('見出しは %d個までです'):format(L.sections) end
    local count = 0
    for _, s in ipairs(d.sections) do
        if type(s) ~= 'table' then return nil, T('うまくいきませんでした') end
        local sec = { name = text(s.name, L.section, T('見出し')), items = {} }
        for _, it in ipairs(type(s.items) == 'table' and s.items or {}) do
            if type(it) ~= 'table' then return nil, T('うまくいきませんでした') end
            local item = { name = text(it.name, L.item, T('品名')), price = text(it.price, L.price, T('値段')), note = text(it.note, L.note, T('説明')), image = trim(it.image) }
            if item.image ~= '' and not imageOk(item.image) then return nil, T('その画像のリンクは使えません') end
            if item.name ~= '' then sec.items[#sec.items + 1] = item count = count + 1 end
        end
        if sec.name ~= '' or #sec.items > 0 then out.sections[#out.sections + 1] = sec end
    end
    if count > L.items then return nil, T('品は全部で %d個までです'):format(L.items) end
    if bad then return nil, bad end
    return out
end

local function store(src, job, row, data)
    if row and row.data then
        MySQL.insert.await('INSERT INTO vvil_menuboard_history (job, data, saved, saved_by) VALUES (?, ?, ?, ?)', { job, row.data, row.updated, row.updated_by })
        local cut = MySQL.scalar.await('SELECT id FROM vvil_menuboard_history WHERE job = ? ORDER BY id DESC LIMIT 1 OFFSET ?', { job, L.history })
        if cut then MySQL.update.await('DELETE FROM vvil_menuboard_history WHERE job = ? AND id <= ?', { job, cut }) end
    end
    MySQL.query.await('INSERT INTO vvil_menuboard (job, data, updated, updated_by) VALUES (?, ?, ?, ?) ON DUPLICATE KEY UPDATE data = VALUES(data), updated = VALUES(updated), updated_by = VALUES(updated_by)',
        { job, data, os.time(), Bridge.CharName(src) })
end

lib.callback.register('vvil_menuboard:save', function(src, job, sheet, seen)
    if not known(job) then return false, T('うまくいきませんでした') end
    local row = rowOf(job)
    if not rights(src, job, row) then return false, T('権限がありません') end
    if last[src] and os.time() - last[src] < Config.SaveCooldown then return false, T('少し待ってからもう一度') end
    if row and row.updated ~= (tonumber(seen) or 0) and row.data then return false, T('ほかの人が先に書き換えました。開き直してください') end
    local data, err = clean(sheet)
    if not data then return false, err end
    last[src] = os.time()
    store(src, job, row, json.encode(data))
    return true, T('保存しました')
end)

lib.callback.register('vvil_menuboard:remove', function(src, job)
    local row = known(job) and rowOf(job)
    local _, manage = rights(src, job, row)
    if not row or not row.data or not manage then return false, T('権限がありません') end
    store(src, job, row, nil)
    return true, T('一覧から消しました。前の版から戻せます')
end)

lib.callback.register('vvil_menuboard:grade', function(src, job, grade)
    local row = known(job) and rowOf(job)
    local _, manage = rights(src, job, row)
    if not known(job) or not manage then return false, T('権限がありません') end
    grade = math.tointeger(tonumber(grade))
    if grade and (grade < 0 or grade > 100) then grade = nil end
    if row then MySQL.update.await('UPDATE vvil_menuboard SET edit_grade = ? WHERE job = ?', { grade, job })
    else MySQL.insert.await('INSERT INTO vvil_menuboard (job, edit_grade) VALUES (?, ?)', { job, grade }) end
    return true, T('保存しました')
end)

lib.callback.register('vvil_menuboard:history', function(src, job)
    if not known(job) or not rights(src, job, rowOf(job)) then return {} end
    return MySQL.query.await('SELECT id, saved, saved_by FROM vvil_menuboard_history WHERE job = ? ORDER BY id DESC', { job }) or {}
end)

lib.callback.register('vvil_menuboard:restore', function(src, job, id)
    local row = known(job) and rowOf(job)
    if not row or not rights(src, job, row) then return false, T('権限がありません') end
    local old = MySQL.single.await('SELECT data FROM vvil_menuboard_history WHERE job = ? AND id = ?', { job, math.tointeger(tonumber(id)) or 0 })
    if not old then return false, T('うまくいきませんでした') end
    store(src, job, row, old.data)
    return true, T('前の版に戻しました')
end)

AddEventHandler('playerDropped', function() last[source] = nil end)
