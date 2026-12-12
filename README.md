# House Clicker (Roblox)

Click to earn coins, buy upgrades and grow your house. Then explore the shop,
talk to villagers and rebirth for studs.

## Files

- `src/server/Game.server.luau` — economy, quests, shop, villager chats, rebirths, saving.
- `src/server/World.luau` — island, village, shop building, statues, villagers and the day/night cycle.
- `src/server/Build.luau` — the player's house and the shop ornaments.
- `src/client/HouseGui.client.luau` — interface: click, upgrades, quests, shop, rebirth, sprint.
- `src/shared/Config.luau` — prices, rewards, goods and formulas.
- `default.project.json` — Rojo layout.

Rojo syncs the files into Roblox Studio: server scripts into `ServerScriptService/Server`,
the client script into `StarterPlayer/StarterPlayerScripts/Client`.

## Running on a PC (once)

1. Install git if needed:
```
winget install Git.Git
```
2. On the Desktop:
```
git clone https://github.com/xvatka24-coder/house-clicker.git clicker
```
```
cd clicker
```
```
C:\Users\sviatoslav\Desktop\rojo\rojo.exe serve
```
3. In Roblox Studio open your place and press **Rojo → Connect** (port `34872`).

To update: `git pull` inside `clicker`; connected Rojo refreshes Studio on its own.

## Game rules

- **CLICK** earns coins. Click power scales with the house level; later house levels require substantially more clicks.
- 10% crit chance, a crit pays triple.
- **UPGRADE HOUSE** buys the next level, the house grows.
- Passive income is a share of click power, boosted by the drone and the auto clicker.
- The house maxes out at level 50. It grows through level 15 and continues to scale gradually through level 50.

## Day and night

- A full cycle lasts 6 minutes: day, twilight, night.
- Clicks are worth **x1.5 during the day** and **x0.7 at night**.
- Street lamps and lanterns only light up at night.

## Sprint

- Hold **Shift** to sprint on keyboard (30 studs/s instead of 16); tap the on-screen **SPRINT** toggle on touch devices.

## Upgrades (UPGRADES button)

| Upgrade | What it does |
|---|---|
| Auto Clicker | +0.6 clicks per second per level |
| Collector Drone | +15% income per level |
| Butler | +12% click power per level |
| Gardener | plants a tree in the yard |
| Lamp Lighter | puts a lamp along the path |
| Garden Fountain | a fountain in front of the house |

## Shop (SHOP button or the village sign)

| Item | What it does |
|---|---|
| Dog | follows you around, +20% income |
| Cat | naps on the porch, +20% click power |
| Statue | yard ornament, +12% income per level |
| House Flag | flag on the roof, +10% click power per level |

Shop purchases are never lost on rebirth.

## Rebirth and studs

- The REBIRTH button unlocks at house level 10.
- A rebirth resets the house, coins and upgrades and grants studs.
- Each stud gives +10% click power and income.
- More level and more upgrades means more studs: `(level − 9) × (1 + upgrade sum × 0.12)`.

## Villagers and quests

- Six gray R6 villagers walk around the plaza, to the shop and along the lane. Walk up and press **E** to ask their name or request money: 33 coins at 75%, 44 at 50%, or 55 at 9%. Each villager allows one money attempt per player; attempts and name-talk quest progress are saved.
- Seven quest chains: clicks, house upgrades, upgrade purchases, earnings, talks, shop purchases and rebirths. Rewards are claimed by hand in the QUESTS menu or at the quest board.

## Saving

- Coins, house level, upgrades, shop goods, studs, rebirths, quests and villager money attempts live in a Roblox DataStore: autosave every 45 seconds, plus on leave and on server shutdown.
- Time away earns offline income, up to 4 hours.
- For saving to work: **File → Publish to Roblox**, then **Game Settings → Security → Enable Studio Access to API Services**.
- If the DataStore is unavailable the game still runs, but progress is not saved and a message says so.

## World

- A compact island with a stone rim and invisible walls, so nobody falls off the edge.
- The first player house sits centered just behind the plaza; later plots fill spaced rows, expanding the island boundary when needed. The plaza has a well, quest board, marble statues, four neighbour houses, a shop building, benches, lamps and extra trees around the edges.
- Village houses are solid: walls block movement, the doorway has a stop just inside, so houses cannot be entered.
- What appears on the plot as the house grows:

| Level | What appears |
|---|---|
| 1 | foundation, walls, door, windows, porch, flower beds and path |
| 3 | second storey with windows |
| 4 | chimney with smoke |
| 6 | balcony |
| 8 | garage |
| 9 | garden |
| 10 | fence with a gate and a golden roof |
| 11 | pool |
| 12 | fountain and lamps |
| 15–50 | gradual house scaling continues, with the level cap at 50 |
