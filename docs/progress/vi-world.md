# Vietnamese of the world

## What was made
- `game/names_vi.gd`: about 70 stiff or conflicting terms reworded, then brought in line with `docs/Glossary-vi.md`. Added names of about 130 districts, all fixtures and materials (they also appear as causes of death), damage sources, words of the older modes. `PATTERNS` holds phrases with a number in them; "#" stands for the number.
- `game/voices.gd` (new): 98 radio lines in English and Vietnamese (ten of them for the later monsters were added by another helper), and 40 signs, wall writings and notes for each of the ten kinds of land.
- Spoken lines wait 48 s at the start of a region, then 58 to 88 s between lines, five per region at most. They are silent while enemies attack or a warning is up, and for 9 s after another radio call.

## How text is found
`Locale.vi(s)` looks in `PHRASES` and `LABELS` of `locale.gd` first, then in `names_vi.gd`. A term in both files must read the same. All keys in `names_vi.gd` are lower case.

## For map builders
- `preload("res://voices.gd").mark(habitat,roll)` returns `{"kind","en","vi"}`; kind is `s` sign, `w` wall writing or `n` note. A third argument picks one kind.
- `text(habitat,roll,language)` returns only the sentence. Habitat numbers are those of `Tactics.HABITAT`.
- No map uses these texts yet.

## Small edits in files of others
`haunt.gd` (three lines that run the voices), `last_hits.gd`, `logs.gd`, `codex.gd`, `routes.gd` (`ITEMS_VI`, `SITES_VI`), `beasts.gd`, `breeds.gd` (wording only).

## Still weak
- `EXPLOSIVE`, `WINS`, `LOOT RECOVERED` and two region descriptions differ between `locale.gd` and `names_vi.gd`; the locale text wins for the capital form.
- Catalog tables that are never shown (encounters, building notes, troops) keep some English.
- Names of roads and most building signs in the area files are English only.
- New area files need their district names added here.

## Checked
Outside the engine, with small scripts: no duplicate keys, line lengths, repeated lines, district names against both dictionaries.
The Godot parse check waited in the shared queue without getting a place, so `voices.gd`, the hook in `haunt.gd` and `names_vi.gd` have NOT been parsed by the engine.

## To run later: NOT RUN
Parse check of all scripts first, then `qa/words.gd`, `qa/lots.gd`, `qa/atmosphere.gd`, `qa/events_mix.gd`. The spoken lines have not been heard or seen in play: check the timing, the silence in fights and whether long Vietnamese lines fit on a phone.
