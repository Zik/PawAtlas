local _, atlas = ...
local npcNames = atlas.referenceNames.npc

-- Shard tracking quests, floor coordinates and landmarks:
-- https://github.com/zarillion/handynotes-plugins/blob/7b6315dc2ac5789905bd6b4f7bdbd17a3e1b5eef/plugins/09_Shadowlands/zones/bastion.lua
-- https://www.wowhead.com/achievement=14339/shard-labor
-- https://www.wowhead.com/ru/object=355435
-- https://news.blizzard.com/ru-ru/article/23537373/znakomstvo-s-kovenantami-shadowlands
-- Outdoor object IDs were matched to the coordinates of the individual Wowhead objects.
-- Mallet, vesper and chest quest flags: AllTheThings, Bastion / Achievements / Shard Labor.
-- https://github.com/DFortun81/AllTheThings/blob/bacba6209940b0e08a60cda699313d22450830cc/.contrib/.db/standard/02%20-%20Outdoor%20Zones/13%20Shadowlands/Bastion/Achievements.lua
local places = {
    [1533] = atlas.sourceUiMaps[1533],
    [1666] = atlas.sourceUiMaps[1666],
    [1693] = { atlas.localizedField("GUIDE_SILVERWIND_SPIRES_ASCENSION_GARDENS_REPOSE"), atlas.localeText("enUS", "GUIDE_SILVERWIND_SPIRES_ASCENSION_GARDENS_REPOSE") },
    [1694] = { atlas.localizedField("GUIDE_SILVERWIND_SPIRES_ASCENSION_FONT_FEALTY"), atlas.localeText("enUS", "GUIDE_SILVERWIND_SPIRES_ASCENSION_FONT_FEALTY") },
}
local points, sections = {}, {}

local function addPoint(map, x, y, name, englishName, npc)
    points[#points + 1] = {
        map = map, x = x, y = y, place = places[map][1], englishPlace = places[map][2],
        boss = name, englishBoss = englishName, npc = npc,
        npcName = npc and name, englishNpcName = npc and englishName,
    }
    return #points
end

local shardNames = { atlas.localizedField("GUIDE_SILVERWIND_ANIMA_CRYSTAL_SHARD"), atlas.localeText("enUS", "GUIDE_SILVERWIND_ANIMA_CRYSTAL_SHARD") }
local function shard(map, x, y, quest, object, title, englishTitle, hint, englishHint)
    atlas.referenceNames.object[object] = shardNames
    local index = addPoint(map, x, y, title, englishTitle)
    sections[#sections + 1] = {
        key = "shard:" .. quest, point = index, title = title, englishTitle = englishTitle,
        hint = hint, englishHint = englishHint,
        text = ("{object:%d} {point:%d}. %s"):format(object, index, hint),
        englishText = ("{object:%d} {point:%d}. %s"):format(object, index, englishHint),
        completionFlag = { id = quest, account = true },
    }
end

shard(1533, 0.3905, 0.7704, 61225, 353835,
    atlas.localizedField("GUIDE_SILVERWIND_BENEATH_CRUCIBLE_BRIDGE"), atlas.localeText("enUS", "GUIDE_SILVERWIND_BENEATH_CRUCIBLE_BRIDGE"),
    atlas.localizedField("GUIDE_SILVERWIND_BENEATH_CRUCIBLE_BRIDGE_TEXT"),
    atlas.localeText("enUS", "GUIDE_SILVERWIND_BENEATH_CRUCIBLE_BRIDGE_TEXT"))
shard(1533, 0.4363, 0.7622, 61235, 355534,
    atlas.localizedField("GUIDE_SILVERWIND_WATERFALL_LEDGE"), atlas.localeText("enUS", "GUIDE_SILVERWIND_WATERFALL_LEDGE"),
    atlas.localizedField("GUIDE_SILVERWIND_WATERFALL_LEDGE_TEXT"),
    atlas.localeText("enUS", "GUIDE_SILVERWIND_WATERFALL_LEDGE_TEXT"))
shard(1533, 0.4842, 0.7273, 61236, 355535,
    atlas.localizedField("GUIDE_SILVERWIND_ASPIRANTS_REST_ARCH"), atlas.localeText("enUS", "GUIDE_SILVERWIND_ASPIRANTS_REST_ARCH"),
    atlas.localizedField("GUIDE_SILVERWIND_ASPIRANTS_REST_ARCH_TEXT"),
    atlas.localeText("enUS", "GUIDE_SILVERWIND_ASPIRANTS_REST_ARCH_TEXT"))
