local _, atlas = ...

-- https://www.method.gg/guides/mounts/spirit-of-tokjara-mount-guide
-- https://www.wowhead.com/quest=96267/ancestral-gems
-- https://www.wowhead.com/quest=96276/dark-charms
-- https://www.wowhead.com/quest=96273/a-balance-paid-in-blood
-- https://www.wowhead.com/quest=96275/wading-in
-- https://www.wowhead.com/quest=96271/cursed-existence
-- https://www.wowhead.com/quest=96305/the-innocent-essence
local places = {
    [2512] = atlas.sourceUiMaps[2512],
    [2509] = atlas.sourceUiMaps[2509],
    [2613] = { "Клоака", "The Underbelly" },
    [2636] = { "Хранилище неупокоенных костей", "Vault of Restless Bones" },
    [2638] = { "Оскверненный мавзолей", "Profaned Mausoleum" },
}

local function marker(points, x, y, name, english, npc, map)
    map = map or 2509
    points[#points + 1] = {
        map = map, x = x, y = y, place = places[map][1], englishPlace = places[map][2],
        boss = name, englishBoss = english, npc = npc, npcName = npc and name, englishNpcName = npc and english,
    }
    return ("{%s:%d}"):format(npc and "npc" or "point", #points)
end

do
    local points, sections = {}, {}
    local function route(name, english, locations)
        local tags = {}
        for i, pair in ipairs(locations) do
            tags[i] = marker(points, pair[1], pair[2], name, english)
        end
        return table.concat(tags, "  ")
    end
    -- Only the six story quests count. The repeatable quests with identical titles use other IDs.
    local function day(id, title, englishTitle, text, englishText)
        sections[#sections + 1] = {
            title = title, englishTitle = englishTitle, text = text, englishText = englishText,
            completionFlag = { id = id }, account = false, liveProgress = true,
        }
    end
    local giver = marker(points, .506, .638, "Ду'гал", "Du'gal", 264611)
    local west = marker(points, .397, .4819, "Вход в западное хранилище", "Western vault entrance")
    local east = marker(points, .5483, .4811, "Вход в мавзолей", "Mausoleum entrance")
    day(96267, "День 1. Самоцветы в хранилищах", "Day 1. Gems in the vaults",
        "На 10-м уровне известности с Силами Зул'джарры отправляйся в лагерь амани в хранилищах Атал'Утека. " .. giver .. " выдаёт {quest:96267}. Продолжай одним персонажем. Каждое следующее задание открывается после ежедневного сброса.\nСобери 30 × {item:273303}. Обыщи западное хранилище " .. west .. " и мавзолей " .. east .. ". В ящиках по несколько камней. Если найдёшь {item:274416}, открой запертый сундук в мавзолее.",
        "At Renown 10 with Zul'jarra's Forces, visit the Amani camp in the Vaults of Atal'Utek. " .. giver .. " offers {quest:96267}. Stay on the same character. Each new quest becomes available after the next daily reset.\nCollect 30 × {item:273303}. Search the western vault " .. west .. " and the mausoleum " .. east .. ". Boxes contain several gems each. If you find a {item:274416}, open the locked chest in the mausoleum.")
    local charms = route("Темный оберег", "Dark Charm", {
        { .4441, .4866 }, { .4502, .4658 }, { .4548, .4422 }, { .4439, .4332 }, { .4242, .4601 },
        { .3965, .4899 }, { .3948, .4635 }, { .3944, .4314 }, { .3932, .4167 }, { .4251, .3682 },
        { .4121, .3386 }, { .4388, .3336 }, { .4464, .3556 }, { .454, .3698 }, { .493, .288 },
        { .4955, .3014 }, { .5257, .2834 }, { .5668, .2841 }, { .4983, .1998 }, { .4909, .175 },
    })
    day(96276, "День 2. Тёмные обереги", "Day 2. Finding the charms",
        "Для {quest:96276} сожги 20 оберегов. Ищи шипы, воткнутые в землю или подвешенные на верёвках. Иди от южного края центрального кольца по западной стороне к северу. В одной точке может быть несколько оберегов.\n" .. charms,
        "Burn 20 charms for {quest:96276}. Look for spikes in the ground or hanging from ropes. Follow the west side of the central ring from south to north. Some spots have more than one charm.\n" .. charms)
    day(96273, "День 3. Дети Ула'тек", "Day 3. Children of Ula'tek",
        "Для {quest:96273} присоединись к удару по храму или вторжению у значка змеи. За врагов в хранилищах идёт общий прогресс задания. По наблюдениям игроков, убийства засчитываются и в рейдовой группе.",
        "For {quest:96273}, join a Temple Strike or Incursion at the snake icon. Enemies in the vaults fill the quest bar. Players report getting credit even in a raid group.")
    local pools = route("Место для стража духов", "Spirit Guardian site", {
        { .4224, .5358 }, { .471, .4938 }, { .5228, .5361 }, { .4721, .437 },
        { .4635, .3283 }, { .4214, .2621 }, { .4463, .2443 }, { .5238, .1803 },
    })
    day(96275, "День 4. Восемь стражей", "Day 4. Eight guardians",
        "В задании {quest:96275} ищи жёлтые кружки на миникарте вдоль кромки ядовитых омутов. Нажми на отмеченные места, чтобы расставить восьмерых стражей духов.\n" .. pools,
        "For {quest:96275}, follow the yellow circles on the minimap along the edges of the venom pools. Click the marked spots to place eight Spirit Guardians.\n" .. pools)
    local targets = table.concat({
        marker(points, .582, .461, "Джарза Проклятый", "Jarza the Cursed", 262772),
        marker(points, .544, .176, "Проклятая змеями Вок'тара", "Coil-Cursed Vok'tara", 264377),
        marker(points, .456, .024, "Мин'зу Слуга Клыков", "Min'zu the Fangbound", 264351),
        marker(points, .426, .106, "Теневой клинок Нек'Зали", "Shadowblade of Nek'zali", 264392),
        marker(points, .377, .307, "Ядовитый загробник Зал'кир", "Venom Revenant Zal'kir", 264393),
    }, "\n")
    day(96271, "День 5. Слуги Нек'зали", "Day 5. Servants of Nek'zali",
        "Для {quest:96271} победи пять особых противников. По пути убей ещё 10 пленников ({npcID:263748}). Начни на востоке и обойди храм через северный вход в Клоаку.\n" .. targets,
        "For {quest:96271}, defeat five named enemies and 10 × {npcID:263748}. Start in the east and circle the temple via the northern entrance to the Underbelly.\n" .. targets)
    day(96305, "День 6. Ядовитый гейзер", "Day 6. The venom geyser",
        "Возьми {quest:96305}. У северного аванпоста амани войди в гейзер, который поднимает тебя в зелёном пузыре. В воздухе лови белые сферы. Собрав 15 сущностей, сдай задание в лагере. Награду {item:273838} выдаёт " .. giver .. ".",
        "Pick up {quest:96305}. Near the northern Amani outpost, step into the geyser that lifts you in a green bubble. Steer into the white orbs in the air. After recovering 15 essences, return to " .. giver .. " for {item:273838}.")
    atlas.mountGuides[2980] = { spell = 1292668, points = points, sections = sections }
end

-- https://www.method.gg/guides/mounts/assault-the-vault-meta-achievement-venomous-coiler-mount-guide
-- https://www.method.gg/guides/the-honored-dead-wow-midnight-achievement-guide
-- https://www.wowhead.com/achievement=62600/ritual-behavior
-- https://www.wowhead.com/achievement=62601/soft-underbelly
-- https://www.wowhead.com/news/find-treasures-to-unlock-new-powers-in-the-altar-of-corrosion-382447
-- https://www.wowhead.com/item=280005/dispelling-charm
-- https://www.method.gg/guides/where-to-find-all-of-the-discoveries-for-the-altar-of-corrosion-in-wow-midnight
do
    local points, sections = {}, {}
    local function spot(x, y, name, english, map)
        return marker(points, x, y, name, english, nil, map)
    end
    local function goal(id, title, englishTitle, text, englishText)
        sections[#sections + 1] = {
            title = title, englishTitle = englishTitle, completionAchievement = id,
            text = ("{achievement:%d}\n%s"):format(id, text),
            englishText = ("{achievement:%d}\n%s"):format(id, englishText),
        }
    end
    local entry = spot(.454, .649, "Вход в хранилища Атал'Утека", "Vaults of Atal'Utek entrance", 2512)
    goal(63598, "Пройди 12 патрулей", "Complete 12 patrols",
        "За {achievement:63630} дают {item:276801}. Спустись в хранилища Атал'Утека на юго-западе Спирального острова " .. entry .. ".\nИщи звезду в круге и поговори с патрульным, чтобы начать дополнительную задачу. Для зачёта нужны 12 разных дозоров. Они сменяются каждые 10 минут.",
        "Earn {item:276801} from {achievement:63630}. Enter the Vaults of Atal'Utek in the southwest of the Coiled Isle " .. entry .. ".\nLook for a star in a circle and talk to the patrol NPC to start a bonus objective. You need 12 distinct patrols. They rotate every 10 minutes.")
    goal(63600, "Шесть ударов по храму", "Six Temple Strikes",
        "Значок головы змеи отмечает активный удар по храму. Следующий начнётся только после завершения текущего. Всего нужно пройти шесть разных ударов. Во время «Очищения земли и неба» ищи большую сферу, а в Клоаке сразу займись тремя целями события.",
        "The snake head marks the active Temple Strike. Finish it to move on to the next one. Complete all six different Strikes. Look for a large orb during Purifying Earth and Sky and prioritize the three event enemies during The Underbelly.")
    goal(62649, "Найди большую синюю сферу", "Find the large blue orb",
        "Во время «Очищения земли и неба» используй святилище неба, чтобы принять облик духа птицы. Среди мелких сфер найди большую синюю сферу души, которая движется сама. Пролети сквозь неё.",
        "During Purifying Earth and Sky, use the Shrine of Sky to become a Spiritwing. Look among the smaller orbs for a large blue Wandering Soul Globe moving on its own. Fly through it.")
    local tunnel = spot(.4723, .0813, "Спуск в Клоаку", "Underbelly entrance")
    local enemies = {
        marker(points, .429, .713, "Взерикс Скрытный", "Vserix the Sneaky", 263851, 2613),
        marker(points, .39, .291, "Сзарит Клыкастый", "Szarith the Fanged", 263456, 2613),
        marker(points, .491, .413, "Чешуйчатый защитник", "Champion of the Scale", 263322, 2613),
        marker(points, .504, .222, "Жрица первого рокота", "Priest of the First Rattle", 263371, 2613),
        marker(points, .628, .383, "Хранитель жертвоприношения", "Guardian of the Sacrifice", 263335, 2613),
    }
    goal(62601, "Пять целей в Клоаке", "Five Underbelly targets",
        "Спустись в Клоаку " .. tunnel .. ". Двух противников можно найти до события.\n" .. table.concat(enemies, "\n", 1, 2) ..
        "\nОстальных лучше победить за один удар «Клоака». Хранителя оставь напоследок.\n" .. table.concat(enemies, "\n", 3),
        "Enter the Underbelly " .. tunnel .. ". Two enemies can appear outside the event.\n" .. table.concat(enemies, "\n", 1, 2) ..
        "\nDefeat the other three in a single Underbelly Strike if possible. Save the Guardian for last.\n" .. table.concat(enemies, "\n", 3))
    goal(63599, "Как начать вторжение", "Starting an Incursion",
        "Когда появится сообщение о готовящемся вторжении, заверши текущий удар. На месте значка змеи начнётся событие на 10 минут. Нужны все три варианта — «Тайник трех», «Ритуал призыва» и «Припасы должны поступать».",
        "When an Incursion is announced, finish the active Strike to start a 10-minute event at the snake icon. Complete all three variants — Cache of the Three, Summoning Ritual and Supplies Must Flow.")
    goal(62604, "Станцуй у трёх камней", "Dance at three shrines",
        "Во время «Тайника трех» войди в круг у защищаемого камня и введи /dance. Стой на месте до появления конфетти. Если танец прервали, повтори команду. Так нужно станцевать у Многоликого камня, Ядовитого камня и Камня оков.",
        "During Cache of the Three, stand inside the circle around the stone being defended and type /dance. Stay still until confetti appears. Repeat if interrupted. Do this at all three shrines — Serpents, Venom and Shackles.")
    local altar = spot(.4722, .5442, "Ритуальный алтарь", "Ritual Altar")
    local egg = spot(.394, .482, "Окаменевшее яйцо", "Petrified Egg")
    local ooze = spot(.462, .479, "Ядовитая жижа", "Venomous Ooze")
    local urn = spot(.503, .559, "Урна душ", "Spirit Urn")
    goal(62600, "Три подношения для ритуала", "Three ritual offerings",
        "Во время «Ритуала призыва» принеси на алтарь " .. altar .. " по одному подношению каждого вида. Бери их по очереди.\nНа западе — {object:633913} " .. egg .. ".\nВ центре — {object:633871} " .. ooze .. ". Подбери её после гибели великана ({npcID:262909}).\nНа востоке — {object:633908} " .. urn .. ".",
        "During Summoning Ritual, bring one of each offering to the altar " .. altar .. " in separate trips.\nWest — {object:633913} " .. egg .. ".\nCenter — {object:633871} " .. ooze .. ". Kill a {npcID:262909} and pick up the ooze.\nEast — {object:633908} " .. urn .. ".")
    goal(63601, "Когда появляются древние враги", "When Ancient Foes appear",
        "После успешного вторжения оставайся у места события. Появится один древний враг. Победи его до ухода группы. Если цель уже зачтена, проверь следующее вторжение.",
        "Stay at the event site after a successful Incursion. One Ancient Foe appears. Defeat it before the group disperses. If you already have credit for that foe, check the next Incursion.")
    local mausoleum = spot(.5483, .4811, "Вход в мавзолей", "Mausoleum entrance")
    local west = spot(.397, .4819, "Вход в западное хранилище", "Western vault entrance")
    local ru, en = {}, {}
    local function inscription(name, english, x, y, map, door)
        local link = (door and door .. " / " or "") .. spot(x, y, name, english, map)
        ru[#ru + 1] = name .. " " .. link
        en[#en + 1] = english .. " " .. link
    end
    inscription("Позору", "To failure", .4584, .6186)
    inscription("Дочери", "To a daughter", .4946, .5665)
    inscription("Родителям", "To parents", .1455, .6393, 2638, mausoleum)
    inscription("Любви", "To a lover", .5216, .453)
    inscription("Мечте", "To a dream", .5563, .4047)
    inscription("Капитану", "To a captain", .5293, .3392)
    inscription("Щитоносцу", "To a shield-bearer", .5644, .2302)
    inscription("Сестре", "To a sister", .4678, .0774)
    inscription("Отцу", "To a father", .4724, .2892)
    inscription("Незнакомцу", "To a stranger", .4265, .3292)
    inscription("Сыновьям", "To sons", .4283, .3993)
    inscription("Товарищам", "To comrades", .7701, .3687, 2636, west)
    goal(63610, "Маршрут по 12 надписям", "Route for all 12 inscriptions",
        "Прочти 12 надписей. Для двух подземных залов сначала отмечен вход, затем плита внутри справа. Надписи «Отцу» и «Незнакомцу» находятся под мостами.\n" .. table.concat(ru, "\n"),
        "Read 12 inscriptions. For the two side vaults, the first pin marks the entrance and the second marks the tablet inside on the right. Look under the bridges for To a father and To a stranger.\n" .. table.concat(en, "\n"))
    local keeper = marker(points, .51, .626, "Эр'инье", "Er'inye", 262880)
    local gem = spot(.48, .519, "Тускло блестящий самоцвет", "Faintly Glowing Gem")
    local spirit = marker(points, .4808, .7269, "Дух Джин'тала", "Spirit of Jin'tal", 263253, 2636)
    local shelf = spot(.3673, .2473, "Реликварий Джин'тала", "Jin'tal's Reliquary", 2638)
    local feather = spot(.4846, .258, "Перо Ток'джары", "Feather of Tok'jara")
    local eye = spot(.6852, .1586, "Око Сзарита", "Eye of Szarith", 2613)
    local chests = table.concat({
        spot(.5251, .5385, "Изъеденный ядом ларец", "Venom-Worn Coffer"),
        spot(.4196, .5358, "Изъеденный ядом ларец", "Venom-Worn Coffer"),
        spot(.4748, .3759, "Изъеденный ядом ларец", "Venom-Worn Coffer"),
        spot(.5369, .1818, "Изъеденный ядом ларец", "Venom-Worn Coffer"),
        spot(.4251, .1201, "Изъеденный ядом ларец", "Venom-Worn Coffer"),
    }, "  ")
    goal(63636, "Четыре реликвии для алтаря", "Four altar relics",
        "У алтаря в лагере амани тебя ждёт " .. keeper .. ". Потрать {currency:3448} на улучшения и подними известность с Силами Зул'джарры до 8-го и 14-го уровней. Чтобы открыть четыре развилки, сдай здесь задания от реликвий.\n" ..
        "1. Подбери {object:641565} " .. gem .. ". Иди по цепочке в западное хранилище " .. west .. ". Там тебя ждёт " .. spirit .. ". Забери {item:280005}. В мавзолее " .. mausoleum .. " поверни налево и найди на книжной полке {object:671508} " .. shelf .. ". Задание — {quest:97661}.\n" ..
        "2. За удары по храму можно получить {item:280004}. У ядовитых водопадов ищи {object:671498} для {quest:97669}.\n" .. chests .. "\n" ..
        "3. За завершение вторжения получи {item:280003}. Спустись в Клоаку " .. tunnel .. " и найди {object:649651} в дальнем ядовитом омуте " .. eye .. ". Задание — {quest:97668}.\n" ..
        "4. С древнего врага добудь {item:280006}. Под восточной жаровней у лестницы к рейду лежит {item:278523} " .. feather .. " для {quest:97662}.",
        "Find " .. keeper .. " at the altar in the Amani camp. Spend {currency:3448} on upgrades and reach Renown 8 and 14 with Zul'jarra's Forces. Turn in the four discovery quests here to unlock the choice nodes.\n" ..
        "1. Pick up the {object:641565} " .. gem .. ". Follow the questline into the western vault " .. west .. " and defeat " .. spirit .. ". Bring the {item:280005} to the mausoleum " .. mausoleum .. ". Turn left and look on a bookshelf for {object:671508} " .. shelf .. " to start {quest:97661}.\n" ..
        "2. Obtain a {item:280004} from Temple Strikes. Check the venom falls for a {object:671498} to start {quest:97669}.\n" .. chests .. "\n" ..
        "3. Finish an Incursion for the {item:280003}. Enter the Underbelly " .. tunnel .. " and find the {object:649651} in the venom pool in the back room " .. eye .. " for {quest:97668}.\n" ..
        "4. Loot a {item:280006} from an Ancient Foe. Find the {item:278523} " .. feather .. " below the eastern brazier by the raid entrance stairs for {quest:97662}.")
    atlas.mountGuides[3062] = { spell = 1300777, points = points, sections = sections }
end
