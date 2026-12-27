# Changelog

## v1.3.0
- **Extreme Performance Refactoring & Modular Architecture**:
  - **P0 Dirty-Flag Rendering**: Replaced per-frame `push_sb` / `string.format` / `table.concat` signature strings across `draw_feed`, `draw_ribbon`, `draw_strat_ready`, and `draw_hitmarker` with fine-grained dirty flags (`feed_dirty`, `feed_struct_dirty`, `ribbon_dirty`, `strat_dirty`, `hit_dirty`), `cfg_ver`, and scalar snapshots. Added a no-op guard in `UTIL.apply_option()` so unchanged `ModOptionsMenu` polls never trigger redraws.
  - **P0 Adaptive Data Hub IPC Throttling**: Throttled `D.mission()` from every frame to `0.50s` (`-96.8%` calls). Switched `poll_stratagems()` to adaptive intervals (`0.10s` near ready `<= 7s`, `1.0s` long cooldown, `2.0s` all ready, `-88.3%` calls) with immediate wakeup on `stratagem_called` and one-time loadout scanning. Switched `poll_live_enemies()` to `0.20s` combat/mounted vs `0.50s` idle.
  - **P0 LuaJIT Hot-Path Localization & `pcall` Convergence**: Cached high-frequency stdlib functions (`floor`, `min`, `max`, `abs`, `sqrt`, `s_lower`, `s_find`, `s_sub`, `s_gsub`, `s_format`, `t_concat`, etc.) as module-level locals and isolated IPC `pcall`s into thin wrapper functions.
  - **P1 UTF-8 Byte Offset Table & Row Layout Cache**: Replaced `utf8_chars` array splitting with `utf8_offsets` integer end-byte indices + O(1) `string.sub` slicing, added per-line cached segment widths (`cached_cfg_ver`, `cached_sz`, `cached_full_w`, `cached_p2_w1..3`), and converted `CACHE.measure` to a 2-level `CACHE.measure[sz][str]` table.
  - **P1 CRT 6-Pass Palette LUT**: Assigned integer `color_id` to fixed `PAT.col_*` palettes and lazily baked `CRT_LUT[sz][color_id][alpha_q]` (32 alpha steps, snapping `>= 248` to `255` to preserve exact `persist_boost` behavior).
  - **P1 Numeric `eid` Direct Indexing + Double-Buffered Entities**: Eliminated `tostring(eid)` via `eid_key(eid)` and double-buffered `ST.live_enemies` using preallocated `live_buf_a` / `live_buf_b` swapped in-place.
  - **P1 2-Gen Flip Cache**: Replaced clear-all `= {}` eviction on `rgba`, `text_opt`, `measure`, `wname_full`, `wname_skip`, `wname_noraw`, `ribbon_class`, `automated`, and `enemy_item` with `{ cur, prev, n, limit }` 2-gen flip caches. Relaxed manual `collectgarbage('step', 4)` interval to `>= 2.0s`.
  - **P2 HELLLOG Zero-Temp-Table Serialization**: Replaced 5-pass `string.gsub` and recursive `parts = {}` tables with single-pass `JSON_ESC` + shared `HL_SER_BUF` array and in-place `hl.buf` clearing.
  - **P2 8-Module `src/` Split & Lazy `sfx_bank` Release**: Split monolith `src/main.lua` into `core/state.lua`, `data/catalog.lua`, `audio/sfx_bank.lua` (1.05 MB payload unloaded from `package.loaded` after Stage 2 upload and re-required only on audio host restart), `sim/telemetry.lua`, `sim/attribution.lua`, `ui/renderer.lua`, `ui/options.lua`, and `main.lua`, bundled via `scripts/build_v130.py` (`package.preload`) into the single `0x26ce6692d3057706` Lua entry of `9ba626afa44a3aa3.patch_0`.
- **LuaJIT 10,000-Frame Benchmark (`v1.2.7` vs `v1.3.0`)**:
  | Scenario | Metric | v1.2.7 | v1.3.0 | Change |
  |---|---|---|---|---|
  | Static Hold (10k frames) | Total time | `258.98 ms` | `96.74 ms` | **-62.6% (2.68x faster)** |
  | Static Hold (10k frames) | `D.mission()` calls | `10,000` | `323` | **-96.8%** |
  | Static Hold (10k frames) | `D.stratagems()` calls | `1,428` | `167` | **-88.3%** |
  | Combat Burst (16k/s, 10k frames) | Total time | `922.39 ms` | `383.66 ms` | **-58.4% (2.40x faster)** |
  | Combat Burst (16k/s, 10k frames) | P99 frame time | `1.6036 ms` | `0.7642 ms` | **-52.3%** |
  | Combat Burst (16k/s, 10k frames) | `D.mission()` calls | `10,000` | `322` | **-96.8%** |
  | Combat Burst (16k/s, 10k frames) | `D.stratagems()` calls | `1,429` | `167` | **-88.3%** |
  | Lookup Stress (2,000 queries) | Total time | `5.346 ms` | `5.118 ms` | **-4.3%** |

## v1.2.7
- **DLSS / Render Scale / High-Resolution Hitmarker Offset Fix**:
  - Converted `HD2Data.aim().screen` pixel/render-space coordinates into `cv_hit`'s `reference` (`1080p`-height) coordinate space (`ax * (s.w / (s.pixel_w * k))`, `ay * (s.h / (s.pixel_h * k))`), fixing crosshair hitmarker/killmarker offsets on 2K, 4K, and ultrawide displays.
  - Added automatic render-scale calibration (`UTIL.update_aim_scale()`) that detects DLSS / FSR / Render Scale factor `k` from centered optical-axis aim samples (using `aim.camera`, `aim.forward`, and `aim.impact`), updates smoothly via EMA, snaps immediately on resolution or DLSS preset changes (`|k - cur| > 0.08`), and resets cleanly when `pixel_w` / `pixel_h` changes.
  - Added low-overhead idle calibration polling in `UTIL.step_update()` (`0.25s` during initial 6 samples, `1.0s` thereafter).

