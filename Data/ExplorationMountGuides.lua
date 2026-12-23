local _, atlas = ...

-- Retail criterion IDs and their assets (achievement for glyphs, hidden quest for chests):
-- https://wago.tools/db2/Criteria?build=12.1.5.70688
-- https://github.com/ATTWoWAddon/AllTheThings/blob/bab4c3ddab11ddec2143d3c589b29c51c9e0c4a2/db/Standard/Categories/Zones.lua
-- https://github.com/ATTWoWAddon/AllTheThings/blob/bab4c3ddab11ddec2143d3c589b29c51c9e0c4a2/db/Standard/Categories/Delves.lua
-- https://www.wowhead.com/achievement=61584/midnight-glyph-hunter
-- https://www.wowhead.com/achievement=40702/khaz-algar-glyph-hunter

local function collection(id, spell, title, englishTitle, intro, englishIntro)
    local guide = {
        spell = spell, points = {}, sections = {},
        collection = {
            key = "collection:intro", title = title, englishTitle = englishTitle,
            introText = intro, englishIntroText = englishIntro, groups = {},
        },
    }
    atlas.mountGuides[id] = guide
    return guide
end

-- UiMap fallback for delve floors not represented in the mount journal.
local floors = {
    [2249] = { atlas.localizedField("GUIDE_EXPLORATION_FUNGAL_FOLLY"), atlas.localeText("enUS", "GUIDE_EXPLORATION_FUNGAL_FOLLY"), 2248, 4 },
    [2250] = { atlas.localizedField("GUIDE_EXPLORATION_KRIEGVALS_REST"), atlas.localeText("enUS", "GUIDE_EXPLORATION_KRIEGVALS_REST"), 2248, 4 },
    [2251] = { atlas.localizedField("GUIDE_EXPLORATION_WATERWORKS"), atlas.localeText("enUS", "GUIDE_EXPLORATION_WATERWORKS"), 2214, 4 },
    [2259] = { atlas.localizedField("GUIDE_EXPLORATION_TAK_RETHAN_ABYSS"), atlas.localeText("enUS", "GUIDE_EXPLORATION_TAK_RETHAN_ABYSS"), 2255, 4 },
    [2269] = { atlas.localizedField("GUIDE_EXPLORATION_EARTHCRAWL_MINES"), atlas.localeText("enUS", "GUIDE_EXPLORATION_EARTHCRAWL_MINES"), 2248, 4 },
    [2277] = { atlas.localizedField("GUIDE_EXPLORATION_NIGHTFALL_SANCTUM"), atlas.localeText("enUS", "GUIDE_EXPLORATION_NIGHTFALL_SANCTUM"), 2215, 4 },
    [2299] = { atlas.localizedField("GUIDE_EXPLORATION_UNDERKEEP"), atlas.localeText("enUS", "GUIDE_EXPLORATION_UNDERKEEP"), 2255, 4 },
    [2301] = { atlas.localizedField("GUIDE_EXPLORATION_SINKHOLE"), atlas.localeText("enUS", "GUIDE_EXPLORATION_SINKHOLE"), 2215, 4 },
    [2302] = { atlas.localizedField("GUIDE_EXPLORATION_DREAD_PIT"), atlas.localeText("enUS", "GUIDE_EXPLORATION_DREAD_PIT"), 2214, 4 },
    [2310] = { atlas.localizedField("GUIDE_EXPLORATION_SKITTERING_BREACH"), atlas.localeText("enUS", "GUIDE_EXPLORATION_SKITTERING_BREACH"), 2215, 4 },
    [2312] = { atlas.localizedField("GUIDE_EXPLORATION_MYCOMANCER_CAVERN"), atlas.localeText("enUS", "GUIDE_EXPLORATION_MYCOMANCER_CAVERN"), 2215, 4 },
    [2347] = { atlas.localizedField("GUIDE_EXPLORATION_SPIRAL_WEAVE"), atlas.localeText("enUS", "GUIDE_EXPLORATION_SPIRAL_WEAVE"), 2255, 4 },
    [2396] = { atlas.localizedField("GUIDE_EXPLORATION_EXCAVATION_SITE_9"), atlas.localeText("enUS", "GUIDE_EXPLORATION_EXCAVATION_SITE_9"), 2214, 4 },
    [2420] = { atlas.localizedField("GUIDE_EXPLORATION_SIDESTREET_SLUICE"), atlas.localeText("enUS", "GUIDE_EXPLORATION_SIDESTREET_SLUICE"), 2346, 4 },
    [2422] = { atlas.localizedField("GUIDE_EXPLORATION_SIDESTREET_SLUICE"), atlas.localeText("enUS", "GUIDE_EXPLORATION_SIDESTREET_SLUICE"), 2346, 4 },
    [2454] = { atlas.localizedField("GUIDE_EXPLORATION_ARCHIVAL_ASSAULT"), atlas.localeText("enUS", "GUIDE_EXPLORATION_ARCHIVAL_ASSAULT"), 2371, 4 },
    [2455] = { atlas.localizedField("GUIDE_EXPLORATION_ARCHIVAL_ASSAULT"), atlas.localeText("enUS", "GUIDE_EXPLORATION_ARCHIVAL_ASSAULT"), 2371, 4 },
    [2502] = { atlas.localizedField("GUIDE_EXPLORATION_SHADOW_ENCLAVE"), atlas.localeText("enUS", "GUIDE_EXPLORATION_SHADOW_ENCLAVE"), 2395, 4 },
    [2504] = { atlas.localizedField("GUIDE_EXPLORATION_TWILIGHT_CRYPTS"), atlas.localeText("enUS", "GUIDE_EXPLORATION_TWILIGHT_CRYPTS"), 2437, 4 },
    [2505] = { atlas.localizedField("GUIDE_EXPLORATION_GULF_MEMORY"), atlas.localeText("enUS", "GUIDE_EXPLORATION_GULF_MEMORY"), 2413, 4 },
    [2506] = { atlas.localizedField("GUIDE_EXPLORATION_SHADOWGUARD_POINT"), atlas.localeText("enUS", "GUIDE_EXPLORATION_SHADOWGUARD_POINT"), 2405, 4 },
    [2510] = { atlas.localizedField("GUIDE_EXPLORATION_GRUDGE_PIT"), atlas.localeText("enUS", "GUIDE_EXPLORATION_GRUDGE_PIT"), 2413, 3 },
    [2525] = { atlas.localizedField("GUIDE_EXPLORATION_DARKWAY"), atlas.localeText("enUS", "GUIDE_EXPLORATION_DARKWAY"), 2393, 4 },
    [2528] = { atlas.localizedField("GUIDE_EXPLORATION_SUNKILLER_SANCTUM"), atlas.localeText("enUS", "GUIDE_EXPLORATION_SUNKILLER_SANCTUM"), 2405, 4 },
    [2535] = { atlas.localizedField("GUIDE_EXPLORATION_ATALAMAN"), atlas.localeText("enUS", "GUIDE_EXPLORATION_ATALAMAN"), 2437, 4 },
    [2545] = { atlas.localizedField("GUIDE_EXPLORATION_PARHELION_PLAZA"), atlas.localeText("enUS", "GUIDE_EXPLORATION_PARHELION_PLAZA"), 2424, 4 },
    [2547] = { atlas.localizedField("GUIDE_EXPLORATION_COLLEGIATE_CALAMITY"), atlas.localeText("enUS", "GUIDE_EXPLORATION_COLLEGIATE_CALAMITY"), 2393, 4 },
    [2571] = { atlas.localizedField("GUIDE_EXPLORATION_SUNKILLER_SANCTUM"), atlas.localeText("enUS", "GUIDE_EXPLORATION_SUNKILLER_SANCTUM"), 2405, 4 },
    [2633] = { atlas.localizedField("GUIDE_EXPLORATION_RING_GLORY"), atlas.localeText("enUS", "GUIDE_EXPLORATION_RING_GLORY"), 2512, 3 },
}
for map, names in pairs(floors) do atlas.sourceUiMaps[map] = atlas.sourceUiMaps[map] or names end

local locale = atlas.getLocale()
local function placeLabel(map, names)
    -- Authored floor names already use the selected locale. DB2 has only RU and EN.
    if names == floors[map] or locale == "ruRU" or locale == "enUS" then return names[1] end
    return names[2]
end

local function point(guide, map, x, y, title, englishTitle)
    local place = atlas.sourceUiMaps[map]
    local index = #guide.points + 1
    guide.points[index] = {
        map = map, x = x, y = y, place = place[1], englishPlace = place[2],
        boss = title, englishBoss = englishTitle,
    }
    return index
end

