# Architecture — initial prototype

Godot 4.4.1 native GL Compatibility renderer, Linux x86_64 export first. GDScript for rapid correctness iteration; move measured bottlenecks into portable C++ GDExtension when profiling supports it. Windows export deliberately deferred.

- organism.gd: pure RefCounted model, fixed simulated ticks, RNG, sparse grid and parent-linked components, finite seeded deposits, work/Bit accounting. No dependency on scene tree or clock.
- main.gd: camera, UI, rendering and bounded per-frame tick scheduling. Real time is not simulated time. Draws simple geometry, no per-chip Node overhead.
- storage.gd: versioned Variant snapshot without object deserialization, temporary file then rename, previous-file backup. Linux target; durability, size limits, corruption handling and Windows replacement semantics require further tests.
- tests/run.gd: deterministic replay, topology, resources, roundtrip, continuation, damage and repair. CI exports native executable and runs headless smoke test.

Current model deliberately uses simplified parent signal attenuation rather than conservation-correct power. Mining from reached cells and work counters are primitive stand-ins, not research/electrical realism. No policy learning yet. Next replace this with power budgets, load and useful work jobs; improve local fault response, then add learning with baseline comparison.

Save schema v1: seed, exact RNG state, tick, Bits, three material balances, array of stable component IDs/positions/parents/types/health/heat/energy/age/work/charge, deposit map, bounded events, total work and repairs. Occupancy and bounds rebuilt on load. Preserve migrations as schema evolves.
