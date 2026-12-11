local _, atlas = ...

local places = {
    [1565] = { "Арденвельд", "Ardenweald" },
    [1525] = { "Ревендрет", "Revendreth" },
}

local function point(map, x, y, name, englishName, npc)
    return {
        map = map, x = x, y = y, place = places[map][1], englishPlace = places[map][2],
        boss = name, englishBoss = englishName, npc = npc,
        npcName = npc and name, englishNpcName = npc and englishName,
    }
end

local function step(title, englishTitle, text, englishText, flag)
    return { title = title, englishTitle = englishTitle, text = text, englishText = englishText,
        completionFlag = flag and { id = flag } }
end

-- https://www.warcraftmounts.com/mounts/swiftgloomhoof.php
-- https://www.wowhead.com/npc=168135/night-mare
-- Ardenweald treasure flags and Night Mare criterion: HandyNotes Shadowlands, zones/ardenweald.lua.
atlas.mountGuides[1306] = {
    spell = 312767,
    points = {
        point(1565, .1967, .6347, "Порванная сеть душ", "Cracked Soulweb"),
        point(1565, .1805, .6207, "Уступ над корнями", "Ledge above the roots"),
        point(1565, .5044, .3306, "Старейшина Гвенна", "Elder Gwenna", 165704),
        point(1565, .511, .338, "Владычица Водопадов", "Lady of the Falls", 158345),
        point(1565, .477, .537, "Элитный королевский страж", "Elite Queensguard", 165997),
        point(1565, .5787, .4983, "Ночная кобыла", "Night Mare", 168135),
        point(1565, .6244, .5355, "Восточный конец маршрута", "Eastern end of patrol"),
    },
    sections = {
        step("Найди сеть у разбитой повозки", "Find the soulweb by the broken cart",
            "К западу от Тирна Скитт приземлись на площадке с разбитой повозкой {point:1}. Без полёта спрыгни с уступа {point:2} на узкий корень с помощью {item:109076:Набор для сборки гоблинского планера}. Перепрыгни на широкий корень и поднимись к повозке. {object:355800:Порванная сеть душ} похожа на палку на земле перед повозкой. Подбери её, чтобы получить {item:181243:Сломанная сеть душ}.",
            "West of Tirna Scithe, land on the platform with the broken cart {point:1}. Without flying, use a {item:109076:Goblin Glider Kit} from the ledge {point:2} to reach the narrow root. Jump to the wider root and follow it up to the cart. The {object:355800:Cracked Soulweb} looks like a stick on the ground in front of the cart. Pick it up for the {item:181243:Broken Soulweb}."),
        step("Почини сеть", "Repair the soulweb",
            "Для ремонта нужны {item:181243:Сломанная сеть душ} и 10 × {item:173204:Сумрачный шелк}. В Низине Мерцающих Каскадов спешься и поговори с {npc:3}, чтобы получить {item:181242:Отремонтированная сеть душ}. Если старейшины нет, возьми {quest:57651:Проблемы на берегу} у {npc:4}. Пройди цепочки про загон гормлингов и спригганов до {quest:57871:Заслуженная победа}.",
            "Carry the {item:181243:Broken Soulweb} and 10 × {item:173204:Lightless Silk} to Glitterfall Basin. Dismount and speak to {npc:3} for the {item:181242:Repaired Soulweb}. If the elder is missing, pick up {quest:57651:Trouble in the Banks} from the {npc:4}. Finish the Gormling Corral and Tricky Spriggans storylines through {quest:57871:Outplayed}."),
        step("Попроси Изеру зачаровать сеть", "Have Ysera enchant the soulweb",
            "Если состоишь в ковенанте ночного народца, войди в Сердце леса и найди {npcID:160262:Изера}. Из других ковенантов обратись к страже у входа {npc:5} и попроси аудиенцию. Изера выйдет к тебе. Для зачарования нужна {item:181242:Отремонтированная сеть душ}. Спешься и попроси Изеру наложить чары, чтобы получить {item:178675:Ловушка снов}.",
            "Members of the Night Fae can speak directly to {npcID:160262:Ysera} inside the Heart of the Forest. Members of other covenants can ask the {npc:5} at the ramp for an audience and Ysera will come outside. Dismount and ask her to enchant the {item:181242:Repaired Soulweb} for the {item:178675:Dream Catcher}."),
        { title = "Выследи Ночную кобылу", englishTitle = "Track down Night Mare",
            completionCriterion = { achievement = 14309, id = 48793 },
            text = "Выйди из Спящей лощины на север, к Прудам Святилища Снов, и примени {item:178675:Ловушка снов}. Под эффектом {spell:327083:Сон Тьмы} тебе видна {npc:6}. Она обходит поселение и доходит до {point:7}. Если пять минут истекли, примени ловушку снова. Победи кобылу и забери {item:180728:Быстрая чернокопытная лошадь}.",
            englishText = "Leave Hibernal Hollow by its northern exit and use the {item:178675:Dream Catcher} in Dreamshrine Basin. The {spell:327083:The Shadow's Dream} effect reveals {npc:6} patrolling around the settlement as far as {point:7}. Use the catcher again if the five minutes expire. Defeat the mare and loot the {item:180728:Swift Gloomhoof}." },
    },
}

