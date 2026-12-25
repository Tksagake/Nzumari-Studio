/*
 * SPDX-License-Identifier: GPL-3.0-only
 *
 * Nzumari Studio real-time collaboration module.
 */
#include "collabmodule.h"

#include "internal/collabsyncservice.h"

using namespace mu::collab;

std::string CollabModule::moduleName() const
{
    return "collab";
}

void CollabModule::registerExports()
{
    m_syncService = std::make_shared<CollabSyncService>(iocContext());
}

void CollabModule::resolveImports()
{
    // Nzumari Cloud remains responsible for identity, score sharing and permissions.
    // The first local-relay milestone deliberately exposes no Ploq account or invite UI.
}

void CollabModule::onAllInited(const muse::IApplication::RunMode& mode)
{
    if (mode == muse::IApplication::RunMode::GuiApp && m_syncService) {
        m_syncService->init();
    }
}

void CollabModule::onDeinit()
{
    if (m_syncService) {
        m_syncService->deinit();
    }
}
