# Architecture — initial prototype

Godot 4.4.1 native GL Compatibility renderer, Linux x86_64 export first. GDScript for rapid correctness iteration; move measured bottlenecks into portable C++ GDExtension when profiling supports it. Windows export deliberately deferred.

- organism.gd: pure RefCounted model, fixed simulated ticks, RNG, sparse grid and parent-linked components, finite seeded deposits, work/Bit accounting. No dependency on scene tree or clock.
- main.gd: camera, UI, rendering and bounded per-frame tick scheduling. Real time is not simulated time. Draws simple geometry, no per-chip Node overhead.
- storage.gd: versioned Variant snapshot without object deserialization, temporary file then rename, previous-file backup. Linux target; durability, size limits, corruption handling and Windows replacement semantics require further tests.
- tests/run.gd: deterministic replay, topology, resources, roundtrip, continuation, damage and repair. CI exports native executable and runs headless smoke test.

Power model now splits the remaining energy across live child links, deducts maintenance, work, extraction and transmission losses, supports capacitor charging/discharging and environmental collectors, and exposes a per-tick conservation ledger. This remains abstract tree-based power (not circuit physics, bidirectional routing or real workloads). Core and collector generation are explicit external inputs. Thermal and growth decisions remain heuristic. Mining from reached cells is a primitive stand-in. Repair reserves protect Bits and copper from growth. Next: richer work jobs, routing, local adaptation, and discovery evaluation.

Save schema v1: seed, exact RNG state, tick, Bits, three material balances, array of stable component IDs/positions/parents/types/health/heat/energy/age/work/charge, deposit map, bounded events, total work and repairs. Occupancy and bounds rebuilt on load. Collector adds a valid component type without changing the existing v1 field layout; old v1 saves load in the new engine, but older builds cannot read saves containing collectors. Per-tick power diagnostics are recomputed rather than persisted. Preserve migrations as schema evolves.
