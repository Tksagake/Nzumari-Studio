/*
 * SPDX-License-Identifier: GPL-3.0-only
 * MuseScore-Studio-CLA-applies
 *
 * MuseScore Studio
 * Music Composition & Notation
 *
 * Copyright (C) 2025 MuseScore Limited and others
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License version 3 as
 * published by the Free Software Foundation.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <https://www.gnu.org/licenses/>.
 */

#pragma once

#include <QObject>
#include <qqmlintegration.h>

#include "modularity/ioc.h"
#include "iappshellconfiguration.h"

namespace mu::appshell {
class WelcomeDialogModel : public QObject, public muse::Contextable
{
    Q_OBJECT

    Q_PROPERTY(QVariant currentItem READ currentItem NOTIFY currentItemChanged)

    Q_PROPERTY(bool showOnStartup READ showOnStartup WRITE setShowOnStartup NOTIFY showOnStartupChanged)

    QML_ELEMENT

    muse::GlobalInject<IAppShellConfiguration> configuration;

public:
    WelcomeDialogModel();

    Q_INVOKABLE void init();

    QVariantMap currentItem() const;

    bool showOnStartup() const;
    void setShowOnStartup(bool show);

signals:
    void currentItemChanged();
    void showOnStartupChanged();

private:
    QVariantMap m_currentItem;
};
}