shard(1533, 0.5267, 0.7555, 61237, 355536,
    atlas.localizedField("GUIDE_SILVERWIND_LEDGE_WATERLINE"), atlas.localeText("enUS", "GUIDE_SILVERWIND_LEDGE_WATERLINE"),
    atlas.localizedField("GUIDE_SILVERWIND_LEDGE_WATERLINE_TEXT"),
    atlas.localeText("enUS", "GUIDE_SILVERWIND_LEDGE_WATERLINE_TEXT"))
shard(1533, 0.5331, 0.7362, 61238, 355537,
    atlas.localizedField("GUIDE_SILVERWIND_UNDER_FOOTBRIDGE"), atlas.localeText("enUS", "GUIDE_SILVERWIND_UNDER_FOOTBRIDGE"),
    atlas.localizedField("GUIDE_SILVERWIND_UNDER_FOOTBRIDGE_TEXT"),
    atlas.localeText("enUS", "GUIDE_SILVERWIND_UNDER_FOOTBRIDGE_TEXT"))
shard(1533, 0.5349, 0.8060, 61239, 355539,
    atlas.localizedField("GUIDE_SILVERWIND_SOLITARY_PILLAR"), atlas.localeText("enUS", "GUIDE_SILVERWIND_SOLITARY_PILLAR"),
    atlas.localizedField("GUIDE_SILVERWIND_SOLITARY_PILLAR_TEXT"),
    atlas.localeText("enUS", "GUIDE_SILVERWIND_SOLITARY_PILLAR_TEXT"))
shard(1533, 0.5596, 0.8666, 61241, 355540,
    atlas.localizedField("GUIDE_SILVERWIND_ABOVE_CHAMBER_ENTRANCE"), atlas.localeText("enUS", "GUIDE_SILVERWIND_ABOVE_CHAMBER_ENTRANCE"),
    atlas.localizedField("GUIDE_SILVERWIND_ABOVE_CHAMBER_ENTRANCE_TEXT"),
    atlas.localeText("enUS", "GUIDE_SILVERWIND_ABOVE_CHAMBER_ENTRANCE_TEXT"))
shard(1533, 0.6104, 0.8566, 61244, 355542,
    atlas.localizedField("GUIDE_SILVERWIND_ROCK_CLIFF_FACE"), atlas.localeText("enUS", "GUIDE_SILVERWIND_ROCK_CLIFF_FACE"),
    atlas.localizedField("GUIDE_SILVERWIND_ROCK_CLIFF_FACE_TEXT"),
    atlas.localeText("enUS", "GUIDE_SILVERWIND_ROCK_CLIFF_FACE_TEXT"))
shard(1533, 0.5810, 0.8008, 61245, 355543,
    atlas.localizedField("GUIDE_SILVERWIND_ROCK_ABOVE_CASCADE"), atlas.localeText("enUS", "GUIDE_SILVERWIND_ROCK_ABOVE_CASCADE"),
    atlas.localizedField("GUIDE_SILVERWIND_ROCK_ABOVE_CASCADE_TEXT"),
    atlas.localeText("enUS", "GUIDE_SILVERWIND_ROCK_ABOVE_CASCADE_TEXT"))
shard(1533, 0.5687, 0.7498, 61247, 355544,
    atlas.localizedField("GUIDE_SILVERWIND_WALL_ABOVE_FOUNTAIN"), atlas.localeText("enUS", "GUIDE_SILVERWIND_WALL_ABOVE_FOUNTAIN"),
    atlas.localizedField("GUIDE_SILVERWIND_WALL_ABOVE_FOUNTAIN_TEXT"),
    atlas.localeText("enUS", "GUIDE_SILVERWIND_WALL_ABOVE_FOUNTAIN_TEXT"))
shard(1533, 0.6552, 0.7192, 61249, 355545,
    atlas.localizedField("GUIDE_SILVERWIND_PURITYS_PINNACLE_UPPER_TIER"), atlas.localeText("enUS", "GUIDE_SILVERWIND_PURITYS_PINNACLE_UPPER_TIER"),
    atlas.localizedField("GUIDE_SILVERWIND_PURITYS_PINNACLE_UPPER_TIER_TEXT"),
    atlas.localeText("enUS", "GUIDE_SILVERWIND_PURITYS_PINNACLE_UPPER_TIER_TEXT"))
