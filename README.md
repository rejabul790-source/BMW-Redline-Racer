# BMW Redline Racer

**Engine:** Godot 4.4.1 (GDScript)  
**Target:** Android first  
**Current milestone:** Playable single-track racing vertical slice

## Current prototype
- Procedural 12-segment road with physical collision.
- Placeholder red sports car with collision body and chase camera.
- Keyboard controls for desktop testing and on-screen touch buttons for Android.
- Speed display and a 10-checkpoint timed race with a finish result.
- Godot Android export workflow in GitHub Actions.

This is an early playable prototype, not a finished commercial racing game. Production car models, garage, AI traffic, multiple maps, career progression, audio, save system and open-world streaming remain future milestones.

## Controls
- Accelerate: W / Up arrow / on-screen GAS
- Brake/reverse: S / Down arrow / on-screen BRAKE
- Steer: A/D / Left and Right arrows / on-screen arrows

## Android cloud build
Run **Godot Android APK Build** from the Actions tab, or push changes to the configured project paths. The workflow installs Java 17, Android SDK Platform 34, Build Tools 34, NDK and CMake required by Godot 4.4, then validates and exports a debug APK. Check the actual workflow result and artifact before calling a build complete.

## Roadmap
1. Stabilize the playable race loop and Android touch experience.
2. Add menus, pause/restart, results and persistent progression.
3. Add garage, multiple original cars and upgrades.
4. Add traffic, rival AI and additional race modes.
5. Build multiple optimized regions and open-world streaming.
6. Profile on real Android devices, fix crashes and prepare signed release APK/AAB.

## Licensing
Use original or properly licensed vehicle designs, logos, audio and environments. BMW branding and trademarks require permission for commercial use.
