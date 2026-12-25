# SPDX-License-Identifier: GPL-3.0-only
# Nzumari Studio collaboration module; sync protocol adapted from Ploq.

muse_create_module(collab)

target_sources(collab PRIVATE
    collabhooks.cpp
    collabhooks.h
    collabmodule.cpp
    collabmodule.h
    internal/account.cpp
    internal/account.h
    internal/browsersignin.cpp
    internal/browsersignin.h
    internal/collabsyncservice.cpp
    internal/collabsyncservice.h
    internal/collabuiactions.cpp
    internal/collabuiactions.h
    internal/credentialstore.cpp
    internal/credentialstore.h
    internal/cursorlayer.cpp
    internal/cursorlayer.h
    internal/measurexml.cpp
    internal/measurexml.h
    internal/scoreanchor.cpp
    internal/scoreanchor.h
    internal/selectionrects.cpp
    internal/selectionrects.h
    internal/sharecontroller.cpp
    internal/sharecontroller.h
)

find_package(Qt6 REQUIRED COMPONENTS WebSockets GLOBAL)
target_link_libraries(collab PRIVATE
    Qt::WebSockets
    Qt::Network
    Qt::Widgets
    Qt::Quick
    muse::draw
    engraving
    notation
    project
)

if (WIN32)
    target_link_libraries(collab PRIVATE Advapi32)
elseif (APPLE)
    target_link_libraries(collab PRIVATE "-framework Security" "-framework CoreFoundation")
endif()

set_source_files_properties(internal/credentialstore.cpp PROPERTIES SKIP_UNITY_BUILD_INCLUSION ON)
