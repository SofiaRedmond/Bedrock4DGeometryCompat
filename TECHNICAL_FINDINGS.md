# Technical findings — Minecraft Bedrock 1.26.60.5

## Evidence from the target executable

The supplied Minecraft.Windows.exe retains strings associated with native custom-geometry parsing/building:

- `geometry.humanoid.custom` and `geometry.humanoid.customSlim`
- `Could not parse geometry file %s`
- `Missing expected geometry file %s`
- `Error: namespaces are not supported for custom geometry: identifier: %s`
- A source path referencing `PersonaGeometryBuilder.cpp`.

This is evidence that native custom-geometry code remains in the client. It does not prove that imported skin packs can reach that code.

## LeviLamina declarations

The LeviLamina 26.60.14 client declarations expose `SkinRepository::_tryLoadSkinPack(pack, loadGeometry, notifyPlayerOnFailure)`, `SkinPack::loadGeometry`, `SkinPack::getGeometryAsset`, and `PersonaPiece::loadGeometryFileJson`.

## Working hypothesis

The first experiment forces `_tryLoadSkinPack`'s `loadGeometry` parameter to `true`, delegating parsing and model construction to Minecraft. This is the narrowest experiment supported by the evidence gathered so far.

It is not yet known whether this boolean is the only gate. Pack trust, manifest handling, skin registration, and geometry identifier selection may still affect the result.

## Probe package

`CompatProbe-legacy-geometry.mcpack` is included in this repository. Its internal JSON references and texture dimensions were checked; the geometry contains a distinct protruding bone for visual verification. Structural validation does not prove Minecraft accepts the pack.

## Next decision

Compile and load the hook in a disposable instance. If the probe bone appears, the load flag was sufficient for this pack. Otherwise inspect LeviLamina logs and trace the next native loading/registration gate. Do not replace the renderer or broaden the scope into geometry repair.
