# ANONYMOUS X v1.0.1

**Modular control panel and systems for Roblox experiences (own places).**

Black & red professional GUI • Client/Server architecture • DataStore persistence • Economy, Shop, Teleport, Device Flipping & Christmas Event tools.

---

## Important Notice

This project is designed for **your own Roblox experiences**.  
It uses proper `RemoteFunctions`, server-side validation, `DataStoreService` and `UpdateAsync`.

- Does **not** download or execute unknown remote code.
- Does **not** promise compatibility with external executors.
- Teleports and economy actions are restricted to destinations and logic you define inside your place.

---

## Current File Structure (as in repository)

```
ANONYMOUS-X/
├── src/
│   ├── client/
│   │   ├── Main.client.lua      → LocalScript (StarterPlayerScripts)
│   │   ├── Interface.lua        → ModuleScript (full GUI)
│   │   └── Navigation.lua
│   ├── server/
│   │   ├── Main.server.lua      → Script (ServerScriptService) — **main logic**
│   │   └── DataService.lua      → ModuleScript (optional/reference)
│   ├── shared/
│   │   ├── Config.lua
│   │   ├── Modules.lua
│   │   └── Utilities.lua
│   └── features/
│       ├── DeviceFlipping.lua
│       ├── ChristmasEvent.lua
│       ├── TeleportManager.lua
│       ├── ShopManager.lua
│       └── Statistics.lua
├── tests/
│   └── TestRunner.lua
└── README.md
```

> **Note:** All critical economy, shop, teleport, device and Christmas logic currently lives in `Main.server.lua` so the project works immediately. The separate service modules are kept for future modularization.

---

## Installation (Roblox Studio) — matches current files

1. Create Folder `ANONYMOUSX` in **ReplicatedStorage**.
2. Inside it create folders: `Shared`, `Features` (Remotes is created automatically by the server).
3. Place ModuleScripts from `src/shared/` into `ReplicatedStorage.ANONYMOUSX.Shared`.
4. Place ModuleScripts from `src/features/` into `ReplicatedStorage.ANONYMOUSX.Features`.
5. Create Folder `ANONYMOUSX` in **ServerScriptService**.
   - Place `Main.server.lua` as a **Script** inside it.
   - (Optional) place `DataService.lua` as ModuleScript.
6. Create Folder `ANONYMOUSX` in **StarterPlayer > StarterPlayerScripts**.
   - Place `Main.client.lua` as **LocalScript**.
   - Place `Interface.lua` and `Navigation.lua` as **ModuleScripts**.
7. Edit `SHOP_CATALOG` and `DESTINATIONS` inside `Main.server.lua` to match your experience.
8. Play. Press **M** to toggle the panel.

### Hierarchy

```
ReplicatedStorage
└── ANONYMOUSX
    ├── Shared (Config, Modules, Utilities)
    ├── Features (...)
    └── Remotes (auto-created)

ServerScriptService
└── ANONYMOUSX
    └── Main (Script)          ← required

StarterPlayer
└── StarterPlayerScripts
    └── ANONYMOUSX
        ├── Main (LocalScript)  ← required
        ├── Interface           ← required
        └── Navigation
```

---

## Features (v1.0.1)

### Device Flipping
- Register device → **cost is deducted immediately** from balance + TotalSpent.
- Sell → **full sell price is credited** as income (TotalEarned) + profit is tracked.
- Margin & profit calculated automatically.
- History of sales.

### Shop Manager
- Server catalog with stock.
- Balance + stock checks.
- **Items delivered to player Inventory** on purchase.
- Strong anti-duplicate (pending lock + recent transaction window).
- Transaction log.

### Christmas Event
- Register boxes with real name + location (you supply the data).
- Register openings and rewards.
- No invented locations or probabilities.

### Teleport Manager
- Only destinations defined on the server.
- Rate limit + optional confirmation.
- History stored in player data.

### Statistics
- Balance, Total Earned, Total Spent, Net Profit, Operations, Devices, Boxes, Rewards, Inventory count.

### Interface
- Black & red theme, sidebar, responsive mobile layout, drag (mouse + touch), toast notifications, minimize/close.

### Technical
- `UpdateAsync`, rate limits, `pcall`.
- **BindToClose** + auto-save every 60s + save on leave.
- If DataStore **load fails**, the server uses session defaults and **refuses to overwrite** the store (protects existing data).
- No passwords, no remote code execution of unknown sources.

---

## Version History

| Version | Date       | Notes |
|---------|------------|-------|
| 1.0.0   | 2026-12-01 | Initial release |
| 1.0.1   | 2026-12-01 | Interface.lua added; Device cost deduction + real sell income; Shop inventory; anti-duplicate; DataStore load-fail protection; BindToClose |

---

## Compatibility

| Feature               | Roblox Studio / Live Place | External Executors |
|-----------------------|----------------------------|--------------------|
| Full GUI + DataStore  | ✅ Full                     | ❌ Not supported / not intended |
| Server validation     | ✅ Required                 | N/A |

This project does **not** claim or support compatibility with external script executors.

---

## Pending / Roadmap

- [ ] Split remaining logic from Main.server into dedicated services while keeping current behavior
- [ ] Inventory UI page
- [ ] Graphs for statistics
- [ ] Admin panel for catalog & destinations
- [ ] Integration test suite runnable from Studio

---

**ANONYMOUS X** — Built for professional, maintainable Roblox development.
