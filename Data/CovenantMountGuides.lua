local _, atlas = ...

local function guidePoint(map, x, y, name, englishName, place, englishPlace, npc)
    return { map = map, x = x, y = y, boss = name, englishBoss = englishName,
        place = place, englishPlace = englishPlace, npc = npc,
        npcName = npc and name, englishNpcName = npc and englishName }
end

local factoryPoints = {
    guidePoint(1698, .524, .384, "Аркадия Моа", "Arkadia Moa", "Престол Примаса", "Seat of the Primus", 161909),
    guidePoint(1698, .480, .502, "Рафан", "Rathan", "Престол Примаса", "Seat of the Primus", 162222),
    guidePoint(1536, .550, .688, "Стол для сшивания поганищ", "Abominable Stitching Table", "Малдраксус", "Maldraxxus", 167042),
    guidePoint(1536, .551, .688, "Рафан", "Rathan", "Малдраксус", "Maldraxxus", 167150),
}

local constructPoints = {
    factoryPoints[1], factoryPoints[2], factoryPoints[3], factoryPoints[4],
    guidePoint(1536, .701, .408, "Жнец душ Анка", "Soul Harvester Anka", "Малдраксус", "Maldraxxus", 175510),
    guidePoint(1536, .245, .315, "Вход в Эфирное хранилище", "Etheric Vault entrance", "Малдраксус", "Maldraxxus"),
    guidePoint(1536, .535, .693, "Призыватель Жерар", "Summoner Gerard", "Малдраксус", "Maldraxxus", 161668),
}

-- https://www.wowhead.com/quest=60041
-- https://warcraft.wiki.gg/wiki/Abominable_Stitching
local unlockFactory = { title = "Открой фабрику поганищ", englishTitle = "Open the Abomination Factory",
    progressQuest = { id = 60041, name = "Кирпичик к кирпичику", englishName = "Build-A-Bomination", point = 4 },
    text = "Вступи в ковенант некролордов и открой {zone:1698:Престол Примаса}. Задание {quest:58665:Мятежные души} выдаёт {npc:2}. Пройди цепочку до сшивания первого кадавра. Когда понадобится улучшить фабрику, закажи 1-й ранг у распорядительницы {npc:1} и возьми у неё задание на активацию фабрики. Для первого кадавра используй {npc:3}.",
    englishText = "Join the Necrolords and unlock the {zone:1698:Seat of the Primus}. Start {quest:58665:Rebellious Souls} with {npc:2} and follow the chain until you stitch your first construct. When asked to upgrade the factory, research rank 1 with {npc:1} and pick up her quest to activate it. Stitch your first construct at the {npc:3}." }

-- https://www.wowhead.com/spell=338052/bonesewn-fleshroc
-- https://www.wowhead.com/guide/necrolord-covenant-abominable-stitching
atlas.mountGuides[1409] = { spell = 336041, points = factoryPoints, sections = {
    unlockFactory,
    { title = "Повысь ранг фабрики до 5", englishTitle = "Upgrade the factory to rank 5", completionGarrisonTalent = 1100,
        text = "Заказывай улучшения по очереди у распорядительницы {npc:1}. На них уходят {currency:1813:Запасенная анима} и {currency:1810:Очищенная душа}. Дождись завершения 5-го улучшения, чтобы открыть рецепт. Для создания маунта отложи ещё 3 500 × {currency:1813:Запасенная анима}.",
        englishText = "Order each upgrade in turn from {npc:1} using {currency:1813:Reservoir Anima} and {currency:1810:Redeemed Soul}. Let the rank 5 research finish to unlock the recipe. Set aside another 3,500 × {currency:1813:Reservoir Anima} for the mount itself." },
    { title = "Собери реагенты", englishTitle = "Gather the reagents",
        text = "Собери 50 × {item:178061:Податливая плоть} с существ Темных Земель или из наград фабрики. Выполняй еженедельные поручения созданных кадавров, пока у тебя не будет 5 × {item:183744:Качественные части}. Внеси аниму в хранилище обители до начала создания.",
        englishText = "Gather 50 × {item:178061:Malleable Flesh} from Shadowlands enemies or factory rewards. Complete weekly quests from your constructs until you have 5 × {item:183744:Superior Parts}. Deposit your anima into the reservoir with {npc:1} before crafting." },
    { title = "Сшей Костервятника", englishTitle = "Craft the Bonesewn Fleshroc", completionMount = 1409,
        text = "Используй {npc:3} в Малдраксусе. Выбери рецепт {spell:338052:Костервятник} и создай {item:182078:Костервятник}.",
        englishText = "Use the {npc:3} in Maldraxxus. Select {spell:338052:Bonesewn Fleshroc} and craft the {item:182078:Bonesewn Fleshroc}." },
} }