shard(1533, 0.5815, 0.6391, 61250, 355546,
    atlas.localizedField("GUIDE_SILVERWIND_BEHIND_WATERFALL_STAIRS"), atlas.localeText("enUS", "GUIDE_SILVERWIND_BEHIND_WATERFALL_STAIRS"),
    atlas.localizedField("GUIDE_SILVERWIND_BEHIND_WATERFALL_STAIRS_TEXT"),
    atlas.localeText("enUS", "GUIDE_SILVERWIND_BEHIND_WATERFALL_STAIRS_TEXT"))
shard(1533, 0.5400, 0.5970, 61251, 355548,
    atlas.localizedField("GUIDE_SILVERWIND_BELL_FOOT_FALLS"), atlas.localeText("enUS", "GUIDE_SILVERWIND_BELL_FOOT_FALLS"),
    atlas.localizedField("GUIDE_SILVERWIND_BELL_FOOT_FALLS_TEXT"),
    atlas.localeText("enUS", "GUIDE_SILVERWIND_BELL_FOOT_FALLS_TEXT"))
shard(1533, 0.4670, 0.6595, 61253, 355549,
    atlas.localizedField("GUIDE_SILVERWIND_FALLEN_ARCH"), atlas.localeText("enUS", "GUIDE_SILVERWIND_FALLEN_ARCH"),
    atlas.localizedField("GUIDE_SILVERWIND_FALLEN_ARCH_TEXT"),
    atlas.localeText("enUS", "GUIDE_SILVERWIND_FALLEN_ARCH_TEXT"))
shard(1533, 0.5068, 0.5614, 61254, 355551,
    atlas.localizedField("GUIDE_SILVERWIND_HUT_ROOF_BEAM"), atlas.localeText("enUS", "GUIDE_SILVERWIND_HUT_ROOF_BEAM"),
    atlas.localizedField("GUIDE_SILVERWIND_HUT_ROOF_BEAM_TEXT"),
    atlas.localeText("enUS", "GUIDE_SILVERWIND_HUT_ROOF_BEAM_TEXT"))
shard(1533, 0.3484, 0.6578, 61257, 355552,
    atlas.localizedField("GUIDE_SILVERWIND_LEDGE_BEHIND_EPISTASIA"), atlas.localeText("enUS", "GUIDE_SILVERWIND_LEDGE_BEHIND_EPISTASIA"),
    atlas.localizedField("GUIDE_SILVERWIND_LEDGE_BEHIND_EPISTASIA_TEXT"),
    atlas.localeText("enUS", "GUIDE_SILVERWIND_LEDGE_BEHIND_EPISTASIA_TEXT"))
shard(1533, 0.5167, 0.4802, 61258, 355553,
    atlas.localizedField("GUIDE_SILVERWIND_HEROS_REST_LOWER_RIM"), atlas.localeText("enUS", "GUIDE_SILVERWIND_HEROS_REST_LOWER_RIM"),
    atlas.localizedField("GUIDE_SILVERWIND_HEROS_REST_LOWER_RIM_TEXT"),
    atlas.localeText("enUS", "GUIDE_SILVERWIND_HEROS_REST_LOWER_RIM_TEXT"))
shard(1533, 0.4708, 0.4923, 61260, 355555,
    atlas.localizedField("GUIDE_SILVERWIND_MIDDLE_CLIFF_TIER"), atlas.localeText("enUS", "GUIDE_SILVERWIND_MIDDLE_CLIFF_TIER"),
    atlas.localizedField("GUIDE_SILVERWIND_MIDDLE_CLIFF_TIER_TEXT"),
    atlas.localeText("enUS", "GUIDE_SILVERWIND_MIDDLE_CLIFF_TIER_TEXT"))
shard(1533, 0.4139, 0.4663, 61261, 355556,
    atlas.localizedField("GUIDE_SILVERWIND_ABOVE_DIONAES_CAVE"), atlas.localeText("enUS", "GUIDE_SILVERWIND_ABOVE_DIONAES_CAVE"),
    atlas.localizedField("GUIDE_SILVERWIND_ABOVE_DIONAES_CAVE_TEXT"),
    atlas.localeText("enUS", "GUIDE_SILVERWIND_ABOVE_DIONAES_CAVE_TEXT"))