local function group(guide, map, achievement)
    local place = atlas.sourceUiMaps[map]
    local groups, sections = guide.collection.groups, guide.sections
    local entry = {
        key = "collection:" .. achievement, first = #sections + 1,
        title = placeLabel(map, place), englishTitle = place[2],
    }
    groups[#groups + 1] = entry
    return function(id, asset, x, y, title, englishTitle, hint, englishHint, floor, parent)
        local index = point(guide, floor or map, x, y, title, englishTitle)
        if not englishTitle then
            local target = atlas.localizedPoint(guide.points[index], title)
            title, englishTitle = target.boss, target.englishBoss
        end
        local link = ("{point:%d} "):format(index)
        sections[#sections + 1] = {
            key = "criterion:" .. id, point = index, title = title, englishTitle = englishTitle,
            hint = hint, englishHint = englishHint, text = link .. hint, englishText = link .. englishHint,
            liveProgress = true, completionCriterion = { achievement = parent or achievement, id = id, asset = asset },
        }
        entry.last = #sections
    end
end

-- https://www.icy-veins.com/wow/midnight-skyriding-glyphs
-- https://www.method.gg/guides/eversong-woods-skyriding-glyph-locations
-- https://www.method.gg/guides/zul-aman-skyriding-glyph-locations
-- https://www.method.gg/guides/harandar-skyriding-glyph-locations
-- https://www.method.gg/guides/voidstorm-skyriding-glyph-locations
local midnight = collection(2756, 1261298, atlas.localizedField("GUIDE_EXPLORATION_SKYRIDING_GLYPHS"), atlas.localeText("enUS", "GUIDE_EXPLORATION_SKYRIDING_GLYPHS"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_ACHIEVEMENT_61584_REQUIRES_42_GLYPHS_ACROSS_FOUR"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_ACHIEVEMENT_61584_REQUIRES_42_GLYPHS_ACROSS_FOUR"))

local glyph = group(midnight, 2395, 61576)
glyph(110335, 61521, .514, .082, atlas.localizedField("GUIDE_EXPLORATION_BRIDGE_SPIRE"), atlas.localeText("enUS", "GUIDE_EXPLORATION_BRIDGE_SPIRE"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_CLIMB_ABOVE_TOWER_HALFWAY_ACROSS_ISLAND_BRIDGE"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_CLIMB_ABOVE_TOWER_HALFWAY_ACROSS_ISLAND_BRIDGE"))
glyph(110337, 61523, .589, .195, atlas.localizedField("GUIDE_EXPLORATION_PEAK_ABOVE_CITY"), atlas.localeText("enUS", "GUIDE_EXPLORATION_PEAK_ABOVE_CITY"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_CROSS_EASTERN_CITY_WALL_CLIMB_MOUNTAIN_SUMMIT"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_CROSS_EASTERN_CITY_WALL_CLIMB_MOUNTAIN_SUMMIT"))
glyph(110336, 61522, .652, .326, atlas.localizedField("GUIDE_EXPLORATION_ESTATE_SPIRE"), atlas.localeText("enUS", "GUIDE_EXPLORATION_ESTATE_SPIRE"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_FOLLOW_ESTATE_ROOFTOPS_TIP_TALLEST_SPIRE"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_FOLLOW_ESTATE_ROOFTOPS_TIP_TALLEST_SPIRE"))
glyph(110339, 61531, .495, .48, atlas.localizedField("GUIDE_EXPLORATION_INSIDE_ROADSIDE_TOWER"), atlas.localeText("enUS", "GUIDE_EXPLORATION_INSIDE_ROADSIDE_TOWER"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_ENTER_OPEN_TOP_FLOOR_TOWER_WOODS_STAY"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_ENTER_OPEN_TOP_FLOOR_TOWER_WOODS_STAY"))
glyph(110345, 61527, .432, .464, atlas.localizedField("GUIDE_EXPLORATION_BRANCH_OVER_VILLAGE"), atlas.localeText("enUS", "GUIDE_EXPLORATION_BRANCH_OVER_VILLAGE"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_DROP_TREETOP_LEVEL_VILLAGE_CIRCLE_TRUNK_ALONG"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_DROP_TREETOP_LEVEL_VILLAGE_CIRCLE_TRUNK_ALONG"))
glyph(110340, 61530, .395, .456, atlas.localizedField("GUIDE_EXPLORATION_HARBOUR_ROOF"), atlas.localeText("enUS", "GUIDE_EXPLORATION_HARBOUR_ROOF"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_GLIDE_DOWN_SHORE_SKIM_ROOF_BESIDE_DOCKS"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_GLIDE_DOWN_SHORE_SKIM_ROOF_BESIDE_DOCKS"))
glyph(110338, 61524, .4, .596, atlas.localizedField("GUIDE_EXPLORATION_COASTAL_VILLAGE_SPIRE"), atlas.localeText("enUS", "GUIDE_EXPLORATION_COASTAL_VILLAGE_SPIRE"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_APPROACH_SEA_PASS_OVER_HIGHEST_SPIRE_VILLAGE"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_APPROACH_SEA_PASS_OVER_HIGHEST_SPIRE_VILLAGE"))
glyph(110343, 61525, .334, .654, atlas.localizedField("GUIDE_EXPLORATION_OFFSHORE_BUILDING"), atlas.localeText("enUS", "GUIDE_EXPLORATION_OFFSHORE_BUILDING"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_HEAD_WEST_OFFSHORE_ISOLATED_BUILDING_SKIM_ROOF"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_HEAD_WEST_OFFSHORE_ISOLATED_BUILDING_SKIM_ROOF"))
glyph(110342, 61528, .525, .676, atlas.localizedField("GUIDE_EXPLORATION_SUMMIT_ABOVE_TOWN"), atlas.localeText("enUS", "GUIDE_EXPLORATION_SUMMIT_ABOVE_TOWN"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_CLIMB_PAST_TOWN_ROOFTOPS_PEAK_OVERLOOKING"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_CLIMB_PAST_TOWN_ROOFTOPS_PEAK_OVERLOOKING"))
glyph(110344, 61526, .584, .584, atlas.localizedField("GUIDE_EXPLORATION_GREAT_TREE_BRANCH"), atlas.localeText("enUS", "GUIDE_EXPLORATION_GREAT_TREE_BRANCH"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_SLIP_BENEATH_CANOPY_LARGE_VILLAGE_TREE_FOLLOW"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_SLIP_BENEATH_CANOPY_LARGE_VILLAGE_TREE_FOLLOW"))
glyph(110341, 61529, .626, .628, atlas.localizedField("GUIDE_EXPLORATION_EASTERN_TOWER"), atlas.localeText("enUS", "GUIDE_EXPLORATION_EASTERN_TOWER"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_FLY_EAST_TREE_PASS_BETWEEN_TOWER_COLUMNS"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_FLY_EAST_TREE_PASS_BETWEEN_TOWER_COLUMNS"))

glyph = group(midnight, 2437, 61581)
glyph(110361, 61540, .6378, .8185, atlas.localizedField("GUIDE_EXPLORATION_PASS_GATEWAY"), atlas.localeText("enUS", "GUIDE_EXPLORATION_PASS_GATEWAY"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_ZONE_2395_MAP_FLY_ABOVE_GATEWAY_BETWEEN"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_ZONE_2395_MAP_FLY_ABOVE_GATEWAY_BETWEEN"), 2395)
glyph(110353, 61542, .192, .707, atlas.localizedField("GUIDE_EXPLORATION_LEDGE_OVER_THRONE"), atlas.localeText("enUS", "GUIDE_EXPLORATION_LEDGE_OVER_THRONE"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_FLY_OUT_OVER_RUINED_THRONE_CHECK_JUST"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_FLY_OUT_OVER_RUINED_THRONE_CHECK_JUST"))
glyph(110359, 61537, .304, .848, atlas.localizedField("GUIDE_EXPLORATION_FALLS_ABOVE_BEAR"), atlas.localeText("enUS", "GUIDE_EXPLORATION_FALLS_ABOVE_BEAR"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_CLIMB_LIP_WATERFALL_ABOVE_GIANT_STONE_BEARS"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_CLIMB_LIP_WATERFALL_ABOVE_GIANT_STONE_BEARS"))
glyph(110363, 61541, .427, .801, atlas.localizedField("GUIDE_EXPLORATION_HOLLOW_TRUNK"), atlas.localeText("enUS", "GUIDE_EXPLORATION_HOLLOW_TRUNK"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_FIND_BROKEN_TREE_EAST_DEN_DESCEND_INSIDE"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_FIND_BROKEN_TREE_EAST_DEN_DESCEND_INSIDE"))
glyph(110362, 61539, .467, .822, atlas.localizedField("GUIDE_EXPLORATION_BENEATH_BROKEN_LIMB"), atlas.localeText("enUS", "GUIDE_EXPLORATION_BENEATH_BROKEN_LIMB"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_FLY_BENEATH_OVERHANGING_BRANCH_BROKEN_TREE_WEST"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_FLY_BENEATH_OVERHANGING_BRANCH_BROKEN_TREE_WEST"))
glyph(110354, 61533, .536, .804, atlas.localizedField("GUIDE_EXPLORATION_BRAZIER_ARCH"), atlas.localeText("enUS", "GUIDE_EXPLORATION_BRAZIER_ARCH"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_UPPER_LEVEL_FIND_ARCH_LEFT_MAIN_ENTRANCE"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_UPPER_LEVEL_FIND_ARCH_LEFT_MAIN_ENTRANCE"))
glyph(110357, 61535, .532, .545, atlas.localizedField("GUIDE_EXPLORATION_BROKEN_BRIDGE"), atlas.localeText("enUS", "GUIDE_EXPLORATION_BROKEN_BRIDGE"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_FOLLOW_RUINED_CROSSING_ABOVE_STRAIT_JUST_ABOVE"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_FOLLOW_RUINED_CROSSING_ABOVE_STRAIT_JUST_ABOVE"))
glyph(110355, 61532, .429, .344, atlas.localizedField("GUIDE_EXPLORATION_TOWERING_TREE"), atlas.localeText("enUS", "GUIDE_EXPLORATION_TOWERING_TREE"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_CLIMB_CLEAR_FOREST_CROWN_TALLEST_TREE_BASIN"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_CLIMB_CLEAR_FOREST_CROWN_TALLEST_TREE_BASIN"))
glyph(110356, 61534, .515, .236, atlas.localizedField("GUIDE_EXPLORATION_TEMPLE_FOOTBRIDGE"), atlas.localeText("enUS", "GUIDE_EXPLORATION_TEMPLE_FOOTBRIDGE"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_APPROACH_SIDE_DIVE_BENEATH_SHORT_BRIDGE_TEMPLE"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_APPROACH_SIDE_DIVE_BENEATH_SHORT_BRIDGE_TEMPLE"))
glyph(110358, 61536, .396, .197, atlas.localizedField("GUIDE_EXPLORATION_EASTERN_CLIFF_EDGE"), atlas.localeText("enUS", "GUIDE_EXPLORATION_EASTERN_CLIFF_EDGE"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_STAY_LEVEL_CLIFF_RIM_FLY_JUST_BEYOND"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_STAY_LEVEL_CLIFF_RIM_FLY_JUST_BEYOND"))
glyph(110360, 61538, .28, .285, atlas.localizedField("GUIDE_EXPLORATION_ABOVE_LUMBERYARD"), atlas.localeText("enUS", "GUIDE_EXPLORATION_ABOVE_LUMBERYARD"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_CLIMB_HIGH_ABOVE_ROAD_LEADING_LUMBERYARD_ZONE"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_CLIMB_HIGH_ABOVE_ROAD_LEADING_LUMBERYARD_ZONE"))

glyph = group(midnight, 2413, 61582)
glyph(110365, 61544, .471, .531, atlas.localizedField("GUIDE_EXPLORATION_ABOVE_ALTAR"), atlas.localeText("enUS", "GUIDE_EXPLORATION_ABOVE_ALTAR"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_LEAVE_CENTRAL_SETTLEMENT_WEST_FLY_DIRECTLY_ABOVE"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_LEAVE_CENTRAL_SETTLEMENT_WEST_FLY_DIRECTLY_ABOVE"))
glyph(110370, 61549, .446, .629, atlas.localizedField("GUIDE_EXPLORATION_ROOTS_VILLAGE_EDGE"), atlas.localeText("enUS", "GUIDE_EXPLORATION_ROOTS_VILLAGE_EDGE"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_SKIM_PALE_TWISTED_ROOTS_EDGE_MUSHROOM_VILLAGE"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_SKIM_PALE_TWISTED_ROOTS_EDGE_MUSHROOM_VILLAGE"))
glyph(110366, 61551, .265, .614, atlas.localizedField("GUIDE_EXPLORATION_WESTERN_MUSHROOM"), atlas.localeText("enUS", "GUIDE_EXPLORATION_WESTERN_MUSHROOM"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_FOLLOW_WESTERN_EDGE_FOREST_FLY_ACROSS_LARGE"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_FOLLOW_WESTERN_EDGE_FOREST_FLY_ACROSS_LARGE"))
glyph(112628, 61545, .345, .236, atlas.localizedField("GUIDE_EXPLORATION_FORKED_ROOT"), atlas.localeText("enUS", "GUIDE_EXPLORATION_FORKED_ROOT"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_CLIMB_ABOVE_SETTLEMENT_FLY_JUST_BELOW_FORK"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_CLIMB_ABOVE_SETTLEMENT_FLY_JUST_BELOW_FORK"))
glyph(110368, 61547, .546, .356, atlas.localizedField("GUIDE_EXPLORATION_UNDER_ROOT_LATTICE"), atlas.localeText("enUS", "GUIDE_EXPLORATION_UNDER_ROOT_LATTICE"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_APPROACH_LATTICE_SOUTH_STAY_UNDER_ROOTS"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_APPROACH_LATTICE_SOUTH_STAY_UNDER_ROOTS"))
glyph(110369, 61548, .73, .258, atlas.localizedField("GUIDE_EXPLORATION_POOL_ABOVE_FALLS"), atlas.localeText("enUS", "GUIDE_EXPLORATION_POOL_ABOVE_FALLS"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_FIND_SMALL_POOL_FEEDING_FALLS_SKIM_SURFACE"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_FIND_SMALL_POOL_FEEDING_FALLS_SKIM_SURFACE"))
glyph(110367, 61546, .694, .458, atlas.localizedField("GUIDE_EXPLORATION_ROOT_ARCH"), atlas.localeText("enUS", "GUIDE_EXPLORATION_ROOT_ARCH"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_APPROACH_WEST_PASS_UNDER_TALL_ARCHED_ROOT"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_APPROACH_WEST_PASS_UNDER_TALL_ARCHED_ROOT"))
glyph(110364, 61543, .603, .444, atlas.localizedField("GUIDE_EXPLORATION_BETWEEN_BRANCHES"), atlas.localeText("enUS", "GUIDE_EXPLORATION_BETWEEN_BRANCHES"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_FLY_BETWEEN_BRANCHES_ABOVE_UPPER_TERRACE_EAST"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_FLY_BETWEEN_BRANCHES_ABOVE_UPPER_TERRACE_EAST"))
glyph(110371, 61550, .619, .675, atlas.localizedField("GUIDE_EXPLORATION_ROOT_ABOVE_RIFT"), atlas.localeText("enUS", "GUIDE_EXPLORATION_ROOT_ABOVE_RIFT"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_REACH_HIGHEST_ROOT_DIRECTLY_BEHIND_RAID_ENTRANCE"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_REACH_HIGHEST_ROOT_DIRECTLY_BEHIND_RAID_ENTRANCE"))

glyph = group(midnight, 2405, 61583)
glyph(110374, 61556, .357, .611, atlas.localizedField("GUIDE_EXPLORATION_ROCK_BEHIND_CAMP"), atlas.localeText("enUS", "GUIDE_EXPLORATION_ROCK_BEHIND_CAMP"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_FLY_OVER_CAMP_TOP_ROCK_IMMEDIATELY_BEHIND"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_FLY_OVER_CAMP_TOP_ROCK_IMMEDIATELY_BEHIND"))
glyph(110373, 61555, .372, .5, atlas.localizedField("GUIDE_EXPLORATION_UNDER_BRIDGE"), atlas.localeText("enUS", "GUIDE_EXPLORATION_UNDER_BRIDGE"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_DROP_BELOW_DECK_BRIDGE_LEADING_DELVE_FLY"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_DROP_BELOW_DECK_BRIDGE_LEADING_DELVE_FLY"))
glyph(110381, 61560, .36, .374, atlas.localizedField("GUIDE_EXPLORATION_OUTPOST_PORTAL"), atlas.localeText("enUS", "GUIDE_EXPLORATION_OUTPOST_PORTAL"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_NORTH_END_OUTPOST_CLIMB_HIGH_ABOVE_BUILDING"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_NORTH_END_OUTPOST_CLIMB_HIGH_ABOVE_BUILDING"))
glyph(110377, 61564, .362, .45, atlas.localizedField("GUIDE_EXPLORATION_STONE_PINNACLES"), atlas.localeText("enUS", "GUIDE_EXPLORATION_STONE_PINNACLES"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_USE_ZONE_2444_MAP_SKIM_TIPS_CLUSTER"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_USE_ZONE_2444_MAP_SKIM_TIPS_CLUSTER"), 2444)
glyph(110379, 61562, .453, .523, atlas.localizedField("GUIDE_EXPLORATION_ROCKY_PINNACLE"), atlas.localeText("enUS", "GUIDE_EXPLORATION_ROCKY_PINNACLE"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_CLIMB_VERY_TOP_CRAGS_BETWEEN_TWO_STRONGHOLDS"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_CLIMB_VERY_TOP_CRAGS_BETWEEN_TWO_STRONGHOLDS"))
glyph(110376, 61558, .549, .456, atlas.localizedField("GUIDE_EXPLORATION_RAVINE_ABOVE_DELVE"), atlas.localeText("enUS", "GUIDE_EXPLORATION_RAVINE_ABOVE_DELVE"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_FOLLOW_CENTRE_RAVINE_ABOVE_DELVE_ENTRANCE"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_FOLLOW_CENTRE_RAVINE_ABOVE_DELVE_ENTRANCE"))
glyph(110372, 61552, .513, .627, atlas.localizedField("GUIDE_EXPLORATION_ROCK_SPIRE"), atlas.localeText("enUS", "GUIDE_EXPLORATION_ROCK_SPIRE"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_FLY_NORTH_RIDGE_TOWARDS_SPIRE_SKIM_ROCKY"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_FLY_NORTH_RIDGE_TOWARDS_SPIRE_SKIM_ROCKY"))
glyph(110380, 61561, .651, .719, atlas.localizedField("GUIDE_EXPLORATION_TENDRIL_OVER_CITADEL"), atlas.localeText("enUS", "GUIDE_EXPLORATION_TENDRIL_OVER_CITADEL"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_CLIMB_OVER_NORTHEASTERN_FORTIFICATIONS_FLY_PAST_TIP"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_CLIMB_OVER_NORTHEASTERN_FORTIFICATIONS_FLY_PAST_TIP"))
glyph(110382, 61559, .492, .876, atlas.localizedField("GUIDE_EXPLORATION_HIGH_ABOVE_SOUTHERN_PIT"), atlas.localeText("enUS", "GUIDE_EXPLORATION_HIGH_ABOVE_SOUTHERN_PIT"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_CLIMB_HIGH_SOUTHERN_EDGE_ZONE_GLYPH_HANGS"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_CLIMB_HIGH_SOUTHERN_EDGE_ZONE_GLYPH_HANGS"))
glyph(110378, 61563, .389, .761, atlas.localizedField("GUIDE_EXPLORATION_AMONG_CORAL"), atlas.localeText("enUS", "GUIDE_EXPLORATION_AMONG_CORAL"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_LOOK_ABOVE_ROCK_AMONG_TALL_CORAL_GROWTHS"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_LOOK_ABOVE_ROCK_AMONG_TALL_CORAL_GROWTHS"))
glyph(110375, 61557, .399, .71, atlas.localizedField("GUIDE_EXPLORATION_MOUNTAIN_LIP"), atlas.localeText("enUS", "GUIDE_EXPLORATION_MOUNTAIN_LIP"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_CLIMB_NORTH_CORAL_SUMMIT_FOLLOW_CLIFF_EDGE"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_CLIMB_NORTH_CORAL_SUMMIT_FOLLOW_CLIFF_EDGE"))

-- https://www.wowhead.com/guide/skyriding/glyph-locations-khaz-algar
-- The Ringing Deeps use the revised zone map, including the eastern extension.
-- https://github.com/zarillion/handynotes-plugins/blob/master/plugins/11_TheWarWithin/zones/ringing_deeps.lua
local algar = collection(2181, 447195, atlas.localizedField("GUIDE_EXPLORATION_SKYRIDING_GLYPHS"), atlas.localeText("enUS", "GUIDE_EXPLORATION_SKYRIDING_GLYPHS"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_ACHIEVEMENT_40702_REQUIRES_40_GLYPHS_ACROSS_FOUR"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_ACHIEVEMENT_40702_REQUIRES_40_GLYPHS_ACROSS_FOUR"))

glyph = group(algar, 2248, 40166)
glyph(69241, 40667, .479, .266, atlas.localizedField("GUIDE_EXPLORATION_SUMMIT_ABOVE_CAPITAL"), atlas.localeText("enUS", "GUIDE_EXPLORATION_SUMMIT_ABOVE_CAPITAL"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_FLY_NORTH_CITY_PASS_JUST_OVER_MOUNTAIN"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_FLY_NORTH_CITY_PASS_JUST_OVER_MOUNTAIN"))
glyph(69242, 40668, .562, .178, atlas.localizedField("GUIDE_EXPLORATION_RIDGE_ABOVE_RIVER"), atlas.localeText("enUS", "GUIDE_EXPLORATION_RIDGE_ABOVE_RIVER"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_FOLLOW_RIVER_FACING_RIDGE_JUST_BELOW_SUMMIT"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_FOLLOW_RIVER_FACING_RIDGE_JUST_BELOW_SUMMIT"))
glyph(67178, 40152, .757, .222, atlas.localizedField("GUIDE_EXPLORATION_NORTHEASTERN_ISLAND"), atlas.localeText("enUS", "GUIDE_EXPLORATION_NORTHEASTERN_ISLAND"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_CROSS_CHANNEL_CLIMB_ISLANDS_HIGHEST_PEAK"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_CROSS_CHANNEL_CLIMB_ISLANDS_HIGHEST_PEAK"))
glyph(69243, 40669, .782, .426, atlas.localizedField("GUIDE_EXPLORATION_PEAK_ABOVE_MEADERY"), atlas.localeText("enUS", "GUIDE_EXPLORATION_PEAK_ABOVE_MEADERY"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_CLIMB_ABOVE_MEADERY_SUMMIT_OVERLOOKING"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_CLIMB_ABOVE_MEADERY_SUMMIT_OVERLOOKING"))
glyph(69245, 40671, .719, .472, atlas.localizedField("GUIDE_EXPLORATION_MEADERY_BRIDGE"), atlas.localeText("enUS", "GUIDE_EXPLORATION_MEADERY_BRIDGE"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_HEAD_WEST_MEADERY_DROP_UNDER_BRIDGE_SPAN"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_HEAD_WEST_MEADERY_DROP_UNDER_BRIDGE_SPAN"))
glyph(69244, 40670, .621, .449, atlas.localizedField("GUIDE_EXPLORATION_ROCK_ABOVE_TERRACES"), atlas.localeText("enUS", "GUIDE_EXPLORATION_ROCK_ABOVE_TERRACES"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_SKIM_CRAG_SOUTH_DELVE_ENTRANCE_UPPER_TERRACE"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_SKIM_CRAG_SOUTH_DELVE_ENTRANCE_UPPER_TERRACE"))
glyph(69240, 40666, .683, .718, atlas.localizedField("GUIDE_EXPLORATION_SOUTHEASTERN_CRAG"), atlas.localeText("enUS", "GUIDE_EXPLORATION_SOUTHEASTERN_CRAG"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_CLIMB_OVER_LONE_ROCK_ISLET_SOUTHEAST_COAST"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_CLIMB_OVER_LONE_ROCK_ISLET_SOUTHEAST_COAST"))
glyph(69239, 40665, .445, .797, atlas.localizedField("GUIDE_EXPLORATION_SOUTHERN_TOWER"), atlas.localeText("enUS", "GUIDE_EXPLORATION_SOUTHERN_TOWER"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_APPROACH_SEA_CIRCLE_SOUTH_FACE_TOWERS_HIGHEST"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_APPROACH_SEA_CIRCLE_SOUTH_FACE_TOWERS_HIGHEST"))
glyph(69237, 40663, .231, .585, atlas.localizedField("GUIDE_EXPLORATION_WESTERN_PEAK"), atlas.localeText("enUS", "GUIDE_EXPLORATION_WESTERN_PEAK"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_GAIN_HEIGHT_APPROACH_CROSS_VERY_TOP_WESTERN"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_GAIN_HEIGHT_APPROACH_CROSS_VERY_TOP_WESTERN"))
glyph(69238, 40664, .379, .409, atlas.localizedField("GUIDE_EXPLORATION_CLIFFTOP_CANOPY"), atlas.localeText("enUS", "GUIDE_EXPLORATION_CLIFFTOP_CANOPY"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_FIND_TREE_UPPER_TERRACE_SLIP_UNDER_CANOPY"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_FIND_TREE_UPPER_TERRACE_SLIP_UNDER_CANOPY"))

glyph = group(algar, 2214, 40703)
glyph(69247, 40673, .427, .101, atlas.localizedField("GUIDE_EXPLORATION_DUNGEON_ROOF"), atlas.localeText("enUS", "GUIDE_EXPLORATION_DUNGEON_ROOF"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_CLIMB_ENTRANCE_CAVERN_CEILING_DIRECTLY_ABOVE_BUILDING"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_CLIMB_ENTRANCE_CAVERN_CEILING_DIRECTLY_ABOVE_BUILDING"))
glyph(69246, 40672, .448, .315, atlas.localizedField("GUIDE_EXPLORATION_AMONG_PIPES"), atlas.localeText("enUS", "GUIDE_EXPLORATION_AMONG_PIPES"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_TOP_TOWN_WEAVE_BETWEEN_PIPES_FEEDING_MAIN"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_TOP_TOWN_WEAVE_BETWEEN_PIPES_FEEDING_MAIN"))
glyph(69248, 40674, .531, .315, atlas.localizedField("GUIDE_EXPLORATION_PEAK_OVER_MINES"), atlas.localeText("enUS", "GUIDE_EXPLORATION_PEAK_OVER_MINES"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_FOLLOW_ROCK_FACE_ABOVE_MINE_ENTRANCE_SUMMIT"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_FOLLOW_ROCK_FACE_ABOVE_MINE_ENTRANCE_SUMMIT"))
glyph(69249, 40675, .653, .345, atlas.localizedField("GUIDE_EXPLORATION_MIDDLE_CASCADE"), atlas.localeText("enUS", "GUIDE_EXPLORATION_MIDDLE_CASCADE"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_FOLLOW_MIDDLE_WATERFALL_WAY_SOURCE"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_FOLLOW_MIDDLE_WATERFALL_WAY_SOURCE"))
glyph(69250, 40676, .52, .562, atlas.localizedField("GUIDE_EXPLORATION_PEAK_ABOVE_RAILS"), atlas.localeText("enUS", "GUIDE_EXPLORATION_PEAK_ABOVE_RAILS"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_CLIMB_RAILWAY_TRACKS_PEAK_ABOVE"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_CLIMB_RAILWAY_TRACKS_PEAK_ABOVE"))
glyph(69253, 40679, .588, .661, atlas.localizedField("GUIDE_EXPLORATION_STRUCTURES_CEILING"), atlas.localeText("enUS", "GUIDE_EXPLORATION_STRUCTURES_CEILING"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_SOUTH_SIDE_MINE_FLY_BETWEEN_ROOFS_CAVERN"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_SOUTH_SIDE_MINE_FLY_BETWEEN_ROOFS_CAVERN"))
glyph(69252, 40678, .595, .95, atlas.localizedField("GUIDE_EXPLORATION_SOUTHERN_STALAGMITES"), atlas.localeText("enUS", "GUIDE_EXPLORATION_SOUTHERN_STALAGMITES"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_CIRCLE_STALAGMITE_TIPS_DIG_SOUTHERN_END_CAVERN"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_CIRCLE_STALAGMITE_TIPS_DIG_SOUTHERN_END_CAVERN"))
glyph(69251, 40677, .451, .662, atlas.localizedField("GUIDE_EXPLORATION_FALLS_DEPTHS"), atlas.localeText("enUS", "GUIDE_EXPLORATION_FALLS_DEPTHS"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_CLIMB_CEILING_ABOVE_FALLS_LEADING_DOWN_ZONE"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_CLIMB_CEILING_ABOVE_FALLS_LEADING_DOWN_ZONE"))
glyph(69254, 40680, .423, .518, atlas.localizedField("GUIDE_EXPLORATION_FALLS_ABOVE_DELVE"), atlas.localeText("enUS", "GUIDE_EXPLORATION_FALLS_ABOVE_DELVE"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_FOLLOW_FALLS_ABOVE_DELVE_ENTRANCE_HIGHEST_SHELF"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_FOLLOW_FALLS_ABOVE_DELVE_ENTRANCE_HIGHEST_SHELF"))

glyph = group(algar, 2215, 40704)
glyph(69258, 40684, .699, .442, atlas.localizedField("GUIDE_EXPLORATION_WATCHTOWER"), atlas.localeText("enUS", "GUIDE_EXPLORATION_WATCHTOWER"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_CIRCLE_NORTH_SIDE_WATCHTOWERS_TOP_FLOOR"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_CIRCLE_NORTH_SIDE_WATCHTOWERS_TOP_FLOOR"))
glyph(69256, 40682, .573, .328, atlas.localizedField("GUIDE_EXPLORATION_TWIN_STALACTITES"), atlas.localeText("enUS", "GUIDE_EXPLORATION_TWIN_STALACTITES"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_CLIMB_CLOSE_CEILING_SKIM_TWO_LONG_STALACTITES"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_CLIMB_CLOSE_CEILING_SKIM_TWO_LONG_STALACTITES"))
glyph(69259, 40685, .628, .072, atlas.localizedField("GUIDE_EXPLORATION_ISLAND_HILL"), atlas.localeText("enUS", "GUIDE_EXPLORATION_ISLAND_HILL"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_DESCEND_HILLTOP_NORTHEASTERN_ISLAND"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_DESCEND_HILLTOP_NORTHEASTERN_ISLAND"))
glyph(69263, 40689, .457, .124, atlas.localizedField("GUIDE_EXPLORATION_NORTHERN_BRIDGE"), atlas.localeText("enUS", "GUIDE_EXPLORATION_NORTHERN_BRIDGE"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_APPROACH_OVER_WATER_DIVE_BELOW_NORTHERN_BRIDGE"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_APPROACH_OVER_WATER_DIVE_BELOW_NORTHERN_BRIDGE"))
glyph(69261, 40687, .354, .339, atlas.localizedField("GUIDE_EXPLORATION_RIGHT_PRIORY_TOWER"), atlas.localeText("enUS", "GUIDE_EXPLORATION_RIGHT_PRIORY_TOWER"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_FACE_PRIORY_ENTRANCE_CLIMB_TOP_TOWER_RIGHT"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_FACE_PRIORY_ENTRANCE_CLIMB_TOP_TOWER_RIGHT"))
glyph(69262, 40688, .308, .516, "GUIDE_EXPLORATION_SHIPWRECK", nil,
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_GLIDE_DOWN_SHORE_SKIM_HIGHEST_POINT_WRECK"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_GLIDE_DOWN_SHORE_SKIM_HIGHEST_POINT_WRECK"))
glyph(69260, 40686, .433, .528, atlas.localizedField("GUIDE_EXPLORATION_ROOF_INN"), atlas.localeText("enUS", "GUIDE_EXPLORATION_ROOF_INN"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_FLY_JUST_ABOVE_ROOF_HOUSE_WEST_INN"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_FLY_JUST_ABOVE_ROOF_HOUSE_WEST_INN"))
glyph(69264, 40690, .576, .646, atlas.localizedField("GUIDE_EXPLORATION_UNDER_AIRSHIP_DOCK"), atlas.localeText("enUS", "GUIDE_EXPLORATION_UNDER_AIRSHIP_DOCK"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_DROP_BELOW_LANDING_PLATFORM_PASS_UNDERNEATH_AIRSHIP"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_DROP_BELOW_LANDING_PLATFORM_PASS_UNDERNEATH_AIRSHIP"))
glyph(69257, 40683, .636, .655, atlas.localizedField("GUIDE_EXPLORATION_GAP_CEILING"), atlas.localeText("enUS", "GUIDE_EXPLORATION_GAP_CEILING"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_ABOVE_SOUTHERN_PASSAGE_FLY_BETWEEN_TWO_STALACTITES"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_ABOVE_SOUTHERN_PASSAGE_FLY_BETWEEN_TWO_STALACTITES"))
glyph(69255, 40681, .629, .518, atlas.localizedField("GUIDE_EXPLORATION_STONE_FANG"), atlas.localeText("enUS", "GUIDE_EXPLORATION_STONE_FANG"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_DIVE_CEILING_TOWARDS_TIP_TALL_STALAGMITE"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_DIVE_CEILING_TOWARDS_TIP_TALL_STALAGMITE"))

