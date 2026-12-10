// PROTOTYPE - NOT FOR PRODUCTION
// Question: Can you tell figures, world and music apart at a glance, and say which neighbours made which chord?
// Date: 2026-12-02
// Every tuning value lives here, each with value, min, max and step. The game reads them live
// through tune.<name> (index.html); the tweak panel, an add-on, writes them back here.
window.CONFIG = {
  seed: 1, // every gameplay random call reads rng(), seeded from this (or ?seed= in the address)
  volume: { value: 0.5, min: 0, max: 1, step: 0.05 },
  bpm: { value: 120, min: 60, max: 180, step: 5 },
  swell_start: { value: 3, min: 0, max: 6, step: 1 },           // sky step K0-K6 at start
  pulse_lift: { value: 6, min: 0, max: 6, step: 1 },            // horizon luma points on the downbeat
  pulse_scale: { value: 0.012, min: 0, max: 0.03, step: 0.002 }, // world scale bump on the downbeat
  road_speed: { value: 80, min: 20, max: 200, step: 10 },       // px/s; one mid prop passes per bar
  banner_seconds: { value: 2.2, min: 2, max: 4, step: 0.2 },    // art bible: held at least one bar
  chords_to_charge: { value: 3, min: 1, max: 8, step: 1 },      // chords that relight the baton
  arrange_zoom: { value: 1.28, min: 1, max: 1.5, step: 0.02 },  // closer camera on the stage
};
