# Evolvium: Project Living Circuit — master TODO and session handoff

**Working title:** Evolvium: Project Living Circuit. Branding: spaced EVOLVIUM and PROJECT LIVING CIRCUIT only; dark cyan/teal living circuitry, central core, no extra tagline. Public repository; no secrets or private machine data in commits. Commercial title/trademark clearance is outstanding.

## Required workflow for every future session
1. Read this file, README, architecture and relevant source/tests first. Inspect main and latest Actions results for the exact commit, then resolve failures before new work.
2. Work in coherent multi-item passes on main (unless the owner requests otherwise). Never overwrite concurrent changes. Update this file in the same commit as each substantive pass; append dated notes stating what changed, tests/build results, remaining limitations and next priority.
3. Mark [x] only for implemented items; distinguish local checks, CI verification and physical SteamOS testing. Never invent benchmark/results. Keep manual owner tasks last, after all possible automated work.
4. Keep source, save formats, rules and test fixtures versioned; preserve old saves or provide migrations. No real malware, external AI API, paid currency or mandatory server dependency for base game. Never commit credentials or personal information. Public repo does not imply an open-source license; do not add a license without owner decision.

## Vision and design constraints
A persistent artificial technological organism, inspired by Conway's Game of Life, neural cellular automata and emergent systems. A central heart/brain/processor at origin; procedural, irregular outward growth of functioning chips and links; a top-down 2D/2.5D dark circuit ecosystem. Not a scripted animation or conventional factory game: autonomous decisions, meaningful physical constraints, measurable learning, optional player experiments. It may stagnate, contract, recover or die. No guarantees of emergent intelligence. Real hardware contributes simulation throughput, not inherent intelligence or pay-to-win. Offline-first, SteamOS/Linux x86_64 first, Windows later. Initial launch can be experimental, not commercial.

## P00 — repository and build foundation
- [x] Establish persistent master TODO, handoff rules and full roadmap.
- [x] Native Godot 4 project, separate simulation model from UI, seedable fixed ticks; GDScript prototype, profile before C++ GDExtension/compute acceleration.
- [x] Linux x86_64 native export via GitHub Actions, pinned Godot version/templates; automated tests, smoke tests, downloadable archive; first successful build 08c9383. Revalidate every subsequent commit.
- [x] README, architecture, save schema, ignore generated files; no proprietary SDK or secrets required.
- [ ] Physical SteamOS test; desktop and Gaming Mode, controls, resolution, suspend/resume. Windows later.
- [ ] Owner: determine source licensing/distribution strategy before commercial release.

## P01 — Birth / playable prototype
- [ ] Core at (0,0), seeded procedural world; individual stable component IDs, positions, ages, type and links; sparse/chunked world without arbitrary map dimensions (practical hardware limits).
- [ ] Autonomous non-symmetrical outward growth; actual resource/energy requirements; clear roles for chips and traces; local decisions.
- [ ] Smooth panning, zooming, follow core, initial close view and automatic zoom out as growth expands; manual override; inspect components and stats.
- [ ] Dark PCB visuals, cyan/teal traces, visible energy/data pulses, capacitor charge, heat, blinking LEDs, sparks, damage and rebuilding; UI accessible with mouse/controller later.
- [ ] Pause, speed controls, separate real and simulated age; HUD with component counts, energy, health, throughput, economy and event feed.
- [ ] Persistence from first playable build: save/load exact state, seed/RNG and learning, autosave, rotating backup, atomic write, schema version, validation, recovery and crash tests; no offline elapsed-time catchup by default.
- [ ] Simulated test runs, deterministic replay, no negative resources, valid topology, save roundtrip, performance profiling and unattended stability.

