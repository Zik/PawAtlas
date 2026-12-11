local _, atlas = ...

-- https://www.method.gg/guides/mounts/alunira-mount-guide
-- https://www.wowhead.com/news/how-to-obtain-the-alunira-mount-in-the-war-within-alani-like-grind-346159
-- https://warcraft.wiki.gg/wiki/Alunira
atlas.mountGuides[2176] = {
    spell = 447213,
    points = {
        { map = 2248, x = .7322, y = .4150, boss = "Пчёлы у медоварни", englishBoss = "Bees near the meadery", place = "Остров Дорн", englishPlace = "Isle of Dorn" },
        atlas.navigationPoints[2176][1],
    },
    sections = {
        { title = "Собери десять осколков", englishTitle = "Gather ten shards",
            text = "С противников на острове Дорн изредка выпадает {item:224025:Тлеющий осколок}. Можно охотиться на пчёл снаружи медоварни на северо-востоке {point:1}. Осколки привязаны к отряду. Собери находки разных персонажей в одну стопку и используй десять осколков, чтобы создать {item:224026:Вместилище бури}.",
            englishText = "Enemies on the Isle of Dorn rarely drop a {item:224025:Crackling Shard}. One place to farm is the bee grounds outside the meadery in the northeast {point:1}. The shards are Warbound. Pool shards from your characters into one stack and use ten to make a {item:224026:Storm Vessel}." },
        { title = "Развей бурю на вершине", englishTitle = "Break the stormshroud", completionMount = 2176,
            text = "Лети к самой высокой вершине на юго-западе острова {point:2}. Над ней кружит {npcID:219281:Алунира}. Приземлись, выбери птицу и используй {item:224026:Вместилище бури}, когда она подлетит достаточно близко. После снятия щита победи Алуниру и забери {item:223270:Алунира}. В группе гарантированную награду получает персонаж, который применил вместилище.",
            englishText = "Fly to the highest peak in the southwest of the island {point:2}. {npcID:219281:Alunira} circles the summit. Land, target her and use the {item:224026:Storm Vessel} when she comes within range. Defeat her after the shield breaks, then loot {item:223270:Alunira}. In a group, the player who uses the vessel gets the guaranteed mount." },
    },
}

-- https://www.wowhead.com/guide/raising-kuafon-your-loyal-pterrordax-companion-6122
-- https://www.mamytwink.com/guides/lecole-de-la-pterreur-guide-pour-obtenir-la-monture-harnais-de-kuafon
-- https://github.com/ATTWoWAddon/AllTheThings/blob/bab4c3ddab11ddec2143d3c589b29c51c9e0c4a2/.contrib/.db/standard/02%20-%20Outdoor%20Zones/11%20Zandalar/Zuldazar/Quests.lua
atlas.mountGuides[1043] = { spell = 267270,
    points = {
        { map = 862, x = .7140, y = .4920, npc = 127377, npcName = "Па'ку", englishNpcName = "Pa'ku", boss = "Гнездо Куа'фона", englishBoss = "Kua'fon's nest", place = "Зулдазар", englishPlace = "Zuldazar" },
        { map = 862, x = .6682, y = .4160, npc = 135249, npcName = "Мясовед Тэки", englishNpcName = "Meatminder Teki", boss = "Мясовед Тэки", englishBoss = "Meatminder Teki", place = "Загон боевых зверей", englishPlace = "Warbeast Kraal" },
        { map = 1165, x = .4843, y = .8961, npc = 138033, npcName = "Элли Грабля", englishNpcName = "Elly Fraze", boss = "Элли Грабля", englishBoss = "Elly Fraze", place = "Дазар'алор", englishPlace = "Dazar'alor" },
        { map = 1165, x = .4860, y = .8709, npc = 125879, npcName = "Талуту", englishNpcName = "Talutu", boss = "Талуту", englishBoss = "Talutu", place = "Дазар'алор", englishPlace = "Dazar'alor" },
        { map = 1165, x = .4057, y = .1683, npc = 126329, npcName = "Охотница за головами Лани", englishNpcName = "Headhunter Lani", boss = "Охотница за головами Лани", englishBoss = "Headhunter Lani", place = "Дазар'алор", englishPlace = "Dazar'alor" },
        { map = 862, x = .7060, y = .5060, npc = 135744, npcName = "Куа'фон", englishNpcName = "Kua'fon", boss = "Завершение цепочки Куа'фона", englishBoss = "Kua'fon's reward turn-in", place = "Зулдазар", englishPlace = "Zuldazar" },
        { map = 1165, x = .410, y = .170, npc = 126618, npcName = "Кровожадный терродактиль", englishNpcName = "Bloodraged Pterrordax", boss = "Кровожадный терродактиль", englishBoss = "Bloodraged Pterrordax", place = "Занчул", englishPlace = "Zanchul" },
        { map = 862, x = .743, y = .519, npc = 133678, npcName = "Куа'фон", englishNpcName = "Kua'fon", boss = "Куа'фон", englishBoss = "Kua'fon", place = "Берег Таланджи", englishPlace = "Talanji's Rebuke" },
        { map = 862, x = .708, y = .509, npc = 135308, npcName = "Заводчик Годжа", englishNpcName = "Wingminder Goja", boss = "Заводчик Годжа", englishBoss = "Wingminder Goja", place = "Зулдазар", englishPlace = "Zuldazar" },
        { map = 862, x = .752, y = .494, npc = 135801, npcName = "Верховный ведун Раал", englishNpcName = "Hexlord Raal", boss = "Верховный ведун Раал", englishBoss = "Hexlord Raal", place = "Берег Таланджи", englishPlace = "Talanji's Rebuke" },
        { map = 862, x = .709, y = .508, npc = 127377, npcName = "Па'ку", englishNpcName = "Pa'ku", boss = "Па'ку", englishBoss = "Pa'ku", place = "Зулдазар", englishPlace = "Zuldazar" },
        { map = 862, x = .724, y = .570, npc = 135595, displayID = 80026, npcName = "Па'ку", englishNpcName = "Pa'ku", boss = "Па'ку", englishBoss = "Pa'ku", place = "Зулдазар", englishPlace = "Zuldazar" },
        { map = 862, x = .706, y = .506, npc = 135801, displayID = 78972, npcName = "Верховный ведун Раал", englishNpcName = "Hexlord Raal", boss = "Верховный ведун Раал", englishBoss = "Hexlord Raal", place = "Зулдазар", englishPlace = "Zuldazar" },
    },
    progressSections = {
        { title = "Дитя Па'ку", englishTitle = "A Child of Pa'ku", progressQuest = { id = 50393, point = 1 } },
        { title = "Теперь это твоя проблема", englishTitle = "Your Problem Now", progressQuest = { id = 50394, point = 1 } },
        { title = "Кри-и-и!", englishTitle = "SKREEEEE!", progressQuest = { id = 50402, point = 1 } },
        { title = "Природа против воспитания", englishTitle = "Nature Versus Nurture", progressQuest = { id = 52305, point = 9 } },
        { title = "Зов небес", englishTitle = "The Call of the Skies", progressQuest = { id = 50395, point = 1 } },
        { title = "Страх падения", englishTitle = "Fear of Falling", progressQuest = { id = 50401, point = 11 } },
        { title = "В родное гнездо", englishTitle = "Back to the Nest", progressQuest = { id = 50412, point = 8 } },
        { title = "Перспективы роста", englishTitle = "Room To Grow", progressQuest = { id = 52447, point = 9 } },
        { title = "Судьба терродактиля", englishTitle = "A Pterrible Fate", progressQuest = { id = 50396, point = 1 } },
        { title = "Искусственные крылья", englishTitle = "Surrogate Wings", progressQuest = { id = 50886, point = 1 } },
        { title = "Расправить крылья", englishTitle = "Ptrust Fall", progressQuest = { id = 50887, point = 9 } },
        { title = "Может, потом", englishTitle = "Maybe When You're Older", progressQuest = { id = 50900, point = 12 } },
        { title = "Глядя в небеса", englishTitle = "Eyes on the Skies", progressQuest = { id = 52748, point = 9 } },
        { title = "Тяга к полетам", englishTitle = "Aerial Aspirations", progressQuest = { id = 50397, point = 10 } },
        { title = "Мудрость бескрылого", englishTitle = "Wisdom of the Wingless", progressQuest = { id = 50940, point = 10 } },
        { title = "Птичья мода", englishTitle = "Dress for the Slide, Not the Ride", progressQuest = { id = 50942, point = 6 } },
        { title = "Радость полета", englishTitle = "The Joy of Flight", progressQuest = { id = 50943, point = 10 } },
        { title = "Просто временные трудности", englishTitle = "Down, But Not Out", progressQuest = { id = 50944, point = 6 } },
    },
    sections = {
        { title = "С чего начать", englishTitle = "Getting started", completionFlag = { id = 50402 },
            text = "{side:Horde} Добудь {item:157782:Яйцо терродактиля} с птерродактилей {zone:862:Зулдазара}. В Занчуле цель — {npc:7}. У Гнездовья небесных хищников подойдёт {npcID:122113:Терродактиль-бритвокрыл}. Предмет начинает {quest:50393:Дитя Па'ку}. У гнезда тебя ждёт {npc:1}. Отнеси туда яйцо и положи его в гнездо для {quest:50394:Теперь это твоя проблема}. Когда у гнезда появится {npcID:133678:Куа'фон}, для {quest:50402:Кри-и-и!} купи 1 × {item:157779:Закуска для динозаврика}. Корм продаёт {npc:2}. Покорми детёныша.",
            englishText = "{side:Horde} Loot a {item:157782:Pterrordax Egg} from pterrordaxes in {zone:862:Zuldazar}. Try the {npc:7:Bloodraged Pterrordax} at Zanchul {point:7} or the {npcID:122113:Pterrordax Skyrender} at Skyrender Eyrie. The item starts {quest:50393:A Child of Pa'ku}. Bring it to {npc:1} by the nest {point:1} and place it in the nest for {quest:50394:Your Problem Now}. When {npcID:133678:Kua'fon} hatches, buy 1 × {item:157779:Infant Dino Kibble} from {npc:2:Meatminder Teki} {point:2} and feed him for {quest:50402:SKREEEEE!}." },
        { title = "Первый полёт", englishTitle = "The first flight", completionFlag = { id = 50412 },
            text = "Для {quest:52305:Природа против воспитания} выполни семь ежедневных заданий. Их выдаёт {npc:9} или сам детёныш. Корм для него — {item:157779:Закуска для динозаврика}. После сдачи начни {quest:50395:Зов небес}. После неудачного полёта {npc:11} выдаёт {quest:50401:Страх падения}. Возьми задание. Под обломками корабля у Берега Таланджи прячется {npc:8}. Добудь 8 × {item:158885:Мясо блестянки} с рыб у берега и покорми его. Возьми {quest:50412:В родное гнездо} и приведи детёныша обратно в гнездо {point:1}.",
            englishText = "Complete seven daily quests from {npc:9:Wingminder Goja} {point:9} or the hatchling for {quest:52305:Nature Versus Nurture}. The hatchling eats {item:157779:Infant Dino Kibble}. Then start {quest:50395:The Call of the Skies}. After the failed flight, take {quest:50401:Fear of Falling} from {npc:11:Pa'ku} {point:11} and find {npc:8:Kua'fon} under the shipwreck at Talanji's Rebuke {point:8}. Loot 8 × {item:158885:Shimmerfin Flesh} from the fish by the shore and feed him. Take {quest:50412:Back to the Nest} and lead him back to the nest {point:1}." },
        { title = "Воздушный змей", englishTitle = "The dragon kite", completionFlag = { id = 50900 },
            text = "Для {quest:52447:Перспективы роста} сделай ещё 14 ежедневных заданий у гнезда {point:1}. На этом этапе детёныш ест {item:157780:Обед для динозавра}. После {quest:50396:Судьба терродактиля} понадобится {item:158913:Огромный воздушный змей} для {quest:50886:Искусственные крылья}. Его продаёт {npc:3} за {gold:119}. Для {quest:50887:Расправить крылья} проведи змея через кольца, обходя порывы ветра. После приземления {npc:12} выдаёт {quest:50900:Может, потом}. Возьми задание и вернись к гнезду на птерродактиле.",
            englishText = "Complete another 14 daily quests by the nest {point:1} for {quest:52447:Room To Grow}. At this stage the hatchling eats {item:157780:Free-Range Dino Chow}. After {quest:50396:A Pterrible Fate}, buy the {item:158913:Huge Dragon Kite} for {gold:119} from {npc:3:Elly Fraze} {point:3} for {quest:50886:Surrogate Wings}. For {quest:50887:Ptrust Fall}, steer the kite through the rings and avoid gusts. Once you land, take {quest:50900:Maybe When You're Older} from {npc:12:Pa'ku} {point:12} and ride the pterrordax back to the nest." },
        { title = "Снаряжение и награда", englishTitle = "Gear and reward", completionFlag = { id = 50944 },
            text = "Для {quest:52748:Глядя в небеса} выполни семь ежедневных заданий. Теперь детёныш ест {item:157781:Усиленный рацион для динозавра}. Когда шкала заполнится и цель задания изменится, поговори с {npc:12}. Вернись к гнезду {point:1}, сдай задание детёнышу и выполни {quest:50397:Тяга к полетам}. Для {quest:50940:Мудрость бескрылого} найди {npc:13} неподалёку от гнезда. Для {quest:50942:Птичья мода} купи две вещи. {npc:4} продаёт {item:159139:Легкий бард ужаса небес} за {gold:1250}, а {npc:5} продаёт {item:159138:Череп берсерка} за {gold:67}. Затем вернись на Берег Таланджи. В {quest:50943:Радость полета} лети рядом с тем, кто ведёт полёт. Это {npc:10}. Чередуй взмахи и планирование. Сдай {quest:50944:Просто временные трудности}. Задание примет {npc:6}. В награду получишь {item:159146:Упряжь Куа'фона}.",
            englishText = "Complete seven daily quests for {quest:52748:Eyes on the Skies}. The hatchling now eats {item:157781:Extra-Chunky Dino Food}. When the bar fills and the quest objective changes, speak with {npc:12}. Return to the nest {point:1}, turn in the quest to the hatchling, and complete {quest:50397:Aerial Aspirations}. Find {npc:13} near the nest for {quest:50940:Wisdom of the Wingless}. For {quest:50942:Dress for the Slide, Not the Ride}, buy the {item:159139:Lightweight Skyterror Barding} for {gold:1250} from {npc:4:Talutu} {point:4} and the {item:159138:Berserker Skull} for {gold:67} from {npc:5:Headhunter Lani} {point:5}, then return to Talanji's Rebuke. For {quest:50943:The Joy of Flight}, stay close to {npc:10:Hexlord Raal} {point:10} and alternate flapping and soaring. Turn in {quest:50944:Down, But Not Out} to {npc:6} to receive {item:159146:Kua'fon's Harness}." },
    },
}

