# Natcher: Ashes of the Old World

An original third-person dark-fantasy open-world RPG, targeting Android first and Windows second.

## Engine decision

**Godot 4.x, GDScript, Compatibility renderer.**

- Godot is MIT-licensed and does not require paid runtime services.
- The Compatibility renderer is a practical baseline for a broad range of Android devices.
- Gameplay systems remain modular so the renderer and platform can evolve independently.
- Unreal Engine 5 is too demanding for the Android-first target; Unity is viable but adds licensing and project/tooling overhead unnecessary for this project.

## Current milestone

The repository is being initialized. The first milestone is a playable technical foundation: third-person movement, camera, stamina, health, basic melee hit detection, simple enemy pursuit, a small settlement, and an inventory UI.

**This first pass is a greybox foundation, not final art quality or a complete vertical slice.** The next iterations must replace primitive environment meshes with licensed or original assets and add tested systems in small increments.

## Controls

- WASD: move
- Shift: sprint
- Left mouse: melee attack
- E: interact with merchant (buys one ration for 3 coins)
- I: inventory
- Right mouse: capture mouse
- Escape: release mouse

## Run

Open the repository folder in Godot 4.4 or newer and run the main scene.

## Roadmap

1. Foundation: controller, camera, input, health/stamina, combat loop.
2. First region: terrain, forest, settlement, cave, navigation and points of interest.
3. RPG systems: inventory/equipment, loot, merchants, crafting, quests, dialogue, progression.
4. Living world: schedules, factions, reputation, wildlife and encounter director.
5. Sandbox: hunting, gathering, cooking, fishing, camp, housing and regional economy.
6. Android: touch controls, scalable UI, performance budgets, device testing and signed release pipeline.

## Project rules

- No claim of tests/builds unless they have actually run.
- No fake buttons or placeholder claims of completed mechanics.
- Preserve working systems; change one subsystem at a time.
- Track third-party asset licenses in ASSETS.md.
