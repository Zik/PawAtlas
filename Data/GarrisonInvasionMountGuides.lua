local _, atlas = ...

-- https://www.wowhead.com/guide/garrisons/garrison-invasions
-- https://warcraft.wiki.gg/wiki/Scouting_Missive:_The_Pit
-- https://www.wowhead.com/guide/garrisons/invasion-bosses
-- https://www.wowhead.com/npc=90943/gaur and https://www.wowhead.com/npc=90841/commander-drogan
local points = {
    { map = 582, x = .385, y = .314, faction = "Alliance", npc = 88223 },
    { map = 590, x = .438, y = .474, faction = "Horde", npc = 88228 },
    { map = 543, x = .475, y = .301, boss = atlas.localizedField("GUIDE_SHARED_PIT"), englishBoss = atlas.localeText("enUS", "GUIDE_SHARED_PIT") },
}

local sergeants = "{side:Alliance} {npc:1} {point:1}\n{side:Horde} {npc:2} {point:2}"
local trigger = {
    key = "Trigger an invasion", title = atlas.localizedField("GUIDE_TITLE_TRIGGER_INVASION"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_TRIGGER_INVASION"),
    text = atlas.localizedField("GUIDE_GARRISON_INVASION_TRIGGER_INVASION_TEXT"),
    englishText = atlas.localeText("enUS", "GUIDE_GARRISON_INVASION_TRIGGER_INVASION_TEXT"),
}
local defense = {
    key = "Defend the garrison", title = atlas.localizedField("GUIDE_TITLE_DEFEND_GARRISON"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_DEFEND_GARRISON"), completionAchievement = 9152,
    text = atlas.localizedField("GUIDE_GARRISON_INVASION_DEFEND_GARRISON_TEXT"):format(sergeants),
    englishText = atlas.localeText("enUS", "GUIDE_GARRISON_INVASION_DEFEND_GARRISON_TEXT"):format(sergeants),
}
local boss = {
    key = "An extra chance from a summoned boss", title = atlas.localizedField("GUIDE_TITLE_EXTRA_CHANCE_SUMMONED_BOSS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_EXTRA_CHANCE_SUMMONED_BOSS"),
    text = atlas.localizedField("GUIDE_GARRISON_INVASION_EXTRA_CHANCE_SUMMONED_BOSS_TEXT"),
    englishText = atlas.localeText("enUS", "GUIDE_GARRISON_INVASION_EXTRA_CHANCE_SUMMONED_BOSS_TEXT"),
}

for _, mountID in ipairs({ 616, 626, 642, 649 }) do
    local detail = atlas.journalSourceDetails[mountID]
    local reward = atlas.mountRewardItems[mountID][1]
    local link = ("{item:%d}"):format(reward.item)
    local englishLink = ("{item:%d}"):format(reward.item)
    local weekly = {
        key = "Open the weekly rewards", title = atlas.localizedField("GUIDE_TITLE_OPEN_WEEKLY_REWARDS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_OPEN_WEEKLY_REWARDS"),
        text = atlas.localizedField("GUIDE_GARRISON_INVASION_OPEN_WEEKLY_REWARDS_TEXT"):format(link),
        englishText = atlas.localeText("enUS", "GUIDE_GARRISON_INVASION_OPEN_WEEKLY_REWARDS_TEXT"):format(englishLink),
    }
    atlas.mountGuides[mountID] = { spell = detail.spell, points = points, sections = { trigger, defense, weekly, boss } }
end
