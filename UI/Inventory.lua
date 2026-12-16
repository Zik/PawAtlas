local _, atlas = ...
local ui = atlas.ui

local function visible(frame)
    return frame and not frame:IsForbidden() and frame:IsVisible()
end

-- Only highlight a live slot of this character. Layouts may recycle a button
-- before they update its icon, or keep off-screen rows in a scroll box.
local function matches(item, button, bag, index, drawn, viewport)
    if issecretvalue and (issecretvalue(bag) or issecretvalue(index) or issecretvalue(drawn)) then return end
    if drawn and drawn ~= item then return end
    if type(bag) ~= "number" or bag < 0 or bag > NUM_TOTAL_BAG_FRAMES
        or type(index) ~= "number" or index < 1 then return end
    local id = C_Container.GetContainerItemID(bag, index)
    if (issecretvalue and issecretvalue(id)) or id ~= item or not visible(button) then return end
    if button:GetEffectiveAlpha() == 0 then return end
    if viewport and visible(viewport) then
        local x, y = button:GetCenter()
        if not x or not viewport:GetLeft() then return end
        local scale = button:GetEffectiveScale() / viewport:GetEffectiveScale()
        x, y = x * scale, y * scale
        if x < viewport:GetLeft() or x > viewport:GetRight()
            or y < viewport:GetBottom() or y > viewport:GetTop() then return end
    end
    return true
end

-- The skin registry appends frames when the user changes skin or bag layout.
local backpacks, inspected = {}, 0
local function matchesBaganatorSlot(item, button, drawn, viewport)
    if not visible(button) then return end
    -- Both Baganator layouts store the live bag ID on the button's parent.
    local parent = button:GetParent()
    local bag = parent and parent.GetID and parent:GetID()
    return matches(item, button, bag, button:GetID(), drawn, viewport)
end

local function baganatorSlot(window, item)
    local pool, sorter = window.liveItemButtonPool, window.sortManager
    if not (item and window.isLive and pool and pool.EnumerateActive) then return end
    if sorter and (sorter.timer or sorter.GetScript and sorter:GetScript("OnUpdate")) then return end
    for button in pool:EnumerateActive() do
        local drawn = button.BGR and button.BGR.itemID
        if (not issecretvalue or not issecretvalue(drawn)) and drawn == item then
            local ok, match = pcall(matchesBaganatorSlot, item, button, drawn, window.ScrollBox)
            if ok and match then return button end
        end
    end
end

local function baganator(item)
    local skins = Baganator and Baganator.API and Baganator.API.Skins
    if not (skins and skins.GetAllFrames) then return end
    local frames = skins.GetAllFrames()
    for i = inspected + 1, #frames do
        local entry = frames[i]
        if entry.regionType == "ButtonFrame" and entry.tags and entry.tags[1] == "backpack" then
            backpacks[#backpacks + 1] = entry.region
        end
    end
    inspected = #frames
    for _, window in ipairs(backpacks) do
        if visible(window) then
            -- Keep the known backpack visible even if a changed slot API fails.
            local ok, slot = pcall(baganatorSlot, window, item)
            return window, ok and slot or nil, true
        end
    end
end

local function bagnon(item)
    local frames = Bagnon and Bagnon.Frames
    local window = frames and frames.Get and frames:Get("inventory")
    if not (window and window[0] and visible(window)) then return end
    if item and window.ItemGroup and Bagnon.player and window:GetOwner() == Bagnon.player then
        for _, button in ipairs(window.ItemGroup.buttons) do
            if visible(button) and matches(item, button, button:GetBag(), button:GetID(),
                button.info and button.info.itemID) then return window, button end
        end
    end
    return window
end

local function betterBags(item)
    local ace = LibStub and LibStub("AceAddon-3.0", true)
    local addon = ace and ace.GetAddon and ace:GetAddon("BetterBags", true)
    local bag = addon and addon.Bags and addon.Bags.Backpack
    if not (bag and visible(bag.frame)) then return end
    if item and bag.drawnButtons then
        for row in pairs(bag.drawnButtons) do
            local data = not row.isFreeSlot and row:GetItemData()
            if data and data.itemInfo and matches(item, row.button, data.bagid, data.slotid,
                data.itemInfo.itemID, bag.scroll and bag.scroll.scrollBox) then return bag.frame, row.button end
        end
    end
    return bag.frame
end

local function elvUI(item)
    local window = ElvUI_ContainerFrame
    if not visible(window) then return end
    if item and window.Bags then
        for bag = 0, NUM_TOTAL_BAG_FRAMES do
            local slots = window.Bags[bag]
            if slots then
                for index = 1, C_Container.GetContainerNumSlots(bag) do
                    local button = slots[index]
                    if button and matches(item, button, bag, index, button.itemID) then return window, button end
                end
            end
        end
    end
    return window
end

local function ellesmereSlot(item, pool, viewport)
    if not pool then return end
    for _, button in ipairs(pool) do
        if visible(button) and matches(item, button, button:GetParent():GetID(), button:GetID(), nil, viewport) then
            return button
        end
    end
end

local function ellesmereUI(item)
    local main, reagent = visible(EUI_Bags), visible(EUI_BagsReagent)
    if not (main or reagent) then return end
    local ns = EllesmereUI and EllesmereUI._ModuleNS and EllesmereUI._ModuleNS.EllesmereUIBags
    local pools = ns and ns._bagsInternals
    if item and pools then
        if main and ns.OfflineUp and not ns.OfflineUp() then
            local slot = ellesmereSlot(item, pools.itemSlots, EUI_Bags._scrollFrame)
                or ellesmereSlot(item, ns.ListRows, EUI_Bags._scrollFrame)
            if slot then return EUI_Bags, slot end
        end
        if reagent then return EUI_BagsReagent, ellesmereSlot(item, pools.reagentSlots) end
    end
    return main and EUI_Bags or EUI_BagsReagent
end

local function blizzard(item)
    if not ContainerFrameUtil_EnumerateContainerFrames then return end
    local open
    for _, container in ContainerFrameUtil_EnumerateContainerFrames() do
        if visible(container) and container.EnumerateValidItems then
            for _, button in container:EnumerateValidItems() do
                if visible(button) then
                    local bag = button:GetBagID()
                    if bag and bag >= 0 and bag <= NUM_TOTAL_BAG_FRAMES then
                        open = container
                        if not item then return open end
                        if matches(item, button, bag, button:GetID()) then return open, button end
                    end
                end
            end
        end
    end
    return open
end

-- Visibility drives the clasp even when the item is filtered out. A changed
-- third-party API must never prevent the regular inventory toggle.
local inventories = { baganator, bagnon, elvUI, ellesmereUI, betterBags, blizzard }
function ui.visibleInventory(item)
    for _, inventory in ipairs(inventories) do
        local ok, window, slot, native = pcall(inventory, item)
        if ok and window then return window, slot, native end
    end
end

function ui.inventoryOpen()
    if ui.visibleInventory() then return true end
    -- Baganator hides the original frames under an invisible parent.
    -- Their shown flags do not track the replacement window.
    return #backpacks == 0 and IsAnyBagOpen and IsAnyBagOpen()
end
