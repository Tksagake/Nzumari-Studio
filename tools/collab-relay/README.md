# Nzumari Studio local collaboration relay

This localhost-only development relay tests live collaboration between Nzumari Studio desktop sessions.

## Build Studio

From a configured Nzumari Windows developer shell, run: .\tools\collab-relay\build-studio.ps1

This uses the same CMake install invocation as the repository's Windows CI build. It requires the existing Qt/MSVC/MuseScore dependency setup.

## Start

1. Install Node.js LTS.
2. In PowerShell, run: .\tools\collab-relay\start.ps1
3. Keep that terminal open.
4. Launch Studio: .\tools\collab-relay\launch-studio.ps1 -StudioExe "C:\path\to\nzumari-studio.exe" -Name "Composer A"
5. Launch a second Studio process with the same room and a different name:

    $env:COLLAB_SERVER = "ws://127.0.0.1:8787"
    $env:COLLAB_ROOM = "nzumari-test"
    $env:COLLAB_NAME = "Composer B"
    & "C:\path\to\nzumari-studio.exe"

Both sessions must open the same score file. Measure edits, full-score structural changes, presence, cursors and selections are relayed in server-assigned sequence order. The relay does not retain snapshots or edit history after clients disconnect. If two people edit the same measure, the later sequenced edit wins.

## Scope and safety

- The relay binds to 127.0.0.1 only. It is not exposed to the LAN or internet.
- There is no sign-in or room authorization in this local test relay. Anyone on the same machine able to connect can join a room.
- Room state is in memory and disappears when the relay stops. This relay is for live-sync testing, not durable score storage or activity history.
- Nzumari Cloud remains the intended authority for user identity, score ownership, sharing permissions, durable revisions and activity history.
- Collaboration is opt-in. Studio does not connect to any collaboration server unless COLLAB_SERVER is explicitly set. Nzumari does not connect to Ploq's hosted service.


## Upstream attribution and licence

The relay protocol validation and presence validation are adapted from specialith/ploq-server. These files retain the upstream project's AGPL-3.0-only licensing; see LICENSE in this directory. The Studio-side collaboration implementation is adapted from specialith/ploq-app (GPL-3.0-only).