shard(1533, 0.4004, 0.5912, 61263, 355558,
    atlas.localizedField("GUIDE_SILVERWIND_PILLAR_BELOW_BLUFF"), atlas.localeText("enUS", "GUIDE_SILVERWIND_PILLAR_BELOW_BLUFF"),
    atlas.localizedField("GUIDE_SILVERWIND_PILLAR_BELOW_BLUFF_TEXT"),
    atlas.localeText("enUS", "GUIDE_SILVERWIND_PILLAR_BELOW_BLUFF_TEXT"))
shard(1533, 0.3852, 0.5326, 61264, 355559,
    atlas.localizedField("GUIDE_SILVERWIND_TILTED_RUIN"), atlas.localeText("enUS", "GUIDE_SILVERWIND_TILTED_RUIN"),
    atlas.localizedField("GUIDE_SILVERWIND_TILTED_RUIN_TEXT"),
    atlas.localeText("enUS", "GUIDE_SILVERWIND_TILTED_RUIN_TEXT"))
shard(1533, 0.5764, 0.5567, 61270, 355564,
    atlas.localizedField("GUIDE_SILVERWIND_ROOTS_ABOVE_CAVE"), atlas.localeText("enUS", "GUIDE_SILVERWIND_ROOTS_ABOVE_CAVE"),
    atlas.localizedField("GUIDE_SILVERWIND_ROOTS_ABOVE_CAVE_TEXT"),
    atlas.localeText("enUS", "GUIDE_SILVERWIND_ROOTS_ABOVE_CAVE_TEXT"))
shard(1533, 0.6525, 0.4288, 61271, 355565,
    atlas.localizedField("GUIDE_SILVERWIND_UPPER_TERRACE_BOOKCASE"), atlas.localeText("enUS", "GUIDE_SILVERWIND_UPPER_TERRACE_BOOKCASE"),
    atlas.localizedField("GUIDE_SILVERWIND_UPPER_TERRACE_BOOKCASE_TEXT"),
    atlas.localeText("enUS", "GUIDE_SILVERWIND_UPPER_TERRACE_BOOKCASE_TEXT"))
shard(1533, 0.7238, 0.4029, 61273, 355566,
    atlas.localizedField("GUIDE_SILVERWIND_UNDER_OVERHANG"), atlas.localeText("enUS", "GUIDE_SILVERWIND_UNDER_OVERHANG"),
    atlas.localizedField("GUIDE_SILVERWIND_UNDER_OVERHANG_TEXT"),
    atlas.localeText("enUS", "GUIDE_SILVERWIND_UNDER_OVERHANG_TEXT"))
shard(1533, 0.6689, 0.2692, 61274, 355567,
    atlas.localizedField("GUIDE_SILVERWIND_NORTH_EDGE_PLATFORM"), atlas.localeText("enUS", "GUIDE_SILVERWIND_NORTH_EDGE_PLATFORM"),
    atlas.localizedField("GUIDE_SILVERWIND_NORTH_EDGE_PLATFORM_TEXT"),
    atlas.localeText("enUS", "GUIDE_SILVERWIND_NORTH_EDGE_PLATFORM_TEXT"))
shard(1533, 0.5755, 0.3827, 61275, 355568,
    atlas.localizedField("GUIDE_SILVERWIND_BARRELS_HALL_BEASTS"), atlas.localeText("enUS", "GUIDE_SILVERWIND_BARRELS_HALL_BEASTS"),
    atlas.localizedField("GUIDE_SILVERWIND_BARRELS_HALL_BEASTS_TEXT"),
    atlas.localeText("enUS", "GUIDE_SILVERWIND_BARRELS_HALL_BEASTS_TEXT"))
shard(1533, 0.5216, 0.3939, 61277, 355569,
    atlas.localizedField("GUIDE_SILVERWIND_PILLAR_BESIDE_RIDGE"), atlas.localeText("enUS", "GUIDE_SILVERWIND_PILLAR_BESIDE_RIDGE"),
    atlas.localizedField("GUIDE_SILVERWIND_PILLAR_BESIDE_RIDGE_TEXT"),
    atlas.localeText("enUS", "GUIDE_SILVERWIND_PILLAR_BESIDE_RIDGE_TEXT"))
