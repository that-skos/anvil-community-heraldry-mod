-- AnvilCommunityHeraldry v0.10.0: frame-level equipment checks.
-- Config: config.lua. Refresh tags from Nearby Players and the family window.
local applied, reported, failedAssets = {}, {}, {}
local knownPlayers = {}
local loading, mapGeneration = false, 0
local function log(s) print('[AnvilCommunityHeraldry] ' .. tostring(s) .. '\n') end
local function once(key, s)
    if not reported[key] then reported[key] = true; log(s) end
end
local dyingFlags, internalDyingFlags = 0x8000 | 0x10000, 0
pcall(function()
    dyingFlags = (EObjectFlags.RF_BeginDestroyed or 0x8000) | (EObjectFlags.RF_FinishDestroyed or 0x10000)
    for _, flag in ipairs({'Unreachable', 'PendingKill', 'Garbage'}) do
        internalDyingFlags = internalDyingFlags | (EInternalObjectFlags[flag] or 0)
    end
end)
local function valid(o)
    if not o then return false end
    local ok, safe = pcall(function()
        return o:IsValid() and not o:HasAnyFlags(dyingFlags)
            and (internalDyingFlags == 0 or not o:HasAnyInternalFlags(internalDyingFlags))
    end)
    return ok and safe == true
end
local function path(o) return o:GetFullName():gsub('^[^ ]+ ', '') end
local function identity(o) return path(o) .. '|' .. tostring(o:GetAddress()) end
local function live(o) return valid(o) and not o:GetFullName():find('Default__', 1, true) end
local function meshOf(component, kind)
    if kind == 'static' then return component:GetStaticMesh() end
    return component:GetSkeletalMeshAsset()
end
local configReader = require('visual_config')
local scripts = debug.getinfo(1, 'S').source:match('^@(.*[\\/])[^\\/]+$')
local configFile = scripts and (scripts .. 'config.lua')
local cfg, configError
if configFile then cfg, configError = configReader.read(configFile)
else configError = 'Cannot locate Scripts/config.lua' end
if not cfg then
    cfg = configReader.validate({enabled=false, objects={}, clans={}})
    log('Config invalid; no replacements: ' .. tostring(configError))
end
local enabled = cfg.enabled
local familyReader = require('family_tags').new(valid, identity)

local function loadMaterial(objectPath)
    -- No UObject wrappers retained between callbacks; the engine/GC owns assets.
    local material = StaticFindObject(objectPath)
    if not valid(material) then
        local retryAt = failedAssets[objectPath]
        if retryAt and os.time() < retryAt then return nil end
        local ok, loaded = pcall(LoadAsset, objectPath)
        if ok and valid(loaded) then material = loaded end
        if not valid(material) then material = StaticFindObject(objectPath) end
        if not valid(material) then
            -- A mounted mod pak may have no AssetRegistry entry.
            local directOK, direct = pcall(function()
                local system = StaticFindObject('/Script/Engine.Default__KismetSystemLibrary')
                if not valid(system) then error('KismetSystemLibrary unavailable') end
                return system:LoadAsset_Blocking(system:Conv_SoftObjPathToSoftObjRef(system:MakeSoftObjectPath(objectPath)))
            end)
            if directOK and valid(direct) then material = direct end
            if not valid(material) then material = StaticFindObject(objectPath) end
            if not valid(material) then
                failedAssets[objectPath] = os.time() + math.ceil(cfg.asset_retry_interval_ms / 1000)
                once('load:' .. objectPath, 'Material unavailable: ' .. objectPath .. '; automatic retry / Ctrl+F9'
                    .. (directOK and '' or ('; ' .. tostring(direct))))
                return nil
            end
        end
    end
    local class = StaticFindObject('/Script/Engine.MaterialInterface')
    if not valid(class) or not material:IsA(class) then
        once('type:' .. objectPath, 'Not a MaterialInterface: ' .. objectPath)
        return nil
    end
    failedAssets[objectPath] = nil
    return material
end

