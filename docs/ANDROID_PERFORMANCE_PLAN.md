# Android Performance and Gameplay Balance Plan

## Current validation boundary

The existing GitHub workflow performs Godot 4.3 headless project import/startup validation. It does not measure FPS, thermal throttling, memory use, touch latency, battery drain or gameplay balance on a physical Android device. No physical-device performance result is claimed.

## Device test matrix

Test on at least one low-end Android device and one mid-range device. Record exact model, Android version, RAM, chipset/GPU, build commit and graphics preset for every run.

| Test | Measurement | Suggested acceptance target |
|---|---|---|
| Lobby and training | Frame pacing and load time | Stable 30 FPS low preset |
| Busy landmark | 1% low FPS and frame-time spikes | Avoid sustained frame drops |
| Long session | Thermal state and memory trend | No crash or runaway memory |
| Touch controls | Input-to-response latency | Consistent, predictable response |
| Reconnect / network | Disconnect recovery and packet loss | Graceful recovery without corrupting match state |
| Battery | Drain over a repeatable session | Record baseline before optimization |

These are proposed test criteria, not measured results.

## Optimization sequence

1. Establish repeatable baseline captures on physical devices.
2. Add low/medium/high graphics presets with explicit shadow, effects, resolution-scale and view-distance settings.
3. Replace repeated primitive scenery with instanced meshes and shared materials.
4. Add distance-based LOD, visibility ranges and occlusion.
5. Profile CPU/GPU frame time and memory separately.
6. Tune touch sensitivity and UI scale using device testing.
7. Balance movement speed, map traversal time, safe-zone timing, supply availability and match length using repeatable playtests.
8. Re-run the same test route after every significant optimization and compare results by commit.

## Release gate

Do not call Android performance testing complete until a signed test build has been run on real devices and the measurements, device details, logs and known issues are recorded. APK generation remains deferred until the requested development milestone.
