# Dawn Field (map 29) on a free ground plan

## What it is
- Files: `game/area_dawn.gd` (plan), `game/area_dawn_parts.gd` (runways, aircraft, hangars, tower, tanks, stands, outer fence), `game/area_dawn_camp.gd` (terminal, battery, barracks, triage track, kerbs, fences, scenes). The only shared file edited is `game/area.gd`: one entry in `PLANS`.
- 322 x 302 m between the outermost points of a star-shaped outline, about 76,000 square metres inside it. Two runways cross beside the call point.
- Eight districts, one idea each:
  - LANDING ZONE: the queue for the last flight, still laid out in front of an empty landing point.
  - TERMINAL: a glass hall one runs through, with the departure board still lit and luggage as a barricade. Search lanes, car park, office wing.
  - HANGAR ROW: three open hangars, one of them a ward.
  - GARRISON: barracks, a fenced pen, a line of spray frames.
  - MISSILE STANDS: launchers on slabs in gravel, one missile stuck halfway out, aircraft behind earth banks.
  - FUEL FARM: one tank burst.
  - LAST TRANSPORT: a broken aircraft one walks through, cargo under parachutes, a field of graves.
  - TRIAGE TRACK: cots in the lanes of a running track, tents on the pitch.
- Houses use the modern kit (`MODERN=true`). Houses on grass get a slab and a path to their road. Hard floors end at the fence and get kerbs. Plots have steel pales, mesh, concrete blocks, rails or tape, with gaps left in every line.
- Loose scatter is mostly replaced by small scenes with calm ground between.

## Run on the first, smaller plan (262 x 211 m, before the extension)
These say nothing certain about the present map.
- PASS: `dawn_reach` (seeds 9021 and 777 seen in the output, whole run passed on 4415, 53808, 9021, 777), `layout` (story and arcade), `landmarks` (map 29 only, three seeds), `sectors` (map 29, 8 seeds).
- `regions` (map 29): 6 of 8 seeds clean. Two faults on seeds 31 and 7292 were edited; seed 31 and 7292 were then clean, the other seeds were not repeated.
- Load 3.7 to 12.5 s against 3.6 to 4.5 s for Dry Dock on a busy machine. Play camera 62 to 163 draw calls.

## Since the extension
- Seen in the game: `qa/dawn-over.png` (overhead, all districts and houses) and `qa/dawn-day-29.png` (play camera: terminal, car park, search lanes, office wing, pen, barracks yard, two launchers).
- Written after those pictures, not run and not seen: concrete material on barracks, terminal and barriers, poured concrete floors in garrison and terminal, closer fence panels, desks and cots in the office wing, moved revetments, one moved house, moved entrances. The last picture runs ended early: once at the 120 s limit, twice because `area_pine.gd`, being edited by its owner, asked for a missing file. The parse check gave no result either.
- Never seen at the play camera: the running track, the graves, the parachute cargo. No night, phone or indoor picture of the present map; `qa/dawn-night-29.png` shows the old one.
- A script outside the engine compared house, road, fence and spawn positions on paper. It is no replacement for the path tests. It still names one revetment that touches the edge of runway 14.

## To run later: NOT RUN on the present map
`dawn_reach` (reach and the way of the final Alpha), `regions`, `layout`, `lots`, `rooms`, `landmarks`, `sectors`, `advance`, `departure`, `endless`. The evacuation scenes, load time, draw calls and a real phone are unmeasured too. `lots`, `rooms`, `advance`, `departure` and `endless` were not finished on the smaller plan either.
