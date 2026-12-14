# Mistérios da Floresta — Napkin (project runbook)

## Project identity
- Game: Mistérios da Floresta.
- World: Eryndor. Starting region: Vale do Primeiro Abrigo.
- Original fantasy survival adventure; inspirations may guide broad structure but do not copy names, assets, or exact maps.

## Core decisions
- Target up to 12 players per server.
- Lobby supports class selection and a class shop; three random missions; a functioning match-start area; leaderboards/progression.
- Survival includes hunger and food.
- Bandages can heal or revive; match ends when all players are out.
- Dragons are central: baby dragons grow alongside the player; adult dragons require earned trust; companionship and flight matter.
- Found weapons/items are temporary and lost at match end; class purchases retain their class value.
- User builds from Android/mobile Studio. Instructions must identify exact object type and parent path.

## Current implementation notes
- `Workspace/Mapas` is the intended map folder.
- `ServerScriptService/Modules/ClassCatalog` exists as a ModuleScript in prior work.
- A map script version 2.0 replaced version 1.1 after visual flicker issues. Verify the current repo before assuming the script remains unchanged.
- User has had difficulty finding desktop-only Terrain/insert workflows in mobile Studio; avoid relying on those controls.

## Lessons
- A ModuleScript does not run by itself; it must be required by a Script or another module.
- Do not treat a successful paste as proof the game works. Verify Output and in-game behavior when possible.
- Build the landscape and stable starting area before expanding class menus and extra systems.
- Never claim a multiplayer or Studio test unless it was actually run.

## Update policy
Keep this as a curated runbook. Update only verified durable facts and remove stale notes when contradicted. Never store credentials or private account data.
