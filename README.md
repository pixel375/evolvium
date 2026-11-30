# Evolvium: Project Living Circuit

An offline-first artificial-life simulation, built around a self-growing digital circuit. Working title; prototype, not a finished game.

## Native Linux (SteamOS first)
Open the [Actions page](https://github.com/pixel375/evolvium/actions), select a **successful** Linux native prototype run, and download its artifact. Extract the outer ZIP and then the tar.gz in SteamOS Desktop Mode. Open a terminal in the extracted directory:
```sh
chmod +x Evolvium.x86_64
./Evolvium.x86_64
```
No Proton, Wine, or installed Godot is required for the exported binary. Add the executable as a non-Steam game in Steam to try Gaming Mode. Physical SteamOS compatibility still needs testing.

## Development
Use Godot 4.4.1 stable, import project.godot and press F6/F5 (main scene). Run the model tests:
```sh
godot --headless --path . --script res://tests/run.gd
```
Controls: mouse wheel zoom, right drag pan, left click inspect, Space pause, Follow returns to core, 1x/4x/16x speed, Save, Disable selected (simulated damage). Autosave every 30 seconds; saves in Godot user:// (Linux normally ~/.local/share/godot/app_userdata/Evolvium: Project Living Circuit/; exact path follows Godot platform rules).

## First-pass limitations
Abstract conserved tree-based energy with environmental collectors, finite local surface/deep deposits (Cu/Si/Al/Fe/C/Co/Ni), energy-paid simulated work, Bits, paid growth, damage and reserved repair resources. Not real circuit physics or general intelligence. Processors now have a small contextual learning policy for energy-paid diagnostic/signal tasks; system-wide improvement over baselines is not yet demonstrated. Fabricate discovered parts with materials, then select a component and place nearby or replace a compatible processor using Bits. The FIFO queue progresses only with available simulated power and can be cancelled. Select a component and inject a fictional parasite, thermal or signal-disruption infection; observe autonomous quarantine and recovery using the Infection overlay. This is simulation-only data, not executable malware. Processor children inherit learned estimates. A controlled energy-efficiency experiment can discover the MK II processor blueprint and enable autonomous fabrication. Save schema v16 migrates v1–v15 saves; retain a backup before upgrading. Choose Eco/Balanced/Performance/High scheduling budgets, Max speed, and circuit/heat/energy/health/resource views. Leaf-only dismantling recovers some materials; a powered cooling component cools its parent. Frame budgets are not strict CPU percentages or memory/thread caps. No marketplace, network dependency, or external AI. See [TODO.md](TODO.md) for the authoritative roadmap and handoff. No license granted by this README; public repository visibility alone does not grant redistribution rights.

## Laboratory slots
Select Lab A or Lab B and choose Clone to empty lab to create an exact independent snapshot. Existing slots are never overwritten by cloning. Open slot switches to an existing save; the active slot is saved first and the new slot starts paused. Autosave and manual save affect only the active slot. Startup opens Main. If Main is unreadable and no valid backup exists, saving is disabled to preserve recovery files. Powered security modules provide local simulated protection; no real malware or external networking.

## Growth and history
When basic materials run low, powered components can prospect adjacent finite surface deposits. Stranded components may pay for a limited alternative parent connection. History shows periodic organism metrics and recent events; it is bounded, not a permanent archive. The Resources overlay shows discovered deposits outside the occupied circuit as well.

The extractor extends finite surface prospecting to Manhattan distance two at a higher energy cost. The Catalog panel lists recipes, inventory and MK II discovery provenance. Simulation scratch buffers are reused; the HUD updates five times per second.

Simulation ticks can span multiple frames under the selected performance budget. Pause completes the current tick, saves wait for a completed tick, and model-changing actions may need retrying at a boundary. This is cooperative scheduling, not multithreading; large renders and saves can still stall.

Circuit rendering uses sparse 16-cell chunks; zoomed-out Circuit view shows density tiles (zoom in to see chips). Other overlays retain individual component detail. HUD reports rendered items and CPU draw submission time, not GPU frame time.

## Regional supply hubs
Fabricate and install a hub using the existing core inventory. Select the hub and a blueprint; Supply hub reserves central ingredients and delivers them after energy-paid work. Fabricate here consumes local stock. The inspector shows stored ingredients and committed capacity (64 material units). New finished components remain at the hub (16-part capacity); installation selects the nearest stocked source. Return hub materials or Return selected part sends cargo back to the core. Cancel undelivered shipments to return cargo to its origin. Filled hubs cannot be dismantled until empty.

Worker queues now advance independently (eight total pending jobs, one active head per worker). Select a hub and blueprint, then Auto stock selected to maintain a target of two finished parts and collect that hub's own deposits locally. Stop auto stock prevents new automatic orders but leaves existing jobs intact. Manual orders retain two reserved queue slots against automatic filling.

## Regional power components
Fabricate and place a generator (independent cyclic ambient power), battery (24-unit lossy storage with temporary downstream backup), or regulator (capped higher-efficiency downstream delivery). Inspect each module for operating parameters. These are player-installed initial designs; autonomous planning and true multi-path distribution remain future work.

Select a component and Plan regional power to enable a bounded observation-based frontier planner. After 30 eligible samples, it can pay for a generator, battery or regulator child based on local power and heat. Existing power children prevent repeat construction. This does not rewire or supply the anchor itself. Battery charging now starts above 4.5 energy to support standalone generators.

## Fictional infection variation and recovery learning
Variation on enables inherited randomized abstract recovery workloads. Adaptive care on lets components use prior measured recovery experience to spend spare energy on additional treatment work. Both are optional; existing variants persist when variation is disabled. Inspect a component for its phenotype, treatment progress and recovery estimates. All effects exist solely within the simulated circuit.

Peer learning on permits compatible directly linked processors to pay energy for discounted experience priors. Recipients still need their own observations; the inspector shows accepted priors and actual local trial counts. Switching it off stops new lessons without erasing experience.

## Desktop controls
Top toolbar for simulation speed, fit, zoom, save and panel visibility. The right dock has scrollable Observe, Build, Lab and Data tabs; arrows cycle inline choices without popup windows. Wheel over circuit zooms; wheel over dock scrolls; right/middle drag pans. Actions during an in-flight tick queue until the next completed boundary.

Close-up Circuit view now distinguishes storage, generation, regulation, extraction/hubs and processing with separate silhouettes and actual charge/status indicators. WASD or left stick pans, Q/E or triggers zoom, F fits, H hides the dock, Tab/D-pad and accept navigate controls. Controller mappings are initial and need physical verification. Long copper shortages trigger bounded powered frontier surveys and conservative salvage of old unpowered leaves; exhausted mines no longer spend extraction energy. Save v17 migrates older states. Endurance CI logs population, Bits, copper, drought, surveys and reclamation every 1,000 ticks, checks energy and exact save restoration; 10,000 ticks on main pushes and selectable 100,000 ticks on manual workflow dispatch.

Treasury issuance now follows a provisional target of 150 + 8 Bits per occupied component. Existing large balances are retained, but completed work above target earns no additional Bits. Preventive maintenance spends Bits and energy to restore actual minor wear, protecting emergency reserves. A failed upstream connection no longer produces recurring signal-check demand for a leaf. Persistent copper pressure rises on low stock and gradually falls after recovery. Save v18 migrates v1–v17 without resetting balances.

Autonomous growth now scores up to 12 sampled sites using recent outgoing power, existing downstream loads, available recipes and known surface deposits. Completed diagnostic jobs can map adjacent deposits without extracting material. Scarcity can prioritize extractors and low-powered unbranched frontiers can consider independent generation. Growth decisions and mapped site counts appear in Observe and endurance logs. Save v19 preserves earlier inventories and deposits. This is a bounded heuristic, not a global planner.

Addressed signal checks now target actual adjacent parent-child links. Processing pays normal task energy, and a powered living non-quarantined recipient can acknowledge at the completed tick boundary. Diagnostics show successful and failed checks; circuit pulses reflect recent acknowledgements. This is a one-hop abstract communication model, not general message routing. Schema v20 migrates older saves without inventing historical acknowledgements. A commit message containing [endurance100k] runs both 10k and 100k endurance jobs; ordinary pushes still run 10k.

## Workshop and inventory
Build opens the blueprint catalog, grouped by function with component icons. Choose a design to see its purpose, ingredient availability, fabrication location and installation cost. Craft reserves materials and opens Orders; finished parts remain at their manufacturing location. Select a chip, cycle its free sockets (green preview), and install a finished part. Installation uses the chosen site and nearest stocked source. Orders show individual progress and cancellation. Stock shows raw and finished inventory at core or the selected hub, and choosing a part opens its blueprint. This pass does not change the save schema or introduce new materials/components.

Workshop supports component search, owned-only stock filtering, batch fabrication (up to eight individual orders, constrained by queue space and actual materials), and direct selection of a highlighted empty socket on the circuit. Confirm installation separately. Batch reservations are all-or-nothing; each resulting order can be cancelled separately. CI captures actual catalog, recipe, order and stock screenshots for visual review.

Workshop navigation stays fixed above scrolling content. Catalog, Craft, Install and Orders are separate views. Stock has independent Materials and Parts views; selecting a stocked component opens installation directly. The selected-chip card displays health and available supply, with a shortcut to construction. Order status distinguishes blocked source hubs from available workers; progress is work-based, not a promised ETA.

Controller shortcuts: LB/RB cycle main panels, Y selects the cell under the on-screen circuit reticle (or a highlighted socket in placement mode), Start pauses, D-pad/A navigate menus. Left stick pans and triggers zoom. Data now shows a real recent-population graph and measured work/tick and treasury change over the displayed interval. Sustained copper pressure of at least 1,200 ticks enables a wider finite survey (radius 10, 2.5 energy, up to four candidate workers, at most one successful collection per scheduled tick); no ore is created artificially. Save format unchanged.

Autonomous frontier construction now evaluates the early operating reliability of newly built designs. Six observations at ten-tick intervals record whether a component is powered, sufficiently healthy and not quarantined; after four completed trials of a design, its measured reliability adjusts the candidate score by at most 0.6. This is a limited deployment prior, not a measurement of output or causal superiority. Data and endurance logs show actual observations. Signal processing reuses the same addressed target within a node's execution; exhausted mines skip redundant processing. Save schema v21 migrates v1–v20 with no invented deployment history.

Construction learning now keeps separate measured role activity and early-life reliability. Processor work, actual extraction, delivered generation, storage discharge into links and other role-specific operations are counted during deployment trials. After sufficient observations, activity carries 75% of the bounded design preference; the reliability record is preserved. These are proxies for usefulness, not causal whole-organism gains. Lab's Construction learning switch disables the preference while retaining observations. Save v22 migrates earlier states without inventing activity history. Endurance can run a matched control via --no-growth-learning.

## Growth and manual building controls
Observe offers four policies: Balanced (one growth attempt per 6 ticks, 4 extra copper reserved), Expansion (3 ticks, ordinary repair reserve), Conserve (12 ticks, 12 extra copper reserved), Manual (no autonomous construction, reclamation or rerouting; mining, repairs and explicitly configured hub orders continue). Extra reserves protect against autonomous raw construction, not other spending. New worlds default to Balanced with experimental construction learning off. Old worlds preserve explicit learning settings and migrate to Balanced. Step pauses and finishes one tick. New fabrication takes 60 powered ticks and installation 180 plus 8 per cell; existing jobs retain their original duration. Save v23.

Selected component management now includes Center and Upstream navigation, manual repair (12 Bits + 2 Cu, up to 35 health or failed component restored to 65), and alternate adjacent upstream reconnection (6 Bits + 1 Cu, older-ID rule protects topology and emergency reserves). The maintenance panel previews the available alternate and its incoming supply, not guaranteed downstream capacity. Circuit view highlights selected links, alternate previews and actual construction progress. Destructive disable moved into Lab. Overlay views have short legends. Save schema remains v23.

Growth balancing: copper recovery targets now follow the selected growth policy (Balanced 12, Expansion 8, Conserve 20, Manual 8); optional prospecting selects needed basic materials by relative deficit and leaves minimum downstream link power. Queued work receives paid construction power ahead of routine computing and mining, after safety/storage needs. Autonomous construction considers minimum operating power, avoids redundant coolers and no longer treats resistors as parent cooling. These are provisional balancing changes; saves remain v23.

Power sharing now uses a local demand estimate: half of transmitted energy is divided equally among live children, the rest weighted by current queues, downstream links, treatment and cooling needs. Regulator links retain their equal capped distribution. Lab can switch to equal sharing for comparison. Cooling now records actual paid operation for the following tick rather than inferring it from incoming energy. Saves migrate to v24; earlier cooling state defaults inactive until paid.

## Mature-organism resource recovery
After sustained critical shortages, automatic raw construction, regional plans, rerouting and new automatic hub orders pause while copper, silicon and aluminum replenish. Repairs are deferred when they would consume the recovery copper target; manually ordered work remains available. The powered core funds abstract remote expeditions beyond the circuit, every ten ticks while recovering, at a distance-adjusted Bits/energy price and up to three finite surface units per trip. Per-material search cursors advance over seeded finite deposits and persist across saves. This also works in Manual mode and requires no new save. Once all three reserves meet their goals, normal selected growth resumes. Observe displays the missing materials and expedition results. Schema v25; no free stock or infinite per-site veins. Remote logistics abstracts travel rather than simulating moving drones.