-- https://www.method.gg/guides/mounts/shimmermist-runner-mount-guide
-- https://www.wowhead.com/item=180727/shimmermist-runner
atlas.mountGuides[1360] = {
    spell = 332252,
    points = {
        point(1565, .3104, .5449, "Вход в лабиринт", "Maze entrance"),
        point(1565, .2960, .5576, "Первая развилка", "First fork"),
        point(1565, .3002, .5749, "Вторая развилка", "Second fork"),
        point(1565, .2956, .5791, "Третья развилка", "Third fork"),
        point(1565, .2931, .5910, "Четвёртая развилка", "Fourth fork"),
        point(1565, .2859, .5853, "Пятая развилка", "Fifth fork"),
        point(1565, .2756, .5785, "Шестая развилка", "Sixth fork"),
        point(1565, .2635, .5900, "Шизгер", "Shizgher", 171767),
        point(1565, .263, .5897, "Мерцающий туманный бегун", "Shimmermist Runner", 171699),
    },
    sections = {
        step("Пройди шесть развилок", "Follow the six forks",
            "Войди в лабиринт Тирна Скитт по тропе {point:1}. Развилки указаны по ходу движения. Проходи арки по земле, ориентируясь на синие фонари.\n\n1. Налево {point:2}.\n2. Направо {point:3}.\n3. Налево {point:4}.\n4. Направо {point:5}.\n5. Прямо, чуть правее {point:6}.\n6. Налево {point:7}.",
            "Enter the Tirna Scithe maze on the path at {point:1}. Each direction is relative to the way you are facing. Follow the blue lanterns and pass through the arches on the ground.\n\n1. Left {point:2}.\n2. Right {point:3}.\n3. Left {point:4}.\n4. Right {point:5}.\n5. Straight, bearing slightly right {point:6}.\n6. Left {point:7}.", 61198),
        step("Освободи скакуна", "Free the runner",
            "На поляне тебя ждёт {npc:8}. Если спригган исчез или его нельзя атаковать, вернись ко входу и снова пройди арки по порядку. Победи его и нажми на освобождённого скакуна {npc:9}, чтобы забрать {item:180727:Мерцающий туманный бегун}.",
            "Find {npc:8} in the clearing. If the spriggan disappears or you cannot attack him, return to the entrance and follow the arches in order. Defeat him and interact with the freed {npc:9} to receive the {item:180727:Shimmermist Runner}.", 61192),
    },
}

