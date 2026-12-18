-- Map-scoped scalar observations only. Never retain widget or actor wrappers.
local M = {}
local function trim(value)
    if value == nil then return end
    if type(value) ~= 'string' then value = value:ToString() end
    if type(value) ~= 'string' or value:find('[%z\1-\31\127]') then return end
    return value:match('^%s*(.-)%s*$')
end
local function split(label)
    if label then return label:match('^%[([^%[%]%s]+)%]%s+(.+)$') end
end
local function goodID(id) return math.type(id)=='integer' and id>0 end
local function insertUnique(t,key,value)
    if t[key]==nil then t[key]=value
    elseif t[key]~=value then t[key]=false end
end
local function widgets(classes,valid,identity,visit)
    local seen={}
    for _,class in ipairs(classes) do
        for _,w in ipairs(FindAllOf(class) or {}) do
            if valid(w) and not w:GetFullName():find('Default__',1,true) then
                local key=identity(w)
                if not seen[key] then seen[key]=true; visit(w) end
            end
        end
    end
end

-- The family panel has labels but no actor. Only an unambiguous exact name
-- can link a row to a currently present ID. A duplicate actor with that ID is OK.
local function roster(valid,identity,byName)
    local labels,raw,visible,panels,seen={},{},false,0,{}
    widgets({'FamilyWindow','BPFamilyWindow_C'},valid,identity,function(w)
        local panel=w.FamilyMembersScrollBox
        if not valid(panel) or seen[identity(panel)] then return end
        seen[identity(panel)]=true
        local count=panel:GetChildrenCount()
        if count<=0 then return end
        panels=panels+1
        if count>300 or panels>1 then error('ambiguous family list') end
        visible=w:IsVisible()
        for i=0,count-1 do
            local row=panel:GetChildAt(i)
            if valid(row) then
                local label=trim(row:GetPlayerNameText())
                local tag,name=split(label)
                if tag and name~='' and name~='Player Name' and byName[label]==nil then
                    if labels[name]~=nil then labels[name]=false else labels[name]=tag end
                elseif label and label~='' and label~='Player Name' and label~='Loading...' then
                    raw[label]=true
                end
            end
        end
    end)
    for name in pairs(raw) do labels[name]=false end
    return labels,visible
end

-- Re-read Config after GetText. Pooled rows may have been rebound or still
-- contain the previous player's text. Plain names explicitly clear a prior tag.
local function nearby(valid,identity,byActor)
    local rows={}
    widgets({'PlayerScreenRow','BP_PlayerScreenRow_C'},valid,identity,function(w)
        local cfg=w.Config
        local a=cfg and cfg.PlayerActor
        if not valid(a) then return end
        local key=identity(a)
        local ref=byActor[key]
        local block=w.PlayerNameText
        if not ref or not valid(block) then return end
        local label=trim(block:GetText())
        local after=w.Config
        local current=after and after.PlayerActor
        if not valid(current) or identity(current)~=key then return end
        local d=current.SimPlayerDataComponent
        if not valid(d) or d.PlayerUniqueID~=ref.id or trim(d.PlayerName)~=ref.name then return end
        if not label or label=='' or label=='Player Name' or label=='Loading...' then return end
        local tag,suffix=split(label)
        if label==ref.name then tag=false
        elseif not tag or suffix~=ref.name then return end
        local old=rows[ref.id]
        local shown=w:IsVisible()
        if not old or (shown and not old.visible) then
            rows[ref.id]={name=ref.name,tag=tag,visible=shown}
        elseif shown==old.visible and old.tag~=tag then old.conflict=true end
    end)
    return rows
end

local function directTag(valid, player, name)
    local getter = StaticFindObject('/Script/Anvil.VisPlayer:GetPlayerName')
    if not valid(getter) then return nil, 'missing-getter' end
    local count, returnsString = 0, false
    getter:ForEachProperty(function(prop)
        count = count + 1
        returnsString = prop:GetFName():ToString() == 'ReturnValue' and prop:IsA(PropertyTypes.StrProperty)
    end)
    if count ~= 1 or not returnsString then return nil, 'signature-changed' end
    local label = trim(getter(player))
    if not label or label == '' then return nil, 'empty' end
    if label == name then return nil, 'raw' end
    local tag, suffix = split(label)
    if suffix == name then return tag, 'tagged' end
    return nil, 'label-mismatch'