## P02 — Metabolism and functional components
- [ ] Energy generation and distribution, per-component energy use, heat, storage, load, throughput, aging, health, efficiency, link bandwidth/latency, resource conservation.
- [ ] Basic processors, traces/neurons, capacitors, resistors, thermal/resource sensors, switches, LEDs, memory; each has genuine simulated function. Expand into batteries, regulators, cooling, amplifiers, relays, repair stations, security nodes, manufacturing, mining and logistics hubs.
- [ ] Local overload, heat damage, explosions damaging nearby components/links, degradation, random failure, power surges/storms, interference, regional isolation, repair, reconstruction, dormancy, resource scarcity; no guaranteed growth.
- [ ] Core recovery/redundancy/distributed backups; meaningful death/extinction and no forced reset.
- [ ] Observation overlays: temperature, energy, traffic, health, infection, age, learning, resources, economic contribution; individual history, ancestry, purpose and neighbors.

## P03 — Economy / resources / player fabrication
- [ ] Bits earned for useful validated simulated work and efficiency, not wall clock alone; expenses for autonomous construction, maintenance, research, and player builds; reserved autonomous/emergency budget, prevent reward farming and arbitrary multiplier exploits.
- [ ] Seeded hidden deposits of Aluminum, Silicon, Iron, Carbon, Copper, Cobalt, Nickel; later Lithium, Gold, Silver, Gallium, Germanium, alloys, purity and rarity. Discovery by outward exploration/scanners, extraction, refining, depletion, material transport and storage.
- [ ] Separate blueprint library (discovered knowledge) from inventory (owned stock); compatible component variants and generations, tradeoffs (power/heat/size/speed/reliability/lifespan), stable IDs/provenance.
- [ ] Crafting recipe example: 15 Cu + 6 Si + 4 Al, 364 Bits placement/build cost (illustrative balance). Reserve materials and Bits once; real simulation work for fabrication, transport, placement/replacement, rewiring and adaptation; interruptions, cancellation/refunds rules; approximately 2–5 minutes normal target initially, hardware/load and supply distance affect duration, not arbitrary real-world timers.
- [ ] Logistics: regional supply hubs/factories, local stock, congestion, routing, transport latency, shortages, construction queues; nearest appropriate supply hub more meaningful than core distance.
- [ ] Select any compatible component to replace/upgrade, place, disconnect or dismantle; organism may reject harmful modifications or adopt good designs; player actions logged. Recovery less than material cost, condition/method dependent, Bits generally not returned; recycling stations and improved recovery.
- [ ] Research investment in efficiency, energy, security, materials, communication, cognition; failed or unexpected outcomes possible; no guaranteed unlock tree.
- [ ] Fully autonomous / cooperative / supervised / manual / creative modes; no player intervention required; clone save for destructive experiments.

## P04 — Learning, evolution and inventions
- [ ] Lightweight local policies and experience/credit assignment, measurable rewards (useful work, energy, stability, survival, repair) with costs and anti-trivial-solution tests. Compare alternatives to heat/overload: reduce load, resistance, reroute, duplicate compute, disconnect.
- [ ] Adaptive policy parameters, bounded exploration, inherited traits, mutations, natural selection, behavioral sharing and specialization; learning that demonstrably improves outcomes over baselines rather than invented intelligence stats.
- [ ] Hierarchical central/regional/local coordination; regional energy/memory/growth/repair/defense roles, neural plasticity, local/global knowledge, distributed memory, competing strategies, generational lineage.
- [ ] Discover functional configurations from primitive storage, energy, resistance, switching, transmission, processing, sensing, memory; evaluate measured benefits and register reusable blueprints with history and inventor ID. No promises of general intelligence or spontaneous breakthroughs.
- [ ] Restricted simulated instruction VM (optional, bounded and sandboxed), adaptive communication protocols, experimental layouts, symbiosis, disconnected regions and possible reproduction; independent organisms competing/cooperating, fossil record.

## P05 — Simulated viruses and immune system
- [ ] Player-injected simulation-only infection (data states, never real executable malware); parasite, replicator, corruption, heat, silent/dormant, signal disruption, repair sabotage, mutation.
- [ ] Spread via simulated links, detect anomalies, quarantine, isolate, dismantle, rebuild, preserve knowledge, learned immunity; measure time to detect/contain/recover, compare repeated outbreaks.
- [ ] Disaster/survival/laboratory modes, damage tools, safe clone experiments, before/after reports.

