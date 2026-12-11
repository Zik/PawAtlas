local _, atlas = ...

local places = {
    [1533] = { "Бастион", "Bastion" },
    [1536] = { "Малдраксус", "Maldraxxus" },
    [1961] = { "Кортия", "Korthia" },
}

local function point(map, x, y, name, englishName, npc)
    return {
        map = map, x = x, y = y, place = places[map][1], englishPlace = places[map][2],
        boss = name, englishBoss = englishName, npc = npc,
        npcName = npc and name, englishNpcName = npc and englishName,
    }
end

-- https://www.wowhead.com/npc=170548/sundancer
-- https://us.support.blizzard.com/en/article/278153
-- https://www.wowhead.com/spell=332461/echo-of-dresaelus
-- https://www.wowhead.com/guide/kyrian-path-of-ascension-kalisthene-strategies-in-ascension-coliseum-11971
-- https://www.wowhead.com/news/a-look-at-changes-with-sundancer-from-hotfixes-increased-drop-rate-for-glider-320490
-- https://www.wowhead.com/news/sundancer-twelve-days-of-mounts-day-10-325410
atlas.mountGuides[1307] = {
    spell = 312765,
    points = {
        point(1533, .6004, .9397, "Древний мемориал", "Ancient Memorial"),
        point(1533, .6137, .8267, "Уступ над маршрутом скакуна", "Ledge above Sundancer's patrol"),
        point(1533, .6004, .9397, "Солнечный Танцор", "Sundancer", 170548),
    },
    sections = {
        { title = "Возьми планер и благословение", englishTitle = "Get the glider and the blessing",
            text = "Купи на аукционе {item:180445:Облачный планер}. Он одноразовый, им может воспользоваться персонаж любого ковенанта. Кирии могут сделать его сами, победив {npcID:170654:Калисфену} на сложности «Мудрость» на Пути Перерождения третьего ранга.\n\nНа юге Бастиона коснись {object:353807:Древний мемориал} {point:1}, чтобы получить {spell:332309:Благословение солнечного всадника}.",
            englishText = "Buy a {item:180445:Skystrider Glider} at the Auction House. It is consumed on use and works for any covenant. Kyrian crafters learn the recipe by defeating {npcID:170654:Kalisthene} on Wisdom at rank 3 of the Path of Ascension.\n\nIn southern Bastion, touch the {object:353807:Ancient Memorial} {point:1} to gain {spell:332309:Sunrider's Blessing}." },
        { title = "Успокой скакуна в полёте", englishTitle = "Soothe Sundancer in flight", completionAchievement = 14733,
            text = "Поднимись на уступ {point:2}. Когда внизу пройдёт {npcID:170439:Солнечный Танцор}, прыгни со скалы, раскрой {item:180445:Облачный планер} и нажми на скакуна в воздухе. Если на тебе действует {spell:332309:Благословение солнечного всадника}, в момент использования планера начнёт действовать скрытый эффект {spell:332461:Эхо Дреселия}. У тебя пять минут на весь поединок.\n\nВ седле нажимай {spell:332510:Убаюкивание}, как только кнопка доступна. Успокоившись, скакун отнесёт тебя к мемориалу.",
            englishText = "Go to the ledge {point:2}. When {npcID:170439:Sundancer} passes below, jump, deploy the {item:180445:Skystrider Glider} and click the horse in midair. If you have {spell:332309:Sunrider's Blessing}, using the glider starts the hidden {spell:332461:Echo of Dresaelus} effect. You have five minutes from then to win the duel.\n\nOnce mounted, use {spell:332510:Soothe} whenever it becomes available. The calmed horse will carry you back to the memorial." },
        { title = "Выиграй поединок", englishTitle = "Win the duel", completionCriterion = { achievement = 14307, id = 50601 },
            text = "После посадки сразу поговори со скакуном у мемориала ({npc:3}) и прими вызов. Снизь его здоровье примерно до 10%, пока на тебе действует {spell:332461:Эхо Дреселия}. При смерти эффект пропадает.\n\nПо оценке игроков, шанс получить {item:180773:Солнечный Танцор} составляет 100%, если на момент победы на тебе действует {spell:332461:Эхо Дреселия}. Если помогаешь с земли, возьми у мемориала {spell:332309:Благословение солнечного всадника} и раскрой свой {item:180445:Облачный планер} перед боем. Без личного эффекта шанс ниже.",
            englishText = "As soon as the horse lands, speak to {npc:3} at the memorial and accept the challenge. Bring the horse to about 10% health while your {spell:332461:Echo of Dresaelus} is active. The effect ends if you die.\n\nPlayers report a 100% chance of receiving {item:180773:Sundancer} if your {spell:332461:Echo of Dresaelus} is active when you win. If you are helping on the ground, take {spell:332309:Sunrider's Blessing} at the memorial and use your own {item:180445:Skystrider Glider} before the fight. Without your own Echo, the drop chance is lower." },
    },
}