glyph = group(algar, 2255, 40705)
glyph(69265, 40691, .634, .137, atlas.localizedField("GUIDE_EXPLORATION_BETWEEN_PILLARS"), atlas.localeText("enUS", "GUIDE_EXPLORATION_BETWEEN_PILLARS"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_SLIP_BETWEEN_TWO_PILLARS_CLEAR_WEB_NESTS"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_SLIP_BETWEEN_TWO_PILLARS_CLEAR_WEB_NESTS"))
glyph(69266, 40692, .467, .213, atlas.localizedField("GUIDE_EXPLORATION_ROCK_OVER_FORTRESS"), atlas.localeText("enUS", "GUIDE_EXPLORATION_ROCK_OVER_FORTRESS"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_CLIMB_FAR_ABOVE_NERUBIAN_FORT_ROCKY_OUTCROP"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_CLIMB_FAR_ABOVE_NERUBIAN_FORT_ROCKY_OUTCROP"))
glyph(69267, 40693, .251, .406, atlas.localizedField("GUIDE_EXPLORATION_ROOTS_ABOVE_LAKE"), atlas.localeText("enUS", "GUIDE_EXPLORATION_ROOTS_ABOVE_LAKE"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_CLIMB_HIGH_ABOVE_LAKE_SKIM_ROOTS_NEAR"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_CLIMB_HIGH_ABOVE_LAKE_SKIM_ROOTS_NEAR"))
glyph(69269, 40695, .133, .335, atlas.localizedField("GUIDE_EXPLORATION_CEILING_ABOVE_PIT"), atlas.localeText("enUS", "GUIDE_EXPLORATION_CEILING_ABOVE_PIT"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_USE_ZONE_2213_MAP_CLIMB_PIT_WEST"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_USE_ZONE_2213_MAP_CLIMB_PIT_WEST"), 2213)
glyph(69268, 40694, .431, .57, atlas.localizedField("GUIDE_EXPLORATION_TOWER_TIP"), atlas.localeText("enUS", "GUIDE_EXPLORATION_TOWER_TIP"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_SKIM_TOWER_SPIRE_WESTERN_EDGE_CITY"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_SKIM_TOWER_SPIRE_WESTERN_EDGE_CITY"))
glyph(69273, 40699, .576, .576, atlas.localizedField("GUIDE_EXPLORATION_BENEATH_RAISED_BUILDING"), atlas.localeText("enUS", "GUIDE_EXPLORATION_BENEATH_RAISED_BUILDING"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_DROP_SUPPORTS_FLY_THROUGH_OPENING_BENEATH_BUILDING"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_DROP_SUPPORTS_FLY_THROUGH_OPENING_BENEATH_BUILDING"))
glyph(69270, 40696, .586, .898, atlas.localizedField("GUIDE_EXPLORATION_WEB_PLATFORM"), atlas.localeText("enUS", "GUIDE_EXPLORATION_WEB_PLATFORM"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_FIND_BROAD_WEB_PLATFORM_EAST_CITY_SKIM"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_FIND_BROAD_WEB_PLATFORM_EAST_CITY_SKIM"))
glyph(69271, 40697, .663, .851, atlas.localizedField("GUIDE_EXPLORATION_UNDER_WEB_BRIDGE"), atlas.localeText("enUS", "GUIDE_EXPLORATION_UNDER_WEB_BRIDGE"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_EASTERN_ENTRANCE_DEPTHS_SWEEP_UNDER_WEB_BRIDGE"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_EASTERN_ENTRANCE_DEPTHS_SWEEP_UNDER_WEB_BRIDGE"))
glyph(69272, 40698, .732, .841, atlas.localizedField("GUIDE_EXPLORATION_NESTS_CEILING"), atlas.localeText("enUS", "GUIDE_EXPLORATION_NESTS_CEILING"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_CLIMB_NESTS_NEAR_CEILING_PASS_BESIDE_WEBS"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_CLIMB_NESTS_NEAR_CEILING_PASS_BESIDE_WEBS"))
glyph(69275, 40701, .654, .517, atlas.localizedField("GUIDE_EXPLORATION_CEILING_ABOVE_VALLEY"), atlas.localeText("enUS", "GUIDE_EXPLORATION_CEILING_ABOVE_VALLEY"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_CROSS_MIDDLE_VALLEY_JUST_BELOW_CAVERN_ROOF"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_CROSS_MIDDLE_VALLEY_JUST_BELOW_CAVERN_ROOF"))
glyph(69274, 40700, .705, .252, atlas.localizedField("GUIDE_EXPLORATION_STALACTITES_BORDER"), atlas.localeText("enUS", "GUIDE_EXPLORATION_STALACTITES_BORDER"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_WEAVE_BETWEEN_HIGHEST_STALACTITES_NEAR_PASSAGE_ZONE"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_WEAVE_BETWEEN_HIGHEST_STALACTITES_NEAR_PASSAGE_ZONE"))

