# Mercy Clinic (map 2) and the modern kit

Modern city, about 330 x 278 m, eight districts. Files: `game/area_clinic.gd` (plan), `game/area_clinic_parts.gd` (set pieces), `game/area_modern.gd` (shared kit, see `docs/study/modern-kit.md`).

| District | Ground | Boundary | The one thing to remember |
|---|---|---|---|
| Emergency Court | pale slabs, dark apron, hatching | kerb, jersey barriers | five ambulances in a ring round the relay, bed tower with its east end torn open |
| The Wards | concrete, lawns in kerbs, setts | steel palisade with sliding gates | four wards one runs through, a drained pool full of beds |
| Triage Camp | car park in faded red, yellow, green | chain-link, tape | tents pitched by triage colour across the parking bays |
| Nurses' Homes | slabs, painted ball court, gravel | brick and railings | sheets on the line spell STAY OUT |
| Cold Store | wet tar, steel, ground eaten by acid | palisade | cooling trailers and the rows in front of them, a brick flue |
| Last Flight | tar, gravel, deck | chain-link, hoarding | stretchers waiting in two rows for a helicopter |
| Pharmacy Street | red setts, tar behind the shops | hoarding, bollards | the queue without its people |
| Chapel Garden | grass, setts, beds | low brick wall | wall of photographs and candles |

## Shared edits
- `art/materials.gd`, `art/paint.gdshaderinc`: paint category CONCRETE (no planks, no roof tiles).
- `wreckage.gd`: torn parts keep the paint category of their house (`finish`).
- `district.gd`: a house takes the kit's skin when the plan has `MODERN`. Plans without it, and streets, take the old path.
- `area_build.gd`: a fourth list per square for the kit; a plan may have `calm(p)` to keep ground empty of filler.

## State, 25 Dec 00:25: written, NOT switched on
- Map 2 still plays as the old street. To switch it on, add `2:"res://area_clinic.gd",` to PLANS in `game/area.gd`.
- Seen: the kit's showroom (`qa/modern-kit.png`) and one overhead picture of roads, grounds and houses (`qa/clinic-over.png`, 24 Dec 23:41). That picture is from before the set pieces compiled, so it shows none of them, and its warm slab colours have been changed since.
- `area_clinic_parts.gd` had one compile error (a function named `sign`), renamed. It has not been seen running since. The last picture run was cut off at 120 s before the clinic was drawn.
- `calm(p)` and the cooler ground tints: written, not seen.

## To run later (NOT RUN)
`qa/clinic_reach.gd` (3 seeds), regions, layout, lots, rooms, landmarks (also proves layouts 2-5 unchanged), sectors, sections, destruction, reload. None ran after the shared edits. No day, night, phone or indoor pictures, no draw calls, no build time.
Pictures: `qa/clinic_shot.gd` (QA_SPOTS, QA_LIGHT, QA_MAPS=2).
