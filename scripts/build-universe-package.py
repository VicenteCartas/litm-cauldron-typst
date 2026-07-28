#!/usr/bin/env python
"""Build the redistributable Typst Universe package into ``dist/universe``.

The bundle is assembled from an explicit allowlist. It contains the shared
runtime, original portable SVGs, Universe metadata/template files, licenses,
and the final template thumbnail.

Usage:
    python scripts/build-universe-package.py
    python scripts/build-universe-package.py --check
"""
from __future__ import annotations

import argparse
import re
import shutil
import sys
import tomllib
from pathlib import Path, PurePosixPath

ROOT = Path(__file__).resolve().parent.parent
DIST = ROOT / "dist" / "universe"

RUNTIME_FILES = (
    "assets.typ",
    "blocks.typ",
    "colors.typ",
    "document.typ",
    "elements.typ",
    "fonts.typ",
    "spacing.typ",
)
UNIVERSE_REQUIRED = (
    "LICENSE-MIT-0.txt",
    "README.md",
    "thumbnail.png",
    "thumbnail.typ",
    "typst.toml",
    "template/main.typ",
)
PORTABLE_SVG_COUNT = 90
THUMBNAIL_MIN_EDGE = 1080
THUMBNAIL_MAX_BYTES = 3 * 1024 * 1024
PNG_SIGNATURE = b"\x89PNG\r\n\x1a\n"

ROOT_BUNDLE_FILES = {
    "LICENSE",
    "LICENSE-MIT-0.txt",
    "README.md",
    "lib.typ",
    "thumbnail.typ",
    "typst.toml",
}
FORBIDDEN_DIRECTORIES = {
    "decorations",
    "examples",
    "fonts",
    "output",
    "references",
    "scripts",
}
FORBIDDEN_EXTENSIONS = {
    ".gif",
    ".idml",
    ".indd",
    ".jpeg",
    ".jpg",
    ".otf",
    ".pdf",
    ".psd",
    ".py",
    ".ttf",
    ".webp",
    ".woff",
    ".woff2",
}
TEXT_EXTENSIONS = {"", ".md", ".toml", ".typ"}
WINDOWS_PATH = re.compile(
    r'''(?i)(?:^|[\s"'(=])(?:[a-z]:[\\/]|\\\\[^\\\s]+[\\/])'''
)
LOCAL_ROOT_PATH = re.compile(
    r'''(?i)["']/(?:assets|examples|fonts|output|references|scripts)/'''
)


class BuildError(RuntimeError):
    """A source or generated-bundle contract violation."""


def _relative_files(root: Path) -> set[str]:
    if not root.is_dir():
        raise BuildError(f"missing source directory: {root.relative_to(ROOT)}")
    symlinks = [path for path in root.rglob("*") if path.is_symlink()]
    if symlinks:
        names = ", ".join(path.relative_to(ROOT).as_posix() for path in symlinks)
        raise BuildError(f"source trees must not contain symlinks: {names}")
    return {
        path.relative_to(root).as_posix()
        for path in root.rglob("*")
        if path.is_file()
    }


def _validate_source_trees() -> list[Path]:
    src_files = _relative_files(ROOT / "src")
    expected_src = set(RUNTIME_FILES)
    if src_files != expected_src:
        missing = sorted(expected_src - src_files)
        unexpected = sorted(src_files - expected_src)
        raise BuildError(
            f"unexpected src/ contract; missing={missing}, unexpected={unexpected}"
        )

    universe_files = _relative_files(ROOT / "universe")
    required = set(UNIVERSE_REQUIRED)
    missing = sorted(required - universe_files)
    unexpected = sorted(universe_files - required)
    if missing or unexpected:
        raise BuildError(
            "unexpected universe/ contract; "
            f"missing={missing}, unexpected={unexpected}"
        )

    portable_root = ROOT / "assets" / "portable"
    portable_files = _relative_files(portable_root)
    svg_paths = sorted(
        portable_root / path for path in portable_files if path.endswith(".svg")
    )
    unexpected_portable = sorted(
        path
        for path in portable_files
        if path != "README.md" and not path.endswith(".svg")
    )
    if len(svg_paths) != PORTABLE_SVG_COUNT or unexpected_portable:
        raise BuildError(
            "unexpected portable asset contract; "
            f"svg_count={len(svg_paths)}, unexpected={unexpected_portable}"
        )
    return svg_paths