-- https://www.wowhead.com/quest=47226/the-orphaned-hatchling
-- https://www.wowhead.com/quest=55462/the-wanderers-call
-- https://www.wowhead.com/item=168408/child-of-torcali
atlas.mountGuides[1249] = { spell = 297560,
    points = {
        { map = 862, x = .6430, y = .4460, npc = 122939, npcName = "Детеныш дикорога", englishNpcName = "Direhorn Hatchling", boss = "Детеныш дикорога", englishBoss = "Direhorn Hatchling", place = "Зулдазар", englishPlace = "Zuldazar" },
        { map = 862, x = .6692, y = .4260, npc = 121706, npcName = "Повелительница ящеров Л'кала", englishNpcName = "Beastlord L'kala", boss = "Повелительница ящеров Л'кала", englishBoss = "Beastlord L'kala", place = "Загон боевых зверей", englishPlace = "Warbeast Kraal" },
        { map = 862, x = .6682, y = .4160, npc = 135249, npcName = "Мясовед Тэки", englishNpcName = "Meatminder Teki", boss = "Мясовед Тэки", englishBoss = "Meatminder Teki", place = "Загон боевых зверей", englishPlace = "Warbeast Kraal" },
        { map = 863, x = .2330, y = .7380, npc = 151999, npcName = "Джо'нок, щит Торкали", englishNpcName = "Jo'nok, Bulwark of Torcali", boss = "Джо'нок, щит Торкали", englishBoss = "Jo'nok, Bulwark of Torcali", place = "Назмир", englishPlace = "Nazmir" },
        { map = 862, x = .682, y = .418, npc = 151283, npcName = "Детеныш дикорога", englishNpcName = "Direhorn Hatchling", boss = "Детеныш дикорога", englishBoss = "Direhorn Hatchling", place = "Загон боевых зверей", englishPlace = "Warbeast Kraal" },
        { map = 862, x = .682, y = .297, npc = 151257, npcName = "Торкали", englishNpcName = "Torcali", boss = "Торкали", englishBoss = "Torcali", place = "Дикие земли", englishPlace = "Savagelands" },
        { map = 862, x = .668, y = .426, npc = 122129, npcName = "Торговец Алеккси Котелокс", englishNpcName = "Trader Alexxi Cruzpot", boss = "Торговец Алеккси Котелокс", englishBoss = "Trader Alexxi Cruzpot", place = "Загон боевых зверей", englishPlace = "Warbeast Kraal" },
        { map = 862, x = .682, y = .416, npc = 151999, npcName = "Джо'нок, щит Торкали", englishNpcName = "Jo'nok, Bulwark of Torcali", boss = "Джо'нок, щит Торкали", englishBoss = "Jo'nok, Bulwark of Torcali", place = "Загон боевых зверей", englishPlace = "Warbeast Kraal" },
        { map = 863, x = .286, y = .896, npc = 151999, npcName = "Джо'нок, щит Торкали", englishNpcName = "Jo'nok, Bulwark of Torcali", boss = "Джо'нок, щит Торкали", englishBoss = "Jo'nok, Bulwark of Torcali", place = "Назмир", englishPlace = "Nazmir" },
        { map = 862, x = .682, y = .418, npc = 151319, npcName = "Ли'зел", englishNpcName = "Li'zal", boss = "Ли'зел", englishBoss = "Li'zal", place = "Загон боевых зверей", englishPlace = "Warbeast Kraal" },
        { map = 862, x = .690, y = .407, npc = 125486, npcName = "Воздушный налетчик Нивек", englishNpcName = "Wingrider Nivek", boss = "Воздушный налетчик Нивек", englishBoss = "Wingrider Nivek", place = "Загон боевых зверей", englishPlace = "Warbeast Kraal" },
        { map = 862, x = .676, y = .434, npc = 122009, npcName = "Укротитель Б'хор", englishNpcName = "Kraal Master B'khor", boss = "Укротитель Б'хор", englishBoss = "Kraal Master B'khor", place = "Загон боевых зверей", englishPlace = "Warbeast Kraal" },
        { map = 862, x = .682, y = .417, npc = 141952, npcName = "Молодой дикорог", englishNpcName = "Direhorn Juvenile", boss = "Молодой дикорог", englishBoss = "Direhorn Juvenile", place = "Загон боевых зверей", englishPlace = "Warbeast Kraal" },
        { map = 862, x = .524, y = .232, npc = 154607, npcName = "Проекция Торкали", englishNpcName = "Image of Torcali", boss = "Проекция Торкали", englishBoss = "Image of Torcali", place = "Зулдазар", englishPlace = "Zuldazar" },
        { map = 1165, x = .608, y = .009, npc = 154607, npcName = "Проекция Торкали", englishNpcName = "Image of Torcali", boss = "Проекция Торкали", englishBoss = "Image of Torcali", place = "Дазар'алор", englishPlace = "Dazar'alor" },
        { map = 862, x = .620, y = .496, npc = 152115, npcName = "Ку'ли", englishNpcName = "Koo'li", boss = "Ку'ли", englishBoss = "Koo'li", place = "Зулдазар", englishPlace = "Zuldazar" },
        { map = 862, x = .684, y = .294, npc = 151257, displayID = 91378, npcName = "Торкали", englishNpcName = "Torcali", boss = "Торкали", englishBoss = "Torcali", place = "Дикие земли", englishPlace = "Savagelands" },
    },
    progressSections = {
        { title = "Осиротевший детеныш", englishTitle = "The Orphaned Hatchling", progressQuest = { id = 47226, point = 1 } },
        { title = "Забота о дикороге", englishTitle = "Direhorn Daycare", progressQuest = { id = 47259, point = 2 } },
        { title = "Злые сухопутные акулы", englishTitle = "Ravenous Landsharks", progressQuest = { id = 48527, point = 2 } },
        { title = "Основы бодания", englishTitle = "Headbutting 101", progressQuest = { id = 47311, point = 2 } },
        { title = "Гормон роста дикорогов", englishTitle = "Direhorn Growth Hormone", progressQuest = { id = 47272, point = 7 } },
        { title = "Королевское Перо", englishTitle = "Queenfeather", progressQuest = { id = 47312, point = 11 } },
        { title = "Крылья для Крааля", englishTitle = "Wings for the Kraal", progressQuest = { id = 51990, point = 2 } },
        { title = "ГРД: теперь с настоящим дикорогом", englishTitle = "DGH: Now With Real Direhorn", progressQuest = { id = 51998, point = 7 } },
        { title = "Боль от роста", englishTitle = "Growing Pains", progressQuest = { id = 47418, point = 7 } },
        { title = "Как приручить дикорога", englishTitle = "How to Train Your Direhorn", progressQuest = { id = 47261, point = 2 } },
        { title = "По мягкому месту", englishTitle = "A Good Spanking", progressQuest = { id = 48581, point = 12 } },
        { title = "Тихий час", englishTitle = "Naptime", progressQuest = { id = 47310, point = 2 } },
        { title = "Возможны побочные эффекты...", englishTitle = "Side Effects May Include...", progressQuest = { id = 47260, point = 13 } },
        { title = "Алхимия – неточная наука", englishTitle = "Alchemy is an Inexact Science", progressQuest = { id = 52855, point = 7 } },
        { title = "Для дальнейшего наблюдения", englishTitle = "Held For Observation", progressQuest = { id = 52857, point = 7 } },
        { title = "Нескончаемый сон", englishTitle = "An Unending Sleep", progressQuest = { id = 55254, point = 5 } },
        { title = "Лоа без храма", englishTitle = "A Loa Without a Temple", progressQuest = { id = 55252, point = 2 } },
        { title = "Доказательство веры", englishTitle = "A Show of Faith", progressQuest = { id = 55253, point = 6 } },
        { title = "Поел – поспал, поспал – поел...", englishTitle = "Sleep, Eat, Repeat", progressQuest = { id = 55258, point = 5 } },
        { title = "Зов Великой странницы", englishTitle = "The Wanderer's Call", progressQuest = { id = 55462, point = 8 } },
        { title = "Алтари путников Зулдазара", englishTitle = "Wayshrines of Zuldazar", progressQuest = { id = 55504, point = 6 } },
        { title = "Дикорог и саурид", englishTitle = "The Direhorn and the Saurid", progressQuest = { id = 55503, point = 14 } },
        { title = "Конец пути", englishTitle = "One Road Ends", progressQuest = { id = 55506, point = 15 } },
        { title = "В память о Ру'ли", englishTitle = "Roo'li's Memory", progressQuest = { id = 55505, point = 16 } },
        { title = "Благословение Торкали", englishTitle = "Torcali's Blessing", progressQuest = { id = 55507, point = 6 } },
        { title = "Заслуженное доверие", englishTitle = "The Trust You've Earned", progressQuest = { id = 55247, point = 10 } },
        { title = "Шагающая гора", englishTitle = "Mountain On the Move", progressQuest = { id = 55795, point = 10 } },
        { title = "Неслыханное святотатство", englishTitle = "Heresy at the Crossroad", progressQuest = { id = 55796, point = 6 } },
        { title = "Ярость матери дикорогов", englishTitle = "The Direhorn Mother's Fury", progressQuest = { id = 55797, point = 9 } },
        { title = "Ты не будешь странствовать в одиночку", englishTitle = "Wander Not Alone", progressQuest = { id = 55798, point = 4 } },
    },
    sections = {
        { title = "С чего начать", englishTitle = "Getting started", completionFlag = { id = 47226 },
            text = "{side:Horde} Отправляйся в {zone:862:Зулдазар}. Там тебя ждёт {npc:1}. Возьми {quest:47226:Осиротевший детеныш} и отведи его в Загон боевых зверей, где стоит {npc:2}. Если ищешь задание-подводку, возьми {quest:50538:Пропавший укротитель} в Великой Печати {zone:1165:Дазар'алора}.",
            englishText = "{side:Horde} Find the {npc:1:Direhorn Hatchling} in {zone:862:Zuldazar} {point:1}, take {quest:47226:The Orphaned Hatchling}, and bring it to {npc:2:Beastlord L'kala} in Warbeast Kraal {point:2}. If you need the breadcrumb, pick up {quest:50538:The Missing Handler} in the Great Seal in {zone:1165:Dazar'alor}." },
        { title = "Уход и тренировка", englishTitle = "Care and training", completionFlag = { id = 47418 },
            text = "{npc:2} выдаёт {quest:47259:Забота о дикороге} и {quest:48527:Злые сухопутные акулы}. Скорми 9 бутонов лилии детёнышу и убей 9 диметродонов. В {quest:47311:Основы бодания} помоги ему одолеть 12 противников. Для {quest:47272:Гормон роста дикорогов} добудь 10 × {item:150347:Свежая падаль}. Их ждёт {npc:7}. {npc:11} выдаёт {quest:47312:Королевское Перо}. Возьми задание и победи цель: {npcID:139365:Королевское Перо}. Забери 1 × {item:160945:Перо Королевского Пера}.\nВ {quest:51990:Крылья для Крааля} собери 8 × {item:150272:Проклюнувшееся яйцо терродактиля}. В {quest:51998:ГРД: теперь с настоящим дикорогом} добудь 8 × {item:160975:Полупереваренное мясо дикорога}. Затем скорми выданный {item:147897:Гормон роста дикорогов} для {quest:47418:Боль от роста}.",
            englishText = "Take {quest:47259:Direhorn Daycare} and {quest:48527:Ravenous Landsharks} from {npc:2}. Feed the hatchling nine lilybuds and kill nine diemetradons. In {quest:47311:Headbutting 101}, help it defeat 12 foes. For {quest:47272:Direhorn Growth Hormone}, collect 10 × {item:150347:Steaming Fresh Carrion} for {npc:7}. Take {quest:47312:Queenfeather} from {npc:11:Wingrider Nivek} {point:11}, defeat {npcID:139365:Queenfeather} and loot 1 × {item:160945:Queenfeather's Plume}.\nFor {quest:51990:Wings for the Kraal}, collect 8 × {item:150272:Nearly-hatching Pterrordax Egg}. For {quest:51998:DGH: Now With Real Direhorn}, collect 8 × {item:160975:Partially Digested Direhorn Flesh}. Then feed the provided {item:147897:Direhorn Growth Hormone} to the hatchling for {quest:47418:Growing Pains}." },
        { title = "Отдых и лекарство", englishTitle = "Rest and a remedy", completionFlag = { id = 52857 },
            text = "В Загоне боевых зверей {npc:12} выдаёт {quest:47261:Как приручить дикорога}. Пройди тренировку и возьми у него {quest:48581:По мягкому месту}. Твоя цель — {npcID:126732:Мизинчик}. Усмири его и отведи детёныша в стойло для {quest:47310:Тихий час}. Когда {npc:13} проснётся, возьми {quest:47260:Возможны побочные эффекты...} и В загоне тебя ждёт {npc:2}. Поговори с ней. Для {quest:52855:Алхимия – неточная наука} собери 1 × {item:162586:Корона Торкали} и 8 × {item:162587:Величественное сияние пылекрыла} с пылекрылов. Компоненты ждёт {npc:7}. Дай детёнышу его лекарство в {quest:52857:Для дальнейшего наблюдения}.",
            englishText = "At Warbeast Kraal, speak to {npc:12:Kraal Master B'khor} {point:12} for {quest:47261:How to Train Your Direhorn}. Follow the training, take {quest:48581:A Good Spanking} from him, subdue {npcID:126732:Pinky}, and stable the hatchling for {quest:47310:Naptime}. When it wakes, take {quest:47260:Side Effects May Include...} from the {npc:13:Direhorn Juvenile} {point:13} and speak to {npc:2}. For {quest:52855:Alchemy is an Inexact Science}, bring {npc:7} 1 × {item:162586:Crown of Torcali} and 8 × {item:162587:Dustwing Incandescence} from dustwings. Give the hatchling his remedy in {quest:52857:Held For Observation}." },
        { title = "Первые ежедневные задания", englishTitle = "The first daily quests", completionFlag = { id = 55462 },
            text = "В Загоне боевых зверей тебя ждёт {npc:5}. Рядом с ним начни {quest:55254:Нескончаемый сон}. Затем выполни {quest:55252:Лоа без храма} и {quest:55253:Доказательство веры}. Цель этих заданий — {npc:6}. Для {quest:55258:Поел – поспал, поспал – поел...} купи 3 × {item:157779:Закуска для динозаврика}. Корм продаёт {npc:3}. Накорми детёныша через диалог. Возвращайся после ежедневного сброса и выполняй доступное задание, пока шкала роста не заполнится.",
            englishText = "Begin {quest:55254:An Unending Sleep} at the {npc:5:Direhorn Hatchling} in Warbeast Kraal {point:5}, then complete {quest:55252:A Loa Without a Temple}, {quest:55253:A Show of Faith}, with {npc:6:Torcali} {point:6}. For {quest:55258:Sleep, Eat, Repeat}, buy 3 × {item:157779:Infant Dino Kibble} from {npc:3:Meatminder Teki} {point:3} and feed it through dialogue. Return after each daily reset and do the available quest until the growth bar fills." },
        { title = "Святилища и взросление", englishTitle = "Wayshrines and growing up", completionFlag = { id = 55247 },
            text = "{npc:8} выдаёт {quest:55462:Зов Великой странницы}. Возьми задание и отправляйся в Дикие земли {zone:862:Зулдазара}, где тебя ждёт {npc:6}. Восстанови северный алтарь в {quest:55504:Алтари путников Зулдазара}. {npc:14} выдаёт {quest:55503:Дикорог и саурид}. Найди центральный алтарь. Тебе нужен {npcID:154611:Джани}. Поговори с ним. Затем {npc:15} выдаёт {quest:55506:Конец пути}. Восстанови южный алтарь. Затем возьми {quest:55505:В память о Ру'ли} у {npc:16}, захорони останки и отведи детёныша обратно в загон в {quest:55507:Благословение Торкали}. Снова выполняй ежедневные задания. Теперь для кормления нужен {item:157780:Обед для динозавра}, а подросшему детёнышу — {item:157781:Усиленный рацион для динозавра}. Оба продаёт {npc:3}.",
            englishText = "Take {quest:55462:The Wanderer's Call} from {npc:8}, then visit {npc:6:Torcali} in the Savagelands of {zone:862:Zuldazar} {point:6}. Restore the northern wayshrine in {quest:55504:Wayshrines of Zuldazar}. Take {quest:55503:The Direhorn and the Saurid} from the {npc:14:Image of Torcali} {point:14}, find the central wayshrine, and confront {npcID:154611:Jani}. Take {quest:55506:One Road Ends} from the next {npc:15:Image of Torcali} {point:15} and restore the southern wayshrine. Then take {quest:55505:Roo'li's Memory} from {npc:16:Koo'li} {point:16}, bury the remains, and lead the hatchling back to the Kraal for {quest:55507:Torcali's Blessing}. Resume the daily quests. For feedings, use {item:157780:Free-Range Dino Chow} at first and {item:157781:Extra-Chunky Dino Food} once the direhorn grows larger. Both are sold by {npc:3:Meatminder Teki} {point:3}." },
        { title = "Защита перекрёстка и награда", englishTitle = "Defend the crossroads and claim the reward", completionFlag = { id = 55798 },
            text = "Когда вторая шкала заполнится, возьми {quest:55247:Заслуженное доверие} у {npc:10} и пройди {quest:55795:Шагающая гора} и {quest:55796:Неслыханное святотатство}. В {zone:863:Назмире} {npc:9} выдаёт {quest:55797:Ярость матери дикорогов}. Оседлай своего дикорога и используй рывок, удар рогом и ярость. {npc:4} выдаёт {quest:55798:Ты не будешь странствовать в одиночку}. Возьми задание и поговори с {npc:17}, чтобы получить {item:168408:Дитя Торкали}.",
            englishText = "When the second growth bar fills, take {quest:55247:The Trust You've Earned} from {npc:10:Li'zal} {point:10} and complete {quest:55795:Mountain On the Move} and {quest:55796:Heresy at the Crossroad}. For {quest:55797:The Direhorn Mother's Fury} from {npc:9} in {zone:863:Nazmir}, ride your direhorn and use Charge, Horn Thrust, and Fury of Torcali. Take {quest:55798:Wander Not Alone} from {npc:4:Jo'nok, Bulwark of Torcali} {point:4} and speak with {npc:17} to receive {item:168408:Child of Torcali}." },
    },
}

