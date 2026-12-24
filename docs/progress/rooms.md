# Secret rooms and building modules

In game (new region version only, old saves unchanged): `game/annex.gd`, `annex_parts.gd`, `hidden_parts.gd`, `hidden_tales.gd`, `cellar.gdshader`.
- Modules: garage with roller door, glass house, fire escape, standpipe valve, roof tank, partition with doorway, landing as cover, back door, rear windows/vents/meters.
- Secrets: cellar under a rug, room behind shelves, sealed container, coded bunker (code found on a courier). Codex group, map marker once seen, save and restore.
- Hooks: scenery, district, front, story, interface, locale, atlas; `qa/words.gd`.

Seen in pictures: garage, glass house, fire escape, valve, cellar, container, bunker (closed, open, blasted, by day).
Status of tests: see the end of this file.

Not done / to check
- Shelf room: not found on the maps photographed, may be too rare. Widen its conditions in `annex.gd` if `qa/annex.gd` reports so.
- Night pictures, partition and landing close up, rear wall siding.
- Full regression list (layout, sections, destruction, landmarks, sectors, regions, rooms, lots, bypass, paint, legacy, survive, soak).
Tools: `qa/annex.gd` (test), `qa/annex_shot.gd` (contact sheets, QA_WHAT / QA_MAPS / QA_LIGHT).
