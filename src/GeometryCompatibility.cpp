#include <ll/api/memory/Hook.h>

#include "mc/client/persona/SkinRepository.h"

// Bedrock still exposes the custom-geometry loading path internally. In the
// current client, SkinRepository::_tryLoadSkinPack receives an explicit
// loadGeometry switch. The first prototype restores that switch for imported
// skin packs and leaves all parsing/rendering to the vanilla engine.
//
// This is intentionally a narrow experiment: it does not rewrite geometry,
// textures, UVs, bones, pivots, or animations.
LL_AUTO_TYPE_INSTANCE_HOOK(
    EnableCustomSkinPackGeometry,
    HookPriority::High,
    SkinRepository,
    &SkinRepository::_tryLoadSkinPack,
    bool,
    ::gsl::not_null<::std::shared_ptr<::Pack>> pack,
    bool loadGeometry,
    bool notifyPlayerOnFailure
) {
    // Preserve vanilla behavior when geometry is already enabled; otherwise
    // ask the existing loader to process geometry.json from the skin pack.
    return origin(pack, true, notifyPlayerOnFailure);
}
