local _, atlas = ...
local plants = atlas.dreamseedPlants or {}
local byObject, bySet = {}, {}
for id, plant in pairs(plants) do
    for _, object in ipairs(plant.objects) do byObject[object] = id end
    for _, set in ipairs(plant.sets) do bySet[set] = id end
end

local function public(value)
    if issecretvalue and issecretvalue(value) then return nil end
    if type(value) == "table" and canaccesstable and not canaccesstable(value) then return nil end
    return value
end

local function query(fn, ...)
    if type(fn) ~= "function" then return end
    local ok, value = pcall(fn, ...)
    if ok then return public(value) end
end

local function inDream()
    return C_Map and query(C_Map.GetBestMapForUnit, "player") == 2200
end

-- Planting and a name-only opening have no object ID. A position only
-- identifies the plot, never the player contributions made there.
local function nearby(radius)
    if not inDream() then return end
    local position = query(C_Map.GetPlayerMapPosition, 2200, "player")
    local x, y = position and public(position.x), position and public(position.y)
    if type(x) ~= "number" or type(y) ~= "number" then return end
    local found
    for id, plant in pairs(plants) do
        local dx, dy = (x - plant.x) * 7477.12, (y - plant.y) * 4983.33
        if dx * dx + dy * dy <= radius * radius then
            if found then return end
            found = id
        end
    end
    return found
end

local function savedPlot(character, id)
    local plots = character and character.dreamseedPlots
    local plot = type(plots) == "table" and plots[id]
    if type(plot) == "table" and plot.id == id and type(plot.startedAt) == "number"
        and (plot.maturesAt == nil or type(plot.maturesAt) == "number")
        and (plot.seed == nil or plot.seed == true) and (plot.dew == nil or plot.dew == true)
        and (plot.seed == true or plot.dew == true) then return plot end
end

function atlas.dreamseedPlotID(object, seed)
    local id = byObject[object]
    if id and (not seed or object == plants[id].objects[1]) then return id end
end

function atlas.dreamseedLoot(character, object)
    local id = object and atlas.dreamseedPlotID(object) or (not object and nearby(25))
    local plot = id and savedPlot(character, id)
    if not plot or (object and not atlas.dreamseedPlotID(object, plot.seed)) then return end
    -- A repeated loot event from the previous crop cannot spend the new one.
    if plot.maturesAt and plot.maturesAt > (query(GetServerTime) or 0) + 2 then return end
    return plot
end

local events, active = CreateFrame("Frame")
local changes = { "BAG_UPDATE_DELAYED", "CURRENCY_DISPLAY_UPDATE", "UPDATE_UI_WIDGET" }

function atlas.resetDreamseedInteraction()
    if not active then return end
    active = nil
    for _, event in ipairs(changes) do events:UnregisterEvent(event) end
end

function atlas.finishDreamseedLoot(character, plot)
    if plot and savedPlot(character, plot.id) == plot then
        character.dreamseedPlots[plot.id] = nil
        if active and active.id == plot.id and active.character == character then atlas.resetDreamseedInteraction() end
    end
end

local function credit(role)
    local character, id = active.character, active.id
    if active[role] or (role == "seed" and active.smallerSeed) or atlas.currentAttemptCharacter() ~= character then return end
    local time = query(GetServerTime)
    if type(time) ~= "number" or time <= 0 then return end
    local plot = savedPlot(character, id)
    -- Each growth lasts three minutes. A completed cache may remain unlooted
    -- much longer: a new personal contribution, not a timer, replaces it.
    if not plot or time > (plot.maturesAt or plot.startedAt + 180) + 2 then
        if type(character.dreamseedPlots) ~= "table" then character.dreamseedPlots = {} end
        plot = { id = id, startedAt = time }
        character.dreamseedPlots[id] = plot
    end
    if not plot.maturesAt then
        local growth = C_UIWidgetManager and query(C_UIWidgetManager.GetStatusBarWidgetVisualizationInfo, plants[id].growth)
        local remaining = growth and public(growth.barValue)
        if type(remaining) == "number" and remaining > 0 and remaining <= 180 then plot.maturesAt = time + remaining end
    end
    plot[role], active[role] = true, true
end

-- Bloom items have different widget IDs in different PlayerChoice sets.
local function rewardWidgets(id, set)
    local widgets = {}
    local list = set and C_UIWidgetManager and query(C_UIWidgetManager.GetAllWidgetsBySetID, set)
    for _, widget in ipairs(list or {}) do
        if public(widget) and public(widget.widgetType) == 27 and public(widget.widgetID) then
            widgets[widget.widgetID] = true
        end
    end
    if not next(widgets) then
        for _, widget in ipairs(plants[id].widgets) do widgets[widget] = true end
    end
    return widgets
end