-- https://www.wowhead.com/guide/shadowbarb-drone-mount-pet-toy
-- https://www.wowhead.com/quest=58865/otherworldly-armaments
atlas.mountGuides[1320] = { spell = 316339,
    points = {
        { map = 1527, x = .2080, y = .6200, boss = "Поражённое Бездной яйцо", englishBoss = "Voidtouched Egg", place = "Ульдум", englishPlace = "Uldum" },
        { map = 1527, x = .5560, y = .3530, npc = 161738, npcName = "Х'парфо Ардорос", englishNpcName = "H'partho Ardoros", boss = "Х'парфо Ардорос", englishBoss = "H'partho Ardoros", place = "Рамкахен", englishPlace = "Ramkahen" },
        { map = 1527, x = .5410, y = .3330, npc = 164250, npcName = "Кузнец Абаси", englishNpcName = "Blacksmith Abasi", boss = "Кузнец Абаси", englishBoss = "Blacksmith Abasi", place = "Рамкахен", englishPlace = "Ramkahen" },
    },
    progressSections = {
        { title = "Невероятное яйцо", englishTitle = "The Incredible Egg", progressQuest = { id = 58802, point = 1 } },
        { title = "Неопытные заводчики", englishTitle = "Match the Hatch", progressQuest = { id = 58803, point = 2 } },
        { title = "Инкубатор Бездны", englishTitle = "Void Incubation", progressQuest = { id = 58804, point = 2 } },
        { title = "Трещина в скорлупе", englishTitle = "Coming Out of His Shell", progressQuest = { id = 58810, point = 2 } },
        { title = "Сбалансированное питание", englishTitle = "A Balanced Diet", progressQuest = { id = 58811, point = 2 } },
        { title = "Мясное ассорти", englishTitle = "Meat Alternatives", progressQuest = { id = 58812, point = 2 } },
        { title = "Подпорченное мясо", englishTitle = "Fetid Filets", progressQuest = { id = 58813, point = 2 } },
        { title = "Они так быстро растут", englishTitle = "They Grow So Fast", progressQuest = { id = 58829, point = 2 } },
        { title = "Инстинкты акира", englishTitle = "Aqir Instincts", progressQuest = { id = 58830, point = 2 } },
        { title = "Индивидуальный заказ", englishTitle = "A Custom Order", progressQuest = { id = 58863, point = 2 } },
        { title = "Оружие из иного мира", englishTitle = "Otherworldly Armaments", progressQuest = { id = 58865, point = 3 } },
        { title = "Мой личный трутень", englishTitle = "My Own Drone", progressQuest = { id = 58866, point = 3 } },
    },
    sections = {
        { title = "С чего начать", englishTitle = "Getting started", completionFlag = { id = 58803 },
            text = "Открой нападения Н'Зота в {zone:1527:Ульдуме} через вступление «Видения Н'Зота». Когда сюжет предложит {quest:56376:Новые угрозы}, продолжай до открытия нападений. В фазе Battle for Azeroth подбери яйцо на западе {zone:1527:Ульдума} {point:1} для {quest:58802:Невероятное яйцо} и отнеси его в Рамкахен, где тебя ждёт {npc:2}. Для {quest:58803:Неопытные заводчики} осмотри кладки в Храме Ульдума и у Обелиска Луны, затем вернись к нему и дождись сброса.",
            englishText = "Unlock the {zone:1527:Uldum} assaults through the Visions of N'Zoth introduction. Follow the story through {quest:56376:Surfacing Threats} until assaults open. In the Battle for Azeroth phase, pick up the egg in western {zone:1527:Uldum} {point:1} to start {quest:58802:The Incredible Egg} and bring it to {npc:2:H'partho Ardoros} in Ramkahen {point:2}. For {quest:58803:Match the Hatch}, inspect the clutches at the Temple of Uldum and Obelisk of the Moon, then return to him and wait for the reset." },
        { title = "Яйцо и личинка", englishTitle = "Egg and larva", completionFlag = { id = 58829 },
            text = "Начни с {quest:58804:Инкубатор Бездны}. Собери 10 × {item:174993:Кристалл Бездны} у разломов в зоне нападения Черной Империи. Сдай их в Рамкахене {point:2} и бери следующие задания для яйца. Их набор зависит от нападений в {zone:1527:Ульдуме} и {zone:1530:Вечноцветущем доле}. Заполни шкалу над яйцом, дождись сброса после 4999/5000 и выполни {quest:58810:Трещина в скорлупе}. Для {quest:58811:Сбалансированное питание} собери 12 × {item:175014:Кусок мяса} со зверей во время нападений. Затем выполни {quest:58812:Мясное ассорти}, собрав 12 × {item:175015:Мясо инсектоида} с акиров или богомолов, и {quest:58813:Подпорченное мясо}, собрав 12 × {item:175016:Оскверненная плоть} со слуг Н'Зота. Заполни шкалу личинки и после сброса выполни {quest:58829:Они так быстро растут}, чтобы получить боевого питомца.",
            englishText = "Start with {quest:58804:Void Incubation}. Collect 10 × {item:174993:Crystallized Void} near fissures in the Black Empire assault area. Turn them in at Ramkahen {point:2} and keep taking egg-care quests. The available quests depend on the assaults in {zone:1527:Uldum} and {zone:1530:the Vale of Eternal Blossoms}. Fill the egg's bar, wait for the reset after 4999/5000, and complete {quest:58810:Coming Out of His Shell}. For {quest:58811:A Balanced Diet}, collect 12 × {item:175014:Chunk of Meat} from beasts in the assault zones. For {quest:58812:Meat Alternatives}, collect 12 × {item:175015:Insectoid Meat} from aqir or mantid. For {quest:58813:Fetid Filets}, collect 12 × {item:175016:Corrupted Flesh} from N'Zoth's minions. Fill the larva's bar, then complete {quest:58829:They Grow So Fast} after the reset to receive the battle pet." },
        { title = "Тренировка детёныша", englishTitle = "Train the hatchling", completionFlag = { id = 58863 },
            text = "Для {quest:58830:Инстинкты акира} вызови детёныша через {item:175055:Свисток Х'парфо} и сражайся с ним в зоне нападения. На тренировку даётся 10 минут. Больше опыта можно получить с заданий на битвы питомцев: оставляй детёныша в своей команде. Доступные битвы зависят от активного нападения. Когда шкала заполнится, после сброса {npc:2} предложит {quest:58863:Индивидуальный заказ}.",
            englishText = "For {quest:58830:Aqir Instincts}, use {item:175055:H'partho's Whistle} to summon the hatchling and fight with it in an assault zone. The training lasts 10 minutes. Pet battle quests are another source of experience: keep the hatchling in your team. The available battles depend on the active assault. Once the bar is filled and the day resets, {npc:2:H'partho Ardoros} {point:2} offers {quest:58863:A Custom Order}." },
        { title = "Седло и награда", englishTitle = "The saddle and reward", completionFlag = { id = 58866 },
            text = "{npc:3} выдаёт {quest:58865:Оружие из иного мира}. Добудь 12 × {item:175058:Оружие Темной Империи} с культистов Черной Империи в {zone:1527:Ульдуме} или {zone:1530:Вечноцветущем доле}. После следующего сброса {npc:3} выдаст {quest:58866:Мой личный трутень}. Отнеси {item:175059:Седло из иного мира} в Рамкахен, где тебя ждёт {npc:2}. Награда — {item:174771:Темножал-трутень}.",
            englishText = "Take {quest:58865:Otherworldly Armaments} from {npc:3:Blacksmith Abasi} {point:3}. Loot 12 × {item:175058:Black Empire Armament} from Black Empire cultists in {zone:1527:Uldum} or {zone:1530:the Vale of Eternal Blossoms}. After the next reset, take {quest:58866:My Own Drone} from {npc:3:Blacksmith Abasi} {point:3} and deliver the {item:175059:Otherworldly Saddle} to {npc:2:H'partho Ardoros} {point:2} to receive {item:174771:Shadowbarb Drone}." },
    },
}

