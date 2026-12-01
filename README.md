# ANONYMOUS X v1.0.0

**Modular control panel and systems for Roblox experiences (own places).**

Black & red professional GUI • Client/Server architecture • DataStore persistence • Economy, Shop, Teleport, Device Flipping & Christmas Event tools.

---

## Important Notice

This project is designed for **your own Roblox experiences**.  
It uses proper `RemoteEvents`/`RemoteFunctions`, server-side validation, `DataStoreService` and `UpdateAsync`.

- Does **not** download or execute unknown remote code.
- Does **not** promise compatibility with external executors.
- Teleports and economy actions are restricted to destinations and logic you define inside your place.

---

## Project Structure

```
ANONYMOUS-X/
├── src/
│   ├── client/
│   │   ├── Main.client.lua      → LocalScript (StarterPlayerScripts)
│   │   ├── Interface.lua        → ModuleScript (GUI)
│   │   └── Navigation.lua
│   ├── server/
│   │   ├── Main.server.lua      → Script (ServerScriptService)
│   │   ├── DataService.lua
│   │   ├── EconomyService.lua
│   │   ├── ShopService.lua
│   │   └── TeleportService.lua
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

---

## Installation (Roblox Studio)

1. Create a Folder named `ANONYMOUSX` in **ReplicatedStorage**.
2. Inside it create:
   - `Shared` (Folder)
   - `Features` (Folder)
   - `Remotes` (Folder) — will also be created automatically by the server
3. Place the **Shared** ModuleScripts (`Config`, `Modules`, `Utilities`) into `ReplicatedStorage.ANONYMOUSX.Shared`.
4. Place the **Features** ModuleScripts into `ReplicatedStorage.ANONYMOUSX.Features`.
5. Create a Folder `ANONYMOUSX` in **ServerScriptService**.
   - Put `Main.server.lua` (as Script) and the four Service ModuleScripts inside it.
6. Create a Folder `ANONYMOUSX` in **StarterPlayer > StarterPlayerScripts**.
   - Put `Main.client.lua` (as LocalScript) and `Interface.lua` + `Navigation.lua` (ModuleScripts) inside it.
7. Publish / Play. The GUI should appear. Press **M** to toggle.

### Recommended hierarchy

```
ReplicatedStorage
└── ANONYMOUSX
    ├── Shared
    │   ├── Config
    │   ├── Modules
    │   └── Utilities
    ├── Features
    │   ├── DeviceFlipping
    │   ├── ...
    └── Remotes (auto)

ServerScriptService
└── ANONYMOUSX
    ├── Main (Script)
    ├── DataService
    ├── EconomyService
    ├── ShopService
    └── TeleportService

StarterPlayer
└── StarterPlayerScripts
    └── ANONYMOUSX
        ├── Main (LocalScript)
        ├── Interface
        └── Navigation
```

---

## Features Implemented

### 1. Device Flipping
- Manual registration of devices (name, cost, sell price, quantity, buyer).
- Automatic profit & margin calculation.
- Status tracking (InStock → Sold).
- History and buyer registry.
- Server-side validation and balance update on sale.

### 2. Christmas Event
- Register boxes with **real** name + location (you supply the data).
- Register openings and rewards obtained.
- Statistics of boxes and rewards.
- **No invented locations or probabilities**.

### 3. Teleport Manager
- Configurable destinations (CFrame / Position / PlaceId).
- Server-side rate limit + confirmation flag.
- History and favorites (stored in player data).
- Only works with destinations you define.

### 4. Shop Manager
- Catalog defined on server.
- Purchase with balance check, stock check, duplicate prevention.
- Transaction log.
- All critical operations validated on server.

### 5. Statistics
- Balance, Total Earned, Total Spent, Net Profit, Operations.
- Refreshable from the Stats page.

### 6. Interface
- Black & red theme.
- Sidebar navigation.
- Responsive scaling for mobile / desktop.
- Minimize / Close.
- Drag support.
- Toast notifications.
- Smooth tweens.

### 7. Technical
- Modern Luau.
- ModuleScripts + clear client/server split.
- `pcall` / `UpdateAsync`.
- Rate limits.
- Auto-save interval + save on leave.
- No password storage.
- No remote code execution of unknown sources.

---

## Configuration

Edit `src/shared/Config.lua` for:
- Theme colors
- GUI sizes
- DataStore name
- Rate limits
- Starting balance
- Max history sizes

Edit the example catalog and destinations inside `Main.server.lua` to match your experience.

---

## Tests

Open the Command Bar in Studio and run:

```lua
local test = require(path.to.TestRunner)
test.Run()
```

Or require the TestRunner module and call `:Run()`.

---

## Version History

| Version | Date       | Notes                                      |
|---------|------------|--------------------------------------------|
| 1.0.0   | 2026-12-01 | Initial complete release                   |

---

## Compatibility Notes

| Feature                    | Roblox Studio / Live Place | External Executors |
|---------------------------|----------------------------|--------------------|
| Full GUI + DataStore      | ✅ Full                    | ❌ Not supported / not intended |
| Server validation         | ✅ Required                | N/A                |
| Teleports (own place)     | ✅                         | N/A                |
| Device / Shop / Stats     | ✅                         | N/A                |

This project is **not** designed for, and does not claim compatibility with, external script executors.

---

## Roadmap / Pending

- [ ] Full dynamic catalog UI (fetch items from server and render list)
- [ ] Graphs / visual charts for statistics
- [ ] Export history to CSV-like string
- [ ] Admin panel for managing global catalog & destinations
- [ ] More robust mobile layout variants
- [ ] Unit test suite with TestEZ (optional)

---

## License

Use freely in your own experiences.  
Do not claim the project as your own original work without modification credit.

---

**ANONYMOUS X** — Built for professional, maintainable Roblox development.
