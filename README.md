# Bedrock 4D Geometry Compatibility

Experimental LeviLamina client mod for Minecraft Bedrock on Windows x64.

## Target

- Minecraft Bedrock: 1.26.60.5
- LeviLamina: 26.60.14
- Platform: Windows x64

## Current experiment

The mod hooks `SkinRepository::_tryLoadSkinPack` and forces the native `loadGeometry` argument to `true`. Minecraft remains responsible for parsing and rendering the geometry. This is an initial hypothesis, not a confirmed fix.

## Build with GitHub Actions

The workflow at `.github/workflows/build-windows.yml` builds on pushes to `main`/`master`, pull requests, or a manual run. It uses Xmake 3.0+, LLVM/Clang-CL 22, and the LeviLamina 26.60.14 client package. A successful build uploads the `bin/` output as the artifact `Bedrock4DGeometryCompat-windows-x64` for 14 days. The mod packer uses the root `manifest.json` template to generate the native mod package under `bin/`.

The official LeviLamina build instructions use Xmake 3.0+, Clang-CL, and MSVC's Windows SDK/runtime on Windows. The workflow follows the current LeviLamina mod-template conventions.

## First in-game test

1. Use a disposable LeviLauncher instance matching the target versions.
2. Download the workflow artifact, extract it, and copy the generated `Bedrock4DGeometryCompat` mod folder into that instance’s `mods` directory (or use the normal LeviLamina mod installation method).
3. Import `CompatProbe-legacy-geometry.mcpack`.
4. Select `GeometryProbe` in the skin picker.
5. Check whether the distinct protruding `geometry_probe` bone appears.

A successful compile only proves that the source builds against the selected SDK. The in-game probe is still required to verify that the hook restores the intended loading behavior.

## Scope

Restore the game's native custom-geometry loading path only. UV repair, proportion changes, animation editing, model correction, or an alternative renderer are out of scope.
