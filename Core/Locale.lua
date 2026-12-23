local addonName, atlas = ...
local aceLocale = LibStub("AceLocale-3.0")
aceLocale:NewLocale(addonName, "enUS", true, "raw")
local automaticLocale = "enUS"
local sourceHeadings, translatedFields, fallbackAliases = {}, {}, {}
local labelKeys

-- The catalogue also uses both reference languages for search and saved step IDs.
local reference = { enUS = {}, ruRU = {} }
atlas.objectNames = {}

-- The stored selection may be pending a reload. Keep the current dictionary
-- fixed for the lifetime of the UI, including fields assembled by Data files.
function atlas.localeOverride()
    local settings = type(MountAtlasAccountDB) == "table" and MountAtlasAccountDB.settings
    local locale = type(settings) == "table" and settings.addonLocale
    if reference[locale] then return locale end
end

local override = atlas.localeOverride()
local strings = reference[override] or aceLocale:GetLocale(addonName)
local activeLocale = override or automaticLocale

function atlas.getLocale()
    return activeLocale
end

function atlas.automaticLocale()
    return automaticLocale
end

function atlas.addTranslations(locale, values)
    local entries = aceLocale:NewLocale(addonName, locale, locale == "enUS")
    local dictionary = reference[locale]
    if entries and locale ~= "enUS" then
        automaticLocale = locale
        if not override then activeLocale = locale end
    end
    for key, value in pairs(values) do
        if dictionary then dictionary[key] = value end
        if entries then entries[key] = value end
        -- World-object links have no client title lookup. Keep both search aliases
        -- even when the guide supplies a third language for this object ID.
        local object = tonumber(key:match("^OBJECT_(%d+)$"))
        if object and (dictionary or entries and not override) then
            local names = atlas.objectNames[object] or {}
            if dictionary then names[locale == "ruRU" and 1 or 2] = value
            else names.localized = value end
            atlas.objectNames[object] = names
        end
    end
    if entries and locale ~= "enUS" and locale ~= "ruRU" then
        for canonical, key in pairs(labelKeys) do
            if values[key] then sourceHeadings[values[key]] = canonical end
        end
    end
end

local function formatText(text, ...)
    if text == nil then return "" end
    if type(text) ~= "string" then return tostring(text) end
    if select("#", ...) == 0 then return text end
    local ok, formatted = pcall(string.format, text, ...)
    return ok and formatted or text
end

function atlas.L(key, ...)
    return formatText(strings[key] or reference.enUS[key] or key, ...)
end

function atlas.localeText(locale, key, ...)
    local dictionary = locale == activeLocale and strings or reference[locale]
    return formatText(dictionary and dictionary[key] or reference.enUS[key] or key, ...)
end

-- Identical captions need not have identical aliases. Never let a later
-- registration decide which Russian name belongs to an unrelated point.
local function registerAlias(aliases, caption, russian)
    if aliases[caption] == nil then aliases[caption] = russian
    elseif aliases[caption] ~= russian then aliases[caption] = false end
end

-- Register the finished captions. A waypoint has a number or paired place
-- name, while guide templates can take several links and labels.
function atlas.localizedField(key, value, englishValue)
    local text, english, russian = strings[key] or reference.enUS[key] or key, reference.enUS[key], reference.ruRU[key]
    if type(value) == "table" then
        text = formatText(text, unpack(value))
        english = english and formatText(english, unpack(englishValue or value))
        local aliases = value
        if englishValue then
            aliases = {}
            for i, part in ipairs(value) do aliases[i] = atlas.fieldAlias(part, englishValue[i]) or part end
        end
        russian = russian and formatText(russian, unpack(aliases))
    elseif value ~= nil then
        text = formatText(text, atlas.fieldCaption(value, englishValue))
        english = english and formatText(english, englishValue or value)
        russian = russian and formatText(russian, atlas.fieldAlias(value, englishValue) or value)
    end
    if activeLocale == "enUS" then return russian or text end
    if activeLocale ~= "ruRU" and english then
        -- A partial locale can fall back on thousands of fields. Only distinct
        -- translations need a separate lookup for the same English caption.
        if text == english then
            registerAlias(fallbackAliases, english, russian)
        else
            local captions = translatedFields[english] or {}
            registerAlias(captions, text, russian or text)
            translatedFields[english] = captions
        end
    end
    return text
end

-- Preserve the translation keys on points whose captions are ambiguous.
function atlas.localizedPoint(point, bossKey, placeKey)
    if bossKey then
        point.bossKey = bossKey
        point.boss, point.englishBoss = atlas.localizedField(bossKey), atlas.localeText("enUS", bossKey)
    end
    if placeKey then
        point.placeKey = placeKey
        point.place, point.englishPlace = atlas.localizedField(placeKey), atlas.localeText("enUS", placeKey)
    end
    return point
end

-- Authored fields are translated at load time. Raw DB2 pairs only contain RU/EN.
function atlas.fieldCaption(value, english)
    if activeLocale == "ruRU" or not english then return value or english end
    local captions = translatedFields[english]
    return captions and captions[value] ~= nil and value or english
