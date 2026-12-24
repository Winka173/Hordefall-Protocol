# Supports and street reactions
Status: wired and parsing. Test qa/supports.gd runs; see below for open points.
- Supports 12-15 (game/auxiliary.gd, aux_models.gd): Armored Dozer, Smoke and Flares, Engineer Team, Siren Truck.
- Reactions (game/elements.gd, element_props.gd, vapor.gd): Gas Flash, Live Water, Transformer Burst, Steam Blast, Hydrant Burst, Flash Freeze, Tower Collapse, Live Cable. Helpers for weather: elements.wet(p), elements.soak(p,r,time).
- Hooks: front, operation, reinforcement, field, main, catalog, interface, atlas, events, locale, names_vi.
- Open: pictures not looked at yet, neighbouring tests not run yet.
