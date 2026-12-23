# SACRED Modular Roblox Loader

## Layout

- `main.lua` — single public entry point; fetches local project modules from the `Latest` repository and concatenates them in one Lua scope.
- `modules/core/bootstrap.lua` — existing SACRED key verification and bootstrap.
- `modules/core/game-routes.lua` — data-only GameId/PlaceId route detection using the IDs supplied by the project owner.
- `modules/core/selector.lua` — existing SACRED profile selector, now displaying the detected route.
- `modules/core/config.lua` and `modules/core/shutdown.lua` — existing configuration and cleanup.
- `modules/ui/sacred-ui.lua` — existing SACRED interface and account/key status page.
- `modules/features/arsenal-universal.lua` — shared Arsenal/Universal feature module.
- `modules/games/throw-egg.lua` and `modules/games/arsenal-universal-ui.lua` — existing game/profile modules.
- `original/SacRed.lua` — original uploaded source backup.

## Route detection

The route registry checks `game.GameId` first, then `game.PlaceId`, and displays the matched route name and source in the selector. It is metadata-only: it does not download or execute third-party scripts. To add an owned Studio module, register it locally and load it through the project's normal, reviewed module initialization path.

## Install

1. Upload the contents of this folder to the root of `sacredmod1-creator/Latest`, branch `main`.
2. Preserve all `modules/...` paths.
3. Confirm each raw file is accessible from the repository.
4. Use the entry point:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/sacredmod1-creator/Latest/refs/heads/main/main.lua"))()
```

## Notes

The existing key verification, SACRED UI, and profile choices are retained. The route registry only adds detection/display; no third-party remote script is executed. The loader must still be tested in the target environment.