-- https://www.wowhead.com/quest=65732/the-patient-bufonid
-- https://www.wowhead.com/quest=65730/the-burrowed-bufonid
atlas.mountGuides[1569] = { spell = 363701,
    points = {
        { map = 1970, x = .3434, y = .6589, npc = 180950, npcName = "Авна", englishNpcName = "Avna", boss = "Авна", englishBoss = "Avna", place = "Убежище", englishPlace = "Haven" },
        { map = 1970, x = .5260, y = .4340, boss = "Участок с веспоидами", englishBoss = "Vespoid hunting grounds", place = "Зерет Мортис", englishPlace = "Zereth Mortis" },
        { map = 1970, x = .5855, y = .4980, npc = 185748, npcName = "Маи Тоа", englishNpcName = "Mai Toa", boss = "Маи Тоа", englishBoss = "Mai Toa", place = "Приют пилигрима", englishPlace = "Pilgrim's Grace" },
    },
    progressSections = {
        { title = "Зарывшийся буфонид", englishTitle = "The Burrowed Bufonid", progressQuest = { id = 65727, point = 1 } },
        { title = "Зарывшийся буфонид", englishTitle = "The Burrowed Bufonid", progressQuest = { id = 65725, point = 1 } },
        { title = "Зарывшийся буфонид", englishTitle = "The Burrowed Bufonid", progressQuest = { id = 65726, point = 1 } },
        { title = "Зарывшийся буфонид", englishTitle = "The Burrowed Bufonid", progressQuest = { id = 65728, point = 1 } },
        { title = "Зарывшийся буфонид", englishTitle = "The Burrowed Bufonid", progressQuest = { id = 65729, point = 1 } },
        { title = "Зарывшийся буфонид", englishTitle = "The Burrowed Bufonid", progressQuest = { id = 65730, point = 1 } },
        { title = "Зарывшийся буфонид", englishTitle = "The Burrowed Bufonid", progressQuest = { id = 65731, point = 1 } },
        { title = "Терпеливый буфонид", englishTitle = "The Patient Bufonid", progressQuest = { id = 65732, point = 1 } },
    },
    sections = {
        { title = "С чего начать", englishTitle = "Getting started", completionFlag = { id = 65727 },
            text = "Открой {zone:1970:Зерет Мортис} через {quest:64942:Призыв Примаса} в {zone:1670:Орибосе} и заверши первую главу кампании зоны. У пруда в Убежище тебя ждёт {npc:1}. Она даёт семь одноразовых заданий по порядку, каждое следующее открывается после ежедневного сброса. Пропущенные дни не обнуляют прогресс.",
            englishText = "Start from {quest:64942:Call of the Primus} in {zone:1670:Oribos} and finish the first chapter of the {zone:1970:Zereth Mortis} campaign. Find {npc:1:Avna} by the pool in Haven {point:1}. She offers seven one-time quests in order, with the next quest opening after the daily reset. Skipping a day keeps your progress." },
        { title = "Мёд, рёбра и ткань", englishTitle = "Honey, ribs, and cloth", completionFlag = { id = 65726 },
            text = "День 1. Для {quest:65727:Зарывшийся буфонид} собери 15 × {item:190852:Мед веспоидов} с веспоидов {zone:1970:Зерет Мортиса} {point:2}.\nДень 2. Для {quest:65725:Зарывшийся буфонид} принеси 30 × {item:172053:Сумрачные ребра} со зверей Темных Земель или с аукциона.\nДень 3. Для {quest:65726:Зарывшийся буфонид} принеси 200 × {item:173202:Сумеречная ткань} с гуманоидов Темных Земель или с аукциона.",
            englishText = "Day 1. For {quest:65727:The Burrowed Bufonid}, collect 15 × {item:190852:Vespoid Honey} from vespoids in {zone:1970:Zereth Mortis} {point:2}.\nDay 2. For {quest:65725:The Burrowed Bufonid}, bring 30 × {item:172053:Tenebrous Ribs} from Shadowlands beasts or the Auction House.\nDay 3. For {quest:65726:The Burrowed Bufonid}, bring 200 × {item:173202:Shrouded Cloth} from Shadowlands humanoids or the Auction House." },
        { title = "Рыба и плоть", englishTitle = "Fish and flesh", completionFlag = { id = 65729 },
            text = "День 4. Для {quest:65728:Зарывшийся буфонид} принеси 10 × {item:173037:Элизийская волновка}. Вылови рыбу в Темных Землях или купи на аукционе.\nДень 5. Для {quest:65729:Зарывшийся буфонид} принеси 5 × {item:187704:Протоплоть} со зверей {zone:1970:Зерет Мортиса} или с аукциона.",
            englishText = "Day 4. For {quest:65728:The Burrowed Bufonid}, bring 10 × {item:173037:Elysian Thade}. Fish it up in the Shadowlands or buy it on the Auction House.\nDay 5. For {quest:65729:The Burrowed Bufonid}, bring 5 × {item:187704:Protoflesh} from {zone:1970:Zereth Mortis} beasts or the Auction House." },
        { title = "Пирог, дыня и награда", englishTitle = "Pie, melon, and the reward", completionFlag = { id = 65732 },
            text = "День 6. Для {quest:65730:Зарывшийся буфонид} купи 5 × {item:190880:Катализированный яблочный пирог}. Выпечку продаёт {npc:3}.\nДень 7. Для {quest:65731:Зарывшийся буфонид} купи 1 × {item:187171:Органическая дыня} в подземелье «Тайный рынок Тазавеш» из Темных Земель. Слева от входа её продаёт {npcID:180114:Продавец фруктов}. После сдачи {npc:1} сразу предложит {quest:65732:Терпеливый буфонид}. Забери {item:188808:Терпеливый буфонид}.",
            englishText = "Day 6. For {quest:65730:The Burrowed Bufonid}, buy 5 × {item:190880:Catalyzed Apple Pie} from {npc:3:Mai Toa} {point:3}.\nDay 7. For {quest:65731:The Burrowed Bufonid}, buy 1 × {item:187171:Organic Melon} from the {npcID:180114:Fruit Vendor} just to the left inside the entrance to the Shadowlands dungeon Tazavesh, the Veiled Market. After that turn-in, {npc:1:Avna} {point:1} immediately offers {quest:65732:The Patient Bufonid}. Collect {item:188808:Patient Bufonid}." },
    },
}

