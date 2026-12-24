# items (audit gaps 4, 5, 9, 13, 20, 21, 22)
Done and tested:
- 30 passives and 8 corrupted items (three at most), painted icons, workshop inventory (passives.gd, pacts.gd, passive_art.gd, art/items0..2.jpg).
- Alpha reward: three cards, one reroll for 8 scrap, first card taken by default on leaving (spoils.gd; give() and offer() are for other systems).
- Up to three rules at once with exclusions (protocols.gd, rulebook.gd).
- Codex: 28 groups; undiscovered entries show where to look (codex.gd).
- Cosmetics: squad uniform, dash trail, last hit, emblem, victory banner (cosmetics.gd).
- One deed per later class opens it without credits (feats.gd).
- Records by danger, class and number of rules on the completion board. Run history keeps rules, all stacks and corrupted items.
- Bug fixed: a fresh run had 8 item slots, so ids above 7 could fail. builds.gd nest check now waits for the 7 s first spawn of event 30.
Tests: items, builds, kits, talents, tactics, words, contracts, legacy, survive, ascend, prestige, progress, operation, protocols, persistence.
soak fails its growth limit (13.3 MiB per run) because each run has a new class and map that fill shared mesh caches. The same class and seed six times stays at 162 MiB, so it is not a leak.
Not done: camp decoration (the title screen is now a painting), corrupted items in the cursed cache of deals.gd, balance tuning.
