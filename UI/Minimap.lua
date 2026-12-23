local _, atlas = ...
local ui = atlas.ui
local L = atlas.L
local button = CreateFrame("Button", "MountAtlasMinimapButton", Minimap)
button:SetSize(34, 34)
button:SetFrameStrata("MEDIUM")
button:SetFrameLevel(8)
button:RegisterForClicks("LeftButtonUp")
button:Hide()
local shadow = ui.place(button:CreateTexture(nil, "BACKGROUND"), button, -15, -14, 64, 64)
shadow:SetTexture("Interface\\AddOns\\PawAtlas\\Media\\Brand\\MountAtlasMinimapShadow.tga")
shadow:SetDrawLayer("BACKGROUND")
shadow:SetVertexColor(1, 1, 1, .65)
local surface = ui.brandIcon(button, 1, 1, 32)
local pressed = false
local function refreshIcon(hovered)
    if pressed then surface:SetVertexColor(.62, .48, .28)
    elseif hovered then surface:SetVertexColor(1, 1, 1)
    else surface:SetVertexColor(.88, .88, .88) end
end
button:SetScript("OnMouseDown", function(_, mouseButton)
    if mouseButton == "LeftButton" then pressed = true; refreshIcon(true) end
end)
button:SetScript("OnMouseUp", function(self)
    pressed = false
    refreshIcon(self:IsMouseOver())
end)
-- GetMinimapShape convention used by LibDBIcon. Rounded corners in reading order:
-- top left, top right, bottom left, bottom right.
local roundedCorners = {
    SQUARE = { false, false, false, false },
    ["CORNER-TOPLEFT"] = { true, false, false, false },
    ["CORNER-TOPRIGHT"] = { false, true, false, false },
    ["CORNER-BOTTOMLEFT"] = { false, false, true, false },
    ["CORNER-BOTTOMRIGHT"] = { false, false, false, true },
    ["SIDE-LEFT"] = { true, false, true, false },
    ["SIDE-RIGHT"] = { false, true, false, true },
    ["SIDE-TOP"] = { true, true, false, false },
    ["SIDE-BOTTOM"] = { false, false, true, true },
    ["TRICORNER-TOPLEFT"] = { true, true, true, false },
    ["TRICORNER-TOPRIGHT"] = { true, true, false, true },
    ["TRICORNER-BOTTOMLEFT"] = { true, false, true, true },
    ["TRICORNER-BOTTOMRIGHT"] = { false, true, true, true },
}
local settings
local function updatePosition()
    local angle = settings().angle
    if type(angle) ~= "number" or angle ~= angle or math.abs(angle) == math.huge then angle = 150 end
    angle = math.rad(angle)
    local x, y = math.cos(angle), math.sin(angle)
    local w, h = Minimap:GetWidth() / 2 + 8, Minimap:GetHeight() / 2 + 8
    local shape = type(GetMinimapShape) == "function" and GetMinimapShape()
    local corners = roundedCorners[shape]
    local quadrant = (y >= 0 and 1 or 3) + (x < 0 and 0 or 1)
    -- Intersect the cursor ray with the edge, preserving the saved angle.
    local dx, dy = x / w, y / h
    local distance
    if corners and not corners[quadrant] then
        distance = 1 / math.max(math.abs(dx), math.abs(dy))
    else
        distance = 1 / math.sqrt(dx * dx + dy * dy)
    end
    button:ClearAllPoints()
    button:SetPoint("CENTER", Minimap, "CENTER", distance * x, distance * y)
end
settings = function()
    if type(MountAtlasDB) ~= "table" then MountAtlasDB = {} end
    if type(MountAtlasDB.minimap) ~= "table" then MountAtlasDB.minimap = {} end
    return MountAtlasDB.minimap
end
local dragging, dragged = false, false
button:RegisterForDrag("LeftButton")
button:SetScript("OnDragStart", function(self)
    dragging, dragged = true, true
    if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
    self:SetScript("OnUpdate", function()
        local x, y = GetCursorPosition()
        local cx, cy = Minimap:GetCenter()
        local scale = Minimap:GetEffectiveScale()
        x, y = x / scale - cx, y / scale - cy
        local angle
        if math.atan2 then angle = math.atan2(y, x)
        elseif x == 0 then angle = y >= 0 and math.pi / 2 or -math.pi / 2
        else angle = math.atan(y / x); if x < 0 then angle = angle + math.pi end end
        settings().angle = math.deg(angle) % 360
        updatePosition()
    end)
end)
local function stopDrag(self)
    dragging = false
    self:SetScript("OnUpdate", nil)
    C_Timer.After(0, function() dragged = false end)
end
button:SetScript("OnDragStop", stopDrag)
function atlas.showMinimapButton()
    settings().hide = false
    updatePosition()
    button:Show()
    if atlas.refreshMinimapSetting then atlas.refreshMinimapSetting(true) end
end
function atlas.hideMinimapButton()
    settings().hide = true
    button:Hide()
    if atlas.refreshMinimapSetting then atlas.refreshMinimapSetting(false) end
    if GameTooltip:IsOwned(button) then GameTooltip:Hide() end
end
function atlas.minimapButtonShown()
    return not settings().hide
end
function atlas.setMinimapButtonShown(shown)
    if shown then atlas.showMinimapButton() else atlas.hideMinimapButton() end
end
local function visibilityHint()
    if atlas.minimapButtonShown() then return L("SETTINGS_HIDE_MINIMAP_COMMAND") end
    return L("SETTINGS_SHOW_MINIMAP_COMMAND")
end
button:SetScript("OnClick", function(_, mouseButton)
    if dragged or mouseButton ~= "LeftButton" then return end
    if IsShiftKeyDown() then
        atlas.hideMinimapButton()
        print(L("SETTINGS_MINIMAP_HIDDEN", visibilityHint()))
    else atlas.toggleWindow() end
end)
button:SetScript("OnEnter", function(self)
    if dragging then return end
    refreshIcon(true)
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    ui.tooltipTitle(L("UI_ADDON_NAME"))
    ui.tooltipLine(L("SETTINGS_TOGGLE_ADDON_HINT"), 1, 1, 1)
    ui.tooltipLine(L("SETTINGS_HIDE_ICON_HINT"), 1, 1, 1)
    ui.tooltipLine(visibilityHint(), unpack(ui.gold))
    GameTooltip:Show()
end)
local function leave()
    pressed = false
    refreshIcon(false)
    if GameTooltip:IsOwned(button) then GameTooltip:Hide() end
end
button:SetScript("OnLeave", leave)
button:SetScript("OnHide", leave)
button:HookScript("OnHide", stopDrag)
button:RegisterEvent("PLAYER_LOGIN")
button:SetScript("OnEvent", function(self)
    updatePosition()
    self:SetShown(not settings().hide)
    self:UnregisterEvent("PLAYER_LOGIN")
    -- Other addons may install GetMinimapShape later during PLAYER_LOGIN.
    C_Timer.After(0, updatePosition)
    if hooksecurefunc and Minimap.SetMaskTexture then
        hooksecurefunc(Minimap, "SetMaskTexture", function() C_Timer.After(0, updatePosition) end)
    end
end)
Minimap:HookScript("OnSizeChanged", updatePosition)
leave()