-- https://www.wowhead.com/object=355041/cache-of-the-moon
-- https://www.warcraftmounts.com/mounts/wildseedcradle.php
atlas.mountGuides[1397] = {
    spell = 334352,
    points = {
        point(1565, .4030, .5265, "Корзина у воды", "Basket by the pool"),
        point(1565, .3976, .5446, "Молоток в повозке", "Hammer in the cart"),
        point(1565, .4011, .5370, "Подъём на дерево", "Path up the tree"),
        point(1565, .3899, .5699, "Дневник на верхней площадке", "Diary on the upper platform"),
        point(1565, .3849, .5807, "Флейта на земле", "Flute on the ground"),
        point(1565, .3886, .6005, "Жезл под повозкой", "Wand under the cart"),
        point(1565, .6390, .3753, "Мерцающая Звездочка", "Twinklestar", 171360),
        point(1565, .6389, .3778, "Тайник луны", "Cache of the Moon"),
    },
    sections = {
        step("Начни с корзины и молотка", "Pick up the basket and hammer",
            "В Саду Ночи поищи {item:180758:Корзина садовницы} между двумя камнями у кромки воды {point:1}. Оттуда иди на юг. {item:180754:Молоток садовницы} лежит в разбитой повозке под мостом {point:2}.",
            "In the Garden of Night, look between two rocks at the edge of the pool {point:1} for the {item:180758:Gardener's Basket}. Head south to the broken cart beneath the bridge {point:2} for the {item:180754:Gardener's Hammer}."),
        step("Поднимись за дневником", "Climb up for the diary",
            "Поднимись по тропе вокруг дерева {point:3}, затем перейди по мосткам к следующему дереву. На верхней площадке {point:4} осмотри стол. На нём лежит {item:180759:Дневник ночи}.",
            "Follow the path up the tree {point:3}, then take the bridges to the next tree. On the upper platform {point:4}, pick up the {item:180759:Diary of the Night} from the table."),
        step("Забери флейту и жезл", "Collect the flute and wand",
            "Спустись на землю. {item:180756:Флейта садовницы} лежит между семенными коробочками {point:5}, а {item:180757:Жезл садовницы} — под повозкой между колёсами {point:6}. Собрав все пять предметов, нажми на любой из них, чтобы получить {item:180753:Садовые инструменты Мерцающей Звездочки}.",
            "Return to ground level. The {item:180756:Gardener's Flute} lies between the seed pods {point:5}. The {item:180757:Gardener's Wand} is under a cart between its wheels {point:6}. With all five pieces in your bags, use any one to assemble {item:180753:Twinklestar's Gardening Toolkit}."),
        step("Открой тайник за садовницей", "Open the cache behind the gardener",
            "В Тирна Ваал поговори с {npc:7} и верни ей инструменты. Ты получишь {spell:334353:Лунное зрение} и увидишь за её спиной {object:355041:Тайник луны} {point:8}. Открой тайник и забери {item:180731:Колыбель дикого семени}.",
            "Speak to {npc:7} in Tirna Vaal and return her tools. {spell:334353:Moonsight} reveals the {object:355041:Cache of the Moon} behind her {point:8}. Open it to claim the {item:180731:Wildseed Cradle}.", 61074),
    },
}