local function observeRewards()
    if not C_UIWidgetManager then return end
    local earned = {}
    for widget in pairs(active.widgets) do
        local info = query(C_UIWidgetManager.GetItemDisplayVisualizationInfo, widget)
        local item = info and public(info.shownState) == 1 and public(info.itemInfo)
        if item then
            local id, flag = public(item.itemID), public(item.showAsEarned)
            local role
            if id == 210219 then role = "seed"
            elseif active.set and (id == 210217 or id == 210218) then active.smallerSeed = true
            elseif active.set and (id == 210224 or id == 210225 or id == 210226) then role = "dew" end
            if role and type(flag) == "boolean" then earned[role] = earned[role] or flag end
        end
    end
    for role, flag in pairs(earned) do
        -- An already checked widget can be stale after login or a previous
        -- harvest. Only a personal transition in this interaction is evidence.
        if flag and active.earned[role] == false then credit(role) end
        active.earned[role] = flag
    end
end

local function observeResources()
    -- Including storage prevents a transfer to the bank looking like a spend.
    local seeds = C_Item and query(C_Item.GetItemCount, 208047, true, false, true, true)
    if type(seeds) == "number" then
        if active.seeds and seeds < active.seeds then credit("seed") end
        active.seeds = seeds
    end
    local currency = active.set and C_CurrencyInfo and query(C_CurrencyInfo.GetCurrencyInfo, 2650)
    local dew = currency and public(currency.quantity)
    if type(dew) == "number" then
        if active.drops and dew < active.drops then credit("dew") end
        active.drops = dew
    end
end

local function expireAfter(delay)
    local context = active
    if C_Timer and C_Timer.After then
        C_Timer.After(delay, function()
            if active == context then atlas.resetDreamseedInteraction() end
        end)
    end
end

local function begin(id, set)
    local character = id and atlas.currentAttemptCharacter()
    if not character then atlas.resetDreamseedInteraction(); return end
    local planting
    if active and active.id == id and active.character == character and not active.set and set then
        -- The choice can open before BAG_UPDATE_DELAYED reports planting.
        planting = active
    end
    if active and (active.id ~= id or active.character ~= character or active.set ~= set or active.closed) then
        atlas.resetDreamseedInteraction()
    end
    if not active then
        active = { character = character, id = id, set = set, widgets = rewardWidgets(id, set), earned = {} }
        if planting then
            active.seeds, active.earned.seed = planting.seeds, planting.earned.seed
        end
        for _, event in ipairs(changes) do events:RegisterEvent(event) end
        expireAfter(set and 185 or 12)
    end
    observeRewards()
    observeResources()
end

local function choiceSet()
    if not inDream() then return end
    local choice = C_PlayerChoice and query(C_PlayerChoice.GetCurrentPlayerChoiceInfo)
    local options = choice and public(choice.options)
    for _, option in ipairs(options or {}) do
        local set = public(option) and public(option.widgetSetID)
        if bySet[set] then return set end
    end
end

events:RegisterEvent("PLAYER_CHOICE_UPDATE")
events:RegisterEvent("PLAYER_CHOICE_CLOSE")
events:RegisterEvent("PLAYER_INTERACTION_MANAGER_FRAME_SHOW")
events:RegisterEvent("PLAYER_LEAVING_WORLD")
events:RegisterUnitEvent("UNIT_SPELLCAST_CHANNEL_START", "player")
events:RegisterUnitEvent("UNIT_SPELLCAST_CHANNEL_STOP", "player")
events:RegisterUnitEvent("UNIT_SPELLCAST_INTERRUPTED", "player")
events:SetScript("OnEvent", function(_, event, first, _, third)
    if event == "PLAYER_CHOICE_UPDATE" then
        local set = choiceSet()
        begin(bySet[set], set)
    elseif event == "UNIT_SPELLCAST_CHANNEL_START" then
        -- SUCCEEDED occurs at the start of this channel, even if cancelled.
        if public(first) == "player" and public(third) == 417508 then begin(nearby(15)) end
    elseif not active then return
    elseif event == "PLAYER_LEAVING_WORLD" or (event == "PLAYER_INTERACTION_MANAGER_FRAME_SHOW"
        and not (Enum and Enum.PlayerInteractionType and public(first) == Enum.PlayerInteractionType.PlayerChoice))
        or (event == "UNIT_SPELLCAST_INTERRUPTED" and not active.set and public(third) == 417508) then
        atlas.resetDreamseedInteraction()
    elseif event == "UPDATE_UI_WIDGET" then
        if public(first) and active.widgets[public(first.widgetID)] then observeRewards() end
    elseif event == "CURRENCY_DISPLAY_UPDATE" then
        if active.set and public(first) == 2650 then
            if type(public(third)) == "number" and third < 0 then credit("dew") end
            observeResources()
        end
    elseif event == "BAG_UPDATE_DELAYED" then observeResources()
    elseif (event == "PLAYER_CHOICE_CLOSE" and active.set)
        or (event == "UNIT_SPELLCAST_CHANNEL_STOP" and not active.set and public(third) == 417508) then
        observeResources()
        observeRewards()
        active.closed = true
        expireAfter(2) -- final resource events can follow the close
    end
end)
