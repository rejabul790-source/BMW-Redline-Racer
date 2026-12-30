# BMW Redline Racer — Full Game Design & Production Specification

**Engine:** Godot 4.4.1 / GDScript  
**Primary platform:** Android (landscape)  
**Development order:** complete, stable race loop → content/progression → open-world expansion.  
**Current status:** early prototype only. This document is the target design, not a claim that these systems are already implemented.

## 1. Product vision
A premium-feeling, mobile-first 3D racing game with responsive driving, cinematic chase camera, clean HUD, unlockable cars, varied events and later explorable regions. Prioritize stable frame pacing and readable controls over oversized maps.

## 2. Player experience and game flow
1. Launch → splash/loading → main menu.
2. Main menu: Career, Quick Race, Time Trial, Garage, Settings.
3. Select event → briefing (track, target, rewards, car restrictions).
4. Garage: select owned car, inspect stats, apply unlocked upgrades/paint.
5. Race countdown (3-2-1-GO) → ordered checkpoints.
6. Finish → results (position/time, best time, rewards, XP, next event).
7. Save progress → return to map/menu or retry.

## 3. Screen and UI design
- Main menu: full-screen 3D car backdrop; Career/Quick Race; Garage, Settings and profile.
- World/event map: region cards and event nodes; locked events show required level/prerequisite.
- Garage: 3D vehicle viewer, car name/class, performance bars, owned/locked state, upgrade/paint controls.
- Race HUD: speed in km/h, gear, position, lap/checkpoint progress, timer, pause button; minimap later.
- Touch controls: steering left/right, accelerator/brake; optional tilt mode only after testing. Press-and-hold/release must work safely.
- Pause: Resume, Restart (confirmation), Settings, Quit to menu.
- Results: finish time, best-time indicator, reward, retry/continue.
- Settings: graphics, sound/music, controls, sensitivity, vibration, language; persist settings.
- All screens support Android aspect ratios, display cutouts and usable touch targets.

## 4. Driving and vehicle systems
- Fixed physics timestep; delta-safe acceleration, braking, steering and drag.
- Vehicle tuning data: mass, power, torque curve, top speed, braking, grip, steering response, drivetrain and gear ratios.
- Wheel visuals/suspension follow physics; grounded state and collision recovery.
- Camera: smooth follow, look-ahead, speed-based FOV, collision-aware positioning and reset.
- Track boundaries/barriers; wrong-way/off-track detection; safe respawn.
- Abstract input actions shared by keyboard and touch; no Unity dependencies.
- Use original fictional performance-car styling or licensed assets. BMW marks/designs require rights for commercial use.

## 5. Race rules and modes
- Ordered checkpoint validation; ignore out-of-order gates.
- Countdown and race start; timer starts on GO, not first checkpoint.
- Finish only after all required checkpoints/laps.
- Modes: Sprint, Circuit, Time Trial, Drift, Checkpoint Challenge. Implement one complete mode first.
- AI rivals and traffic are later milestones, not current features.

## 6. Progression and economy
- Player profile: level, XP, credits, owned cars, unlocked events, best times and settings.
- Rewards from verified race results; prevent duplicate rewards on retry.
- Unlock rules are data-driven and visible before attempting an event.
- Garage upgrades affect handling/performance with bounded progression.
- Save data uses versioned schema, safe defaults and migration tests. First milestone works offline.

## 7. Audio and feedback
- Engine loop with pitch linked to RPM/speed; tire skid, collision, UI and finish sounds.
- Separate master/music/SFX volume settings.
- Haptics optional and user-controlled.
- Audio assets must be original or properly licensed.

## 8. World and content roadmap
- Milestone 1: one polished course, one controllable car, full race loop, menu/pause/results/restart, local save.
- Milestone 2: 3–5 original cars, garage, upgrades, 15–20 events, audio and refined handling.
- Milestone 3: rival AI, traffic, additional race modes, rewards and balancing.
- Milestone 4: long-term target of 70+ events.
- Milestone 5: open-world regions (city, highway, mountain, desert), streaming sectors, LOD, occlusion, traffic budgets and mobile performance profiles.
- Do not start open-world production until core-loop device QA passes.

## 9. Android performance and release
- Android landscape, arm64-v8a first; renderer and texture compression selected for compatibility and measured performance.
- Quality presets: Low / Medium / High with scalable shadows, effects, draw distance and resolution scale.
- Profile actual target devices for FPS, memory, thermal behavior, battery and loading.
- Keep debug signing CI-only. Release keystore stays user-owned and outside Git.
- Verify package ID, version, permissions, exported components, privacy disclosures, offline behavior and clean install/upgrade.
- No Play Store readiness claim until policy and release checks are complete.

## 10. Non-goals for first playable slice
No multiplayer, open-world streaming, online economy, live services or unlicensed BMW branding in the first milestone.

## 11. Definition of done
A feature is done only when implementation, validation, interaction behavior, save/load behavior (if applicable), Android export and physical-device test evidence are recorded. CI export alone does not prove gameplay quality or device compatibility.