-- https://www.wowhead.com/achievement=14751/the-gangs-all-here
local stitchConstructs = { title = "Сшей всех кадавров", englishTitle = "Stitch every construct", completionAchievement = 14751,
    text = "Повышай ранг фабрики у распорядительницы {npc:1}. Чтобы сшить кадавра, используй {npc:3}. Для тел понадобятся {item:178061:Податливая плоть}, {item:183744:Качественные части} и дополнительные реагенты по рецепту. Бери еженедельные задания у уже созданных кадавров ради частей. Сверяй оставшихся кадавров с критериями {achievement:14751:Как здорово, что все мы здесь}. Для последнего понадобится фабрика 5-го ранга.",
    englishText = "Upgrade the factory with {npc:1} and craft bodies at the {npc:3} using {item:178061:Malleable Flesh}, {item:183744:Superior Parts}, and recipe-specific reagents. Complete weekly quests from the constructs you already have to earn parts. Check {achievement:14751:The Gang's All Here} for the ones you are missing. The last construct requires the rank 5 factory." }

-- Hidden construct flags 58411 / 58413 require the hide and oil, respectively.
-- https://github.com/ATTWoWAddon/AllTheThings/blob/bab4c3ddab11ddec2143d3c589b29c51c9e0c4a2/.contrib/.db/standard/06%20-%20Expansion%20Features/09%20-%20Shadowlands/01%20Covenants/Covenant%20-%20Necrolord/Sanctum%20Upgrades/Abomination%20Factory.lua
-- https://www.wowhead.com/quest=59615/every-dog-has-its-day
-- https://www.wowhead.com/quest=59747/a-lost-soul
-- https://www.wowhead.com/item=183519/necromantic-oil
local specialConstructs = { title = "Открой особые рецепты", englishTitle = "Unlock the special recipes", completionAll = { 59615, 60264, 58411, 58413 },
    text = "Для Ниины победи {npc:5} и возьми {item:184354:Ключ жнеца душ}. Открой клетку и пройди {quest:59615:Где собака зарыта}. Для Миру войди в Эфирное хранилище {point:6}, потяни за цепь во второй комнате справа и помоги пленнику по заданию {quest:59747:Заблудшая душа}. Для Накса добудь {item:183519:Некромантическое масло}, для Железного Филлипа — {item:183475:Прочная шкура}. Если рецепт ещё не появился, проверь задания у мастера на фабрике ({npc:4}).",
    englishText = "For Neena, get the {item:184354:Soul Harvester Key} from {npc:5}, unlock her cage, and do {quest:59615:Every Dog Has Its Day}. For Miru, enter the Etheric Vault {point:6}, pull the chain in the second room on the right, and help the captive in {quest:59747:A Lost Soul}. Get {item:183519:Necromantic Oil} for Naxx and the {item:183475:Indomitable Hide} for Iron Phillip. Check with {npc:4} at the factory if a recipe has yet to appear." }