-- https://www.wowhead.com/quest=71195/to-tame-a-thunderspine
-- https://www.wowhead.com/quest=71209/beast-of-the-plains
-- https://www.method.gg/guides/mounts/lizi-thunderspine-tramper-mount-guide
atlas.mountGuides[1639] = { spell = 374247,
    points = {
        { map = 2023, x = .5612, y = .7701, npc = 190014, npcName = "Посвященная Радия", englishNpcName = "Initiate Radiya", boss = "Посвященная Радия", englishBoss = "Initiate Radiya", place = "Источники Он'ири", englishPlace = "Ohn'iri Springs" },
        { map = 2023, x = .8220, y = .2533, boss = "Насекомые", englishBoss = "Insects", place = "Равнины Он'ары", englishPlace = "Ohn'ahran Plains" },
        { map = 2023, x = .3075, y = .5253, boss = "Растительные существа", englishBoss = "Plant creatures", place = "Равнины Он'ары", englishPlace = "Ohn'ahran Plains" },
        { map = 2023, x = .4945, y = .3693, boss = "Мохнатые звери", englishBoss = "Woolly beasts", place = "Равнины Он'ары", englishPlace = "Ohn'ahran Plains" },
        { map = 2023, x = .5767, y = .7238, npc = 190014, npcName = "Посвященная Радия", englishNpcName = "Initiate Radiya", boss = "Посвященная Радия", englishBoss = "Initiate Radiya", place = "Источники Он'ири", englishPlace = "Ohn'iri Springs" },
        { map = 2023, x = .5351, y = .7898, npc = 190015, npcName = "Он' Мелуун", englishNpcName = "Ohn Meluun", boss = "Он' Мелуун", englishBoss = "Ohn Meluun", place = "Источники Он'ири", englishPlace = "Ohn'iri Springs" },
        { map = 2023, x = .6313, y = .3413, npc = 195302, npcName = "Жрец ветра Ордвен", englishNpcName = "Windsage Ordven", boss = "Жрец ветра Ордвен", englishBoss = "Windsage Ordven", place = "Марукай", englishPlace = "Maruukai" },
    },
    progressSections = {
        { title = "Приручение громоспина", englishTitle = "To Tame A Thunderspine", progressQuest = { id = 71196, point = 1 } },
        { title = "Приручение громоспина", englishTitle = "To Tame A Thunderspine", progressQuest = { id = 71197 } },
        { title = "Приручение громоспина", englishTitle = "To Tame A Thunderspine", progressQuest = { id = 71198 } },
        { title = "Приручение громоспина", englishTitle = "To Tame A Thunderspine", progressQuest = { id = 71199 } },
        { title = "Приручение громоспина", englishTitle = "To Tame A Thunderspine", progressQuest = { id = 71195, point = 5 } },
        { title = "Дитя равнин", englishTitle = "Beast of the Plains", progressQuest = { id = 71209, point = 5 } },
    },
    sections = {
        { title = "С чего начать", englishTitle = "Getting started", completionFlag = { id = 71196 },
            text = "Достигни 9-го уровня известности у маруукских кентавров. В Марукае {npc:7} может выдать {quest:65906:Недовольная посвященная}. В Источниках Он'ири {npc:1} начинает цепочку. Пройди её от {quest:65901:Незаметный побег} до {quest:66676:Скрытное проникновение} включительно. После этого откроется цепочка Яши. Приготовь по 150 × {currency:2003:Припасы Драконьих островов} на каждое из пяти заданий. Следующее открывается после ежедневного сброса.",
            englishText = "Reach Renown 9 with the Maruuk Centaur. If available, take {quest:65906:A Disgruntled Initiate} from {npc:7:Windsage Ordven} in Maruukai {point:7}. See {npc:1:Initiate Radiya} in Ohn'iri Springs {point:1} and finish her chain from {quest:65901:Sneaking Out} through {quest:66676:Sneaking In}. This unlocks Lizi's chain. Bring 150 × {currency:2003:Dragon Isles Supplies} for each of the five quests. The next quest opens after the daily reset." },
        { title = "Первые четыре дня", englishTitle = "The first four days", completionFlag = { id = 71199 },
            text = "Для {quest:71196:Приручение громоспина} собери 20 × {item:192615:Светящаяся жидкость} с насекомых {zone:1978:Драконьих островов} {point:2}.\nДля {quest:71197:Приручение громоспина} добудь 20 × {item:192658:Богатый клетчаткой лист} с растительных существ {point:3}.\nДля {quest:71198:Приручение громоспина} вылови 10 × {item:194966:Тысячезубая пиранья} в водах {zone:1978:Драконьих островов}.\nДля {quest:71199:Приручение громоспина} добудь 20 × {item:192636:Мохнатая шкура горного зверя} с мохнатых зверей {point:4}.\nВсе четыре предмета можно купить на аукционе. Текущую позицию Радии смотри на карте: она перемещается по мере прохождения.",
            englishText = "For {quest:71196:To Tame A Thunderspine}, collect 20 × {item:192615:Fluorescent Fluid} from {zone:1978:Dragon Isles} insects {point:2}.\nFor {quest:71197:To Tame A Thunderspine}, collect 20 × {item:192658:High-Fiber Leaf} from plant creatures {point:3}.\nFor {quest:71198:To Tame A Thunderspine}, fish up 10 × {item:194966:Thousandbite Piranha} in {zone:1978:Dragon Isles} waters.\nFor {quest:71199:To Tame A Thunderspine}, collect 20 × {item:192636:Woolly Mountain Pelt} from woolly beasts {point:4}.\nAll four items are available on the Auction House. Check the map for Radiya's current location as she moves during the chain." },
        { title = "Последнее угощение", englishTitle = "The final treat", completionFlag = { id = 71209 },
            text = "На пятый день {npc:5} выдаёт {quest:71195:Приручение громоспина}. В большом шатре {npc:6} продаёт 1 × {item:200598:Зеленый карри Мелуун}. Купи карри, вернись к квестодателю, сдай задание и сразу выполни {quest:71209:Дитя равнин}, чтобы получить {item:192799:Поводья Яши}.",
            englishText = "On day five, take {quest:71195:To Tame A Thunderspine} from {npc:5:Initiate Radiya} {point:5}. Then buy 1 × {item:200598:Meluun's Green Curry} from {npc:6:Ohn Meluun} in the large tent {point:6}. Turn the quest in and immediately complete {quest:71209:Beast of the Plains} with {npc:5:Initiate Radiya} {point:5} to receive {item:192799:Lizi's Reins}." },
    },
}

