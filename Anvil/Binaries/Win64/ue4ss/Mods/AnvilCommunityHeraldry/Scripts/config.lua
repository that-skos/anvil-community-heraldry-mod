-- AnvilCommunityHeraldry v0.9 settings.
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
        shield_small = {
            mesh = '/Game/Meshes/Items/ShieldSmall.ShieldSmall',
            mesh_kind = 'skeletal',
            components = {'ItemSecondaryMeshComponent', 'UnarmedItemSecondaryMeshComponent'},
            material_slot = 0,
            original_material = '/Game/Materials/Items/ShieldSmall.ShieldSmall',
        },
        shield_small_100 = {
            mesh = '/Game/Meshes/Items/ShieldSmall100_SK.ShieldSmall100_SK',
            mesh_kind = 'skeletal',
            components = {'ItemSecondaryMeshComponent', 'UnarmedItemSecondaryMeshComponent'},
            material_slot = 0,
            original_material = '/Game/Materials/Structures/Weapons100.Weapons100',
        },
        shield_small_300 = {
            mesh = '/Game/Meshes/Items/ShieldSmall300_SK.ShieldSmall300_SK',
            mesh_kind = 'skeletal',
            components = {'ItemSecondaryMeshComponent', 'UnarmedItemSecondaryMeshComponent'},
            material_slot = 0,
            original_material = '/Game/Materials/Structures/Weapons500.Weapons500',
        },
        crude_bow = {
            mesh = '/Game/Meshes/Items/CrudeBow_SK.CrudeBow_SK',
            mesh_kind = 'skeletal',
            components = {'ItemMeshComponent', 'UnarmedItemMeshComponent'},
            material_slot = 0,
            original_material = '/Game/Materials/Structures/Weapons100.Weapons100',
        },
        spear_100 = {
            mesh = '/Game/Meshes/Items/Spear100_SK.Spear100_SK',
            mesh_kind = 'skeletal',
            components = {'ItemMeshComponent', 'UnarmedItemMeshComponent'},
            material_slot = 1,
            original_material = '/Game/Materials/Structures/Weapons100.Weapons100',
        },
        sword_100 = {
            mesh = '/Game/Meshes/Items/Sword100_SK.Sword100_SK',
            mesh_kind = 'skeletal',
            components = {'ItemMeshComponent', 'UnarmedItemMeshComponent'},
            material_slot = 0,
            original_material = '/Game/Materials/Structures/Weapons100.Weapons100',
        },
        default_clothing_a_m = {
            mesh = '/Game/Meshes/Character/Clothing/DefaultClothingBody001_A_M_SK.DefaultClothingBody001_A_M_SK',
            mesh_kind = 'skeletal',
            components = {'Mesh'},
            material_slot = 2,
            original_material = '/Game/Materials/Character/Clothing/DefaultClothing_A_M.DefaultClothing_A_M',
        },
        auxiliary_armour_a_f = {
            mesh = '/Game/Meshes/Character/Armour/AuxiliaryArmourBody001_A_F_SK.AuxiliaryArmourBody001_A_F_SK',
            mesh_kind = 'skeletal',
            components = {'Mesh'},
            material_slot = 0,
            original_material = '/Game/Materials/Character/Armour/AuxiliaryArmourBody001_A.AuxiliaryArmourBody001_A',
        },
        auxiliary_armour_a_m = {
            mesh = '/Game/Meshes/Character/Armour/AuxiliaryArmourBody001_A_M_SK.AuxiliaryArmourBody001_A_M_SK',
            mesh_kind = 'skeletal',
            components = {'Mesh'},
            material_slot = 1,
            original_material = '/Game/Materials/Character/Armour/AuxiliaryArmourBody001_A.AuxiliaryArmourBody001_A',
        },
        light_armour_a_f = {
            mesh = '/Game/Meshes/Character/Armour/LightArmourBody001_A_F_SK.LightArmourBody001_A_F_SK',
            mesh_kind = 'skeletal',
            components = {'Mesh'},
            material_slot = 0,
            original_material = '/Game/Materials/Character/Armour/LightArmourBody_001_A.LightArmourBody_001_A',
        },
        light_armour_a_m = {
            mesh = '/Game/Meshes/Character/Armour/LightArmourBody001_A_M_SK.LightArmourBody001_A_M_SK',
            mesh_kind = 'skeletal',
            components = {'Mesh'},
            material_slot = 0,
            original_material = '/Game/Materials/Character/Armour/LightArmourBody_001_A.LightArmourBody_001_A',
        },
        medium_armour_a_f = {
            mesh = '/Game/Meshes/Character/Armour/MediumArmourBody001_A_F_SK.MediumArmourBody001_A_F_SK',
            mesh_kind = 'skeletal',
            components = {'Mesh'},
            material_slot = 0,
            original_material = '/Game/Materials/Character/Armour/MediumArmourBody001_A.MediumArmourBody001_A',
        },
        medium_armour_a_m = {
            mesh = '/Game/Meshes/Character/Armour/MediumArmourBody001_A_M_SK.MediumArmourBody001_A_M_SK',
            mesh_kind = 'skeletal',
            components = {'Mesh'},
            material_slot = 0,
            original_material = '/Game/Materials/Character/Armour/MediumArmourBody001_A.MediumArmourBody001_A',
        },
        heavy_armour_a_f = {
            mesh = '/Game/Meshes/Character/Armour/HeavyArmourBody001_A_F_SK.HeavyArmourBody001_A_F_SK',
            mesh_kind = 'skeletal',
            components = {'Mesh'},
            material_slot = 0,
            original_material = '/Game/Materials/Character/Armour/HeavyArmourBody001_A.HeavyArmourBody001_A',
        },
        heavy_armour_a_m = {
            mesh = '/Game/Meshes/Character/Armour/HeavyArmourBody001_A_M_SK.HeavyArmourBody001_A_M_SK',
            mesh_kind = 'skeletal',
            components = {'Mesh'},
            material_slot = 0,
            original_material = '/Game/Materials/Character/Armour/HeavyArmourBody001_A.HeavyArmourBody001_A',
        },
    },

    -- To add a tag, copy a family entry and specify the materials from your pak file.
    -- Each family can refer to more than one rule in objects.
    -- /All/Game/... is an Unreal Editor path. Use /Game/... here.
    -- Path format: /Game/Folder/MaterialName.MaterialName
    -- Texture dependencies are loaded by the materials. Paths relative to /Game/CommunityMod/Textures/
    -- DL_AuxiliaryArmourBody001_A -> DL_AuxiliaryArmourBody001_AA, DL_AuxiliaryArmourBody001_AM, DL_AuxiliaryArmourBody001_AN
    -- DL_ClothingBody001_A_M -> DL_ClothingBody001_A_MA, DL_ClothingBody001_A_MM, DL_ClothingBody001_A_MN
    -- DL_HeavyArmourBody001_A -> DL_HeavyArmourBody001_AA, DL_HeavyArmourBody001_AM, DL_HeavyArmourBody001_AN
    -- DL_LightArmourBody_001_A -> DL_LightArmourBody_001_AA, DL_LightArmourBody_001_AM, DL_LightArmourBody_001_AN
    -- DL_MediumArmourBody001_A -> DL_MediumArmourBody001_AA, DL_MediumArmourBody001_AM, DL_MediumArmourBody001_AN
    -- DL_FactionBannerA -> DL_FactionBannerA
    -- DL_ShieldMirrish -> DL_ShieldMirrishA
    -- FOOD_ShieldMirrish -> FOOD_ShieldMirrishA
    -- NG_AuxiliaryArmourBody001_A -> NG_AuxiliaryArmourBody001_AA, NG_AuxiliaryArmourBody001_AM, NG_AuxiliaryArmourBody001_AN
    -- NG_FactionBannerA -> NG_FactionBannerA
    -- NG_LightArmourBody_001_A -> NG_LightArmourBody_001_AA, NG_LightArmourBody_001_AM, NG_LightArmourBody_001_AN
    -- NG_MediumArmourBody001_A -> NG_MediumArmourBody001_AA, NG_MediumArmourBody001_AM, NG_MediumArmourBody001_AN
    -- NG_HeavyArmourBody001_A -> NG_HeavyArmourBody001_AA, NG_HeavyArmourBody001_AM, NG_HeavyArmourBody001_AN
    -- NG_ShieldMirrish -> NG_ShieldMirrishA
    -- NG_ShieldSmall -> NG_ShieldSmallA, NG_ShieldSmallM, NG_ShieldSmallN
    -- NG_Weapons100 -> NG_Weapons100A, NG_Weapons100M, NG_Weapons100N
    -- NG_Weapons500 -> NG_Weapons500A, NG_Weapons500M, NG_Weapons500N
    -- SK_ShieldSmall -> SK_ShieldSmallA, SK_ShieldSmallM, SK_ShieldSmallN
    -- SK_Weapons100 -> SK_Weapons100A, SK_Weapons100M, SK_Weapons100N
    -- SK_Weapons500 -> SK_Weapons500A, SK_Weapons500M, SK_Weapons500N
    -- Previous local mapping retained here only. BB_ShieldMirrish1 is absent from this pak.
    -- RUSOG = { shield_mirrish = '/Game/CommunityMod/Materials/BB_ShieldMirrish1.BB_ShieldMirrish1' },
    clans = {
        DLL = {
            faction_banner_ancient = '/Game/CommunityMod/Materials/DL_FactionBannerA.DL_FactionBannerA',
            shield_mirrish = '/Game/CommunityMod/Materials/DL_ShieldMirrish.DL_ShieldMirrish',
        },
        DL = {
            auxiliary_armour_a_f = '/Game/CommunityMod/Materials/DL_AuxiliaryArmourBody001_A.DL_AuxiliaryArmourBody001_A',
            auxiliary_armour_a_m = '/Game/CommunityMod/Materials/DL_AuxiliaryArmourBody001_A.DL_AuxiliaryArmourBody001_A',
            light_armour_a_f = '/Game/CommunityMod/Materials/DL_LightArmourBody_001_A.DL_LightArmourBody_001_A',
            light_armour_a_m = '/Game/CommunityMod/Materials/DL_LightArmourBody_001_A.DL_LightArmourBody_001_A',
            medium_armour_a_f = '/Game/CommunityMod/Materials/DL_MediumArmourBody001_A.DL_MediumArmourBody001_A',
            medium_armour_a_m = '/Game/CommunityMod/Materials/DL_MediumArmourBody001_A.DL_MediumArmourBody001_A',
            heavy_armour_a_f = '/Game/CommunityMod/Materials/DL_HeavyArmourBody001_A.DL_HeavyArmourBody001_A',
            heavy_armour_a_m = '/Game/CommunityMod/Materials/DL_HeavyArmourBody001_A.DL_HeavyArmourBody001_A',
            default_clothing_a_m = '/Game/CommunityMod/Materials/DL_ClothingBody001_A_M.DL_ClothingBody001_A_M',
            faction_banner_ancient = '/Game/CommunityMod/Materials/DL_FactionBannerA.DL_FactionBannerA',
            shield_mirrish = '/Game/CommunityMod/Materials/DL_ShieldMirrish.DL_ShieldMirrish',
        },
        FOOD = {
            shield_mirrish = '/Game/CommunityMod/Materials/FOOD_ShieldMirrish.FOOD_ShieldMirrish',
        },
        SK = {
            shield_small = '/Game/CommunityMod/Materials/SK_ShieldSmall.SK_ShieldSmall',
            shield_small_100 = '/Game/CommunityMod/Materials/SK_Weapons100.SK_Weapons100',
            shield_small_300 = '/Game/CommunityMod/Materials/SK_Weapons500.SK_Weapons500',
        },
        NG = {
            shield_small = '/Game/CommunityMod/Materials/NG_ShieldSmall.NG_ShieldSmall',
            shield_small_100 = '/Game/CommunityMod/Materials/NG_Weapons100.NG_Weapons100',
            shield_small_300 = '/Game/CommunityMod/Materials/NG_Weapons500.NG_Weapons500',
            crude_bow = '/Game/CommunityMod/Materials/NG_Weapons100.NG_Weapons100',
            spear_100 = '/Game/CommunityMod/Materials/NG_Weapons100.NG_Weapons100',
            sword_100 = '/Game/CommunityMod/Materials/NG_Weapons100.NG_Weapons100',
            auxiliary_armour_a_f = '/Game/CommunityMod/Materials/NG_AuxiliaryArmourBody001_A.NG_AuxiliaryArmourBody001_A',
            auxiliary_armour_a_m = '/Game/CommunityMod/Materials/NG_AuxiliaryArmourBody001_A.NG_AuxiliaryArmourBody001_A',
            light_armour_a_f = '/Game/CommunityMod/Materials/NG_LightArmourBody_001_A.NG_LightArmourBody_001_A',
            light_armour_a_m = '/Game/CommunityMod/Materials/NG_LightArmourBody_001_A.NG_LightArmourBody_001_A',
            medium_armour_a_f = '/Game/CommunityMod/Materials/NG_MediumArmourBody001_A.NG_MediumArmourBody001_A',
            medium_armour_a_m = '/Game/CommunityMod/Materials/NG_MediumArmourBody001_A.NG_MediumArmourBody001_A',
            heavy_armour_a_f = '/Game/CommunityMod/Materials/NG_HeavyArmourBody001_A.NG_HeavyArmourBody001_A',
            heavy_armour_a_m = '/Game/CommunityMod/Materials/NG_HeavyArmourBody001_A.NG_HeavyArmourBody001_A',
            faction_banner_ancient = '/Game/CommunityMod/Materials/NG_FactionBannerA.NG_FactionBannerA',
            shield_mirrish = '/Game/CommunityMod/Materials/NG_ShieldMirrish.NG_ShieldMirrish',
        },
    },
}
