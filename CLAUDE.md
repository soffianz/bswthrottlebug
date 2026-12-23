# Throttle Bug

Spec: `PRD.md`. Current phase: 3 (Maps and scoring).
Phase 1 passed on the owner's phone (build 2 updated over build 1). Credits are shown after a run; saving and spending them is phase 4.

- Engine: Godot 4.8-stable, GDScript. Keep this version for the whole project.
- Portrait, base size 1080 x 2340.
- The owner has only a phone. Never give steps that need a PC.

## Rules
- All tuning values live in one config file: `scripts/config.gd`.
- Ride physics is deterministic: same map, drawing, vehicle and perks give the same result. Fixed 120 steps per second, custom simulation, no rigid bodies.
- Each phase needs automated tests. Run: `godot --headless --path . --import` then `godot --headless --path . -s test/run_tests.gd`.
- Never commit the signing key or its passwords.
- `.github/workflows/build-apk.yml` uses its run number as the Android version code. Renaming or replacing the workflow resets it and breaks updates.
