# StarHopper7800

New Atari 7800 game project scaffold using 7800basic and CMake.

## Project Layout

- src/: game source and assets
- cfg/: build and cart config files
- docs/: design notes and screenshots
- tools/: helper scripts for asset prep
- releases/: packaged ROM outputs

## Prerequisites

- CMake 3.20+
- 7800basic installed locally

## Configure

Option 1: pass BASIC7800_DIR directly

cmake --preset default -DBASIC7800_DIR=/path/to/7800basic

Option 2: export BASIC7800_DIR first

export BASIC7800_DIR=/path/to/7800basic
cmake --preset default

Option 3: keep 7800basic.sh available on your PATH

cmake --preset default

Optional: create a local preset

- Copy CMakeUserPresets.example.json to CMakeUserPresets.json
- Update BASIC7800_DIR in CMakeUserPresets.json
- Use:

cmake --preset local
cmake --build --preset local

## Build

cmake --build --preset default

Build outputs are written to:

- build/output/starhopper7800.a78
- build/output/starhopper7800.bin

## TMX Workflow (Tiled -> 7800basic)

If you update map assets in Tiled, normalize the TMX before building:

chmod +x tools/fix_tmx_for_7800basic.sh
./tools/fix_tmx_for_7800basic.sh src/graphics/title.tmx

This script rewrites the TMX into a 7800basic-friendly format and creates a backup:

- src/graphics/title.tmx.bak

## Banking Plan

See the project bank layout proposal in:

- docs/BANKING_PLAN.md

## Starter Source

The initial main source file is:

- src/starhopper7800.bas

Update this file as gameplay code is implemented.
