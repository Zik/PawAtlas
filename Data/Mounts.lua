local _, atlas = ...

-- Historical mounts with a verified identity and no acquisition route.
atlas.uniqueMounts = {
    -- Amara's account: https://www.reddit.com/r/wow/comments/ju95lk/comment/gcbs7ii/
    [32] = {
        spell = 10790, name = "Тигр", englishName = "Bengal Tiger",
        expansion = "Classic", icon = "Interface\\Icons\\Ability_Mount_JungleTiger",
        state = "unavailable", unique = true, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"),
        history = atlas.localizedField("CATALOG_HISTORY_BLIZZARD_GIFTED_THIS_TIGER_TO_AMARA_THROUGH"), englishHistory = atlas.localeText("enUS", "CATALOG_HISTORY_BLIZZARD_GIFTED_THIS_TIGER_TO_AMARA_THROUGH"),
    },
    -- Historical Blizzard mount ID: https://www.warcraftmounts.com/mounts/fluorescentgreenmechanostrider.php
    -- Narshe's mount in Retail: https://warcraft.wiki.gg/wiki/Fluorescent_Green_Mechanostrider
    [61] = {
        spell = 17458, name = "Флюоресцирующий зеленый механодолгоног", englishName = "Fluorescent Green Mechanostrider",
        expansion = "Classic", icon = "Interface\\Icons\\Ability_Mount_Mechastrider",
        state = "unavailable", unique = true, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"),
        history = atlas.localizedField("CATALOG_HISTORY_A_GAME_MASTER_MISTAKENLY_GAVE_THIS_MOUNT"), englishHistory = atlas.localeText("enUS", "CATALOG_HISTORY_A_GAME_MASTER_MISTAKENLY_GAVE_THIS_MOUNT"),
    },
}

-- Rarity, DB/Mounts/TheBurningCrusade.lua. Odds are per eligible loot attempt.
atlas.mounts = {
    { id = 183, name = "Пепел Ал'ара", english = "Ashes of Al'ar", boss = "Кель'тас Солнечный Скиталец",
      expansion = "BurningCrusade", journalInstance = 749, journalEncounter = 1576,
      place = "Крепость Бурь · Око", kind = "Рейд", odds = 100, art = "Phoenix", encounter = 733, map = 550, difficulties = { [4] = true } },
    { id = 185, name = "Повелитель воронов", english = "Raven Lord", boss = "Анзу",
      expansion = "BurningCrusade", journalInstance = 252, journalEncounter = 542,
      place = "Сетеккские залы · героический", kind = "Подземелье", odds = 67, art = "Raven", encounter = 1904, map = 556, difficulties = { [2] = true } },
    { id = 168, name = "Огненный боевой конь", english = "Fiery Warhorse", boss = "Ловчий Аттумен",
      expansion = "BurningCrusade", journalInstance = 745, journalEncounter = 1553,
      place = "Каражан · рейд", kind = "Рейд", odds = 100, art = "Steed", encounter = 652, map = 532, difficulties = { [3] = true } },
}

-- Reviewed instanced raid bosses in Rarity CE v0.3.1; zone names from
-- Blizzard Mount.db2 12.1.5.70688 (ruRU/enUS). Shared raid/dungeon names
-- such as Karazhan and Zul'Gurub are deliberately absent from zone matching.
atlas.raidMounts = { [478] = true, [954] = true, [3030] = true }
atlas.raidZones = {
    "Амирдрассил, Надежда Сна", "Анторус, Пылающий Трон", "Битва за Дазар'алор",
    "Гробница Предвечных", "Гробница Саргераса", "Душа Дракона",
    "Литейная клана Черной горы", "Логово Ониксии", "Манагорн Омега", "Марш на Кель'Данас",
    "Неруб'арский дворец", "Ни'алота, Пробуждающийся Город", "Огненные Просторы",
    "Око (Крепость Бурь)", "Око Вечности", "Осада Оргриммара", "Освобождение Нижней Шахты",
    "Престол Гроз", "Святилище Господства", "Трон Четырех Ветров", "Ульдуар", "Хранилище Аркавона",
    "Цитадель Адского Пламени", "Цитадель Ледяной Короны", "Цитадель Ночи",
    "Amirdrassil, the Dream's Hope", "Antorus, the Burning Throne", "Battle of Dazar'alor",
    "Blackrock Foundry", "Dragon Soul", "Eye of Eternity", "Firelands", "Hellfire Citadel",
    "Icecrown Citadel", "Liberation of Undermine", "Manaforge Omega", "March on Quel'Danas",
    "Nerub-ar Palace", "Ny'alotha, the Waking City", "Onyxia's Lair", "Sanctum of Domination",
    "Sepulcher of the First Ones", "Siege of Orgrimmar", "The Eye, Tempest Keep", "The Nighthold",
    "Throne of the Four Winds", "Throne of Thunder", "Tomb of Sargeras", "Ulduar", "Ula'tek", "Vault of Archavon",
}

