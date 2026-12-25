# The sound of the places (25 Dec 2026)

- **Files:** `game/soundscape/`, 60 ogg files, 44.1 kHz, 5.9 MB. `node qa/soundscape.cjs [names]` makes them (about 2 s each, two at a time), `check` measures the coded files, `picture out.png [names]` draws spectra. It borrows filters, hall and meters from `qa/score.cjs`.
- **Beds (20, stereo, 17 to 24 s, all of different length):** suburb, city, clinic, works, rail, harbour, forest, marsh, canyon, snow, burnt, base, lab, reactor, hive, bunker, country, road, wires, and night, which lies over the open regions after dark.
- **Landmarks (18, mono):** falls, maw, fire, transformer, genset, flag, drip, tunnel, static, bell, steam, fan, neon, water, tune (a worn music tape with the theme of the score), clock, creak, flies.
- **Distant calls (22, mono)** next to the older ones in `game/sounds/`. Set per theme, by day and by night.
- **`game/soundscape.gd`** (`g.sound.scape`): `LAND` region to beds and call set, `POINTS` landmarks per region in metres of the plan's drawing, `FIXTURE` what the maps register by themselves (gensets, flags, embers, vents, coolers, wind pumps, bodies), `KIND` reach, level, needs power. Fires that burn in play and repaired generators count as well.
- **Limits:** one bed, one bed over it, rain on a roof, the three loudest landmarks (one per kind), one distant call every 13 to 31 s. Dogs, screams and moans only when nothing is within 17 m and all is calm.
- **Mix:** bus "Scape" feeds "World", so walls, the duck under "Loud" and the volume bar apply. A bed plays at about -38 LUFS, a fight takes up to 9 dB. Rain covers the bed, wind lifts it, a roof takes 7 dB. A pause fades out in 0.2 s and keeps the place. Nothing plays in the menu.
- **`ambience.gd`** now only knows floor, roof and danger. The mutter of the infected went up 4 dB in `feel.gd`, it lay below any bed.
- **No longer used:** amb_wind, amb_night, amb_hum, amb_water, amb_generator, amb_wires (.wav).
- **Test:** `qa/soundscape.gd` builds no map.

- **Ran (25 Dec):** import, parse of all scripts, `qa/soundscape.gd` PASS (33 regions by day and night, 183 landmark places, every loop goes round without a rest, 3 landmarks and 3 beds at most, volume, pause, menu, fight). In real maps (11 and 28, no picture, no fight) the landmarks play at their places, World peaks at -17 dB, a tick costs about 0.01 ms.
- **Not done:** nobody has heard it. Judged by spectra and meters only. No phone. `qa/feel.gd` was adapted to the new beds and not run.
- **Broken things fall silent (25 Dec):** a genset, flag or the like is tied to the target that carries it and stops with it. Not heard by ear.
- **Open:** Outdoor beds share a wind layer, so suburb, road and canyon lie closest together. The score is about 10 dB louder than a bed.
