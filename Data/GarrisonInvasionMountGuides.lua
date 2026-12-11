local _, atlas = ...

-- https://www.wowhead.com/guide/garrisons/garrison-invasions
-- https://warcraft.wiki.gg/wiki/Scouting_Missive:_The_Pit
-- https://www.wowhead.com/guide/garrisons/invasion-bosses
-- https://www.wowhead.com/npc=90943/gaur and https://www.wowhead.com/npc=90841/commander-drogan
local points = {
    { map = 582, x = .385, y = .314, faction = "Alliance", npc = 88223,
        npcName = "Сержант Краулер", englishNpcName = "Sergeant Crowler",
        place = "Зашедшая Луна", englishPlace = "Lunarfall" },
    { map = 590, x = .438, y = .474, faction = "Horde", npc = 88228,
        npcName = "Сержант Зловещая Утроба", englishNpcName = "Sergeant Grimjaw",
        place = "Ледяные скалы", englishPlace = "Frostwall" },
    { map = 543, x = .475, y = .301, boss = "Яма", englishBoss = "The Pit",
        place = "Горгронд", englishPlace = "Gorgrond" },
}

local sergeants = "{side:Alliance} {npc:1} {point:1}\n{side:Horde} {npc:2} {point:2}"
local trigger = {
    title = "Вызови вторжение", englishTitle = "Trigger an invasion",
    text = "С 40-го уровня поговори с сержантом у ратуши гарнизона Дренора. Если у него уже есть задание на вторжение, бери его. Чтобы спровоцировать Железную Орду, купи донесения за 200 × {currency:824:Ресурсы гарнизона}.\n"
        .. "{side:Alliance} {npc:1} {point:1} — {item:133878:Донесения разведки: Яма}\n{side:Horde} {npc:2} {point:2} — {item:133876:Донесения разведки: Яма}\n\n"
        .. "Используй донесения и отправляйся в Яму на севере {zone:543:Горгронда} {point:3}. Выполни задание и убивай орков Черной горы в Яме, пока в гарнизоне не появится задание на вторжение. Можно также присоединиться к вторжению в гарнизон другого игрока.",
    englishText = "From level 40, speak to the sergeant outside your Draenor garrison's Town Hall. If the sergeant already offers an invasion, take it. To provoke the Iron Horde, buy a missive for 200 × {currency:824:Garrison Resources}.\n"
        .. "{side:Alliance} {npc:1} {point:1} — {item:133878:Scouting Missive: The Pit}\n{side:Horde} {npc:2} {point:2} — {item:133876:Scouting Missive: The Pit}\n\n"
        .. "Use the missive and head to the Pit in northern {zone:543} {point:3}. Complete the assault and kill Blackrock orcs in the Pit until your garrison offers an invasion quest. You can also join another player's garrison invasion.",
}
local defense = {
    title = "Защити гарнизон", englishTitle = "Defend the garrison", completionAchievement = 9152,
    text = "Вернись к сержанту, начни оборону через диалог и следуй за ним. Убивай нападающих, перехватывай диверсантов, защищай здания и отводи перепуганных жителей к ратуше. После волн вернись к центру и победи командира последней волны. Эти действия приносят очки для наград.\n" .. sergeants,
    englishText = "Return to the sergeant, start the defense through the dialogue, and follow them. Kill attackers, intercept saboteurs, protect buildings, and escort terrified residents to the Town Hall. Return to the center after the waves and defeat the final commander. These objectives count toward your reward score.\n" .. sergeants,
}
local boss = {
    title = "Дополнительная попытка с босса", englishTitle = "An extra chance from a summoned boss",
    text = "После успешного вторжения может выпасть предмет призыва. Например, после нападения Железной Орды используй {item:122472:Окровавленное знамя Железной Орды} в гарнизоне 3-го уровня, затем победи {npcID:90841:Командир Дро'ган}. Можно прийти на чужой призыв. У шести призывных боссов одна общая недельная попытка добычи на персонажа.",
    englishText = "A successful defense can award a summoning item. For example, after an Iron Horde invasion, use the {item:122472:Bloodied Iron Horde Banner} in a level 3 garrison and defeat {npcID:90841:Commander Dro'gan}. You can join someone else's summon. All six summonable bosses share one weekly loot chance per character.",
}

for _, mountID in ipairs({ 616, 626, 642, 649 }) do
    local detail = atlas.journalSourceDetails[mountID]
    local reward = atlas.mountRewardItems[mountID][1]
    local link = ("{item:%d:%s}"):format(reward.item, reward.name)
    local englishLink = ("{item:%d:%s}"):format(reward.item, reward.englishName)
    local weekly = {
        title = "Открой недельные награды", englishTitle = "Open the weekly rewards",
        text = "За 1 000 очков открой {item:116980:Забытые припасы налетчика}, за 1 300 — ещё и {item:122163:Сундук трофеев поверженного завоевателя}. "
            .. "В каждой награде могут оказаться " .. link .. ". Каждую выдают один раз в неделю на персонажа. Если уже получил золото, в следующем вторжении до сброса можно добрать платину.",
        englishText = "At 1,000 points open the {item:116980:Invader's Forgotten Treasure}. At 1,300 you also get the {item:122163:Routed Invader's Crate of Spoils}. "
            .. "Either container can drop " .. englishLink .. ". Each is awarded once per character per week. If you have already earned gold, you can still earn platinum in another invasion before the reset.",
    }
    atlas.mountGuides[mountID] = { spell = detail.spell, points = points, sections = { trigger, defense, weekly, boss } }
end
