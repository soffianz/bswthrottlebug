# Throttle Bug

Spec: `PRD.md`. Current phase: 4 (Hangar).
Phase 1 passed on the owner's phone (build 2 updated over build 1). Owner changes over the PRD: no time limit (a stopped ship ends after 3 s; 30 s bonus kept), launch 100 m higher, no fall damage, armour slot replaced by body cosmetics. Approved art is in `art/` (never redraw or regenerate it). No Settings button for now (owner's choice).
Saved data lives in `user://`; keep old saves loading after every change.

- Engine: Godot 4.8-stable, GDScript. Keep this version for the whole project.
- Portrait, base size 1080 x 2340.
- The owner has only a phone. Never give steps that need a PC.

## Rules
- All tuning values live in one config file: `scripts/config.gd`.
- Ride physics is deterministic: same map, drawing, vehicle and perks give the same result. Fixed 120 steps per second, custom simulation, no rigid bodies.
- Each phase needs automated tests. Run: `godot --headless --path . --import` then `godot --headless --path . -s test/run_tests.gd`.
- Never commit the signing key or its passwords.
- `.github/workflows/build-apk.yml` uses its run number as the Android version code. Renaming or replacing the workflow resets it and breaks updates.