## P06 — Scale, hardware, persistence and usability
- [ ] Eco/Balanced/Performance/Unrestricted presets plus thread/memory caps, adaptive workload, real throughput feedback; slower hardware progresses more slowly without weaker rules. Avoid thermal/battery abuse. No mandatory 100% utilization.
- [ ] Separate simulation rate/render rate, headless/background mode, fixed deterministic tick semantics; suspend/resume; no real computation while powered off.
- [ ] Data-oriented sparse/chunk layout, spatial index, adjacency, active-region scheduling, stable areas lower frequency only with correct semantics, level of detail, batched rendering and culling. Profile 1k/10k/100k/1M nodes; 10M aspirational, not a promise.
- [ ] Native C++ GDExtension if profiling warrants, worker threads, GPU compute only where beneficial, cross-platform reproducibility tests.
- [ ] Versioned saves, exact RNG state, compressed binary/chunk snapshots and SQLite/event history as warranted; retention budgets, replay, migrations, long-run 7-day test; robust against corruption, atomic backups.
- [ ] Modes: autonomous, sandbox, survival, lab, ambient, accelerated, disaster; settings, controller support, Steam Deck/Machine UX, accessibility and audio/ambient generative sound.

## P07 — History, public map and promotion
- [ ] Unique organism identity/seed, real/simulated age, permanent history, discovery encyclopedia, lineage/family trees, region statistics, bookmarked components, timeline, time-lapse, daily reports and major event capture.
- [ ] Original mascot organism runs locally on owner's SteamOS hardware; optional outbound authenticated sync of incremental chunks and snapshots to public read-only website; no inbound control, secrets or personal machine data exposure. Cached map tiles/LOD, public panning/zoom/inspection, stale timestamp, history/discoveries and stats, mobile views, bandwidth/storage budgets.
- [ ] Cinematic camera, screenshots, time-lapse exports, 9:16 TikTok/Reels format, livestream HUD, automatic daily recaps/significant events, fullscreen ambient and 24/7 stream; actual events only, no fabricated milestones.
- [ ] Public sharing of saves, blueprints and environment/rule packs, optional Steam Workshop and organism directory later.

## P08 — Commercial / Steam (optional)
- [ ] Native Windows x86_64 builds/tests and installer/archive later; Steamworks packaging, achievements, cloud saves, controller/Deck compatibility, demo, Early Access, store/capsule branding and pricing after core proven; no required subscriptions or paid Bits.
- [ ] Rare tradeable modules, alternate capabilities, approved blueprints, cosmetics and historical collectibles; ordinary Bits/raw resources stay local. Imported blueprint still requires research, resources, fabrication and compatibility.
- [ ] Separate trusted Steam Inventory from editable local save, no local-to-market conversion, authoritative entitlement/drop verification and anti-farming design; market eligibility/Valve approval uncertain. No paid random loot boxes, NFTs/crypto, cash-out or paid currency; optional only after player demand. Review Steam policies, law, publisher fees and security before implementation. Base simulation works offline without marketplace.
- [ ] Owner manual tasks: title/trademark clearance (existing Evolvium mobile game and similar Illuvium name), license/source strategy, test machine setup, Steamworks enrollment/fees/approval, website/domain credentials, social accounts and marketing. Do after automated work where possible.

## Session log
### 2026-11-28 — P00 initial planning
- Captured prior brainstorming, decisions, long-term scope, and handoff rules. Repository is public, initial main had README only.
- Next: create native Godot prototype and GitHub Actions build/test/export pipeline. No tests or build verified at this planning-only commit.