local function restore(component, record)
    if identity(component) ~= record.componentID then return true end
    local current = component:GetMaterial(record.slot)
    -- Leave changes made by the game or another mod alone.
    if not valid(current) or identity(current) ~= record.materialID then return true end
    local mesh = meshOf(component, record.kind)
    if not valid(mesh) or identity(mesh) ~= record.meshID then
        component:SetMaterial(record.slot, nil)
    else
        -- A replacement asset need not hold the original alive. Reload after GC.
        local original = loadMaterial(record.originalPath)
        if not original then return false end
        component:SetMaterial(record.slot, original)
    end
    current = component:GetMaterial(record.slot)
    return not valid(current) or identity(current) ~= record.materialID
end
-- Correlate changes within a map without printing player names, IDs or object paths.
local traces, serial, scan = {}, 0, 0
local function traceTag(key, id, tag, source, reason, detail, playerPath)
    local t = traces[key]
    if t and t.id ~= id then
        log(t.token .. ' tracking ended: identity changed')
        traces[key], t = nil, nil
    end
    if not t then
        if not tag then return end
        serial = serial + 1
        t = {token='P' .. serial, id=id}
        traces[key] = t
    end
    t.scan, t.path = scan, playerPath
    local current = tag and (cfg.clans[tag] and '[' .. tag .. ']' or 'unconfigured') or 'none'
    local state = current .. ' via ' .. (source or reason or 'unknown') .. ' ' .. (detail or '')
    if state ~= t.state then
        log(t.token .. ' tag ' .. (t.current or 'none') .. ' -> ' .. state)
        t.state, t.current = state, current
    end
    t.reason = not tag and (detail or reason) or not cfg.clans[tag] and 'unconfigured tag' or nil
end
local function releaseRecord(key, record, component, why)
    local ok, done = pcall(function()
        component = component or StaticFindObject(record.componentPath)
        if not valid(component) then return true end
        return restore(component, record)
    end)
    if ok and done then
        applied[key] = nil
        if cfg.log_applied then
            log(record.token .. ' released ' .. record.rule .. ' reason=' .. why)
        end
    elseif not ok then once('restore:' .. key, 'Restoration deferred: ' .. tostring(done)) end
end
local function applyRule(component, mesh, rule, target, tag, member, field, seen, playerID)
    local componentID = identity(component)
    local key = componentID .. '|slot:' .. rule.slot
    seen[key] = true
    local record = applied[key]
    local current = component:GetMaterial(rule.slot)
    if record and (record.generation ~= mapGeneration or record.target ~= target
        or record.originalPath ~= rule.original or record.kind ~= rule.kind
        or record.meshID ~= identity(mesh) or not valid(current) or identity(current) ~= record.materialID) then
        local why = record.target ~= target and 'replacement changed'
            or record.meshID ~= identity(mesh) and 'mesh changed' or 'material or rule changed'
        releaseRecord(key, record, component, why)
        record = applied[key]
        current = component:GetMaterial(rule.slot)
    end
    if record or not valid(current) or path(current) ~= rule.original then return end
    local material = loadMaterial(target)
    if not material then return end
    -- Record before SetMaterial so a partial/throwing setter is recoverable.
    local token = traces[playerID] and traces[playerID].token or 'untracked'
    applied[key] = {token=token, rule=rule.id, componentPath=path(component), componentID=componentID, playerID=playerID,
        meshID=identity(mesh), kind=rule.kind, slot=rule.slot,
        originalPath=path(current), target=target, materialID=identity(material), generation=mapGeneration}
    component:SetMaterial(rule.slot, material)
    local assigned = component:GetMaterial(rule.slot)
    if not valid(assigned) or identity(assigned) ~= identity(material) then
        error('SetMaterial did not apply ' .. target)
    end
    if cfg.log_applied then
        log(token .. ' Applied game family [' .. tag .. '] / ' .. field
            .. ' / slot ' .. rule.slot .. ' -> ' .. target)
    end