atlas.lootByNPC = {}
for _, mount in ipairs(atlas.rares) do
    mount.boss = mount.locations[1].boss
    mount.place = mount.locations[1].place
    mount.kind = mount.quest and "Квест" or "Рарка"
    if mount.id == 561 then mount.art = "Serpent" end
    for _, npc in ipairs(mount.npcs) do
        local targets = atlas.lootByNPC[npc] or {}
        targets[#targets + 1] = mount
        atlas.lootByNPC[npc] = targets
    end
    atlas.mounts[#atlas.mounts + 1] = mount
end
local lowercase = {}
for byte = string.byte("A"), string.byte("Z") do
    lowercase[string.char(byte)] = string.char(byte + 32)
end
local upper = "АБВГДЕЁЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯ"
local lower = "абвгдеёжзийклмнопрстуфхцчшщъыьэюя"
for i = 1, #upper, 2 do
    lowercase[upper:sub(i, i + 1)] = lower:sub(i, i + 1)
end

-- Locale-dependent string.lower can change individual bytes of UTF-8 letters.
function atlas.searchKey(text)
    return (text:gsub("[A-Z]", lowercase):gsub("[\208\209][\128-\191]", lowercase)
        :gsub("’", ""):gsub("'", ""):gsub("ё", "е"):match("^%s*(.-)%s*$"))
end

local expansionNames, expansionWords = {}, {}
local function indexExpansionName(name, id)
    local key = atlas.searchKey(name)
    expansionNames[key] = id
    for word in key:gmatch("%S+") do
        expansionWords[word] = expansionWords[word] or {}
        expansionWords[word][id] = true
    end
end
for _, expansion in ipairs(atlas.expansions or {}) do
    indexExpansionName(expansion.name, expansion.id)
    indexExpansionName(expansion.id, expansion.id)
    for _, alias in ipairs(expansion.aliases or {}) do indexExpansionName(alias, expansion.id) end
end

local function searchID(word)
    local raw = word:match("^#?(%d+)$")
    if raw then return tonumber(raw) end
    local kind, id = word:match("^([a-z]+):(%d+)$")
    if kind then return tonumber(id), kind end
end

local function catalogTerms(key)
    if not key or key == "" then return end
    local terms = {}
    for word in key:gmatch("%S+") do
        local id, kind = searchID(word)
        if id then
            -- A number can be a whole word in a mount name (Rocket Shredder 9001).
            local numberWord = word:match("^%d+$") and not key:find("[:#]") and key:find("[^%d%s]")
                and "%f[^%s%z]" .. word .. "%f[%s%z]"
            -- Reject unrelated IDs before scanning long localized names.
            table.insert(terms, 1, { id = id, kind = kind, numberWord = numberWord, raw = word })
        else
            local categories = {}
            -- Count UTF-8 characters, so short Russian and English input behaves alike.
            local _, length = word:gsub("[^\128-\191]", "")
            local allowPrefix = length >= 3 or key ~= word
            if allowPrefix or expansionNames[word] then
                for indexed, ids in pairs(expansionWords) do
                    if indexed == word or (allowPrefix and indexed:sub(1, #word) == word) then
                        for expansion in pairs(ids) do categories[expansion] = true end
                    end
                end
            end
            terms[#terms + 1] = { word = word, categories = next(categories) and categories }
        end
    end
    return terms
end

local keyboard = {}
local englishKeys = "qwertyuiop[]asdfghjkl;'zxcvbnm,.`"
local russianKeys = "йцукенгшщзхъфывапролджэячсмитьбюё"
for i = 1, #englishKeys do keyboard[englishKeys:sub(i, i)] = russianKeys:sub(i * 2 - 1, i * 2) end
for key, value in pairs({ ["{"] = "х", ["}"] = "ъ", [":"] = "ж", ['"'] = "э",
    ["<"] = "б", [">"] = "ю", ["~"] = "ё", ["/"] = ".", ["?"] = "," }) do keyboard[key] = value end

function atlas.searchQuery(text)
    local input = atlas.catalogSearchText and atlas.catalogSearchText(text) or text
    local query = { text = text, key = atlas.searchKey(input):gsub("%s+", " ") }
    -- Keep single-letter, numeric and already-Cyrillic queries literal. The
    -- alternate is a keyboard layout, not a transliteration or typo correction.
    if not query.key:find("[\208\209][\128-\191]") and query.key:find("[a-z]") then
        local letters = 0
        local alternative = query.key:gsub("%S+", function(word)
            if searchID(word) then return word end
            local _, count = word:gsub("[a-z]", "")
            letters = letters + count
            return (word:gsub(".", keyboard))
        end)
        if letters >= 2 and alternative ~= query.key then query.layout = atlas.searchKey(alternative) end
    end
    query.expansion = expansionNames[query.key] or expansionNames[query.layout]
    if not query.expansion then
        query.terms = catalogTerms(query.key)
        query.layoutTerms = catalogTerms(query.layout)
        query.plain = query.terms and #query.terms == 1 and not query.terms[1].id
            and not query.terms[1].categories and not (query.layoutTerms and query.layoutTerms[1].categories)
    end
    return query
end

function atlas.matchesSearch(key, query)
    return key:find(query.key, 1, true) ~= nil
        or (query.layout ~= nil and key:find(query.layout, 1, true) ~= nil)
end

function atlas.hasCatalogReference(row, id, kind)
    local value = row[id]
    return value and (not kind or value == kind or type(value) == "table" and value[kind])
end

local function numberInTitle(name, term)
    return name and name:find(term.raw, 1, true) and name:find(term.numberWord)
end

local function matchesCatalogTerms(mount, category, terms)
    local extra = mount.catalogSearch
    for _, term in ipairs(terms) do
        if term.id then
            -- IDs never match text, prices, coordinates or part of a longer ID.
            if not ((not term.kind or term.kind == "mount") and mount.id == term.id
                or (not term.kind or term.kind == "spell") and mount.spell == term.id
                or extra and atlas.hasCatalogReference(extra, term.id, term.kind)
                or term.numberWord and (numberInTitle(mount.journalName or mount.name, term)
                    or numberInTitle(mount.english, term)
                    or numberInTitle(atlas.russianSearchNames and atlas.russianSearchNames[mount.id], term))) then return false end
        elseif not (term.categories and term.categories[category]) and not mount.key:find(term.word, 1, true) then
            return false
        end
    end
    return true
end

function atlas.matchesMountSearch(mount, query)
    if query.mountIDs then return query.mountIDs[mount.id] == true end
    if query.key == "" then return true end
    if query.plain then return atlas.matchesSearch(mount.key, query) end
    local category = atlas.collectionCategory(mount)
    if query.expansion then
        -- A localized mount name can also be the name of an expansion (Midnight).
        return category == query.expansion or (mount.catalogSearch and mount.catalogSearch.title
            or atlas.searchKey(mount.journalName or mount.name or "")) == query.key
    end
    local numbered = mount.catalogSearch and mount.catalogSearch.numberedNames
    if numbered and query.terms and query.terms[1].numberWord
        and (numbered[query.key] or numbered[query.layout]) then return true end
    return matchesCatalogTerms(mount, category, query.terms)
        or (query.layoutTerms ~= nil and matchesCatalogTerms(mount, category, query.layoutTerms))
end
for _, mount in ipairs(atlas.mounts) do
    mount.countKey = mount.art or tostring(mount.id)
    local words = { mount.name, mount.english, mount.boss, mount.place, mount.kind, mount.quest or "" }
    for _, loc in ipairs(mount.locations or {}) do
        words[#words + 1] = loc.boss .. " " .. loc.place
    end
    mount.key = atlas.searchKey(table.concat(words, " "))
end
