# Alphas: what each one has of its own

Data: `game/alpha_script.gd`. Engine: `game/alpha_signs.gd`. Props: `game/alpha_props.gd`. Last seconds: `game/alpha_deaths.gd`. Test: `qa/alpha_signs.gd`.

Before: 40 of the 46 Alphas drew their whole fight from one pool of about 50 moves. "Own before" lists what no other Alpha did.
The signature comes once in a round, first in phases 2 and 3, and twice in a round of phase 3.
"Stops it" is what interrupts it (ice .3 s, shock .55 s, fire .9 s; then 11 s immune). A burst weak point stops every one of them.

| # | Alpha | Shared moves before | Own before | Signature | What the player does | Stops it | Phases 2 / 3 |
|---|---|---|---|---|---|---|---|
| 0 | Behemoth | charge slam breach | horde through broken walls | plough: wall of torn earth with one gap | find the gap | ice | gap changes sides twice / rubble stays |
| 1 | Warden | bash guard charge | frontal shield | cell: three gratings fall round the player, then a blow | leave by the open side | ice | he runs in as well |
| 2 | Butcher | sweep charge bleed | nothing | cleaver: thrown, comes back over the new place | sidestep, step away again | ice | two / three cleavers |
| 3 | Colossus | slam wave crush | nothing | topple: falls over, lies open 3 s | leave to the side | ice | rolls to one / both sides |
| 4 | Bone Titan | shell slam charge | regrown armour | recall: ribs planted behind the player fly home | shoot a rib or leave the fan | ice | 4 / 5 ribs, each one mends the shell |
| 5 | Crusher King | siege crush breach | nothing | press: closes from both sides | run along the corridor | shock | faster / then crosswise |
| 6 | Juggernaut | charge wave rush | impact armour | freight: does not stop until a wall does | lure it into a wall (3.4 s stun) | shock | one / two turns more |
| 7 | Executioner | execute rush crush | nothing | verdict: the line follows, then locks | wait, then step out | ice | cross cut / split tip |
| 8 | Fuel King | fuel ignite inferno | nothing | fuse: burning trail forks at the player | leave between the forks | fire, goes off in his hands | 3 / 4 forks |
| 9 | Storm Tyrant | bolt shock emp | nothing | hunt: lightning at every step | keep running | ice | 5 / 6, also ahead |
| 10 | Plague Lord | acid spore plague | nothing | miasma: one slice of clean air | get into the slice | ice | changes sides / twice, pools |
| 11 | Frost Monarch | frost hail freeze | nothing | whiteout: shelter behind an ice pillar | hide, then leave it | fire | the shelter comes down / two |
| 12 | Corrosion Emperor | corrode acid | nothing | sump: ground gives way like a chessboard | change squares | ice | a third round |
| 13 | Inferno Beast | inferno ignite fuel | nothing | loop: runs a ring of fire, one side last | out before it closes | ice | faster / runs through the open side too |
| 14 | Thunder Colossus | shock wave emp | nothing | clap: left half, right half | cross in front of it | ice | 3 / 4 claps |
| 15 | Volatile Alpha | chain crush | nothing | charges: round the player one by one | into the fresh crater, or shoot them early | ice | 5 / 6 |
| 16 | Hive Mother | nest acid brood | nests | clutch: eggs hatch unless destroyed | go to them; all broken = rest | fire | 4 / 5 eggs |
| 17 | Parasite Queen | parasite leap nest | nothing | leech: tendril that holds and drinks | get far away or behind a wall | fire | faster |
| 18 | Devourer | feed sweep charge | eats its own | inhale: pulls everything in, then bites | walk against it, out of the cone | ice | bites wider |
| 19 | Flesh Architect | wall brood nest | walls | loom: pillars with strands between | burn or break one, leave there | fire | 4 pillars / crossed |
| 20 | Blood Matriarch | bleed drain sweep | heals by blood | scourge: lash after lash | keep changing direction | ice | 4 / 5 lashes |
| 21 | Spore Titan | spore plague acid | nothing | drift: a cloud that follows | lead it away or light it | fire | 2 / 3 clouds |
| 22 | Symbiote Prime | link drain shell | nothing | limb: its arm fights on alone | kill the arm = rest | fire | quicker |
| 23 | Brood King | brood rally parasite | nothing | crossing: brood runs through in rows | step from row to row | shock | 4 / 5 rows |
| 24 | Apex Predator | leap sweep rush | nothing | feint: jumps past, comes from there | turn round | shock | twice / three times |
| 25 | Burrower | burrow breach ambush | nothing | tunnel: a ridge that bends after the player | zigzag, then off the spot | ice | 4 / 5 legs |
| 26 | Ripper | rush bleed leap | nothing | shred: five cuts draw a star | step into its heart, the first cut goes through the player | shock | 4 cuts / whole star |
| 27 | Night Stalker | cloak ambush sweep | invisibility | shades: dark, three shadows meet | leave between two | shock | again, turned |
| 28 | Phantom | blink shock ambush | nothing | images: copies circle, then it falls in | stand, then go | shock | again |
| 29 | Pursuer | charge rush leap | nothing | hound: does not stop coming | keep away, sidestep the lunge | ice | 3 / 4 lunges |
| 30 | Screamer King | call rally surge | nothing | crescendo: in front, then all the rest | behind, then in front | ice | 3 / 4 cries |
| 31 | Hive Commander | reinforce link rally | nothing | crossfire: pods and escort fire at one mark | break a pod, leave the lines | shock | two / three volleys |
| 32 | Warbringer | wave crush chain | nothing | march: rows in front of its feet | step between rows or to the side | ice | longer / wider |
| 33 | Siege Master | siege reinforce breach | nothing | raze: shells for everything to hide behind | leave cover | shock | more shells |
| 34 | Guardian | guard link shell | protects others | ward: tied to one of its own, takes a third | kill that one = rest | ice | - |
| 35 | Signal Eater | jam silence bolt | silence | kept, already its own | | | |
| 36 | Chimera | changes its set | sets per phase | heads: four bites in turn | go round with it | ice | other way / two at once |
| 37 | Patient Zero | changes its set | sets per phase | rise: the dead near it get up | burn the graves, stand on them | fire | 3 / 4 |
| 38 | Origin | changes its set | sets per phase | roots: squares, then the lines between | into a square, out of it | fire | again, turned |
| 39 | Apex Omega | changes its set | sets per phase | omega: the safe slice wanders round it | follow the slice | shock | 4 / 5 beats |
| 40-45 | Harbormaster to Charnel Hill | - | own kinds in `titan_moves.gd` | kept | | | |

Every new phase: plates fly off, it rears up for a second, dust and a roar, and it stands more bent afterwards.

Last second: its own matter breaks out while it falls (fire, current, ice, acid, blood, dark, water, scrap), then the body hits the ground with a crater, a ring of dust and pieces that stay. Only Alphas with fuel, powder or machinery still explode. The blood option and the low setting are respected.
