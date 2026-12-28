# BMW Redline Racer

**Engine:** Godot 4.4.1 (GDScript)  
**Target:** Android first  
**Milestone:** Playable single-track racing prototype

## Current prototype
- Procedural 12-segment road with collision.
- Placeholder red sports car and chase camera.
- Keyboard and on-screen touch controls.
- Speed display and 10-checkpoint timed race.

This is an early playable prototype, not a finished commercial game. Menus, pause/restart, persistent progression, production vehicle art, audio, AI traffic, garage, multiple race modes and open-world streaming remain future work.

## Android cloud build
Use the **Godot Android APK Build** workflow in GitHub Actions. The workflow installs Java 17, Android SDK/build tools/NDK, Godot 4.4.1 and matching export templates. It creates a temporary CI-only debug keystore, injects its settings into the Android export preset, validates the project, exports the APK, checks the package ID and uploads the artifact. A build is complete only when the workflow succeeds and the artifact is present.

## Roadmap
1. Stabilize and device-test the playable race loop.
2. Add menu, countdown, pause/restart, results and saved progression.
3. Add original cars, garage, upgrades and race modes.
4. Add traffic and rival AI.
5. Build optimized open-world regions after the core game is stable.
6. Prepare secure release signing and Play Store assets.

## Licensing
Use original or properly licensed vehicle designs, logos, audio and environments. BMW branding and trademarks require permission for commercial use.
