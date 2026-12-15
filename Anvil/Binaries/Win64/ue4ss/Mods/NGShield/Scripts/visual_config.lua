-- Configuration parsing has no Unreal side effects. A bad reload keeps the last valid config.
local M = {}
local function check(value, message) if not value then error(message, 0) end end
local function keys(t, allowed, label)
    check(type(t) == 'table', label .. ' must be a table')
    for k in pairs(t) do check(allowed[k], label .. ': unknown option ' .. tostring(k)) end
end
local function asset(value, label)
    check(type(value) == 'string', label .. ' must be an asset path')
    value = value:gsub('^/All/Game/', '/Game/')
    check(value:match('^/Game/[%w_/%.%-]+$') and not value:find('..', 1, true), label .. ': invalid /Game asset path')
    local package, name = value:match('^(.-)%.([%w_%-]+)$')
    if not package then
        check(not value:find('.', 1, true), label .. ': invalid object path')
        name = value:match('/([^/]+)$'); package = value
    end
    check(package and name and package:match('/([^/]+)$') == name, label .. ': package and object names must match')
    return package .. '.' .. name
end
local function integer(v, default, min, max, label)
    if v == nil then return default end
    check(type(v) == 'number' and v % 1 == 0 and v >= min and v <= max, label .. ': invalid integer')
    return v
end
local function boolean(v, default, label)
    if v == nil then return default end
    check(type(v) == 'boolean', label .. ' must be true or false')
    return v
end
function M.validate(raw)
    keys(raw, {enabled=true, scan_interval_ms=true, map_ready_delay_ms=true,
        asset_retry_interval_ms=true, log_applied=true, objects=true, clans=true}, 'config')
    check(type(raw.objects) == 'table' and type(raw.clans) == 'table', 'objects and clans must be tables')
    local cfg = {
        enabled = boolean(raw.enabled, true, 'enabled'),
        log_applied = boolean(raw.log_applied, true, 'log_applied'),
        scan_interval_ms = integer(raw.scan_interval_ms, 1000, 250, 60000, 'scan_interval_ms'),
        map_ready_delay_ms = integer(raw.map_ready_delay_ms, 3000, 0, 60000, 'map_ready_delay_ms'),
        asset_retry_interval_ms = integer(raw.asset_retry_interval_ms, 30000, 1000, 3600000, 'asset_retry_interval_ms'),
        objects = {}, clans = {}, fields = {}, field_names = {}, tags = {},
    }
    for id, o in pairs(raw.objects) do
        check(type(id) == 'string' and id:match('^[%w_%-]+$'), 'Invalid object rule name')
        keys(o, {mesh=true, mesh_kind=true, components=true, material_slot=true, original_material=true}, 'objects.' .. id)
        local rule = {id=id, mesh=asset(o.mesh, id .. '.mesh'),
            original=asset(o.original_material, id .. '.original_material'),
            slot=integer(o.material_slot, 0, 0, 255, id .. '.material_slot'), kind=o.mesh_kind or 'skeletal'}
        check(rule.kind == 'skeletal' or rule.kind == 'static', id .. ': mesh_kind must be skeletal or static')
        check(type(o.components) == 'table' and #o.components > 0, id .. ': components must be a nonempty array')
        local count = 0
        for index in pairs(o.components) do
            count = count + 1
            check(type(index) == 'number' and index % 1 == 0 and index >= 1 and index <= #o.components, id .. ': invalid components array')
        end
        check(count == #o.components, id .. ': components array has gaps')
        for _, name in ipairs(o.components) do
            check(type(name) == 'string' and name:match('^[%a_][%w_]*$'), id .. ': invalid component field')
            local field = cfg.fields[name]
            if not field then
                field = {kind=rule.kind, meshes={}}; cfg.fields[name] = field
                cfg.field_names[#cfg.field_names + 1] = name
            end
            check(field.kind == rule.kind, name .. ': conflicting mesh kinds')
            local slots = field.meshes[rule.mesh] or {}; field.meshes[rule.mesh] = slots
            check(not slots[rule.slot], name .. ': duplicate mesh/slot rule')
            slots[rule.slot] = rule
        end
        cfg.objects[id] = rule
    end
    for tag, replacements in pairs(raw.clans) do
        check(type(tag) == 'string' and tag ~= '' and not tag:find('[%s%[%]]'), 'Clan tag must be nonempty, without spaces or brackets')
        check(type(replacements) == 'table', 'clans.' .. tag .. ' must be a table')
        local out = {}; cfg.clans[tag] = out; cfg.tags[#cfg.tags + 1] = tag
        for id, value in pairs(replacements) do
            local rule = cfg.objects[id]
            check(rule, 'clans.' .. tag .. ': unknown object ' .. tostring(id))
            local target = asset(value, 'clans.' .. tag .. '.' .. id)
            check(target ~= rule.original, 'Replacement equals original for ' .. tag .. '/' .. id)
            out[id] = target
        end
    end
    table.sort(cfg.tags); table.sort(cfg.field_names)
    return cfg
end
function M.read(filename)
    local ok, cfg = pcall(function()
        local chunk, err = loadfile(filename, 't')
        check(chunk, 'Cannot read config.lua: ' .. tostring(err))
        return M.validate(chunk())
    end)
    if ok then return cfg end
    return nil, tostring(cfg)
end
return M