def _add(
    sources: dict[PurePosixPath, Path],
    destination: str | PurePosixPath,
    source: Path,
) -> None:
    destination = PurePosixPath(destination)
    if destination in sources:
        raise BuildError(f"duplicate bundle destination: {destination}")
    if not source.is_file():
        raise BuildError(f"missing source file: {source.relative_to(ROOT)}")
    if source.is_symlink():
        raise BuildError(f"source file must not be a symlink: {source.relative_to(ROOT)}")
    sources[destination] = source


def _collect_sources() -> dict[PurePosixPath, Path]:
    portable_svgs = _validate_source_trees()
    sources: dict[PurePosixPath, Path] = {}
    _add(sources, "lib.typ", ROOT / "lib.typ")
    _add(sources, "LICENSE", ROOT / "LICENSE")
    for name in RUNTIME_FILES:
        _add(sources, PurePosixPath("src") / name, ROOT / "src" / name)
    for source in portable_svgs:
        relative = source.relative_to(ROOT / "assets" / "portable")
        _add(sources, PurePosixPath("assets/portable") / relative.as_posix(), source)
    _add(sources, "typst.toml", ROOT / "universe" / "typst.toml")
    _add(sources, "LICENSE-MIT-0.txt", ROOT / "universe" / "LICENSE-MIT-0.txt")
    _add(sources, "README.md", ROOT / "universe" / "README.md")
    _add(sources, "thumbnail.typ", ROOT / "universe" / "thumbnail.typ")
    _add(
        sources,
        "template/main.typ",
        ROOT / "universe" / "template" / "main.typ",
    )
    _add(sources, "thumbnail.png", ROOT / "universe" / "thumbnail.png")
    return sources


def _strip_typst_comments(text: str) -> str:
    return "\n".join(line.split("//", 1)[0] for line in text.splitlines())


def _validate_thumbnail(files: dict[PurePosixPath, bytes]) -> None:
    try:
        data = files[PurePosixPath("thumbnail.png")]
    except KeyError as error:
        raise BuildError("bundle is missing thumbnail.png") from error
    if len(data) >= THUMBNAIL_MAX_BYTES:
        raise BuildError(
            f"thumbnail.png must be smaller than {THUMBNAIL_MAX_BYTES} bytes"
        )
    if len(data) < 29 or data[:8] != PNG_SIGNATURE or data[12:16] != b"IHDR":
        raise BuildError("thumbnail.png must be a valid PNG with an IHDR chunk")
    width = int.from_bytes(data[16:20], "big")
    height = int.from_bytes(data[20:24], "big")
    if width <= 0 or height <= 0:
        raise BuildError("thumbnail.png has invalid dimensions")
    if max(width, height) < THUMBNAIL_MIN_EDGE:
        raise BuildError(
            f"thumbnail.png long edge must be at least {THUMBNAIL_MIN_EDGE}px, "
            f"found {width}x{height}"
        )
    for path in (
        PurePosixPath("lib.typ"),
        PurePosixPath("template/main.typ"),
        *(PurePosixPath("src") / name for name in RUNTIME_FILES),
    ):
        try:
            active = _strip_typst_comments(files[path].decode("utf-8"))
        except (KeyError, UnicodeDecodeError) as error:
            raise BuildError(f"cannot inspect runtime thumbnail references: {path}") from error
        if "thumbnail.png" in active:
            raise BuildError(f"runtime file must not reference thumbnail.png: {path}")


