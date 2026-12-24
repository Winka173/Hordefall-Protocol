# Interface and phone readability

Done and seen in pictures (Vietnamese and English, phone 2400x1080, 1280x720 with large text):
- Menus drawn up to 17% larger, text at least 18 units, long text shrinks to fit its button (`fit`, `card`, `setting`, `caps` in hud.gd).
- Every catalog name has Vietnamese text: game/names_vi.gd, looked up by locale.gd. qa/words.gd checks the whole catalog.
- Settings show name left and value right. Codex lists, board headers, archive notes, research, locker, ascend, history and map labels reworked.
- Class brief names passive, skill and ultimate. Skills screen shows Identity.text and highlights the leading ultimate.
- Damage numbers option: all, critical, off (main.gd `damage_numbers`, More settings, qa/preferences.gd).
- Before pictures: qa/ui-14-before-phone-vi-*.png. After: qa/ui-14-en-*, ui-14-big-*, ui-14-f0-* (fights).

Fight HUD, compiled and tested, pictures in qa/ui-14-f1-*:
- Health bar starts clear of the cross and brightens under 30%. Second Alpha has its own bar. Damage numbers shrink in a crowd. Event line no longer repeats its own name.

Not done:
- Pickup labels still sit near the player in a crowd. "ON GUN" caption is small. Touch editor text is small.
- No review of building events, vehicles or left-hand layout in a fight.

Tools: qa/screens.gd (66 screens), qa/fights.gd (16 fight views), qa/trace_hud.gd (lists clipped or overlapping text). Both need an isolated profile-exp19 APPDATA.