-- https://www.wowhead.com/quest=61637/unity
local unity = { title = "Заверши «Множество»", englishTitle = "Complete Unity",
    progressQuest = { id = 61637, name = "Множество", englishName = "Unity", point = 4 },
    text = "После завершения 5-го улучшения вернись на фабрику к мастеру {npc:4}. Выполни {quest:61635:Измученные души} и {quest:61638:Твердое решение}. Для {quest:61637:Множество} создай {item:183717:Наручи благоденствия} и примени их к наполненному душами кадавру. Проверь зачёт последнего кадавра в {achievement:14751:Как здорово, что все мы здесь}.",
    englishText = "After the rank 5 research ends, return to {npc:4}. Complete {quest:61635:Troubled Souls} and {quest:61638:Iron Solution}. For {quest:61637:Unity}, craft the {item:183717:Bindings of Wellbeing}, and use them on the Soulfused Construct. Check the last construct off in {achievement:14751:The Gang's All Here}." }

atlas.mountGuides[1367] = { spell = 332460, points = constructPoints, sections = {
    unlockFactory, stitchConstructs, specialConstructs, unity,
    { title = "Получи таурала дома Избранных", englishTitle = "Earn the Chosen Tauralus", completionAchievement = 14751,
        text = "Заверши все критерии {achievement:14751:Как здорово, что все мы здесь}. Награда за достижение — {item:182074:Таурал дома Избранных}. Если маунт ещё не появился в коллекции, проверь сумки и почту.",
        englishText = "Complete every criterion of {achievement:14751:The Gang's All Here}. It awards the {item:182074:Chosen Tauralus}. If the mount is missing from your collection, check your bags and mailbox." },
} }

-- https://www.wowhead.com/achievement=14752/things-to-do-when-youre-dead
-- https://www.wowhead.com/achievement=14684/abominable-lives
-- https://www.wowhead.com/achievement=14748/wardrobe-makeover
-- https://www.wowhead.com/achievement=14753/its-a-wrap
atlas.mountGuides[1371] = { spell = 332467, points = constructPoints, sections = {
    unlockFactory, stitchConstructs, specialConstructs, unity,
    { title = "Выполняй поручения кадавров", englishTitle = "Finish the constructs' weekly quests", completionAchievement = 14684,
        text = "Начни брать поручения, как только на фабрике появятся первые кадавры. После еженедельного сброса возвращайся к ним за новыми заданиями. Для {achievement:14684:За жизнь поганищ} нужны конкретные задания из списка критериев, так что сверяй доступные поручения с оставшимися.",
        englishText = "Start taking quests as soon as your first constructs are ready. Return after each weekly reset for more. {achievement:14684:Abominable Lives} requires specific quests from its criteria list, so compare the available quests with the ones you still need." },
    { title = "Сшей 25 разных аксессуаров", englishTitle = "Craft 25 different accessories", completionAchievement = 14748,
        text = "Для {achievement:14748:Новый гардероб} выбери 25 разных аксессуаров из списка критериев. Для создания используй {npc:3}. У аксессуаров свои заготовки, которые можно найти в сокровищах, добыче или наградах заданий. Начни с тех, для которых у тебя уже есть заготовки.",
        englishText = "For {achievement:14748:Wardrobe Makeover}, choose 25 different accessories from its criteria list and make them at the {npc:3}. Each uses a particular base item obtained from sources such as treasures, drops, or quests. Start with the ones whose bases you already have." },
    { title = "Сдай 100 обмоток", englishTitle = "Turn in 100 wraps", completionAchievement = 14753,
        text = "Используй {npc:3} и сшей 100 × {item:178594:Усиленные анимой обмотки} из {item:173202:Пелена теней}. Сдавай их по заданию {quest:60283:Призрак войны: Визектус}. Его выдаёт {npc:7}. Для {achievement:14753:Обмотки войны} засчитываются только твои сдачи. Сверяй свой вклад по достижению.",
        englishText = "Use {item:173202:Shrouded Cloth} at the {npc:3} to make 100 × {item:178594:Anima-bound Wraps}. Turn them in through {quest:60283:Specter of War: Visectus} with {npc:7}. Only your own turn-ins count for {achievement:14753:It's a Wrap}. Check your contribution in the achievement." },
    { title = "Получи бронированного таурала", englishTitle = "Earn the Armored Chosen Tauralus", completionAchievement = 14752,
        text = "Закрой четыре поддостижения, включая {achievement:14751:Как здорово, что все мы здесь}. За {achievement:14752:Чем заняться после смерти} ты получишь {item:181820:Бронированный таурал дома Избранных}. Если его нет в коллекции, проверь сумки и почту.",
        englishText = "Finish the four sub-achievements, including {achievement:14751:The Gang's All Here}. {achievement:14752:Things To Do When You're Dead} awards the {item:181820:Armored Chosen Tauralus}. If it is missing from your collection, check your bags and mailbox." },
} }