-- Source maps, active story variants and chest routes:
-- https://www.wowhead.com/achievement=61906/glory-of-the-midnight-delver
-- https://www.wowhead.com/achievement=61901/midnight-leave-no-treasure-unfound
-- https://www.wowhead.com/guide/midnight/delves-season-companion-nemesis-rewards-locations
-- https://www.method.gg/guides/the-grudge-pit-delve-guide
-- https://www.wowhead.com/achievement=61898/the-gulf-of-memory-discoveries
-- https://www.icy-veins.com/wow/gnarldor-isle-delve-guide
-- https://www.icy-veins.com/wow/aztarec-delve-guide
-- https://www.wowhead.com/guide/the-war-within/achievements/glory-of-the-delver
-- https://www.wowhead.com/achievement=40438/glory-of-the-war-within-delver
-- https://www.wowhead.com/achievement=40506/the-war-within-leave-no-treasure-unfound
-- {story:achievementID:criteriaID} uses client IDs from https://wago.tools/db2/CriteriaTree?build=12.1.7.71240
local entrances = {}
local function delve(guide, map, discoveries, zone, x, y, criterion, stories, hint, englishHint)
    local add = group(guide, map, discoveries)
    local link = ("{achievement:%d}. "):format(stories)
    local lore = guide == atlas.mountGuides[2773] and 61741 or 40537
    add(criterion, stories, x, y, atlas.localizedField("GUIDE_EXPLORATION_DELVE_ENTRANCE"), atlas.localeText("enUS", "GUIDE_EXPLORATION_DELVE_ENTRANCE"),
        link .. hint, link .. englishHint, zone, lore)
    guide.sections[#guide.sections].storyAchievement = stories
    local entrance, place = guide.points[#guide.points], atlas.sourceUiMaps[map]
    entrance.boss = atlas.localizedField("GUIDE_EXPLORATION_ENTRANCE", place[1], place[2])
    entrance.englishBoss = atlas.localeText("enUS", "GUIDE_EXPLORATION_ENTRANCE", place[2])
    entrances[discoveries] = #guide.points
    return add
end

local depths = collection(2773, 1261349, atlas.localizedField("GUIDE_EXPLORATION_MIDNIGHT_DELVES"), atlas.localeText("enUS", "GUIDE_EXPLORATION_MIDNIGHT_DELVES"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_HOVER_OVER_DELVE_ENTRANCE_SEE_STORY_PROGRESS"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_HOVER_OVER_DELVE_ENTRANCE_SEE_STORY_PROGRESS"))

local chest = delve(depths, 2525, 61895, 2393, .393, .317, 111025, 61728,
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_BOARD_SHIP_HARBOUR_STORY_61728_FOCUS_FIRST"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_BOARD_SHIP_HARBOUR_STORY_61728_FOCUS_FIRST"))
chest(111272, 94027, .416, .482, atlas.localizedField("GUIDE_EXPLORATION_WESTERN_RIM"), atlas.localeText("enUS", "GUIDE_EXPLORATION_WESTERN_RIM"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_START_ALONG_WEST_WALL_ROUND_CHAMBER_BEFORE"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_START_ALONG_WEST_WALL_ROUND_CHAMBER_BEFORE"))
chest(111273, 94045, .456, .454, atlas.localizedField("GUIDE_EXPLORATION_NORTHWESTERN_ARC"), atlas.localeText("enUS", "GUIDE_EXPLORATION_NORTHWESTERN_ARC"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_FOLLOW_CURVE_NORTHEAST_WEST_WALL_WITHOUT_LEAVING"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_FOLLOW_CURVE_NORTHEAST_WEST_WALL_WITHOUT_LEAVING"))
chest(111271, 94026, .53, .431, atlas.localizedField("GUIDE_EXPLORATION_EAST_SIDE_HALL"), atlas.localeText("enUS", "GUIDE_EXPLORATION_EAST_SIDE_HALL"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_CROSS_EAST_SIDE_HALL_BEFORE_SIDE_PASSAGES"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_CROSS_EAST_SIDE_HALL_BEFORE_SIDE_PASSAGES"))

chest = delve(depths, 2547, 61894, 2393, .405, .536, 111023, 61726,
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_THREE_CHESTS_ARE_MAIN_LEVEL_COLLECT_BEFORE"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_THREE_CHESTS_ARE_MAIN_LEVEL_COLLECT_BEFORE"))
chest(111258, 94030, .293, .547, atlas.localizedField("GUIDE_EXPLORATION_WEST_WING"), atlas.localeText("enUS", "GUIDE_EXPLORATION_WEST_WING"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_START_JUST_SOUTH_MIDPOINT_WEST_WING_MAIN"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_START_JUST_SOUTH_MIDPOINT_WEST_WING_MAIN"))
chest(111256, 94018, .31, .125, atlas.localizedField("GUIDE_EXPLORATION_NORTHERN_RIM"), atlas.localeText("enUS", "GUIDE_EXPLORATION_NORTHERN_RIM"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_STAY_THIS_FLOOR_FOLLOW_WEST_SIDE_NORTHERN"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_STAY_THIS_FLOOR_FOLLOW_WEST_SIDE_NORTHERN"))
chest(111257, 94029, .813, .32, atlas.localizedField("GUIDE_EXPLORATION_EAST_WING"), atlas.localeText("enUS", "GUIDE_EXPLORATION_EAST_WING"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_CROSS_MAIN_FLOOR_CHECK_NORTH_END_EAST"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_CROSS_MAIN_FLOOR_CHECK_NORTH_END_EAST"))

