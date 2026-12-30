# BMW Redline Racer

**Engine:** Godot 4.4.1 (GDScript)  
**Target:** Android first, landscape  
**Current milestone:** early playable racing prototype; not a finished commercial game.

## Repository truth
This project is built with **Godot**, not Unity. It does not require Unity Engine, Unity licensing or Unity Ads. The current prototype contains a procedural 12-segment road, placeholder red car, chase camera, keyboard/on-screen controls, speed HUD and ten checkpoint triggers.

## Current build evidence
GitHub Actions run #28 (2026-12-30) passed Godot validation, Android APK export and artifact upload. The debug APK artifact is approximately 26.7 MB. This confirms cloud export only; it does not confirm physical-device installation or a complete game.

## Production plan
Read Docs/GAME_DESIGN.md, Docs/A_TO_Z_AUDIT.md and Docs/VERIFICATION_GATES.md. Build order:
1. Complete one stable playable race loop and its menu/pause/results/restart.
2. Add garage, cars, upgrades, audio and event progression.
3. Add AI, traffic and race modes.
4. Expand toward 70+ events.
5. Start optimized open-world regions only after core-game device QA passes.

## Android cloud build
Run **Godot Android APK Build** in GitHub Actions. CI installs Java 17, Android SDK/build-tools/NDK, Godot 4.4.1 and matching export templates, creates a temporary debug keystore, validates and exports the APK, checks package ID and uploads an artifact. Release signing must use a separate user-owned keystore outside Git.

## Licensing
Use original or properly licensed vehicle designs, logos, sounds and environments. BMW names, logos and distinctive trademarks require permission for commercial use.
