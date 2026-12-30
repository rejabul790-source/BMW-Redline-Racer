# BMW Redline Racer — Verification Gates (Do Not Skip)

Every milestone must pass the relevant gates before the next stage or APK build. A failed gate blocks release; fix the cause before retrying. Do not claim a test passed without evidence.

## Gate 0 — Repository and toolchain
- [ ] Repository branch and commit SHA recorded.
- [ ] Godot editor and export templates exactly match (currently 4.4.1).
- [ ] Java 17, Android SDK, build-tools, NDK and SDK paths verified.
- [ ] No Unity engine, Unity license or Unity Ads dependency in this Godot game.
- [ ] No secrets or release keystore committed.
- [ ] Repository description and README identify Godot, not Unity.

## Gate 1 — Project integrity (before export)
- [ ] project.godot parses in headless editor mode.
- [ ] Main scene exists and loads.
- [ ] All script/resource paths resolve; no missing resources.
- [ ] GDScript parse errors = 0.
- [ ] Android export preset exists, package ID valid, arm64 enabled.
- [ ] ETC2/ASTC import setting enabled and texture import completes.
- [ ] Android debug signing fields valid for CI; no partial signing configuration.
- [ ] Export template version matches engine version.

## Gate 2 — Gameplay logic
- [ ] Car accelerates, brakes, reverses and steers predictably.
- [ ] Car remains grounded; collisions and boundaries work.
- [ ] Camera follows without clipping or jitter.
- [ ] Touch buttons hold/release correctly; no stuck throttle/steering.
- [ ] Checkpoints trigger in order only.
- [ ] Timer starts at race start and stops at finish.
- [ ] Pause/resume/restart and finish/results work.
- [ ] Player can recover from off-track or stuck state.

## Gate 3 — UI and device layout
- [ ] Main menu, event selection, garage, HUD, pause and results implemented.
- [ ] No overlap/cut-off on supported aspect ratios and display cutouts.
- [ ] Touch targets usable and do not block critical game view.
- [ ] Settings persist after app restart.
- [ ] Text contrast and scaling readable.

## Gate 4 — CI Android export
- [ ] SDK licenses accepted and required packages installed.
- [ ] Godot headless project validation passes.
- [ ] Android export command exits 0.
- [ ] APK exists and is non-empty.
- [ ] aapt confirms expected application ID and version.
- [ ] Artifact upload succeeds; name, size, SHA-256 and run URL recorded.
- [ ] Logs reviewed; ADB daemon noise is not mislabelled as export root cause.

## Gate 5 — Physical Android device (mandatory before release)
- [ ] APK installs cleanly on target device.
- [ ] App launches and reaches menu without crash.
- [ ] Race can start, play, finish, pause, resume and restart.
- [ ] Touch controls and audio tested.
- [ ] Background/foreground and screen rotation behavior tested.
- [ ] Save data persists; no data loss on upgrade.
- [ ] FPS, memory, heat and battery checked in representative session.
- [ ] Uninstall/reinstall tested only after confirming saved-data expectations.
- [ ] Record device model, Android version, test date and results.

## Gate 6 — Store/release
- [ ] Release keystore generated and backed up by owner; never in repository.
- [ ] Release-signed APK/AAB built separately from CI debug artifact.
- [ ] Privacy policy, data safety, content rating, screenshots, icon and listing complete.
- [ ] Trademark and asset licenses reviewed.
- [ ] Final smoke test and artifact checksum recorded.

## Current evidence (2026-12-30)
- GitHub Actions run #28: success.
- Godot project validation: success.
- Android APK export: success.
- Artifact upload: success; 26,706,471 bytes (about 26.7 MB).
- Physical Android install/gameplay test: NOT performed or verified here.
- Full game design and production systems: target specification only; implementation remains incomplete.