chest = delve(depths, 2545, 61893, 2424, .477, .415, 111022, 61725,
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_STORY_61725_WORKS_THREE_CIRCLE_BUILDING_RESPAWN"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_STORY_61725_WORKS_THREE_CIRCLE_BUILDING_RESPAWN"))
chest(111260, 94019, .097, .503, atlas.localizedField("GUIDE_EXPLORATION_LEDGE_BEHIND_BUILDING"), atlas.localeText("enUS", "GUIDE_EXPLORATION_LEDGE_BEHIND_BUILDING"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_WEST_SIDE_CIRCLE_BUILDING_RESPAWN_POINT_CHECK"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_WEST_SIDE_CIRCLE_BUILDING_RESPAWN_POINT_CHECK"))
chest(111259, 94015, .224, .61, atlas.localizedField("GUIDE_EXPLORATION_BUSH_UNDER_TREE"), atlas.localeText("enUS", "GUIDE_EXPLORATION_BUSH_UNDER_TREE"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_LOOK_BEHIND_BUSH_BASE_ENORMOUS_TREE"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_LOOK_BEHIND_BUSH_BASE_ENORMOUS_TREE"))
chest(111261, 94033, .409, .868, atlas.localizedField("GUIDE_EXPLORATION_STAIRCASE_LEDGE"), atlas.localeText("enUS", "GUIDE_EXPLORATION_STAIRCASE_LEDGE"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_FOLLOW_SOUTHERN_STAIRS_NARROW_LIP_BESIDE_STEPS"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_FOLLOW_SOUTHERN_STAIRS_NARROW_LIP_BESIDE_STEPS"))

chest = delve(depths, 2502, 61892, 2395, .454, .859, 111024, 61727,
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_ENTER_SMALL_CAVE_SOUTH_STORY_61727_LETS"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_ENTER_SMALL_CAVE_SOUTH_STORY_61727_LETS"))
chest(111253, 94001, .547, .85, atlas.localizedField("GUIDE_EXPLORATION_SOUTH_END"), atlas.localeText("enUS", "GUIDE_EXPLORATION_SOUTH_END"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_START_SOUTHERN_END_MAP_OTHER_TWO_CHESTS"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_START_SOUTHERN_END_MAP_OTHER_TWO_CHESTS"))
chest(111254, 94002, .547, .485, atlas.localizedField("GUIDE_EXPLORATION_CENTRAL_CHAMBER"), atlas.localeText("enUS", "GUIDE_EXPLORATION_CENTRAL_CHAMBER"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_HEAD_NORTH_MIDDLE_MAP_CHECK_CENTRE_BEFORE"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_HEAD_NORTH_MIDDLE_MAP_CHECK_CENTRE_BEFORE"))
chest(111255, 94028, .56, .346, atlas.localizedField("GUIDE_EXPLORATION_NORTH_END"), atlas.localeText("enUS", "GUIDE_EXPLORATION_NORTH_END"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_MIDDLE_CHEST_CONTINUE_NORTH_SLIGHTLY_EAST_MAP"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_MIDDLE_CHEST_CONTINUE_NORTH_SLIGHTLY_EAST_MAP"))

chest = delve(depths, 2535, 61863, 2395, .638, .803, 111026, 61729,
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_ENTER_TEMPLE_PASS_STORY_61729_ALLOWS_PICK"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_ENTER_TEMPLE_PASS_STORY_61729_ALLOWS_PICK"))
chest(111250, 94014, .483, .505, atlas.localizedField("GUIDE_EXPLORATION_BEHIND_STATUE"), atlas.localeText("enUS", "GUIDE_EXPLORATION_BEHIND_STATUE"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_CIRCLE_CENTRAL_STATUE_CHECK_BACK_BASE"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_CIRCLE_CENTRAL_STATUE_CHECK_BACK_BASE"))
chest(111150, 94000, .531, .579, atlas.localizedField("GUIDE_EXPLORATION_WATER"), atlas.localeText("enUS", "GUIDE_EXPLORATION_WATER"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_DROP_WATER_LOOK_BENEATH_BRIDGE_DECK"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_DROP_WATER_LOOK_BENEATH_BRIDGE_DECK"))
chest(111151, 94038, .531, .653, atlas.localizedField("GUIDE_EXPLORATION_WATERSIDE_LEDGE"), atlas.localeText("enUS", "GUIDE_EXPLORATION_WATERSIDE_LEDGE"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_WALK_SOUTH_BRIDGE_CLIMB_ONTO_LEDGE_WATER"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_WALK_SOUTH_BRIDGE_CLIMB_ONTO_LEDGE_WATER"))

chest = delve(depths, 2504, 61896, 2437, .254, .844, 111027, 61730,
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_ENTER_CAVE_DESCEND_CRYPTS_USE_WALL_LEVERS"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_ENTER_CAVE_DESCEND_CRYPTS_USE_WALL_LEVERS"))
chest(111274, 94020, .575, .845, atlas.localizedField("GUIDE_EXPLORATION_SOUTHERN_CRYPT"), atlas.localeText("enUS", "GUIDE_EXPLORATION_SOUTHERN_CRYPT"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_LOWER_MAP_HEAD_SOUTH_CHECK_EDGE_ROOM"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_LOWER_MAP_HEAD_SOUTH_CHECK_EDGE_ROOM"))
chest(111276, 94037, .469, .499, atlas.localizedField("GUIDE_EXPLORATION_CENTRAL_CRYPT"), atlas.localeText("enUS", "GUIDE_EXPLORATION_CENTRAL_CRYPT"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_RETURN_MIDDLE_LOWER_FLOOR_FIND_LEVER_BEFORE"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_RETURN_MIDDLE_LOWER_FLOOR_FIND_LEVER_BEFORE"))
chest(111275, 94034, .217, .362, atlas.localizedField("GUIDE_EXPLORATION_WESTERN_CRYPT"), atlas.localeText("enUS", "GUIDE_EXPLORATION_WESTERN_CRYPT"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_GO_NORTHWEST_CENTRE_WESTERNMOST_ROOM_THIS_FLOOR"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_GO_NORTHWEST_CENTRE_WESTERNMOST_ROOM_THIS_FLOOR"))

chest = delve(depths, 2505, 61898, 2413, .367, .496, 111028, 61731,
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_TRY_STORY_61731_CLEAR_VIEW_ROOTS_TWO"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_TRY_STORY_61731_CLEAR_VIEW_ROOTS_TWO"))
chest(111262, 94016, .398, .266, atlas.localizedField("GUIDE_EXPLORATION_WESTERN_CACHE"), atlas.localeText("enUS", "GUIDE_EXPLORATION_WESTERN_CACHE"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_SWEEP_NORTHWEST_CHAMBER_FIRST_REMAINING_PAIR_ARE"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_SWEEP_NORTHWEST_CHAMBER_FIRST_REMAINING_PAIR_ARE"))
chest(111263, 94023, .543, .252, atlas.localizedField("GUIDE_EXPLORATION_FORK_ROOTS"), atlas.localeText("enUS", "GUIDE_EXPLORATION_FORK_ROOTS"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_LOOK_ALONG_NORTH_SIDE_TANGLED_ROOTS_OTHER"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_LOOK_ALONG_NORTH_SIDE_TANGLED_ROOTS_OTHER"))
chest(111264, 94041, .555, .262, atlas.localizedField("GUIDE_EXPLORATION_HIGH_BRANCH"), atlas.localeText("enUS", "GUIDE_EXPLORATION_HIGH_BRANCH"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_STEP_ONTO_ROOT_50_9_25_7"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_STEP_ONTO_ROOT_50_9_25_7"))

chest = delve(depths, 2510, 61897, 2413, .705, .649, 111021, 61724,
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_STORY_61724_WORKS_THREE_START_LEFT_SIDE"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_STORY_61724_WORKS_THREE_START_LEFT_SIDE"))
chest(111270, 94039, .371, .287, atlas.localizedField("GUIDE_EXPLORATION_LEFT_LEDGE"), atlas.localeText("enUS", "GUIDE_EXPLORATION_LEFT_LEDGE"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_TURN_ONTO_LEFT_LEDGE_HALFWAY_DOWN_ENTRANCE"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_TURN_ONTO_LEFT_LEDGE_HALFWAY_DOWN_ENTRANCE"))
chest(111269, 94022, .699, .316, atlas.localizedField("GUIDE_EXPLORATION_HILL_SIDE_ENTRANCE"), atlas.localeText("enUS", "GUIDE_EXPLORATION_HILL_SIDE_ENTRANCE"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_CLIMB_HILL_RIGHT_UNUSED_ENTRANCE_NORTHEAST_CORNER"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_CLIMB_HILL_RIGHT_UNUSED_ENTRANCE_NORTHEAST_CORNER"))
chest(111268, 94021, .676, .595, atlas.localizedField("GUIDE_EXPLORATION_THREE_GIANT_MUSHROOMS"), atlas.localeText("enUS", "GUIDE_EXPLORATION_THREE_GIANT_MUSHROOMS"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_OPPOSITE_ENTRANCE_CLIMB_SLOPING_MUSHROOM_LEFT_FOLLOW"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_OPPOSITE_ENTRANCE_CLIMB_SLOPING_MUSHROOM_LEFT_FOLLOW"))

chest = delve(depths, 2506, 61900, 2405, .373, .483, 111030, 61733,
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_STORY_61733_PROVIDES_TELEPORTER_BETWEEN_PLATFORMS_EASTERN"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_STORY_61733_PROVIDES_TELEPORTER_BETWEEN_PLATFORMS_EASTERN"))
chest(111265, 94017, .418, .537, atlas.localizedField("GUIDE_EXPLORATION_WESTERN_PLATFORM"), atlas.localeText("enUS", "GUIDE_EXPLORATION_WESTERN_PLATFORM"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_SEARCH_WEST_SIDE_JUST_SOUTH_MIDPOINT_BEFORE"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_SEARCH_WEST_SIDE_JUST_SOUTH_MIDPOINT_BEFORE"))
chest(111266, 94025, .582, .415, atlas.localizedField("GUIDE_EXPLORATION_NORTHEASTERN_PLATFORM"), atlas.localeText("enUS", "GUIDE_EXPLORATION_NORTHEASTERN_PLATFORM"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_CROSS_EAST_TURN_NORTH"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_CROSS_EAST_TURN_NORTH"))
chest(111267, 94044, .586, .604, atlas.localizedField("GUIDE_EXPLORATION_SOUTHEASTERN_PLATFORM"), atlas.localeText("enUS", "GUIDE_EXPLORATION_SOUTHEASTERN_PLATFORM"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_HEAD_DUE_SOUTH_PREVIOUS_CHEST_ALONG_EASTERN"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_HEAD_DUE_SOUTH_PREVIOUS_CHEST_ALONG_EASTERN"))

chest = delve(depths, 2528, 61899, 2405, .548, .47, 111029, 61732,
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_STORY_61732_MAKES_EASIER_SWITCH_FLOORS_TWO"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_STORY_61732_MAKES_EASIER_SWITCH_FLOORS_TWO"))
chest(111278, 94042, .381, .49, atlas.localizedField("GUIDE_EXPLORATION_WEST_SIDE"), atlas.localeText("enUS", "GUIDE_EXPLORATION_WEST_SIDE"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_SEARCH_WESTERN_SIDE_CENTRAL_HALL_FIRST_MAP"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_SEARCH_WESTERN_SIDE_CENTRAL_HALL_FIRST_MAP"))
chest(111279, 94043, .497, .506, atlas.localizedField("GUIDE_EXPLORATION_CENTRE_SECOND_LEVEL"), atlas.localeText("enUS", "GUIDE_EXPLORATION_CENTRE_SECOND_LEVEL"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_CHANGE_LEVELS_RETURN_MAP_CENTRE_COORDINATES_REFER"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_CHANGE_LEVELS_RETURN_MAP_CENTRE_COORDINATES_REFER"), 2571)
chest(111277, 94024, .601, .408, atlas.localizedField("GUIDE_EXPLORATION_UPPER_NORTHEAST"), atlas.localeText("enUS", "GUIDE_EXPLORATION_UPPER_NORTHEAST"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_HEAD_NORTHEAST_MIDDLE_CHEST_SAME_FLOOR"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_HEAD_NORTHEAST_MIDDLE_CHEST_SAME_FLOOR"), 2571)