shard(1533, 0.4999, 0.3826, 61278, 355570,
    atlas.localizedField("GUIDE_SILVERWIND_ROCK_BELOW_BRIDGE"), atlas.localeText("enUS", "GUIDE_SILVERWIND_ROCK_BELOW_BRIDGE"),
    atlas.localizedField("GUIDE_SILVERWIND_ROCK_BELOW_BRIDGE_TEXT"),
    atlas.localeText("enUS", "GUIDE_SILVERWIND_ROCK_BELOW_BRIDGE_TEXT"))
shard(1533, 0.4848, 0.3491, 61279, 355571,
    atlas.localizedField("GUIDE_SILVERWIND_COLUMN_BELOW_RIDGE"), atlas.localeText("enUS", "GUIDE_SILVERWIND_COLUMN_BELOW_RIDGE"),
    atlas.localizedField("GUIDE_SILVERWIND_COLUMN_BELOW_RIDGE_TEXT"),
    atlas.localeText("enUS", "GUIDE_SILVERWIND_COLUMN_BELOW_RIDGE_TEXT"))
shard(1533, 0.5672, 0.2884, 61280, 355572,
    atlas.localizedField("GUIDE_SILVERWIND_TABLE_BEHIND_BULWARK"), atlas.localeText("enUS", "GUIDE_SILVERWIND_TABLE_BEHIND_BULWARK"),
    atlas.localizedField("GUIDE_SILVERWIND_TABLE_BEHIND_BULWARK_TEXT"),
    atlas.localeText("enUS", "GUIDE_SILVERWIND_TABLE_BEHIND_BULWARK_TEXT"))
shard(1533, 0.5620, 0.1731, 61281, 355573,
    atlas.localizedField("GUIDE_SILVERWIND_LEDGE_ABOVE_MEMORIAL"), atlas.localeText("enUS", "GUIDE_SILVERWIND_LEDGE_ABOVE_MEMORIAL"),
    atlas.localizedField("GUIDE_SILVERWIND_LEDGE_ABOVE_MEMORIAL_TEXT"),
    atlas.localeText("enUS", "GUIDE_SILVERWIND_LEDGE_ABOVE_MEMORIAL_TEXT"))
shard(1533, 0.5988, 0.1391, 61282, 355574,
    atlas.localizedField("GUIDE_SILVERWIND_ROCK_BENEATH_RIDGE"), atlas.localeText("enUS", "GUIDE_SILVERWIND_ROCK_BENEATH_RIDGE"),
    atlas.localizedField("GUIDE_SILVERWIND_ROCK_BENEATH_RIDGE_TEXT"),
    atlas.localeText("enUS", "GUIDE_SILVERWIND_ROCK_BENEATH_RIDGE_TEXT"))
shard(1533, 0.5244, 0.0942, 61283, 355575,
    atlas.localizedField("GUIDE_SILVERWIND_BARRELS_BENEATH_MIRIS_CHAPEL"), atlas.localeText("enUS", "GUIDE_SILVERWIND_BARRELS_BENEATH_MIRIS_CHAPEL"),
    atlas.localizedField("GUIDE_SILVERWIND_BARRELS_BENEATH_MIRIS_CHAPEL_TEXT"),
    atlas.localeText("enUS", "GUIDE_SILVERWIND_BARRELS_BENEATH_MIRIS_CHAPEL_TEXT"))
shard(1533, 0.4669, 0.1804, 61284, 355576,
    atlas.localizedField("GUIDE_SILVERWIND_BEYOND_STEWARD_STATUE"), atlas.localeText("enUS", "GUIDE_SILVERWIND_BEYOND_STEWARD_STATUE"),
    atlas.localizedField("GUIDE_SILVERWIND_BEYOND_STEWARD_STATUE_TEXT"),
    atlas.localeText("enUS", "GUIDE_SILVERWIND_BEYOND_STEWARD_STATUE_TEXT"))
shard(1533, 0.4494, 0.2845, 61285, 355577,
    atlas.localizedField("GUIDE_SILVERWIND_FAR_LEDGE_FALLS"), atlas.localeText("enUS", "GUIDE_SILVERWIND_FAR_LEDGE_FALLS"),
    atlas.localizedField("GUIDE_SILVERWIND_FAR_LEDGE_FALLS_TEXT"),
    atlas.localeText("enUS", "GUIDE_SILVERWIND_FAR_LEDGE_FALLS_TEXT"))
