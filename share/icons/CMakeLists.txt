# SPDX-License-Identifier: GPL-3.0-only
# MuseScore-Studio-CLA-applies
#
# MuseScore Studio
# Music Composition & Notation
#
# Copyright (C) 2022 MuseScore Limited and others
#
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License version 3 as
# published by the Free Software Foundation.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with this program.  If not, see <https://www.gnu.org/licenses/>.

include(GetPlatformInfo)

if (OS_IS_MAC)
    # See also SetupIconComposerIcon.cmake

    install(FILES AppIcon/MS4_AppIcon.icns RENAME MsczIcon.icns DESTINATION ${Mscore_SHARE_NAME}${Mscore_INSTALL_NAME})
    install(FILES AppIcon/MS4_AppIcon.icns RENAME MscxIcon.icns DESTINATION ${Mscore_SHARE_NAME}${Mscore_INSTALL_NAME})

elseif(OS_IS_WIN)
    # See also windows_icons.rc

    if (WIN_PORTABLE)
        install(FILES ${PROJECT_BINARY_DIR}/NzumariStudio.ico RENAME appicon.ico DESTINATION ${CMAKE_INSTALL_PREFIX}/../AppInfo)
        install(FILES ${PROJECT_BINARY_DIR}/NzumariStudio_16.png RENAME appicon_16.png DESTINATION ${CMAKE_INSTALL_PREFIX}/../AppInfo)
        install(FILES ${PROJECT_BINARY_DIR}/NzumariStudio_32.png RENAME appicon_32.png DESTINATION ${CMAKE_INSTALL_PREFIX}/../AppInfo)
        install(FILES ${PROJECT_BINARY_DIR}/NzumariStudio_128.png RENAME appicon_128.png DESTINATION ${CMAKE_INSTALL_PREFIX}/../AppInfo)
        install(FILES ${PROJECT_BINARY_DIR}/NzumariStudio.ico RENAME mscz.ico DESTINATION ${CMAKE_INSTALL_PREFIX}/../AppInfo/FileTypeIcons)
        install(FILES ${PROJECT_BINARY_DIR}/NzumariStudio_512.png RENAME mscz.png DESTINATION ${CMAKE_INSTALL_PREFIX}/../AppInfo/FileTypeIcons)
        install(FILES ${PROJECT_BINARY_DIR}/NzumariStudio.ico RENAME mscx.ico DESTINATION ${CMAKE_INSTALL_PREFIX}/../AppInfo/FileTypeIcons)
        install(FILES ${PROJECT_BINARY_DIR}/NzumariStudio_512.png RENAME mscx.png DESTINATION ${CMAKE_INSTALL_PREFIX}/../AppInfo/FileTypeIcons)
    endif()

elseif(OS_IS_LIN)
    install(FILES ${PROJECT_SOURCE_DIR}/resources/branding/nzumari-icon.svg
            RENAME nzumari-studio${MUSE_APP_INSTALL_SUFFIX}.svg
            DESTINATION share/icons/hicolor/scalable/apps)

    install(FILES ${PROJECT_SOURCE_DIR}/resources/branding/nzumari-icon.svg
            RENAME application-x-musescore${MUSE_APP_INSTALL_SUFFIX}.svg
            DESTINATION share/icons/hicolor/scalable/mimetypes)
    install(FILES ${PROJECT_SOURCE_DIR}/resources/branding/nzumari-icon.svg
            RENAME application-x-musescore${MUSE_APP_INSTALL_SUFFIX}+xml.svg
            DESTINATION share/icons/hicolor/scalable/mimetypes)

    # Note: Must now run "gtk-update-icon-cache" to set the new icons.
endif()