end
function M.new(valid,identity)
    local reader={}
    local cache,lastRows,lastRoster,pinned,blocked
    function reader:reset()
        cache,lastRows,lastRoster,pinned,blocked={},{},{},{},{}
    end
    reader:reset()
    function reader:scan(players)
        local byName,byID,byActor={},{},{}
        blocked={}
        for _,p in ipairs(players) do
            if valid(p) and not p:GetFullName():find('Default__',1,true) then
                local d=p.SimPlayerDataComponent
                if valid(d) then
                    local name,id=trim(d.PlayerName),d.PlayerUniqueID
                    if name and name~='' then
                        insertUnique(byName,name,goodID(id) and id or false)
                        if goodID(id) then
                            insertUnique(byID,id,name)
                            byActor[identity(p)]={id=id,name=name}
                        end
                    end
                end
            end
        end
        local okR,rows=pcall(nearby,valid,identity,byActor)
        local okF,labels,shown=pcall(roster,valid,identity,byName)
        if not okR then rows={} end
        if not okF then labels={} end
        -- A hidden snapshot may seed an ID once. Do not let an unchanged
        -- hidden label overwrite a more recent correction from the other window.
        if okF then
            for name in pairs(pinned) do
                if labels[name]~=lastRoster[name] then pinned[name]=nil end
            end
        end
        for id,name in pairs(byID) do
            local old=cache[id]
            if old and old.name~=name then cache[id]=nil; old=nil end
            if not name then
                cache[id]=nil
                blocked[id]='inconsistent identity'
            else
                local r,prev=rows[id],lastRows[id]
                local fresh=r and (r.visible or not prev or prev.name~=name or prev.tag~=r.tag or prev.conflict~=r.conflict)
                local family=labels[name]
                local familyFresh=family~=nil and byName[name]==id and
                    (not pinned[name] or (shown and pinned[name]==id))
                if familyFresh then pinned[name]=id end
                if old and old.source=='family roster' then
                    if byName[name]~=id then blocked[id]='ambiguous family name'
                    elseif shown and family==nil and next(labels) then cache[id]=nil end
                end
                if fresh and familyFresh and r.visible~=shown then
                    if r.visible then familyFresh=false else fresh=false end
                end
                if (fresh and r.conflict) or (fresh and familyFresh and r.tag~=family) then
                    blocked[id]='conflicting window tags'
                    cache[id]=nil
                elseif fresh or familyFresh then
                    local tag,source
                    if fresh then tag,source=r.tag,'nearby players'
                    else tag,source=family,'family roster' end
                    blocked[id]=nil
                    cache[id]=tag and {name=name,tag=tag,source=source} or nil
                end
            end
        end
        if okR then lastRows=rows end
        if okF then lastRoster=labels end
        return okR,okF
    end
    function reader:tag(player,id,name)
        if not goodID(id) or not name or name=='' then return nil,'Invalid player identity' end
        local ok,tag,label=pcall(directTag,valid,player,name)
        if not ok then tag,label=nil,'read-error' end
        local data=player.SimPlayerDataComponent
        if not valid(data) or data.PlayerUniqueID~=id or trim(data.PlayerName)~=name then
            return nil,'Player identity changed'
        end
        local entry=cache[id]
        if entry and entry.name~=name then cache[id]=nil; entry=nil end
        local detail='label='..label..' window='..(blocked[id] or (entry and entry.source) or 'none')
        if blocked[id] then return nil,blocked[id],nil,detail end
        if tag and entry and tag~=entry.tag then
            cache[id]=nil
            return nil,'Conflicting family tags',nil,detail
        end
        if tag then return tag,nil,'player label',detail end
        if entry then return entry.tag,nil,entry.source,detail end
        return nil,'Open Nearby Players or the family window to refresh tags.',nil,detail
    end
    return reader
end
return M

