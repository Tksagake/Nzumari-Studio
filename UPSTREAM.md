# Nzumari Studio upstream baseline

Nzumari Studio is a downstream product fork of MuseScore Studio.

## Selected stable baseline

- Upstream repository: https://github.com/musescore/MuseScore
- Upstream release: `v4.7.8`
- Upstream commit: `f40e076428f6d549a05bb20cba7ac155c449a057`
- Nzumari integration branch: `migration/musescore-4.7.8`
- Product version baseline: `4.7.8`

This branch begins at the upstream release commit. It is intentionally not a merge of the existing Nzumari 5.0.0 development branch: the major-version architecture and source layout differ substantially.

## Downstream rules

- Preserve upstream engraving, notation, playback, import/export, score formats and accessibility behaviour unless a change is explicitly required and tested.
- Keep Nzumari identity, application metadata, themes, onboarding and product-specific functionality in small, reviewable downstream patches.
- Do not copy 5.0-specific source files or build workflows into this branch without checking their 4.7.8 equivalents.
- Keep the original Nzumari 5.0 development history on its existing branches as a reference. Do not force-push or rewrite those branches as part of this migration.
- Record upstream commit, Qt version, compiler, dependency set, build result and known deviations for each Nzumari release.

## Build and release gate

A source branch is not a verified desktop release. Before publishing an installer, complete a native build on the target platform, run the available unit and integration tests, verify score open/save and import/export, test playback, and validate the generated installer and application identity.

The Windows build configuration must be validated with the selected Qt 6.10.2 and MSVC 2022 environment before a release artifact is declared ready.
