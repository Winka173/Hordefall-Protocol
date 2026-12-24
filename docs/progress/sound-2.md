# Sound 2: beasts, gore, far places

Synthesis: `node qa/more_sounds.cjs [folder] [name ...]`, 67 files, mono 16 bit, 22050 Hz, no packages needed. A new file needs one Godot `--import` before audio.gd may name it.

## Keys
Numbers in brackets are takes. `play()` and `warning()` draw one and bend its pitch; callers use the key without the number.

- Beasts: hound_growl (2), hound_bark (3), hound_bite (2), hound_pain (2), mastiff_bark (2), rats (2), boar_squeal (2), boar_grunt (2), bear_roar (2), bear_huff (2), centi_click (2), spider_hiss (2), spider_web, maw_inhale, maw_gulp (2), stag_bellow (2), bat_screech (2), bat_wing (2).
- Timed to the windup in KIT: centi_click0 snaps at 1.0 s, spider_web spits at 0.88 s, maw_inhale closes at 1.66 s.
- Gore: gore_tear (2), gore_bone (2), gore_limb (2), squish (2), fall_metal, fall_wood, fall_water. Default levels are in SOFT, so `g.sound.warning("gore_tear",offset)` is enough.
- Beds (loops): amb_generator, amb_wires, amb_tin.
- Far: far_pack, far_moan, sign_creak (2), shutter (2). One place each: far_box town, far_press industry, far_monitor medical, far_tannoy military, far_hull flood and coast, far_branch wild and hills, far_door containment, far_stones mesa, far_buoy coast, far_knocks hills.
- Stings: sting_find with a find of rank 3, sting_alpha when an Alpha appears. The score steps back for both.

## Where they are called
- beasts.gd: VOICE and CUE only.
- audio.gd: TAKES, FEW (copies per key), SOFT (default level), CRY, LAST_CRY, FALL, take(), sting(). Hounds and mastiffs yelp in landed().
- ambience.gd: BEDS, FAR, FAR_NIGHT, rain on the roof indoors, generator within reach of a powered house or grid. By night the old index only ever reached every other entry of FAR_NIGHT, so the owl never called; it now steps through all.
- feel.gd voice(), reactions_body.gd speak() and the body-fall sound: one line each.

Menu music: drift.wav already loops in the menu, so no second loop was made.

## Measured in node
67 files. Peak -10.2 to -1.9 dB. The loudest 50 ms sit near the older samples. One-shots start and end at zero. The step at the seam of each loop is at most 0.08 of the largest step inside the file.

## Done
Files made, Godot import run once through the queue (all 67 imported), keys registered, hooks above written.

## Unfinished
- hound_bite has no caller. In beasts.gd wound(): `g.sound.warning("hound_bite",from-target)` for gnaw and pounce.
- pounce is shared by the hound and the spider, so the spider barks before its leap. In beasts.gd begin(), use spider_hiss when z.breed==10+SPIDER.
- gore_tear, gore_bone, gore_limb wait for the limb code in gore.gd.

Parse check of all scripts: PASS after the wiring.

## Not run
- Never heard by ear. Judged only by numbers and spectrograms.
- No play test. To run later: qa/feel.gd (sound part) and a fight with each beast.
