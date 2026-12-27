<p align="center"><img src="docs/assets/logo.png" width="100" alt="Лапка PawAtlas"></p>
<h1 align="center">PawAtlas</h1>
<p align="center"><b>Русский</b> · <a href="README.en.md">English</a></p>
<p align="center">Справочник по маунтам и планнер отряда для WoW Retail (12.1.7).</p>
<p align="center"><a href="https://github.com/Zik/PawAtlas/releases/latest">📦 Скачать с GitHub</a> · <a href="https://www.curseforge.com/wow/addons/pawatlas">CurseForge</a> · <a href="https://github.com/Zik/PawAtlas/issues">🐛 Сообщить об ошибке</a></p>

## 🐾 Что умеет PawAtlas

- 🔎 **Каталог** — найди маунта по имени, боссу, предмету, ID или игровой ссылке. В настройках можно скрыть недоступных маунтов.
- 📖 **Древо коллекции** — сравни прогресс по дополнениям и узнай, каких маунтов можно получить сейчас.
- ⭐ **Фильтры** — выбери дополнение, способ получения или избранных из журнала транспорта.
- 🗺️ **Карточки маунтов** — сравни маршруты, цены у торговцев и условия получения.
- 💬 **Игровые подсказки** — наведи курсор на существо, сундук или материал, чтобы увидеть связанных маунтов и число попыток.
- 📜 **Свитки** — отмечай шаги гайда и смотри, кто из отряда уже выполнил задания.
- 🎲 **Попытки и шансы** — автоматический подсчёт, шанс выпадения и импорт совместимой истории из Rarity.
- ⚔️ **Журнал охоты** — узнай, сколько времени прошло с убийства редкого существа, мирового босса или находки отряда. Ручные записи можно редактировать.
- 📌 **Инфопанель** — закрепи цель или следи за последней попыткой через LibDataBroker.
- 📅 **Календарь** — узнай, какие события идут сейчас, сколько времени осталось и каких маунтов можно получить.
- 📋 **Планнер отряда** — составляй планы, проверяй сохранения персонажей и делись целями с друзьями.
- 🧭 **Режим похода** — держи цели плана на экране и открывай карточки маунтов одним кликом.
- 🤝 **Сравнение коллекций** — открой ссылку друга в чате и узнай, каких маунтов тебе не хватает.
- 🔔 **Уведомления** — настрой звук награды, автоматические скриншоты и напоминания о событиях.
- 🎨 **Профиль** — выбери один из восьми вариантов шапки, сохрани настройки PawAtlas и поделись ими с помощью кода.
- 🌐 **Языки** — в настройках интерфейса выбери русский, английский или автоматический выбор по языку WoW.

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

> 💡 **Первая цель.** Найди маунта, нажми **«+ В план»** и включи **«Режим похода»** в настройках. Трекер может скрываться автоматически в бою, рейдах, подземельях и на арене.

- `/paw center` — вернуть главное окно, древо коллекции и окна журнала охоты в центр экрана. Закрытые окна останутся закрытыми.
- `/paw minimap hide` и `/paw minimap show` — скрыть или вернуть лапку у миникарты.

<details>
<summary>🤝 Благодарности и ресурсы</summary>

Спасибо авторам проектов за данные, библиотеки и инструменты для PawAtlas.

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

<p align="center">
  <a href="https://boosty.to/bloodzik/donate" title="Поддержать PawAtlas на Boosty"><img src="docs/assets/boosty.png" width="42" height="42" alt="Поддержать PawAtlas на Boosty"></a>
  &nbsp;&nbsp;
  <a href="https://app.lava.top/products/0616f24b-2c12-49e4-b7fd-818a7bd06ec1/d1f4926f-e917-493b-ae14-69df1507d0af" title="Поддержать PawAtlas на lava.top"><img src="docs/assets/lava.png" width="42" height="42" alt="Поддержать PawAtlas на lava.top"></a>
</p>
