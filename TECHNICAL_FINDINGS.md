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

The LeviLamina 26.60.14 client declarations contain:

- `SkinRepository::_tryLoadSkinPack(pack, loadGeometry, notifyPlayerOnFailure)`
- `SkinPack::loadGeometry`
- `SkinPack::getGeometryAsset`
- `PersonaPiece::loadGeometryFileJson`

However, the first two relevant SkinPack/SkinRepository methods are marked `MCNAPI` in the generated headers. LeviLamina documents `MCNAPI` as an intentionally unavailable API; the supported route is to request access through `LiteLDev/mcapi-requests`. The attribute must not be stripped or bypassed by pretending the function is exported.

## Build result and blocker

The Windows CI environment is now configured correctly:

- Visual Studio C++ environment: successful
- Xmake 3.0.9 setup and repository update: successful
- LeviLamina 26.60.14 dependency installation: successful
- C++ compilation: successful
- DLL link: failed

The compiler emitted a deprecation warning for `SkinRepository::_tryLoadSkinPack`, then the linker failed with:

```
LNK2019: unresolved external symbol
SkinRepository::_tryLoadSkinPack(gsl::not_null<std::shared_ptr<Pack>>, bool, bool)
```

The exact decorated symbol reported by the linker is:

```
?_tryLoadSkinPack@SkinRepository@@QEAA_NV?$not_null@V?$shared_ptr@VPack@@@std@@@gsl@@_N1@Z
```

This confirms that the function is declared in the SDK headers but is not exported for mods to link against.

## Working hypothesis

The narrowest experiment remains forcing `_tryLoadSkinPack`'s `loadGeometry` parameter to `true`, delegating parsing and model construction to Minecraft. The hook itself cannot be linked until LeviLamina grants access to this function or provides an equivalent supported hook point.

Hooking the public virtual `tryLoadSkinPack(UUID, bool)` is not an equivalent replacement: it receives a UUID and does not expose the `Pack` pointer or the `loadGeometry` switch. Virtual functions are hooked through LeviLamina's generated `$function` thunk aliases, but that does not solve the missing parameter or access to the internal loader.

## Probe package

`CompatProbe-legacy-geometry.mcpack` is included in this repository. Its internal JSON references and texture dimensions were checked; the geometry contains a distinct protruding bone for visual verification. Structural validation does not prove Minecraft accepts the pack.

## Next decision

Request official access to `SkinRepository::_tryLoadSkinPack` through `LiteLDev/mcapi-requests`, including the full decorated symbol above. Once access is granted in the SDK, rebuild and test the probe in a disposable instance. If the probe bone appears, the load flag was sufficient for this pack. Otherwise inspect the next native loading/registration gate. Do not replace the renderer or broaden the scope into geometry repair.
