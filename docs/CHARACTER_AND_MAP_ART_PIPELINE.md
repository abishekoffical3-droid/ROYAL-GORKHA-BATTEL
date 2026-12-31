# Character and Environment Art Pipeline

## Current state

The in-game player visual has been upgraded from a single capsule to a procedural stylized rig with separate torso, head, arms, legs, backpack and simple movement-driven limb animation. This is a prototype assembled from Godot primitives, not a finished high-quality authored character model, skinning rig or motion-capture animation set.

The Gorkha Highlands blockout now includes village house facades, windows, doors, eaves, lamp posts, rock clusters, paths, trees, terraces, landmarks and a river crossing. It remains a procedural greybox/stylized prototype, not a completed production map with authored terrain, materials, interiors, foliage systems and lighting.

## Production character asset requirements

- Original Blender character source with clean topology and a humanoid skeleton.
- Consistent proportions and a shared skeleton across the three playable character variants.
- PBR materials with authored texture maps; keep mobile texture memory within the device budget.
- Rigged idle, walk, run, sprint, jump, landing, interaction and safe non-graphic reaction animations.
- Animation retargeting and blending in Godot AnimationTree.
- LOD meshes, simplified collision, compressed textures and tested import settings.
- Original or properly licensed assets only; do not copy Free Fire character designs, skins, logos or animation files.

## Production map asset requirements

- Terrain heightmap or authored mesh with readable elevation and traversal.
- Modular original Nepali-inspired buildings with interiors, collision and navigation.
- Reusable vegetation, rocks, roads, bridges, props and landmark kits.
- PBR terrain layers, baked/real-time lighting strategy and mobile-friendly shadows.
- Occlusion, distance-based visibility, mesh LOD and texture streaming strategy.
- Clear traversal routes and tested collision boundaries.

## Import and validation

Use glTF 2.0 (.glb) for Blender-to-Godot delivery. Every asset needs a documented source/license, scale, origin, collision setup, texture budget and target LOD. Validate the imported asset in Godot before replacing the current procedural fallback.
