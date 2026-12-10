# Phase 3 manual test checklist: fellowship and raid frames

Client language: ______  Class/level: ______  Date: ______

Fellowship (needs at least one other player)
- [ ] Not in a group: no fellowship frame (with `/amlu unlock` an empty "Fellowship" handle shows so you can place it).
- [ ] Join a fellowship: a frame on the left lists the other members (not you) with name, level, morale "85%" and a thin power bar.
- [ ] The leader has a small gold square before their name.
- [ ] Morale and power update live when members take damage or heal.
- [ ] A dead member shows "Dead" and a grey bar; a disconnected member shows "Offline" within ~2 s.
- [ ] Clicking a member targets them (report if nothing happens: click-to-target relies on an unverified control).
- [ ] A member leaving or joining updates the list at once; leaving the fellowship hides the frame.
- [ ] Options → Group: "Include yourself" adds you to the list; scale/opacity/width work.

Raid (if you can join one with 7+ members)
- [ ] From 7 members a compact grid appears (6 columns by default); the fellowship frame hides.
- [ ] Names sit on the morale bars; dead/offline show in the cell; the leader is marked.
- [ ] Options → Group: columns, cell width/height and "Show from this many members" relayout the grid.

Robustness
- [ ] No red errors when members zone, die, go offline, or when the group disbands; `/amlu savelog` afterwards.
