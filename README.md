<p align="center"><img src="docs/assets/logo.png" width="100" alt="Лапка PawAtlas"></p>
<h1 align="center">PawAtlas</h1>
<p align="center"><b>Русский</b> · <a href="README.en.md">English</a></p>
<p align="center">Справочник по маунтам и планнер отряда для WoW Retail (12.1.7).</p>
<p align="center"><a href="https://github.com/Zik/PawAtlas/releases/latest">📦 Скачать с GitHub</a> · <a href="https://www.curseforge.com/wow/addons/pawatlas">CurseForge</a> · <a href="https://github.com/Zik/PawAtlas/issues">🐛 Сообщить об ошибке</a></p>

## 🐾 Что умеет PawAtlas

- 🔎 **Каталог** — найди маунта по имени, боссу, предмету, ID или игровой ссылке.
- 📖 **Древо коллекции** — нажми на книгу слева от счётчика, чтобы сравнить прогресс по дополнениям. Сразу после Classic ищи раздел Remix с наградами Mists of Pandaria и Legion. Если заголовок последнего открытого раздела остался выше экрана, стрелка внизу вернёт к нему, а повторное нажатие — в начало списка. ЛКМ по маунту открывает карточку. Через ПКМ можно призвать изученного маунта, изменить избранное или добавить недостающего в активный план и убрать его оттуда. Раздел «Можно получить сейчас» учитывает условия покупки и показывает цену даже при нехватке валюты.
- ⭐ **Фильтры** — выбери дополнение, способ получения или избранных из журнала транспорта.
- 🗺️ **Карточки маунтов** — сравни маршруты, цены у торговцев и условия получения.
- 📜 **Свитки** — отмечай шаги гайда и смотри, кто из отряда уже выполнил задания.
- 🎲 **Попытки и шансы** — автоматический счётчик, шанс выпадения и импорт истории из Rarity.
- 📅 **Календарь** — узнай, какие события идут сейчас и каких маунтов можно получить.
- 📋 **Планнер отряда** — составляй планы, проверяй сохранения персонажей и делись целями с друзьями.
- 🧭 **Режим похода** — держи цели на экране и ставь метки WoW или TomTom.
- 🤝 **Сравнение коллекций** — открой ссылку друга в чате и узнай, каких маунтов тебе не хватает.
- 🔔 **Уведомления** — настрой звук награды, автоматические скриншоты и напоминания о событиях.
- 🎨 **Профиль** — сохрани настройки интерфейса, подсказок, режима похода, уведомлений и событий. В разделе «Интерфейс» можно отдельно выбрать масштаб окна древа, шрифт и его размер. Кнопки «Сбросить позицию» возвращают главное окно и древо в центр экрана по отдельности. Если в профиле нет настроек древа, оно получит параметры главного окна из этого профиля. Код также переносит положение трекера и уведомления. Если у получателя нет выбранного шрифта или звука, PawAtlas использует PT Sans или стандартный звук получения достижения.

## 📸 Как выглядит

![Карточка Верного пожирателя с предметом для начала цепочки и прогрессом заданий](docs/assets/catalog-ru.png)

<details>
<summary>📸 Древо коллекции, планнер отряда и настройки</summary>

![Древо коллекции с прогрессом по дополнениям и маунтами Battle for Azeroth по источникам](docs/assets/tree-ru.png)

![Планнер отряда с прогрессом по целям](docs/assets/planner-ru.png)

![Настройки шрифта, масштаба и прозрачности окна](docs/assets/settings-ru.png)

</details>

*На скриншотах показаны демонстрационные данные.*

## 📦 Установка

1. Установи PawAtlas через [CurseForge](https://www.curseforge.com/wow/addons/pawatlas) или скачай [ZIP с GitHub](https://github.com/Zik/PawAtlas/releases/latest).
2. При ручной установке распакуй папку `PawAtlas` в `World of Warcraft/_retail_/Interface/AddOns/`.
3. В игре введи `/paw` или нажми на лапку у миникарты.

Команда `/paw center` возвращает главное окно и древо коллекции в центр экрана. Скрытые окна остаются закрытыми. Скрыть лапку можно командой `/paw minimap hide`, а вернуть — `/paw minimap show`.

> 💡 **С чего начать?** Найди маунта, нажми **«+ В план»** и включи **«Режим похода»** в настройках. Трекер может сам скрываться в бою, рейдах, подземельях и на арене.

<details>
<summary>🤝 Благодарности и ресурсы</summary>

Спасибо авторам проектов, чьи данные, библиотеки и инструменты помогли PawAtlas:

- [Rarity: Collector’s Edition](https://github.com/aSnejbjerg/Rarity-Collectors-edition) — данные источников, шансов и условий учёта.
- [WoWthing](https://github.com/ThingEngineering/wowthing-data) и [Simple Armory](https://github.com/kevinclement/SimpleArmory) — данные каталога и дополнений.
- [LiteMount](https://github.com/xod-wow/LiteMount) — данные дополнения первого выпуска маунтов.
- [TrinityCore](https://github.com/TrinityCore/TrinityCore) и [Wowhead](https://www.wowhead.com/npcs) — данные об обликах NPC для портретов.
- [All The Things](https://github.com/ATTWoWAddon/AllTheThings), [HandyNotes](https://github.com/kemayo) и [HandyNotes: The War Within](https://github.com/zarillion/handynotes-plugins) — источники и координаты.
- [TomTom](https://www.curseforge.com/wow/addons/tomtom/source) — интеграция с навигационной стрелкой.
- [Ace3](https://github.com/WoWUIDev/Ace3), [LibDataBroker](https://github.com/tekkub/libdatabroker-1-1), [LibStub](https://repos.wowace.com/wow/libstub/trunk/), [CallbackHandler](https://repos.wowace.com/wow/callbackhandler/trunk/), [LibSharedMedia](https://repos.wowace.com/wow/libsharedmedia-3-0/trunk/) — встроенные библиотеки.

</details>

---

<p align="center">🐾 Удачной охоты за маунтами!</p>
