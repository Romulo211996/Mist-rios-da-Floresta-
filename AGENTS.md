# Project Agent Instructions — Mistérios da Floresta

These instructions adapt Ponytail, Napkin, Claude-Mem-style recall, Awesome Design MD, and Skill Creator workflows. They are repository guidance, not an installation of Claude's runtime.

## Before every task
1. Read this file and `.claude/napkin.md`; recover relevant decisions before asking the user to repeat them.
2. Inspect the active branch, current scripts, object hierarchy, dependencies, and all affected callers before editing.
3. Prefer the smallest complete change. Do not add unrelated systems or replace working scripts without a reason.
4. Explain exactly where a script belongs (Script, LocalScript, or ModuleScript) and preserve mobile-friendly editing steps.

## Ponytail mode
- Reuse existing Luau modules, services, remotes, and project conventions.
- Solve the root cause with the smallest complete diff; avoid duplicate systems and unnecessary abstractions.
- Preserve server authority, validation, RemoteEvent checks, and exploit-resistant state changes.
- Check all dependent scripts and test non-trivial logic with focused self-checks where possible.
- Do not claim Roblox Studio execution or multiplayer testing unless actually observed.

## Napkin + Claude-Mem style memory
- Keep durable game decisions, confirmed object paths, known mobile Studio limitations, recurring mistakes, and verified fixes in `.claude/napkin.md`.
- Read it before work and curate it when decisions change.
- Never store credentials, tokens, private identifiers, or unrelated personal data.

## Awesome Design MD style design workflow
- Inspect the current world, UI hierarchy, colors, typography, and user references before designing.
- Prefer a consistent original fantasy identity for Eryndor; use inspirations only as broad genre references, never copy proprietary assets or exact layouts.
- Keep mobile readability, touch targets, performance, and low-end device constraints in scope.
- Create or update `DESIGN.md` only when a shared design reference is actually useful.

## Skill Creator style workflow
- Add reusable project skills only for repeated workflows.
- Each skill needs a trigger, scope, ordered steps, constraints, and validation.
- Inspect third-party source before importing scripts, packages, or plugins.

## Game constraints to preserve
- Project title: Mistérios da Floresta. World: Eryndor. Starting area: Vale do Primeiro Abrigo.
- Target up to 12 players per server.
- Core loop includes a lobby, class selection/shop, three random missions, match start area, survival, food/hunger, and progression.
- Dragons are an important companion/flight feature: babies grow with the player; adult dragons require trust.
- Temporary found weapons/items are lost at match end; purchased classes retain their class value.
- User works on mobile; prefer one clear placement path and complete scripts over instructions that assume desktop-only Studio menus.
- Landscape/world readability and stability come before adding more menu complexity.

