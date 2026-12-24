-- Run from the repository root: lua5.1 tools/check.lua [addon-directory] [version-tag]
-- Checks source files or an extracted release without executing addon code.
assert(_VERSION == "Lua 5.1", "This check requires Lua 5.1")
local root, tag = arg[1] or ".", arg[2]
local runtime = { Core = true, Data = true, Libs = true, Locales = true, Media = true, UI = true }

local function read(path)
    local file, err = io.open(root .. "/" .. path, "rb")
    assert(file, err)
    local text = file:read("*a")
    file:close()
    return text:gsub("^\239\187\191", "")
end

local function safePath(path)
    assert(not path:match("^/") and not path:find(":", 1, true), "Invalid path: " .. path)
    for part in path:gmatch("[^/]+") do
        assert(part ~= ".." and part ~= ".", "Invalid path: " .. path)
    end
    return path
end

-- Keep source artwork in Git. Only explicit texture paths in the packager's
-- ignore list may be absent from an extracted addon.
local sourceArt, ignoring = {}, false
local metadata = io.open(root .. "/.pkgmeta", "rb")
local packaged = not metadata
if metadata then metadata:close() end
for line in io.lines(".pkgmeta") do
    if line:match("^%S") then ignoring = line:match("^ignore:%s*$") end
    local path = ignoring and line:match("^%s*%-%s+(Media/[%w_/.-]+%.tga)%s*$")
    if path then sourceArt[safePath(path)] = true end
end
local tracked, luaCount = {}, 0
local listing = assert(io.popen("git ls-files", "r"))
for path in listing:lines() do
    path = path:gsub("\r$", "")
    tracked[path] = true
    local directory = path:match("^([^/]+)/")
    if sourceArt[path] and packaged then
        local file = io.open(root .. "/" .. path, "rb")
        if file then file:close(); error("Unexpected source artwork in package: " .. path) end
    elseif runtime[directory] or path == "PawAtlas.toc" or path:match("^[^/]+%-LICENSE%.txt$") then
        local source = read(safePath(path))
        if path:match("%.lua$") then
            assert(loadstring(source, "@" .. path))
            luaCount = luaCount + 1
        end
    end
end
listing:close()
for path in pairs(sourceArt) do assert(tracked[path], "Unknown artwork in .pkgmeta: " .. path) end
assert(tracked["PawAtlas.toc"] and luaCount > 0, "No tracked addon files; run from the repository root")

local version, icon, entries = nil, nil, 0
for line in (read("PawAtlas.toc") .. "\n"):gmatch("([^\n]*)\n") do
    line = line:match("^%s*(.-)%s*$")
    local value = line:match("^## Version:%s*(.+)$")
    if value then
        assert(not version, "Duplicate TOC version")
        version = value
    end
    icon = line:match("^## IconTexture:%s*(.+)$") or icon
    if line ~= "" and not line:match("^#") then
        local path = safePath(line:gsub("\\", "/"))
        assert(tracked[path], "Untracked TOC entry: " .. path)
        read(path)
        entries = entries + 1
    end
end
assert(entries > 0, "Empty TOC")
local major, minor, patch = (version or ""):match("^(%d+)%.(%d+)%.(%d+)$")
assert(major and not major:match("^0%d") and not minor:match("^0%d") and not patch:match("^0%d"),
    "TOC version must be MAJOR.MINOR.PATCH without leading zeroes")
local prerelease = false
if tag and tag ~= "v" .. version then
    local base, suffix = tag:match("^v(%d+%.%d+%.%d+)(.+)$")
    local channel, number = (suffix or ""):match("^[.-](%a+)(.*)$")
    assert(base == version and (channel == "alpha" or channel == "beta" or channel == "rc")
        and (number == "" or number:match("^%.[1-9]%d*$")),
        "Tag must match v" .. version .. " with optional alpha, beta or rc suffix")
    prerelease = true
end
assert(icon, "Missing TOC icon")
local iconPath = icon:gsub("\\", "/"):match("^Interface/AddOns/PawAtlas/(.+)$")
assert(iconPath and tracked[iconPath], "Invalid or untracked TOC icon")
read(safePath(iconPath))
for _, art in ipairs({ "Media/Brand/EventCalendar.tga", "Media/Illustrations/Fleshwing.tga" }) do
    assert(tracked[art] and #read(art) > 18, "Missing catalog artwork: " .. art)
end

-- Font paths are built at runtime. Check the files and their notices in the ZIP too.
for _, name in ipairs({
    "EUI Highway.ttf", "EUI Highway Black.ttf", "EUI Highway Caps.ttf", "BlueHighwayMix-OFL-and-CC0.txt",
    "EUI Geometric.ttf", "AdventorMix-OFL-and-GUST.txt", "EUI Grotesk Bold.ttf", "Arimo-OFL.txt",
    "FiraSans Medium.ttf", "FiraSans-OFL.txt", "README.txt",
}) do
    local path = "Media/Fonts/" .. name
    assert(tracked[path] and #read(path) > 0, "Missing font or license: " .. path)
end

-- These controls reference their textures from Lua rather than through the TOC.
for _, name in ipairs({
    "FlatButtons.tga", "PlannerButtons.tga", "ShareLinks.tga", "BrokerModes.tga", "SoftGlow.tga",
    "EventClockRays.tga", "SpawnWindow.tga", "LimitedOffer.tga", "HeldItemBag.tga", "HeldItemBagOpen.tga",
    "GuideScroll.tga", "GuideScrollGlow.tga", "GuideScrollMotion.tga", "CollectionHeader.tga",
    "TreeBook.tga", "TreeSections.tga", "TreePages.tga", "HuntBlades.tga", "HuntFilters.tga", "HeaderTrim.tga",
    "Settings/row-mask.tga", "Settings/on.tga", "Settings/off.tga", "Settings/knob.tga",
    "Settings/active.tga", "Settings/inactive.tga", "Settings/locked.tga", "Settings/unlocked.tga",
    "Settings/profiles.tga", "Settings/chevron.tga", "Settings/speaker.tga", "Settings/trash.tga",
    "Settings/save.tga", "Settings/apply.tga", "Settings/code.tga", "Settings/import.tga", "Settings/export.tga",
    "Settings/message.tga", "Settings/review.tga", "Settings/summary.tga", "Settings/details.tga",
    "Settings/navigation.tga", "Settings/rename.tga",
    "TabBook.tga", "TabBookmark.tga", "TabCompass.tga", "TabNeedle.tga", "Loot.tga",
}) do
    local path = "Media/Controls/" .. name
    assert(tracked[path], "Untracked button texture: " .. path)
    assert(#read(path) > 18, "Empty button texture: " .. path)
end

if root == "." then
    local output = os.getenv("GITHUB_OUTPUT")
    if output then
        local file = assert(io.open(output, "a"))
        file:write("version=", version, "\n")
        file:write("prerelease=", tostring(prerelease), "\n")
        file:close()
    end
end
print(("Lua 5.1: %d files passed; TOC, resources and version %s passed (%s)"):format(luaCount, version, root))