chest = delve(depths, 2633, 63171, 2512, .712, .565, 115870, 63436,
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_VEIL_PILLAR_RIGHT_ENTRANCE_TAKES_ACROSS_DELVE"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_VEIL_PILLAR_RIGHT_ENTRANCE_TAKES_ACROSS_DELVE"))
chest(114798, 96803, .252, .737, atlas.localizedField("GUIDE_EXPLORATION_WEST_SIDE_ARENA"), atlas.localeText("enUS", "GUIDE_EXPLORATION_WEST_SIDE_ARENA"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_SEARCH_SOUTHWEST_SIDE_ARENA_CONTINUE_SOUTHERN_TIP"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_SEARCH_SOUTHWEST_SIDE_ARENA_CONTINUE_SOUTHERN_TIP"))
chest(114799, 96806, .486, .949, atlas.localizedField("GUIDE_EXPLORATION_SOUTHERN_EDGE"), atlas.localeText("enUS", "GUIDE_EXPLORATION_SOUTHERN_EDGE"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_WALK_SOUTHERNMOST_EDGE_DELVE_NEAR_MIDDLE_MAP"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_WALK_SOUTHERNMOST_EDGE_DELVE_NEAR_MIDDLE_MAP"))
chest(114800, 96807, .4311, .233, atlas.localizedField("GUIDE_EXPLORATION_NORTH_SIDE_ARENA"), atlas.localeText("enUS", "GUIDE_EXPLORATION_NORTH_SIDE_ARENA"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_CROSS_ARENA_CHECK_NORTH_END_SLIGHTLY_WEST"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_CROSS_ARENA_CHECK_NORTH_END_SLIGHTLY_WEST"))

chest = delve(depths, 2635, 63170, 2512, .644, .778, 115869, 63437,
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_ENTRANCE_SMALL_ISLAND_SOUTH_THREE_CHESTS_ARE"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_ENTRANCE_SMALL_ISLAND_SOUTH_THREE_CHESTS_ARE"))
chest(114794, 96802, .604, .682, atlas.localizedField("GUIDE_EXPLORATION_SOUTHEASTERN_ISLAND_SHORE"), atlas.localeText("enUS", "GUIDE_EXPLORATION_SOUTHEASTERN_ISLAND_SHORE"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_START_SOUTHEAST_ISLAND_THEN_WORK_TOWARDS_MIDDLE"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_START_SOUTHEAST_ISLAND_THEN_WORK_TOWARDS_MIDDLE"))
chest(114795, 96804, .524, .409, atlas.localizedField("GUIDE_EXPLORATION_MIDDLE_ISLAND"), atlas.localeText("enUS", "GUIDE_EXPLORATION_MIDDLE_ISLAND"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_HEAD_NORTHWEST_FIRST_CACHE_MIDDLE_ISLAND"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_HEAD_NORTHWEST_FIRST_CACHE_MIDDLE_ISLAND"))
chest(114796, 96805, .2844, .3815, atlas.localizedField("GUIDE_EXPLORATION_WESTERN_SHORE"), atlas.localeText("enUS", "GUIDE_EXPLORATION_WESTERN_SHORE"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_GO_WEST_MIDDLE_CHEST_CHECK_SHORELINE_SLOPE"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_GO_WEST_MIDDLE_CHEST_CHECK_SHORELINE_SLOPE"))

local lair = point(depths, 2512, .5123, .307, atlas.localizedField("GUIDE_SHARED_LAIR_ENTRANCE"), atlas.localeText("enUS", "GUIDE_SHARED_LAIR_ENTRANCE"))
depths.sections[#depths.sections + 1] = {
    key = "curios", title = atlas.localizedField("GUIDE_TITLE_COMBAT_UTILITY_CURIOS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_COMBAT_UTILITY_CURIOS"),
    text = atlas.localizedField("GUIDE_EXPLORATION_COMBAT_UTILITY_CURIOS_TEXT"),
    englishText = atlas.localeText("enUS", "GUIDE_EXPLORATION_COMBAT_UTILITY_CURIOS_TEXT"),
    completionAchievement = 61723,
}
depths.sections[#depths.sections + 1] = {
    key = "nemesis", title = atlas.localizedField("GUIDE_TITLE_SEASONAL_NEMESIS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_SEASONAL_NEMESIS"),
    text = atlas.localizedField("GUIDE_EXPLORATION_SEASONAL_NEMESIS_TEXT"):format(lair),
    englishText = atlas.localeText("enUS", "GUIDE_EXPLORATION_SEASONAL_NEMESIS_TEXT"):format(lair),
    liveProgress = true, completionCriterion = { achievement = 61906, assets = { 61797, 63326 } },
}

local caverns = collection(2230, 452779, atlas.localizedField("GUIDE_EXPLORATION_WAR_WITHIN_DELVES"), atlas.localeText("enUS", "GUIDE_EXPLORATION_WAR_WITHIN_DELVES"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_HOVER_OVER_DELVE_ENTRANCE_SEE_STORY_PROGRESS_2"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_HOVER_OVER_DELVE_ENTRANCE_SEE_STORY_PROGRESS_2"))

chest = delve(caverns, 2250, 40807, 2248, .621, .427, 68736, 40526,
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_VISIT_THREE_LARGE_ROOMS_ORDER_THEN_CHECK"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_VISIT_THREE_LARGE_ROOMS_ORDER_THEN_CHECK"))
chest(69525, 83665, .462, .198, atlas.localizedField("GUIDE_EXPLORATION_FIRST_ROOM_LEFT"), atlas.localeText("enUS", "GUIDE_EXPLORATION_FIRST_ROOM_LEFT"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_TURN_LEFT_OUT_ENTRANCE_CORRIDOR_CHECK_NORTHWEST"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_TURN_LEFT_OUT_ENTRANCE_CORRIDOR_CHECK_NORTHWEST"))
chest(69527, 83698, .623, .529, atlas.localizedField("GUIDE_EXPLORATION_SECOND_ROOM_CRATES"), atlas.localeText("enUS", "GUIDE_EXPLORATION_SECOND_ROOM_CRATES"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_GO_BEHIND_SOUTHWEST_PLATFORM_CLIMB_CRATES_REACH"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_GO_BEHIND_SOUTHWEST_PLATFORM_CLIMB_CRATES_REACH"))
chest(69524, 83683, .743, .702, atlas.localizedField("GUIDE_EXPLORATION_BEYOND_CHECKPOINT"), atlas.localeText("enUS", "GUIDE_EXPLORATION_BEYOND_CHECKPOINT"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_THIRD_ROOM_GO_SOUTH_RESTORATION_STONE_CORNER"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_THIRD_ROOM_GO_SOUTH_RESTORATION_STONE_CORNER"))
chest(69526, 83666, .699, .851, atlas.localizedField("GUIDE_EXPLORATION_BEND_BEFORE_BOSS"), atlas.localeText("enUS", "GUIDE_EXPLORATION_BEND_BEFORE_BOSS"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_CHECK_LEFT_CORNER_PASSAGE_JUST_BEFORE_LAST"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_CHECK_LEFT_CORNER_PASSAGE_JUST_BEFORE_LAST"))

chest = delve(caverns, 2249, 40803, 2248, .519, .655, 68735, 40525,
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_START_WATER_USE_MUSHROOMS_CLIMB_SAVE_TIER"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_START_WATER_USE_MUSHROOMS_CLIMB_SAVE_TIER"))
chest(69517, 83702, .587, .468, atlas.localizedField("GUIDE_EXPLORATION_BETWEEN_MUSHROOMS"), atlas.localeText("enUS", "GUIDE_EXPLORATION_BETWEEN_MUSHROOMS"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_DROP_WATER_BETWEEN_TWO_GIANT_MUSHROOMS_EAST"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_DROP_WATER_BETWEEN_TWO_GIANT_MUSHROOMS_EAST"))
chest(69516, 83671, .327, .742, atlas.localizedField("GUIDE_EXPLORATION_UPPER_WEST_SHELF"), atlas.localeText("enUS", "GUIDE_EXPLORATION_UPPER_WEST_SHELF"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_BOUNCE_ACROSS_MUSHROOMS_HIGHEST_SHELF_WEST"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_BOUNCE_ACROSS_MUSHROOMS_HIGHEST_SHELF_WEST"))
chest(69476, 83689, .345, .658, atlas.localizedField("GUIDE_EXPLORATION_BEHIND_WATERFALL"), atlas.localeText("enUS", "GUIDE_EXPLORATION_BEHIND_WATERFALL"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_RETURN_LOWER_WESTERN_LEVEL_STEP_THROUGH_WATERFALL"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_RETURN_LOWER_WESTERN_LEVEL_STEP_THROUGH_WATERFALL"))
chest(69518, 83452, .496, .357, atlas.localizedField("GUIDE_EXPLORATION_POOL_BOTTOM"), atlas.localeText("enUS", "GUIDE_EXPLORATION_POOL_BOTTOM"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_DIVE_POOL_NEAR_CENTRE_SEARCH_BOTTOM"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_DIVE_POOL_NEAR_CENTRE_SEARCH_BOTTOM"))
chest(69477, 83690, .535, .417, atlas.localizedField("GUIDE_EXPLORATION_HIGH_PLATFORM"), atlas.localeText("enUS", "GUIDE_EXPLORATION_HIGH_PLATFORM"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_START_SPRINGY_MUSHROOM_58_3_56_7"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_START_SPRINGY_MUSHROOM_58_3_56_7"))

chest = delve(caverns, 2269, 40806, 2248, .386, .739, 68737, 40527,
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_HUG_LEFT_WALL_ENTRANCE_CHECK_LEVELS_FIRST"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_HUG_LEFT_WALL_ENTRANCE_CHECK_LEVELS_FIRST"))
chest(69522, 83440, .452, .147, atlas.localizedField("GUIDE_EXPLORATION_ENTRANCE_PILLAR"), atlas.localeText("enUS", "GUIDE_EXPLORATION_ENTRANCE_PILLAR"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_CIRCLE_PILLAR_LEFT_SOON_ENTER"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_CIRCLE_PILLAR_LEFT_SOON_ENTER"))
chest(69521, 83438, .435, .271, atlas.localizedField("GUIDE_EXPLORATION_ROCK_BEFORE_FORK"), atlas.localeText("enUS", "GUIDE_EXPLORATION_ROCK_BEFORE_FORK"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_CLIMB_ROCK_LEFT_BEFORE_RIGHT_TURN_MAIN"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_CLIMB_ROCK_LEFT_BEFORE_RIGHT_TURN_MAIN"))
chest(69523, 83451, .328, .4, atlas.localizedField("GUIDE_EXPLORATION_BLOCKED_SHAFT"), atlas.localeText("enUS", "GUIDE_EXPLORATION_BLOCKED_SHAFT"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_CHECK_BLOCKED_TUNNEL_RIGHT_RAMP_FIRST_HALL"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_CHECK_BLOCKED_TUNNEL_RIGHT_RAMP_FIRST_HALL"))
chest(69520, 83441, .363, .331, atlas.localizedField("GUIDE_EXPLORATION_MINING_RIG"), atlas.localeText("enUS", "GUIDE_EXPLORATION_MINING_RIG"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_TAKE_RAMP_UPPER_LEVEL_JUMP_DOWN_ONTO"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_TAKE_RAMP_UPPER_LEVEL_JUMP_DOWN_ONTO"))
chest(69519, 83439, .531, .821, atlas.localizedField("GUIDE_EXPLORATION_BEHIND_MINE_CARTS"), atlas.localeText("enUS", "GUIDE_EXPLORATION_BEHIND_MINE_CARTS"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_LOOK_BEHIND_PAIR_MINE_CARTS_SOUTHWEST_CORNER"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_LOOK_BEHIND_PAIR_MINE_CARTS_SOUTHWEST_CORNER"))

chest = delve(caverns, 2251, 40816, 2214, .421, .485, 68738, 40528,
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_FOLLOW_ROUTE_NORTH_SOUTH_LEAVE_WALKWAY_SECOND"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_FOLLOW_ROUTE_NORTH_SOUTH_LEAVE_WALKWAY_SECOND"))
chest(69560, 83684, .499, .246, atlas.localizedField("GUIDE_EXPLORATION_FIRST_ROOM_EXIT"), atlas.localeText("enUS", "GUIDE_EXPLORATION_FIRST_ROOM_EXIT"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_CHECK_RECESS_LEFT_BEFORE_CORRIDOR_ROOM_TWO"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_CHECK_RECESS_LEFT_BEFORE_CORRIDOR_ROOM_TWO"))
chest(69562, 83650, .443, .382, atlas.localizedField("GUIDE_EXPLORATION_UNDER_WATERWHEEL"), atlas.localeText("enUS", "GUIDE_EXPLORATION_UNDER_WATERWHEEL"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_DIVE_BENEATH_WHEEL_WEST_CHANNEL_SECOND_CHAMBER"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_DIVE_BENEATH_WHEEL_WEST_CHANNEL_SECOND_CHAMBER"))
chest(69561, 83667, .479, .535, atlas.localizedField("GUIDE_EXPLORATION_BENEATH_PLATFORM"), atlas.localeText("enUS", "GUIDE_EXPLORATION_BENEATH_PLATFORM"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_LOOK_UNDER_PLATFORM_EAST_CORNER_PASSAGE_ROOM"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_LOOK_UNDER_PLATFORM_EAST_CORNER_PASSAGE_ROOM"))
chest(69563, 83456, .495, .791, atlas.localizedField("GUIDE_EXPLORATION_RUBBLE_TRACKS"), atlas.localeText("enUS", "GUIDE_EXPLORATION_RUBBLE_TRACKS"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_TURN_LEFT_TRACKS_BOSS_ROOM_CIRCLE_RUBBLE"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_TURN_LEFT_TRACKS_BOSS_ROOM_CIRCLE_RUBBLE"))

