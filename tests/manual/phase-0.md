# Phase 0 manual test checklist

Client language: ______  Class/level: ______  Date: ______

- [ ] `tools\deploy.ps1` runs without errors and reports the plugin path.
- [ ] `/plugins load A Modern LOTRO UI` prints "A Modern LOTRO UI 0.0.1 loaded" in chat, no errors.
- [ ] `/amlu` and `/modernui` both print the command list.
- [ ] `/amlu debug` opens the debug window; the log shows a "Main: loaded" line.
- [ ] The window can be moved and resized; Escape and the Close button hide it.
- [ ] Ctrl+A / Ctrl+C in the log copies the text (paste into Notepad to check).
- [ ] Clear empties the log.
- [ ] `/amlu verbose` toggles and says so.
- [ ] `/amlu foo` reports an unknown command and prints help.
- [ ] `/plugins unload A Modern LOTRO UI` gives no errors; `/amlu` no longer exists.
- [ ] Load again: no errors, the debug window comes back where you left it (if it was open).
- [ ] Log out and back in: window position and the verbose setting are remembered.
- [ ] Zone through a loading screen with the window open: no errors.
- [ ] (If available) German or French client: strings are translated, position still remembered.
