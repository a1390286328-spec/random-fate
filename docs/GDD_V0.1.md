# Random Fate — GDD V0.1

## Product direction
A seed-driven 2D turn-based RPG. The main quest follows a familiar heroic-fantasy structure, while local characters, encounters, choices and outcomes are generated from a reproducible world seed.

## V0.1 scope
- Pixel-art presentation and 640x360 logical resolution.
- Chinese (Simplified) interface.
- Hybrid procedural design: fixed progression skeleton, randomized local content.
- Classic turn-based RPG direction; this prototype focuses on exploration and event foundations.
- Three save slots.
- Windows x86_64 target, Godot 4.x / GDScript.

## Seed architecture
Named random streams derive from the world seed. NPC generation and event generation use separate streams so adding random draws to one subsystem does not reshuffle unrelated content.

## Prototype controls
- Enter: start from the displayed seed.
- R: generate a new seed on title screen.
- WASD / arrow keys: move.
- E: interact with a nearby NPC / dismiss message.
- Q: trigger a travel event.
- F1-F3: save to slots 1-3.
- F5: load slot 1.

## Next milestones
1. Replace placeholder shapes with a consistent pixel-art tileset and sprites.
2. Add an actual choice UI for NPC dialogue and event branches.
3. Implement classic turn-based combat, party, inventory and equipment.
4. Add fixed main-quest chapter milestones with seed-driven variations.
5. Add regression tests for seed reproducibility and save compatibility.