-- https://www.wowhead.com/guide/kyrian-covenant-path-of-ascension
-- https://www.wowhead.com/achievement=14863/death-foursworn
-- https://www.wowhead.com/achievement=14861/learning-from-the-masters
local function vendorPoint(covenant)
    local v = atlas.covenantVariantVendors[covenant]
    return guidePoint(v.map, v.x, v.y, v.name, v.englishName, v.place, v.englishPlace, v.npc)
end

local points = {
    guidePoint(1707, .426, .531, "Аэфий", "Haephus", "Элизийская цитадель", "Elysian Hold", 167745),
    guidePoint(1707, .299, .388, "Дактилия", "Dactylis", "Элизийская цитадель", "Elysian Hold", 168430),
    guidePoint(1707, .282, .424, "Артемеда", "Artemede", "Элизийская цитадель", "Elysian Hold", 168427),
    vendorPoint(1), vendorPoint(2), vendorPoint(4), factoryPoints[1], factoryPoints[3],
}

local path = { title = "Открой Путь Перерождения", englishTitle = "Open the Path of Ascension",
    progressQuest = { id = 60498, name = "Прохождение испытания", englishName = "Overcoming the Trial", point = 3 },
    text = "Вступи в ковенант кирий. В Элизийской цитадели обитель улучшает {npc:1}. Открой первый ранг Пути и возьми {quest:60489:Путь Перерождения}. Пройди обучение до {quest:60498:Прохождение испытания} включительно. Воспоминания противников помогает получить {npc:2}, а за вход в колизей отвечает {npc:3}.",
    englishText = "Join the Kyrian and speak to {npc:1} in Elysian Hold. Research the first rank and take {quest:60489:The Path of Ascension}. Finish the introduction through {quest:60498:Overcoming the Trial}. Visit {npc:2} for opponent memories and {npc:3} to enter the coliseum." }

local function buyKyrian(mountID)
    return { completionMount = mountID, title = "Купи маунта в цитадели", englishTitle = "Buy the mount in Elysian Hold",
        text = "Когда достижение засчитано, вернись в Элизийскую цитадель. Маунта продаёт {npc:4} за 2 500 × {currency:1813:Запасенная анима}.",
        englishText = "Once the achievement is complete, return to Elysian Hold and buy the mount from {npc:4} for 2,500 × {currency:1813:Reservoir Anima}." }
end

-- Path of Ascension tracks a permanent flag for each opponent and difficulty.
-- https://github.com/ATTWoWAddon/AllTheThings/blob/bab4c3ddab11ddec2143d3c589b29c51c9e0c4a2/.contrib/.db/standard/06%20-%20Expansion%20Features/09%20-%20Shadowlands/01%20Covenants/Covenant%20-%20Kyrian/Sanctum%20Upgrades/Path%20of%20Ascension.lua
local function laterMemories(questID)
    return { completionStep = questID, title = "Открой следующие воспоминания", englishTitle = "Unlock the next memories",
        text = "Повысь ранг Пути до 2. Пройди первые бои и победи Калисфену в испытании Верности. Вернись к {npc:2} за заданиями {quest:61363:Безумный Мортимер}, {quest:61367:Тран'тиок} и {quest:61371:Атанос}. Пройди цепочку нужного противника и победи его на предыдущих сложностях.",
        englishText = "Upgrade the Path to rank 2. Win the opening fights and defeat Kalisthene on Loyalty. Return to {npc:2} for {quest:61363:Mad Mortimer}, {quest:61367:Thran'tiok} and {quest:61371:Athanos}. Finish the chain for the opponent you need and clear their earlier trials." }
end