shard(1533, 0.4230, 0.2402, 61286, 355580,
    atlas.localizedField("GUIDE_SILVERWIND_ARCH_ABOVE_ROAD"), atlas.localeText("enUS", "GUIDE_SILVERWIND_ARCH_ABOVE_ROAD"),
    atlas.localizedField("GUIDE_SILVERWIND_ARCH_ABOVE_ROAD_TEXT"),
    atlas.localeText("enUS", "GUIDE_SILVERWIND_ARCH_ABOVE_ROAD_TEXT"))
shard(1533, 0.3710, 0.2468, 61287, 355581,
    atlas.localizedField("GUIDE_SILVERWIND_LIP_SMALL_FALLS"), atlas.localeText("enUS", "GUIDE_SILVERWIND_LIP_SMALL_FALLS"),
    atlas.localizedField("GUIDE_SILVERWIND_LIP_SMALL_FALLS_TEXT"),
    atlas.localeText("enUS", "GUIDE_SILVERWIND_LIP_SMALL_FALLS_TEXT"))
shard(1533, 0.4281, 0.3321, 61288, 355582,
    atlas.localizedField("GUIDE_SILVERWIND_TIP_ROCK_SHELF"), atlas.localeText("enUS", "GUIDE_SILVERWIND_TIP_ROCK_SHELF"),
    atlas.localizedField("GUIDE_SILVERWIND_TIP_ROCK_SHELF_TEXT"),
    atlas.localeText("enUS", "GUIDE_SILVERWIND_TIP_ROCK_SHELF_TEXT"))
shard(1533, 0.4271, 0.3940, 61289, 355583,
    atlas.localizedField("GUIDE_SILVERWIND_GAZEBO_ROOF"), atlas.localeText("enUS", "GUIDE_SILVERWIND_GAZEBO_ROOF"),
    atlas.localizedField("GUIDE_SILVERWIND_GAZEBO_ROOF_TEXT"),
    atlas.localeText("enUS", "GUIDE_SILVERWIND_GAZEBO_ROOF_TEXT"))
shard(1533, 0.3303, 0.3762, 61290, 355584,
    atlas.localizedField("GUIDE_SILVERWIND_NARROW_CLIFF_LEDGE"), atlas.localeText("enUS", "GUIDE_SILVERWIND_NARROW_CLIFF_LEDGE"),
    atlas.localizedField("GUIDE_SILVERWIND_NARROW_CLIFF_LEDGE_TEXT"),
    atlas.localeText("enUS", "GUIDE_SILVERWIND_NARROW_CLIFF_LEDGE_TEXT"))
shard(1533, 0.3100, 0.2747, 61291, 355585,
    atlas.localizedField("GUIDE_SILVERWIND_POND_STATUE"), atlas.localeText("enUS", "GUIDE_SILVERWIND_POND_STATUE"),
    atlas.localizedField("GUIDE_SILVERWIND_POND_STATUE_TEXT"),
    atlas.localeText("enUS", "GUIDE_SILVERWIND_POND_STATUE_TEXT"))
shard(1533, 0.3061, 0.2373, 61292, 355586,
    atlas.localizedField("GUIDE_SILVERWIND_TOP_STONE_ARCH"), atlas.localeText("enUS", "GUIDE_SILVERWIND_TOP_STONE_ARCH"),
    atlas.localizedField("GUIDE_SILVERWIND_TOP_STONE_ARCH_TEXT"),
    atlas.localeText("enUS", "GUIDE_SILVERWIND_TOP_STONE_ARCH_TEXT"))
shard(1533, 0.2464, 0.2298, 61293, 355587,
    atlas.localizedField("GUIDE_SILVERWIND_LOWER_PLATFORM_PILLAR"), atlas.localeText("enUS", "GUIDE_SILVERWIND_LOWER_PLATFORM_PILLAR"),
    atlas.localizedField("GUIDE_SILVERWIND_LOWER_PLATFORM_PILLAR_TEXT"),
    atlas.localeText("enUS", "GUIDE_SILVERWIND_LOWER_PLATFORM_PILLAR_TEXT"))
shard(1533, 0.2615, 0.2262, 61294, 355588,
    atlas.localizedField("GUIDE_SILVERWIND_STACK_BARRELS"), atlas.localeText("enUS", "GUIDE_SILVERWIND_STACK_BARRELS"),
    atlas.localizedField("GUIDE_SILVERWIND_STACK_BARRELS_TEXT"),
    atlas.localeText("enUS", "GUIDE_SILVERWIND_STACK_BARRELS_TEXT"))
