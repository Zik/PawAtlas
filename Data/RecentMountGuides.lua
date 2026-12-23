local _, atlas = ...
local npcNames = atlas.referenceNames.npc

-- https://www.wowhead.com/achievement=40539/the-derby-dash
-- https://www.wowhead.com/guide/the-war-within/professions/fishing-overview
-- https://www.wowhead.com/guide/the-war-within/professions/the-hallowfall-fishing-derby
-- Criteria use the fishing credit quests, not the weekly trophy quest or item ownership.
do
    local points = {
        { map = 2215, x = .442, y = .616, npc = 226846 },
        { map = 2215, x = .498, y = .705, approximate = true, boss = atlas.localizedField("GUIDE_RECENT_RIVER_SOUTH_MERELDAR"), englishBoss = atlas.localeText("enUS", "GUIDE_RECENT_RIVER_SOUTH_MERELDAR") },
        { map = 2215, x = .431, y = .441, approximate = true, boss = atlas.localizedField("GUIDE_RECENT_WATERS_NORTH_MERELDAR"), englishBoss = atlas.localeText("enUS", "GUIDE_RECENT_WATERS_NORTH_MERELDAR") },
        { map = 2248, x = .506, y = .706, approximate = true, boss = atlas.localizedField("GUIDE_RECENT_RIVER_SOUTHERN_ISLE_DORN"), englishBoss = atlas.localeText("enUS", "GUIDE_RECENT_RIVER_SOUTHERN_ISLE_DORN") },
        { map = 2248, x = .748, y = .494, approximate = true, boss = atlas.localizedField("GUIDE_RECENT_EASTERN_SHORE_ISLE_DORN"), englishBoss = atlas.localeText("enUS", "GUIDE_RECENT_EASTERN_SHORE_ISLE_DORN") },
        { map = 2255, x = .554, y = .687, approximate = true, boss = atlas.localizedField("GUIDE_RECENT_RIVER_CONFLUENCE"), englishBoss = atlas.localeText("enUS", "GUIDE_RECENT_RIVER_CONFLUENCE") },
    }
    local sections = {
        { key = "Getting started", title = atlas.localizedField("GUIDE_TITLE_GETTING_STARTED"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_GETTING_STARTED"),
            text = atlas.localizedField("GUIDE_RECENT_GETTING_STARTED_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_RECENT_GETTING_STARTED_TEXT") },
        { key = "Fishing route", title = atlas.localizedField("GUIDE_TITLE_FISHING_ROUTE"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_FISHING_ROUTE"),
            text = atlas.localizedField("GUIDE_RECENT_FISHING_ROUTE_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_RECENT_FISHING_ROUTE_TEXT") },
    }
    local function fish(asset, item, key, titleKey, location, spot, englishSpot)
        local map = points[location].map
        sections[#sections + 1] = {
            key = key, title = atlas.localizedField(titleKey), englishTitle = atlas.localeText("enUS", titleKey), completionCriterion = { achievement = 40539, asset = asset },
            searchText = atlas.fieldAlias(spot, englishSpot),
            text = ("{zone:%d} {point:%d} · {item:%d}\n%s"):format(map, location, item, spot),
            englishText = ("{zone:%d} {point:%d} · {item:%d}\n%s"):format(map, location, item, englishSpot),
        }
    end
    fish(82918, 220135, "Bloody Perch", "GUIDE_RECENT_BLOODY_PERCH", 2,
        atlas.localizedField("GUIDE_RECENT_BLOODY_PERCH_TEXT"),
        atlas.localeText("enUS", "GUIDE_RECENT_BLOODY_PERCH_TEXT"))
    fish(82928, 220145, "Arathor Hammerfish", "GUIDE_RECENT_ARATHOR_HAMMERFISH", 2,
        atlas.localizedField("GUIDE_RECENT_ARATHOR_HAMMERFISH_TEXT"),
        atlas.localeText("enUS", "GUIDE_RECENT_ARATHOR_HAMMERFISH_TEXT"))
    fish(82932, 220149, "Sanguine Dogfish", "GUIDE_RECENT_SANGUINE_DOGFISH", 2,
        atlas.localizedField("GUIDE_RECENT_SANGUINE_DOGFISH_TEXT"),
        atlas.localeText("enUS", "GUIDE_RECENT_SANGUINE_DOGFISH_TEXT"))
    fish(82927, 220144, "Roaring Anglerseeker", "GUIDE_RECENT_ROARING_ANGLERSEEKER", 2,
        atlas.localizedField("GUIDE_RECENT_ROARING_ANGLERSEEKER_TEXT"),
        atlas.localeText("enUS", "GUIDE_RECENT_ROARING_ANGLERSEEKER_TEXT"))
    fish(82933, 220150, "Spiked Sea Raven", "GUIDE_RECENT_SPIKED_SEA_RAVEN", 2,
        atlas.localizedField("GUIDE_RECENT_SPIKED_SEA_RAVEN_TEXT"),
        atlas.localeText("enUS", "GUIDE_RECENT_SPIKED_SEA_RAVEN_TEXT"))
    fish(82935, 220152, "Cursed Ghoulfish", "GUIDE_RECENT_CURSED_GHOULFISH", 3,
        atlas.localizedField("GUIDE_RECENT_CURSED_GHOULFISH_TEXT"),
        atlas.localeText("enUS", "GUIDE_RECENT_CURSED_GHOULFISH_TEXT"))
    fish(82929, 220146, "Regal Dottyback", "GUIDE_RECENT_REGAL_DOTTYBACK", 3,
        atlas.localizedField("GUIDE_RECENT_REGAL_DOTTYBACK_TEXT"),
        atlas.localeText("enUS", "GUIDE_RECENT_REGAL_DOTTYBACK_TEXT"))
    fish(82934, 220151, "Queen's Lurefish", "GUIDE_RECENT_QUEENS_LUREFISH", 3,
        atlas.localizedField("GUIDE_RECENT_QUEENS_LUREFISH_TEXT"),
        atlas.localeText("enUS", "GUIDE_RECENT_QUEENS_LUREFISH_TEXT"))
    fish(82947, 220134, "Dilly-Dally Dace", "GUIDE_RECENT_DILLY_DALLY_DACE", 4,
        atlas.localizedField("GUIDE_RECENT_DILLY_DALLY_DACE_TEXT"),
        atlas.localeText("enUS", "GUIDE_RECENT_DILLY_DALLY_DACE_TEXT"))
    fish(82921, 220138, "Nibbling Minnow", "GUIDE_RECENT_NIBBLING_MINNOW", 4,
        atlas.localizedField("GUIDE_RECENT_NIBBLING_MINNOW_TEXT"),
        atlas.localeText("enUS", "GUIDE_RECENT_NIBBLING_MINNOW_TEXT"))
    fish(82926, 220143, "Dornish Pike", "GUIDE_RECENT_DORNISH_PIKE", 4,
        atlas.localizedField("GUIDE_RECENT_DORNISH_PIKE_TEXT"),
        atlas.localeText("enUS", "GUIDE_RECENT_DORNISH_PIKE_TEXT"))
    fish(82925, 220142, "Quiet River Bass", "GUIDE_RECENT_QUIET_RIVER_BASS", 4,
        atlas.localizedField("GUIDE_RECENT_QUIET_RIVER_BASS_TEXT"),
        atlas.localeText("enUS", "GUIDE_RECENT_QUIET_RIVER_BASS_TEXT"))
    local glimmer = atlas.localizedField("GUIDE_RECENT_TEXT_LOOK_OBJECT_451669_ISLAND_ZONE_2214")
    local englishGlimmer = atlas.localeText("enUS", "GUIDE_RECENT_TEXT_LOOK_OBJECT_451669_ISLAND_ZONE_2214")
    fish(82919, 220136, "Crystalline Sturgeon", "GUIDE_RECENT_CRYSTALLINE_STURGEON", 4, glimmer, englishGlimmer)
    fish(82920, 220137, "Bismuth Bitterling", "GUIDE_RECENT_BISMUTH_BITTERLING", 4, glimmer, englishGlimmer)
    fish(82924, 220141, "Specular Rainbowfish", "GUIDE_RECENT_SPECULAR_RAINBOWFISH", 4, glimmer, englishGlimmer)
    fish(82923, 222533, "Goldengill Trout", "GUIDE_RECENT_GOLDENGILL_TROUT", 4,
        atlas.localizedField("GUIDE_RECENT_GOLDENGILL_TROUT_TEXT"),
        atlas.localeText("enUS", "GUIDE_RECENT_GOLDENGILL_TROUT_TEXT"))
    fish(82922, 220139, "Whispering Stargazer", "GUIDE_RECENT_WHISPERING_STARGAZER", 5,
        atlas.localizedField("GUIDE_RECENT_WHISPERING_STARGAZER_TEXT"),
        atlas.localeText("enUS", "GUIDE_RECENT_WHISPERING_STARGAZER_TEXT"))
    fish(82931, 220148, "Pale Huskfish", "GUIDE_RECENT_PALE_HUSKFISH", 6,
        atlas.localizedField("GUIDE_RECENT_PALE_HUSKFISH_TEXT"),
        atlas.localeText("enUS", "GUIDE_RECENT_PALE_HUSKFISH_TEXT"))
    fish(82930, 220147, "Kaheti Slum Shark", "GUIDE_RECENT_KAHETI_SLUM_SHARK", 6,
        atlas.localizedField("GUIDE_RECENT_KAHETI_SLUM_SHARK_TEXT"),
        atlas.localeText("enUS", "GUIDE_RECENT_KAHETI_SLUM_SHARK_TEXT"))
    fish(82936, 220153, "Awoken Coelacanth", "GUIDE_RECENT_AWOKEN_COELACANTH", 6,
        atlas.localizedField("GUIDE_RECENT_AWOKEN_COELACANTH_TEXT"),
        atlas.localeText("enUS", "GUIDE_RECENT_AWOKEN_COELACANTH_TEXT"))
    sections[#sections + 1] = { key = "Reward", title = atlas.localizedField("GUIDE_TITLE_REWARD"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_REWARD"), completionMount = 2188,
        text = atlas.localizedField("GUIDE_RECENT_REWARD_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_RECENT_REWARD_TEXT") }
    atlas.mountGuides[2188] = { spell = 448850, points = points, sections = sections }
end

-- https://worldofwarcraft.blizzard.com/en-us/news/24226324
-- https://www.wowhead.com/guide/the-war-within/ecological-succession-unlocking-rewards
-- https://www.wowhead.com/ru/achievement=41808
-- https://www.wowhead.com/achievement=41811/ecological-stability
-- https://www.wowhead.com/quest=88976/the-hope-of-karesh
-- https://www.wowhead.com/quest=85460/ecological-succession
-- https://warcraft.wiki.gg/wiki/Wriggling_Pinnacle_Cache
do
    local points = {
        { map = 2472, x = .394, y = .242, npc = 238212, boss = npcNames[238212][1], englishBoss = npcNames[238212][2],
            npcName = npcNames[238212][1], englishNpcName = npcNames[238212][2] },
        { map = 2371, x = .759, y = .342, npc = 231820, boss = npcNames[231820][1], englishBoss = npcNames[231820][2],
            npcName = npcNames[231820][1], englishNpcName = npcNames[231820][2], place = atlas.localizedField("GUIDE_PLACE_KARESH_OASIS"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_KARESH_OASIS") },
        { map = 2371, x = .7298, y = .3672, boss = atlas.localizedField("GUIDE_RECENT_NEW_HIVE_SITE"), englishBoss = atlas.localeText("enUS", "GUIDE_RECENT_NEW_HIVE_SITE"),
            place = atlas.localizedField("GUIDE_PLACE_KARESH_OASIS"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_KARESH_OASIS") },
        { map = 2371, x = .759, y = .341, boss = atlas.localizedField("GUIDE_RECENT_OASIS_CONSOLE"), englishBoss = atlas.localeText("enUS", "GUIDE_RECENT_OASIS_CONSOLE"),
            place = atlas.localizedField("GUIDE_PLACE_KARESH_OASIS"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_KARESH_OASIS") },
    }

    local unlockOasis = { key = "Unlock the Oasis", title = atlas.localizedField("GUIDE_TITLE_UNLOCK_OASIS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_UNLOCK_OASIS"),
        liveProgress = true, completionFlag = { id = 87340 },
        text = atlas.localizedField("GUIDE_RECENT_UNLOCK_OASIS_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_RECENT_UNLOCK_OASIS_TEXT") }

    local introduceBees = { key = "Bring bees to the Oasis", title = atlas.localizedField("GUIDE_TITLE_BRING_BEES_OASIS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_BRING_BEES_OASIS"),
        liveProgress = true, completionFlag = { id = 85262 },
        text = atlas.localizedField("GUIDE_RECENT_BRING_BEES_OASIS_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_RECENT_BRING_BEES_OASIS_TEXT") }

    atlas.mountGuides[2505] = { spell = 1221132, points = points,
        sections = {
            unlockOasis,
            introduceBees,
            { key = "Introduce the remaining species", title = atlas.localizedField("GUIDE_TITLE_INTRODUCE_REMAINING_SPECIES"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_INTRODUCE_REMAINING_SPECIES"),
                completionAchievement = 41808,
                text = atlas.localizedField("GUIDE_2505_INTRODUCE_REMAINING_SPECIES_TEXT"),
                englishText = atlas.localeText("enUS", "GUIDE_2505_INTRODUCE_REMAINING_SPECIES_TEXT") },
            { key = "Stabilize the ecosystem", title = atlas.localizedField("GUIDE_TITLE_STABILIZE_ECOSYSTEM"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_STABILIZE_ECOSYSTEM"),
                completionAchievement = 41811,
                text = atlas.localizedField("GUIDE_2505_STABILIZE_ECOSYSTEM_TEXT"),
                englishText = atlas.localeText("enUS", "GUIDE_2505_STABILIZE_ECOSYSTEM_TEXT") },
            { key = "Claim the k'arroc", title = atlas.localizedField("GUIDE_TITLE_CLAIM_KARROC"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_CLAIM_KARROC"), completionFlag = { id = 88976, point = 2 },
                text = atlas.localizedField("GUIDE_2505_CLAIM_KARROC_TEXT"),
                englishText = atlas.localeText("enUS", "GUIDE_2505_CLAIM_KARROC_TEXT") },
        },
    }

    atlas.mountGuides[2561] = { spell = 1233561, points = points,
        sections = {
            unlockOasis,
            introduceBees,
            { key = "Fill the weekly progress bar", title = atlas.localizedField("GUIDE_TITLE_FILL_WEEKLY_PROGRESS_BAR"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_FILL_WEEKLY_PROGRESS_BAR"),
                liveProgress = true, completionFlag = { id = 85460, weeklyFlag = 85460 },
                text = atlas.localizedField("GUIDE_2561_FILL_WEEKLY_PROGRESS_BAR_TEXT"),
                englishText = atlas.localeText("enUS", "GUIDE_2561_FILL_WEEKLY_PROGRESS_BAR_TEXT") },
            { key = "Get the slateback from the cache", title = atlas.localizedField("GUIDE_TITLE_GET_SLATEBACK_CACHE"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_GET_SLATEBACK_CACHE"),
                completionMount = 2561,
                text = atlas.localizedField("GUIDE_2561_GET_SLATEBACK_CACHE_TEXT"),
                englishText = atlas.localeText("enUS", "GUIDE_2561_GET_SLATEBACK_CACHE_TEXT") },
        },
    }
end

-- https://www.method.gg/guides/mounts/translocated-gorger-mount-guide
-- https://www.wowhead.com/guide/the-war-within/karesh-zone-unlocking-flying-treasures
-- https://www.wowhead.com/quest=84957/return-to-the-veiled-market
-- https://warcraft.wiki.gg/wiki/Devoured_Energy-Pod
-- https://github.com/kemayo/wow-handynotes-warwithin/blob/a71c395a639864298b9d921f96cef1e6e36196fb/zones/Karesh.lua
local gorgerCollection = { completionMount = 2602 }
local function gorgerAssembled()
    return atlas.hasBagItem(246159) or atlas.progressGuideSectionCompleted(gorgerCollection)
end

atlas.mountGuides[2602] = { spell = 1241070,
    points = {
        { map = 2371, x = .7179, y = .2823, npc = 231229, boss = npcNames[231229][1], englishBoss = npcNames[231229][2],
            npcName = npcNames[231229][1], englishNpcName = npcNames[231229][2], place = atlas.localizedField("GUIDE_PLACE_KARESH_OASIS"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_KARESH_OASIS") },
        { map = 2371, x = .5055, y = .5406, npc = 234970, boss = npcNames[234970][1], englishBoss = npcNames[234970][2],
            npcName = npcNames[234970][1], englishNpcName = npcNames[234970][2], place = atlas.localizedField("GUIDE_PLACE_KARESH_ECO_DOME_PRIMUS"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_KARESH_ECO_DOME_PRIMUS") },
        { map = 2371, x = .4938, y = .6418, npc = 235087, boss = npcNames[235087][1], englishBoss = npcNames[235087][2],
            npcName = npcNames[235087][1], englishNpcName = npcNames[235087][2], place = atlas.localizedField("GUIDE_PLACE_KARESH_ATRIUM"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_KARESH_ATRIUM") },
        { map = 2472, x = .2755, y = .7044, npc = 235104, boss = npcNames[235104][1], englishBoss = npcNames[235104][2],
            npcName = npcNames[235104][1], englishNpcName = npcNames[235104][2] },
    },
    sections = {
        { key = "Unlock K'aresh", title = atlas.localizedField("GUIDE_TITLE_UNLOCK_KARESH"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_UNLOCK_KARESH"),
            account = true, completionFlag = { id = 84957 },
            text = atlas.localizedField("GUIDE_2602_UNLOCK_KARESH_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2602_UNLOCK_KARESH_TEXT") },
        { key = "Defend the Oasis", title = atlas.localizedField("GUIDE_TITLE_DEFEND_OASIS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_DEFEND_OASIS"),
            account = true, liveProgress = true, completionFlag = { id = 84993, weeklyFlag = 84993 },
            text = atlas.localizedField("GUIDE_2602_DEFEND_OASIS_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2602_DEFEND_OASIS_TEXT") },
        { key = "Defend Eco-Dome Primus", title = atlas.localizedField("GUIDE_TITLE_DEFEND_ECO_DOME_PRIMUS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_DEFEND_ECO_DOME_PRIMUS"),
            account = true, liveProgress = true, completionFlag = { id = 86447, weeklyFlag = 86447 },
            text = atlas.localizedField("GUIDE_2602_DEFEND_ECO_DOME_PRIMUS_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2602_DEFEND_ECO_DOME_PRIMUS_TEXT") },
        { key = "Defend the Atrium", title = atlas.localizedField("GUIDE_TITLE_DEFEND_ATRIUM"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_DEFEND_ATRIUM"),
            account = true, liveProgress = true, completionFlag = { id = 86464, weeklyFlag = 86464 },
            text = atlas.localizedField("GUIDE_2602_DEFEND_ATRIUM_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2602_DEFEND_ATRIUM_TEXT") },
        { key = "Defend Tazavesh", title = atlas.localizedField("GUIDE_TITLE_DEFEND_TAZAVESH"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_DEFEND_TAZAVESH"),
            account = true, liveProgress = true, completionFlag = { id = 86465, weeklyFlag = 86465 },
            text = atlas.localizedField("GUIDE_2602_DEFEND_TAZAVESH_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2602_DEFEND_TAZAVESH_TEXT") },
        { key = "Collect 20 pods", title = atlas.localizedField("GUIDE_TITLE_COLLECT_20_PODS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_COLLECT_20_PODS"), liveProgress = true,
            countComplete = function() return atlas.hasBagItem(246240, 20) or gorgerAssembled() end,
            text = atlas.localizedField("GUIDE_2602_COLLECT_20_PODS_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2602_COLLECT_20_PODS_TEXT") },
        { key = "Combine the pods", title = atlas.localizedField("GUIDE_TITLE_COMBINE_PODS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_COMBINE_PODS"), liveProgress = true, countComplete = gorgerAssembled,
            text = atlas.localizedField("GUIDE_2602_COMBINE_PODS_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2602_COMBINE_PODS_TEXT") },
    },
}

-- https://www.wowhead.com/guide/the-war-within/phase-diving-unlock-rewards
-- https://www.wowhead.com/guide/the-war-within/reshii-wraps-artifact-cloak-unlock-upgrade
-- https://warcraft.wiki.gg/wiki/The_Untethered_Horror
-- https://wowvendor.com/media/wow/phase-diving-guide/
do
    local hashim = { map = 2371, x = .503, y = .363, npc = 241588, boss = npcNames[241588][1], englishBoss = npcNames[241588][2],
        npcName = npcNames[241588][1], englishNpcName = npcNames[241588][2] }
    local shadanis = { map = 2371, x = .749, y = .311, npc = 241601, boss = npcNames[241601][1], englishBoss = npcNames[241601][2],
        npcName = npcNames[241601][1], englishNpcName = npcNames[241601][2], place = atlas.localizedField("GUIDE_PLACE_KARESH_OASIS"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_KARESH_OASIS") }
    local phaseUnlock = {
        key = "Unlock Phase Diving", title = atlas.localizedField("GUIDE_TITLE_UNLOCK_PHASE_DIVING"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_UNLOCK_PHASE_DIVING"),
        liveProgress = true, completionStep = { 89345, 90938 },
        text = atlas.localizedField("GUIDE_RECENT_UNLOCK_PHASE_DIVING_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_RECENT_UNLOCK_PHASE_DIVING_TEXT"),
    }

    -- https://news.blizzard.com/en-gb/article/24227050/get-your-reshii-wraps-go-phase-diving-and-more
    -- https://www.wowhead.com/news/untethered-coin-mounts-twelve-days-of-mounts-day-10-379750
    -- https://www.wowhead.com/quest=91093/more-than-just-a-phase
    -- https://www.wowhead.com/item=242717/lavender-karroc
    -- https://www.wowhead.com/item=242730/acidic-void-creeper
    local vendorPoints = {
        shadanis, hashim,
        { map = 2371, x = .5038, y = .3627, npc = 241624, boss = npcNames[241601][1], englishBoss = npcNames[241601][2],
            npcName = npcNames[241601][1], englishNpcName = npcNames[241601][2] },
        { map = 2371, x = .504, y = .364, boss = atlas.localizedField("GUIDE_RECENT_OVERLOOK_ZOSHUUL_PHASE_CONDUIT"), englishBoss = atlas.localeText("enUS", "GUIDE_RECENT_OVERLOOK_ZOSHUUL_PHASE_CONDUIT") },
        { map = 2472, x = .487, y = .577, npc = 238255, boss = npcNames[238255][1], englishBoss = npcNames[238255][2],
            npcName = npcNames[238255][1], englishNpcName = npcNames[238255][2] },
    }

    local function phaseVendorGuide(mount, spell, item, cost)
        return { spell = spell, points = vendorPoints,
            sections = {
                phaseUnlock,
                { key = "Save up coins", title = atlas.localizedField("GUIDE_TITLE_SAVE_COINS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_SAVE_COINS"), point = 4,
                    liveProgress = true, completionCurrency = { id = 3303, amount = cost },
                    text = atlas.localizedField("GUIDE_RECENT_SAVE_COINS_TEXT"):format(cost),
                    englishText = atlas.localeText("enUS", "GUIDE_RECENT_SAVE_COINS_TEXT"):format(cost) },
                { key = "Buy the mount", title = atlas.localizedField("GUIDE_TITLE_BUY_MOUNT"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_BUY_MOUNT"), point = 3, completionMount = mount,
                    text = atlas.localizedField("GUIDE_RECENT_BUY_MOUNT_TEXT"):format(item, cost),
                    englishText = atlas.localeText("enUS", "GUIDE_RECENT_BUY_MOUNT_TEXT"):format(item, cost) },
            },
        }
    end

    atlas.mountGuides[2552] = phaseVendorGuide(2552, 1233518, 242717, 10)
    atlas.mountGuides[2557] = phaseVendorGuide(2557, 1233547, 242730, 7)

    -- https://github.com/zarillion/handynotes-plugins/blob/master/plugins/11_TheWarWithin/zones/karesh.lua
    -- https://www.wowhead.com/npc=232195/urmag
    -- https://www.method.gg/guides/mounts/pearlescent-krolusk-mount-guide
    atlas.mountGuides[2601] = { spell = 1240632,
        points = {
            shadanis, hashim,
            { map = 2371, x = .654, y = .479, boss = atlas.localizedField("GUIDE_RECENT_LUNNALL_RIVER_PHASE_CONDUIT"), englishBoss = atlas.localeText("enUS", "GUIDE_RECENT_LUNNALL_RIVER_PHASE_CONDUIT") },
            { map = 2371, x = .7014, y = .4983, npc = 232195, boss = npcNames[232195][1], englishBoss = npcNames[232195][2],
                npcName = npcNames[232195][1], englishNpcName = npcNames[232195][2] },
        },
        sections = {
            phaseUnlock,
            { key = "Approach Urmag from the west", title = atlas.localizedField("GUIDE_TITLE_APPROACH_URMAG_WEST"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_APPROACH_URMAG_WEST"), point = 3,
                text = atlas.localizedField("GUIDE_2601_APPROACH_URMAG_WEST_TEXT"),
                englishText = atlas.localeText("enUS", "GUIDE_2601_APPROACH_URMAG_WEST_TEXT") },
            { key = "Make your daily attempt", title = atlas.localizedField("GUIDE_TITLE_MAKE_DAILY_ATTEMPT"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_MAKE_DAILY_ATTEMPT"),
                point = 4, liveProgress = true, countComplete = function() return atlas.questProgressStepCompleted(90593) end,
                text = atlas.localizedField("GUIDE_2601_MAKE_DAILY_ATTEMPT_TEXT"),
                englishText = atlas.localeText("enUS", "GUIDE_2601_MAKE_DAILY_ATTEMPT_TEXT") },
        },
    }

    -- https://www.wowhead.com/news/how-to-obtain-the-sthaarbs-last-lunch-mount-in-patch-11-2-378087
    -- https://www.wowhead.com/npc=234845/sthaarbs
    -- https://www.wowhead.com/spell=1242221/phase-warp
    atlas.mountGuides[2603] = { spell = 1241076,
        points = {
            shadanis, hashim,
            { map = 2371, x = .7588, y = .3306, boss = atlas.localizedField("GUIDE_RECENT_OASIS_PHASE_CONDUIT"), englishBoss = atlas.localeText("enUS", "GUIDE_RECENT_OASIS_PHASE_CONDUIT") },
            { map = 2371, x = .7581, y = .3291, boss = atlas.localizedField("GUIDE_RECENT_PORTAL_PLATFORMS"), englishBoss = atlas.localeText("enUS", "GUIDE_RECENT_PORTAL_PLATFORMS") },
            { map = 2371, x = .7404, y = .3254, npc = 234845, boss = npcNames[234845][1], englishBoss = npcNames[234845][2],
                npcName = npcNames[234845][1], englishNpcName = npcNames[234845][2] },
        },
        sections = {
            phaseUnlock,
            { key = "Reach the platforms", title = atlas.localizedField("GUIDE_TITLE_REACH_PLATFORMS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_REACH_PLATFORMS"), point = 4,
                text = atlas.localizedField("GUIDE_2603_REACH_PLATFORMS_TEXT"),
                englishText = atlas.localeText("enUS", "GUIDE_2603_REACH_PLATFORMS_TEXT") },
            { key = "Make your weekly attempt", title = atlas.localizedField("GUIDE_TITLE_MAKE_WEEKLY_ATTEMPT"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_MAKE_WEEKLY_ATTEMPT"),
                point = 5, liveProgress = true, completionFlag = { id = 91293, weeklyFlag = 91293 },
                text = atlas.localizedField("GUIDE_2603_MAKE_WEEKLY_ATTEMPT_TEXT"),
                englishText = atlas.localeText("enUS", "GUIDE_2603_MAKE_WEEKLY_ATTEMPT_TEXT") },
        },
    }

    -- https://www.wowhead.com/achievement=61017/phase-lost-and-found
    -- https://www.wowhead.com/item=250295/phase-lost-claw
    -- https://warcraft.wiki.gg/wiki/Phase_Diving
    -- https://github.com/zarillion/handynotes-plugins/blob/master/plugins/11_TheWarWithin/zones/karesh.lua
    atlas.mountGuides[2655] = { spell = 1250578,
        points = {
            shadanis, hashim,
            { map = 2371, x = .5040, y = .3640, boss = atlas.localizedField("GUIDE_RECENT_PHASE_CONDUIT_NEAR_HASHIM"), englishBoss = atlas.localeText("enUS", "GUIDE_RECENT_PHASE_CONDUIT_NEAR_HASHIM") },
            { map = 2371, x = .5380, y = .6360, boss = atlas.localizedField("GUIDE_RECENT_WESTERN_PHASE_CONDUIT"), englishBoss = atlas.localeText("enUS", "GUIDE_RECENT_WESTERN_PHASE_CONDUIT") },
            { map = 2371, x = .5432, y = .6317, boss = atlas.localizedField("GUIDE_RECENT_PHASE_ORB"), englishBoss = atlas.localeText("enUS", "GUIDE_RECENT_PHASE_ORB") },
            { map = 2371, x = .5491, y = .6381, boss = atlas.localizedField("GUIDE_RECENT_PHASE_ORB"), englishBoss = atlas.localeText("enUS", "GUIDE_RECENT_PHASE_ORB") },
            { map = 2371, x = .5217, y = .6488, boss = atlas.localizedField("GUIDE_RECENT_PHASE_ORB"), englishBoss = atlas.localeText("enUS", "GUIDE_RECENT_PHASE_ORB") },
            { map = 2371, x = .5117, y = .6774, boss = atlas.localizedField("GUIDE_RECENT_PHASE_ORB"), englishBoss = atlas.localeText("enUS", "GUIDE_RECENT_PHASE_ORB") },
            { map = 2371, x = .5102, y = .6912, boss = atlas.localizedField("GUIDE_RECENT_PHASE_ORB"), englishBoss = atlas.localeText("enUS", "GUIDE_RECENT_PHASE_ORB") },
        },
        sections = {
            phaseUnlock,
            { key = "Unlock Phase Orbs", title = atlas.localizedField("GUIDE_TITLE_UNLOCK_PHASE_ORBS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_UNLOCK_PHASE_ORBS"), liveProgress = true,
                countComplete = function()
                    if not (C_Traits and C_Traits.GetConfigIDByTreeID and C_Traits.GetNodeInfo) then return end
                    local ok, config = pcall(C_Traits.GetConfigIDByTreeID, 1115)
                    if not ok or (issecretvalue and issecretvalue(config)) or not config then return end
                    local loaded, node = pcall(C_Traits.GetNodeInfo, config, 105872)
                    if not loaded or (issecretvalue and issecretvalue(node)) or not node then return end
                    local rank = node.ranksPurchased
                    if not (issecretvalue and issecretvalue(rank)) and type(rank) == "number" then return rank > 0 end
                end,
                text = atlas.localizedField("GUIDE_2655_UNLOCK_PHASE_ORBS_TEXT"),
                englishText = atlas.localeText("enUS", "GUIDE_2655_UNLOCK_PHASE_ORBS_TEXT") },
            { key = "Collect the missing appearances", title = atlas.localizedField("GUIDE_TITLE_COLLECT_MISSING_APPEARANCES"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_COLLECT_MISSING_APPEARANCES"), completionAchievement = 61017,
                text = atlas.localizedField("GUIDE_2655_COLLECT_MISSING_APPEARANCES_TEXT"),
                englishText = atlas.localeText("enUS", "GUIDE_2655_COLLECT_MISSING_APPEARANCES_TEXT") },
        },
    }
end

-- https://www.wowhead.com/achievement=41980/vigilante
-- https://www.wowhead.com/quest=87344/a-key-threat
-- https://warcraft.wiki.gg/wiki/A_Key_Threat
-- https://www.method.gg/guides/mounts/terror-of-the-night-mount-guide
-- https://www.wowhead.com/guide/the-war-within/karesh-rares-and-treasures
-- https://github.com/zarillion/handynotes-plugins/blob/master/plugins/11_TheWarWithin/zones/karesh.lua
atlas.mountGuides[2511] = { spell = 1223191,
    points = {
        { map = 2472, x = .4870, y = .5770, npc = 238255, npcName = npcNames[238255][1], englishNpcName = npcNames[238255][2], boss = atlas.localizedField("GUIDE_NPC_238255_WARRANT_BOARD"), englishBoss = atlas.localeText("enUS", "GUIDE_NPC_238255_WARRANT_BOARD"), place = atlas.localizedField("GUIDE_PLACE_TAZAVESH_VEILED_MARKET"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_TAZAVESH_VEILED_MARKET") },
        { map = 2472, x = .3505, y = .3647, npc = 241956, place = atlas.localizedField("GUIDE_PLACE_TAZAVESH_VEILED_MARKET"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_TAZAVESH_VEILED_MARKET") },
        { map = 2472, x = .7113, y = .5712, npc = 238540, place = atlas.localizedField("GUIDE_PLACE_TAZAVESH_VEILED_MARKET"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_TAZAVESH_VEILED_MARKET") },
        { map = 2371, x = .4915, y = .2824, npc = 238144 },
        { map = 2472, x = .3115, y = .5818, npc = 238384, place = atlas.localizedField("GUIDE_PLACE_TAZAVESH_VEILED_MARKET"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_TAZAVESH_VEILED_MARKET") },
        { map = 2371, x = .4250, y = .5755, npc = 241920 },
        { map = 2371, x = .4844, y = .1696, npc = 238536 },
    },
    sections = {
        { key = "Unlock Warrants and complete your first", title = atlas.localizedField("GUIDE_TITLE_UNLOCK_WARRANTS_COMPLETE_FIRST"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_UNLOCK_WARRANTS_COMPLETE_FIRST"), completionFlag = { id = 87344 },
            text = atlas.localizedField("GUIDE_2511_UNLOCK_WARRANTS_COMPLETE_FIRST_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2511_UNLOCK_WARRANTS_COMPLETE_FIRST_TEXT") },
        { key = "Arcana-Monger So'zer", title = atlas.localizedField("GUIDE_TITLE_ARCANA_MONGER_SOZER"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_ARCANA_MONGER_SOZER"), completionCriterion = { achievement = 41980, id = 104424 },
            text = atlas.localizedField("GUIDE_2511_ARCANA_MONGER_SOZER_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2511_ARCANA_MONGER_SOZER_TEXT") },
        { key = "Grubber", title = atlas.localizedField("GUIDE_TITLE_GRUBBER"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_GRUBBER"), completionCriterion = { achievement = 41980, id = 104425 },
            text = atlas.localizedField("GUIDE_2511_GRUBBER_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2511_GRUBBER_TEXT") },
        { key = "Shatterpulse", title = atlas.localizedField("GUIDE_TITLE_SHATTERPULSE"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_SHATTERPULSE"), completionCriterion = { achievement = 41980, id = 104427 },
            text = atlas.localizedField("GUIDE_2511_SHATTERPULSE_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2511_SHATTERPULSE_TEXT") },
        { key = "Xy'vox the Twisted", title = atlas.localizedField("GUIDE_TITLE_XYVOX_TWISTED"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_XYVOX_TWISTED"), completionCriterion = { achievement = 41980, id = 104429 },
            text = atlas.localizedField("GUIDE_2511_XYVOX_TWISTED_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2511_XYVOX_TWISTED_TEXT") },
        { key = "Purple Peat", title = atlas.localizedField("GUIDE_TITLE_PURPLE_PEAT"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_PURPLE_PEAT"), completionCriterion = { achievement = 41980, id = 104426 },
            text = atlas.localizedField("GUIDE_2511_PURPLE_PEAT_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2511_PURPLE_PEAT_TEXT") },
        { key = "Hollowbane", title = atlas.localizedField("GUIDE_TITLE_HOLLOWBANE"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_HOLLOWBANE"), completionCriterion = { achievement = 41980, id = 104428 },
            text = atlas.localizedField("GUIDE_2511_HOLLOWBANE_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2511_HOLLOWBANE_TEXT") },
        { key = "Claim the reward", title = atlas.localizedField("GUIDE_TITLE_CLAIM_REWARD"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_CLAIM_REWARD"), completionMount = 2511,
            text = atlas.localizedField("GUIDE_2511_CLAIM_REWARD_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2511_CLAIM_REWARD_TEXT") },
    },
}

-- https://warcraft-secrets.com/guides/nazjatar-blood-serpent
-- https://www.wowhead.com/item=161479/nazjatar-blood-serpent
atlas.mountGuides[1057] = { spell = 275623,
    points = {
        { map = 942, x = .736, y = .233, boss = atlas.localizedField("GUIDE_RECENT_CAVE_BEHIND_WATERFALL"), englishBoss = atlas.localeText("enUS", "GUIDE_RECENT_CAVE_BEHIND_WATERFALL") },
        { map = 942, x = .746, y = .218, boss = atlas.localizedField("GUIDE_RECENT_ALTAR_ABYSS"), englishBoss = atlas.localeText("enUS", "GUIDE_RECENT_ALTAR_ABYSS") },
        { map = 942, x = .466, y = .362, boss = atlas.localizedField("GUIDE_RECENT_SALTSTONE_MINE_ENTRANCE"), englishBoss = atlas.localeText("enUS", "GUIDE_RECENT_SALTSTONE_MINE_ENTRANCE") },
        { map = 942, x = .451, y = .368, npc = 140474, boss = npcNames[140474][1], englishBoss = npcNames[140474][2] },
    },
    sections = {
        { key = "Gather 20 fragments", title = atlas.localizedField("GUIDE_TITLE_GATHER_20_FRAGMENTS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_GATHER_20_FRAGMENTS"),
            text = atlas.localizedField("GUIDE_1057_GATHER_20_FRAGMENTS_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1057_GATHER_20_FRAGMENTS_TEXT") },
        { key = "Combine the fragments at the altar", title = atlas.localizedField("GUIDE_TITLE_COMBINE_FRAGMENTS_ALTAR"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_COMBINE_FRAGMENTS_ALTAR"),
            text = atlas.localizedField("GUIDE_1057_COMBINE_FRAGMENTS_ALTAR_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1057_COMBINE_FRAGMENTS_ALTAR_TEXT") },
        { key = "Summon the Adherent of the Abyss", title = atlas.localizedField("GUIDE_TITLE_SUMMON_ADHERENT_ABYSS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_SUMMON_ADHERENT_ABYSS"), completionMount = 1057,
            text = atlas.localizedField("GUIDE_1057_SUMMON_ADHERENT_ABYSS_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1057_SUMMON_ADHERENT_ABYSS_TEXT") },
    },
}

-- https://www.wowhead.com/guide/s-e-l-f-i-e-cameras-and-the-field-photographer-achievement-2963
-- https://www.wowhead.com/news/fabious-mount-solved-selfie-picture-required-292687
-- https://www.wowhead.com/guide/hidden-secrets-of-kul-tiras
atlas.mountGuides[1258] = { spell = 300150,
    points = {
        { map = 84, x = .613, y = .227, npc = 16908, faction = "Alliance", boss = npcNames[16908][1], englishBoss = npcNames[16908][2],
            npcName = npcNames[16908][1], englishNpcName = npcNames[16908][2] },
        { map = 85, x = .346, y = .708, npc = 16926, faction = "Horde", boss = npcNames[16926][1], englishBoss = npcNames[16926][2],
            npcName = npcNames[16926][1], englishNpcName = npcNames[16926][2] },
        { map = 1355, x = .256, y = .293, npc = 65090, kind = "sighting", boss = atlas.localizedField("GUIDE_NPC_65090_FABIOUS_SIGHTING_WEST"), englishBoss = atlas.localeText("enUS", "GUIDE_NPC_65090_FABIOUS_SIGHTING_WEST") },
        { map = 1355, x = .385, y = .100, npc = 65090, kind = "sighting", boss = atlas.localizedField("GUIDE_NPC_65090_FABIOUS_SIGHTING_NORTH"), englishBoss = atlas.localeText("enUS", "GUIDE_NPC_65090_FABIOUS_SIGHTING_NORTH") },
        { map = 1355, x = .780, y = .529, npc = 65090, kind = "sighting", boss = atlas.localizedField("GUIDE_NPC_65090_FABIOUS_SIGHTING_EAST"), englishBoss = atlas.localeText("enUS", "GUIDE_NPC_65090_FABIOUS_SIGHTING_EAST") },
        { map = 1355, x = .475, y = .830, npc = 65090, kind = "sighting", boss = atlas.localizedField("GUIDE_NPC_65090_FABIOUS_SIGHTING_SOUTH"), englishBoss = atlas.localeText("enUS", "GUIDE_NPC_65090_FABIOUS_SIGHTING_SOUTH") },
    },
    sections = {
        { key = "Get a S.E.L.F.I.E. Camera", title = atlas.localizedField("GUIDE_TITLE_GET_S_E_L_F_I_E"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_GET_S_E_L_F_I_E"), completionStep = { 32470, 32471 },
            text = atlas.localizedField("GUIDE_1258_GET_S_E_L_F_I_E_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1258_GET_S_E_L_F_I_E_TEXT") },
        { key = "Find Fabious in Nazjatar", title = atlas.localizedField("GUIDE_TITLE_FIND_FABIOUS_NAZJATAR"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_FIND_FABIOUS_NAZJATAR"),
            text = atlas.localizedField("GUIDE_1258_FIND_FABIOUS_NAZJATAR_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1258_FIND_FABIOUS_NAZJATAR_TEXT") },
        { key = "Take a selfie", title = atlas.localizedField("GUIDE_TITLE_TAKE_SELFIE"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_TAKE_SELFIE"), completionMount = 1258,
            text = atlas.localizedField("GUIDE_1258_TAKE_SELFIE_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1258_TAKE_SELFIE_TEXT") },
    },
}

-- https://www.wowhead.com/guide/visions-of-nzoth-introduction-questline-horrific-visions-assaults
-- https://www.wowhead.com/npc=163463/zidormi
-- https://warcraft.wiki.gg/wiki/Zan-Tien_Lasso
-- https://www.warcraftmounts.com/mounts/ivorycloudserpent.php
atlas.mountGuides[1311] = { spell = 315014,
    points = {
        { map = 1530, x = .810, y = .296, npc = 163463, boss = npcNames[163463][1], englishBoss = npcNames[163463][2],
            npcName = npcNames[163463][1], englishNpcName = npcNames[163463][2] },
        { map = 1530, x = .270, y = .550, npc = 163042, kind = "sighting", boss = atlas.localizedField("GUIDE_NPC_163042_INTERCEPT_CLOUD_SERPENT"), englishBoss = atlas.localeText("enUS", "GUIDE_NPC_163042_INTERCEPT_CLOUD_SERPENT") },
    },
    sections = {
        { key = "Unlock assaults in the Vale", title = atlas.localizedField("GUIDE_TITLE_UNLOCK_ASSAULTS_VALE"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_UNLOCK_ASSAULTS_VALE"), completionFlag = { id = 58737 },
            text = atlas.localizedField("GUIDE_1311_UNLOCK_ASSAULTS_VALE_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1311_UNLOCK_ASSAULTS_VALE_TEXT") },
        { key = "Loot the lasso", title = atlas.localizedField("GUIDE_TITLE_LOOT_LASSO"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_LOOT_LASSO"),
            text = atlas.localizedField("GUIDE_1311_LOOT_LASSO_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1311_LOOT_LASSO_TEXT") },
        { key = "Intercept the serpent", title = atlas.localizedField("GUIDE_TITLE_INTERCEPT_SERPENT"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_INTERCEPT_SERPENT"), completionMount = 1311,
            text = atlas.localizedField("GUIDE_1311_INTERCEPT_SERPENT_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1311_INTERCEPT_SERPENT_TEXT") },
    },
}

-- https://www.wowhead.com/npc=138919/tukuku
-- https://www.warcraftmounts.com/mounts/elusivequickhoof.php
-- Use the sighting points already sourced in JournalData from HandyNotes: Battle for Azeroth.
do
    local points = {
        { map = 864, x = .620, y = .208, npc = 138919, boss = npcNames[138919][1], englishBoss = npcNames[138919][2],
            npcName = npcNames[138919][1], englishNpcName = npcNames[138919][2] },
    }
    local sightings = {}
    for _, point in ipairs(atlas.navigationPoints[1324]) do
        points[#points + 1] = point
        sightings[#sightings + 1] = ("{point:%d}"):format(#points)
    end
    sightings = table.concat(sightings, "  ")

    atlas.mountGuides[1324] = { spell = 316493, points = points,
        sections = {
            { key = "Buy the greens", title = atlas.localizedField("GUIDE_TITLE_BUY_GREENS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_BUY_GREENS"),
                text = atlas.localizedField("GUIDE_1324_BUY_GREENS_TEXT"),
                englishText = atlas.localeText("enUS", "GUIDE_1324_BUY_GREENS_TEXT") },
            { key = "Check sightings in Vol'dun", title = atlas.localizedField("GUIDE_TITLE_CHECK_SIGHTINGS_VOLDUN"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_CHECK_SIGHTINGS_VOLDUN"),
                text = atlas.localizedField("GUIDE_1324_CHECK_SIGHTINGS_VOLDUN_TEXT"):format(sightings),
                englishText = atlas.localeText("enUS", "GUIDE_1324_CHECK_SIGHTINGS_VOLDUN_TEXT"):format(sightings) },
            { key = "Feed the Quickhoof", title = atlas.localizedField("GUIDE_TITLE_FEED_QUICKHOOF"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_FEED_QUICKHOOF"), completionMount = 1324,
                text = atlas.localizedField("GUIDE_1324_FEED_QUICKHOOF_TEXT"),
                englishText = atlas.localeText("enUS", "GUIDE_1324_FEED_QUICKHOOF_TEXT") },
        },
    }
end

-- https://www.method.gg/guides/mounts/stonevault-mechsuit-mount-guide
-- https://www.wowhead.com/item=221765/stonevault-mechsuit#comments
-- https://www.wowhead.com/quest=84020/a-mech-in-need
-- https://github.com/ATTWoWAddon/AllTheThings/blob/bab4c3ddab11ddec2143d3c589b29c51c9e0c4a2/db/Standard/Categories/Instances.lua
atlas.mountGuides[2119] = { spell = 442358,
    points = {
        { map = 2214, x = .426, y = .085, boss = atlas.localizedField("GUIDE_RECENT_STONEVAULT"), englishBoss = atlas.localeText("enUS", "GUIDE_RECENT_STONEVAULT") },
        { map = 2214, x = .428, y = .324, npc = 213875, boss = npcNames[213875][1], englishBoss = npcNames[213875][2],
            npcName = npcNames[213875][1], englishNpcName = npcNames[213875][2], place = atlas.localizedField("GUIDE_PLACE_GUNDARGAZ"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_GUNDARGAZ") },
        { map = 2248, x = .766, y = .438, boss = atlas.localizedField("GUIDE_RECENT_CINDERBREW_MEADERY"), englishBoss = atlas.localeText("enUS", "GUIDE_RECENT_CINDERBREW_MEADERY") },
        { map = 2214, x = .554, y = .216, boss = atlas.localizedField("GUIDE_RECENT_DARKFLAME_CLEFT"), englishBoss = atlas.localeText("enUS", "GUIDE_RECENT_DARKFLAME_CLEFT") },
    },
    sections = {
        { key = "Find the malfunctioning mechsuit", title = atlas.localizedField("GUIDE_TITLE_FIND_MALFUNCTIONING_MECHSUIT"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_FIND_MALFUNCTIONING_MECHSUIT"),
            progressQuest = { id = 84020, point = 1, account = true },
            text = atlas.localizedField("GUIDE_2119_FIND_MALFUNCTIONING_MECHSUIT_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2119_FIND_MALFUNCTIONING_MECHSUIT_TEXT") },
        { key = "Bring the Gear-a-Rang Launcher", title = atlas.localizedField("GUIDE_TITLE_BRING_GEAR_RANG_LAUNCHER"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_BRING_GEAR_RANG_LAUNCHER"),
            progressQuest = { id = 84021, point = 2, account = true },
            text = atlas.localizedField("GUIDE_2119_BRING_GEAR_RANG_LAUNCHER_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2119_BRING_GEAR_RANG_LAUNCHER_TEXT") },
        { key = "Bring the Brewterializer", title = atlas.localizedField("GUIDE_TITLE_BRING_BREWTERIALIZER"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_BRING_BREWTERIALIZER"),
            progressQuest = { id = 84023, point = 2, account = true },
            text = atlas.localizedField("GUIDE_2119_BRING_BREWTERIALIZER_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2119_BRING_BREWTERIALIZER_TEXT") },
        { key = "Bring the burin", title = atlas.localizedField("GUIDE_TITLE_BRING_BURIN"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_BRING_BURIN"),
            progressQuest = { id = 84024, point = 2, account = true },
            text = atlas.localizedField("GUIDE_2119_BRING_BURIN_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2119_BRING_BURIN_TEXT") },
        { key = "Claim the repaired mechsuit", title = atlas.localizedField("GUIDE_TITLE_CLAIM_REPAIRED_MECHSUIT"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_CLAIM_REPAIRED_MECHSUIT"),
            progressQuest = { id = 84025, point = 2, account = true },
            text = atlas.localizedField("GUIDE_2119_CLAIM_REPAIRED_MECHSUIT_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2119_CLAIM_REPAIRED_MECHSUIT_TEXT") },
    },
}

-- https://www.method.gg/guides/awakening-the-machine-world-event-overview
-- https://www.wowhead.com/guide/the-war-within/world-and-zone-events
-- https://warcraft.wiki.gg/wiki/Machine_Defense_Unit_1-11
-- https://www.wowhead.com/object=465243/awakened-cache#contains-currency
-- https://www.wowhead.com/object=465242/awakened-cache#contains-currency
-- https://www.wowhead.com/object=465241/awakened-cache#contains-currency
-- https://www.wowhead.com/object=464938/awakened-cache#contains
-- https://github.com/ATTWoWAddon/AllTheThings/blob/bab4c3ddab11ddec2143d3c589b29c51c9e0c4a2/db/Standard/Categories/Zones.lua#L156952-L156982
atlas.mountGuides[2159] = { spell = 448188,
    points = {
        { map = 2214, x = .433, y = .319, npc = 217128, boss = npcNames[217128][1], englishBoss = npcNames[217128][2],
            npcName = npcNames[217128][1], englishNpcName = npcNames[217128][2], place = atlas.localizedField("GUIDE_PLACE_GUNDARGAZ"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_GUNDARGAZ") },
        atlas.navigationPoints[2159][1],
    },
    sections = {
        { key = "Unlock and start Awakening the Machine", title = atlas.localizedField("GUIDE_TITLE_UNLOCK_START_AWAKENING_MACHINE"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_UNLOCK_START_AWAKENING_MACHINE"),
            text = atlas.localizedField("GUIDE_2159_UNLOCK_START_AWAKENING_MACHINE_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2159_UNLOCK_START_AWAKENING_MACHINE_TEXT") },
        { key = "Protect Kuldas for 20 waves in one run", title = atlas.localizedField("GUIDE_TITLE_PROTECT_KULDAS_20_WAVES_ONE_RUN"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_PROTECT_KULDAS_20_WAVES_ONE_RUN"),
            text = atlas.localizedField("GUIDE_2159_PROTECT_KULDAS_20_WAVES_ONE_RUN_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2159_PROTECT_KULDAS_20_WAVES_ONE_RUN_TEXT") },
        { key = "Open all four caches", title = atlas.localizedField("GUIDE_TITLE_OPEN_FOUR_CACHES"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_OPEN_FOUR_CACHES"),
            liveProgress = true, completionAll = {
                { id = 84642, weeklyFlag = 84642 }, { id = 84644, weeklyFlag = 84644 },
                { id = 84646, weeklyFlag = 84646 }, { id = 84647, weeklyFlag = 84647 },
            },
            text = atlas.localizedField("GUIDE_2159_OPEN_FOUR_CACHES_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2159_OPEN_FOUR_CACHES_TEXT") },
        { key = "Get the Machine Defense Unit", title = atlas.localizedField("GUIDE_TITLE_GET_MACHINE_DEFENSE_UNIT"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_GET_MACHINE_DEFENSE_UNIT"), completionMount = 2159,
            text = atlas.localizedField("GUIDE_2159_GET_MACHINE_DEFENSE_UNIT_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2159_GET_MACHINE_DEFENSE_UNIT_TEXT") },
    },
}

-- https://www.wowhead.com/item=224553/beledars-attunement
-- https://www.wowhead.com/spell=453156/beledars-attunement (completes 82998 for the Warband)
-- https://www.wowhead.com/guide/the-war-within/renown/hallowfall-arathi
-- https://www.wowhead.com/npc=207802/beledars-spawn
-- https://github.com/zarillion/handynotes-plugins/blob/e56f8d3cbe98303d4a18715e46ceb1fffb7a38b9/plugins/11_TheWarWithin/zones/hallowfall.lua#L60-L77
do
    local points = {
        { map = 2215, x = .413, y = .531, npc = 213145, boss = npcNames[213145][1], englishBoss = npcNames[213145][2],
            npcName = npcNames[213145][1], englishNpcName = npcNames[213145][2], place = atlas.localizedField("GUIDE_PLACE_MERELDAR_BARRACKS"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_MERELDAR_BARRACKS") },
        { map = 2215, x = .424, y = .550, npc = 213145, boss = npcNames[213145][1], englishBoss = npcNames[213145][2],
            npcName = npcNames[213145][1], englishNpcName = npcNames[213145][2], place = atlas.localizedField("GUIDE_PLACE_MERELDAR_FOUNTAIN"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_MERELDAR_FOUNTAIN") },
    }
    local sightings = {}
    for _, point in ipairs(atlas.navigationPoints[2192]) do
        points[#points + 1] = point
        sightings[#sightings + 1] = ("{point:%d}"):format(#points)
    end
    sightings = table.concat(sightings, "  ")

    atlas.mountGuides[2192] = { spell = 448941, points = points,
        sections = {
            { key = "Unlock the optional map marker", title = atlas.localizedField("GUIDE_TITLE_UNLOCK_OPTIONAL_MAP_MARKER"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_UNLOCK_OPTIONAL_MAP_MARKER"),
                account = true, completionFlag = { id = 82998 },
                text = atlas.localizedField("GUIDE_2192_UNLOCK_OPTIONAL_MAP_MARKER_TEXT"),
                englishText = atlas.localeText("enUS", "GUIDE_2192_UNLOCK_OPTIONAL_MAP_MARKER_TEXT") },
            { key = "Wait for Beledar to darken", title = atlas.localizedField("GUIDE_TITLE_WAIT_BELEDAR_DARKEN"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_WAIT_BELEDAR_DARKEN"),
                text = atlas.localizedField("GUIDE_2192_WAIT_BELEDAR_DARKEN_TEXT"),
                englishText = atlas.localeText("enUS", "GUIDE_2192_WAIT_BELEDAR_DARKEN_TEXT") },
            { key = "Check the spawn locations", title = atlas.localizedField("GUIDE_TITLE_CHECK_SPAWN_LOCATIONS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_CHECK_SPAWN_LOCATIONS"),
                text = atlas.localizedField("GUIDE_2192_CHECK_SPAWN_LOCATIONS_TEXT"):format(sightings),
                englishText = atlas.localeText("enUS", "GUIDE_2192_CHECK_SPAWN_LOCATIONS_TEXT"):format(sightings) },
            { key = "Loot the mount", title = atlas.localizedField("GUIDE_TITLE_LOOT_MOUNT"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_LOOT_MOUNT"), completionMount = 2192,
                text = atlas.localizedField("GUIDE_2192_LOOT_MOUNT_TEXT"),
                englishText = atlas.localeText("enUS", "GUIDE_2192_LOOT_MOUNT_TEXT") },
        },
    }
end

-- https://www.wowhead.com/object=439318/inconspicuous-lever#comments (post-11.1 map coordinates)
-- https://www.wowhead.com/npc=220285/lurker-of-the-deeps#comments
-- https://www.wowhead.com/news/how-to-summon-the-lurker-of-the-deeps-for-the-ol-mole-rufus-mount-in-the-war-346124
-- https://github.com/ATTWoWAddon/AllTheThings/blob/bab4c3ddab11ddec2143d3c589b29c51c9e0c4a2/db/Standard/Categories/Zones.lua#L157822-L157829
atlas.mountGuides[2205] = { spell = 449258,
    points = {
        { map = 2214, x = .4530, y = .0882, boss = atlas.localizedField("GUIDE_RECENT_INCONSPICUOUS_LEVER_1"), englishBoss = atlas.localeText("enUS", "GUIDE_RECENT_INCONSPICUOUS_LEVER_1") },
        { map = 2214, x = .4977, y = .2529, boss = atlas.localizedField("GUIDE_RECENT_INCONSPICUOUS_LEVER_2"), englishBoss = atlas.localeText("enUS", "GUIDE_RECENT_INCONSPICUOUS_LEVER_2") },
        { map = 2214, x = .5345, y = .2357, boss = atlas.localizedField("GUIDE_RECENT_INCONSPICUOUS_LEVER_3"), englishBoss = atlas.localeText("enUS", "GUIDE_RECENT_INCONSPICUOUS_LEVER_3") },
        { map = 2214, x = .5868, y = .4464, boss = atlas.localizedField("GUIDE_RECENT_INCONSPICUOUS_LEVER_4"), englishBoss = atlas.localeText("enUS", "GUIDE_RECENT_INCONSPICUOUS_LEVER_4") },
        { map = 2214, x = .5492, y = .9240, boss = atlas.localizedField("GUIDE_RECENT_INCONSPICUOUS_LEVER_5"), englishBoss = atlas.localeText("enUS", "GUIDE_RECENT_INCONSPICUOUS_LEVER_5") },
        atlas.navigationPoints[2205][1],
    },
    sections = {
        { key = "Assign the five levers", title = atlas.localizedField("GUIDE_TITLE_ASSIGN_FIVE_LEVERS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_ASSIGN_FIVE_LEVERS"),
            text = atlas.localizedField("GUIDE_2205_ASSIGN_FIVE_LEVERS_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2205_ASSIGN_FIVE_LEVERS_TEXT") },
        { key = "Signal the group", title = atlas.localizedField("GUIDE_TITLE_SIGNAL_GROUP"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_SIGNAL_GROUP"),
            text = atlas.localizedField("GUIDE_2205_SIGNAL_GROUP_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2205_SIGNAL_GROUP_TEXT") },
        { key = "Fly to the lake for Rufus", title = atlas.localizedField("GUIDE_TITLE_FLY_LAKE_RUFUS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_FLY_LAKE_RUFUS"), completionMount = 2205,
            text = atlas.localizedField("GUIDE_2205_FLY_LAKE_RUFUS_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2205_FLY_LAKE_RUFUS_TEXT") },
    },
}

-- https://www.method.gg/guides/mounts/alunira-mount-guide
-- https://www.wowhead.com/news/how-to-obtain-the-alunira-mount-in-the-war-within-alani-like-grind-346159
-- https://warcraft.wiki.gg/wiki/Alunira
atlas.mountGuides[2176] = {
    spell = 447213,
    points = {
        { map = 2248, x = .7322, y = .4150, boss = atlas.localizedField("GUIDE_RECENT_BEES_NEAR_MEADERY"), englishBoss = atlas.localeText("enUS", "GUIDE_RECENT_BEES_NEAR_MEADERY") },
        atlas.navigationPoints[2176][1],
    },
    sections = {
        { key = "Gather ten shards", title = atlas.localizedField("GUIDE_TITLE_GATHER_TEN_SHARDS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_GATHER_TEN_SHARDS"),
            text = atlas.localizedField("GUIDE_2176_GATHER_TEN_SHARDS_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2176_GATHER_TEN_SHARDS_TEXT") },
        { key = "Break the stormshroud", title = atlas.localizedField("GUIDE_TITLE_BREAK_STORMSHROUD"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_BREAK_STORMSHROUD"), completionMount = 2176,
            text = atlas.localizedField("GUIDE_2176_BREAK_STORMSHROUD_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2176_BREAK_STORMSHROUD_TEXT") },
    },
}

-- https://www.wowhead.com/guide/raising-kuafon-your-loyal-pterrordax-companion-6122
-- https://www.mamytwink.com/guides/lecole-de-la-pterreur-guide-pour-obtenir-la-monture-harnais-de-kuafon
-- https://github.com/ATTWoWAddon/AllTheThings/blob/bab4c3ddab11ddec2143d3c589b29c51c9e0c4a2/.contrib/.db/standard/02%20-%20Outdoor%20Zones/11%20Zandalar/Zuldazar/Quests.lua
atlas.mountGuides[1043] = { spell = 267270,
    points = {
        { map = 862, x = .7140, y = .4920, npc = 127377, npcName = npcNames[127377][1], englishNpcName = npcNames[127377][2], boss = atlas.localizedField("GUIDE_NPC_127377_KUAFONS_NEST"), englishBoss = atlas.localeText("enUS", "GUIDE_NPC_127377_KUAFONS_NEST") },
        { map = 862, x = .6682, y = .4160, npc = 135249, place = atlas.localizedField("GUIDE_PLACE_WARBEAST_KRAAL"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_WARBEAST_KRAAL") },
        { map = 1165, x = .4843, y = .8961, npc = 138033 },
        { map = 1165, x = .4860, y = .8709, npc = 125879 },
        { map = 1165, x = .4057, y = .1683, npc = 126329 },
        { map = 862, x = .7060, y = .5060, npc = 135744, npcName = npcNames[135744][1], englishNpcName = npcNames[135744][2], boss = atlas.localizedField("GUIDE_NPC_135744_KUAFONS_REWARD_TURN"), englishBoss = atlas.localeText("enUS", "GUIDE_NPC_135744_KUAFONS_REWARD_TURN") },
        { map = 1165, x = .410, y = .170, npc = 126618, place = atlas.localizedField("GUIDE_PLACE_ZANCHUL"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_ZANCHUL") },
        { map = 862, x = .743, y = .519, npc = 133678, place = atlas.localizedField("GUIDE_PLACE_TALANJIS_REBUKE"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_TALANJIS_REBUKE") },
        { map = 862, x = .708, y = .509, npc = 135308 },
        { map = 862, x = .752, y = .494, npc = 135801, place = atlas.localizedField("GUIDE_PLACE_TALANJIS_REBUKE"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_TALANJIS_REBUKE") },
        { map = 862, x = .709, y = .508, npc = 127377 },
        { map = 862, x = .724, y = .570, npc = 135595, displayID = 80026, npcName = npcNames[127377][1], englishNpcName = npcNames[127377][2], boss = npcNames[127377][1], englishBoss = npcNames[127377][2] },
        { map = 862, x = .706, y = .506, npc = 135801, displayID = 78972, npcName = npcNames[135801][1], englishNpcName = npcNames[135801][2], boss = npcNames[135801][1], englishBoss = npcNames[135801][2] },
    },
    progressSections = {
        { progressQuest = { id = 50393, point = 1 } },
        { progressQuest = { id = 50394, point = 1 } },
        { progressQuest = { id = 50402, point = 1 } },
        { progressQuest = { id = 52305, point = 9 } },
        { progressQuest = { id = 50395, point = 1 } },
        { progressQuest = { id = 50401, point = 11 } },
        { progressQuest = { id = 50412, point = 8 } },
        { progressQuest = { id = 52447, point = 9 } },
        { progressQuest = { id = 50396, point = 1 } },
        { progressQuest = { id = 50886, point = 1 } },
        { progressQuest = { id = 50887, point = 9 } },
        { progressQuest = { id = 50900, point = 12 } },
        { progressQuest = { id = 52748, point = 9 } },
        { progressQuest = { id = 50397, point = 10 } },
        { progressQuest = { id = 50940, point = 10 } },
        { progressQuest = { id = 50942, point = 6 } },
        { progressQuest = { id = 50943, point = 10 } },
        { progressQuest = { id = 50944, point = 6 } },
    },
    sections = {
        { key = "Getting started", title = atlas.localizedField("GUIDE_TITLE_GETTING_STARTED"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_GETTING_STARTED"), completionFlag = { id = 50402 },
            text = atlas.localizedField("GUIDE_1043_GETTING_STARTED_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1043_GETTING_STARTED_TEXT") },
        { key = "The first flight", title = atlas.localizedField("GUIDE_TITLE_FIRST_FLIGHT"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_FIRST_FLIGHT"), completionFlag = { id = 50412 },
            text = atlas.localizedField("GUIDE_1043_FIRST_FLIGHT_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1043_FIRST_FLIGHT_TEXT") },
        { key = "The dragon kite", title = atlas.localizedField("GUIDE_TITLE_DRAGON_KITE"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_DRAGON_KITE"), completionFlag = { id = 50900 },
            text = atlas.localizedField("GUIDE_1043_DRAGON_KITE_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1043_DRAGON_KITE_TEXT") },
        { key = "Gear and reward", title = atlas.localizedField("GUIDE_TITLE_GEAR_REWARD"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_GEAR_REWARD"), completionFlag = { id = 50944 },
            text = atlas.localizedField("GUIDE_1043_GEAR_REWARD_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1043_GEAR_REWARD_TEXT") },
    },
}

-- https://www.wowhead.com/quest=47226/the-orphaned-hatchling
-- https://www.wowhead.com/quest=55462/the-wanderers-call
-- https://www.wowhead.com/item=168408/child-of-torcali
atlas.mountGuides[1249] = { spell = 297560,
    points = {
        { map = 862, x = .6430, y = .4460, npc = 122939 },
        { map = 862, x = .6692, y = .4260, npc = 121706, place = atlas.localizedField("GUIDE_PLACE_WARBEAST_KRAAL"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_WARBEAST_KRAAL") },
        { map = 862, x = .6682, y = .4160, npc = 135249, place = atlas.localizedField("GUIDE_PLACE_WARBEAST_KRAAL"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_WARBEAST_KRAAL") },
        { map = 863, x = .2330, y = .7380, npc = 151999 },
        { map = 862, x = .682, y = .418, npc = 151283, place = atlas.localizedField("GUIDE_PLACE_WARBEAST_KRAAL"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_WARBEAST_KRAAL") },
        { map = 862, x = .682, y = .297, npc = 151257, place = atlas.localizedField("GUIDE_PLACE_SAVAGELANDS"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_SAVAGELANDS") },
        { map = 862, x = .668, y = .426, npc = 122129, place = atlas.localizedField("GUIDE_PLACE_WARBEAST_KRAAL"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_WARBEAST_KRAAL") },
        { map = 862, x = .682, y = .416, npc = 151999, place = atlas.localizedField("GUIDE_PLACE_WARBEAST_KRAAL"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_WARBEAST_KRAAL") },
        { map = 863, x = .286, y = .896, npc = 151999 },
        { map = 862, x = .682, y = .418, npc = 151319, place = atlas.localizedField("GUIDE_PLACE_WARBEAST_KRAAL"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_WARBEAST_KRAAL") },
        { map = 862, x = .690, y = .407, npc = 125486, place = atlas.localizedField("GUIDE_PLACE_WARBEAST_KRAAL"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_WARBEAST_KRAAL") },
        { map = 862, x = .676, y = .434, npc = 122009, place = atlas.localizedField("GUIDE_PLACE_WARBEAST_KRAAL"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_WARBEAST_KRAAL") },
        { map = 862, x = .682, y = .417, npc = 141952, place = atlas.localizedField("GUIDE_PLACE_WARBEAST_KRAAL"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_WARBEAST_KRAAL") },
        { map = 862, x = .524, y = .232, npc = 154607 },
        { map = 1165, x = .608, y = .009, npc = 154607 },
        { map = 862, x = .620, y = .496, npc = 152115 },
        { map = 862, x = .684, y = .294, npc = 151257, displayID = 91378, npcName = npcNames[151257][1], englishNpcName = npcNames[151257][2], boss = npcNames[151257][1], englishBoss = npcNames[151257][2], place = atlas.localizedField("GUIDE_PLACE_SAVAGELANDS"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_SAVAGELANDS") },
    },
    progressSections = {
        { progressQuest = { id = 47226, point = 1 } },
        { progressQuest = { id = 47259, point = 2 } },
        { progressQuest = { id = 48527, point = 2 } },
        { progressQuest = { id = 47311, point = 2 } },
        { progressQuest = { id = 47272, point = 7 } },
        { progressQuest = { id = 47312, point = 11 } },
        { progressQuest = { id = 51990, point = 2 } },
        { progressQuest = { id = 51998, point = 7 } },
        { progressQuest = { id = 47418, point = 7 } },
        { progressQuest = { id = 47261, point = 2 } },
        { progressQuest = { id = 48581, point = 12 } },
        { progressQuest = { id = 47310, point = 2 } },
        { progressQuest = { id = 47260, point = 13 } },
        { progressQuest = { id = 52855, point = 7 } },
        { progressQuest = { id = 52857, point = 7 } },
        { progressQuest = { id = 55254, point = 5 } },
        { progressQuest = { id = 55252, point = 2 } },
        { progressQuest = { id = 55253, point = 6 } },
        { progressQuest = { id = 55258, point = 5 } },
        { progressQuest = { id = 55462, point = 8 } },
        { progressQuest = { id = 55504, point = 6 } },
        { progressQuest = { id = 55503, point = 14 } },
        { progressQuest = { id = 55506, point = 15 } },
        { progressQuest = { id = 55505, point = 16 } },
        { progressQuest = { id = 55507, point = 6 } },
        { progressQuest = { id = 55247, point = 10 } },
        { progressQuest = { id = 55795, point = 10 } },
        { progressQuest = { id = 55796, point = 6 } },
        { progressQuest = { id = 55797, point = 9 } },
        { progressQuest = { id = 55798, point = 4 } },
    },
    sections = {
        { key = "Getting started", title = atlas.localizedField("GUIDE_TITLE_GETTING_STARTED"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_GETTING_STARTED"), completionFlag = { id = 47226 },
            text = atlas.localizedField("GUIDE_1249_GETTING_STARTED_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1249_GETTING_STARTED_TEXT") },
        { key = "Care and training", title = atlas.localizedField("GUIDE_TITLE_CARE_TRAINING"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_CARE_TRAINING"), completionFlag = { id = 47418 },
            text = atlas.localizedField("GUIDE_1249_CARE_TRAINING_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1249_CARE_TRAINING_TEXT") },
        { key = "Rest and a remedy", title = atlas.localizedField("GUIDE_TITLE_REST_REMEDY"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_REST_REMEDY"), completionFlag = { id = 52857 },
            text = atlas.localizedField("GUIDE_1249_REST_REMEDY_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1249_REST_REMEDY_TEXT") },
        { key = "The first daily quests", title = atlas.localizedField("GUIDE_TITLE_FIRST_DAILY_QUESTS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_FIRST_DAILY_QUESTS"), completionFlag = { id = 55462 },
            text = atlas.localizedField("GUIDE_1249_FIRST_DAILY_QUESTS_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1249_FIRST_DAILY_QUESTS_TEXT") },
        { key = "Wayshrines and growing up", title = atlas.localizedField("GUIDE_TITLE_WAYSHRINES_GROWING"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_WAYSHRINES_GROWING"), completionFlag = { id = 55247 },
            text = atlas.localizedField("GUIDE_1249_WAYSHRINES_GROWING_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1249_WAYSHRINES_GROWING_TEXT") },
        { key = "Defend the crossroads and claim the reward", title = atlas.localizedField("GUIDE_TITLE_DEFEND_CROSSROADS_CLAIM_REWARD"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_DEFEND_CROSSROADS_CLAIM_REWARD"), completionFlag = { id = 55798 },
            text = atlas.localizedField("GUIDE_1249_DEFEND_CROSSROADS_CLAIM_REWARD_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1249_DEFEND_CROSSROADS_CLAIM_REWARD_TEXT") },
    },
}

-- https://www.wowhead.com/guide/shadowbarb-drone-mount-pet-toy
-- https://www.wowhead.com/quest=58865/otherworldly-armaments
atlas.mountGuides[1320] = { spell = 316339,
    points = {
        { map = 1527, x = .2080, y = .6200, boss = atlas.localizedField("GUIDE_RECENT_VOIDTOUCHED_EGG"), englishBoss = atlas.localeText("enUS", "GUIDE_RECENT_VOIDTOUCHED_EGG") },
        { map = 1527, x = .5560, y = .3530, npc = 161738, place = atlas.localizedField("GUIDE_SHARED_RAMKAHEN"), englishPlace = atlas.localeText("enUS", "GUIDE_SHARED_RAMKAHEN") },
        { map = 1527, x = .5410, y = .3330, npc = 164250, place = atlas.localizedField("GUIDE_SHARED_RAMKAHEN"), englishPlace = atlas.localeText("enUS", "GUIDE_SHARED_RAMKAHEN") },
    },
    progressSections = {
        { progressQuest = { id = 58802, point = 1 } },
        { progressQuest = { id = 58803, point = 2 } },
        { progressQuest = { id = 58804, point = 2 } },
        { progressQuest = { id = 58810, point = 2 } },
        { progressQuest = { id = 58811, point = 2 } },
        { progressQuest = { id = 58812, point = 2 } },
        { progressQuest = { id = 58813, point = 2 } },
        { progressQuest = { id = 58829, point = 2 } },
        { progressQuest = { id = 58830, point = 2 } },
        { progressQuest = { id = 58863, point = 2 } },
        { progressQuest = { id = 58865, point = 3 } },
        { progressQuest = { id = 58866, point = 3 } },
    },
    sections = {
        { key = "Getting started", title = atlas.localizedField("GUIDE_TITLE_GETTING_STARTED"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_GETTING_STARTED"), completionFlag = { id = 58803 },
            text = atlas.localizedField("GUIDE_1320_GETTING_STARTED_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1320_GETTING_STARTED_TEXT") },
        { key = "Egg and larva", title = atlas.localizedField("GUIDE_TITLE_EGG_LARVA"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_EGG_LARVA"), completionFlag = { id = 58829 },
            text = atlas.localizedField("GUIDE_1320_EGG_LARVA_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1320_EGG_LARVA_TEXT") },
        { key = "Train the hatchling", title = atlas.localizedField("GUIDE_TITLE_TRAIN_HATCHLING"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_TRAIN_HATCHLING"), completionFlag = { id = 58863 },
            text = atlas.localizedField("GUIDE_1320_TRAIN_HATCHLING_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1320_TRAIN_HATCHLING_TEXT") },
        { key = "The saddle and reward", title = atlas.localizedField("GUIDE_TITLE_SADDLE_REWARD"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_SADDLE_REWARD"), completionFlag = { id = 58866 },
            text = atlas.localizedField("GUIDE_1320_SADDLE_REWARD_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1320_SADDLE_REWARD_TEXT") },
    },
}

-- https://www.wowhead.com/quest=65732/the-patient-bufonid
-- https://www.wowhead.com/quest=65730/the-burrowed-bufonid
atlas.mountGuides[1569] = { spell = 363701,
    points = {
        { map = 1970, x = .3434, y = .6589, npc = 180950, place = atlas.localizedField("GUIDE_PLACE_HAVEN"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_HAVEN") },
        { map = 1970, x = .5260, y = .4340, boss = atlas.localizedField("GUIDE_RECENT_VESPOID_HUNTING_GROUNDS"), englishBoss = atlas.localeText("enUS", "GUIDE_RECENT_VESPOID_HUNTING_GROUNDS") },
        { map = 1970, x = .5855, y = .4980, npc = 185748, place = atlas.localizedField("GUIDE_PLACE_PILGRIMS_GRACE"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_PILGRIMS_GRACE") },
    },
    progressSections = {
        { progressQuest = { id = 65727, point = 1 } },
        { progressQuest = { id = 65725, point = 1 } },
        { progressQuest = { id = 65726, point = 1 } },
        { progressQuest = { id = 65728, point = 1 } },
        { progressQuest = { id = 65729, point = 1 } },
        { progressQuest = { id = 65730, point = 1 } },
        { progressQuest = { id = 65731, point = 1 } },
        { progressQuest = { id = 65732, point = 1 } },
    },
    sections = {
        { key = "Getting started", title = atlas.localizedField("GUIDE_TITLE_GETTING_STARTED"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_GETTING_STARTED"), completionFlag = { id = 65727 },
            text = atlas.localizedField("GUIDE_1569_GETTING_STARTED_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1569_GETTING_STARTED_TEXT") },
        { key = "Honey, ribs, and cloth", title = atlas.localizedField("GUIDE_TITLE_HONEY_RIBS_CLOTH"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_HONEY_RIBS_CLOTH"), completionFlag = { id = 65726 },
            text = atlas.localizedField("GUIDE_1569_HONEY_RIBS_CLOTH_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1569_HONEY_RIBS_CLOTH_TEXT") },
        { key = "Fish and flesh", title = atlas.localizedField("GUIDE_TITLE_FISH_FLESH"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_FISH_FLESH"), completionFlag = { id = 65729 },
            text = atlas.localizedField("GUIDE_1569_FISH_FLESH_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1569_FISH_FLESH_TEXT") },
        { key = "Pie, melon, and the reward", title = atlas.localizedField("GUIDE_TITLE_PIE_MELON_REWARD"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_PIE_MELON_REWARD"), completionFlag = { id = 65732 },
            text = atlas.localizedField("GUIDE_1569_PIE_MELON_REWARD_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1569_PIE_MELON_REWARD_TEXT") },
    },
}

-- https://www.wowhead.com/quest=71195/to-tame-a-thunderspine
-- https://www.wowhead.com/quest=71209/beast-of-the-plains
-- https://www.method.gg/guides/mounts/lizi-thunderspine-tramper-mount-guide
atlas.mountGuides[1639] = { spell = 374247,
    points = {
        { map = 2023, x = .5612, y = .7701, npc = 190014, place = atlas.localizedField("GUIDE_PLACE_OHNIRI_SPRINGS"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_OHNIRI_SPRINGS") },
        { map = 2023, x = .8220, y = .2533, boss = atlas.localizedField("GUIDE_RECENT_INSECTS"), englishBoss = atlas.localeText("enUS", "GUIDE_RECENT_INSECTS") },
        { map = 2023, x = .3075, y = .5253, boss = atlas.localizedField("GUIDE_RECENT_PLANT_CREATURES"), englishBoss = atlas.localeText("enUS", "GUIDE_RECENT_PLANT_CREATURES") },
        { map = 2023, x = .4945, y = .3693, boss = atlas.localizedField("GUIDE_RECENT_WOOLLY_BEASTS"), englishBoss = atlas.localeText("enUS", "GUIDE_RECENT_WOOLLY_BEASTS") },
        { map = 2023, x = .5767, y = .7238, npc = 190014, place = atlas.localizedField("GUIDE_PLACE_OHNIRI_SPRINGS"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_OHNIRI_SPRINGS") },
        { map = 2023, x = .5351, y = .7898, npc = 190015, place = atlas.localizedField("GUIDE_PLACE_OHNIRI_SPRINGS"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_OHNIRI_SPRINGS") },
        { map = 2023, x = .6313, y = .3413, npc = 195302, place = atlas.localizedField("GUIDE_PLACE_MARUUKAI"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_MARUUKAI") },
    },
    progressSections = {
        { progressQuest = { id = 71196, point = 1 } },
        { progressQuest = { id = 71197 } },
        { progressQuest = { id = 71198 } },
        { progressQuest = { id = 71199 } },
        { progressQuest = { id = 71195, point = 5 } },
        { progressQuest = { id = 71209, point = 5 } },
    },
    sections = {
        { key = "Getting started", title = atlas.localizedField("GUIDE_TITLE_GETTING_STARTED"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_GETTING_STARTED"), completionFlag = { id = 71196 },
            text = atlas.localizedField("GUIDE_1639_GETTING_STARTED_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1639_GETTING_STARTED_TEXT") },
        { key = "The first four days", title = atlas.localizedField("GUIDE_TITLE_FIRST_FOUR_DAYS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_FIRST_FOUR_DAYS"), completionFlag = { id = 71199 },
            text = atlas.localizedField("GUIDE_1639_FIRST_FOUR_DAYS_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1639_FIRST_FOUR_DAYS_TEXT") },
        { key = "The final treat", title = atlas.localizedField("GUIDE_TITLE_FINAL_TREAT"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_FINAL_TREAT"), completionFlag = { id = 71209 },
            text = atlas.localizedField("GUIDE_1639_FINAL_TREAT_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1639_FINAL_TREAT_TEXT") },
    },
}

-- https://www.wowhead.com/quest=90769/a-blue-for-you
-- https://www.wowhead.com/quest=90729/win-win-situation
-- https://www.method.gg/guides/mounts/blue-barry-mount-guide
-- https://worldofwarcraft.blizzard.com/en-us/news/24227050/get-your-reshii-wraps-go-phase-diving-and-more
atlas.mountGuides[2560] = { spell = 1233559,
    points = {
        { map = 2472, x = .5761, y = .5812, npc = 238016, place = atlas.localizedField("GUIDE_PLACE_TAZAVESH_VEILED_MARKET"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_TAZAVESH_VEILED_MARKET") },
        { map = 2472, x = .4690, y = .3680, npc = 243291, place = atlas.localizedField("GUIDE_PLACE_TAZAVESH_VEILED_MARKET"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_TAZAVESH_VEILED_MARKET") },
        { map = 2472, x = .4330, y = .3700, npc = 236265, place = atlas.localizedField("GUIDE_PLACE_TAZAVESH_VEILED_MARKET"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_TAZAVESH_VEILED_MARKET") },
        { map = 2472, x = .4870, y = .4150, npc = 243915, place = atlas.localizedField("GUIDE_PLACE_TAZAVESH_VEILED_MARKET"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_TAZAVESH_VEILED_MARKET") },
        { map = 2371, x = .5580, y = .6050, boss = atlas.localizedField("GUIDE_RECENT_SWOOPWING_EGGS"), englishBoss = atlas.localeText("enUS", "GUIDE_RECENT_SWOOPWING_EGGS"), place = atlas.sourceUiMaps[2371][1], englishPlace = atlas.sourceUiMaps[2371][2] },
        { map = 2472, x = .4840, y = .4150, npc = 243926, place = atlas.localizedField("GUIDE_PLACE_TAZAVESH_VEILED_MARKET"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_TAZAVESH_VEILED_MARKET") },
        { map = 2472, x = .468, y = .569, npc = 249744, place = atlas.localizedField("GUIDE_PLACE_TAZAVESH_VEILED_MARKET"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_TAZAVESH_VEILED_MARKET") },
        { map = 2472, x = .464, y = .360, npc = 243715, displayID = 125629, npcName = npcNames[243715][1], englishNpcName = npcNames[243715][2], boss = npcNames[243715][1], englishBoss = npcNames[243715][2], place = atlas.localizedField("GUIDE_PLACE_TAZAVESH_VEILED_MARKET"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_TAZAVESH_VEILED_MARKET") },
    },
    progressSections = {
        { progressQuest = { id = 90663, point = 1 } },
        { progressQuest = { id = 90729, point = 1 } },
        { progressQuest = { id = 90747, point = 2 } },
        { progressQuest = { id = 90773, point = 6 } },
        { progressQuest = { id = 90770, point = 4 } },
        { progressQuest = { id = 90769, point = 4 } },
    },
    sections = {
        { key = "Renown and the missing shipment", title = atlas.localizedField("GUIDE_TITLE_RENOWN_MISSING_SHIPMENT"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_RENOWN_MISSING_SHIPMENT"), completionFlag = { id = 90663 },
            text = atlas.localizedField("GUIDE_2560_RENOWN_MISSING_SHIPMENT_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2560_RENOWN_MISSING_SHIPMENT_TEXT") },
        { key = "Day 2 · Sell the goods", title = atlas.localizedField("GUIDE_TITLE_DAY_2_SELL_GOODS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_DAY_2_SELL_GOODS"), completionFlag = { id = 90729 },
            text = atlas.localizedField("GUIDE_2560_DAY_2_SELL_GOODS_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2560_DAY_2_SELL_GOODS_TEXT") },
        { key = "Day 3 · The chef's deal", title = atlas.localizedField("GUIDE_TITLE_DAY_3_CHEFS_DEAL"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_DAY_3_CHEFS_DEAL"), completionFlag = { id = 90773 },
            text = atlas.localizedField("GUIDE_2560_DAY_3_CHEFS_DEAL_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2560_DAY_3_CHEFS_DEAL_TEXT") },
        { key = "Day 4 · The reward", title = atlas.localizedField("GUIDE_TITLE_DAY_4_REWARD"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_DAY_4_REWARD"), completionFlag = { id = 90769 },
            text = atlas.localizedField("GUIDE_2560_DAY_4_REWARD_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2560_DAY_4_REWARD_TEXT") },
    },
}

-- https://news.blizzard.com/en-us/article/24244888/revelations-content-update-notes
-- https://www.wowhead.com/guide/midnight/harandar-rares-treasures-locations-tips-rewards
-- https://www.method.gg/guides/glowing-moths-harandar-renown-treasures-locations (moth coordinates)
-- https://www.wowhead.com/achievement=61052/dust-em-off
-- https://github.com/zarillion/handynotes-plugins/blob/7b6315dc2ac5789905bd6b4f7bdbd17a3e1b5eef/plugins/12_Midnight/zones/harandar.lua (per-moth tracking quests)
do
    local moths = {
        -- Renown 1
        { 3030, 7340, 92211 }, { 3190, 8180, 92203 }, { 3200, 6710, 92213 }, { 3260, 8480, 92212 }, { 3340, 6350, 92201 }, { 3340, 7560, 92202 }, { 3400, 4410, 92208 }, { 3610, 2640, 92197 }, { 3640, 4830, 92196 }, { 3840, 4740, 92207 },
        { 4040, 3460, 92300 }, { 4159, 2741, 92301 }, { 4170, 4010, 92230 }, { 4219, 6652, 92204 }, { 4325, 5365, 92210 }, { 4634, 2489, 92225 }, { 4760, 4690, 92231 }, { 4850, 5530, 92307 }, { 4929, 7554, 92235 }, { 4990, 2550, 92198 },
        { 5030, 6960, 92234 }, { 5040, 3360, 92232 }, { 5060, 4050, 92302 }, { 5241, 8079, 92205 }, { 5290, 5070, 92214 }, { 5380, 5910, 92229 }, { 5500, 2740, 92199 }, { 5514, 3283, 92227 }, { 5657, 4768, 92299 }, { 5950, 5440, 92206 },
        { 6000, 4301, 92305 }, { 6037, 4861, 92209 }, { 6235, 3709, 92226 }, { 6540, 2710, 92303 }, { 6630, 6280, 92200 }, { 6695, 5659, 92228 }, { 6776, 6886, 92306 }, { 6870, 3640, 92233 }, { 6903, 3120, 92304 }, { 7139, 5864, 92215 },
        -- Renown 4
        { 3081, 6367, 92248 }, { 3591, 7426, 92247 }, { 3607, 8144, 92249 }, { 3697, 4829, 92256 }, { 3911, 5510, 92266 }, { 4134, 6614, 92246 }, { 4140, 6800, 92265 }, { 4194, 3773, 92241 }, { 4218, 2228, 92259 }, { 4303, 3945, 92224 },
        { 4324, 4036, 92242 }, { 4397, 3810, 92223 }, { 4479, 3569, 92236 }, { 4688, 4856, 92243 }, { 4830, 5060, 92251 }, { 5139, 2031, 92237 }, { 5184, 7646, 92250 }, { 5446, 3887, 92255 }, { 5450, 5201, 92258 }, { 5559, 6428, 92219 },
        { 5578, 6669, 92218 }, { 5861, 3029, 92238 }, { 6031, 1775, 92222 }, { 6072, 4541, 92253 }, { 6120, 5047, 92252 }, { 6132, 3518, 92217 }, { 6143, 3710, 92244 }, { 6246, 5865, 92263 }, { 6248, 4078, 92245 }, { 6252, 4426, 92254 },
        { 6370, 4143, 92216 }, { 6403, 4867, 92262 }, { 6530, 5769, 92264 }, { 6588, 4466, 92261 }, { 6798, 1998, 92257 }, { 7142, 5861, 92221 }, { 7287, 3716, 92260 }, { 7369, 6171, 92240 }, { 7371, 6827, 92239 }, { 7399, 5724, 92220 },
        -- Renown 9
        { 2739, 7032, 92287 }, { 2883, 6691, 92312 }, { 2984, 8765, 92288 }, { 3448, 6899, 92296 }, { 3461, 4854, 92295 }, { 3463, 2422, 92285 }, { 3921, 1835, 92297 }, { 3936, 6137, 92308 }, { 4088, 5152, 92313 }, { 4106, 6735, 92314 },
        { 4318, 2734, 92278 }, { 4443, 4518, 92286 }, { 4501, 5808, 92273 }, { 4610, 7184, 92276 }, { 4724, 6610, 92267 }, { 4773, 3285, 92268 }, { 4776, 2338, 92284 }, { 4849, 2827, 92283 }, { 4855, 2623, 92293 }, { 4904, 7069, 92294 },
        { 5010, 8017, 92275 }, { 5242, 2921, 92269 }, { 5301, 5598, 92277 }, { 5400, 7303, 92274 }, { 5454, 3176, 92270 }, { 5602, 2452, 92282 }, { 5658, 5716, 92309 }, { 6251, 5375, 92311 }, { 6257, 6463, 92290 }, { 6514, 5085, 92289 },
        { 6650, 3310, 92279 }, { 6704, 4839, 92272 }, { 6825, 2778, 92281 }, { 6935, 6294, 92292 }, { 6944, 4898, 92315 }, { 7117, 3910, 92271 }, { 7173, 6745, 92291 }, { 7204, 3314, 92280 }, { 7409, 5339, 92310 }, { 7583, 5015, 92316 },
    }
    local function mothGuide(spell, required, lastGroup, rewardQuest, reward, englishReward)
        local points = {
            { map = 2413, x = .4926, y = .5434, npc = 251259, displayID = 136942, npcName = npcNames[251259][1], englishNpcName = npcNames[251259][2], boss = npcNames[251259][1], englishBoss = npcNames[251259][2], place = atlas.localizedField("GUIDE_PLACE_DEN"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_DEN") },
        }
        local sections = {
            { key = "The moth hunt", title = atlas.localizedField("GUIDE_TITLE_MOTH_HUNT"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_MOTH_HUNT"),
                completionFlag = { id = rewardQuest, account = true },
                text = atlas.localizedField("GUIDE_RECENT_MOTH_HUNT_TEXT", required),
                englishText = atlas.localeText("enUS", "GUIDE_RECENT_MOTH_HUNT_TEXT"):format(required) },
            { key = "Meet the mothkeeper", title = atlas.localizedField("GUIDE_TITLE_MEET_MOTHKEEPER"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_MEET_MOTHKEEPER"), completionFlag = { id = 92448, account = true },
                text = atlas.localizedField("GUIDE_RECENT_MEET_MOTHKEEPER_TEXT"),
                englishText = atlas.localeText("enUS", "GUIDE_RECENT_MEET_MOTHKEEPER_TEXT") },
        }
        local renownLevels = { 1, 4, 9 }
        for group = 1, lastGroup do
            local first = (group - 1) * 10 + 1
            local last = group * 10
            local links, flags = {}, {}
            for index = first, last do
                local coordinate = moths[index]
                flags[#flags + 1] = coordinate[3]
                points[#points + 1] = { map = 2413, x = coordinate[1] / 10000, y = coordinate[2] / 10000,
                    boss = atlas.localizedField("GUIDE_RECENT_GLOWING_MOTH", index), englishBoss = atlas.localeText("enUS", "GUIDE_RECENT_GLOWING_MOTH", index) }
                links[#links + 1] = ("{point:%d}"):format(#points)
            end
            local renown = renownLevels[math.ceil(group / 4)]
            local waypoints = table.concat(links, "\n")
            sections[#sections + 1] = {
                key = ("Renown %d · points %d–%d"):format(renown, first, last), title = atlas.localizedField("GUIDE_TITLE_RENOWN_POINTS"):format(renown, first, last),
                englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_RENOWN_POINTS"):format(renown, first, last),
                text = waypoints, englishText = waypoints, completionAll = flags, account = true,
            }
        end
        sections[#sections + 1] = { key = "Wew'tam's reward", title = atlas.localizedField("GUIDE_TITLE_WEWTAMS_REWARD"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_WEWTAMS_REWARD"),
            text = reward, englishText = englishReward, completionFlag = { id = rewardQuest, account = true } }
        return { spell = spell, points = points, sections = sections }
    end

    atlas.mountGuides[2161] = mothGuide(447173, 120, 12, 96510,
        atlas.localizedField("GUIDE_2161_TEXT_CATCH_120_MOTHS_ACHIEVEMENT_61052_ACHIEVEMENT_RETURN"),
        atlas.localeText("enUS", "GUIDE_2161_TEXT_CATCH_120_MOTHS_ACHIEVEMENT_61052_ACHIEVEMENT_RETURN"))
    atlas.mountGuides[2913] = mothGuide(1270675, 50, 8, 96502,
        atlas.localizedField("GUIDE_2913_TEXT_ANY_50_MOTHS_QUALIFY_EXAMPLE_40_FIRST"),
        atlas.localeText("enUS", "GUIDE_2913_TEXT_ANY_50_MOTHS_QUALIFY_EXAMPLE_40_FIRST"))
end

-- https://www.wowhead.com/news/siesbarg-twelve-days-of-mounts-day-10-354209
-- https://www.wowhead.com/guide/the-war-within/azj-kahet-rares-and-treasures (Tka'ktath landing platform)
-- https://www.noob-club.ru/index.php?topic=96003.0
-- https://wow.gg/guides/siesbarg-mount-guide (waypoints and quest IDs)
atlas.mountGuides[2222] = { spell = 451489,
    points = {
        { map = 2255, x = .628, y = .666, npc = 216046 },
        { map = 2213, x = .454, y = .134, npc = 218171 },
        { map = 2213, x = .442, y = .136, npc = 228200, displayID = 119984, npcName = npcNames[228200][1], englishNpcName = npcNames[228200][2], boss = atlas.localizedField("GUIDE_NPC_228200_SIESBARGS_ASCENSION"), englishBoss = atlas.localeText("enUS", "GUIDE_NPC_228200_SIESBARGS_ASCENSION") },
    },
    progressSections = {
        { progressQuest = { id = 83627, point = 1 } },
        { progressQuest = { id = 83719, point = 2 } },
        { progressQuest = { id = 83720, point = 2 } },
        { progressQuest = { id = 83721, point = 2 } },
        { progressQuest = { id = 84246, point = 2 } },
        { progressQuest = { id = 83722, point = 3 } },
    },
    sections = {
        { key = "Tka'ktath's vial", title = atlas.localizedField("GUIDE_TITLE_TKAKTATHS_VIAL"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_TKAKTATHS_VIAL"), completionFlag = { id = 83627 },
            text = atlas.localizedField("GUIDE_2222_TKAKTATHS_VIAL_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2222_TKAKTATHS_VIAL_TEXT") },
        { key = "1,500 chitin", title = atlas.localizedField("GUIDE_TITLE_1_500_CHITIN"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_1_500_CHITIN"), completionFlag = { id = 83719 },
            text = atlas.localizedField("GUIDE_2222_1_500_CHITIN_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2222_1_500_CHITIN_TEXT") },
        { key = "1,000 venom", title = atlas.localizedField("GUIDE_TITLE_1_000_VENOM"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_1_000_VENOM"), completionFlag = { id = 83720 },
            text = atlas.localizedField("GUIDE_2222_1_000_VENOM_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2222_1_000_VENOM_TEXT") },
        { key = "500 blood", title = atlas.localizedField("GUIDE_TITLE_500_BLOOD"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_500_BLOOD"), completionFlag = { id = 83721 },
            text = atlas.localizedField("GUIDE_2222_500_BLOOD_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2222_500_BLOOD_TEXT") },
        { key = "Siesbarg's ascension", title = atlas.localizedField("GUIDE_NPC_228200_SIESBARGS_ASCENSION"), englishTitle = atlas.localeText("enUS", "GUIDE_NPC_228200_SIESBARGS_ASCENSION"), completionFlag = { id = 83722 },
            text = atlas.localizedField("GUIDE_2222_SIESBARGS_ASCENSION_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2222_SIESBARGS_ASCENSION_TEXT") },
    },
}

-- https://www.wowhead.com/quest=90474/the-legend-of-alnsharan
-- https://www.wowhead.com/item=255826/mysterious-skyshards
-- https://www.method.gg/guides/mounts/echo-of-alnsharan-mount-guide
-- https://www.noob-club.ru/index.php?topic=107143.0
atlas.mountGuides[2749] = { spell = 1260356, points = atlas.navigationPoints[2749],
    sections = {
        { key = "The legend of Aln'sharan", title = atlas.localizedField("GUIDE_TITLE_LEGEND_ALNSHARAN"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_LEGEND_ALNSHARAN"), completionFlag = { id = 90474 },
            text = atlas.localizedField("GUIDE_2749_LEGEND_ALNSHARAN_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2749_LEGEND_ALNSHARAN_TEXT") },
        { key = "500 skyshards", title = atlas.localizedField("GUIDE_TITLE_500_SKYSHARDS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_500_SKYSHARDS"),
            text = atlas.localizedField("GUIDE_2749_500_SKYSHARDS_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2749_500_SKYSHARDS_TEXT") },
        { key = "The lake offering", title = atlas.localizedField("GUIDE_TITLE_LAKE_OFFERING"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_LAKE_OFFERING"),
            text = atlas.localizedField("GUIDE_2749_LAKE_OFFERING_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2749_LAKE_OFFERING_TEXT") },
        { key = "Catch Aln'sharan", title = atlas.localizedField("GUIDE_TITLE_CATCH_ALNSHARAN"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_CATCH_ALNSHARAN"), completionMount = 2749,
            text = atlas.localizedField("GUIDE_2749_CATCH_ALNSHARAN_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2749_CATCH_ALNSHARAN_TEXT") },
    },
}

-- https://www.wowhead.com/faction=2770/slayers-duellum
-- https://www.wowhead.com/npc=258328/thraxadar
-- https://www.wowhead.com/quest=91197/collecting-remains and https://www.wowhead.com/object=554772/void-tainted-remains
-- https://www.wowhead.com/quest=89354/preparing-for-battle
-- https://www.wowhead.com/news/void-tier-2-armor-now-costs-voidlight-marl-and-field-accolades-381208 (Voidlight Marl sources)
-- https://wago.tools/db2/ParagonReputation (record 222) and https://www.wowhead.com/quest=94492/paragon-of-the-slayers-duellum
do
    local points = {
        { map = 2444, x = .3932, y = .8096, npc = 258328, boss = npcNames[258328][1], englishBoss = npcNames[258328][2],
            npcName = npcNames[258328][1], englishNpcName = npcNames[258328][2], place = atlas.localizedField("GUIDE_PLACE_MASTERS_PERCH"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_MASTERS_PERCH") },
        { map = 2444, x = .388, y = .815, npc = 245976, boss = npcNames[245976][1], englishBoss = npcNames[245976][2],
            npcName = npcNames[245976][1], englishNpcName = npcNames[245976][2], place = atlas.localizedField("GUIDE_PLACE_MASTERS_PERCH"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_MASTERS_PERCH") },
        { map = 2444, x = .45, y = .62, boss = atlas.localizedField("GUIDE_RECENT_VOID_TAINTED_REMAINS"), englishBoss = atlas.localeText("enUS", "GUIDE_RECENT_VOID_TAINTED_REMAINS") },
    }
    local reputation = { key = "Reach Exalted", title = atlas.localizedField("GUIDE_SHARED_REACH_EXALTED"), englishTitle = atlas.localeText("enUS", "GUIDE_SHARED_REACH_EXALTED"),
        completionStanding = { factionID = 2770, rank = 8 },
        text = atlas.localizedField("GUIDE_RECENT_REACH_EXALTED_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_RECENT_REACH_EXALTED_TEXT") }
    local currency = { key = "Save up Voidlight Marl", title = atlas.localizedField("GUIDE_TITLE_SAVE_VOIDLIGHT_MARL"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_SAVE_VOIDLIGHT_MARL"),
        liveProgress = true, completionCurrency = { id = 3316, amount = 6000 },
        text = atlas.localizedField("GUIDE_RECENT_SAVE_VOIDLIGHT_MARL_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_RECENT_SAVE_VOIDLIGHT_MARL_TEXT") }

    local function registerShredclaw(mountID, spellID, itemID)
        atlas.mountGuides[mountID] = { spell = spellID, points = points, sections = {
            reputation,
            currency,
            { key = "Buy the shredclaw", title = atlas.localizedField("GUIDE_TITLE_BUY_SHREDCLAW"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_BUY_SHREDCLAW"), completionMount = mountID,
                text = atlas.localizedField("GUIDE_RECENT_BUY_SHREDCLAW_TEXT"):format(itemID),
                englishText = atlas.localeText("enUS", "GUIDE_RECENT_BUY_SHREDCLAW_TEXT"):format(itemID) },
        } }
    end

    registerShredclaw(2791, 1261584, 257447)
    registerShredclaw(2792, 1261585, 257448)
    atlas.mountGuides[2764] = { spell = 1261332, points = points, sections = {
        reputation,
        { key = "Claim reputation troves", title = atlas.localizedField("GUIDE_TITLE_CLAIM_REPUTATION_TROVES"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_CLAIM_REPUTATION_TROVES"), completionMount = 2764,
            text = atlas.localizedField("GUIDE_2764_CLAIM_REPUTATION_TROVES_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2764_CLAIM_REPUTATION_TROVES_TEXT") },
    } }
end

-- https://news.blizzard.com/en-us/article/24244461/face-new-challenges-and-disrupt-ritual-sites-in-12-0-5
-- https://www.wowhead.com/guide/midnight/ritual-sites-challenges-locations-rewards (entrances and tier unlocks)
-- https://www.noob-club.ru/index.php?topic=108048.0
local brokenThroneEntrance = { map = 2437, x = .297, y = .782, boss = atlas.localizedField("GUIDE_RECENT_BROKEN_THRONE_ENTRANCE"), englishBoss = atlas.localeText("enUS", "GUIDE_RECENT_BROKEN_THRONE_ENTRANCE") }
local enterBrokenThrone = { key = "Broken Throne", title = atlas.localizedField("GUIDE_TITLE_BROKEN_THRONE"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_BROKEN_THRONE"),
    text = atlas.localizedField("GUIDE_RECENT_BROKEN_THRONE_TEXT"),
    englishText = atlas.localeText("enUS", "GUIDE_RECENT_BROKEN_THRONE_TEXT") }

-- https://www.wowhead.com/news/reunite-mother-and-cub-in-broken-throne-ritual-site-for-new-mount-and-pet-381438
-- https://www.wowhead.com/item=257225/witherbark-warbear-harness
atlas.mountGuides[2779] = { spell = 1261362,
    points = {
        brokenThroneEntrance,
        { map = 2585, x = .558, y = .496, npc = 263355, place = atlas.localizedField("GUIDE_TITLE_BROKEN_THRONE"), englishPlace = atlas.localeText("enUS", "GUIDE_TITLE_BROKEN_THRONE") },
        { map = 2585, x = .558, y = .388, npc = 263381, displayID = 138071, npcName = npcNames[263381][1], englishNpcName = npcNames[263381][2], boss = npcNames[263381][1], englishBoss = npcNames[263381][2], place = atlas.localizedField("GUIDE_TITLE_BROKEN_THRONE"), englishPlace = atlas.localeText("enUS", "GUIDE_TITLE_BROKEN_THRONE") },
    },
    sections = {
        { key = "Bring meat", title = atlas.localizedField("GUIDE_TITLE_BRING_MEAT"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_BRING_MEAT"),
            text = atlas.localizedField("GUIDE_2779_BRING_MEAT_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2779_BRING_MEAT_TEXT") },
        enterBrokenThrone,
        { key = "The lost bear cub", title = atlas.localizedField("GUIDE_TITLE_LOST_BEAR_CUB"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_LOST_BEAR_CUB"), completionPet = 5019,
            text = atlas.localizedField("GUIDE_2779_LOST_BEAR_CUB_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2779_LOST_BEAR_CUB_TEXT") },
        { key = "The bear at the meat piles", title = atlas.localizedField("GUIDE_TITLE_BEAR_MEAT_PILES"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_BEAR_MEAT_PILES"), completionMount = 2779,
            text = atlas.localizedField("GUIDE_2779_BEAR_MEAT_PILES_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2779_BEAR_MEAT_PILES_TEXT") },
    },
}

-- https://www.wowhead.com/guide/midnight/mounts-patch-12-0-5-models-locations
-- https://www.wowhead.com/item=269828/void-corrupted-eagle-talon
atlas.mountGuides[2961] = { spell = 1286606,
    points = {
        brokenThroneEntrance,
        { map = 2585, x = .506, y = .473, npc = 263527, displayID = 143737, npcName = npcNames[263527][1], englishNpcName = npcNames[263527][2], boss = atlas.localizedField("GUIDE_NPC_263527_RITUAL_CIRCLE"), englishBoss = atlas.localeText("enUS", "GUIDE_NPC_263527_RITUAL_CIRCLE"), place = atlas.localizedField("GUIDE_TITLE_BROKEN_THRONE"), englishPlace = atlas.localeText("enUS", "GUIDE_TITLE_BROKEN_THRONE") },
        { map = 2585, x = .515, y = .478, boss = atlas.localizedField("GUIDE_RECENT_MISPLACED_RITUAL_CANDLE"), englishBoss = atlas.localeText("enUS", "GUIDE_RECENT_MISPLACED_RITUAL_CANDLE"), place = atlas.localizedField("GUIDE_TITLE_BROKEN_THRONE"), englishPlace = atlas.localeText("enUS", "GUIDE_TITLE_BROKEN_THRONE") },
    },
    sections = {
        enterBrokenThrone,
        { key = "The missing candle", title = atlas.localizedField("GUIDE_TITLE_MISSING_CANDLE"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_MISSING_CANDLE"),
            text = atlas.localizedField("GUIDE_2961_MISSING_CANDLE_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2961_MISSING_CANDLE_TEXT") },
        { key = "Summon the eagle", title = atlas.localizedField("GUIDE_TITLE_SUMMON_EAGLE"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_SUMMON_EAGLE"),
            text = atlas.localizedField("GUIDE_2961_SUMMON_EAGLE_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2961_SUMMON_EAGLE_TEXT") },
    },
}

-- https://www.wowhead.com/guide/midnight/ritual-sites-challenges-locations-rewards
-- https://www.wowhead.com/quest=94383/ritual-interest
-- https://warcraft.wiki.gg/wiki/Ritual_Problems
-- https://www.wowhead.com/object=649380/washed-up-kelp
-- https://www.wowhead.com/npc=263617/void-touched-snapdragon
-- https://www.wowhead.com/item=270041/void-touched-snapdragon
-- https://www.wowhead.com/ru/item=270041 (kelp coordinates)
atlas.mountGuides[2964] = { spell = 1287357,
    points = {
        { map = 2393, x = .481, y = .497, boss = atlas.localizedField("GUIDE_RECENT_VOID_ASSAULTS_HUB"), englishBoss = atlas.localeText("enUS", "GUIDE_RECENT_VOID_ASSAULTS_HUB") },
        atlas.navigationPoints[2964][1],
        { map = 2594, x = .5344, y = .5542, boss = atlas.localizedField("GUIDE_RECENT_WASHED_KELP"), englishBoss = atlas.localeText("enUS", "GUIDE_RECENT_WASHED_KELP") },
        { map = 2594, x = .6598, y = .7415, boss = atlas.localizedField("GUIDE_RECENT_WASHED_KELP"), englishBoss = atlas.localeText("enUS", "GUIDE_RECENT_WASHED_KELP") },
        { map = 2594, x = .6198, y = .7712, boss = atlas.localizedField("GUIDE_RECENT_WASHED_KELP"), englishBoss = atlas.localeText("enUS", "GUIDE_RECENT_WASHED_KELP") },
        { map = 2594, x = .4785, y = .7209, boss = atlas.localizedField("GUIDE_RECENT_WASHED_KELP"), englishBoss = atlas.localeText("enUS", "GUIDE_RECENT_WASHED_KELP") },
        { map = 2594, x = .4082, y = .7261, boss = atlas.localizedField("GUIDE_RECENT_WASHED_KELP"), englishBoss = atlas.localeText("enUS", "GUIDE_RECENT_WASHED_KELP") },
        { map = 2594, x = .3797, y = .6360, boss = atlas.localizedField("GUIDE_RECENT_WASHED_KELP"), englishBoss = atlas.localeText("enUS", "GUIDE_RECENT_WASHED_KELP") },
        { map = 2594, x = .5008, y = .5511, boss = atlas.localizedField("GUIDE_RECENT_WASHED_KELP"), englishBoss = atlas.localeText("enUS", "GUIDE_RECENT_WASHED_KELP") },
        { map = 2594, x = .4659, y = .4598, boss = atlas.localizedField("GUIDE_RECENT_WASHED_KELP"), englishBoss = atlas.localeText("enUS", "GUIDE_RECENT_WASHED_KELP") },
    },
    sections = {
        { key = "Meet Lady Darkglen", title = atlas.localizedField("GUIDE_TITLE_MEET_LADY_DARKGLEN"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_MEET_LADY_DARKGLEN"), completionFlag = { id = 94383 },
            text = atlas.localizedField("GUIDE_2964_MEET_LADY_DARKGLEN_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2964_MEET_LADY_DARKGLEN_TEXT") },
        { key = "Enter Daggerspine Point", title = atlas.localizedField("GUIDE_TITLE_ENTER_DAGGERSPINE_POINT"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_ENTER_DAGGERSPINE_POINT"),
            text = atlas.localizedField("GUIDE_2964_ENTER_DAGGERSPINE_POINT_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2964_ENTER_DAGGERSPINE_POINT_TEXT") },
        { key = "Search the kelp along the shore", title = atlas.localizedField("GUIDE_TITLE_SEARCH_KELP_ALONG_SHORE"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_SEARCH_KELP_ALONG_SHORE"),
            text = atlas.localizedField("GUIDE_2964_SEARCH_KELP_ALONG_SHORE_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2964_SEARCH_KELP_ALONG_SHORE_TEXT") },
        { key = "Defeat the snapdragon or start a new run", title = atlas.localizedField("GUIDE_TITLE_DEFEAT_SNAPDRAGON_START_NEW_RUN"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_DEFEAT_SNAPDRAGON_START_NEW_RUN"), completionMount = 2964,
            text = atlas.localizedField("GUIDE_2964_DEFEAT_SNAPDRAGON_START_NEW_RUN_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2964_DEFEAT_SNAPDRAGON_START_NEW_RUN_TEXT") },
    },
}

-- https://www.wowhead.com/news/complete-max-renown-ritual-sites-for-leatherworking-void-lynx-mount-381446
-- https://www.wowhead.com/spell=1291046/rope-lynx-harness
-- https://www.wowhead.com/item=272391/pattern-rope-lynx-harness
atlas.mountGuides[2965] = { spell = 1287359,
    points = {
        brokenThroneEntrance,
        atlas.navigationPoints[2964][1],
    },
    sections = {
        { key = "Ritual Sites Renown", title = atlas.localizedField("GUIDE_TITLE_RITUAL_SITES_RENOWN"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_RITUAL_SITES_RENOWN"), completionAchievement = 62622,
            text = atlas.localizedField("GUIDE_2965_RITUAL_SITES_RENOWN_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2965_RITUAL_SITES_RENOWN_TEXT") },
        { key = "The broken leash", title = atlas.localizedField("GUIDE_TITLE_BROKEN_LEASH"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_BROKEN_LEASH"),
            text = atlas.localizedField("GUIDE_2965_BROKEN_LEASH_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2965_BROKEN_LEASH_TEXT") },
        { key = "Pattern or crafting order", title = atlas.localizedField("GUIDE_TITLE_PATTERN_CRAFTING_ORDER"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_PATTERN_CRAFTING_ORDER"),
            text = atlas.localizedField("GUIDE_2965_PATTERN_CRAFTING_ORDER_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2965_PATTERN_CRAFTING_ORDER_TEXT") },
        { key = "Craft the harness", title = atlas.localizedField("GUIDE_TITLE_CRAFT_HARNESS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_CRAFT_HARNESS"), completionMount = 2965,
            text = atlas.localizedField("GUIDE_2965_CRAFT_HARNESS_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2965_CRAFT_HARNESS_TEXT") },
    },
}

-- https://www.wowhead.com/item=140495/torn-invitation
-- https://www.wowhead.com/object=252452/glimmering-treasure-chest
-- https://www.wowhead.com/item=146900/nightfallen-cache
-- https://www.wowhead.com/quest=44057/a-noble-event and https://www.wowhead.com/quest=44058/volpin-the-elusive
-- https://warcraft.wiki.gg/wiki/Volpin_the_Elusive_(quest)
local nobleEvent = { id = 44057, account = false }
atlas.mountGuides[656] = { spell = 171850,
    points = {
        { map = 680, x = .365, y = .467, npc = 97140, place = atlas.localizedField("GUIDE_PLACE_SHALARAN"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_SHALARAN") },
        { map = 680, x = .1742, y = .3156, npc = 112433 },
        { map = 680, x = .3007, y = .3558, npc = 112443 },
    },
    sections = {
        { key = "Find the invitation", title = atlas.localizedField("GUIDE_TITLE_FIND_INVITATION"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_FIND_INVITATION"),
            countComplete = function()
                return atlas.hasBagItem(140495) or atlas.progressGuideSectionActive({ progressQuest = nobleEvent })
                    or atlas.questProgressStepCompleted(nobleEvent, false)
            end,
            text = atlas.localizedField("GUIDE_656_FIND_INVITATION_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_656_FIND_INVITATION_TEXT") },
        { key = "Send your champions on the hunt", title = atlas.localizedField("GUIDE_TITLE_SEND_CHAMPIONS_HUNT"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_SEND_CHAMPIONS_HUNT"),
            progressQuest = nobleEvent,
            text = atlas.localizedField("GUIDE_656_SEND_CHAMPIONS_HUNT_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_656_SEND_CHAMPIONS_HUNT_TEXT") },
        { key = "Rescue Volpin", title = atlas.localizedField("GUIDE_TITLE_RESCUE_VOLPIN"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_RESCUE_VOLPIN"), completionFlag = { id = 44058, account = false },
            text = atlas.localizedField("GUIDE_656_RESCUE_VOLPIN_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_656_RESCUE_VOLPIN_TEXT") },
    },
}

-- https://www.wowhead.com/quest=41192/the-right-path and https://www.wowhead.com/quest=41193/laying-to-rest
-- https://www.wow-pro.com/legion-profession-quests/
-- https://blizzardwatch.com/2023/02/08/get-spirit-echero-mount-legion-archeology/
local echeroBones = { item = 134095, required = 600, quest = 41193 }
atlas.mountGuides[779] = { spell = 196681, questItemGoal = echeroBones,
    points = {
        { map = 627, x = .4062, y = .2598, npc = 93538 },
        { map = 750, x = .4591, y = .4508, npc = 103485 },
        { map = 750, x = .6452, y = .5021, npc = 103485, npcName = npcNames[103485][1], englishNpcName = npcNames[103485][2], boss = atlas.localizedField("GUIDE_NPC_103485_LESSAH_MOONWATER_BURIAL_SITE"), englishBoss = atlas.localeText("enUS", "GUIDE_NPC_103485_LESSAH_MOONWATER_BURIAL_SITE") },
    },
    sections = {
        { key = "Check the archaeology rotation", title = atlas.localizedField("GUIDE_TITLE_CHECK_ARCHAEOLOGY_ROTATION"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_CHECK_ARCHAEOLOGY_ROTATION"),
            completionFlag = { id = 41192, account = false, point = 1 },
            text = atlas.localizedField("GUIDE_779_CHECK_ARCHAEOLOGY_ROTATION_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_779_CHECK_ARCHAEOLOGY_ROTATION_TEXT") },
        { key = "Collect 600 bone fragments", title = atlas.localizedField("GUIDE_TITLE_COLLECT_600_BONE_FRAGMENTS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_COLLECT_600_BONE_FRAGMENTS"),
            countComplete = function() return (atlas.questItemCount(echeroBones) or 0) >= echeroBones.required
                or atlas.questProgressStepCompleted(echeroBones.quest, false) end,
            text = atlas.localizedField("GUIDE_779_COLLECT_600_BONE_FRAGMENTS_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_779_COLLECT_600_BONE_FRAGMENTS_TEXT") },
        { key = "Complete the burial", title = atlas.localizedField("GUIDE_TITLE_COMPLETE_BURIAL"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_COMPLETE_BURIAL"),
            completionFlag = { id = 41193, account = false, point = 3 },
            text = atlas.localizedField("GUIDE_779_COMPLETE_BURIAL_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_779_COMPLETE_BURIAL_TEXT") },
    },
}

-- https://www.wowhead.com/guide/suramar
-- https://www.wowhead.com/achievement=11340/insurrection
-- https://www.wow-pro.com/suramar-guide/comment-page-2/
-- https://www.wowhead.com/quest=45417/the-nighthold-lord-of-the-shadow-council
-- https://www.wowhead.com/quest=45420/the-nighthold-the-eye-of-amanthul
-- https://warcraft.wiki.gg/wiki/Fate_of_the_Nightborne
-- https://warcraft.wiki.gg/wiki/Arcanist%27s_Manasaber (Nightborne can obtain the mount directly)
atlas.mountGuides[881] = { spell = 230987,
    points = {
        { map = 680, x = .366, y = .451, npc = 115710, place = atlas.localizedField("GUIDE_PLACE_SHALARAN"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_SHALARAN") },
        { map = 680, x = .4418, y = .6012, boss = atlas.localizedField("GUIDE_RECENT_NIGHTHOLD_ENTRANCE"), englishBoss = atlas.localeText("enUS", "GUIDE_RECENT_NIGHTHOLD_ENTRANCE") },
        { map = 680, x = .365, y = .467, npc = 97140, place = atlas.localizedField("GUIDE_PLACE_SHALARAN"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_SHALARAN") },
    },
    sections = {
        { key = "Nightborne shortcut", title = atlas.localizedField("GUIDE_TITLE_NIGHTBORNE_SHORTCUT"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_NIGHTBORNE_SHORTCUT"),
            text = atlas.localizedField("GUIDE_881_NIGHTBORNE_SHORTCUT_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_881_NIGHTBORNE_SHORTCUT_TEXT") },
        { key = "Unlock Insurrection", title = atlas.localizedField("GUIDE_TITLE_UNLOCK_INSURRECTION"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_UNLOCK_INSURRECTION"), completionFlag = { id = 43569, account = false },
            text = atlas.localizedField("GUIDE_881_UNLOCK_INSURRECTION_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_881_UNLOCK_INSURRECTION_TEXT") },
        { key = "Complete the Insurrection chapters", title = atlas.localizedField("GUIDE_TITLE_COMPLETE_INSURRECTION_CHAPTERS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_COMPLETE_INSURRECTION_CHAPTERS"),
            progressQuest = { id = 44719, account = false, point = 1 },
            text = atlas.localizedField("GUIDE_881_COMPLETE_INSURRECTION_CHAPTERS_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_881_COMPLETE_INSURRECTION_CHAPTERS_TEXT") },
        { key = "Defeat Gul'dan", title = atlas.localizedField("GUIDE_TITLE_DEFEAT_GULDAN"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_DEFEAT_GULDAN"),
            progressQuest = { id = 45417, account = false, point = 2 },
            text = atlas.localizedField("GUIDE_881_DEFEAT_GULDAN_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_881_DEFEAT_GULDAN_TEXT") },
        { key = "Return the Eye of Aman'Thul", title = atlas.localizedField("GUIDE_TITLE_RETURN_EYE_AMANTHUL"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_RETURN_EYE_AMANTHUL"),
            progressQuest = { id = 45420, account = false },
            text = atlas.localizedField("GUIDE_881_RETURN_EYE_AMANTHUL_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_881_RETURN_EYE_AMANTHUL_TEXT") },
        { key = "Obtain the manasaber from Thalyssra", title = atlas.localizedField("GUIDE_TITLE_OBTAIN_MANASABER_THALYSSRA"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_OBTAIN_MANASABER_THALYSSRA"),
            completionMount = 881,
            text = atlas.localizedField("GUIDE_881_OBTAIN_MANASABER_THALYSSRA_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_881_OBTAIN_MANASABER_THALYSSRA_TEXT") },
    },
}

-- https://www.method.gg/guides/mounts/ruddy-sporeglider-mount-guide
-- https://www.wowhead.com/object=614483/peculiar-cauldron
-- https://github.com/zarillion/handynotes-plugins/blob/master/plugins/12_Midnight/zones/harandar.lua
atlas.mountGuides[2713] = { spell = 1253938,
    points = {
        { map = 2413, x = .3993, y = .2267, boss = atlas.localizedField("GUIDE_SHARED_START_RIVER_ROUTE"), englishBoss = atlas.localeText("enUS", "GUIDE_SHARED_START_RIVER_ROUTE") },
        { map = 2413, x = .4704, y = .4863, boss = atlas.localizedField("GUIDE_SHARED_LOWER_STRETCH_RIVER"), englishBoss = atlas.localeText("enUS", "GUIDE_SHARED_LOWER_STRETCH_RIVER") },
        atlas.navigationPoints[2713][1],
    },
    sections = {
        { key = "Gather 150 resin fragments", title = atlas.localizedField("GUIDE_TITLE_GATHER_150_RESIN_FRAGMENTS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_GATHER_150_RESIN_FRAGMENTS"),
            liveProgress = true, countComplete = function() return atlas.hasBagItem(260531, 150) or atlas.questProgressStepCompleted(93587) end,
            text = atlas.localizedField("GUIDE_2713_GATHER_150_RESIN_FRAGMENTS_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2713_GATHER_150_RESIN_FRAGMENTS_TEXT") },
        { key = "Open the cauldron under the bridge", title = atlas.localizedField("GUIDE_TITLE_OPEN_CAULDRON_UNDER_BRIDGE"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_OPEN_CAULDRON_UNDER_BRIDGE"), liveProgress = true, completionFlag = { id = 93587 },
            text = atlas.localizedField("GUIDE_2713_OPEN_CAULDRON_UNDER_BRIDGE_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2713_OPEN_CAULDRON_UNDER_BRIDGE_TEXT") },
    },
}

-- https://www.method.gg/guides/mounts/untainted-grove-crawler-mount-guide
-- https://www.wowhead.com/ru/guide/midnight/harandar-rares-treasures-locations-tips-rewards
-- https://github.com/kemayo/wow-handynotes-midnight/blob/master/zones/Harandar.lua
atlas.mountGuides[2747] = { spell = 1260354,
    points = {
        { map = 2413, x = .4131, y = .6800, boss = atlas.localizedField("GUIDE_SHARED_FUNGAL_MALLET"), englishBoss = atlas.localeText("enUS", "GUIDE_SHARED_FUNGAL_MALLET"), place = atlas.localizedField("GUIDE_PLACE_FUNGARA_VILLAGE"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_FUNGARA_VILLAGE") },
        atlas.navigationPoints[2747][1],
    },
    sections = {
        { key = "Pick up the mallet and ring the gong", title = atlas.localizedField("GUIDE_TITLE_PICK_MALLET_RING_GONG"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_PICK_MALLET_RING_GONG"), liveProgress = true, completionFlag = { id = 93652 },
            text = atlas.localizedField("GUIDE_2747_PICK_MALLET_RING_GONG_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2747_PICK_MALLET_RING_GONG_TEXT") },
        { key = "Loot the chest", title = atlas.localizedField("GUIDE_TITLE_LOOT_CHEST"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_LOOT_CHEST"), liveProgress = true, completionFlag = { id = 93650 },
            text = atlas.localizedField("GUIDE_2747_LOOT_CHEST_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2747_LOOT_CHEST_TEXT") },
    },
}

-- https://www.wowhead.com/object=613727/honored-warriors-cache
-- https://www.wowhead.com/news/new-amani-war-bear-mount-by-proving-your-worth-to-the-loa-honored-warriors-cache-380638
-- https://github.com/kemayo/wow-handynotes-midnight/blob/master/zones/Zulaman.lua
atlas.mountGuides[2778] = { spell = 1261360,
    points = {
        atlas.navigationPoints[2778][1],
        { map = 2437, x = .3269, y = .8350, npc = 255171 },
        { map = 2437, x = .3455, y = .3346, npc = 255232 },
        { map = 2437, x = .5478, y = .2239, npc = 255233 },
        { map = 2437, x = .5158, y = .8492, npc = 255231 },
    },
    sections = {
        { key = "Start the challenge at the cache", title = atlas.localizedField("GUIDE_TITLE_START_CHALLENGE_CACHE"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_START_CHALLENGE_CACHE"), liveProgress = true, completionFlag = { id = 93560 },
            text = atlas.localizedField("GUIDE_2778_START_CHALLENGE_CACHE_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2778_START_CHALLENGE_CACHE_TEXT") },
        { key = "Nalorakk's token", title = atlas.localizedField("GUIDE_TITLE_NALORAKKS_TOKEN"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_NALORAKKS_TOKEN"),
            liveProgress = true, countComplete = function() return atlas.hasBagItem(259219) or atlas.questProgressStepCompleted(90793) end,
            text = atlas.localizedField("GUIDE_2778_NALORAKKS_TOKEN_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2778_NALORAKKS_TOKEN_TEXT") },
        { key = "Halazzi's token", title = atlas.localizedField("GUIDE_TITLE_HALAZZIS_TOKEN"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_HALAZZIS_TOKEN"),
            liveProgress = true, countComplete = function() return atlas.hasBagItem(259223) or atlas.questProgressStepCompleted(90793) end,
            text = atlas.localizedField("GUIDE_2778_HALAZZIS_TOKEN_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2778_HALAZZIS_TOKEN_TEXT") },
        { key = "Jan'alai's token", title = atlas.localizedField("GUIDE_TITLE_JANALAIS_TOKEN"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_JANALAIS_TOKEN"),
            liveProgress = true, countComplete = function() return atlas.hasBagItem(259220) or atlas.questProgressStepCompleted(90793) end,
            text = atlas.localizedField("GUIDE_2778_JANALAIS_TOKEN_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2778_JANALAIS_TOKEN_TEXT") },
        { key = "Akil'zon's token", title = atlas.localizedField("GUIDE_TITLE_AKILZONS_TOKEN"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_AKILZONS_TOKEN"),
            liveProgress = true, countComplete = function() return atlas.hasBagItem(259221) or atlas.questProgressStepCompleted(90793) end,
            text = atlas.localizedField("GUIDE_2778_AKILZONS_TOKEN_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2778_AKILZONS_TOKEN_TEXT") },
        { key = "Bring the tokens back to the cache", title = atlas.localizedField("GUIDE_TITLE_BRING_TOKENS_BACK_CACHE"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_BRING_TOKENS_BACK_CACHE"), liveProgress = true, completionFlag = { id = 90793 },
            text = atlas.localizedField("GUIDE_2778_BRING_TOKENS_BACK_CACHE_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2778_BRING_TOKENS_BACK_CACHE_TEXT") },
    },
}

-- https://www.method.gg/guides/mounts/hexed-vilefeather-eagle-mount-guide
-- https://www.wowhead.com/object=539047/abandoned-ritual-skull
-- https://github.com/zarillion/handynotes-plugins/blob/master/plugins/12_Midnight/zones/zul_aman.lua
atlas.mountGuides[2786] = { spell = 1261576,
    points = {
        { map = 2437, x = .4468, y = .4313, boss = atlas.localizedField("GUIDE_RECENT_ENEMIES_OUTSIDE_DUNGEON_ENTRANCE"), englishBoss = atlas.localeText("enUS", "GUIDE_RECENT_ENEMIES_OUTSIDE_DUNGEON_ENTRANCE") },
        atlas.navigationPoints[2786][1],
    },
    sections = {
        { key = "Gather 1,000 Vile Essence", title = atlas.localizedField("GUIDE_TITLE_GATHER_1_000_VILE_ESSENCE"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_GATHER_1_000_VILE_ESSENCE"),
            liveProgress = true, countComplete = function() return atlas.hasBagItem(259361, 1000) or atlas.questProgressStepCompleted(90794) end,
            text = atlas.localizedField("GUIDE_2786_GATHER_1_000_VILE_ESSENCE_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2786_GATHER_1_000_VILE_ESSENCE_TEXT") },
        { key = "Bring the essence to the skull", title = atlas.localizedField("GUIDE_TITLE_BRING_ESSENCE_SKULL"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_BRING_ESSENCE_SKULL"), liveProgress = true, completionFlag = { id = 90794 },
            text = atlas.localizedField("GUIDE_2786_BRING_ESSENCE_SKULL_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2786_BRING_ESSENCE_SKULL_TEXT") },
    },
}

-- https://www.method.gg/guides/mounts/insatiable-shredclaw-mount-guide
-- https://www.wowhead.com/object=605169/final-clutch-of-predaxas
-- https://www.wowhead.com/spell=1270398/disruptive-ozone
-- https://github.com/zarillion/handynotes-plugins/blob/master/plugins/12_Midnight/zones/voidstorm.lua
atlas.mountGuides[2790] = { spell = 1261583,
    points = {
        atlas.navigationPoints[2790][1],
        { map = 2405, x = .4994, y = .7936, boss = atlas.localizedField("GUIDE_RECENT_FINAL_CLUTCH_PREDAXAS"), englishBoss = atlas.localeText("enUS", "GUIDE_RECENT_FINAL_CLUTCH_PREDAXAS") },
    },
    sections = {
        { key = "Find the cave in the Den of Predaxas", title = atlas.localizedField("GUIDE_TITLE_FIND_CAVE_DEN_PREDAXAS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_FIND_CAVE_DEN_PREDAXAS"),
            text = atlas.localizedField("GUIDE_2790_FIND_CAVE_DEN_PREDAXAS_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2790_FIND_CAVE_DEN_PREDAXAS_TEXT") },
        { key = "Dodge the shocks and loot the clutch", title = atlas.localizedField("GUIDE_TITLE_DODGE_SHOCKS_LOOT_CLUTCH"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_DODGE_SHOCKS_LOOT_CLUTCH"), liveProgress = true, completionFlag = { id = 93237 },
            text = atlas.localizedField("GUIDE_2790_DODGE_SHOCKS_LOOT_CLUTCH_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2790_DODGE_SHOCKS_LOOT_CLUTCH_TEXT") },
    },
}