### 2026-11-28 — P00/P01 native prototype implementation
- Added Godot 4.4.1 project, native Linux export preset, workflow (import, deterministic tests, export, smoke test, downloadable archive), README and architecture.
- Initial model: single core, seed and exact RNG, sparse occupied grid, parent links, simplified attenuated signals/heat/charge, Bits and finite Cu/Si/Al deposits, paid growth, damage and repair. Camera follow/zoom/pan, inspection, speed/pause and autosave/backup.
- CI not yet verified at authoring time; Godot unavailable in authoring environment. Check Actions for exact commit before adding features. No physical SteamOS test yet.
- P01/P02/P03 only partial: simplified energy is NOT conservation correct; no actual learning, blueprint crafting, sophisticated resource logistics, viruses or benchmarks. Next after CI: fix defects, improve power/heat and meaningful work, then local adaptation and discovery. Do not mark the broader checklist items complete until all acceptance conditions are met.

### 2026-11-28 — starter stability review
- Initial Actions run 46177449520 was observed in progress during Godot installation for 08c9383; no successful test/export yet.
- Static review: prevent unavoidable core thermal death in the starter model by giving the core baseline passive cooling; added a regression assertion. This is an explicit temporary primitive, not learned cooling. Real network energy conservation, local cooling, and longer stress tests remain next priorities.
- Verify the newer commit's CI separately. Physical SteamOS validation still outstanding.

### 2026-11-28 — P02 power and repair foundation
- Verified 08c9383 Actions run 46177449520 succeeded and artifact 15276476408 exists; 9529de6 run 46177498473 failed simulation tests (only reported assertion: Reachable damaged component repaired); installation/import passed, export skipped. Prior repair test depended on late-game resource availability; autonomous growth could spend all copper. Added explicit reserved 12 Bits / 2 Cu for growth and deterministic funded repair fixture, plus reserve tests.
- Replaced duplicating parent signal with conserved per-tick energy accounting: explicit core/collector generation, equal live-branch distribution, maintenance/work/mining costs, resistive/link losses, capacitor storage/release and unused energy. Added local environmental collectors and a basic low-supply growth heuristic; HUD shows energy generated/used/stored. Added 240-tick ledger invariant test and collector restore check. Old v1 saves remain readable; new collector saves are not backward-readable by older binaries.
- Power is still abstract tree-based, no reverse routing, no actual learned policies, no advanced work jobs or component discovery. Generation and heat coefficients and material costs are provisional. New CI not yet verified at commit time. Next: verify exact run; if green, extend work/job accounting, local feedback learning, and inventory/blueprints. Physical SteamOS test outstanding.

### 2026-11-28 — P02 thermal fix / P04 local learning foundation
- Verified f800762 run 46198994272: import succeeded, simulation tests failed only on starter core thermal stability. Repair/reserve and ledger tests reported no failures. New tree loss and generation heat exceeded old core passive cooling; core heat retention reduced from 0.86 to 0.70 (provisional physical parameter).
- Added bounded diagnostic and signal-verification job queues with distinct completion counts, energy-paid idle/efficient/burst actions, local cool/hot contextual epsilon-greedy values with measured work/energy/heat rewards, exploration and trial counts; core uses fixed efficient action. Inspect panel shows tasks and operating mode. Schema v2 migrates v1, preserves old work and balances, rejects malformed policy arrays. New tests cover feedback response, job accounting, migration and policy validation in addition to previous regressions.
- Local policy is a first genuine learning mechanism, not demonstrated organism-wide improvement; jobs are abstract, no autonomous invention yet. No local Godot binary available; new CI pending. Next verify CI first, then compare learned vs fixed strategies across seeds, refine job demand and prototype blueprint/inventory discovery. Physical SteamOS test outstanding.

### 2026-11-28 — P03/P04 reserve regression, inheritance and measured blueprint prototype
- Verified ba9587d run 46205849876 failed only on “Growth preserves copper reserve”; the full-run assertion incorrectly treated emergency repair spending as forbidden. Replaced it with funded construction at reserve boundary, blocked underfunded builds, and a controlled repair that intentionally consumes reserved copper. Core thermal, learning, migration and prior energy tests reported no other failures.
- Added policy inheritance (75% of observed parent action estimates, minimum three observations; no inherited trial/work counters), fixed-policy comparison harness over three seeds, and actual completed-work A/B energy sampling for a predefined efficient MK II processor. At least eight observations per arm and >10% modeled energy improvement unlock the blueprint; persists evidence/inventor/tick in schema v3, migrates v1/v2, prevents locked builds, uses paid recipe in autonomous growth and displays progress in HUD. Added deterministic discovery, live task trial, inheritance, migration and baseline tests. The fixed candidate is not arbitrary emergent invention; baseline results must be read from CI logs, not presumed. Player inventory/fabrication, design search, richer resource types, true long-run hardware benchmarking and physical SteamOS remain outstanding.
- New CI pending at commit. Next verify exact run before features; then implement player-directed crafting/placement with resource reservations, construction jobs and save recovery. Keep scope bounded until green.

