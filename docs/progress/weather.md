# Weather, time of day, light profiles
Done and tested (qa/weather.gd):
- Nine skies chosen by seed and region, one optional change per zone, radio call in English and Vietnamese.
- Clock across four zones (afternoon, dusk, dark, deep night, see atmosphere.md). Night can fall inside a zone. Endless keeps moving.
- Rain/storm, snow, ash, dust, spores in one draw (sky_fall.gdshader), wet ground and puddles, build-up on ground and roofs, fog that opens around the player, lightning (slow and faint when SHAKE is OFF).
- Effects: rain shortens fires, arcs reach further on wet ground, fog cuts aim lock, ally range and infected special range, snow slows both sides, thunder and wind reduce gun noise.
- Sky saved and restored. Layouts before version 6 and other modes keep the fixed light.
- Route card shows the forecast, field map shows sky, hour and effect.
Done, not tested by QA: sound levels of rain.wav, gale.wav, thunder.wav (never listened to), lamps by place (sodium, emergency, cold, fire), low graphics setting, no rain indoors.
Not done: 2400x1080 pictures, old/new pictures for every profile, phone frame time.
Files: game/weather.gd, game/sky_fall.gdshader, game/sounds/{rain,gale,thunder}.wav, qa/weather.gd, qa/weather_shot.gd.
Hooks: scenery.lighting, operation, main, routes, atlas, touch, companion, threat, ground.gdshader, art/paint.gdshaderinc, project.godot [shader_globals], locale, words.
Shared with air.gd: it reads weather.dark/now/s.wet/fixtures/powered/haze, weather sets air.mist.
Next: QA_LOW=1 and 2400x1080 through qa/weather_shot.gd, then listen to the three sounds.