def _validate_manifest(files: dict[PurePosixPath, bytes]) -> None:
    try:
        manifest = tomllib.loads(files[PurePosixPath("typst.toml")].decode("utf-8"))
    except (KeyError, UnicodeDecodeError, tomllib.TOMLDecodeError) as error:
        raise BuildError(f"invalid typst.toml: {error}") from error

    package = manifest.get("package", {})
    template = manifest.get("template", {})
    required_package = (
        "name",
        "version",
        "entrypoint",
        "authors",
        "license",
        "description",
        "categories",
        "compiler",
    )
    missing = [key for key in required_package if not package.get(key)]
    if missing:
        raise BuildError(f"typst.toml is missing package fields: {missing}")
    if package["entrypoint"] != "lib.typ":
        raise BuildError("package entrypoint must be lib.typ")
    if package["compiler"] != "0.15.0":
        raise BuildError("package compiler must remain 0.15.0")
    if package["license"] != "MIT AND MIT-0":
        raise BuildError("package license must be the SPDX expression MIT AND MIT-0")
    expected_template = {
        "path": "template",
        "entrypoint": "main.typ",
        "thumbnail": "thumbnail.png",
    }
    if template != expected_template:
        raise BuildError(f"unexpected [template] section: {template}")
    if "thumbnail.typ" not in package.get("exclude", []):
        raise BuildError("package.exclude must contain thumbnail.typ")

    spec = f'@preview/{package["name"]}:{package["version"]}'
    starter = files[PurePosixPath("template/main.typ")].decode("utf-8")
    readme = files[PurePosixPath("README.md")].decode("utf-8")
    mit = files[PurePosixPath("LICENSE")].decode("utf-8")
    mit0 = files[PurePosixPath("LICENSE-MIT-0.txt")].decode("utf-8")
    if f'#import "{spec}": *' not in starter:
        raise BuildError(f"template/main.typ must import {spec} absolutely")
    if spec not in readme:
        raise BuildError(f"README.md must use the exact package spec {spec}")
    if "../lib.typ" in starter or "@local/" in starter:
        raise BuildError("template/main.typ contains a local or relative package import")
    if not starter.startswith("// SPDX-License-Identifier: MIT-0"):
        raise BuildError("template/main.typ must begin with the MIT-0 SPDX header")
    if not mit.startswith("MIT License"):
        raise BuildError("LICENSE must contain the MIT license")
    if not mit0.startswith("MIT No Attribution"):
        raise BuildError("LICENSE-MIT-0.txt must contain the MIT No Attribution license")
    if "The above copyright notice" in mit0:
        raise BuildError("LICENSE-MIT-0.txt contains the attribution condition from MIT")
    for token in (
        "`lib.typ`",
        "`src/`",
        "`assets/portable/`",
        "`template/main.typ`",
        "`LICENSE`",
        "`LICENSE-MIT-0.txt`",
        "`MIT AND MIT-0`",
    ):
        if token not in readme:
            raise BuildError(f"README.md must explain the license split using {token}")


