# Phase 7 manual test checklist: skin and the game's own windows

Client language: ______  Date: ______

Hiding the game's windows (Options > General)
- [ ] "Hide the game's morale/power window" hides the default vitals; unticking brings them back.
- [ ] Same for the target window and the fellowship window.
- [ ] With them hidden, `/plugins unload AModernLotroUI` brings all of them back.

Skin
- [ ] `tools\deploy.ps1` reports "Skin deployed to ...\ui\skins\AModernLotroUI" (and "Generating skin images..." the first time).
- [ ] Restart the game; Ctrl+O > UI Settings > Current User Skin lists "A Modern LOTRO UI". (If it's missing, the XML failed to parse: report it.)
- [ ] With the skin selected, game windows (e.g. the character panel, options, quest log) have the dark brown background with a gold trim and title bar.
- [ ] Report windows that look broken (stretched, misaligned or grid-patterned pieces); a screenshot helps. A grid pattern means an image file wasn't found.
- [ ] Switch back to the default skin: everything returns to normal.
