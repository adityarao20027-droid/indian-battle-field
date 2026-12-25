# INDIAN BATTLE FIELD

Android-first third-person 4v4 arena-shooter prototype built with Godot 4.

## Included prototype

- 4 blue-side characters vs 4 red-side characters in a local arena match
- Procedural full-body placeholder characters and simple movement animation
- Third-person camera, walk, sprint, jump and rifle firing
- Simple opposing bots, damage and respawn
- Touch-screen buttons for movement and combat
- Lucknow-inspired sandstone arena blockout with monument silhouettes and market lanes

## Android build

A GitHub Actions workflow validates the Godot project and attempts a debug APK export on pushes to main or manual workflow dispatch. Open the repository's **Actions** tab to inspect the run. If successful, download the artifact named `indian-battle-field-debug-apk`.

## Run locally

1. Install Godot 4.4.1.
2. Import `project.godot`.
3. Install matching export templates and configure Android SDK/JDK if exporting locally.
4. Open the project and run the main scene.

## Limitations

This is an early prototype, not a finished BGMI-scale game. Character meshes, weapon, animation and map geometry are placeholders. The current 4v4 is local with basic bots, not online multiplayer. Matchmaking, server authority, anti-cheat, detailed rigged characters, polished weapon animation, sound, high-detail Lucknow assets, PBR materials, optimization, release signing and device testing remain future work. No BGMI assets or branding are included.
