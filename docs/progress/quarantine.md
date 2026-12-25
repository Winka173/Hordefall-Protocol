# Quarantine Zone (map 26)

## Draft, not switched on: `game/area_quarantine.gd` + `area_quarantine_parts.gd` (344 x 264 m)
A town quarter that was walled in, and then walled again inside. The ring road runs round the old stadium.
Districts and landmarks: The Dome (torn white dome on the pitch, beds in rings, a glass cell in the middle), Intake (queues, gates that measure, bus loop), Ward City (eighteen ward tents by colour), Lab Row (laboratories on wheels, joined by tubes), The Pyres (four furnaces, the lime pit), Sealed Streets (boarded houses, flats), Hope Park (aid that fell from the sky, walls of names, lake), Wash Yard (spray arches, tankers), The Breach (a bulldozer went through the outer wall), Cleared Strip between the walls.
- PASS: qa/clinic_reach.gd with QA_ID=26 (seeds 4415, 53808, 9021): 20 houses, 8 field sites, at most .3 % cut-off ground.
- PASS: qa/regions.gd with QA_ONLY=26 (seeds 53808 and 11), no issues.
- Play view 72 to 147 draw calls; 164 and 172 between the houses of the Sealed Streets. Build 6.1 to 8.1 s with two other games running; not measured on an idle machine.
- Seen in play view: 21 places by day, 16 by night, and from above.
Left: no fight played under the dome.
