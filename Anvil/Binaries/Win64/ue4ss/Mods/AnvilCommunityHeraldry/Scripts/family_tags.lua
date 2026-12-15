-- Game-added family tag by PlayerUniqueID. No nickname matching or roster list.
-- Use a private, unparented UI entry, never displayed; never call its invite action.
local M = {}
local entryClassPath = '/Game/UI/Gameplay/BPFamilyInviteDialogPlayerListEntryWidget.BPFamilyInviteDialogPlayerListEntryWidget_C'
local nativeClassPath = '/Script/Anvil.FamilyInviteDialogPlayerListEntryWidget'
local idProperty = 'NGShieldLookupPlayerId'

-- Native GetPlayerNameText reads int64 +0x350 and passes it to the game's
-- name/tag formatter. Check this build's code before exposing that hidden field.
local signatures = {
    {offset = 0x4d0fb30, hex = '48895c2410574883ec304883b95003000000488bda488bf97e55488d4c2420e85cf061fc488b07488bcfff9080010000'},
    {offset = 0x4cb29da, hex = 'e8e10297ff4d8bce488d55e7448bc3488bc8e80f3d97ff48'},
    {offset = 0x83abf60, hex = '5b007b0030007d005d0020007b0031007d000000'},
}
local function bytes(hex)
    return (hex:gsub('..', function(pair) return string.char(tonumber(pair, 16)) end))
end
local function checkBuild()
    local source = debug.getinfo(1, 'S').source
    local scripts = source and source:match('^@(.*[\\/])[^\\/]+$')
    if not scripts then return false, 'Cannot locate mod directory for game-build check' end
    local file = io.open(scripts .. '../../../../Anvil-Win64-Shipping.exe', 'rb')
    if not file then return false, 'Cannot read game executable for family-tag layout check' end
    local ok, matches = pcall(function()
        for _, signature in ipairs(signatures) do
            local expected = bytes(signature.hex)
            if not file:seek('set', signature.offset) or file:read(#expected) ~= expected then return false end
        end
        return true
    end)
    file:close()
    if not ok or not matches then return false, 'Game build differs; family-tag lookup disabled to avoid an invalid field access' end
    return true
end

function M.new(valid, identity)
    local supported, reason = checkBuild()
    if supported then
        local ok, err = pcall(RegisterCustomProperty, {
            Name = idProperty, Type = PropertyTypes.Int64Property,
            BelongsToClass = nativeClassPath, OffsetInternal = 0x350,
        })
        if not ok then supported, reason = false, 'Family-tag lookup registration failed: ' .. tostring(err) end
    end
    local reader = {supported = supported, reason = reason}
    local entryPath, entryID, controllerID
    local classLoadAttempted = false
    function reader:reset()
        -- Retain no UObject wrappers across callbacks or map transitions.
        entryPath, entryID, controllerID = nil, nil, nil
        classLoadAttempted = false
    end
    local function getEntry()
        local controller
        -- Anvil's VisController is an AVisActor, not an Unreal PlayerController.
        for _, object in ipairs(FindAllOf('PlayerController') or {}) do
            if valid(object) and not object:GetFullName():find('Default__', 1, true)
                and object:IsLocalPlayerController() then
                if controller then error('Multiple local controllers; family-tag lookup is ambiguous') end
                controller = object
            end
        end
        if not controller then error('Waiting for a local controller for family-tag lookup') end
        local currentControllerID = identity(controller)
        if entryPath and controllerID == currentControllerID then
            local existing = StaticFindObject(entryPath)
            if valid(existing) and identity(existing) == entryID then return existing end
        end
        entryPath, entryID, controllerID = nil, nil, nil
        local class = StaticFindObject(entryClassPath)
        if not valid(class) and not classLoadAttempted then
            classLoadAttempted = true
            -- Load the game's own UI asset without requiring the family window.
            pcall(LoadAsset, '/Game/UI/Gameplay/BPFamilyInviteDialogPlayerListEntryWidget')
            class = StaticFindObject(entryClassPath)
        end
        local library = StaticFindObject('/Script/UMG.Default__WidgetBlueprintLibrary')
        if not valid(class) or not valid(library) then error('Waiting for the game family-entry class') end
        local entry = library:Create(controller, class, controller)
        if not valid(entry) then error('Could not create the private family-tag lookup entry') end
        entry[idProperty] = 0
        entryPath = entry:GetFullName():gsub('^[^ ]+ ', '')
        entryID, controllerID = identity(entry), currentControllerID
        return entry
    end
    function reader:tag(playerId, rawName)
        if not self.supported then return nil, self.reason end
        -- Never round an online ID through floating point.
        if math.type(playerId) ~= 'integer' or playerId <= 0 then return nil, 'Player ID is not ready' end
        local ok, label = pcall(function()
            local entry = getEntry()
            entry[idProperty] = playerId
            local readOK, result = pcall(function() return entry:GetPlayerNameText():ToString() end)
            entry[idProperty] = 0
            if not readOK then error(result) end
            return result:match('^%s*(.-)%s*$')
        end)
        if not ok then return nil, tostring(label) end
        if label == '' then return nil, 'Game name/family data is not ready' end
        -- An unchanged name has no game-added tag, even if it already says [NG].
        if label == rawName then return '' end
        local tag, nickname = label:match('^%[([^%[%]]+)%]%s+(.+)$')
        if not tag or nickname ~= rawName then return nil, 'Game display name does not yet match this player ID' end
        return tag
    end
    return reader
end
return M