-- https://www.wowhead.com/quest=90769/a-blue-for-you
-- https://www.wowhead.com/quest=90729/win-win-situation
-- https://www.method.gg/guides/mounts/blue-barry-mount-guide
-- https://worldofwarcraft.blizzard.com/en-us/news/24227050/get-your-reshii-wraps-go-phase-diving-and-more
atlas.mountGuides[2560] = { spell = 1233559,
    points = {
        { map = 2472, x = .5761, y = .5812, npc = 238016, npcName = "Ба'ет", englishNpcName = "Ba'eth", boss = "Ба'ет", englishBoss = "Ba'eth", place = "Тайный рынок Тазавеш", englishPlace = "Tazavesh, the Veiled Market" },
        { map = 2472, x = .4690, y = .3680, npc = 243291, npcName = "Зи'дакс", englishNpcName = "Xy'dax", boss = "Зи'дакс", englishBoss = "Xy'dax", place = "Тайный рынок Тазавеш", englishPlace = "Tazavesh, the Veiled Market" },
        { map = 2472, x = .4330, y = .3700, npc = 236265, npcName = "Ба'керей", englishNpcName = "Ba'kerei", boss = "Ба'керей", englishBoss = "Ba'kerei", place = "Тайный рынок Тазавеш", englishPlace = "Tazavesh, the Veiled Market" },
        { map = 2472, x = .4870, y = .4150, npc = 243915, npcName = "Жуль", englishNpcName = "Griftah", boss = "Жуль", englishBoss = "Griftah", place = "Тайный рынок Тазавеш", englishPlace = "Tazavesh, the Veiled Market" },
        { map = 2371, x = .5580, y = .6050, boss = "Яйца пикирующих крыланов", englishBoss = "Swoopwing Eggs", place = "Ка'реш", englishPlace = "K'aresh" },
        { map = 2472, x = .4840, y = .4150, npc = 243926, npcName = "Шеф-повар Зи'зин", englishNpcName = "Chef Xy'Zin", boss = "Шеф-повар Зи'зин", englishBoss = "Chef Xy'Zin", place = "Тайный рынок Тазавеш", englishPlace = "Tazavesh, the Veiled Market" },
        { map = 2472, x = .468, y = .569, npc = 249744, npcName = "Фазовый проводник", englishNpcName = "Phase Conduit", boss = "Фазовый проводник", englishBoss = "Phase Conduit", place = "Тайный рынок Тазавеш", englishPlace = "Tazavesh, the Veiled Market" },
        { map = 2472, x = .464, y = .360, npc = 243715, displayID = 125629, npcName = "Синий Барри", englishNpcName = "Blue Barry", boss = "Синий Барри", englishBoss = "Blue Barry", place = "Тайный рынок Тазавеш", englishPlace = "Tazavesh, the Veiled Market" },
    },
    progressSections = {
        { title = "Кража нашего", englishTitle = "Stealing What is Ours", progressQuest = { id = 90663, point = 1 } },
        { title = "Все в выигрыше", englishTitle = "Win-Win Situation", progressQuest = { id = 90729, point = 1 } },
        { title = "Не тот лазуроцефал", englishTitle = "The Wrong Bluecephalus", progressQuest = { id = 90747, point = 2 } },
        { title = "Мясной бизнес", englishTitle = "Meat My Business", progressQuest = { id = 90773, point = 6 } },
        { title = "Фазовые фокусы", englishTitle = "The Grift", progressQuest = { id = 90770, point = 4 } },
        { title = "Синий симпатяга", englishTitle = "A Blue for You", progressQuest = { id = 90769, point = 4 } },
    },
    sections = {
        { title = "Известность и пропавший груз", englishTitle = "Renown and the missing shipment", completionFlag = { id = 90663 },
            text = "Открой {zone:2371:К'ареш} через {quest:84956:Приглашение из тени} и достигни 9-го уровня известности у Концерна К'ареша. В {zone:2472:открытом Тазавеше} возьми {quest:90663:Кража нашего} у {npc:1}. На рынке тебя ждёт {npc:2}. Поговори с ним, победи его охранника и собери 10 × {item:242535:Недостающий импортный товар}. Рядом стоит {npc:8}. Погрузи на него ящики и отведи его пешком туда, где ждёт {npc:1}.",
            englishText = "Unlock {zone:2371:K'aresh} through {quest:84956:A Shadowy Invitation} and reach Renown 9 with the K'aresh Trust. In {zone:2472:outdoor Tazavesh}, take {quest:90663:Stealing What is Ours} from {npc:1:Ba'eth} {point:1}. Speak to {npc:2:Xy'dax} {point:2}, defeat his guard, and collect 10 × {item:242535:Missing Imports}. Interact with {npc:8} to load the crates, then lead him back on foot to {npc:1:Ba'eth} {point:1}." },
        { title = "День 2 · Распродажа", englishTitle = "Day 2 · Sell the goods", completionFlag = { id = 90729 },
            text = "После сброса {npc:1} даст задание {quest:90729:Все в выигрыше}. Сначала поговори с первым торговцем — это {npcID:235643:Зо'файн}. Затем купи 1 × {item:242708} и 1 × {item:242667}. Их продаёт {npc:3}. Коробку ждёт {npcID:243793:Зи'сой}, а особое печенье — {npcID:243752:Ба'кей}. Следующие покупатели — {npcID:243743:Ба'каджанай}, {npcID:243764:Коллекционер Гальзи}, {npcID:244220:Мо'тоу} и {npcID:243747:Зи'лоу}. Если у торговца нет нужного ответа, сначала поговори с остальными. После шести сделок задание примет {npc:1}.",
            englishText = "After the reset, take {quest:90729:Win-Win Situation} from {npc:1:Ba'eth} {point:1}. Talk to {npcID:235643:Zo'Fyne}, then buy 1 × {item:242708} and 1 × {item:242667} from {npc:3:Ba'kerei} {point:3}. Give the box to {npcID:243793:Xy'Sous} and the special cookie to {npcID:243752:Ba'key}. Offer the goods to {npcID:243743:Ba'kajanai}, {npcID:243764:Collector Galzi}, {npcID:244220:Mo'tow}, and {npcID:243747:Xy'low}. If a buyer lacks the dialogue option, speak with the other buyers first. Return to {npc:1:Ba'eth} {point:1} after six sales." },
        { title = "День 3 · Сделка с поваром", englishTitle = "Day 3 · The chef's deal", completionFlag = { id = 90773 },
            text = "После сброса возьми {quest:90747:Не тот лазуроцефал} у {npc:2}. Поговори с {npc:1}. Следующая цель — {npc:6}. Для {quest:90773:Мясной бизнес} добудь 12 × {item:242794:Бок пылеспина} с роющих зверей и 5 × {item:242796:Хвост илокрыла} с охотников-крыланов у экосферы «Примус». Там же собери 5 × {item:242797:Яйца живохвата} на скалах {point:5} и вернись к повару {point:6}.",
            englishText = "After the reset, take {quest:90747:The Wrong Bluecephalus} from {npc:2:Xy'dax} {point:2}. Talk to {npc:1:Ba'eth} {point:1}, then to {npc:6:Chef Xy'Zin} {point:6}. For {quest:90773:Meat My Business}, loot 12 × {item:242794:Dustback Flank} from Dustback Burrowers and 5 × {item:242796:Siltwing Tail} from Siltwing Hunters around Eco-Dome: Primus. Pick up 5 × {item:242797:Swoopwing Eggs} on the rocks nearby {point:5} and return to the chef {point:6}." },
        { title = "День 4 · Подарок", englishTitle = "Day 4 · The reward", completionFlag = { id = 90769 },
            text = "После сброса возьми {quest:90770:Фазовые фокусы} у {npc:4}. Для этого этапа нужны {item:235499:Повязки реши} из главы {quest:84910:Табика} и открытое погружение в фазу. Надень плащ. Для перехода в фазу нужен {npc:7}. Собери с земли 10 × {item:243049}. Первая цель у таверны — {npcID:242517:Осененный мраком творец судеб}. С него нужны 3 × {item:243050} и 1 × {item:243055}. Ещё две цели — {npcID:243044:Расплетенный брокер} (1 × {item:243053}) и {npcID:242525:Неприкаянный буян} (1 × {item:243054}). Сдай добычу {npc:4} и сразу выполни {quest:90769:Синий симпатяга}, чтобы получить {item:242733:Синий Барри}.",
            englishText = "After the reset, take {quest:90770:The Grift} from {npc:4:Griftah} {point:4}. This step requires {item:235499:Reshii Wraps} from {quest:84910:The Tabiqa} and unlocked Phase Diving. Equip the cloak and use the {npc:7:Phase Conduit} {point:7} to enter Untethered Space. Pick up 10 × {item:243049} from the ground. Hunt {npcID:242517:Shadowed Fateshaper} near the inn for 3 × {item:243050} and 1 × {item:243055}. Get 1 × {item:243053} from {npcID:243044:Unraveled Energy Broker} and 1 × {item:243054} from {npcID:242525:Untethered Rampager}. Return to {npc:4:Griftah} {point:4} and immediately complete {quest:90769:A Blue for You} to receive {item:242733:Blue Barry}." },
    },
}