atlas.mountGuides[1401] = { spell = 334408, points = points, sections = {
    path, laterMemories(61017),
    { title = "Разрушь четыре филактерии", englishTitle = "Destroy all four phylacteries", completionAchievement = 14863,
        text = "Улучши Путь до 4-го ранга. Выбери Тран'тиок и испытание Мудрости. Сначала разбей все четыре филактерии. До этого момента даже случайный урон по Тран'тиок помешает получить {achievement:14863:Четыре лика одной личины}. Избегай атак по области рядом с ней. Когда последняя филактерия разрушена, победи Тран'тиок.",
        englishText = "Upgrade the Path to rank 4 and face Thran'tiok on Wisdom. Destroy all four phylacteries first. Even incidental damage to Thran'tiok before the last one breaks prevents credit for {achievement:14863:Death Foursworn}. Avoid area attacks near her, then defeat her once all four are gone." },
    buyKyrian(1401),
} }

-- ATT maps the six Wisdom criteria to individual hidden quest flags.
local masters = { path, laterMemories(61015),
    { title = "Подготовь трёх медиумов", englishTitle = "Prepare all three soulbinds",
        text = "Открой Пелагия, Клейю и Миканикоса по кампании кирий. На 3-м ранге Пути начни испытания Мудрости с Калисфены. Для Атаноса доведи Путь до 4-го ранга. Открой {achievement:14861:Учиться у мастеров} и проверь, какие из шести побед уже засчитаны.",
        englishText = "Unlock Pelagos, Kleia and Mikanikos through the Kyrian campaign. Start Kalisthene's Wisdom trials at Path rank 3 and upgrade to rank 4 for Athanos. Open {achievement:14861:Learning from the Masters} to see which of the six wins you still need." },
}
-- Quest flags are in soulbind order, not numeric order for Athanos.
for _, boss in ipairs({ { "Калисфена", "Kalisthene", { 63093, 63094, 63095 } },
    { "Атанос", "Athanos", { 63097, 63096, 63098 } } }) do
    for i, soul in ipairs({ { "Пелагий", "Pelagos" }, { "Клейя", "Kleia" }, { "Миканикос", "Mikanikos" } }) do
        masters[#masters + 1] = {
            title = boss[1] .. " · " .. soul[1], englishTitle = boss[2] .. " · " .. soul[2],
            completionFlag = { id = boss[3][i] },
            text = ("В колизее выбери испытание Мудрости. Противник — %s, медиум — %s. После победы проверь соответствующую строку в {achievement:14861:Учиться у мастеров}."):format(boss[1], soul[1]),
            englishText = ("Enter the Trial of Wisdom against %s as %s. After winning, check this pairing in {achievement:14861:Learning from the Masters}."):format(boss[2], soul[2]),
        }
    end
