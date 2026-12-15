-- NGShield / Community Clans Visuals v0.7 settings.
-- Save this file as UTF-8. Ctrl+F9 reloads the configuration and retries material loading.
-- Ctrl+F10 disables material changes and restores the original materials.
-- Use in-game family tags, not player name tags. Tags are case-sensitive: NG differs from ng.
return {
    enabled = true,
    scan_interval_ms = 1000,
    map_ready_delay_ms = 3000,
    asset_retry_interval_ms = 30000,
    log_applied = true,

    -- shield_mirrish is a rule name. Entries in clans refer to this name.
    -- To add an item, copy an entry. Change its name, mesh, and original_material.
    -- components: actual VisPlayer fields that contain the item components.
    -- mesh_kind: 'skeletal' or 'static'. material_slot numbers start at zero.
    -- For multiple material slots on one item, add a separate rule for each slot.
    objects = {
        faction_banner_ancient = {
            mesh = '/Game/Meshes/Items/FactionBannerAncient_SK.FactionBannerAncient_SK',
            mesh_kind = 'skeletal',
            components = {'ItemMeshComponent', 'UnarmedItemMeshComponent'},
            material_slot = 1,
            original_material = '/Game/Materials/Structures/FactionBanner.FactionBanner',
        },
        shield_mirrish = {
            mesh = '/Game/Meshes/Items/ShieldMirrish.ShieldMirrish',
            mesh_kind = 'skeletal',
            components = {'ItemSecondaryMeshComponent', 'UnarmedItemSecondaryMeshComponent'},
            material_slot = 0,
            -- Replace only this original material. Keep other material assignments.
            original_material = '/Game/Materials/Items/ShieldMirrish.ShieldMirrish',
        },
    },

    -- To add a tag, copy a family entry and specify the materials from your pak file.
    -- Each family can refer to more than one rule in objects.
    -- /All/Game/... is an Unreal Editor path. Use /Game/... here.
    -- Path format: /Game/Folder/MaterialName.MaterialName
    -- The BB material asset in the supplied pak is named BB_ShieldMirrish1.
    clans = {
        DL = {
            faction_banner_ancient = '/Game/CommunityMod/Materials/DL_FactionBannerA.DL_FactionBannerA',
            shield_mirrish = '/Game/CommunityMod/Materials/DL_ShieldMirrish.DL_ShieldMirrish',
        },
        FOOD = {
            shield_mirrish = '/Game/CommunityMod/Materials/FOOD_ShieldMirrish.FOOD_ShieldMirrish',
        },
        NG = {
            faction_banner_ancient = '/Game/CommunityMod/Materials/NG_FactionBannerA1.NG_FactionBannerA1',
            shield_mirrish = '/Game/CommunityMod/Materials/NG_ShieldMirrish.NG_ShieldMirrish',
        },
    },
}
