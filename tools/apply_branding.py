#!/usr/bin/env python3
"""Apply the 萤石 7.99 branding and white-background AppIcon to the generated project.

Run after tools/generate_xcode_project.py. The script is idempotent:
- Info.plist gets CFBundleDisplayName=萤石, CFBundleShortVersionString=7.99, CFBundleVersion=799
- Assets.xcassets/AppIcon.appiconset is rebuilt from tools/app_icon_180.png (white-background master fetched by CI)
  (original EZVIZ pinwheel icon, transparent background flattened onto pure white)
- project.pbxproj gets an Assets.xcassets resource reference, a Resources build phase and
  ASSETCATALOG_COMPILER_APPICON_NAME = AppIcon
"""

from __future__ import annotations

import hashlib
import json
import plistlib
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PROJECT_DIR = ROOT / "MenkouUIPrototype.xcodeproj"
PBXPROJ = PROJECT_DIR / "project.pbxproj"
INFO_PLIST = ROOT / "Info.plist"
ASSETS_DIR = ROOT / "Assets.xcassets"
APPICON_DIR = ASSETS_DIR / "AppIcon.appiconset"
ICON_PATH = ROOT / "tools" / "app_icon_180.png"

DISPLAY_NAME = "萤石"
SHORT_VERSION = "7.99"
BUILD_NUMBER = "799"

# (idiom, point size, scale, pixel size)
APP_ICON_SLOTS = [
    ("iphone", "20x20", "2x", 40),
    ("iphone", "20x20", "3x", 60),
    ("iphone", "29x29", "2x", 58),
    ("iphone", "29x29", "3x", 87),
    ("iphone", "40x40", "2x", 80),
    ("iphone", "40x40", "3x", 120),
    ("iphone", "60x60", "2x", 120),
    ("iphone", "60x60", "3x", 180),
    ("ipad", "20x20", "1x", 20),
    ("ipad", "20x20", "2x", 40),
    ("ipad", "29x29", "1x", 29),
    ("ipad", "29x29", "2x", 58),
    ("ipad", "40x40", "1x", 40),
    ("ipad", "40x40", "2x", 80),
    ("ipad", "76x76", "1x", 76),
    ("ipad", "76x76", "2x", 152),
    ("ipad", "83.5x83.5", "2x", 167),
]


def stable_id(seed: str) -> str:
    return hashlib.sha1(seed.encode("utf-8")).hexdigest()[:24].upper()


def patch_info_plist() -> None:
    info = plistlib.loads(INFO_PLIST.read_bytes())
    info["CFBundleDisplayName"] = DISPLAY_NAME
    info["CFBundleShortVersionString"] = SHORT_VERSION
    info["CFBundleVersion"] = BUILD_NUMBER
    INFO_PLIST.write_bytes(plistlib.dumps(info, fmt=plistlib.FMT_XML, sort_keys=False))


def build_app_icon() -> None:
    master_bytes = ICON_PATH.read_bytes()
    APPICON_DIR.mkdir(parents=True, exist_ok=True)
    master_path = APPICON_DIR / "AppIcon-180.png"
    master_path.write_bytes(master_bytes)
    sizes = sorted({slot[3] for slot in APP_ICON_SLOTS})

    try:
        from PIL import Image  # type: ignore

        master = Image.open(master_path).convert("RGB")
        for size in sizes:
            if size == 180:
                continue
            master.resize((size, size), Image.LANCZOS).save(
                APPICON_DIR / f"AppIcon-{size}.png", "PNG", optimize=True
            )
    except ImportError:
        if sys.platform != "darwin":
            raise SystemExit("Pillow is required to render app icon sizes on non-macOS hosts")
        for size in sizes:
            if size == 180:
                continue
            subprocess.run(
                [
                    "sips",
                    "-z",
                    str(size),
                    str(size),
                    str(master_path),
                    "--out",
                    str(APPICON_DIR / f"AppIcon-{size}.png"),
                ],
                check=True,
                stdout=subprocess.DEVNULL,
                stderr=subprocess.DEVNULL,
            )

    images = [
        {
            "filename": f"AppIcon-{size}.png",
            "idiom": idiom,
            "scale": scale,
            "size": point_size,
        }
        for idiom, point_size, scale, size in APP_ICON_SLOTS
    ]
    (APPICON_DIR / "Contents.json").write_text(
        json.dumps({"images": images, "info": {"author": "xcode", "version": 1}}, indent=2, ensure_ascii=False) + "\n",
        encoding="utf-8",
    )
    (ASSETS_DIR / "Contents.json").write_text(
        json.dumps({"info": {"author": "xcode", "version": 1}}, indent=2) + "\n",
        encoding="utf-8",
    )