chest = delve(caverns, 2302, 40812, 2214, .699, .377, 68739, 40529,
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_SECOND_ROOM_HOLDS_TWO_CHESTS_CHECK_RIM"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_SECOND_ROOM_HOLDS_TWO_CHESTS_CHECK_RIM"))
chest(69544, 83677, .411, .455, atlas.localizedField("GUIDE_EXPLORATION_NORTH_FIRST_ROOM"), atlas.localeText("enUS", "GUIDE_EXPLORATION_NORTH_FIRST_ROOM"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_CHECK_BEHIND_ROCKS_AGAINST_NORTH_WALL_FIRST"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_CHECK_BEHIND_ROCKS_AGAINST_NORTH_WALL_FIRST"))
chest(69546, 83658, .575, .561, atlas.localizedField("GUIDE_EXPLORATION_SOUTHERN_PLATFORM_RIM"), atlas.localeText("enUS", "GUIDE_EXPLORATION_SOUTHERN_PLATFORM_RIM"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_TURN_LEFT_TOP_RAMP_ROOM_TWO_LOOK"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_TURN_LEFT_TOP_RAMP_ROOM_TWO_LOOK"))
chest(69545, 83678, .578, .277, atlas.localizedField("GUIDE_EXPLORATION_THREE_STALAGMITES"), atlas.localeText("enUS", "GUIDE_EXPLORATION_THREE_STALAGMITES"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_CROSS_NORTH_SIDE_SAME_ROOM_WALK_BEHIND"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_CROSS_NORTH_SIDE_SAME_ROOM_WALK_BEHIND"))
chest(69547, 83659, .363, .167, atlas.localizedField("GUIDE_EXPLORATION_TWIN_STALAGMITES"), atlas.localeText("enUS", "GUIDE_EXPLORATION_TWIN_STALAGMITES"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_SEARCH_BEHIND_TWO_STALAGMITES_NORTH_WALL_BOSS"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_SEARCH_BEHIND_TWO_STALAGMITES_NORTH_WALL_BOSS"))

chest = delve(caverns, 2396, 41100, 2214, .81, .982, 103746, 41098,
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_FOLLOW_TITAN_WRECKAGE_TOWARDS_SUMMONING_STONE_CHECK"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_FOLLOW_TITAN_WRECKAGE_TOWARDS_SUMMONING_STONE_CHECK"))
chest(102891, 86343, .734, .396, atlas.localizedField("GUIDE_EXPLORATION_STATUE_HEAD"), atlas.localeText("enUS", "GUIDE_EXPLORATION_STATUE_HEAD"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_LOOK_BESIDE_FALLEN_STATUE_HEAD_AMONG_TITAN"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_LOOK_BESIDE_FALLEN_STATUE_HEAD_AMONG_TITAN"))
chest(102892, 86345, .57, .468, atlas.localizedField("GUIDE_EXPLORATION_CLIFF_BEFORE_STONE"), atlas.localeText("enUS", "GUIDE_EXPLORATION_CLIFF_BEFORE_STONE"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_BEFORE_SUMMONING_STONE_CLIMB_SMALL_CRAG_CIRCLE"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_BEFORE_SUMMONING_STONE_CLIMB_SMALL_CRAG_CIRCLE"))
chest(102894, 86347, .508, .613, atlas.localizedField("GUIDE_EXPLORATION_DIG_BEYOND_STONE"), atlas.localeText("enUS", "GUIDE_EXPLORATION_DIG_BEYOND_STONE"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_PASS_SUMMONING_STONE_CHECK_BLOODSTAINED_DIG_SITE"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_PASS_SUMMONING_STONE_CHECK_BLOODSTAINED_DIG_SITE"))
chest(102893, 86346, .335, .592, atlas.localizedField("GUIDE_EXPLORATION_BETWEEN_HUTS"), atlas.localeText("enUS", "GUIDE_EXPLORATION_BETWEEN_HUTS"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_WALK_BETWEEN_TWO_GOBLIN_HUTS_JUST_BEFORE"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_WALK_BETWEEN_TWO_GOBLIN_HUTS_JUST_BEFORE"))

chest = delve(caverns, 2312, 40808, 2215, .711, .311, 68741, 40531,
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_EASTERN_PAIR_SIT_DIFFERENT_HEIGHTS_START_WATER"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_EASTERN_PAIR_SIT_DIFFERENT_HEIGHTS_START_WATER"))
chest(69528, 83691, .633, .453, atlas.localizedField("GUIDE_EXPLORATION_EASTERN_POOL"), atlas.localeText("enUS", "GUIDE_EXPLORATION_EASTERN_POOL"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_DIVE_BOTTOM_POOL_EAST_SIDE_CAVERN"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_DIVE_BOTTOM_POOL_EAST_SIDE_CAVERN"))
chest(69529, 83672, .402, .621, atlas.localizedField("GUIDE_EXPLORATION_ROCK_MUSHROOM"), atlas.localeText("enUS", "GUIDE_EXPLORATION_ROCK_MUSHROOM"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_CLIMB_ROCK_BESIDE_MUSHROOM_ABOVE_WATER_SOUTH"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_CLIMB_ROCK_BESIDE_MUSHROOM_ABOVE_WATER_SOUTH"))
chest(69530, 83652, .5, .215, atlas.localizedField("GUIDE_EXPLORATION_RED_FOLIAGE"), atlas.localeText("enUS", "GUIDE_EXPLORATION_RED_FOLIAGE"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_CLIMB_SECOND_LEVEL_NORTH_WALL_LOOK_BESIDE"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_CLIMB_SECOND_LEVEL_NORTH_WALL_LOOK_BESIDE"))
chest(69531, 83455, .688, .406, atlas.localizedField("GUIDE_EXPLORATION_UPPER_EASTERN_ROCKS"), atlas.localeText("enUS", "GUIDE_EXPLORATION_UPPER_EASTERN_ROCKS"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_CIRCLE_ROCKS_UPPER_EAST_LEDGE_KEEPING_CLEAR"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_CIRCLE_ROCKS_UPPER_EAST_LEDGE_KEEPING_CLEAR"))

chest = delve(caverns, 2277, 40809, 2215, .346, .468, 68740, 40530,
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_TURN_LEFT_SOON_ENTER_ONE_CHEST_RECESS"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_TURN_LEFT_SOON_ENTER_ONE_CHEST_RECESS"))
chest(69532, 83688, .777, .362, atlas.localizedField("GUIDE_EXPLORATION_ENTRANCE_ALCOVE"), atlas.localeText("enUS", "GUIDE_EXPLORATION_ENTRANCE_ALCOVE"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_CHECK_SMALL_ALCOVE_IMMEDIATELY_LEFT_ENTRANCE"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_CHECK_SMALL_ALCOVE_IMMEDIATELY_LEFT_ENTRANCE"))
chest(69533, 83670, .709, .444, atlas.localizedField("GUIDE_EXPLORATION_TOWER_DROP"), atlas.localeText("enUS", "GUIDE_EXPLORATION_TOWER_DROP"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_KEEP_LEFT_TOWARDS_TOWER_DROP_ONTO_TALL"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_KEEP_LEFT_TOWARDS_TOWER_DROP_ONTO_TALL"))
chest(69535, 83454, .392, .744, atlas.localizedField("GUIDE_EXPLORATION_SOUTHERN_ARMOURY"), atlas.localeText("enUS", "GUIDE_EXPLORATION_SOUTHERN_ARMOURY"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_ENTER_SMALL_ARMOURY_SOUTHERN_END_CHECK_LEFT"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_ENTER_SMALL_ARMOURY_SOUTHERN_END_CHECK_LEFT"))
chest(69534, 83701, .4, .367, atlas.localizedField("GUIDE_EXPLORATION_BELOW_SHIP"), atlas.localeText("enUS", "GUIDE_EXPLORATION_BELOW_SHIP"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_JUMP_OFF_LEFT_SIDE_BOSS_SHIP_ONTO"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_JUMP_OFF_LEFT_SIDE_BOSS_SHIP_ONTO"))

chest = delve(caverns, 2301, 40813, 2215, .506, .532, 68742, 40532,
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_DIVE_FIRST_CHEST_WHERE_LAND_NEXT_PAIR"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_DIVE_FIRST_CHEST_WHERE_LAND_NEXT_PAIR"))
chest(69551, 83453, .523, .137, atlas.localizedField("GUIDE_EXPLORATION_ENTRANCE_POOL"), atlas.localeText("enUS", "GUIDE_EXPLORATION_ENTRANCE_POOL"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_DIVE_POOL_WHERE_LAND_AFTER_FIRST_DROP"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_DIVE_POOL_WHERE_LAND_AFTER_FIRST_DROP"))
chest(69549, 83668, .435, .608, atlas.localizedField("GUIDE_EXPLORATION_WESTERN_DROP"), atlas.localeText("enUS", "GUIDE_EXPLORATION_WESTERN_DROP"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_FOLLOW_WESTERN_LEDGE_SOUTH_CORNER_BESIDE_DROP"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_FOLLOW_WESTERN_LEDGE_SOUTH_CORNER_BESIDE_DROP"))
chest(69550, 83700, .726, .618, atlas.localizedField("GUIDE_EXPLORATION_CHECKPOINT_BOULDER"), atlas.localeText("enUS", "GUIDE_EXPLORATION_CHECKPOINT_BOULDER"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_GO_BEHIND_LARGE_BOULDER_BESIDE_RESTORATION_STONE"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_GO_BEHIND_LARGE_BOULDER_BESIDE_RESTORATION_STONE"))
chest(69548, 83685, .485, .693, atlas.localizedField("GUIDE_EXPLORATION_NORTH_END_BOSS_ROOM"), atlas.localeText("enUS", "GUIDE_EXPLORATION_NORTH_END_BOSS_ROOM"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_CHECK_ROCK_NORTH_CORNER_LAST_CHAMBER"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_CHECK_ROCK_NORTH_CORNER_LAST_CHAMBER"))

chest = delve(caverns, 2310, 40810, 2215, .655, .615, 68743, 40533,
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_STORY_40533_CHESTS_ARE_HIDDEN_WHILE_ARE"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_STORY_40533_CHESTS_ARE_HIDDEN_WHILE_ARE"))
chest(69536, 83679, .511, .651, atlas.localizedField("GUIDE_EXPLORATION_LEFT_ROOM"), atlas.localeText("enUS", "GUIDE_EXPLORATION_LEFT_ROOM"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_ENTER_BUILDING_FIRST_PLATFORM_TURN_SMALL_ROOM"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_ENTER_BUILDING_FIRST_PLATFORM_TURN_SMALL_ROOM"))
chest(69538, 83660, .274, .264, atlas.localizedField("GUIDE_EXPLORATION_BEHIND_ROCKS"), atlas.localeText("enUS", "GUIDE_EXPLORATION_BEHIND_ROCKS"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_CHECK_BEHIND_CLUSTER_ROCKS_NORTHWEST_CORNER"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_CHECK_BEHIND_CLUSTER_ROCKS_NORTHWEST_CORNER"))
chest(69539, 83696, .561, .241, atlas.localizedField("GUIDE_EXPLORATION_NARROW_LEDGE"), atlas.localeText("enUS", "GUIDE_EXPLORATION_NARROW_LEDGE"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_FOLLOW_NARROW_LEDGE_AROUND_RIGHT_SIDE_SECOND"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_FOLLOW_NARROW_LEDGE_AROUND_RIGHT_SIDE_SECOND"))
chest(69537, 83680, .667, .145, atlas.localizedField("GUIDE_EXPLORATION_BUSH_BEYOND_ARENA"), atlas.localeText("enUS", "GUIDE_EXPLORATION_BUSH_BEYOND_ARENA"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_CROSS_PLATFORM_NORTH_BOSS_CHECK_BEHIND_BUSH"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_CROSS_PLATFORM_NORTH_BOSS_CHECK_BEHIND_BUSH"))