-- https://www.wowhead.com/news/how-to-get-the-loyal-gorger-mount-in-revendreth-319597
-- https://www.wowhead.com/quest=61839/nipping-at-the-undergrowth
-- https://warcraft.wiki.gg/wiki/Impressionable_Gorger_Spawn
-- https://www.wowhead.com/quest=62046/a-new-pack
atlas.mountGuides[1391] = {
    spell = 333027,
    points = {
        point(1525, .386, .722, "Поглотитель с Края Мира", "Worldedge Gorger", 160821),
        point(1525, .600, .570, "Порождение впечатлительного проглота", "Impressionable Gorger Spawn", 174475),
        point(1525, .4735, .6576, "Охотничьи угодья проглотов", "Gorger hunting ground"),
        point(1525, .6511, .6352, "Тессл Ябеда", "Tessle the Snitch", 168618),
    },
    sections = {
        step("Добудь детёныша", "Find the spawn",
            "Убивай пожирателей у разломов в Ревендрете, пока не выпадет {item:173939:Соблазнительная анима}. У двух жаровен на юго-западе примени аниму, чтобы появился {npc:1}. Можно присоединиться к чужому призыву. В добыче ищи {item:180583:Порождение впечатлительного проглота}. Если детёныш не выпал, повтори после ежедневного сброса. Когда подберёшь его, он сразу убежит в Гиблотопь.",
            "Kill devourers at the rifts in Revendreth for {item:173939:Enticing Anima}. Use it by the two braziers in the southwest to summon {npc:1}, or join another player's summon. Look for the {item:180583:Impressionable Gorger Spawn} in the loot. If it does not drop, try again after the daily reset. When looted, the spawn immediately runs off to the Endmire.", 61188),
        -- Optional tip from player reports, separate from the seven daily quests.
        -- https://us.forums.blizzard.com/en/wow/t/impressionable-gorger-spawn-drop-prerequisite-found/1040653
        step("Если детёныш не выпадает", "If the spawn is not dropping",
            "Под высоким мостом у Темного Приюта тебя ждёт {npc:4}. Если детёныш не выпадает, игроки советуют выполнить {quest:60480:Гиблотопь}. Подбери поблизости 5 × {item:175751:Насыщенный рубин} и вернись к Тесслу.",
            "Find {npc:4} under the tall bridge leading into Darkhaven. If the spawn is not dropping, players recommend completing {quest:60480:The Endmire}. Pick up 5 × {item:175751:Infused Ruby} nearby and return to Tessle.", 60480),
        { title = "Дни 1 и 2. Змеекорни", englishTitle = "Days 1 and 2. Vineroots", completionAll = { 61839, 61840 },
            text = "Иди в Гиблотопь к северу от Темного Приюта. В этой части болота к тебе подбежит {npc:2}. Каждый день возвращайся к нему за следующим заданием. Для {quest:61839:Подножный корм} собери с земли 18 × {item:182314:Змеекорень Гиблотопи}. Для {quest:61840:В меню корни} понадобится ещё 35.",
            englishText = "Enter the Endmire north of Darkhaven. The {npc:2} runs up to you in this part of the mire. Return for the next quest each day. Pick 18 × {item:182314:Endmire Vineroot} from the ground for {quest:61839:Nipping at the Undergrowth}, then 35 more for {quest:61840:Vineroot on the Menu}." },
        { title = "Дни 3 и 4. Фрукты", englishTitle = "Days 3 and 4. Fruit", completionAll = { 61842, 61844 },
            text = "Добудь у клещей-пожирателей в Гиблотопи 10 × {item:182315:Насыщенный фрукт Гиблотопи} для {quest:61842:Змеекорни не подходят}. Для {quest:61844:Голодный-голодный пожиратель} принеси ещё 16. Подойдут и клещи в районе жаровен {point:1}.",
            englishText = "Kill devourer mites in the Endmire for 10 × {item:182315:Infused Endmire Fruit} for {quest:61842:Vineroot Will Not Do}. Bring 16 more for {quest:61844:Hungry Hungry Gorger}. The mites near the braziers {point:1} also drop the fruit." },
        { title = "Дни 5 и 6. Охота", englishTitle = "Days 5 and 6. The hunt", completionAll = { 62044, 62045 },
            text = "Возьми {quest:62044:Лицом к лицу} и убей с детёнышем трёх проглотов в Гиблотопи. В следующий раз возьми {quest:62045:Можно продолжать} и убей ещё семерых. Проглоты водятся и к юго-западу от Темного Приюта {point:3}.",
            englishText = "Pick up {quest:62044:Standing Toe To Toe} and kill three gorgers with the spawn in the Endmire. Return for {quest:62045:Ready for More} and kill seven more. You can also find gorgers southwest of Darkhaven {point:3}." },
        step("День 7. Новая стая", "Day 7. A new pack",
            "Возьми {quest:62046:Новая стая}. В Гиблотопи найди патрульного противника {npcID:157698:Непрошеный пожиратель миров} и победи его. Сдай задание своему подросшему проглоту, чтобы получить {item:182589:Верный пожиратель}.",
            "Accept {quest:62046:A New Pack} and defeat a patrolling {npcID:157698:Unbidden Worldeater} in the Endmire. Turn the quest in to your grown gorger for the {item:182589:Loyal Gorger}.", 62046),
    },
}