end
local function update(onlyPlayer, fast)
    if loading then return end
    for key, record in pairs(applied) do
        if not enabled or record.generation ~= mapGeneration then
            releaseRecord(key, record, nil, enabled and 'map changed' or 'disabled')
        end
    end
    if not enabled then return end
    local ownerID = onlyPlayer and identity(onlyPlayer)
    local seen, playerCount, knownCount, matchedCount = {}, 0, 0, 0
    local players
    if fast then
        players = {}
        for objectPath, cached in pairs(knownPlayers) do
            local player = StaticFindObject(objectPath)
            if live(player) and identity(player) == cached.identity then
                players[#players + 1] = player
            else knownPlayers[objectPath] = nil end
        end
    else
        players = onlyPlayer and {onlyPlayer} or (FindAllOf('VisPlayer') or {})
        if not onlyPlayer then
            knownPlayers = {}
            scan = scan + 1
            local ok, nearbyOK, rosterOK = pcall(familyReader.scan, familyReader, players)
            if not ok then
                familyReader:reset()
                once('scan-error', 'Player lookup failed. Retrying on the next scan.')
            else
                if not nearbyOK then once('nearby-error', 'Nearby Players read failed. Retrying.') end
                if not rosterOK then once('roster-error', 'Family roster unavailable. Retrying.') end
            end
        end
    end
    for _, player in ipairs(players) do
        if live(player) then
            local playerOK, playerError = pcall(function()
                if not valid(player.SimPlayerDataComponent) then return end
                playerCount = playerCount + 1
                local member = player.SimPlayerDataComponent.PlayerName:ToString():match('^%s*(.-)%s*$')
                local playerPath = path(player)
                local uniqueID = tostring(player.SimPlayerDataComponent.PlayerUniqueID)
                local tag, reason, source, detail
                if fast then
                    local cached = knownPlayers[playerPath]
                    if not cached or cached.uniqueID ~= uniqueID or cached.member ~= member then
                        knownPlayers[playerPath] = nil
                        return
                    end
                    tag = cached.tag
                else
                    knownPlayers[playerPath] = nil
                    tag, reason, source, detail = familyReader:tag(player, player.SimPlayerDataComponent.PlayerUniqueID, member)
                    traceTag(identity(player), uniqueID, tag, source, reason, detail, playerPath)
                end
                if tag ~= nil then knownCount = knownCount + 1
                else once('family:' .. tostring(reason), 'Family lookup pending: ' .. tostring(reason)) end
                local targets = tag and cfg.clans[tag]
                if not targets then return end
                if not fast then
                    knownPlayers[playerPath] = {identity=identity(player), uniqueID=uniqueID, member=member, tag=tag}
                end
                matchedCount = matchedCount + 1
                for _, fieldName in ipairs(cfg.field_names) do
                    local ok, err = pcall(function()
                        local component = player[fieldName]
                        if not valid(component) then return end
                        local field = cfg.fields[fieldName]
                        local mesh = meshOf(component, field.kind)
                        if not valid(mesh) then return end
                        local rules = field.meshes[path(mesh)]
                        if not rules then return end
                        for slot, rule in pairs(rules) do
                            local target = targets[rule.id]
                            if target then
                                local ruleOK, ruleError = pcall(function()
                                    if slot >= component:GetNumMaterials() then
                                        once('slot:' .. rule.id, 'Material slot does not exist: ' .. rule.id .. '/' .. slot)
                                        return
                                    end
                                    applyRule(component, mesh, rule, target, tag, member, fieldName, seen, identity(player))
                                end)
                                if not ruleOK then once('rule:' .. rule.id .. tostring(ruleError), 'Rule skipped: ' .. tostring(ruleError)) end
                            end
                        end
                    end)
                    if not ok then once('field:' .. fieldName .. tostring(err), 'Component skipped: ' .. tostring(err)) end
                end
            end)
            if not playerOK then once('player:' .. tostring(playerError), 'Player update skipped: ' .. tostring(playerError)) end
        end
    end
    -- Covers removed rules, unknown tags, pooled components and missing players.
    for key, record in pairs(applied) do
        if (not ownerID or record.playerID == ownerID) and not seen[key] then
            local t = traces[record.playerID]
            local why = not t and 'no tracked player' or t.scan ~= scan and 'player not scanned'
                or t.reason or (fast and not knownPlayers[t.path] and 'cached player unavailable')
                or 'equipment or rule no longer matched'
            releaseRecord(key, record, nil, why)
        end
    end
    if not fast and not onlyPlayer then
        for key, t in pairs(traces) do
            if t.scan ~= scan then
                log(t.token .. ' tracking ended: player absent or unreadable')
                traces[key] = nil
            end
        end
    end
    if playerCount > 0 then
        if knownCount == 0 then once('no-data', 'Waiting for confirmed tags. Open Nearby Players or the family window.')
        elseif matchedCount == 0 then once('no-tags', 'No configured game family tags nearby: ' .. table.concat(cfg.tags, ', '))
        else once('tags-found', 'Configured game family detected; material replacement active.') end
    end
end
local updating = false
local function run(player, fast)
    if updating then return end
    updating = true
    local ok, err = pcall(update, player, fast)
    updating = false
    if not ok then once('update:' .. tostring(err), 'Update error: ' .. tostring(err)) end
end
-- Run synchronously after the game's held-item event: queuing a game-thread
-- task here would allow the original material to reach a rendered frame.
-- Only this player's configured components are inspected, without a world scan.
local function equipmentChanged(context)
        if loading or not enabled or updating then return end
        local ok, err = pcall(function()
            local player = context:get()
            if not live(player) then return end
            once('equipment-event', 'Held-item event received; immediate material matching active.')
            run(player)
        end)
        if not ok then once('equipment-error', 'Held-item update failed: ' .. tostring(err)) end
end
-- This UE4SS build uses callback #2 for script events, callback #3 for
-- native post-hooks. Equal returned IDs identify the script-event branch.
local scriptEvent = false
local hookOK, preID, postID = pcall(RegisterHook, '/Script/Anvil.VisPlayer:BP_OnHeldItemChanged',
    function(context) if scriptEvent then equipmentChanged(context) end end,
    equipmentChanged)
scriptEvent = hookOK and preID == postID
if hookOK then log('Held-item hook installed; periodic scan retained as fallback.')
else log('Held-item hook unavailable; periodic fallback: ' .. tostring(preID)) end
RegisterKeyBind(Key.F9, {ModifierKey.CONTROL}, function()
    ExecuteInGameThread(function()
        local fresh, err
        if configFile then fresh, err = configReader.read(configFile) end
        if not fresh then
            log('Config reload rejected; previous configuration/state retained: ' .. tostring(err or 'config path unavailable'))
            return
        end
        cfg = fresh
        knownPlayers = {}
        enabled = cfg.enabled
        failedAssets, reported = {}, {}
        log('Config reloaded; ' .. (enabled and 'ON' or 'OFF') .. '; game family tags: ' .. table.concat(cfg.tags, ', '))
        run()
    end)
end)
RegisterKeyBind(Key.F10, {ModifierKey.CONTROL}, function()
    ExecuteInGameThread(function()
        enabled = false
        knownPlayers = {}
        run()
        log('Disabled for this session; restoring originals. Ctrl+F9 reloads config/resumes.')
    end)
end)
RegisterLoadMapPreHook(function()
    loading = true
    knownPlayers = {}
    traces = {}
    mapGeneration = mapGeneration + 1
    failedAssets, reported = {}, {}
    familyReader:reset()
    log('Map loading; material updates suspended.')
end)
RegisterLoadMapPostHook(function()
    local generation = mapGeneration
    ExecuteInGameThreadWithDelay(cfg.map_ready_delay_ms, function()
        if generation == mapGeneration then
            loading = false
            log('Map ready; ' .. (enabled and 'automatic matching active.' or 'still disabled.'))
        end
    end)
end)
-- One self-rescheduling timer; config reload never creates another loop.
local function schedule()
    ExecuteInGameThreadWithDelay(cfg.scan_interval_ms, function()
        if enabled or next(applied) ~= nil then run() end
        schedule()
    end)
end
schedule()
-- One engine-tick loop, independent of discovery/family lookup frequency.
-- Cache holds scalar identities only; every UObject is resolved and checked again.
local frameOK, frameError = pcall(LoopInGameThreadAfterFrames, 1, function()
    if enabled and not loading and next(knownPlayers) ~= nil then run(nil, true) end
end)
if frameOK then log('Per-frame equipment checks active; family discovery remains periodic.')
else log('Per-frame equipment checks unavailable: ' .. tostring(frameError)) end
log('v0.10.0 AnvilCommunityHeraldry loaded; config=' .. tostring(configFile)
    .. '; ' .. (enabled and 'ON' or 'OFF') .. '; tags=' .. table.concat(cfg.tags, ', ')
    .. '; Open Nearby Players or the family window. Ctrl+F9 reloads, Ctrl+F10 restores/disables.')
