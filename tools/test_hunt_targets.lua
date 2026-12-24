-- Run from PawAtlas: lua5.1 tools/test_hunt_targets.lua
assert(_VERSION == "Lua 5.1")
local fixture = dofile("tools/test_locale_fixture.lua")
for _, locale in ipairs({ "ruRU", "enUS" }) do
    local atlas = fixture({ getLocale = function() return locale end })
    for _, file in ipairs({ "Data/Rares", "Data/Respawns", "Data/JournalData", "Data/ReferenceNames",
        "Data/QuestSources", "Data/LootSources", "Data/Mounts", "Core/HuntTargets" }) do
        assert(loadfile(file .. ".lua"))("PawAtlas", atlas)
    end
    local env = setmetatable({
        CreateFrame = function() return { RegisterEvent = function() end, SetScript = function() end } end,
    }, { __index = _G })
    setfenv(assert(loadfile("Core/CatalogSearch.lua")), env)("PawAtlas", atlas)
    local target, search = atlas.huntTarget, atlas.findHuntTargets
    local all, names, mounts = atlas.huntTargets(), {}, {}
    local previous, found, manual, count = "", 0, 0, 0
    assert(#search("  ") == #all)
    for _, row in ipairs(all) do
        local key = atlas.searchKey(row.name)
        assert(key > previous and not names[key], "ambiguous or unordered name: " .. row.name)
        names[key], previous = row.id, key
        assert(target(row.id) == row and row.mountID == row.mountIDs[1])
        assert(row.event == "kill" or row.event == "found" or row.event == "victory" and row.id == 60933)
        if row.event == "found" then found = found + 1 end
        if row.manualOnly then
            manual = manual + 1
            local pair = assert(atlas.referenceNames.object[row.id])
            assert(row.name == pair[locale == "ruRU" and 1 or 2], "world object name differs from guide")
        end
        for i, id in ipairs(row.mountIDs) do
            assert(atlas.englishNames[id] and atlas.russianSearchNames[id])
            assert(i == 1 or row.mountIDs[i - 1] < id, "duplicate or unstable mount choice")
            if not mounts[id] then count, mounts[id] = count + 1, true end
        end
    end
    for _, rare in ipairs(atlas.rares) do
        for _, npc in ipairs(rare.npcs) do
            if npc ~= 205490 and npc ~= 208029 then
                local row = assert(target(npc), "missing rare " .. npc)
                local linked = false
                for _, id in ipairs(row.mountIDs) do if id == rare.id then linked = true end end
                assert(linked, "missing card for " .. npc)
            end
        end
    end
    for _, id in ipairs({ 205490, 208029, 128682, 160708, 239581, 263617, 242358 }) do
        assert(not target(id), "unexpected event boss, instance, common mob or quest giver " .. id)
    end
    for _, boss in ipairs({
        { 60491, 473, "Ша Злости", "Sha of Anger", 379 },
        { 62346, 515, "Галеон", "Galleon", 376 },
        { 69099, 542, "Налак", "Nalak", 504 },
        { 69161, 533, "Ундаста", "Oondasta", 507 },
        { 83746, 634, "Рухмар", "Rukhmar", 542 },
        { 138794, 1250, "Дюнный пожиратель Краулок", "Dunegorger Kraulok", 864 },
    }) do
        local npc, mount, ru, en, mapID = unpack(boss)
        local row = assert(target(npc), "missing world boss " .. npc)
        assert(row.event == "kill" and not row.manualOnly, "world boss must be an automatic kill")
        assert(row.mapID == mapID, "incorrect world boss map " .. npc)
        local linked = false
        for _, id in ipairs(row.mountIDs) do if id == mount then linked = true end end
        assert(linked, "missing world boss mount " .. mount)
        assert(search("npc:" .. npc)[1] == row and search("mount:" .. mount)[1] == row)
        local function containsTarget(results)
            for _, result in ipairs(results) do if result == row then return true end end
        end
        assert(containsTarget(search(ru)) and containsTarget(search(en)), "world boss names must work in both locales")
        assert(row.name == (locale == "ruRU" and ru or en), "world boss display name " .. npc)
    end
    do
        local group = assert(target(60933))
        assert(group.event == "victory" and group.mountID == 1426 and group.mapID == 1533)
        assert(atlas.huntTargetName(group) == (locale == "ruRU" and "Совет Перерождённых" or "Ascended Council"))
        assert(atlas.huntEventName(group) == (locale == "ruRU" and "Победа" or "Victory"))
        local function onlyGroup(query)
            local rows = search(query)
            assert(#rows == 1 and rows[1] == group, "expected only the council for " .. query)
        end
        for _, query in ipairs({ "небогрив", "Ascended Skymane", "Совет Перерождённых", "Ascended Council", "mount:1426" }) do
            onlyGroup(query)
        end
        for id = 170832, 170836 do
            assert(group.members[id] and target(id).group == group and target(id).event == "kill")
            onlyGroup("npc:" .. id)
            onlyGroup(tostring(id))
            for _, name in ipairs(atlas.sourceNpcNames[id]) do onlyGroup(name) end
        end
        assert(#search("npc:60933") == 0 and #search("mount:1437") == 6 and #search("mount:1229") == 2)
    end
    assert(target(32491).mountID == target(32630).mountID and target(32630).event == "kill")
    assert(target(50062).mountID == target(3868).mountID and target(3868).mapID == 207)
    assert(target(50409).name == (locale == "ruRU" and "Настоящая фигурка верблюда" or "Real Camel Figurine"))
    assert(target(50410).name == (locale == "ruRU" and "Ложная фигурка верблюда" or "Fake Camel Figurine"))
    assert(target(50410).event == "found" and target(50409).event == "found" and target(50245).event == "kill")
    assert(target(65090).event == "found" and target(148790).event == "found")
    do
        local title = locale == "ruRU" and "Испуганный кодо" or "Frightened Kodo"
        local oldLookup, oldName, oldNPC = atlas.mountByID, atlas.displayMountName, atlas.sourceNpcLabel
        atlas.mountByID = function(id) if id == 1201 then return { journalName = title } end end
        atlas.displayMountName = function(mount) return mount.journalName end
        atlas.sourceNpcLabel = function(id, fallback) assert(id == 148790); return fallback end
        assert(atlas.huntTargetName(target(148790)) == title, "matching names use the mount journal's spelling")
        atlas.sourceNpcLabel = function() return "Distinct creature" end
        assert(atlas.huntTargetName(target(148790)) == "Distinct creature")
        assert(search("Distinct creature")[1] == target(148790), "a displayed client name must be searchable")
        assert(atlas.huntTargetName(target(50410)) == target(50410).name, "keep the figurine's result label")
        atlas.mountByID, atlas.displayMountName, atlas.sourceNpcLabel = oldLookup, oldName, oldNPC
    end
    assert(target(239828).manualOnly and target(251168).manualOnly and manual == 2)
    assert(#search("СТРАННАЯ ФИГУРКА") == 2 and #search("Mysterious Camel Figurine") == 2)
    assert(#search("Арахноид-пожинатель") == 2 and #search("Zandalari Warbringer") == 3)
    assert(search("Фабий")[1] == target(65090) and search("Fabious")[1] == target(65090))
    assert(search("npc:32630")[1] == target(32630) and search("#50410")[1] == target(50410))
    assert(search("object:239828")[1] == target(239828) and #search("npc:239828") == 0)
    assert(#search("mount:622") == 4 and #search("Armored Razorback") == 4 and #search("Тундровый") > 0)
    assert(#search("Time-Lost Proto-Drake") == 2 and #search("Затерянный во времени") == 2)
    do
        local oldLookup = atlas.mountByID
        local cards = { [265] = { spell = 60002 }, [682] = { spell = 179478 } }
        atlas.mountByID = function(id) return cards[id] end
        assert(#search("spell:60002") == 2 and #search("60002") == 2 and #search("mount:265") == 2)
        assert(#search("mount:60002") == 0 and #search("spell:265") == 0 and #search("spell:32630") == 0)
        assert(#search("|cffa335ee|Hmount:60002:0|h[Mount]|h|r") == 2)
        assert(search("|Hspell:179478|h[Spell]|h")[1] == target(239828))
        assert(search("|Hunit:Creature-0-0-0-0-32630-00000001|h[Creature]|h")[1] == target(32630))
        assert(search("|Hpawatlasobject:239828|h[Object]|h")[1] == target(239828))
        assert(#search("|Hitem:60002|h[Time-Lost Proto-Drake]|h") == 0)
        atlas.mountByID = oldLookup
    end
    do
        local oldLookup = atlas.mountByID
        env.C_MountJournal = { GetMountInfoByID = function(id) return atlas.englishNames[id] end }
        for _, file in ipairs({ "Core/SourceDetails", "UI/Theme", "UI/HuntJournal" }) do
            setfenv(assert(loadfile(file .. ".lua")), env)("PawAtlas", atlas)
        end
        local entries = {
            { id = 32491, guid = "Player-1", at = 91723, warMode = false, chromie = true },
            { id = 32491, guid = "Player-1", at = 91723, warMode = false, chromie = true },
            { id = 32491, guid = "Player-1", at = 5000, warMode = false, chromie = true, manual = true },
            { id = 32491, guid = "Player-1", at = 4000, warMode = true, chromie = true },
            { id = 32491, guid = "Player-1", at = 3500, warMode = false, chromie = false },
            { id = 32630, guid = "Player-1", at = 3000, warMode = false, chromie = true },
            { id = 32491, at = 2000, chromie = true }, { id = 32491, at = 1000, chromie = true },
            { id = 32491, guid = "Player-2", at = 100, warMode = false, chromie = true, sighted = true },
        }
        local previous = atlas.ui.huntPreviousEntries(entries)
        assert(previous[entries[1]] == entries[2] and previous[entries[2]] == entries[9])
        for i = 3, #entries do assert(not previous[entries[i]], "unexpected interval for row " .. i) end
        for _, entry in ipairs(entries) do assert(entry.previous == nil, "display data must not be persisted") end
        assert(atlas.huntEventName(target(32491), entries[9]) == (locale == "ruRU" and "Обнаружен" or "Sighted"))
        assert(atlas.ui.huntInterval(0) == (locale == "ruRU" and "0 с" or "0s"))
        assert(atlas.ui.huntInterval(5220) == (locale == "ruRU" and "1 ч 27 мин" or "1 hr 27 min"))
        assert(atlas.ui.huntInterval(86400 + 5223) == (locale == "ruRU" and "1 д 1 ч 27 мин 3 с" or "1d 1 hr 27 min 3s"))
        for id in pairs(mounts) do
            local mount = { id=id, journalName=(locale == "ruRU" and atlas.russianSearchNames or atlas.englishNames)[id] }
            atlas.mountByID = function() return mount end
            local color = atlas.mountDisplayQuality(id)
            assert(atlas.ui.huntMountName(id) == atlas.qualityText(atlas.ui.inlineName(mount.journalName), color))
            atlas.mountByID = function() end
            assert(atlas.ui.huntMountName(id) == atlas.qualityText(atlas.ui.inlineName(atlas.englishNames[id]), color))
        end
        atlas.mountByID = oldLookup
    end
    if locale == "ruRU" then
        -- JournalIndex keeps the native name instead of the Russian index on ruRU.
        atlas.russianSearchNames = nil
        atlas.mountByID = function(id) if id == 393 then return { journalName = "Светящийся дракон" } end end
        assert(#search("Светящийся дракон") == 2 and #search("Phosphorescent Stone Drake") == 2)
    end
    print(("Hunt targets %s: %d targets, %d mounts, %d finds (%d manual only)"):format(locale, #all, count, found, manual))
end
