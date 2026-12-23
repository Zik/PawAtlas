local _, atlas = ...
local npcNames = atlas.referenceNames.npc

-- https://worldofwarcraft.blizzard.com/en-us/news/24174172
-- https://wago.tools/db2/ParagonReputation
-- https://www.wowhead.com/guide/the-war-within/patch-11-1-cartels-of-undermine-renown-guide
local function step(key, titleKey, text, englishText, questID, completionMount)
    return { key = key, title = atlas.localizedField(titleKey), englishTitle = atlas.localeText("enUS", titleKey), text = text, englishText = englishText,
        completionFlag = questID and { id = questID }, completionMount = completionMount }
end

local function point(x, y, npc, name, englishName)
    return { map = 2346, x = x, y = y, npc = npc, npcName = npc and name, englishNpcName = npc and englishName,
        boss = name, englishBoss = englishName }
end

local function cartelAgent(id)
    local route = atlas.navigationPoints[id][1]
    return point(route.x, route.y, route.npc, route.boss, route.englishBoss)
end

local function vendor(id)
    local route = atlas.journalVendorRoutes[id]
    local location = atlas.journalVendorWaypoints[route[2]][5][1]
    return point(location[3], location[4], location[1], location[5], location[6])
end

local function register(id, spell, points, ...)
    atlas.mountGuides[id] = { spell = spell, points = points, sections = { ... } }
end

local arrival = step("Getting started", "GUIDE_TITLE_GETTING_STARTED",
    atlas.localizedField("GUIDE_UNDERMINE_GETTING_STARTED_TEXT"),
    atlas.localeText("enUS", "GUIDE_UNDERMINE_GETTING_STARTED_TEXT"), 83096)
local kaydee = point(.428, .520, 231049, npcNames[231049][1], npcNames[231049][2])

local function contract(faction)
    return step("Choose your cartel", "GUIDE_UNDERMINE_CHOOSE_CARTEL",
        atlas.localizedField("GUIDE_UNDERMINE_CHOOSE_CARTEL_TEXT"):format(faction),
        atlas.localeText("enUS", "GUIDE_UNDERMINE_CHOOSE_CARTEL_TEXT"):format(faction))
end

local function reputation(factionID)
    local result = step("Earn cartel reputation", "GUIDE_UNDERMINE_EARN_CARTEL_REPUTATION",
        atlas.localizedField("GUIDE_UNDERMINE_EARN_CARTEL_REPUTATION_TEXT"),
        atlas.localeText("enUS", "GUIDE_UNDERMINE_EARN_CARTEL_REPUTATION_TEXT"))
    result.completionStanding = { factionID = factionID, rank = 8 }
    return result
end

local function trove(id, quest, location, englishLocation)
    local box = atlas.lootItems[id]
    return step("Claim and open the trove", "GUIDE_UNDERMINE_CLAIM_OPEN_TROVE",
        atlas.localizedField("GUIDE_UNDERMINE_CLAIM_OPEN_TROVE_TEXT"):format(quest, location, box.item, id),
        atlas.localeText("enUS", "GUIDE_UNDERMINE_CLAIM_OPEN_TROVE_TEXT"):format(quest, englishLocation, box.item, id))
end

local function cartelMount(id, spell, faction, quest, location, englishLocation)
    register(id, spell, { kaydee, cartelAgent(id) }, arrival, contract(faction), reputation(faction),
        trove(id, quest, location, englishLocation))
end

cartelMount(2274, 466001, 2675, 85807,
    atlas.localizedField("GUIDE_UNDERMINE_HARBORMASTERS_OFFICE_SPEAK"), atlas.localeText("enUS", "GUIDE_UNDERMINE_HARBORMASTERS_OFFICE_SPEAK"))
cartelMount(2281, 466014, 2677, 85809,
    atlas.localizedField("GUIDE_UNDERMINE_GO_DOWNSTAIRS_LABORATORIES_SPEAK"), atlas.localeText("enUS", "GUIDE_UNDERMINE_GO_DOWNSTAIRS_LABORATORIES_SPEAK"))
cartelMount(2289, 466022, 2671, 85810,
    atlas.localizedField("GUIDE_UNDERMINE_CLIMB_STAIRS_VENTURE_PLAZA_BUILDING_FIND"), atlas.localeText("enUS", "GUIDE_UNDERMINE_CLIMB_STAIRS_VENTURE_PLAZA_BUILDING_FIND"))
cartelMount(2295, 466024, 2673, 85806,
    atlas.localizedField("GUIDE_UNDERMINE_INSIDE_BILGEWATER_FLATS_WORKSHOP_SPEAK"), atlas.localeText("enUS", "GUIDE_UNDERMINE_INSIDE_BILGEWATER_FLATS_WORKSHOP_SPEAK"))

