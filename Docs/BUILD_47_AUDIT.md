# Build 47 — A-to-Z Audit Notes

Audit branch: build-47-audit-and-fixes
Base commit: 04ee1f00e782e6f883286e885cd65d40883103d1
Engine: Godot 4.4.1
Target: Android landscape, arm64-v8a

## Verified baseline
- Build 46 GitHub Actions run completed successfully.
- Godot headless editor validation completed successfully.
- Runtime smoke test completed successfully (headless, short run only).
- Android debug APK export and signature verification completed successfully.
- APK artifact size was approximately 26.97 MB.
- These checks do not prove physical-device gameplay or release readiness.

## Important repository findings
1. The active project entry is `res://scenes/Main.tscn` (lowercase path). It instantiates `scripts/GameManager.gd`, `scenes/Track.tscn`, and `scenes/HUD.tscn`.
2. A second, uppercase-path prototype exists at `Scenes/Main.tscn` with `Scripts/main.gd`. It is not the configured main scene. It also references `Scripts/player_car.gd`, a separate CharacterBody3D implementation.
3. The active project uses `scripts/PlayerCar.gd` as a VehicleBody3D implementation. The two player implementations must not be mixed.
4. The active scene path and script paths are case-sensitive on Linux CI. Keep one canonical active project path and explicitly classify/remove or archive the unused duplicate only after confirming dependencies.
5. The export preset was still set to Android versionCode 46 / versionName 0.46.0 while project identity and HUD showed Build 47. The Build 47 branch now aligns the export preset to versionCode 47, versionName 0.47.0, and a Build47 APK filename.
6. The existing race flow, track/checkpoint system, HUD, and save system need logic-level tests for countdown, checkpoint order, lap completion, race finish, rewards, retry, pause/resume, and persistence.
7. README and earlier audit documents contain stale build numbers and prototype descriptions; refresh them against the actual active scene before release.

## Build 47 verification gates
- [ ] Confirm branch and commit SHA.
- [ ] Run Godot 4.4.1 headless validation against the active lowercase main scene.
- [ ] Run gameplay-focused automated smoke tests for the active GameManager/Track/HUD flow.
- [ ] Confirm all resources and script paths resolve with exact case.
- [ ] Export Android debug APK and verify package ID, versionCode 47, versionName 0.47.0, ABI and signature.
- [ ] Install and play on a physical Android device; record device/OS and results.
- [ ] Do not call the game complete or Play Store-ready until device and release gates pass.

## Not yet verified
- Physical-device installation, touch controls, FPS, thermal behavior, save persistence, audio, and release signing.
- A full 70-event progression and open-world gameplay loop.
