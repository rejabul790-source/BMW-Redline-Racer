# Godot 4 Development Roadmap

## Phase 0 — Repository and CI
- [x] Godot 4 project and Android export preset
- [x] Godot Android cloud workflow
- [x] Install Java 17 and Android SDK packages required by Godot 4.4
- [x] Correct Android debug-keystore path in workflow
- [ ] Confirm a successful clean Android APK build

## Phase 1 — Playable race vertical slice
- [x] Procedural test road and physical collision
- [x] Player car placeholder, collision shape and chase camera
- [x] Keyboard and on-screen touch controls
- [x] Speed HUD
- [x] Sequential checkpoints and timed finish
- [ ] Validate GDScript in Godot headless editor
- [ ] Successful APK export and artifact verification
- [ ] Install and test on a physical Android device

## Phase 2 — Complete core game loop
- [ ] Main menu, countdown, pause, restart and results
- [ ] Race timer, checkpoint rules and rewards
- [ ] Settings, audio controls and versioned save/load
- [ ] Tutorial and driving assistance

## Phase 3 — Garage and progression
- [ ] 3–5 original vehicle models
- [ ] Garage selection, upgrades and customization
- [ ] Currency, XP, unlocks and event progression
- [ ] 15–20 event definitions

## Phase 4 — Racing content
- [ ] Sprint, circuit, drift and time trial
- [ ] Traffic and rival AI
- [ ] Audio, particles, tire marks and collision effects

## Phase 5 — Open world
- [ ] City, highway, mountain and desert regions
- [ ] Road network, world streaming and traffic density
- [ ] LOD, occlusion, object pooling and memory budgets
- [ ] Long-term target: 70+ events

## Phase 6 — Release readiness
- [ ] Performance, memory, thermal and battery profiling
- [ ] Crash, install, upgrade and regression testing
- [ ] Verify asset licenses and trademark permissions
- [ ] Privacy policy and store listing
- [ ] Secure release keystore and signed APK/AAB
- [ ] Play Console review

## Definition of done
Record commit SHA, workflow run, artifact link, device model, Android version, build identifier and actual test result. Never mark untested work complete.