end
masters[#masters + 1] = buyKyrian(1402)
atlas.mountGuides[1402] = { spell = 334409, points = points, sections = masters }

-- https://www.wowhead.com/guide/venthyr-covenant-ember-court
-- https://www.wowhead.com/guide/night-fae-covenant-queens-conservatory
-- https://www.warcraftmounts.com/expansionfeatures.php
local trials = {
    [1376] = { title = "Дай Коринфу поглотить две сферы", englishTitle = "Let Corinth absorb two orbs", completionAchievement = 14858,
        text = "На 3-м ранге Пути пройди предыдущие испытания Малодушного Коринфа и выбери Мудрость. Его воспоминание открывает задание {quest:61369:Малодушный Коринф}. Дай противнику поглотить две сферы анимы, затем победи его для {achievement:14858:Проклятие жажды}.",
        englishText = "Unlock {quest:61369:Craven Corinth} and clear his earlier trials. At Path rank 3, face him on Wisdom. Let him consume two anima orbs before defeating him for {achievement:14858:Curse of Thirst}." },
    [1392] = { title = "Победи без снаряжения медиума", englishTitle = "Win without soulbind equipment", completionAchievement = 14860,
        text = "На 3-м ранге Пути выбери доступное испытание Мудрости, например бой с Калисфеной. Перед входом оставь ячейку снаряжения медиума пустой. Экипировку персонажа снимать не нужно. Победи и проверь {achievement:14860:Ничего лишнего}.",
        englishText = "At Path rank 3, choose an unlocked Wisdom trial such as Kalisthene. Leave the soulbind equipment slot empty before entering. Keep your character's gear on. Win the fight and check {achievement:14860:Bare Necessities}." },
    [1408] = { title = "Собери три эффекта Мортимера", englishTitle = "Get all three of Mortimer's effects", completionAchievement = 14853,
        text = "Выбери Безумного Мортимера на первой сложности. Прежде чем добить его, попади под атаки каждой из трёх форм. Дождись огненной крови, заморозки и неудержимой рвоты в одном бою. Победи и проверь {achievement:14853:Все оттенки боли}.",
        englishText = "Face Mad Mortimer on Courage. Before finishing the fight, let each of his three forms hit you until you have experienced Fiery Veins, Frozen and Uncontrolled Vomiting in the same attempt. Win and check {achievement:14853:All The Colors of the Painbow}." },
    [1413] = { title = "Победи Азаруукса", englishTitle = "Defeat Azaruux", completionStep = 61024,
        text = "Победи Тран'тиок, Безумного Мортимера и Атаноса на первой сложности. Задание {quest:61373:Азаруукс, Губитель миров} выдаёт {npc:2}. Пройди предыдущие испытания Азаруукса и улучши Путь до 4-го ранга. За победу в испытании Мудрости ты получишь {item:181317:Неустрашимый темный бегун}.",
        englishText = "Defeat Thran'tiok, Mad Mortimer and Athanos on Courage. Take {quest:61373:Azaruux, the Realm Ender} from {npc:2}. Complete his earlier trials and upgrade the Path to rank 4. Defeat Azaruux on Wisdom to earn the {item:181317:Dauntless Duskrunner}." },
}

local guests = {
    [1392] = { "капитан-егерь Корейн", "леди Лунная Ягода", "Hunt-Captain Korayn", "Lady Moonberry" },
    [1408] = { "Александрос Могрейн", "баронесса Вайш", "Alexandros Mograine", "Baroness Vashj" },
    [1413] = { "полемарх Адрест", "Миканикос", "Polemarch Adrestes", "Mikanikos" },
}
local function court(guest)
    if not guest then
        return {
            { title = "Добейся превознесения при дворе", englishTitle = "Reach Exalted with the Ember Court", completionStanding = { factionID = 2445, rank = 8 },
                text = "Открой Пепельный двор в Грехопаде и пройди обучение. Проводить приёмы можно с 1-го ранга. Подбирай гостей со схожими вкусами и выполняй их просьбы во время приёма, чтобы повышать репутацию с {faction:2445:Пепельный двор}.",
                englishText = "Unlock the Ember Court in Sinfall and complete the introduction. Rank 1 lets you start hosting. Invite guests with similar tastes and handle their requests during the party to earn reputation with {faction:2445:The Ember Court}." },
            { title = "Купи грознокрыла", englishTitle = "Buy the dredwing",
                text = "Когда достигнешь превознесения, найди распорядителя приёма. {npc:5} продаёт {item:181316:Серебристый грознокрыл} за 5 000 × {currency:1813:Запасенная анима}.",
                englishText = "At Exalted, buy the {item:181316:Silvertip Dredwing} from {npc:5} for 5,000 × {currency:1813:Reservoir Anima}." },
        }
    end
    return {
        { title = "Подбери гостей Пепельного двора", englishTitle = "Choose your Ember Court guests",
            text = ("Открой Пепельный двор в Грехопаде. На 3-м ранге в третьей ячейке может появиться %s. С 4-го ранга подойдёт и другой гость в четвёртой ячейке — %s. Добейся согласия нужного гостя до начала приёма."):format(guest[1], guest[2]),
            englishText = ("Unlock the Ember Court in Sinfall. At rank 3, look for %s in the third guest slot. Rank 4 also lets you invite %s in the fourth slot. Secure the guest's RSVP before starting the party."):format(guest[3], guest[4]) },
        { title = "Открой экстравагантные дары", englishTitle = "Open the Extravagant Tribute",
            text = "Сверь предпочтения гостя и подбери угощение, развлечения и обстановку. Во время приёма выбирай события, которые приближают настроение гостя к восторгу. В конце открой его экстравагантные дары. Маунт может выпасть не с первого раза.",
            englishText = "Match refreshments, entertainment and decorations to the guest's preferences. During the party, choose events that move their mood toward Elated. Open their Extravagant Tribute at the end. The mount is a chance reward." },
    }
end

local function garden(entry)
    return {
        { title = "Подготовь четыре катализатора", englishTitle = "Prepare four catalysts",
            text = "Улучши Королевский зимний сад до 5-го ранга. Найди дикое семя, соединённое с четырьмя участками для катализаторов. Сначала посади по одному {item:176832:Зерно дикого корня} на каждом из четырёх участков. Проверь, что все четыре эффекта действуют на одно семя.",
            englishText = "Upgrade the Queen's Conservatory to rank 5. Find the wildseed linked to four catalyst plots. Plant one {item:176832:Wildseed Root Grain} in each plot first. Check that all four effects are active on the same wildseed." },
        { title = "Посади духа и дождись тайника", englishTitle = "Plant the spirit and collect the cache",
            text = ("Теперь помести в это семя {item:%d:%s} или духа того же вида более высокого качества. Дождись созревания и открой тайник. Если маунт не выпал, перед следующей посадкой снова проверь катализаторы."):format(entry.spirit, entry.spiritName),
            englishText = ("Now plant a {item:%d:%s} or a higher-quality spirit of the same type in that wildseed. Wait for it to mature and open the cache. If the mount does not drop, check the catalysts again before replanting."):format(entry.spirit, entry.englishSpiritName) },
    }
end

local stitchmasters = {
    { title = "Открой задания Штопальщиков", englishTitle = "Unlock the Stitchmasters' quests", completionStep = 60041,
        text = "Вступи в ковенант некролордов. На Престоле Примаса обитель улучшает {npc:7}. Открой 1-й ранг фабрики поганищ и пройди обучение до {quest:60041:Кирпичик к кирпичику}. Для создания кадавров используй {npc:8}.",
        englishText = "Join the Necrolords. Speak to {npc:7} in the Seat of the Primus to build the rank 1 Abomination Factory. Finish the introduction through {quest:60041:Build-A-Bomination}. Use the {npc:8} to stitch constructs." },
    { title = "Заработай превознесение и купи маунта", englishTitle = "Reach Exalted and buy the mount",
        text = "Выполняй еженедельные задания кадавров для репутации с {faction:2462:Штопальщики}. Улучшения фабрики открывают больше поручений. При превознесении маунта продаёт {npc:6} за 5 000 × {currency:1813:Запасенная анима}.",
        englishText = "Complete weekly construct quests for {faction:2462:Stitchmasters} reputation. Higher factory ranks open up more quests. At Exalted, buy the mount from {npc:6} for 5,000 × {currency:1813:Reservoir Anima}." },
}

-- Keep one stable section list for automatic and manual marks. The open
-- scroll and its data prefetch use only the selected covenant's sections.
for id, trial in pairs(trials) do
    local entry = atlas.covenantVariantSources[id]
    local kyrian = { path }
    if id == 1408 then kyrian[#kyrian + 1] = laterMemories(61364) end
    if id == 1413 then kyrian[#kyrian + 1] = laterMemories(61373) end
    kyrian[#kyrian + 1] = trial
    if entry.achievement then kyrian[#kyrian + 1] = buyKyrian() end
    local guide = { spell = entry.spell, points = points, sections = {}, byCovenant = {} }
    for covenant, sections in ipairs({ kyrian, court(guests[id]), garden(entry), stitchmasters }) do
        guide.byCovenant[covenant] = { spell = entry.spell, covenant = covenant, points = points, sections = sections }
        for _, section in ipairs(sections) do guide.sections[#guide.sections + 1] = section end
    end
    atlas.mountGuides[id] = guide
end