local letter = point(.433, .517, nil, atlas.localizedField("GUIDE_UNDERMINE_LETTER_HOTEL"), atlas.localeText("enUS", "GUIDE_UNDERMINE_LETTER_HOTEL"))
local hatch = point(.297, .411, nil, atlas.localizedField("GUIDE_UNDERMINE_SEWER_ENTRANCE"), atlas.localeText("enUS", "GUIDE_UNDERMINE_SEWER_ENTRANCE"))
local sitch = cartelAgent(2334)
local darkfuse = step("Unlock Darkfuse Solutions", "GUIDE_UNDERMINE_UNLOCK_DARKFUSE_SOLUTIONS",
    atlas.localizedField("GUIDE_UNDERMINE_UNLOCK_DARKFUSE_SOLUTIONS_TEXT"),
    atlas.localeText("enUS", "GUIDE_UNDERMINE_UNLOCK_DARKFUSE_SOLUTIONS_TEXT"), 86961)
local research = step("Trade in Market Research", "GUIDE_UNDERMINE_TRADE_MARKET_RESEARCH",
    atlas.localizedField("GUIDE_UNDERMINE_TRADE_MARKET_RESEARCH_TEXT"),
    atlas.localeText("enUS", "GUIDE_UNDERMINE_TRADE_MARKET_RESEARCH_TEXT"))
register(2334, 473188, { letter, sitch, hatch }, arrival, darkfuse, research,
    trove(2334, 85808, atlas.localizedField("GUIDE_UNDERMINE_RETURN_THROUGH_GRATE"), atlas.localeText("enUS", "GUIDE_UNDERMINE_RETURN_THROUGH_GRATE")))

-- https://www.wowhead.com/quest=84214
-- https://www.wowhead.com/item=234741
local jobBoard = point(.427, .529, nil, atlas.localizedField("GUIDE_UNDERMINE_GIG_SHEETS_OUTSIDE_HOTEL"), atlas.localeText("enUS", "GUIDE_UNDERMINE_GIG_SHEETS_OUTSIDE_HOTEL"))
local skedgit = vendor(2283)
local heist = step("Unlock Skedgit’s shop", "GUIDE_UNDERMINE_UNLOCK_SKEDGITS_SHOP",
    atlas.localizedField("GUIDE_UNDERMINE_UNLOCK_SKEDGITS_SHOP_TEXT"),
    atlas.localeText("enUS", "GUIDE_UNDERMINE_UNLOCK_SKEDGITS_SHOP_TEXT"), 84218)
local mechanica = step("Collect Miscellaneous Mechanica", "GUIDE_UNDERMINE_COLLECT_MISCELLANEOUS_MECHANICA",
    atlas.localizedField("GUIDE_UNDERMINE_COLLECT_MISCELLANEOUS_MECHANICA_TEXT"),
    atlas.localeText("enUS", "GUIDE_UNDERMINE_COLLECT_MISCELLANEOUS_MECHANICA_TEXT"))

local function heistMount(id, spell)
    local reward = atlas.mountRewardItems[id][1]
    register(id, spell, { jobBoard, skedgit }, arrival, heist, mechanica, step("Buy the mount", "GUIDE_TITLE_BUY_MOUNT",
        atlas.localizedField("GUIDE_UNDERMINE_BUY_MOUNT_TEXT"):format(reward.item),
        atlas.localeText("enUS", "GUIDE_UNDERMINE_BUY_MOUNT_TEXT"):format(reward.item)))
end
heistMount(2283, 466017)
heistMount(2290, 466023)
heistMount(2292, 466025)

local labEntrance = point(.291, .695, nil, atlas.localizedField("GUIDE_UNDERMINE_LABORATORY_ENTRANCE"), atlas.localeText("enUS", "GUIDE_UNDERMINE_LABORATORY_ENTRANCE"))
register(2294, 466028, { kaydee, vendor(2294), labEntrance }, arrival,
    contract(2677), reputation(2677),
    step("Buy the flying machine", "GUIDE_UNDERMINE_BUY_FLYING_MACHINE",
        atlas.localizedField("GUIDE_2294_BUY_FLYING_MACHINE_TEXT"),
        atlas.localeText("enUS", "GUIDE_2294_BUY_FLYING_MACHINE_TEXT"), nil, 2294))

