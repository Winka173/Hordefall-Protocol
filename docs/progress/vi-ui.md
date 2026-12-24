# Vietnamese for menus, HUD, guns and skills (25 Dec 2026)

Glossary: `docs/Glossary-vi.md`. Written and checked by reading and with node scripts. Not seen on a screen.

## How text gets translated
- `hud.label`, `fit`, `caps`, `text_width` send every string through `Locale.vi`. It looks at whole phrases first, then at parts split by two spaces, with a number before or after.
- Order: `PHRASES`, `LABELS`, `GEAR` (new, guns, classes and skills, any case), then `names_vi.gd`, then sentences shown in capitals.
- Pairs written in the code (`Post.w`, `"English|Việt"`, `*_VI` lists) do not pass through the dictionary.

## Counts
| | Before | After |
|---|---|---|
| Rows in `locale.gd` | 1229 | 1378 |
| Interface words with no Vietnamese | 76 | 0 found |
| Rows reworded in `locale.gd` | | 185 |
| Lines reworded in other files | | about 140 |
| Duplicate keys, broken placeholders | 1 (`CONTINUE` in two tables) | 0 |

17 of the new rows are place names of the suburb and farm areas, added by the area helpers.

## Fixed on the way
- The counter of the classic modes read "12 TRÁI" (left as a direction). Now "12 INFECTED LEFT" / "12 ZOMBIE CÒN LẠI".
- The keyboard hint said "LỬA" for the fire button. Now "BẮN".
- One gun had two names on the bag screen and in the fight (22 guns). Now one.
- "Giảm 6% sát thương" could mean dealing less. Now "Đỡ 6% sát thương". The English lines say "damage taken".
- Alpha was "trùm" in some places and "Alpha" in others. Now Alpha.
- English gun lines mixed "Freeze" and "Burns". Now all "Freezes", "Burns". "Regen after kills" is "Heals after kills", "DODGE ROLLS" is "DASHES", note "MED BAG" is "MEDKIT".

## Left alone on purpose
- Signs painted in the world, area and street names, the diary pages, `names_vi.gd`, developer readouts of the encounter lab.
- `names_vi.gd` still holds the older gun and skill words. `GEAR` wins over them, so nothing shows twice.

## Needs a screen
- Merged gun names: "TIỂU LIÊN ĐÔI RUỘT SÚNG SĂN TỰ ĐỘNG" is the longest. Bag title and fight card.
- "HUÂN|CHƯƠNG" over two lines in the completion board.
- "ZOMBIE CÒN LẠI" in the 280 wide counter at the largest text size.
- Class page: the sentence under the name, two lines at most.

## To run later (NOT RUN)
- `qa/words.gd` (new words added), `qa/bag_screen.gd`, `qa/combos.gd`, `qa/prestige.gd` with QA_LANG=1.

## State at the end
- Done: glossary, `locale.gd`, wording in 25 other scripts, new words in `qa/words.gd`.
- Unfinished: `names_vi.gd` has other wordings for some of the same words. The dictionary in `locale.gd` wins on screen for capitals.
- Parse check started twice with `pc.sh`. No parse error was printed, but it stopped at the 60 s limit before PASS or FAIL. So it is not confirmed. A node script checked quotes, commas, duplicate keys and row lengths.
