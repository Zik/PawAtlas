<p align="center"><img src="docs/assets/logo.png" width="100" alt="PawAtlas paw logo"></p>
<h1 align="center">PawAtlas</h1>
<p align="center"><a href="README.md">Русский</a> · <b>English</b></p>
<p align="center">Your mount collection guide and farming planner for WoW Retail (12.1.7).</p>
<p align="center"><a href="https://github.com/Zik/PawAtlas/releases/latest">📦 Download from GitHub</a> · <a href="https://www.curseforge.com/wow/addons/pawatlas">CurseForge</a> · <a href="https://github.com/Zik/PawAtlas/issues">🐛 Report an issue</a></p>

## 🐾 Your mount-hunting companion

- 🔎 **Catalog** — search by mount, boss, or location. Filter by expansion or any of ten acquisition methods. Sort by name, collection status, drop chance per attempt, or cumulative chance across recorded attempts.
- 🗺️ **Mount cards** — switch routes and waypoints, check vendor prices and requirements, and see quest and achievement progress. A clock shows the estimated respawn time for rares with a known interval.
- 🎲 **Attempts & chances** — see drop chances, count attempts, and track items as you collect them. Import your farming history from Rarity. Shift-click the counter to insert the link and attempt count into your active chat box. Press Enter to send.
- 📋 **Warband planner** — create goal lists, check each character’s lockouts, and share plans with friends.
- 🧭 **Expedition mode** — track your goals in a standalone window and set WoW or TomTom waypoints. The broker bar shows stats for the mount from the latest credited attempt or completed condition across the catalog. Hover over the bar to see the mount’s name. Open your plan from the bar to select a target manually. Drag the corner to resize either window. Both windows share their size, lock, and background opacity settings.
- 🤝 **Collection comparison** — open a player's chat link to see which of their mounts you own and which you're missing.
- 🔔 **Settings** — loot notifications, event reminders, fonts, tooltips, and window scale.

## 📸 Take a look

![Loyal Gorger mount card showing the questline starter item and quest progress](docs/assets/catalog-en.png)

<details>
<summary>📸 Warband planner and settings</summary>

![Plan goals and their availability across the warband](docs/assets/planner-en.png)

![Font, window scale, and transparency settings](docs/assets/settings-en.png)

</details>

*Screenshots use demo data.*

## 📦 Installation