shard(1533, 0.2437, 0.1821, 61295, 355594,
    atlas.localizedField("GUIDE_SILVERWIND_SHELF_BEHIND_KALLIOPE"), atlas.localeText("enUS", "GUIDE_SILVERWIND_SHELF_BEHIND_KALLIOPE"),
    atlas.localizedField("GUIDE_SILVERWIND_SHELF_BEHIND_KALLIOPE_TEXT"),
    atlas.localeText("enUS", "GUIDE_SILVERWIND_SHELF_BEHIND_KALLIOPE_TEXT"))
shard(1666, 0.5250, 0.8860, 61296, 355595,
    atlas.localizedField("GUIDE_SILVERWIND_FALLEN_BELL"), atlas.localeText("enUS", "GUIDE_SILVERWIND_FALLEN_BELL"),
    atlas.localizedField("GUIDE_SILVERWIND_FALLEN_BELL_TEXT"),
    atlas.localeText("enUS", "GUIDE_SILVERWIND_FALLEN_BELL_TEXT"))
shard(1666, 0.3620, 0.2280, 61297, 355596,
    atlas.localizedField("GUIDE_SHARED_BROKEN_PILLAR"), atlas.localeText("enUS", "GUIDE_SHARED_BROKEN_PILLAR"),
    atlas.localizedField("GUIDE_SILVERWIND_BROKEN_PILLAR_TEXT"),
    atlas.localeText("enUS", "GUIDE_SILVERWIND_BROKEN_PILLAR_TEXT"))
shard(1693, 0.4660, 0.5310, 61298, 355597,
    atlas.localizedField("GUIDE_SILVERWIND_BEHIND_LOUNGE_CHAIR_FOUNTAIN"), atlas.localeText("enUS", "GUIDE_SILVERWIND_BEHIND_LOUNGE_CHAIR_FOUNTAIN"),
    atlas.localizedField("GUIDE_SILVERWIND_BEHIND_LOUNGE_CHAIR_FOUNTAIN_TEXT"),
    atlas.localeText("enUS", "GUIDE_SILVERWIND_BEHIND_LOUNGE_CHAIR_FOUNTAIN_TEXT"))
shard(1693, 0.6940, 0.3870, 61299, 355598,
    atlas.localizedField("GUIDE_SILVERWIND_BEHIND_LEFT_BRAZIER"), atlas.localeText("enUS", "GUIDE_SILVERWIND_BEHIND_LEFT_BRAZIER"),
    atlas.localizedField("GUIDE_SILVERWIND_BEHIND_LEFT_BRAZIER_TEXT"),
    atlas.localeText("enUS", "GUIDE_SILVERWIND_BEHIND_LEFT_BRAZIER_TEXT"))
shard(1694, 0.4980, 0.4690, 61300, 355599,
    atlas.localizedField("GUIDE_SILVERWIND_RIM_FONT"), atlas.localeText("enUS", "GUIDE_SILVERWIND_RIM_FONT"),
    atlas.localizedField("GUIDE_SILVERWIND_RIM_FONT_TEXT"),
    atlas.localeText("enUS", "GUIDE_SILVERWIND_RIM_FONT_TEXT"))

local smith = addPoint(1533, .593, .314, npcNames[171732][1], npcNames[171732][2], 171732)
local bell = addPoint(1533, .361, .266, atlas.localizedField("GUIDE_SILVERWIND_VESPER_SILVER_WIND"), atlas.localeText("enUS", "GUIDE_SILVERWIND_VESPER_SILVER_WIND"))
local gift = addPoint(1533, .361, .266, atlas.localizedField("GUIDE_SILVERWIND_GIFT_SILVER_WIND"), atlas.localeText("enUS", "GUIDE_SILVERWIND_GIFT_SILVER_WIND"))

