local _, atlas = ...
local ui = {}
atlas.ui = ui
ui.ink = { .048, .092, .125 }
ui.panel = { .077, .131, .170 }
ui.active = { .11, .18, .21 }
ui.rule = { .24, .31, .32 }
ui.gold = { .92, .76, .44 }
ui.paper = { .918, .941, .957 }
ui.muted = { .635, .694, .737 }
ui.mint = { .63, .82, .73 }
ui.completedStatus = { 0, 1, 0 }

local nonbreakingSpace = "\194\160"
local resourceCount = "%d[%d," .. nonbreakingSpace .. "\226\128\175]*"
local linkPunctuation = "[.,!?:;%)%]%}]+"
-- Leave texture paths intact when binding spaces in visible text.
local function bindSpaces(text, replace)
    if not text:find("|[TA]") then return replace(text) end
    local parts, start = {}, 1
    for first, texture, after in text:gmatch("()(|[TA][^|]*|[ta])()") do
        parts[#parts + 1] = replace(text:sub(start, first - 1))
        parts[#parts + 1], start = texture, after
    end
    parts[#parts + 1] = replace(text:sub(start))
    return table.concat(parts)
end

local function bindWords(text)
    return (text:gsub(" ", nonbreakingSpace))
end

function ui.inlineName(text)
    if not text:find(" ", 1, true) then return text end
    return bindSpaces(text, bindWords)
end

local function bindThousands(text)
    return (text:gsub("(%d) ()", function(digit, after)
        if text:find("^%d%d%d%f[%D]", after) then return digit .. nonbreakingSpace end
    end))
end

function ui.inlineLinks(text)
    if type(text) ~= "string" then return text end
    -- Bind digit groups before matching the count, including amounts without a link.
    if text:find("%d %d%d%d%f[%D]") then text = bindSpaces(text, bindThousands) end
    if not text:find("|H", 1, true) then return text end
    -- Some journal captions place the icon immediately before the colored link.
    text = text:gsub("(|[TA][^|]*|[ta])( +)(|c%x%x%x%x%x%x%x%x)(|H[^|]+|h)", function(icon, gap, color, link)
        if not link:find("^|Hpawatlascoin:") then return color .. link .. icon .. gap end
    end):gsub("(|[TA][^|]*|[ta])( +)(|H[^|]+|h)", function(icon, gap, link)
        if not link:find("^|Hpawatlascoin:") then return link .. icon .. gap end
    end)
    -- Keep the count in the same link, but start the quality color after the multiplier.
    -- Native fonts use "x" in place of the multiplication sign.
    text = text:gsub("(" .. resourceCount .. ") (%S+) (|?[^%s|]*)(|H(%a+):[^|]+|h)", function(count, sign, color, link, kind)
        if (sign == "×" or sign == "x") and (kind == "item" or kind == "currency")
            and (color == "" or color:sub(1, 2) == "|c") then
            return link .. count .. nonbreakingSpace .. sign .. nonbreakingSpace .. color
        end
    end)
    local parts, cursor = {}, 1
    while true do
        local first, last, link, label = text:find("(|H[^|]+|h)(.-)|h", cursor)
        if not first then break end
        local after = last + 1
        if text:sub(after, after + 1) == "|r" then after = after + 2 end
        local punctuation = text:match("^" .. linkPunctuation, after)
        -- Keep punctuation in the displayed link and restore the default color.
        -- The reset also marks where the original caption ends for click handlers.
        parts[#parts + 1] = text:sub(cursor, first - 1) .. link .. ui.inlineName(label)
        if punctuation and not link:find("^|Hpawatlascoin:") then
            parts[#parts + 1] = "|r" .. punctuation .. "|h"
            cursor = after + #punctuation
        else
            parts[#parts + 1] = "|h"
            cursor = last + 1
        end
    end
    parts[#parts + 1] = text:sub(cursor)
    return table.concat(parts)
end

function ui.sourceLinkText(text)
    if type(text) ~= "string" then return text end
    local original, changed = text:gsub("(|H[^|]+|h.-)|r" .. linkPunctuation .. "|h", "%1|h", 1)
    if changed > 0 and original:find("|c", 1, true) and not original:match("|r$") then
        return original .. "|r"
    end
    return original
end

-- Native FontStrings can break at inline textures even inside a hyperlink.
-- Wrap at ordinary spaces with the whole rendered link counted as one word.
function ui.wrapInlineResources(text, width, measure)
    local result, cursor, line = {}, 1, ""
    while cursor <= #text do
        local gap = text:match("^[ \t]*", cursor)
        cursor = cursor + #gap
        local newline = text:match("^|n", cursor) or text:match("^\r?\n", cursor) or text:match("^\r", cursor)
        if newline then
            result[#result + 1], result[#result + 2] = line, newline == "\r" and "\n" or newline
            line, cursor = "", cursor + #newline
        elseif cursor <= #text then
            local limit = cursor
            while true do
                local boundary = text:find("[ \t\r\n|]", limit)
                if not boundary then
                    limit = #text + 1
                    break
                end
                local token = text:sub(boundary, boundary + 1)
                if token == "|n" or text:sub(boundary, boundary) ~= "|" then
                    limit = boundary
                    break
                end
                local markup = text:match("^|H[^|]+|h.-|h", boundary)
                    or text:match("^|T[^|]*|t", boundary)
                    or text:match("^|A[^|]*|a", boundary)
                limit = boundary + (markup and #markup or 2)
            end
            local word = text:sub(cursor, limit - 1)
            local combined = line .. gap .. word
            if line ~= "" and measure(combined) > width then
                result[#result + 1] = line .. "\n"
                line, combined = "", word
            end
            -- A link wider than the whole column must still expose the full name.
            if line == "" and measure(word) > width then
                combined = combined:gsub("(|H[^|]+|h)(.-)|h", function(link, label)
                    local bracket = label:find("[", 1, true)
                    if bracket and label:find("^" .. resourceCount .. nonbreakingSpace) then
                        return link .. label:sub(1, bracket) .. label:sub(bracket + 1):gsub(nonbreakingSpace, " ") .. "|h"
                    end
                    return link .. label:gsub(nonbreakingSpace, " ") .. "|h"
                end)
            end
            line = combined
            cursor = limit
        end
    end
    result[#result + 1] = line
    return table.concat(result)
end

function ui.hasInlineResourceCount(text)
    return type(text) == "string" and text:find("|H[^|]+|h" .. resourceCount .. nonbreakingSpace) ~= nil
end

-- A texture can break away from the next link even across a non-breaking space.
function ui.needsInlineWrap(text)
    return type(text) == "string" and (ui.hasInlineResourceCount(text)
        or text:find("|Hpawatlasquestmark:", 1, true) or text:find("|t" .. nonbreakingSpace, 1, true))
end

-- Keep the original localized text for lookups. Substitute only on display.
local bundledSigns = { ["→"] = "->", ["‑"] = "-", [" "] = nonbreakingSpace, ["："] = ":" }
local safeSigns = {
    ["·"] = "/", ["›"] = ">", ["‹"] = "<", ["×"] = "x", ["…"] = "...",
    ["—"] = "-", ["–"] = "-", ["−"] = "-", ["•"] = "-", ["№"] = "#",
    ["≈"] = "|TInterface\\AddOns\\PawAtlas\\Media\\Controls\\Approximate.tga:0:0|t",
}
for sign, replacement in pairs(bundledSigns) do safeSigns[sign] = replacement end
function ui.safeText(value, bundled)
    if type(value) ~= "string" then return value end
    -- Match complete UTF-8 punctuation sequences, skipping Cyrillic and ASCII.
    if bundled == true then
        if not value:find("[\226\239]") then return value end
        return (value:gsub("[\226\239][\128-\191]+", bundledSigns))
    end
    return (value:gsub("[\194\195\226\239][\128-\191]+", safeSigns))
end

function ui.characterRealmLabel(character)
    if not character.realm or character.realm == "" or character.realm == "—" then return character.name end
    return character.name .. " |cffa2b1bc- " .. character.realm .. "|r"
end

-- Keep the source status readable even when the native icon is not rendered.
local unavailableTexture = "Interface\\RaidFrame\\ReadyCheck-NotReady"
local unavailableRussian = atlas.localeText("ruRU", "SOURCE_NO_LONGER_OBTAINABLE")
function ui.unavailableText(text)
    if type(text) ~= "string" or text:find(unavailableTexture, 1, true) then return text end
    local status = atlas.L("SOURCE_NO_LONGER_OBTAINABLE")
    local match = text:find(unavailableRussian, 1, true) and unavailableRussian or status
    if not text:find(match, 1, true) then return text end
    local icon = "|T" .. unavailableTexture .. ":16:16:0:0|t "
    return (text:gsub(match:gsub("(%W)", "%%%1"), function() return icon .. status end))
end

function ui.tooltipTitle(text, ...)
    GameTooltip:SetText(ui.inlineLinks(ui.safeText(ui.unavailableText(text))), ...)
end

-- An inline link can be anywhere inside a full-width text frame.
local function tooltipAtCursor(owner)
    return owner.atlasMountGuide or owner.atlasCursorTooltip or owner:GetHyperlinksEnabled()
end

function ui.setTooltipOwner(owner)
    GameTooltip:SetOwner(owner, tooltipAtCursor(owner) and "ANCHOR_NONE" or "ANCHOR_TOP")
end

function ui.showTooltip(owner)
    GameTooltip:Show()
    if not tooltipAtCursor(owner) then return end

    -- SetPoint offsets use the tooltip's scale. Measure after filling the native tooltip.
    local scale = GameTooltip:GetEffectiveScale()
    local ratio = UIParent:GetEffectiveScale() / scale
    local screenWidth, screenHeight = UIParent:GetSize()
    local width, height = GameTooltip:GetSize()
    local x, y = GetCursorPosition()
    x, y = x / scale, y / scale
    local gap, inset = 12, 4
    local left = math.max(inset, math.min(x + gap, screenWidth * ratio - width - inset))
    local top = y - gap
    local above, maxTop = y + gap + height, screenHeight * ratio - inset
    if above <= maxTop or top - height < inset then
        top = math.min(above, maxTop)
    end
    GameTooltip:ClearAllPoints()
    GameTooltip:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", left, top)
end

-- Guide and tooltip fonts have independent sizes. Keep square icons on their text line.
function ui.scaleInlineIcons(text)
    return (text:gsub("(|[TA]:?[^:|]+):(%d+):(%d+)([:|])", function(tag, height, width, tail)
        if height == width then return tag .. ":0:0" .. tail end
    end))
end

local tooltipMeasure
local function tooltipWidth(text)
    if not tooltipMeasure then
        tooltipMeasure = UIParent:CreateFontString(nil, "ARTWORK", "GameTooltipText")
        tooltipMeasure:Hide()
    end
    tooltipMeasure:SetText(text)
    return tooltipMeasure:GetUnboundedStringWidth()
end

function ui.tooltipLine(text, ...)
    text = ui.inlineLinks(ui.safeText(ui.unavailableText(text)))
    if type(text) == "string" and text:find("|H", 1, true) and text:find("|[TA]") then
        text = ui.scaleInlineIcons(text)
        local r, g, b, wrap = ...
        if wrap then
            -- Let the native tooltip wrap only names wider than a whole line.
            -- Otherwise it can split a link between the texture and its caption.
            local width = 320
            text = ui.wrapInlineResources(text, width, tooltipWidth)
            GameTooltip:AddLine(text, r, g, b, tooltipWidth(text) > width)
            return
        end
    end
    GameTooltip:AddLine(text, ...)
end

function ui.characterTooltip(character)
    local enabled = character.warModeDesired
    if character.guid == UnitGUID("player") then enabled = atlas.currentCharacterModes().warModeDesired end
    ui.tooltipTitle(character.name, unpack(ui.characterClassColor(character)))
    local function detail(label, value, color)
        GameTooltip:AddDoubleLine(atlas.L(label), ui.safeText(tostring(value or "—")),
            ui.muted[1], ui.muted[2], ui.muted[3], unpack(color or ui.paper))
    end
    detail("SETTINGS_REALM", character.realm)
    detail("SETTINGS_LEVEL", character.level)
    local status = enabled == nil and atlas.L("UI_NO_DATA") or enabled and (ENABLED or atlas.L("UI_ENABLED")) or (DISABLED or atlas.L("UI_DISABLED"))
    detail("UI_WAR_MODE", status, enabled and ui.mint or ui.muted)
end

function ui.attemptTooltip(count)
    ui.tooltipTitle(atlas.L("UI_ATTEMPT_COUNT", count or "—"), unpack(ui.gold))
    ui.tooltipLine(atlas.L("UI_TOTAL_ACROSS_YOUR_WARBAND"), 1, 1, 1)
end

ui.shareHintText = "UI_SHARE_IN_CHAT_HINT"

function ui.bindJournalShareHint(hint, command, feedback)
    local leftWidth, rightWidth = command:GetWidth(), feedback:GetWidth()
    local leftOffset, rightOffset = select(4, command:GetPoint()), select(4, feedback:GetPoint())
    local center = hint:GetParent():GetWidth() / 2
    local active
    function hint:showFor(owner)
        active = owner
        -- Reserve only the measured caption and a gap on each side.
        local half = math.ceil(math.min(self:GetWidth(), self:GetUnboundedStringWidth()) / 2) + 12
        command:SetWidth(math.min(leftWidth, center - leftOffset - half))
        feedback:SetWidth(math.min(rightWidth, center + rightOffset - half))
        self:Show()
    end
    function hint:hideFor(owner)
        -- A late leave from the previous link must not clear a newer hover.
        if not active or owner and active ~= owner then return end
        active = nil
        self:Hide()
        command:SetWidth(leftWidth)
        feedback:SetWidth(rightWidth)
    end
    hint:Hide()
end

function ui.tooltipOwnerIn(frame)
    local tooltip = GameTooltip
    if not tooltip or (tooltip.IsForbidden and tooltip:IsForbidden()) then return end
    local owner = tooltip:GetOwner()
    local region = owner
    while not (issecretvalue and issecretvalue(region)) and region do
        if region.IsForbidden and region:IsForbidden() then return end
        if region == frame then
            local shown = tooltip:IsShown()
            if not (issecretvalue and issecretvalue(shown)) and shown then return owner end
            return
        end
        region = region.GetParent and region:GetParent()
    end
end

function ui.hideTooltipIn(frame, keepOwner, alternateOwner)
    local owner = ui.tooltipOwnerIn(frame)
    if owner and owner ~= keepOwner and owner ~= alternateOwner then GameTooltip:Hide() end
end

function ui.coloredMountName(mount)
    return atlas.qualityText(ui.inlineName(atlas.displayMountName(mount)), atlas.mountDisplayQuality(mount.id))
end

function ui.rewardText(name)
    return atlas.L("SOURCE_REWARD") .. ": " .. name
end

local sourceTooltipLabels = {}
for _, label in ipairs({
    "SOURCE_SOURCE", "UI_LOOT", "UI_BOSS", "UI_VENDOR", "SOURCE_VENDORS", "UI_LOCATION", "SOURCE_ZONE", "SOURCE_ZONES", "SOURCE_AREA",
    "SOURCE_REWARD", "SOURCE_FACTION", "SOURCE_REPUTATION",
    "SOURCE_COVENANT", "SOURCE_RENOWN", "SOURCE_COST", "SOURCE_PROFESSION", "SOURCE_SKILL", "SOURCE_REQUIRES", "SOURCE_DIFFICULTY",
    "SOURCE_EVENT", "SOURCE_WORLD_EVENT", "SOURCE_HOLIDAY", "Drop", "Zone", "Location", "Difficulty",
}) do
    sourceTooltipLabels[atlas.L(label)] = true
end
for _, label in ipairs({ "SOURCE_QUEST_LABEL", "UI_QUEST", "SOURCE_WORLD_QUEST", "SOURCE_GARRISON_MISSION" }) do
    sourceTooltipLabels[atlas.L(label)] = "quest"
end
for _, format in ipairs({ "SOURCE_PREVIOUSLY_AVAILABLE", "SOURCE_REQUIREMENTS" }) do
    local label = atlas.L(format, ""):match("^([^:]+):")
    if label then sourceTooltipLabels[label] = true end
end

function ui.tooltipSourceText(text, color)
    if not text or text == "" then return end
    text = atlas.cardItemIcons(atlas.sourceInlineLinks(text))
    local r, g, b = unpack(color or ui.paper)
    local rewardLabel, achievementLabel = atlas.L("SOURCE_REWARD"), atlas.L("UI_ACHIEVEMENT")
    for line in (text .. "\n"):gmatch("(.-)\n") do
        local label = line:match("^([^:|]+):%s*%S")
        if label and sourceTooltipLabels[label] then
            local last = #label + 1
            local value = line:sub(last + 1)
            if sourceTooltipLabels[label] == "quest" and not value:find("|", 1, true) then
                value = "|cffffd200" .. value .. "|r"
            end
            line = "|cff9fddeb" .. line:sub(1, last) .. "|r" .. value
        end
        local singleLine = label and (label == rewardLabel or label == achievementLabel or sourceTooltipLabels[label] == "quest")
        ui.tooltipLine(line ~= "" and line or " ", r, g, b, not singleLine)
    end
end

-- The card timer and planner use the same localized activity names.
ui.rotationTitles = {
    dreamsurge = "UI_DREAMSURGE", abundance = "UI_ABUNDANCE", grandHunt = "UI_GRAND_HUNT",
    primalStorm = "UI_PRIMAL_STORMS", sirenIsle = "UI_SIREN_ISLE_INVASION",
    ritualSite = "UI_RITUAL_SITE",
    echero = "UI_LEGION_ARCHAEOLOGY", kosumoth = "UI_KOSUMOTHS_REWARD", fishingDerby = "UI_HALLOWFALL_FISHING_DERBY",
    stormarion = "UI_STORMARION_ASSAULT", communityFeast = "UI_COMMUNITY_FEAST", stormsFury = "UI_THE_STORMS_FURY",
    voidAssault = "UI_VOID_ASSAULTS", spiralIsle = "UI_CURSED_SURGE", atalWatch = "UI_TEMPLE_PATROLS",
}
ui.ritualSites = { [2437] = "UI_BROKEN_THRONE", [2395] = "UI_DAGGERSPINE_POINT" }

function ui.sourceAppearance(route)
    if route and route.requirement then return "UI_REQUIREMENT", "Scroll" end
    if route and route.historyLabel then return atlas.L("SOURCE_FORMERLY", atlas.L(atlas.labelKey(route.historyLabel))), route.icon end
    if route then
        local icon = route.key == "purchase" and route.subtype == "Внутриигровой магазин" and "Shop" or route.icon
        return atlas.labelKey(route.subtype or route.label), icon
    end
    return nil, "Book"
end

function ui.sourceDate(label, value)
    local title, period = value:match("^(.*):%s+([^:]+)$")
    local styled = title and ("|cffebc270" .. title .. "|r: |cff9fddeb" .. period .. "|r")
        or ("|cff9fddeb" .. value .. "|r")
    local caption = atlas.L(label, "")
    return "|cffa2b1bc" .. caption:match("^%s*(.-)%s*$") .. "|r " .. styled
end

function ui.historicalSourceBody(mount, source)
    local detail = mount.availability
    local english = atlas.getLocale() == "enUS"
    local period = detail and ((english and detail.englishPeriod) or detail.period)
    local conditions = detail and ((english and detail.englishConditions) or detail.conditions)
    if source == atlas.L("SOURCE_NO_LONGER_OBTAINABLE") or source == unavailableRussian then source = nil end
    local lines = {}
    if source and source ~= "" then lines[#lines + 1] = source end
    if conditions and conditions ~= source then lines[#lines + 1] = atlas.sourceInlineLinks(conditions) end
    if period then lines[#lines + 1] = ui.sourceDate("SOURCE_PREVIOUSLY_AVAILABLE", period) end
    return table.concat(lines, "\n")
end

function ui.compactSourceBody(source, route)
    if route and route.unconfirmedPromotion then return route.promotionText or atlas.L("SOURCE_SOURCE_UNKNOWN") end
    if not route or source == "" then return source end
    local caption = route.subtype or route.label
    if not caption then return source end
    local trimmed = source:match("^%s*(.-)%s*$")
    local first, rest = trimmed:match("^([^\n]+)\n(.*)$")
    first = (first or trimmed):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):match("^%s*(.-)%s*$")
    if route.key == "profession" then
        local label, profession = first:match("^([^:]+):%s*(.+)$")
        if label == "Профессия" or label == "Profession" or label == atlas.L("SOURCE_PROFESSION") then
            return rest and (profession .. "\n" .. rest) or profession
        end
    end
    local combinedShopLabel = route.stock ~= nil and caption == "Торговая лавка"
        and (first == "Торговая лавка / магазин" or first == "Trading Post / Shop")
    if combinedShopLabel or atlas.searchKey(first) == atlas.searchKey(caption)
        or atlas.searchKey(first) == atlas.searchKey(atlas.L(atlas.labelKey(caption))) then return rest or "" end
    if route.state == "unknown" and not route.key and (trimmed == "Legacy" or trimmed == "Старинное"
        or trimmed == atlas.L("SOURCE_LEGACY")) then return "" end
    return source
end

local function sourceFieldText(value)
    return value and value:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):match("^%s*(.-)%s*$")
end
function ui.sourceItemMatches(value, item)
    if not item or not value or value == "" then return false end
    local name = sourceFieldText(value)
    local linked = name:match("^{item:(%d+)}$") or name:match("^|Hitem:(%d+)[^|]*|h[^|]*|h$")
    if linked then return tonumber(linked) == item.item end
    name = atlas.searchKey(name)
    return name ~= "" and (item.name and name == atlas.searchKey(item.name)
        or item.englishName and name == atlas.searchKey(item.englishName))
end

-- A card may mix journal fields in the reference languages and localized addon fields.
local sourceLabels = { ["Источник"] = true, ["Добыча"] = true, Source = true, Drop = true,
    [atlas.L("SOURCE_SOURCE")] = true, [atlas.L("UI_LOOT")] = true }
local itemSourceLabels = { ["Предмет"] = true, Item = true }
function ui.withoutDisplayedItem(body, item)
    local preserved = {}
    for line in (body .. "\n"):gmatch("(.-)\n") do
        local label, value = sourceFieldText(line):match("^([^:]+):%s*(.+)$")
        if not ui.sourceItemMatches((sourceLabels[label] or itemSourceLabels[label]) and value or line, item) then
            preserved[#preserved + 1] = line
        end
    end
    return table.concat(preserved, "\n"):match("^%s*(.-)%s*$")
end

local lootTargetLabels = { ["Сокровище"] = true, Loot = true, Treasure = true, [atlas.L("SOURCE_TREASURE")] = true }
for label in pairs(sourceLabels) do lootTargetLabels[label] = true end
local lootPlaceLabels = { ["Место"] = true, ["Зона"] = true, ["Область"] = true,
    ["Локация"] = true, Location = true, Zone = true, Area = true,
    [atlas.L("UI_LOCATION")] = true, [atlas.L("SOURCE_ZONE")] = true, [atlas.L("SOURCE_AREA")] = true }
local function passiveValue(value)
    value = sourceFieldText(value)
    if not value or value == "" or value == "—" or value:find("|", 1, true) then return end
    return atlas.displayName(value)
end
local function singlePlace(value)
    local name = passiveValue(value)
    if not name or name:find("[;\n]") or name:find(" · ", 1, true) or name:find(" / ", 1, true) then return end
    return name
end
function ui.sameDisplayedPlace(left, right)
    local name = singlePlace(left)
    return name ~= nil and name == singlePlace(right)
end
function ui.sameSourceAddress(left, right)
    local value = passiveValue(left)
    return value ~= nil and value == passiveValue(right)
end
function ui.singleSourcePlace(body)
    local name
    for line in (body .. "\n"):gmatch("(.-)\n") do
        local label, value = line:match("^%s*([^:]+):%s*(.+)$")
        if lootPlaceLabels[sourceFieldText(label)] then
            value = singlePlace(value)
            if not value or name and name ~= value then return end
            name = value
        end
    end
    return name
end
function ui.sourceAddress(source, place)
    local active = singlePlace(place)
    if not active then return end
    local both
    for line in (atlas.normalizeSource(source) .. "\n"):gmatch("(.-)\n") do
        local label, value = line:match("^%s*([^:]+):%s*(.+)$")
        if lootPlaceLabels[sourceFieldText(label)] then
            if both then return end
            both = passiveValue(value)
            if not both then return end
        end
    end
    local first, second
    if both then first, second = both:match("^(.-) · (.-)$") end
    if not first or (active ~= singlePlace(first) and active ~= singlePlace(second)) then return end
    for _, pair in ipairs(atlas.sourceAddressParts or {}) do
        local english = atlas.getLocale() ~= "ruRU"
        local parent = english and pair.englishParent or pair.parent
        local child = english and pair.englishChild or pair.child
        if (singlePlace(first) == parent and singlePlace(second) == child)
            or (singlePlace(first) == child and singlePlace(second) == parent) then
            local label = atlas.sourcePlaceLabel(pair.parentMap, pair.parent, pair.englishParent) .. " · "
                .. atlas.sourcePlaceLabel(pair.childMap, pair.child, pair.englishChild)
            return parent .. " · " .. child, both, pair.childMap, label
        end
    end
end
function ui.deduplicateSourceFields(body, place, covenant, addressSource, placeMap)
    local preserved = {}
    local removed
    for line in (body .. "\n"):gmatch("(.-)\n") do
        local label, value = line:match("^%s*([^:]+):%s*(.+)$")
        label = sourceFieldText(label)
        local duplicate = lootPlaceLabels[label] and (ui.sameDisplayedPlace(value, place)
            or addressSource and passiveValue(value) == addressSource)
        if sourceLabels[label] then
            local name = singlePlace(value)
            duplicate = name and (ui.sameDisplayedPlace(name, place)
                or placeMap and atlas.matchesDropMapName(placeMap, name))
        end
        if covenant and (label == "Ковенант" or label == "Covenant" or label == atlas.L("SOURCE_COVENANT")) then
            value = sourceFieldText(value)
            local sigil = "|T" .. covenant.texture .. ":16:16:0:0|t "
            if value:sub(1, #sigil) == sigil then value = value:sub(#sigil + 1) end
            local name = passiveValue(covenant.name)
            duplicate = name ~= nil and passiveValue(value) == name
        end
        if duplicate then removed = true else preserved[#preserved + 1] = line end
    end
    if not removed then return body end
    return table.concat(preserved, "\n"):gsub("\n%s*\n", "\n\n"):match("^%s*(.-)%s*$")
end
-- Russian journal captions use the genitive while the map shows the nominative.
local rareZoneNames = {
    ["зуламана"] = "Зул'Аман", ["харандара"] = "Харандар",
    ["бури бездны"] = "Буря Бездны", ["лесов вечной песни"] = "Леса Вечной Песни",
    ["спирального острова"] = "Спиральный остров",
}
local function coveredRareZone(value, placeName)
    if not value or not placeName then return false end
    local caption = atlas.searchKey(sourceFieldText(value))
    local zone = caption:match("^редкие существа (.+)$")
    zone = zone and rareZoneNames[zone] or caption:match("^(.+) rares$") or caption:match("^(.+) rare creatures$")
        or caption:match("^rares in (.+)$") or caption:match("^rare creatures in (.+)$")
    return zone and atlas.searchKey(zone) == atlas.searchKey(placeName)
end
function ui.structuredLootBody(body, targetName, placeName, points, isRare)
    local targets, places = {}, {}
    local function register(names, name)
        if not name or name == "" then return end
        names[atlas.searchKey(name)] = true
        names[atlas.searchKey(atlas.displayName(name))] = true
    end
    register(targets, targetName)
    register(places, placeName)
    for _, point in ipairs(points or {}) do
        register(targets, point.boss)
        register(targets, point.englishBoss)
        register(targets, atlas.journalNPCSourceNames and atlas.journalNPCSourceNames[point.npc])
        register(places, point.place)
        register(places, point.englishPlace)
    end
    local function covered(value, names)
        if not names or not value or value:find("|[HTA]") then return false end
        value = value:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
        if names[atlas.searchKey(value)] then return true end
        value = value:gsub(" · ", ",")
        for name in value:gmatch("[^,]+") do
            if not names[atlas.searchKey(name)] then return false end
        end
        return value:find(",", 1, true) ~= nil and value:find("[^,%s]") ~= nil
    end
    local preserved = {}
    for line in (body .. "\n"):gmatch("(.-)\n") do
        local label, value = line:match("^%s*([^:]+):%s*(.+)$")
        label = sourceFieldText(label)
        local names = lootTargetLabels[label] and targets or lootPlaceLabels[label] and places
        local zoneCaption = isRare and targetName and targetName ~= "" and points and points[1]
            and lootTargetLabels[label] and coveredRareZone(value, placeName)
        if not zoneCaption and not covered(value, names) then preserved[#preserved + 1] = line end
    end
    return table.concat(preserved, "\n"):match("^%s*(.-)%s*$")
end

function ui.tradingPostDescription(offer, linkPrice)
    local label = offer.unknown and "SOURCE_CHECK_TRADING_POST"
        or offer.frozen and "SOURCE_FROZEN_FOR_YOU"
        or offer.bonus and "SOURCE_TRAVELERS_LOG_REWARD" or "SOURCE_ON_SALE_NOW"
    local description = atlas.L(label)
    local formatDate = date or os and os.date
    if offer.expires and formatDate and GetServerTime then
        local timestamp = GetServerTime() + math.ceil(offer.expires - GetTime())
        local format = atlas.getLocale() == "ruRU" and "%d.%m.%Y %H:%M" or "%Y-%m-%d %H:%M"
        description = description .. "\n" .. ui.sourceDate("SOURCE_AVAILABLE_UNTIL", formatDate(format, timestamp))
    end
    if not offer.price then return description end
    local currency = C_CurrencyInfo and C_CurrencyInfo.GetCurrencyInfo and C_CurrencyInfo.GetCurrencyInfo(2032)
    local name = currency and currency.name
    local token = type(name) == "string" and name ~= "" and name or atlas.L("SOURCE_TRADERS_TENDER")
    if linkPrice then
        local price = ("%s: %d |Hcurrency:2032|h[%s]|h"):format(atlas.L("SOURCE_COST"), offer.price, token)
        return description, atlas.displaySourceText(price)
    end
    return description, atlas.L("SOURCE_COST") .. ": " .. offer.price .. " " .. token
end

function ui.sourceAlternatives(mount, tradingPostShown)
    local detail = atlas.legacySourceDetails and atlas.legacySourceDetails(mount)
    local offer = not tradingPostShown and atlas.tradingPostOffer and atlas.tradingPostOffer(mount)
    if not detail and not offer then return end
    local text = detail and (atlas.getLocale() == "enUS" and detail.englishAlternatives or detail.alternatives)
    local previousStock = detail and detail.tradingPost and not tradingPostShown
    if text == "" then text = nil end
    if text or offer or previousStock then
        return { text = text, offer = offer, previousStock = previousStock }
    end
end

function ui.tooltipSourceAlternatives(data)
    if not data then return end
    ui.tooltipLine(" ")
    ui.tooltipLine(atlas.L("SOURCE_OTHER_WAYS_TO_OBTAIN"), unpack(ui.gold))
    if data.text then ui.tooltipSourceText(data.text, ui.paper) end
    if data.offer then
        local description, price = ui.tradingPostDescription(data.offer)
        ui.tooltipSourceText(atlas.L("SOURCE_TRADING_POST") .. " · " .. description, data.offer.unknown and ui.muted or ui.paper)
        if price then ui.tooltipLine(price, unpack(ui.gold)) end
    elseif data.previousStock then
        ui.tooltipSourceText(atlas.L("SOURCE_TRADING_POST_ROTATION"), ui.paper)
    end
end

function ui.sourceHistory(mount)
    local former = mount.reviewedVendorOffer and mount.reviewedVendorOffer.formerAchievement
    if former then return atlas.L("UI_ACHIEVEMENT") .. ": " .. atlas.dataName(former) end
    local detail = mount.availability or atlas.legacySourceDetails(mount)
    if not detail then return "" end
    local english = atlas.getLocale() == "enUS"
    local history = (english and detail.englishHistory) or detail.history
    local archive = ui.historicalSourceBody({ availability = detail }, nil)
    if not history or history == "" then return archive end
    return archive == "" and history or (archive .. "\n" .. history)
end

function ui.questChainLink(id)
    return (atlas.sourceQuestReference(id, atlas.questPlaceholder(id)))
end

local questChainLabels = { ["Квест"] = true, ["Задание"] = true, ["Локальное задание"] = true,
    Quest = true, ["World Quest"] = true, [atlas.L("UI_QUEST")] = true, [atlas.L("SOURCE_QUEST_LABEL")] = true,
    [atlas.L("SOURCE_WORLD_QUEST")] = true }

local function questField(line)
    local label, value = line:match("^%s*([^:]+):%s*(.+)$")
    if not questChainLabels[label] then return end
    local actual = sourceFieldText(value)
    local id = actual:match("^|Hquest:(%d+)[^|]*|h[^|]*|h$")
    if id then return tonumber(id) end
    local title = actual:gsub("^%[(.-)%]$", "%1"):gsub('^"(.-)"$', "%1"):gsub("^«(.-)»$", "%1")
    return nil, title
end

function ui.withQuestRewards(body, reward)
    if not reward then return body end
    local start = reward.prerequisites and reward.prerequisites[1]
    if start then
        local link = ui.questChainLink(start.id)
        if link then
            local steps, names = {}, {}
            for _, quests in ipairs({ reward.prerequisites, reward.quests }) do
                for _, quest in ipairs(quests) do
                    steps[quest.id] = true
                    local title = atlas.dataName(quest)
                    if title then names[title] = true end
                end
            end
            local lines = { atlas.L("SOURCE_START_OF_THE_QUESTLINE") .. ": " .. link }
            for line in (body .. "\n"):gmatch("(.-)\n") do
                local id, title = questField(line)
                if line ~= "" and not (steps[id] or names[title]) then lines[#lines + 1] = line end
            end
            return table.concat(lines, "\n")
        end
    end
    local present, lines = {}, {}
    for id in body:gmatch("|Hquest:(%d+)") do present[tonumber(id)] = true end
    for _, quest in ipairs(reward.quests) do
        if not present[quest.id] then
            local link = ui.questChainLink(quest.id)
            if link then
                lines[#lines + 1] = atlas.L("SOURCE_QUEST_LABEL") .. ": " .. link
                present[quest.id] = true
            end
        end
    end
    if #lines == 0 then return body end
    local first, rest = body:match("^([^\n]+)\n?(.*)$")
    if first and first:find("|Hquest:", 1, true) then
        table.insert(lines, 1, first)
        if rest ~= "" then lines[#lines + 1] = rest end
    elseif body ~= "" then
        lines[#lines + 1] = body
    end
    return table.concat(lines, "\n")
end
-- Compare visible lines on hover. The journal and item API may supply the
-- same condition with different link, texture or colour markup.
local function tooltipLineKey(line)
    return (line:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
        :gsub("|T.-|t", ""):gsub("|A.-|a", ""):gsub("|H.-|h(.-)|h", "%1")
        :gsub("%s+", " "):match("^%s*(.-)%s*$"))
end
function ui.extraCardText(panel, text, seen)
    if not text or text == "" then return end
    seen = seen or {}
    if panel and not panel.sourceTruncated and not (panel.sourceFontString and panel.sourceFontString:IsTruncated()) then
        for line in (panel.sourceText or ""):gmatch("[^\n]+") do seen[tooltipLineKey(line)] = true end
    end
    local lines, gap = {}, false
    for line in (text .. "\n"):gmatch("(.-)\n") do
        local key = tooltipLineKey(line)
        if key == "" then
            gap = #lines > 0
        elseif not seen[key] then
            if gap then lines[#lines + 1] = "" end
            lines[#lines + 1], seen[key], gap = line, true, false
        end
    end
    if #lines > 0 then return table.concat(lines, "\n") end
end
function ui.addRouteText(body, text)
    if not text or text == "" then return body end
    local seen, additions = {}, {}
    for line in (body .. "\n"):gmatch("(.-)\n") do seen[line] = true end
    for line in (text .. "\n"):gmatch("(.-)\n") do
        if line ~= "" and not seen[line] then additions[#additions + 1] = line; seen[line] = true end
    end
    if #additions == 0 then return body end
    return (body ~= "" and body .. "\n" or "") .. table.concat(additions, "\n")
end
function ui.withoutChainQuest(body, chain)
    local english = atlas.getLocale() ~= "ruRU"
    local name = english and chain.englishName or chain.name
    local stage = chain.stageTitle and atlas.dataName(chain.stageTitle)
    local preserved = {}
    for line in (body .. "\n"):gmatch("(.-)\n") do
        local id, title = questField(line)
        local duplicate = title and (title == name or title == stage)
            or id and (id == chain.finalQuest or stage and atlas.questChainTitle(chain, id) == stage)
        if not duplicate then preserved[#preserved + 1] = line end
    end
    return table.concat(preserved, "\n"):match("^%s*(.-)%s*$")
end
function ui.questChainSummary(chain)
    return ui.questChainLink(chain.finalQuest)
end

function ui.questProgressHeading(section, missing)
    if not section.progressAlternatives then return atlas.guideQuestName(section.progressQuest.id, missing) end
    local titles, seen = {}, {}
    for _, alternative in ipairs(section.progressAlternatives) do
        local title = atlas.guideQuestName(alternative.progressQuest.id, missing)
        local faction = alternative.progressQuest.faction
        if faction == "Alliance" or faction == "Horde" then
            title = title .. " (" .. atlas.L(faction == "Alliance" and "UI_ALLIANCE" or "UI_HORDE") .. ")"
        end
        if not seen[title] then
            titles[#titles + 1], seen[title] = title, true
        end
    end
    return table.concat(titles, " / ")
end
local questStepStatus = { complete = "SOURCE_COMPLETED", active = "SOURCE_IN_PROGRESS", incomplete = "SOURCE_INCOMPLETE" }

function ui.questChainTooltip(chain, grant, hoveredQuestID, visibleNote, reward)
    local english = atlas.getLocale() == "enUS"
    local name = atlas.guideQuestName(chain.finalQuest)
    if not reward then
        local rewardName = atlas.getLocale() ~= "ruRU" and chain.englishRewardName or chain.rewardName
        reward = atlas.cardItemIcons(atlas.sourceItemReference(chain.reward, rewardName)):gsub("|H[^|]+|h(.-)|h", "%1")
    end
    local details = {}
    if hoveredQuestID ~= chain.finalQuest then
        details[#details + 1] = atlas.L("SOURCE_FINAL_QUEST", "|cffffd200" .. name .. "|r")
    end
    local condition = atlas.sourcePointCondition(grant)
    if condition and condition ~= visibleNote then details[#details + 1] = condition end
    local complete, total, _, _, states, _, known = atlas.questChainProgress(chain, chain.stageTitle ~= nil)
    if known and complete > 0 then details[#details + 1] = atlas.L("UI_COMPLETED_COUNT", complete, total) end
    if states then
        local prerequisite = chain.prerequisite
        local group = english and prerequisite.englishGroup or prerequisite.group
        details[#details + 1] = atlas.L("SOURCE_REQUIRES") .. ": " .. group .. " · |cffffd200" .. atlas.guideQuestName(prerequisite.id) .. "|r"
        for index, id in ipairs(chain.quests) do
            local status = questStepStatus[states[id]]
            details[#details + 1] = ("%d. |cffffd200%s|r · %s"):format(index,
                id == chain.finalQuest and name or atlas.guideQuestName(id), status and atlas.L(status) or "—")
        end
    end
    details[#details + 1] = ui.rewardText(reward)
    if hoveredQuestID and grant.pickupNote then
        details[#details + 1] = "|cffa2b1bc" .. grant.pickupNote .. "|r"
    end
    return table.concat(details, "\n")
end

-- Displayed probability; low-to-high contrast against the dark card.
ui.chances = {
    { limit = 1, color = { .73, .76, .79 }, label = "UI_CHANCE_UP_TO_1" },
    { limit = 5, color = { .48, .87, .63 }, label = "UI_CHANCE_1_TO_5" },
    { limit = 20, color = { .51, .76, .99 }, label = "UI_CHANCE_5_TO_20" },
    { limit = 60, color = { .78, .66, .99 }, label = "UI_CHANCE_20_TO_60" },
    { limit = 100, color = { 1, .79, .36 }, label = "UI_CHANCE_60_TO_100" },
}

function ui.probabilityColor(fraction)
    for _, tier in ipairs(ui.chances) do
        if fraction * 100 <= tier.limit then return tier.color end
    end
    return ui.muted
end

ui.chanceFlavors = {
    "UI_ATTEMPT_MILESTONE_START", "UI_ATTEMPT_MILESTONE_FIRST_LAP", "UI_ATTEMPT_MILESTONE_FAMILIAR_TRAIL", "UI_ATTEMPT_MILESTONE_RECOGNITION",
    "UI_ATTEMPT_MILESTONE_TALLY", "UI_ATTEMPT_MILESTONE_HALFWAY", "UI_ATTEMPT_MILESTONE_HOME",
    "UI_ATTEMPT_MILESTONE_LOCAL", "UI_ATTEMPT_MILESTONE_EPIC", "UI_ATTEMPT_MILESTONE_LEGENDARY",
}

function ui.probabilityText(fraction, guaranteed)
    if fraction == nil then return atlas.L("UI_UNKNOWN") end
    local percent = fraction * 100
    if percent == 0 then return "0 %" end
    if guaranteed then return "100 %" end
    -- Rounding and floating-point saturation must never imply a guaranteed drop.
    local russian = atlas.getLocale() == "ruRU"
    if percent >= 99.995 then return russian and "> 99,99 %" or "> 99.99 %" end
    if percent < .005 then return russian and "< 0,01 %" or "< 0.01 %" end
    local formatted = string.format("%.2f", percent):gsub("0+$", ""):gsub("%.$", "")
    if russian then formatted = formatted:gsub("%.", ",") end
    return "≈ " .. formatted .. " %"
end

function ui.tooltipChanceLine(label, fraction, guaranteed)
    local value = ui.probabilityText(fraction, guaranteed)
    if fraction ~= nil then
        value = CreateColor(unpack(ui.probabilityColor(fraction))):WrapTextInColorCode(value)
    end
    ui.tooltipLine(atlas.L(label, value), 1, 1, 1, false)
end

function ui.tooltipChanceNotes(perAttempt, fixedRate)
    if fixedRate and perAttempt and perAttempt > 0 and perAttempt < 1 then
        ui.tooltipLine(atlas.L("UI_PER_ATTEMPT_HINT"), ui.muted[1], ui.muted[2], ui.muted[3], true)
    end
end

function ui.starterLootChance(record, starterID)
    if not record or record.item ~= starterID or type(record.rate) ~= "number" or record.rate < 1 then return end
    -- A published rate can be approximate while its eligible roll stays the same.
    local singleRoll = record.method == "NPC" and record.npcs and #record.npcs == 1
        or record.method == "LOOT_TOAST" and record.toastItems and #record.toastItems == 1
    local fixedRate = singleRoll and not (record.variants or record.unverifiedEligibility or record.contentsRate or record.overall)
    return 1 / record.rate, record.rateEstimated == true, fixedRate == true
end

function ui.place(object, parent, x, y, w, h)
    object:SetPoint("TOPLEFT", parent, "TOPLEFT", x, -y)
    object:SetSize(w, h)
    return object
end

function ui.fill(parent, x, y, w, h, color)
    local tex = parent:CreateTexture(nil, "BACKGROUND")
    ui.place(tex, parent, x, y, w, h)
    tex:SetColorTexture(unpack(color))
    return tex
end

function ui.windowBorder(frame, w, h, trimScale)
    local bronze = { .48, .40, .28 }
    local bevel = { .22, .24, .24 }
    local scale = trimScale or 1
    local function pixels(value) return math.floor(value * scale + .5) end
    local function edge()
        local texture = frame:CreateTexture(nil, "BACKGROUND")
        texture:SetColorTexture(unpack(bronze))
        if scale ~= 0 and texture.SetRoundLayoutToNearestPixel then
            texture:SetRoundLayoutToNearestPixel(true)
        end
        return texture
    end
    local top, bottom, left, right = edge(), edge(), edge(), edge()
    top:SetPoint("TOPLEFT", frame, "TOPLEFT")
    top:SetPoint("TOPRIGHT", frame, "TOPRIGHT")
    bottom:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT")
    bottom:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT")
    left:SetPoint("TOPLEFT", top, "BOTTOMLEFT")
    left:SetPoint("BOTTOMLEFT", bottom, "TOPLEFT")
    right:SetPoint("TOPRIGHT", top, "BOTTOMRIGHT")
    right:SetPoint("BOTTOMRIGHT", bottom, "TOPRIGHT")
    local function fitEdges()
        -- One physical pixel, even when a single UI unit spans several pixels.
        local thickness = 1
        if scale ~= 0 then
            local pixel = PixelUtil and PixelUtil.GetPixelToUIUnitFactor and PixelUtil.GetPixelToUIUnitFactor() or 1
            thickness = pixel / frame:GetEffectiveScale()
        end
        top:SetHeight(thickness)
        bottom:SetHeight(thickness)
        left:SetWidth(thickness)
        right:SetWidth(thickness)
    end
    fitEdges()
    if scale == 0 then return end
    for _, anchor in ipairs({ "TOPLEFT", "TOPRIGHT", "BOTTOMLEFT", "BOTTOMRIGHT" }) do
        local dx = anchor:find("LEFT") and 1 or -1
        local dy = anchor:find("TOP") and -1 or 1
        local function trim(x, y, width, height, color)
            local tex = frame:CreateTexture(nil, "BORDER")
            tex:SetPoint(anchor, frame, anchor, pixels(x) * dx, pixels(y) * dy)
            tex:SetSize(math.max(1, pixels(width)), math.max(1, pixels(height)))
            tex:SetColorTexture(unpack(color))
        end
        trim(0, 0, 32, 2, ui.gold)
        trim(0, 0, 2, 19, ui.gold)
        trim(4, 4, 17, 1, bronze)
        trim(4, 4, 1, 9, bronze)
        trim(7, 7, 3, 3, bevel)
        local ornament = frame:CreateTexture(nil, "BORDER")
        ornament:SetPoint(anchor, frame, anchor, 0, 0)
        ornament:SetSize(pixels(48), pixels(48))
        ornament:SetTexture("Interface\\AddOns\\PawAtlas\\Media\\Controls\\OrnateCorner.tga")
        ornament:SetTexCoord(dx == 1 and 0 or 1, dx == 1 and 1 or 0, dy == -1 and 0 or 1, dy == -1 and 1 or 0)
    end
    return fitEdges
end

function ui.journalWindowBackground(frame)
    local background = frame:CreateTexture(nil, "BACKGROUND", nil, -8)
    background:SetAllPoints()
    background:SetColorTexture(1, 1, 1)
    background:SetGradient("VERTICAL", CreateColor(10 / 255, 22 / 255, 35 / 255), CreateColor(11 / 255, 25 / 255, 36 / 255))
end

function ui.journalPanel(frame, trimScale)
    local background = frame:CreateTexture(nil, "BACKGROUND", nil, -8)
    background:SetAllPoints()
    background:SetColorTexture(unpack(ui.ink))
    ui.windowBorder(frame, nil, nil, trimScale)
end

-- Consume wheel input on the window background. Child lists handle their own scrolling.
function ui.captureWindowMouse(frame)
    frame:EnableMouse(true)
    frame:EnableMouseWheel(true)
    frame:SetScript("OnMouseWheel", function() end)
end

function ui.journalDialog(parent, name, width, height, closeOnOutside, escapeOwner)
    local overlay = CreateFrame("Frame", name, parent)
    overlay:SetAllPoints(parent:GetParent())
    overlay:SetFrameLevel(parent:GetFrameLevel() + 60)
    overlay:SetToplevel(true)
    ui.captureWindowMouse(overlay)
    local shade = overlay:CreateTexture(nil, "BACKGROUND")
    shade:SetPoint("TOPLEFT", overlay, "TOPLEFT", 1, -1)
    shade:SetPoint("BOTTOMRIGHT", overlay, "BOTTOMRIGHT", -1, 1)
    shade:SetColorTexture(.018, .036, .056, .72)
    if closeOnOutside then
        overlay:SetScript("OnMouseDown", function(self, button)
            if button == "LeftButton" then self:Hide() end
        end)
    end
    overlay:Hide()

    local dialog = CreateFrame("Frame", nil, overlay)
    dialog:SetPoint("CENTER", parent, "CENTER")
    dialog:SetSize(width, height)
    dialog:EnableMouse(true)
    dialog:SetFrameLevel(overlay:GetFrameLevel() + 1)
    ui.journalPanel(dialog, 0)
    -- OnHide clears pending actions. Do not reopen a stale confirmation with the journal.
    parent:HookScript("OnHide", function() overlay:Hide() end)
    if UISpecialFrames and escapeOwner then
        -- CloseSpecialWindows hides every registered window. Share one slot so
        -- Escape returns to the journal, even if the player is in combat.
        local function replace(from, to)
            for i, current in ipairs(UISpecialFrames) do
                if current == from then UISpecialFrames[i] = to; return end
            end
        end
        overlay:HookScript("OnShow", function() replace(escapeOwner, name) end)
        overlay:HookScript("OnHide", function() replace(name, escapeOwner) end)
    elseif UISpecialFrames then table.insert(UISpecialFrames, name) end
    return overlay, dialog
end

function ui.text(parent, x, y, w, h, size, value, color, guideFont, treeFont)
    local fs = parent:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    ui.place(fs, parent, x, y, w, h)
    fs.atlasGuideFont = guideFont
    fs.atlasTreeFont = treeFont
    ui.setFont(fs, size)
    ui.bindText(fs)
    fs:SetJustifyH("LEFT")
    fs:SetJustifyV("MIDDLE")
    fs:SetTextColor(unpack(color or ui.paper))
    fs:SetText(value)
    return fs
end

function ui.textTarget(text)
    local target = CreateFrame("Button", nil, text:GetParent())
    target:SetPoint("LEFT", text, "LEFT")
    target:RegisterForClicks("LeftButtonUp")
    target:EnableMouse(true)
    target:Hide()
    function target:updateBounds(visible, prefix)
        local width = text:GetStringWidth()
        if text:CanWordWrap() and text.GetWrappedWidth then width = text:GetWrappedWidth() or width end
        if prefix and prefix ~= text:GetText() then
            if not self.prefixMeasure then
                self.prefixMeasure = text:GetParent():CreateFontString(nil, "ARTWORK")
                self.prefixMeasure:Hide()
            end
            self.prefixMeasure:SetFont(text:GetFont())
            self.prefixMeasure:SetText(prefix)
            width = self.prefixMeasure:GetUnboundedStringWidth()
        end
        local height = text:GetStringHeight()
        self:SetSize(math.max(1, math.min(text:GetWidth(), width + 2)),
            math.max(1, math.min(text:GetHeight(), height + 2)))
        self:SetShown(visible and width > 0 and height > 0)
        if GameTooltip:IsOwned(self) and not self:IsMouseOver() then GameTooltip:Hide() end
    end
    return target
end

function ui.locationLink(text)
    local target = ui.textTarget(text)
    local function hide(self)
        if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
    end
    target:SetScript("OnLeave", hide)
    target:SetScript("OnHide", hide)
    target:SetScript("OnEnter", function(self)
        if not self.mapID and not self.truncated then return end
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        local destination = self.mapID and atlas.mapName(self.mapID)
        local title = self.mapID and atlas.L("SOURCE_OPEN_MAP", destination or self.locationText) or self.locationText
        ui.tooltipTitle(title, 1, 1, 1, 1, true)
        if destination and destination ~= self.locationText then ui.tooltipLine(self.locationText, 1, 1, 1, true) end
        GameTooltip:Show()
    end)
    target:SetScript("OnClick", function(self)
        if self.mapID then hide(self); atlas.openMap(self.mapID) end
    end)
    function target:setLocation(mapID, name, truncated, keepAction)
        if self.mapID ~= mapID or self.locationText ~= name then hide(self) end
        self.mapID, self.locationText, self.truncated = mapID, name, truncated
        self:updateBounds(name and name ~= "" and name ~= "—" and (mapID or truncated or keepAction), name)
    end
    return target
end

function ui.sourceWaypointPoints(points)
    local result = {}
    for _, point in ipairs(atlas.compactSourceWaypoints(points or {})) do
        if point.navigation ~= false and atlas.hasSourceCoordinates(point) then
            result[#result + 1] = point
        end
    end
    return result
end
function ui.waypointGroupSize(points)
    local count, seen = 0, {}
    for _, point in ipairs(points or {}) do
        if point.navigation ~= false and atlas.hasSourceCoordinates(point) then
            local key = ("%d:%.17g:%.17g"):format(point.map, point.x, point.y)
            if not seen[key] then seen[key], count = true, count + 1 end
        end
    end
    return count
end
function ui.waypointTooltip(point, points)
    if point.kind == "caveEntrance" then ui.tooltipLine(atlas.L("SOURCE_CAVE_ENTRANCE"), unpack(ui.gold)) end
    ui.tooltipLine(atlas.L("UI_SET_SELECTED_WAYPOINT_HINT"))
    if ui.waypointGroupSize(points) > 1 then
        ui.tooltipLine(atlas.hasTomTomWaypoints() and atlas.L("UI_SET_ALL_WAYPOINTS_HINT") or atlas.bulkWaypointUnavailableText(),
            unpack(ui.muted))
    end
end

function ui.tooltipRareLocation(point)
    local note = point and atlas.rareEncounterNotes[point.npc]
    if note then
        local hint = atlas.getLocale() == "enUS" and note.englishHint or note.hint
        ui.tooltipSourceText(hint, ui.muted)
    end
end
function ui.waypointAction(mount, point, points, button)
    if button == "RightButton" then
        if atlas.hasTomTomWaypoints() and ui.waypointGroupSize(points) > 1 then
            return atlas.L("UI_WAYPOINTS_PLACED", atlas.addSourceWaypoints(points, mount))
        end
    else
        return atlas.openSource(mount, point)
    end
end

function ui.pagerArrow(pager, x, width, height, direction, onMove)
    local arrow = ui.place(CreateFrame("Button", nil, pager), pager, x, 0, width, height)
    -- These larger chevrons sit below the digits when their font boxes are centered.
    local label = ui.text(arrow, 0, -2, width, height, 20, direction < 0 and "‹" or "›", ui.gold)
    label:SetJustifyH("CENTER")
    arrow:SetScript("OnClick", function() onMove(direction) end)
    arrow:SetScript("OnEnter", function(self)
        if self:IsEnabled() then label:SetTextColor(1, .91, .65) end
    end)
    local function reset(self) label:SetTextColor(unpack(self:IsEnabled() and ui.gold or ui.muted)) end
    arrow:SetScript("OnDisable", reset)
    arrow:SetScript("OnEnable", reset)
    arrow:SetScript("OnLeave", reset)
    arrow:SetScript("OnHide", reset)
    return arrow
end
function ui.pointPager(parent, x, y, onMove)
    local pager = ui.place(CreateFrame("Frame", nil, parent), parent, x, y, 108, 21)
    local navigationLevel = parent:GetFrameLevel() + 3
    pager:SetFrameLevel(navigationLevel)
    local pointCounter = ui.text(pager, 22, 0, 64, 22, 12, "", ui.muted)
    pointCounter:SetJustifyH("CENTER")
    local pointHelp = ui.place(CreateFrame("Frame", nil, pager), pager, 22, 0, 64, 22)
    pointHelp:SetFrameLevel(navigationLevel + 1)
    pointHelp:EnableMouse(true)
    pointHelp:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        ui.tooltipTitle(atlas.L("SOURCE_MAP_LOCATIONS"))
        ui.tooltipLine(pointCounter:GetText())
        GameTooltip:Show()
    end)
    local function hideTooltip(self) if GameTooltip:IsOwned(self) then GameTooltip:Hide() end end
    pointHelp:SetScript("OnLeave", hideTooltip)
    pointHelp:SetScript("OnHide", hideTooltip)
    local arrows = {}
    for _, direction in ipairs({ -1, 1 }) do
        local arrow = ui.pagerArrow(pager, direction < 0 and 0 or 86, 22, 22, direction, onMove)
        arrow:SetFrameLevel(navigationLevel + 1)
        arrows[#arrows + 1] = arrow
    end
    function pager:setPage(index, count)
        pointCounter:SetText(count > 0 and index .. " / " .. count or "")
        for _, arrow in ipairs(arrows) do arrow:SetEnabled(count > 1) end
    end
    return pager
end

function ui.waypointButton(parent, onClick, appendTooltip)
    local button = CreateFrame("Button", nil, parent)
    button:SetSize(108, 28)
    local pin = ui.icon(button, 13, 4, 20, "Place")
    pin:SetVertexColor(unpack(ui.gold))
    button.caption = ui.text(button, 0, 0, 0, 28, 14, "", ui.gold)
    button.caption:SetWordWrap(false)
    button.caption:SetMaxLines(1)
    function button:setCoordinates(text)
        self.caption:SetText(text)
        local gap = 2
        local width = math.ceil(self.caption:GetUnboundedStringWidth())
        -- The waypoint artwork has a transparent leading margin (7 of 32 texels).
        -- Centre the visible diamond and numbers together under the pager.
        local pinWidth = pin:GetWidth()
        local left = (self:GetWidth() - pinWidth - gap - width - pinWidth * 7 / 32) / 2
        pin:ClearAllPoints()
        pin:SetPoint("LEFT", self, "LEFT", left, 0)
        self.caption:ClearAllPoints()
        self.caption:SetPoint("LEFT", pin, "RIGHT", gap, 0)
        self.caption:SetSize(width, 28)
    end
    button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    button:SetScript("OnClick", onClick)
    function button:refreshTooltip()
        if not self.point then return end
        self.caption:SetTextColor(1, .91, .65)
        pin:SetVertexColor(1, .91, .65)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        ui.waypointTooltip(self.point, self.points)
        if appendTooltip then appendTooltip(self.point) end
        GameTooltip:Show()
    end
    function button:clearTooltip()
        self.caption:SetTextColor(unpack(ui.gold))
        pin:SetVertexColor(unpack(ui.gold))
        if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
    end
    button:SetScript("OnEnter", button.refreshTooltip)
    button:SetScript("OnLeave", button.clearTooltip)
    button:SetScript("OnHide", button.clearTooltip)
    button:SetScript("OnDisable", button.clearTooltip)
    return button
end

function ui.button(parent, x, y, w, h, action)
    local btn = ui.place(CreateFrame("Button", nil, parent), parent, x, y, w, h)
    local hover = btn:CreateTexture(nil, "HIGHLIGHT")
    hover:SetAllPoints()
    hover:SetColorTexture(1, 1, 1, .05)
    btn:SetHighlightTexture(hover)
    btn:SetScript("OnClick", action)
    return btn
end

local controls = "Interface\\AddOns\\PawAtlas\\Media\\Controls\\"
local nativeIcons = {
    Boss = { texture = "Interface\\TargetingFrame\\UI-TargetingFrame-Skull" },
    Rare = { atlas = "VignetteKill", texture = "Interface\\WorldMap\\Skull_64Grey" },
    Vendor = { texture = "Interface\\GossipFrame\\VendorGossipIcon" },
    Auction = { texture = "Interface\\GossipFrame\\AuctioneerGossipIcon" },
    Shop = { atlas = "UI-HUD-MicroMenu-Shop-Up", texture = "Interface\\Buttons\\UI-MicroButton-BStore-Up" },
    Raid = { atlas = "Raid", texture = "Interface\\Minimap\\Raid" },
    Dungeon = { atlas = "Dungeon", texture = "Interface\\Minimap\\Dungeon" },
    Place = { atlas = "Waypoint-MapPin-Untracked", texture = "Interface\\Minimap\\Minimap-Waypoint-MapPin-Untracked" },
    Chance = { texture = "Interface\\Buttons\\UI-GroupLoot-Dice-Up" },
    Achievement = { texture = "Interface\\AchievementFrame\\UI-Achievement-Shields-NoPoints", crop = { 0, 62/128, 0, 58/128 } },
    Quest = { texture = "Interface\\GossipFrame\\AvailableQuestIcon" },
    QuestGiver = { texture = "Interface\\GossipFrame\\GossipGossipIcon" },
    ObjectiveComplete = { atlas = "ui-questtracker-tracker-check", texture = "Interface\\RaidFrame\\ReadyCheck-Ready" },
    Lock = { texture = "Interface\\Buttons\\LockButton-Locked-Up", crop = { 6/32, 25/32, 6/32, 25/32 } },
    Unlock = { texture = "Interface\\Buttons\\LockButton-Unlocked-Up", crop = { 6/32, 25/32, 6/32, 25/32 } },
}

-- Keep the caller's crop when downscaling artwork with transparent padding.
function ui.setFilteredTexture(texture, path)
    texture:SetTexture(path, "CLAMP", "CLAMP", "TRILINEAR")
    if texture.SetSnapToPixelGrid then
        texture:SetSnapToPixelGrid(false)
        texture:SetTexelSnappingBias(0)
    end
end

-- MapLegendFrame, QuestUtils, AchievementUI and the native loot-roll controls
-- provide these client assets. Built-in paths also cover an unavailable atlas.
function ui.setIcon(texture, name)
    local native = nativeIcons[name]
    texture:SetTexCoord(0, 1, 0, 1)
    if native then
        local available = native.atlas and (not C_Texture or not C_Texture.GetAtlasInfo or C_Texture.GetAtlasInfo(native.atlas))
        if available then texture:SetAtlas(native.atlas, false)
        else
            texture:SetTexture(native.texture)
            if native.crop then texture:SetTexCoord(unpack(native.crop)) end
        end
    else
        ui.setFilteredTexture(texture, controls .. name .. ".tga")
    end
end

-- Nine slices keep the bevel and corners crisp at any panel size.
function ui.surface(parent, x, y, w, h, gold, asset)
    local textures = {}
    local sourceCard = asset == "SourceCard" or asset == "SourceInlay"
    local corner = math.min(sourceCard and 14 or 10, math.floor(math.min(w, h) / 3))
    local cut = sourceCard and 16/128 or 12/128
    local xs, ys = {0, corner, w - corner, w}, {0, corner, h - corner, h}
    local uv = {0, cut, 1-cut, 1}
    for row = 1, 3 do
        for col = 1, 3 do
            local tex = parent:CreateTexture(nil, "BACKGROUND", nil, 1)
            ui.place(tex, parent, x + xs[col], y + ys[row], xs[col+1]-xs[col], ys[row+1]-ys[row])
            tex:SetTexture(controls .. (asset or (gold and "OrnateGold" or "OrnatePanel")) .. ".tga")
            tex:SetTexCoord(uv[col], uv[col+1], uv[row], uv[row+1])
            textures[#textures+1] = tex
        end
    end
    return textures
end

local sourceTints = {
    loot = { .44, .79, .50 }, Raid = { .40, .86, .48 }, Rare = { .24, .81, .64 },
    Dungeon = { .43, .76, .62 }, quest = { 1, .73, .21 }, achievement = { .30, .73, .96 },
    profession = { .77, .51, .94 }, purchase = { .64, .84, .32 }, history = { .57, .61, .66 },
    fishing = { .27, .74, .84 }, pvp = { .90, .39, .39 }, event = { .96, .57, .31 },
    progress = { .43, .71, .85 }, promotion = { .84, .51, .71 }, unknown = { .65, .66, .62 },
}

function ui.sourceCardSurface(parent, x, y, width, height)
    local face = ui.surface(parent, x, y, width, height, false, "SourceCard")
    local inlay = ui.surface(parent, x, y, width, height, false, "SourceInlay")
    for _, texture in ipairs(inlay) do texture:SetDrawLayer("BACKGROUND", 2) end
    local skin = {}
    function skin:setShown(shown)
        if self.shown == shown then return end
        self.shown = shown
        for i = 1, #face do
            face[i]:SetShown(shown)
            inlay[i]:SetShown(shown)
        end
    end
    function skin:setRoute(route, strength)
        local historical = route.state == "historical" or route.state == "unavailable"
        local tint = historical and sourceTints.history or sourceTints[route.icon] or sourceTints[route.key] or sourceTints.unknown
        strength = strength or 1
        if self.tint == tint and self.strength == strength then return end
        self.tint, self.strength = tint, strength
        for _, texture in ipairs(inlay) do texture:SetVertexColor(tint[1], tint[2], tint[3], strength) end
    end
    function skin:setHeight(newHeight)
        if height == newHeight then return end
        height = newHeight
        for _, slices in ipairs({ face, inlay }) do
            for col = 1, 3 do
                slices[3 + col]:SetHeight(height - 2*slices[col]:GetHeight())
                local bottom = slices[6 + col]
                bottom:ClearAllPoints()
                bottom:SetPoint("TOPLEFT", slices[3 + col], "BOTTOMLEFT")
            end
        end
    end
    return skin
end

local fieldTint = { .61, .70, .87 }

function ui.fieldSurface(parent, x, y, w, h)
    local textures = ui.surface(parent, x, y, w, h, true)
    for _, texture in ipairs(textures) do texture:SetVertexColor(unpack(fieldTint)) end
    return textures
end

-- Dropdowns sit above existing content and need an opaque, distinct surface.
function ui.dropdownSurface(parent)
    local textures = {}
    local background = parent:CreateTexture(nil, "BACKGROUND", nil, 1)
    background:SetAllPoints(parent)
    background:SetColorTexture(.055, .075, .105, 1)
    textures[1] = background
    for _, edge in ipairs({ "TOP", "BOTTOM", "LEFT", "RIGHT" }) do
        local line = parent:CreateTexture(nil, "BORDER", nil, 1)
        line:SetColorTexture(.25, .32, .42, 1)
        if edge == "TOP" or edge == "BOTTOM" then
            line:SetPoint(edge .. "LEFT", parent, edge .. "LEFT", 0, 0)
            line:SetPoint(edge .. "RIGHT", parent, edge .. "RIGHT", 0, 0)
            line:SetHeight(1)
        else
            line:SetPoint("TOP" .. edge, parent, "TOP" .. edge, 0, 0)
            line:SetPoint("BOTTOM" .. edge, parent, "BOTTOM" .. edge, 0, 0)
            line:SetWidth(1)
        end
        textures[#textures + 1], textures[edge] = line, line
    end
    return textures
end

function ui.characterClassColor(record)
    local class = record and record.class
    local color = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
    return color and { color.r, color.g, color.b } or ui.paper
end

local function hidePinTooltip(pin)
    if GameTooltip:IsOwned(pin) then GameTooltip:Hide() end
end
local function updatePin(pin)
    pin.shade:SetShown(pin.hovered == true)
    pin.icon:SetColorTexture(unpack(pin.hovered and { 1, .90, .63 } or pin.pinned and ui.gold or ui.muted))
    pin.center:SetShown(not pin.pinned)
end
local function showPinTooltip(pin)
    if not pin.guid then return end
    GameTooltip:SetOwner(pin, "ANCHOR_TOP")
    ui.tooltipTitle(atlas.L(pin.pinned and "UI_UNPIN_CHARACTER" or "UI_PIN_CHARACTER"))
    GameTooltip:Show()
end

function ui.characterPinButton(row, x, y, list)
    local pin = ui.button(row, x, y, 28, 28, function(self)
        local character = row.item
        if not character or not character.guid then return end
        hidePinTooltip(self)
        atlas.setAccountCharacterPinned(character.guid, not character.pinned)
    end)
    pin.shade = ui.fill(pin, 0, 0, 28, 28, { .92, .76, .44, .12 })
    pin.shade:Hide()
    pin.icon = ui.fill(pin, 8, 8, 12, 12, ui.muted)
    pin.icon:SetDrawLayer("ARTWORK")
    pin.icon:SetRotation(math.pi / 4)
    pin.center = ui.fill(pin, 11, 11, 6, 6, ui.ink)
    pin.center:SetDrawLayer("ARTWORK", 1)
    pin.center:SetRotation(math.pi / 4)
    pin:ClearHighlightTexture()
    pin:EnableMouseWheel(true)
    pin:SetScript("OnMouseWheel", function(_, delta) list:scroll(-delta) end)
    pin:SetScript("OnEnter", function(self)
        self.hovered = true
        updatePin(self)
        showPinTooltip(self)
    end)
    local function clearPinHover(self)
        self.hovered = false
        updatePin(self)
        hidePinTooltip(self)
    end
    pin:SetScript("OnLeave", clearPinHover)
    pin:SetScript("OnHide", clearPinHover)
    function pin:setCharacter(character)
        if self.guid ~= character.guid then hidePinTooltip(self) end
        self.guid, self.pinned = character.guid, character.pinned
        self:SetShown(self.guid ~= nil)
        updatePin(self)
        if self.hovered and self:IsMouseOver() then showPinTooltip(self) end
    end
    return pin
end

local classIconSheet = "Interface\\GLUES\\CHARACTERCREATE\\UI-CHARACTERCREATE-CLASSES"

function ui.inlineClassIcon(class)
    if not class or class == "" then return "|TInterface\\Icons\\INV_Misc_QuestionMark:14:14|t" end
    local coords = CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[class]
    return coords and ("|T%s:14:14:0:0:256:256:%.0f:%.0f:%.0f:%.0f|t"):format(
        classIconSheet, coords[1] * 256, coords[2] * 256, coords[3] * 256, coords[4] * 256)
        or ("|A:classicon-%s:14:14|a"):format(class:lower())
end

function ui.classColoredName(name, class)
    local color = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
    return color and color.colorStr and ("|c" .. color.colorStr .. name .. "|r") or name
end

function ui.mountClassLabel(mount)
    local name, class = atlas.mountClassName(mount)
    if not class then return name end
    return ui.inlineName(ui.inlineClassIcon(class) .. " " .. ui.classColoredName(name, class))
end

function ui.setCharacterClassIcon(texture, record, framed)
    local coords = record and record.class and CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[record.class]
    texture:SetTexture(coords and classIconSheet
        or "Interface\\Icons\\INV_Misc_QuestionMark")
    if framed and coords then
        -- Each cell includes a silver bevel. Crop inside that cell for a custom rim.
        local left, right, top, bottom = unpack(coords)
        local dx, dy = (right - left) * .1, (bottom - top) * .1
        texture:SetTexCoord(left + dx, right - dx, top + dy, bottom - dy)
    elseif framed then
        texture:SetTexCoord(.08, .92, .08, .92)
    else
        texture:SetTexCoord(unpack(coords or { 0, 1, 0, 1 }))
    end
    texture:SetVertexColor(1, 1, 1)
end

function ui.setWarbandIcon(icon)
    icon:SetWidth(icon:GetHeight() * 43 / 49)
    -- Crop the campfire cell in UIWarbandsIcons2x to its visible artwork.
    icon:SetTexture(5855107)
    icon:SetTexCoord(2 / 128, 45 / 128, 4 / 64, 53 / 64)
end

-- The toast scales as a whole; a continuous texture avoids filtered slice seams.
function ui.rewardFrame(parent, x, y, w, h)
    local texture = parent:CreateTexture(nil, "BACKGROUND", nil, 0)
    ui.place(texture, parent, x, y, w, h)
    texture:SetTexture(controls .. "CollectionRewardFrame.tga")
    texture:SetVertexColor(.76, .76, .76)
    local paw = ui.brandIcon(parent, x + w / 2 - 18, y + 3, 36)
    paw:SetDrawLayer("BACKGROUND", 1)
    paw:SetVertexColor(.96, .79, .55)
end

function ui.icon(parent, x, y, size, name)
    local texture = parent:CreateTexture(nil, "ARTWORK")
    ui.place(texture, parent, x, y, size, size)
    ui.setIcon(texture, name)
    return texture
end

function ui.collectionModeIcon(parent, x, y, isWarMode, width, height)
    local u = isWarMode and 418 or 366
    local icon = ui.place(parent:CreateTexture(nil, "ARTWORK"), parent, x, y, width, height)
    icon:SetTexture(controls .. "CollectionHeader.tga")
    icon:SetTexCoord(u / 512, (u + 48) / 512, 0, 44 / 64)
    -- Both sprites include a dark rectangular backing. Keep only the round badge.
    local mask = parent:CreateMaskTexture()
    mask:SetTexture(controls .. "Settings\\active.tga", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    mask:SetSize(width, width)
    mask:SetPoint("CENTER", icon)
    icon:AddMaskTexture(mask)
    return icon
end

function ui.crossButton(parent, x, y, width, height, onClick, tooltip, animateClose, glyphSize)
    local button = ui.place(CreateFrame("Button", nil, parent), parent, x, y, width, height)
    glyphSize = glyphSize or 20
    local glyph = ui.icon(button, math.floor((width - glyphSize) / 2), math.floor((height - glyphSize) / 2), glyphSize, "Close")
    local turn, halo = 0
    if animateClose then
        halo = button:CreateTexture(nil, "BACKGROUND")
        halo:SetTexture(controls .. "SoftGlow.tga")
        halo:SetVertexColor(1, .08, .04)
        halo:SetPoint("CENTER", glyph)
        halo:SetSize(38, 36)
    end
    local function draw(value)
        turn = value
        local r, g, b = unpack(ui.muted)
        glyph:SetRotation(-math.pi / 2 * value)
        glyph:SetVertexColor(r + (1 - r) * value, g + (.29 - g) * value, b + (.22 - b) * value)
        halo:SetAlpha(.58 * value)
    end
    local function setHover(hovered)
        if not halo then glyph:SetVertexColor(unpack(hovered and ui.gold or ui.muted)); return end
        local from, goal = turn, hovered and 1 or 0
        if ui.reduceMotion then draw(goal); return end
        ui.transition(button, hovered and .36 or .25, function(t) draw(from + (goal - from) * t) end)
    end
    local function leave()
        glyph:SetAlpha(1)
        if tooltip and GameTooltip:IsOwned(button) then GameTooltip:Hide() end
    end
    local function idle()
        if halo then
            ui.stopTransition(button)
            draw(0)
        else glyph:SetVertexColor(unpack(ui.muted)) end
        leave()
    end
    idle()
    button:SetScript("OnClick", onClick)
    button:SetScript("OnEnter", function(self)
        setHover(true)
        if tooltip then
            ui.setTooltipOwner(self)
            ui.tooltipTitle(atlas.L(tooltip))
            ui.showTooltip(self)
        end
    end)
    button:SetScript("OnLeave", function() setHover(false); leave() end)
    button:SetScript("OnHide", idle)
    button:SetScript("OnMouseDown", function(_, key)
        if key == "LeftButton" then glyph:SetAlpha(.65) end
    end)
    button:SetScript("OnMouseUp", function() glyph:SetAlpha(1) end)
    return button
end

function ui.squareIcon(parent, x, y, size, color)
    local border = ui.fill(parent, x, y, size, size, color or { .025, .035, .04, 1 })
    border:SetDrawLayer("ARTWORK", -1)
    local icon = parent:CreateTexture(nil, "ARTWORK")
    -- Round both textures on the same pixel grid, including after scale changes.
    if border.SetRoundLayoutToNearestPixel then
        border:SetRoundLayoutToNearestPixel(true)
        icon:SetRoundLayoutToNearestPixel(true)
    end
    local inset = math.max(1, math.floor(size / 36 + .5))
    icon:SetPoint("TOPLEFT", border, "TOPLEFT", inset, -inset)
    icon:SetPoint("BOTTOMRIGHT", border, "BOTTOMRIGHT", -inset, inset)
    return icon, border
end

-- Square item artwork gets a thin slot rim, not the wide bevel of a panel.
function ui.itemIcon(parent, x, y, size)
    local slot = ui.place(CreateFrame("Frame", nil, parent), parent, x, y, size, size)
    ui.fill(slot, 0, 0, size, size, { .025, .035, .04, 1 })
    local rim = {}
    for _, edge in ipairs({ { 0, 0, size, 1 }, { 0, size - 1, size, 1 },
        { 0, 1, 1, size - 2 }, { size - 1, 1, 1, size - 2 } }) do
        local line = ui.fill(slot, edge[1], edge[2], edge[3], edge[4], ui.gold)
        line:SetDrawLayer("BORDER")
        rim[#rim + 1] = line
    end
    local icon = slot:CreateTexture(nil, "ARTWORK")
    ui.place(icon, slot, 3, 3, size - 6, size - 6)
    icon:SetTexCoord(.08, .92, .08, .92)
    return icon, rim, slot
end

-- Draw the chevron independently of the selected font's glyph coverage.
function ui.dropdownArrow(parent, x, y, size)
    local arrow = ui.place(CreateFrame("Frame", nil, parent), parent, x, y, size, size)
    local thickness = size <= 12 and 1 or 2
    local left = ui.fill(arrow, size * .15, size * .45, size * .4, thickness, ui.gold)
    local right = ui.fill(arrow, size * .4, size * .45, size * .4, thickness, ui.gold)
    left:SetDrawLayer("ARTWORK")
    right:SetDrawLayer("ARTWORK")
    local angle
    local function draw(value)
        angle = value
        left:SetRotation(angle)
        right:SetRotation(-angle)
    end
    function arrow:SetUp(up, animate)
        local from, goal = angle, up and math.pi / 4 or -math.pi / 4
        if animate and self:IsVisible() then
            ui.transition(self, .14, function(t) draw(from + (goal - from) * t) end)
        else
            ui.stopTransition(self)
            draw(goal)
        end
    end
    arrow:SetUp(false)
    function arrow:SetColor(color)
        left:SetColorTexture(unpack(color)); right:SetColorTexture(unpack(color))
    end
    return arrow
end

function ui.brandIcon(parent, x, y, size)
    local texture = parent:CreateTexture(nil, "ARTWORK")
    ui.place(texture, parent, x, y, size, size)
    texture:SetTexture("Interface\\AddOns\\PawAtlas\\Media\\Brand\\"
        .. (size <= 34 and "MountAtlasMinimap.tga" or "MountAtlasHeader.tga"))
    return texture
end

local buttonUV = { 0, 12/128, 1-12/128, 1 }
local function buttonStrips(parent, x, y, w, h, row, layer)
    local strips = {}
    local edge = math.min(10, math.floor(w / 3), math.floor(h / 3))
    local xs = { 0, edge, w-edge, w }
    for i = 1, 3 do
        local texture = parent:CreateTexture(nil, layer, nil, 1)
        ui.place(texture, parent, x + xs[i], y, xs[i+1] - xs[i], h)
        texture:SetTexture(controls .. "JournalButtons.tga")
        texture:SetTexCoord(buttonUV[i], buttonUV[i+1], row/8, (row+1)/8)
        strips[i] = texture
    end
    return strips
end
local function centerActionLabel(button, icon, text, measured, inset)
    local contentWidth = 18 - 2*inset + 6
    local width = math.min(measured, math.max(1, button:GetWidth()-contentWidth-12))
    text:SetWidth(width + 1)
    icon:ClearAllPoints()
    icon:SetPoint("LEFT", button, "LEFT", math.floor((button:GetWidth()-contentWidth-width)/2+.5)-inset, 0)
end

local function actionButton(parent, x, y, w, h, label, icon, callback)
    local button = ui.place(CreateFrame("Button", nil, parent), parent, x, y, w, h)
    button:SetScript("OnClick", callback)
    if icon then
        button.glyph = ui.icon(button, label and 10 or (w - 19) / 2, (h - 19) / 2, 19, icon)
        button.glyph:SetDrawLayer("OVERLAY")
    end
    if label then
        button.caption = ui.text(button, 3, 0, w - 6, h, 14, label)
        button.caption:SetJustifyH("CENTER")
        if icon then
            local text = button.caption
            button.glyph:SetSize(18, 18)
            text:SetMaxLines(1)
            text:SetWordWrap(false)
            text:ClearAllPoints()
            text:SetPoint("LEFT", button.glyph, "RIGHT", 6, 0)
            local function layout()
                centerActionLabel(button, button.glyph, text, math.ceil(text:GetUnboundedStringWidth()), 0)
            end
            hooksecurefunc(text, "SetText", layout)
            button:HookScript("OnShow", layout)
            layout()
        end
    end
    return button
end

local function ornateAction(parent, x, y, w, h, label, icon, callback, field)
    local button = actionButton(parent, x, y, w, h, label, icon, callback)
    local compact = h <= 40
    local surface, glow
    if compact then
        surface = buttonStrips(button, 0, 0, w, h, 0, "BACKGROUND")
        glow = buttonStrips(button, -2, -2, w + 4, h + 4, 4, "BORDER")
    else
        surface = ui.surface(button, 0, 0, w, h)
        glow = ui.surface(button, -2, -2, w + 4, h + 4, true, "OrnateGlow")
        for _, texture in ipairs(glow) do texture:SetDrawLayer("BORDER") end
    end
    local active, hovered, pressed = false, false, false
    local function updateSurface()
        local highlight = hovered and button:IsEnabled()
        local row = ((field or active) and 2 or 0) + (highlight and 1 or 0)
        local tint = pressed and .85 or (field and active and 1.14 or 1)
        local color = field and fieldTint
        for i, texture in ipairs(surface) do
            if compact then
                texture:SetTexCoord(buttonUV[i], buttonUV[i+1], row/8, (row+1)/8)
            else
                local name = ((field or active) and "OrnateGold" or "OrnatePanel") .. (highlight and "Hover" or "")
                texture:SetTexture(controls .. name .. ".tga")
            end
            if color then
                texture:SetVertexColor(color[1] * tint, color[2] * tint, color[3] * tint)
            else texture:SetVertexColor(tint, tint, tint) end
        end
        local light = button:IsEnabled() and not pressed and ((active or field) and (highlight and .85 or .45) or (highlight and .35 or 0)) or 0
        for _, texture in ipairs(glow) do texture:SetAlpha(light) end
        if button.glyph then button.glyph:SetVertexColor(unpack((active or highlight) and ui.gold or ui.paper)) end
        if button.caption then button.caption:SetTextColor(unpack((active or highlight) and ui.paper or ui.muted)) end
    end
    local function resetHover() hovered, pressed = false, false; updateSurface() end
    button:SetScript("OnEnter", function() hovered = true; updateSurface() end)
    button:SetScript("OnLeave", resetHover)
    button:SetScript("OnHide", resetHover)
    button:SetScript("OnDisable", resetHover)
    button:SetScript("OnEnable", resetHover)
    button:SetScript("OnMouseDown", function() pressed = button:IsEnabled(); updateSurface() end)
    button:SetScript("OnMouseUp", function() pressed = false; hovered = button:IsMouseOver(); updateSurface() end)
    function button:setActive(value)
        active = value
        updateSurface()
    end
    button:setActive(false)
    return button
end

local flatButtonUV = { 2, 7, 9, 14 }

function ui.stopTransition(frame, channel)
    local timer = frame[channel or "atlasTransition"]
    if timer then timer:SetScript("OnUpdate", nil) end
end

function ui.transition(frame, duration, draw, channel)
    channel = channel or "atlasTransition"
    local timer = frame[channel]
    if not timer then
        timer = CreateFrame("Frame", nil, frame)
        timer:EnableMouse(false)
        frame[channel] = timer
    end
    local age = 0
    timer:SetScript("OnUpdate", function(self, elapsed)
        age = age + elapsed
        local t = math.min(age / duration, 1)
        if t == 1 then self:SetScript("OnUpdate", nil) end
        draw(t * (2 - t), t)
    end)
    draw(0, 0)
end

function ui.stopToggleBurst(button)
    ui.stopTransition(button, "toggleBurst")
    if button.toggleSparks then
        for _, spark in ipairs(button.toggleSparks) do spark.dot:Hide() end
    end
end

function ui.playToggleBurst(button, anchor, delay)
    if ui.reduceMotion or not button:IsVisible() then return end
    if not button.toggleSparks then
        button.toggleSparks = {}
        for i = 1, 8 do
            local angle = (i - .5) * math.pi / 4
            local dot = button:CreateTexture(nil, "OVERLAY", nil, 2)
            ui.setIcon(dot, "Settings\\active")
            dot:SetSize(3, 3)
            button.toggleSparks[i] = { dot = dot, x = math.cos(angle), y = math.sin(angle) }
        end
        button:HookScript("OnHide", ui.stopToggleBurst)
    end
    local duration = delay + .256
    ui.transition(button, duration, function(_, t)
        local burst = (t * duration - delay) / .256
        local radius = 5 + 7 * burst * (2 - burst)
        local alpha = math.min(1, burst * 5) * (1 - burst)
        for _, spark in ipairs(button.toggleSparks) do
            if burst > 0 and t < 1 then
                spark.dot:SetPoint("CENTER", anchor, "CENTER", radius * spark.x, radius * spark.y)
                spark.dot:SetAlpha(alpha)
                spark.dot:Show()
            else spark.dot:Hide() end
        end
    end, "toggleBurst")
end

function ui.filterIndicator(button, right)
    local ring = button:CreateTexture(nil, "ARTWORK")
    ui.setIcon(ring, "Settings\\inactive")
    ring:SetSize(16, 16)
    if right then ring:SetPoint("RIGHT", button, "RIGHT", -right, 0)
    else ring:SetPoint("CENTER") end
    local center = button:CreateTexture(nil, "ARTWORK")
    ui.setIcon(center, "Settings\\inactive")
    center:SetSize(12, 12)
    center:SetPoint("CENTER", ring)
    center:SetVertexColor(.09, .11, .14)
    local fill = button:CreateTexture(nil, "OVERLAY")
    ui.setIcon(fill, "Settings\\active")
    fill:SetPoint("CENTER", ring)
    local amount, goal = 0, 0
    local function draw(value)
        amount = value
        local diameter = math.max(1, 16 * value)
        fill:SetSize(diameter, diameter)
        fill:SetShown(value > 0)
        ring:SetShown(value < 1)
        center:SetShown(value < 1)
    end
    local function finish()
        ui.stopTransition(button)
        draw(goal)
    end
    button:HookScript("OnHide", finish)
    return function(active)
        ui.stopToggleBurst(button)
        goal = active and 1 or 0
        if ui.reduceMotion or not button:IsVisible() then finish(); return end
        local start = amount
        ui.transition(button, active and .16 or .15, function(eased)
            draw(start + (goal - start) * eased)
        end)
        if active then ui.playToggleBurst(button, ring, .064) end
    end
end

function ui.flatButtonSkin(button, primary, warmFill)
    local skin, slices = {}, {}
    button.flatSkin = skin
    for row = 1, 3 do
        slices[row] = {}
        for column = 1, 3 do
            local slice = button:CreateTexture(nil, "BACKGROUND", nil, 1)
            slice:SetTexture(controls .. "FlatButtons.tga")
            slices[row][column] = slice
        end
    end

    -- Keep the corners at their native size whenever the button is large enough.
    local topLeft, top, topRight = unpack(slices[1])
    local left, fill, right = unpack(slices[2])
    local bottomLeft, bottom, bottomRight = unpack(slices[3])
    topLeft:SetPoint("TOPLEFT", button)
    topRight:SetPoint("TOPRIGHT", button)
    bottomLeft:SetPoint("BOTTOMLEFT", button)
    bottomRight:SetPoint("BOTTOMRIGHT", button)
    top:SetPoint("TOPLEFT", topLeft, "TOPRIGHT")
    top:SetPoint("TOPRIGHT", topRight, "TOPLEFT")
    bottom:SetPoint("BOTTOMLEFT", bottomLeft, "BOTTOMRIGHT")
    bottom:SetPoint("BOTTOMRIGHT", bottomRight, "BOTTOMLEFT")
    left:SetPoint("TOPLEFT", topLeft, "BOTTOMLEFT")
    left:SetPoint("BOTTOMLEFT", bottomLeft, "TOPLEFT")
    right:SetPoint("TOPRIGHT", topRight, "BOTTOMRIGHT")
    right:SetPoint("BOTTOMRIGHT", bottomRight, "TOPRIGHT")
    fill:SetPoint("TOPLEFT", topLeft, "BOTTOMRIGHT")
    fill:SetPoint("BOTTOMRIGHT", bottomRight, "TOPLEFT")

    local function setCornerSize(_, width, height)
        local cornerWidth = math.min(5, width / 3)
        local cornerHeight = math.min(5, height / 3)
        topLeft:SetSize(cornerWidth, cornerHeight)
        topRight:SetSize(cornerWidth, cornerHeight)
        bottomLeft:SetSize(cornerWidth, cornerHeight)
        bottomRight:SetSize(cornerWidth, cornerHeight)
        top:SetHeight(cornerHeight)
        bottom:SetHeight(cornerHeight)
        left:SetWidth(cornerWidth)
        right:SetWidth(cornerWidth)
    end
    button:HookScript("OnSizeChanged", setCornerSize)
    setCornerSize(button, button:GetSize())

    local active, hovered, pressed = false, button:IsVisible() and button:IsMouseOver(), false
    local spriteOffset
    local paletteTop = warmFill and 0 or 16
    local selection, weight
    local tint, desaturated = { 1, 1, 1 }, false
    local function style(slice)
        slice:SetDesaturated(desaturated)
        slice:SetVertexColor(unpack(tint))
    end
    local function setWeight(value)
        weight = value
        for _, layer in ipairs(selection) do layer:SetAlpha(value) end
    end
    local function paint()
        local enabled = button:IsEnabled()
        local gold = primary or active
        local state = not enabled and 3 or pressed and 2 or hovered and 1 or 0
        local offset = ((gold and not selection and 4 or 0) + state) * 16
        if offset ~= spriteOffset then
            for row, parts in ipairs(slices) do
                for column, slice in ipairs(parts) do
                    slice:SetTexCoord((offset + flatButtonUV[column]) / 128,
                        (offset + flatButtonUV[column + 1]) / 128,
                        (paletteTop + flatButtonUV[row]) / 32, (paletteTop + flatButtonUV[row + 1]) / 32)
                    if selection then
                        selection[(row - 1) * 3 + column]:SetTexCoord((64 + offset + flatButtonUV[column]) / 128,
                            (64 + offset + flatButtonUV[column + 1]) / 128,
                            (paletteTop + flatButtonUV[row]) / 32, (paletteTop + flatButtonUV[row + 1]) / 32)
                    end
                end
            end
            spriteOffset = offset
        end
        if skin.onStateChanged then skin.onStateChanged(enabled, gold, hovered) end
    end
    function skin:animatePress()
        -- Inset the skin only. The hit area, menu anchors and font size stay fixed.
        local amount, pressing = 0, false
        local function draw(value)
            amount = value
            local x, y = 2 * value, 1.25 * value
            topLeft:SetPoint("TOPLEFT", button, "TOPLEFT", x, -y)
            topRight:SetPoint("TOPRIGHT", button, "TOPRIGHT", -x, -y)
            bottomLeft:SetPoint("BOTTOMLEFT", button, "BOTTOMLEFT", x, y)
            bottomRight:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -x, y)
        end
        local function release()
            if pressing or amount == 0 then return end
            local from = amount
            ui.transition(button, .15, function(t) draw(from * (1 - t)) end, "atlasPress")
        end
        button:HookScript("OnMouseDown", function(_, key)
            if key ~= "LeftButton" or not button:IsEnabled() then return end
            local from = amount
            pressing = true
            ui.transition(button, .065, function(t)
                draw(from + (1 - from) * t)
                if t == 1 then
                    pressing = false
                    if not pressed then release() end
                end
            end, "atlasPress")
        end)
        button:HookScript("OnMouseUp", function(_, key) if key == "LeftButton" then release() end end)
        button:HookScript("OnLeave", release)
        local function reset()
            ui.stopTransition(button, "atlasPress")
            pressing = false
            draw(0)
        end
        button:HookScript("OnHide", reset)
        button:HookScript("OnDisable", reset)
    end
    function skin:animateSelection()
        if selection then return end
        selection = {}
        for _, parts in ipairs(slices) do
            for _, slice in ipairs(parts) do
                local layer = button:CreateTexture(nil, "BACKGROUND", nil, 2)
                layer:SetTexture(controls .. "FlatButtons.tga")
                layer:SetAllPoints(slice)
                selection[#selection + 1] = layer
                style(layer)
            end
        end
        setWeight(active and 1 or 0)
        spriteOffset = nil
        paint()
        button:HookScript("OnHide", function()
            ui.stopTransition(button)
            setWeight(active and 1 or 0)
        end)
    end
    function skin:setActive(value)
        value = not not value
        if active == value then paint(); return end
        active = value
        if selection then
            local start, target = weight, active and 1 or 0
            if button:IsVisible() and start ~= target then
                ui.transition(button, .12 * math.abs(target - start), function(t)
                    setWeight(start + (target - start) * t)
                end)
            else
                ui.stopTransition(button)
                setWeight(target)
            end
        end
        paint()
    end
    function skin:setColor(color)
        tint, desaturated = color or (primary and fieldTint) or { 1, 1, 1 }, color ~= nil
        for _, parts in ipairs(slices) do
            for _, slice in ipairs(parts) do style(slice) end
        end
        if selection then
            for _, layer in ipairs(selection) do style(layer) end
        end
    end

    local function clear() hovered, pressed = false, false; paint() end
    local function updateHover() hovered, pressed = button:IsMouseOver(), false; paint() end
    button:HookScript("OnEnter", function() hovered = true; paint() end)
    button:HookScript("OnLeave", clear)
    button:HookScript("OnHide", clear)
    button:HookScript("OnShow", updateHover)
    button:HookScript("OnDisable", clear)
    button:HookScript("OnEnable", updateHover)
    button:HookScript("OnMouseDown", function(_, mouseButton)
        if mouseButton == "LeftButton" then pressed = button:IsEnabled(); paint() end
    end)
    button:HookScript("OnMouseUp", function(_, mouseButton)
        if mouseButton == "LeftButton" then updateHover() end
    end)
    paint()
    return skin
end

local function paintButtonContents(button, enabled, active, hovered, idleGlyph)
    local emphasis = enabled and (active or hovered)
    if button.glyph then
        local color = emphasis and ui.gold or idleGlyph
        button.glyph:SetVertexColor(color[1], color[2], color[3], enabled and 1 or .50)
    end
    if button.caption then
        local color = emphasis and ui.paper or ui.muted
        button.caption:SetTextColor(color[1], color[2], color[3], enabled and 1 or .65)
    end
end

function ui.action(parent, x, y, w, h, label, icon, callback, field, warmFill)
    if h > 40 or (not label and icon) then
        return ornateAction(parent, x, y, w, h, label, icon, callback, field)
    end
    local button = actionButton(parent, x, y, w, h, label, icon, callback)
    local skin = ui.flatButtonSkin(button, field, warmFill)
    skin.onStateChanged = function(enabled, active, hovered)
        paintButtonContents(button, enabled, active, hovered, ui.paper)
    end
    function button:setActive(value) skin:setActive(value) end
    skin:setColor(nil)
    button:setActive(false)
    return button
end

-- Anchor paired actions to the middle, including dialogs that resize on open.
function ui.dialogAction(parent, side, bottom, label, icon, callback, warmFill)
    local button = ui.action(parent, 0, 0, 168, 34, label, icon, callback, nil, warmFill)
    local left = side == "LEFT"
    button:ClearAllPoints()
    button:SetPoint(left and "BOTTOMRIGHT" or "BOTTOMLEFT", parent, "BOTTOM", left and -9 or 9, bottom)
    return button
end

-- Align the icon and caption as one unit. Reserve both lock labels so a click
-- never moves the button, even when their translated lengths differ.
function ui.settingsAction(parent, right, y, h, art, title, action, alternate, fixedWidth)
    local button = ui.action(parent, 0, y, 100, h, nil, nil, action)
    button:ClearAllPoints()
    button:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -right, -y)
    local icon = ui.icon(button, 0, (h-18)/2, 18, art)
    if art == "VisibilityOn" then icon:SetVertexColor(unpack(ui.gold)) end
    -- The lock artwork has four transparent pixels on each side at this size.
    local inset = art == "Settings\\locked" and 4 or art == "VisibilityOn" and 3 or 0
    local contentWidth = 18 - 2*inset + 6
    local text = ui.text(button, 0, 0, 0, h, h == 32 and 15 or 14, title)
    text:SetMaxLines(1)
    text:SetWordWrap(false)
    text:ClearAllPoints()
    text:SetPoint("LEFT", icon, "RIGHT", 6-inset, 0)
    local path, size, normalWidth, alternateWidth, state
    function button:fit(second)
        local font, height = text:GetFont()
        if path ~= font or size ~= height then
            path, size = font, height
            text:SetText(title)
            normalWidth = math.ceil(text:GetUnboundedStringWidth())
            alternateWidth = normalWidth
            if alternate then
                text:SetText(alternate)
                alternateWidth = math.ceil(text:GetUnboundedStringWidth())
            end
            self:SetWidth(fixedWidth or 24 + contentWidth + math.max(normalWidth, alternateWidth))
        elseif state == second then return end
        state = second
        text:SetText(second and alternate or title)
        centerActionLabel(self, icon, text, second and alternateWidth or normalWidth, inset)
    end
    button:fit()
    button:HookScript("OnShow", function() button:fit(state) end)
    return button, icon
end

local function journalTabRule(tab, w, h)
    local rule = ui.place(CreateFrame("Frame", nil, tab), tab, 3, h - 1, w - 6, 2)
    rule:EnableMouse(false)
    local clear = CreateColor(.78, .51, .19, 0)
    local gold = CreateColor(.98, .78, .39, .95)
    for _, left in ipairs({ true, false }) do
        local line = rule:CreateTexture(nil, "ARTWORK")
        line:SetColorTexture(1, 1, 1)
        line:SetHeight(1)
        line:SetPoint(left and "LEFT" or "RIGHT", rule, left and "LEFT" or "RIGHT")
        line:SetPoint(left and "RIGHT" or "LEFT", rule, "CENTER", left and -8 or 8, 0)
        line:SetGradient("HORIZONTAL", left and clear or gold, left and gold or clear)
    end
    local jewel = rule:CreateTexture(nil, "ARTWORK")
    jewel:SetSize(7, 7)
    jewel:SetPoint("CENTER")
    jewel:SetColorTexture(unpack(ui.gold))
    jewel:SetRotation(math.pi / 4)
    local inset = rule:CreateTexture(nil, "OVERLAY")
    inset:SetSize(3, 3)
    inset:SetPoint("CENTER")
    inset:SetColorTexture(unpack(ui.ink))
    inset:SetRotation(math.pi / 4)
    return rule
end

-- Animate the pages and needle independently of the fixed book and compass rim.
local function journalTabMotion(tab, icon, size)
    local detail = tab:CreateTexture(nil, "ARTWORK", nil, 1)
    tab.glyphDetail = detail
    if icon == "TabCompass" then
        ui.setIcon(detail, "TabNeedle")
        detail:SetAllPoints(tab.glyph)
        return function(t)
            -- One clockwise turn, then ease back from a small overshoot.
            local p = math.min(1, t / .84)
            local turn = (2 * math.pi + .14) * p * p * (3 - 2 * p)
            if t > .84 then turn = .14 * ((1 - t) / .16)^2 end
            detail:SetRotation(-turn)
        end
    end
    ui.setIcon(detail, "TabBookmark")
    local scale, parts = size / 32, {}
    -- Narrow strips let the outer edge lift while the page stays bound at the spine.
    for i = 1, 8 do
        local strip = tab:CreateTexture(nil, "ARTWORK", nil, 2)
        strip:SetColorTexture(1, .71 + .03 * i, .31 + .055 * i)
        parts[i] = strip
    end
    return function(t)
        -- Turn two pages and reveal the ribbon as the second page lands.
        local p = math.min(1, math.max(0, (t - .62) / .38))
        local length = 8.5 * (1 - (1 - p)^2 * math.cos(5 * p))
        detail:SetAlpha(p > 0 and 1 or 0)
        detail:SetSize(3.9 * size / 24, math.max(.01, length * size / 24))
        detail:SetPoint("CENTER", tab.glyph, "CENTER", 5.4 * size / 24, (7.5 - length / 2) * size / 24)
        if t < .76 then
            local phase = (t % .38) / .38
            local angle = math.pi * phase
            local lift, span = math.sin(angle), 11 * math.cos(angle)
            local alpha = .88 * math.min(1, phase * 7, (1 - phase) * 7)
            local last = 0
            for i, strip in ipairs(parts) do
                local u = i / #parts
                local x = span * u + 2 * lift * math.sin(math.pi * u)
                local rise = 2 * u + lift * (5 * u + 2 * math.sin(math.pi * u))
                strip:SetPoint("TOPLEFT", tab.glyph, "TOPLEFT", (16.5 + math.min(last, x)) * scale, (rise - 8.5) * scale)
                strip:SetSize(math.abs(x - last) * scale + .45, 17 * scale)
                strip:SetAlpha(alpha)
                last = x
            end
        else
            for _, strip in ipairs(parts) do strip:SetAlpha(0) end
        end
    end
end

function ui.tab(parent, x, y, w, h, label, icon, callback, glowScale, centerCaption, slideGroup)
    local tab = ui.place(CreateFrame("Button", nil, parent), parent, x, y, w, h)
    local navigation = slideGroup and slideGroup.journalNavigation
    local ornate = navigation or slideGroup and slideGroup.ornate
    local gear = icon == "Settings"
    local glyphSize = (navigation or gear) and 23 or 18
    local glow = tab:CreateTexture(nil, "BACKGROUND")
    glow:SetPoint("BOTTOM", tab, "BOTTOM", 0, -5)
    glow:SetHeight(14)
    glow:SetTexture(controls .. "SoftGlow.tga")
    glow:SetVertexColor(1, .65, .20)
    local edge = ornate and journalTabRule(tab, w, h) or ui.fill(tab, 3, h - 1, w - 6, 2, ui.gold)
    if ornate then
        glow:ClearAllPoints()
        glow:SetPoint("CENTER", edge)
        glow:SetHeight(22)
    end
    if label then
        tab.caption = ui.text(tab, 0, 0, w, h, 15, label)
        tab.caption:SetMaxLines(1)
        if centerCaption or not icon then tab.caption:SetJustifyH("CENTER") end
    end
    if icon then tab.glyph = ui.icon(tab, 0, 0, glyphSize, icon) end
    local sliding
    local function layoutContents(width)
        local inset = math.max(4, math.floor((width - 102) / 2))
        local glyphLeft = label and inset or (width - glyphSize) / 2
        local captionLeft = icon and inset + 24 or 3
        local captionWidth = width - captionLeft - 3
        if centerCaption and tab.caption then
            local glyphSpace = icon and glyphSize + 6 or 0
            captionLeft = glyphSpace + 3
            captionWidth = width - captionLeft - 3
            local textWidth = math.min(captionWidth, tab.caption:GetUnboundedStringWidth())
            glyphLeft = (width - textWidth - glyphSpace) / 2
        end
        if not sliding then edge:SetWidth(width - 6) end
        glow:SetWidth(width * .75)
        if tab.glyph then
            tab.glyph:ClearAllPoints()
            tab.glyph:SetPoint("LEFT", tab, "LEFT", glyphLeft, 0)
        end
        if tab.caption then
            tab.caption:ClearAllPoints()
            tab.caption:SetPoint("LEFT", tab, "LEFT", captionLeft, 0)
            tab.caption:SetWidth(captionWidth)
        end
    end
    function tab:setTabWidth(width)
        self:SetWidth(width)
        layoutContents(width)
    end
    if centerCaption and tab.caption then
        tab.caption:SetWordWrap(false)
        hooksecurefunc(tab.caption, "SetText", function() layoutContents(tab:GetWidth()) end)
    end
    tab:setTabWidth(w)
    local active, hovered = false, false
    local hoverAmount = 0
    local halo
    if navigation or gear then
        halo = tab:CreateTexture(nil, "BACKGROUND")
        halo:SetTexture(controls .. "SoftGlow.tga")
        halo:SetVertexColor(1, .61, .15)
        halo:SetPoint("CENTER", tab.glyph)
        halo:SetSize(44, 36)
    end
    local motion = navigation and journalTabMotion(tab, icon, glyphSize)
    if motion then motion(1) end
    local function paint()
        local hover = (gear or navigation) and hoverAmount or hovered and 1 or 0
        glow:SetAlpha((active and .36 or .13 * hover) * (glowScale or 1))
        edge:SetAlpha(active and 1 or .35 * hover)
        if gear or navigation then
            local tint = active and 1 or hover
            local muted, gold = ui.muted, ui.gold
            local r = muted[1] + (gold[1] - muted[1]) * tint
            local g = muted[2] + (gold[2] - muted[2]) * tint
            local b = muted[3] + (gold[3] - muted[3]) * tint
            tab.glyph:SetVertexColor(r, g, b)
            if gear then
                tab.glyph:SetRotation(-math.pi / 4 * hover)
                halo:SetAlpha(.22 * tint + .24 * hover)
            else
                tab.glyphDetail:SetVertexColor(r, g, b)
                halo:SetAlpha(active and .24 or .14 * hover)
            end
        elseif tab.glyph then
            tab.glyph:SetVertexColor(unpack((active or hovered) and ui.gold or ui.muted))
        end
        if tab.caption then
            local color = ornate and active and ui.gold or (active or hovered) and ui.paper or ui.muted
            tab.caption:SetTextColor(unpack(color))
        end
    end
    local function settleGlyph()
        ui.stopTransition(tab, "atlasGlyph")
        motion(1)
        paint()
    end
    local function resetUnderline()
        ui.stopTransition(tab)
        sliding = nil
        edge:ClearAllPoints()
        edge:SetPoint("TOPLEFT", tab, "TOPLEFT", 3, 1 - h)
        edge:SetWidth(tab:GetWidth() - 6)
    end
    local function slideUnderline(left, width)
        local origin = tab:GetLeft()
        if not left or not origin or not active or not tab:IsVisible() then return end
        local start = left - origin
        sliding = true
        ui.transition(tab, .16, function(t)
            if t == 1 then resetUnderline(); return end
            edge:ClearAllPoints()
            edge:SetPoint("TOPLEFT", tab, "TOPLEFT", start + (3 - start) * t, 1 - h)
            edge:SetWidth(width + (tab:GetWidth() - 6 - width) * t)
        end)
    end
    function tab:setActive(value)
        local previous = slideGroup and slideGroup.current
        if slideGroup then
            if value then slideGroup.current = self
            elseif slideGroup.current == self then slideGroup.current = nil end
            if active and not value then resetUnderline() end
        end
        local changed = active ~= value
        active = value
        paint()
        if navigation and changed then
            if not active or not self:IsVisible() then settleGlyph(); return end
            if previous and previous ~= self and previous:IsVisible() then
                slideUnderline(previous.underline:GetLeft(), previous.underline:GetWidth())
            end
            if ui.reduceMotion then settleGlyph(); return end
            ui.transition(self, .84, function(_, t)
                if t == 1 then settleGlyph(); return end
                motion(t)
                halo:SetAlpha(.24 + .18 * math.sin(math.pi * t))
            end, "atlasGlyph")
        end
    end
    if slideGroup then tab.underline = edge end
    if slideGroup and not navigation then
        tab:SetScript("OnClick", function(self, ...)
            local previous = slideGroup.current
            local left, width
            if previous and previous ~= self and previous:IsVisible() then
                left, width = previous.underline:GetLeft(), previous.underline:GetWidth()
            end
            callback(self, ...)
            slideUnderline(left, width)
        end)
    else tab:SetScript("OnClick", callback) end
    local function setHover(value)
        hovered = value
        if not gear and not navigation then paint(); return end
        local from, goal = hoverAmount, value and 1 or 0
        if ui.reduceMotion then hoverAmount = goal; paint(); return end
        ui.transition(tab, navigation and .18 or value and .36 or .25, function(t)
            hoverAmount = from + (goal - from) * t
            paint()
        end, navigation and "atlasTabHover" or "atlasGlyph")
    end
    tab:SetScript("OnEnter", function() setHover(true) end)
    tab:SetScript("OnLeave", function() setHover(false) end)
    tab:SetScript("OnHide", function()
        if slideGroup then resetUnderline() end
        if navigation then ui.stopTransition(tab, "atlasTabHover") end
        if gear then ui.stopTransition(tab, "atlasGlyph") end
        hovered, hoverAmount = false, 0
        if navigation then settleGlyph() else paint() end
    end)
    paint()
    return tab
end

function ui.check(parent, x, y)
    local badge = parent:CreateTexture(nil, "OVERLAY")
    ui.place(badge, parent, x, y, 21, 21)
    ui.setIcon(badge, "ObjectiveComplete")
    badge:Hide()
    return badge
end

function ui.resetButton(parent, x, y, callback, tooltip)
    local button = ui.place(CreateFrame("Button", nil, parent), parent, x, y, 32, 32)
    local icon = ui.icon(button, 4, 4, 24, "Reset")
    icon:SetAlpha(.8)
    button:SetScript("OnClick", callback)
    button:SetScript("OnEnter", function(self)
        icon:SetAlpha(1)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        ui.tooltipTitle(atlas.L(tooltip or "SETTINGS_RESET_TO_DEFAULT"))
        GameTooltip:Show()
    end)
    local function clearHover(self)
        icon:SetAlpha(.8)
        icon:SetVertexColor(1, 1, 1)
        if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
    end
    button:SetScript("OnLeave", clearHover)
    button:SetScript("OnHide", clearHover)
    button:SetScript("OnDisable", clearHover)
    button:SetScript("OnMouseDown", function() icon:SetVertexColor(.7, .7, .7) end)
    button:SetScript("OnMouseUp", function() icon:SetVertexColor(1, 1, 1) end)
    return button
end
