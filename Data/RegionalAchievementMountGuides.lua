local _, atlas = ...

local function shortGuide(spell, section, points)
    section.key = "Getting started"
    section.title, section.englishTitle = atlas.localizedField("GUIDE_TITLE_GETTING_STARTED"), atlas.localeText("enUS", "GUIDE_TITLE_GETTING_STARTED")
    section.liveProgress = true
    return { spell = spell, points = points, sections = { section } }
end

local function pathfinderStart(spell, text, englishText, alliance, horde)
    local function route(first, last, completion)
        return shortGuide(spell, { completionStep = completion, searchText = atlas.fieldAlias(text, englishText),
            text = text:format(first, last), englishText = englishText:format(first, last) })
    end
    local function quest(id) return "{quest:" .. id .. "}" end
    local function both(index)
        return "{side:Alliance} " .. quest(alliance[index]) .. " / {side:Horde} " .. quest(horde[index])
    end
    local guide = route(both(1), both(2), { alliance[2], horde[2] })
    guide.byFaction = {
        Alliance = route(quest(alliance[1]), quest(alliance[2]), alliance[2]),
        Horde = route(quest(horde[1]), quest(horde[2]), horde[2]),
    }
    return guide
end

-- https://www.wowhead.com/guide/midnight/naigtal-val-zones-heroic-world-tier
-- https://worldofwarcraft.blizzard.com/en-us/news/24244888
local function showdown(spell, achievement, text, englishText)
    return shortGuide(spell, { completionAchievement = achievement,
        text = atlas.localizedField("GUIDE_REGIONAL_ACHIEVEMENT_TEXT_START_QUEST_96048_ZONE_2393_POINT_1", text, englishText),
        englishText = atlas.localeText("enUS", "GUIDE_REGIONAL_ACHIEVEMENT_TEXT_START_QUEST_96048_ZONE_2393_POINT_1"):format(englishText),
    }, {
        { map = 2393, x = .476, y = .510, questID = 96048 },
        { map = 2405, x = .514, y = .713, boss = atlas.localizedField("GUIDE_REGIONAL_ACHIEVEMENT_PORTAL"), englishBoss = atlas.localeText("enUS", "GUIDE_REGIONAL_ACHIEVEMENT_PORTAL") },
    })
end

-- https://www.wowhead.com/guide/tanaan-jungle
atlas.mountGuides[772] = pathfinderStart(191633,
    atlas.localizedField("GUIDE_772_TEXT_PICK_LEVEL_3_GARRISON_BUILD_SHIPYARD_FOLLOW"),
    atlas.localeText("enUS", "GUIDE_772_TEXT_PICK_LEVEL_3_GARRISON_BUILD_SHIPYARD_FOLLOW"),
    { 38253, 38446 }, { 38567, 38001 })
-- https://warcraft.wiki.gg/wiki/Mechagon_storyline
atlas.mountGuides[1224] = pathfinderStart(290328,
    atlas.localizedField("GUIDE_1224_TEXT_START_ZONE_1355_UNLOCK_WORLD_QUESTS_THERE"),
    atlas.localeText("enUS", "GUIDE_1224_TEXT_START_ZONE_1355_UNLOCK_WORLD_QUESTS_THERE"),
    { 56031, 54088 }, { 56030, 55646 })
-- https://www.wowhead.com/achievement=62385/staring-into-the-void
atlas.mountGuides[2829] = shortGuide(1266703, { completionAchievement = 62385,
    text = atlas.localizedField("GUIDE_2829_TEXT_UNLOCK_RESEARCH_CONSOLE_ZONE_2405_POINT_1"),
    englishText = atlas.localeText("enUS", "GUIDE_2829_TEXT_UNLOCK_RESEARCH_CONSOLE_ZONE_2405_POINT_1") },
    { { map = 2405, x = .526, y = .728, boss = atlas.localizedField("GUIDE_REGIONAL_ACHIEVEMENT_RESEARCH_CONSOLE"), englishBoss = atlas.localeText("enUS", "GUIDE_REGIONAL_ACHIEVEMENT_RESEARCH_CONSOLE") } })
atlas.mountGuides[2988] = showdown(1294648, 62873, atlas.localizedField("GUIDE_2988_TEXT_ENTER_WHILE_ZONE_2599_ACTIVE_ALTERNATES_WEEKLY"),
    atlas.localeText("enUS", "GUIDE_2988_TEXT_ENTER_WHILE_ZONE_2599_ACTIVE_ALTERNATES_WEEKLY"))
atlas.mountGuides[2990] = showdown(1294663, 62874, atlas.localizedField("GUIDE_2990_TEXT_ENTER_WHILE_ZONE_2600_ACTIVE_ALTERNATES_WEEKLY"),
    atlas.localeText("enUS", "GUIDE_2990_TEXT_ENTER_WHILE_ZONE_2600_ACTIVE_ALTERNATES_WEEKLY"))
-- https://www.icy-veins.com/wow/aztarec-delve-guide
-- https://warcraft.wiki.gg/wiki/Venomfall_Deeps and https://www.wowhead.com/achievement=62895
atlas.mountGuides[3029] = shortGuide(1297404, { completionAchievement = 63333,
    text = atlas.localizedField("GUIDE_3029_TEXT_UNLOCK_TIER_EARNING_ACHIEVEMENT_62895_LEAST_ONE"),
    englishText = atlas.localeText("enUS", "GUIDE_3029_TEXT_UNLOCK_TIER_EARNING_ACHIEVEMENT_62895_LEAST_ONE") },
    { { map = 2512, x = .512, y = .310, boss = atlas.localizedField("GUIDE_SHARED_LAIR_ENTRANCE"), englishBoss = atlas.localeText("enUS", "GUIDE_SHARED_LAIR_ENTRANCE") } })
atlas.mountGuides[3033] = showdown(1297427, 63264, atlas.localizedField("GUIDE_3033_TEXT_SELECT_HEROIC_PORTAL_NEED_ZONE_2599_ZONE"),
    atlas.localeText("enUS", "GUIDE_3033_TEXT_SELECT_HEROIC_PORTAL_NEED_ZONE_2599_ZONE"))
-- https://worldofwarcraft.blizzard.com/en-us/news/24307306
-- https://www.wowhead.com/guide/midnight/delves/labyrinth-of-kindojan-megadelve-nemesis-rewards
atlas.mountGuides[3144] = shortGuide(1314715, { completionAchievement = 63715,
    text = atlas.localizedField("GUIDE_3144_TEXT_PICK_QUEST_98831_ZONE_2512_DURING_QUEST"),
    englishText = atlas.localeText("enUS", "GUIDE_3144_TEXT_PICK_QUEST_98831_ZONE_2512_DURING_QUEST") })
