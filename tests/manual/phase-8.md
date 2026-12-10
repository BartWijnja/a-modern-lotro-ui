# Phase 8: release test plan (everything, before 1.0.0)

Work through these in order; each links to its detailed checklist. Note the client
language, class and level for each session, and run `/amlu savelog` at the end of each one
("lees het log" lets Claude read it from disk).

1. [ ] Install from the zip: `.\tools\package.ps1`, unzip `dist\AModernLotroUI-v0.8.0.zip`
       into `Documents\The Lord of the Rings Online`, set auto-load in `/plugins manager`, relog.
       The plugin manager shows the icon and description.
2. [ ] Phase 0 basics: `tests/manual/phase-0.md` (load, unload, debug window, commands).
3. [ ] Player/target/class frames: `tests/manual/phase-1.md` (Guardian and Champion).
4. [ ] Options and profiles: `tests/manual/phase-2.md`.
5. [ ] Fellowship and raid: `tests/manual/phase-3.md` (needs a group).
6. [ ] Auras and cooldowns: `tests/manual/phase-4.md`.
7. [ ] Action bars: `tests/manual/phase-5.md`.
8. [ ] Bags and wallet: `tests/manual/phase-6.md`.
9. [ ] Skin and the game's own windows: `tests/manual/phase-7.md` (needs a game restart).
10. [ ] Performance: a busy area or raid with all modules on: no noticeable FPS drop.
11. [ ] Global UI Scale at 100% and at a large value: everything stays readable.
12. [ ] German or French client (if available): strings translated, decimal commas, settings load.
13. [ ] Open questions in `CLAUDE.md` §10 answered (the probe output helps).

Then: choose a license, bump to 1.0.0, tag `v1.0.0`, upload the zip to LoTROInterface, and
rebuild with `-CompendiumId` once the site assigns an id.
