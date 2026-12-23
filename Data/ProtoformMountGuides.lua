local _, atlas = ...
local npcNames = atlas.referenceNames.npc

local function pt(x, y, name, englishName, npc, map)
    map = map or atlas.protoformForgeMapID
    local zone = atlas.sourceUiMaps[map]
    return {
        map = map, place = zone[1], englishPlace = zone[2],
        x = x, y = y, boss = name, englishBoss = englishName, npc = npc,
        npcName = npc and name, englishNpcName = npc and englishName,
    }
end

-- https://www.wowhead.com/quest=64829 and https://www.wowhead.com/quest=65427
local commonPoints = {
    pt(.338, .495, npcNames[181397][1], npcNames[181397][2], 181397),
    pt(.614, .515, npcNames[180630][1], npcNames[180630][2], 180630),
    pt(.684, .302, atlas.localizedField("GUIDE_PROTOFORM_MOUNT_FORGE_ENTRANCE"), atlas.localeText("enUS", "GUIDE_PROTOFORM_MOUNT_FORGE_ENTRANCE")),
    pt(.702, .286, atlas.localizedField("GUIDE_PROTOFORM_MOUNT_SYNTHESIS_FORGE"), atlas.localeText("enUS", "GUIDE_PROTOFORM_MOUNT_SYNTHESIS_FORGE")),
}
local unlock = {
    key = "Getting started", title = atlas.localizedField("GUIDE_TITLE_GETTING_STARTED"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_GETTING_STARTED"), completionStep = 65427,
    text = atlas.localizedField("GUIDE_PROTOFORM_GETTING_STARTED_TEXT"),
    englishText = atlas.localeText("enUS", "GUIDE_PROTOFORM_GETTING_STARTED_TEXT"),
}

local function materials(slots, route, english)
    local function line(slot, instructions)
        local count, item = slot[1], slot[2]
        return ("%d × {item:%d} — %s"):format(count, item, instructions)
    end
    return table.concat({
        line(slots[1], english and atlas.localeText("enUS", "GUIDE_PROTOFORM_TEXT_LOOT_CREATURES_THROUGHOUT_ZONE_1970") or atlas.localizedField("GUIDE_PROTOFORM_TEXT_LOOT_CREATURES_THROUGHOUT_ZONE_1970")),
        line(slots[3], english and route.englishLattice or route.lattice),
        line(slots[2], english and route.englishRare or route.rare),
    }, "\n")
end

local function register(id, spell, route)
    local reward = atlas.mountRewardItems[id][1]
    local schematicQuest = route.schematicQuest
    local questLink = ("{quest:%d}"):format(schematicQuest)
    local slots = atlas.protoformMountRecipes[reward.item].slots
    local points = { unpack(commonPoints) }
    for _, point in ipairs(route.points) do points[#points + 1] = point end
    -- Keep link captions from the individual lines before combining the recipe.
    local searchText
    if atlas.getLocale() ~= "enUS" and atlas.getLocale() ~= "ruRU" then
        searchText = table.concat({
            atlas.localeText("ruRU", "GUIDE_PROTOFORM_TEXT_LOOT_CREATURES_THROUGHOUT_ZONE_1970"),
            atlas.fieldAlias(route.schematic, route.englishSchematic) or "",
            atlas.fieldAlias(route.lattice, route.englishLattice) or "",
            atlas.fieldAlias(route.rare, route.englishRare) or "",
        }, "\n")
    end
    atlas.mountGuides[id] = {
        spell = spell, points = points, searchText = searchText,
        sections = {
            unlock,
            { key = "Find the schematic", title = atlas.localizedField("GUIDE_TITLE_FIND_SCHEMATIC"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_FIND_SCHEMATIC"), completionStep = schematicQuest,
                text = route.schematicItem .. "\n" .. route.schematic,
                englishText = route.schematicItem .. "\n" .. route.englishSchematic },
            { key = "Gather the materials", title = atlas.localizedField("GUIDE_TITLE_GATHER_MATERIALS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_GATHER_MATERIALS"),
                text = materials(slots, route, false), englishText = materials(slots, route, true) },
            { key = "Synthesize the mount", title = atlas.localizedField("GUIDE_TITLE_SYNTHESIZE_MOUNT"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_SYNTHESIZE_MOUNT"), completionMount = id,
                text = atlas.localizedField("GUIDE_PROTOFORM_SYNTHESIZE_MOUNT_TEXT"):format(questLink, reward.item),
                englishText = atlas.localeText("enUS", "GUIDE_PROTOFORM_SYNTHESIZE_MOUNT_TEXT"):format(questLink, reward.item) },
        },
    }
end

-- https://www.wowhead.com/item=189458 · https://www.wowhead.com/item=189180 · https://www.wowhead.com/item=189150
register(1430, 342668, {
    schematicItem = "{item:189458}",
    schematicQuest = 65381,
    points = {
        pt(.620, .435, atlas.localizedField("GUIDE_PROTOFORM_SCHEMATIC_PILLAR"), atlas.localeText("enUS", "GUIDE_PROTOFORM_SCHEMATIC_PILLAR")),
        pt(.609, .430, npcNames[185266][1], npcNames[185266][2], 185266),
        pt(.752, .495, npcNames[182096][1], npcNames[182096][2], 182096),
    },
    schematic = atlas.localizedField("GUIDE_PROTOFORM_1430_SCHEMATIC"),
    englishSchematic = atlas.localeText("enUS", "GUIDE_PROTOFORM_1430_SCHEMATIC"),
    lattice = atlas.localizedField("GUIDE_PROTOFORM_1430_LATTICE"),
    englishLattice = atlas.localeText("enUS", "GUIDE_PROTOFORM_1430_LATTICE"),
    rare = atlas.localizedField("GUIDE_PROTOFORM_1430_RARE"),
    englishRare = atlas.localeText("enUS", "GUIDE_PROTOFORM_1430_RARE"),
})

-- https://www.wowhead.com/achievement=15402
-- https://www.wowhead.com/item=189455 (Servitor Interface 181135 replaces the schematic)
-- https://www.wowhead.com/item=189176 and https://www.wowhead.com/item=187635
register(1431, 342671, {
    schematicItem = "{item:189455}",
    schematicQuest = 65375,
    points = {
        pt(.702, .286, npcNames[181135][1], npcNames[181135][2], 181135),
        pt(.466, .110, npcNames[183249][1], npcNames[183249][2], 183249),
        pt(.500, .680, npcNames[183596][1], npcNames[183596][2], 183596),
    },
    schematic = atlas.localizedField("GUIDE_PROTOFORM_1431_SCHEMATIC"),
    englishSchematic = atlas.localeText("enUS", "GUIDE_PROTOFORM_1431_SCHEMATIC"),
    rare = atlas.localizedField("GUIDE_PROTOFORM_1431_RARE"),
    englishRare = atlas.localeText("enUS", "GUIDE_PROTOFORM_1431_RARE"),
    lattice = atlas.localizedField("GUIDE_PROTOFORM_1431_LATTICE"),
    englishLattice = atlas.localeText("enUS", "GUIDE_PROTOFORM_1431_LATTICE"),
})

-- https://www.wowhead.com/item=189472 and https://www.wowhead.com/quest=65395
-- https://www.wowhead.com/guide/protoform-synthesis-crafting-system-mounts-pets-zereth-mortis (climb)
-- https://www.wowhead.com/item=189180 and https://www.wowhead.com/item=189154
register(1433, 342678, {
    schematicItem = "{item:189472}",
    schematicQuest = 65395,
    points = {
        pt(.503, .271, atlas.localizedField("GUIDE_PROTOFORM_SCHEMATIC_UPPER_PLATFORM"), atlas.localeText("enUS", "GUIDE_PROTOFORM_SCHEMATIC_UPPER_PLATFORM")),
        pt(.504, .285, atlas.localizedField("GUIDE_PROTOFORM_START_CLIMB"), atlas.localeText("enUS", "GUIDE_PROTOFORM_START_CLIMB")),
        pt(.502, .290, atlas.localizedField("GUIDE_SHARED_BROKEN_PILLAR"), atlas.localeText("enUS", "GUIDE_SHARED_BROKEN_PILLAR")),
        pt(.500, .284, atlas.localizedField("GUIDE_PROTOFORM_FLOATING_ORB"), atlas.localeText("enUS", "GUIDE_PROTOFORM_FLOATING_ORB")),
        pt(.503, .272, atlas.localizedField("GUIDE_PROTOFORM_UPPER_PLATFORM"), atlas.localeText("enUS", "GUIDE_PROTOFORM_UPPER_PLATFORM")),
        pt(.772, .466, npcNames[182096][1], npcNames[182096][2], 182096),
        pt(.526, .262, npcNames[178158][1], npcNames[178158][2], 178158),
    },
    schematic = atlas.localizedField("GUIDE_PROTOFORM_1433_SCHEMATIC"),
    englishSchematic = atlas.localeText("enUS", "GUIDE_PROTOFORM_1433_SCHEMATIC"),
    rare = atlas.localizedField("GUIDE_PROTOFORM_1433_RARE"),
    englishRare = atlas.localeText("enUS", "GUIDE_PROTOFORM_1433_RARE"),
    lattice = atlas.localizedField("GUIDE_PROTOFORM_1433_LATTICE"),
    englishLattice = atlas.localeText("enUS", "GUIDE_PROTOFORM_1433_LATTICE"),
})

-- https://www.wowhead.com/object=375905 and https://www.wowhead.com/quest=65384
-- ATT Instances: map 2047, 45.4, 32.6; ATT Zones and Wowhead item 189172: outdoor echo spawns
-- https://www.wowhead.com/item=189145 and https://www.wowhead.com/npc=185487
register(1448, 346719, {
    schematicItem = "{item:189461}",
    schematicQuest = 65384,
    points = {
        pt(.809, .534, atlas.localizedField("GUIDE_PROTOFORM_SEPULCHER_FIRST_ONES_ENTRANCE"), atlas.localeText("enUS", "GUIDE_PROTOFORM_SEPULCHER_FIRST_ONES_ENTRANCE")),
        pt(.454, .326, atlas.localizedField("GUIDE_PROTOFORM_SCHEMATIC_CHAIN"), atlas.localeText("enUS", "GUIDE_PROTOFORM_SCHEMATIC_CHAIN"), nil, 2047),
        pt(.776, .590, atlas.localizedField("GUIDE_PROTOFORM_WATERFALL_CAVE"), atlas.localeText("enUS", "GUIDE_PROTOFORM_WATERFALL_CAVE")),
        pt(.774, .454, atlas.localizedField("GUIDE_PROTOFORM_TOP_WATERFALL"), atlas.localeText("enUS", "GUIDE_PROTOFORM_TOP_WATERFALL")),
        pt(.586, .899, atlas.localizedField("GUIDE_PROTOFORM_WATERFALL_BENEATH_DISTANT_ORB"), atlas.localeText("enUS", "GUIDE_PROTOFORM_WATERFALL_BENEATH_DISTANT_ORB")),
        pt(.556, .690, npcNames[185487][1], npcNames[185487][2], 185487),
    },
    schematic = atlas.localizedField("GUIDE_PROTOFORM_1448_SCHEMATIC"),
    englishSchematic = atlas.localeText("enUS", "GUIDE_PROTOFORM_1448_SCHEMATIC"),
    rare = atlas.localizedField("GUIDE_PROTOFORM_1448_RARE"),
    englishRare = atlas.localeText("enUS", "GUIDE_PROTOFORM_1448_RARE"),
    lattice = atlas.localizedField("GUIDE_PROTOFORM_1448_LATTICE"),
    englishLattice = atlas.localeText("enUS", "GUIDE_PROTOFORM_1448_LATTICE"),
})

-- https://www.wowhead.com/object=375907 and https://www.wowhead.com/item=189476
-- ATT Instances: map 2061, 63.2, 51.9; https://www.wowhead.com/item=189172; https://www.wowhead.com/item=189156
register(1523, 359230, {
    schematicItem = "{item:189476}",
    schematicQuest = 65399,
    points = {
        pt(.809, .534, atlas.localizedField("GUIDE_PROTOFORM_SEPULCHER_FIRST_ONES_ENTRANCE"), atlas.localeText("enUS", "GUIDE_PROTOFORM_SEPULCHER_FIRST_ONES_ENTRANCE")),
        pt(.6318, .5192, atlas.localizedField("GUIDE_PROTOFORM_SCHEMATIC_SECOND_ROOM"), atlas.localeText("enUS", "GUIDE_PROTOFORM_SCHEMATIC_SECOND_ROOM"), nil, 2061),
        pt(.776, .590, atlas.localizedField("GUIDE_PROTOFORM_WATERFALL_CAVE"), atlas.localeText("enUS", "GUIDE_PROTOFORM_WATERFALL_CAVE")),
        pt(.774, .454, atlas.localizedField("GUIDE_PROTOFORM_TOP_WATERFALL"), atlas.localeText("enUS", "GUIDE_PROTOFORM_TOP_WATERFALL")),
        pt(.586, .899, atlas.localizedField("GUIDE_PROTOFORM_WATERFALL_BENEATH_DISTANT_ORB"), atlas.localeText("enUS", "GUIDE_PROTOFORM_WATERFALL_BENEATH_DISTANT_ORB")),
        pt(.402, .712, npcNames[178935][1], npcNames[178935][2], 178935),
    },
    schematic = atlas.localizedField("GUIDE_PROTOFORM_1523_SCHEMATIC"),
    englishSchematic = atlas.localeText("enUS", "GUIDE_PROTOFORM_1523_SCHEMATIC"),
    rare = atlas.localizedField("GUIDE_PROTOFORM_1448_RARE"),
    englishRare = atlas.localeText("enUS", "GUIDE_PROTOFORM_1448_RARE"),
    lattice = atlas.localizedField("GUIDE_PROTOFORM_1523_LATTICE"),
    englishLattice = atlas.localeText("enUS", "GUIDE_PROTOFORM_1523_LATTICE"),
})

-- https://www.wowhead.com/object=375388 and https://www.wowhead.com/quest=65400
-- ATT Instances: Xy'pro 185032 and High Value Cache 375893 at map 2061, 22.0, 38.0.
-- https://www.wowhead.com/item=189175 and https://www.wowhead.com/item=187781
register(1524, 359231, {
    schematicItem = "{item:189477}",
    schematicQuest = 65400,
    points = {
        pt(.642, .356, atlas.localizedField("GUIDE_PROTOFORM_SCHEMATIC_UPPER_CAGE"), atlas.localeText("enUS", "GUIDE_PROTOFORM_SCHEMATIC_UPPER_CAGE")),
        pt(.809, .534, atlas.localizedField("GUIDE_PROTOFORM_SEPULCHER_FIRST_ONES_ENTRANCE"), atlas.localeText("enUS", "GUIDE_PROTOFORM_SEPULCHER_FIRST_ONES_ENTRANCE")),
        pt(.220, .380, npcNames[185032][1], npcNames[185032][2], 185032, 2061),
        pt(.372, .447, npcNames[183962][1], npcNames[183962][2], 183962),
        pt(.402, .712, npcNames[178935][1], npcNames[178935][2], 178935),
    },
    schematic = atlas.localizedField("GUIDE_PROTOFORM_1524_SCHEMATIC"),
    englishSchematic = atlas.localeText("enUS", "GUIDE_PROTOFORM_1524_SCHEMATIC"),
    rare = atlas.localizedField("GUIDE_PROTOFORM_1524_RARE"),
    englishRare = atlas.localeText("enUS", "GUIDE_PROTOFORM_1524_RARE"),
    lattice = atlas.localizedField("GUIDE_PROTOFORM_1524_LATTICE"),
    englishLattice = atlas.localeText("enUS", "GUIDE_PROTOFORM_1524_LATTICE"),
})

-- https://www.wowhead.com/object=375484 and https://www.wowhead.com/npc=185293
-- https://www.wowhead.com/quest=65401, https://www.wowhead.com/item=189174 and https://www.wowhead.com/item=189156
register(1525, 359232, {
    schematicItem = "{item:189478}",
    schematicQuest = 65401,
    points = {
        pt(.3834, .7798, atlas.localizedField("GUIDE_PROTOFORM_WAY_VALLEY"), atlas.localeText("enUS", "GUIDE_PROTOFORM_WAY_VALLEY")),
        pt(.372, .782, npcNames[185293][1], npcNames[185293][2], 185293),
        pt(.371, .783, atlas.localizedField("GUIDE_SHARED_GRATEFUL_BOON"), atlas.localeText("enUS", "GUIDE_SHARED_GRATEFUL_BOON")),
        pt(.348, .642, npcNames[182257][1], npcNames[182257][2], 182257),
        pt(.402, .712, npcNames[178935][1], npcNames[178935][2], 178935),
    },
    schematic = atlas.localizedField("GUIDE_PROTOFORM_1525_SCHEMATIC"),
    englishSchematic = atlas.localeText("enUS", "GUIDE_PROTOFORM_1525_SCHEMATIC"),
    rare = atlas.localizedField("GUIDE_PROTOFORM_1525_RARE"),
    englishRare = atlas.localeText("enUS", "GUIDE_PROTOFORM_1525_RARE"),
    lattice = atlas.localizedField("GUIDE_PROTOFORM_1524_LATTICE"),
    englishLattice = atlas.localeText("enUS", "GUIDE_PROTOFORM_1524_LATTICE"),
})

-- https://www.wowhead.com/quest=65427 and https://www.wowhead.com/quest=65380
-- https://www.wowhead.com/item=189178 and https://www.wowhead.com/item=187635
register(1526, 359278, {
    schematicItem = "{item:189457}",
    schematicQuest = 65380,
    points = {
        pt(.706, .273, atlas.localizedField("GUIDE_PROTOFORM_REPOSITORY_VAULT"), atlas.localeText("enUS", "GUIDE_PROTOFORM_REPOSITORY_VAULT")),
        pt(.809, .534, atlas.localizedField("GUIDE_PROTOFORM_SEPULCHER_FIRST_ONES_ENTRANCE"), atlas.localeText("enUS", "GUIDE_PROTOFORM_SEPULCHER_FIRST_ONES_ENTRANCE")),
        pt(.372, .447, npcNames[183962][1], npcNames[183962][2], 183962),
        pt(.500, .680, npcNames[183596][1], npcNames[183596][2], 183596),
    },
    schematic = atlas.localizedField("GUIDE_PROTOFORM_1526_SCHEMATIC"),
    englishSchematic = atlas.localeText("enUS", "GUIDE_PROTOFORM_1526_SCHEMATIC"),
    rare = atlas.localizedField("GUIDE_PROTOFORM_1526_RARE"),
    englishRare = atlas.localeText("enUS", "GUIDE_PROTOFORM_1526_RARE"),
    lattice = atlas.localizedField("GUIDE_PROTOFORM_1526_LATTICE"),
    englishLattice = atlas.localeText("enUS", "GUIDE_PROTOFORM_1526_LATTICE"),
})

-- https://www.wowhead.com/object=375889, https://www.wowhead.com/item=189456 and https://www.wowhead.com/quest=65379
-- ATT Instances: Xy'pro 185032 and High Value Cache 375893 at map 2061, 22.0, 38.0.
-- https://www.wowhead.com/item=189175 and https://www.wowhead.com/item=187635
register(1528, 359277, {
    schematicItem = "{item:189456}",
    schematicQuest = 65379,
    points = {
        pt(.606, .305, atlas.localizedField("GUIDE_SHARED_MAWSWORN_CACHE"), atlas.localeText("enUS", "GUIDE_SHARED_MAWSWORN_CACHE")),
        pt(.809, .534, atlas.localizedField("GUIDE_PROTOFORM_SEPULCHER_FIRST_ONES_ENTRANCE"), atlas.localeText("enUS", "GUIDE_PROTOFORM_SEPULCHER_FIRST_ONES_ENTRANCE")),
        pt(.220, .380, npcNames[185032][1], npcNames[185032][2], 185032, 2061),
        pt(.372, .447, npcNames[183962][1], npcNames[183962][2], 183962),
        pt(.500, .680, npcNames[183596][1], npcNames[183596][2], 183596),
    },
    schematic = atlas.localizedField("GUIDE_PROTOFORM_1528_SCHEMATIC"),
    englishSchematic = atlas.localeText("enUS", "GUIDE_PROTOFORM_1528_SCHEMATIC"),
    rare = atlas.localizedField("GUIDE_PROTOFORM_1524_RARE"),
    englishRare = atlas.localeText("enUS", "GUIDE_PROTOFORM_1524_RARE"),
    lattice = atlas.localizedField("GUIDE_PROTOFORM_1528_LATTICE"),
    englishLattice = atlas.localeText("enUS", "GUIDE_PROTOFORM_1528_LATTICE"),
})

-- Forged Spiteflyer: schematic object 375389, reagent and lattice drops 189173 and 189154.
-- https://www.wowhead.com/object=375389 https://www.wowhead.com/item=189173 https://www.wowhead.com/item=189154
register(1533, 359367, {
    schematicItem = "{item:189475}",
    schematicQuest = 65398,
    points = {
        pt(.533, .257, atlas.localizedField("GUIDE_PROTOFORM_SCHEMATIC_VESPOID_HIVE"), atlas.localeText("enUS", "GUIDE_PROTOFORM_SCHEMATIC_VESPOID_HIVE")),
        pt(.482, .100, npcNames[183253][1], npcNames[183253][2], 183253),
        pt(.508, .292, npcNames[178158][1], npcNames[178158][2], 178158),
    },
    schematic = atlas.localizedField("GUIDE_PROTOFORM_1533_SCHEMATIC"),
    englishSchematic = atlas.localeText("enUS", "GUIDE_PROTOFORM_1533_SCHEMATIC"),
    rare = atlas.localizedField("GUIDE_PROTOFORM_1533_RARE"),
    englishRare = atlas.localeText("enUS", "GUIDE_PROTOFORM_1533_RARE"),
    lattice = atlas.localizedField("GUIDE_PROTOFORM_1533_LATTICE"),
    englishLattice = atlas.localeText("enUS", "GUIDE_PROTOFORM_1533_LATTICE"),
})

-- Buzz: relic sites and encounter from ATT object 375403 and the player report on NPC 185502.
-- https://www.wowhead.com/item=189474 https://www.wowhead.com/npc=185502 https://www.wowhead.com/item=189176
register(1534, 359366, {
    schematicItem = "{item:189474}",
    schematicQuest = 65397,
    points = {
        pt(.420, .342, atlas.localizedField("OBJECT_375403"), atlas.localeText("enUS", "OBJECT_375403")),
        pt(.534, .258, atlas.localizedField("OBJECT_375403"), atlas.localeText("enUS", "OBJECT_375403")),
        pt(.504, .412, atlas.localizedField("OBJECT_375403"), atlas.localeText("enUS", "OBJECT_375403")),
        pt(.528, .458, atlas.localizedField("OBJECT_375403"), atlas.localeText("enUS", "OBJECT_375403")),
        pt(.644, .634, atlas.localizedField("OBJECT_375403"), atlas.localeText("enUS", "OBJECT_375403")),
        pt(.480, .092, npcNames[183249][1], npcNames[183249][2], 183249),
        pt(.504, .412, npcNames[183258][1], npcNames[183258][2], 183258),
    },
    schematic = atlas.localizedField("GUIDE_PROTOFORM_1534_SCHEMATIC"),
    englishSchematic = atlas.localeText("enUS", "GUIDE_PROTOFORM_1534_SCHEMATIC"),
    rare = atlas.localizedField("GUIDE_PROTOFORM_1534_RARE"),
    englishRare = atlas.localeText("enUS", "GUIDE_PROTOFORM_1534_RARE"),
    lattice = atlas.localizedField("GUIDE_PROTOFORM_1534_LATTICE"),
    englishLattice = atlas.localeText("enUS", "GUIDE_PROTOFORM_1534_LATTICE"),
})

-- Spell 366670: Restore Genesis Potencies (ruRU: Восстановление способностей генезиса).
-- Bronzewing Vespoid: ATT object 375391 on map 2029. Ingot route from ATT object 375189,
-- NPC 185261, weekly flag 65532 and https://www.wowhead.com/item=189179.
-- https://www.wowhead.com/item=189473 https://www.wowhead.com/item=187663
register(1535, 359364, {
    schematicItem = "{item:189473}",
    schematicQuest = 65396,
    points = {
        pt(.506, .319, atlas.localizedField("GUIDE_PROTOFORM_GRAVID_REPOSE_ENTRANCE"), atlas.localeText("enUS", "GUIDE_PROTOFORM_GRAVID_REPOSE_ENTRANCE")),
        pt(.4893, .4047, atlas.localizedField("GUIDE_PROTOFORM_SCHEMATIC_TOP_RAMP"), atlas.localeText("enUS", "GUIDE_PROTOFORM_SCHEMATIC_TOP_RAMP"), nil, 2029),
        pt(.496, .311, atlas.localizedField("OBJECT_375189"), atlas.localeText("enUS", "OBJECT_375189")),
        pt(.313, .650, npcNames[185261][1], npcNames[185261][2], 185261, 2029),
        pt(.508, .292, npcNames[178158][1], npcNames[178158][2], 178158),
    },
    schematic = atlas.localizedField("GUIDE_PROTOFORM_1535_SCHEMATIC"),
    englishSchematic = atlas.localeText("enUS", "GUIDE_PROTOFORM_1535_SCHEMATIC"),
    rare = atlas.localizedField("GUIDE_PROTOFORM_1535_RARE"),
    englishRare = atlas.localeText("enUS", "GUIDE_PROTOFORM_1535_RARE"),
    lattice = atlas.localizedField("GUIDE_PROTOFORM_1535_LATTICE"),
    englishLattice = atlas.localeText("enUS", "GUIDE_PROTOFORM_1535_LATTICE"),
})

-- Mawdapted Raptora: ATT NPC 181412, raid chest 375893 on map 2061, orb 190727 and weekly flag 66285.
-- https://www.wowhead.com/item=189459 https://www.wowhead.com/item=189175 https://www.wowhead.com/item=190727
register(1536, 359372, {
    schematicItem = "{item:189459}",
    schematicQuest = 65382,
    points = {
        pt(.614, .240, npcNames[181412][1], npcNames[181412][2], 181412),
        pt(.220, .380, npcNames[185032][1], npcNames[185032][2], 185032, 2061),
        pt(.608, .430, npcNames[185266][1], npcNames[185266][2], 185266),
    },
    schematic = atlas.localizedField("GUIDE_PROTOFORM_1536_SCHEMATIC"),
    englishSchematic = atlas.localeText("enUS", "GUIDE_PROTOFORM_1536_SCHEMATIC"),
    rare = atlas.localizedField("GUIDE_PROTOFORM_1536_RARE"),
    englishRare = atlas.localeText("enUS", "GUIDE_PROTOFORM_1536_RARE"),
    lattice = atlas.localizedField("GUIDE_PROTOFORM_1536_LATTICE"),
    englishLattice = atlas.localeText("enUS", "GUIDE_PROTOFORM_1536_LATTICE"),
})

-- Raptora Swooper: ATT object 375371, Wowhead reports on item 187668 and exact loot sources.
-- https://www.wowhead.com/item=187668 https://www.wowhead.com/item=189173 https://www.wowhead.com/item=189150
register(1537, 359373, {
    schematicItem = "{item:189460}",
    schematicQuest = 65383,
    points = {
        pt(.6574, .3593, atlas.localizedField("GUIDE_PROTOFORM_CHAMBER_SHAPING_ENTRANCE"), atlas.localeText("enUS", "GUIDE_PROTOFORM_CHAMBER_SHAPING_ENTRANCE")),
        pt(.674, .402, atlas.localizedField("GUIDE_PROTOFORM_SCHEMATIC_TABLE"), atlas.localeText("enUS", "GUIDE_PROTOFORM_SCHEMATIC_TABLE")),
        pt(.482, .100, npcNames[183253][1], npcNames[183253][2], 183253),
        pt(.608, .430, npcNames[185266][1], npcNames[185266][2], 185266),
    },
    schematic = atlas.localizedField("GUIDE_PROTOFORM_1537_SCHEMATIC"),
    englishSchematic = atlas.localeText("enUS", "GUIDE_PROTOFORM_1537_SCHEMATIC"),
    rare = atlas.localizedField("GUIDE_PROTOFORM_1537_RARE"),
    englishRare = atlas.localeText("enUS", "GUIDE_PROTOFORM_1537_RARE"),
    lattice = atlas.localizedField("GUIDE_PROTOFORM_1537_LATTICE"),
    englishLattice = atlas.localeText("enUS", "GUIDE_PROTOFORM_1537_LATTICE"),
})

-- Bronze Helicid: ATT quest 66042, reward cache 191139, quest prerequisite 65305.
-- https://www.wowhead.com/quest=66042 https://www.wowhead.com/item=191139 https://www.wowhead.com/item=189179
register(1538, 359376, {
    schematicItem = "{item:189462}",
    schematicQuest = 65385,
    points = {
        pt(.350, .648, npcNames[181183][1], npcNames[181183][2], 181183),
        pt(.496, .311, atlas.localizedField("OBJECT_375189"), atlas.localeText("enUS", "OBJECT_375189")),
        pt(.506, .319, atlas.localizedField("GUIDE_PROTOFORM_GRAVID_REPOSE_ENTRANCE"), atlas.localeText("enUS", "GUIDE_PROTOFORM_GRAVID_REPOSE_ENTRANCE")),
        pt(.313, .650, npcNames[185261][1], npcNames[185261][2], 185261, 2029),
        pt(.554, .684, npcNames[185487][1], npcNames[185487][2], 185487),
    },
    schematic = atlas.localizedField("GUIDE_PROTOFORM_1538_SCHEMATIC"),
    englishSchematic = atlas.localeText("enUS", "GUIDE_PROTOFORM_1538_SCHEMATIC"),
    rare = atlas.localizedField("GUIDE_PROTOFORM_1538_RARE"),
    englishRare = atlas.localeText("enUS", "GUIDE_PROTOFORM_1538_RARE"),
    lattice = atlas.localizedField("GUIDE_PROTOFORM_1538_LATTICE"),
    englishLattice = atlas.localeText("enUS", "GUIDE_PROTOFORM_1538_LATTICE"),
})

-- Fleetpod: ATT object 375746 on map 2029, quest 65651 and mount-creation requirement on object 375188.
-- https://www.wowhead.com/object=375188 https://www.wowhead.com/object=375746 https://www.wowhead.com/item=189178
-- LFR wing: https://worldofwarcraft.blizzard.com/ru-ru/news/23774003, NPC 205959 in Oribos.
register(1539, 359377, {
    schematicItem = "{item:189463}",
    schematicQuest = 65386,
    points = {
        pt(.477, .346, atlas.localizedField("OBJECT_375188"), atlas.localeText("enUS", "OBJECT_375188")),
        pt(.506, .319, atlas.localizedField("GUIDE_PROTOFORM_GRAVID_REPOSE_ENTRANCE"), atlas.localeText("enUS", "GUIDE_PROTOFORM_GRAVID_REPOSE_ENTRANCE")),
        pt(.514, .800, npcNames[184900][1], npcNames[184900][2], 184900, 2029),
        pt(.490, .731, atlas.localizedField("GUIDE_PROTOFORM_PROTOTYPE_SCHEMATIC"), atlas.localeText("enUS", "GUIDE_PROTOFORM_PROTOTYPE_SCHEMATIC"), nil, 2029),
        pt(.415, .712, npcNames[205959][1], npcNames[205959][2], 205959, 1670),
        pt(.554, .684, npcNames[185487][1], npcNames[185487][2], 185487),
    },
    schematic = atlas.localizedField("GUIDE_PROTOFORM_1539_SCHEMATIC"),
    englishSchematic = atlas.localeText("enUS", "GUIDE_PROTOFORM_1539_SCHEMATIC"),
    rare = atlas.localizedField("GUIDE_PROTOFORM_1539_RARE"),
    englishRare = atlas.localeText("enUS", "GUIDE_PROTOFORM_1539_RARE"),
    lattice = atlas.localizedField("GUIDE_PROTOFORM_1539_LATTICE"),
    englishLattice = atlas.localeText("enUS", "GUIDE_PROTOFORM_1539_LATTICE"),
})

-- Scarlet Helicid: ATT object 375981 and Protector 180746, whose consoles require matching sigils.
-- https://www.wowhead.com/object=375981 https://www.wowhead.com/npc=180746 https://www.wowhead.com/item=189145
register(1540, 359378, {
    schematicItem = "{item:189464}",
    schematicQuest = 65387,
    points = {
        pt(.477, .096, atlas.localizedField("GUIDE_PROTOFORM_SCHEMATIC_TOP_ARCH"), atlas.localeText("enUS", "GUIDE_PROTOFORM_SCHEMATIC_TOP_ARCH")),
        pt(.395, .268, npcNames[180746][1], npcNames[180746][2], 180746),
        pt(.430, .215, atlas.localizedField("GUIDE_PROTOFORM_MYSTERIOUS_SIGIL"), atlas.localeText("enUS", "GUIDE_PROTOFORM_MYSTERIOUS_SIGIL")),
        pt(.449, .224, atlas.localizedField("GUIDE_PROTOFORM_MYSTERIOUS_SIGIL"), atlas.localeText("enUS", "GUIDE_PROTOFORM_MYSTERIOUS_SIGIL")),
        pt(.468, .233, atlas.localizedField("GUIDE_PROTOFORM_MYSTERIOUS_SIGIL"), atlas.localeText("enUS", "GUIDE_PROTOFORM_MYSTERIOUS_SIGIL")),
        pt(.484, .241, atlas.localizedField("GUIDE_PROTOFORM_MYSTERIOUS_SIGIL"), atlas.localeText("enUS", "GUIDE_PROTOFORM_MYSTERIOUS_SIGIL")),
        pt(.554, .684, npcNames[185487][1], npcNames[185487][2], 185487),
    },
    schematic = atlas.localizedField("GUIDE_PROTOFORM_1540_SCHEMATIC"),
    englishSchematic = atlas.localeText("enUS", "GUIDE_PROTOFORM_1540_SCHEMATIC"),
    rare = atlas.localizedField("GUIDE_PROTOFORM_1540_RARE"),
    englishRare = atlas.localeText("enUS", "GUIDE_PROTOFORM_1540_RARE"),
    lattice = atlas.localizedField("GUIDE_PROTOFORM_1540_LATTICE"),
    englishLattice = atlas.localeText("enUS", "GUIDE_PROTOFORM_1540_LATTICE"),
})

-- ATT: q(65388), o(375950). https://www.wowhead.com/item=189465/schematic-genesis-crawler
-- https://www.wowhead.com/object=375950/bauble-of-pure-innovation
-- https://www.wowhead.com/npc=181685/tarachnid
register(1541, 359401, {
    schematicItem = "{item:189465}",
    schematicQuest = 65388,
    points = {
        pt(.315, .503, atlas.localizedField("GUIDE_PROTOFORM_SCHEMATIC_ABOVE_DOORWAY"), atlas.localeText("enUS", "GUIDE_PROTOFORM_SCHEMATIC_ABOVE_DOORWAY")),
        pt(.345, .497, atlas.localizedField("GUIDE_PROTOFORM_PET_BED_FIRIMS_CAVE"), atlas.localeText("enUS", "GUIDE_PROTOFORM_PET_BED_FIRIMS_CAVE")),
        pt(.536, .270, npcNames[181685][1], npcNames[181685][2], 181685),
    },
    schematic = atlas.localizedField("GUIDE_PROTOFORM_1541_SCHEMATIC"),
    englishSchematic = atlas.localeText("enUS", "GUIDE_PROTOFORM_1541_SCHEMATIC"),
    rare = atlas.localizedField("GUIDE_PROTOFORM_1541_RARE"),
    englishRare = atlas.localeText("enUS", "GUIDE_PROTOFORM_1541_RARE"),
    lattice = atlas.localizedField("GUIDE_PROTOFORM_1541_LATTICE"),
    englishLattice = atlas.localeText("enUS", "GUIDE_PROTOFORM_1541_LATTICE"),
})

-- ATT: q(65389), n(180746). https://www.wowhead.com/item=189466/schematic-tarachnid-creeper
-- https://www.wowhead.com/npc=180746/protector-of-the-first-ones
-- https://www.wowhead.com/item=189177/revelation-key
register(1542, 359402, {
    schematicItem = "{item:189466}",
    schematicQuest = 65389,
    points = {
        pt(.629, .220, atlas.localizedField("GUIDE_PROTOFORM_BUILDING_ENTRANCE"), atlas.localeText("enUS", "GUIDE_PROTOFORM_BUILDING_ENTRANCE")),
        pt(.630, .215, atlas.localizedField("GUIDE_PROTOFORM_SCHEMATIC_FLOOR"), atlas.localeText("enUS", "GUIDE_PROTOFORM_SCHEMATIC_FLOOR")),
        pt(.390, .276, npcNames[180746][1], npcNames[180746][2], 180746),
        pt(.430, .215, atlas.localizedField("GUIDE_PROTOFORM_V_SHAPED_SIGIL"), atlas.localeText("enUS", "GUIDE_PROTOFORM_V_SHAPED_SIGIL")),
        pt(.449, .224, atlas.localizedField("GUIDE_PROTOFORM_DIAMOND_SHAPED_SIGIL"), atlas.localeText("enUS", "GUIDE_PROTOFORM_DIAMOND_SHAPED_SIGIL")),
        pt(.468, .233, atlas.localizedField("GUIDE_PROTOFORM_M_SHAPED_SIGIL"), atlas.localeText("enUS", "GUIDE_PROTOFORM_M_SHAPED_SIGIL")),
        pt(.484, .241, atlas.localizedField("GUIDE_PROTOFORM_H_SHAPED_SIGIL"), atlas.localeText("enUS", "GUIDE_PROTOFORM_H_SHAPED_SIGIL")),
        pt(.536, .270, npcNames[181685][1], npcNames[181685][2], 181685),
    },
    schematic = atlas.localizedField("GUIDE_PROTOFORM_1542_SCHEMATIC"),
    englishSchematic = atlas.localeText("enUS", "GUIDE_PROTOFORM_1542_SCHEMATIC"),
    rare = atlas.localizedField("GUIDE_PROTOFORM_1542_RARE"),
    englishRare = atlas.localeText("enUS", "GUIDE_PROTOFORM_1542_RARE"),
    lattice = atlas.localizedField("GUIDE_PROTOFORM_1542_LATTICE"),
    englishLattice = atlas.localeText("enUS", "GUIDE_PROTOFORM_1542_LATTICE"),
})

-- ATT: q(65390), n(185092). https://www.wowhead.com/item=189467/schematic-ineffable-skitterer
-- https://www.wowhead.com/npc=185092/shade-of-irik-tu
-- https://www.wowhead.com/npc=183184/dominated-laborer
register(1543, 359403, {
    schematicItem = "{item:189467}",
    schematicQuest = 65390,
    points = {
        pt(.348, .488, npcNames[185092][1], npcNames[185092][2], 185092),
        pt(.474, .132, npcNames[183184][1], npcNames[183184][2], 183184),
        pt(.536, .270, npcNames[181685][1], npcNames[181685][2], 181685),
    },
    schematic = atlas.localizedField("GUIDE_PROTOFORM_1543_SCHEMATIC"),
    englishSchematic = atlas.localeText("enUS", "GUIDE_PROTOFORM_1543_SCHEMATIC"),
    rare = atlas.localizedField("GUIDE_PROTOFORM_1543_RARE"),
    englishRare = atlas.localeText("enUS", "GUIDE_PROTOFORM_1543_RARE"),
    lattice = atlas.localizedField("GUIDE_PROTOFORM_1541_LATTICE"),
    englishLattice = atlas.localeText("enUS", "GUIDE_PROTOFORM_1541_LATTICE"),
})

-- ATT: q(65391), crs(178803), o(375950). https://www.wowhead.com/item=189468/schematic-goldplate-bufonid
-- https://www.wowhead.com/npc=178803/accelerated-bufonid
-- https://www.wowhead.com/object=375950/bauble-of-pure-innovation
register(1547, 359413, {
    schematicItem = "{item:189468}",
    schematicQuest = 65391,
    points = {
        pt(.518, .758, npcNames[178803][1], npcNames[178803][2], 178803),
        pt(.345, .497, atlas.localizedField("GUIDE_PROTOFORM_PET_BED_FIRIMS_CAVE"), atlas.localeText("enUS", "GUIDE_PROTOFORM_PET_BED_FIRIMS_CAVE")),
        pt(.772, .528, npcNames[178803][1], npcNames[178803][2], 178803),
    },
    schematic = atlas.localizedField("GUIDE_PROTOFORM_1547_SCHEMATIC"),
    englishSchematic = atlas.localeText("enUS", "GUIDE_PROTOFORM_1547_SCHEMATIC"),
    rare = atlas.localizedField("GUIDE_PROTOFORM_1541_RARE"),
    englishRare = atlas.localeText("enUS", "GUIDE_PROTOFORM_1541_RARE"),
    lattice = atlas.localizedField("GUIDE_PROTOFORM_1547_LATTICE"),
    englishLattice = atlas.localeText("enUS", "GUIDE_PROTOFORM_1547_LATTICE"),
})

-- ATT: q(65393), o(373561), e(2461), i(187781). https://www.wowhead.com/item=189469/schematic-prototype-leaper
-- https://www.wowhead.com/object=373561/forgotten-proto-vault
-- https://www.wowhead.com/item=189178/tools-of-incomprehensible-experimentation
-- https://www.wowhead.com/npc=183962/olea-manu
register(1570, 363703, {
    schematicItem = "{item:189469}",
    schematicQuest = 65393,
    points = {
        pt(.670, .694, atlas.localizedField("GUIDE_SHARED_FORGOTTEN_PROTO_VAULT"), atlas.localeText("enUS", "GUIDE_SHARED_FORGOTTEN_PROTO_VAULT")),
        pt(.600, .688, atlas.localizedField("GUIDE_PROTOFORM_WORLD_QUEST_START"), atlas.localeText("enUS", "GUIDE_PROTOFORM_WORLD_QUEST_START")),
        pt(.8061, .5341, atlas.localizedField("GUIDE_PROTOFORM_SEPULCHER_FIRST_ONES_ENTRANCE"), atlas.localeText("enUS", "GUIDE_PROTOFORM_SEPULCHER_FIRST_ONES_ENTRANCE")),
        pt(.372, .447, npcNames[183962][1], npcNames[183962][2], 183962),
        pt(.518, .758, npcNames[178803][1], npcNames[178803][2], 178803),
    },
    schematic = atlas.localizedField("GUIDE_PROTOFORM_1570_SCHEMATIC"),
    englishSchematic = atlas.localeText("enUS", "GUIDE_PROTOFORM_1570_SCHEMATIC"),
    rare = atlas.localizedField("GUIDE_PROTOFORM_1570_RARE"),
    englishRare = atlas.localeText("enUS", "GUIDE_PROTOFORM_1570_RARE"),
    lattice = atlas.localizedField("GUIDE_PROTOFORM_1570_LATTICE"),
    englishLattice = atlas.localeText("enUS", "GUIDE_PROTOFORM_1570_LATTICE"),
})

-- ATT: q(65394), q(64867), n(182257). https://www.wowhead.com/quest=64867/supplies-from-the-enlightened
-- https://www.wowhead.com/item=187780/enlightened-broker-supplies
-- https://www.wowhead.com/item=189174/lens-of-focused-intention
register(1571, 363706, {
    schematicItem = "{item:189471}",
    schematicQuest = 65394,
    points = {
        pt(.348, .641, npcNames[182257][1], npcNames[182257][2], 182257),
        pt(.518, .758, npcNames[178803][1], npcNames[178803][2], 178803),
    },
    schematic = atlas.localizedField("GUIDE_PROTOFORM_1571_SCHEMATIC"),
    englishSchematic = atlas.localeText("enUS", "GUIDE_PROTOFORM_1571_SCHEMATIC"),
    rare = atlas.localizedField("GUIDE_PROTOFORM_1571_RARE"),
    englishRare = atlas.localeText("enUS", "GUIDE_PROTOFORM_1571_RARE"),
    lattice = atlas.localizedField("GUIDE_PROTOFORM_1571_LATTICE"),
    englishLattice = atlas.localeText("enUS", "GUIDE_PROTOFORM_1571_LATTICE"),
})

-- ATT: q(65680), crs(179939), o(375974). https://www.wowhead.com/item=190585/schematic-heartbond-lupine
-- https://www.wowhead.com/npc=179939/maw-frenzied-lupine
-- https://www.wowhead.com/object=375974/crystallized-echo-of-the-first-song
register(1580, 367673, {
    schematicItem = "{item:190585}",
    schematicQuest = 65680,
    points = {
        pt(.518, .627, atlas.localizedField("GUIDE_SHARED_CAVE_ENTRANCE"), atlas.localeText("enUS", "GUIDE_SHARED_CAVE_ENTRANCE")),
        pt(.528, .636, npcNames[179939][1], npcNames[179939][2], 179939),
        pt(.774, .454, atlas.localizedField("GUIDE_PROTOFORM_ECHO_WATERFALL"), atlas.localeText("enUS", "GUIDE_PROTOFORM_ECHO_WATERFALL")),
        pt(.775, .590, atlas.localizedField("GUIDE_PROTOFORM_ECHO_CAVE"), atlas.localeText("enUS", "GUIDE_PROTOFORM_ECHO_CAVE")),
        pt(.776, .604, atlas.localizedField("GUIDE_PROTOFORM_ECHO_SOUTHERN_WATERFALL"), atlas.localeText("enUS", "GUIDE_PROTOFORM_ECHO_SOUTHERN_WATERFALL")),
    },
    schematic = atlas.localizedField("GUIDE_PROTOFORM_1580_SCHEMATIC"),
    englishSchematic = atlas.localeText("enUS", "GUIDE_PROTOFORM_1580_SCHEMATIC"),
    rare = atlas.localizedField("GUIDE_PROTOFORM_1580_RARE"),
    englishRare = atlas.localeText("enUS", "GUIDE_PROTOFORM_1580_RARE"),
    lattice = atlas.localizedField("GUIDE_PROTOFORM_1580_LATTICE"),
    englishLattice = atlas.localeText("enUS", "GUIDE_PROTOFORM_1580_LATTICE"),
})