1. Download **PawAtlas-X.Y.Z.zip** from the [latest release](https://github.com/Zik/PawAtlas/releases/latest).
2. Extract the **PawAtlas** folder into `World of Warcraft/_retail_/Interface/AddOns/`.
3. Enable the addon and type **/paw**, or click the minimap paw.

## 🖱️ Quick controls

| Action | Where |
| --- | --- |
| Open the atlas | `/paw`, `/pawatlas`, or PawAtlas in the minimap addon menu |
| Center the window | Right-click the PawAtlas minimap icon. If the window is closed, it opens in the center |
| Import attempts from Rarity | Settings → Integrations → Import from Rarity. Review the before and after values, then select Confirm import |
| Enable the tracker | Settings → Expedition mode |
| Show mounts when hovering over an enemy or item | Settings → In-game tooltips. Enable “Active plan only” to show just that plan’s targets |
| Hide or show a character in the Warband planner | Settings → Statistics → eye icon next to the character |
| Choose event reminders | Settings → Events. Select holidays, world bosses, individual Timewalking expansions, and Turbulent Timeways. Hover over an event to see its mounts |
| Find mounts from active events | Hover over the calendar to the left of PawAtlas to see active events. Click to filter the catalog, and click again to clear the event filter |
| See an active holiday | Hover over the clock on a mount card. For anniversary rewards, click the clock to switch sources. Adding the anniversary source to a plan keeps it there until the holiday ends |
| Open a reward from its notification | Left-click to open the mount card. For an egg with multiple mounts, the catalog lists them all, including collected ones. Right-click to dismiss |
| Open a mount guide | Click the scroll on the mount card. The guide opens at the first unfinished step. Left-click a step heading to expand it. Right-click to mark or unmark it for your Warband. Change the guide font size in Interface settings. Minimize the guide, drag its title to move it, or drag the lower-right corner to resize it |
| Share in chat | Open chat and hover over an item, quest, or achievement. When the hint appears at the bottom of the window, Shift-click to insert the link and press Enter to send |
| Enable automatic guide checkmarks | In Settings → In-game tooltips, enable “Automatic guide checkmarks”. PawAtlas remembers steps confirmed by the game for your Warband. Green checkmarks are automatic, gold ones are manual. Hover over a checkmark to see how the step was marked. Manual marks take priority. Right-click a step and choose “Clear manual mark” to use its automatic status again. |
| Check Covenant Sanctum upgrades | Each segment marks a rank toward the upgrade this character needs. A dash means the rank is unknown. For mounts with four Covenant routes, the card and guide follow the selected route |
| Check quest progress | Click the progress counter in the Quest panel. The game marks completed quests automatically. Hover over a quest for its tooltip or click to mark its starting location |
| See anniversary attempts | On the Loot tab, use the arrows beside Tanaris when multiple bosses drop the mount. The counter and progress bar show attempts for the selected mount and boss |
| View Warband quest progress | In Settings → In-game tooltips, enable “Show Warband quest progress” and log in with the characters you want to track. A check marks personal completion. A campfire marks Warband completion. Hover over either icon to see known names, or over the counter to see who is furthest along. Hiding a character removes their name from both lists. Their personal counter still works when you play them. |
| Track Reins of the Quantum Courser | Search for the reins by name. All 16 cards share one counter for Mythic Deios kills and end-of-run chest openings while Murozond’s Rise is in the keystone rotation. The count carries over when the reins drop and stops after you collect all 16 mounts |
| Check Mythic+ chest attempts | Each dungeon or wing in rotation gets a Cache tab named for its location. A cache that drops the mount shares its counter with the dungeon boss. The Murozond’s Rise cache shares the reins counter with Deios |
| Rename or delete a plan you created or imported | Open the plan list and right-click the plan name |
| Reorder plans | Drag a plan up or down in the list. “Personal plan” always comes first |
| Share a plan or import one from a code | Share icon in the planner |
| Restore a removed target to its previous position | Click Undo within 5 seconds of removal |
| Share your collection | Open chat (including WIM whispers), then Shift + left-click the collection count |
| Use the broker counter | Left-click: target · Right-click: atlas · Shift + left-click: tracker |

> 💡 To view a shared collection, both players must be online with PawAtlas. Each character’s lockouts update when you log in on that character. The cumulative drop chance is an estimate.

<details>
<summary>🤝 Credits & resources</summary>

Thanks to the authors of the projects whose data, libraries, and tools helped make PawAtlas:

- [Rarity: Collector’s Edition](https://github.com/aSnejbjerg/Rarity-Collectors-edition) — source data, drop chances, and tracking conditions.
- [WoWthing](https://github.com/ThingEngineering/wowthing-data) and [Simple Armory](https://github.com/kevinclement/SimpleArmory) — catalog and expansion data.
- [LiteMount](https://github.com/xod-wow/LiteMount) — mount expansion metadata.
- [TrinityCore](https://github.com/TrinityCore/TrinityCore) and [Wowhead](https://www.wowhead.com/npcs) — creature display data for NPC portraits.
- [All The Things](https://github.com/ATTWoWAddon/AllTheThings), [HandyNotes](https://github.com/kemayo) and [HandyNotes: The War Within](https://github.com/zarillion/handynotes-plugins) — sources and coordinates.
- [TomTom](https://www.curseforge.com/wow/addons/tomtom/source) — navigation arrow integration.
- [Ace3](https://github.com/WoWUIDev/Ace3), [LibDataBroker](https://github.com/tekkub/libdatabroker-1-1), [LibStub](https://repos.wowace.com/wow/libstub/trunk/), [CallbackHandler](https://repos.wowace.com/wow/callbackhandler/trunk/), [LibSharedMedia](https://repos.wowace.com/wow/libsharedmedia-3-0/trunk/) — bundled libraries.

</details>

---

<p align="center">🐾 Happy mount hunting!</p>
