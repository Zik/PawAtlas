local _, atlas = ...
local npcNames = atlas.referenceNames.npc

-- https://www.method.gg/guides/mounts/spirit-of-tokjara-mount-guide
-- https://www.wowhead.com/quest=96267/ancestral-gems
-- https://www.wowhead.com/quest=96276/dark-charms
-- https://www.wowhead.com/quest=96273/a-balance-paid-in-blood
-- https://www.wowhead.com/quest=96275/wading-in
-- https://www.wowhead.com/quest=96271/cursed-existence
-- https://www.wowhead.com/quest=96305/the-innocent-essence
local places = {
    [2512] = atlas.sourceUiMaps[2512],
    [2509] = atlas.sourceUiMaps[2509],
    [2613] = atlas.sourceUiMaps[2613],
    [2636] = atlas.sourceUiMaps[2636],
    [2638] = atlas.sourceUiMaps[2638],
}

local function marker(points, x, y, name, english, npc, map)
    map = map or 2509
    points[#points + 1] = {
        map = map, x = x, y = y, place = places[map][1], englishPlace = places[map][2],
        boss = name, englishBoss = english, npc = npc, npcName = npc and name, englishNpcName = npc and english,
    }
    return ("{%s:%d}"):format(npc and "npc" or "point", #points)
end

do
    local points, sections = {}, {}
    local function route(name, english, locations)
        local tags = {}
        for i, pair in ipairs(locations) do
            tags[i] = marker(points, pair[1], pair[2], name, english)
        end
        return table.concat(tags, "  ")
    end
    -- Only the six story quests count. The repeatable quests with identical titles use other IDs.
    local function day(id, key, titleKey, text, englishText)
        sections[#sections + 1] = {
            key = key, title = atlas.localizedField(titleKey), englishTitle = atlas.localeText("enUS", titleKey), text = text, englishText = englishText,
            completionFlag = { id = id }, account = false, liveProgress = true,
        }
    end
    local giver = marker(points, .506, .638, npcNames[264611][1], npcNames[264611][2], 264611)
    local west = marker(points, .397, .4819, atlas.localizedField("GUIDE_ATAL_UTEK_WESTERN_VAULT_ENTRANCE"), atlas.localeText("enUS", "GUIDE_ATAL_UTEK_WESTERN_VAULT_ENTRANCE"))
    local east = marker(points, .5483, .4811, atlas.localizedField("GUIDE_ATAL_UTEK_MAUSOLEUM_ENTRANCE"), atlas.localeText("enUS", "GUIDE_ATAL_UTEK_MAUSOLEUM_ENTRANCE"))
    day(96267, "Day 1. Gems in the vaults", "GUIDE_ATAL_UTEK_DAY_1_GEMS_VAULTS",
        atlas.localizedField("GUIDE_ATAL_UTEK_DAY_1_GEMS_VAULTS_TEXT"):format(giver, west, east),
        atlas.localeText("enUS", "GUIDE_ATAL_UTEK_DAY_1_GEMS_VAULTS_TEXT"):format(giver, west, east))
    local charms = route(atlas.localizedField("GUIDE_ATAL_UTEK_DARK_CHARM"), atlas.localeText("enUS", "GUIDE_ATAL_UTEK_DARK_CHARM"), {
        { .4441, .4866 }, { .4502, .4658 }, { .4548, .4422 }, { .4439, .4332 }, { .4242, .4601 },
        { .3965, .4899 }, { .3948, .4635 }, { .3944, .4314 }, { .3932, .4167 }, { .4251, .3682 },
        { .4121, .3386 }, { .4388, .3336 }, { .4464, .3556 }, { .454, .3698 }, { .493, .288 },
        { .4955, .3014 }, { .5257, .2834 }, { .5668, .2841 }, { .4983, .1998 }, { .4909, .175 },
    })
    day(96276, "Day 2. Finding the charms", "GUIDE_ATAL_UTEK_DAY_2_FINDING_CHARMS",
        atlas.localizedField("GUIDE_ATAL_UTEK_DAY_2_FINDING_CHARMS_TEXT"):format(charms),
        atlas.localeText("enUS", "GUIDE_ATAL_UTEK_DAY_2_FINDING_CHARMS_TEXT"):format(charms))
    day(96273, "Day 3. Children of Ula'tek", "GUIDE_ATAL_UTEK_DAY_3_CHILDREN_ULATEK",
        atlas.localizedField("GUIDE_ATAL_UTEK_DAY_3_CHILDREN_ULATEK_TEXT"),
        atlas.localeText("enUS", "GUIDE_ATAL_UTEK_DAY_3_CHILDREN_ULATEK_TEXT"))
    local pools = route(atlas.localizedField("GUIDE_ATAL_UTEK_SPIRIT_GUARDIAN_SITE"), atlas.localeText("enUS", "GUIDE_ATAL_UTEK_SPIRIT_GUARDIAN_SITE"), {
        { .4224, .5358 }, { .471, .4938 }, { .5228, .5361 }, { .4721, .437 },
        { .4635, .3283 }, { .4214, .2621 }, { .4463, .2443 }, { .5238, .1803 },
    })
    day(96275, "Day 4. Eight guardians", "GUIDE_ATAL_UTEK_DAY_4_EIGHT_GUARDIANS",
        atlas.localizedField("GUIDE_ATAL_UTEK_DAY_4_EIGHT_GUARDIANS_TEXT"):format(pools),
        atlas.localeText("enUS", "GUIDE_ATAL_UTEK_DAY_4_EIGHT_GUARDIANS_TEXT"):format(pools))
    local targets = table.concat({
        marker(points, .582, .461, npcNames[262772][1], npcNames[262772][2], 262772),
        marker(points, .544, .176, npcNames[264377][1], npcNames[264377][2], 264377),
        marker(points, .456, .024, npcNames[264351][1], npcNames[264351][2], 264351),
        marker(points, .426, .106, npcNames[264392][1], npcNames[264392][2], 264392),
        marker(points, .377, .307, npcNames[264393][1], npcNames[264393][2], 264393),
    }, "\n")
    day(96271, "Day 5. Servants of Nek'zali", "GUIDE_ATAL_UTEK_DAY_5_SERVANTS_NEKZALI",
        atlas.localizedField("GUIDE_ATAL_UTEK_DAY_5_SERVANTS_NEKZALI_TEXT"):format(targets),
        atlas.localeText("enUS", "GUIDE_ATAL_UTEK_DAY_5_SERVANTS_NEKZALI_TEXT"):format(targets))
    day(96305, "Day 6. The venom geyser", "GUIDE_ATAL_UTEK_DAY_6_VENOM_GEYSER",
        atlas.localizedField("GUIDE_ATAL_UTEK_DAY_6_VENOM_GEYSER_TEXT"):format(giver),
        atlas.localeText("enUS", "GUIDE_ATAL_UTEK_DAY_6_VENOM_GEYSER_TEXT"):format(giver))
    atlas.mountGuides[2980] = { spell = 1292668, points = points, sections = sections }
end

-- https://www.method.gg/guides/mounts/assault-the-vault-meta-achievement-venomous-coiler-mount-guide
-- https://www.method.gg/guides/the-honored-dead-wow-midnight-achievement-guide
-- https://www.wowhead.com/achievement=62600/ritual-behavior
-- https://www.wowhead.com/achievement=62601/soft-underbelly
-- https://www.wowhead.com/news/find-treasures-to-unlock-new-powers-in-the-altar-of-corrosion-382447
-- https://www.wowhead.com/item=280005/dispelling-charm
-- https://www.method.gg/guides/where-to-find-all-of-the-discoveries-for-the-altar-of-corrosion-in-wow-midnight
do
    local points, sections = {}, {}
    local function spot(x, y, name, english, map)
        return marker(points, x, y, name, english, nil, map)
    end
    local function goal(id, key, titleKey, text, englishText)
        sections[#sections + 1] = {
            key = key, title = atlas.localizedField(titleKey), englishTitle = atlas.localeText("enUS", titleKey), completionAchievement = id,
            text = ("{achievement:%d}\n%s"):format(id, text),
            englishText = ("{achievement:%d}\n%s"):format(id, englishText),
        }
    end
    local entry = spot(.454, .649, atlas.localizedField("GUIDE_ATAL_UTEK_VAULTS_ATALUTEK_ENTRANCE"), atlas.localeText("enUS", "GUIDE_ATAL_UTEK_VAULTS_ATALUTEK_ENTRANCE"), 2512)
    goal(63598, "Complete 12 patrols", "GUIDE_ATAL_UTEK_COMPLETE_12_PATROLS",
        atlas.localizedField("GUIDE_ATAL_UTEK_TEXT_EARN_ITEM_276801_ACHIEVEMENT_63630_ENTER_VAULTS"):format(entry),
        atlas.localeText("enUS", "GUIDE_ATAL_UTEK_TEXT_EARN_ITEM_276801_ACHIEVEMENT_63630_ENTER_VAULTS"):format(entry))
    goal(63600, "Six Temple Strikes", "GUIDE_ATAL_UTEK_SIX_TEMPLE_STRIKES",
        atlas.localizedField("GUIDE_ATAL_UTEK_TEXT_SNAKE_HEAD_MARKS_ACTIVE_TEMPLE_STRIKE_FINISH"),
        atlas.localeText("enUS", "GUIDE_ATAL_UTEK_TEXT_SNAKE_HEAD_MARKS_ACTIVE_TEMPLE_STRIKE_FINISH"))
    goal(62649, "Find the large blue orb", "GUIDE_ATAL_UTEK_FIND_LARGE_BLUE_ORB",
        atlas.localizedField("GUIDE_ATAL_UTEK_TEXT_DURING_PURIFYING_EARTH_SKY_USE_SHRINE_SKY"),
        atlas.localeText("enUS", "GUIDE_ATAL_UTEK_TEXT_DURING_PURIFYING_EARTH_SKY_USE_SHRINE_SKY"))
    local tunnel = spot(.4723, .0813, atlas.localizedField("GUIDE_ATAL_UTEK_UNDERBELLY_ENTRANCE"), atlas.localeText("enUS", "GUIDE_ATAL_UTEK_UNDERBELLY_ENTRANCE"))
    local enemies = {
        marker(points, .429, .713, npcNames[263851][1], npcNames[263851][2], 263851, 2613),
        marker(points, .39, .291, npcNames[263456][1], npcNames[263456][2], 263456, 2613),
        marker(points, .491, .413, npcNames[263322][1], npcNames[263322][2], 263322, 2613),
        marker(points, .504, .222, npcNames[263371][1], npcNames[263371][2], 263371, 2613),
        marker(points, .628, .383, npcNames[263335][1], npcNames[263335][2], 263335, 2613),
    }
    goal(62601, "Five Underbelly targets", "GUIDE_ATAL_UTEK_FIVE_UNDERBELLY_TARGETS",
        atlas.localizedField("GUIDE_ATAL_UTEK_TEXT_ENTER_UNDERBELLY_TWO_ENEMIES_APPEAR_OUTSIDE_EVENT"):format(tunnel, table.concat(enemies, "\n", 1, 2), table.concat(enemies, "\n", 3)),
        atlas.localeText("enUS", "GUIDE_ATAL_UTEK_TEXT_ENTER_UNDERBELLY_TWO_ENEMIES_APPEAR_OUTSIDE_EVENT"):format(tunnel, table.concat(enemies, "\n", 1, 2), table.concat(enemies, "\n", 3)))
    goal(63599, "Starting an Incursion", "GUIDE_ATAL_UTEK_STARTING_INCURSION",
        atlas.localizedField("GUIDE_ATAL_UTEK_TEXT_WHEN_INCURSION_ANNOUNCED_FINISH_ACTIVE_STRIKE_START"),
        atlas.localeText("enUS", "GUIDE_ATAL_UTEK_TEXT_WHEN_INCURSION_ANNOUNCED_FINISH_ACTIVE_STRIKE_START"))
    goal(62604, "Dance at three shrines", "GUIDE_ATAL_UTEK_DANCE_THREE_SHRINES",
        atlas.localizedField("GUIDE_ATAL_UTEK_TEXT_DURING_CACHE_THREE_STAND_INSIDE_CIRCLE_AROUND"),
        atlas.localeText("enUS", "GUIDE_ATAL_UTEK_TEXT_DURING_CACHE_THREE_STAND_INSIDE_CIRCLE_AROUND"))
    local altar = spot(.4722, .5442, atlas.localizedField("GUIDE_ATAL_UTEK_RITUAL_ALTAR"), atlas.localeText("enUS", "GUIDE_ATAL_UTEK_RITUAL_ALTAR"))
    local egg = spot(.394, .482, atlas.localizedField("GUIDE_ATAL_UTEK_PETRIFIED_EGG"), atlas.localeText("enUS", "GUIDE_ATAL_UTEK_PETRIFIED_EGG"))
    local ooze = spot(.462, .479, atlas.localizedField("GUIDE_ATAL_UTEK_VENOMOUS_OOZE"), atlas.localeText("enUS", "GUIDE_ATAL_UTEK_VENOMOUS_OOZE"))
    local urn = spot(.503, .559, atlas.localizedField("GUIDE_ATAL_UTEK_SPIRIT_URN"), atlas.localeText("enUS", "GUIDE_ATAL_UTEK_SPIRIT_URN"))
    goal(62600, "Three ritual offerings", "GUIDE_ATAL_UTEK_THREE_RITUAL_OFFERINGS",
        atlas.localizedField("GUIDE_ATAL_UTEK_TEXT_DURING_SUMMONING_RITUAL_BRING_ONE_EACH_OFFERING"):format(altar, egg, ooze, urn),
        atlas.localeText("enUS", "GUIDE_ATAL_UTEK_TEXT_DURING_SUMMONING_RITUAL_BRING_ONE_EACH_OFFERING"):format(altar, egg, ooze, urn))
    goal(63601, "When Ancient Foes appear", "GUIDE_ATAL_UTEK_WHEN_ANCIENT_FOES_APPEAR",
        atlas.localizedField("GUIDE_ATAL_UTEK_TEXT_STAY_EVENT_SITE_AFTER_SUCCESSFUL_INCURSION_ONE"),
        atlas.localeText("enUS", "GUIDE_ATAL_UTEK_TEXT_STAY_EVENT_SITE_AFTER_SUCCESSFUL_INCURSION_ONE"))
    local mausoleum = spot(.5483, .4811, atlas.localizedField("GUIDE_ATAL_UTEK_MAUSOLEUM_ENTRANCE"), atlas.localeText("enUS", "GUIDE_ATAL_UTEK_MAUSOLEUM_ENTRANCE"))
    local west = spot(.397, .4819, atlas.localizedField("GUIDE_ATAL_UTEK_WESTERN_VAULT_ENTRANCE"), atlas.localeText("enUS", "GUIDE_ATAL_UTEK_WESTERN_VAULT_ENTRANCE"))
    local ru, en = {}, {}
    local function inscription(name, english, x, y, map, door)
        local link = (door and door .. " / " or "") .. spot(x, y, name, english, map)
        ru[#ru + 1] = name .. " " .. link
        en[#en + 1] = english .. " " .. link
    end
    inscription(atlas.localizedField("GUIDE_ATAL_UTEK_FAILURE"), atlas.localeText("enUS", "GUIDE_ATAL_UTEK_FAILURE"), .4584, .6186)
    inscription(atlas.localizedField("GUIDE_ATAL_UTEK_DAUGHTER"), atlas.localeText("enUS", "GUIDE_ATAL_UTEK_DAUGHTER"), .4946, .5665)
    inscription(atlas.localizedField("GUIDE_ATAL_UTEK_PARENTS"), atlas.localeText("enUS", "GUIDE_ATAL_UTEK_PARENTS"), .1455, .6393, 2638, mausoleum)
    inscription(atlas.localizedField("GUIDE_ATAL_UTEK_LOVER"), atlas.localeText("enUS", "GUIDE_ATAL_UTEK_LOVER"), .5216, .453)
    inscription(atlas.localizedField("GUIDE_ATAL_UTEK_DREAM"), atlas.localeText("enUS", "GUIDE_ATAL_UTEK_DREAM"), .5563, .4047)
    inscription(atlas.localizedField("GUIDE_ATAL_UTEK_CAPTAIN"), atlas.localeText("enUS", "GUIDE_ATAL_UTEK_CAPTAIN"), .5293, .3392)
    inscription(atlas.localizedField("GUIDE_ATAL_UTEK_SHIELD_BEARER"), atlas.localeText("enUS", "GUIDE_ATAL_UTEK_SHIELD_BEARER"), .5644, .2302)
    inscription(atlas.localizedField("GUIDE_ATAL_UTEK_SISTER"), atlas.localeText("enUS", "GUIDE_ATAL_UTEK_SISTER"), .4678, .0774)
    inscription(atlas.localizedField("GUIDE_ATAL_UTEK_FATHER"), atlas.localeText("enUS", "GUIDE_ATAL_UTEK_FATHER"), .4724, .2892)
    inscription(atlas.localizedField("GUIDE_ATAL_UTEK_STRANGER"), atlas.localeText("enUS", "GUIDE_ATAL_UTEK_STRANGER"), .4265, .3292)
    inscription(atlas.localizedField("GUIDE_ATAL_UTEK_SONS"), atlas.localeText("enUS", "GUIDE_ATAL_UTEK_SONS"), .4283, .3993)
    inscription(atlas.localizedField("GUIDE_ATAL_UTEK_COMRADES"), atlas.localeText("enUS", "GUIDE_ATAL_UTEK_COMRADES"), .7701, .3687, 2636, west)
    goal(63610, "Route for all 12 inscriptions", "GUIDE_ATAL_UTEK_ROUTE_12_INSCRIPTIONS",
        atlas.localizedField("GUIDE_ATAL_UTEK_TEXT_READ_12_INSCRIPTIONS_TWO_SIDE_VAULTS_FIRST"):format(table.concat(ru, "\n")),
        atlas.localeText("enUS", "GUIDE_ATAL_UTEK_TEXT_READ_12_INSCRIPTIONS_TWO_SIDE_VAULTS_FIRST"):format(table.concat(en, "\n")))
    local keeper = marker(points, .51, .626, npcNames[262880][1], npcNames[262880][2], 262880)
    local gem = spot(.48, .519, atlas.localizedField("GUIDE_ATAL_UTEK_FAINTLY_GLOWING_GEM"), atlas.localeText("enUS", "GUIDE_ATAL_UTEK_FAINTLY_GLOWING_GEM"))
    local spirit = marker(points, .4808, .7269, npcNames[263253][1], npcNames[263253][2], 263253, 2636)
    local shelf = spot(.3673, .2473, atlas.localizedField("GUIDE_ATAL_UTEK_JINTALS_RELIQUARY"), atlas.localeText("enUS", "GUIDE_ATAL_UTEK_JINTALS_RELIQUARY"), 2638)
    local feather = spot(.4846, .258, atlas.localizedField("GUIDE_ATAL_UTEK_FEATHER_TOKJARA"), atlas.localeText("enUS", "GUIDE_ATAL_UTEK_FEATHER_TOKJARA"))
    local eye = spot(.6852, .1586, atlas.localizedField("GUIDE_ATAL_UTEK_EYE_SZARITH"), atlas.localeText("enUS", "GUIDE_ATAL_UTEK_EYE_SZARITH"), 2613)
    local chests = table.concat({
        spot(.5251, .5385, atlas.localizedField("GUIDE_ATAL_UTEK_VENOM_WORN_COFFER"), atlas.localeText("enUS", "GUIDE_ATAL_UTEK_VENOM_WORN_COFFER")),
        spot(.4196, .5358, atlas.localizedField("GUIDE_ATAL_UTEK_VENOM_WORN_COFFER"), atlas.localeText("enUS", "GUIDE_ATAL_UTEK_VENOM_WORN_COFFER")),
        spot(.4748, .3759, atlas.localizedField("GUIDE_ATAL_UTEK_VENOM_WORN_COFFER"), atlas.localeText("enUS", "GUIDE_ATAL_UTEK_VENOM_WORN_COFFER")),
        spot(.5369, .1818, atlas.localizedField("GUIDE_ATAL_UTEK_VENOM_WORN_COFFER"), atlas.localeText("enUS", "GUIDE_ATAL_UTEK_VENOM_WORN_COFFER")),
        spot(.4251, .1201, atlas.localizedField("GUIDE_ATAL_UTEK_VENOM_WORN_COFFER"), atlas.localeText("enUS", "GUIDE_ATAL_UTEK_VENOM_WORN_COFFER")),
    }, "  ")
    goal(63636, "Four altar relics", "GUIDE_ATAL_UTEK_FOUR_ALTAR_RELICS",
        atlas.localizedField("GUIDE_ATAL_UTEK_TEXT_FIND_ALTAR_AMANI_CAMP_SPEND_CURRENCY_3448"):format(keeper, gem, west, spirit, mausoleum, shelf, chests, tunnel, eye, feather),
        atlas.localeText("enUS", "GUIDE_ATAL_UTEK_TEXT_FIND_ALTAR_AMANI_CAMP_SPEND_CURRENCY_3448"):format(keeper, gem, west, spirit, mausoleum, shelf, chests, tunnel, eye, feather))
    atlas.mountGuides[3062] = { spell = 1300777, points = points, sections = sections }
end