-- https://www.wowhead.com/quest=86934
-- https://www.wowhead.com/item=233557
-- https://www.wowhead.com/npc=234621
local renzi = point(.428, .502, 237649, npcNames[237649][1], npcNames[237649][2])
local angelo = point(.258, .381, 234776, npcNames[234776][1], npcNames[234776][2])
local scrap = step("Unlock S.C.R.A.P. jobs", "GUIDE_UNDERMINE_UNLOCK_S_C_R_P_JOBS",
    atlas.localizedField("GUIDE_UNDERMINE_UNLOCK_S_C_R_P_JOBS_TEXT"),
    atlas.localeText("enUS", "GUIDE_UNDERMINE_UNLOCK_S_C_R_P_JOBS_TEXT"), 86935)
local dig = step("Work a scrap heap", "GUIDE_UNDERMINE_WORK_SCRAP_HEAP",
    atlas.localizedField("GUIDE_UNDERMINE_WORK_SCRAP_HEAP_TEXT"),
    atlas.localeText("enUS", "GUIDE_UNDERMINE_WORK_SCRAP_HEAP_TEXT"))
register(2288, 466020, { renzi, angelo }, arrival, scrap, dig,
    step("Trade cans for a Sifted Pile", "GUIDE_UNDERMINE_TRADE_CANS_SIFTED_PILE",
        atlas.localizedField("GUIDE_2288_TRADE_CANS_SIFTED_PILE_TEXT"),
        atlas.localeText("enUS", "GUIDE_2288_TRADE_CANS_SIFTED_PILE_TEXT")))
register(2291, 466026, { renzi }, arrival, scrap, dig,
    step("Unearth Gallagio Garbage", "GUIDE_UNDERMINE_UNEARTH_GALLAGIO_GARBAGE",
        atlas.localizedField("GUIDE_2291_UNEARTH_GALLAGIO_GARBAGE_TEXT"),
        atlas.localeText("enUS", "GUIDE_2291_UNEARTH_GALLAGIO_GARBAGE_TEXT")))

-- https://www.wowhead.com/item=229955
-- https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/db/10-the-war-within/undermine/rares/darkfuse_precipitant.yml
local station = point(.406, .918, 231329, npcNames[231329][1], npcNames[231329][2])
register(2293, 466027, { letter, sitch, hatch, station, cartelAgent(2293) }, arrival,
    step("Join another player’s summon", "GUIDE_UNDERMINE_JOIN_ANOTHER_PLAYERS_SUMMON",
        atlas.localizedField("GUIDE_2293_JOIN_ANOTHER_PLAYERS_SUMMON_TEXT"),
        atlas.localeText("enUS", "GUIDE_2293_JOIN_ANOTHER_PLAYERS_SUMMON_TEXT")),
    darkfuse, research,
    step("Start your own event", "GUIDE_UNDERMINE_START_OWN_EVENT",
        atlas.localizedField("GUIDE_2293_START_OWN_EVENT_TEXT"),
        atlas.localeText("enUS", "GUIDE_2293_START_OWN_EVENT_TEXT")),
    step("Defeat the rare", "GUIDE_UNDERMINE_DEFEAT_RARE",
        atlas.localizedField("GUIDE_2293_DEFEAT_RARE_TEXT"),
        atlas.localeText("enUS", "GUIDE_2293_DEFEAT_RARE_TEXT")))

-- https://www.wowhead.com/guide/the-war-within/patch-11-1-d-r-i-v-e-guide
local gas = point(.426, .512, 225531, npcNames[225531][1], npcNames[225531][2])
local nanny = point(.374, .488, 227210, npcNames[227210][1], npcNames[227210][2])
local smaks = point(.436, .508, 231409, npcNames[231409][1], npcNames[231409][2])
register(2303, 466021, { gas, nanny, smaks }, arrival,
    step("Unlock the G-99 Breakneck", "GUIDE_UNDERMINE_UNLOCK_G_99_BREAKNECK",
        atlas.localizedField("GUIDE_2303_UNLOCK_G_99_BREAKNECK_TEXT"),
        atlas.localeText("enUS", "GUIDE_2303_UNLOCK_G_99_BREAKNECK_TEXT"), 86618),
    step("Unlock bonus rewards", "GUIDE_UNDERMINE_UNLOCK_BONUS_REWARDS",
        atlas.localizedField("GUIDE_2303_UNLOCK_BONUS_REWARDS_TEXT"),
        atlas.localeText("enUS", "GUIDE_2303_UNLOCK_BONUS_REWARDS_TEXT")),
    step("Finish a delivery streak", "GUIDE_UNDERMINE_FINISH_DELIVERY_STREAK",
        atlas.localizedField("GUIDE_2303_FINISH_DELIVERY_STREAK_TEXT"),
        atlas.localeText("enUS", "GUIDE_2303_FINISH_DELIVERY_STREAK_TEXT")))
