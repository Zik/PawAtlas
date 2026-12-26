-- Run from the repository root: lua5.1 tools/test_journal_sources.lua
assert(_VERSION == "Lua 5.1", "This test requires Lua 5.1")

local function equal(actual, expected, scenario)
    assert(actual == expected, ("%s: expected %s, got %s"):format(scenario, tostring(expected), tostring(actual)))
end

local atlas = { mounts = {}, rares = {} }
local language = "ruRU"
local journalEvents, searchEvents
function GetLocale() return language end
function atlas.getLocale() return language end
function GetTime() return 0 end
function CreateFrame()
    return {
        RegisterEvent = function(self, event)
            self[event] = true
            if event == "NEW_MOUNT_ADDED" then journalEvents = self end
            if event == "SPELL_DATA_LOAD_RESULT" then searchEvents = self end
        end,
        SetScript = function(self, script, callback) self[script] = callback end,
    }
end
local function journalEvent(event, ...)
    assert(journalEvents[event], "journal event is registered: " .. event)
    journalEvents:OnEvent(event, ...)
end
dofile("tools/test_locale_fixture.lua")(atlas)
assert(loadfile("Data/JournalData.lua"))("PawAtlas", atlas)
assert(loadfile("Data/ReferenceNames.lua"))("PawAtlas", atlas)
assert(loadfile("Data/QuestNames.lua"))("PawAtlas", atlas)
assert(loadfile("Data/QuestSources.lua"))("PawAtlas", atlas)
assert(loadfile("Data/RegionalAchievementMountGuides.lua"))("PawAtlas", atlas)
assert(loadfile("Data/SilverwindMountGuide.lua"))("PawAtlas", atlas)
assert(loadfile("Data/MidnightTreasureMountGuides.lua"))("PawAtlas", atlas)
assert(loadfile("Data/AtalUtekMountGuides.lua"))("PawAtlas", atlas)
assert(loadfile("Data/FalcosaurMountGuides.lua"))("PawAtlas", atlas)
assert(loadfile("Data/GarrisonStablesMountGuides.lua"))("PawAtlas", atlas)
assert(loadfile("Data/CovenantMountGuides.lua"))("PawAtlas", atlas)
assert(loadfile("Data/SecretMountGuides.lua"))("PawAtlas", atlas)
assert(loadfile("Data/LootSources.lua"))("PawAtlas", atlas)
assert(loadfile("Data/LegacyMountGuides.lua"))("PawAtlas", atlas)
assert(loadfile("Data/Respawns.lua"))("PawAtlas", atlas)
assert(loadfile("Data/Expansions.lua"))("PawAtlas", atlas)
assert(loadfile("Data/Mounts.lua"))("PawAtlas", atlas)
do
    local rare = { kind = "Рарка", expansion = "Midnight", key = "rare" }
    local unrelated = { expansion = "Legion", key = "midnight" }
    local midnight = { id = 875, expansion = atlas.mountExpansions[875], journalName = atlas.englishNames[875] }
    equal(midnight.expansion, "Legion", "Midnight the mount belongs to Legion")
    assert(atlas.matchesMountSearch(midnight, atlas.searchQuery(" MIDNIGHT ")))
    assert(not atlas.matchesMountSearch(midnight, atlas.searchQuery("миднайт")))
    midnight.journalName = "Полночь"
    assert(not atlas.matchesMountSearch(midnight, atlas.searchQuery("midnight")))
    assert(not atlas.matchesMountSearch({ name = "Midnight Runner", expansion = "Legion" }, atlas.searchQuery("midnight")))
    for _, id in ipairs({ 3161, 3162, 3163, 3164, 3172, 3176 }) do
        equal(atlas.mountExpansions[id], "Midnight", "12.1.7 expansion for mount " .. id)
    end
    for _, text in ipairs({ "midnight", "MIDNIGHT", "миднайт", " МИДНАЙТ ", "МиДнАйТ" }) do
        local query = atlas.searchQuery(text)
        assert(atlas.matchesMountSearch(rare, query) and not atlas.matchesMountSearch(unrelated, query))
    end
    local remix = { expansion = "Legion", availability = { event = "WoW Remix: Legion" }, key = "" }
    assert(atlas.matchesMountSearch(remix, atlas.searchQuery("легион ремикс")))
    assert(not atlas.matchesMountSearch(remix, atlas.searchQuery("легион")))
    assert(atlas.matchesMountSearch(unrelated, atlas.searchQuery("midn")))
    equal(atlas.searchKey("ЧЁРНЫЙ"), "черный", "uppercase Cyrillic normalizes to a readable search key")
    local talbuk = { expansion = "BurningCrusade", key = atlas.searchKey("Белый боевой талбук") }
    for _, text in ipairs({ "burning", "burning c", "crus", "берн", "талбук tbc", "белый   талбук", "талбук белый", "БеЛыЙ TbC" }) do
        assert(atlas.matchesMountSearch(talbuk, atlas.searchQuery(text)), text)
    end
    assert(not atlas.matchesMountSearch(talbuk, atlas.searchQuery("burning дракон")))
    assert(atlas.matchesMountSearch({ expansion = "Classic", key = "burning steppes" }, atlas.searchQuery("burning")))
    assert(atlas.matchesMountSearch(rare, atlas.searchQuery("vbl")))
end
for _, mountID in ipairs({ 538, 539, 540 }) do
    local container = assert(atlas.mountRewardContainerRewards[mountID], "Primal Raptor source must identify its opening container")
    equal(container.item, 94296, "Primal Raptor uses the Cracked Primal Egg container")
    equal(container.contentsRate, 3, "Each Primal Raptor has an estimated one-in-three chance per opened egg")
    equal(atlas.attemptStages[mountID].item.rate, 100, "The chance to loot the egg is separate from its contents")
    equal(#container.mountIDs, 3, "Cracked Primal Egg has three documented mount outcomes")
    assert(container.text:find("динозавров", 1, true) and container.text:find("трёх древних ящеров", 1, true),
        "the shared hint covers both the drop and the three possible outcomes")
    for index, outcomeID in ipairs({ 538, 539, 540 }) do
        equal(container.mountIDs[index], outcomeID, "container outcome IDs are stable and ordered")
    end
end
equal(atlas.mountRewardContainerRewards[538], atlas.mountRewardContainerRewards[539], "container metadata is shared across the three outcomes")
equal(atlas.mountRewardContainerRewards[539], atlas.mountRewardContainerRewards[540], "container metadata is shared across the three outcomes")
for _, route in ipairs({ { 16, 260916, 268730, 2500 }, { 1407, 181818, 184104, 500 }, { 1449, 186489, 187181, 100 } }) do
    local id, reward, egg, rate = unpack(route)
    local grant, stages = atlas.guaranteedRewards[id], atlas.attemptStages[id]
    equal(grant.item, reward, "the guarantee is for the mount item")
    equal(grant.method, "egg", "the guarantee requires hatching the egg")
    equal(grant.rate, 1, "hatching the egg guarantees this mount")
    equal(grant.reagent.item, egg, "the guarantee names the correct prerequisite")
    equal(atlas.lootItems[id].basis, "egg", "the card identifies the incubation stage")
    equal(stages.item.item, egg, "the tracked attempt still targets the egg")
    equal(stages.item.rate, rate, "getting the egg keeps its own drop estimate")
end
do
    local lasso, stage = atlas.guaranteedRewards[1311], atlas.attemptStages[1311]
    equal(lasso.item, 174752, "using the lasso guarantees the mount item")
    equal(lasso.rate, 1, "successful capture is deterministic")
    equal(lasso.reagent.item, stage.item.item, "the guaranteed route uses the tracked lasso")
    equal(stage.item.rate, 100, "the rate of looting the lasso is kept separate")
end
atlas.collectionCategory = function() return "Other" end
assert(loadfile("Core/JournalIndex.lua"))("PawAtlas", atlas)
assert(loadfile("Core/Sources.lua"))("PawAtlas", atlas)
assert(loadfile("Core/VendorSources.lua"))("PawAtlas", atlas)
assert(loadfile("Core/SourceDetails.lua"))("PawAtlas", atlas)
equal(atlas.sourceName("Торговец", "enUS"), "Vendor", "explicit English source label")
equal(atlas.sourceName("Торговец", "ruRU"), "Торговец", "explicit Russian source label")
assert(loadfile("Core/SearchReferences.lua"))("PawAtlas", atlas)
assert(loadfile("Core/CatalogSearch.lua"))("PawAtlas", atlas)
do
    -- A journal-only mount has no curated card or cached item to supply the other title.
    local fixtures = {
        [6] = { 458, "Гнедой конь", "Brown Horse" },
        [2849] = { 1269556, "Гипоскорость 6000", "Hypo-Speed X6000" },
        [875] = { 229499, "Полночь", "Midnight" },
    }
    for _, locale in ipairs({ "ruRU", "enUS" }) do
        local title = locale == "ruRU" and 2 or 3
        local env = setmetatable({
            GetLocale = function() return locale end,
            CreateFrame = function() return { RegisterEvent = function() end, SetScript = function() end } end,
            C_MountJournal = {
                GetMountInfoByID = function(id)
                    local row = fixtures[id]
                    return row[title], row[1], nil, nil, nil, nil, nil, nil, nil, nil, false
                end,
                GetMountInfoExtraByID = function() return nil, nil, "" end,
            },
        }, { __index = _G })
        local catalog = setmetatable({ rares = {}, getLocale = env.GetLocale }, { __index = atlas })
        for _, module in ipairs({ "Data/JournalData.lua", "Data/Mounts.lua", "Core/JournalIndex.lua" }) do
            setfenv(assert(loadfile(module)), env)("PawAtlas", catalog)
        end
        for id, row in pairs(fixtures) do
            local mount = assert(catalog.resolveJournalMount(id))
            equal(catalog.displayMountName(mount), row[title], "Search aliases preserve the client title")
            for i = 2, 3 do
                local matches = catalog.matchesMountSearch(mount, catalog.searchQuery(row[i]))
                equal(matches, not (id == 875 and i == 3 and locale == "ruRU"), locale .. " search for " .. row[i])
            end
        end
        assert(not catalog.matchesMountSearch(catalog.mountByID(2849), catalog.searchQuery("Гипоскорость 600")))
    end
end
assert(loadfile("UI/Theme.lua"))("PawAtlas", atlas)
do
    local originalLanguage = language
    for locale, lang in ipairs({ "ruRU", "enUS" }) do
        language = lang
        local side, race, active, earned = "Alliance", "Human", {}, {}
        local faction = { factionID = 1173, name = locale == 1 and "Рамкахены" or "Ramkahen", reaction = 7 }
        local reputations = { faction }
        for _, id in ipairs({ 2373, 2400 }) do
            reputations[#reputations + 1] = { factionID = id, name = atlas.referenceNames.faction[id][locale], reaction = 7 }
        end
        local duellum = { factionID = 2770, name = atlas.referenceNames.faction[2770][locale], reaction = 7 }
        local renown = { isUnlocked = false, renownLevel = 19, name = "Amani" }
        local mounts, indexed, byID = {}, {}, {}
        local probe = setmetatable({ mounts = mounts, activeVendorHolidays = function() return active end }, { __index = atlas })
        local env = setmetatable({
            CreateFrame = function() return { RegisterEvent = function() end, SetScript = function() end } end,
            UnitFactionGroup = function() return side end,
            UnitRace = function() return race, race end,
            GetMoney = function() error("a displayed price does not require funds") end,
            GetAchievementInfo = function(id) return id, "Achievement " .. id, nil, earned[id] end,
            C_Reputation = {
                GetNumFactions = function() return #reputations end,
                GetFactionDataByIndex = function(index) return reputations[index] end,
                GetFactionDataByID = function(id)
                    for _, info in ipairs(reputations) do if id == info.factionID then return info end end
                    if id == duellum.factionID then return duellum end
                end,
                ExpandFactionHeader = function() error("the tree must not open reputation headers") end,
                SetLegacyReputationsShown = function() error("the tree must not change reputation filters") end,
            },
            C_MajorFactions = { GetMajorFactionData = function(id) if id == 2696 then return renown end end },
            C_MountJournal = { GetMountInfoByID = function(id)
                local m = indexed[id]
                return m.name, m.spell, nil, nil, nil, nil, nil, m.side ~= nil, m.side, nil, byID[id]
            end },
        }, { __index = _G })
        probe.mountGuides = {}
        assert(loadfile("Data/Expansions.lua"))("PawAtlas", probe)
        assert(loadfile("Data/RecentMountGuides.lua"))("PawAtlas", probe)
        for _, module in ipairs({ "Sources", "SourceDetails", "VendorSources", "TreeReputations", "CollectionTree" }) do
            setfenv(assert(loadfile("Core/" .. module .. ".lua")), env)("PawAtlas", probe)
        end
        equal(probe.collectionTreeData()[1].total, 0, "tree waits for the published journal")
        local function vendor(id, source)
            local route = assert(atlas.journalVendorRoutes[id])
            local row = atlas.journalVendorWaypoints[route[2]]
            source = source or ("Vendor: %s\nZone: %s\nCost: 1|TInterface\\MoneyFrame\\UI-GoldIcon:0|t")
                :format(row[locale], row[locale + 2])
            local mount = { id = id, spell = route[1], name = atlas.englishNames[id], expansion = atlas.mountExpansions[id],
                kind = "Торговец", journalSource = source, journalSourceRaw = source }
            mounts[#mounts + 1], indexed[id], byID[id] = mount, mount, false
            return mount
        end
        local horse = vendor(6)
        local discounted = horse.journalSource .. " 50|TInterface\\MoneyFrame\\UI-SilverIcon:0|t 3|TInterface\\MoneyFrame\\UI-CopperIcon:0|t"
        horse.journalSource, horse.journalSourceRaw = discounted, discounted
        vendor(14)
        vendor(2694)
        local camel = vendor(398)
        local source = camel.journalSource .. "\nFaction: " .. faction.name .. " - Exalted"
        camel.journalSource, camel.journalSourceRaw = source, source
        for _, id in ipairs({ 2791, 2792 }) do
            local raw = "Vendor: Thraxadar\nZone: Masters' Perch\nFaction: " .. duellum.name
                .. " - Exalted\nCost: 6000|Hcurrency:3316|h|T123:0|t|h"
            vendor(id, raw)
        end
        vendor(2327, atlas.reviewedMissingMerchantPrices[2327].native[locale])
        vendor(2915, atlas.journalSourceDetails[2915].replacesSource[locale] .. "|Hcurrency:3316|h|T123:0|t|h")
        vendor(9)
        byID[9] = "unknown"
        vendor(11)
        byID[11] = nil
        probe.collection = { byID = byID }
        local function snapshot()
            local sections = probe.collectionTreeData()
            local rows, offers, total, owned = {}, {}, 0, 0
            for _, section in ipairs(sections) do
                local target = section.key == "Ready" and offers or rows
                if target == rows then total, owned = total + section.total, owned + section.owned end
                for _, group in ipairs(section.groups) do
                    if target == rows then assert(not group.sorted, "closed tree groups are not sorted") end
                    for _, row in ipairs(group.mounts) do
                        assert(not target[row.id], "a mount is counted only once per view")
                        target[row.id] = row
                    end
                end
            end
            equal(total, #mounts - 1, "ready shortcuts and unpublished records do not inflate totals")
            equal(rows[9].collected, nil, "unknown ownership stays unknown")
            assert(not offers[9] and not rows[11])
            return offers, owned
        end
        local offers = snapshot()
        assert(offers[6] and not offers[14] and not offers[398] and not offers[2694] and not offers[2327])
        assert(not offers[2791] and not offers[2792], "a guided purchase requires live standing")
        equal(offers[6].price, "1 |TInterface\\MoneyFrame\\UI-GoldIcon:0:0|t 50 |TInterface\\MoneyFrame\\UI-SilverIcon:0:0|t"
            .. " 3 |TInterface\\MoneyFrame\\UI-CopperIcon:0:0|t", "the ready price uses plain denomination icons")
        horse.journalSourceRaw = discounted:gsub("CopperIcon", "OtherIcon")
        assert(not snapshot()[6], "a bare icon for an unknown resource cannot establish a price")
        horse.journalSourceRaw = discounted
        assert(atlas.matchesSearch(offers[6].vendorKey, atlas.searchQuery(offers[6].vendor)))
        side, race, active[327], faction.reaction, renown.isUnlocked = "Horde", "Orc", true, 8, true
        earned[62563], duellum.reaction = true, 8
        offers = snapshot()
        assert(offers[14] and not offers[6] and offers[398] and offers[2694] and offers[2327])
        assert(offers[2791] and offers[2792], "a hidden faction is checked by ID independently of currency")
        assert(not offers[2915], "both purchase achievements are required")
        earned[62562], byID[14], active[327], renown.renownLevel = true, true, nil, 18
        local updated, owned = snapshot()
        equal(owned, 1, "new acquisitions count once")
        assert(updated[2915] and not updated[14] and not updated[2327] and not updated[2694])
        camel.side = 1
        indexed[2791].journalSourceRaw = indexed[2791].journalSourceRaw:gsub("3316", "9999")
        local changed = snapshot()
        assert(not changed[398], "journal faction restrictions take precedence")
        assert(not changed[2791] and changed[2792], "a different cost invalidates the reviewed route")

        -- The Nazjatar journal uses short English faction names, unlike the reputation API.
        for _, case in ipairs({ { 1230, reputations[2], "Unshackled", "Horde" }, { 1231, reputations[3], "Ankoan", "Alliance" } }) do
            local id, standing, short, sellerSide = unpack(case)
            local requirement = locale == 1 and "Фракция: " .. standing.name .. " – превознесение"
                or "Faction: " .. short .. " - Exalted"
            local mount = vendor(id)
            mount.journalSource = mount.journalSource .. "\n" .. requirement
            mount.journalSourceRaw = mount.journalSource
            side = sellerSide
            assert(not snapshot()[id], "Revered is below the Waveray requirement")
            standing.reaction = 8
            local ready = assert(snapshot()[id], "Exalted unlocks the Waveray for the seller's faction")
            assert(ready.requirement:find(standing.name, 1, true))
            assert(probe.decorateSource({ id = id, spell = mount.spell, journalSourceRaw = requirement })
                :find("ui-questtracker-tracker-check", 1, true), "the card recognizes the same standing")
            side = sellerSide == "Horde" and "Alliance" or "Horde"
            assert(not snapshot()[id], "the other faction's Waveray is not for sale")
        end

        -- Historical availability and the activity used for browsing are independent.
        local expected = { [1049] = "BattleForAzeroth", [1054] = "BattleForAzeroth",
            [2116] = "TheWarWithin", [2117] = "TheWarWithin", [1532] = "Legion", [1944] = "Other",
            [119] = "Classic", [268] = "Collections", [482] = "Remix", [2720] = "Remix", [2726] = "Remix" }
        local spells = { [119] = 26055, [268] = 60025, [1532] = 359318, [1944] = 428060 }
        for id in pairs(expected) do
            local legacy = atlas.legacySources[id]
            local mount = { id = id, name = atlas.englishNames[id], expansion = atlas.mountExpansions[id],
                spell = legacy and legacy.spell or spells[id], availability = legacy, unavailable = legacy ~= nil }
            if id == 1944 then mount.journalSourceRaw = locale == 1 and "|cFFFFD200Черный рынок|r" or "Black Market" end
            mounts[#mounts + 1], indexed[id], byID[id] = mount, mount, false
        end
        byID[482] = true
        local sections, seen = probe.collectionTreeData(), {}
        for index, section in ipairs(sections) do
            if section.key == "Remix" then
                equal(sections[index - 1].key, "Classic", "Classic precedes Remix")
                equal(sections[index + 1].key, "Collections", "Collections follows Remix")
                equal(section.total, 3, "Remix counts both events once")
                equal(section.owned, 1, "Remix ownership")
                equal(#section.groups, 2, "one group per Remix event")
                equal(section.groups[1].name, "Mists of Pandaria Remix", "Pandaria comes first")
                equal(section.groups[1].mounts[1].id, 482, "Pandaria reward")
                equal(section.groups[2].name, "Legion Remix", "Legion comes second")
                equal(section.groups[2].total, 2, "both class mounts belong to Legion Remix")
            end
            for _, group in ipairs(section.groups) do
                for _, row in ipairs(group.mounts) do
                    if section.key ~= "Ready" then
                        assert(not seen[row.id], "duplicate tree mount " .. row.id)
                        seen[row.id] = true
                    end
                    if expected[row.id] then
                        equal(section.key, expected[row.id], "tree activity for mount " .. row.id)
                        expected[row.id] = nil
                    end
                end
            end
        end
        assert(not next(expected), "all reviewed activities appear in the tree")

        -- An activity in the tree must not retire a live route or reactivate a historical one.
        local function placement(id, spell, kind, section, group, source)
            local mount = { id = id, spell = spell, kind = kind, name = atlas.englishNames[id],
                expansion = atlas.mountExpansions[id], journalSourceRaw = source }
            if source then mount.journalSourceOverride, mount.reviewedVendorOffer = probe.reviewedVendorSource(mount) end
            local review = probe.legacySourceDetails(mount)
            if review and review.source then mount.availability = review end
            mount.unavailable = mount.availability ~= nil and mount.availability.state == "unavailable"
            local state = probe.classifyMountSource(mount).state
            probe.mounts, indexed[id], byID[id] = { mount }, mount, false
            local sections = probe.collectionTreeData()
            equal(sections[2].key, section, "tree section for mount " .. id)
            equal(sections[2].groups[1].name, group, "tree group for mount " .. id)
            equal(probe.classifyMountSource(mount).state, state, "card availability for mount " .. id)
            return state, mount
        end
        local gladiator = locale == 1 and "Гладиатор" or "Gladiator"
        equal(placement(169, 37015, "Журнал", "PvP", gladiator),
            "historical", "retired arena reward in PvP")
        placement(207, 44744, "Журнал", "PvP", gladiator)
        placement(207, 999207, "Журнал", "BurningCrusade", locale == 1 and "Прочее" or "Other")
        placement(2542, 1229276, "Журнал", "Remix", "Legion Remix")
        placement(2675, 1251295, "Журнал", "Remix", "Legion Remix")
        placement(2574, 1235513, "Журнал", "Remix", "Legion Remix")
        placement(2542, 9992542, "Журнал", "TheWarWithin", locale == 1 and "Прочее" or "Other")
        placement(2566, 1233925, "Магазин", "Shop", locale == 1 and "Внутриигровой магазин" or "In-game shop")
        local showena = atlas.reviewedVendorOffers[3137]
        local _, limited = placement(3137, showena.spell, "Торговец", "Midnight",
            locale == 1 and "Торговцы" or "Vendors", showena.native[locale])
        for _, case in ipairs({ { 120104, false }, { 120105, true }, { 129999, true }, { 130000, false }, { false } }) do
            local build, active = case[1], case[2]
            env.GetBuildInfo = build and function() return "", "", "", build end
            local vendor = probe.vendorSources(limited)[1]
            equal(vendor.saleNote ~= nil, active ~= false, "deadline visibility on build " .. tostring(build))
            equal(vendor.conditions, vendor.cardConditions .. "\n" .. atlas.dataName(showena.saleNote),
                "sale information stays searchable on every build")
            equal(probe.collectionTreeData()[1].total, active and 1 or 0, "sale readiness on build " .. tostring(build))
        end
        env.GetBuildInfo = nil
        local edition = locale == 1 and "Промоакция: коллекционное издание Mists of Pandaria"
            or "Promotion: Mists of Pandaria Collector's Edition"
        local _, quilen = placement(468, 124659, "Акция", "Shop", locale == 1 and "Акции" or "Promotions", edition)
        local choices = probe.mountSourceChoices(quilen)
        equal(#choices, 2, "the shop supplements the edition")
        equal(choices[1].classification.key, "promotion", "the original edition stays first")
        equal(quilen.journalSourceRaw, edition, "the shop does not replace the journal source")
        local shop = choices[2]
        assert(shop.editionShop and shop.contextOnly and not shop.tabOverride, "the shop is an alternative source badge")
        equal(select(2, atlas.ui.sourceAppearance(shop.classification)), "Shop", "shop icon")
        assert(shop.view.journalSourceRaw:find(locale == 1 and "Продаётся отдельно" or "Sold separately", 1, true),
            "standalone shop tooltip")
        assert(not shop.vendor and shop.view.trackingCompatible == false and not probe.sourceGuaranteedReward(quilen, shop))
        local categories = probe.catalogSourceCategories(quilen)
        assert(categories.promotion and categories.purchase, "both acquisition filters include the edition reward")
        quilen.spell = 999468
        equal(#probe.mountSourceChoices(quilen), 1, "an unrelated spell has no shop offer")
        quilen.spell, quilen.kind = 124659, "Магазин"
        equal(#probe.mountSourceChoices(quilen), 1, "a native shop source is not duplicated")
        equal(placement(1326, 316637, "Торговец", "Unavailable", locale == 1 and "Мастер ключей" or "Keystone Master"),
            "current", "a former seasonal reward can still be purchased")
        local tale = locale == 1 and "Отзвуки мифов" or "Talebound"
        local sale, mare = placement(2481, 1217340, "Торговец", "Unavailable",
            locale == 1 and "Торговая лавка" or "Trading Post", tale)
        equal(sale, "current", "Legacy grouping preserves the current Talebound sale")
        local merchant = assert(probe.vendorSources(mare))[1]
        equal(merchant.name, tale, "current Talebound vendor")
        assert(merchant.conditions:find("3000 |Hcurrency:3361|h", 1, true), "Talebound price and currency")
        placement(3000, 1296315, "Торговец", "Shop", tale, tale)
        local anniversary = locale == 1 and "Годовщина WoW" or "WoW Anniversary"
        placement(2261, 463133, "Достижение", "Unavailable", anniversary)
        placement(1798, 420097, "Добыча", "Events", anniversary)
        local achievements = locale == 1 and "Достижения" or "Achievements"
        equal(placement(1576, 366791, "Журнал", "Shadowlands", achievements), "historical", "no Bullion")
        env.C_Item = { GetItemCount = function(id) return id == 213089 and 3 or 0 end }
        equal(placement(1576, 366791, "Торговец", "Shadowlands", achievements), "current", "three Bullion")
    end
    language = originalLanguage
end
do
    local original = C_QuestLog
    local guide = atlas.mountGuides[1404]
    local first, second, third = unpack(guide.collection.groups)
    local char, account = {}, {}
    C_QuestLog = {
        IsQuestFlaggedCompleted = function(id) return char[id] == true end,
        IsQuestFlaggedCompletedOnAccount = function(id) return account[id] == true end,
    }
    local function expect(group, count, size)
        local done, total = atlas.guideCollectionProgress(guide, group)
        equal(done, count, "credit for collected shards")
        equal(total, size, "shards in this part of the route")
    end
    expect(nil, 0, 50)
    char[guide.sections[45].completionFlag.id] = true
    account[guide.sections[45].completionFlag.id] = true
    account[guide.sections[46].completionFlag.id] = true
    char[guide.sections[53].completionFlag.id] = true
    expect(first, 1, 45)
    expect(second, 1, 2)
    expect(third, 0, 3)
    expect(nil, 2, 50)
    for i = 1, 50 do account[guide.sections[i].completionFlag.id] = true end
    expect(nil, 50, 50)
    assert(not atlas.progressGuideSectionCompleted(guide.sections[51]), "all shards do not award the mallet")
    C_QuestLog = {}
    expect(nil, nil, 50)
    C_QuestLog = original
end
do
    local oldByID, oldCount, oldInfo, oldFaction = GetAchievementCriteriaInfoByID, GetAchievementNumCriteria,
        GetAchievementCriteriaInfo, UnitFactionGroup
    GetAchievementCriteriaInfoByID = nil
    for id, size in pairs({ [2912] = 9, [3023] = 22 }) do
        local guide, calls = atlas.mountGuides[id], 0
        local first = guide.sections[1].completionCriterion
        GetAchievementNumCriteria = function(achievement)
            assert(achievement == first.achievement)
            return size
        end
        GetAchievementCriteriaInfo = function(_, index)
            calls = calls + 1
            local asset = guide.sections[size - index + 1].completionCriterion.asset
            return "Treasure", 68, index == size, 0, 1, nil, nil, asset
        end
        local observation = {}
        local done, total = atlas.guideCollectionProgress(guide, nil, observation)
        equal(total, size, "every treasure has a guide entry")
        equal(done, 1, "treasure count is independent of the display order")
        equal(atlas.progressGuideSectionCompleted(guide.sections[1], observation), true, "credit the matching treasure")
        equal(atlas.progressGuideSectionCompleted(guide.sections[2], observation), false, "leave nearby treasure open")
        equal(calls, size, "one scan shared by the groups and their rows")
        GetAchievementCriteriaInfoByID = function(_, criterion)
            return "Treasure", 68, false, 0, 1, nil, nil, 0, nil, criterion
        end
        equal(atlas.progressGuideSectionCompleted(guide.sections[1]), false, "authoritative client criterion wins")
        GetAchievementCriteriaInfoByID = nil
        GetAchievementNumCriteria = function() return 0 end
        equal(atlas.guideCollectionProgress(guide), nil, "missing criteria are not an empty collection")
    end
    local stage
    for _, section in ipairs(atlas.mountGuides[621].sections) do
        if section.completionCriterion then stage = section; break end
    end
    GetAchievementNumCriteria = function() return 1 end
    GetAchievementCriteriaInfo = function(id)
        return "Target", 28, id == 9705, 0, 6, nil, nil, stage.completionCriterion.asset
    end
    UnitFactionGroup = function() return "Horde" end
    equal(atlas.progressGuideSectionCompleted(stage), true, "Horde stables achievement")
    UnitFactionGroup = function() return "Alliance" end
    equal(atlas.progressGuideSectionCompleted(stage), false, "Alliance has independent credit")
    GetAchievementCriteriaInfoByID, GetAchievementNumCriteria, GetAchievementCriteriaInfo, UnitFactionGroup =
        oldByID, oldCount, oldInfo, oldFaction
end
do
    local quest, journal, pet, achievement, rep, gossip = C_QuestLog, C_MountJournal, C_PetJournal,
        GetAchievementInfo, C_Reputation, C_GossipInfo
    local function done(section) return atlas.progressGuideSectionCompleted(section) end
    C_QuestLog = { IsQuestFlaggedCompleted = function(id) return id == 10 end,
        IsQuestFlaggedCompletedOnAccount = function(id) return id == 12 end }
    local section = { completionAll = { 10, { 11, 12 } } }
    equal(done(section), false, "both permanent objectives are required on the character")
    section.account = true
    equal(done(section), true, "account credit may satisfy an explicitly shared route")
    equal(done({ completionAll = {} }), false, "an empty route proves nothing")
    local charCalls, accountCalls = 0, 0
    C_QuestLog = { IsQuestFlaggedCompleted = function() charCalls = charCalls + 1; return false end,
        IsQuestFlaggedCompletedOnAccount = function() accountCalls = accountCalls + 1; return true end }
    local observation = { account = {}, character = {} }
    for i = 1, 2 do
        assert(atlas.questProgressStepCompleted(20, true, observation))
        assert(atlas.questProgressStepCompleted(20, false, observation) == false)
    end
    equal(charCalls + accountCalls, 2, "one quest query per scope and observation")
    GetAchievementInfo = function(id) return id, "Title", 10, id == 15 end
    equal(done({ completionAchievement = { 14, 15 } }), true, "either faction achievement is sufficient")
    local oldCriterion = GetAchievementCriteriaInfoByID
    GetAchievementCriteriaInfoByID = function(id, criterionID)
        assert(id == 14802)
        return "Sabriel", 0, true, 1, 1, nil, nil, 168147, nil, 48874
    end
    equal(done({ completionCriterion = { achievement = 14802, id = 48874 } }), true, "Sabriel has her own criterion")
    equal(done({ completionCriterion = { achievement = 14802, id = 88928 } }), nil, "a CriteriaTree ID cannot prove this fight")
    GetAchievementCriteriaInfoByID = oldCriterion
    C_MountJournal = { GetMountInfoByID = function(id) if id == 10 then
        return "Mount", 99, 123, false, false, nil, nil, nil, nil, nil, true end end }
    equal(done({ completionMount = 10 }), true, "mount ownership uses the journal collection field")
    equal(done({ completionMount = 11 }), nil, "a cold journal has no proof")
    C_PetJournal = { GetNumCollectedInfo = function(id) return id == 10 and 1 or 0, 3 end }
    equal(done({ completionPet = 11 }), false, "species collection limit does not imply ownership")
    equal(done({ completionPet = 10 }), true, "the hatchling entered the pet journal")
    local hive = atlas.mountGuides[1013].sections
    local pets = { [2442] = 0 }
    C_PetJournal = { GetNumCollectedInfo = function(id) return pets[id], 3 end }
    equal(done(hive[1]), nil, "one bee species is still loading")
    pets[2404] = 0
    equal(done(hive[1]), false, "neither bee collected")
    pets[2404] = 1
    equal(done(hive[1]), true, "Seabreeze Bumblebee unlocks the hive")
    pets[2442], pets[2404] = 1, 0
    equal(done(hive[1]), true, "Bumbles unlocks the hive")
    local growth = 0
    C_GossipInfo = { GetFriendshipReputation = function() return { friendshipFactionID = 2398, standing = growth } end }
    equal(done(hive[2]), false, "the harvester has not been fed")
    growth = 10499
    equal(done(hive[2]), true, "first feeding confirmed")
    equal(done(hive[4]), false, "harvester is still growing")
    growth = 10500
    equal(done(hive[4]), true, "harvester has matured")
    for _, id in ipairs({ 400, 802 }) do
        local sections = atlas.mountGuides[id].sections
        C_MountJournal.GetMountInfoByID = function(mountID)
            return "Mount", 99, 123, false, false, nil, nil, nil, nil, nil, mountID == id
        end
        for i = 1, #sections - 1 do
            equal(done(sections[i]), nil, "repeatable searches never get automatic checkmarks")
        end
        equal(done(sections[#sections]), true, "only the reward is confirmed by the journal")
    end
    C_Reputation = { GetFactionDataByID = function() return { reaction = 7 } end }
    equal(done({ completionStanding = { factionID = 10, rank = 8 } }), false, "exalted requires rank eight")
    C_GossipInfo = { GetFriendshipReputation = function() return { friendshipFactionID = 2375, standing = 5700 } end }
    equal(done({ completionFriendship = { factionID = 2375, threshold = 5700 } }), true, "companion reached the threshold")
    equal(done({ completionFriendship = { factionID = 2389, threshold = 5700 } }), nil, "another companion cannot satisfy the step")
    equal(done({ completionFriendship = { factionID = 2375, andFactionID = 2389, threshold = 5700 } }), nil,
        "both named friendships must meet the threshold")
    C_QuestLog, C_MountJournal, C_PetJournal, GetAchievementInfo, C_Reputation, C_GossipInfo = quest, journal, pet, achievement, rep, gossip
end
do
    local function label(width, offset)
        return {
            GetPoint = function() return nil, nil, nil, offset, 0 end,
            GetWidth = function(self) return self.width end,
            SetWidth = function(self, value) self.width = value end,
            width = width,
        }
    end
    local command, feedback, hint = label(331, 44), label(481, -29), label(400)
    local frame = label(1040)
    function hint:GetParent() return frame end
    function hint:GetUnboundedStringWidth() return 360 end
    function hint:Show() self.shown = true end
    function hint:Hide() self.shown = false end
    atlas.ui.bindJournalShareHint(hint, command, feedback)
    local quest, item = {}, {}
    assert(not hint.shown)
    hint:showFor(quest)
    assert(hint.shown and 44 + command.width < 340 and 1040 - 29 - feedback.width > 700,
        "leave space for a centered chat hint between the command and the plan")
    hint:showFor(item)
    hint:hideFor(quest)
    assert(hint.shown, "leaving an older link must not clear the current hint")
    hint:hideFor(item)
    assert(not hint.shown and command.width == 331 and feedback.width == 481, "restore both footer labels on leave")
    hint:showFor(quest)
    hint:hideFor()
    assert(not hint.shown, "closing the journal clears its hint")
end
do
    local function noop() end
    local methods = {
        SetScript = function(self, script, fn) self[script] = fn end,
        GetScript = function(self, script) return rawget(self, script) end,
        GetFrameLevel = function() return 1 end,
        IsVisible = function(self) return self.shown end,
        IsMouseOver = function(self) return self.mouseOver end,
        IsForbidden = function() return false end,
        Show = function(self) self.shown = true end,
        Hide = function(self)
            if not self.shown then return end
            self.shown = false
            if rawget(self, "OnHide") then self:OnHide() end
        end,
    }
    local function frame()
        return setmetatable({ shown = true }, { __index = function(_, key)
            return methods[key] or key:match("^[A-Z]") and noop
        end })
    end
    methods.CreateTexture, methods.CreateAnimationGroup, methods.CreateAnimation = frame, frame, frame
    local container, card, bags = frame(), frame(), {}
    local items = { 187181, 187182 }
    local slots = { frame(), frame() }
    for i, slot in ipairs(slots) do
        function slot:GetBagID() return 0 end
        function slot:GetID() return i end
    end
    function container:EnumerateValidItems() return ipairs(slots) end
    container:Hide()
    local changes, linked, shift, nextFrame = 0, nil, false, nil
    local tooltip = {
        IsOwned = function(self, owner) return self.owner == owner end,
        IsShown = function(self) return self.shown end,
        Hide = function(self) self.shown, self.owner = false, nil end,
    }
    local env = setmetatable({
        CreateFrame = frame, CreateColor = noop, GameTooltip = tooltip,
        NUM_TOTAL_BAG_FRAMES = 5, IsShiftKeyDown = function() return shift end,
        ContainerFrameUtil_EnumerateContainerFrames = function() return ipairs({ container }) end,
        C_Container = { GetContainerItemID = function(_, slot) return items[slot] end },
        C_Timer = { After = function(_, callback) nextFrame = callback end },
        ToggleAllBags = function() changes = changes + 1; container.shown = not container.shown end,
    }, { __index = _G })
    local probe = {
        ui = {
            icon = frame, reduceMotion = true, stopTransition = noop,
            mint = {}, gold = {}, muted = {}, journalShareHint = { showFor = noop, hideFor = noop },
            setTooltipOwner = function(owner) tooltip.owner, tooltip.lines = owner, {} end,
            tooltipTitle = noop,
            tooltipLine = function(line) tooltip.lines[line] = true end,
            showTooltip = function() tooltip.shown = true end,
        },
        L = function(key) return key end,
        dataName = function(stage) return tostring(stage.item) end,
        sourceGuideText = function(_, text) return text end,
        hasBagItem = function(item) return item == items[1] or item == items[2] end,
        cancelPendingLink = noop, linkItem = function(item) linked = item end,
    }
    setfenv(assert(loadfile("UI/Inventory.lua")), env)("PawAtlas", probe)
    setfenv(assert(loadfile("UI/CardDetails.lua")), env)("PawAtlas", probe)
    do
        -- The Stonevault reward quest also has a waypoint in the guide.
        local opened, marked, shared
        local mount = { id = 2119, spell = 442358 }
        local guideData = setmetatable({ mountGuides = {} }, { __index = atlas })
        assert(loadfile("Data/RecentMountGuides.lua"))("PawAtlas", guideData)
        probe.mountGuides = guideData.mountGuides
        probe.mountGuidePoints = function(m) return probe.mountGuides[m.id].points end
        probe.openSourceReference = function(link) opened = link end
        probe.linkSource = function(link) shared = link end
        probe.ui.waypointAction = function(_, point) marked = point end
        probe.ui.sourceLinkText = atlas.ui.sourceLinkText
        probe.ui.place = function(widget) return widget end
        probe.ui.text, probe.ui.fill, probe.ui.rule = frame, frame, {}
        probe.ui.squareIcon = function() return frame(), frame() end
        probe.ui.criteriaProgressBar, probe.bindMountPreviewCursor = frame, noop
        env.TooltipDataProcessor, env.Enum = { AddTooltipPostCall = noop }, { TooltipDataType = { Item = 0 } }
        function card:GetWidth() return 700 end
        local panel = probe.cardDetails(card, noop, noop)
        panel.mount, panel.directQuestReward = mount, assert(atlas.questMountRewards[mount.id])
        local owner, link = frame(), "quest:84025:0"
        panel:bindSourceLinks(owner)
        owner:OnHyperlinkClick(link, "[Repurposed, Restored]", "LeftButton")
        assert(opened == link and not marked, "the card opens the quest even when the guide has a waypoint")
        opened, shift = nil, true
        owner:OnHyperlinkClick(link, "[Repurposed, Restored]", "LeftButton")
        assert(shared == link and not marked and not opened, "Shift-click only shares the quest")
        shift, owner.guideMount = false, mount
        panel:bindSourceLinks(owner, true)
        owner:OnHyperlinkClick(link, "[Repurposed, Restored]", "LeftButton")
        assert(marked and marked.npc == 213875 and not opened, "the guide still navigates to Speaker Jurlax")
    end
    local egg, hatching = probe.ui.heldItemBadge(card, bags), probe.ui.heldItemBadge(card, bags)
    egg.stage, hatching.stage = { item = items[1] }, { item = items[2] }
    egg:Show()
    hatching:Show()
    egg:OnShow()
    hatching:OnShow()
    egg:OnClick("LeftButton")
    assert(changes == 1 and container.shown and bags.active == egg)
    bags.flash:OnUpdate(.01)
    equal(bags.flash.slot, slots[1], "the open inventory highlights the corpsefly egg")
    hatching:OnClick("LeftButton")
    bags.flash:OnUpdate(.01)
    assert(changes == 1 and bags.active == hatching and bags.flash.slot == slots[2], "switch eggs in place")
    hatching:OnClick("LeftButton")
    assert(changes == 2 and not container.shown and not bags.active)
    assert(not bags.pending and not nextFrame, "closing must not schedule an item search")

    slots[1]:Hide()
    egg:OnClick("LeftButton")
    assert(changes == 3 and not bags.active)
    slots[1]:Show()
    nextFrame()
    assert(bags.active == egg, "find the egg after the opening inventory lays out its slots")
    egg:OnClick("LeftButton")
    assert(not bags.pending)

    -- With only one bag open, ToggleAllBags opens the remaining containers.
    local normalToggle, enumerate = env.ToggleAllBags, env.ContainerFrameUtil_EnumerateContainerFrames
    local other = frame()
    function other:EnumerateValidItems() return ipairs({ slots[2] }) end
    env.ContainerFrameUtil_EnumerateContainerFrames = function() return ipairs({ container, other }) end
    env.ToggleAllBags = function() container:Show() end
    slots[1]:Hide()
    egg:OnClick("LeftButton")
    assert(bags.pending and not bags.active, "opening the rest of the bags waits for the target slot")
    slots[1]:Show()
    nextFrame()
    bags.flash:OnUpdate(.01)
    assert(bags.active == egg and bags.flash.slot == slots[1], "the late slot can be in a different bag")
    env.ToggleAllBags, env.ContainerFrameUtil_EnumerateContainerFrames = normalToggle, enumerate
    egg:OnClick("LeftButton")
    assert(not bags.pending and not container.shown)

    -- Reusing the same badge before the next frame must preserve the newer request.
    slots[1]:Hide()
    egg:OnClick("LeftButton")
    local oldRequest = nextFrame
    container:Hide()
    egg.stage = hatching.stage
    slots[2]:Hide()
    egg:OnClick("LeftButton")
    oldRequest()
    slots[2]:Show()
    nextFrame()
    assert(bags.active == egg and bags.flash.item == items[2], "late layout honors the latest badge item")
    egg:OnClick("LeftButton")
    assert(not bags.pending)
    egg.stage = { item = items[1] }

    -- Replacement inventories handle the binding while keeping Blizzard's frames hidden.
    local replacementOpen = false
    env.ToggleAllBags = function() changes = changes + 1; replacementOpen = not replacementOpen end
    for _, reportedOpen in ipairs({ true, false }) do
        env.IsAnyBagOpen = function() return reportedOpen end
        egg:OnClick("LeftButton")
        nextFrame()
        assert(replacementOpen and not bags.active and not bags.flash.shown)
        egg:OnClick("LeftButton")
        nextFrame()
        assert(not replacementOpen)
    end
    local beforeModified = changes
    shift = true
    egg:OnClick("LeftButton")
    hatching:OnClick("RightButton")
    assert(changes == beforeModified and linked == items[1], "modified clicks preserve bag state")
    shift = false
    env.IsAnyBagOpen = function() return false end
    local backpack, bank, other = frame(), frame(), frame()
    backpack:Hide()
    local entries = { { regionType = "ButtonFrame", tags = { "bank" }, region = bank } }
    env.Baganator = { API = { Skins = { GetAllFrames = function() return entries end } } }
    assert(not probe.ui.visibleInventory(), "the bank alone is not a backpack")
    entries[2] = { regionType = "ButtonFrame", tags = { "backpack" }, region = backpack }
    local live = {}
    backpack.liveItemButtonPool = { EnumerateActive = function()
        local index = 0
        return function() index = index + 1; return live[index] end
    end }
    backpack.isLive, backpack.ScrollBox = true, false
    local flashes, raised, animations = 0, 0, {}
    local animation = {
        IsPlaying = function(self) return self.playing end,
        Stop = function(self) self.playing = false end,
    }
    local bagID = 0
    local bagParent = { GetID = function() return bagID end }
    slots[1].GetParent = function() return bagParent end
    slots[1].BaganatorFlashAnim = false
    slots[1].BGRStartFlashing = function(self)
        flashes = flashes + 1
        self.BaganatorFlashAnim = animation
        animation.playing = true
    end
    function backpack:Raise() raised = raised + 1 end
    probe.ui.reduceMotion = false
    probe.ui.transition = function(owner, duration, draw)
        animations[owner] = duration
        draw(1)
    end
    local toggle = env.ToggleAllBags
    env.ToggleAllBags = function() backpack.shown = not backpack.shown end
    egg:OnClick("LeftButton")
    nextFrame()
    assert(backpack.shown and animations[egg] == .44 and animations[hatching] == .44 and not bags.active,
        "the badge opens with the replacement inventory before item layout finishes")
    slots[1].BGR = { itemID = items[1] }
    slots[1]:Show()
    local broken = frame()
    broken.BGR = { itemID = items[1] }
    function broken:GetParent() error("unavailable slot parent") end
    live = { broken, slots[1] }
    backpack.sortManager = { timer = true, GetScript = noop }
    nextFrame()
    assert(flashes == 0 and not bags.active, "wait for Baganator's auto-sort to finish")
    backpack.sortManager.timer = nil
    slots[1].BGR.itemID = items[2]
    nextFrame()
    assert(flashes == 0 and not bags.active, "wait for Baganator's displayed item to match the live slot")
    slots[1].BGR.itemID = items[1]
    nextFrame()
    bags.flash:OnUpdate(.01)
    bags.flash:OnUpdate(.11)
    assert(flashes == 1 and animation.playing and raised == 1 and bags.active == egg and bags.flash.slot == slots[1],
        "flash the delayed Baganator slot natively once without toggling or raising twice")
    backpack.ScrollBox = frame()
    function backpack.ScrollBox:GetLeft() return 0 end
    function backpack.ScrollBox:GetRight() return 100 end
    function backpack.ScrollBox:GetBottom() return 0 end
    function backpack.ScrollBox:GetTop() return 100 end
    function backpack.ScrollBox:GetEffectiveScale() return 1 end
    slots[1].GetEffectiveScale = function() return .5 end
    slots[1].GetCenter = function(self) return 50, self.y end
    slots[1].y = 120
    assert(select(2, probe.ui.visibleInventory(items[1])) == slots[1], "scroll coordinates respect UI scale")
    slots[1].y = 240
    assert(not select(2, probe.ui.visibleInventory(items[1])), "skip buttons outside the visible scroll box")
    slots[1].y = 120
    slots[1].BGR.itemID = items[2]
    bags.flash:OnUpdate(.15)
    assert(not bags.flash.shown and not animation.playing and flashes == 1, "stop the native glow on a recycled slot")
    slots[1].BGR.itemID = items[1]
    bagID = -1
    assert(not select(2, probe.ui.visibleInventory(items[1])), "skip bank bag IDs even from the live pool")
    bagID = 0
    backpack.isLive = false
    assert(not select(2, probe.ui.visibleInventory(items[1])), "skip cached characters")
    backpack:Hide()
    next(bags.visible):OnUpdate(.2)
    assert(animations[egg] == .34 and not bags.active, "the inventory hotkey closes both badges")
    backpack:Show()
    next(bags.visible):OnUpdate(.2)
    assert(animations[egg] == .44, "the inventory hotkey also animates opening")
    backpack.isLive = true
    egg:OnClick("LeftButton")
    assert(not backpack.shown and not bags.pending)
    backpack:Show()
    next(bags.visible):OnUpdate(.2)
    assert(not bags.active and not bags.flash.shown and raised == 1, "hotkey reopening cannot revive a closing click")
    backpack:Hide()
    for _, native in ipairs({ false, function() error("native flash unavailable") end }) do
        slots[1].BGRStartFlashing = native
        egg:OnClick("LeftButton")
        nextFrame()
        bags.flash:OnUpdate(.01)
        assert(bags.flash.slot == slots[1] and not bags.flash.native, "fall back to the regular glow when native flash is unavailable")
        egg:OnClick("LeftButton")
    end

    local function expectMissing(expected)
        local lines = tooltip.lines
        assert(tooltip.shown and tooltip.owner == egg and lines.SETTINGS_TOGGLE_ADDON_HINT,
            "the bag tooltip keeps its click action")
        equal(lines.UI_ITEM_SLOT_NOT_FOUND == true, expected, "the failed highlight has a status")
        equal(lines.UI_ITEM_SLOT_HINT == true, expected, "the failed highlight has a filter and scrolling hint")
    end
    local function exhaustHiddenSlot(hoverDuringClick, removed)
        slots[1].y = 240
        egg.mouseOver = hoverDuringClick
        egg:OnClick("LeftButton")
        assert(backpack.shown and bags.pending, "a hidden slot starts the usual retries")
        if not hoverDuringClick then
            egg:OnEnter()
            expectMissing(false)
        end
        local original = items[1]
        if removed then items[1] = nil end
        for _ = 1, 8 do
            if not bags.pending then break end
            nextFrame()
        end
        assert(not bags.pending and not bags.active, "the retries finish without highlighting")
        expectMissing(not removed)
        items[1] = original
        egg.mouseOver = nil
    end
    exhaustHiddenSlot(true)
    slots[1].y = 120
    next(bags.visible):OnUpdate(.2)
    expectMissing(false)
    egg:OnClick("LeftButton")
    exhaustHiddenSlot()
    backpack:Hide()
    next(bags.visible):OnUpdate(.2)
    expectMissing(false)
    exhaustHiddenSlot()
    egg:setItem({}, hatching.stage)
    expectMissing(false)
    egg:setItem({}, { item = items[1] })
    egg:OnClick("LeftButton")
    exhaustHiddenSlot(false, true) -- Consumed while waiting for the inventory layout.
    egg:OnLeave()
    slots[1].y = 120
    backpack:Hide()
    next(bags.visible):OnUpdate(.2)
    env.Baganator = nil

    local function expectSlot(window, button)
        local inventory, slot = probe.ui.visibleInventory(items[1])
        assert(inventory == window and slot == button, "only the visible character inventory slot is eligible")
    end
    local button = slots[1]
    function button:GetBag() return 0 end
    other[0], other.ItemGroup = true, { buttons = { button } }
    env.Bagnon = { player = "main", Frames = { Get = function(_, name) if name == "inventory" then return other end end } }
    function other:GetOwner() return self.owner end
    expectSlot(other, nil)
    other.owner = "main"
    expectSlot(other, button)
    env.Bagnon = nil
    env.ElvUI_ContainerFrame = other
    other.Bags = { [0] = { button } }
    env.C_Container.GetContainerNumSlots = function() return 1 end
    expectSlot(other, button)
    env.ElvUI_ContainerFrame = nil
    local parent = { GetID = function() return 0 end }
    function button:GetParent() return parent end
    env.EUI_Bags = other
    local eui = { _bagsInternals = { itemSlots = { button } }, OfflineUp = function() return false end }
    env.EllesmereUI = { _ModuleNS = { EllesmereUIBags = eui } }
    expectSlot(other, button)
    eui.OfflineUp = function() return true end
    expectSlot(other, nil)
    env.EUI_Bags, env.EllesmereUI = nil, nil
    local data = { bagid = 0, slotid = 1, itemInfo = { itemID = items[1] } }
    local row = { button = button, GetItemData = function() return data end }
    local view = { frame = other, drawnButtons = { [row] = true } }
    env.LibStub = function() return { GetAddon = function() return { Bags = { Backpack = view } } end } end
    expectSlot(other, button)
    data.bagid = -1
    expectSlot(other, nil)
    data.bagid = 0
    env.issecretvalue = function(value) return value == items[1] end
    expectSlot(other, nil)
    env.issecretvalue, env.LibStub, env.ToggleAllBags = nil, nil, toggle
    shift = true
    print("passed: held-item clicks toggle the active inventory and switch visible egg slots")

    local oldItems, inventory = C_Item, {}
    C_Item = { GetItemCount = function(id) return inventory[id] or 0 end }
    env.EventRegistry = { UnregisterCallback = noop }
    probe.heldAttemptItem, probe.heldItemNotes = atlas.heldAttemptItem, atlas.heldItemNotes
    local panel = { progressChoice = { classification = { key = "loot", state = "current" } } }
    local progress = { attempts = 12, acquired = true }
    for _, id in ipairs({ 16, 278, 538, 539, 540, 906, 974, 975, 976, 1407, 1438, 1439, 1440, 1449, 1672 }) do
        panel.mount, panel.collected = { id = id }, false
        local source = atlas.heldItemForMount(id)
        local stages = atlas.heldItemNotes[source.item]
        local fresh = stages.incubating and atlas.heldItemNotes[stages.incubating] or source
        local ready = stages.ready or source
        local freshBasis = stages.incubating and "purchase" or "egg"
        local readyBasis = ready.basis == "drop" and "teaching" or "open"
        local function check(expected, basis, hasBadge)
            local key, held = egg:update(panel, source, stages)
            local row = probe.ui.eggItemForRow(source, stages, held)
            equal(row.item, expected.item, "the one egg row displays the current stage")
            equal(row.englishName, expected.englishName, "the displayed name belongs to that stage")
            equal(row.basis, basis, "the row describes the current action")
            equal(egg:IsVisible(), hasBadge, "only an egg in bags gets a badge")
            if hasBadge then
                equal(key, source.item, "the badge anchors to the same lower row through hatching")
                egg:OnClick("LeftButton")
                equal(linked, expected.item, "Shift-click shares the displayed stage")
            end
        end
        check(fresh, freshBasis, false)
        inventory[fresh.item] = 1
        check(fresh, freshBasis, true)
        inventory[ready.item] = 1
        check(ready, readyBasis, true)
        inventory[fresh.item] = nil
        check(ready, readyBasis, true)
        assert(probe.ui.showItemAttemptProgress(progress, panel.collected, stages),
            "receiving a reward before learning it keeps the egg attempt bar")
        panel.collected = true
        assert(not probe.ui.showItemAttemptProgress(progress, panel.collected, stages),
            "learning this mount hides its egg attempt bar and count")
        check(ready, readyBasis, true)
        inventory[ready.item] = nil
        check(fresh, freshBasis, false)
    end
    assert(progress.attempts == 12 and not probe.ui.showItemAttemptProgress(progress, false, nil),
        "egg presentation preserves history and other completed intermediate stages")
    probe.heldSourceContainer = atlas.heldSourceContainer
    panel.mount = { id = 1477 }
    local chest = atlas.lootItems[1477]
    inventory[chest.item] = 2
    equal(egg:update(panel, chest), 185992, "a carried war chest also appears on the collected card")
    shift = false
    egg:OnClick("LeftButton"); nextFrame()
    assert(replacementOpen, "the chest opens the player's replacement inventory")
    shift = true
    egg:OnClick("LeftButton")
    equal(linked, 185992, "the chest badge shares its own item")
    inventory[chest.item] = 1
    assert(egg:update(panel, chest))
    inventory[chest.item] = nil
    assert(not egg:update(panel, chest) and not egg:IsVisible(), "consuming the last chest hides its badge")
    local gold = { item = 116980, name = "Invader's Forgotten Treasure" }
    local platinum = { item = 122163, name = "Routed Invader's Crate of Spoils" }
    local text = "Gold — |Hitem:116980|h[Treasure]|h\nPlatinum — |Hitem:122163|h[Crate]|h"
    probe.ui.sourceItemMatches = atlas.ui.sourceItemMatches
    local displayed, lines = probe.ui.heldContainerLines(text, { platinum, gold })
    assert(displayed == text and lines[1] == gold and lines[2] == platinum,
        "both carried invasion rewards have their own buttons regardless of bag order")
    displayed, lines = probe.ui.heldContainerLines(text, { platinum })
    assert(displayed == text and not lines[1] and lines[2] == platinum)
    displayed, lines = probe.ui.heldContainerLines(text, nil)
    assert(displayed == text and not lines, "no space reserved after consuming both containers")
    C_Item = oldItems
    print("passed: one egg row follows the inventory, while mount learning controls its attempt bar")
end
do
    local labels = {}
    local function noop() end
    local function label(_, _, _, width, _, size)
        local text = { width = width, size = size, SetJustifyH = noop, SetPoint = noop, Hide = noop, SetWordWrap = noop }
        function text:SetShown(shown) self.shown = shown end
        function text:SetText(value) self.text = value end
        function text:SetAlpha(alpha) self.alpha = alpha end
        function text:GetUnboundedStringWidth() return #self.text * self.size * .6 end
        labels[#labels + 1] = text
        return text
    end
    local ui = setmetatable({ text = label, setFont = function(text, size) text.size = size end }, { __index = atlas.ui })
    assert(loadfile("UI/CardDetails.lua"))("PawAtlas", { ui = ui, L = atlas.L, sanctumProgress = atlas.sanctumProgress })
    local mount = { id = 1409, spell = 336041 }
    local choice = { classification = { key = "profession" } }
    local upgrade = ui.sanctumProgressLine(mount, choice)
    equal(select(2, upgrade:gsub("WHITE8X8", "")), 5, "one segment per required factory rank")
    assert(upgrade:find("— / 5", 1, true) and not upgrade:find("tracker-check", 1, true))
    equal(ui.sanctumProgressLine(mount, { classification = { key = "purchase" } }), nil, "only show matching upgrades")
    local timer = { SetScript = function(self, event, fn) self[event] = fn end }
    local counter = { atlasTransition = timer, HookScript = timer.SetScript, IsVisible = function() return true end }
    local track = { value = {}, setFill = function(self, value) self.fill = value end }
    track.value.SetText = function(self, value) self.text = value end
    ui.bindAttemptProgress(counter, track, { attemptCountText = function(_, count) return count end })
    local function update(n, credited)
        counter.credited = credited
        counter:setProgress(n, 1 - .99 ^ n, false)
    end
    update(82)
    assert(not timer.OnUpdate and labels[1].text == "82" and track.value.text == "≈ 56,14 %")
    update(83, true)
    timer:OnUpdate(.15)
    assert(labels[2].shown and labels[2].text == "83" and labels[1].alpha > 0 and labels[1].alpha < 1)
    assert(track.fill > 1 - .99 ^ 82 and track.fill < track.probability and track.probability == 1 - .99 ^ 83)
    update(83)
    timer:OnUpdate(.15)
    assert(not timer.OnUpdate and labels[1].text == "83" and track.value.text == "≈ 56,58 %")
    update(84, true)
    timer:OnUpdate(.1)
    local halfway = track.fill
    update(85, true)
    equal(track.fill, halfway, "a second attempt starts from the visible fill")
    counter:OnHide()
    assert(not timer.OnUpdate and labels[1].text == "85" and not labels[2].shown)
    update(90, true)
    assert(not timer.OnUpdate, "a new card cannot inherit a pending animation")
    update(110)
    assert(not timer.OnUpdate and labels[1].text == "110", "imported history updates immediately")
    local normalSize = labels[1].size
    update(12345678)
    assert(labels[1].text == "12345678" and labels[1]:GetUnboundedStringWidth() <= labels[1].width,
        "large attempt totals fit without changing the displayed number")
    update(110)
    equal(labels[1].size, normalSize, "a shorter total restores the count font size")
    counter.credited = true
    counter:resetProgress()
    counter:setProgress(120, .8, false)
    assert(not timer.OnUpdate and track.fill == .8, "changing source cancels a queued credit")
    counter:setProgress(nil, 1, true)
    equal(track.value.text, "100 %", "guaranteed rewards retain their fixed bar")
end
do
    local ui = atlas.ui
    local originalTooltipLine = ui.tooltipLine
    local lines = {}
    ui.tooltipLine = function(text) lines[#lines + 1] = text end
    for _, mountID in ipairs({ 803, 1487, 1493 }) do
        local chain = atlas.questAcquisitionChains[mountID]
        local rate, estimated, fixed = ui.starterLootChance(atlas.attemptStages[mountID].item, chain.starter)
        equal(estimated, true, "starter rate is approximate")
        equal(ui.probabilityText(rate), "≈ 1 %", "starter tooltip preserves approximation")
        lines = {}
        ui.tooltipChanceNotes(rate, fixed)
        equal(table.concat(lines), "Шанс одинаков в каждой попытке.", "eligible starter attempts use one rate")
    end
    local cage = atlas.attemptStages[611].item
    local rate, _, fixed = ui.starterLootChance(cage, cage.item)
    lines = {}
    ui.tooltipChanceNotes(rate, fixed)
    ui.tooltipChanceNotes(nil, true)
    ui.tooltipChanceNotes(1, true)
    equal(#lines, 0, "combined, unknown and guaranteed chances need no rate notes")
    ui.tooltipLine = originalTooltipLine
end
do
    local mount = { id = 609, spell = 171617 }
    local guide = atlas.mountGuides[mount.id]
    for _, locale in ipairs({ "ruRU", "enUS" }) do
        language = locale
        local start = atlas.mountGuideSectionText(mount, guide.sections[1])
        for _, side in ipairs({ "Alliance", "Horde" }) do
            local crest = "|TInterface\\AddOns\\PawAtlas\\Media\\Controls\\" .. side .. ".tga:16:16|t\194\160"
            assert(start:find(crest .. "|cffffff00|Hquest:", 1, true), side .. " crest directly before quest link")
        end
        local route = atlas.mountGuideSectionText(mount, guide.sections[3])
        local nagrand = locale == "ruRU" and "Награнд" or "Nagrand"
        assert(route:find("|Hpawatlaszone:550|h" .. nagrand .. "|h", 1, true), "Draenor Nagrand opens its own map")
        assert(route:find("|Hpawatlaspoint:609:", 1, true), "the target waypoint is a separate link")
    end
    language = "ruRU"
end
do
    local space = "\194\160"
    local cave = "|Hpawatlaspoint:1794:70|hПещера|h"
    equal(atlas.ui.safeText(cave .. " → 2 000 · 3 × 5", true), cave .. " -> 2" .. space .. "000 · 3 × 5",
        "bundled fonts keep supported punctuation and waypoint links")
    equal(atlas.ui.safeText(cave .. " → 2 000 · 3 × 5"), cave .. " -> 2" .. space .. "000 / 3 x 5",
        "native fonts use safe punctuation without changing the waypoint")
    equal(atlas.ui.inlineLinks("Оставь 3 500 анимы и 1 200 000 золота."),
        "Оставь 3" .. space .. "500 анимы и 1" .. space .. "200" .. space .. "000 золота.",
        "keep thousands together even without a link")
    local numberedIcon = "|TInterface\\Icons\\Test 1 234:16|t"
    equal(atlas.ui.inlineLinks(numberedIcon .. " 2 500"), numberedIcon .. " 2" .. space .. "500",
        "binding a price preserves numeric texture paths")
    local pin = "|A:Waypoint-MapPin-Untracked:16:16|a"
    local link = "|Hpawatlaspoint:961:1|h"
    equal(atlas.ui.inlineLinks("Go to " .. link .. pin .. " 50.8, 54.0|h now"),
        "Go to " .. link .. pin .. space .. "50.8," .. space .. "54.0|h now", "keep an inline waypoint together")
    local icon, color, mount = "|TInterface\\Icons\\Test Icon:16|t", "|cffa335ee", "|Hspell:123|h"
    local dotted = atlas.ui.inlineLinks(link .. pin .. " 50.8, 54.0|h|r. Next")
    equal(dotted, link .. pin .. space .. "50.8," .. space .. "54.0|r.|h Next", "waypoint takes its punctuation")
    equal(atlas.ui.inlineLinks(dotted), dotted, "punctuated waypoint is idempotent")
    local npc = "|Hpawatlasnpcid:1249:139365|hE.T.C.|h"
    equal(atlas.ui.sourceLinkText(atlas.ui.inlineLinks(npc .. "?!")), npc,
        "decorated NPC links keep intrinsic punctuation in tooltip and chat text")
    equal(atlas.ui.inlineLinks(icon .. " " .. color .. mount .. "Two Words|h|r"),
        color .. mount .. icon .. space .. "Two" .. space .. "Words|h|r", "keep the mount icon and name together, preserving the texture path")
    for _, case in ipairs({ { "1000", "×", color, "|Hcurrency:1220|h" },
        { "1,500", "×", color, "|Hitem:225950|h" }, { "2" .. space .. "500", "x", color, "|Hcurrency:1813|h" },
        { "25", "x", "|cff0070dd", "|Hitem:234741|h" }, { "6", "x", "", "|Hitem:123|h" } }) do
        local count, sign, tint, target = unpack(case)
        local source = "Cost " .. count .. " " .. sign .. " " .. tint .. target .. icon .. " [Two Words]|h."
        local expected = "Cost " .. target .. count .. space .. sign .. space .. tint .. icon .. space
            .. "[Two" .. space .. "Words]|r.|h"
        equal(atlas.ui.inlineLinks(source), expected, "resource count and icon share one display link")
        equal(atlas.ui.inlineLinks(expected), expected, "resource grouping is idempotent")
    end

    assert(loadfile("Data/RecentMountGuides.lua"))("PawAtlas", atlas)
    assert(loadfile("UI/MountGuide.lua"))("PawAtlas", atlas)
    do
        local oldLog, oldLink, oldTimer, oldTime = C_QuestLog, GetQuestLink, C_Timer, GetTime
        local now, timers, requests, titles = 0, {}, {}, { [63772] = "Air support" }
        GetQuestLink = nil
        GetTime = function() return now end
        C_Timer = { After = function(delay, callback) timers[#timers + 1] = { delay, callback } end }
        C_QuestLog = {
            GetTitleForQuestID = function(id) return titles[id] end,
            RequestLoadQuestByID = function(id) requests[id] = (requests[id] or 0) + 1 end,
        }
        local function tick()
            local job = assert(table.remove(timers, 1))
            now = now + job[1]
            job[2]()
        end
        local window = { questTitleChecks = {}, IsVisible = function() return true end }
        local row = { body = { IsShown = function() return true end } }
        local function render(id)
            local refs = { quest = { [id] = { [row] = true }, [63772] = { [row] = true } } }
            local text = ("{quest:%d} {quest:63772} {quest:%d}"):format(id, id)
            row.caption = atlas.mountGuideSectionText({ id = 1491 }, { text = text, englishText = text })
            atlas.ui.watchGuideQuestTitles(window, refs, row.caption, function(kind, loaded)
                assert(kind == "quest" and loaded == id)
                render(id)
            end)
        end
        render(990045)
        render(990045)
        equal(#timers, 1, "duplicate placeholders and rerenders share one check")
        tick()
        equal(requests[990045], 2, "lost event triggers a retry for an open note")
        titles[990045] = "Late title"
        tick()
        assert(row.caption:find("|Hquest:990045:0|h[Late title]|h", 1, true) and #timers == 0,
            "a late title without another event refreshes the open note")
        language = "enUS"
        render(990051)
        tick(); tick(); tick()
        assert(requests[990051] == 3 and #timers == 0, "missing titles have a bounded retry budget")
        render(63951)
        local coldCaption = row.caption
        assert(coldCaption:find("|Hquest:63951:0|h[A Shady Place]|h", 1, true) and requests[63951] == 1,
            "an exact quest title appears immediately while the native request is pending")
        tick()
        assert(row.caption == coldCaption and requests[63951] == 2 and #timers == 1,
            "the displayed reference does not stop recovery after a lost request")
        titles[63951] = "Название из игры"
        tick()
        assert(row.caption:find("|h[Название из игры]|h", 1, true) and #timers == 0,
            "late client data replaces a displayed fallback even without another event or manual redraw")
        language = "ruRU"
        local request = C_QuestLog.RequestLoadQuestByID
        C_QuestLog.RequestLoadQuestByID = nil
        assert(atlas.sourceInlineLinks("{quest:63545}"):find("|h[Разработка плана]|h", 1, true),
            "clients without a request API still use the localized reference")
        C_QuestLog.RequestLoadQuestByID = request
        render(63836)
        window.folded = true
        tick()
        assert(requests[63836] == 1 and not row.caption, "unfolding will reread the title without a hidden request")
        window.folded = false
        render(63836)
        window.questTitleChecks = {}
        tick()
        assert(requests[63836] == 1 and #timers == 0, "switching mounts cancels old checks")
        render(63836)
        local sameTitle = assert(atlas.referenceNames.quest[63836])[1]
        assert(row.caption:find("|Hquest:63836:0|h[" .. sameTitle .. "]|h", 1, true))
        GetQuestLink = function(id)
            if id == 63836 then return "|Hquest:63836:80|h[" .. sameTitle .. "]|h" end
        end
        tick()
        assert(row.caption:find("|Hquest:63836:80|h[" .. sameTitle .. "]|h", 1, true) and #timers == 0,
            "a native link replaces reference payload even when the displayed title agrees")
        GetQuestLink = nil
        titles[63772] = nil
        local both = { quest = { [63545] = { [row] = true }, [63772] = { [row] = true } } }
        row.caption = atlas.sourceInlineLinks("{quest:63545} {quest:63772}")
        local refreshedIDs = {}
        atlas.ui.watchGuideQuestTitles(window, both, row.caption, function(_, id)
            refreshedIDs[id], row.caption = true, nil
        end)
        titles[63545], titles[63772] = "Live plan title", "Live support title"
        tick(); tick()
        local refreshed = atlas.sourceInlineLinks("{quest:63545} {quest:63772}")
        assert(refreshedIDs[63545] and refreshedIDs[63772] and refreshed:find("Live plan title", 1, true)
            and refreshed:find("Live support title", 1, true) and #timers == 0,
            "two missing titles in the same row resolve before its queued redraw")
        language = "ruRU"
        C_QuestLog, GetQuestLink, C_Timer, GetTime = oldLog, oldLink, oldTimer, oldTime
    end
    do
        for _, side in ipairs({ "Alliance", "Horde" }) do
            local id = side == "Alliance" and 38253 or 38567
            local raw = atlas.sourceGuideText({ id = 772 }, "{side:" .. side .. "} {quest:" .. id .. "}")
            for _, mark in ipairs({ false, "personal", "warband" }) do
                local link = atlas.ui.markGuideQuestLinks(atlas.ui.scaleInlineIcons(raw), { [id] = mark })
                local pair = atlas.ui.inlineLinks(link)
                assert(pair:find(side .. ".tga", 1, true) and pair:find("|Hquest:" .. id .. ":", 1, true))
                assert(atlas.ui.needsInlineWrap(pair), "a faction crest needs wrapping even without a completion mark")
                equal(atlas.ui.wrapInlineResources("Before " .. pair, #pair, string.len), "Before\n" .. pair,
                    "the faction crest, optional mark and native link move together")
            end
        end
        local guide = atlas.mountGuides[2511]
        local mount = { id = 2511, spell = guide.spell }
        local states = { [84967] = "personal", [89345] = "warband" }
        for _, locale in ipairs({ "ruRU", "enUS" }) do
            language = locale
            local raw = atlas.mountGuideSectionText(mount, guide.sections[1])
            equal(atlas.ui.markGuideQuestLinks(raw, {}), raw, "unmarked quest links remain native")
            local marked = atlas.ui.markGuideQuestLinks(raw, states)
            local clean, count = marked:gsub("|Hpawatlasquestmark:%d+:%a+|h|A:[^|]+|a|h" .. space, "")
            equal(count, 2, "only the two completed prerequisites are marked")
            equal(clean, raw, "marks leave native quest links and both references to the final quest intact")
            local formatted = atlas.ui.inlineLinks(marked)
            for id, state in pairs(states) do
                local icon = state == "personal" and "ui-questtracker-tracker-check" or "warband-completed-icon"
                local badge = ("|Hpawatlasquestmark:%d:%s|h|A:%s:0:0|a|h"):format(id, state, icon)
                local quest = assert(formatted:match("|Hquest:" .. id .. ":[^|]*|h.-|h"))
                local pair = badge .. space .. quest
                assert(formatted:find(pair, 1, true), "the icon and the native quest have separate hover targets")
                equal(atlas.ui.wrapInlineResources("Before " .. pair, #pair, string.len), "Before\n" .. pair,
                    "the quest mark moves with its link")
            end
        end
        language = "ruRU"
    end
    do
        local oldItem, oldLog = C_Item, C_QuestLog
        local fragments, invitation, active, finished = 599, 0, nil, nil
        C_Item = { GetItemCount = function(id, bank, _, reagents, warband)
            if id == 134095 then
                assert(not (bank or reagents or warband), "archaeology fragments belong to this character")
                return fragments
            end
            if id == 140495 then return invitation end
        end }
        C_QuestLog = {
            IsOnQuest = function(id) return active == id end,
            IsQuestFlaggedCompleted = function(id) return finished == id end,
        }
        local bones = atlas.mountGuides[779].sections[2]
        local function boneProgress()
            return atlas.cardCollectionProgress({ id = 779, spell = 196681 }, {}, { key = "profession", state = "current" })
        end
        equal(boneProgress().collected, 599, "the archaeology card follows the personal fragment count")
        equal(boneProgress().required, 600, "the archaeology card and guide share the same target")
        local hunt = atlas.mountGuides[656].sections
        local done = atlas.progressGuideSectionCompleted
        assert(not done(bones) and not done(hunt[1]))
        fragments, invitation = 600, 1
        assert(done(bones) and done(hunt[1]) and not done(hunt[2]))
        active = 41193
        C_QuestLog.GetQuestObjectives = function(id)
            assert(id == 41193)
            return { { numRequired = 1, numFulfilled = 0 }, { numRequired = 600, numFulfilled = 600 } }
        end
        equal(boneProgress().collected, 600, "quest and inventory counts are not added together")
        fragments = 0
        assert(done(bones) and boneProgress().collected == 600, "the active objective also works without bag slots")
        fragments, invitation, active, finished = 0, 0, 44057, 41193
        assert(not boneProgress(), "turning in the fragments restores the reward row")
        assert(done(bones) and done(hunt[1]) and not done(hunt[2]), "quest items can be consumed")
        active, finished = nil, 44057
        equal(boneProgress().collected, 0, "inactive objectives cannot supply another character's progress")
        assert(done(hunt[1]) and done(hunt[2]) and not done(hunt[3]))
        C_Item, C_QuestLog = oldItem, oldLog
    end
    do
        local oldItem, oldLog, oldObjective = C_Item, C_QuestLog, GetQuestObjectiveInfo
        for _, case in ipairs({ { 1507, 187153, 64376, 4 }, { 1510, 187054, 64274, 7 } }) do
            local id, item, quest, delivered = unpack(case)
            local mount = { id = id, spell = atlas.mountGuides[id].spell }
            local held, finished = 2, false
            C_Item = { GetItemCount = function(key, bank, _, reagents, warband)
                assert(key == item and not (bank or reagents or warband))
                return held
            end }
            C_QuestLog = { IsQuestFlaggedCompleted = function(key) return key == quest and finished end,
                IsQuestFlaggedCompletedOnAccount = function() return true end }
            GetQuestObjectiveInfo = function(key, index, cached)
                assert(key == quest and index == 0 and cached == false)
                return "", "progressbar", false, delivered, 10
            end
            local function progress()
                return assert(atlas.cardCollectionProgress(mount, {}, { key = "progress", state = "current" }))
            end
            local p = progress()
            assert(p.required == 10 and p.item == item and p.held == 2 and p.collected == delivered)
            assert(not p.attempts and not p.perAttempt)
            held = 0
            equal(progress().collected, delivered, "losing items is not a delivery")
            delivered = 0
            equal(progress().collected, 0, "a reported zero is known")
            delivered = 11
            equal(progress().collected, nil, "invalid objective progress is unknown")
            GetQuestObjectiveInfo = nil
            assert(progress().collected == nil and progress().held == 0, "missing personal progress stays unknown")
            finished = true
            equal(progress().collected, 10, "personal completion survives a missing objective")
        end
        C_Item, C_QuestLog, GetQuestObjectiveInfo = oldItem, oldLog, oldObjective
    end
    do
        local oldParent, oldTooltip = UIParent, GameTooltip
        local measure = { Hide = function() end }
        function measure:SetText(text) self.text = text end
        function measure:GetUnboundedStringWidth()
            local width = 0
            for line in self.text:gmatch("[^\n]+") do
                local caption = line:gsub("|H[^|]+|h", ""):gsub("|h", ""):gsub("|T[^|]+|t", "XX")
                width = math.max(width, #caption * 8)
            end
            return width
        end
        UIParent = { CreateFontString = function() return measure end }
        local displayed, wrapping
        GameTooltip = { AddLine = function(_, text, _, _, _, wrap) displayed, wrapping = text, wrap end }
        local prefix = "A description before the item"
        local item = "|Hitem:153191|h|T123:16:16|t [Cracked Fel-Spotted Egg]|h"
        atlas.ui.tooltipLine(prefix .. " " .. item, 1, 1, 1, true)
        equal(displayed, prefix .. "\n" .. atlas.ui.inlineLinks(item:gsub(":16:16", ":0:0")),
            "wrap before the entire item link and match the tooltip font")
        assert(not wrapping, "do not let the tooltip split the texture onto a line of its own")
        atlas.ui.tooltipLine(item:gsub("Cracked", string.rep("Long ", 12)), 1, 1, 1, true)
        assert(wrapping and displayed:find("Long Long", 1, true), "long item names remain readable")
        UIParent, GameTooltip = oldParent, oldTooltip
    end
    local previousItemAPI, previousCurrencyAPI = C_Item, C_CurrencyInfo
    C_CurrencyInfo = { GetCurrencyInfo = function(id)
        if id == 1813 then return { iconFileID = 3528288, quality = 1 } end
    end }
    C_Item = {
        GetItemIconByID = function() return 132165 end,
        GetItemInfo = function(id)
            return nil, "|cnIQ2_COLOR:|Hitem:" .. id .. "|h[Cached item]|h|r", 2
        end,
    }
    local torcali = { id = 1249, spell = 297560 }
    local section = atlas.mountGuides[torcali.id].sections[2]
    local dredwing = { id = 1376, spell = 312777 }
    local purchase = atlas.sourceMountGuide(dredwing, { covenantVariant = 2 }).sections[2]
    for _, locale in ipairs({ "ruRU", "enUS" }) do
        language = locale
        local caption = atlas.mountGuideSectionText(torcali, section)
        for _, native in ipairs({ false, true }) do
            local formatted = atlas.ui.inlineLinks(native and atlas.ui.safeText(caption) or caption)
            assert(atlas.ui.hasInlineResourceCount(formatted))
            local resource = assert(formatted:match("|Hitem:160975|h.-|h"))
            local sign = native and "x" or "×"
            assert(resource:find("|h8" .. space .. sign .. space .. "|cnIQ2_COLOR:|T132165:16:16|t" .. space, 1, true))
            assert(resource:find("|r.|h", 1, true))
            equal(atlas.ui.sourceLinkText(resource), resource:gsub("|r%.|h$", "|h|r"),
                "counted item keeps its color reset when stripping punctuation")
            assert(formatted:find("|Hitem:150347|h10" .. space .. sign .. space, 1, true))
            local function measure(line)
                local visible = line:gsub("|cn[%w_]+:", ""):gsub("|H[^|]+|h", ""):gsub("|h", ""):gsub("|r", "")
                visible = visible:gsub("|T[^|]+|t", string.rep("x", 16))
                return #visible
            end
            local prefix = "Collect "
            local width = measure(resource) + 1
            equal(atlas.ui.wrapInlineResources(prefix .. resource, width, measure), "Collect\n" .. resource,
                "move the entire Torcali resource to the next line")
            equal(atlas.ui.wrapInlineResources(prefix .. resource, width + #prefix, measure), prefix .. resource,
                "keep the Torcali resource on a line with sufficient width")
            local price = atlas.mountGuideSectionText(dredwing, purchase)
            price = atlas.ui.inlineLinks(native and atlas.ui.safeText(price) or price)
            local anima = assert(price:match("|Hcurrency:1813|h.-|h"))
            local amount = locale == "ruRU" and "5" .. space .. "000" or "5,000"
            assert(anima:find("|h" .. amount .. space .. sign .. space, 1, true), "Temel's full price belongs to the currency link")
            assert(atlas.ui.hasInlineResourceCount(anima) and anima:find("|T3528288:16:16|t", 1, true))
            equal(atlas.ui.wrapInlineResources(prefix .. anima, measure(anima) + 1, measure),
                "Collect\n" .. anima, "move the entire grouped price with its icon and punctuation")
            for _, value in ipairs({ resource, anima }) do
                local narrow = atlas.ui.wrapInlineResources(prefix .. value, measure(value) - 1, measure)
                local start, name = value:match("^(.-%[)(.*)$")
                equal(narrow, "Collect\n" .. start .. name:gsub(space, " "), "allow only the long resource name to wrap")
            end
        end
    end
    language, C_Item, C_CurrencyInfo = "ruRU", previousItemAPI, previousCurrencyAPI
end
assert(loadfile("UI/DifficultyBadge.lua"))("PawAtlas", atlas)
do
    local previousMapAPI, previousFactionCheck = C_Map, atlas.sourceAvailableToCharacter
    C_Map = { GetMapInfo = function(id) return { mapID = id } end }
    for _, route in ipairs({ { 264, { 136, 137 }, 117 }, { 1252, { 1490 }, 1462 }, { 117, { 319, 320, 321 }, 327 },
        { 246, { 141 }, 114 }, { 410, { 337 }, 50 }, { 419, { 333 }, 95 } }) do
        local kind = (route[1] == 117 or route[1] == 246) and "Рейд" or "Подземелье"
        local view = { id = route[1], sourceMaps = route[2], sourcePlaceKind = kind }
        local points = assert(atlas.instanceEntrancePoints(view), "the cold journal can use confirmed instance floors for " .. route[1])
        equal(#points, 1, "floors in one instance lead to a single confirmed entrance")
        equal(points[1].map, route[3], "the entrance uses the actual outdoor map")
        equal(view.journalInstance, nil, "coordinate fallback does not change the journal link")
    end
    equal(atlas.instanceEntrancePoints({ sourceMaps = { 137, 1490 }, sourcePlaceKind = "Подземелье" }), nil,
        "do not choose an entrance from competing instance floors")
    equal(atlas.instanceEntrancePoints({ sourceMap = 319, sourcePlaceKind = "Открытый мир" }), nil,
        "a world route does not inherit an instance entrance")
    local stratholme = atlas.dropSourceInfo[69].journalInstance
    equal(stratholme, 1292, "Deathcharger identifies the service wing of the shared Stratholme map")
    equal(atlas.instanceEntrancePoints({ journalInstance = 236, sourcePlaceKind = "Подземелье" }), nil,
        "the Main Gate journal cannot use the service entrance's pin")
    local service = assert(atlas.instanceEntrancePoints({ journalInstance = stratholme, sourcePlaceKind = "Подземелье" }))[1]
    equal(service.map, 23, "the service entrance is in Eastern Plaguelands")
    equal(service.x, .435, "Stratholme service entrance x coordinate")
    equal(service.y, .192, "Stratholme service entrance y coordinate")
    for _, route in ipairs({ { 517, 64403, 390, 3 }, { 612, 50990, 550, 5 }, { 614, 50981, 550, 5 }, { 636, 50883, 539, 6 } }) do
        local points = atlas.mountLocations({ id = route[1] }, nil, true)
        equal(#points, route[4], "confirmed patrol locations are distinct")
        for _, point in ipairs(points) do
            equal(point.map, route[3], "the route stays on the correct expansion's map")
            equal(point.npc, route[2], "each point is associated with the exact NPC")
            equal(point.kind, "sighting", "patrol locations are recorded as sightings")
        end
    end
    atlas.sourceAvailableToCharacter = function(npc, faction)
        return not atlas.npcSourceFactions[npc] or atlas.npcSourceFactions[npc] == faction
    end
    for _, example in ipairs({ { "Alliance", 213665, 37, .303, .914 }, { "Horde", 218738, 1, .444, .351 } }) do
        local points = atlas.mountLocations({ id = 2023 }, example[1], true)
        equal(#points, 1, "Daetan's other faction spawn is omitted")
        equal(points[1].npc, example[2], "Daetan's NPC variant belongs to the current faction")
        equal(points[1].map, example[3], "Daetan's location belongs to the current faction")
        equal(points[1].x, example[4], "Daetan's confirmed x coordinate")
        equal(points[1].y, example[5], "Daetan's confirmed y coordinate")
    end
    local visions = {}
    for _, point in ipairs(atlas.mountLocations({ id = 2178 }, nil, true)) do
        equal(point.npc, 239581, "the trash pile sights are tied to Nesting Swarmite")
        visions[point.map] = (visions[point.map] or 0) + 1
    end
    equal(visions[2403], 5, "Swarmite sightings remain available in revisited Orgrimmar")
    equal(visions[2404], 5, "Swarmite sightings remain available in revisited Stormwind")
    C_Map, atlas.sourceAvailableToCharacter = previousMapAPI, previousFactionCheck
end
local inlineItems = "Bring {item:10:First item} and {item:20:Second item}."
equal(atlas.normalizeSource(inlineItems), inlineItems, "inline item markup is not a source heading")
equal(atlas.normalizeSource("|cFFFFD200Торговец:|r искатель зари Крисек|n|cFFFFD200в:|r Танаанские джунгли"),
    "Торговец: искатель зари Крисек\nМесто: Танаанские джунгли", "native ruRU location header is a structured field")
equal(atlas.normalizeSource("в: обычный текст\nИщи в: Танаанских джунглях"),
    "в: обычный текст\nИщи в: Танаанских джунглях", "an unstyled preposition is not a place field")
local deathKnightGrant = atlas.directMountGrants[221]
for _, sentence in ipairs({ deathKnightGrant.text, deathKnightGrant.englishText }) do
    equal(atlas.normalizeSource(sentence), sentence, "inline quest markup is not a source heading")
end
equal(atlas.decorateSource({ id = 221, journalSourceRaw = deathKnightGrant.text }),
    "В начальной цепочке рыцаря смерти выполни задание |cffffff00|Hquest:12687:0|h["
        .. assert(atlas.referenceNames.quest[12687])[1] .. "]|h|r.",
    "native hyperlink survives the full card decoration path with a cold quest cache")
local alternativeQuestMounts = { 1615, 1616, 1653, 1655, 1657, 1659, 1683, 1684, 1685, 1686 }
for _, locale in ipairs({ "ruRU", "enUS" }) do
    language = locale
    for _, id in ipairs(alternativeQuestMounts) do
        local reward = atlas.questMountRewards[id]
        local choice = assert(atlas.extraQuestRewardSource({ id = id, spell = reward.spell }))
        local rendered = atlas.decorateSource(choice.view)
        for _, quest in ipairs(reward.quests) do
            local title = assert(atlas.referenceNames.quest[quest.id])[locale == "ruRU" and 1 or 2]
            local link = ("|Hquest:%d:0|h[%s]|h"):format(quest.id, title)
            assert(rendered:find(link, 1, true), "alternate quest route must contain the exact native link " .. id)
        end
        assert(not rendered:find("{[Qq]uest:") and not rendered:find("[[", 1, true),
            "alternative quest UI must not expose its markup " .. id)
    end
end
language = "ruRU"

do
    local oldFaction, oldLanguage = UnitFactionGroup, language
    local function shortGuide(id, kind, source)
        local entry = atlas.achievementSources[id] or atlas.directMountGrants[id]
        local mount = { id = id, kind = kind or "Достижение", spell = entry.spell, journalSourceRaw = source or "" }
        local choice = assert(atlas.mountSourceChoices(mount)[1])
        assert(not atlas.acquisitionNoteText(mount, choice), "instructions must not repeat on the card")
        local guide = assert(atlas.sourceMountGuide(mount, choice))
        equal(#guide.sections, 1, "short guides have one step")
        local section = guide.sections[1]
        assert(section.title == "С чего начать" and section.englishTitle == "Getting started")
        assert(section.completionMount == id or section.liveProgress and (section.completionStep
            or section.completionAchievement == entry.candidates[1].id))
        local text = atlas.mountGuideSectionText(mount, section)
        assert(not text:find("90-", 1, true) and not text:find("level 90", 1, true))
        return text, section
    end
    for _, locale in ipairs({ "ruRU", "enUS" }) do
        language = locale
        local english = locale == "enUS"
        local languageIndex = english and 2 or 1
        local grant = atlas.directMountGrants[762]
        local raw = english and grant.englishText or grant.text
        local mission = atlas.decorateSource({ id = 762, spell = grant.spell, journalSourceRaw = raw })
        assert(mission:find("|Hpawatlasmission:679", 1, true) and not mission:find("675", 1, true))
        assert(shortGuide(762, "Квест", raw):find("675", 1, true))
        UnitFactionGroup = nil
        local both = shortGuide(772)
        assert(both:find("|Hquest:38253:", 1, true) and both:find("|Hquest:38567:", 1, true))
        for _, faction in ipairs({ "Horde", "Alliance" }) do
            UnitFactionGroup = function() return faction end
            local alliance = faction == "Alliance"
            local tanaan, base = shortGuide(772)
            local islands, travel = shortGuide(1224)
            assert(tanaan:find(alliance and "|Hquest:38253:" or "|Hquest:38567:", 1, true))
            assert(not tanaan:find(alliance and "|Hquest:38567:" or "|Hquest:38253:", 1, true))
            equal(base.completionStep, alliance and 38446 or 38001, "Tanaan uses the last quest for this faction")
            assert(tanaan:find("|Hquest:" .. base.completionStep .. ":", 1, true))
            assert(islands:find(alliance and "|Hquest:56031:" or "|Hquest:56030:", 1, true))
            equal(travel.completionStep, alliance and 54088 or 55646, "Mechagon uses the correct faction")
            assert(islands:find("|Hquest:" .. travel.completionStep .. ":", 1, true))
            for _, id in ipairs({ 1245, 1246 }) do
                assert(atlas.achievementSources[id].candidates[1].id == 13517 and not atlas.acquisitionNotes[id]
                    and not atlas.mountGuides[id], "the achievement already lists both campaigns")
            end
        end
        assert(shortGuide(2829):find("|Hpawatlaspoint:2829:1|h", 1, true))
        local nemesis = shortGuide(3029)
        assert(nemesis:find("??", 1, true) and nemesis:find("|Hachievement:62895", 1, true))
        assert(shortGuide(3144):find("|Hquest:98832:", 1, true))
        for _, id in ipairs({ 2988, 2990, 3033 }) do
            local text = shortGuide(id, "Торговец", atlas.journalSourceDetails[id].replacesSource[languageIndex])
            assert(text:find("|Hquest:96048:", 1, true) and text:find("|Hpawatlaspoint:" .. id .. ":2|h", 1, true))
            if id == 3033 then assert(text:find(english and "Heroic" or "героический", 1, true)) end
        end
        local journal = atlas.journalSourceDetails[2915].replacesSource[languageIndex]
        local mount = { id = 2915, spell = 1271698, kind = "Торговец",
            journalSourceRaw = journal .. "|Hcurrency:3316|h|Ticon:0|t|h" }
        local choices = atlas.mountSourceChoices(mount)
        equal(#choices, 1, "Vornin sells the mount through a single route")
        equal(#atlas.vendorAchievementRequirements(mount), 2, "both Vornin achievements are required")
        local vendor = assert(choices[1].vendor)
        local body = atlas.decorateSource({ id = mount.id, spell = mount.spell, vendorName = vendor.name,
            journalSourceRaw = vendor.conditions })
        assert(body:find("|Hachievement:62563|", 1, true) and body:find("|Hachievement:62562|", 1, true))
        assert(body:find("|Hcurrency:3316|", 1, true), "the native price link remains intact")
        mount.journalSourceRaw = journal:gsub(english and "Sergeant Vornin" or "сержант Ворнин", "Other")
        equal(#atlas.vendorAchievementRequirements(mount), 1, "another vendor must not inherit Vornin's extra condition")
        mount.journalSourceRaw = journal .. "\n" .. (english and "Achievement: Ritual Site Disruptor" or "Достижение: Обезвреживание ритуалов")
        equal(#atlas.vendorAchievementRequirements(mount), 2, "a complete live journal must not duplicate the second condition")
    end
    UnitFactionGroup, language = oldFaction, oldLanguage
end

local entries, ids = {}, {}
local journalCalls = { list = 0, info = 0, extra = 0 }
local function add(id, category, source, spell)
    entries[id] = { category = category, source = source, spell = spell or id,
        name = atlas.englishNames[id] or tostring(id), collected = false }
    ids[#ids + 1] = id
end
C_MountJournal = {
    GetMountIDs = function()
        journalCalls.list = journalCalls.list + 1
        return ids
    end,
    GetMountInfoByID = function(id)
        journalCalls.info = journalCalls.info + 1
        journalCalls.lastID = id
        local entry = entries[id]
        if entry then
            return entry.name, entry.spell, nil, false, true, entry.category, false, false, nil, entry.hidden, entry.collected, id
        end
    end,
    GetMountInfoExtraByID = function(id)
        journalCalls.extra = journalCalls.extra + 1
        local entry = entries[id]
        if entry then return nil, "", entry.source end
    end,
}

-- API indices are BATTLE_PET_SOURCE_1..12, rather than DB2's 0..11.
local expected = { "Добыча", "Квест", "Торговец", "Профессия", "Битвы питомцев", "Достижение",
    "Событие", "Акция", "Карточная игра", "Магазин", "Исследование", "Торговая лавка" }
for category = 1, #expected do add(90000 + category, category, "") end
for _, category in ipairs({ -1, 0, 13 }) do add(91000 + category, category, "") end
local conservatoryJournal = {
    ruRU = "|cFFFFD200Ковенант: |rночной народец|n|cFFFFD200Зона: |rАрденвельд",
    enUS = "|cFFFFD200Covenant: |rNight Fae|n|cFFFFD200Zone: |rArdenweald",
}
local venthyrJournal = {
    ruRU = "|cFFFFD200Ковенант: |rвентиры|n|cFFFFD200Зона: |rРевендрет",
    enUS = "|cFFFFD200Covenant: |rVenthyr|n|cFFFFD200Zone: |rRevendreth",
}
local kyrianJournal = {
    ruRU = "|cFFFFD200Ковенант: |rкирии|n|cFFFFD200Зона: |rБастион",
    enUS = "|cFFFFD200Covenant: |rKyrian|n|cFFFFD200Zone: |rBastion",
}
add(1355, 0, conservatoryJournal.ruRU, 332244)
add(1358, 1, conservatoryJournal.ruRU, 332247)
add(1387, 1, venthyrJournal.ruRU, 332949)
add(1389, 1, venthyrJournal.ruRU, 333023)
add(1394, 0, kyrianJournal.ruRU, 334382)
add(1409, 4, "Профессия: сшивание поганищ\nЗона: Малдраксус", 336041)
add(1367, 6, 'Достижение: "Как здорово, что все мы здесь"\nКатегория: обители ковенантов', 332460)
add(1371, 6, 'Достижение: "Чем заняться после смерти"\nКатегория: обители ковенантов', 332467)
add(1401, 0, kyrianJournal.ruRU, 334408)
add(1402, 0, kyrianJournal.ruRU, 334409)
add(1429, 3, "Торговец: Паутинник\nЗона: Арденвельд", 342667)

-- Real zone-only journal sources have no Drop heading to mask a wrong index.
-- Rarity CE DB/Mounts/BattleForAzeroth.lua links each spell/item to NPC loot.
local zoneDrops = {
    { 928, 237286, 163576, "Vol'dun" },
    { 956, 243795, 163575, "Nazmir" },
    { 1018, 260174, 163574, "Drustvar" },
    { 1019, 260175, 163573, "Stormsong Valley" },
}
for _, entry in ipairs(zoneDrops) do add(entry[1], 1, "Zone: " .. entry[4], entry[2]) end
add(781, 7, "|cFFFFD200Событие:|r подземелья в режиме путешествия во времени", 201098)
add(92001, 1, "Quest: Current route")
add(92002, 2, "Drop: Current source\nZone: Open world")
add(92003, 1, "Задание: Текущий маршрут")
add(92004, 2, "Источник: Текущая добыча\nЗона: Открытый мир")
add(92005, 1, "Legacy")
add(92006, 2, nil)
add(92008, 1, "Drop: Rare\n\nAchievement: A separate route")
add(92009, 1, "Drop: A note mentions an achievement")
add(631, 1, "|cFFFFD200Задание гарнизона:|r Это корабль... нет, самолет... Нет, это просто речное чудище.|n", 171826)
add(92010, 0, "Feats of Strength: A real source")
add(92011, 1, "Exploration: A real source")
add(92012, 1, "Bring supplies: food and water.\nZone: Open world")
add(92013, 1, "Drop: {item:269836:Chubs}\nZone: Open world")
add(1324, 11, "Zone: Vol'dun", 316493)
add(1469, 1, "|cFFFFD200IПредмет: |rпустой магмовый панцирь|n|cFFFFD200Зона: |rБерега Пробуждения", 350219)
add(1674, 3, "|cFFFFD200Торговец:|r Зон'воги|n|cFFFFD200Зона:|r Лазурный Простор|n|n", 385738)
add(1511, 1, "Зона: Кортия", 354362)
add(1774, 1, "|cFFFFD200Открытие:|r Отвага|n|cFFFFD200Зона:|r Наксрамас", 413922)
add(3172, 0, "|cFFFFD200Событие:|r Зимний Покров|n|cFFFFD200Источник:|r Гринч", 1321944)
for id, spell in pairs({ [616] = 171624, [626] = 171635, [642] = 171836, [649] = 171843 }) do
    add(id, 1, "|cFFFFD200Источник:|r забытые припасы налетчика", spell)
end
add(802, 11, "Зона: Азсуна", 215159)
add(1414, 1, "|cFFFFD200NPC:|r мертвая Савраска |n|cFFFFD200Зона:|r Ревендрет|n |n", 339588)
add(16, 4, "Profession: Fishing in Voidstorm", 3363)
add(312, 4, "Профессия: рыбная ловля", 64731)
add(982, 4, "Profession: Fishing", 253711)
add(1166, 4, "Profession: Fishing", 278803)
add(1434, 1, "Drop: Hirukon\nZone: Zereth Mortis", 342680)
add(250, 1, "Drop: Sartharion\nZone: The Obsidian Sanctum", 59571)
add(253, 1, "|cFFFFD200Источник:|r Сартарион", 59650)
add(2805, 1, "Drop: The Restless Heart\nZone: Windrunner Spire (Mythic)", 1263635)
add(2817, 1, "Drop: Degentrius\nZone: Magisters' Terrace (Mythic)", 1265784)
add(1369, 3, "Covenant: Necrolords\nVendor: Su Zettai\nZone: Maldraxxus\nCost: 3000", 332464)
add(1484, 1, "Covenant: Night Fae\nZone: Ardenweald", 353856)
add(1395, 1, "|cFFFFD200Ковенант: |rкирии|n|cFFFFD200Зона: |rБастион", 334386)
for _, id in ipairs({ 1305, 1309, 1422, 1423 }) do
    add(id, 1, "Приключения: Темные Земли", atlas.journalSourceDetails[id].spell)
end
add(1645, 1, "|cFFFFD200Источник:|r Приливы Снов", 374278)
add(1672, 0, "|cFFFFD200Источник:|r яйцо Зенет|n|cFFFFD200Зона:|r равнины Он'ары", 385266)
add(1438, 0, "|cFFFFD200Источник:|r сочащееся яйцо некроската|n", 344574)
add(1439, 0, "|cFFFFD200Drop:|r Oozing Necroray Egg|n", 344576)
add(1440, 0, "|cFFFFD200Источник:|r сочащееся яйцо некроската|n", 344575)
add(1671, 3, "Vendor: Celestine of the Harvest\nZone: Thaldraszus\nCost: 1000|Hitem:207026|h[Dreamsurge Coalescence]|h", 385262)
add(2950, 1, "Drop: Rotmire\nLocation: Sporefall", 1284973)
add(2821, 6, '|cFFFFD200Достижение: |r"Гладиатор: 2-й сезон Midnight"|n|cFFFFD200Категория: |rPvP', 1266211)
add(1351, 1, "|cFFFFD200PvP:|r Shadowlands, 1-й сезон|nСезонная награда", 327407)
add(2571, 1, "|cFFFFD200PvP:|r The War Within: Season 3|nRated Arena and Rated Battleground Season Reward", 1234821)
add(422, 6, "Achievement: Veteran of the Alliance II\nCategory: Rated Battleground", 100332)
add(3133, 8, "|cFFFFD200Промоакция|r", 1311627)
add(2781, -1, "", 1261369)
for _, id in ipairs({ 2779, 2961 }) do
    local detail = atlas.journalSourceDetails[id]
    add(id, 1, "|cFFFFD200Место проведения ритуалов:|r Разрушенный трон", detail.spell)
end
add(1943, 7, "|cFFFFD200Событие:|r 20-я годовщина World of Warcraft?|n", 428013)
local classicShopRewards = {
    { 1812, 424009, "Cataclysm Classic", "отдельно", "Sold separately" },
    { 2476, 1216422, "Mists of Pandaria Classic", "Зараженный ша", "Sha-Infused" },
    { 2477, 1216430, "Mists of Pandaria Classic", "Зараженный ша", "Sha-Infused" },
    { 2719, 1255246, "Burning Crusade Classic", "комплекты Запределья", "Outland" },
    { 2732, 1256677, "Burning Crusade Classic", "комплекты Запределья", "Outland" },
}
for _, row in ipairs(classicShopRewards) do
    local heading = row[1] == 2719 and "Событие:" or "Промоакция:"
    add(row[1], 8, "|cFFFFD200" .. heading .. "|r " .. row[3], row[2])
end
local function checkClassicShopRewards(english)
    for _, row in ipairs(classicShopRewards) do
        local mount = assert(atlas.mountByID(row[1]))
        local route = atlas.classifyMountSource(mount)
        equal(route.key, "purchase", "Classic shop rewards belong to the purchase filter")
        equal(route.subtype, "Внутриигровой магазин", "the card identifies the shop")
        assert(atlas.decorateSource(mount):find(row[english and 5 or 4], 1, true), "card should describe the product for " .. row[1])
    end
end
add(1794, 6, "|cFFFFD200Achievement: |rWhodunnit?|n|cFFFFD200Event: |rSecrets of Azeroth", 418078)
add(17, 1, "|cFFFFD200Класс: |rчернокнижник", 5784)
add(84, 1, "|cFFFFD200Paladin|r", 23214)
add(367, 1, "|cFFFFD200Legacy|r|n", 73629)
add(368, 2, "|cFFFFD200Задание.|r |n", 73630)
add(780, 1, "|cFFFFD200Класс:|r охотник на демонов", 200175)
add(221, 3, "|cFFFFD200Trainer:|r Death Knight|n", 48778)
add(937, 1, "|cFFFFD200Legacy|r |n", 239770)
add(201, 7, "|cFFFFD200Старинное|r", 43899)
add(764, 2, '|cFFFFD200Задание: |r"Темные воды"|n|cFFFFD200Зона: |rЛунная поляна', 189999)
add(2261, 6, "|cFFFFD200Событие:|r 20-я годовщина World of Warcraft", 463133)
add(1287, 8, "|cFFFFD200Пригласи друга |r", 307256)
add(1288, 8, "|cFFFFD200Recruit-a-Friend|r ", 307263)
add(1576, 5, '|cFFFFD200Достижение:|r "Судьбоносные рейды Темных Земель"|n', 366791)
add(1735, 7, "Zone: Zaralek Cavern\nEvent: Researchers Under Fire", 408651)
add(196, 9, "Vendor: Landro Longshot\nZone: Booty Bay", 42776)
add(1285, 6, 'Достижение: "А вот раньше на Альтераке..."\nКатегория: Альтеракская долина', 306421)
add(1958, 0, "", 431360)
add(1360, 1, "|cFFFFD200Область: |rчащоба Туманной Завесы|n|cFFFFD200Зона: |rАрденвельд", 332252)
add(1503, 1, "|cFFFFD200Зона:|r Утроба", 354354)
add(222, 8, "Recruit-a-Friend", 48954)
add(224, 8, "Recruit-a-Friend", 49322)
-- Equal names are not identities: keep a distinct collectible with this name.
add(92007, 8, "Recruit-a-Friend", 999007)
entries[92007].name = entries[224].name
add(1600, 2, '|cFFFFD200Задание: |r"Рыцарь крови"|n|cFFFFD200Зона: |rПризрачные земли|n|n'
    .. '|cFFFFD200Задание: |r"Слава син\'дорай"|n|cFFFFD200Зона: |rПризрачные земли', 370620)
add(1039, 3, "Vendor: Talutu\nZone: Zuldazar\n\nVendor: Tricky Nick\nZone: Tiragarde Sound", 264058)
add(606, 6, "Achievement: Boldly, You Sought the Power of Ragnaros", 170347)
add(1240, 6, "Achievement: Memories of Fel, Frost and Fire", 294197)
add(1944, 3, "|cFFFFD200Черный рынок|r", 428060)
add(2265, 10, "In-Game Shop", 465235)
for _, id in ipairs({ 2807, 2808 }) do
    local offer = atlas.reviewedVendorOffers[id]
    add(id, 7, offer.native[1]:gsub("\n", "|n"), offer.spell)
end

local covenantQuests = {
    { 1299, 312754, 58407 }, { 1302, 312759, 58159 }, { 1303, 312761, 60108 },
    { 1364, 332455, 59555 }, { 1368, 332462, 59020 }, { 1385, 332932, 58440 },
    { 1396, 334391, 58181 }, { 1400, 334406, 61697 },
}
for _, row in ipairs(covenantQuests) do
    local source = atlas.journalSourceDetails[row[1]].replacesSource[1]
    add(row[1], row[1] == 1385 and 2 or 1, source:gsub("\n", "|n"), row[2])
end
local drakeQuests = { [1563] = 66027, [1588] = 74563, [1589] = 68795, [1590] = 70220, [1591] = 66040 }
for id in pairs(drakeQuests) do
    local detail = atlas.questMountRewards[id].journalDetail
    add(id, 5, detail.replacesSource[1], detail.spell)
end

local eggAndCacheMounts = { 538, 539, 540, 1237 }
for _, id in ipairs(eggAndCacheMounts) do
    local detail = atlas.journalSourceDetails[id]
    add(id, 1, detail.replacesSource[1]:gsub("\n", "|n"), detail.spell)
end
local function checkEggAndCachePlaces(eggPlace, cachePlace)
    for _, id in ipairs(eggAndCacheMounts) do
        local mount = assert(atlas.mountByID(id))
        equal(mount.kind, "Добыча", "container keeps its loot source type")
        equal(#atlas.mountLocations(mount, nil, true), 0, "the confirmed zone gives no exact waypoint")
        if id == 1237 then
            local routes = assert(atlas.factionSources(mount))
            equal(#routes, 2, "both faction cache routes are retained")
            equal(routes[1].faction, "Alliance", "Ankoan Supplies belong to the Alliance")
            equal(routes[2].faction, "Horde", "Unshackled Supplies belong to the Horde")
            for _, route in ipairs(routes) do equal(route.place, cachePlace, "both cache routes belong to Nazjatar") end
        else
            equal(mount.place, eggPlace, "the fresh egg drops on the Isle of Giants")
            assert(not atlas.decorateSource(mount):find("|Hitem:94295", 1, true), "no duplicate egg paragraph under the hint")
            equal(atlas.heldItemForMount(id).item, 94295, "the tracked item row still shows the original egg")
        end
    end
end

do
    local readyIDs, timers, notifications = ids, {}, 0
    C_Timer = { After = function(delay, callback) timers[#timers + 1] = { delay, callback } end }
    atlas.onJournalChanged = function()
        notifications = notifications + 1
        equal(atlas.collection.total, #atlas.mounts, "only the final catalog is published")
    end
    local function flush(delay)
        local job = assert(table.remove(timers, 1), "expected a journal timer")
        equal(job[1], delay, "journal timer delay")
        job[2]()
    end
    local curatedTotal = #atlas.mounts
    ids = {}
    journalEvent("PLAYER_ENTERING_WORLD", false, false)
    equal(#timers, 0, "journal loading stays dormant without a consumer")
    equal(atlas.prepareJournal(), false, "preparation lets the window show before indexing")
    equal(atlas.prepareJournal(), false, "a second request shares the same queue")
    equal(#timers, 1, "only one initial timer is scheduled")
    equal(journalCalls.list, 0, "preparation defers membership enumeration")
    equal(journalCalls.info, 0, "preparation defers record reads")
    equal(atlas.collection, nil, "no collection exists before the first timer")

    local selectedID = readyIDs[1]
    local selected = assert(atlas.resolveJournalMount(selectedID), "a cold card can resolve its exact native ID")
    equal(atlas.resolveJournalMount(selectedID), selected, "reopening the early card reuses its data")
    equal(journalCalls.list, 0, "opening a cold card avoids membership reads")
    equal(journalCalls.info, 1, "opening a cold card reads just one native entry")
    equal(journalCalls.extra, 1, "opening a cold card indexes just one source")
    equal(atlas.collection, nil, "an early card never publishes a partial collection")
    equal(#atlas.mounts, curatedTotal, "an early result stays outside the catalog until publication")

    flush(0)
    equal(atlas.ensureJournal(), false, "synchronous consumers also report a missing membership list")
    equal(atlas.collection, nil, "empty membership does not publish a partial collection")
    equal(journalCalls.info, 1, "empty membership avoids mass record reads")
    for i = 1, 40 do ids[i] = readyIDs[i] end
    journalEvent("MOUNT_JOURNAL_SEARCH_UPDATED")
    journalEvent("MOUNT_JOURNAL_SEARCH_UPDATED")
    equal(#timers, 1, "empty-list retry survives an explicit ensure and coalesces search events")
    flush(.25)
    equal(journalCalls.list, 3, "each list request is explicit or queued once")
    equal(journalCalls.info, 33, "one frame reads at most 32 journal rows")
    equal(atlas.collection, nil, "a suspended scan keeps ownership and counters unpublished")
    equal(#atlas.mounts, curatedTotal, "a suspended scan keeps journal membership unpublished")
    equal(atlas.resolveJournalMount(selectedID), selected, "direct lookup after the background sample preserves identity")
    equal(journalCalls.info, 33, "the sampled card opens without another native call")

    ids = readyIDs
    journalEvent("PLAYER_ENTERING_WORLD", true, false)
    flush(0)
    equal(journalCalls.list, 4, "a pre-login scan is reconciled on world entry")
    equal(journalCalls.info, 65, "the restarted scan still has a frame budget")
    entries[selectedID].collected = true
    journalEvent("NEW_MOUNT_ADDED", selectedID)
    equal(atlas.ensureJournal(), true, "a competing synchronous consumer completes the active scan")
    equal(journalCalls.list, 4, "the synchronous consumer resumes the same membership list")
    equal(atlas.collection.byID[selectedID], true, "acquisition after the first sample is present at publication")
    equal(atlas.collection.collected, 1, "the early acquisition is counted exactly once")
    equal(atlas.resolveJournalMount(selectedID), selected, "published direct lookup retains the same card")
    local matches = 0
    for _, mount in ipairs(atlas.mounts) do
        if mount.id == selectedID then
            equal(mount, selected, "the published catalog uses the original card")
            matches = matches + 1
        end
    end
    equal(matches, 1, "an early card appears once in the final catalog")
    equal(notifications, 1, "a synchronous completion wakes the waiting view once")
    local finalInfoCalls = journalCalls.info
    flush(0)
    equal(journalCalls.info, finalInfoCalls, "the stale scheduled timer does not resume completed work")
    equal(notifications, 1, "the stale timer does not republish")
    equal(atlas.collection.byID[92001], false, "initial catalog reads uncollected ownership")
    C_Timer, atlas.onJournalChanged = nil, nil
end
do
    local catalog, mainEvents, allIDs = {}, journalEvents, ids
    for key, value in pairs(atlas) do catalog[key] = value end
    local lateID, staticID, nativeSpell = allIDs[3], 990010, 990011
    local lateName, lateSpell = entries[lateID].name, entries[lateID].spell
    entries[staticID] = { name = "Native fallback mount", spell = nativeSpell, category = 1, source = "", collected = false }
    catalog.mounts = { { id = staticID, name = "Curated fallback mount", spell = 990012 } }
    catalog.uniqueMounts = {} -- This fixture times a scan of exactly three records.
    catalog.collection = nil
    catalog.usesKillAPI, catalog.rawKills = function() return true end, function() return 0 end
    assert(loadfile("Core/JournalIndex.lua"))("PawAtlas", catalog)
    assert(loadfile("Core/RarityImport.lua"))("PawAtlas", catalog)
    local accountDB, characterDB, rarity = MountAtlasAccountDB, MountAtlasDB, Rarity
    local savedAccount, savedCharacter = {}, {}
    MountAtlasAccountDB, MountAtlasDB = savedAccount, savedCharacter
    Rarity = { db = { profile = { groups = { mounts = {
        { type = "MOUNT", method = "NPC", spellId = lateSpell, attempts = 7 },
        { type = "MOUNT", method = "NPC", spellId = nativeSpell, attempts = 4 },
    } } } } }
    local unreadable, timers, time, notifications = {}, {}, 0, 0
    local oldSecretValue, oldProfileStop, oldServerTime = issecretvalue, debugprofilestop, GetServerTime
    issecretvalue = function(value) return value == unreadable end
    debugprofilestop = function() time = time + 2; return time end
    GetServerTime = function() return 1 end
    C_Timer = { After = function(delay, callback) timers[#timers + 1] = { delay, callback } end }
    catalog.onJournalChanged = function() notifications = notifications + 1 end
    local function flush(delay)
        local job = assert(table.remove(timers, 1), "expected a journal timer")
        equal(job[1], delay, "journal backoff or continuation")
        local before = journalCalls.info
        job[2]()
        assert(journalCalls.info - before <= 2, "the time budget can yield before the row limit")
    end

    ids = { allIDs[1], allIDs[2], unreadable }
    equal(catalog.prepareJournal(), false, "the second view starts with a cold journal")
    flush(0)
    flush(0)
    flush(0)
    equal(catalog.collection, nil, "one unreadable membership ID prevents publication")
    assert(catalog.startRarityImport(), "the async import can report unavailable")
    equal(catalog.rarityImportProgress().result.status, "unavailable", "async import cannot use a partial journal")
    assert(MountAtlasAccountDB == savedAccount and MountAtlasDB == savedCharacter
        and not next(savedAccount) and not next(savedCharacter), "an unavailable journal leaves saved data intact")
    equal(#timers, 1, "unavailable import leaves the existing journal retry queued")
    flush(.25)
    flush(0)
    flush(0)
    equal(catalog.collection, nil, "the first fallback can run before the client is ready")
    ids[3] = lateID
    entries[lateID].name, entries[lateID].spell = nil, nil
    flush(.75)
    flush(0)
    flush(0)
    equal(catalog.collection.total, 3, "the backoff can finish membership without a native event")
    equal(notifications, 1, "asynchronous completion publishes one full catalog")
    assert(catalog.startRarityImport())
    equal(catalog.rarityImportProgress().result.status, "unavailable",
        "an unresolved listed identity can still match Rarity history later")
    assert(not next(savedAccount) and not next(savedCharacter), "unresolved identity leaves saved data intact")
    entries[lateID].name, entries[lateID].spell = lateName, lateSpell
    local beforeImport = journalCalls.info
    local function finishImportPhase()
        while catalog.rarityImportProgress().running do
            local job = assert(table.remove(timers, 1), "expected an import timer")
            equal(job[1], 0, "import continues on the next frame")
            job[2]()
        end
        return catalog.rarityImportProgress()
    end
    assert(catalog.startRarityImport())
    local preview = assert(finishImportPhase().preview)
    equal(preview.updated, 2, "the late and curated mounts both appear in the preview")
    assert(not next(savedAccount) and not next(savedCharacter), "completed preview leaves saved data intact")
    assert(catalog.confirmRarityImport())
    local result = assert(finishImportPhase().result)
    equal(result.status, "imported", "import can retry after the missing mount identity arrives")
    equal(result.updated, 2, "the late and curated mounts are both imported")
    equal(savedAccount.rarityImport.entries[lateID].total, 7, "cached live spell matches the late mount's history")
    equal(savedAccount.rarityImport.entries[staticID].total, 4, "native lookup overrides the unconfirmed static spell")
    equal(journalCalls.info - beforeImport, 3, "analysis samples the pending identity and both passes check the static spell")
    equal(catalog.collection.total, 4, "the confirmed identity increases the catalog size")
    equal(catalog.prepareJournal(), true, "the loaded catalog is ready for reopening")
    equal(#timers, 0, "readiness stops background retries")

    journalEvents, ids = mainEvents, allIDs
    entries[staticID] = nil
    MountAtlasAccountDB, MountAtlasDB, Rarity = accountDB, characterDB, rarity
    issecretvalue, debugprofilestop, GetServerTime = oldSecretValue, oldProfileStop, oldServerTime
    C_Timer = nil
end
do
    local mount = atlas.mountByID(1395)
    equal(mount.boss, "Покаяние Чистоты", "the journal's drop category resolves to the named Kyrian chest")
    equal(atlas.extraCovenantPurchase(mount).npc, 174937, "the chest also has a separate Galos offer")
end
checkEggAndCachePlaces("Остров Великанов", "Назжатар")
checkClassicShopRewards(false)
for id, questID in pairs(drakeQuests) do
    local mount = assert(atlas.mountByID(id))
    equal(mount.kind, "Квест", "the mount reward comes from its confirmed quest")
    local decorated = atlas.decorateSource(mount)
    assert(decorated:find("|Hquest:" .. questID .. ":", 1, true), "the verified quest has a clickable link")
    assert(not decorated:find("|Hachievement:", 1, true), "the related learning achievement does not become an acquisition route")
    equal(assert(atlas.directQuestReward(mount, {})).quests[1].id, questID, "the direct quest identifies the teaching reward")
end
local riverbeast = assert(atlas.mountByID(631))
local function checkRiverbeastMission(condition)
    local guarantee = assert(atlas.sourceGuaranteedReward(riverbeast, {}), "the naval mission guarantees its reward on success")
    equal(guarantee.method, "quest", "the naval mission belongs to the quest category")
    assert(atlas.decorateSource(riverbeast):find(condition, 1, true), "the mission success condition appears on the card")
    assert(guarantee.condition:find(condition, 1, true), "the mission success condition appears in the guarantee tooltip")
    equal(atlas.sourceGuaranteedReward(riverbeast, { separateSource = true }), nil, "other routes do not inherit the mission reward")
end
checkRiverbeastMission("Успешно заверши задание на верфи")
do
    for _, case in ipairs({ { 250, 43954, 4, 25, 3 }, { 253, 43986, 3, 10, 4 } }) do
        local id, item, mode, size, wrongMode = unpack(case)
        local mount = assert(atlas.mountByID(id))
        local view = mount.sourceGroups and mount.sourceGroups[1] or mount
        local choice = { view = view, category = "loot" }
        local raid = assert(atlas.raidLootGuaranteeForSource(mount, choice))
        assert(raid.scope == "raid" and raid.quantity == 1 and raid.groupRate == 1)
        equal(raid.item, item, "Sartharion loot item is mode-specific")
        equal(raid.difficultyID, mode, "Sartharion uses the actual legacy raid size difficulty")
        assert(raid.condition:find("на " .. size .. " игроков", 1, true) and raid.condition:find("всех трёх", 1, true))
        assert(raid.englishCondition:find(size .. "-player", 1, true) and raid.englishCondition:find("all three", 1, true))
        assert(not atlas.attemptStages[id] and not atlas.guaranteedRewards[id], "the raid drop is not a personal probability")
        equal(atlas.raidLootReward({ id = id, spell = 1 }), nil, "no loot is inherited by a different spell")
        equal(atlas.raidLootGuaranteeForSource(mount, { blackMarket = {}, view = view }), nil, "other routes do not share raid loot")
        local difficulties, boss = view.difficulties, view.boss
        view.difficulties = { [wrongMode] = true }
        equal(atlas.raidLootGuaranteeForSource(mount, choice), nil, "the opposite raid size does not guarantee this item")
        view.difficulties, view.boss = difficulties, "Another boss"
        equal(atlas.raidLootGuaranteeForSource(mount, choice), nil, "a changed live source cannot inherit the guarantee")
        view.boss = boss
    end
end
for id, items in pairs({ [2779] = { 269836, 242639 }, [2961] = { 271999 } }) do
    local mount = atlas.mountByID(id)
    equal(mount.boss, mount.kind, "ritual instructions stay out of the target row " .. id)
    assert(not mount.hasSourcePanels, "ritual instructions stay in the full source " .. id)
    for _, item in ipairs(items) do
        assert(atlas.decorateSource(mount):find("|Hitem:" .. item .. "|h", 1, true),
            "ritual item stays linked " .. item)
    end
end
for _, id in ipairs({ 92012, 92013 }) do
    local mount = atlas.mountByID(id)
    equal(mount.boss, mount.kind, "free text and item references cannot become target names " .. id)
    equal(mount.place, "Open world", "structured location remains available")
    assert(not mount.hasSourcePanels, "full source stays available")
end
equal(atlas.mountByID(1434).boss, "Hirukon", "a structured loot target is still a source target")
local blackMarketCount = 0
local primaryAuction = { [110] = true, [111] = true, [266] = true, [606] = true, [1039] = true, [1240] = true }
for id, listing in pairs(atlas.blackMarketMounts) do
    blackMarketCount = blackMarketCount + 1
    local shop = atlas.editionShopOffers[id]
    assert(not shop or shop.spell ~= listing.spell, "the shop and Black Market share one alternative source badge " .. id)
    local mount = (primaryAuction[id] or id == 1944) and atlas.mountByID(id)
        or { id = id, spell = listing.spell, kind = "Добыча" }
    if primaryAuction[id] then mount.availability = atlas.legacySources[id] end
    local choice = atlas.extraBlackMarketSource(mount)
    if primaryAuction[id] or id == 1944 then
        equal(choice, nil, "native or reviewed direct auction listing cannot duplicate itself")
        equal(atlas.classifyMountSource(mount).subtype, "Чёрный рынок", "auction route takes precedence over outdated acquisition")
    else
        assert(choice and choice.blackMarket.item == listing.item and choice.contextOnly
            and choice.view.trackingCompatible == false and not choice.vendor, "auction is a distinct purchase route " .. id)
        equal(atlas.classifyMountSource(mount, choice).key, "purchase", "auction appears in the purchase filter")
        equal(atlas.extraBlackMarketSource({ id = id, spell = listing.spell + 1 }), nil, "wrong spell cannot inherit an auction")
    end
end
equal(blackMarketCount, 66, "all reviewed auction identities")
do
    local count, shared = 0, 0
    for id, listing in pairs(atlas.auctionHouseMounts) do
        local mount = { id = id, spell = listing.spell }
        equal(atlas.auctionHouseItem(mount), listing.item, "auction item for " .. id)
        equal(atlas.auctionHouseItem({ id = id, spell = listing.spell + 1 }), nil, "wrong spell cannot inherit a player auction")
        count = count + 1
        if atlas.blackMarketMounts[id] then
            shared = shared + 1
            assert(atlas.extraBlackMarketSource(mount), "player auctions do not replace the Black Market")
        end
    end
    equal(count, 49, "reviewed tradable teaching items")
    equal(shared, 3, "mounts offered in both markets")
    for _, sample in ipairs({ { 366, 73313, 52200 }, { 407, 93326, 65891 }, { 1028, 261437, 161134 },
        { 517, 132036, 90655 }, { 2283, 466017, 229941 } }) do
        equal(atlas.auctionHouseItem({ id = sample[1], spell = sample[2] }), sample[3], "teaching item for " .. sample[1])
    end
    equal(atlas.auctionHouseItem({ id = 1013, spell = 259741 }), nil, "tradable jelly does not make the bee tradable")
    equal(atlas.auctionHouseItem({ id = 1799, spell = 419345 }), nil, "a Trading Post placeholder is not a player auction")
end
equal(atlas.vendorSources(atlas.mountByID(1039)), nil, "retired brutosaur vendors never become active")
equal(atlas.legacySources[1039].routes[2].container, 169430, "explicit brutosaur container match")
equal(#atlas.legacySources[606].routes, 1, "no extrapolated Core Hound container")
equal(#atlas.legacySources[1240].routes, 1, "no extrapolated Worldbreaker container")
equal(atlas.mountByID(2265).journalSourceRaw, "In-Game Shop", "shop brutosaur remains distinct")
equal(atlas.extraBlackMarketSource(atlas.mountByID(2265)), nil, "shop brutosaur has no auction listing")
for _, locale in ipairs({ "ruRU", "enUS" }) do
    language = locale
    local eventPrefix = locale == "ruRU" and "Событие: Путешествия во времени · " or "Event: Timewalking · "
    local pricePrefix = locale == "ruRU" and "Цена: " or "Cost: "
    local function checkTimewalking(vendor, expansion)
        local expected = eventPrefix .. expansion .. "\n" .. pricePrefix
        equal(vendor.conditions:sub(1, #expected), expected, "the event precedes the badge price")
        assert(not vendor.conditions:find(eventPrefix, 2, true), "only one event per vendor")
    end
    do
        local seller = locale == "ruRU" and "Торговец: Продавец" or "Vendor: Seller"
        local mount = { id = 1521, spell = 359013, journalSourceRaw = seller .. "\n" .. pricePrefix .. "5000|Hcurrency:1166:1|h[Badge]|h" }
        checkTimewalking(atlas.vendorSources(mount)[1], "Legion")
        mount.journalSourceRaw = seller .. "\n" .. pricePrefix .. "5000|Hcurrency:11660|h[Other]|h"
        assert(not atlas.vendorSources(mount)[1].conditions:find(eventPrefix, 1, true), "other currencies keep their own terms")
    end
    do
        local raw = locale == "ruRU" and 'Достижение: "Укротитель бурных потоков времени V"\nКатегория: путешествия во времени'
            or "Achievement: Master of the Turbulent Timeways V\nCategory: Timewalking"
        local mount = { id = 2806, spell = 1264184, journalSourceRaw = raw }
        mount.journalSourceOverride, mount.reviewedVendorOffer = atlas.reviewedVendorSource(mount)
        local vendors = atlas.vendorSources(mount)
        equal(#vendors, 8, "Spawn of Vyranoth has eight documented Timewalking vendors")
        for _, vendor in ipairs(vendors) do
            checkTimewalking(vendor, atlas.dataName(atlas.timewalkingEvents[vendor.timewalking]))
            assert(vendor.conditions:find("5000 |Hcurrency:1166", 1, true), "each vendor takes Timewarped Badges")
            assert(not vendor.conditions:find("61463", 1, true), "former achievement is not a purchase requirement")
            if vendor.npc == 101759 then
                equal(#vendor.waypoints, 2, "Kiatke serves both capitals")
                equal(vendor.faction, nil, "Kiatke is shared across capitals")
                equal(vendor.waypoints[1].faction, "Alliance", "Kiatke's Stormwind location")
                equal(vendor.waypoints[2].faction, "Horde", "Kiatke's Orgrimmar location")
            elseif vendor.npc == 98690 then
                equal(vendor.faction, nil, "Auzin is accessible to both factions in Dalaran")
            end
        end
        local choices = {}
        for i, vendor in ipairs(vendors) do choices[i] = { vendor = vendor } end
        atlas.activeVendorHolidays = function() return { [1669] = true }, true end
        local current = choices[atlas.preferredVendorPage(choices, "Alliance")].vendor
        equal(current.merchantIdentity, 239840, "Churbro stocks Spawn of Vyranoth during BfA Timewalking")
        equal(choices[atlas.preferredVendorPage(choices, "Horde")].vendor, current, "both factions share one offer")
        equal(#current.waypoints, 2, "Churbro serves both ports")
        for _, point in ipairs(current.waypoints) do
            equal(point.npc, 239840, "the waypoint supplies Churbro’s portrait")
            equal(point.map, point.faction == "Alliance" and 1161 or 862, "the port matches the faction")
        end
        atlas.activeVendorHolidays = function() return { [1703] = true }, true end
        current = choices[atlas.preferredVendorPage(choices, "Alliance")].vendor
        equal(current.npc, 252687, "Ta'steld stocks Spawn of Vyranoth during Shadowlands Timewalking")
        equal(choices[atlas.preferredVendorPage(choices, "Horde")].vendor, current, "both factions use the Oribos vendor")
        equal(current.map, 1670, "the waypoint leads to Oribos")
        assert(current.x == .563 and current.y == .637 and not current.faction)
        atlas.activeVendorHolidays = function() return { [559] = true }, true end
        equal(choices[atlas.preferredVendorPage(choices, "Alliance")].vendor.npc, 151955,
            "a restricted reward keeps its normal faction page when the active vendor has no stock")
        assert(atlas.ui.sourceHistory(mount):find(atlas.dataName(mount.reviewedVendorOffer.formerAchievement), 1, true))
        equal(atlas.rewardItem(mount, nil, true).item, 258884, "the purchasable item teaches the correct mount")
    end
    do
        atlas.activeVendorHolidays = function() return { [1808] = true }, true end
        local anniversary = { { vendor = { faction = "Alliance" } }, { vendor = { holiday = 1808 } } }
        equal(atlas.preferredVendorPage(anniversary, "Alliance"), 2, "an active holiday vendor takes priority")
        for id, stock in pairs(atlas.sharedTimewalkingMounts) do
            local raw = atlas.reviewedVendorOffers[id].native[locale == "ruRU" and 1 or 2]
            local mount = { id = id, spell = stock.spell, journalSourceRaw = raw }
            mount.journalSourceOverride, mount.reviewedVendorOffer = atlas.reviewedVendorSource(mount)
            local choices = {}
            for i, vendor in ipairs(atlas.vendorSources(mount)) do
                checkTimewalking(vendor, locale == "ruRU" and "любое дополнение" or "any expansion")
                choices[i] = { vendor = vendor }
            end
            equal(#choices, 12, "initial selection preserves all vendor pages")
            for week in pairs(atlas.timewalkingEvents) do
                atlas.activeVendorHolidays = function() return { [week] = true }, true end
                for _, faction in ipairs({ "Alliance", "Horde" }) do
                    local vendor = choices[atlas.preferredVendorPage(choices, faction)].vendor
                    equal(vendor.timewalking, week, "each mount selects the active expansion")
                    if week == 1508 or week == 1056 then equal(vendor.faction, faction, "active faction vendor") end
                    if week == 1703 then equal(vendor.npc, 252687, "Ta'steld takes priority over a Draenor vendor") end
                end
            end
            atlas.activeVendorHolidays = function() return {}, false end
            local index, pending = atlas.preferredVendorPage(choices, "Horde")
            assert(pending and choices[index].vendor.faction == "Horde", "use the faction fallback while the calendar loads")
            atlas.activeVendorHolidays = function() return {}, true end
            index, pending = atlas.preferredVendorPage(choices, "Horde")
            assert(not pending and choices[index].vendor.faction == "Horde", "an inactive week keeps the faction fallback")
        end
    end
    do
        local english = locale == "enUS"
        local raw = english and "Vendor: Faction Quartermasters\nLocation: Argent Tournament, Icecrown"
            or "Торговец: интенданты фракций\nЗона: Серебряный турнир, Ледяная Корона"
        local vendor = atlas.vendorSources({ id = 305, spell = 63844, journalSourceRaw = raw })[1]
        equal(vendor.faction, nil, "the shared mount has no single seller faction")
        equal(#vendor.waypoints, 10, "all tournament vendors remain available")
        for index, point in ipairs(vendor.waypoints) do
            equal(point.faction, index <= 5 and "Alliance" or "Horde", "the selected tournament vendor determines the faction")
        end
        local continuation = english and "Dun Morogh, Elwynn Forest, Teldrassil" or "Дун Морог, Элвиннский лес, Тельдрассил"
        raw = (english and "Vendor: Noblegarden Merchant\nZone: Durotar, Eversong Woods (Burning Crusade), Mulgore, Tirisfal Glades, Azuremyst Isle,\n"
            or "Торговец: торговец Сада чудес\nЗона: Дуротар, леса Вечной Песни (Burning Crusade), Мулгор, Тирисфальские леса, остров Лазурной Дымки,\n")
            .. continuation .. (english and "\nCost: 500" or "\nЦена: 500")
        vendor = atlas.vendorSources({ id = 430, spell = 102349, journalSourceRaw = raw })[1]
        equal(vendor.faction, nil, "the merchant and vendor use their own faction")
        equal(#vendor.waypoints, 8, "the wrapped journal list includes both vendors")
        equal(vendor.waypoints[4].map, 94, "the Horde merchant in Eversong Woods")
        equal(vendor.waypoints[4].faction, "Horde", "the Horde merchant has a Horde waypoint")
        equal(vendor.waypoints[8].map, 97, "the Alliance vendor on Azuremyst Isle")
        equal(vendor.waypoints[8].faction, "Alliance", "the Alliance vendor has an Alliance waypoint")
        assert(not vendor.conditions:find(continuation, 1, true), "the continuation is location text rather than a requirement")
    end
    do
        local savedCollector, savedTime, savedSecret = C_ContributionCollector, GetServerTime, issecretvalue
        local now, hidden, states = 1797000000, {}, {}
        GetServerTime = function() return now end
        issecretvalue = function(value) return value == hidden end
        C_ContributionCollector = { GetState = function(id)
            local sample = states[id]
            if not sample then error("collector unavailable") end
            return sample[1], 0.6, sample[2], sample[3]
        end }
        local blue = "|TInterface\\AddOns\\PawAtlas\\Media\\Controls\\Alliance.tga:16:16|t\194\160"
        local red = "|TInterface\\AddOns\\PawAtlas\\Media\\Controls\\Horde.tga:16:16|t\194\160"
        equal(atlas.warfrontLabel("Alliance", atlas.L("UI_ALLIANCE_CONTROL")),
            blue .. atlas.L("UI_ALLIANCE_CONTROL"), "Alliance owner crest")
        equal(atlas.warfrontLabel("Horde", atlas.L("UI_HORDE_CONTROL")),
            red .. atlas.L("UI_HORDE_CONTROL"), "Horde owner crest")
        for _, pair in ipairs({ { 11, 116 }, { 118, 117 } }) do
            local horde, alliance = unpack(pair)
            states = { [horde] = { 1, nil, now - 60 } }
            local info = atlas.warfrontRotationInfo(horde)
            equal(info.owner, "Alliance", "Horde contributions leave the Alliance in control")
            equal(info.phase, "contribution", "Horde is gathering resources")
            equal(info.remaining, nil, "contribution progress cannot predict a deadline")
            states[horde] = { 2, now + 90 }
            info = atlas.warfrontRotationInfo(horde)
            equal(info.phase, "assault", "Horde attacks")
            equal(info.remaining, 90, "the native deadline is a server timestamp")
            states[horde] = { 3 }
            info = atlas.warfrontRotationInfo(horde)
            equal(info.owner, "Horde", "control is known without the other collector")
            equal(info.phase, nil, "missing Alliance data cannot confirm its phase")
            states[alliance] = { 1, 0 }
            equal(atlas.warfrontRotationInfo(horde).phase, "contribution", "Alliance is gathering resources")
            states[horde], states[alliance] = { 4 }, { 2, now + 240 }
            info = atlas.warfrontRotationInfo(horde)
            equal(info.owner, "Horde", "Alliance attacks a Horde-controlled front")
            equal(info.phase, "assault", "Alliance attacks")
            equal(info.remaining, 240, "the Alliance collector supplies its own timer")
            states[alliance] = { 3 }
            equal(atlas.warfrontRotationInfo(horde), nil, "conflicting control at a swap")
            states[horde], states[alliance] = { 1 }, { 2, now + 240 }
            equal(atlas.warfrontRotationInfo(horde), nil, "two live attackers cannot confirm a front")
            states[horde] = { 4, now - 60, now - 61 }
            info = atlas.warfrontRotationInfo(horde)
            equal(info.owner, "Horde", "expired Horde data does not mask an Alliance siege")
            equal(info.remaining, 240, "the current siege supplies the deadline")
            equal(atlas.warfrontPhaseText(info, "Alliance"), blue .. atlas.L("UI_ALLIANCE_SIEGE"), "attacking player")
            equal(atlas.warfrontPhaseText(info, "Horde"), atlas.L("UI_WARFRONT_PATROL") .. " · "
                .. blue .. atlas.L("UI_ALLIANCE_SIEGE"), "defending player")
            states[horde], states[alliance] = { 2, now + 120 }, { 4, now - 20 }
            info = atlas.warfrontRotationInfo(horde)
            equal(info.remaining, 120, "an expired Alliance snapshot is ignored")
            equal(atlas.warfrontPhaseText(info, "Alliance"), atlas.L("UI_WARFRONT_PATROL") .. " · "
                .. red .. atlas.L("UI_HORDE_SIEGE"), "Alliance patrol during a Horde siege")
            equal(atlas.warfrontPhaseText(info, "Horde"), red .. atlas.L("UI_HORDE_SIEGE"), "Horde attacker")
            states[horde] = { 1 }
            equal(atlas.warfrontPhaseText(atlas.warfrontRotationInfo(horde), "Horde"),
                red .. atlas.L("UI_HORDE_CONTRIBUTING"), "Horde contributions")
            states[horde], states[alliance] = nil, { 1 }
            equal(atlas.warfrontPhaseText(atlas.warfrontRotationInfo(horde), "Alliance"),
                blue .. atlas.L("UI_ALLIANCE_CONTRIBUTING"), "Alliance contributions without the Horde collector")
            states[alliance] = { 3, now + 60 }
            info = atlas.warfrontRotationInfo(horde)
            equal(atlas.warfrontPhaseText(info, "Alliance"), atlas.L("UI_WARFRONT_PATROL"), "known patrol only")
            equal(info.remaining, nil, "a defender's timer does not predict the attacker's deadline")
            states[alliance] = nil
        end
        for _, sample in ipairs({ { 0 }, { hidden }, { 2, now }, { 1, nil, now + 1 } }) do
            states[11] = sample
            equal(atlas.warfrontRotationInfo(11), nil, "an unknown or stale front has no phase")
        end
        states[11] = { 2, hidden }
        equal(atlas.warfrontRotationInfo(11).remaining, nil, "a hidden deadline has no countdown")
        C_ContributionCollector = nil
        equal(atlas.warfrontRotationInfo(11), nil, "missing collector API")
        C_ContributionCollector, GetServerTime, issecretvalue = savedCollector, savedTime, savedSecret
    end
    do
        local savedMap = C_Map
        C_Map = { GetMapInfo = function(id) return { mapID = id } end }
        for _, route in ipairs({ { 2988, 266234, 2599, 265559, 2600 }, { 2990, 265559, 2600, 266234, 2599 },
            { 3033, 265559, 2600, 266234, 2599 } }) do
            local id, journalNPC, journalMap, otherNPC, otherMap = unpack(route)
            local detail = atlas.journalSourceDetails[id]
            local raw = detail.replacesSource[locale == "enUS" and 2 or 1]
            local mount = { id = id, spell = detail.spell, journalSourceRaw = raw }
            local vendors = atlas.vendorSources(mount)
            equal(#vendors, 1, "one shared Kifaan offer per mount")
            local vendor = vendors[1]
            equal(atlas.sourceWindowKey(mount, { vendor = vendor }), "showdown", "Kifaan's rotation " .. id)
            equal(atlas.sourceWindowKey(mount, { vendor = vendor, historical = true }), nil, "no historical timer")
            equal(vendor.faction, nil, "Kifaan serves both factions")
            equal(#vendor.waypoints, 2, "the offer has a waypoint in each zone")
            for index, target in ipairs({ { journalNPC, journalMap }, { otherNPC, otherMap } }) do
                local point = vendor.waypoints[index]
                equal(point.npc, target[1], "the waypoint identifies the correct Kifaan")
                equal(point.map, target[2], "the waypoint uses the correct zone map")
                equal(point.place, atlas.mapName(target[2]), "the waypoint has its own localized zone")
                assert(point.x and point.y, "the waypoint has exact coordinates")
            end
            assert(vendor.conditions:find("15|Hcurrency:3316", 1, true),
                "both locations use the exact same price")
            local achievement = atlas.achievementSources[id].candidates[1]
            assert(vendor.conditions:find(atlas.dataName(achievement), 1, true), "the offer retains its exact achievement")
        end
        C_Map = savedMap
    end
    for _, id in ipairs({ 2807, 2808 }) do
        local expected = atlas.reviewedVendorOffers[id]
        local raw = expected.native[locale == "enUS" and 2 or 1]
        local source, review = atlas.reviewedVendorSource({ id = id, spell = expected.spell, journalSourceRaw = raw })
        local offers = atlas.vendorSources({ id = id, spell = expected.spell, journalSourceOverride = source, reviewedVendorOffer = review })
        equal(#offers, 2, "both faction quartermasters remain selectable")
        equal(offers[1].npc, 68363, "Alliance quartermaster order and identity")
        equal(offers[1].faction, "Alliance", "Alliance quartermaster faction")
        equal(offers[1].map, 500, "Bizmo's Brawlpub is the lower map floor")
        equal(offers[2].npc, 68364, "Horde quartermaster order and identity")
        equal(offers[2].faction, "Horde", "Horde quartermaster faction")
        equal(offers[2].map, 503, "Brawl'gar arena map")
        for _, offer in ipairs(offers) do
            assert(offer.conditions:find(expected.gold .. "|T", 1, true), "exact gold cost reaches both factions")
            assert(offer.conditions:find(id == 2807 and "6" or "8", 1, true), "rank reaches both factions")
        end
        assert(not atlas.reviewedVendorSource({ id = id, spell = expected.spell, journalSourceRaw = "Vendor: Later route" }),
            "unrelated journal vendor must not be overwritten")
    end
end
language = "ruRU"
do
    local classify = atlas.classifyMountSource
    local magmammoth = assert(atlas.mountByID(1645))
    equal(classify(magmammoth).subtype, "Сбор предметов", "Dreamsurge mount requires item collection")
    equal(classify(atlas.mountByID(1671)).key, "purchase", "the Dreamsurge Ohuna retains its vendor route")
    local reward = assert(atlas.guaranteedRewards[magmammoth.id])
    equal(reward.item, 192807, "combining the remains creates the mount item")
    equal(reward.reagent.item, 209419, "the requirement is the remains item")
    equal(reward.reagent.required, 20, "combining requires twenty remains")
    equal(atlas.lootItems[magmammoth.id].basis, "ingredient", "the item box displays an ingredient")
    for _, condition in ipairs({ reward.condition, reward.englishCondition }) do
        assert(atlas.sourceItemLinks(condition):find("|Hitem:192807", 1, true), "the Dreamsurge instructions link to the reward")
    end

    local stageAtlas = { attemptStages = atlas.attemptStages, killStatistics = {}, addTranslations = function() end,
        itemDisplayName = atlas.itemDisplayName, itemReferenceName = atlas.itemReferenceName }
    assert(loadfile("Core/AttemptStages.lua"))("PawAtlas", stageAtlas)
    local previousItems, held = C_Item, 0
    C_Item = { GetItemCount = function(id)
        assert(id == 209419, "inventory progress must read the Dreamsurge remains")
        return held
    end }
    for _, count in ipairs({ 0, 7, 20 }) do
        held = count
        local progress = assert(stageAtlas.itemAttemptProgress(magmammoth))
        equal(progress.collected, held, "current inventory drives Dreamsurge progress")
        equal(progress.required, 20, "the goal is twenty remains")
        equal(progress.perAttempt, nil, "inventory progress has no estimated drop chance")
    end
    local oldProgress = atlas.itemAttemptProgress
    atlas.itemAttemptProgress = stageAtlas.itemAttemptProgress
    local purchase = { key = "purchase", state = "current" }
    for _, row in ipairs({ { 488, 117397, 100 }, { 624, 124099, 1000 }, { 765, 124099, 5000 } }) do
        local id, item, goal = unpack(row)
        C_Item = { GetItemCount = function(key, bank, _, reagents, warband)
            assert(key == item and bank and reagents and warband)
            return 82
        end }
        local progress = assert(atlas.cardCollectionProgress({ id = id }, { vendor = {} }, purchase))
        assert(progress.item == item and progress.required == goal and progress.collected == 82)
        assert(not progress.attempts and not progress.perAttempt, "vendor costs have no drop attempts")
        assert(not atlas.cardCollectionProgress({ id = id }, { vendor = {}, blackMarket = true }, purchase))
    end
    assert(not atlas.cardCollectionProgress(magmammoth, { vendor = {} }, purchase),
        "unrelated purchases do not inherit an ingredient counter")
    atlas.itemAttemptProgress = oldProgress
    C_Item = previousItems
end
for _, row in ipairs(covenantQuests) do
    local id, _, quest = unpack(row)
    local mount = atlas.mountByID(id)
    equal(mount.kind, "Квест", "covenant campaign reward is indexed as quest " .. id)
    assert(mount.place and #atlas.mountCovenantRequirements(mount) == 1, "zone and covenant remain in source data")
    local link = "|Hquest:" .. quest .. ":0|h["
    assert(atlas.decorateSource(mount):find(link, 1, true), "cold Russian campaign quest has a native link")
    local detail = atlas.journalSourceDetails[id]
    local source = detail.englishSource
    language = "enUS"
    assert(atlas.decorateSource({ id = id, spell = row[2], journalSourceOverride = source }):find(link, 1, true),
        "English source override can resolve the exact quest")
    language = "ruRU"
end
do
    local previousLog, previousCovenants = C_QuestLog, C_Covenants
    local completed = { [60268] = true, [60269] = true, [60270] = true, [60271] = true, [60272] = true }
    local covenant = 4
    C_Covenants = { GetActiveCovenantID = function() return covenant end }
    C_QuestLog = { IsQuestFlaggedCompleted = function(id) return completed[id] == true end }
    local reward = assert(atlas.questMountRewards[1364])
    local steps = assert(atlas.questRewardProgressSteps(reward))
    equal(steps[1], 62448, "War-Bred Tauralus starts with Securing the House")
    equal(reward.quests[1].id, 59555, "Enemy at the Door gives War-Bred Tauralus")
    local done, total = atlas.questRewardChainProgress(reward, steps)
    equal(done, 0, "the separate Torghast chapter does not advance this reward")
    equal(total, 2, "the reward has two tracked quests in the House of Eyes")
    completed[62448] = true
    done = atlas.questRewardChainProgress(reward, steps)
    equal(done, 1, "Securing the House advances the quest reward")
    completed[59555] = true
    equal(atlas.questRewardChainProgress(reward, steps), total, "the reward quest completes progress")
    covenant = 2
    equal(atlas.questRewardChainProgress(reward, steps), nil, "the active Venthyr cannot report Necrolord quest progress")
    C_Covenants = nil
    equal(atlas.questRewardChainProgress(reward, steps), nil, "an unavailable covenant is not zero progress")
    C_QuestLog, C_Covenants = previousLog, previousCovenants
end
do
    local previousLog, previousCovenants = C_QuestLog, C_Covenants
    C_Covenants = { GetActiveCovenantID = function() return 2 end }
    local flags = { [60935] = true, [58842] = true, [58325] = true, [58326] = true, [58337] = true,
        [58372] = true, [58421] = true, [58424] = true, [58428] = false, [60673] = true, [58440] = false }
    C_QuestLog = { IsQuestFlaggedCompleted = function(id) return flags[id] end }
    local reward = atlas.questMountRewards[1385]
    local steps = assert(atlas.questRewardProgressSteps(reward))
    local done, total = atlas.questRewardChainProgress(reward, steps)
    equal(done, 9, "Crypt Gargon progress counts the verified quests within Avarice")
    equal(total, 11, "the Return to Sinfall after the mount is not in the denominator")
    flags[58428] = nil
    equal(atlas.questRewardChainProgress(reward, steps), nil, "missing state of a required branch cannot look incomplete")
    flags[58440] = true
    equal(atlas.questRewardChainProgress(reward, steps), nil, "the final reward leaves unreadable quest flags unknown")
    flags[58428] = false
    equal(atlas.questRewardChainProgress(reward, steps), total - 1, "the final reward only completes its own step")
    C_QuestLog, C_Covenants = previousLog, previousCovenants
end
do
    local runner = assert(atlas.mountByID(1360))
    local requirements = assert(runner.sourceRequirements)
    equal(runner.kind, "Исследование", "the runner is earned by completing an exploration puzzle")
    equal(requirements.npc, 171767, "Shizgher guards the Shimmermist Runner")
    equal(requirements.reward.item, 180727, "the interaction awards the verified teaching item")
    assert(requirements.guarantee and requirements.condition:find("синим фонарям", 1, true),
        "the guaranteed route directs the player through the maze")
    assert(atlas.decorateSource(runner):find("|Hitem:180727", 1, true), "the teaching item is linked")
    local previousPortrait = SetPortraitTextureFromCreatureDisplayID
    SetPortraitTextureFromCreatureDisplayID = function() end
    equal(select(2, atlas.sourcePortrait(runner, runner)), 95698, "the interaction source uses the Shizgher model")
    equal(select(2, atlas.sourcePortrait(runner, runner, { boss = "Another target" })), nil,
        "an unrelated waypoint does not inherit the interaction portrait")
    SetPortraitTextureFromCreatureDisplayID = previousPortrait

    local hand = assert(atlas.mountByID(1503))
    equal(hand.kind, "Квест", "the Hand of Nilganihmaht has a direct quest reward")
    local choice = { view = hand, category = "quest" }
    local reward = assert(atlas.directQuestReward(hand, choice))
    equal(reward.quests[1].id, 64202, "Gotta Hand It To Ya is the final quest")
    equal(reward.quests[1].item, 186713, "the final quest rewards the control ring")
    assert(atlas.decorateSource(hand):find("|Hquest:64202", 1, true), "the final quest is linked")
    local point = assert(atlas.questRewardWaypoints(hand, choice))[1]
    equal(point.npc, 179572, "the hand gives the quest")
    equal(point.map, 1543, "the hand can be found in the Rift of the Maw")
    equal(point.x, .255, "the hand's waypoint is in the cave")
    equal(point.y, .368, "the hand's waypoint is in the cave")
    SetPortraitTextureFromCreatureDisplayID = function() end
    local target = assert(atlas.questRewardTarget(reward, point))
    equal(select(2, atlas.sourcePortrait(hand, target)), 98544, "the quest giver shows its own model")
    SetPortraitTextureFromCreatureDisplayID = previousPortrait

    local previousLog = C_QuestLog
    local completed = { [64197] = true, [64199] = true }
    C_QuestLog = { IsQuestFlaggedCompleted = function(id) return completed[id] == true end }
    local steps = assert(atlas.questRewardProgressSteps(reward))
    local done, total = atlas.questRewardChainProgress(reward, steps)
    equal(done, 0, "placed rings belong to the walkthrough")
    equal(total, 1, "the quest counter tracks the permanent reward quest")
    completed = { [64202] = true }
    equal(atlas.questRewardChainProgress(reward, steps), total, "the final quest completes the progress")
    C_QuestLog = previousLog
end
equal(atlas.mountByID(1324).kind, "Исследование", "Elusive Quickhoof API exploration index")
for _, entry in ipairs({ { 1324, 174860, 10 }, { 802, 138258, 120 }, { 1414, 182614, 1 }, { 1469, 192777, 1 } }) do
    local mount = atlas.mountByID(entry[1])
    local details = assert(mount.sourceRequirements)
    equal(details.reward.item, entry[2], "interaction reward identity")
    assert(details.guarantee.condition ~= "" and details.guarantee.englishCondition ~= "", "verified guarantee needs explicit conditions")
    equal(#atlas.navigationPoints[entry[1]], entry[3], "navigation points are retained")
    assert(not mount.hasQuest, "interaction requirements do not enter the quest filter")
end
do
    local mount = atlas.mountByID(1469)
    equal(mount.kind, "Взаимодействие", "Magmashell is obtained from the snail")
    equal(atlas.navigationPoints[1469][1].npc, mount.sourceRequirements.npc, "the waypoint leads to the interacting NPC")
    assert(atlas.sourceInlineLinks(mount.sourceRequirements.condition):find("|Hitem:201883", 1, true),
        "the required shell has its own clickable item ID")
end
do
    local mount = atlas.mountByID(3172)
    local choice = atlas.mountSourceChoices(mount)[1]
    equal(choice.classification.key, "event", "Winter Veil remains a seasonal event")
    equal(choice.classification.eventID, 141, "Greench event filter")
    equal(atlas.lootItems[3172].item, 116762, "open the blue Stolen Present")
    equal(atlas.lootFrequency(mount), "daily", "the gift is earned once per day per character")
    assert(not atlas.sourceGuaranteedReward(mount, choice), "the daily awards a roll, not a guaranteed mount")
    equal(#atlas.mountLocations(mount, nil, true), 0, "the daily quest needs no separate Greench waypoint")
    local detail = atlas.journalSourceDetails[mount.id]
    for _, source in ipairs({ detail.source, detail.englishSource }) do
        assert(not source:find("Гринч", 1, true) and not source:find("Greench", 1, true), "the NPC does not drop the mount")
        local body = atlas.ui.withoutDisplayedItem(source, atlas.lootItems[mount.id])
        assert(body == "Событие: Зимний Покров" or body == "World Event: Feast of Winter Veil",
            "the container is not repeated in the event description")
    end
    local oldFaction, oldLog = UnitFactionGroup, C_QuestLog
    for side, id in pairs({ Alliance = 7043, Horde = 6983 }) do
        UnitFactionGroup = function() return side end
        local done = true
        C_QuestLog = { IsQuestFlaggedCompleted = function(q) return q == id and done end }
        local quest = assert(atlas.sourceCardQuest(mount, choice))
        assert(quest.daily and quest.id == id and atlas.cardQuestCompleted(quest, false))
        equal(quest.map, side == "Alliance" and 87 or 85, "the quest starts in the faction capital")
        equal(quest.place, side == "Alliance" and "Стальгорн" or "Оргриммар", "Russian pickup location")
        equal(quest.englishPlace, side == "Alliance" and "Ironforge" or "Orgrimmar", "English pickup location")
        done = false
        assert(not atlas.cardQuestCompleted(quest, false), "daily reset clears the personal tick")
    end
    UnitFactionGroup = function() return "Neutral" end
    equal(atlas.sourceCardQuest(mount, choice), nil, "no faction-specific capital for a neutral character")
    UnitFactionGroup, C_QuestLog = oldFaction, oldLog
end
do
    local previousFaction, previousLog = UnitFactionGroup, C_QuestLog
    local faction, gold = "Horde", false
    UnitFactionGroup = function() return faction end
    C_QuestLog = { IsQuestFlaggedCompleted = function(id) return id == 38482 or id == 37640 and gold end }
    for _, id in ipairs({ 616, 626, 642, 649 }) do
        local mount = atlas.mountByID(id)
        equal(atlas.classifyMountSource(mount).key, "loot", "the weekly quest grants a bag, not the mount")
        assert(not mount.hasSourcePanels, "the bag does not get a creature-style target row")
        local text = atlas.decorateSource(mount)
        for _, link in ipairs({ "|Hitem:116980", "|Hitem:122163" }) do
            assert(text:find(link, 1, true), "both invasion containers have native links")
        end
        assert(not text:find("|Hquest:", 1, true), "the quest belongs only in its own block")
        local _, lines = mount.journalSourceOverride:gsub("\n", "")
        equal(lines, 1, "only Gold and Platinum are listed")
        local choice = { classification = atlas.classifyMountSource(mount) }
        for side, questID in pairs({ Horde = 35788, Alliance = 37307 }) do
            faction = side
            local quest = assert(atlas.sourceCardQuest(mount, choice))
            equal(quest.id, questID, "the quest link is for the player's faction")
            equal(quest.weeklyFlag, 37640, "completion uses the gold weekly flag")
            gold = true
            equal(atlas.characterQuestCompleted(quest.weeklyFlag), true, "gold earned this week")
            gold = false
            equal(atlas.characterQuestCompleted(quest.weeklyFlag), false, "reset clears the tick independently of platinum")
        end
        faction = "Neutral"
        equal(atlas.sourceCardQuest(mount, choice), nil, "unknown factions cannot show the wrong quest")
        faction = "Horde"
        choice.separateSource = true
        equal(atlas.sourceCardQuest(mount, choice), nil, "another route gets no weekly quest")
        equal(atlas.attemptStages[id].reward.method, "USE", "opening the bags remains the tracked action")
    end
    UnitFactionGroup, C_QuestLog = previousFaction, previousLog
end
do
    local previousLog, previousSecret = C_QuestLog, issecretvalue
    local id, hidden = atlas.protoformForgeQuest.id, {}
    local state = false
    C_QuestLog = { IsQuestFlaggedCompleted = function(questID) if questID == id then return state end end,
        IsQuestFlaggedCompletedOnAccount = function() return true end }
    issecretvalue = function(value) return value == hidden end
    equal(atlas.characterQuestCompleted(id), false, "an alt completing Finding Tahli does not mark it here")
    state = true
    equal(atlas.characterQuestCompleted(id), true, "the current character turned in Finding Tahli")
    state = hidden
    equal(atlas.characterQuestCompleted(id), nil, "a hidden completion flag has no checkmark")
    C_QuestLog.IsQuestFlaggedCompleted = function() error("quest flag unavailable") end
    equal(atlas.characterQuestCompleted(id), nil, "a failing quest log has no checkmark")
    C_QuestLog = nil
    equal(atlas.characterQuestCompleted(id), nil, "an unavailable quest log has no checkmark")
    C_QuestLog, issecretvalue = previousLog, previousSecret
end
do
    local previousLog, previousFaction = C_QuestLog, UnitFactionGroup
    local flags = {}
    C_QuestLog = { IsQuestFlaggedCompleted = function(id) return flags[id] or false end }
    UnitFactionGroup = function() return "Alliance" end
    local reward = atlas.questMountRewards[1834]
    local steps = atlas.questRewardProgressSteps(reward)
    local function check(expected, label)
        local completed, total = atlas.questRewardChainProgress(reward, steps)
        equal(completed, expected, label)
        equal(total, 5, "four cultivation quests and the reward, excluding waits")
    end
    check(0, "a fresh character has no Ochre Dreamtalon quest credit")
    flags[77677], flags[78398] = true, true
    check(2, "the completed cultivation quests advance the bar")
    flags[77762] = true
    check(3, "turning in the exact reward quest completes one row")
    local view = assert(atlas.questProgressGuide({ id = 1834, spell = reward.spell }, reward))
    equal(atlas.progressGuideSectionCompleted(view.sections[3]), false, "the list preserves an incomplete prerequisite")
    equal(atlas.progressGuideSectionCompleted(view.sections[5]), true, "the list checks the completed reward quest")
    equal(atlas.questGiverWaypoints[steps[1].id][1].npc, 209292, "the initial quest starts at the sprout")
    equal(#atlas.questRewardProgressSteps({ quests = { { id = 100 } } }), 0, "a standalone reward tracks only its own quest")
    local branches = { quests = { { id = 111, faction = "Alliance" }, { id = 112, faction = "Horde" } },
        progressQuests = { { 101, 102 }, 103 } }
    flags[101], flags[102], flags[112] = true, true, true
    local completed, total = atlas.questRewardChainProgress(branches, atlas.questRewardProgressSteps(branches))
    equal(completed, 1, "alternative quest IDs count once and the other faction's final quest gives no credit")
    equal(total, 3, "two required steps and one of two faction rewards")
    C_QuestLog = nil
    equal(atlas.questRewardChainProgress(reward, steps), nil, "unavailable data does not produce a zero")
    C_QuestLog, UnitFactionGroup = previousLog, previousFaction
end
do
    local maelie = atlas.mountByID(1511)
    local choice = assert(atlas.mountSourceChoices(maelie)[1])
    local note = assert(atlas.acquisitionNoteText(maelie, choice))
    local body = atlas.decorateSource(choice.view or maelie) .. "\n" .. note
    equal(select(2, body:gsub("|Hquest:64292:", "")), 1, "Maelie's quest is linked once across the source and instructions")
    assert(note:find("|Hpawatlasnpc:1511:1|h", 1, true), "keep the hand-in waypoint")
end
do
    local valiance = atlas.mountByID(1774)
    local body = atlas.sourceGuideText(valiance, atlas.decorateSource(valiance))
    assert(body:find("|Hpawatlasnpcid:1774:206572|h", 1, true), "the apple vendor at the start of a line remains a working NPC link")
    assert(body:find("|Hitem:208068", 1, true) and body:find("30 × [^\n]-|Hitem:206576")
        and body:find("10 игроков", 1, true) and body:find("|Hpawatlasnpcid:1774:16061|", 1, true),
        "Valiance explains the apple, raid size and final encounter")
    equal(atlas.rewardItem(valiance).item, 206585, "the dropped reins and the offered apple are distinct items")
    local choice = atlas.mountSourceChoices(valiance)[1]
    equal(atlas.sourceGuaranteedReward(valiance, choice).item, 206585, "the puzzle awards the reins")
    choice.attemptStage = "starter"
    assert(not atlas.sourceGuaranteedReward(valiance, choice), "gathering items for the puzzle does not award the mount")
end
do
    local mount = atlas.mountByID(1674)
    local vendor = assert(atlas.vendorSources(mount))[1]
    equal(vendor.npc, 190892, "the food is turned in to Zon'Wogi")
    equal(vendor.map, 2024, "the hand-in is in the Azure Span")
    local oldItems = C_Item
    local bags = { [201422] = 20, [201420] = 19, [201421] = 20 }
    C_Item = { GetItemCount = function(id, includeBank)
        assert(not includeBank, "the exchange requires the food in the character's bags")
        return bags[id]
    end }
    local function cost()
        return atlas.decorateSource({ id = mount.id, spell = mount.spell, vendorPriceResolved = true,
            journalSourceRaw = vendor.conditions })
    end
    local text = cost()
    local guarantee = assert(atlas.sourceGuaranteedReward(mount, { vendor = vendor }))
    equal(guarantee.item, 201454, "the barter guarantees the Skyclaw reward even before all treats are held")
    equal(select(2, text:gsub("20%s*|Hitem:", "")), 3, "the cost shows all three stacks of twenty")
    assert(not vendor.conditions:find("58.8", 1, true), "farm coordinates are omitted from the exchange")
    for id in pairs(bags) do assert(text:find("|Hitem:" .. id, 1, true), "the food has its own native item link") end
    local check = "ui-questtracker-tracker-check"
    assert(not text:find(check, 1, true), "19 of one food cannot complete the exchange")
    bags[201420] = 20
    local _, marks = cost():gsub(check:gsub("%-", "%%-"), "")
    equal(marks, 1, "all three stacks show a single completion check")
    bags[201422] = nil
    assert(not cost():find(check, 1, true), "an unreadable inventory count cannot complete the exchange")
    C_Item = oldItems
end
do
    for _, row in ipairs({
        { 1776, 414316, 207057, "Horde", "Alliance", "Item: Gift of the White War Wolf" },
        { 1777, 414323, 207083, "Альянс", "Орда", "Источник: дар прожорливого черного грифона" },
    }) do
        local vendorFaction = row[1] == 1776 and "Horde" or "Alliance"
        local source = table.concat({ row[4], "Drop: Time Rifts", "Vendor: Warden Krizzik",
            "Cost: 3000|Hcurrency:2594|h[Currency]|h", "", row[5], row[6] }, "\n")
        local mount = { id = row[1], spell = row[2], journalSourceRaw = source }
        local choices = assert(atlas.factionMountSourceChoices(mount))
        equal(#choices, 3, "the direct purchase, drop, and cross-faction gift each have their own route")
        local found = {}
        for _, choice in ipairs(choices) do
            if choice.vendor then
                found.purchase = choice.view.faction == vendorFaction
                    and choice.vendor.conditions:find("3000", 1, true) and choice.vendor.conditions:find("currency:2594", 1, true)
            elseif choice.verifiedDrop then
                found.drop = choice.view.faction == vendorFaction and choice.view.trackingCompatible
            elseif choice.factionGift then
                found.gift = choice.view.faction ~= vendorFaction and choice.factionGift.item == row[3]
                    and choice.factionGift.quality == 4 and choice.view.trackingCompatible == false
            end
        end
        assert(found.purchase and found.drop and found.gift, "each route has the correct faction, price, or gift item")
        for _, choice in ipairs(choices) do
            equal(atlas.sourceWindowKey(mount, choice), choice.verifiedDrop and "timeRift" or nil,
                "only the faction's drop has a Time Rift countdown")
        end
        mount.spell = 1
        assert(not atlas.factionMountSourceChoices(mount), "a different spell cannot inherit a faction gift")
    end
end
equal(atlas.mountByID(1414).kind, "Взаимодействие", "Blanchy is an interaction")
equal(atlas.navigationPoints[802][120].map, 632, "crystals in a subzone keep their own map")
local kuri = atlas.mountLocations({ id = 2749 }, nil, true)
assert(#kuri == 2 and kuri[1].map == 2413 and kuri[1].npc == 242358 and kuri[1].x == .678 and kuri[1].y == .275
    and kuri[1].quest == 90467 and kuri[1].item == nil and kuri[2].item == 255826 and kuri[2].x == .6615 and kuri[2].y == .2547,
    "Kuri's quest giver and offering stay separate waypoints for their own stages")
local alsoAtKuri = { map = 2413, npc = 242358, x = .678, y = .275, item = 255826 }
local kuriPager = atlas.ui.sourceWaypointPoints({ kuri[1], kuri[1], kuri[2], alsoAtKuri, { map = 2413 } })
assert(#kuriPager == 3 and kuriPager[1] == kuri[1] and kuriPager[2] == kuri[2] and kuriPager[3] == alsoAtKuri,
    "one coordinator groups the stages, removes identical entries, and retains separate actions at a shared point")
assert(not atlas.mountByID(92011).sourceRequirements, "exploration by itself does not imply a guarantee")
local classify = atlas.classifyMountSource
do
    local zenet = assert(atlas.mountByID(1672))
    equal(classify(zenet).subtype, "Рарка", "Zenet Egg has a rare source")
    equal(zenet.boss, "Зенет Авис", "the card names the rare instead of the egg")
    local point = assert(atlas.mountLocations(zenet, nil, true)[1])
    equal(point.npc, 193209, "Zenet Avis is the source of the egg")
    equal(point.map, 2023, "Zenet Avis is in the Ohn'ahran Plains")
    local previousPortrait = SetPortraitTextureFromCreatureDisplayID
    SetPortraitTextureFromCreatureDisplayID = function() end
    equal(select(2, atlas.sourcePortrait(zenet, zenet, point)), 101441, "Zenet Avis has her own portrait on the card")
    SetPortraitTextureFromCreatureDisplayID = previousPortrait
    equal(atlas.lootItems[1672].item, 200879, "the card still shows the original Zenet Egg")
    for _, id in ipairs({ 1438, 1439, 1440 }) do
        local mount = assert(atlas.mountByID(id))
        local source = assert(mount.journalSourceOverride)
        assert(source:find("{item:181732}", 1, true) and source:find("{item:181733}", 1, true),
            "both tributes that drop the original egg are shown")
        equal(atlas.heldItemForMount(id).item, 184159, "the card tracks the unhatched Necroray Egg")
    end
    equal(atlas.questMountRewards[1043].starter, atlas.attemptStages[1043].item.item, "Kua'fon's egg starts the chain")
end
do
    local priorFaction = UnitFactionGroup
    local salvage = atlas.islandSalvage
    equal(salvage.containers[173989].amount, 175, "Jorundall Salvage costs 175 dubloons")
    equal(salvage.containers[173990].amount, 120, "Molten Cay Salvage costs 120 dubloons")
    for _, case in ipairs({
        { "ruRU", "Alliance", "Источник: островные экспедиции", 161091, 1161 },
        { "enUS", "Horde", "Drop: Island Expeditions", 161067, 1165 },
    }) do
        language = case[1]
        UnitFactionGroup = function() return case[2] end
        for id, bags in pairs(salvage.mounts) do
            local stage = atlas.attemptStages[id].reward
            local mount = { id = id, kind = "Добыча", journalSourceRaw = case[3] }
            local choices = { { category = "loot", view = mount } }
            atlas.addIslandSalvageSource(mount, choices)
            assert(choices[1].islandExpedition and not choices[1].vendor, "the expedition remains a separate loot source")
            equal(#choices, 2, "only the current faction's salvage vendor is listed")
            local sale = choices[2]
            equal(classify(mount, sale).key, "loot", "buying salvage is not a direct mount purchase")
            equal(sale.vendor.npc, case[4], "the player can visit their own faction's vendor")
            equal(sale.vendor.map, case[5], "the waypoint is on the vendor's city map")
            equal(stage.items, bags, "eligible openings and the card share the same bag list")
            local seen = {}
            for _, item in ipairs(bags) do
                assert(not seen[item], "a bag is shown once per mount")
                seen[item] = true
                local bag = assert(salvage.containers[item])
                assert(sale.vendor.conditions:find("{item:" .. item .. "}", 1, true), "each bag has its own item link")
                assert(sale.vendor.conditions:find(bag.amount .. " |Hcurrency:1710|h", 1, true), "the price is in Seafarer's Dubloons")
            end
        end
    end
    for _, id in ipairs({ 1208, 1042 }) do
        local choices = { { category = "vendor" } }
        atlas.addIslandSalvageSource({ id = id }, choices)
        equal(#choices, 1, "direct dubloon purchases do not gain a salvage route")
    end
    local otherRoute = { { category = "loot" } }
    atlas.addIslandSalvageSource({ id = 1212, journalSourceRaw = "Drop: Other activity" }, otherRoute)
    equal(#otherRoute, 1, "a different journal source does not acquire island salvage")
    UnitFactionGroup, language = priorFaction, "ruRU"
end
for _, id in ipairs({ 312, 982, 1166 }) do
    equal(classify(atlas.mountByID(id)).key, "fishing", "actual teaching item is fished")
end
equal(classify(atlas.mountByID(16)).key, "fishing", "the guaranteed outcome of a fished egg belongs to fishing")
equal(classify(atlas.mountByID(1434)).key, "loot", "fishing a reagent is not direct fishing")
equal(classify({ id = 1, kind = "Профессия" }).key, "profession", "native profession source")
equal(classify(atlas.mountByID(1324)).key, "loot", "exploration presentation remains loot")
equal(classify(atlas.mountByID(1735)).key, "event", "direct public event reward")
local alterac = classify(atlas.mountByID(1285))
equal(alterac.key, "quest", "current Russian journal title resolves to the actual Alterac quest")
equal(alterac.eventID, 1808, "anniversary quest keeps its seasonal condition")
equal(classify(atlas.mountByID(2821)).key, "pvp", "reviewed rated arena reward")
for _, id in ipairs({ 2805, 2817 }) do
    local mount = assert(atlas.mountByID(id))
    local route = classify(mount)
    equal(route.state, "historical", "Season 1 dungeon drop is outside the Season 2 pool")
    equal(route.seasonal, true, "the dungeon drop is temporarily unavailable")
    equal(route.historyKey, "loot", "historical dungeon source remains loot")
    assert(mount.availability.englishConditions:find("Challenger’s Cache", 1, true), "history keeps the second drop source")
end
local oldAlliance = atlas.mountByID(1351)
local oldHorde = atlas.mountByID(2571)
equal(oldAlliance.kind, "Торговец", "old rated season has the verified current saddle purchase")
assert(oldAlliance.journalSourceRaw:find("Shadowlands", 1, true), "native seasonal source retained")
local allianceVendor = atlas.vendorSources(oldAlliance)[1]
local hordeVendor = atlas.vendorSources(oldHorde)[1]
equal(allianceVendor.npc, 73190, "Alliance saddle merchant")
equal(hordeVendor.npc, 73151, "Horde saddle merchant")
equal(allianceVendor.x, .768, "Alliance waypoint is normalized")
equal(hordeVendor.y, .730, "Horde waypoint is normalized")
assert(allianceVendor.conditions:find("{item:103533}", 1, true), "purchase keeps the saddle item ID")
equal(classify(oldAlliance, { vendor = allianceVendor }).key, "purchase", "old PvP season vendor classification")
equal(atlas.reviewSaddlePurchase(1351, 327407, "PvP", "PvP: Shadowlands: Season 2"), nil, "unexpected native season is preserved")
equal(atlas.reviewSaddlePurchase(1351, 327408, "PvP", "PvP: Shadowlands: Season 1"), nil, "wrong teaching spell never inherits an offer")
local veteran = atlas.mountByID(422)
equal(classify(veteran).key, "achievement", "current Veteran II achievement preserved")
local veteranVendor = atlas.extraSaddlePurchase(veteran)
equal(classify(veteran, { vendor = veteranVendor }).key, "purchase", "Veteran mount retains independent purchase")
local blackMalice = atlas.mountByID(3133)
equal(classify(blackMalice).key, "promotion", "Black Malice keeps the promotion category")
equal(classify(blackMalice).state, "unknown", "promotion is subject to a valid code and store stock")
assert(blackMalice.journalSourceOverride:find("17 ноября 2026 года", 1, true), "ended preorder shown with the valid code condition")
local felcycle = atlas.mountByID(1943)
local puzzleRoute = classify(felcycle)
equal(puzzleRoute.key, "loot", "Felcycle comes from a puzzle reward chest")
equal(puzzleRoute.eventID, nil, "Felcycle is available outside its debut event")
assert(felcycle.journalSourceOverride:find("{item:229348}", 1, true), "Felcycle override has the exact mount reward link")
assert(felcycle.journalSourceRaw:find("?", 1, true), "Felcycle preserves the original journal source")
assert(atlas.mountByID(1794).journalSource:find("Whodunnit?", 1, true), "punctuation in a verified achievement is preserved")
for _, id in ipairs({ 17, 84, 367, 368 }) do
    equal(classify(atlas.mountByID(id)).key, "progress", "reviewed class level grant " .. id)
end
assert(atlas.decorateSource(atlas.mountByID(367)):find("повышении уровня", 1, true),
    "updated class acquisition is shown for the reviewed legacy journal entry")
equal(classify(atlas.mountByID(780)).key, "quest", "Felsaber is acquired during the starting quest")
local deathKnight = atlas.mountByID(221)
equal(classify(deathKnight).key, "quest", "starting death knight quest replaces misleading trainer heading")
equal(classify(deathKnight, atlas.extraDirectGrantSource(deathKnight)).key, "progress",
    "automatic deathcharger grant remains a separate route")
local scarab = classify(atlas.mountByID(937))
equal(scarab.key, "progress", "Scarab Lord grant has a known method")
equal(scarab.state, "unknown", "Scarab Lord grant is conditional on historic title eligibility")
language = "enUS"
assert(atlas.vendorSources(oldHorde)[1].conditions:find("{item:103533}", 1, true), "English purchase keeps the same saddle item ID")
language = "ruRU"
equal(classify(atlas.mountByID(1484)).key, "progress", "reviewed covenant Renown grant")
local tauralus = atlas.mountByID(1369)
equal(classify(tauralus).key, "purchase", "native Renown vendor retains the purchase")
equal(classify(tauralus, assert(atlas.extraDirectGrantSource(tauralus))).key, "progress", "free Renown grant is a separate route")
do
    local originalDifficulty, originalLocks = GetDifficultyInfo, atlas.bossDifficultyLockouts
    local modes = { [3] = { "10 Player", 10 }, [4] = { "25 Player", 25 },
        [5] = { "10 Player (Heroic)", 10, true }, [6] = { "25 Player (Heroic)", 25, true },
        [7] = { "Looking For Raid", 25 }, [14] = { "Normal", 30 }, [15] = { "Heroic", 30, true },
        [17] = { "Raid Finder", 25 }, [233] = { "Mythic – Flexible Raid", 25, true, true } }
    function GetDifficultyInfo(id)
        local mode = assert(modes[id], "unexpected difficulty " .. id)
        return mode[1], "raid", mode[3], false, mode[3], mode[4], nil, id == 7 or id == 17,
            id == 233 and 15 or mode[2], mode[2]
    end
    local sporeglider = assert(atlas.mountByID(2950))
    local view = assert(sporeglider.sourceGroups[1])
    equal(view.sourceKind, "Босс", "the reagent drops from a boss")
    equal(classify(sporeglider, { view = view }).subtype, "Сбор предметов", "the mount needs a guaranteed collection")
    local reward = atlas.guaranteedRewards[sporeglider.id]
    equal(reward.item, 269240, "collection produces the mount item")
    equal(reward.reagent.required, 4, "four snacks guarantee the result")
    local sporefall = atlas.sourceDifficulty(view, true)
    equal(#sporefall, 4, "Sporefall has four eligible difficulties")
    for index, id in ipairs({ 17, 14, 15, 233 }) do
        equal(sporefall[index].name, modes[id][1], "Sporefall display order")
    end
    equal(sporefall[4].sizes[1], "15–25", "Sporefall uses flexible Mythic")
    local legacy = atlas.sourceDifficulty({ isRaid = true, difficulties = { [6] = true, [5] = true,
        [4] = true, [3] = true, [7] = true } }, true)
    for index, id in ipairs({ 7, 3, 4, 5, 6 }) do
        equal(legacy[index].name, modes[id][1], "legacy display order and group size")
    end
    local locks = { { difficultyID = 6, difficultyIDs = { 6, 5 } }, { difficultyID = 4 },
        { difficultyID = 7 }, { difficultyID = 3 } }
    atlas.sortRaidLockouts(locks)
    for index, id in ipairs({ 7, 3, 4, 6 }) do equal(locks[index].difficultyID, id, "raid table order") end
    equal(table.concat(locks[4].difficultyIDs, ","), "5,6", "shared heroic sizes are ordered together")
    GetDifficultyInfo, atlas.bossDifficultyLockouts = originalDifficulty, originalLocks
end
for _, locale in ipairs({ "ruRU", "enUS" }) do
    language = locale
    local en = locale == "enUS"
    local rank = en and "Renown: " or "Известность: "
    for _, id in ipairs({ 1354, 1357, 1365, 1369, 1384, 1388, 1398, 1399, 1485, 1489, 1494, 1496 }) do
        local offer = atlas.reviewedVendorOffers[id]
        local source = ("Covenant: %s\nZone: %s"):format(
            ({ "Kyrian", "Venthyr", "Night Fae", "Necrolord" })[offer.covenant], offer.englishZone)
        local mount = { id = id, spell = offer.spell, journalSourceRaw = source }
        mount.journalSourceOverride, mount.reviewedVendorOffer = atlas.reviewedVendorSource(mount)
        local vendor = assert(atlas.vendorSources(mount))[1]
        equal(vendor.npc, offer.npc, "covenant Renown vendor identity " .. id)
        assert(vendor.conditions:find(rank .. offer.renown, 1, true))
        assert(vendor.conditions:find(offer.amount .. " |Hcurrency:1813|h", 1, true))
        if offer.renown == 39 then
            assert(vendor.conditions:find(offer.offerings .. " |Hcurrency:1885|h", 1, true),
                "the purchased replacement also costs Grateful Offerings")
            mount.directSourceGrant = atlas.directMountGrants[id]
            local grant = assert(atlas.extraDirectGrantSource(mount))
            assert(grant.view.journalSourceRaw:find(rank .. "39", 1, true))
            assert(not grant.view.journalSourceRaw:find("1813", 1, true), "a free grant has no price")
        end
        mount.journalSourceRaw = "Vendor: Another seller\n" .. source
        equal(atlas.reviewedVendorSource(mount), nil, "unrelated merchant keeps the native source")
    end
    for _, id in ipairs({ 1310, 1393 }) do
        local offer = atlas.covenantPurchaseAlternatives[id]
        local mount = { id = id, spell = offer.spell, kind = "Добыча" }
        local vendor = assert(atlas.extraCovenantPurchase(mount))
        assert(vendor.conditions:find(rank .. offer.renown, 1, true))
        equal(classify(mount).key, "loot", "the Renown offer does not replace the rare drop")
        equal(classify(mount, { vendor = vendor }).key, "purchase", "the extra vendor is a paid route")
    end
    local dreamstag = { id = 1808, spell = 423871, journalSourceRaw = "Vendor: Talisa Whisperbloom\nCost: 1\n\nVendor: Other merchant\nCost: 2" }
    local vendors = atlas.vendorSources(dreamstag)
    assert(vendors[1].conditions:find(rank .. "18", 1, true))
    equal(vendors[2].conditions, "Cost: 2", "unrelated route never inherits a Renown requirement")
    local lizi = { id = 1639, spell = 374247, journalSourceRaw = "Quest: To Tame a Thunderspine\nZone: Ohn'ahran Plains" }
    assert(atlas.decorateSource(lizi):find(rank .. "9", 1, true), "known quest displays the Renown unlock")
    lizi.journalSourceRaw = "Quest: Some other quest"
    assert(not atlas.decorateSource(lizi):find(rank, 1, true), "unrelated quest does not inherit the unlock")
end
do
    local oldLog, oldLink, oldFaction = C_QuestLog, GetQuestLink, UnitFactionGroup
    local title, side = "Ein gemeinsamer Name"
    local mount = { id = 884, spell = 231434, journalSourceRaw = "Quest: " .. title }
    GetQuestLink = nil
    C_QuestLog = { GetTitleForQuestID = function(id)
        assert(id == 46089 or id == 46178, "only this mount's verified quests are candidates")
        return title
    end }
    UnitFactionGroup = function() return side end
    assert(not atlas.decorateSource(mount):find("|Hquest:", 1, true), "identical native titles need a known faction")
    for faction, id in pairs({ Alliance = 46089, Horde = 46178 }) do
        side = faction
        assert(atlas.decorateSource(mount):find("|Hquest:" .. id .. ":", 1, true), "native title resolves by faction")
    end
    C_QuestLog, GetQuestLink, UnitFactionGroup = oldLog, oldLink, oldFaction
end
language = "ruRU"
local tiger = atlas.mountByID(196)
local landro = assert(atlas.vendorSources(tiger))[1]
equal(landro.redemption, "tcg", "Landro code redemption is typed")
assert(landro.conditions:find("TCG", 1, true) and not landro.conditions:find("Ландро", 1, true)
    and not landro.conditions:find("Landro", 1, true), "the TCG requirement does not repeat the vendor")
equal(classify(tiger, { vendor = landro }).key, "promotion", "redemption is not purchase")
equal(classify(tiger, { vendor = { name = "Landro Longshot", price = 10 } }).key, "purchase", "actual sale is not redemption")
local gorger = { id = 1391, kind = "Квест", locations = { {} }, npcs = { 160821 } }
local chain, grant = atlas.questAcquisitionChain({ id = 1391, spell = 333027 })
assert(chain and chain.starter == 180583 and chain.firstQuest == 61839 and chain.finalQuest == 62046,
    "the native Gorger spell binds to one verified acquisition chain")
equal(atlas.questAcquisitionChain({ id = 1391, spell = 332256 }), nil, "wrong teaching spell cannot bind the chain")
equal(atlas.ui.withoutChainQuest("Задание: |cffffff00[Новая стая]|r\nТребуется: ключ", chain),
    "Требуется: ключ", "the cold final quest headline is removed without hiding unrelated conditions")
local chainLink = "|cffffff00|Hquest:62046:0|h[Новая стая]|h|r"
do
    local reward = assert(atlas.questMountRewards[866])
    local final = atlas.sourceQuestReference(46813, "Затерянный ледник")
    local start = atlas.sourceQuestReference(46719, atlas.questPlaceholder(46719))
    local condition = "Требуется: " .. final
    local body = "Задание: " .. final .. "\nЗадание: [Послание Амал'тазада]\n" .. condition
    equal(atlas.ui.withQuestRewards(body, reward), "Начало цепочки: " .. start .. "\n" .. condition,
        "a direct questline has one linked start and keeps independent conditions")
end
equal(atlas.ui.withoutChainQuest("Задание: " .. chainLink .. "\nЗадание: " .. chainLink .. " после сдачи ключа", chain),
    "Задание: " .. chainLink .. " после сдачи ключа", "a real quest link is removed only if it is the entire duplicate value")
local chainText = atlas.ui.questChainTooltip(chain, grant)
assert(chainText:find(assert(atlas.referenceNames.quest[62046])[1], 1, true) and chainText:find("Верный пожиратель", 1, true)
    and not chainText:find("|H", 1, true), "quest and reward names are present without noninteractive hyperlink markup")
local aquilon = atlas.questAcquisitionChain({ id = 1493, spell = 353877 })
assert(aquilon and aquilon.firstQuest == 64529 and aquilon.starter == 187282, "a different verified rare starter has the same chain model")
local gravewing = atlas.questAcquisitionChain({ id = 803, spell = 215545 })
assert(gravewing and gravewing.firstQuest == 64530 and gravewing.starter == 187283, "the Venthyr chain preserves its exact quest and starter")
local wilderling = atlas.questAcquisitionChain({ id = 1487, spell = 353859 })
do
    local lizi = { id = 1639, spell = 374247, kind = "Квест" }
    local choice = { category = "quest" }
    choice.questChain, choice.chainGrant = atlas.questChainForSource(lizi, choice)
    local liziChain = assert(atlas.questChainGuaranteedReward(choice))
    equal(liziChain.finalQuest, 71209, "only Beast of the Plains rewards Lizi")
    equal(liziChain.reward, 192799, "the Lizi chain uses the actual mount item")
    equal(atlas.questChainForSource(lizi, { category = "vendor", vendor = {} }), nil,
        "the quest chain does not attach to a purchase")
    equal(atlas.directQuestReward(lizi, choice), nil, "the standalone reward row does not duplicate the chain")
    equal(atlas.questChainTitle(liziChain, 71197), "Приручение громоспина", "numbered links retain a full tooltip title")
    equal(atlas.questChainTitle(liziChain, 66676), "Скрытное проникновение", "the prerequisite links the actual quest")
    local previousLog, previousLink = C_QuestLog, GetQuestLink
    C_QuestLog, GetQuestLink = nil, nil
    local summary = atlas.ui.questChainSummary(liziChain)
    assert(summary:find("|Hquest:71209:0|h[Дитя равнин]|h", 1, true) and not summary:find(" / ", 1, true))
    for _, id in ipairs({ 66676, 71196, 71197, 71198, 71199, 71195 }) do
        assert(not summary:find("|Hquest:" .. id .. ":", 1, true), "the compact card keeps only the real reward link")
    end
    local points = assert(atlas.questRewardWaypoints(lizi, choice))
    equal(#points, 2, "the route shows the verified start and finish points when progress is unknown")
    equal(points[1].quest, 71196, "the first default pin sends a fresh character to the start")
    equal(points[1].x, .561, "the first day points to the spring")
    equal(atlas.questRewardTarget(atlas.questNavigationReward(lizi, choice), points[1]).boss,
        "Посвященная Радия", "coordinates and target share the exact NPC")
    C_QuestLog = { IsOnQuest = function(id) return id == 71195 end,
        IsQuestFlaggedCompleted = function(id) return id ~= 71195 and id ~= 71209 end }
    equal(atlas.questRewardWaypoints(lizi, choice)[1].quest, 71195,
        "the fifth accepted quest keeps its own ID at the final questgiver's location")
    local complete, total = atlas.questChainProgress(liziChain)
    equal(complete, 4, "the side storyline is a prerequisite, separate from the visible reward chain count")
    equal(total, 6, "five taming quests and the reward occupy six quest cards")
    C_QuestLog = { IsOnQuest = function(id) return id == 71198 end,
        IsQuestFlaggedCompleted = function(id) return id == 71196 or id == 71197 end }
    local thirdStage = assert(atlas.questRewardWaypoints(lizi, choice))[1]
    equal(thirdStage.quest, 71198, "the active third day does not keep a pin from the first day")
    equal(thirdStage.x, .5709, "the third day points to the cauldron area")
    equal(atlas.questGiverWaypoints[71197][1].x, .562, "the second day's observation is scoped to its own stage")
    equal(atlas.questGiverWaypoints[71199][1].y, .776, "the fourth day points to where Radiya takes the pelts")
    equal(atlas.questChainProgress(liziChain), 2, "the progress bar counts completed taming days")
    C_QuestLog.GetTitleForQuestID = function(id)
        if id == 66676 then return "Скрытное проникновение" end
        if id == 71209 then return "Дитя равнин" end
        return "Приручение громоспина"
    end
    local tooltip = atlas.ui.questChainTooltip(liziChain, choice.chainGrant, 71209)
    assert(tooltip:find("|cffffd200Приручение громоспина|r", 1, true))
    tooltip = tooltip:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
    assert(tooltip:find("3. Приручение громоспина · В процессе", 1, true)
        and tooltip:find("1. Приручение громоспина · Выполнено", 1, true)
        and tooltip:find("4. Приручение громоспина · Не выполнено", 1, true)
        and tooltip:find("Выходной посвященной", 1, true))
    C_QuestLog = { IsQuestFlaggedCompleted = function(id) return id == 71209 end }
    equal(atlas.questChainProgress(liziChain), 1, "the reward quest contributes its own step")
    equal(select(6, atlas.questChainProgress(liziChain)), true, "the completed reward is reported separately")
    equal(atlas.questRewardWaypoints(lizi, choice)[1].quest, 71209, "a finished chain shows the reward location")
    C_QuestLog, GetQuestLink = previousLog, previousLink
end
do
    local oldLog, oldFaction = C_QuestLog, UnitFactionGroup
    local completed, faction = {}, "Alliance"
    UnitFactionGroup = function() return faction end
    C_QuestLog = { IsQuestFlaggedCompleted = function(id) return completed[id] == true end,
        IsOnQuest = function() return false end }

    local function progress(id, count, total, choice)
        local row = atlas.periodicQuestChains[id]
        local mount = { id = id, spell = row.spell, kind = "Квест" }
        choice = choice or { category = "quest" }
        if row.chain then choice.questChain, choice.chainGrant = atlas.questChainForSource(mount, choice) end
        local n, max, reset = atlas.periodicQuestProgress(mount, choice)
        equal(n, count, "done stages for mount " .. id)
        equal(max, total, "total stages for mount " .. id)
        equal(reset, total and "daily" or nil, "verified cadence for mount " .. id)
    end

    local function periodicGuide(id, choice)
        local row = atlas.periodicQuestChains[id] or atlas.questAcquisitionChains[id]
        local mount = { id = id, spell = row.spell, kind = "Квест" }
        choice = choice or { category = "quest" }
        if choice.view then mount.sourceGroups = { choice.view } end
        if atlas.questAcquisitionChains[id] then
            choice.questChain, choice.chainGrant = atlas.questChainForSource(mount, choice)
        end
        return atlas.periodicProgressGuide(mount, choice)
    end

    for _, id in ipairs({ 55, 311, 1329, 1414, 1511 }) do
        assert(not atlas.periodicQuestChains[id], "items, offerings and sightings cannot become quest rows")
    end
    faction = "Horde"
    for _, id in ipairs({ 1043, 1249, 1320, 1569, 2560 }) do
        local data = atlas.periodicQuestChains[id]
        local count = #data.quests
        local view = assert(periodicGuide(id))
        equal(#view.sections, count, "bar and list use the same quests")
        equal(data.quests[count], data.finalQuest, "the last row is the reward quest")
        completed = { [data.quests[1]] = true }
        progress(id, 1, count)
        completed = { [data.finalQuest] = true }
        progress(id, 1, count)
        for i, section in ipairs(view.sections) do
            equal(section.progressQuest.id, data.quests[i], "each row opens its actual quest")
            equal(atlas.progressGuideSectionCompleted(section), i == count, "only the reward quest receives a check")
        end
    end
    completed = { [44990] = true, [44991] = true, [44993] = true }
    progress(793, 2, 15) -- Faction visits are alternatives at a single step.
    progress(793, nil, nil, { vendor = {} })
    equal(periodicGuide(793, { vendor = {} }), nil, "vendor source does not open unrelated periodic steps")
    local falcosaur = assert(periodicGuide(793))
    equal(#falcosaur.sections, 15, "alternative capital visits share one guide row")
    equal(falcosaur.sections[2].progressQuest.id, 44993, "Horde links to the Horde capital quest")
    completed[44993] = nil
    equal(atlas.progressGuideSectionCompleted(falcosaur.sections[2]), true, "either quest completes the same checkpoint")
    completed[44991] = nil
    equal(atlas.progressGuideSectionCompleted(falcosaur.sections[2]), false, "a visit is incomplete until one quest is done")
    completed = { [36912] = true, [37048] = true, [37049] = true, [36990] = true }
    progress(609, 3, 13)
    faction = "Alliance"
    progress(609, 1, 13)

    for _, fixture in ipairs({
        { 609, 13, 36916, 36912 }, { 615, 8, 36915, 36946 }, { 628, 11, 36913, 36944 },
        { 629, 10, 36918, 36945 }, { 637, 13, 36911, 36917 }, { 647, 8, 36914, 36950 },
    }) do
        local id, count = fixture[1], fixture[2]
        for i, side in ipairs({ "Alliance", "Horde" }) do
            faction = side
            local view = assert(periodicGuide(id))
            equal(#view.sections, count, "capture and training belong to the same faction route")
            equal(view.sections[1].progressQuest.id, fixture[i + 2], "the first quest captures this animal")
            for index, section in ipairs(view.sections) do
                local questID = atlas.periodicQuestChains[id].variants[side].quests[index]
                equal(section.progressQuest.id, questID, "each stable row opens the correct training quest")
            end
        end
    end

    completed = {}
    local accountDone = { [44990] = true, [44991] = true, [36916] = true }
    C_QuestLog.IsQuestFlaggedCompletedOnAccount = function(id) return accountDone[id] == true end
    progress(793, 0, 15)
    C_QuestLog.IsOnQuest = function(id) return id == 44993 end
    local shared = assert(periodicGuide(793))
    equal(shared.sections[2].progressQuest.id, 44993, "the active personal visit stays selected")
    equal(atlas.progressGuideSectionCompleted(shared.sections[2], nil, true), false, "an alt visit is not a personal checkmark")
    equal(atlas.progressGuideSectionCompleted(shared.sections[2]), true, "the shared capital visit still meets the unlock")
    C_QuestLog.IsOnQuest = function() return false end
    for _, id in ipairs({ 793, 794, 795, 796 }) do
        accountDone[atlas.periodicQuestChains[id].finalQuest] = true
        progress(id, 0, 15)
        local view = assert(periodicGuide(id))
        equal(#view.sections, 15, "faction visits occupy one step per hatchling")
        equal(atlas.progressGuideSectionCompleted(view.sections[3]), false, "the warband reward leaves unrelated flags alone")
        equal(atlas.progressGuideSectionCompleted(view.sections[15], nil, true), false, "the shared reward is not personally complete")
        equal(atlas.progressGuideSectionCompleted(view.sections[15]), true, "shared reward eligibility is preserved")
    end
    faction = "Alliance"
    progress(609, 0, 13)
    C_QuestLog.IsQuestFlaggedCompletedOnAccount = nil

    completed = { [44990] = true, [44991] = true }
    C_QuestLog.IsAccountQuest = function(id) return id == 44991 end
    progress(793, 1, 15) -- A shared quest can report a true character flag on another character.
    local required = { completionAll = { { id = 44990, account = true }, { 44991, 44993 } }, account = true }
    equal(atlas.progressGuideSectionCompleted(required, nil, true), false, "all mandatory checkpoints need personal evidence")
    completed[44993] = true
    equal(atlas.progressGuideSectionCompleted(required, nil, true), true, "one personal alternative completes its checkpoint")
    C_QuestLog.IsAccountQuest = function(id) if id ~= 44990 then return id == 44991 end end
    equal(atlas.progressGuideSectionCompleted(required, nil, true), nil, "unresolved scope leaves personal completion unknown")
    C_QuestLog.IsAccountQuest = nil

    completed = { [71196] = true, [71197] = true, [66676] = true }
    progress(1639, 2, 6)
    completed = { [71209] = true }
    progress(1639, 1, 6)
    local liziGuide = assert(periodicGuide(1639))
    equal(liziGuide.sections[1].progressQuest.id, 71196, "Lizi starts with the first tracked taming day")
    equal(liziGuide.sections[#liziGuide.sections].progressQuest.id, 71209, "Lizi includes the reward quest")
    equal(atlas.progressGuideSectionCompleted(liziGuide.sections[1]), false, "the final quest leaves earlier days unchecked")
    completed = { [62046] = true }
    progress(1391, 1, 7)
    equal(#assert(periodicGuide(1391)).sections, 7, "Loyal Gorger opens its seven actual quests")
    equal(#assert(periodicGuide(803, { category = "loot" })).sections, 1, "single-quest grants have a progress view")
    C_QuestLog, UnitFactionGroup = oldLog, oldFaction
end

local sourceGorger = { id = 1391, spell = 333027, kind = "Рарка" }
local gorgerChoice = { category = "loot" }
gorgerChoice.questChain, gorgerChoice.chainGrant = atlas.questChainForSource(sourceGorger, gorgerChoice)
equal(atlas.questChainGuaranteedReward(gorgerChoice).finalQuest, 62046,
    "the guaranteed rare-to-quest reward belongs to the final quest, not the starter drop")
equal(atlas.questChainForSource(sourceGorger, { category = "quest", contextOnly = true }), nil,
    "a context-only route does not inherit the completed chain reward")
equal(atlas.questChainForSource(sourceGorger, { category = "loot", view = {}, verifiedDrop = true }), nil,
    "a separate drop does not inherit the completed chain reward")
local cobalt = { id = 188, spell = 41515, kind = "Квест" }
local questChoice = { classification = { key = "quest", state = "current" } }
local jorus = assert(atlas.directQuestReward(cobalt, questChoice)).quests[1]
assert(jorus.id == 11109 and jorus.item == 32859 and not jorus.mode,
    "Jorus directly rewards one mount item from its own chosen quest")
equal(atlas.directQuestReward({ id = 188, spell = 999 }, questChoice), nil, "another spell does not inherit that quest reward")
equal(atlas.directQuestReward({ id = 2561, spell = 123 }, questChoice), nil, "an unverified quest cache is not a fixed reward")
local vorquin = { id = 1683, spell = 394216, kind = "Торговец" }
local vonChoice = assert(atlas.extraQuestRewardSource(vorquin))
vonChoice.classification = atlas.classifyMountSource(vorquin, vonChoice)
local cavalry = assert(atlas.directQuestReward(vorquin, vonChoice)).quests[1]
assert(cavalry.id == 72263 and cavalry.item == 201702 and cavalry.mode == "choice",
    "the alternate Vorquin route guarantees only the item chosen at quest turn-in")
equal(atlas.directQuestReward(vorquin, { vendor = {}, classification = { key = "purchase" } }), nil,
    "the vendor does not inherit the independent choice-reward guarantee")
equal(atlas.directQuestReward({ id = 2606, spell = 1242272, unavailable = true }, questChoice), nil,
    "a retired quest reward never appears active")
assert(wilderling and wilderling.firstQuest == 64528 and wilderling.starter == 187281, "the Night Fae chain validates its existing toast trigger")
local toast = atlas.attemptStages[1487].item.toastItems
atlas.attemptStages[1487].item.toastItems = { 187279 }
equal(atlas.questAcquisitionChain({ id = 1487, spell = 353859 }), nil, "a different event trigger cannot bind the chain")
atlas.attemptStages[1487].item.toastItems = toast
equal(classify(gorger, { category = "loot" }).subtype, "Рарка", "same mount's predecessor is a rare")
local quest = classify(gorger, { category = "quest", contextOnly = true, questStep = true })
equal(quest.key, "quest", "current last quest is distinct from the drop")
equal(quest.requirement, false, "final quest is a direct reward route")
local purchase = { id = 3005, kind = "Торговец" }
local achievement = classify(purchase, { category = "achievement", contextOnly = true, view = { purchaseRequirement = true } })
equal(achievement.key, "achievement", "purchase can be found through a tied achievement")
equal(achievement.requirement, true, "achievement does not grant the purchase")
equal(classify(purchase, { vendor = {} }).key, "purchase", "vendor stays canonical")
local doom = { id = 293, spell = 62048, kind = "Добыча" }
equal(classify(doom).key, "loot", "anniversary drop is loot")
equal(classify(doom).eventID, 1808, "anniversary is a constraint on that drop")
local holidayPurchase = classify(doom, { vendor = { holiday = 1808 } })
equal(holidayPurchase.key, "purchase", "anniversary vendor remains a purchase")
equal(holidayPurchase.eventID, 1808, "anniversary constraint stays on purchase too")
do
    local probe = setmetatable({}, { __index = atlas })
    assert(loadfile("Core/AttemptStages.lua"))("PawAtlas", probe)
    for _, row in ipairs({
        { 286, 227257, 0, .01 }, { 286, 167749, 3 },
        { 287, 227257, 4, .01 }, { 287, 167749, 0 },
        { 473, 226646, 9, .01 }, { 293, 167749, 2, .10 },
        { 1798, 167749, 2, .01 },
    }) do
        local id, npc, count, chance = unpack(row)
        local route = atlas.anniversaryRoutes[id]
        local entry = route.npc == npc and route or route.alternatives[1]
        probe.anniversaryAttempts = function(mount, source)
            equal(mount.id, id, "the progress bar reads the selected holiday reward")
            equal(source, npc, "the progress bar reads the selected holiday boss")
            return count
        end
        local progress = probe.anniversaryDropProgress({ id = id }, entry)
        equal(progress.attempts, count, "anniversary progress includes a visible zero")
        if chance then
            assert(math.abs(progress.perAttempt - chance) < 1e-12, "holiday single-attempt chance")
            assert(math.abs(progress.cumulative - (1 - (1 - chance) ^ count)) < 1e-12, "holiday cumulative chance")
        else
            assert(progress.perAttempt == nil and progress.cumulative == nil, "Doomwalker has no reviewed mammoth rate")
        end
    end
end
do
    local plan = setmetatable({}, { __index = atlas })
    assert(loadfile("Core/WarbandPlan.lua"))("PawAtlas", plan)
    do
        -- A retired purchase isn't a farming route for a character without the old currency.
        local oldItem, oldLocale, count = C_Item, language, 0
        local cat = assert(atlas.mountByID(1576))
        C_Item = { GetItemCount = function(id, bank, charges, reagentBank, accountBank)
            assert(id == 213089 and not bank and not charges and not reagentBank and not accountBank)
            return count
        end }
        local function check(quantity, available, changed)
            count = quantity
            local revision = atlas.journalSourceRevision
            journalEvent("BAG_UPDATE_DELAYED")
            equal(atlas.journalSourceRevision, revision + (changed and 1 or 0), "reindex only when eligibility changes")
            equal(cat.unavailable, not available, "Jigglesworth availability")
            equal(atlas.hiddenUnavailableMounts({ byID = { [cat.id] = false } }).count, 0,
                "bag contents cannot rule out Bullion stored elsewhere")
            local choices = atlas.mountSourceChoices(cat)
            equal(plan.canAddMountToPlan(cat, choices), available, "Jigglesworth plan button")
            local route = choices[1].classification
            if available then
                equal(route.key, "purchase", "enough Bullion unlocks the vendor")
                assert(atlas.decorateSource(cat):find("3 ", 1, true))
            else
                equal(route.state, "historical", "no farmable raid")
                equal(route.historyKey, "achievement", "original raid achievement")
                for _, locale in ipairs({ "ruRU", "enUS" }) do
                    language = locale
                    local body = atlas.ui.historicalSourceBody(cat, atlas.decorateSource(cat))
                    assert(body:find("|Hachievement:15684|h", 1, true))
                    assert(body:find(locale == "ruRU" and "Судьбоносные рейды Темных Земель" or "Fates of the Shadowlands Raids", 1, true))
                end
                language = oldLocale
            end
        end
        check(0, false, false)
        check(2, false, false)
        check(3, true, true)
        check(4, true, false)
        check(2, false, true)
        check(3, true, true)
        check(nil, false, true)
        C_Item = oldItem
    end
    do
        local oldLog, oldItem = C_QuestLog, C_Item
        local oldHolidays, oldAnniversary = atlas.activeVendorHolidays, atlas.anniversaryActive
        local active, done, holidays, held, anniversary = {}, {}, {}, 0, nil
        C_QuestLog = {
            IsOnQuest = function(id) return active[id] == true end,
            IsQuestFlaggedCompleted = function(id) return done[id] == true end,
            IsQuestFlaggedCompletedOnAccount = function() return true end,
        }
        C_Item = { GetItemCount = function(id, bank, charges, reagentBank, accountBank)
            if id == 133762 and not bank and not charges and not reagentBank and not accountBank then return held end
            return 0
        end }
        atlas.activeVendorHolidays = function() return holidays end
        atlas.anniversaryActive = function() return anniversary end
        local ram, warden, tempest = atlas.mountByID(201), atlas.mountByID(764), atlas.mountByID(2261)
        equal(atlas.mountSourceChoices(ram)[1].classification.eventID, 372, "Brewfest vendor")
        holidays[372] = true
        assert(not plan.canAddMountToPlan(ram), "another character's stamp does not unlock the ram")
        for _, quest in ipairs({ 11400, 11419 }) do
            done[quest] = true
            assert(plan.canAddMountToPlan(ram), "each faction's old quest qualifies")
            holidays[372] = nil
            assert(not plan.canAddMountToPlan(ram), "an old stamp needs an active festival")
            holidays[372], done[quest] = true, nil
        end
        assert(not plan.canAddMountToPlan(warden), "a retired reward needs a personal prerequisite")
        held = 1
        assert(plan.canAddMountToPlan(warden), "Remnant of Chaos in character bags")
        held = 0
        for _, quest in ipairs({ 40904, 40962 }) do
            active[quest] = true
            assert(plan.canAddMountToPlan(warden), "active quest in the chain")
            active[quest] = nil
        end
        done[40904] = true
        assert(plan.canAddMountToPlan(warden), "between the two quests")
        done[40962], held = true, 1
        assert(not plan.canAddMountToPlan(warden), "turning in Dark Waters ends the chain")
        equal(atlas.mountSourceChoices(tempest)[1].classification.eventID, 1808, "anniversary achievement")
        assert(not plan.canAddMountToPlan(tempest), "unknown calendar is not an active anniversary")
        anniversary = true
        assert(plan.canAddMountToPlan(tempest))
        anniversary = false
        assert(not plan.canAddMountToPlan(tempest))
        for _, id in ipairs({ 1287, 1288 }) do
            local explorer = atlas.mountByID(id)
            assert(not plan.canAddMountToPlan(explorer), "paid bundles are not plan targets")
            assert(explorer.journalSource:find("2027", 1, true), "dated bundle offer")
            assert(atlas.ui.sourceHistory(explorer):find("2023", 1, true), "keep the old recruitment requirements")
        end
        C_QuestLog, C_Item = oldLog, oldItem
        atlas.activeVendorHolidays, atlas.anniversaryActive = oldHolidays, oldAnniversary
    end
    local priorActive, priorTarget = atlas.anniversaryActive, atlas.planTargetMount
    local priorLocale, priorCurrency = language, C_CurrencyInfo
    local active
    atlas.anniversaryActive = function() return active end
    atlas.planTargetMount = plan.planTargetMount
    C_CurrencyInfo = { GetCurrencyInfo = function(id)
        equal(id, 1166, "Korrak's condition uses Timewarped Badges")
        return { name = language == "enUS" and "Timewarped Badge" or "Искаженный временем знак" }
    end }

    local expectations = {
        [286] = { spell = 61465, item = 43959, npcs = { 227257, 167749 }, quests = { 84256, 60214 },
            faction = "Alliance", normalMap = 156, normalNPC = 31125 },
        [287] = { spell = 61467, item = 44083, npcs = { 227257, 167749 }, quests = { 84256, 60214 },
            faction = "Horde", normalMap = 156, normalNPC = 31125 },
        [293] = { spell = 62048, item = 186469, npcs = { 167749 }, quests = { 60214 }, vendor = true },
        [473] = { spell = 127158, item = 87771, npcs = { 226646 }, quests = { 84282 },
            normalMap = 379, normalNPC = 60491 },
        [1285] = { spell = 306421, item = 172023, faction = "Horde", pvp = true },
        [1292] = { spell = 308250, item = 172022, faction = "Alliance", pvp = true },
        [1798] = { spell = 420097, item = 208572, npcs = { 167749 }, quests = { 60214 }, vendor = true },
    }
    local function assertOverviewOrOrdinary(mount, ordinary, choices, expected)
        if expected.normalMap then
            equal(choices, ordinary, "the original source pages remain the same")
            equal((choices[1].view or mount).sourceMap, expected.normalMap, "the ordinary route keeps its map")
            equal((choices[1].view or mount).npc, expected.normalNPC, "the ordinary route keeps its NPC")
        else
            equal(#choices, 1, "a seasonal mount has one neutral overview when its event is not selected")
            assert(choices[1].calendarOverview and choices[1].contextOnly and not choices[1].planTarget,
                "the seasonal overview is informational")
            assert(not choices[1].calendarEntry and not choices[1].vendor, "seasonal activity is absent from the overview")
        end
    end
    for _, locale in ipairs({ "ruRU", "enUS" }) do
        language = locale
        for id, expected in pairs(expectations) do
            local ordinarySource = expected.normalMap and assert(atlas.dropSourceInfo[id])
            local mount = { id = id, spell = expected.spell, kind = expected.pvp and "Квест" or "Добыча",
                sourceMap = ordinarySource and ordinarySource.map,
                npc = ordinarySource and ordinarySource.bosses and ordinarySource.bosses[1].npc or expected.normalNPC }
            local ordinary = atlas.mountSourceChoices(mount)
            local loot = atlas.lootItems[id]
            local stage = (atlas.attemptStages[id] or {}).reward
            local rate, stageRate = loot and loot.rate, stage and stage.rate
            local quest = stage and stage.questId and stage.questId[1]

            active = nil
            assertOverviewOrOrdinary(mount, ordinary, atlas.calendarCardChoices(mount, ordinary, true), expected)
            active = false
            assertOverviewOrOrdinary(mount, ordinary, atlas.calendarCardChoices(mount, ordinary, true), expected)
            active = true
            assertOverviewOrOrdinary(mount, ordinary, atlas.calendarCardChoices(mount, ordinary, false), expected)
            local holiday = atlas.calendarCardChoices(mount, ordinary, true)
            local count = expected.pvp and 1 or #expected.npcs
            local market
            for _, choice in ipairs(ordinary) do
                if choice.blackMarket then market = choice end
            end
            if id == 473 then
                assert(market, "the Heavenly Onyx Cloud Serpent has a supplemental Black Market source")
                local pin = assert(atlas.mountLocations(mount, nil, true)[1])
                equal(pin.npc, 60491, "the ordinary Sha waypoint tracks the Kun-Lai boss")
                equal(pin.map, 379, "the ordinary Sha pin opens Kun-Lai Summit")
                assert(pin.x == .5381 and pin.y == .6515, "the ordinary Sha uses the permanent Retail spawn")
            end
            equal(#holiday, count + (expected.vendor and 1 or 0) + (market and 1 or 0), "each source appears once")
            local target = assert(holiday[1].planTarget)
            equal(target.planKey, id .. ":tanaris", "the plan key is independent of the native mount target")
            equal(target.planRouteData.item, expected.item, "the exact reward identifies the seasonal route")
            equal(target.planRouteData.faction, expected.faction, "the plan retains faction eligibility")
            for index, choice in ipairs(holiday) do
                if not choice.blackMarket then
                    equal(choice.planRoute, "anniversary", "the card links to the seasonal plan target")
                    equal(choice.planTarget, target, "all pages of the seasonal route share a target")
                end
                if choice.blackMarket then
                    assert(choice == market and not choice.planRoute, "the same Black Market listing stays a mount-wide extra")
                elseif choice.vendor then
                    assert(expected.vendor and index == count + 1, "only the confirmed offer is added")
                    equal(choice.classification.key, "purchase", "the merchant stays a purchase route")
                    equal(choice.vendor.npc, 158061, "Historian Ma'di is the vendor")
                    equal(choice.vendor.map, 71, "the vendor is still linked to Tanaris")
                    assert(choice.vendor.conditions:find("5000 |Hcurrency:1166|h", 1, true) and not choice.calendarEntry,
                        "vendor price is separate from a daily boss entry")
                elseif expected.pvp then
                    equal(choice.classification.key, "pvp", "Korrak's objective is PvP")
                    assert(choice.classification.subtype ~= "Босс", "Korrak's reward is not classified as boss loot")
                    equal(choice.view.sourceMap, 1537, "Korrak's route links Alterac Valley")
                    equal(choice.calendarEntry.quest, 63953, "the holiday objective is the confirmed quest")
                    equal(choice.calendarEntry.frequency, nil, "the battleground objective has no daily boss lockout")
                    equal(target.planFrequency, nil, "the PvP target has no daily reset label")
                    equal(#choice.waypoints, 0, "the battleground reward has no boss coordinates")
                    local names = atlas.referenceNames.quest[63953]
                    local title = names and names[language == "ruRU" and 1 or 2] or atlas.questPlaceholder(63953)
                    assert(choice.requirementText:find("×200", 1, true)
                        and choice.requirementText:find("|Hquest:63953:0|h[" .. title .. "]", 1, true),
                        "Korrak's rule includes the quest and number of earned badges")
                else
                    local npc = expected.npcs[index]
                    equal(atlas.npcRespawns[npc].min, 1, "Tanaris bosses have a one-minute minimum")
                    equal(atlas.npcRespawns[npc].max, 5, "Tanaris bosses have a five-minute maximum")
                    equal(choice.view.npc, npc, "the holiday NPC identifies each exact source")
                    equal(choice.view.sourceMap, 71, "holiday bosses have an independent Tanaris map")
                    equal(choice.view.faction, expected.faction, "each holiday boss page carries the mount's faction")
                    equal(choice.calendarEntry.quest, expected.quests[index], "each boss keeps its own daily quest flag")
                    equal(choice.calendarEntry.frequency, "daily", "each boss has a daily loot lock")
                    equal(choice.waypoints[1].npc, npc, "the waypoint points to the active holiday boss")
                    assert(atlas.hasSourceCoordinates(choice.waypoints[1]), "the boss location has usable coordinates")
                    if id == 286 or id == 287 then
                        local point = choice.waypoints[1]
                        equal(point.x, index == 1 and .460 or .621, "the mammoth page uses the active boss's x coordinate")
                        equal(point.y, index == 1 and .289 or .584, "the mammoth page uses the active boss's y coordinate")
                        local priorPortrait = SetPortraitTextureFromCreatureDisplayID
                        SetPortraitTextureFromCreatureDisplayID = function() end
                        local _, displayID = atlas.sourcePortrait(mount, choice.view, point)
                        SetPortraitTextureFromCreatureDisplayID = priorPortrait
                        equal(displayID, index == 1 and 123760 or 21435, "each mammoth page shows its own boss portrait")
                    end
                    assert(choice.view.trackingCompatible == false and choice.view.noJournalEncounter,
                        "holiday sources cannot inherit ordinary probabilities or encounter lookup")
                end
            end
            for _, choice in ipairs(ordinary) do
                assert(not choice.planTarget and not choice.planRoute, "composing festival pages preserves ordinary choices")
            end
            equal(atlas.lootItems[id], loot, "the normal loot definition is preserved")
            equal((atlas.attemptStages[id] or {}).reward, stage, "the normal attempt definition is preserved")
            equal(loot and loot.rate, rate, "the normal loot rate is preserved")
            equal(stage and stage.rate, stageRate, "the normal attempt rate is preserved")
            equal(stage and stage.questId and stage.questId[1], quest, "the normal quest counter is preserved")

            local changedSpell = { id = id, spell = expected.spell + 1, kind = mount.kind }
            equal(atlas.calendarCardChoices(changedSpell, ordinary, true), ordinary,
                "a mismatched spell never gains a seasonal route")
            active = false
            assertOverviewOrOrdinary(mount, ordinary, atlas.calendarCardChoices(mount, ordinary, true), expected)
        end
    end
    atlas.anniversaryActive, atlas.planTargetMount = priorActive, priorTarget
    language, C_CurrencyInfo = priorLocale, priorCurrency
end
local retired = { id = 313, unavailable = true, availability = atlas.legacySources[313] }
equal(classify(retired).state, "historical", "archive has no current route")
equal(classify(retired).key, nil, "archive is outside the ten actual categories")
equal(classify(retired).historyKey, "pvp", "typed archive evidence is retained separately")
equal(classify(retired).historyLabel, "PvP", "verified former method is available for the summary")
local unverifiedArchive = classify({ id = 90002, unavailable = true })
equal(unverifiedArchive.label, "Способ не указан", "an archive without evidence has no inferred method")
equal(unverifiedArchive.historyLabel, nil, "unverified archive has no historical method caption")
local inarius = atlas.legacySourceDetails({ id = 2605, spell = 1241429 })
equal(classify({ id = 2605, unavailable = true, availability = inarius }).historyLabel, "Добыча",
    "Inarius Charger retains the confirmed former goblin drop method")
local historicText = atlas.ui.historicalSourceBody({ availability = inarius }, "Недоступно для получения")
assert(historicText:find("|cffebc270Алчный посланец|r: |cff9fddeb1–29 июля 2025 года.|r", 1, true),
    "history uses the localized event and bounded date colors")
assert(not historicText:find("Недоступно для получения", 1, true), "archive body does not repeat the status")
do
    local oldInfo, oldLanguage = GetAchievementInfo, language
    local detail = atlas.legacySourceDetails({ id = 2608, spell = 1243003 })
    GetAchievementInfo = function(id) if id == 42300 then return id, "Client achievement" end end
    for _, locale in ipairs({ "ruRU", "enUS" }) do
        language = locale
        local body = atlas.ui.historicalSourceBody({ availability = detail })
        assert(body:find("|Hachievement:42300|h[Client achievement]|h", 1, true),
            "historical conditions resolve achievement names from the client in " .. locale)
    end
    GetAchievementInfo, language = oldInfo, oldLanguage
end
local closedSource = atlas.mountByID(2781)
assert(closedSource.unknownSourceNote and classify(closedSource).state == "unknown" and not closedSource.unavailable,
    "empty Amani Hex Bear has an attributed note without a confirmed availability claim")
local box = { item = 54537, name = "Коробочка в виде сердца", englishName = "Heart-Shaped Box" }
equal(atlas.ui.withoutDisplayedItem("Источник: коробочка в виде сердца\nПраздник: Любовная лихорадка", box),
    "Праздник: Любовная лихорадка", "container name is merged into the action, retaining actual event details")
equal(atlas.ui.withoutDisplayedItem("Use a Heart-Shaped Box to see other rewards.", box),
    "Use a Heart-Shaped Box to see other rewards.", "container names in source instructions are preserved")
do
    local egg = atlas.lootItems[906]
    equal(atlas.ui.withoutDisplayedItem("Источник: отмеченное Скверной яйцо", egg), "", "egg shown in the item row")
    equal(atlas.ui.withoutDisplayedItem("Drop: {item:153190}", egg), "", "unloaded reward links match by ID")
    local link = "|Hitem:153190|h[Fel-Spotted Egg]|h"
    local other = "|Hitem:99999|h[Fel-Spotted Egg]|h"
    local extra = "Drop: " .. link .. " or " .. other .. "\nItem: " .. other
    equal(atlas.ui.withoutDisplayedItem("Drop: " .. link .. "\n" .. extra, egg), extra,
        "only a standalone link to the displayed item is redundant")
    local mechagon = "Остров Мехагон"
    local detail = "Источник: король Мехагон\nТребуется: ключ"
    equal(atlas.ui.deduplicateSourceFields("Источник: Мехагон\n" .. detail, mechagon, nil, nil, 1462), detail,
        "the rare's island alias does not remove another target or a requirement")
    equal(atlas.ui.deduplicateSourceFields("Drop: Mechagon", "Mechagon Island", nil, nil, 1462), "",
        "English rare card recognizes the short name of its active map")
    equal(atlas.ui.deduplicateSourceFields("Drop: Mechagon", "Tanaan Jungle", nil, nil, 534), "Drop: Mechagon",
        "another map does not inherit Mechagon Island's alias")
    equal(atlas.ui.deduplicateSourceFields("Drop: Mechagon (Mythic)", "Mechagon Island", nil, nil, 1462),
        "Drop: Mechagon (Mythic)", "a difficulty in the source is not a plain map name")
end
equal(atlas.ui.compactSourceBody("Награда журнала путешественника\nДоступно до: 30.11.2026",
    { subtype = "Награда журнала путешественника" }), "Доступно до: 30.11.2026",
    "standalone repeated source heading is removed while its dates stay")
equal(atlas.ui.compactSourceBody("|cffffd200Торговая лавка|r\nЦена: 500", { subtype = "Торговая лавка" }),
    "Цена: 500", "native color on a redundant shop caption does not hide its price")
for _, locale in ipairs({ "ruRU", "enUS" }) do
    language = locale
    local mixed = locale == "enUS" and "Trading Post / Shop" or "Торговая лавка / магазин"
    for id, spell in pairs({ [1266] = 302361, [1267] = 302362, [1577] = 366962, [1583] = 367875 }) do
        local mount = { id = id, spell = spell, kind = "Торговая лавка" }
        local route = classify(mount)
        equal(route.stock, "unknown", "cold Trading Post stays unknown for historical shop mounts")
        equal(atlas.ui.compactSourceBody("|cffffd200" .. mixed .. "|r", route), "",
            "the combined native label does not survive in the active Trading Post body")
        assert(atlas.ui.sourceHistory(mount):find(locale == "enUS" and "In-Game Shop" or "Магазин", 1, true),
            "verified former shop offer remains available in source history")
    end
    local shopRoute = classify({ kind = "Магазин" })
    equal(atlas.ui.compactSourceBody(mixed, shopRoute), mixed, "a different acquisition route keeps its own source text")
    equal(atlas.ui.compactSourceBody(mixed .. "\nPrice: 500", { subtype = "Торговая лавка", stock = "current" }),
        "Price: 500", "a current offer retains its price when the redundant heading is removed")
end
language = "ruRU"
local venthyr = { name = "Вентиры", texture = "Interface\\Icons\\UI_Sigil_Venthyr" }
local venthyrLine = "Ковенант: |T" .. venthyr.texture .. ":16:16:0:0|t Вентиры"
equal(atlas.ui.deduplicateSourceFields(venthyrLine .. "\nМесто: Ревендрет", "Ревендрет", venthyr), "",
    "location and the covenant already visible on the item disappear together")
equal(atlas.ui.deduplicateSourceFields(venthyrLine .. "\nЗона: Ревендрет", "Ревендрет"), venthyrLine,
    "a covenant remains when there is no visible item covenant")
equal(atlas.ui.deduplicateSourceFields("Location: Shattrath City, Outland\nRequires: Key", "Shattrath City, Outland"),
    "Requires: Key", "the comma-qualified exact location is removed without its neighboring condition")
local differentPlaces = "Место: Ревендрет · Арденвельд\nМесто: Замок Нафрия\nМесто: |Hworldmap:1525:4400:4100|h[Ревендрет]|h"
equal(atlas.ui.deduplicateSourceFields(differentPlaces, "Ревендрет", venthyr), differentPlaces,
    "location alternatives, subzones and map links preserve their own meaning")
equal(atlas.ui.deduplicateSourceFields("Ковенант: Вентиры · известность 45", "—", venthyr),
    "Ковенант: Вентиры · известность 45", "a covenant with an additional condition stays")
equal(atlas.ui.singleSourcePlace("Covenant: Venthyr\nLocation: Revendreth"), "Revendreth", "active covenant page location")
equal(atlas.ui.singleSourcePlace("Location: Revendreth\nArea: Ardenweald"), nil,
    "multiple locations do not overwrite the summary with an arbitrary one")
local address, sourceAddress, child = atlas.ui.sourceAddress("Зона: остров Дорн\nЗона: Дорногал", "Остров Дорн")
equal(address, "Остров Дорн · Дорногал", "verified active parent and city compose one address")
equal(child, 2339, "Dornogal's map is used for the full active address")
equal(atlas.ui.deduplicateSourceFields("Место: Остров Дорн · Дорногал", address, nil, sourceAddress), "",
    "the same full verified address is no longer a second body row")
do
    local savedMap = C_Map
    local names = { [2248] = "остров из клиента", [2339] = "город из клиента" }
    C_Map = { GetMapInfo = function(id) return names[id] and { mapID = id, name = names[id] } end }
    local raw, source, mapID, live = atlas.ui.sourceAddress("Зона: Остров Дорн · Дорногал", "Дорногал")
    equal(raw, "Остров Дорн · Дорногал", "the original address still matches the source text")
    equal(source, raw, "deduplication keeps the original address string")
    equal(mapID, 2339, "the composed label retains the map action identity")
    equal(live, "остров из клиента · город из клиента", "both native address parts keep their capitalization")
    local place = atlas.sourcePlaceLabel(2248, "остров Дорн", "Isle of Dorn", atlas.displayName)
    equal(atlas.summaryLocationName({}, place, true), "остров из клиента", "the summary preserves the native label")
    equal(atlas.sourcePlaceLabel(2248, "тропа у берега", nil, atlas.displayName), "Тропа у берега",
        "capitalization still applies to an authored landmark")
    language = "enUS"
    local ashes = assert(atlas.mountByID(183))
    equal(atlas.sourcePlaceLabel(ashes.map, ashes.place, ashes.englishPlace, atlas.displayName), "Tempest Keep · The Eye",
        "the full raid and wing name is translated before splitting the address")
    equal(atlas.sourcePlaceLabel(2248, "Isle of Dorn · South gate", nil, atlas.displayName), "остров из клиента · South gate",
        "the native map keeps the authored subzone")
    language = "ruRU"
    C_Map = savedMap
end
equal(atlas.ui.sourceAddress("Зона: Видение Штормграда\nЗона: Видение Оргриммара", "Видение Штормграда"), nil,
    "the independent Visions do not form one address")
equal(atlas.summaryLocationName({ kind = "Подземелье" }, "Сетеккские залы · героический"), "Сетеккские залы",
    "recognized difficulty suffix stays out of the summary")
equal(atlas.summaryLocationName({ kind = "Рейд" }, "Каражан · рейд"), "Каражан", "raid context stays out of the summary")
equal(atlas.summaryLocationName({ kind = "Подземелье" }, "Возвращение в Каражан"), "Возвращение в Каражан",
    "actual instance names remain intact")
equal(atlas.ui.sameSourceAddress("Крепость Бурь · Око", "Крепость Бурь · Око"), true,
    "the complete displayed instance address may be shown once")
equal(atlas.ui.sameSourceAddress("Tempest Keep · The Eye", "Tempest Keep"), false,
    "a named wing is not a duplicate of its parent location")
equal(atlas.ui.sameSourceAddress("Возвращение в Каражан", "Каражан"), false,
    "the separate Karazhan instance remains distinct")
equal(atlas.sourcePlaceValue("|cffffd200Торговец|r", "Торговец"), nil, "localized source type is not a place")
equal(atlas.sourcePlaceValue("Vendor", "Торговец"), nil, "English source type is not a place")
equal(atlas.sourcePlaceValue("Запретный край", "Торговец"), "Запретный край", "proper vendor place is preserved")
local oldBuild = GetBuildInfo
GetBuildInfo = function() return "12.1.5", "", "", 120105 end
local xurSource, xur = atlas.reviewedVendorSource({ id = 847, spell = 227956, journalSourceRaw = "Торговец: Ксур'иос" })
assert(xur and xur.npc == 107109 and xur.map == 627 and xur.x == .488 and xur.y == .135
    and xurSource:find("|Hcurrency:1275|", 1, true), "Xur'ios matches the verified Legion vendor and price")
local renoSource, reno = atlas.reviewedVendorSource({ id = 2296, spell = 466133,
    journalSourceRaw = 'Локальное задание: "Верните мне шляпу"\nЗона: остров Дорн\nЗона: Дорногал' })
assert(reno and reno.npc == 226250 and reno.item == 229974 and reno.formerQuest.id == 85243
    and renoSource:find("|Hcurrency:2815|", 1, true), "confirmed purchase replaces the outdated quest source")
local skimmerSource, skimmer = atlas.reviewedVendorSource({ id = 2512, spell = 1224048,
    journalSourceRaw = 'Задание: "Изъято!"\nЗона: остров Дорн' })
assert(skimmer and skimmer.item == 238051 and skimmer.npc == 226250 and skimmer.formerQuest.id == 91782
    and skimmerSource:find("10000 |Hcurrency:2815|", 1, true), "the former season-three quest is replaced by the confirmed Reno purchase")
equal(atlas.reviewedVendorSource({ id = 847, spell = 1, journalSourceRaw = "Vendor: Xur'ios" }), nil,
    "the same vendor name does not override a different teaching spell")
language = "enUS"
assert(atlas.reviewedVendorSource({ id = 847, spell = 227956, journalSourceRaw = "Vendor: Xur'ios" })
    :find("Broken Isles · Dalaran", 1, true), "the active English route keeps its full address")
language = "ruRU"
do
    local expected = {
        { 3032, 252956, 2393, "2250 |Hcurrency:3392|h", "10-й уровень", "rank 10" },
        { 3066, 266188, 2393, "2500 |Hcurrency:3316|h", "Анклав акироведов (Превознесение)", "Aqir Research Enclave (Exalted)" },
        { 3137, 274363, 2576, "5000000|T", "до окончания дополнения Midnight", "until the end of Midnight" },
    }
    for _, route in ipairs(expected) do
        local id, npc, map, price, russianCondition, englishCondition = unpack(route)
        local offer = atlas.reviewedVendorOffers[id]
        for index, locale in ipairs({ "ruRU", "enUS" }) do
            language = locale
            local mount = { id = id, spell = offer.spell, journalSourceRaw = offer.native[index] }
            local source, match = atlas.reviewedVendorSource(mount)
            assert(match and match.npc == npc and match.map == map and match.x > 0 and match.y > 0, "reviewed Retail vendor waypoint " .. id)
            assert(source:find(price, 1, true), "reviewed Retail vendor price " .. id)
            assert(source:find(index == 1 and russianCondition or englishCondition, 1, true), "localized purchase requirement " .. id)
            mount.journalSourceOverride, mount.reviewedVendorOffer = source, match
            local vendor = atlas.vendorSources(mount)[1]
            if id == 3137 then
                equal(vendor.saleNote, atlas.dataName(offer.saleNote), "localized sale tooltip")
                equal(vendor.cardConditions, atlas.L("SOURCE_COST") .. ": 5000000|TInterface\\MoneyFrame\\UI-GoldIcon.blp:0|t",
                    "the card keeps only the price, without a blank line")
                local rank = atlas.reviewedVendorOffers[3032]
                atlas.reviewedVendorOffers[id] = setmetatable({ condition = rank.condition, englishCondition = rank.englishCondition },
                    { __index = offer })
                mount.journalSourceOverride, mount.reviewedVendorOffer = atlas.reviewedVendorSource(mount)
                local combined = atlas.vendorSources(mount)[1]
                atlas.reviewedVendorOffers[id] = offer
                equal(combined.cardConditions, vendor.cardConditions .. "\n" .. (index == 1 and rank.condition or rank.englishCondition),
                    "ordinary requirements stay on the card during a limited sale")
            else
                assert(not vendor.saleNote and not vendor.cardConditions, "ordinary vendors have no sale badge")
            end
        end
    end
    local offer = atlas.reviewedVendorOffers[3066]
    local liveSource = { id = 3066, spell = offer.spell, journalSourceRaw = offer.native[2] }
    assert(atlas.reviewedVendorSource(liveSource), "the current Aqir reputation requirement is applied")
    GetBuildInfo = function() return "12.1.7", "", "", 120107 end
    equal(atlas.reviewedVendorSource(liveSource), nil, "the next patch must use its own price and standing requirement")
    language = "ruRU"
end
GetBuildInfo = oldBuild
local testPoints = { { map = 627, x = .1, y = .2 }, { map = 627, x = .3, y = .4 }, { map = 627, x = .1, y = .2 } }
equal(atlas.ui.waypointGroupSize(testPoints), 2, "the waypoint action counts distinct markers only")
local previousTomTom = TomTom
TomTom = nil
assert(loadfile("UI/PlannerSources.lua"))("PawAtlas", atlas)
do
    local originalLanguage = language
    local function checkLabel(mount, key)
        equal(atlas.ui.planSourceLabel(mount), atlas.L(key), "planner subtitle " .. mount.id .. " " .. language)
    end
    for _, locale in ipairs({ "ruRU", "enUS" }) do
        language = locale
        local vendor = locale == "ruRU" and "Торговец: Чель Щербинка|nРежим: Изобилие"
            or "Vendor: Chel the Chip|nFeature: Abundance"
        checkLabel({ id = 2693, spell = 1251433, kind = "Торговец", journalSourceRaw = vendor }, "UI_ABUNDANCE")
        checkLabel({ id = 2772, spell = 1261348, kind = "Торговец", journalSourceRaw = vendor }, "UI_ABUNDANCE")
        checkLabel(assert(atlas.mountByID(2779)), "UI_BROKEN_THRONE")
        checkLabel(assert(atlas.mountByID(2961)), "UI_BROKEN_THRONE")
        checkLabel({ id = 2964, spell = 1287357, kind = "Добыча" }, "UI_DAGGERSPINE_POINT")
        checkLabel(assert(atlas.mountByID(1645)), "UI_DREAMSURGE")
        checkLabel({ id = 1635, spell = 374196, kind = "Событие" }, "UI_GRAND_HUNT")
        checkLabel({ id = 2779, spell = 0, kind = "Добыча" }, "UI_LOOT")
        checkLabel({ id = 999991, kind = "Квест" }, "SOURCE_QUEST_LABEL")
        checkLabel({ id = 999992, kind = "Достижение" }, "UI_ACHIEVEMENT")
        checkLabel({ id = 999993, kind = "Добыча", achievementSteps = { {} } }, "UI_ACHIEVEMENT")
    end
    language = originalLanguage
end
equal(atlas.ui.planWaypointReason(true), "Для нескольких меток нужен TomTom",
    "the planner explains a missing TomTom even with usable points")
equal(atlas.ui.waypointAction({}, testPoints[1], testPoints, "RightButton"), nil,
    "without TomTom bulk click does not overwrite the game's single waypoint")
local markers = 0
TomTom = { AddWaypoint = function() markers = markers + 1; return markers end }
local previousAccount = MountAtlasAccountDB
MountAtlasAccountDB = { settings = { waypointProvider = "wow" } }
equal(atlas.ui.waypointAction({}, testPoints[1], testPoints, "RightButton"), nil,
    "the selected WoW provider disables bulk click even when TomTom is installed")
equal(atlas.ui.planWaypointReason(false), "Для нескольких меток выбери TomTom",
    "the tooltip recognizes an installed TomTom in WoW mode")
atlas.setWaypointProvider("tomtom")
do
    local reason = atlas.ui.planWaypointReason
    local used, detail = reason(false, { completedAttempts = 1, totalAttempts = 1 })
    equal(used, "Все доступные попытки использованы.", "a shared attempt can exhaust several sources")
    equal(detail, "Для текущего персонажа нет оставшихся точек фарма.", "the planner identifies the current character")
    local partial = { completedAttempts = 1, totalAttempts = 2 }
    equal(reason(false, partial), "Для текущего персонажа нет подходящих координат.", "remaining attempts without coordinates")
    equal(reason(false), "Для текущего персонажа нет подходящих координат.", "missing progress cannot prove exhaustion")
    equal(reason(true, partial), nil, "a usable point keeps the bulk action enabled")
end
atlas.ui.waypointAction({}, testPoints[1], testPoints, "RightButton")
equal(markers, 2, "TomTom right-click adds all distinct current waypoints")
MountAtlasAccountDB = previousAccount
TomTom = previousTomTom
local rares = dofile("tools/test_locale_fixture.lua")({ rare = {} })
assert(loadfile("Data/Rares.lua"))("PawAtlas", rares)
assert(loadfile("Data/JournalData.lua"))("PawAtlas", rares)
assert(loadfile("Data/ReferenceNames.lua"))("PawAtlas", rares)
local warfrontFactions = {
    [1173] = { [142739] = 1, horde = 1 },
    [1174] = { [142741] = 1, alliance = 1 },
    [1199] = { [149652] = 1, [149660] = 1, alliance = 1, horde = 1 },
    [1203] = { [147701] = 2, [148037] = 2, alliance = 2, horde = 2 },
}
local warfrontSide = {
    [142739] = "Horde", [142741] = "Alliance", [149652] = "Alliance",
    [149660] = "Horde", [147701] = "Alliance", [148037] = "Horde",
}
local locatedRares = {
    [1514] = { count = 7, npc = 179472, map = 1961, x = .444, y = .294 },
    [2038] = { count = 1, npc = 208029, map = 2024, x = .278, y = .46 },
}
for _, rare in ipairs(rares.rares) do
    if rare.id == 1366 then
        local point = atlas.mountLocations(rare, nil, true)[1]
        local note = assert(atlas.rareEncounterNotes[point.npc])
        assert(not note.hint and not note.englishHint, "Tahonta's tooltip must not repeat the card requirement")
        for _, body in ipairs({ note.text, note.englishText }) do
            assert(atlas.sourceGuideText(rare, body):find("|Hpawatlasnpcid:1366:162151|h", 1, true),
                "Neena must be an interactive NPC link in both locales")
        end
    end
    if warfrontFactions[rare.id] then
        local counts = {}
        for _, point in ipairs(atlas.mountLocations(rare, nil, true)) do
            local faction = atlas.sourcePointFaction(point)
            equal(faction, warfrontSide[point.npc], "warfront faction belongs to the exact NPC and point")
            counts[point.npc] = (counts[point.npc] or 0) + 1
            local side = faction:lower()
            counts[side] = (counts[side] or 0) + 1
        end
        for key, count in pairs(warfrontFactions[rare.id]) do
            equal(counts[key], count, "warfront faction/coordinate coverage " .. rare.id)
        end
        warfrontFactions[rare.id] = nil
    elseif rare.id == 1182 then
        local points = atlas.mountLocations(rare, nil, true)
        equal(#points, 4, "Krix retains the entrance and boss in each control phase")
        equal(points[1].kind, "caveEntrance", "Krix has an entrance on each side")
        equal(points[2].kind, "caveEntrance", "both entrances precede the two boss positions")
        equal(points[1].x, .3344, "Krix entrance X")
        equal(points[1].y, .3694, "Krix entrance Y")
        equal(points[2].x, .2731, "Krix southern entrance X")
        equal(points[2].y, .5611, "Krix southern entrance Y")
        equal(points[3].englishCondition, "Horde controls Stromgarde", "Krix Horde-controlled phase")
        equal(points[4].englishCondition, "Alliance controls Stromgarde", "Krix Alliance-controlled phase")
        equal(atlas.sourcePointCondition(points[1]), "Альянс контролирует Стромгард", "northern entrance control phase")
        language = "enUS"
        equal(atlas.sourcePointCondition(points[1]), "Alliance controls Stromgarde", "northern entrance localized control phase")
        equal(atlas.sourcePointCondition(points[2]), "Horde controls Stromgarde", "southern entrance localized control phase")
        equal(atlas.sourcePointCondition({ condition = "Альянс", englishCondition = "" }), "Alliance",
            "canonical condition uses the English faction label")
        equal(atlas.sourcePointCondition({ condition = "Phase A", englishCondition = "" }), "Phase A",
            "missing localized detail falls back to the stored condition")
        language = "ruRU"
        for _, point in ipairs(points) do
            equal(atlas.sourcePointFaction(point), nil, "control phase is distinct from loot eligibility")
        end
    elseif rare.id == 1200 then
        for _, point in ipairs(atlas.mountLocations(rare, nil, true)) do
            equal(atlas.sourcePointFaction(point), nil, "shared Darkshore NPC stays faction neutral")
        end
    elseif rare.id == 1298 or rare.id == 1319 then
        local points = atlas.mountLocations(rare, nil, true)
        equal(#points, 1, "reviewed rounded source waypoint merges for " .. rare.id)
        equal(points[1].x, rare.id == 1298 and .5198 or .3085, "the exact original coordinate wins")
        if rare.id == 1298 then
            equal(points[1].condition, "Вентиры", "Hopecrusher keeps its specific covenant requirement")
            local alternative = atlas.navigationPoints[rare.id]
            alternative[#alternative + 1] = { map = 1525, npc = 166679, x = .520, y = .518,
                boss = "Сокрушитель Надежд", condition = "Другая фаза" }
            equal(#atlas.mountLocations(rare, nil, true), 2, "equal-looking coordinates do not merge different conditions")
            alternative[#alternative] = nil
            language = "enUS"
            equal(atlas.displayMountName(rare), "Hopecrusher Gargon", "actual mount title")
            equal(atlas.displayName(points[1].boss, "target"), "Hopecrusher", "distinct encounter name")
            language = "ruRU"
        end
    elseif rare.id == 1229 then
        local points = atlas.mountLocations(rare, nil, true)
        equal(#points, 2, "one Arachnoid location for each timeline")
        assert(points[1].npc ~= points[2].npc and points[1].condition ~= points[2].condition,
            "separate timelines sharing coordinates are visibly distinguishable")
    elseif locatedRares[rare.id] then
        local expected = locatedRares[rare.id]
        local points = atlas.mountLocations(rare, nil, true)
        equal(#points, expected.count, "a sighting replaces the redundant zone page for " .. rare.id)
        local first = points[1]
        assert(first.npc == expected.npc and first.map == expected.map and first.x == expected.x and first.y == expected.y,
            "the first page has the original sighting for " .. rare.id)
        for _, point in ipairs(points) do assert(atlas.hasSourceCoordinates(point)) end
        locatedRares[rare.id] = nil
    elseif rare.id == 2751 or rare.id == 2827 then
        local points = atlas.mountLocations(rare, nil, true)
        local factionPoints = {}
        for _, point in ipairs(points) do
            local faction = atlas.npcSourceFactions[point.npc]
            if faction then
                assert(atlas.hasSourceCoordinates(point), "a fixed faction label does not leave a redundant zone page")
                equal(atlas.sourcePointFaction(point), faction, "the faction of the accurate point is preserved")
                factionPoints[faction] = true
            end
        end
        assert(factionPoints.Alliance and factionPoints.Horde, "both distinct faction targets retain their waypoints")
    elseif rare.id == 3051 or rare.id == 3061 then
        local points = atlas.mountLocations(rare, nil, true)
        equal(#points, 26, "separate sighting areas and the unknown location are kept for " .. rare.id)
        equal(points[1].npc, 263456, "the rare with no reviewed coordinates retains its own page")
        local targets = {}
        for _, point in ipairs(points) do targets[point.npc] = true end
        for _, npc in ipairs(rare.npcs) do assert(targets[npc], "missing rare " .. npc) end
        for i = 2, #points do assert(atlas.hasSourceCoordinates(points[i])) end
    end
    if rare.id == 611 or rare.id == 622 or rare.id == 643 then
        local points = atlas.mountLocations(rare, nil, true)
        equal(#points, 4, "Tanaan sources with reviewed equivalent waypoints " .. rare.id)
        local names = {}
        for _, point in ipairs(points) do names[point.npc] = true end
        for _, npc in ipairs({ 95044, 95053, 95054, 95056 }) do
            equal(names[npc], true, "each Tanaan target retains a waypoint")
        end
        if rare.id == 622 then
            local extra = atlas.navigationPoints[rare.id]
            extra[#extra + 1] = { map = 534, x = .487, y = .535, npc = 95056,
                boss = "Пушка Смерти", place = "Танаанские джунгли" }
            equal(#atlas.mountLocations(rare, nil, true), 5, "a separate point for the same NPC remains distinct")
            extra[#extra] = nil
        end
        local source = "Добыча: Воздаяние, Коготь Смерти, Кулак Страха, Пушка Смерти\nМесто: Танаанские джунгли\nТребуется: ключ"
        equal(atlas.ui.structuredLootBody(source, "Пушка Смерти", "Танаанские джунгли", points), "Требуется: ключ",
            "covered structured fields disappear while their condition remains")
        assert(atlas.ui.structuredLootBody(source, "Пушка Смерти", "Танаанские джунгли", { points[1] })
            :find("Коготь Смерти", 1, true), "raw targets absent from the active pager are preserved")
        language = "enUS"
        equal(atlas.ui.structuredLootBody("Drop: Vengeance, Deathtalon, Terrorfist, Doomroller\nLocation: Tanaan Jungle\nRequires: key",
            "Doomroller", "Tanaan Jungle", points), "Requires: key", "covered English Tanaan sources")
        language = "ruRU"
    end
end
assert(next(warfrontFactions) == nil, "exercise every reviewed warfront mount")
assert(next(locatedRares) == nil, "exercise both reported cards")
do
    for _, sample in ipairs({
        { "ruRU", "Сокровище: тайник претендента", "Тайник претендента", "Вольная Гавань", "Красавчик Харлан", "Требуется: ключ" },
        { "enUS", "Treasure: Challenger's Cache", "Challenger's Cache", "Freehold", "Harlan Sweete", "Requires: key" },
    }) do
        local locale, line, target, place, boss, condition = unpack(sample)
        language = locale
        local body = line .. "\nМесто: " .. place .. "\n" .. condition
        equal(atlas.ui.structuredLootBody(atlas.displaySourceText(body), target, place), atlas.displaySourceText(condition),
            "the displayed treasure and place are omitted from the body while the requirement remains")
        equal(atlas.ui.structuredLootBody(line, boss, place), line, "a different target's treasure remains visible")
        local qualified = line .. " (Mythic+)"
        equal(atlas.ui.structuredLootBody(qualified, target, place), qualified, "a qualifier on the treasure remains visible")
    end
    language = "ruRU"
end
do
    local points = { { boss = "Аш'ан Усиленный", place = "Зул'Аман", npc = 245692 } }
    local line = "Источник: Редкие существа Зул'Амана"
    local function rareBody(body, place, list)
        return atlas.ui.structuredLootBody(body, points[1].boss, place, list, true)
    end
    equal(rareBody(line .. "\nТребуется: ключ", "Зул'Аман", points), "Требуется: ключ", "covered rare group")
    equal(rareBody(line, "Харандар", points), line, "keep the source of another zone")
    equal(rareBody(line, "Зул'Аман", nil), line, "keep the source without a target list")
    equal(rareBody(line .. " после события", "Зул'Аман", points), line .. " после события", "keep rare group conditions")
    equal(rareBody("Source: Zul'Aman Rare Creatures\nRequires: key", "Zul'Aman", points), "Requires: key",
        "English rare group captions preserve additional requirements")
end
do
    local zone = { map = 1, npc = 10 }
    local precise = { map = 1, npc = 10, x = .3, y = .4, kind = "sighting" }
    local phase = { map = 1, npc = 10, condition = "Separate phase" }
    local quest = { map = 1, npc = 10, kind = "quest", quest = 123 }
    local differentMap = { map = 2, npc = 10 }
    local differentNPC = { map = 1, npc = 11 }
    local mount = { id = 99001, locations = { zone, precise } }
    local points = atlas.mountLocations(mount, nil, true)
    assert(#points == 1 and points[1] == precise, "a zone can be upgraded within the original feed")

    mount.locations = { precise }
    atlas.navigationPoints[mount.id] = { zone, phase, quest, differentMap, differentNPC }
    points = atlas.mountLocations(mount, nil, true)
    assert(#points == 5 and points[1] == precise and points[2] == phase and points[3] == quest
        and points[4] == differentMap and points[5] == differentNPC,
        "a navigation feed zone can be upgraded without merging separate phases, routes, maps or NPCs")

    mount.locations = { zone }
    local forbidden = { map = 1, npc = 10, x = .3, y = .4, navigation = false }
    local invalid = { map = 1, npc = 10, x = 2, y = .4 }
    atlas.navigationPoints[mount.id] = { forbidden, invalid }
    points = atlas.mountLocations(mount, nil, true)
    assert(#points == 2 and points[1] == zone and points[2] == invalid,
        "an invalid or prohibited waypoint cannot remove the zone page")
    atlas.navigationPoints[mount.id] = nil
end
equal(classify(retired, { tradingPost = { price = 450 } }).key, "purchase", "a verified new live offer is its own route")
equal(classify({ id = 42, kind = "Торговая лавка" }).state, "unknown", "unconfirmed Trading Post stock stays unknown")
equal(classify({ id = 2793, kind = "PvP", sourceReview = atlas.legacySources[2793] }).state, "unknown",
    "a finished season is not proof of current availability")
equal(classify({ id = 42, kind = "Журнал", covenantSourceOnly = true }).key, nil, "a covenant alone cannot prove acquisition")
equal(atlas.mountByID(1958).kind, "Торговая лавка", "reviewed missing Trading Post source")
do
    local mount = assert(atlas.mountByID(781), "Infinite Timereaver uses the exact journal mount")
    equal(mount.spell, 201098, "Timereaver spell")
    local reward = atlas.attemptStages[mount.id].reward
    equal(reward.item, 133543, "Timereaver reward item")
    equal(reward.difficulties[24], true, "the encounter rule requires Timewalking dungeons")
    local priorSource, priorLocale = entries[781].source, language
    for _, fixture in ipairs({
        { "ruRU", priorSource, "Может выпасть с любого босса подземелья в режиме путешествия во времени." },
        { "enUS", "|cFFFFD200World Event:|r Timewalking Dungeons", "Can drop from any Timewalking dungeon boss." },
    }) do
        language, entries[781].source, mount.indexed = fixture[1], fixture[2], false
        atlas.syncJournal()
        local choice = atlas.mountSourceChoices(mount)[1]
        equal(choice.classification.key, "event", "the journal keeps the Timewalking source as an event")
        local note = assert(atlas.zoneDropNote(mount, choice), "the event choice has the dungeon boss note")
        equal(language == "enUS" and note.englishText or note.text, fixture[3], "localized Timewalking drop rule")
    end
    language, entries[781].source, mount.indexed = priorLocale, priorSource, false
    atlas.syncJournal()
end
do
    local pool = {
        [69] = 17481, [185] = 41252, [213] = 46628, [264] = 59996, [395] = 88742, [397] = 88746,
        [410] = 96491, [411] = 96499, [781] = 201098, [875] = 229499, [995] = 254813,
        [1040] = 266058, [1053] = 273541, [1252] = 299158, [1406] = 336036, [1481] = 353263,
    }
    for id, spell in pairs(pool) do
        if not entries[id] then
            local source = id == 995 and "Drop: Harlan Sweete\nZone: Freehold (Mythic)\n\nTreasure: Challenger's Cache\nZone: Freehold"
                or "Drop: Dungeon boss"
            add(id, 1, source, spell)
        end
    end
    add(278, 1, "Drop: Mysterious Egg", 61294)
    add(838, 1, "Drop: Kosumoth the Hungering", 223018)
    add(1404, 1, "Treasure: Gift of the Silver Wind", 334433)
    add(413, 6, "Achievement: The Molten Front Offensive", 97359)
    add(3023, 6, "Achievement: Treasures of the Coiled Isle", 1297224)
    for _, id in ipairs({ 2296, 2512, 2806, 3066 }) do
        local offer = atlas.reviewedVendorOffers[id]
        add(id, 3, offer.native[2], offer.spell)
    end
    atlas.syncJournal()
    do
        local oldTimer, oldItem, oldQuest, oldSpell, oldAchievement = C_Timer, C_Item, C_QuestLog, C_Spell, GetAchievementInfo
        local oldTaskQuest, oldHaveQuestData = C_TaskQuest, HaveQuestData
        local jobs, names, updates = {}, {}, 0
        C_Timer = { After = function(delay, callback) jobs[#jobs + 1] = { delay, callback } end }
        local function drain(immediate)
            local count = 0
            while #jobs > 0 do
                local index = 1
                if immediate then
                    while jobs[index] and jobs[index][1] > 0 do index = index + 1 end
                    if not jobs[index] then return end
                end
                count = count + 1
                assert(count < 500, "catalog search timers must settle")
                table.remove(jobs, index)[2]()
            end
        end
        C_Item = { GetItemNameByID = function(id) return names[id] end }
        local oldAccount = MountAtlasAccountDB
        local locale = GetLocale and GetLocale() or atlas.getLocale()
        local remembered = "Remembered task quest title"
        MountAtlasAccountDB = { questTitles = { [locale] = { [43798] = remembered } } }
        local worldQuestTitle
        C_QuestLog = {
            GetTitleForQuestID = function(id) return names[id] end,
            RequestLoadQuestByID = function() error("catalog search must not request quest data") end,
        }
        HaveQuestData = function(id) return id ~= 43798 end
        C_TaskQuest = { GetQuestInfoByQuestID = function(id) if id == 43798 then return worldQuestTitle end end }
        C_Spell = { GetSpellName = function(id) return names[id] end }
        GetAchievementInfo = function(id) if id == 14339 then return id, "Shard Labor" end end
        local function changed() updates = updates + 1 end
        local function matches(id, text)
            return atlas.matchesMountSearch(assert(atlas.mountByID(id)), atlas.searchQuery(text))
        end
        local function loaded(event, id, name)
            names[id] = name
            assert(searchEvents[event])
            searchEvents:OnEvent(event, id, true)
        end
        local mallet = "Crystal Mallet of Heralds"
        atlas.setCatalogSearchActive(atlas.searchQuery(mallet), changed)
        local treeUpdates = 0
        atlas.setTreeSearchActive(atlas.searchQuery("quest:64202"), function() treeUpdates = treeUpdates + 1 end)
        drain()
        assert(matches(838, remembered), "a saved title is searchable while the client is cold")
        worldQuestTitle = "Client task quest title"
        assert(atlas.nativeQuestTitle(43798, true) == worldQuestTitle)
        drain()
        assert(matches(838, worldQuestTitle), "a late client task title is searchable without a quest log event")
        MountAtlasAccountDB = oldAccount
        C_QuestLog.RequestLoadQuestByID = nil
        equal(treeUpdates, 1, "an early tree query picks up references as the shared index builds")
        atlas.setTreeSearchActive(atlas.searchQuery(mallet), function() treeUpdates = treeUpdates + 1 end)
        equal(updates, 0, "an uncached name does not yet match")
        for id, queries in pairs({
            [875] = { "875", "#875", "mount:875", "229499", "|Hmount:229499:1|h[Midnight]|h" },
            [1503] = { "Рука Нилганихмата", "179572", "npc:179572", "Рука помощи", "64202", "|Hquest:64202:80|h[Quest]|h" },
            [1404] = { "Эпистасия", "Epistasia", "|Hpawatlasnpcid:1404:162523|h[NPC]|h", "180858", "item:180858",
                "Vesper of the Silver Wind", "355435", "|Hpawatlasobject:355435|h[Bell]|h", "Shard Labor",
                "14339", "|Hachievement:14339:Player-1-123:1:12:1:26:0:0:0:0|h[Achievement]|h" },
            [413] = { "29272", "quest:29272", "|Hpawatlasnpc:413:1|h[NPC]|h" },
            [3023] = { "1275730", "|Hspell:1275730|h[Spell]|h" },
            [3066] = { "Мракозарный мергель", "Voidlight Marl", "3316", "|Hcurrency:3316|h[Currency]|h" },
        }) do
            for _, text in ipairs(queries) do assert(matches(id, text), "catalog search for " .. id .. ": " .. text) end
        end
        -- Former rewards belong to the individual mount, even when the vendor is shared.
        local history = {
            [2296] = { "[Верните мне шляпу]", "85243", "|Hquest:85243:80|h[Quest]|h" },
            [2512] = { "Изъято!", "91782", "|Hquest:91782:80|h[Quest]|h" },
            [2806] = { "Укротитель бурных потоков времени V", "61463", "|Hachievement:61463:Player-1-123|h[Achievement]|h" },
        }
        for owner, queries in pairs(history) do
            for id in pairs(history) do
                for _, text in ipairs(queries) do equal(matches(id, text), id == owner, "history for " .. id .. ": " .. text) end
            end
        end
        for _, text in ipairs({ "3905", "35383", "61225", "npc:1", "item:14339", "|Hitem:1:180858|h[Silverwind Larion]|h" }) do
            assert(not matches(1404, text), "coordinates, flags, point indices and link metadata must not match: " .. text)
        end
        local points = {
            { npc = 245692, boss = "Аш'ан Усиленный", englishBoss = "Ash'an the Empowered" },
            { npc = 242025, boss = "Крушитель черепов Харак", englishBoss = "Skullcrusher Harak" },
        }
        for _, text in ipairs({ "npc:242025", "#242025", "242025", "Крушитель черепов Харак",
            "Skullcrusher Harak", "|Hpawatlasnpcid:2760:242025|h[Harak]|h" }) do
            equal(atlas.catalogPointIndex(points, atlas.searchQuery(text)), 2, "search waypoint " .. text)
        end
        equal(atlas.catalogPointIndex(points, atlas.searchQuery("item:242025")), nil, "typed IDs stay distinct")
        local merchants = {
            { npc = 241928, boss = "Chel the Chip" }, { npc = 248658, boss = "Chel the Chip" },
        }
        equal(atlas.catalogPointIndex(merchants, atlas.searchQuery("Chel the Chip")), nil, "leave a shared name to rotation")
        equal(atlas.catalogPointIndex(merchants, atlas.searchQuery("npc:248658")), 2, "choose a specific vendor")
        local swarmite = { id = 2177, spell = 447185, kind = "Торговец",
            journalSourceRaw = "Vendor: Lady Vinazian\nZone: Azj-Kahet\n\nVendor: Y'tekhi\nZone: Azj-Kahet" }
        local sellers = atlas.mountSourceChoices(swarmite)
        equal(#sellers, 2, "two Aquamarine Swarmite sellers")
        for _, text in ipairs({ "npc:220867", "И'теки", "Y'tekhi" }) do
            local choice = assert(atlas.catalogSourceChoice(sellers, atlas.searchQuery(text)), text)
            equal(choice.vendor.npc, 220867, "second vendor page " .. text)
        end
        local lady = assert(atlas.catalogSourceChoice(sellers, atlas.searchQuery("npc:223750")))
        equal(lady.vendor.npc, 223750, "back to first vendor")
        equal(atlas.catalogSourceChoice(sellers, atlas.searchQuery("Azj-Kahet")), nil, "shared zone leaves default source")
        local exact = atlas.searchQuery("Midnight")
        exact.mountIDs = { [1404] = true }
        assert(atlas.matchesMountSearch(atlas.mountByID(1404), exact) and not atlas.matchesMountSearch(atlas.mountByID(875), exact),
            "an explicit reward list takes precedence over all catalog terms")
        loaded("ITEM_DATA_LOAD_RESULT", 180858, mallet)
        drain(true)
        assert(matches(1404, mallet), "loaded item name reaches its guide")
        local fallback = assert(atlas.referenceNames.quest[29272])
        assert(matches(413, fallback[1]) and matches(413, fallback[2]), "both reference names are searchable before loading")
        local quest = "Updated quest title from client"
        assert(not matches(413, quest), "the new client title is not in the reference index")
        atlas.setCatalogSearchActive(atlas.searchQuery(quest), changed)
        loaded("QUEST_DATA_LOAD_RESULT", 29272, quest)
        drain()
        assert(matches(413, quest), "loaded quest name reaches its guide")
        equal(updates, 1, "changing queries while a callback is pending refreshes only the current results")
        equal(treeUpdates, 2, "changing catalog search does not cancel the pending tree refresh")
        atlas.setTreeSearchActive(nil)
        atlas.setCatalogSearchActive(nil)
        local spell = "Blue Water, Blue Sky"
        loaded("SPELL_DATA_LOAD_RESULT", 1275730, spell)
        equal(#jobs, 0, "hidden catalog does not schedule indexing")
        atlas.setCatalogSearchActive(atlas.searchQuery(spell), changed)
        drain()
        assert(matches(3023, spell), "the reopened catalog picks up a spell learned while hidden")
        equal(updates, 2, "one update after reopening")
        atlas.setCatalogSearchActive(nil)
        C_Timer, C_Item, C_QuestLog, C_Spell, GetAchievementInfo = oldTimer, oldItem, oldQuest, oldSpell, oldAchievement
        C_TaskQuest, HaveQuestData = oldTaskQuest, oldHaveQuestData
    end
    local russian = atlas.searchQuery("Поводья квантового скакуна")
    local english = atlas.searchQuery("Reins of the Quantum Courser")
    local itemID = atlas.searchQuery("208216")
    local itemLink = atlas.searchQuery("|cffa335ee|Hitem:208216::::::::80:64::1|h[Reins of the Quantum Courser]|h|r")
    for _, mount in ipairs(atlas.mounts) do
        local expected = pool[mount.id] ~= nil
        equal(atlas.matchesMountSearch(mount, russian), expected, "Russian courser search for " .. mount.id)
        equal(atlas.matchesMountSearch(mount, english), expected, "English courser search for " .. mount.id)
        equal(atlas.matchesMountSearch(mount, itemID), expected, "shared item ID for " .. mount.id)
        equal(atlas.matchesMountSearch(mount, itemLink), expected, "pasted item link for " .. mount.id)
    end
    for id in pairs(pool) do
        local mount = assert(atlas.resolveJournalMount(id))
        local choices, found = atlas.mountSourceChoices(mount)
        assert(not choices[1].quantumCourser, "selecting a mount opens its original source")
        for _, choice in ipairs(choices) do
            if choice.quantumCourser then
                assert(not found, "a mount has only one Quantum Courser source")
                found = choice
            end
        end
        assert(found, "missing Quantum Courser source for " .. id)
        equal(found.quantumCourser.item, 208216, "the alternative drops the shared reins")
        equal(found.classification.key, "loot", "the shared item is a loot source")
        equal(atlas.sourceCreatureID(mount, found.view), 199000, "the card targets Chrono-Lord Deios")
        equal(found.view.trackingCompatible, false, "the alternative does not reuse the original boss count or odds")
        assert(not atlas.sourceGuaranteedReward(mount, found), "the reins never guarantee a specific mount on its card")
        if id == 995 then
            equal(choices[1].view.boss, "Harlan Sweete", "Freehold's boss remains the default")
            for _, choice in ipairs(choices) do
                assert(not choice.keystoneChest and not (choice.view and choice.view.boss == "Challenger's Cache"),
                    "Freehold hides its keystone chest before the pool is known")
            end
            equal(found.view.sourceMap, 2194, "the Quantum Courser route uses Deios's floor")
            local oldPortrait, oldItem, held = SetPortraitTextureFromCreatureDisplayID, C_Item, 0
            SetPortraitTextureFromCreatureDisplayID = function() end
            equal(select(2, atlas.sourcePortrait(mount, found.view)), 106056, "the additional source shows Deios's portrait")
            C_Item = { GetItemCount = function(item, bank)
                assert(item == 208216 and bank == false, "look for the reins in carried bags")
                return held
            end }
            assert(not atlas.heldAttemptItem(mount, found), "the bag badge is hidden without the reins")
            held = 1
            equal(select(3, atlas.heldAttemptItem(mount, found)), 208216, "the bag badge targets the shared reins")
            assert(not atlas.heldAttemptItem(mount, choices[1]), "the Freehold boss does not gain a badge for Deios's reins")
            SetPortraitTextureFromCreatureDisplayID, C_Item = oldPortrait, oldItem
        elseif id == 781 then
            equal(choices[1].classification.key, "event", "the primary route is still Timewalking")
        end
    end
    for _, choice in ipairs(atlas.mountSourceChoices(assert(atlas.mountByID(278)))) do
        assert(not choice.quantumCourser, "the unconfirmed Green Proto-Drake has no courser source")
    end
end
do
    -- The fixture mixes native chest rows and drops whose journal only lists the boss.
    local dungeons = {
        { 395, 438, 657 }, { 995, 245, 1754 }, { 1040, 249, 1762 }, { 1053, 251, 1841 },
        { 1252, 369, 2097 }, { 1406, 376, 2286 }, { 1481, 392, 2441 }, { 2204, 504, 2651 },
        { 2805, 557, 2805 }, { 2817, 558, 2811 }, { 3058, 588, 2993 },
    }
    local maps = { [370] = 2097, [391] = 2441, [463] = 2579, [464] = 2579 }
    local all, active = {}, {}
    for _, row in ipairs(dungeons) do
        local id, challenge, instance = unpack(row)
        maps[challenge], all[#all + 1] = instance, challenge
        if not entries[id] then add(id, 1, "Drop: Dungeon boss", atlas.dropSourceInfo[id].spell) end
    end
    atlas.syncJournal()
    local oldAPI, oldTimer = C_ChallengeMode, C_Timer
    C_ChallengeMode = {
        GetMapTable = function() return active end,
        GetMapUIInfo = function(id) return "Dungeon", id, 1800, nil, nil, maps[id] end,
    }
    C_Timer = { After = function(_, callback) callback() end }
    local function rotate(ids)
        active = ids
        journalEvent("CHALLENGE_MODE_MAPS_UPDATE")
    end
    local function check(id, enabled)
        local mount = assert(atlas.resolveJournalMount(id))
        local found = 0
        for _, choice in ipairs(atlas.mountSourceChoices(mount)) do
            if choice.keystoneChest and not choice.quantumCourser then
                found = found + 1
                assert(choice.view.difficulties[8] and choice.view.trackingCompatible, "keystone loot uses mount attempts: " .. id)
                assert(choice.view.npc == nil and choice.view.lootContainer == nil, "the keystone chest never inherits the boss or normal chest: " .. id)
                equal(choice.routeCaption, (language == "enUS" and "Cache · " or "Тайник · ") .. choice.view.place, "named cache tab")
                if id == 1252 then equal(choice.view.place, language == "enUS" and "Mechagon Junkyard" or "Мехагонская свалка", "Junkyard wing") end
                if id == 1481 then equal(choice.view.place, language == "enUS" and "So'leah's Gambit" or "Гамбит Со'леи", "Gambit wing") end
            elseif choice.view and not choice.keystoneChest then
                local name = choice.view.boss
                assert(name ~= "Тайник претендента" and name ~= "Challenger's Cache", "unfiltered native chest: " .. id)
            end
        end
        equal(found, enabled and 1 or 0, "keystone chest count for mount " .. id)
        if id == 2805 or id == 2817 then
            equal(mount.unavailable, not enabled, "temporary season availability follows the native pool")
        end
    end
    local function checkReins(activeWing)
        local reins = atlas.quantumCourser
        for id in pairs(reins.mounts) do
            local choices = atlas.mountSourceChoices(assert(atlas.resolveJournalMount(id)))
            local bossCount, chestCount = 0, 0
            for _, choice in ipairs(choices) do
                if choice.quantumCourser then
                    equal(choice.quantumCourser.key, reins.key, "both routes use the same item counter")
                    assert(choice.view.separateReward and not choice.view.trackingCompatible, "the counter and reward belong to the reins")
                    if choice.keystoneChest then
                        chestCount = chestCount + 1
                        equal(choice.tabOverride, "quantumChest", "separate from the direct cache and Deios")
                        equal(choice.routeCaption, language == "enUS" and "Cache · Murozond's Rise" or "Тайник · Подъём Дорнозму", "named Rise tab")
                        equal(choice.view.boss, language == "enUS" and "Challenger's Cache" or "Тайник претендента", "full chest name inside the card")
                        assert(choice.view.difficulties[8] and not choice.view.npc, "chest shows a keystone and no boss")
                    else
                        bossCount = bossCount + 1
                        assert(choice.view.difficulties[23] and choice.view.npc == reins.npc, "Deios remains a Mythic boss")
                    end
                end
            end
            equal(bossCount, 1, "Deios tab on " .. id)
            equal(chestCount, activeWing and 1 or 0, "Rise chest on " .. id)
        end
    end
    rotate({ 249, 588, 370, 391, 463 })
    for _, row in ipairs(dungeons) do check(row[1], row[2] == 249 or row[2] == 588) end
    checkReins(false)
    rotate({ 464 })
    for _, row in ipairs(dungeons) do check(row[1], false) end
    checkReins(true)
    all[#all + 1] = 464
    rotate(all)
    for _, row in ipairs(dungeons) do check(row[1], true) end
    checkReins(true)
    local priorLocale = language
    language = "enUS"
    check(1252, true)
    check(1481, true)
    checkReins(true)
    language = priorLocale
    rotate({})
    for _, row in ipairs(dungeons) do check(row[1], false) end
    checkReins(false)
    C_ChallengeMode, C_Timer = oldAPI, oldTimer
end
assert(atlas.mountByID(1958).journalSourceOverride:find("212229", 1, true), "Trading Post reward item")
equal(atlas.mountByID(222), nil, "replaced Swift Zhevra prototype")
assert(atlas.mountByID(224), "released Swift Zhevra is kept")
assert(atlas.mountByID(92007), "same name is not deduplicated")
for category, kind in ipairs(expected) do
    local mount = assert(atlas.mountByID(90000 + category))
    equal(mount.kind, kind, "numeric source " .. category)
end
for _, category in ipairs({ -1, 0, 13 }) do
    equal(atlas.mountByID(91000 + category).kind, "Журнал", "unknown source " .. category)
end
for _, entry in ipairs(zoneDrops) do
    local mount = assert(atlas.mountByID(entry[1]))
    equal(mount.spell, entry[2], "zone drop spell " .. entry[1])
    equal(atlas.attemptStages[entry[1]].reward.item, entry[3], "zone drop item " .. entry[1])
    equal(mount.kind, "Добыча", "zone drop kind " .. entry[1])
    assert(not mount.hasQuest, "zone drop included by quest filter: " .. entry[1])
    assert(mount.key:find(atlas.searchKey("Добыча"), 1, true), "drop missing from search: " .. entry[1])
    assert(not mount.key:find(atlas.searchKey("Квест"), 1, true), "quest leaked into search: " .. entry[1])
end
for _, id in ipairs({ 92001, 92003 }) do
    equal(atlas.mountByID(id).kind, "Квест", "explicit quest overrides category " .. id)
    equal(atlas.mountByID(id).hasQuest, true, "explicit quest filter " .. id)
end
for _, id in ipairs({ 92002, 92004 }) do
    equal(atlas.mountByID(id).kind, "Добыча", "explicit drop overrides category " .. id)
    assert(not atlas.mountByID(id).hasQuest, "explicit drop included by quest filter: " .. id)
end
equal(atlas.mountByID(92005).kind, "Журнал", "Legacy remains journal-only")
assert(atlas.mountByID(92008).hasAchievement and #atlas.mountByID(92008).achievementSteps == 1,
    "a separate native achievement route joins the achievement filter")
assert(not atlas.mountByID(92009).hasAchievement, "text mentioning an achievement is not an acquisition route")
assert(atlas.mountByID(92010).hasAchievement, "Feats of Strength belongs to the achievement filter")
equal(atlas.mountByID(92011).kind, "Исследование", "exploration journal heading preserves the acquisition type")
equal(atlas.mountByID(92006).indexed, false, "unavailable source is retried")
entries[92006].source = "Drop: Loaded later\nZone: Open world"
do
    local listCalls, infoCalls, extraCalls = journalCalls.list, journalCalls.info, journalCalls.extra
    equal(atlas.ensureJournal(), true, "opening publishes the late source")
    equal(journalCalls.list, listCalls, "opening with a late source keeps membership cached")
    equal(journalCalls.info, infoCalls + 1, "only the unresolved source is sampled")
    equal(journalCalls.extra, extraCalls + 1, "late source extra info is fetched once")
end
equal(atlas.mountByID(92006).kind, "Добыча", "loaded source replaces numeric fallback")
equal(atlas.mountByID(92006).indexed, true, "loaded source finishes indexing")

local hawk = atlas.mountByID(1600)
equal(hawk.journalSourceOverride, "Задание: {quest:63490} — для паладинов\nЗона: Призрачные земли\n\n"
    .. "Задание: {quest:65653} — для остальных классов\nЗона: Призрачные земли", "RU class alternatives")
do
    local oldFaction, oldClass, oldRace, oldLog = UnitFactionGroup, UnitClass, UnitRace, C_QuestLog
    local class, race, side, flags = 2, 10, "Horde", { [65653] = true, [63490] = false }
    UnitClass = function() return "Class", "TOKEN", class end
    UnitRace = function() return "Race", "TOKEN", race end
    UnitFactionGroup = function() return side end
    C_QuestLog = { IsQuestFlaggedCompleted = function(id) return flags[id] or false end }
    local choice = { view = hawk, category = "quest" }
    local reward = assert(atlas.directQuestReward(hawk, choice))
    local steps = assert(atlas.questRewardProgressSteps(reward))
    equal(#reward.quests, 1, "the active class sees its own reward quest")
    equal(reward.quests[1].id, 63490, "the paladin route ends with Blood Knight")
    equal(atlas.questRewardChainProgress(reward, steps), 0, "the other class's ending cannot advance the paladin route")
    class = 8
    reward = assert(atlas.directQuestReward(hawk, choice))
    equal(reward.quests[1].id, 65653, "the mage route ends with Victory for the Sin'dorei")
    equal(atlas.questRewardChainProgress(reward, steps), 1, "the matching ending advances its own step")
    class = nil
    reward = assert(atlas.directQuestReward(hawk, choice))
    equal(#reward.quests, 2, "an unknown class keeps both documented routes")
    equal(atlas.questRewardChainProgress(reward, steps), nil, "unknown data cannot pick an ending")
    class, race = 8, 2
    equal(atlas.questRewardChainProgress(reward, steps), nil, "other Horde races cannot complete the Blood Elf chain")
    equal(atlas.questRewardWaypoints(hawk, choice), nil, "no waypoint is assigned to the wrong race")
    race, side = 10, nil
    equal(atlas.questRewardChainProgress(reward, steps), nil, "unknown faction is not eligible")
    UnitFactionGroup, UnitClass, UnitRace, C_QuestLog = oldFaction, oldClass, oldRace, oldLog
end
language = "enUS"
for _, id in ipairs(eggAndCacheMounts) do
    entries[id].source = atlas.journalSourceDetails[id].replacesSource[2]:gsub("\n", "|n")
    atlas.mountByID(id).indexed = false
end
for _, id in ipairs({ 616, 626, 642, 649 }) do
    entries[id].source = "|cFFFFD200Drop:|r Invader's Forgotten Treasure"
    atlas.mountByID(id).indexed = false
end
for _, row in ipairs(classicShopRewards) do
    entries[row[1]].source = "|cFFFFD200Promotion:|r " .. row[3]
    atlas.mountByID(row[1]).indexed = false
end
for id in pairs(drakeQuests) do
    entries[id].source = atlas.questMountRewards[id].journalDetail.replacesSource[2]
    atlas.mountByID(id).indexed = false
end
local quickhoof = atlas.mountByID(1324)
quickhoof.indexed = false
riverbeast.indexed = false
entries[631].source = "|cFFFFD200Garrison Mission:|r It's a Boat, It's a Plane, It's... Just a Riverbeast.|n"
felcycle.indexed = false
entries[1943].source = "|cFFFFD200World Event:|r WoW's 20th Anniversary?|n"
blackMalice.indexed = false
entries[3133].source = "|cFFFFD200Promotion|r"
entries[1774].source = "|cFFFFD200Discovery:|r Valiance|n|cFFFFD200Location:|r Naxxramas"
atlas.mountByID(1774).indexed = false
closedSource.indexed = false
entries[2781].source = "Quest: A confirmed new route"
entries[1600].source = "Quest: Blood Knight\nZone: Ghostlands\n\nQuest: Victory for the Sin'dorei\nZone: Ghostlands"
hawk.indexed = false
atlas.syncJournal()
for _, id in ipairs({ 616, 626, 642, 649 }) do
    local body = atlas.decorateSource(atlas.mountByID(id))
    assert(body:find("Gold", 1, true) and body:find("Platinum", 1, true) and not body:find("|Hquest:", 1, true)
        and body:find("|Hitem:116980", 1, true) and body:find("|Hitem:122163", 1, true),
        "the English invasion card links both weekly rewards")
end
do
    local body = atlas.decorateSource(atlas.mountByID(1774))
    assert(body:find("|Hitem:208068", 1, true) and body:find("30 × [^\n]-|Hitem:206576")
        and body:find("10-player", 1, true) and body:find("Obedience Crystal", 1, true),
        "the Retail discovery text is explained in English")
end
checkEggAndCachePlaces("Isle of Giants", "Nazjatar")
checkClassicShopRewards(true)
for id, questID in pairs(drakeQuests) do
    local mount = assert(atlas.mountByID(id))
    equal(mount.kind, "Квест", "the English mount source uses the verified quest too")
    assert(atlas.decorateSource(mount):find("|Hquest:" .. questID .. ":", 1, true))
end
checkRiverbeastMission("Successfully complete the mission at the Shipyard")
assert(felcycle.journalSourceOverride:find("Ratts' Revenge", 1, true), "EN Felcycle route")
assert(blackMalice.journalSourceOverride:find("November 17, 2026", 1, true), "EN ended preorder terms")
equal(closedSource.unknownSourceNote, nil, "a real native route replaces the earlier collector note")
assert(quickhoof.journalSourceOverride:find("{item:161128}", 1, true), "EN exploration condition")
for _, alias in ipairs({ "Seaside Leafy Greens Mix", "Салат из приморской зелени" }) do
    assert(quickhoof.key:find(atlas.searchKey(alias), 1, true), "cold item search: " .. alias)
end
equal(hawk.journalSourceOverride, "Quest: {quest:63490} — for paladins\nZone: Ghostlands\n\n"
    .. "Quest: {quest:65653} — for other classes\nZone: Ghostlands", "EN class alternatives")
entries[1600].spell = 1
entries[2719].source = "World Event: A new event"
atlas.mountByID(2719).indexed = false
hawk.indexed = false
entries[631].source = "Garrison Mission: A different mission"
riverbeast.indexed = false
atlas.syncJournal()
equal(hawk.journalSourceOverride, nil, "different source spell keeps native text")
equal(atlas.classifyMountSource(atlas.mountByID(2719)).key, "event", "a new native event supersedes the shop source")
equal(atlas.mountByID(2719).journalSourceOverride, nil, "the old pack description is cleared")
equal(atlas.sourceGuaranteedReward(riverbeast, {}), nil, "a changed mission does not inherit the guarantee")
entries[1600].spell, entries[1600].source = 370620, "Quest: New native route\nZone: Ghostlands"
hawk.indexed = false
atlas.syncJournal()
equal(hawk.journalSourceOverride, nil, "changed native source keeps its text")
entries[1324].source = "Zone: New native location"
quickhoof.indexed = false
atlas.syncJournal()
equal(quickhoof.sourceRequirements, nil, "a changed native source must not inherit old conditions")

local variantMounts = { [1376] = 181316, [1392] = 180726, [1408] = 181300, [1413] = 181317 }
local questVendors = { [55] = { [10618] = 83 }, [186] = { [23489] = 104 }, [187] = { [23489] = 104 },
    [188] = { [23489] = 104 }, [189] = { [23489] = 104 }, [190] = { [23489] = 104 }, [191] = { [23489] = 104 },
    [448] = { [58414] = 371 }, [464] = { [58414] = 371 }, [465] = { [58414] = 371 },
    [1615] = { [187408] = 2022, [189226] = 2022 }, [1616] = { [187408] = 2022, [189226] = 2022 },
    [1653] = { [186462] = 2024, [193006] = 2024 }, [1655] = { [186462] = 2024, [193006] = 2024 },
    [1657] = { [186462] = 2024, [193006] = 2024 }, [1659] = { [186462] = 2024, [193006] = 2024 },
    [1683] = { [200559] = 2151, [196637] = 2112 }, [1684] = { [200559] = 2151, [196637] = 2112 },
    [1685] = { [200559] = 2151, [196637] = 2112 }, [1686] = { [200559] = 2151, [196637] = 2112 },
}
for _, locale in ipairs({ "ruRU", "enUS" }) do
    language = locale
    local en = locale == "enUS"
    for _, id in ipairs({ 1355, 1358 }) do
        atlas.mountByID(id).indexed = false
        entries[id].source = conservatoryJournal[locale]
    end
    for _, id in ipairs({ 1387, 1389 }) do
        atlas.mountByID(id).indexed = false
        entries[id].source = venthyrJournal[locale]
    end
    local phalynx = assert(atlas.mountByID(1394))
    phalynx.indexed = false
    entries[1394].source = kyrianJournal[locale]
    for _, id in ipairs({ 1401, 1402, 1429 }) do
        atlas.mountByID(id).indexed = false
        entries[id].source = id ~= 1429 and kyrianJournal[locale] or atlas.reviewedVendorOffers[id].native[en and 2 or 1]
    end
    for _, id in ipairs({ 1305, 1309, 1422, 1423 }) do
        atlas.mountByID(id).indexed = false
        entries[id].source = en and "Adventures: Shadowlands" or "Приключения: Темные Земли"
    end
    atlas.syncJournal()
    do
        local previous, quantity = C_CurrencyInfo, nil
        C_CurrencyInfo = { GetCurrencyInfo = function(id)
            assert(id == 1889)
            if quantity then return { quantity = quantity } end
        end }
        local label = en and "Adventure Campaign Progress: " or "Прогресс кампании приключений: "
        for _, id in ipairs({ 1305, 1309, 1422, 1423 }) do
            local mount = atlas.mountByID(id)
            local view = atlas.mountSourceChoices(mount)[1].view or mount
            for _, value in ipairs({ false, 0, 2, 15, 16, 20, 1 }) do
                quantity = value
                local body, done, total = atlas.decorateSource(view)
                assert(not body:find(label, 1, true), "campaign progress belongs in the bar")
                equal(done, value and math.min(value, 16) or nil, "adventure campaign bar value")
                equal(total, 16, "adventure campaign bar threshold")
            end
            local _, _, unrelatedTotal = atlas.decorateSource({ id = id, spell = mount.spell, journalSourceRaw = "Vendor: Other" })
            equal(unrelatedTotal, nil, "other sources do not inherit campaign progress")
        end
        C_CurrencyInfo = previous
    end
    for _, id in ipairs({ 1367, 1371, 1409, 1401, 1402, 1429 }) do
        local mount = assert(atlas.mountByID(id))
        local choice = assert(atlas.mountSourceChoices(mount)[1])
        local _, _, target = atlas.sanctumProgress(mount, choice)
        if id == 1429 then
            equal(target, 1, "the Ring needs the travel network")
            equal(choice.vendor.npc, 174766, "Cortinarius sells the flutterwing")
            assert(choice.vendor.conditions:find(en and "Marasmius" or "Чесночник", 1, true))
        elseif id == 1401 or id == 1402 then
            equal(target, 4, "late Wisdom encounters need Path rank 4")
            local achievement = id == 1401 and 14863 or 14861
            local body = atlas.decorateSource({ id = id, spell = mount.spell, vendorName = choice.vendor.name,
                journalSourceRaw = choice.vendor.conditions })
            assert(body:find("|Hachievement:" .. achievement .. "|", 1, true), "clickable vendor condition in " .. locale)
        else
            equal(target, 5, "the factory rank is separate from the recipe or achievement")
        end
    end
    for _, id in ipairs({ 1355, 1358 }) do
        local sources = atlas.mountSourceChoices(assert(atlas.mountByID(id)))
        equal(#sources, 1, "the runestag has one verified acquisition choice")
        local garden = sources[1]
        equal(garden.classification.key, "loot", "the conservatory cache is loot")
        equal(garden.covenantVariant, 3, "the route requires Night Fae")
        equal(garden.view.sourceMap, 1662, "the route points to the conservatory map")
        equal(garden.view.place, en and "Queen's Conservatory" or "Королевский зимний сад", "localized conservatory map")
        equal(garden.view.trackingCompatible, false, "no invented chance or attempt tracking")
        local body = atlas.decorateSource(garden.view)
        local tier, grains = 5, 4
        if id == 1355 then tier, grains = 2, 2 end
        local label, _, required = atlas.sanctumProgress(atlas.mountByID(id), garden)
        equal(label, garden.view.place, "localized garden upgrade")
        equal(required, tier, "conservatory tier is a progress goal")
        assert(body:find(en and "Queen's Conservatory Cache" or "Тайник королевского зимнего сада", 1, true))
        local grainAt = assert(body:find("|Hitem:176832", 1, true))
        local spiritAt = assert(body:find("|Hitem:177698", 1, true))
        assert(grainAt < spiritAt and body:find("×" .. grains, 1, true))
    end
    local stag = assert(atlas.mountByID(1358))
    local nativeStagSource = stag.journalSourceRaw
    stag.journalSourceRaw = "Vendor: New native source"
    assert(not atlas.mountSourceChoices(stag)[1].covenantVariant, "changed source keeps the native route")
    stag.journalSourceRaw = nativeStagSource
    stag.spell = 1
    assert(not atlas.mountSourceChoices(stag)[1].covenantVariant, "different teaching spell keeps the native route")
    stag.spell = 332247

    local phalynxSources = atlas.mountSourceChoices(phalynx)
    equal(#phalynxSources, 1, "the phalynx has one reviewed acquisition route")
    local mortimer = phalynxSources[1]
    local previousPortrait = SetPortraitTextureFromCreatureDisplayID
    SetPortraitTextureFromCreatureDisplayID = function() end
    equal(select(2, atlas.sourcePortrait(phalynx, mortimer.view)), 95792, "the challenge uses the portrait of Ortim")
    equal(atlas.sourceCreatureID(phalynx, mortimer.view), nil, "the portrait does not identify the whole encounter as Ortim")
    SetPortraitTextureFromCreatureDisplayID = previousPortrait
    equal(mortimer.covenantVariant, 1, "the challenge requires Kyrian")
    equal(mortimer.classification.key, "loot", "the challenge reward is loot")
    equal(mortimer.view.sourceMap, 1707, "the challenge points to Elysian Hold")
    local body = atlas.ui.compactSourceBody(atlas.decorateSource(mortimer.view), mortimer.classification)
    body = atlas.ui.structuredLootBody(body, mortimer.view.boss, mortimer.view.place)
    local path, _, rank = atlas.sanctumProgress(phalynx, mortimer)
    equal(path, en and "Path of Ascension" or "Путь Перерождения", "the upgrade identifies the challenge")
    equal(rank, 2, "Mortimer needs the second rank")
    assert(not body:find(path, 1, true), "the challenge name is already on the upgrade bar")
    assert(body:find(en and "Mad Mortimer on Loyalty difficulty" or "Безумного Мортимера на сложности „Верность“", 1, true))
    equal(mortimer.view.trackingCompatible, false, "the challenge has no random attempts")
    equal(atlas.sourceGuaranteedReward(phalynx, mortimer).item, 180761, "the challenge rewards the exact teaching item")
    local phalynxSource = phalynx.journalSourceRaw
    phalynx.journalSourceRaw = "Quest: New native source"
    assert(not atlas.mountSourceChoices(phalynx)[1].covenantVariant, "a changed Kyrian source keeps native handling")
    phalynx.journalSourceRaw = phalynxSource

    for _, id in ipairs({ 1387, 1389 }) do
        local mount = assert(atlas.mountByID(id))
        local routes = atlas.mountSourceChoices(mount)
        equal(#routes, 1, "each Venthyr mount has one acquisition choice")
        local choice = routes[1]
        equal(choice.classification.key, "loot", "the cache route has the loot icon and category")
        equal(choice.view.kind, "Сокровище", "the named target is a treasure source")
        equal(choice.covenantVariant, 2, "the choice requires Venthyr")
        local mapAPI = C_Map
        C_Map = { GetMapInfo = function(map)
            if map == 1525 then return { mapID = map, name = en and "Revendreth" or "Ревендрет" } end
            if map == 1644 then return { mapID = map, name = en and "Ember Court" or "Пепельный двор" } end
        end }
        equal(atlas.sourceMapID(choice.view.place, nil, choice.view), id == 1387 and 1644 or 1525, "localized clickable map")
        C_Map = mapAPI
        local body = atlas.ui.compactSourceBody(atlas.decorateSource(choice.view), choice.classification)
        body = atlas.ui.structuredLootBody(body, choice.view.boss, choice.view.place)
        local reward = atlas.sourceGuaranteedReward(mount, choice)
        if id == 1387 then
            equal(choice.view.boss, en and "The Countess" or "Графиня", "the Court guest identifies the source")
            SetPortraitTextureFromCreatureDisplayID = function() end
            equal(select(2, atlas.sourcePortrait(mount, choice.view)), 94156, "the Court uses the Countess portrait")
            SetPortraitTextureFromCreatureDisplayID = previousPortrait
            assert(body:find(en and "\nReward — |cffffd200The Countess' Substantial Tribute|r"
                or "\nНаграда — |cffffd200Щедрые дары Графини|r", 1, true))
            assert(body:find(en and "Before the Court — become Best Friends with the Countess.\nAt the Court"
                or "До приёма — стань лучшим другом Графини.\nНа приёме", 1, true))
            assert(body:find(en and "Very Happy or Elated" or "„Очень счастлива“ или „Восторг“", 1, true))
            equal(choice.view.trackingCompatible, false, "the guaranteed reward has no random attempts")
            equal(reward.item, 182209, "the conditional reward identifies the exact mount item")
            assert(body:find(reward.condition, 1, true), "the same condition remains in the compact source copy")
        else
            equal(choice.view.boss, en and "Forgotten Chest" or "Позабытый сундук", "the chest identifies the source")
            assert(not body:find(atlas.L("UI_LOOT") .. ": " .. choice.view.boss, 1, true), "do not repeat the chest from the header")
            local label, _, required = atlas.sanctumProgress(mount, choice)
            equal(label, en and "Transport Network" or "Транспортная сеть", "broken mirror network")
            equal(required, 3, "the mirror network needs rank three")
            assert(body:find(en and "Repair a broken mirror" or "Почини зеркало", 1, true))
            equal(choice.view.trackingCompatible, true, "the mirror chest retains its known attempt counter")
            equal(reward, nil, "the mirror chest drop is not guaranteed")
        end
        local original = mount.journalSourceRaw
        mount.journalSourceRaw = "Vendor: New native source"
        assert(not atlas.mountSourceChoices(mount)[1].covenantVariant, "a changed source keeps native route handling")
        mount.journalSourceRaw = original
    end
    local native = en and ("Covenant Feature: The Ember Court\nCovenant: Venthyr\n\n"
        .. "Covenant Feature: Queen's Conservatory\nCovenant: Night Fae\n\n"
        .. "Covenant Feature: Path of Ascension\nCovenant: Kyrian\n\nCovenant Feature: Abomination Factory\nCovenant: Necrolord")
        or ("Особенность ковенанта: Пепельный двор\nКовенант: вентиры\n\n"
            .. "Особенность ковенанта: королевский зимний сад\nКовенант: ночной народец\n\n"
            .. "Особенность ковенанта: Путь Перерождения\nКовенант: кирии\n\nОсобенность ковенанта: фабрика поганищ\nКовенант: некролорды")
    for id, item in pairs(variantMounts) do
        local data = atlas.covenantVariantSources[id]
        local mount = { id = id, spell = data.spell, kind = "Торговец", journalSourceRaw = native }
        equal(data.item, item, "exact covenant mount teaching item")
        local choices = atlas.covenantVariantChoices(mount)
        equal(#choices, 4, "each covenant has a page")
        local tiers = { [1376] = { 3, 1, 5, 1 }, [1392] = { 3, 3, 5, 1 },
            [1408] = { 2, 3, 5, 1 }, [1413] = { 4, 3, 5, 1 } }
        local steps = {}
        for page, choice in ipairs(choices) do
            local covenant = ({ 2, 3, 1, 4 })[page]
            local isVendor = covenant == 4 or covenant == 2 and id == 1376 or covenant == 1 and id ~= 1413
            local route = atlas.classifyMountSource(mount, choice)
            equal(choice.covenantVariant, covenant, "stable covenant order")
            equal(select(3, atlas.sanctumProgress(mount, choice)), tiers[id][covenant], "rank of the selected covenant")
            local guide = assert(atlas.sourceMountGuide(mount, choice))
            equal(guide.covenant, covenant, "guide follows the source page")
            assert(#guide.sections >= 2)
            for _, section in ipairs(guide.sections) do
                assert(not steps[section], "steps from other covenants must stay hidden")
                steps[section] = true
            end
            equal(route.key, isVendor and "purchase" or "loot", "use the selected covenant acquisition path")
            equal(route.icon, isVendor and "Vendor" or "Loot", "use the corresponding summary glyph")
            equal(choice.view.sourceMap, ({ 1707, id == 1376 and 1525 or 1644, 1662, 1698 })[covenant], "exact route map")
            equal(choice.view.trackingCompatible, false, "a new path cannot invent an attempt rate")
            local covenants = atlas.mountCovenantRequirements(choice.view)
            equal(#covenants, 1, "scope the selected covenant independently")
            equal(covenants[1].id, covenant, "selected covenant matches its requirement")
            if isVendor then
                local vendor = choice.vendor
                equal(vendor.npc, ({ 171973, 164966, false, 159238 })[covenant], "exact merchant")
                assert(vendor.conditions:find((covenant == 1 and "2500" or "5000") .. " |Hcurrency:1813|h", 1, true))
                equal(vendor.x, ({ .316, .280, false, .488 })[covenant], "exact normalized merchant x")
                equal(vendor.y, ({ .480, .430, false, .150 })[covenant], "exact normalized merchant y")
                if covenant == 2 then equal(vendor.waypoints[2].map, 1699, "alternate Temel spawn retains its map") end
                if covenant == 1 then assert(vendor.conditions:find("|Hachievement:" .. data.achievement .. "|h", 1, true)) end
                if covenant == 2 or covenant == 4 then
                    local expectedID = covenant == 2 and 2445 or 2462
                    local reputationAPI, gossipAPI = C_Reputation, C_GossipInfo
                    local standing = covenant == 2 and 7 or 6
                    local nativeName = en and "Native faction name" or "Название фракции из клиента"
                    C_Reputation = { GetFactionDataByID = function(factionID)
                        equal(factionID, expectedID, "the merchant's exact faction is read by ID")
                        if covenant == 2 and standing then return { name = nativeName, reaction = standing } end
                    end }
                    C_GossipInfo = { GetFriendshipReputation = function(factionID)
                        equal(factionID, expectedID, "friendship data is read by the same faction ID")
                        if covenant == 4 and standing then
                            return { friendshipFactionID = 1, name = nativeName,
                                reaction = atlas.L(standing == 8 and "SOURCE_EXALTED" or "SOURCE_HONORED") }
                        end
                    end }
                    local sourceMount = { id = id, journalSourceRaw = vendor.conditions, vendorName = vendor.name }
                    local expectedStanding = atlas.L(covenant == 2 and "SOURCE_REVERED" or "SOURCE_HONORED")
                    local text = atlas.decorateSource(sourceMount)
                    assert(text:find(nativeName .. " (" .. atlas.L("SOURCE_EXALTED") .. ")", 1, true))
                    assert(text:find(atlas.L("SOURCE_CURRENT_REPUTATION", expectedStanding), 1, true))
                    standing = 8
                    assert(atlas.decorateSource(sourceMount):find("ui-questtracker-tracker-check", 1, true))
                    standing = nil
                    assert(atlas.decorateSource(sourceMount):find(atlas.L("SOURCE_CURRENT_REPUTATION_UNKNOWN"), 1, true))
                    C_Reputation, C_GossipInfo = reputationAPI, gossipAPI
                end
            elseif covenant == 3 then
                assert(choice.view.journalSourceRaw:find("{item:176832}", 1, true))
                assert(choice.view.journalSourceRaw:find("{item:" .. data.spirit .. "}", 1, true))
            elseif covenant == 2 then
                assert(choice.view.journalSourceRaw:find(data.chests[2][en and 3 or 2], 1, true))
            else
                assert(choice.view.journalSourceRaw:find(en and "Azaruux" or "Азаруукса", 1, true))
            end
        end
        mount.spell = 1
        assert(not atlas.sourceMountGuide(mount, choices[1]) and not atlas.sanctumProgress(mount, choices[1]))
        equal(atlas.covenantVariantChoices(mount), nil, "different teaching spell keeps the native route")
        mount.spell, mount.journalSourceRaw = data.spell, "Vendor: New source"
        equal(atlas.covenantVariantChoices(mount), nil, "changed source keeps the native route")
    end
    for id, vendors in pairs(questVendors) do
        local reward = atlas.questMountRewards[id]
        local mount = { id = id, spell = reward.spell, kind = "Квест" }
        local primary = { view = mount, classification = atlas.classifyMountSource(mount) }
        local choices, found = { primary }, {}
        atlas.addQuestRewardVendors(mount, choices)
        assert(atlas.directQuestReward(mount, primary), "a purchase leaves the direct quest reward intact")
        for index = 2, #choices do
            local choice = choices[index]
            local vendor = choice.vendor
            equal(atlas.classifyMountSource(mount, choice).key, "purchase", "merchant is a distinct paid route")
            equal(vendor.map, vendors[vendor.npc], "verified quest merchant map")
            assert(vendor.x > 0 and vendor.x < 1 and vendor.y > 0 and vendor.y < 1)
            equal(found[vendor.npc], nil, "merchant appears once")
            found[vendor.npc] = true
            if vendor.npc == 200559 then equal(vendor.waypoints[2].map, 2118, "Treysh starter phase stays separate") end
        end
        for npc in pairs(vendors) do equal(found[npc], true, "expected merchant reachable") end
        if id == 188 or id == 448 then assert(atlas.questRewardHasExclusiveColours(mount, reward)) end
        mount.spell = 1
        local changed = {}
        atlas.addQuestRewardVendors(mount, changed)
        equal(#changed, 0, "reused mount ID cannot acquire the old vendor")
    end
    local existing = { name = en and "дедушка Баки" or "Granpap Whiskers",
        conditions = en and "Renown: 25" or "Известность: 25" }
    local skitterfly = { id = 1615, spell = atlas.questMountRewards[1615].spell }
    local choices = { { vendor = existing } }
    atlas.addQuestRewardVendors(skitterfly, choices)
    equal(#choices, 2, "existing journal seller in either locale is enriched, not duplicated")
    equal(existing.npc, 187408, "native journal seller gains exact identity")
    equal(existing.name, en and "Granpap Whiskers" or "Дедушка Баки", "matched seller displays in the active locale")
    assert(existing.conditions:find("201401", 1, true), "missing stock price gains the verified items")
end
do
    local guaranteed = atlas.sourceGuaranteedReward
    local warserpent = { id = 1313, spell = 315427, kind = "Торговец" }
    local sources = {
        "|cFFFFD200Торговец: |rЧжан Ку|n|cFFFFD200Зона: |rВечноцветущий дол|n|cFFFFD200Цена: |r1|Hitem:174230|h|TInterface\\ICONS\\INV_Misc_MonsterScales_18.blp:0|t|h",
        "Vendor: Zhang Ku\nZone: Vale of Eternal Blossoms\nCost: 1 |Hitem:174230|h[Pristine Cloud Serpent Scale]|h",
    }
    for _, source in ipairs(sources) do
        warserpent.journalSourceRaw = source
        local merchant = assert(atlas.vendorSources(warserpent))[1]
        local final = assert(guaranteed(warserpent, { vendor = merchant }))
        equal(final.method, "purchase", "exact mount is a conditional purchase")
        equal(final.item, 174649, "purchased mount is distinct from its 174230 payment")
        equal(atlas.attemptStages[1313].item.rate, 50, "exchange does not change the scale drop chance")
        local choices = atlas.mountSourceChoices(warserpent)
        equal(#choices, 2, "the native seller has a separate scale source")
        equal(atlas.catalogSourceChoice(choices, atlas.searchQuery("npc:157162")), choices[2], "select the scale drop tab")
        equal(atlas.catalogSourceChoice(choices, atlas.searchQuery("Rei Lun")), choices[2], "find scale source by name")
        equal(atlas.catalogSourceChoice(choices, atlas.searchQuery("npc:160711")), choices[1], "return to the seller tab")
        equal(atlas.sourceWindowKey(warserpent, choices[1]), nil, "the vendor does not depend on the assault")
        local scale = choices[2]
        equal(atlas.sourceWindowKey(warserpent, scale), "mogu", "the scale drops during the mogu assault")
        equal(scale.view.npc, 157162, "the scale source displays Rei Lun")
        equal(scale.waypoints[1].item, 174230, "the route is for the scale")
        equal(scale.waypoints[1].map, 1530, "the route points to the assaulted Vale")
        equal(scale.view.separateReward, true, "the scale route does not display the mount as loot")
        equal(guaranteed(warserpent, scale), nil, "looting the scale does not guarantee a direct mount drop")
    end
    equal(guaranteed(warserpent, { vendor = { name = "Zhang Ku", conditions = "Cost: ?" } }), nil,
        "a merchant without a known price is not inferred to grant the mount")
    equal(guaranteed(warserpent, { vendor = { name = "Other vendor", conditions = "Cost: 1\nItem: |Hitem:174230|h[Cache]|h" } }), nil,
        "a vendor selling another item does not guarantee the mount")
    equal(guaranteed(warserpent, { verifiedDrop = true }), nil, "a drop cannot inherit a purchase guarantee")
    equal(guaranteed(warserpent, { blackMarket = {} }), nil, "Black Market offers no guarantee")
    equal(guaranteed(warserpent, { vendor = assert(atlas.vendorSources(warserpent))[1], historical = true }), nil,
        "historical vendors give no current guarantee")
    local ram = { id = 296, spell = 63636, kind = "Торговец",
        journalSourceRaw = "Vendor: Derrick Brindlebeard\nPrice: r100|Hcurrency:241|h[Champion's Seal]|h" }
    local ramVendor = assert(atlas.vendorSources(ram))[1]
    assert(ramVendor.conditions:find("Price: 100|Hcurrency", 1, true), "stray journal color marker is removed from the price")
    equal(guaranteed(ram, { vendor = ramVendor }).item, 45586, "a malformed color marker cannot hide a confirmed purchase")
    local irontusk = { id = 618, spell = 171626, kind = "Торговец",
        journalSourceRaw = "Vendor: \nZone: Garrison Trading Post\nPrice: 5000 + 5000|Hcurrency:823|h[Apexis Crystal]|h" }
    equal(guaranteed(irontusk, { vendor = assert(atlas.vendorSources(irontusk))[1] }).item, 116665,
        "explicit merchant location and mount identity can compensate for a blank journal vendor name")

    local protoDrake = { id = 278, spell = 61294, kind = "Добыча",
        journalSourceRaw = "Source: Cracked Egg\nVendor: Geen\nPrice: 3" }
    local eggVendor = assert(atlas.vendorSources(protoDrake))[1]
    equal(guaranteed(protoDrake, { vendor = eggVendor }), nil, "buying the Green Proto-Drake egg is not a fixed reward")
    local rift = { id = 1778, spell = 414324, kind = "Добыча",
        journalSourceRaw = "Drop: Time Rifts\nVendor: Sorotis\nZone: Tyrhold Reservoir\nCost: 3000" }
    equal(assert(guaranteed(rift, { vendor = assert(atlas.vendorSources(rift))[1] })).item, 206675,
        "an independent direct Time Rift purchase is distinct from its random box")
    local previousLanguage = language
    for _, locale in ipairs({ "ruRU", "enUS" }) do
        language = locale
        local choices = {}
        atlas.addVerifiedDropSource(rift, choices, true, false)
        local description = atlas.decorateSource(choices[1].view)
        assert(description:find(locale == "enUS" and "Time Rifts" or "Порталы времени", 1, true),
            "the verified drop source displays the event in the client language")
    end
    language = previousLanguage
    for _, id in ipairs({ 1776, 1777, 1778, 1779, 1781, 1782, 1783 }) do
        local mount = { id = id, spell = atlas.journalVendorRoutes[id][1] }
        local route = assert(atlas.verifiedRewardDropRoute(mount), "missing Time Rift drop tab " .. id)
        local drops = {}
        atlas.addVerifiedDropSource(mount, drops, true, false)
        equal(atlas.sourceWindowKey(mount, drops[1]), "timeRift", "Time Rift countdown " .. id)
        equal(atlas.sourceWindowKey(mount, { vendor = {} }), nil, "Time Rift merchant " .. id)
        equal(route.item, atlas.attemptStages[id].reward.item, "Time Rift drop tracks the corresponding mount")
        equal(route.faction, atlas.timeRiftSources[id].faction, "Time Rift faction matches the eligible finale")
        equal(guaranteed(mount, { verifiedDrop = true }), nil, "Time Rift drop does not inherit the vendor guarantee")
    end

    local vial = { id = 407, kind = "Профессия", spell = 93326 }
    equal(assert(guaranteed(vial, {})).item, 65891, "a recipe with exact mount output is deterministic")
    equal(assert(guaranteed({ id = 2965, kind = "Профессия", spell = 1287359 }, {})).item, 270058,
        "the Void-Corrupted Lynx craft is guaranteed after obtaining its rare materials")
    equal(atlas.attemptStages[2965].item.rate, 300, "recipe does not change the leash drop chance")
    equal(guaranteed({ id = 386, kind = "Профессия", spell = 84751 }, {}), nil,
        "the Archaeology source label does not prove a recipe output")
    equal(guaranteed(vorquin, vonChoice).method, "quest", "a verified selectable quest reward is deterministic")
    equal(guaranteed(tauralus, assert(atlas.extraDirectGrantSource(tauralus))).method, "progress", "Renown reward is deterministic")
    equal(guaranteed(warserpent, { tradingPost = { unknown = true } }), nil, "unconfirmed Trading Post stock gives no guarantee")
    equal(guaranteed(warserpent, { tradingPost = { frozen = true, price = 500 } }).method, "tradingPost",
        "a known frozen Trading Post offer still gives a fixed item")

    local achievementApi, mountFromItem = C_AchievementInfo, C_MountJournal.GetMountFromItem
    C_AchievementInfo = { GetRewardItemID = function(id) return id == 2136 and 44160 or nil end }
    C_MountJournal.GetMountFromItem = function(id) return id == 44160 and 262 or nil end
    local drake = { id = 262, kind = "Достижение", spell = 59976,
        journalSourceRaw = "Achievement: |Hachievement:2136|h[Glory of the Hero]|h" }
    equal(assert(guaranteed(drake, {})).item, 44160, "achievement's own native reward identifies the mount")
    equal(guaranteed(drake, { view = { kind = "Достижение", purchaseRequirement = true,
        journalSourceRaw = drake.journalSourceRaw } }), nil, "purchase requirements never grant the mount themselves")
    drake.journalSourceRaw = "Achievement: |Hachievement:99|h[Another achievement]|h"
    equal(guaranteed(drake, {}), nil, "a changed achievement must confirm its own reward")
    C_AchievementInfo, C_MountJournal.GetMountFromItem = achievementApi, mountFromItem
end

do
    local oldRegion, oldDate, oldTime = GetCurrentRegion, C_DateAndTime, GetServerTime
    local rotation, week = atlas.legacyRotationInfo, 604800
    local region, now, reset, calendar
    GetCurrentRegion = function() return region end
    GetServerTime = function() return now end
    C_DateAndTime = {
        GetSecondsUntilWeeklyReset = function() return reset end,
        GetCurrentCalendarTime = function() return calendar end,
    }
    for _, row in ipairs({ { 1, 1785855600 }, { 3, 1785913200 } }) do
        region, now, reset = row[1], row[2] - 1, 1
        equal(rotation("echero").active, false, "before the regional archaeology reset")
        equal(rotation("echero").remaining, 1, "next archaeology opening")
        now, reset = row[2], week
        equal(rotation("echero").active, true, "Eche'ro opens at the regional reset")
        equal(rotation("echero").remaining, 2 * week, "both archaeology weeks count")
        now, reset = row[2] + 2 * week - 1, 1
        equal(rotation("echero").remaining, 1, "end of second archaeology week")
        now, reset = now + 1, week
        equal(rotation("echero").active, false, "archaeology quest swapped")
        equal(rotation("echero").remaining, 24 * week, "twelve other archaeology quests")
        now = row[2] + 26 * week
        equal(rotation("echero").active, true, "next archaeology cycle")
    end
    reset = 0
    equal(rotation("echero"), nil, "no archaeology estimate without a weekly reset")
    equal(rotation("fishingDerby"), nil, "no fishing derby estimate without realm time")
    calendar, now = { weekday = 6, hour = 23, minute = 59 }, 119
    equal(rotation("fishingDerby").active, false, "Friday on the realm")
    equal(rotation("fishingDerby").remaining, 1, "one second to Saturday")
    calendar, now = { weekday = 7, hour = 0, minute = 0 }, 120
    equal(rotation("fishingDerby").active, true, "derby opens at realm midnight")
    equal(rotation("fishingDerby").remaining, 86400, "full derby day, independent of the personal buff")
    calendar.weekday = 1
    equal(rotation("fishingDerby").active, false, "Sunday on the realm")
    equal(rotation("fishingDerby").remaining, 6 * 86400, "next Saturday")
    GetCurrentRegion, C_DateAndTime, GetServerTime = oldRegion, oldDate, oldTime
end

do
    local oldTask, oldCount, oldReward, oldLoaded = C_TaskQuest, GetNumQuestLogRewards, GetQuestLogRewardInfo, HaveQuestRewardData
    local rotation, items, active, loaded, left = atlas.legacyRotationInfo, { 138201 }, false, false, 300
    C_TaskQuest = {
        IsActive = function(id) assert(id == 43798); return active end,
        GetQuestTimeLeftSeconds = function(id) assert(id == 43798); return left end,
    }
    HaveQuestRewardData = function(id) assert(id == 43798); return loaded end
    GetNumQuestLogRewards = function(id) assert(id == 43798 and active and loaded); return #items end
    GetQuestLogRewardInfo = function(i, id) assert(id == 43798); return nil, nil, nil, nil, nil, items[i] end
    equal(rotation("kosumoth"), nil, "hidden quest gives no reward forecast")
    active = true
    equal(rotation("kosumoth"), nil, "unloaded reward gives no forecast")
    loaded = true
    local info = assert(rotation("kosumoth"))
    equal(info.active, true, "Fathom Dweller is available")
    equal(info.reward, 138201, "confirmed mount item")
    equal(info.remaining, 300, "Kosumoth uses the world quest deadline")
    items, left = { 123, 140261 }, nil
    info = assert(rotation("kosumoth"))
    equal(info.active, false, "pet reward excludes the mount")
    equal(info.reward, 140261, "confirmed pet item")
    equal(info.remaining, nil, "no guessed reward deadline")
    items = { 123 }
    equal(rotation("kosumoth"), nil, "unknown reward does not imply the pet")
    items = { 138201, 140261 }
    equal(rotation("kosumoth"), nil, "conflicting quest rewards")
    items, left = { 138201 }, 0
    equal(rotation("kosumoth"), nil, "expired quest during reward swap")
    C_TaskQuest, GetNumQuestLogRewards, GetQuestLogRewardInfo, HaveQuestRewardData = oldTask, oldCount, oldReward, oldLoaded
end

do
    local oldPoi, oldSchedule, oldTask, oldDate, oldTime = C_AreaPoiInfo, C_EventScheduler, C_TaskQuest, C_DateAndTime, GetServerTime
    local rotation = atlas.midnightRotationInfo
    C_AreaPoiInfo, C_EventScheduler, C_TaskQuest = nil, nil, nil
    C_DateAndTime = { GetSecondsUntilWeeklyReset = function() return 4321 end }
    GetServerTime = function() return 500 end
    for _, key in ipairs({ "abundance", "ritualSite", "voidAssault", "sirenIsle" }) do
        equal(rotation(key), nil, "a weekly reset alone cannot identify " .. key)
    end
    local schedule, pins, active = {}, {}, {}
    C_EventScheduler = { GetScheduledEvents = function() return schedule end }
    C_AreaPoiInfo = {
        GetEventsForMap = function(map) return pins[map] end,
        GetAreaPOIForMap = function(map) return pins[map] end,
        GetAreaPOIInfo = function(_, id) return { name = "POI " .. id, isCurrentEvent = active[id] } end,
    }
    for _, row in ipairs({ { 8525, 2437 }, { 8526, 2405 }, { 8527, 2413 }, { 8528, 2395 } }) do
        schedule = { { areaPoiID = row[1], startTime = 500, endTime = 720 },
            { areaPoiID = 8527, startTime = 100, endTime = 500 }, { areaPoiID = 8528, startTime = 720, endTime = 780 } }
        local event = assert(rotation("abundance"))[1]
        equal(event.map, row[2], "only the current scheduled harvest counts")
        equal(event.remaining, 220, "live harvest countdown")
    end
    schedule, pins = {}, { [2395] = { 8415, 8528 }, [2537] = { 8671 } }
    active = { [8415] = true, [8671] = true }
    local events = assert(rotation("abundance"))
    equal(#events, 1, "continent and neighbouring zone pins identify one harvest")
    equal(events[1].map, 2437, "the POI identifies the zone, not its parent map")
    equal(events[1].remaining, nil, "no invented harvest timer")
    active[8528] = true
    equal(rotation("abundance"), nil, "conflicting harvests at the swap")
    for _, row in ipairs({ { 8614, 2437 }, { 8615, 2395 } }) do
        pins = { [row[2]] = { row[1], 8708 } }
        local event = assert(rotation("ritualSite"))[1]
        equal(event.map, row[2], "ritual identifies its outdoor zone")
        equal(event.remaining, 4321, "ritual lasts until reset")
    end
    pins = { [2537] = { 8614, 8615 } }
    equal(rotation("ritualSite"), nil, "conflicting ritual pins")
    equal(rotation("voidAssault"), nil, "a ritual alone does not identify a Void Assault")
    local timers = {}
    C_AreaPoiInfo.GetAreaPOISecondsLeft = function(id) return timers[id] end
    pins = { [2537] = { 8697, 8614 } }
    local assault = assert(atlas.zoneRotationInfo("voidAssault"))[1]
    equal(assault.map, 2395, "a continent pin identifies the assault zone independently of the ritual")
    equal(assault.remaining, 4321, "untimed assault lasts until reset")
    pins[2437] = { 8698 }
    equal(rotation("voidAssault"), nil, "conflicting assault pins at the swap")
    timers[8697], timers[8698] = 0, 120
    assault = assert(rotation("voidAssault"))[1]
    equal(assault.map, 2437, "an expired pin cannot mask the new assault")
    equal(assault.remaining, 120, "assault timer precedes the weekly estimate")
    timers[8698], timers[8614] = 0, 0
    equal(rotation("voidAssault"), nil, "an expired assault cannot inherit the next weekly reset")
    equal(rotation("ritualSite"), nil, "an expired ritual cannot inherit the next weekly reset")
    pins, timers[8415] = { [2437] = { 8415 } }, 0
    equal(rotation("abundance"), nil, "expired harvest pin still marked current")
    C_TaskQuest = { IsActive = function(id) return active[id] end, GetQuestTimeLeftSeconds = function() return 123 end }
    for id, faction in pairs({ [84850] = "naga", [84851] = "pirates", [84852] = "vrykul" }) do
        active = { [id] = true }
        local event = assert(rotation("sirenIsle"))[1]
        equal(event.faction, faction, "Siren Isle weekly world quest " .. id)
        equal(event.remaining, 123, "quest timer precedes the weekly estimate")
    end
    active = { [84850] = true, [84852] = true }
    equal(rotation("sirenIsle"), nil, "conflicting invasion quests")
    active = { [84850] = true }
    C_TaskQuest.GetQuestTimeLeftSeconds = function() return 0 end
    equal(rotation("sirenIsle"), nil, "an expired invasion cannot inherit the next weekly reset")
    C_AreaPoiInfo, C_EventScheduler, C_TaskQuest, C_DateAndTime, GetServerTime = oldPoi, oldSchedule, oldTask, oldDate, oldTime
end

do
    local oldPoi, oldSchedule, oldTask, oldTime = C_AreaPoiInfo, C_EventScheduler, C_TaskQuest, GetServerTime
    local rotation = atlas.activityRotationInfo
    local pins, events, timers, schedule = {}, {}, {}, {}
    GetServerTime = function() return 500 end
    C_TaskQuest, C_EventScheduler = nil, nil
    C_AreaPoiInfo = {
        GetAreaPOIForMap = function(map) return pins[map] end,
        GetEventsForMap = function(map) return events[map] end,
        GetAreaPOISecondsLeft = function(id) return timers[id] end,
    }
    for _, row in ipairs({
        { "communityFeast", 2024, { [7218] = "cooking", [7219] = "soon", [7220] = "served" } },
        { "stormarion", 2405, { [8419] = "gather", [8421] = "prepare", [8422] = "defend" } },
        { "stormsFury", 2025, { [7407] = "active" } },
    }) do
        local key, map, phases = unpack(row)
        for id, phase in pairs(phases) do
            pins, timers = { [map] = { id } }, { [id] = 60 }
            local info = assert(rotation(key))
            equal(info.phase, phase, "activity phase from pin " .. id)
            equal(info.remaining, 60, "remaining time of this phase only")
            timers[id] = 0
            equal(rotation(key), nil, "expired activity pin " .. id)
        end
    end
    pins, events, timers = { [2024] = { 7218 }, [2025] = { 8422 } }, { [2024] = { 7220 } }, {}
    equal(rotation("communityFeast"), nil, "conflicting feast phases across pin lists")
    equal(rotation("stormarion"), nil, "Stormarion pin on another map")
    pins = { [2025] = { 7407 } }
    equal(rotation("communityFeast").remaining, nil, "visible phase without a timer has no estimate")
    local questLeft = 27
    C_TaskQuest = {
        IsActive = function(id) return id == 74378 end,
        GetQuestTimeLeftSeconds = function(id) assert(id == 74378); return questLeft end,
    }
    timers[7407] = 48
    equal(rotation("stormsFury").remaining, 27, "Storm's Fury quest timer takes precedence")
    questLeft = 0
    equal(rotation("stormsFury").remaining, 48, "expired quest allows an independent active POI")
    C_AreaPoiInfo = nil
    equal(rotation("stormsFury"), nil, "expired quest alone is not an active storm")
    C_EventScheduler = { GetScheduledEvents = function() return schedule end }
    schedule = {
        { areaPoiID = 8419, startTime = 300, endTime = 500 },
        { areaPoiID = 8422, startTime = 700, endTime = 800 },
        { areaPoiID = 8421, startTime = 540, endTime = 700 },
        { areaPoiID = 8419, startTime = 502, endTime = 502 },
    }
    local info = assert(rotation("stormarion"))
    equal(info.upcoming, true, "an upcoming phase is not yet active")
    equal(info.remaining, 40, "nearest valid start across unordered events")
    schedule[1] = { areaPoiID = 8419, startTime = 500, endTime = 540 }
    info = assert(rotation("stormarion"))
    equal(info.phase, "gather", "the current phase wins at the exact start")
    equal(info.upcoming, nil, "an active phase counts down to its end")
    schedule[3].startTime = 500
    equal(rotation("stormarion"), nil, "overlapping scheduled phases leave the activity unknown")
    C_AreaPoiInfo, C_EventScheduler, C_TaskQuest, GetServerTime = oldPoi, oldSchedule, oldTask, oldTime
end

do
    local windows = {
        { 1250, 298367, 138794, "kraulok" },
        { 1297, 312751, 157153, "mogu" },
        { 1311, 315014, 163042, "mogu" },
        { 1313, 315427, 157162, "mogu" },
        { 1317, 316275, 157146, "amathet" },
        { 1319, 316337, 162147, "aqir" },
        { 1327, 316722, 157160, "mogu" },
        { 1328, 316723, 157466, "mogu" },
        { 1732, 408647, 203625, "glimmerogg" },
        { 2038, 432610, 208029, "bigDig" },
        { 2192, 448941, 207802, "beledar" },
    }
    for _, values in ipairs(windows) do
        local id, spell, npc, key = unpack(values)
        local mount = { id = id, spell = spell, kind = "Добыча" }
        local choice = { classification = { key = "loot", state = "current" } }
        equal(atlas.sourceWindowKey(mount, choice, mount, { npc = npc }), key, "window for NPC " .. npc)
        equal(atlas.sourceWindowKey(mount, choice, mount, { npc = 1 }), nil, "another NPC cannot inherit a window")
        equal(atlas.sourceWindowKey(mount, choice, mount, { npc = npc, map = 1 }), nil, "another map cannot inherit a window")
        equal(atlas.sourceWindowKey(mount, choice, mount, { npcs = { npc, 1 } }), nil, "an ambiguous point cannot inherit a window")
        equal(atlas.sourceWindowKey(mount, choice, mount), id ~= 1313 and key or nil, "a primary source can work without waypoints")
        equal(atlas.sourceWindowKey(mount, { blackMarket = true }, mount, { npc = npc }), nil, "auction source has no window")
        choice.classification.state = "historical"
        equal(atlas.sourceWindowKey(mount, choice, mount, { npc = npc }), nil, "historical source has no window")
        choice.classification.state = "current"
        mount.spell = 1
        equal(atlas.sourceWindowKey(mount, choice, mount, { npc = npc }), nil, "another spell cannot inherit a window")
    end
    equal(atlas.sourceWindowKey(atlas.mountByID(1735), {}), "researchers", "Researchers event source")
    equal(atlas.sourceWindowKey({ id = 1475, spell = 352309, kind = "Добыча" }, {}), "tormentors", "Tormentor's Cache")
    do
        local oldPOI, oldScheduler = C_AreaPoiInfo, C_EventScheduler
        C_EventScheduler = nil
        C_AreaPoiInfo = {
            GetAreaPOIForMap = function(map) if map == 2025 then return { 7602 } end end,
            GetAreaPOISecondsLeft = function(id) if id == 8526 then return 389 end end,
        }
        local vendors = {
            { 1671, "dreamsurge", 4, {
                { map = 2022, npc = 210608 }, { map = 2023, npc = 210608 },
                { map = 2024, npc = 210608 }, { map = 2025, npc = 210608 },
            } },
            { 2693, "abundance", 3, {
                { map = 2437, npc = 241928 }, { map = 2413, npc = 248658 },
                { map = 2405, npc = 257632 }, { map = 2395, npc = 257633 },
            } },
        }
        for _, row in ipairs(vendors) do
            local mount, points = { id = row[1] }, row[4]
            local choice = { vendor = { waypoints = points }, classification = { key = "purchase", state = "current" } }
            equal(atlas.sourceWindowKey(mount, choice), row[2], "hourglass for the vendor's current location")
            equal(atlas.sourcePageIndex(points, 0), row[3], "open on the active vendor")
            equal(atlas.sourcePageIndex(points, 2), 2, "manual selection survives a refresh")
            points[2].npc = 1
            equal(atlas.sourceWindowKey(mount, choice), nil, "no rotation for unrelated vendors")
        end
        C_AreaPoiInfo, C_EventScheduler = oldPOI, oldScheduler
    end
    for id, entry in pairs(atlas.sourceWindows) do
        if entry.route then
            local mount = { id = id, spell = entry.spell }
            local choice = { classification = { key = entry.route, state = "current" } }
            if entry.vendor then choice.vendor = { npc = entry.vendor } end
            equal(atlas.sourceWindowKey(mount, choice), entry.key, "rotation on primary route " .. id)
            choice.separateSource = true
            equal(atlas.sourceWindowKey(mount, choice), nil, "alternative source has no rotation " .. id)
            choice.separateSource = nil
            mount.spell = 1
            equal(atlas.sourceWindowKey(mount, choice), nil, "another spell has no rotation " .. id)
        end
    end
    local previousPOI, timers = C_AreaPoiInfo, {}
    C_AreaPoiInfo = {
        GetAreaPOISecondsLeft = function(id) return timers[id] end,
        GetAreaPOIInfo = function(map, id)
            if map == 1543 and id == 6991 then
                return { atlasName = "kyrianassaults-64x64", name = "Kyrian Assault", description = "Cocyrus" }
            end
        end,
    }
    equal(atlas.mawAssault(), nil, "hidden assaults give no attacker")
    for _, row in ipairs({ { 1378, 332904, 6990 }, { 1476, 352441, 6992 }, { 1477, 352742, 6989 } }) do
        local mount = { id = row[1], spell = row[2], kind = "Добыча" }
        equal(atlas.sourceWindowKey(mount, {}), "mawAssault", "Maw chest " .. mount.id)
        timers = { [row[3]] = 6789 }
        local attacker, remaining = atlas.mawAssault()
        equal(attacker.id, atlas.sourceWindows[mount.id].covenant, "chest matches attacker")
        equal(remaining, 6789, "timer available without a visible map pin")
    end
    timers = { [6991] = 125, [6989] = 0 }
    local kyrian = atlas.mawAssault()
    local sigilSize = ":16:16:0:0:64:64:5:59:5:59|t\194\160"
    equal(atlas.covenantLabel(kyrian, kyrian.title), "|TInterface\\Icons\\UI_Sigil_Kyrian" .. sigilSize
        .. (kyrian.title or kyrian.name), "keep the native assault title with its own sigil")
    local required = atlas.covenantLabel(4)
    equal(required, "|TInterface\\Icons\\UI_Sigil_Necrolord" .. sigilSize .. atlas.covenantName(4),
        "the required covenant can differ from the active assault")
    equal(atlas.covenantLabel(4, required), required, "one sigil per covenant")
    equal(kyrian.atlas, "kyrianassaults-64x64", "use the live attacker even for another covenant's chest")
    equal(kyrian.description, "Cocyrus", "native map description")
    timers[6990] = 1
    equal(atlas.mawAssault(), nil, "conflicting timers at rotation")
    C_AreaPoiInfo = previousPOI
    local reliwik = { id = 1509, spell = 354360, kind = "Добыча" }
    equal(atlas.sourceWindowKey(reliwik, {}, reliwik, { npc = 180160 }), nil, "Korthia is outside the supported windows")
end

do
    local turtle = { id = 312, spell = 64731, kind = "Профессия", journalSourceRaw = "Profession: Fishing" }
    local primary = atlas.attemptStages[turtle.id].reward
    local alternate = atlas.attemptStages[turtle.id].alternateReward
    local route = assert(atlas.verifiedRewardDropRoute(turtle))
    equal(route.item, primary.item, "both Sea Turtle routes teach the same mount")
    equal(route.counterKey, alternate.key, "the verified garrison route selects the NPC counter")
    equal(atlas.classifyMountSource(turtle).key, "fishing", "the primary source remains in the Fishing filter")
    local choices = {}
    atlas.addVerifiedDropSource(turtle, choices, false, false)
    equal(#choices, 3, "the garrison supplements the fishing and both faction options")
    equal(atlas.classifyMountSource(turtle, choices[1]).key, "fishing", "keep the fishing tab as the primary route")
    equal(atlas.classifyMountSource(turtle, choices[2]).key, "loot", "the garrison also appears in the Loot filter")
    local routes = atlas.mountSourceChoices(turtle)
    assert(atlas.zoneDropNote(turtle, routes[1]), "the fishing route explains where to find schools")
    equal(atlas.zoneDropNote(turtle, routes[2]), nil, "the garrison does not require fishing in schools")
    equal(choices[2].tabOverride, "garrison", "both cavedwellers share the Garrison tab")
    equal(choices[3].tabOverride, "garrison", "the extra faction option stays in the Garrison tab")
    equal(choices[2].view.npc, 85715, "the Alliance page keeps its catalog index")
    equal(choices[3].view.npc, 81171, "the Horde page keeps its catalog index")
    equal(choices[2].view.sourceMap, 582, "Lunarfall Cavedweller is in Lunarfall")
    equal(choices[3].view.sourceMap, 590, "Frostdeep Cavedweller is in Frostwall")
    equal(choices[3].attemptStage, choices[2].attemptStage, "both factions contribute to the same garrison history")
    local riding = assert(atlas.verifiedRewardDropRoute({ id = 125 }))
    equal(riding.item, 23720, "Riding Turtle keeps its own physical reward")
    equal(riding.routes[1].npc, choices[2].view.npc, "both turtles share the Alliance NPC")
    equal(riding.routes[2].npc, choices[3].view.npc, "both turtles share the Horde NPC")

    local oldFaction, oldHolidays = UnitFactionGroup, atlas.activeVendorHolidays
    local garrison, loot = { routes[2], routes[3] }, {}
    atlas.addVerifiedDropSource({ id = 125 }, loot, true, false)
    local cache = atlas.mountSourceChoices(assert(atlas.mountByID(1237)))
    do
        local mounts, clock = atlas.mounts, debugprofilestop
        local categories, elapsed = {}, 0
        local turtle = assert(atlas.mountByID(312))
        atlas.mounts = { turtle, assert(atlas.mountByID(1237)) }
        debugprofilestop = function() elapsed = elapsed + 1; return elapsed end
        local cursor = atlas.indexSourceCategories(categories, 1, 1)
        equal(cursor, 2, "source index yields at its frame budget")
        assert(categories[turtle].fishing and categories[turtle].loot, "multiple routes contribute to the filter")
        equal(categories[atlas.mounts[2]], nil, "the next mount is deferred")
        equal(atlas.indexSourceCategories(categories, cursor, 1), nil, "source index finishes on the next slice")
        assert(categories[atlas.mounts[2]], "the second mount is indexed")
        atlas.mounts, debugprofilestop = mounts, clock
    end
    local sellers = { { vendor = { faction = "Horde" } }, { vendor = { faction = "Alliance" } } }
    local points = { sellers[1].vendor, sellers[2].vendor }
    for index, faction in ipairs({ "Alliance", "Horde" }) do
        UnitFactionGroup = function() return faction end
        for _, pages in ipairs({ garrison, loot, cache }) do
            equal(atlas.sourcePageIndex(pages, 0), index, "opening a loot tab selects the character's faction")
            equal(atlas.sourcePageIndex(pages, 3 - index), 3 - index, "a redraw keeps the explicitly selected faction")
        end
        equal(atlas.sourcePageIndex(sellers, 0), 3 - index, "a secondary vendor tab opens on the correct merchant")
        equal(atlas.sourcePageIndex(points, 0), 3 - index, "a shared vendor opens at the correct waypoint")
        equal(atlas.sourcePageIndex(points, index), index, "a manual waypoint survives a redraw")
        equal(atlas.sourcePageIndex(routes, 0), 1, "a neutral fishing route stays first")
        equal(atlas.sourcePageIndex({ { vendor = {} }, sellers[1], sellers[2] }, 0), 1, "a permanent neutral vendor stays first")
    end
    UnitFactionGroup = function() return "Neutral" end
    equal(atlas.sourcePageIndex(garrison, 0), 1, "an unknown faction retains catalog order")
    equal(atlas.sourcePageIndex({ garrison[2] }, 0), 1, "a single restricted source remains available")
    UnitFactionGroup = function() return "Alliance" end
    atlas.activeVendorHolidays = function() return { [1808] = true }, true end
    local event = { sellers[2], { vendor = { holiday = 1808 } } }
    equal(atlas.sourcePageIndex(event, 0), 2, "an active vendor wins over the faction default")
    equal(atlas.sourcePageIndex(event, 1), 1, "manual selection takes priority after the calendar loads")
    UnitFactionGroup, atlas.activeVendorHolidays = oldFaction, oldHolidays
end

do
    local extra = atlas.ui.extraCardText
    for _, id in ipairs({ 125, 312 }) do
        local route = assert(atlas.verifiedRewardDropRoute({ id = id }))
        local info = assert(route.condition)
        local panel = { sourceText = "|cffffffff" .. info .. "|r" }
        equal(extra(panel, info), nil, "the reward tooltip does not repeat the fishing hut instructions")
        for _, point in ipairs(route.routes) do
            local place = "Место: " .. point.place
            equal(extra(panel, place .. "\n" .. info), place, "keep only distinct lines of the source tooltip")
        end
        panel.sourceTruncated = true
        equal(extra(panel, info), info, "an incomplete card must retain full tooltip instructions")
        panel.sourceTruncated = false
        panel.sourceFontString = { IsTruncated = function() return true end }
        equal(extra(panel, info), info, "a clipped font string must retain tooltip instructions without a scrollbar")
    end
    local seen = {}
    local panel = { sourceText = "|Ticon:12|t |Hitem:46109|h[Sea Turtle]|h" }
    equal(extra(panel, "[Sea Turtle]\nAdditional requirement", seen), "Additional requirement", "inline markup is presentation")
    equal(extra(panel, "Additional requirement", seen), nil, "a second source of the same extra note is skipped")
end

do
    local timers, notifications = {}, 0
    C_Timer = { After = function(delay, callback) timers[#timers + 1] = { delay, callback } end }
    atlas.onJournalChanged = function() notifications = notifications + 1 end
    local function flush(delay)
        local timer = assert(table.remove(timers, 1), "expected journal retry")
        equal(timer[1], delay, "journal timer delay")
        timer[2]()
    end

    local id = 92001
    local initialCollection = atlas.collection
    local sourceRevision = atlas.journalSourceRevision
    local listCalls, infoCalls, extraCalls = journalCalls.list, journalCalls.info, journalCalls.extra
    equal(atlas.ensureJournal(), false, "reopening uses the ready catalog")
    equal(atlas.ensureJournal(), false, "opening a specific card uses the same cache")
    journalEvent("MOUNT_JOURNAL_SEARCH_UPDATED")
    journalEvent("MOUNT_JOURNAL_SEARCH_UPDATED")
    journalEvent("PLAYER_ENTERING_WORLD", false, false)
    equal(#timers, 0, "native search and filters leave the ready cache alone")
    equal(journalCalls.list, listCalls, "reopening never enumerates membership")
    equal(journalCalls.info, infoCalls, "reopening never rereads resolved mounts")
    equal(journalCalls.extra, extraCalls, "reopening never rereads resolved sources")
    equal(atlas.collection, initialCollection, "idle refresh preserves snapshot identity")

    local collected = atlas.collection.collected
    local characterCollected, catalogTotal = atlas.collection.characterCollected, atlas.collection.total
    local expansionCollected = atlas.collection.expansions.Other.collected
    journalEvent("NEW_MOUNT_ADDED", id)
    journalEvent("NEW_MOUNT_ADDED", id)
    equal(#timers, 1, "coalesce duplicate acquisition events")
    flush(0)
    equal(journalCalls.info, infoCalls + 1, "acquisition reads one mount")
    equal(journalCalls.lastID, id, "acquisition uses the event's mount ID")
    equal(atlas.collection.collected, collected, "stale ownership cannot increase totals")
    equal(atlas.collection.characterCollected, characterCollected, "stale ownership cannot increase the character count")
    equal(notifications, 0, "stale ownership does not refresh the UI")
    entries[id].collected = true
    flush(.25)
    equal(journalCalls.list, listCalls, "acquisition never reloads membership")
    equal(journalCalls.info, infoCalls + 2, "delayed acquisition retries only its ID")
    equal(journalCalls.extra, extraCalls, "acquisition keeps the original resolved source")
    equal(atlas.collection.byID[id], true, "acquisition updates the collection even while the UI is hidden")
    equal(atlas.collection.collected, collected + 1, "collection total increases once")
    equal(atlas.collection.characterCollected, characterCollected + 1, "visible acquisition increases the character count once")
    equal(atlas.collection.total, catalogTotal, "learning a listed mount keeps the catalog total")
    equal(atlas.collection.expansions.Other.collected, expansionCollected + 1, "expansion total increases once")
    assert(atlas.collection ~= initialCollection, "ownership change publishes a new snapshot identity")
    equal(atlas.journalSourceRevision, sourceRevision, "acquisition keeps resolved source caches intact")
    equal(notifications, 1, "confirmed acquisition refreshes the UI once")
    journalEvent("NEW_MOUNT_ADDED", id)
    equal(#timers, 0, "duplicate confirmation is ignored")

    local newID, total = 990001, atlas.collection.total
    -- The acquisition can first expose an entry absent from the old list.
    entries[newID] = { name = "[PH] Future mount", spell = newID, category = 1, source = "", collected = false }
    extraCalls = journalCalls.extra
    journalEvent("NEW_MOUNT_ADDED", newID)
    flush(0)
    equal(atlas.mountByID(newID), nil, "unconfirmed placeholder remains filtered")
    equal(journalCalls.extra, extraCalls, "the placeholder is filtered before reading extra info")
    entries[newID].collected = true
    infoCalls = journalCalls.info
    flush(.25)
    assert(atlas.mountByID(newID), "confirmed acquisition can expose a previously filtered mount")
    equal(journalCalls.extra, extraCalls + 1, "the collected placeholder has its extra info indexed")
    equal(atlas.collection.total, total + 1, "new mount updates membership by ID")
    equal(atlas.collection.collected, collected + 2, "new mount counts once")
    equal(atlas.collection.characterCollected, characterCollected + 1, "ownership outside the native list does not change its count")
    assert(atlas.journalSourceRevision > sourceRevision, "new catalog membership invalidates source caches")
    equal(journalCalls.list, listCalls + 1, "new IDs verify native membership")
    equal(journalCalls.info, infoCalls + 1, "membership check only samples the new mount")
    flush(.25)
    equal(atlas.collection.characterCollected, characterCollected + 1, "an absent ID is still excluded after the retry")
    equal(journalCalls.list, listCalls + 2, "one deferred membership lookup")
    equal(journalCalls.info, infoCalls + 2, "the retry only samples the new mount")
    equal(#timers, 0, "delayed membership does not start a polling loop")
    ids[#ids + 1] = newID
    journalEvent("MOUNT_JOURNAL_SEARCH_UPDATED")
    flush(.25)
    equal(atlas.collection.characterCollected, characterCollected + 2, "a later journal notification confirms membership")
    equal(journalCalls.list, listCalls + 3, "the notification rechecks the list once")
    equal(journalCalls.info, infoCalls + 3, "only the newly listed ID is sampled")
    table.remove(ids)

    entries[id].collected = false
    journalEvent("COMPANION_UNLEARNED", "CRITTER")
    equal(#timers, 0, "pet removal does not affect mount ownership")
    journalEvent("COMPANION_UNLEARNED", "MOUNT")
    flush(0)
    equal(journalCalls.list, listCalls + 4, "mount removal invalidates the catalog")
    equal(atlas.collection.byID[id], false, "mount removal refreshes ownership")
    equal(atlas.collection.collected, collected + 1, "mount removal reduces the collected total")
    equal(atlas.collection.characterCollected, characterCollected, "rescanning removes entries absent from the native view")
    equal(notifications, 4, "only visible changes notify consumers")

    sourceRevision = atlas.journalSourceRevision
    entries[newID].collected = false
    journalEvent("COMPANION_UNLEARNED", "MOUNT")
    flush(0)
    equal(atlas.mountByID(newID), nil, "an unowned placeholder is filtered again")
    equal(atlas.collection.total, total, "the removed placeholder reduces the catalog size")
    assert(atlas.journalSourceRevision > sourceRevision, "catalog removal invalidates source caches")

    local lateID = 990002
    add(lateID, 1, "Drop: Late journal record")
    entries[lateID].name, entries[lateID].collected = nil, nil
    atlas.syncJournal()
    equal(atlas.mountByID(lateID), nil, "missing journal identity is kept pending")
    listCalls, infoCalls = journalCalls.list, journalCalls.info
    entries[lateID].name = "Late journal record"
    journalEvent("MOUNT_JOURNAL_SEARCH_UPDATED")
    flush(0)
    assert(atlas.mountByID(lateID), "the ready identity appears on the next search notification")
    equal(atlas.collection.byID[lateID], "unknown", "missing ownership is distinct from uncollected")
    entries[lateID].collected = false
    journalEvent("MOUNT_JOURNAL_SEARCH_UPDATED")
    flush(0)
    equal(atlas.collection.byID[lateID], false, "confirmed uncollected ownership resolves the retry")
    equal(journalCalls.list, listCalls, "late data does not invalidate membership")
    equal(journalCalls.info, infoCalls + 2, "each retry samples just the pending ID")

    local requestedID = 990003
    infoCalls = journalCalls.info
    equal(atlas.resolveJournalMount(requestedID), nil, "a direct request can miss before its data is ready")
    journalEvent("MOUNT_JOURNAL_SEARCH_UPDATED")
    equal(#timers, 0, "an unresolved external ID does not keep the event retry active")
    entries[requestedID] = { name = "Late requested mount", spell = requestedID, category = 1, source = "", collected = false }
    local requested = assert(atlas.resolveJournalMount(requestedID), "a later request can resolve an ID outside cached membership")
    equal(atlas.resolveJournalMount(requestedID), requested, "a resolved card can be opened from cache")
    equal(journalCalls.info, infoCalls + 2, "each uncached request reads just the requested ID")
    equal(journalCalls.list, listCalls, "direct lookup reuses cached membership")

    add(222, 1, "Drop: Invalid movement ability", atlas.nonCollectibleMounts[222])
    entries[222].collected = true
    add(2186, 12, nil, atlas.unreleasedMounts[2186])
    entries[2186].name = "Reviewed unreleased mount"
    extraCalls = journalCalls.extra
    local nativeCollected = atlas.collection.characterCollected
    atlas.syncJournal()
    equal(atlas.mountByID(222), nil, "ownership cannot turn a movement ability into a mount")
    equal(atlas.collection.characterCollected, nativeCollected + 1, "the native count includes entries outside PawAtlas")
    equal(atlas.mountByID(2186), nil, "unreleased mount waits for a current source")
    equal(journalCalls.extra, extraCalls + 1, "only the source-dependent exclusion reads extra info")
    entries[2186].source = "Vendor: New source"
    atlas.ensureJournal()
    assert(atlas.mountByID(2186), "a live source can confirm an old unreleased entry")

    local roosterSource = "Vendor: Landro Longshot\nLocation: Booty Bay"
    local roosterVariants = { [333] = 66122, [334] = 66123, [335] = 66124 }
    local roosterTotal = atlas.collection.total
    local roosterCollected = atlas.collection.collected
    add(328, 9, roosterSource, 65917)
    local roosterName = entries[328].name
    for mountID, spellID in pairs(roosterVariants) do
        add(mountID, 9, roosterSource, spellID)
        entries[mountID].name = roosterName
        entries[mountID].collected = true
        equal(atlas.resolveJournalMount(mountID), nil, "Magic Rooster variant cannot be opened by ID")
    end
    atlas.syncJournal()
    equal(assert(atlas.mountByID(328)).spell, 65917, "Magic Rooster Egg's mount is available")
    for mountID in pairs(roosterVariants) do
        equal(atlas.mountByID(mountID), nil, "Magic Rooster variant stays out of the catalog")
        equal(atlas.collection.byID[mountID], nil, "Magic Rooster variant stays out of the collection")
    end
    equal(atlas.collection.total, roosterTotal + 1, "the catalog counts one Magic Rooster")
    equal(atlas.collection.collected, roosterCollected, "variant ownership does not change collected totals")

    -- Each unused vendor record is paired with a real, similarly named mount.
    local vendorCases = {
        { 7, 459, 106, 23252 }, { 12, 578, 310, 64658 }, { 43, 15780, 57, 17453 },
        { 123, 28828, 186, 41513 }, { 145, 33630, 40, 10969 },
    }
    local beforeVendors = atlas.collection.total
    for _, pair in ipairs(vendorCases) do
        add(pair[1], 3, "Vendor: Mount vendor", pair[2])
        add(pair[3], 3, "Vendor: Mount vendor", pair[4])
        equal(atlas.resolveJournalMount(pair[1]), nil, "unowned vendor record stays hidden even on direct lookup")
    end
    atlas.syncJournal()
    equal(atlas.collection.total, beforeVendors + #vendorCases, "only released vendor records count toward the total")
    for _, pair in ipairs(vendorCases) do
        equal(atlas.collection.byID[pair[1]], nil, "an unused spell adds no uncollected entry")
        equal(assert(atlas.mountByID(pair[3])).spell, pair[4], "released reward remains selectable")
    end
    entries[43].collected = true
    journalEvent("NEW_MOUNT_ADDED", 43)
    flush(0)
    equal(atlas.collection.byID[43], true, "native ownership reveals an exceptional vendor copy")
    entries[12].spell = 999012
    atlas.syncJournal()
    equal(assert(atlas.mountByID(12)).spell, 999012, "a reused ID with a different spell stays visible")
    local timelessVendor = "Vendor: Collector Ta'steld\nZone: Oribos"
    for id, spell in pairs({ [1374] = 332482, [2803] = 1263369 }) do
        assert(atlas.isExcludedJournalMount(id, "Unreleased Timewalking mount", spell, false, timelessVendor))
        assert(not atlas.isExcludedJournalMount(id, "Collected Timewalking mount", spell, true, timelessVendor))
    end
    assert(not atlas.isExcludedJournalMount(2815, "Snowpaw Glimmerfur Prowler", 1264988, false, timelessVendor))
    assert(not atlas.isExcludedJournalMount(947, "Riddler's Mind-Worm", 243025, false, "Treasure: Gift of the Mind-Seekers"),
        "the unused list does not exclude an obtainable mount hidden by the native journal")

    C_Timer, atlas.onJournalChanged = nil, nil
end
do
    local secret, oldIsSecret, oldTimer = {}, issecretvalue, C_Timer
    local callbacks = {}
    issecretvalue = function(value) return value == secret end
    C_Timer = { After = function(delay, callback)
        equal(delay, .25, "unknown visibility is retried once")
        callbacks[#callbacks + 1] = callback
    end }
    local visible, total = atlas.collection.characterCollected, atlas.collection.total
    local lateVisible, stillUnknown = 990004, 990005
    add(lateVisible, 1, "")
    add(stillUnknown, 1, "")
    entries[lateVisible].hidden, entries[stillUnknown].hidden = secret, secret
    entries[lateVisible].collected, entries[stillUnknown].collected = true, true
    assert(atlas.syncJournal(), "secret visibility does not delay catalog publication")
    equal(atlas.collection.characterCollected, visible, "unknown visibility does not raise the character count")
    equal(atlas.collection.total, total + 2, "the catalog counts both mounts regardless of visibility")
    equal(#callbacks, 1, "visibility retries are batched")
    entries[lateVisible].hidden = false
    local lists, reads = journalCalls.list, journalCalls.info
    table.remove(callbacks, 1)()
    equal(atlas.collection.characterCollected, visible + 1, "late visibility updates the character count")
    equal(atlas.collection.total, total + 2, "late visibility does not change the catalog total")
    equal(journalCalls.list, lists, "visibility retries do not reload membership")
    equal(journalCalls.info, reads + 2, "only unknown visibility is retried")
    equal(#callbacks, 0, "persistently secret visibility cannot loop")
    entries[stillUnknown].hidden = false
    journalEvent("PLAYER_REGEN_ENABLED")
    table.remove(callbacks, 1)()
    equal(atlas.collection.characterCollected, visible + 2, "leaving combat resolves late visibility")
    equal(atlas.collection.total, total + 2, "leaving combat keeps the same catalog total")
    equal(journalCalls.info, reads + 3, "only the still-unknown slot gets a second read")
    equal(#callbacks, 0, "a completed retry leaves no timers")
    entries[lateVisible].collected, entries[stillUnknown].collected = false, false
    table.remove(ids)
    table.remove(ids)
    issecretvalue, C_Timer = oldIsSecret, oldTimer
    atlas.syncJournal()
end
do
    local id = 90002
    local entry = entries[id]
    local snapshot = {}
    for key, value in pairs(atlas.collection) do snapshot[key] = value end
    entry.collected = true
    assert(atlas.syncJournal(), "learning a visible mount publishes new totals")
    equal(atlas.collection.characterCollected, snapshot.characterCollected + 1, "the character sees the learned mount")
    equal(atlas.collection.total, snapshot.total, "learning alone keeps the catalog total")
    entry.hidden = true
    assert(atlas.syncJournal(), "visibility changes publish a new snapshot without ownership changes")
    equal(atlas.collection.characterCollected, snapshot.characterCollected, "the native view excludes the hidden mount")
    equal(atlas.collection.hiddenCollected, snapshot.hiddenCollected + 1, "the hidden mount appears in the breakdown")
    equal(atlas.collection.collected, snapshot.collected + 1, "hidden mount still counts toward the account")
    equal(atlas.collection.total, snapshot.total, "visibility does not remove a catalog entry")
    local secret, oldIsSecret = {}, issecretvalue
    issecretvalue = function(value) return value == secret end
    entry.hidden, entry.collected = secret, nil
    assert(not atlas.syncJournal(), "partial data retains the last complete visibility and ownership")
    equal(atlas.collection.hiddenCollected, snapshot.hiddenCollected + 1, "unreadable visibility cannot reveal the hidden mount")
    entry.hidden, entry.collected, issecretvalue = nil, false, oldIsSecret
    assert(atlas.syncJournal(), "a readable visibility and ownership change updates the totals")
    equal(atlas.collection.total, snapshot.total, "the catalog total stays fixed when visibility returns")
    equal(atlas.collection.hiddenCollected, snapshot.hiddenCollected, "the hidden count is restored")
end
do
    local tiger = assert(atlas.mountByID(32), "Bengal Tiger is visible even outside GetMountIDs")
    local strider = assert(atlas.mountByID(61), "historical mechanostrider is visible without journal data")
    local total = atlas.collection.total
    assert(not atlas.isExcludedJournalMount(32, "Tiger", 10790, false, "Legacy"), "personal grant passes the journal filter")
    for _, mount in ipairs({ tiger, strider }) do
        assert(mount.unavailable and mount.availability.unique)
        equal(atlas.classifyMountSource(mount).state, "historical", "one-off grants have no farm route")
        equal(atlas.collection.byID[mount.id], "unknown", "an archive entry cannot prove ownership")
        for _, locale in ipairs({ "ruRU", "enUS" }) do
            language = locale
            local name = locale == "enUS" and mount.availability.englishName or mount.availability.name
            assert(mount.key:find(atlas.searchKey(name), 1, true), "the catalog indexes both names")
            local history = atlas.ui.sourceHistory(mount)
            equal(history, locale == "enUS" and mount.availability.englishHistory or mount.availability.history,
                "the tooltip displays the history in the selected language")
        end
    end
    language = "ruRU"
    add(32, 6, "Legacy", 10790)
    entries[32].collected = true
    atlas.syncJournal()
    equal(atlas.mountByID(32), tiger, "native ownership updates the existing archive card")
    equal(atlas.collection.byID[32], true, "the exact live Tiger can be collected")
    equal(atlas.collection.total, total, "journal and archive contribute a single entry per mount")

    add(61, 3, "Vendor: An archive mount", strider.spell)
    entries[61].collected = true
    atlas.syncJournal()
    local beforeCollected = atlas.collection.characterCollected
    local secret, oldIsSecret = {}, issecretvalue
    issecretvalue = function(value) return value == secret end
    entries[61] = { name = "Replacement mount", spell = 990061, category = 3, source = "", hidden = secret }
    atlas.syncJournal()
    local replacement = assert(atlas.mountByID(61))
    equal(replacement.spell, 990061, "a reused historical ID follows the native spell")
    assert(not replacement.unavailable and not replacement.availability, "an unrelated mount cannot inherit a unique history")
    equal(atlas.collection.characterCollected, beforeCollected - 1, "a replacement spell cannot inherit the old native ownership")
    entries[61].hidden = false
    atlas.syncJournal()
    equal(atlas.collection.characterCollected, beforeCollected - 1, "learning visibility cannot restore the old spell's ownership")
    entries[61].collected, issecretvalue = false, oldIsSecret
    atlas.syncJournal()
    assert(not atlas.mountByID(57).availability, "the normal Green Mechanostrider keeps its vendor route")
end
do
    local mountID, spell = 1482, 353264
    local fixtures = {
        { "ruRU", "|cFFFFD200Источник: |r[ДАННЫЕ ИЗЪЯТЫ]", "Родственные души", "Известность: 8",
            "Зо'туру", "Техноглайдер попечителя картеля Зи" },
        { "enUS", "|cFFFFD200Source: |r[REDACTED]", "Someone Like Me", "Renown: 8",
            "Zo'turu", "Xy Trustee's Gearglider" },
    }
    add(mountID, 0, fixtures[1][2], spell)
    for _, fixture in ipairs(fixtures) do
        -- The journal cache reindexes when the native localized name changes.
        language, entries[mountID].source, entries[mountID].name = fixture[1], fixture[2], fixture[6]
        atlas.syncJournal()
        local mount = assert(atlas.mountByID(mountID))
        local choice = { classification = atlas.classifyMountSource(mount) }
        equal(choice.classification.key, "quest", "the redacted gearglider source resolves to the actual quest")
        local reward = assert(atlas.directQuestReward(mount, choice))
        equal(reward.quests[1].id, 92082, "the gearglider uses the exact final quest")
        equal(reward.quests[1].item, 186639, "the gearglider uses the exact awarded item")
        equal(atlas.dataName(reward.quests[1]), fixture[3], "the quest title matches the locale")
        local point = assert(atlas.questRewardWaypoints(mount, choice))[1]
        equal(point.map, 2371, "the quest is turned in on K'aresh")
        equal(point.npc, 245344, "the waypoint belongs to the actual quest giver")
        equal(atlas.questRewardTarget(reward, point).boss, fixture[5], "the quest giver name matches the locale")
        local body = atlas.ui.withQuestRewards(atlas.decorateSource(mount), reward)
        local note, quest = body:find(fixture[4], 1, true), body:find("|Hquest:92082", 1, true)
        assert(note and quest and quest < note, "the required renown follows the native quest link")
        equal(atlas.questRewardProgressSteps(reward), nil, "the three dead drops do not produce a four-quest counter")
        local _, links = body:gsub("|Hquest:92082", "")
        equal(links, 1, "the gearglider shows one quest link")
        assert(not body:find("|Hitem:186639", 1, true), "the body does not duplicate the separate reward row")
        equal(assert(atlas.questRewardItem(mount, reward, body)).item, 186639, "the reward row has the exact quest item")
    end
    entries[mountID].source, entries[mountID].name = "Vendor: A different source", "A different source"
    atlas.syncJournal()
    local mount = assert(atlas.mountByID(mountID))
    equal(mount.journalSourceOverride, nil, "a new native gearglider source takes priority")
    entries[mountID].source, entries[mountID].spell = fixtures[2][2], spell + 1
    atlas.syncJournal()
    equal(assert(atlas.mountByID(mountID)).journalSourceOverride, nil, "a different spell cannot inherit the gearglider quest")
end
do
    local cases = {
        { 393, 88718, "Aeonaxx", "Deepholm", "2–8 hr" },
        { 420, 98718, "Poseidus", "Vashj'ir", "2–8 hr" },
        { 612, 171620, "Nakk the Thunderer", "Nagrand", "2–8 hr" },
        { 614, 171622, "Luk'hok", "Nagrand", "2–8 hr" },
        { 627, 171636, "Gorok", "Frostfire Ridge", "2–8 hr" },
        { 630, 171824, "Silthide", "Talador", "2–8 hr" },
        { 636, 171830, "Pathrunner", "Shadowmoon Valley", "2–8 hr" },
        { 655, 171849, "Poundfist", "Gorgrond", "2–8 hr" },
        { 657, 171851, "Nok-Karosh", "Frostfire Ridge", "15–30 min" },
        { 682, 179478, "Voidtalon Egg", nil, "at least 2 hr" },
        { 838, 223018, "Kosumoth the Hungering", nil, "5–8 min" },
        { 1201, 288499, "Frightened Kodo", "Darkshore", "2–8 hr" },
        { 1258, 300150, "Fabious", nil, "2–8 hr" },
        { 1415, 339632, "Humon'gozz", "Ardenweald", "10 min" },
        { 634, 171828, "Rukhmar", nil, "15 min" },
    }
    language = "enUS"
    local _, flowerHint = atlas.npcRespawnText(250780)
    assert(flowerHint:find("Waverly", 1, true), "the flower tooltip uses the selected NPC's name")
    local _, soilHint = atlas.npcRespawnText(164112)
    local soilLinks = atlas.sourceInlineLinks(soilHint)
    assert(soilLinks:find("|Hpawatlasobject:344732", 1, true) and soilLinks:find("|Hitem:175247", 1, true),
        "the respawn tooltip shares the object's and reagent's IDs with the card")
    for _, row in ipairs(cases) do
        local source = "|cFFFFD200Drop:|r " .. row[3] .. (row[4] and "|n|cFFFFD200Zone:|r " .. row[4] or "")
        add(row[1], 1, source, row[2])
    end
    atlas.syncJournal()
    for _, row in ipairs(cases) do
        local mount = assert(atlas.mountByID(row[1]))
        local view = mount.sourceGroups and mount.sourceGroups[1] or mount
        equal(atlas.sourceRespawnText(mount, view), row[5], "the native journal route shows its respawn " .. row[1])
        equal(atlas.sourceRespawnText(mount, view, { npc = 999999 }), nil, "an unknown selected NPC clears the timer")
        equal(atlas.sourceRespawnText(mount, view, { map = view.sourceMap }), nil, "an unnamed point cannot inherit the timer")
        equal(atlas.sourceRespawnText(mount, { boss = view.boss, place = view.place }), nil, "a separate route cannot inherit the timer")
    end
    local kosumoth = assert(atlas.mountByID(838))
    equal(kosumoth.sourceGroups[1].sourceMap, 790, "Kosumoth spawns in the outdoor Eye of Azshara")
    local fabious = assert(atlas.mountByID(1258))
    local coast = assert(fabious.sourceGroups[1])
    equal(atlas.sourceCreatureID(fabious, coast), nil, "the selfie timer does not make Fabious a kill target")
    coast.sourceMap = 62
    equal(atlas.sourceRespawnText(fabious, coast), nil, "a name-only journal timer requires the matched map")
    coast.sourceMap = 1355
    local salamanther = { id = 1619 }
    for _, row in ipairs({ { 200579, "18–32 min" }, { 200537, "19–32 min" }, { 200610, "20–32 min" },
        { 200911, "62 min" }, { 201181, nil } }) do
        equal(atlas.sourceRespawnText(salamanther, salamanther, { npc = row[1] }), row[2],
            "the selected Forbidden Reach rare owns its timer")
    end
    local gorok = assert(atlas.mountByID(627))
    local view = assert(gorok.sourceGroups[1])
    equal(select(2, atlas.sourceRespawnText(gorok, view)), "The window starts when the corpse despawns.", "the condition is localized")
    gorok.spell = 1
    equal(atlas.sourceRespawnText(gorok, view), nil, "a reused mount ID cannot inherit the timer")
    gorok.spell = 171636
    view.sourceMap = 539
    equal(atlas.sourceRespawnText(gorok, view), nil, "a conflicting map cannot inherit the timer")
    view.sourceMap = 525
    entries[627].source, entries[627].name = "Drop: Gorok|nZone: Gorgrond", "New native route"
    atlas.syncJournal()
    local changed = assert(atlas.mountByID(627))
    equal(atlas.sourceRespawnText(changed, changed.sourceGroups[1]), nil, "a changed native zone clears the timer")
    local unnamed = { sourceRequirements = { respawn = { min = 10, max = 10 } } }
    equal(atlas.sourceRespawnText({}, unnamed), "10 min", "the active interaction can have a timer without a waypoint")
    equal(atlas.sourceRespawnText({}, unnamed, {}), nil, "two absent requirement names do not match a waypoint")

    language, entries[627].source, entries[627].name = "ruRU", "|cFFFFD200Источник:|r Горок|n|cFFFFD200Зона:|r хребет Ледяного Огня|n", "Огромный сероклык"
    atlas.syncJournal()
    changed = assert(atlas.mountByID(627))
    equal(atlas.sourceRespawnText(changed, changed.sourceGroups[1]), "2–8 ч", "the Russian native source has the same timer")
end
do
    local oldRegion, oldTime, oldDate = GetCurrentRegion, GetServerTime, C_DateAndTime
    local day, dec4 = 86400, 1796342400
    local now, region, seconds
    GetCurrentRegion = function() return region end
    GetServerTime = function() return now end
    C_DateAndTime = { GetSecondsUntilDailyReset = function() return seconds end }
    local function expect(r, timestamp, hour, active, remaining)
        region, now = r, timestamp
        seconds = day - (now - hour * 3600) % day
        local actual, left = atlas.glimmeroggWindow()
        equal(actual, active, "Glimmerogg phase in region " .. r)
        equal(left, remaining, "time until Glimmerogg changes in region " .. r)
    end
    expect(3, dec4 + 4 * 3600 - 1, 4, true, 1)
    expect(3, dec4 + 4 * 3600, 4, false, day)
    expect(1, dec4 + 4 * 3600, 15, true, 11 * 3600)
    expect(1, dec4 + 15 * 3600, 15, false, day)
    for phase = 1, 3 do
        expect(1, dec4 + phase * day + 15 * 3600, 15, true, (4 - phase) * day)
    end
    expect(1, dec4 + 4 * day + 15 * 3600, 15, false, day)
    expect(2, dec4, 4, nil, nil)
    region, seconds = 3, nil
    equal(atlas.glimmeroggWindow(), nil, "unloaded reset has no estimated status")
    GetCurrentRegion, GetServerTime, C_DateAndTime = oldRegion, oldTime, oldDate
end
do
    local oldPOI, oldEvents, oldTime, oldVignettes = C_AreaPoiInfo, C_EventScheduler, GetServerTime, C_VignetteInfo
    local rotation = atlas.islandRotationInfo
    local events, pois, timers = {}, {}, {}
    GetServerTime = function() return 1000 end
    C_EventScheduler = { GetScheduledEvents = function() return events end }
    C_AreaPoiInfo = {
        GetAreaPOIInfo = function(map, id) if map == 2512 then return pois[id] end end,
        GetAreaPOISecondsLeft = function(id) return timers[id] end,
    }
    events = {
        { areaPoiID = 8936, startTime = 500, endTime = 1000 },
        { areaPoiID = 8940, startTime = 1010, endTime = 1300 },
        { areaPoiID = 8941, startTime = 900, endTime = 1200 },
    }
    equal(rotation("spiralIsle"), nil, "expired, upcoming and unrelated events are not current surges")
    events[4] = { areaPoiID = 8937, startTime = 1000, endTime = 1280 }
    equal(rotation("spiralIsle")[1].remaining, 280, "active schedule retains the timer while its POI is loading")
    pois[8937] = { name = "Проклятый натиск: осада Шепчущего болота", position = { x = .55, y = .47 } }
    local surge = rotation("spiralIsle")[1]
    equal(surge.name, pois[8937].name, "surge name comes from the current event POI")
    equal(surge.map, 2512, "surge uses the Coiled Isle map")
    equal(surge.x, .55, "surge has normalized map coordinates")
    equal(surge.remaining, 280, "surge timer uses server time")
    events[5] = { areaPoiID = 8938, startTime = 950, endTime = 1210 }
    equal(rotation("spiralIsle"), nil, "ambiguous current surges do not predict a location")
    C_EventScheduler = nil
    timers[8937] = 15
    equal(rotation("spiralIsle"), nil, "a countdown alone does not confirm the event is active")
    pois[8937].isCurrentEvent = true
    equal(rotation("spiralIsle")[1].remaining, 15, "current surge can be timed by the POI")
    timers[8937] = 0
    equal(rotation("spiralIsle"), nil, "expired surge pin is ignored")

    local visible = { "a", "a", "b", "other", "hidden", "dead", "outside" }
    local ids = { a = 7636, b = 7647, other = 7648, hidden = 7638, dead = 7639, outside = 7565 }
    C_VignetteInfo = {
        GetVignettes = function() return visible end,
        GetVignetteInfo = function(guid)
            return { vignetteID = ids[guid], name = "Temple Patrol", isDead = guid == "dead",
                onWorldMap = guid ~= "hidden" and guid ~= "b", onMinimap = guid == "b" }
        end,
        GetVignettePosition = function(guid, map)
            if map == 2509 then return { x = guid == "outside" and 1.5 or .39, y = guid == "a" and .47 or .62 }, 1.1 end
        end,
    }
    local patrols = rotation("atalWatch")
    equal(#patrols, 2, "only distinct visible live patrols inside the vaults appear")
    equal(patrols[1].map, 2509, "patrol uses the vaults map")
    equal(patrols[2].y, .62, "minimap patrol has its own coordinates")
    equal(patrols[1].remaining, nil, "vignette facing is not a timer")
    visible = {}
    equal(rotation("atalWatch"), nil, "no visible patrols means unknown, not an inferred rotation")
    C_AreaPoiInfo, C_EventScheduler, GetServerTime, C_VignetteInfo = oldPOI, oldEvents, oldTime, oldVignettes
end
do
    local oldPOI, oldDate, oldTime = C_AreaPoiInfo, C_DateAndTime, GetServerTime
    local pins, events, times = {}, {}, {}
    local weekly, now = 86400, 1800000000 + 300
    C_DateAndTime = { GetSecondsUntilWeeklyReset = function() return weekly end }
    GetServerTime = function() return now end
    C_AreaPoiInfo = {
        GetAreaPOIForMap = function(map) return pins[map] end,
        GetEventsForMap = function(map) return events[map] end,
        GetAreaPOISecondsLeft = function(id) return times[id] end,
    }
    local rotation = atlas.dragonRotationInfo
    pins[2022] = { 7221 }
    equal(rotation("dreamsurge"), nil, "unrelated pins cannot select a vendor")
    pins[1978], pins[2025] = { 7553 }, { 7602 }
    local surge = rotation("dreamsurge")[1]
    equal(surge.map, 2025, "Dreamsurge follows the vendor hub")
    equal(surge.remaining, weekly, "the zone changes at weekly reset")
    equal(surge.portal, 1500, "the next major portal opens on the half-hour")
    weekly = 1500
    equal(rotation("dreamsurge")[1].portal, nil, "no portal predicted in the old zone after reset")
    pins[2022] = { 7556 }
    equal(rotation("dreamsurge"), nil, "conflicting hubs leave the active zone unknown")

    events[1978], events[2023] = { 7342 }, { 7053 }
    times[7342], times[7053] = 5400, 60
    local hunt = rotation("grandHunt")[1]
    equal(hunt.map, 2023, "the continent pin identifies the active hunt zone")
    equal(hunt.remaining, 5400, "a local hunt ending does not end the regional event")
    events[1978] = nil
    equal(rotation("grandHunt")[1].map, 2023, "a local hunt also identifies its zone")
    equal(rotation("grandHunt")[1].remaining, nil, "the local hunt gives no zone timer")

    pins[2022], pins[2024] = { 7256, 7256, 7261 }, { 7231 }
    pins[2025], pins[2085] = { 7298 }, { 7241 }
    times[7256], times[7231] = 420, 900
    local storms = rotation("primalStorm")
    equal(#storms, 3, "concurrent storms count once across both maps of the Primalist Future")
    equal(storms[1].map, 2022, "storm zone")
    equal(storms[1].remaining, 420, "individual storm timer")
    equal(storms[1].element, "water", "snowstorm")
    equal(storms[2].element, "fire", "firestorm")
    equal(storms[3].element, "air", "the second pin range also starts with a thunderstorm")
    equal(storms[3].remaining, nil, "missing timers are not inferred from other storms")
    times[7256], times[7231], pins[2025], pins[2085] = 0, 0, nil, nil
    equal(rotation("primalStorm"), nil, "expired pins do not announce active storms")
    C_AreaPoiInfo, C_DateAndTime, GetServerTime = oldPOI, oldDate, oldTime
end
do
    local oldRegion, oldTime, oldDate, oldQuestReset = GetCurrentRegion, GetServerTime, C_DateAndTime, GetQuestResetTime
    local oldTask, oldMap = C_TaskQuest, C_MapExplorationInfo
    local region, now, daily, weekly, live, textures
    local day, week = 86400, 604800
    GetCurrentRegion = function() return region end
    GetServerTime = function() return now end
    C_DateAndTime = {
        GetSecondsUntilDailyReset = function() return daily end,
        GetSecondsUntilWeeklyReset = function() return weekly end,
    }
    GetQuestResetTime = nil
    C_TaskQuest = { IsActive = function(id) assert(id == 52196); return live end }
    C_MapExplorationInfo = { GetExploredMapTextures = function(map) return textures and textures[map] end }
    local function expect(key, active, remaining, scenario)
        local state, timeLeft = atlas.sourceWindowStatus(key)
        equal(state, active, scenario)
        equal(timeLeft, remaining, scenario .. " countdown")
    end
    equal(atlas.nextSourceEvent("bigDig"), nil, "no server clock")
    now = 1797984000 + 1799
    equal(atlas.nextSourceEvent("bigDig"), 1, "Big Dig starts at half past")
    equal(atlas.nextSourceEvent("researchers"), 1, "Researchers starts at half past")
    equal(atlas.nextSourceEvent("timeRift"), 1801, "Time Rifts start on the hour")
    now = now + 1
    equal(atlas.nextSourceEvent("bigDig"), 3600, "count down to the following start")
    region, now = 1, 1728263160 - 1
    equal(atlas.nextSourceEvent("tormentors"), 1, "US Tormentors estimate")
    region, now = 3, 1729908000 + 1
    equal(atlas.nextSourceEvent("tormentors"), 7199, "EU Tormentors estimate")
    region = 5
    equal(atlas.nextSourceEvent("tormentors"), nil, "unverified Tormentors region")
    -- Same 05:10 UTC instant; the daily resets in these fixtures are 04:00 EU and 15:00 US.
    region, daily = 3, day - 70 * 60
    expect("beledar", true, 21 * 60, "EU shadow at 05:10 UTC")
    region, daily = 1, (9 * 60 + 50) * 60
    expect("beledar", false, 111 * 60, "US light at 05:10 UTC")
    for _, sample in ipairs({ { 3659, false, 1 }, { 3660, true, 1800 },
        { 5459, true, 1 }, { 5460, false, 9000 }, { 14460, true, 1800 } }) do
        daily = day - sample[1]
        expect("beledar", sample[2], sample[3], "shadow phase boundary " .. sample[1])
    end
    daily = nil
    expect("beledar", nil, nil, "missing daily reset")
    GetQuestResetTime = function() return day - 3660 end
    expect("beledar", true, 1800, "native fallback reset")
    region = 5
    expect("beledar", nil, nil, "unverified Beledar region")

    -- Kifaan's two waypoints can appear in either order. The same instant
    -- falls after the first US swap and just before the EU swap.
    local points = { { map = 2599, npc = 266234 }, { map = 2600, npc = 265559 } }
    region, now, weekly = 3, 1782259200, 4 * 3600 -- 24 June 2026 00:00 UTC
    local active, upcoming, remaining = atlas.showdownRotation()
    equal(active, 2600, "EU first week is Naigtal")
    equal(upcoming, 2599, "Val opens next")
    equal(remaining, weekly, "time to the regional swap")
    equal(atlas.sourcePageIndex(points, 0), 2, "open on Naigtal even when Val is first")
    equal(atlas.sourcePageIndex(points, 1), 1, "manual selection survives redraw")
    equal(atlas.sourcePageIndex({ { map = 2599, npc = 1 }, points[2] }, 0), 1, "other routes retain their order")
    region, weekly = 1, week - 9 * 3600
    equal(atlas.showdownRotation(), 2599, "US is already on Val")
    region, now, weekly = 3, now + 4 * 3600, week
    equal(atlas.sourcePageIndex({ points[2], points[1] }, 0), 2, "EU switches to Val at reset")
    now = now + week
    equal(atlas.showdownRotation(), 2600, "Naigtal returns after two weeks")
    weekly = nil
    equal(atlas.showdownRotation(), nil, "missing weekly reset gives no active zone")
    equal(atlas.sourcePageIndex(points, 0), 1, "missing reset retains journal order")

    -- Between US and EU resets, the same instant belongs to different boss weeks.
    now, live = 1797984000, false -- Wednesday, 23 Dec 2026 00:00 UTC
    region, weekly = 1, 1798556400 - now
    expect("kraulok", true, weekly, "US Kraulok after quest completion or without unlocked WQs")
    region, weekly = 3, 4 * 3600
    expect("kraulok", false, weekly, "EU before boss week")
    now, weekly = now + weekly, week
    expect("kraulok", true, week, "EU boss week begins")
    now = now + week
    expect("kraulok", false, 5 * week, "Kraulok leaves after one week")
    live = true
    expect("kraulok", true, week, "live world quest wins over projected cycle")
    weekly = nil
    expect("kraulok", true, nil, "live world quest without a countdown")
    live = false
    expect("kraulok", nil, nil, "hidden WQ without a regional reset")

    local timeByQuest = { [57008] = 7200, [55350] = 145, [56308] = 1999 }
    C_TaskQuest.GetQuestTimeLeftSeconds = function(id) return assert(timeByQuest[id]) end
    for _, sample in ipairs({ {1530,3155826}, {1530,3155832,"mogu"}, {1530,3155841},
        {1527,3165083,"aqir"}, {1527,3165092}, {1527,3165098,"amathet"} }) do
        textures = { [sample[1]] = { {fileDataIDs = {1}}, {fileDataIDs = {sample[2]}} } }
        for _, key in ipairs(sample[1] == 1530 and {"mogu"} or {"aqir","amathet"}) do
            local active = key == sample[3]
            local timers = { mogu = 7200, amathet = 145, aqir = 1999 }
            expect(key, active, active and timers[key] or nil, "map phase " .. sample[2] .. " for " .. key)
        end
    end
    C_TaskQuest.GetQuestTimeLeftSeconds = function() return 0 end
    expect("amathet", true, nil, "turned-in assault remains active without a quest timer")
    textures = { [1530] = {{fileDataIDs = {3155832,3155841}}}, [1527] = {} }
    expect("mogu", nil, nil, "conflicting map overlays")
    expect("aqir", nil, nil, "empty map")
    textures[1527] = {{fileDataIDs = {123}}}
    expect("amathet", nil, nil, "unrecognised map overlay")
    C_MapExplorationInfo = nil
    expect("amathet", nil, nil, "unavailable map API")
    GetCurrentRegion, GetServerTime, C_DateAndTime, GetQuestResetTime = oldRegion, oldTime, oldDate, oldQuestReset
    C_TaskQuest, C_MapExplorationInfo = oldTask, oldMap
end
do
    language = "enUS"
    local priorPortrait = SetPortraitTextureFromCreatureDisplayID
    SetPortraitTextureFromCreatureDisplayID = function() end
    local samples = {
        { 1445, 346141, "Drop: Slime Serpent\nZone: Plaguefall", "Curious Slime Serpent", 97160 },
        { 2498, 1218306, "Drop: Void-Scarred Pack Mother\nZone: Vision of Orgrimmar (Revisited)", "Void-Scarred Wolf", 126214 },
        { 2499, 1218307, "Drop: Void-Scarred Windrider\nZone: Vision of Orgrimmar (Revisited)", "Void-Scarred Wyvern Matriarch", 126208 },
        { 1025, 261395, "Drop: The Hivemind", "The Hivemind", 82504 },
    }
    for _, row in ipairs(samples) do add(row[1], 0, row[3], row[2]) end
    atlas.syncJournal()
    for _, row in ipairs(samples) do
        local mount = assert(atlas.mountByID(row[1]))
        local view = mount.sourceGroups and mount.sourceGroups[1] or mount
        equal(view.boss, row[4], "the source row names the creature granting the mount")
        equal(select(2, atlas.sourcePortrait(mount, view)), row[5], "the verified route has that creature's portrait")
    end
    entries[1445].source, entries[1445].name = "Drop: Slime Serpent\nZone: Different Zone", "Different zone"
    entries[1025].source, entries[1025].name = "Drop: Different Chest", "Different source"
    atlas.syncJournal()
    local changed = atlas.mountByID(1445)
    equal(changed.sourceGroups[1].boss, "Slime Serpent", "a different source zone does not inherit the NPC")
    equal(atlas.mountByID(1025).portraitNpc, nil, "re-indexing clears a portrait after a source change")
    SetPortraitTextureFromCreatureDisplayID = priorPortrait
end
do
    language = "enUS"
    add(246, 1, "Drop: Alexstrasza's Gift\nZone: Eye of Eternity\nDrop: Other Cache\nZone: Other Zone", 59567)
    atlas.syncJournal()
    local mount = assert(atlas.mountByID(246))
    local boss, other = unpack(mount.sourceGroups)
    equal(boss.boss, "Malygos", "the verified raid chest resolves to its boss")
    equal(boss.sourceKind, "Босс", "the raid reward uses the boss card")
    equal(boss.npc, 28859, "the card links to the boss rather than the chest")
    equal(boss.lootContainer.englishName, "Alexstrasza's Gift", "the chest instruction belongs to this route")
    equal(boss.journalSourceRaw:match("^[^\n]+"), "Drop: Malygos", "the source body does not repeat the chest instruction")
    equal(other.lootContainer, nil, "an alternative chest keeps its own route")
    equal(other.sourceKind, "Добыча", "an independent cache remains loot")

    entries[246].source, entries[246].name = "Drop: Alexstrasza's Gift\nZone: Other Zone", "Different zone"
    atlas.syncJournal()
    equal(atlas.mountByID(246).sourceGroups[1].lootContainer, nil, "the same chest name in a different zone cannot inherit the boss")
    language = "ruRU"
end
do
    local promotions = {
        { 224, 49322, "Пригласи друга", "Recruit-a-Friend" },
        { 440, 107516, "Промоакция:Свиток воскрешения", "Promotion: Scroll of Resurrection" },
        { 441, 107517, "Промоакция: Свиток воскрешения", "Promotion: Scroll of Resurrection" },
        { 454, 171847, "Пригласи друга", "Recruit-a-Friend" },
        { 1947, 428067, "Промоакция", "Promotion" },
    }
    for _, row in ipairs(promotions) do add(row[1], 8, row[3], row[2]) end
    add(1513, 8, "Промоакция", 356488)
    local reviewedIDs = { 1517, 1579, 1602, 1946, 2232, 2255, 2262, 2478, 2612, 2832, 2837, 2838, 2843, 2849,
        2914, 2949, 2951, 3044 }
    local regional = { [2255] = true, [2612] = true, [2949] = true, [2951] = true, [3044] = true }
    local uncertain = { [1579] = true, [1946] = true, [2849] = true }
    for _, id in ipairs(reviewedIDs) do add(id, 8, "Промоакция:", atlas.legacySources[id].spell) end
    local originalOffer, originalRegion = atlas.tradingPostOffer, GetCurrentRegion
    for _, locale in ipairs({ "ruRU", "enUS" }) do
        language = locale
        local title = locale == "enUS" and "Promotion" or "Промоакция"
        for _, row in ipairs(promotions) do
            entries[row[1]].source = row[locale == "enUS" and 4 or 3]
            local mount = atlas.mountByID(row[1])
            if mount then mount.indexed = false end
        end
        entries[1513].source = title
        if atlas.mountByID(1513) then atlas.mountByID(1513).indexed = false end
        for _, id in ipairs(reviewedIDs) do
            entries[id].source = "|cFFFFD200" .. title .. ":|r |n"
            local mount = atlas.mountByID(id)
            if mount then mount.indexed = false end
        end
        GetCurrentRegion = function() return 4 end -- Taiwan is not mainland China.
        atlas.syncJournal()
        for _, row in ipairs(promotions) do
            local mount = assert(atlas.mountByID(row[1]))
            atlas.tradingPostOffer = function() return nil end
            local choice = atlas.mountSourceChoices(mount)[1]
            equal(mount.kind, "Торговая лавка", "former promotion has a reviewed Trading Post route")
            equal(choice.classification.state, "unknown", "a past offer does not prove stock")
            assert(not mount.unavailable and atlas.ui.sourceHistory(mount) ~= "")
            atlas.tradingPostOffer = function() return { price = 500, frozen = true } end
            local live = atlas.mountSourceChoices(mount)
            equal(#live, 1, "the native offer replaces the historical rotation placeholder")
            equal(live[1].classification.stock, "frozen", "player's frozen offer is respected")
        end
        atlas.tradingPostOffer = originalOffer
        local unspecified = atlas.mountByID(1946)
        local inactive = classify(unspecified)
        equal(inactive.state, "unknown", "a bare promotion heading has no current route")
        for _, id in ipairs(reviewedIDs) do
            local mount = assert(atlas.mountByID(id))
            local info = atlas.legacySources[id]
            local body = locale == "enUS" and (info.englishHistory or info.englishPromotionNote)
                or info.history or info.promotionNote
            local route = atlas.mountSourceChoices(mount)[1].classification
            equal(route.state, uncertain[id] and "unknown" or "unavailable", "reviewed promotion status " .. id)
            equal(route.key, "promotion", "the closed offer keeps its source filter " .. id)
            assert(not mount.unavailable and body and body ~= "")
            equal(atlas.ui.compactSourceBody(mount.journalSource, route), body, "the promotion is explained on the card " .. id)
            if info.history then equal(atlas.ui.sourceHistory(mount), body, "history is available with other routes " .. id) end
        end
        local hawk = atlas.mountByID(2914)
        local review = hawk.sourceReview
        local snapshot = { byID = { [2914] = false, [1946] = false } }
        local hidden = atlas.hiddenUnavailableMounts(snapshot)
        assert(hidden[2914] and not hidden[1946] and hidden.count == 1, "hide only the confirmed closed promotion")
        snapshot.byID[2914] = true
        equal(atlas.hiddenUnavailableMounts(snapshot).count, 0, "collected mounts stay visible")
        snapshot.byID[2914] = nil
        equal(atlas.hiddenUnavailableMounts(snapshot).count, 0, "wait for ownership before hiding")
        snapshot.byID[2914] = false
        equal(classify({ kind = "Акция", spell = review.spell + 1, sourceReview = review,
            journalSource = title }).state, "unknown", "a different spell cannot inherit a closed promotion")
        equal(classify({ kind = "Акция", spell = review.spell, sourceReview = review,
            journalSource = title .. ": New offer" }).state, "current", "a named replacement supersedes a closed giveaway")
        for _, id in ipairs({959, 960, 2984}) do
            local info = atlas.legacySources[id]
            local mount = { id = id, kind = "Акция", spell = info.spell, sourceReview = info,
                journalSource = id == 2984 and title .. ": BlizzCon 2026" or "Blizzcon 2017" }
            equal(classify(mount).state, "unavailable", "closed BlizzCon bundle " .. id)
            mount.journalSource = title .. ": New offer"
            equal(classify(mount).state, "current", "a newer event has independent availability " .. id)
        end
        local function regionalReturns(expected)
            for _, id in ipairs({2199, 2203}) do
                local info = atlas.legacySources[id]
                equal(classify({ id = id, kind = "Акция", spell = info.spell, sourceReview = info,
                    journalSource = title }).state, expected, "regional promotion return " .. id)
            end
        end
        regionalReturns("unavailable")
        local noReview = classify({ kind = "Акция", journalSourceRaw = title })
        equal(atlas.ui.compactSourceBody(title, noReview), atlas.L("SOURCE_SOURCE_UNKNOWN"), "an unreviewed heading has no method")
        atlas.tradingPostOffer = function() return { bonus = true } end
        local replacement = atlas.mountSourceChoices(hawk)
        equal(#replacement, 1, "a live offer replaces the closed promotion")
        equal(replacement[1].classification.state, "current", "a new offer unlocks the hawk")
        equal(atlas.hiddenUnavailableMounts(snapshot).count, 0, "active alternatives restore hidden mounts")
        local active = atlas.mountSourceChoices(unspecified)
        equal(#active, 1, "the current bonus takes the place of an empty promotion heading")
        equal(active[1].classification.key, "progress", "show the traveler's log reward as the primary route")
        atlas.tradingPostOffer = originalOffer
        local confirmed = atlas.mountByID(1513)
        equal(classify(confirmed).state, "current", "verified Hearthstone reward remains available")
        assert(confirmed.journalSourceOverride:find("Hearthstone", 1, true))
        GetCurrentRegion = function() return 5 end
        regionalReturns("unknown")
        for id in pairs(regional) do atlas.mountByID(id).indexed = false end
        atlas.syncJournal()
        for id in pairs(regional) do
            local mount = atlas.mountByID(id)
            local choice = atlas.mountSourceChoices(mount)[1]
            equal(choice.classification.key, "purchase", "mainland China store or player trade " .. id)
            equal(choice.classification.state, "current", "the regional purchase remains open " .. id)
            local details = atlas.journalSourceDetails[id]
            equal(mount.journalSourceOverride, locale == "enUS" and details.englishSource or details.source,
                "mainland China buying instructions in the active locale " .. id)
        end
        atlas.tradingPostOffer = function() return { bonus = true } end
        equal(#atlas.mountSourceChoices(atlas.mountByID(2612)), 2, "a live offer coexists with the regional shop")
        atlas.tradingPostOffer = originalOffer
    end
    GetCurrentRegion = originalRegion
    entries[440].source, entries[454].spell = "Quest: New reward", 171848
    atlas.mountByID(440).indexed = false
    atlas.syncJournal()
    equal(atlas.mountByID(440).kind, "Квест", "a later journal source supersedes the retired program")
    assert(atlas.mountByID(454).kind ~= "Торговая лавка", "a new spell cannot inherit the old store rotation")
    language = "ruRU"
end
print("passed: journal caching, acquisition and availability updates, source filters, class alternatives, conditional rewards and respawn routes")

do
    local mounts, collection, locale = atlas.mounts, atlas.collection, language
    atlas.mounts = {
        { id = 9906, name = "Ёж", english = "Moose" },
        { id = 9904, name = "Бык", english = "Yak" },
        { id = 9903, name = "Дракон", english = "Dragon" },
        { id = 9902, name = "еж", english = "Moose" },
        { id = 9901, name = "Аист", english = "Stork" },
        { id = 9905, name = "Волк", english = "Wolf" },
    }
    local function order(list, expected, scenario)
        local ids = {}
        for i, mount in ipairs(list) do ids[i] = mount.id end
        equal(table.concat(ids, ","), expected, scenario)
    end

    language = "ruRU"
    atlas.collection = nil
    order(atlas.sortedCatalogMounts(), "9901,9904,9905,9903,9902,9906", "unpublished ownership sorts by name")
    atlas.collection = { byID = { [9906] = false, [9904] = true, [9903] = "unknown", [9902] = false, [9905] = true } }
    local missing = atlas.sortedCatalogMounts()
    order(missing, "9902,9906,9904,9905,9901,9903", "uncollected, collected and unknown groups use name then mount ID")
    equal(atlas.sortedCatalogMounts("unsupported"), missing, "invalid mode uses the cached default")
    order(atlas.sortedCatalogMounts("collected"), "9904,9905,9902,9906,9901,9903", "collected mounts can appear first")
    order(atlas.sortedCatalogMounts("name"), "9901,9904,9905,9903,9902,9906", "name sorting ignores ownership")
    order(atlas.sortedCatalogMounts("name", true), "9902,9906,9903,9905,9904,9901", "reverse localized names")
    order(atlas.sortedCatalogMounts("missing", true), "9902,9906,9905,9904,9903,9901", "reverse names preserve ownership groups")
    equal(atlas.sortedCatalogMounts("missing"), missing, "switching modes preserves cached orders")
    local favorites = { [9904] = true, [9905] = true }
    local favoriteOrder = atlas.sortedCatalogMounts("missing", false, favorites)
    order(favoriteOrder, "9904,9905,9902,9906,9901,9903", "favorites lead even when missing mounts are sorted first")
    order(atlas.sortedCatalogMounts("name", true, favorites), "9905,9904,9902,9906,9903,9901",
        "reverse names within favorites and other mounts independently")
    equal(atlas.sortedCatalogMounts("missing", false, favorites), favoriteOrder, "search and filters reuse the favorite order")
    equal(atlas.sortedCatalogMounts("missing"), missing, "a shared catalog keeps its own order without local favorites")

    local originalChances = atlas.catalogDropChances
    local odds = { [9906] = { .02, .25 }, [9904] = { .01, .80 }, [9901] = { .10, 0 },
        [9903] = { .02, nil }, [9902] = { nil, .25 } }
    local reads = 0
    atlas.catalogDropChances = function(mount)
        reads = reads + 1
        local score = odds[mount.id]
        if score then return score[1], score[2] end
    end
    local perRoll = atlas.sortedCatalogMounts("dropChance")
    order(perRoll, "9901,9903,9906,9904,9905,9902", "single drop rate, then localized name for ties and unknowns")
    order(atlas.sortedCatalogMounts("attemptChance"), "9904,9902,9906,9901,9905,9903",
        "cumulative chance sorts descending, with known zero before unknown")
    equal(reads, 12, "each sort reads a mount once outside the comparator")
    atlas.sortedCatalogMounts("attemptChance")
    equal(reads, 12, "filtering and searching reuse the cached order")
    order(atlas.sortedCatalogMounts("dropChance", true), "9904,9903,9906,9901,9905,9902", "ascending drop rates keep unknowns last")
    order(atlas.sortedCatalogMounts("attemptChance", true), "9901,9902,9906,9904,9905,9903", "known zero precedes positive chances")
    odds[9901][2] = .90
    atlas.invalidateCatalogAttemptOrder()
    order(atlas.sortedCatalogMounts("attemptChance"), "9901,9904,9902,9906,9905,9903", "new attempts change the order")
    order(atlas.sortedCatalogMounts("attemptChance", true), "9902,9906,9904,9901,9905,9903", "new attempts refresh both directions")
    equal(atlas.sortedCatalogMounts("dropChance"), perRoll, "new attempts preserve per-roll odds")
    local chanceReads = reads
    order(atlas.sortedCatalogMounts("dropChance", false, favorites), "9904,9905,9901,9903,9906,9902",
        "favorites retain the chosen chance ordering, including unknown chances")
    order(atlas.sortedCatalogMounts("dropChance", true, { [9905] = true }), "9905,9904,9903,9906,9901,9902",
        "removing a favorite returns it to its ordinary position")
    equal(reads, chanceReads, "favorite changes reuse the existing chance orders")
    atlas.catalogDropChances = originalChances

    language = "enUS"
    order(atlas.sortedCatalogMounts("name"), "9903,9902,9906,9901,9905,9904", "changing locale uses English display names")
    atlas.collection.byID[9902] = true
    atlas.collection = { byID = atlas.collection.byID }
    order(atlas.sortedCatalogMounts(), "9906,9902,9905,9904,9903,9901", "publication refreshes ordering even when ownership table is reused")
    order(atlas.mounts, "9906,9904,9903,9902,9901,9905", "sorting preserves the catalog array")
    atlas.mounts, atlas.collection, language = mounts, collection, locale
    print("passed: catalog order, locale and ownership snapshot caching")
end

do
    local probe = dofile("tools/test_locale_fixture.lua")({ ui = {} })
    local mount, other = { id = 101 }, { id = 202 }
    local displayed = { mount.id, other.id }
    local favorites = { [mount.id] = false, [other.id] = false }
    local ownership = { [mount.id] = true, [other.id] = false }
    local visible, usable, canFavorite, combat = true, true, true, false
    local favoriteWrites, summoned = 0, {}
    local favoriteUpdates = 0
    probe.onMountFavoritesChanged = function() favoriteUpdates = favoriteUpdates + 1 end
    local row = { item = mount, IsVisible = function() return visible end }
    local buttons
    local function filterWrite() error("mount actions must preserve native journal filters") end
    local env = setmetatable({
        InCombatLockdown = function() return combat end,
        BATTLE_PET_FAVORITE = "Set Favorite",
        BATTLE_PET_UNFAVORITE = "Remove Favorite",
        MenuUtil = { CreateContextMenu = function(owner, build)
            equal(owner, row, "menu belongs to its catalog row")
            buttons = {}
            build(owner, { CreateButton = function(_, label, click)
                local button = { click = click, SetEnabled = function(self, enabled) self.enabled = enabled end }
                buttons[label] = button
                return button
            end })
        end },
        C_MountJournal = {
            GetMountInfoByID = function(id)
                return nil, nil, nil, nil, true, nil, favorites[id], nil, nil, nil, ownership[id]
            end,
            GetMountUsabilityByID = function() return usable end,
            SummonByID = function(id) summoned[#summoned + 1] = id end,
            GetNumDisplayedMounts = function() return #displayed end,
            GetDisplayedMountID = function(index) return displayed[index] end,
            GetIsFavorite = function(index) return favorites[displayed[index]], canFavorite end,
            SetIsFavorite = function(index, favorite)
                favorites[displayed[index]] = favorite
                favoriteWrites = favoriteWrites + 1
            end,
            SetSearch = filterWrite,
            SetCollectedFilterSetting = filterWrite,
            SetSourceFilter = filterWrite,
            SetAllSourceFilters = filterWrite,
            SetTypeFilter = filterWrite,
            SetAllTypeFilters = filterWrite,
        },
    }, { __index = _G })
    setfenv(assert(loadfile("UI/CollectedState.lua")), env)("PawAtlas", probe)
    local ui = probe.ui
    local noFavorites = ui.catalogFavorites(ownership)
    equal(next(noFavorites), nil, "collection with no native favorites")
    local function open(item)
        row.item, buttons = item, nil
        ui.openMountMenu(row)
        return buttons
    end

    equal(ui.mountFavorite(other.id), nil, "uncollected mount has no favorite status")
    equal(open(other), nil, "uncollected mount has no action menu")
    equal(open({ id = 303 }), nil, "pending journal ownership has no action menu")
    equal(ui.mountFavorite(mount.id), false, "collected mount starts without a favorite")
    open(mount)
    local addFavorite, summon = assert(buttons[env.BATTLE_PET_FAVORITE]), assert(buttons["Призвать"])
    equal(addFavorite.enabled, true, "eligible mount can be favorited")
    equal(summon.enabled, true, "usable mount can be summoned")

    combat = true
    summon.click()
    equal(#summoned, 0, "combat after opening prevents a summon")
    combat, usable = false, false
    summon.click()
    equal(#summoned, 0, "changed usability prevents a summon")
    usable = true
    row.item = other
    summon.click()
    addFavorite.click()
    row.item, visible = mount, false
    summon.click()
    addFavorite.click()
    row.item, visible, ownership[mount.id] = mount, true, nil
    summon.click()
    addFavorite.click()
    equal(#summoned, 0, "stale menu cannot summon from a recycled or hidden row or pending mount")
    equal(favoriteWrites, 0, "stale menu cannot change a favorite from a recycled or hidden row or pending mount")

    ownership[mount.id], ownership[other.id] = true, true
    open(mount)
    addFavorite, summon = buttons[env.BATTLE_PET_FAVORITE], buttons["Призвать"]
    canFavorite = false
    addFavorite.click()
    equal(favoriteWrites, 0, "favorite permission is checked again at click")
    canFavorite = true
    displayed = { other.id, mount.id }
    addFavorite.click()
    equal(ui.mountFavorite(mount.id), true, "favorite targets the original mount after journal reordering")
    equal(favorites[other.id], false, "the mount at the old display index stays unfavorited")
    equal(favoriteWrites, 1, "one favorite update is sent to the journal")
    equal(favoriteUpdates, 1, "only a successful menu action tells the catalog to check favorites")
    local marked = ui.catalogFavorites(ownership, noFavorites)
    equal(marked[mount.id], true, "native menu updates the catalog favorite by mount ID")
    equal(ui.catalogFavorites(ownership, marked), marked, "unchanged native search events preserve the catalog order")
    summon.click()
    equal(summoned[1], mount.id, "summoning uses mount ID")

    open(mount)
    local removeFavorite = assert(buttons[env.BATTLE_PET_UNFAVORITE])
    displayed = { other.id }
    removeFavorite.click()
    equal(favoriteWrites, 1, "a mount removed from the journal results cannot change favorites")
    open(mount)
    equal(buttons[env.BATTLE_PET_UNFAVORITE].enabled, false, "a filtered-out mount cannot change favorites")
    displayed = { other.id, mount.id }
    open(mount)
    buttons[env.BATTLE_PET_UNFAVORITE].click()
    equal(ui.mountFavorite(mount.id), false, "favorite can be removed through the native journal")
    favorites[other.id] = true
    local swapped = ui.catalogFavorites(ownership, marked)
    equal(swapped[mount.id], nil, "removing a favorite clears its position")
    equal(swapped[other.id], true, "a different favorite is detected even if the total is unchanged")
    ownership[other.id] = false
    equal(next(ui.catalogFavorites(ownership, swapped)), nil, "an uncollected mount cannot stay pinned")
    print("passed: mount menu ownership, stale actions, summon restrictions, native favorites and journal filters")
end
