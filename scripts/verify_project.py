#!/usr/bin/env python3
"""Offline structural checks for the Sakura Walk Godot project."""
from __future__ import annotations

import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
REQUIRED = [
    "project.godot",
    "scenes/main.tscn",
    "scripts/main.gd",
    "scripts/town.gd",
    "scripts/prop.gd",
    "scripts/player.gd",
    "scripts/hud.gd",
    "export_presets.cfg",
    ".github/workflows/android.yml",
    "README.md",
    "HANDOFF.md",
    "BUILD_REPORT.md",
    ".env.example",
]


def fail(message: str) -> None:
    print(f"PROJECT_CHECK_FAIL: {message}")
    raise SystemExit(1)


def main() -> None:
    missing = [path for path in REQUIRED if not (ROOT / path).is_file()]
    if missing:
        fail("missing required files: " + ", ".join(missing))

    project = (ROOT / "project.godot").read_text(encoding="utf-8")
    scene = (ROOT / "scenes/main.tscn").read_text(encoding="utf-8")
    main_script = (ROOT / "scripts/main.gd").read_text(encoding="utf-8")
    player = (ROOT / "scripts/player.gd").read_text(encoding="utf-8")
    town = (ROOT / "scripts/town.gd").read_text(encoding="utf-8")
    hud = (ROOT / "scripts/hud.gd").read_text(encoding="utf-8")
    preset = (ROOT / "export_presets.cfg").read_text(encoding="utf-8")
    workflow = (ROOT / ".github/workflows/android.yml").read_text(encoding="utf-8")

    if 'run/main_scene="res://scenes/main.tscn"' not in project:
        fail("main scene is not configured")
    if 'path="res://scripts/main.gd"' not in scene:
        fail("main scene script reference is missing")
    if 'window/handheld/orientation=0' not in project:
        fail("project is not configured for landscape orientation")

    # Ensure every explicit local resource path resolves inside this project.
    source_files = [ROOT / "project.godot", ROOT / "scenes/main.tscn"] + list((ROOT / "scripts").glob("*.gd"))
    for source_path in source_files:
        source_text = source_path.read_text(encoding="utf-8")
        for resource_path in re.findall(r"res://[A-Za-z0-9_./-]+", source_text):
            target = ROOT / resource_path.removeprefix("res://")
            if not target.exists():
                fail(f"broken resource reference in {source_path.name}: {resource_path}")

    for script in [main_script, player, town, hud]:
        if not script.startswith("extends "):
            fail("a GDScript file has no extends declaration")
        if "TODO" in script or "pass #" in script:
            fail("placeholder code detected")

    for required_symbol in ["set_move_input", "move_and_slide", "WALK_SPEED"]:
        if required_symbol not in player:
            fail(f"player movement symbol missing: {required_symbol}")
    for required_symbol in ["create_collisions", "_draw_garden_patch", "CherryTree"]:
        if required_symbol not in town:
            fail(f"town system symbol missing: {required_symbol}")
    for required_symbol in ["camera_action", "camera_pan", "camera_zoom", "get_move_vector"]:
        if required_symbol not in hud:
            fail(f"HUD input/camera signal missing: {required_symbol}")
    if "com.sojib.sakurawalk" not in preset:
        fail("Android package ID mismatch")
    if 'version: 4.7.2' not in workflow:
        fail("CI is not pinned to Godot 4.7.2")
    if "--export-debug \"Android\"" not in workflow:
        fail("CI Android export command is missing")

    # The no-image-assets requirement is enforced for all project files.
    image_files = [p.relative_to(ROOT).as_posix() for p in ROOT.rglob("*")
                   if p.is_file() and p.suffix.lower() in {".png", ".jpg", ".jpeg", ".webp", ".svg", ".gif"}]
    if image_files:
        fail("image assets found despite code-only requirement: " + ", ".join(image_files))

    # Catch unbalanced brackets while ignoring quoted strings and comments.
    for path in (ROOT / "scripts").glob("*.gd"):
        source = path.read_text(encoding="utf-8")
        stack: list[str] = []
        pairs = {")": "(", "]": "[", "}": "{"}
        quote = ""
        escaped = False
        for line_number, line in enumerate(source.splitlines(), 1):
            i = 0
            while i < len(line):
                char = line[i]
                if quote:
                    if escaped:
                        escaped = False
                    elif char == "\\":
                        escaped = True
                    elif char == quote:
                        quote = ""
                    i += 1
                    continue
                if char == "#":
                    break
                if char in ('"', "'"):
                    quote = char
                elif char in "([{":
                    stack.append(char)
                elif char in ")]}" :
                    if not stack or stack[-1] != pairs[char]:
                        fail(f"unbalanced bracket in {path.name}:{line_number}")
                    stack.pop()
                i += 1
        if quote or stack:
            fail(f"unclosed string/bracket in {path.name}")

    print("PROJECT_CHECK_OK")
    print(f"Files checked: {len(REQUIRED)} required files, 5 GDScript files and local resource references")
    print("Code-only visual assets: verified (no image files)")
    print("Note: this is a structural check, not a Godot engine parser/build.")


if __name__ == "__main__":
    main()
