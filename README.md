# Sakura Walk

A tiny Android-first 2D walking experiment built with Godot 4.7.2 and GDScript.

**This is a completely separate prototype.** It does not use NovaArena code, assets, or scenes.

## What is included

- One original anime-inspired character drawn entirely with GDScript.
- Procedural idle and four-direction walking poses, with articulated arms and legs.
- A very small Japanese neighborhood scene with a mart, cafe, houses, cherry trees, vending machine, street lamps, planters, bench, sidewalks, road markings, and petal details.
- Collision around buildings, trees, vending machine, bench, and world boundaries.
- Touch joystick for movement.
- Camera follow, drag pan, two-finger pinch zoom, zoom buttons, 15-degree rotation buttons, follow toggle, and reset.
- Desktop keyboard testing with WASD.
- GitHub Actions workflow to validate the project and export an arm64 Android debug APK.

## Visual implementation

All in-game visuals are drawn by code in `scripts/`. The project contains no PNG, JPG, SVG, sprite sheets, downloaded artwork, or AI-generated image assets. Shapes, linework, layered clothing, facial details, building facades, foliage, road texture, and UI are rendered by Godot's 2D drawing API.

This is a stylized procedural anime-inspired prototype. It is not equivalent to hand-painted anime key art or a frame-by-frame professionally illustrated sprite sheet. The character is assembled from vector-like drawing layers and animated through code-driven joint/limb poses. This is intentional for the first experiment and keeps the project editable without external art assets.

## Controls

### Android

- Use the virtual joystick at bottom-left to walk.
- Drag on an open part of the scene to pan the camera; panning disables camera follow.
- Use two fingers on the scene to pinch-zoom.
- Bottom-right buttons zoom, rotate the camera left/right, toggle follow, or reset the camera.

### Desktop

- `W`, `A`, `S`, `D`: move.
- Right mouse drag: pan camera.
- Left mouse drag on the virtual joystick: move.
- Click the camera controls for zoom, rotation, follow, and reset.

## Build APK through GitHub Actions

The repository workflow is `.github/workflows/android.yml`.

1. Push the project to a GitHub repository on branch `main`.
2. Open the repository's **Actions** tab.
3. Select **Build Sakura Walk APK**.
4. Wait for the run to finish successfully.
5. Download the `SakuraWalk-Android-debug` artifact.
6. Extract it and install `build/SakuraWalk-debug.apk` on an Android device.

The workflow uses Godot 4.7.2, Java 17, Android SDK Platform 35, Build Tools 35.0.1, and Godot's matching export templates. Godot's official Android export guide recommends Java 17 and documents the SDK setup requirements: https://docs.godotengine.org/en/4.7/tutorials/export/exporting_for_android.html

## Termux: extract and push

These commands assume the ZIP is in Android's Downloads folder and Termux storage permission has already been granted once with `termux-setup-storage`.

```bash
pkg update -y
pkg install git unzip -y
mkdir -p ~/projects
cd ~/projects
unzip -o ~/storage/downloads/SakuraWalk_FIXED.zip
cd SakuraWalk
git init -b main
git add -A
git commit -m "Add Sakura Walk prototype"
git remote add origin https://github.com/YOUR_GITHUB_USERNAME/YOUR_REPOSITORY.git
git push -u origin main
```

Replace the remote URL with the intended repository. Do not paste a GitHub token into source files or commit it. When Git prompts for a password over HTTPS, use a GitHub Personal Access Token.

## Replacing the old NovaArena repository

This prototype is separate from NovaArena. Keep a local backup of NovaArena before replacing anything. Only after you have decided to replace the remote repository, point this project's `origin` at that repository and run:

```bash
git remote set-url origin https://github.com/YOUR_GITHUB_USERNAME/NovaArena.git
git push --force -u origin main
```

**This force push replaces the remote `main` branch history with Sakura Walk.** It is destructive to the branch history. It does not automatically delete other remote branches, releases, or GitHub Actions artifacts.

## Project structure

```text
SakuraWalk/
├── .github/workflows/android.yml
├── scenes/main.tscn
├── scripts/
│   ├── main.gd
│   ├── town.gd
│   ├── prop.gd
│   ├── player.gd
│   └── hud.gd
├── project.godot
├── export_presets.cfg
├── README.md
├── HANDOFF.md
└── BUILD_REPORT.md
```

## Scope limits

No enemies, combat, weapons, inventory, missions, dialogue, multiplayer, accounts, ads, analytics, online services, or audio are included. The experiment is about the look and feel of one character walking around one small town.
