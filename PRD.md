# Throttle Bug PRD

Throttle Bug is a portrait Android game where you draw a neon track, launch a small spaceship and watch it chase a high score for up to 30 seconds. Points become credits, and credits buy perks, vehicles and cosmetics. Version 1 is a private APK for friends, built in Godot 4 entirely from a phone.

## How a run works

The skill is in the drawing and the loadout. Once the ship launches, the player only watches.

1. **Get a map.** The game generates a random layout of obstacles and pickups.
2. **Draw.** The player draws the track around them, with no time limit and no ink limit.
3. **Equip.** The player picks a vehicle and its perks.
4. **Launch.** The ship rides for up to 30 seconds with no player input.
5. **Score.** The results screen shows the points breakdown and credits earned.
6. **Go again.** Retry the same map with the drawing kept and editable, or roll a new map.

A run ends at 30 seconds or on a crash, whichever comes first. A crash is any of these:

- Hitting an obstacle
- The nose or cockpit touching the track
- Landing harder than the ship’s armour allows
- Falling below the map floor

A stuck ship does not end the run, so the ride screen has an **End run** button. Points already earned are always kept.

## Drawing and camera

The game is portrait only, so zoom does the work a wide screen would normally do.

| Input | Action |
| --- | --- |
| One finger | Draw, or erase when the eraser is selected |
| Two fingers | Pan and pinch to zoom |
| Pencil, straight line, eraser | Drawing tools |
| Undo, redo, clear | Edit controls; clear asks for confirmation |
| Fit map | Zooms out to show the whole layout |
| Test from here | Previews the ride from a chosen point, with no score |

- There is one line type: normal track.
- Starting a two-finger gesture cancels any stroke in progress, so zooming never leaves stray marks.
- Drawn lines are smoothed lightly, and line ends snap together when close.
- Drawings save automatically, so closing the app loses nothing.

During the ride, the camera follows the ship and keeps it in the upper-left third, leaving room to see the track ahead and below. It zooms out as speed or altitude rises and eases back in on landing. Pinching during the ride overrides the zoom until the run ends.

## Map and physics

Every map comes from a seed number, so a retry gives exactly the same layout.

| Object | Behaviour | Effect |
| --- | --- | --- |
| Firewall block | Fixed and solid | Crash on contact |
| Patrol drone | Moves on a fixed, visible path | Crash on contact |
| EMP cloud | Fixed area | Slows the ship while inside |
| Data shard | Floating pickup | Bonus points |

Map generation follows three rules:

- Nothing spawns within 30 m of the launch point.
- Obstacles always leave a gap wide enough for the largest vehicle.
- At least a third of shards sit off the easy route, near obstacles or high up.

**The same map, drawing, vehicle and perks must always give the same result.** Otherwise a retry is luck, not improvement. The ride therefore uses a small custom physics simulation at a fixed 120 steps per second, not Godot’s general-purpose rigid bodies.

- Gravity and the slope of the track drive the ship. It coasts on flat ground and slows gradually.
- In the air, the ship keeps the spin it had when it left the track. A curved lip makes it flip.
- Weight has no natural effect on falling speed, so armour works through acceleration and landing strength.

## Scoring

A giant downhill ramp is allowed, but a varied run should beat it. All values below are starting points for tuning.

| Action | Points | Group |
| --- | --- | --- |
| Distance | 1 per metre up to 500 m, then 0.25 per metre | Flight |
| Time survived | 10 per second while moving | Flight |
| Reaching 30 seconds, still moving | 200 | Flight |
| Big air (over 1 second) | 20 per second of airtime | Trick |
| Full flip | 100 | Trick |
| Near miss with an obstacle | 25 | Trick |
| Data shard | 50 | Trick |

- **Safe landings only:** big air and flips count only if the ship lands without crashing.
- **Repeats fade:** each repeat of big air, a flip or a near miss earns 20% less than the last. Shards do not fade.
- **Variety bonus:** the trick subtotal is multiplied by the number of different trick types in the run. Two types give ×1.25, three give ×1.5 and all four give ×2.
- **Credits:** 1 credit per 10 points, rounded down.

**Worked example.** A full 30-second run covers 600 m, with airtime of 3 seconds then 2 seconds, two flips, one near miss and three shards.