sections[#sections + 1] = {
    key = "mallet", title = atlas.localizedField("GUIDE_TITLE_CLAIM_CRYSTAL_MALLET"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_CLAIM_CRYSTAL_MALLET"),
    text = atlas.localizedField("GUIDE_SILVERWIND_CLAIM_CRYSTAL_MALLET_TEXT"):format(smith),
    englishText = atlas.localeText("enUS", "GUIDE_SILVERWIND_CLAIM_CRYSTAL_MALLET_TEXT"):format(smith),
    completionFlag = { id = 61229 },
}
sections[#sections + 1] = {
    key = "vesper", title = atlas.localizedField("GUIDE_TITLE_RING_VESPER"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_RING_VESPER"),
    text = atlas.localizedField("GUIDE_SILVERWIND_RING_VESPER_TEXT"):format(bell),
    englishText = atlas.localeText("enUS", "GUIDE_SILVERWIND_RING_VESPER_TEXT"):format(bell),
    completionFlag = { id = 61191 },
}
sections[#sections + 1] = {
    key = "gift", title = atlas.localizedField("GUIDE_TITLE_OPEN_LARIONS_GIFT"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_OPEN_LARIONS_GIFT"),
    text = atlas.localizedField("GUIDE_SILVERWIND_OPEN_LARIONS_GIFT_TEXT"):format(gift),
    englishText = atlas.localeText("enUS", "GUIDE_SILVERWIND_OPEN_LARIONS_GIFT_TEXT"):format(gift),
    completionFlag = { id = 61183 },
}

local function approach(index, x, y, name, englishName)
    local marker = addPoint(1533, x, y, name, englishName)
    local section = sections[index]
    section.text = section.text .. (" %s {point:%d}."):format(name, marker)
    section.englishText = section.englishText .. (" %s {point:%d}."):format(englishName, marker)
end

approach(11, .6346, .7240, atlas.localizedField("GUIDE_SILVERWIND_GATEWAY_UPPER_LEVEL"), atlas.localeText("enUS", "GUIDE_SILVERWIND_GATEWAY_UPPER_LEVEL"))
approach(24, .714, .389, atlas.localizedField("GUIDE_SILVERWIND_START_LEDGE"), atlas.localeText("enUS", "GUIDE_SILVERWIND_START_LEDGE"))
approach(26, .5569, .4287, atlas.localizedField("GUIDE_SILVERWIND_HALL_ENTRANCE"), atlas.localeText("enUS", "GUIDE_SILVERWIND_HALL_ENTRANCE"))
approach(33, .5365, .0953, atlas.localizedField("GUIDE_SILVERWIND_WORKSHOP_ENTRANCE"), atlas.localeText("enUS", "GUIDE_SILVERWIND_WORKSHOP_ENTRANCE"))
approach(34, .455, .203, atlas.localizedField("GUIDE_SILVERWIND_PATH_PAST_STATUE"), atlas.localeText("enUS", "GUIDE_SILVERWIND_PATH_PAST_STATUE"))
approach(35, .456, .252, atlas.localizedField("GUIDE_SILVERWIND_APPROACH_FALLS"), atlas.localeText("enUS", "GUIDE_SILVERWIND_APPROACH_FALLS"))
approach(36, .438, .216, atlas.localizedField("GUIDE_SILVERWIND_START_ARCH"), atlas.localeText("enUS", "GUIDE_SILVERWIND_START_ARCH"))
approach(37, .351, .232, atlas.localizedField("GUIDE_SILVERWIND_WESTERN_APPROACH"), atlas.localeText("enUS", "GUIDE_SILVERWIND_WESTERN_APPROACH"))
approach(38, .436, .338, atlas.localizedField("GUIDE_SILVERWIND_START_SHELF"), atlas.localeText("enUS", "GUIDE_SILVERWIND_START_SHELF"))

atlas.mountGuides[1404] = {
    spell = 334433, points = points, sections = sections,
    collection = {
        key = "collection:intro",
        title = atlas.localizedField("GUIDE_TITLE_ANIMA_CRYSTAL_SHARDS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_ANIMA_CRYSTAL_SHARDS"),
        introText = atlas.localizedField("GUIDE_1404_ANIMA_CRYSTAL_SHARDS_TEXT"),
        englishIntroText = atlas.localeText("enUS", "GUIDE_1404_ANIMA_CRYSTAL_SHARDS_TEXT"),
        groups = {
            { key = "collection:bastion", first = 1, last = 45, title = atlas.localizedField("GUIDE_TITLE_BASTION"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_BASTION") },
            { key = "collection:necrotic-wake", first = 46, last = 47, title = atlas.localizedField("GUIDE_TITLE_NECROTIC_WAKE"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_NECROTIC_WAKE") },
            { key = "collection:spires-of-ascension", first = 48, last = 50, title = atlas.localizedField("GUIDE_TITLE_SPIRES_ASCENSION"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_SPIRES_ASCENSION") },
        },
    },
}