end

function atlas.fieldAlias(value, english, key)
    if key then return reference.ruRU[key] end
    if value == english then return fallbackAliases[english] end
    local captions = translatedFields[english]
    return captions and captions[value]
end

function atlas.sourceHeading(label)
    return sourceHeadings[label] or label
end

-- Journal parsers and route filters use canonical labels, independent of UI text.
labelKeys = {
    ["Акция"] = "UI_PROMOTION",
    ["Акция / код"] = "UI_PROMOTION_CODE",
    ["Альянс"] = "UI_ALLIANCE",
    ["Арена"] = "SOURCE_ARENA",
    ["Босс"] = "UI_BOSS",
    ["Великий подвиг"] = "SOURCE_FEATS_OF_STRENGTH",
    ["Вентиры"] = "SOURCE_VENTHYR",
    ["Взаимодействие"] = "SOURCE_INTERACTION",
    ["Внутриигровой магазин"] = "SOURCE_IN_GAME_SHOP",
    ["Вылазка"] = "UI_DELVE",
    ["Гарнизон"] = "UI_GARRISON",
    ["Добыча"] = "UI_LOOT",
    ["Добыча из сумки"] = "SOURCE_BAG_LOOT",
    ["Достижение"] = "UI_ACHIEVEMENT",
    ["Журнал"] = "UI_JOURNAL",
    ["Задание"] = "SOURCE_QUEST_LABEL",
    ["Задание гарнизона"] = "SOURCE_GARRISON_MISSION",
    ["Зона"] = "SOURCE_ZONE",
    ["Зоны"] = "SOURCE_ZONES",
    ["Известность"] = "SOURCE_RENOWN",
    ["Исследование"] = "SOURCE_EXPLORATION",
    ["Источник"] = "SOURCE_SOURCE",
    ["Категория"] = "SOURCE_CATEGORY",
    ["Квест"] = "UI_QUEST",
    ["Кирии"] = "SOURCE_KYRIAN",
    ["Ковенант"] = "SOURCE_COVENANT",
    ["Код TCG"] = "SOURCE_TCG_CODE",
    ["Коллекционная карточная игра"] = "SOURCE_TRADING_CARD_GAME",
    ["Локальное задание"] = "SOURCE_WORLD_QUEST",
    ["Магазин"] = "SOURCE_SHOP",
    ["Место"] = "UI_LOCATION",
    ["Навык"] = "SOURCE_SKILL",
    ["Награда журнала путешественника"] = "SOURCE_TRAVELERS_LOG_REWARD",
    ["Награда за прогресс"] = "UI_PROGRESS_REWARD",
    ["Недоступно для получения"] = "SOURCE_NO_LONGER_OBTAINABLE",
    ["Некролорды"] = "SOURCE_NECROLORDS",
    ["Нет данных"] = "UI_NO_DATA",
    ["Ночной народец"] = "SOURCE_NIGHT_FAE",
    ["Область"] = "SOURCE_AREA",
    ["Орда"] = "UI_HORDE",
    ["Особое событие"] = "SOURCE_WORLD_EVENT",
    ["Открытый мир"] = "UI_OPEN_WORLD",
    ["Подземелье"] = "UI_DUNGEON",
    ["Подписка на 12 месяцев"] = "SOURCE_SUBSCRIPTION_12_MONTHS",
    ["Покупка"] = "UI_PURCHASE",
    ["Праздник"] = "SOURCE_HOLIDAY",
    ["Предмет маунта"] = "UI_MOUNT_ITEM",
    ["Пригласи друга"] = "SOURCE_RECRUIT_A_FRIEND",
    ["Продавец"] = "SOURCE_SELLER",
    ["Промоакция"] = "SOURCE_PROMOTION_LABEL",
    ["Профессия"] = "SOURCE_PROFESSION",
    ["Рарка"] = "UI_RARE",
    ["Режим"] = "SOURCE_DIFFICULTY",
    ["Рейд"] = "UI_RAID",
    ["Репутация"] = "SOURCE_REPUTATION",
    ["Рыбалка"] = "UI_FISHING",
    ["Сбор предметов"] = "SOURCE_ITEM_COLLECTION",
    ["Событие"] = "SOURCE_EVENT",
    ["Сокровище"] = "SOURCE_TREASURE",
    ["Способ не указан"] = "SOURCE_SOURCE_UNKNOWN",
    ["Старинное"] = "SOURCE_LEGACY",
    ["Стоимость"] = "SOURCE_PRICE",
    ["Торговая лавка"] = "SOURCE_TRADING_POST",
    ["Торговец"] = "UI_VENDOR",
    ["Торговцы"] = "SOURCE_VENDORS",
    ["Требуется"] = "SOURCE_REQUIRES",
    ["Фракция"] = "SOURCE_FACTION",
    ["Цена"] = "SOURCE_COST",
    ["Чёрный рынок"] = "SOURCE_BLACK_MARKET",
    ["Чёрный рынок: лот с маунтом."] = "SOURCE_BLACK_MARKET_MOUNT",
}

function atlas.labelKey(value)
    return labelKeys[value] or value
end
