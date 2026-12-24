# Marks of a fight and rare moments

Two new files. Nothing here adds a button, a menu or a number on screen.

## game/stains.gd, stains.gdshader

One MultiMesh, one draw, 460 marks at most (152 on low settings). Four rings
reuse their oldest slot, the shader ages every mark, so a quiet street costs
nothing.

- Blood behind a hit body on cars, fences, sandbags and low or plain walls. The
  drops run down for 6 to 11 seconds and dry dark. A face the camera cannot see
  gets the mark on top of the car or the bags. House walls stay with gore.gd. The
  marks go when the thing is shot away or drives off.
- Steps: the hero (through air.gd), companions and infected carry a pool on their
  feet for 12 steps that fade. Some infected walk barefoot. Cripples, a badly hurt
  hero and sliding bodies leave smears. Rain shortens all of it.
- Bullet marks on walls by gun class, burns, frost, acid and forks for energy
  guns and for a fused element. Plain rounds in the ground keep the skid of air.gd.
- After a death: black outline with ash (fire), frost flower, eaten pit, burnt
  fork. In water the fork keeps arcing for four seconds, only to look at. Element
  pools of the fused guns leave their mark as they end.
- Blood on the gun in hand (gun_blood.gdshader) follows the blood that wardrobe.gd
  already keeps for the clothes. Rain washes it (wardrobe.gd), standing water too.
- Squad guns throw real cases through litter.gd.

Blood off removes every blood mark. Blood low keeps steps and pools, no walls.

## game/spectacle.gd

A place is picked when the body dies, after sever.gd has decided what is left of
it. One body per thing, no physics.

- Over fences and sandbags, on bonnets and boots, on a roof after a blast,
  through a front window of a wooden house, on the broken posts of a shot wall, into
  deep water (floats, then sinks), down steep ground. When the thing breaks, the
  body falls.
- A hard hit breaks the fence instead. A body or a thrown living one dents a car
  once per 25 seconds and sets off the alarm that field.gd already has.
- Once per region: the last of a wave falls in half a second of slow time (off with
  low settings or with screen shake off), a burning one runs and lights up to four
  others, a stray horn with blinking lamps, crows settle on a place with five dead
  once the hero is away and leave when he comes back. Kept in op.s.sights.

## Hooks in other files

feel.gd (setup, struck, died, tick, shader warm-up), gun_fx.gd contact, air.gd
graze, haunt.gd steer, machines_fx.gd fire, wreckage.gd reveal_frame.

## Checked

- Parse check of the game scripts, 25 Dec: no error in stains.gd, spectacle.gd or
  the hooked files.
- The one picture run was cut off by a time limit while loading. No picture exists.
  Neither shader (stains, gun_blood) has been seen compiling and no pose, mark or
  moment has been seen in the game. qa/spectacle.gd itself was not parsed either.

## To run later, NOT RUN

- qa/spectacle.gd first with QA_PART=pictures (writes qa/spectacle.png), look for
  shader errors, then rays, moments, limits.
- qa/feel.gd, qa/gore.gd, qa/destruction.gd, qa/lots.gd, qa/persistence.gd after these hooks.
- Frame time in a full wave on a phone, with blood full and many bodies.

## Weak

- The map has no stairs one can walk on. Bodies tumble down slopes and craters.
- Marks and hanging bodies are not saved. A loaded game starts clean.
- Windows only on the old wooden houses. Bonnets only on car models with known
  measures. Unknown low walls get a sitting body, not a hanging one.
- Heights of poses come from reading the models, not from looking at each one.
- Sounds reuse old samples (ice crack for glass) and were not listened to.