-- All five vespers share one five-minute window. Achievement 14734 can retain credit across attempts.
-- https://www.wowhead.com/npc=170899/ascended-council
-- https://www.wowhead.com/object=354175/cache-of-the-ascended
atlas.mountGuides[1426] = {
    spell = 342335,
    points = {
        point(1533, .3338, .5977, "Колокол Отваги", "Vesper of Courage"),
        point(1533, .3216, .1782, "Колокол Верности", "Vesper of Loyalty"),
        point(1533, .3913, .2040, "Колокол Мудрости", "Vesper of Wisdom"),
        point(1533, .7187, .3887, "Колокол Смирения", "Vesper of Humility"),
        point(1533, .6432, .6980, "Колокол очищения", "Vesper of Purity"),
        point(1533, .5350, .8837, "Арена совета", "Council arena"),
        point(1533, .535, .887, "Тайник перерожденных", "Cache of the Ascended"),
    },
    sections = {
        { title = "Позвони в пять колоколов за пять минут", englishTitle = "Ring five vespers within five minutes",
            text = "Отсчёт начинается с первого удара. Колокола общие для всех игроков. Проще расставить по одному человеку у каждого и ударить по сигналу. Если летишь один, попробуй такой маршрут.\n\n1. {object:354097:Колокол Отваги} {point:1} — повреждённый колокол к югу от входа в Смертельную тризну.\n2. {object:354036:Колокол Верности} {point:2} — на северо-западе, среди трёх колоколов.\n3. {object:354095:Колокол Мудрости} {point:3} — на верхней площадке севернее Приюта Мудрецов.\n4. {object:354096:Колокол Смирения} {point:4} — на высокой площадке на востоке.\n5. {object:354094:Колокол очищения} {point:5} — на возвышении на юго-востоке.\n\nДля нового созыва ударьте во все пять заново. Порядок любой.",
            englishText = "The first ring starts the timer. The vespers are shared by all players. The easiest approach is to station one person at each and ring on a signal. If flying solo, try this route.\n\n1. {object:354097:Vesper of Courage} {point:1} — the damaged bell south of the Necrotic Wake entrance.\n2. {object:354036:Vesper of Loyalty} {point:2} — among three bells in the northwest.\n3. {object:354095:Vesper of Wisdom} {point:3} — on the upper platform north of Sagehaven.\n4. {object:354096:Vesper of Humility} {point:4} — on a high platform in the east.\n5. {object:354094:Vesper of Purity} {point:5} — on the raised platform in the southeast.\n\nRing all five again for each new summon. Any order works." },
        { title = "Победи совет перерождённых", englishTitle = "Defeat the Ascended Council", completionCriterion = { achievement = 14307, id = 50619 },
            text = "После объявления о созыве лети на арену на юге Бастиона {point:6}. Вступи в бой и победи чемпионов. Можно присоединиться и к совету, который созвали другие игроки.",
            englishText = "When the council is announced, fly to the arena in southern Bastion {point:6}. Join the fight and defeat the champions. You can also fight a council summoned by other players." },
        { title = "Добудь небогрива из тайника", englishTitle = "Find the skymane in the cache", completionMount = 1426,
            text = "После победы открой {object:354175:Тайник перерожденных} на арене {point:7}. В нём может оказаться {item:183741:Перерожденный небогрив}.",
            englishText = "After the fight, open the {object:354175:Cache of the Ascended} in the arena {point:7}. It has a chance to contain the {item:183741:Ascended Skymane}." },
    },
}