def _validate_bundle(files: dict[PurePosixPath, bytes]) -> None:
    if not files:
        raise BuildError("bundle is empty")

    required_paths = {
        PurePosixPath("LICENSE"),
        PurePosixPath("LICENSE-MIT-0.txt"),
        PurePosixPath("README.md"),
        PurePosixPath("lib.typ"),
        PurePosixPath("thumbnail.typ"),
        PurePosixPath("typst.toml"),
        PurePosixPath("template/main.typ"),
        *(PurePosixPath("src") / name for name in RUNTIME_FILES),
    }
    missing = sorted(str(path) for path in required_paths - files.keys())
    if missing:
        raise BuildError(f"bundle is missing required files: {missing}")

    portable_paths = [
        path
        for path in files
        if path.parts[:2] == ("assets", "portable") and path.suffix == ".svg"
    ]
    if len(portable_paths) != PORTABLE_SVG_COUNT:
        raise BuildError(
            f"bundle must contain {PORTABLE_SVG_COUNT} portable SVGs, "
            f"found {len(portable_paths)}"
        )

    for path, data in files.items():
        parts = path.parts
        suffix = path.suffix.lower()
        if any(part.lower() in FORBIDDEN_DIRECTORIES for part in parts):
            raise BuildError(f"forbidden directory in bundle: {path}")
        if suffix in FORBIDDEN_EXTENSIONS:
            raise BuildError(f"forbidden file type in bundle: {path}")
        if suffix == ".png" and path != PurePosixPath("thumbnail.png"):
            raise BuildError(f"only thumbnail.png may be a PNG: {path}")
        if len(parts) == 1 and path.name not in ROOT_BUNDLE_FILES | {"thumbnail.png"}:
            raise BuildError(f"unexpected root file in bundle: {path}")
        if parts[0] == "src" and path.name not in RUNTIME_FILES:
            raise BuildError(f"unexpected runtime file in bundle: {path}")
        if parts[0] == "template" and path != PurePosixPath("template/main.typ"):
            raise BuildError(f"unexpected template file in bundle: {path}")
        if parts[0] == "assets" and parts[:2] != ("assets", "portable"):
            raise BuildError(f"non-portable asset in bundle: {path}")
        if suffix not in TEXT_EXTENSIONS:
            continue
        try:
            text = data.decode("utf-8")
        except UnicodeDecodeError as error:
            raise BuildError(f"text file is not UTF-8: {path}") from error
        active = _strip_typst_comments(text) if suffix == ".typ" else text
        if WINDOWS_PATH.search(active):
            raise BuildError(f"Windows-local path in bundle text: {path}")
        if LOCAL_ROOT_PATH.search(active):
            raise BuildError(f"project-root local path in bundle text: {path}")
        for token in ("@local/", "assets/full.typ", "references/"):
            if token in active:
                raise BuildError(f"forbidden local reference {token!r} in {path}")

    _validate_manifest(files)
    _validate_thumbnail(files)


def _source_bytes(sources: dict[PurePosixPath, Path]) -> dict[PurePosixPath, bytes]:
    files = {path: source.read_bytes() for path, source in sources.items()}
    _validate_bundle(files)
    return files


def _read_dist() -> dict[PurePosixPath, bytes]:
    if not DIST.is_dir():
        raise BuildError("dist/universe does not exist; run the builder first")
    symlinks = [path for path in DIST.rglob("*") if path.is_symlink()]
    if symlinks:
        names = ", ".join(path.relative_to(ROOT).as_posix() for path in symlinks)
        raise BuildError(f"generated bundle contains symlinks: {names}")
    return {
        PurePosixPath(path.relative_to(DIST).as_posix()): path.read_bytes()
        for path in DIST.rglob("*")
        if path.is_file()
    }


def _compare(expected: dict[PurePosixPath, bytes]) -> None:
    actual = _read_dist()
    missing = sorted(str(path) for path in expected.keys() - actual.keys())
    unexpected = sorted(str(path) for path in actual.keys() - expected.keys())
    changed = sorted(
        str(path)
        for path in expected.keys() & actual.keys()
        if expected[path] != actual[path]
    )
    if missing or unexpected or changed:
        raise BuildError(
            "dist/universe is stale; "
            f"missing={missing}, unexpected={unexpected}, changed={changed}"
        )
    _validate_bundle(actual)


def _write(expected: dict[PurePosixPath, bytes]) -> None:
    if DIST.exists():
        shutil.rmtree(DIST)
    for relative, data in sorted(expected.items(), key=lambda item: str(item[0])):
        destination = DIST / Path(*relative.parts)
        destination.parent.mkdir(parents=True, exist_ok=True)
        destination.write_bytes(data)
    _compare(expected)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--check",
        action="store_true",
        help="fail if dist/universe differs from the current source inputs",
    )
    arguments = parser.parse_args()
    try:
        expected = _source_bytes(_collect_sources())
        if arguments.check:
            _compare(expected)
            action = "Verified"
        else:
            _write(expected)
            action = "Built"
        size = sum(len(data) for data in expected.values())
        print(
            f"{action} dist/universe: {len(expected)} files, "
            f"{size} bytes, thumbnail included"
        )
        return 0
    except BuildError as error:
        print(f"error: {error}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