### 2026-11-28 — P03 fabrication, inventory and construction queue
- Verified a84b8b8 Actions run 46206985273 succeeded: zero model test failures, native export, smoke test and artifact 15287244011 available. Baseline fixed work 900/840 energy each seed; learned seed 11 1054/985.6, 29 1031/961.7, 71 1006/940.8. Throughput higher, energy per work roughly similar; no organism-wide efficiency claim.
- Implemented separate crafted stock and blueprint recipes, energy-paid FIFO fabrication/install jobs (8 capacity), materials reserved at fabrication and Bits+part at install, protected reserves, distance-dependent work, reserved adjacent coordinates, powered worker stalls, cancellation/refunds, first processor variant replacement with partial recovery, construction HUD/picker and map markers. Save v4 migrates v1–v3 and validates queued positions and worker/target IDs. Tests cover reservations, no duplicate use, job completion, save continuation, interruption, cancellation, distance and malformed jobs. New CI pending; no local Godot or physical SteamOS verification. Constants and refund behavior provisional. Regional transport, generalized dismantling, actual rewiring/adaptation, expanded resources, richer inventory UI and hardware presets remain. Next verify CI, improve placement/replacement tests and resource progression; then expand economy and hardware scheduling.

### 2026-11-28 — P02/P03/P06 resource expansion, recycling and hardware controls
- Verified 66190f7 Actions 46207345410 succeeded, model tests PASS (0 failures), native export/smoke and artifact 15288735529 available. Prior three-seed benchmark values reproduced exactly.
- Added finite seeded deep Iron/Carbon/Cobalt/Nickel deposits after surface depletion, seven-material stock, variable recipe lengths, functional powered cooler with heat reduction and energy cost, material HUD and deposit inspection. Preserved existing surface deposits and added schema v5 migration v1–v4. Added leaf-only dismantling, condition-dependent partial recovery, stable retired IDs, site reuse, queued job protection, no auto-repair of retired parts. Added regression fixtures for extraction/depletion, cooler recipe/heat/ledger, salvage/id reuse, replacement, migration.
- Added circuit/heat/energy/health/resource overlays, 2/6/10/14ms simulation frame budget presets and bounded Max mode, measured ticks/s. Not strict system CPU/RAM caps, no threading, no physical SteamOS test. Dismantling limited to leaves until rerouting; cooler/ore generation and costs provisional. New CI pending. Next verify exact build, address failures, then prioritize simulated infection/immune system and persistence recovery; resource logistics, full rewiring, scaling and deeper discoveries remain.

### 2026-11-28 — P05 infection and immune-response prototype / persistence recovery
- Verified c636c69 Actions 46207750943 succeeded; model tests PASS (0 failures), export/smoke passed and artifact 15288552243 available. Prior adaptive benchmark values repeated exactly.
- Implemented two simulation-only strains, deterministic link-based spread, energy drain/heat, automatic data quarantine, energy-paid treatment, strain-specific acquired memory, outbreak metrics, injection UI and infection overlay. Added v6 persistence and v1–v5 migrations. Added deterministic replay, quarantine, energy ledger, recovery, memory, validation and controlled defense-on/off benchmark tests. No real malware, network access, executable payload, mutation or general learned immune policy; coefficients provisional, quarantine keeps power intentionally, dead/replaced/retired infection clears without recovery credit.
- Hardened save fallback and backup rotation: validate prior primary before backup replacement, temp backup rename and Variant framing; added invalid-primary fallback and backup-preservation tests. No fsync/crash-proof guarantee or hostile-file security claim. New CI pending; verify exact run/logs before next work. Next: immune benchmark evaluation, additional simulated strains and adaptive defense experiments, better save recovery/UI and long-run profiling. Physical SteamOS test remains outstanding.