-- https://www.wowhead.com/npc=165146/pool-of-mixed-monstrosities
-- https://www.wowhead.com/npc=157309/violet-mistake
-- https://www.wowhead.com/item=182079/slime-covered-reins-of-the-hulking-deathroc
atlas.mountGuides[1410] = {
    spell = 336042,
    points = { point(1536, .5821, .7423, "Резервуар чудовищ", "Pool of Mixed Monstrosities", 165146) },
    sections = {
        { title = "Собери красные и синие ингредиенты", englishTitle = "Gather red and blue ingredients",
            text = "Отправляйся на юг Малдраксуса в Дом Чумы к резервуару ({npc:1}). Убивай слизней южнее него. {npcID:165027:Горящий экстракт} оставляет красное {object:334654:вязкое масло}, а {npcID:165015:Огромный сгусток слизи} — синюю {object:334653:едкую жижу}. Нажми на светящуюся лужицу и брось порцию в резервуар, подойдя к краю. Пока лужица видна, к ней можно вернуться за следующей порцией.",
            englishText = "Head to the House of Plagues in southern Maldraxxus and find the {npc:1}. Kill slimes just south of the pool. {npcID:165027:Burning Extract} leaves red {object:334654:Viscous Oil}, and {npcID:165015:Colossal Goo} leaves blue {object:334653:Mephitic Goo}. Click the glowing puddle and take the portion to the edge of the pool to throw it in. You can return to the same puddle for another portion while it lasts." },
        { title = "Смешай 30 порций", englishTitle = "Mix 30 portions",
            text = "У резервуара {point:1} проверь счётчики цветов. Для пустого резервуара принеси 15 красных и 15 синих порций. Жёлтая {object:334598:соединяемая слизь} для такого рецепта не нужна.\n\nЕсли смесь уже начата, к 30-й порции красного и синего должно быть поровну, каждого больше, чем жёлтого. Например, при 6 жёлтых доведи красный и синий до 12 каждый. Порции всех игроков складываются, поэтому сверь счёт перед последним броском.",
            englishText = "Check the color counters at the pool {point:1}. For an empty pool, bring 15 red and 15 blue portions. This recipe requires no yellow {object:334598:Miscible Ooze}.\n\nIf someone has already started the mix, aim for equal amounts of red and blue at 30 total, with each higher than yellow. With 6 yellow already in, finish with 12 red and 12 blue. Every player's portions count, so check the totals before the final delivery." },
        { title = "Победи Фиолетовую ошибку", englishTitle = "Defeat Violet Mistake", completionCriterion = { achievement = 14721, id = 48861 },
            text = "Когда из резервуара появится {npcID:157309:Фиолетовая ошибка}, вступи в бой. С неё могут выпасть {item:182079:Покрытые слизью поводья громадного некроруха}. Если добыча уже получена сегодня, следующую попытку оставь на другой день или возьми другого персонажа.",
            englishText = "Join the fight when {npcID:157309:Violet Mistake} emerges from the pool. It can drop the {item:182079:Slime-Covered Reins of the Hulking Deathroc}. If you have already looted it today, try again on another day or bring a different character." },
    },
}