| Part | Working | Points |
| --- | --- | --- |
| Flight | 525 distance + 300 time + 200 finish | 1,025 |
| Tricks | (92 air + 180 flips + 25 near miss + 150 shards) × 2 | 894 |
| **Total** |  | **1,919 (191 credits)** |

A plain ramp ridden at the basic ship’s top speed for 30 seconds covers 1,200 m and scores 1,175.

## Ships and upgrades

Perks change how the ship rides. Vehicles and cosmetics only change how it looks, so every vehicle shares the same hitbox and handling in version 1.

### Perks

The ship has three slots, with one part in each. Every part except the thrusters has a trade-off.

| Slot | Part | Effect | Credits |
| --- | --- | --- | --- |
| Thrusters | Stock | Top speed 40 m/s | Free |
| Thrusters | Pulse | Top speed 44 m/s, faster launch | 300 |
| Thrusters | Ion | Top speed 48 m/s, fastest launch | 900 |
| Armour | Standard | Normal acceleration and landing strength | Free |
| Armour | Light | 10% more acceleration, breaks on softer landings | 300 |
| Armour | Heavy | 10% less acceleration, survives much harder landings | 900 |
| Wings | None | No change | Free |
| Wings | Stub | 10% less gravity in the air, 3% lower top speed | 300 |
| Wings | Glider | 20% less gravity in the air, 6% lower top speed | 900 |

### Vehicles and cosmetics

| Item | Options | Credits |
| --- | --- | --- |
| Scout ship | Basic starter | Free |
| Hoverbike | New vehicle | 1,500 |
| Cargo hauler | New vehicle | 2,500 |
| Beetle | New vehicle, the bug in Throttle Bug | 4,000 |
| Neon colours | 6 | 150 each |
| Engine trails | 4 | 300 each |
| Track glow styles | 3 | 400 each |

Unlocking everything costs 14,900 credits, or about 78 runs like the worked example. The first perk should be affordable within two to four runs.

## Look and sound

Bright glowing lines sit over a dimmed, illustrated cyberpunk city. ChatGPT makes the pictures. Code draws the track, trails, glow and interface, because those move and change colour.

| Asset | Quantity | Format |
| --- | --- | --- |
| City background, in far, middle and near layers | 3 | Wide PNG; middle and near layers transparent |
| Vehicles, side view facing right | 4 | Transparent PNG, light grey so the game can tint them |
| Obstacles and data shard | 4 | Transparent PNG |
| Perk icons | 6 | Square transparent PNG |
| App icon and title art | 2 | Square PNG and portrait PNG |

- Backgrounds are dimmed in the game, not in the artwork, so brightness stays adjustable.
- ChatGPT rarely makes perfectly seamless images, so Claude Code should blend or mirror the edges.
- Generate all four vehicles in one chat, using the first as the reference, to keep the style consistent.

Paste-ready prompts:

```text
BACKGROUND
Wide side-scrolling game background, futuristic cyberpunk city at night,
illustrated style, layered towers, haze, magenta and cyan signage with no
readable text, low contrast, no characters, no vehicles, empty lower third.

VEHICLE
2D game sprite, small futuristic scout spaceship, strict side view facing
right, light grey body with dark panel lines, simple bold silhouette readable
at small size, no glow, no text, no shadow, transparent background.

OBSTACLE
2D game sprite, cyberpunk security drone, strict side view, dark metal with
one red light, simple bold silhouette, no text, transparent background.
```

Sound for version 1 is one looping synthwave track and about eight effects: draw, launch, land, flip, shard, near miss, crash and unlock. Music and effects have separate mute buttons.

## Tools and phone-only build

Godot 4 is the engine. It is free, handles 2D well and stores scenes and scripts as text that Claude Code can edit. No PC is needed, because the code is written and the APK is built in the cloud.