### 2026-11-28 — P05 security modules and third strain / P06 laboratory slots
- Verified a239ab1 Actions 46211051253 succeeded, zero model failures, native export/smoke and artifact 15289088125. Immune benchmark seeds 11/29/71 defended active 0/0/0, peaks 4/5/4, recovered 4/5/4; undefended active 5/5/5. Small fixed topology only. Previous processor benchmark reproduced.
- Added fictional signal-disruption strain, powered local security modules (0.4 energy, recognition acceleration and reduced spread risk), opportunistic security growth during outbreaks; clear infection on failure/dismantle and reset memory on replacement. Schema v7 preserves v6 memory and adds third slot/security state. Added regression tests for work interruption, powered protection, loss of protection and migration. No mutation or adaptive defensive optimization yet.
- Added Main + Lab A/B independent save slots, clone only to unused destination, save before switch, pause on open/clone, protect unreadable main from autosave. Test exact clone, overwrite rejection, isolation; bounded 2000-tick unattended stress and restore check. No lab deletion/rename, multi-day or large-scale hardware tests yet. CI pending; next verify exact build then advance adaptive defensive experiments, network routing and performance profiling. Physical SteamOS test outstanding.

### 2026-11-28 — P03/P06/P07 growth bottleneck, failover and scale instrumentation
- Verified 1946c61 Actions 46212721998 succeeded, zero model failures, native export/smoke and artifact 15290402339. Stress seed 2026: 2000 ticks, 21 components, 29779 work, 428643 microseconds on CI; prior processor and immune benchmarks reproduced. Small final network suggests growth bottleneck; no scale claim based on this run.
- Added scarcity-driven adjacent finite surface prospecting at 0.45 energy, no duplicate deposits or use of reserved/occupied sites; resource overlay shows explored adjacent cells. Added limited paid failover to an older adjacent powered healthy clean node, no cycles, single active parent, queued replacement protection. Added history samples/counters and history UI, v8 migration v1–v7, bounded 512 samples. Added tests for depletion, routing, cost, persistence, history and synthetic 1000/10000 node fixed-topology timing/energy accounting. New CI pending. Growth improvement must be measured in CI; no promise of unlimited growth. No full mesh routing, regional logistics, virus mutation, adaptive immune optimization, permanent history, multithreading or physical SteamOS validation. Next verify tests and inspect new growth and scale results; then address measured bottlenecks and expand simulation experiments.

### 2026-11-28 — P03/P06/P07 copper scarcity, simulation hot path and catalog
- Verified 3666d95 Actions 46213440225 succeeded (0 failures), native export/smoke and artifact 15291325438. Seed 2026/2000 ticks: 177 components, 128833 work, 2858942 us, 1309 prospected, 12 reroutes, stock [2,176,267,198,222,171,271]. Prior version 21 nodes/29779 work; both changes together improved growth, copper still bottleneck. Synthetic 1000/20 ticks 274649 us; 10000/20 ticks 2810080 us. Headless CI only, no render or SteamOS measurement.
- Added low-copper extractor design with finite distance-two prospecting, energy cost 0.8, opportunistic autonomous selection, persistent counter/schema v9 and migrations. Replaced per-node child arrays with reusable packed child counts/parent shares/cooling buffers; removed feasible-action allocations while preserving RNG/order. Added 5Hz HUD refresh and blueprint catalog with recipes, stock and discovery provenance. Added 100000-node/3 tick synthetic benchmark, extraction/depletion, migration and dead-child distribution tests. New CI pending; performance improvements not yet measured, extraction balance provisional. Next verify exact results, address any regression, then tackle main-thread tick stalls, adaptive immune experiments, regional logistics and presentation. Physical SteamOS test outstanding.
