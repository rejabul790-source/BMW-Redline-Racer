# BMW Redline Racer — A-to-Z Repository Audit

Audit date: 2026-12-28
Engine decision: Godot 4, Android-first.
Scope decision: finish a stable playable race game first; open-world expansion comes later.

## Verified repository state
- Repository exists and is public: `rejabul790-source/BMW-Redline-Racer`.
- Default branch: `main`.
- The active game project is Godot 4.4.1 / GDScript.
- A Unity Android workflow and Unity starter C# controller remain in the repository as legacy residue. They are not the active build path and must not be used for the Godot game.
- Current scene builds a procedural test road, a placeholder red car, chase camera, speed HUD, touch buttons, ten sequential checkpoint triggers and a finish timer.
- The current project is a prototype, not a complete racing game. Menus, pause/restart, results screen, save system, garage, upgrades, audio, traffic/rival AI, race modes, production art and open-world streaming are not implemented.

## Build failure diagnosis (based on GitHub Actions run #13)
- GitHub Actions checkout, Java installation, Android SDK package installation, Godot 4.4.1/template installation, toolchain checks and headless project validation all completed successfully.
- Failure occurs specifically at **Export Android APK**.
- The Godot log reports: `Cannot export project with preset "Android" due to configuration errors`.
- The earlier workflow created a debug keystore and wrote editor settings, but did not provide a deterministic export-preset signing configuration to the export process. The preset also explicitly had `package/signed=false`.
- The `cannot connect to daemon at tcp:5037` messages are ADB-daemon notices in this headless runner; they are not the final failing step. The final failure is Godot Android preset validation.
- The Unity workflow is legacy and should be disabled/removed from the active build process after the Godot path is confirmed.

## Changes applied in this audit
- Changed Android export preset `package/signed` to true.
- Reworked the Godot workflow so it creates a temporary CI debug keystore, exposes the documented Godot Android debug-keystore environment variables directly to the export step, validates the project, exports the APK and verifies that the APK file is non-empty.
- These changes trigger a fresh GitHub Actions run. A successful build is not claimed until the run completes and its artifact is checked.

## Remaining A-to-Z work
### Build pipeline
- [ ] Confirm the new GitHub Actions run succeeds.
- [ ] Inspect artifact size and APK package/signature.
- [ ] Add AAB release export with a secure, user-owned release keystore (never commit signing secrets).
- [ ] Remove or clearly archive the unused Unity workflow and Unity-only files once the Godot build path is verified.

### Playable core game
- [ ] Fix and test car movement, steering, braking/reverse, ground contact and collision boundaries.
- [ ] Add race countdown, start/finish line, checkpoint order validation, reset/recovery and restart.
- [ ] Add main menu, pause/resume, settings and results screen.
- [ ] Add race timer, best-time persistence, progression and rewards.
- [ ] Test all touch controls on multiple Android aspect ratios and orientations.

### Game content and polish
- [ ] Replace placeholder car with an original/licensed 3D model; do not use BMW trademarks/logos without permission.
- [ ] Add engine, tire, collision and UI audio with volume settings.
- [ ] Add traffic and rival AI after the core race loop is stable.
- [ ] Add garage, multiple cars, upgrades/customization and event selection.
- [ ] Add sprint, circuit, drift and time-trial modes.
- [ ] Build toward 70+ events only after a stable core and content pipeline exist.

### Open world (later phase)
- [ ] Plan city/highway/mountain/desert regions.
- [ ] Add road network, streaming, traffic density, LOD, occlusion and object pooling.
- [ ] Profile memory, thermal load, battery and frame rate on the target Android device.

### Release readiness
- [ ] Validate clean install, upgrade install, save persistence and offline behavior.
- [ ] Check crashes, permissions, privacy policy, store assets and age/content rating.
- [ ] Configure release signing securely and export signed APK/AAB.
- [ ] Physical-device test on the user's Android phone before calling the build release-ready.

## Definition of done
Record commit SHA, workflow run URL, artifact name/size, package ID, Godot version, Android version, device model and actual test results. Do not mark untested items complete.
