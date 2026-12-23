local _, atlas = ...
-- Newest first; Classic uses the neutral Azeroth panorama.
atlas.expansions = {
    { id = "Midnight", name = "Midnight", aliases = { "миднайт" } },
    { id = "TheWarWithin", name = "The War Within", aliases = { "tww", "война внутри" } },
    { id = "Dragonflight", name = "Dragonflight", aliases = { "df", "драгонфлайт" } },
    { id = "Shadowlands", name = "Shadowlands", aliases = { "sl", "шадоулендс", "тёмные земли" } },
    { id = "BattleForAzeroth", name = "Battle for Azeroth", aliases = { "bfa", "битва за азерот" } },
    { id = "Legion", name = "Legion", aliases = { "легион" } },
    { id = "WarlordsOfDraenor", name = "Warlords of Draenor", aliases = { "wod", "дренор" } },
    { id = "MistsOfPandaria", name = "Mists of Pandaria", aliases = { "mop", "пандария", "туманы пандарии" } },
    { id = "Cataclysm", name = "Cataclysm", aliases = { "cata", "катаклизм" } },
    { id = "WrathOfTheLichKing", name = "Wrath of the Lich King", aliases = { "wotlk", "гнев короля-лича" } },
    { id = "BurningCrusade", name = "The Burning Crusade", aliases = { "tbc", "burning crusade", "бк", "бернинг крусейд" } },
    { id = "Classic", name = "World of Warcraft", art = "Azeroth", aliases = { "классика" } },
    { id = "Other", name = atlas.L("UI_OTHER_SOURCES"), art = "Azeroth",
        aliases = { atlas.localeText("ruRU", "UI_OTHER_SOURCES"), atlas.localeText("enUS", "UI_OTHER_SOURCES") } },
    -- Event logos from Blizzard Entertainment press kits, resized for the planner.
    -- https://blizzard.gamespress.com/legionremix (WoW_Legion_Remix-2.png)
    { id = "LegionRemix", name = "Legion Remix", art = "Legion", logo = "LegionRemix",
        logoUV = { 82/512, 419/512, 45/256, 207/256 }, logoAspect = 337/162, event = "WoW Remix: Legion", aliases = { "легион ремикс" } },
    -- https://blizzard.gamespress.com/World-of-Warcraft-Remix-Mists-of-Pandaria-Launch (WOWRemix-MOP_Logo.png)
    { id = "PandariaRemix", name = "Pandaria Remix", art = "MistsOfPandaria", logo = "PandariaRemix",
        logoUV = { 20/512, 472/512, 33/256, 247/256 }, logoAspect = 452/214, event = "WoW Remix: Mists of Pandaria", aliases = { "пандария ремикс" } },
}

local eventCategories = {}
for _, expansion in ipairs(atlas.expansions) do
    if expansion.event then eventCategories[expansion.event] = expansion.id end
end

function atlas.collectionCategory(mount)
    local event = mount.availability and mount.availability.event
    return eventCategories[event] or mount.expansion or "Other"
end