chest = delve(caverns, 2347, 40814, 2255, .466, .257, 68746, 40536,
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_STORY_40536_SUPPLIES_GRAPPLE_HIGH_BEAM_STORY"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_STORY_40536_SUPPLIES_GRAPPLE_HIGH_BEAM_STORY"))
chest(69555, 83649, .505, .462, atlas.localizedField("GUIDE_EXPLORATION_RIGHT_CORRIDOR"), atlas.localeText("enUS", "GUIDE_EXPLORATION_RIGHT_CORRIDOR"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_TURN_RIGHT_TREASURE_ROOM_FIRST_HALL_SEARCH"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_TURN_RIGHT_TREASURE_ROOM_FIRST_HALL_SEARCH"))
chest(69553, 83661, .363, .105, atlas.localizedField("GUIDE_EXPLORATION_CEILING_BEAM"), atlas.localeText("enUS", "GUIDE_EXPLORATION_CEILING_BEAM"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_STORY_40536_GRAPPLE_ONTO_HIGH_WOODEN_BEAM"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_STORY_40536_GRAPPLE_ONTO_HIGH_WOODEN_BEAM"))
chest(69552, 83681, .46, .461, atlas.localizedField("GUIDE_EXPLORATION_PILLAR_OVER_TREASURE_ROOM"), atlas.localeText("enUS", "GUIDE_EXPLORATION_PILLAR_OVER_TREASURE_ROOM"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_AFTER_BOSS_STOP_BEFORE_HOLE_DROP_ONTO"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_AFTER_BOSS_STOP_BEFORE_HOLE_DROP_ONTO"))
chest(69554, 83662, .425, .477, atlas.localizedField("GUIDE_EXPLORATION_LOWER_BEAM"), atlas.localeText("enUS", "GUIDE_EXPLORATION_LOWER_BEAM"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_PILLAR_JUMP_ONTO_WOODEN_BEAM_IMMEDIATELY_BELOW"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_PILLAR_JUMP_ONTO_WOODEN_BEAM_IMMEDIATELY_BELOW"))

chest = delve(caverns, 2299, 40815, 2213, .581, .658, 68744, 40534,
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_STORY_40534_OPENS_THREE_PATHS_OTHER_STORIES"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_STORY_40534_OPENS_THREE_PATHS_OTHER_STORIES"))
chest(69558, 83664, .359, .346, atlas.localizedField("GUIDE_EXPLORATION_STATUE_STAIRS"), atlas.localeText("enUS", "GUIDE_EXPLORATION_STATUE_STAIRS"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_BEFORE_GOING_DOWNSTAIRS_WALK_BEHIND_STATUE_RIGHT"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_BEFORE_GOING_DOWNSTAIRS_WALK_BEHIND_STATUE_RIGHT"))
chest(69556, 83682, .637, .324, atlas.localizedField("GUIDE_EXPLORATION_NORTHERN_GRATE"), atlas.localeText("enUS", "GUIDE_EXPLORATION_NORTHERN_GRATE"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_CHECK_GRATE_BETWEEN_NORTH_NORTHEAST_ROOMS_STORY"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_CHECK_GRATE_BETWEEN_NORTH_NORTHEAST_ROOMS_STORY"))
chest(69557, 83663, .396, .693, atlas.localizedField("GUIDE_EXPLORATION_SOUTHERN_GRATE"), atlas.localeText("enUS", "GUIDE_EXPLORATION_SOUTHERN_GRATE"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_FOLLOW_CORRIDOR_SOUTHWEST_ROOM_SOUTH_ROOM_STORY"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_FOLLOW_CORRIDOR_SOUTHWEST_ROOM_SOUTH_ROOM_STORY"))
chest(69559, 83697, .72, .888, atlas.localizedField("GUIDE_EXPLORATION_SOUTHEASTERN_ROOM"), atlas.localeText("enUS", "GUIDE_EXPLORATION_SOUTHEASTERN_ROOM"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_GO_FAR_SOUTH_CORNER_SOUTHEASTERN_CHAMBER"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_GO_FAR_SOUTH_CORNER_SOUTHEASTERN_CHAMBER"))

chest = delve(caverns, 2259, 40811, 2255, .555, .749, 68745, 40535,
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_CIRCLE_POOL_RIGHT_BEFORE_DIVING_FIRST_TIME"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_CIRCLE_POOL_RIGHT_BEFORE_DIVING_FIRST_TIME"))
chest(69543, 83651, .597, .247, atlas.localizedField("GUIDE_EXPLORATION_ENTRANCE_CORAL"), atlas.localeText("enUS", "GUIDE_EXPLORATION_ENTRANCE_CORAL"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_WALK_AROUND_DIVE_POINT_CHECK_BEHIND_CORAL"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_WALK_AROUND_DIVE_POINT_CHECK_BEHIND_CORAL"))
chest(69540, 83686, .647, .493, atlas.localizedField("GUIDE_EXPLORATION_REEF_TOP"), atlas.localeText("enUS", "GUIDE_EXPLORATION_REEF_TOP"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_TURN_LEFT_ENTERING_MAIN_CAVE_DROP_PLATFORM"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_TURN_LEFT_ENTERING_MAIN_CAVE_DROP_PLATFORM"))
chest(69541, 83687, .447, .497, atlas.localizedField("GUIDE_EXPLORATION_GLOWING_STRUCTURE"), atlas.localeText("enUS", "GUIDE_EXPLORATION_GLOWING_STRUCTURE"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_MIDDLE_CHAMBER_CHECK_BEHIND_CORAL_GLOWING_BUILDING"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_MIDDLE_CHAMBER_CHECK_BEHIND_CORAL_GLOWING_BUILDING"))
chest(69542, 83669, .351, .586, atlas.localizedField("GUIDE_EXPLORATION_WESTERN_CORRIDOR"), atlas.localeText("enUS", "GUIDE_EXPLORATION_WESTERN_CORRIDOR"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_WAY_FINAL_CHAMBER_CIRCLE_CORAL_SOUTH_RESTORATION"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_WAY_FINAL_CHAMBER_CIRCLE_CORAL_SOUTH_RESTORATION"))

chest = delve(caverns, 2420, 41101, 2346, .352, .522, 103747, 41099,
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_SEARCH_LEVELS_SLUICE_LAST_HIDDEN_CHEST_INSIDE"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_SEARCH_LEVELS_SLUICE_LAST_HIDDEN_CHEST_INSIDE"))
chest(102898, 86790, .334, .733, atlas.localizedField("GUIDE_EXPLORATION_WATERLINE"), atlas.localeText("enUS", "GUIDE_EXPLORATION_WATERLINE"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_TURN_LEFT_ENTER_MAIN_PIT_DROP_PLATFORM"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_TURN_LEFT_ENTER_MAIN_PIT_DROP_PLATFORM"))
chest(102900, 86789, .776, .395, atlas.localizedField("GUIDE_EXPLORATION_METAL_BEAM"), atlas.localeText("enUS", "GUIDE_EXPLORATION_METAL_BEAM"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_TURN_RIGHT_UPPER_LEVEL_CROSS_BEAM_LIP"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_TURN_RIGHT_UPPER_LEVEL_CROSS_BEAM_LIP"), 2422)
chest(102897, 86787, .61, .639, atlas.localizedField("GUIDE_EXPLORATION_TANK_BOSS"), atlas.localeText("enUS", "GUIDE_EXPLORATION_TANK_BOSS"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_LOOK_BEHIND_FLUID_TANK_RIGHT_BOSS_PLATFORM"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_LOOK_BEHIND_FLUID_TANK_RIGHT_BOSS_PLATFORM"))
chest(109140, 86788, .768, .75, atlas.localizedField("GUIDE_EXPLORATION_TREASURE_ROOM_RECESS"), atlas.localeText("enUS", "GUIDE_EXPLORATION_TREASURE_ROOM_RECESS"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_ONCE_TREASURE_ROOM_WALK_RIGHT_REGULAR_REWARD"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_ONCE_TREASURE_ROOM_WALK_RIGHT_REGULAR_REWARD"))

chest = delve(caverns, 2455, 42679, 2371, .551, .481, 106405, 42771,
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_USE_CENTRAL_RINGS_ORIENT_YOURSELF_CROSS_BARRIERS"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_USE_CENTRAL_RINGS_ORIENT_YOURSELF_CROSS_BARRIERS"))
chest(105904, 90839, .439, .647, atlas.localizedField("GUIDE_EXPLORATION_PINK_PIPE"), atlas.localeText("enUS", "GUIDE_EXPLORATION_PINK_PIPE"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_SOUTHWEST_EDGE_FIRST_RING_DROP_ONTO_TIP"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_SOUTHWEST_EDGE_FIRST_RING_DROP_ONTO_TIP"))
chest(105903, 83692, .621, .382, atlas.localizedField("GUIDE_EXPLORATION_PLATFORM_BELOW_RING"), atlas.localeText("enUS", "GUIDE_EXPLORATION_PLATFORM_BELOW_RING"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_TAKE_FIRST_LEVEL_WAYGATE_LOOK_DOWN_NORTH"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_TAKE_FIRST_LEVEL_WAYGATE_LOOK_DOWN_NORTH"), 2454)
chest(109146, 92573, .497, .926, atlas.localizedField("GUIDE_EXPLORATION_DOUBLE_BARRIER"), atlas.localeText("enUS", "GUIDE_EXPLORATION_DOUBLE_BARRIER"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_CHECKPOINT_RING_DROP_SOUTH_SHUT_DOOR_USE"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_CHECKPOINT_RING_DROP_SOUTH_SHUT_DOOR_USE"))
chest(105905, 83673, .62, .111, atlas.localizedField("GUIDE_EXPLORATION_CAVE_STAIRS"), atlas.localeText("enUS", "GUIDE_EXPLORATION_CAVE_STAIRS"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_TOP_RING_AIM_SPELL_1246323_TOWARDS_NORTHWEST"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_TOP_RING_AIM_SPELL_1246323_TOWARDS_NORTHWEST"))

local function challenge(id, entrance, title, englishTitle, hint, englishHint)
    local prefix = ("{achievement:%d} {point:%d}. "):format(id, entrance)
    caverns.sections[#caverns.sections + 1] = {
        key = "challenge:" .. id, title = title, englishTitle = englishTitle,
        text = prefix .. hint, englishText = prefix .. englishHint, completionAchievement = id,
    }
end

challenge(40445, entrances[40803], atlas.localizedField("GUIDE_EXPLORATION_DODGE_SPORES"), atlas.localeText("enUS", "GUIDE_EXPLORATION_DODGE_SPORES"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_COMPLETE_TIER_8_HIGHER_FUNGARIAN_DELVE_WITHOUT"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_COMPLETE_TIER_8_HIGHER_FUNGARIAN_DELVE_WITHOUT"))
challenge(40453, entrances[40806], atlas.localizedField("GUIDE_EXPLORATION_AVOID_WEBS_EGGS"), atlas.localeText("enUS", "GUIDE_EXPLORATION_AVOID_WEBS_EGGS"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_COMPLETE_TIER_8_HIGHER_NERUBIAN_DELVE_WITHOUT"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_COMPLETE_TIER_8_HIGHER_NERUBIAN_DELVE_WITHOUT"))
challenge(40454, entrances[40809], atlas.localizedField("GUIDE_EXPLORATION_STAY_OUT_SIGHT"), atlas.localeText("enUS", "GUIDE_EXPLORATION_STAY_OUT_SIGHT"),
    atlas.localizedField("GUIDE_EXPLORATION_TEXT_TIER_8_HIGHER_AVOID_PURPLE_SCOUTING_CIRCLES"),
    atlas.localeText("enUS", "GUIDE_EXPLORATION_TEXT_TIER_8_HIGHER_AVOID_PURPLE_SCOUTING_CIRCLES"))

caverns.sections[#caverns.sections + 1] = {
    key = "companion", title = atlas.localizedField("GUIDE_TITLE_COMPANION_PROGRESS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_COMPANION_PROGRESS"),
    text = atlas.localizedField("GUIDE_EXPLORATION_COMPANION_PROGRESS_TEXT"),
    englishText = atlas.localeText("enUS", "GUIDE_EXPLORATION_COMPANION_PROGRESS_TEXT"),
    completionAchievement = { 40538, 40635 },
}

local zekvir = point(caverns, 2213, .067, .339, atlas.localizedField("GUIDE_SHARED_LAIR_ENTRANCE"), atlas.localeText("enUS", "GUIDE_SHARED_LAIR_ENTRANCE"))
local dome = point(caverns, 2346, .527, .094, atlas.localizedField("GUIDE_EXPLORATION_DOME_ENTRANCE"), atlas.localeText("enUS", "GUIDE_EXPLORATION_DOME_ENTRANCE"))
local sanctuary = point(caverns, 2472, .385, .511, atlas.localizedField("GUIDE_EXPLORATION_SANCTUARY_ENTRANCE"), atlas.localeText("enUS", "GUIDE_EXPLORATION_SANCTUARY_ENTRANCE"))
caverns.sections[#caverns.sections + 1] = {
    key = "nemesis", title = atlas.localizedField("GUIDE_TITLE_ONE_THREE_NEMESES"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_ONE_THREE_NEMESES"),
    text = atlas.localizedField("GUIDE_EXPLORATION_ONE_THREE_NEMESES_TEXT"):format(zekvir, dome, sanctuary),
    englishText = atlas.localeText("enUS", "GUIDE_EXPLORATION_ONE_THREE_NEMESES_TEXT"):format(zekvir, dome, sanctuary),
    liveProgress = true, completionCriterion = {
        achievement = 40438, assets = { 40103, 41530, 42193, 221427, 225204, 234168, 236626, 244752, 244753 },
    },
}
