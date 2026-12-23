-- Unit tests load individual modules and may switch language without reloading WoW.
local env = setmetatable({ GetLocale = function() return "enUS" end }, { __index = _G })
env._G = env
local locale = {}
for path in io.lines("PawAtlas.toc") do
    path = path:gsub("\\", "/"):gsub("%s+$", "")
    if path == "Libs/LibStub/LibStub.lua" or path == "Libs/AceLocale-3.0/AceLocale-3.0.lua"
        or path == "Core/Locale.lua" or path:match("^Locales/") then
        setfenv(assert(loadfile(path)), env)("PawAtlasFixture", locale)
    end
end

return function(atlas, labelLocale)
    atlas.getLocale = atlas.getLocale or function() return "ruRU" end
    atlas.localeText, atlas.localizedField, atlas.localizedPoint = locale.localeText, locale.localizedField, locale.localizedPoint
    atlas.sourceHeading, atlas.fieldAlias = locale.sourceHeading, locale.fieldAlias
    function atlas.fieldCaption(value, english)
        if atlas.getLocale() == "ruRU" then return value or english end
        return english or value
    end
    atlas.labelKey = locale.labelKey
    atlas.objectNames = locale.objectNames
    function atlas.L(key, ...)
        return locale.localeText(labelLocale or atlas.getLocale(), key, ...)
    end
    return atlas
end