-- https://www.wowhead.com/npc=179729/caretaker-kah-kay
-- https://www.wowhead.com/npc=179684/malbog
-- Trail coordinates: https://github.com/zarillion/handynotes-plugins/blob/master/plugins/09_Shadowlands/zones/korthia.lua
atlas.mountGuides[1506] = {
    spell = 354357,
    points = {
        point(1961, .6066, .2311, "Смотритель Ка'кэй", "Caretaker Kah-Kay", 179729),
        point(1961, .5832, .2193, "Начало следа", "Start of the trail"),
        point(1961, .5737, .2692, "Поворот на юг", "Southern turn"),
        point(1961, .5406, .2809, "След к западу", "Westbound tracks"),
        point(1961, .4831, .2755, "Последний поворот", "Final turn"),
        point(1961, .4427, .2940, "Останки плоти", "Fleshy Remains"),
        point(1961, .4535, .3034, "Малбог", "Malbog", 179684),
    },
    sections = {
        { title = "Возьми след в Приюте Хранителя", englishTitle = "Pick up the trail in Keeper's Respite",
            text = "В Приюте Хранителя заговори со смотрителем ({npc:1}), когда у стойл появится звезда редкого события. Согласись выследить хищника. Вместе с тобой пойдёт {npcID:179702:Ка-Миша}, и на земле появятся фиолетовые следы.",
            englishText = "In Keeper's Respite, speak to {npc:1} when the rare-event star appears by the stables. Agree to track the predator. {npcID:179702:Kah-Bear} joins you and purple tracks appear on the ground." },
        { title = "Пройди по следам до останков", englishTitle = "Follow the tracks to the remains",
            text = "Иди по фиолетовым отпечаткам, чтобы зверёк не потерял след. Первые ведут на запад {point:2}, затем на юг {point:3}. Дальше след ведёт на запад через {point:4} и {point:5}. У груды костей нажми на {object:369181:Останки плоти} {point:6}, чтобы выманить Малбога.",
            englishText = "Follow the purple prints to keep your companion on the scent. The trail starts west {point:2}, turns south {point:3}, then leads west through {point:4} and {point:5}. Click the {object:369181:Fleshy Remains} by the bones {point:6} to lure Malbog out." },
        { title = "Победи Малбога", englishTitle = "Defeat Malbog", completionCriterion = { achievement = 15107, id = 52283 },
            text = "Рядом с останками появляется {npc:7}. Вступи в бой и проверь добычу. {item:186645:Багровый кристаллошкур} выпадает случайно. Если другой игрок уже выманил Малбога, можешь сразу присоединиться к бою.",
            englishText = "{npc:7} appears near the remains. Join the fight for a chance at the {item:186645:Crimson Shardhide}. You can head straight to the fight if another player has already lured Malbog out." },
    },
}

-- https://www.wowhead.com/npc=180009/alluring-drum
-- https://warcraft.wiki.gg/wiki/Escaped_Wilderling
-- https://www.wowhead.com/item=187281/wilderling-saddle
-- https://www.wowhead.com/quest=64528/wilderling-saddle
atlas.mountGuides[1487] = {
    spell = 353859,
    points = {
        point(1961, .3318, .3938, "Манящий барабан", "Alluring Drum", 180009),
        point(1961, .606, .210, "Релдорн", "Reldorn", 180340),
    },
    sections = {
        { title = "Примани чащобника барабаном", englishTitle = "Lure the wilderling with the drum",
            text = "Для получения седла выбери персонажа с действующим ковенантом ночного народца. Когда в Кортии появится сообщение о рёве чащобника, отправляйся в лагерь на северо-западе и ударь в {npc:1}. Запустить событие может участник ночного народца. Если его уже начал кто-то другой, присоединись к бою.",
            englishText = "To earn the saddle, play a character whose active covenant is the Night Fae. When the wilderling's roar is announced in Korthia, go to the camp in the northwest and play the {npc:1}. A Night Fae player can start the event. If someone has already started it, join the fight." },
        { title = "Заверши событие чащобника", englishTitle = "Complete the wilderling event", completionCriterion = { achievement = 15107, id = 52298 },
            text = "Снизь здоровье {npcID:180014:Сбежавший чащобник} примерно до 20%, затем нажми на него, чтобы оседлать. В полёте жми {spell:356151:Крепкая хватка} в момент рывка. Когда шкала приручения заполнится, чащобник вернётся в лагерь. У персонажа ночного народца есть шанс отдельно получить {item:187281:Седло чащобника}.",
            englishText = "Bring the {npcID:180014:Escaped Wilderling} to about 20% health, then click it to mount up. In flight, press {spell:356151:Hold Tight} when it surges forward. Once the taming bar fills, the wilderling returns to camp. Night Fae players have a separate chance to receive the {item:187281:Wilderling Saddle}." },
        { title = "Отнеси седло Релдорну", englishTitle = "Deliver the saddle to Reldorn", completionFlag = { id = 64528, point = 2 },
            text = "{item:187281:Седло чащобника} начинает задание {quest:64528:Седло чащобника}. В Приюте Хранителя тебя ждёт {npc:2}. Отдай ему седло, и ты гарантированно получишь {item:186492:Упряжь летнего чащобника}.",
            englishText = "The {item:187281:Wilderling Saddle} starts the {quest:64528:Wilderling Saddle} quest. Turn it in to {npc:2} at Keeper's Respite for the guaranteed {item:186492:Summer Wilderling Harness}." },
    },
}