| Tool | Job |
| --- | --- |
| Godot 4, latest stable, with GDScript | Game engine; keep one version for the whole project |
| Claude app, Code tab | Runs Claude Code in the cloud, [including from a phone](https://code.claude.com/docs/en/mobile) |
| GitHub, private repository | Stores the project and its history |
| GitHub Actions | Builds the APK after each approved change |
| ChatGPT | Artwork |
| jsfxr | Sound effects, made in the browser |
| Godot Android editor with GABE | Backup route: [builds APKs on the phone itself](https://godotengine.org/article/gabe-stable-release/) |

The working loop from the phone:

1. Describe a change to Claude Code in the Claude app.
2. Claude Code edits the project, runs its tests and pushes a branch to GitHub.
3. Approve the change, and GitHub Actions builds the APK.
4. Download the APK from GitHub and install it over the previous version.
5. Play it, then report what feels wrong.

**Keep one signing key for the life of the game.** Android refuses an update signed with a different key, so players would have to uninstall and lose their progress. Store the key in GitHub’s encrypted secrets, with a backup somewhere private.

## Installing on Android

Sending friends an APK still works, but Google’s developer verification [goes global from January 2027](https://www.lowyat.net/2026/410137/google-android-sideloading-restrictions/). A free limited distribution account is the best fit for this project.

| Route | Cost | Government ID | What friends face |
| --- | --- | --- | --- |
| Limited distribution account | Free | Not needed | Up to 50 devices |
| Full developer account | US$25 | Identity check required | No device cap |
| No registration | Free | Not needed | Developer settings, then a 24-hour wait |

Account details are from [Google’s verification help page](https://support.google.com/android-developer-console/answer/16561738). Neither source gives a Malaysia-specific date, so check again before the first release.

Technical requirements:

- The game works fully offline, with no login, ads or data collection.
- It asks for no phone permissions.
- Progress is saved on the device only.
- It holds 60 frames per second on a Samsung Galaxy A55, the main test phone.
- The APK stays under 150 MB.

## Build order

Prove the APK pipeline first, then the feel of the ride. Artwork waits until the game is fun with plain shapes.

1. **Pipeline.** A blank Godot app builds on GitHub. *Done when* it installs on the phone, and a second build updates it without uninstalling.
2. **Draw and ride.** Drawing, zoom, physics and camera, with placeholder shapes. *Done when* the same drawing gives the same result 100 times out of 100, and riding is fun without a score.
3. **Maps and scoring.** Random maps, obstacles, shards, crashes and the results screen. *Done when* the worked example scores 1,919, and a varied run beats a plain ramp.
4. **Hangar.** Credits, perks, vehicles, cosmetics and saving. *Done when* unlocks survive closing the app and installing an update.
5. **Art and sound.** ChatGPT artwork, glow, music and effects. *Done when* the game holds 60 frames per second on the Galaxy A55.
6. **Friends test.** Verification account, release APK and tuning. *Done when* three friends have installed it and played ten runs each without help.

## First prompt for Claude Code

Export this document as Markdown, add it to the repository as `PRD.md`, then paste this:

```text
Read PRD.md. We are building phase 1 only (Pipeline).

1. Create a Godot 4 project using the latest stable release, GDScript, portrait,
   base size 1080 x 2340. Record the exact Godot version in CLAUDE.md.
2. Show one screen with the title "Throttle Bug" and the build number.
3. Add a GitHub Actions workflow that exports a signed arm64 APK on every push
   to main and attaches it to a GitHub release.
4. Read the signing key and passwords from GitHub secrets. Never commit them.
   Tell me exactly which secrets to add, and how to do it from a phone browser.
5. Increase the Android version code on every build so updates install cleanly.
6. In CLAUDE.md, record the project rules: all tuning values live in one config
   file, ride physics is deterministic, and each phase needs automated tests.

I only have a phone, so do not give me steps that need a PC.
Stop after phase 1 and tell me how to test it.
```

## Out of scope for version 1

- Play Store release, iPhone version, ads and in-app purchases
- Online leaderboards, accounts and multiplayer
- Special track types, such as boost or bounce
- Player control during the ride

## Open questions

- [ ] Should vehicles handle differently later, or stay cosmetic?
- [ ] Should players be able to share a map’s seed, so friends can compete on the same layout?
- [ ] Is a fourth perk slot worth adding, for example a magnet or a shield?

## Sources

- [Google: Understanding Android developer verification](https://support.google.com/android-developer-console/answer/16561738)
- [Lowyat.NET: Android sideloading restrictions, 20 November 2026](https://www.lowyat.net/2026/410137/google-android-sideloading-restrictions/)
- [Godot: GABE stable release, 2 June 2026](https://godotengine.org/article/gabe-stable-release/)
- [Claude Code on mobile](https://code.claude.com/docs/en/mobile)