def patch_pbxproj() -> None:
    pb = PBXPROJ.read_text(encoding="utf-8")
    if "Assets.xcassets" not in pb:
        ref_id = stable_id("file:Assets.xcassets")
        build_id = stable_id("build:Assets.xcassets")
        phase_id = stable_id("resources-phase")
        info_plist_id = stable_id("info-plist")
        products_group_id = stable_id("products-group")
        frameworks_phase_id = stable_id("frameworks-phase")

        anchor = "/* End PBXBuildFile section */"
        entry = (
            f"\t\t{build_id} /* Assets.xcassets in Resources */ = {{isa = PBXBuildFile; "
            f"fileRef = {ref_id} /* Assets.xcassets */; }};\n"
        )
        assert anchor in pb
        pb = pb.replace(anchor, entry + anchor, 1)

        anchor = "/* End PBXFileReference section */"
        entry = (
            f"\t\t{ref_id} /* Assets.xcassets */ = {{isa = PBXFileReference; "
            f"lastKnownFileType = folder.assetcatalog; path = Assets.xcassets; "
            f"sourceTree = \"<group>\"; }};\n"
        )
        assert anchor in pb
        pb = pb.replace(anchor, entry + anchor, 1)

        anchor = (
            f"\t\t\t\t{info_plist_id} /* Info.plist */,\n"
            f"\t\t\t\t{products_group_id} /* Products */,"
        )
        assert anchor in pb
        pb = pb.replace(
            anchor,
            f"\t\t\t\t{ref_id} /* Assets.xcassets */,\n" + anchor,
            1,
        )

        anchor = f"\t\t\t\t{frameworks_phase_id} /* Frameworks */,\n\t\t\t);"
        assert anchor in pb
        pb = pb.replace(
            anchor,
            f"\t\t\t\t{frameworks_phase_id} /* Frameworks */,\n"
            f"\t\t\t\t{phase_id} /* Resources */,\n"
            f"\t\t\t);",
            1,
        )

        section = (
            "/* Begin PBXResourcesBuildPhase section */\n"
            f"\t\t{phase_id} = {{\n"
            "\t\t\tisa = PBXResourcesBuildPhase;\n"
            "\t\t\tbuildActionMask = 2147483647;\n"
            "\t\t\tfiles = (\n"
            f"\t\t\t\t{build_id} /* Assets.xcassets in Resources */,\n"
            "\t\t\t);\n"
            "\t\t\trunOnlyForDeploymentPostprocessing = 0;\n"
            "\t\t};\n"
            "/* End PBXResourcesBuildPhase section */\n\n"
        )
        anchor = "/* Begin PBXSourcesBuildPhase section */"
        assert anchor in pb
        pb = pb.replace(anchor, section + anchor, 1)

    setting = "\t\t\t\tCODE_SIGNING_ALLOWED = NO;"
    if "ASSETCATALOG_COMPILER_APPICON_NAME" not in pb:
        assert pb.count(setting) == 2
        pb = pb.replace(
            setting,
            "\t\t\t\tASSETCATALOG_COMPILER_APPICON_NAME = AppIcon;\n" + setting,
        )
    assert "CURRENT_PROJECT_VERSION = 1;" in pb or f"CURRENT_PROJECT_VERSION = {BUILD_NUMBER};" in pb
    pb = pb.replace("CURRENT_PROJECT_VERSION = 1;", f"CURRENT_PROJECT_VERSION = {BUILD_NUMBER};")
    pb = pb.replace("MARKETING_VERSION = 0.1.0;", f"MARKETING_VERSION = {SHORT_VERSION};")

    PBXPROJ.write_text(pb, encoding="utf-8")


def main() -> None:
    patch_info_plist()
    build_app_icon()
    patch_pbxproj()
    print(f"Branding applied: {DISPLAY_NAME} {SHORT_VERSION} ({BUILD_NUMBER})")


if __name__ == "__main__":
    main()