-- https://news.blizzard.com/en-us/article/24244888/revelations-content-update-notes
-- https://www.wowhead.com/guide/midnight/harandar-rares-treasures-locations-tips-rewards
-- https://www.method.gg/guides/glowing-moths-harandar-renown-treasures-locations (moth coordinates)
-- https://www.wowhead.com/achievement=61052/dust-em-off
-- https://github.com/zarillion/handynotes-plugins/blob/7b6315dc2ac5789905bd6b4f7bdbd17a3e1b5eef/plugins/12_Midnight/zones/harandar.lua (per-moth tracking quests)
do
    local moths = {
        -- Renown 1
        { 3030, 7340, 92211 }, { 3190, 8180, 92203 }, { 3200, 6710, 92213 }, { 3260, 8480, 92212 }, { 3340, 6350, 92201 }, { 3340, 7560, 92202 }, { 3400, 4410, 92208 }, { 3610, 2640, 92197 }, { 3640, 4830, 92196 }, { 3840, 4740, 92207 },
        { 4040, 3460, 92300 }, { 4159, 2741, 92301 }, { 4170, 4010, 92230 }, { 4219, 6652, 92204 }, { 4325, 5365, 92210 }, { 4634, 2489, 92225 }, { 4760, 4690, 92231 }, { 4850, 5530, 92307 }, { 4929, 7554, 92235 }, { 4990, 2550, 92198 },
        { 5030, 6960, 92234 }, { 5040, 3360, 92232 }, { 5060, 4050, 92302 }, { 5241, 8079, 92205 }, { 5290, 5070, 92214 }, { 5380, 5910, 92229 }, { 5500, 2740, 92199 }, { 5514, 3283, 92227 }, { 5657, 4768, 92299 }, { 5950, 5440, 92206 },
        { 6000, 4301, 92305 }, { 6037, 4861, 92209 }, { 6235, 3709, 92226 }, { 6540, 2710, 92303 }, { 6630, 6280, 92200 }, { 6695, 5659, 92228 }, { 6776, 6886, 92306 }, { 6870, 3640, 92233 }, { 6903, 3120, 92304 }, { 7139, 5864, 92215 },
        -- Renown 4
        { 3081, 6367, 92248 }, { 3591, 7426, 92247 }, { 3607, 8144, 92249 }, { 3697, 4829, 92256 }, { 3911, 5510, 92266 }, { 4134, 6614, 92246 }, { 4140, 6800, 92265 }, { 4194, 3773, 92241 }, { 4218, 2228, 92259 }, { 4303, 3945, 92224 },
        { 4324, 4036, 92242 }, { 4397, 3810, 92223 }, { 4479, 3569, 92236 }, { 4688, 4856, 92243 }, { 4830, 5060, 92251 }, { 5139, 2031, 92237 }, { 5184, 7646, 92250 }, { 5446, 3887, 92255 }, { 5450, 5201, 92258 }, { 5559, 6428, 92219 },
        { 5578, 6669, 92218 }, { 5861, 3029, 92238 }, { 6031, 1775, 92222 }, { 6072, 4541, 92253 }, { 6120, 5047, 92252 }, { 6132, 3518, 92217 }, { 6143, 3710, 92244 }, { 6246, 5865, 92263 }, { 6248, 4078, 92245 }, { 6252, 4426, 92254 },
        { 6370, 4143, 92216 }, { 6403, 4867, 92262 }, { 6530, 5769, 92264 }, { 6588, 4466, 92261 }, { 6798, 1998, 92257 }, { 7142, 5861, 92221 }, { 7287, 3716, 92260 }, { 7369, 6171, 92240 }, { 7371, 6827, 92239 }, { 7399, 5724, 92220 },
        -- Renown 9
        { 2739, 7032, 92287 }, { 2883, 6691, 92312 }, { 2984, 8765, 92288 }, { 3448, 6899, 92296 }, { 3461, 4854, 92295 }, { 3463, 2422, 92285 }, { 3921, 1835, 92297 }, { 3936, 6137, 92308 }, { 4088, 5152, 92313 }, { 4106, 6735, 92314 },
        { 4318, 2734, 92278 }, { 4443, 4518, 92286 }, { 4501, 5808, 92273 }, { 4610, 7184, 92276 }, { 4724, 6610, 92267 }, { 4773, 3285, 92268 }, { 4776, 2338, 92284 }, { 4849, 2827, 92283 }, { 4855, 2623, 92293 }, { 4904, 7069, 92294 },
        { 5010, 8017, 92275 }, { 5242, 2921, 92269 }, { 5301, 5598, 92277 }, { 5400, 7303, 92274 }, { 5454, 3176, 92270 }, { 5602, 2452, 92282 }, { 5658, 5716, 92309 }, { 6251, 5375, 92311 }, { 6257, 6463, 92290 }, { 6514, 5085, 92289 },
        { 6650, 3310, 92279 }, { 6704, 4839, 92272 }, { 6825, 2778, 92281 }, { 6935, 6294, 92292 }, { 6944, 4898, 92315 }, { 7117, 3910, 92271 }, { 7173, 6745, 92291 }, { 7204, 3314, 92280 }, { 7409, 5339, 92310 }, { 7583, 5015, 92316 },
    }
    local function mothGuide(spell, required, lastGroup, rewardQuest, reward, englishReward)
        local points = {
            { map = 2413, x = .4926, y = .5434, npc = 251259, displayID = 136942, npcName = "Хранительница мотыльков Вью'там", englishNpcName = "Mothkeeper Wew'tam", boss = "Хранительница мотыльков Вью'там", englishBoss = "Mothkeeper Wew'tam", place = "Логово", englishPlace = "The Den" },
        }
        local sections = {
            { title = "Охота на мотыльков", englishTitle = "The moth hunt",
                completionFlag = { id = rewardQuest, account = true },
                text = ("Собери %d светящихся мотыльков в {zone:2413:Харандаре}. Прогресс общий для отряда. Мотыльки появляются группами по 40 на 1, 4 и 9 уровнях известности с Хара'ти. Значки на мини-карте открываются на 2, 6 и 11 уровнях."):format(required),
                englishText = ("Collect %d Glowing Moths across {zone:2413:Harandar}. Your warband shares collection progress. Three groups of 40 become collectible at Hara'ti Renown 1, 4 and 9. Their minimap icons unlock at Renown 2, 6 and 11."):format(required) },
            { title = "Хранительница мотыльков", englishTitle = "Meet the mothkeeper", completionFlag = { id = 92448, account = true },
                text = "Со 2-го уровня известности при поимке мотылька может появиться ознакомительное задание {quest:92448:Там, где танцуют пылинки}. Оно направит тебя в {zone:2576:Логово}, где тебя ждёт {npc:1}. Шкала над ней показывает, сколько мотыльков ты уже поймал.",
                englishText = "At Renown 2 or higher, catching a moth can start the introductory quest {quest:92448:Where Dust Dances}. It sends you to {npc:1} in {zone:2576:the Den}. The bar above her shows how many moths you have caught." },
        }
        local renownLevels = { 1, 4, 9 }
        for group = 1, lastGroup do
            local first = (group - 1) * 10 + 1
            local last = group * 10
            local links, flags = {}, {}
            for index = first, last do
                local coordinate = moths[index]
                flags[#flags + 1] = coordinate[3]
                points[#points + 1] = { map = 2413, x = coordinate[1] / 10000, y = coordinate[2] / 10000,
                    boss = ("Светящийся мотылёк №%d"):format(index), englishBoss = ("Glowing Moth #%d"):format(index),
                    place = "Харандар", englishPlace = "Harandar" }
                links[#links + 1] = ("{point:%d}"):format(#points)
            end
            local renown = renownLevels[math.ceil(group / 4)]
            local waypoints = table.concat(links, "\n")
            sections[#sections + 1] = {
                title = ("Известность %d · точки %d–%d"):format(renown, first, last),
                englishTitle = ("Renown %d · points %d–%d"):format(renown, first, last),
                text = waypoints, englishText = waypoints, completionAll = flags, account = true,
            }
        end
        sections[#sections + 1] = { title = "Награда Вью'там", englishTitle = "Wew'tam's reward",
            text = reward, englishText = englishReward, completionFlag = { id = rewardQuest, account = true } }
        return { spell = spell, points = points, sections = sections }
    end

    atlas.mountGuides[2161] = mothGuide(447173, 120, 12, 96510,
        "Поймай всех 120 мотыльков для достижения |cffffff00|Hachievement:61052|h[Смахнуть пыль]|h|r. В {zone:2576:Логове} тебя ждёт {npc:1}. Вернись и выполни {quest:96510:Старый светлячок}, чтобы получить {item:222988:Старый светлячок}.",
        "Catch all 120 moths for the |cffffff00|Hachievement:61052|h[Dust 'Em Off]|h|r achievement. Return to {npc:1} in {zone:2576:the Den} and complete {quest:96510:Elder Glowmite} to receive {item:222988:Elder Glowmite}.")
    atlas.mountGuides[2913] = mothGuide(1270675, 50, 8, 96502,
        "Для маунта хватит любых 50 мотыльков, например 40 из первой группы и 10 из второй. В {zone:2576:Логове} тебя ждёт {npc:1}. Вернись и выполни {quest:96502:Яркий хлороцерос}, чтобы получить {item:263580:Яркий хлороцерос}.",
        "Any 50 moths qualify, for example all 40 from the first group and 10 from the second. Return to {npc:1} in {zone:2576:the Den} and complete {quest:96502:Vivid Chloroceros} to receive {item:263580:Vivid Chloroceros}.")
end

-- https://www.wowhead.com/news/siesbarg-twelve-days-of-mounts-day-10-354209
-- https://www.wowhead.com/guide/the-war-within/azj-kahet-rares-and-treasures (Tka'ktath landing platform)
-- https://www.noob-club.ru/index.php?topic=96003.0
-- https://wow.gg/guides/siesbarg-mount-guide (waypoints and quest IDs)
atlas.mountGuides[2222] = { spell = 451489,
    points = {
        { map = 2255, x = .628, y = .666, npc = 216046, npcName = "Тка'ктат", englishNpcName = "Tka'ktath", boss = "Тка'ктат", englishBoss = "Tka'ktath", place = "Аз-Кахет", englishPlace = "Azj-Kahet" },
        { map = 2213, x = .454, y = .134, npc = 218171, npcName = "Шалба", englishNpcName = "Shalba", boss = "Шалба", englishBoss = "Shalba", place = "Город Нитей", englishPlace = "City of Threads" },
        { map = 2213, x = .442, y = .136, npc = 228200, displayID = 119984, npcName = "Зисбарг", englishNpcName = "Siesbarg", boss = "Вознесение Зисбарга", englishBoss = "Siesbarg's ascension", place = "Город Нитей", englishPlace = "City of Threads" },
    },
    progressSections = {
        { title = "Начало чего-то прекрасного", englishTitle = "The Beginning of Something Beautiful", progressQuest = { id = 83627, point = 1 } },
        { title = "Польза хитина", englishTitle = "Those Are Chitin Words", progressQuest = { id = 83719, point = 2 } },
        { title = "Животворящий яд", englishTitle = "Venom? More Like Get 'Em", progressQuest = { id = 83720, point = 2 } },
        { title = "Море нерубской крови", englishTitle = "A Small Ocean's Worth of Blood", progressQuest = { id = 83721, point = 2 } },
        { title = "Великолепное зрелище", englishTitle = "Witnessing Brilliance", progressQuest = { id = 84246, point = 2 } },
        { title = "Утешительный полет", englishTitle = "Consolation Flies", progressQuest = { id = 83722, point = 3 } },
    },
    sections = {
        { title = "Флакон Тка'ктата", englishTitle = "Tka'ktath's vial", completionFlag = { id = 83627 },
            text = "На летающей площадке над {zone:2213:Городом Нитей} появляется {npc:1}. Дождись его. О его появлении сообщает зона. Победи его и используй {item:225952:Флакон с кровью Тка'ктата}, чтобы начать {quest:83627:Начало чего-то прекрасного}. Чтобы {npc:2} принял задание, нужен 4-й уровень известности у Отрезанных Нитей.",
            englishText = "Wait for the rare {npc:1:Tka'ktath} on the floating platform above the {zone:2213:City of Threads} {point:1}. A zone-wide message announces his arrival. Defeat him and use {item:225952:Vial of Tka'ktath's Blood} to start {quest:83627:The Beginning of Something Beautiful}. You need Renown 4 with the Severed Threads to turn it in to {npc:2:Shalba} {point:2}." },
        { title = "1500 хитина", englishTitle = "1,500 chitin", completionFlag = { id = 83719 },
            text = "{npc:2} выдаёт {quest:83719:Польза хитина}. Собери 1500 × {item:225950:Нерубский хитин}. Убивай нерубов в {zone:2255:Аз-Кахете} или выбери в поиске группы Ара-Кару, Город Отголосков, в режиме с соратниками. В подземелье зачищай группы до второго босса и повторяй забег. Отнеси хитин квестодателю.",
            englishText = "Accept {quest:83719:Those Are Chitin Words} from {npc:2:Shalba} {point:2} and collect 1,500 × {item:225950:Nerubian Chitin}. Kill nerubians in {zone:2255:Azj-Kahet} or queue for Ara-Kara, City of Echoes as a Follower Dungeon. In Ara-Kara, clear the packs up to the second boss and repeat the run. Turn the chitin in to {npc:2:Shalba}." },
        { title = "1000 яда", englishTitle = "1,000 venom", completionFlag = { id = 83720 },
            text = "{npc:2} выдаёт {quest:83720:Животворящий яд}. Собери 1000 × {item:226135:Нерубский яд}. В Городе Нитей в режиме с соратниками зачищай нерубов в начале подземелья, до первого босса. Вернись с ядом к квестодателю.",
            englishText = "Accept {quest:83720:Venom? More Like Get 'Em} from {npc:2:Shalba} {point:2} and collect 1,000 × {item:226135:Nerubian Venom}. Queue for City of Threads as a Follower Dungeon and clear the nerubians at the start, up to the first boss. Bring the venom back to {npc:2:Shalba}." },
        { title = "500 крови", englishTitle = "500 blood", completionFlag = { id = 83721 },
            text = "{npc:2} выдаёт {quest:83721:Море нерубской крови}. Собери 500 × {item:226136:Кровь неруба}. Ищи вознесённых нерубов и рассекателей небес. Удобно проходить Ара-Кару с соратниками целиком, зачищая группы по пути. Отнеси кровь квестодателю.",
            englishText = "Accept {quest:83721:A Small Ocean's Worth of Blood} from {npc:2:Shalba} {point:2} and collect 500 × {item:226136:Nerubian Blood}. Target ascended nerubians and skyrazors. Full runs of Ara-Kara with followers let you clear the eligible packs along the way. Turn the blood in to {npc:2:Shalba}." },
        { title = "Вознесение Зисбарга", englishTitle = "Siesbarg's ascension", completionFlag = { id = 83722 },
            text = "Возьми {quest:84246:Великолепное зрелище} и посмотри сцену вознесения. Затем {npc:3} примет {quest:83722:Утешительный полет} и отдаст {item:224150:Зисбарг}.",
            englishText = "Accept {quest:84246:Witnessing Brilliance} and watch the ascension. Then turn in {quest:83722:Consolation Flies} to {npc:3} and claim {item:224150:Siesbarg}." },
    },
}

-- https://www.wowhead.com/quest=90474/the-legend-of-alnsharan
-- https://www.wowhead.com/item=255826/mysterious-skyshards
-- https://www.method.gg/guides/mounts/echo-of-alnsharan-mount-guide
-- https://www.noob-club.ru/index.php?topic=107143.0
atlas.mountGuides[2749] = { spell = 1260356, points = atlas.navigationPoints[2749],
    sections = {
        { title = "Легенда об Альн'ашаране", englishTitle = "The legend of Aln'sharan", completionFlag = { id = 90474 },
            text = "В Хар'куай {npc:1} выдаёт {quest:90467:Легенды о небе} и {quest:90468:Домашние хлопоты}. Если задания пока недоступны, продвинься по кампании {zone:2413:Харандара}. Пройди цепочку до {quest:90474:Легенда об Альн'ашаране}, чтобы открыть добычу осколков.",
            englishText = "Take {quest:90467:Tales of the Sky} and {quest:90468:Ugh, Chores!} from {npc:1:Kuri} in Har'kuai {point:1}. If she has no quests yet, advance the {zone:2413:Harandar} campaign. Finish the chain through {quest:90474:The Legend of Aln'sharan} to unlock skyshard drops." },
        { title = "500 осколков небес", englishTitle = "500 skyshards",
            text = "Собери 500 × {item:255826:Загадочные осколки небес}. Они выпадают с обычных и редких противников {zone:2413:Харандара}, а также внутри местных вылазок. Осколки привязаны к отряду, поэтому собранное на разных персонажах можно объединить.",
            englishText = "Collect 500 × {item:255826:Mysterious Skyshards} from regular enemies and rares in {zone:2413:Harandar} or from enemies in the zone's delves. The shards are warbound, so you can pool them across characters." },
        { title = "Подношение у озера", englishTitle = "The lake offering",
            text = "Возьми 500 × {item:255826:Загадочные осколки небес} и отправляйся к озеру в Хар'куай. Там тебя ждёт {npc:2}. Нажми появившуюся особую кнопку, чтобы бросить осколки в воду и получить благословение Альн'ашарана.",
            englishText = "Bring 500 × {item:255826:Mysterious Skyshards} to {npc:2:Kuri} at the lake in Har'kuai {point:2}. Use the extra action button to offer the shards and receive Aln'sharan's Blessing." },
        { title = "Догони Альн'ашарана", englishTitle = "Catch Aln'sharan", completionMount = 2749,
            text = "{npcID:242086:Альн'ашаран} летает вдоль границ {zone:2413:Харандара}. Подлети к нему с благословением и щёлкни по нему правой кнопкой мыши. В сумках появится {item:256424:Эхо Альн'ашарана}. Взаимодействие спешивает тебя, поэтому приготовься к падению.",
            englishText = "{npcID:242086:Aln'sharan} flies around the edge of {zone:2413:Harandar}. With the blessing active, fly close and right-click him to receive {item:256424:Echo of Aln'sharan}. The interaction dismounts you, so prepare for the fall." },
    },
}

-- https://news.blizzard.com/en-us/article/24244461/face-new-challenges-and-disrupt-ritual-sites-in-12-0-5
-- https://www.wowhead.com/guide/midnight/ritual-sites-challenges-locations-rewards (entrances and tier unlocks)
-- https://www.noob-club.ru/index.php?topic=108048.0
local brokenThroneEntrance = { map = 2437, x = .297, y = .782, boss = "Вход в Разрушенный трон", englishBoss = "Broken Throne entrance", place = "Зул'Аман", englishPlace = "Zul'Aman" }
local enterBrokenThrone = { title = "Разрушенный трон", englishTitle = "Broken Throne",
    text = "На карте {zone:2437:Зул'Амана} проверь, что активен Разрушенный трон. Найди Любопытный обелиск у входа {point:1} и выбери сложность 2 или выше. Если 2-й уровень закрыт, сначала пройди любое активное место проведения ритуалов на 1-м уровне.",
    englishText = "Check the {zone:2437:Zul'Aman} map for an active Broken Throne. Use the Curious Obelisk at the entrance {point:1} and select Tier 2 or higher. If Tier 2 is locked, complete any active Ritual Site on Tier 1 first." }

-- https://www.wowhead.com/news/reunite-mother-and-cub-in-broken-throne-ritual-site-for-new-mount-and-pet-381438
-- https://www.wowhead.com/item=257225/witherbark-warbear-harness
atlas.mountGuides[2779] = { spell = 1261362,
    points = {
        brokenThroneEntrance,
        { map = 2585, x = .558, y = .496, npc = 263355, npcName = "Пропавший медвежонок", englishNpcName = "Lost Bear Cub", boss = "Пропавший медвежонок", englishBoss = "Lost Bear Cub", place = "Разрушенный трон", englishPlace = "Broken Throne" },
        { map = 2585, x = .558, y = .388, npc = 263381, displayID = 138071, npcName = "Разозленный аманийский боевой медведь", englishNpcName = "Angry Amani Warbear", boss = "Разозленный аманийский боевой медведь", englishBoss = "Angry Amani Warbear", place = "Разрушенный трон", englishPlace = "Broken Throne" },
    },
    sections = {
        { title = "Запасись мясом", englishTitle = "Bring meat",
            text = "Возьми с собой 6 × {item:242639:Почти свинина}. Мясо можно купить на аукционе. Если в коллекции питомцев уже есть {npcID:261684:Пухляш}, хватит 5 × {item:242639:Почти свинина}.",
            englishText = "Bring 6 × {item:242639:Practically Pork}. You can buy it on the Auction House. If {npcID:261684:Chubs} is already in your pet collection, you only need 5 × {item:242639:Practically Pork}." },
        enterBrokenThrone,
        { title = "Пропавший медвежонок", englishTitle = "The lost bear cub", completionPet = 5019,
            text = "За деревом у северо-восточной лестницы прячется {npc:2}. Поговори с ним и дай 1 × {item:242639:Почти свинина}. Полученного {item:269836:Пухляш} добавь в коллекцию питомцев.",
            englishText = "Find the stealthed {npc:2:Lost Bear Cub} behind a tree by the northeastern stairs {point:2}. Talk to him and feed him 1 × {item:242639:Practically Pork}. Learn the {item:269836:Chubs} pet from your bags." },
        { title = "Медведица у куч мяса", englishTitle = "The bear at the meat piles", completionMount = 2779,
            text = "Иди на север к обглоданному мясу {point:3} и призови питомца по имени {npcID:261684:Пухляш}. Подойди к кучам. Появится {npc:3}. Одолей противника в бою, затем поговори с ним и отдай 5 × {item:242639:Почти свинина}. Ты получишь {item:257225:Упряжь боевой медведицы Сухокожих}.",
            englishText = "Head north to the chewed meat {point:3} and summon {npcID:261684:Chubs}. Approach the piles to bring out the {npc:3:Angry Amani Warbear}. Subdue her, then talk to her and hand over 5 × {item:242639:Practically Pork} to receive {item:257225:Witherbark Warbear Harness}." },
    },
}

-- https://www.wowhead.com/guide/midnight/mounts-patch-12-0-5-models-locations
-- https://www.wowhead.com/item=269828/void-corrupted-eagle-talon
atlas.mountGuides[2961] = { spell = 1286606,
    points = {
        brokenThroneEntrance,
        { map = 2585, x = .506, y = .473, npc = 263527, displayID = 143737, npcName = "Зараженный Бездной проклятый орел", englishNpcName = "Void-Corrupted Hex Eagle", boss = "Ритуальный круг", englishBoss = "Ritual circle", place = "Разрушенный трон", englishPlace = "Broken Throne" },
        { map = 2585, x = .515, y = .478, boss = "Недостающая ритуальная свеча", englishBoss = "Misplaced Ritual Candle", place = "Разрушенный трон", englishPlace = "Broken Throne" },
    },
    sections = {
        enterBrokenThrone,
        { title = "Недостающая свеча", englishTitle = "The missing candle",
            text = "Найди фиолетовый ритуальный круг с четырьмя черепами {point:2}. На одном из них нет свечи. Подбери {item:271999:Недостающая ритуальная свеча} под соседним деревом {point:3} и поставь её на пустой череп.",
            englishText = "Find the purple ritual circle with four skulls {point:2}. One is missing its candle. Pick up the {item:271999:Misplaced Ritual Candle} beneath the nearby tree {point:3} and put it on the empty skull." },
        { title = "Призыв орла", englishTitle = "Summon the eagle",
            text = "Когда на всех черепах стоят свечи, нажми на свечи в центре круга {point:2}. Появится {npc:2}. Победи его и забери {item:269828:Зараженный Бездной орлиный коготь}.",
            englishText = "Once all four skulls have candles, interact with the candles in the center {point:2}. Defeat the {npc:2:Void-Corrupted Hex Eagle} and loot {item:269828:Void-Corrupted Eagle Talon}." },
    },
}

-- https://www.wowhead.com/news/complete-max-renown-ritual-sites-for-leatherworking-void-lynx-mount-381446
-- https://www.wowhead.com/spell=1291046/rope-lynx-harness
-- https://www.wowhead.com/item=272391/pattern-rope-lynx-harness
atlas.mountGuides[2965] = { spell = 1287359,
    points = {
        brokenThroneEntrance,
        { map = 2395, x = .349, y = .654, boss = "Вход на Высоту Пронзающего Гребня", englishBoss = "Daggerspine Point entrance", place = "Леса Вечной Песни", englishPlace = "Eversong Woods" },
    },
    sections = {
        { title = "Известность ритуалов", englishTitle = "Ritual Sites Renown", completionAchievement = 62622,
            text = "Подними известность мест проведения ритуалов до 8-го уровня. Проходи активный сценарий и открывай итоговый сундук. Места чередуются между Разрушенным троном в {zone:2437:Зул'Амане} {point:1} и Высотой Пронзающего Гребня в {zone:2395:Лесах Вечной Песни} {point:2}.",
            englishText = "Reach Renown 8 with Ritual Sites by completing the active scenario and opening its final chest. The sites alternate between Broken Throne in {zone:2437:Zul'Aman} {point:1} and Daggerspine Point in {zone:2395:Eversong Woods} {point:2}." },
        { title = "Рваный поводок", englishTitle = "The broken leash",
            text = "На 8-м уровне известности ищи {item:272392:Рваный поводок рыси} в итоговом сундуке любого из двух сценариев. Поводок может выпасть даже на 1-м уровне сложности и становится персональным при получении.",
            englishText = "At Renown 8, look for the {item:272392:Broken Lynx Leash} in the final chest of either site. It can drop as early as Tier 1 and binds when picked up." },
        { title = "Выкройка или заказ", englishTitle = "Pattern or crafting order",
            text = "Если у тебя есть 90 навыка кожевничества Midnight, выучи {item:272391:Выкройка: веревочная узда рыси}. Выкройка встречается в добыче мест проведения ритуалов и продаётся на аукционе. Если рецепт уже есть у другого кожевника, отправь ремесленный заказ и вложи {item:272392:Рваный поводок рыси}.",
            englishText = "With 90 Midnight Leatherworking, learn {item:272391:Pattern: Rope Lynx Harness} from Ritual Site loot or the Auction House. If another leatherworker knows the recipe, place a crafting order and supply your {item:272392:Broken Lynx Leash}." },
        { title = "Изготовь узду", englishTitle = "Craft the harness", completionMount = 2965,
            text = "Для {item:270058:Веревочная узда рыси} нужны 1 × {item:272392:Рваный поводок рыси}, 40 × {item:236950:Частица изначальной энергии}, 1 × {item:244634:Насыщенная чешуйчатая шкура} и 2 × {item:244636:Луносветская окантовка доспеха}.",
            englishText = "The {item:270058:Rope Lynx Harness} needs 1 × {item:272392:Broken Lynx Leash}, 40 × {item:236950:Mote of Primal Energy}, 1 × {item:244634:Infused Scalewoven Hide}, and 2 × {item:244636:Sin'dorei Armor Banding}." },
    },
}
