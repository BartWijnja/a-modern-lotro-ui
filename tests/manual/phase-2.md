# Phase 2 manual test checklist

Client language: ______  Class/level: ______  Date: ______

Opening
- [ ] `/amlu options` opens a window "A Modern LOTRO UI: options" with tabs General, Unit frames, Class, Profiles, About.
- [ ] Clicking a tab switches content; the selected tab is gold. Long tabs scroll with the scroll bar.
- [ ] Escape and the close button close it; it reopens where you left it.

Controls (please report any that don't respond)
- [ ] Checkboxes ("Show"): ticking/unticking hides and shows the frame at once.
- [ ] Sliders (Scale, Opacity, Width): dragging changes the frame live; the value shows on the right.
- [ ] Choice buttons (text formats, language, fonts): clicking opens a small menu (or cycles to the next value).
- [ ] Colour rows: the three sliders (red, green, blue) change the swatch and, a moment later, the frames.

Unit frames tab
- [ ] Scale 1.5: the player frame grows; the class resource box stays attached right below it.
- [ ] Opacity 50%: the frame becomes see-through.
- [ ] Width 320: bars get wider.
- [ ] Morale text "82%" / "12.3k / 15k  82%" shows on the bar.

Class tab
- [ ] Unticking "Attach below the player frame" keeps the box where it is; ticking re-attaches it.

General tab
- [ ] Language "Deutsch": the window and frames switch to German (numbers with a decimal comma); switch back.
- [ ] Fonts: names in Book Antiqua / Verdana; numbers in Arial (report if a font looks unchanged).
- [ ] "Reset all colours" asks "Click again to confirm" and only resets on the second click.
- [ ] "Reset all frame positions" (two clicks) puts frames back.

Profiles tab
- [ ] Create profile "Raid": frames go back to defaults; chat confirms.
- [ ] Rename it, switch back to your character's profile with "Profile in use": your old layout returns.
- [ ] "Copy settings from" + "Copy into this profile" (two clicks) copies a layout.
- [ ] Delete a profile (two clicks); the one in use can't be deleted (it isn't offered).
- [ ] Log in on another character: it keeps its own profile; you can pick the shared one.

Look and feel
- [ ] Bar numbers and labels are larger than before and easy to read; the numbers have a dark shadow.
- [ ] In combat a small red square appears next to your level, besides the red trim.
- [ ] Out of combat with full morale and power, the player frame (and class box) fades to about 40% after ~2 s; taking damage or entering combat brings it back at once. "Fade when idle" can be switched off per frame.
- [ ] Champion: at 5 fervour the pips get an orange glow with a short flash when they fill up.
- [ ] Option tabs brighten when you hover over them.

Robustness
- [ ] No red errors while using any control; `/amlu savelog` afterwards and say "lees het log".
- [ ] Settings survive `/plugins unload AModernLotroUI` + load, and a relog.
- [ ] Global UI scale large: the options window stays readable.