## v1.2.6
- **Laser Sentry Attribution Fix (Issue #1)**:
  - Fixed `SOURCE_TYPE_NAMES['56070F36CFFFA8A8']` (`laser_cannon_turret`) from `LAS-98 Laser Cannon` to `A/LAS-98 Laser Sentry` and added `WEAPONS['laser cannon turret']` alias so Laser Sentry kills display `A/LAS-98 激光哨戒炮` and count toward the Sentry Ribbon.
- **Exosuit & FRV Hash Realignment (Issue #1)**:
  - Fixed shifted HD2 Data Hub `0.7.5` vehicle/weapon hashes in `SOURCE_TYPE_NAMES`: `EXO-45 Patriot Exosuit` (`79E4B3D2DA5E45E3`, `08F6089289C83D22`, `824B7E0C4C879EB5`), `EXO-49 Emancipator Exosuit` (`C2D449ECF7FACAB1`, `E5F64DCC3BFE9DD1`, `FF9878576A4C543B`), `EXO-51 Lumberer Exosuit` (`7B2326F6FD9C8069`, `0736BEE2D6328726`, `17C5D12D8D5DEE2C`), `EXO-55 Breakthrough Exosuit` (`35DBF54F016F3624`, `DF51FE8D62F294BE`), `M-103 Supply FRV` (`4DF41F84668D07FB`), and `M-104 Incinerator FRV` (`2D85BFE3D8717FE5`, `444880F62CA7EAE8`).
  - Mapped `combat walker obsidian` to `EXO-49 Emancipator Exosuit` (and added `obsidian` to `detect_exosuit_model()`), while preserving `combat walker breacher` as generic `EXOSUIT` for stomps.
- **`MS-11 Solo Silo` & `BOM-30 Stone Burner` Heavy Explosion Attribution (Issue #1)**:
  - Added `SOURCE_TYPE_NAMES['DDDB2910FF2B24E9'] = 'MS-11 Solo Silo'` (`mini_missile_silo`), `WEAPONS['ms11 solo silo']` / `WEAPONS['mini missile silo']`, and expanded `strip_source_prefixes()` for `support_weapon/`, `backpack/`, `throwable/`, `weapon/` prefixes and `/detonation`, `/explosive_*`, `/behavior`, `/payload_*`, `/shell_impact` suffixes.
  - Added `classify_explosion_zone()` (`36m` radius for heavy standalone explosives: `MS-11 Solo Silo`, `BOM-30 Stone Burner`, `Hellbomb`, `500kg`, `EAT-411`, `Orbital`) and prioritized recent heavy explosion zones (`<= 2.5s`) before `ev.means.confidence == 'held'` guesses in `UTIL.resolve_weapon()`.
  - Tracked `CarryableBombSting` (`BOM-30 Stone Burner`) in `poll_stratagems()` and `on_strike()`, added unknown-explosion fallback attribution in `UTIL.on_explosion()` when `BOM-30 Stone Burner` is active, and raised `UTIL.on_kill_credited()` burst cap from `7` to `16`.
- **`DI-2 Shield Piercer` vs `G-60 Anti-Tank Seeker` Collision Fix (Issue #1)**:
  - Added `ammo_root.grenades` tracking and `DI-2` fire detection in `track_handheld_ammo()`, plus `fix_piercer_misattrib()` rewriting misattributed `G-60 Anti-Tank Seeker` (`反坦克追踪者` / `反坦克追踪雷` / `反裝甲追蹤`) kills to `DI-2 Shield Piercer` when holding/firing `DI-2` without a recent grenade throw (`> 1.5s`).

## v1.2.5
- **Tank & Vehicle Kill Attribution Fix (Issue #1)**:
  - Added HD2 Data Hub `0.7.5` vehicle/tank/exosuit/emplacement type hashes to `SOURCE_TYPE_NAMES` (excluding `085C1EDB038EC24E` which maps to `MG-206 Heavy Machine Gun`) and added `WEAPONS` aliases for `TD-220 Bastion MK XVI` (`Bastion MK XVI Heavy Cannon`, `Bastion MK XVI HMG`, `td220_bastion_mk_xvi_attach_tank_gun`, `oilrig_tank`) and `TD-110 Maelstrom` (`td110_maelstrom_slot_3/fired_explosive_40`, `lav_autocannon`).
  - Expanded `CACHE.entity_filter.kinds` to `{ 'vehicle', 'emplacement', 'sentry', 'enemy', 'enemy_turret' }` (`max = 48`) so `poll_live_enemies()` detects mounted friendly vehicles and emplacements via proximity without extra IPC.
  - Added `ST.mounted_vehicle_key` latching from `explosion`, `player_hit`, `player_damage_dealt`, and `player_kill_credited` events (`25s` TTL, cleared immediately on handheld ammo/heat delta), and guarded `UTIL.on_kill_attributed()` (`confidence == 'held'`) from overwriting vehicle kills or learning held primary weapons while mounted.
  - Fixed a substring false positive in `UTIL.on_explosion()` where `fired_explosive_40` matched `'fire'` and was treated as an 18s DoT zone.
- **Local-Only Bug Hole & Fabricator Attribution Fix (Issue #1)**:
  - Updated `UTIL.on_bughole()` to reject `ev.local_player == false`, deduplicate by `entity_id`/`unit_id`, and require local causality when `ev.position` is present (nearby local explosion, active local `D.strikes()`, recent local aim impact + held hit, or closest player within `10m`).
  - Tightened `UTIL.on_entity_died()` spawner structure fallback to require nearby local explosion, active local strike, or recent `ST.last_dmg_weapon` on that structure's `entity_id`.
- **Gun-Butt (`F`-Key) Melee Kill Detection (Issue #1)**:
  - Added `is_gunbutt_melee()` and prioritized `UTIL.has_melee_evidence()` before held-gun guesses in `UTIL.resolve_weapon()` so gun-butt kills display `[近战]` / `[近戰]` / `[MELEE]` (counting toward the Melee Ribbon) while equipped `CQC-*` melee weapons keep showing their specific weapon name.
- **MDL3 / MDL3.6 Settings Page Chinese Localization (Issue #1)**:
  - Expanded `detect_host_lang()` to read `_G.MDL3.ui`, `_G.MDL.ui`, `_G.MDL3.i18n`, `_G.MDL.i18n`, `{MDL3,MDL}.{config,cfg,settings}.ui`, and `_G.BingusTranslations.game_language`, normalizing `zh-hans`/`schinese`/`zh-hant`/`tchinese`.
  - Updated `UTIL.register_options()` to pre-read `bf4_kf_lang` and register dynamic closure specs (`mod`, `label`, `description`, `choices[i]`) for live language switching, falling back cleanly to plain strings with preserved option values if the host menu rejects function values.

## v1.2.4
- **Dragonroach `zh_cn` Correction (Issue #1)**: Fixed `INTERNAL_ENEMIES` (`dragon`) and `ENEMIES` (`dragonroach`) to both use the official Simplified Chinese name `蟑龙` (reverting the accidental `龙蟑` change in `v1.2.3`).

## v1.2.3
- **Dragonroach `zh_cn` Localization Fix (Issue #1)**: Fixed `Dragonroach` Simplified Chinese name from `蟑龙` to `龙蟑` in `reference/lua_db.lua`.
- **Weapon Attribution Accuracy & `SG-225 Breaker` Collision Fix (Issue #1)**:
  - Tightened `WEAPON_FP['primary:16']` (`sg 225 breaker`) to `primary:16:7` and removed colliding mag-size-only entries (`primary:15`, `primary:20`, `primary:30`, `primary:8`, `primary:5`) that misidentified unrelated weapons.
  - Added held-weapon entity learning (`ST.weapon_entity_names` + `learn_held_weapon_entity()`) from `kill_attributed` (`confidence == 'held'`), `player_hit`, and `player_damage_dealt`, checked before `WEAPON_FP` in `UTIL.resolve_ammo_weapon()`.
  - Added `UTIL.patch_line_by_eid()` and `from_fp_guess` / `entity_id` line tracking so `kill_attributed` (`confidence == 'held'`) corrects fingerprint-guessed killfeed lines without overwriting automated sentry, orbital, eagle, explosion, or cook-off kills.
- **Installation Docs (Issue #2)**: Updated `README.md` release zip name to `BF4_Kill_Feedback_v1.2.3.zip` and clarified that GitHub `Code -> Download ZIP` / `Source code (zip)` archives cannot be imported into Mod Managers.

## v1.2.2
- **MDL3 3.6.0 (`3.6.0-dev.1`, HD2 Data Hub `0.7.5`) Adaptation**:
  - Verified compatibility with MDL3.6 `Addon/9ba626afa44a3aa3.patch_0` (HD2 Data Hub `0.7.5`, byte-for-byte unchanged), `MDL3.gui` API 1, and `MDL3.audio` API 2.
  - Relaxed `UTIL.register_options()` `ModOptionsMenu.provider` check to accept `'MDL*'`, including `'MDL'`, `'MDL3'`, and `'MDL3.6'`.
  - Updated `get_lang()` to check `_G.MDL3.i18n` before falling back to `_G.MDL.i18n`.
  - Added automatic 22-clip re-upload recovery in `UTIL.drive_audio()` when MDL3.6 reports an audio host restart (`audio host restarted; upload this asset again`).

## v1.2.1
- **HELLLOG Local Player Death Tracking Fix**:
  - Fixed `UTIL.on_entity_died()` only checking `ev.local_player` / `ev['local']` (which HD2 Data Hub does not populate on `entity_died` avatar payloads). Now caches `ST.local_avatar_id` from `D.player()` and matches `ev.entity_id == ST.local_avatar_id` while ignoring teammate avatar deaths.
  - Added `0.50s` `UTIL.poll_local_player_life()` polling `D.player()` (`alive` / `life` / `health`) and `D.player_health()` transitions (`true -> false`), plus debounced `UTIL.record_local_death()` (`2.5s` cooldown + avatar ID deduplication) so each local death is recorded exactly once to HELLLOG JSONL/JSON.

## v1.2.0
- **Reinforced Scout Strider Rocket-Pod Cook-Off Fix**:
  - Included `TYPE_HASH_ENEMY_NAMES` (such as `9076EEED17FCEE35` Reinforced Scout Strider, excluding structure `B3C9CDB79DC17937`) in `is_enemy_candidate()` and `UTIL.on_entity_killed()`, and relaxed `UTIL.on_entity_damaged()` from `ev.enemy == true` to `is_enemy_candidate(ev)` so unresolved Data Hub 0.7.5 enemy hashes are tracked across damage and death events.
  - Propagated `ST.last_dmg_weapon` and per-record weapon attribution into `UTIL.resolve_credit_enemy()`, cached `ST.last_held_weapon` on non-automated hits, and added it as a final fallback in `UTIL.resolve_weapon()` so shooting a Reinforced Scout Strider's mounted missiles to detonate it resolves the actual weapon and enemy name (`强化侦察纵步者` / `Reinforced Scout Strider`) instead of `[Primary] Hostile`.
- **Mission Stratagem Ready Alerts (`bf4_kf_mission_strat_ready`, default `true`)**:
  - Extended `UTIL.poll_stratagems()` with an explicit `loadout == false` mission stratagem whitelist covering Reinforce (`ReinforcementBeacon`, recharging after depletion), Resupply (`AmmoRack`, `AmmoRack_PresidentReward`), Hellbomb (`DropoffHellbomb`), Mission Portable Hellbomb Backpack (`MissionHellbombBackpack`, kept distinct from loadout `B-100 Portable Hellbomb` `HellbombBackpack`), and SEAF Artillery (`SEAF_Gun`).
- **Stratagem Ready Icon-Color Categorization (`bf4_kf_strat_color_by_type`, default `true`)**:
  - Added `PAT.strat_colors` and `UTIL.classify_stratagem_color()` to color the top-screen Stratagem Ready banner and cursor according to the stratagem's in-game icon category: Yellow `(255, 214, 72)` for Mission stratagems, Green `(102, 232, 128)` for Defensive (Mines, Sentries, Emplacements, Shield Relay, Tesla Tower), Blue `(105, 206, 255)` for Support/Supply (Backpacks, Guard Dogs, Support Weapons, Exosuits, Vehicles), and Red `(255, 92, 74)` for Offensive (Eagle, Buzzard, Orbital). Falls back to ice-cyan `(205, 244, 255)` when disabled.

## v1.1.1
- Added full `en / zh_cn / zh_tw` localization (verified from live game strings), internal aliases, and BF4 Ribbon classifications for the **Desert Legionnaires** (*Dune* Collaboration Warbond, December 15, 2026):
  - `CE-96 Lasgun` (`CE-96 激光枪` / `CE-96 雷射槍`, `Energy Weapon` ribbon)
  - `CQC-63 Crysknife` (`CQC-63 晶刃匕` / `CQC-63 晶刃匕`, `Melee` ribbon + `PAT.melee_names`)
  - `BOM-30 Stone Burner` (`BOM-30 石焚器` / `BOM-30 燃岩彈`, `CarryableBombSting` stratagem, `Demolition` ribbon)
  - `DI-2 Shield Piercer` (`DI-2 破盾器` / `DI-2 穿盾彈`): added `di2` / `shield piercer` aliases and `support:3:12` ammo fingerprint.

## v1.1.0
- **5-Layer FPS & Frame-Time Optimization**:
  - **Idle / Menu Read Guard (`[idle-guard]`) & Health Throttling**: Skips all high-rate Data Hub polling and canvas updates on the ship or while `stingray.Window.show_cursor()` is active, throttles `cv:status()` and ready `A.status()` checks to `1.0s`, eliminates per-frame closure allocations in `M.on_update`, and runs incremental GC (`collectgarbage('step', 4)`) outside hit windows.
  - **Buffered HELLLOG Disk I/O**: Batches JSONL telemetry writes in memory and flushes every `2.5s`–`5.0s` (or on mission end / 48 events), eliminating synchronous per-kill `io.open` syscalls during multi-kills; silences routine `bf4_killfeed_audio.log` writes unless an error occurs.
  - **O(1) Lookup Memoization & Static Pattern Hoisting**: Pre-sorts `WEAPON_KEYS_DESC` by descending length and pre-lowercases `ENEMIES` at load time, hoists hot-path pattern arrays into `PAT`, and adds bounded 256-entry memoization caches (`CACHE`) for weapon names, ribbon classification, automated weapon checks, enemy matching, DoT sources, subparts, and spawners.
  - **Reduced Data Hub IPC Overhead**: Skips `D.aim()` calls on DoT ticks and throttles aim impact sampling to 20 Hz, caches `D.player_ammo()` for `0.12s`, quantizes `D.entities()` `near` filters to a 16 m grid (only re-sending filter tables when moving across grid cells), throttles fallback `D.player()` calls to `2.0s`, pools live enemy record tables, and requests `D.set_rate('entities', 4, 'bf4_killfeed')`.
  - **Canvas & 6-Pass CRT Rendering**: Fixes phantom 10 Hz cursor-blink canvas rebuilds during static hold, snaps `y_cur`/`enter_alpha` lerps, caps tween-only redraws at 60 Hz (`0.0155s`), caches `cv:measure`, `UTIL.rgba`, and text option tables, reuses Phase 2 segments directly, and fuses the 10-pass CRT text effect into 6 passes (4 passes when fading below alpha 48).

## v1.0.2
- Fixed an HD2 Data Hub `0.7.5` IPC crash introduced in `v1.0.1`: removed runtime `D.strike_catalog()` and `D.stratagem_catalog()` calls (`UTIL.sync_stratagem_catalogs`) that caused `hdh_main.step` to fail consecutively on mission entry and knock out Data Hub for all HUD mods (including BF4 Kill Feedback and BF4-HoloHUD).
- Stratagem localization now resolves purely from the static 167-entry `STRATAGEM_INTERNAL_NAMES` + `WEAPONS` tables with zero Data Hub catalog IPC overhead.

## v1.0.1
- Expanded `STRATAGEM_INTERNAL_NAMES` to cover all 167 non-None stratagem identifiers across HD2 Data Hub 0.7.5 profiles (`0..167`, including Patch 8.0.x Buzzard airstrikes, `Piercer_Rifle_Sting` / `DI-2 Shield Piercer`, `CarryableBombSting`, FRV booster variants, mission/utility stratagems, and `PresidentReward` stratagems) with official `en / zh_cn / zh_tw` names from game strings.
- Fixed mismatched internal stratagem mappings (`TurretMachinegun` -> `A/G-16 Gatling Sentry`, `TurretMachinegunGPMG` -> `A/MG-43 Machine Gun Sentry`, `OrbitalShot` -> `Orbital Airburst Strike`, `OrbitalShell` -> `Orbital Precision Strike`, `OrbitalStrike` -> `Orbital 120mm HE Barrage`, `OrbitalBarrage` -> `Orbital 380mm HE Barrage`, `EagleMissile` -> `Eagle Air-To-Air Missiles`, `EagleCAS` -> `Eagle Fast Strike`, `heavy_flamethrower` -> `B/FLAM-80 Cremator`, `Expendable_Machinegun` -> `MGX-42 Bullet Storm`, `SniperRifleDuo` -> `AMW-20 Apex`, `Energy_Weapon_Shark` -> `40-K Meltagun`, `LATOneshot_Booster` -> `EAT-17 Expendable Anti-Tank`).
- Added official Chinese translations for `40-K Meltagun`, `P/40-K Bolt Pistol`, `R/40-K Hot-Shot Marksman Rifle`, and `G/40-K Melta Mine`, plus `Buzzard` (`Eagle` ribbon) and `DI-2 Shield Piercer` (`Demolition` ribbon) ribbon classifications.
- Added runtime disambiguation in `UTIL.lookup_stratagem_name()` using `D.strike_catalog()`, `D.stratagem_catalog()` arrow codes (`STRATAGEM_CODE_NAMES`), prefix stripping (`stratagem/`, `stratagem/v1/`, `StratagemType_`, `Stratagem_`), compact-key matching, and one-time unknown logging (`bf4_killfeed_unknown.log`).

## v1.0.0
- Boosted stratagem countdown (`strat_cd:1`, `+7 dB` / `-22.0 dBFS` RMS) and stratagem ready (`strat_ready:1`, `+12 dB` / `-23.8 dBFS` RMS) MS-ADPCM SFX loudness and raised `strat_cd:1` playback scale to `1.0`.
- Graduated release versioning to `v1.0.0`.

## v0.12.5
- Added `STRATAGEM_INTERNAL_NAMES` mapping all HD2 Data Hub `D.stratagems()` internal stratagem names (e.g. `EagleBomb`, `TurretMachinegunGPMG`, `OrbitalStrike`, `AmmoBackpack`, `DropoffCombatWalker`, etc.) to their official `en / zh_cn / zh_tw` localized names in `WEAPONS`.
- Added `UTIL.lookup_stratagem_name()` and wired it into both `UTIL.poll_stratagems()` and `UTIL.lookup_weapon_name()`.

## v0.12.4
- Fixed `UTIL.poll_stratagems()` calling `D.squad()` instead of the actual HD2 Data Hub API `D.stratagems()`, restoring in-game 5s cooldown countdown SFX and top-screen stratagem ready alerts.
- Fixed the `srkit` release packager to update the Lua bundle entry via `e.set_data(toc=struct.pack('<II', len(lua_bytes), 2) + lua_bytes)` (previously `v0.11.1`–`v0.12.3` zips shipped stale `v0.11.0` Lua bytecode), so all features from `v0.11.1` through `v0.12.4` (top-screen Stratagem Ready banner + 3 sliders, sentry attribution fix, CRT phosphor glow, `#FF3E26` enemy names, and `bf4_kf_feed_order`) are now properly included in the release zip.

## v0.12.3
- Added **Feed Stack Order** (`bf4_kf_feed_order`) choice in `ModOptionsMenu` (`Newest at Bottom` / `最下为最新` default vs `Newest at Top` / `最上为最新` reversed downward stack).

## v0.12.2
- Removed horizontal CRT scanlines from HUD text for maximum CJK legibility.
- Enhanced multi-layer CRT phosphor glow bloom (`22%` 4-corner outer bloom + `36%` inner phosphor halo + `18%` ±1px RGB chromatic aberration) across the kill/score feed, BF4 ribbon titles, and Stratagem Ready banner.

## v0.12.1
- Refined CRT scanline density (`5px` spacing, `9%` alpha) and softened phosphor glow (`14%` / `18%`) & RGB chromatic aberration (`15%`) for crisp CJK readability.
- Updated killfeed enemy name highlight color to vivid red-orange (`{ 255, 62, 38 }` / `#FF3E26`).

## v0.12.0
- Added lightweight **3-layer CRT text rendering** (`UTIL.draw_crt_text`) across the kill/score feed, BF4 ribbon titles, and top-screen Stratagem Ready banner:
  1. **Dual-layer Phosphor Glow**: soft offset phosphor glow passes behind the text with subtle phosphor persistence boost during fade-out.
  2. **Subtle RGB Chromatic Aberration**: ±1 px horizontal red/cyan split underneath the main crisp text.
  3. **Fine Scanlines**: 3 px-spaced horizontal dark scanline overlays (`alpha ~ 15%`) paired with the blinking glowing block cursor.
- Added `CRT Phosphor & Scanlines` (`bf4_kf_crt_enabled`, default `true`) toggle in `ModOptionsMenu`.

## v0.11.2
- Fixed sentry / emplacement / automated weapon kills being misattributed to the player's currently held weapon:
  - Stopped `UTIL.on_kill_attributed` from overwriting already-emitted kills (or locking `weapon_resolved_by_credit`) when `means.confidence == 'held'`.
  - Deprioritized low-confidence `means.confidence == 'held'` guesses in `UTIL.resolve_weapon` below explicit event fields, explicit automated `entity_damaged` attackers, and fresh sentry/automated damage or credit sources when no recent held-weapon hit occurred.
  - Extended `UTIL.patch_recent_weapon` to patch both `phase == 1` and `phase == 2` feed lines (newest-first, up to `1.50s` window) and accurately update ribbon progress when `player_kill_credited` arrives, iterating all credited sources in `UTIL.on_kill_credited`.
  - Added internal sentry/turret/emplacement aliases in `WEAPONS` and automated-vs-held hit tracking in `UTIL.on_player_hit` and `UTIL.on_damage_dealt`.

## v0.11.1
- Moved the **Stratagem Ready** alert (`<Stratagem>就绪` / `<Stratagem> READY`) out of the bottom kill/score feed to its own dedicated top-screen banner (`layer = 75`).
- Matched the BF4 ribbon title animation: left-to-right typewriter print with a glowing cyan-white cursor, brief hold, and smooth alpha fade-out (with ordered queue support).
- Added 3 independent `ModOptionsMenu` sliders for the Stratagem Ready banner:
  - `bf4_kf_strat_scale` (`0.6`–`1.6`, default `1.0`) — font size scale.
  - `bf4_kf_strat_y` (`0.05`–`0.45`, default `0.25`) — vertical position.
  - `bf4_kf_strat_anim_speed` (`0.5`–`3.0`, default `1.0`) — typewriter print & fade-out speed.

## v0.11.0
- Fixed hitmarkers & hit SFX triggering on ricochets (`跳弹`): removed direct hitmarker/SFX trigger from `player_hit` and gated `on_damage_dealt` on `damage > 0`, so zero-damage ricochets no longer show hit feedback or play hit sounds.
- Added **Stratagem Ready Alert & SFX** (`bf4_kf_strat_ready_enabled`, enabled by default in `ModOptionsMenu`):
  - Monitors carried loadout stratagems (`loadout == true`) via `HD2Data.squad()`.
  - Plays custom 48 kHz MS-ADPCM countdown SFX (`strat_cd:1`) at each second `5..1` of remaining cooldown.
  - Displays a scrolling typewriter subtitle (`<Stratagem>就绪` / `<Stratagem> READY`, without trailing punctuation) and plays the ready SFX (`strat_ready:1`) when cooldown finishes.

## v0.10.2
- Added Helldivers 2 Patch `1.008.000` ("Wings of Annihilation") Automaton enemy type hashes and official `en / zh_cn / zh_tw` localization:
  - `Cyborg Hound` (`6914D7705E2E23C5`, `生化猎犬` / `生化獵犬`)
  - `Autonomous Strafer` (`4C9A462B334458E7`, `自动扫射机` / `自動掃射機`)
  - `Fleet Carrier` (`6E77E3BC9AAB2282`, `舰队航母` / `艦隊運輸艦`)
  - `Siege Cruiser` (`围攻巡洋舰` / `圍攻巡洋艦`) and `Bunker Turret` (`碉堡炮台` / `地堡炮台`)

## v0.10.1
- Fixed HD2 Data Hub 0.7.5 weapon/throwable/stratagem attribution and unresolved enemy handling:
  - Added `SOURCE_TYPE_NAMES` (219 Hub 0.7.5 `CATALOG.sources` type hashes) and runtime `UTIL.learn_source_type()` learning from `player_kill_credited` and `explosion` payloads, plus `skip_type` recursion guard in `UTIL.lookup_weapon_name`.
  - Added `TYPE_HASH_ENEMY_NAMES` (17 unresolved enemy type hashes) and accepted `entity/v1/unresolved/<hash>` units in `is_enemy_candidate` / `on_entity_killed` while keeping `bf4_killfeed_unknown.log` active for truly unmapped hashes.
  - Mapped landed Warp Ship hash `B3C9CDB79DC17937` directly to `warpship_destroyed` (`摧毁光能穿梭舰`).
  - Prevented unattributed `avatar_helldiver` kills from defaulting to `Melee` unless positive melee evidence (`UTIL.has_melee_evidence` / `UTIL.is_melee_weapon_name`) exists, falling back instead to held weapon / stratagem / primary.
  - Updated `UTIL.cache_entity` (`entity_id`, `id`, `display_name`, `semantic_id`), `poll_live_enemies` (numeric `x.entity`), and `UTIL.patch_recent_weapon` (newest-first matching).

## v0.10.0
- Added real-time **HELLLOG** telemetry exporter (`bf4_kf_helllog_export`, enabled by default in `ModOptionsMenu`):
  - Writes append-only per-mission JSONL event streams (`session_start`, `kill`, `structure`, `ribbon`, `death`, `session_end`) to `%USERPROFILE%\Documents\HELLLOG\sessions\<session_id>.jsonl`.
  - Writes aggregated mission summary JSON reports (`kills`, `deaths`, `headshots`, `hits`, `damage_dealt`, `max_streak`, `score_total`, `xp_estimated`, `weapons`, `enemies`, `factions`, `structures`, `ribbons`) to `%USERPROFILE%\Documents\HELLLOG\reports\<session_id>.json` when a mission ends or the mod disables (falls back to game working directory if the `Documents\HELLLOG` folder is absent).

## v0.9.5
- Fixed overkill / 1-shot kills failing to show enemy unit names (falling back to generic `敌方单位` / `HOSTILE`):
  - Fixed `on_kill_attributed` field mapping to read `k.victim_id`, `k.victim_type`, and `k.faction`.
  - Captured uncredited `entity_died` events (`killer_peer == nil`), vanished live enemies polled from `HD2Data.entities()` near recent local explosion/aim impact points, and recently damaged enemies from `entity_damaged` to match `pending_credits` when `entity_killed` omits overkill corpses.
- Fixed `DoT Hit SFX (Fire / Gas)` (`bf4_kf_dot_sfx_enabled = false`) failing to mute fire/gas damage-over-time hit SFX: inverted `on_damage_dealt` gating so ticks only play hit SFX when backed by a direct `player_hit`, non-DoT explosion, or melee hit (`on_player_hit` also filters unattributed status ticks).

## v0.9.4
- Fixed `M90A Shotgun` (and sibling `MA5C`, `M6C/SOCOM`, `M7S`, `MD-I4`, `StA-X3 W.A.S.P.`, `B/MD C4`) Chinese localization names in `WEAPONS`.
- Completed `UTIL.classify_ribbon_weapon` coverage across all combat weapons (`M90A`/`DBS-2` -> `shotgun`, `S-11 Speargun`/`AMW-20`/`FRV` -> `support_weapon`, `MA5C`/`VG-70` -> `assault_rifle`, `M6C/SOCOM` -> `handgun`, `M7S` -> `pdw`, `R-6`/`R-40`/`R-72`/`R-63CS` -> `dmr`, `JAR-5`/`MS-11`/mines/`SEAF Artillery` -> `demolition`, `40-K Meltagun` -> `energy`), including localized CJK-only lookups.
- Added destruction feed & `M-COM Destroyer` ribbon tracking for Automaton Fabricators (`摧毁机器人构筑者`), Bulk Fabricators (`摧毁巨型构筑者`), and Illuminate Warp Ships (`摧毁光能穿梭舰`) via `entity_killed` and structure-filtered `entity_died`.
- Fixed Automaton Incineration Corps (`炽灼部队`) and Jet Brigade (`喷气旅`) enemy names (`Hulk Firebomber`, `Conflagration Devastator`, `Pyro Trooper`, `Jet Brigade Commissar/Raider/Trooper/Devastator/Berserker`, etc.).
- Fixed lethal Automaton sub-part kills (jump packs, shields, tank turrets, Factory Strider cannons, Leviathan turrets) causing duplicate or zero kill counts by filtering sub-parts and resolving parent unit credits cleanly.
- Added independent `Max Feed Lines` (`bf4_kf_max_lines`, `2`–`12`), `Appear Animation Speed` (`bf4_kf_anim_speed`, `0.5`–`3.0`), and `Disappear Animation Speed` (`bf4_kf_exit_speed`, `0.5`–`3.0`) sliders, plus burst-kill compression (> `max_lines` kills within 1s keeps only the latest `max_lines` lines and compresses earlier bonus lines while preserving `score_total`).

## v0.9.3
- Added `DoT Hit SFX (Fire / Gas)` (`bf4_kf_dot_sfx_enabled`) toggle in `ModOptionsMenu` to mute hit sound effects for damage-over-time (fire/burn, gas/acid) ticks while keeping direct weapon hit SFX and visual hitmarkers active.
- Fixed burning/fire DoT kills misidentifying the kill weapon as `FLAM-66 Torcher` (`火炬手`): excluded heat-based laser weapons (`ammo_type == 'heat'`) from `WEAPON_FP` capacity-100 matching, prevented self-DoT `entity_damaged` events from overwriting cached weapon attribution, and checked `recent_zones` for `killer_self` / `confidence == 'none'` kills.
- Added `Hitmarker Size` (`bf4_kf_hitmarker_scale`, `0.5`–`2.0`) slider in `ModOptionsMenu` to scale crosshair hit/killmarker dimensions and line thickness.

## v0.9.2
- Added official `en / zh_cn / zh_tw` names for December 8 enemy units (`Crusher` / `粉碎者`, `Veracitor` / `证真者`, `Gatekeeper` / `御门者`, `Outcast Seeker/Slasher/Tracker`, `Baneful Sentinel`, `Prophet Illusionist`, `Zealot`, `Radical` / `激进先锋`, `Agitator` / `惑乱者`, `Cyborg Hound`, `Conflagration Devastator`, `Incendiary MG Devastator`, `Advanced Devastator`, `Pyro Trooper`, `Hulk Firebomber`, `Brood Warden`, `Rupture Charger/Spewer/Warrior`, `Spore Charger`, `Predator Hunter/Stalker`).
- Fixed delayed cook-off kill attribution (e.g. `Vox Engine` / `噪轰引擎` cook-off death): tracks the player's attacking weapon per enemy `entity_id` on `entity_damaged` (`ST.last_dmg_weapon`, 20s TTL) and checks `downed_by_*` / `killer_self` / `killer_from_down` before falling back to held weapon or melee.

## v0.9.1
- Rebuilt `hide_killstreak` optional patch (`patches/hide_killstreak/9ba626afa44a3aa3.patch_0` 15 language `strings` tables and `patch_1` HUD icon atlas `0xF9A3F22A93EEDCBD`) directly from the December 8 Helldivers 2 game update so all HUD icon UVs remain aligned.

## v0.9.0
- Adapted to **MDL3 3.0.0-dev.67** and **HD2 Data Hub 0.7.0** (while remaining backward compatible with Hub 0.6.6).
- Integrated `kill_attributed` event as the primary kill-attribution source (`means.kind / type / name / confidence`) with `entity_id` deduplication against `entity_killed`.
- Added true **`爆头奖励 +25` / `爆頭獎勵 +25` / `HEADSHOT BONUS +25`** detection via Hub 0.7.0 `entity_damaged.zones` (`z.name == 'head'`) and `kill_head` SFX trigger.
- Re-encoded all 20 embedded SFX clips from 48 kHz PCM16 to **MS-ADPCM** via `audio_adpcm.py`, reducing `src/main.lua` from ~3.95 MB to ~1.15 MB (~74% audio reduction).

## v0.8.7
- Fixed `LAS-44 Nova` (and sibling `AR-23L`, `R-40`, `P-44`, `AMW-20`) kills being misattributed when `player_kill_credited` reports `sources[i].type` without `sources[i].name`: added `SOURCE_TYPE_WEAPONS` decimal/hex type ID lookup and general ribbon rollback on retroactive weapon patching.
- Fixed `enemy/v1/automatons/siege_engine` being misidentified as `Factory Strider` (`移动工厂`); now maps to `VOX ENGINE` (`噪轰引擎` / `噪轟引擎`), plus Vox Engine type hashes.
- Updated `Hulk Obliterator` Simplified Chinese (`zh_cn`) name to `巨型抹杀者` (keeping `zh_tw = '巨型消滅者'`).

## v0.8.6
- Fixed `A/LAS-98` Laser Sentry kills being misidentified as `LAS-98 Laser Cannon`: added short-code/internal aliases for `A/*`, `AX/*`, and `E/*` sentries/drones/emplacements, and switched `UTIL.lookup_weapon_name` partial matching to longest-key-wins.
- Fixed `SG-8P Punisher Plasma` (`SG-8P 等离子“制裁者”`) kills being counted toward Shotgun Ribbon instead of Energy Weapon Ribbon.

## v0.8.5
- Split audio settings in `ModOptionsMenu` into two independent toggles: `Kill & Hit SFX` (`bf4_kf_sfx_enabled`) and `Ribbon SFX` (`bf4_kf_ribbon_sfx_enabled`).
- Added two optional Mod Manager suppression patches:
  - `hide_hitmarker`: hides the vanilla crosshair hitmarker texture & material.
  - `hide_killstreak`: hides the vanilla killstreak skull icon in the HUD atlas and blanks `x#COUNT` across all 15 game languages.

## v0.8.4
- Added dedicated BF4 ribbon earned sound effect (`ribbon:1`, 48 kHz stereo PCM16) played when each ribbon banner pops up.
- Uploaded `ribbon:1` in audio stage 2 alongside streak pitch-up variants with pool `{ kill = 3, hit = 2, ribbon = 1 }`.

## v0.8.3
- Switched BF4 ribbon rendering from Lua `cv:rect` pixel runs to native `512×256` RGBA GPU textures & materials compiled via `gui_assets.py` (`core/9ba626afa44a3aa3.patch_0.gpu_resources`) and drawn via `cv:image()`.
- Fixed Exosuit stomp/chassis kills (`combat_walker`, `combat_walker_breacher`, `combat_walker_shield`, `combat_walker_obsidian`) being misattributed to `EXO-55 Breakthrough Exosuit`; now resolves to the active called-in Exosuit model (`EXO-45`/`EXO-49`/`EXO-51`/`EXO-55`) or generic `EXOSUIT` while still crediting the Exosuit Ribbon.

## v0.8.2
- Fixed Exosuit and Tank kills (`avatar_helldiver` fallback / `combat_walker_*` / `vehicle/exo*`) being miscounted toward Melee Ribbon; added retroactive `melee` progress rollback when `player_kill_credited` resolves the real weapon.

## v0.8.1
- Removed semi-transparent backing box and blue accent bar from ribbon popups.
- Moved ribbon typewriter title above the ribbon icon.

## v0.8.0
- Renamed elite unit bonus from `爆头奖励` / `HEADSHOT BONUS` to `中型击毙` / `中型擊斃` / `MEDIUM KILL`.
- Added 16 BF4 Ribbons with scale-up pop-in, left-to-right typewriter cursor, FIFO queue, and unified fade-out, plus `ModOptionsMenu` ribbon toggles and sliders.

## v0.7.5
- Updated English language option labels to `Language (SC/TC/EN)` (`Auto / SC / TC / EN`).

## v0.7.0 – v0.7.4
- Added BF2042 hit/kill SFX with 8-step streak pitch-up (48 kHz stereo PCM16 via `MDL.audio`).
- Added explosion-zone DoT attribution (e.g., `G-4 Gas`), `canister` → `爆炸桶`, friendly turret filtering, and reverse-typewriter cursor erase animation.

## v0.6.1
- Fixed `ModOptionsMenu` choice `default` (1-based index) and migrated sliders/callbacks.

## v0.6.0
- Integrated `ModOptionsMenu` live settings (`font_size`, `anim_speed`, `lang`, `show_arrow`, `y_pos`, `crosshair`, `follow_aim`).

## v0.5.0
- Added official `en` / `zh_cn` / `zh_tw` string table extracted from `9ba626afa44a3aa3`.

## v0.4.0
- Added Wiki full name lookup, `player_ammo()` capacity/mag fingerprinting, and `entity_damaged` entity name caching.
