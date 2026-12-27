-- HD2 BF4 Kill Feedback v1.3.0: Entity tracking, attribution, adaptive stratagems, and line queue.
local floor = math.floor
local ceil = math.ceil
local min = math.min
local max = math.max
local abs = math.abs
local sqrt = math.sqrt
local s_lower = string.lower
local s_find = string.find
local s_sub = string.sub
local s_gsub = string.gsub
local s_format = string.format
local s_match = string.match
local t_concat = table.concat
local t_remove = table.remove
local t_sort = table.sort
local type = type
local tostring = tostring
local tonumber = tonumber
local pairs = pairs
local ipairs = ipairs

local _state = require('mods/local/bf4_killfeed/core/state')
local CFG = _state.CFG
local ST = _state.ST
local CACHE = _state.CACHE
local PAT = _state.PAT
local M = _state.M
local UTIL = _state.UTIL
local get_lang = UTIL.get_lang
local T = UTIL.T
local fc_get = UTIL.fc_get
local fc_set = UTIL.fc_set
local fc_clear = UTIL.fc_clear
local ring_push = UTIL.ring_push
local eid_key = UTIL.eid_key
local clamp = UTIL.clamp

local _cat = require('mods/local/bf4_killfeed/data/catalog')
local I18N = _cat.I18N
local WEAPONS = _cat.WEAPONS
local WEAPON_FP = _cat.WEAPON_FP
local ENEMIES = _cat.ENEMIES
local SOURCE_TYPE_WEAPONS = _cat.SOURCE_TYPE_WEAPONS
local TYPE_HASH_ENEMIES = _cat.TYPE_HASH_ENEMIES
local SOURCE_TYPE_NAMES = _cat.SOURCE_TYPE_NAMES
local TYPE_HASH_ENEMY_NAMES = _cat.TYPE_HASH_ENEMY_NAMES
local INTERNAL_ENEMIES = _cat.INTERNAL_ENEMIES

function UTIL.norm_str(s)
    if type(s) ~= 'string' then return '' end
    local low = string.lower(s)
    -- Strip entity path prefixes like content/fac_bugs/.../ without breaking A/M-12 or B/FLAM-80
    if string.find(low, '^content/') or string.find(low, '^enemy/') or string.find(low, '^entity/') then
        low = string.gsub(low, '^.*/', '')
    end
    low = string.gsub(low, '[^a-z0-9]+', ' ')
    low = string.gsub(low, '^%s+', '')
    low = string.gsub(low, '%s+$', '')
    return low
end


function UTIL.reset_runtime()
    ST.streak = 0
    ST.streak_timer = 0
    ST.score_total = 0
    ST.score_hold = 0
    ST.score_pulse = 0
    ST.lines = {}
    ST.queue = {}
    ST.queue_timer = 0
    ST.hit_timer = 0
    ST.hit_is_kill = false
    ST.hit_debounce = 0
    ST.entity_names = {}
    ST.entity_order = {}
    ST.seen_kills = {}
    ST.seen_kill_order = {}
    ST.headshot_marks = {}
    ST.headshot_order = {}
    ST.last_dmg_weapon = {}
    ST.last_dmg_order = {}
    ST.last_direct_hit_at = -10
    ST.last_held_hit_at = -10
    ST.last_held_weapon = nil
    ST.last_kill_was_fp_guess = false
    ST.weapon_entity_names = {}
    ST.ammo_cache_fp = false
    ST.last_auto_dmg_source = nil
    ST.last_auto_dmg_at = -10
    ST.last_self_dot_at = -10
    ST.last_any_hit_at = -10
    ST.last_non_dot_expl_at = -10
    ST.last_direct_melee_at = -10
    ST.last_expl_pos = nil
    ST.last_aim_impact = nil
    ST.recent_uncredited_deaths = {}
    ST.recent_vanished_enemies = {}
    ST.recent_damaged_enemies = {}
    ST.live_enemies = {}
    ST.entity_poll_acc = 0
    ST.player_poll_acc = 0
    ST.local_avatar_id = nil
    ST.local_player_alive = nil
    ST.last_death_at = -10
    ST.last_death_avatar_id = nil
    ST.burst_kills = {}
    ST.recent_subparts = {}
    ST.recent_ekills = {}
    ST.pending_credits = {}
    ST.last_credit_source = nil
    ST.last_credit_source_ttl = 0
    ST.last_strike = nil
    ST.last_strike_ttl = 0
    ST.recent_zones = {}
    ST.preview_timer = 0
    ST.ribbon_progress = {}
    ST.ribbon_earned = {}
    ST.ribbon_queue = {}
    ST.ribbon_active = nil
    ST.ribbon_dirty = true
    ST.active_exosuit = nil
    ST.active_tank = nil
    ST.mounted_vehicle_key = nil
    ST.mounted_vehicle_at = -10
    ST.mounted_from_prox = false
    ST.prev_handheld_entity = nil
    ST.prev_handheld_rounds = nil
    ST.prev_handheld_mags = nil
    ST.prev_handheld_heat = nil
    ST.last_handheld_fire_at = -10
    ST.last_firearm_src_hit_at = -10
    ST.has_stone_burner = false
    ST.has_solo_silo = false
    ST.has_shield_piercer = false
    ST.stone_burner_called_at = -1000
    ST.last_piercer_fire_at = -10
    ST.prev_grenades = nil
    ST.last_grenade_throw_at = -10
    ST.aim_render_scale = 1.0
    ST.aim_cal_samples = 0
    ST.aim_cal_pw = 0
    ST.aim_cal_ph = 0
    ST.aim_cal_acc = 0
    ST.strat_cd = {}
    ST.strat_poll_acc = 0
    ST.strat_queue = {}
    ST.strat_active = nil
    ST.strat_sig = ''
    ST.ui_open = false
    ST.ui_check_acc = 0
    ST.canvas_check_acc = 0
    ST.ammo_cache_at = -10
    ST.ammo_cache_w = nil
    ST.ammo_cache_slot = nil
    ST.cached_player_pos = nil
    ST.cached_player_pos_at = -10
    ST.last_entities_list = nil
    ST.last_entities_len = -1
    ST.strat_near_ready = false
    ST.strat_poll_interval = 0.10
    ST.strat_loadout_scanned = false
    ST.strat_last_count = 0
    ST.mission_poll_acc = 999
    ST.last_combat_at = -10
    ST.feed_dirty = true
    ST.feed_struct_dirty = true
    ST.ribbon_dirty = true
    ST.strat_dirty = true
    ST.hit_dirty = true
    ST.feed_struct_sig = ''
    ST.last_feed_draw_at = -10
    ST.last_ribbon_draw_at = -10
    ST.last_strat_draw_at = -10
    ST.last_hit_draw_at = -10
    CACHE.entity_qx = nil
    CACHE.entity_qy = nil
    CACHE.entity_qz = nil
    UTIL.clear_canvases()
end

function UTIL.cache_entity(ev)
    if type(ev) ~= 'table' then return end
    local eid = ev.entity_id or ev.entity or ev.id or ev.target_entity or ev.unit
    if eid == nil then return end
    local key = eid_key(eid)
    local name = ev.target_name or ev.enemy_name or ev.display_name or ev.name or ev.unit_name
        or ev.semantic_id or ev.semantic or ev.kind
    if type(name) ~= 'string' or name == '' then return end
    if not ST.entity_names[key] then
        ST.entity_order[#ST.entity_order + 1] = key
        if #ST.entity_order > 256 then
            local old = table.remove(ST.entity_order, 1)
            ST.entity_names[old] = nil
        end
    end
    ST.entity_names[key] = name
end

local function detect_exosuit_model(raw)
    if type(raw) ~= 'string' or raw == '' then return nil end
    local n = UTIL.norm_str(raw)
    if string.find(n, 'exo 45', 1, true) or string.find(n, 'exo45', 1, true) or string.find(n, 'patriot', 1, true)
        or string.find(n, 'combat walker turret', 1, true) or string.find(n, 'missle launcher', 1, true)
        or string.find(n, 'missile launcher', 1, true) or n == 'dropoffcombatwalker'
        or string.find(n, 'dropoff combat walker president', 1, true) or n == 'dropoff combat walker' then
        return 'exo 45 patriot exosuit'
    elseif string.find(n, 'exo 49', 1, true) or string.find(n, 'exo49', 1, true) or string.find(n, 'emancipator', 1, true)
        or string.find(n, 'obsidian', 1, true)
        or ((string.find(n, 'walker', 1, true) or string.find(n, 'exo', 1, true)) and string.find(n, 'autocannon', 1, true)) then
        return 'exo 49 emancipator exosuit'
    elseif string.find(n, 'exo 51', 1, true) or string.find(n, 'exo51', 1, true) or string.find(n, 'lumberer', 1, true)
        or string.find(n, 'combat walker flamethrower', 1, true) or string.find(n, 'anti tank cannon', 1, true) then
        return 'exo 51 lumberer exosuit'
    elseif string.find(n, 'exo 55', 1, true) or string.find(n, 'exo55', 1, true) or string.find(n, 'breakthrough', 1, true)
        or string.find(n, 'dropoff combat walker breacher', 1, true) or string.find(n, 'dropoffcombatwalker breacher', 1, true)
        or string.find(n, 'flak cannon', 1, true) then
        return 'exo 55 breakthrough exosuit'
    end
    return nil
end

local function detect_vehicle_key(raw)
    if type(raw) ~= 'string' or raw == '' then return nil end
    local exo = detect_exosuit_model(raw)
    if exo then return exo end
    local n = UTIL.norm_str(raw)
    if n == '' then return nil end
    if string.find(n, 'td 110', 1, true) or string.find(n, 'td110', 1, true)
        or string.find(n, 'maelstrom', 1, true) or string.find(n, 'tank storm', 1, true)
        or string.find(n, 'dropofftankstorm', 1, true) or string.find(n, 'lav autocannon', 1, true) then
        return 'td 110 maelstrom'
    end
    if string.find(n, 'td 220', 1, true) or string.find(n, 'td220', 1, true)
        or string.find(n, 'bastion', 1, true) or string.find(n, 'oilrig tank', 1, true)
        or string.find(n, 'dropofftank', 1, true) then
        return 'td 220 bastion mk xvi'
    end
    if string.find(n, 'm 104', 1, true) or string.find(n, 'incinerator frv', 1, true) then
        return 'm 104 incinerator frv'
    end
    if string.find(n, 'm 103', 1, true) or string.find(n, 'supply frv', 1, true) then
        return 'm 103 supply frv'
    end
    if string.find(n, 'm 102', 1, true) or string.find(n, 'gunner frv', 1, true) or string.find(n, 'fast recon vehicle', 1, true) then
        return 'm 102 gunner frv'
    end
    if string.find(n, 'e mg 101', 1, true) or string.find(n, 'hmg emplacement', 1, true) then
        return 'e mg 101 hmg emplacement'
    end
    if string.find(n, 'e at 12', 1, true) or string.find(n, 'anti tank emplacement', 1, true) then
        return 'e at 12 anti tank emplacement'
    end
    if string.find(n, 'e gl 21', 1, true) or string.find(n, 'grenadier battlement', 1, true) then
        return 'e gl 21 grenadier battlement'
    end
    if string.find(n, 'annihilator', 1, true) or string.find(n, 'shredder', 1, true) or string.find(n, 'barrager', 1, true) then
        return nil
    end
    if n == 'tank' or string.find(n, 'helldivers tank', 1, true) then
        return ST.active_tank or 'td 220 bastion mk xvi'
    end
    return nil
end

local function latch_mounted_vehicle(w_or_raw, from_prox)
    if type(w_or_raw) ~= 'string' or w_or_raw == '' then return end
    local vkey = detect_vehicle_key(w_or_raw)
    if not vkey then
        if string.find(w_or_raw, '风暴漩涡', 1, true) or string.find(w_or_raw, '風暴渦旋', 1, true) then
            vkey = 'td 110 maelstrom'
        elseif string.find(w_or_raw, '堡垒', 1, true) or string.find(w_or_raw, '堡壘', 1, true) then
            vkey = 'td 220 bastion mk xvi'
        elseif string.find(w_or_raw, '外骨骼', 1, true) then
            vkey = ST.active_exosuit or 'exosuit'
        end
    end
    if vkey and WEAPONS[vkey] then
        ST.mounted_vehicle_key = vkey
        ST.mounted_vehicle_at = ST.clock
        ST.mounted_from_prox = (from_prox == true)
        if vkey == 'td 110 maelstrom' or vkey == 'td 220 bastion mk xvi' then
            ST.active_tank = vkey
        end
    end
end

local function get_active_mounted_weapon(lang)
    local vkey = ST.mounted_vehicle_key
    if not vkey then return nil end
    if ST.mounted_from_prox then
        if (ST.clock - ST.mounted_vehicle_at) > 3.0 then
            ST.mounted_vehicle_key = nil
            ST.mounted_from_prox = false
            return nil
        end
    elseif (ST.clock - ST.mounted_vehicle_at) > 25.0 then
        ST.mounted_vehicle_key = nil
        return nil
    end
    if (ST.clock - ST.last_handheld_fire_at) <= 0.45 or (ST.clock - ST.last_firearm_src_hit_at) <= 0.45 then
        return nil
    end
    local entry = WEAPONS[vkey]
    if not entry then return nil end
    return entry[lang or get_lang()] or entry.en
end

local function is_piercer_name(s)
    if type(s) ~= 'string' or s == '' then return false end
    local low = string.lower(s)
    return string.find(low, 'di-2', 1, true) ~= nil
        or string.find(low, 'di 2', 1, true) ~= nil
        or string.find(low, 'shield piercer', 1, true) ~= nil
        or string.find(s, '破盾器', 1, true) ~= nil
        or string.find(s, '穿盾彈', 1, true) ~= nil
end

local function track_handheld_ammo(w, ammo_root)
    if type(ammo_root) == 'table' then
        local g = tonumber(ammo_root.grenades)
        if g ~= nil and ST.prev_grenades ~= nil and g < ST.prev_grenades then
            ST.last_grenade_throw_at = ST.clock
        end
        if g ~= nil then
            ST.prev_grenades = g
        end
    end
    if type(w) ~= 'table' then return end
    local ent_key = w.entity or w.slot or 'default'
    local rds = tonumber(w.rounds)
    local mgs = tonumber(w.mags)
    local heat = (type(w.heat) == 'table' and tonumber(w.heat.value)) or nil
    if ent_key == ST.prev_handheld_entity then
        local fired = (rds ~= nil and ST.prev_handheld_rounds ~= nil and rds < ST.prev_handheld_rounds)
            or (mgs ~= nil and ST.prev_handheld_mags ~= nil and mgs < ST.prev_handheld_mags)
            or (heat ~= nil and ST.prev_handheld_heat ~= nil and heat > ST.prev_handheld_heat + 0.01)
        if fired then
            ST.last_handheld_fire_at = ST.clock
            if ST.mounted_vehicle_key and not ST.mounted_from_prox then
                ST.mounted_vehicle_key = nil
            end
            local slot_low = string.lower(tostring(w.slot or w.category or ''))
            local cap = tonumber(w.capacity)
            local mmax = tonumber(w.mags_max or w.spare_magazines or w.spare_rounds)
            local is_fp_piercer = (string.find(slot_low, 'support', 1, true) ~= nil and cap == 3 and mmax == 12)
            local wn = is_piercer_name(w.name) or is_piercer_name(ST.weapon_entity_names and w.entity ~= nil and ST.weapon_entity_names[w.entity] or nil)
            if is_fp_piercer or wn then
                ST.last_piercer_fire_at = ST.clock
            end
        end
    end
    ST.prev_handheld_entity = ent_key
    ST.prev_handheld_rounds = rds
    ST.prev_handheld_mags = mgs
    ST.prev_handheld_heat = heat
end

function UTIL.poll_handheld_ammo_delta(D)
    if not D or type(D.player_ammo) ~= 'function' then return end
    local ok, ammo = pcall(D.player_ammo)
    if not ok or type(ammo) ~= 'table' then return end
    local w = ammo.weapon or ammo
    track_handheld_ammo(w, ammo)
end

local function fix_piercer_misattrib(w, D)
    if type(w) ~= 'string' or w == '' then return w end
    local low = string.lower(w)
    local is_g60 = string.find(low, 'g-60', 1, true) ~= nil
        or string.find(low, 'g 60', 1, true) ~= nil
        or string.find(low, 'antitank seeker', 1, true) ~= nil
        or string.find(low, 'anti-tank seeker', 1, true) ~= nil
        or string.find(w, '反坦克追踪雷', 1, true) ~= nil
        or string.find(w, '反坦克追踪者', 1, true) ~= nil
        or string.find(w, '反裝甲追蹤', 1, true) ~= nil
    if not is_g60 then return w end
    if (ST.clock - ST.last_grenade_throw_at) <= 1.5 then return w end
    UTIL.poll_handheld_ammo_delta(D)
    local held_w = UTIL.resolve_ammo_weapon and UTIL.resolve_ammo_weapon(D) or nil
    if is_piercer_name(held_w) or (ST.clock - ST.last_piercer_fire_at) <= 2.5 then
        local pe = WEAPONS['di 2 shield piercer']
        if pe then return pe[get_lang()] or pe.en end
    end
    return w
end

local STRATAGEM_INTERNAL_NAMES = {
    -- Eagles
    ['eaglebomb'] = 'eagle 500kg bomb',
    ['eagleairstrike'] = 'eagle airstrike',
    ['eaglestrafe'] = 'eagle strafing run',
    ['eagleairstrikesmoke'] = 'eagle smoke strike',
    ['eagleclusterbombs'] = 'eagle cluster bomb',
    ['eagleairstrikenapalm'] = 'eagle napalm airstrike',
    ['eagleairstrikegas'] = 'eagle gas airstrike',
    ['eaglerocket'] = 'eagle 110mm rocket pods',
    ['eaglemissile'] = 'eagle air to air missiles',
    ['eaglecas'] = 'eagle fast strike',
    ['eagleflyby'] = 'eagle fly by',
    ['eaglerearm'] = 'eagle rearm',
    -- Buzzard / Bombers
    ['bombercarpetbomb'] = 'buzzard 200kg bombing run',
    ['bombergunpods'] = 'buzzard heavy strafing run',
    ['bombernuke'] = 'buzzard mini nuke strike',
    ['bombercarpetnapalm'] = 'buzzard napalm barrage',
    ['bombercarpetwasp'] = 'buzzard pursuit missile strike',
    ['bomberrearm'] = 'buzzard rearm',
    ['bombercarpet500'] = 'buzzard 500kg bombing run',
    ['bombergas'] = 'buzzard gas strike',
    ['bombersmoke'] = 'buzzard smoke strike',
    -- Orbitals
    ['orbitalshot'] = 'orbital airburst strike',
    ['orbitalshell'] = 'orbital precision strike',
    ['orbitalstrike'] = 'orbital 120mm he barrage',
    ['orbitalbarrage'] = 'orbital 380mm he barrage',
    ['orbitalwalkingbarrage'] = 'orbital walking barrage',
    ['orbitalwalkingbarragesmoke'] = 'orbital walking barrage smoke',
    ['orbitallaser'] = 'orbital laser',
    ['orbitalrailcannon'] = 'orbital railcannon strike',
    ['orbitalnapalmbarrage'] = 'orbital napalm barrage',
    ['orbitalgatlingbarrage'] = 'orbital gatling barrage',
    ['orbitalgas'] = 'orbital gas strike',
    ['orbitalstun'] = 'orbital ems strike',
    ['orbitalsmoke'] = 'orbital smoke strike',
    ['orbitalilluminationflare'] = 'orbital illumination flare',
    ['orbitalconfetti'] = 'orbital confetti',
    -- Sentries / Emplacements / Mines / Shields
    ['turretmachinegun'] = 'a g 16 gatling sentry',
    ['turretmachinegungpmg'] = 'a mg 43 machine gun sentry',
    ['turretautocannon'] = 'a ac 8 autocannon sentry',
    ['turretrocket'] = 'a mls 4x rocket sentry',
    ['turretrocket presidentreward'] = 'a mls 4x rocket sentry',
    ['turretmortar'] = 'a m 12 mortar sentry',
    ['turretmortar staticfield'] = 'a m 23 ems mortar sentry',
    ['turretmortar gas'] = 'a gm 17 gas mortar sentry',
    ['turretflamethrower'] = 'a flam 40 flame sentry',
    ['turretlasercannon'] = 'a las 98 laser sentry',
    ['turrettesla'] = 'a arc 3 tesla tower',
    ['turretmanned'] = 'e mg 101 hmg emplacement',
    ['turretmannedantitank'] = 'e at 12 anti tank emplacement',
    ['cover grenade launcher'] = 'e gl 21 grenadier battlement',
    ['energyshield'] = 'fx 12 shield generator relay',
    ['minedeployer'] = 'md 6 anti personnel minefield',
    ['minedeployer incendiarymines'] = 'md i4 incendiary mines',
    ['minedeployer antitank'] = 'md 17 anti tank mines',
    ['minedeployer gasmines'] = 'md 8 gas mines',
    -- Support Weapons
    ['latoneshot'] = 'eat 17 expendable anti tank',
    ['latoneshot booster'] = 'eat 17 expendable anti tank',
    ['expendablenapalmlauncher'] = 'eat 700 expendable napalm',
    ['expendablemassiverocketlauncher'] = 'eat 411 leveller',
    ['recoilless'] = 'gr 8 recoilless rifle',
    ['automaticcannon'] = 'ac 8 autocannon',
    ['railgun'] = 'rs 422 railgun',
    ['fafmissilelauncher'] = 'faf 14 spear',
    ['fafmissilelauncherhelghast'] = 'sta x3 w a s p launcher',
    ['laserguidedmissilelauncher'] = 'mls 4x commando',
    ['air burst rocket launcher'] = 'rl 77 airburst rocket launcher',
    ['machinegun'] = 'mg 43 machine gun',
    ['machinegun presidentreward'] = 'mg 43 machine gun',
    ['lightmachinegun'] = 'm 105 stalwart',
    ['heavy mg'] = 'mg 206 heavy machine gun',
    ['minigun'] = 'm 1000 maxigun',
    ['expendable machinegun'] = 'mgx 42 bullet storm',
    ['sniper'] = 'apw 1 anti materiel rifle',
    ['sniperrifleduo'] = 'amw 20 apex',
    ['grenadelauncher'] = 'gl 21 grenade launcher',
    ['beltfedgrenadelauncher'] = 'gl 28 belt fed grenade launcher',
    ['grenadelaunchertactical'] = 'gl 52 de escalator',
    ['flamethrower'] = 'flam 40 flamethrower',
    ['heavy flamethrower'] = 'b flam 80 cremator',
    ['lasercannon'] = 'las 98 laser cannon',
    ['laserrifleion'] = 'las 99 quasar cannon',
    ['laserpulsecannon'] = 'las 99 quasar cannon',
    ['arcthrower'] = 'arc 3 arc thrower',
    ['chem gun'] = 'tx 41 sterilizer',
    ['harpoon gun'] = 's 11 speargun',
    ['plasmablaster'] = 'plas 45 epoch',
    ['energy weapon shark'] = '40 k meltagun',
    ['piercer rifle sting'] = 'di 2 shield piercer',
    ['carryablebombsting'] = 'bom 30 stone burner',
    ['c4'] = 'b md c4 pack',
    ['remoteexplosives'] = 'b md c4 pack',
    ['minimissile'] = 'ms 11 solo silo',
    ['melee flag'] = 'cqc 1 one true flag',
    ['melee chainsaw greatsword'] = 'cqc 9 defoliation tool',
    ['melee sledge hammer'] = 'cqc 20 breaching hammer',
    -- Backpacks & Drones
    ['ammobackpack'] = 'b 1 supply pack',
    ['hellbombbackpack'] = 'b 100 portable hellbomb',
    ['missionhellbombbackpack'] = 'portable hellbomb',
    ['darkfluidbackpack'] = 'dark fluid vessel',
    ['medicbackpack presidentreward'] = 'medic backpack',
    ['jumppackbackpack'] = 'lift 850 jump pack',
    ['jumppackbackpack presidentreward'] = 'lift 850 jump pack',
    ['hoverpackbackpack'] = 'lift 860 hover pack',
    ['displacementbackpack'] = 'lift 182 warp pack',
    ['energyshieldbackpack'] = 'sh 32 shield generator pack',
    ['ballisticshield'] = 'sh 20 ballistic shield backpack',
    ['directionalenergyshield'] = 'sh 51 directional shield',
    ['dronemg'] = 'ax ar 23 guard dog',
    ['drone laser rifle'] = 'ax las 5 rover',
    ['drone gasprojector'] = 'ax tx 13 dog breath',
    ['drone stun'] = 'ax arc 3 k 9',
    ['drone flamethrower'] = 'ax flam 75 hot dog',
    -- Vehicles & Exosuits
    ['dropoffcombatwalker'] = 'exo 45 patriot exosuit',
    ['dropoffcombatwalker presidentreward'] = 'exo 45 patriot exosuit',
    ['dropoffcombatwalker autocannon'] = 'exo 49 emancipator exosuit',
    ['dropoffcombatwalkerlumberer'] = 'exo 51 lumberer exosuit',
    ['dropoffcombatwalker breacher'] = 'exo 55 breakthrough exosuit',
    ['dropofffrv'] = 'm 102 gunner frv',
    ['dropofffrv gunner booster'] = 'm 102 gunner frv',
    ['dropofffrv supply'] = 'm 103 supply frv',
    ['dropofffrv supply booster'] = 'm 103 supply frv',
    ['dropofffrv flamer'] = 'm 104 incinerator frv',
    ['dropofffrv flamer booster'] = 'm 104 incinerator frv',
    ['dropofftank'] = 'td 220 bastion mk xvi',
    ['dropofftankstorm'] = 'td 110 maelstrom',
    -- Mission, Resupply, SEAF & Utility
    ['ammorack'] = 'resupply',
    ['ammorack presidentreward'] = 'resupply',
    ['healthpackrack'] = 'medical supplies',
    ['healthpackrack presidentreward'] = 'medical supplies',
    ['reinforcementbeacon'] = 'reinforce',
    ['tutorial reinforcementbeacon'] = 'reinforce',
    ['sosbeacon'] = 'sos beacon',
    ['dropoffhellbomb'] = 'hellbomb',
    ['seaf gun'] = 'seaf artillery',
    ['dropoffseafsquad'] = 'seaf squad',
    ['prospectingdrill'] = 'prospecting drill',
    ['dropoffpoisondrill'] = 'hive breaker drill',
    ['seismicprobe'] = 'seismic probe',
    ['mobilecommsrelay'] = 'portable comms relay',
    ['raiseflag'] = 'super earth flag',
    ['raiseflag no clear area'] = 'super earth flag',
    ['shouldermountedcamera'] = 'tactical video camera',
    ['spiresterilizer'] = 'spire sterilizer',
    ['scrambler'] = 'scrambler',
    ['drillingcharge'] = 'drilling charge',
    ['datajack'] = 'data jack',
    ['bugthumper'] = 'thumper',
    ['tcs03thumper'] = 'thumper',
    ['callindestroyer'] = 'call in super destroyer',
    ['uploaddiscovery'] = 'upload data',
    ['carrydata'] = 'sssd delivery',
    ['cyborgcarrydata'] = 'sssd delivery',
    ['dropoffcargocontainer'] = 'cargo container',
    ['dropoffspecialcargocontainer'] = 'cargo container',
    ['carpetbomb'] = 'carpet bomb',
    ['nuke'] = 'nuke',
    ['extractionbeacon'] = 'extraction beacon',
    ['emergencyextractionbeacon'] = 'extraction beacon',
    ['immediateextractionbeacon'] = 'extraction beacon',
    ['extract'] = 'extract',
    ['tutorial extract'] = 'extract',
    ['oilrigextract'] = 'extract',
    ['dropoffbugplug'] = 'bug plug',
    ['tankreloadhe'] = 'tank reload he',
    ['tankreloadat'] = 'tank reload at',
    ['tankreloadcanister'] = 'tank reload canister',
    ['jammedpinata'] = 'jammed pinata',
}

PAT.mission_strat_whitelist = {
    ['reinforcementbeacon'] = true,
    ['tutorial reinforcementbeacon'] = true,
    ['tutorialreinforcementbeacon'] = true,
    ['ammorack'] = true,
    ['ammorack presidentreward'] = true,
    ['ammorackpresidentreward'] = true,
    ['resupply'] = true,
    ['dropoffhellbomb'] = true,
    ['hellbomb'] = true,
    ['missionhellbombbackpack'] = true,
    ['seaf gun'] = true,
    ['seafgun'] = true,
    ['seaf artillery'] = true,
    ['seafartillery'] = true,
}

PAT.strat_colors = {
    -- Offensive (Red): Eagles, Buzzard, Orbitals, Carpet Bomb / Nuke
    ['eaglebomb'] = 'offensive',
    ['eagleairstrike'] = 'offensive',
    ['eaglestrafe'] = 'offensive',
    ['eagleairstrikesmoke'] = 'offensive',
    ['eagleclusterbombs'] = 'offensive',
    ['eagleairstrikenapalm'] = 'offensive',
    ['eagleairstrikegas'] = 'offensive',
    ['eaglerocket'] = 'offensive',
    ['eaglemissile'] = 'offensive',
    ['eaglecas'] = 'offensive',
    ['eagleflyby'] = 'offensive',
    ['eaglerearm'] = 'offensive',
    ['bombercarpetbomb'] = 'offensive',
    ['bombergunpods'] = 'offensive',
    ['bombernuke'] = 'offensive',
    ['bombercarpetnapalm'] = 'offensive',
    ['bombercarpetwasp'] = 'offensive',
    ['bomberrearm'] = 'offensive',
    ['bombercarpet500'] = 'offensive',
    ['bombergas'] = 'offensive',
    ['bombersmoke'] = 'offensive',
    ['orbitalshot'] = 'offensive',
    ['orbitalshell'] = 'offensive',
    ['orbitalstrike'] = 'offensive',
    ['orbitalbarrage'] = 'offensive',
    ['orbitalwalkingbarrage'] = 'offensive',
    ['orbitalwalkingbarragesmoke'] = 'offensive',
    ['orbitallaser'] = 'offensive',
    ['orbitalrailcannon'] = 'offensive',
    ['orbitalnapalmbarrage'] = 'offensive',
    ['orbitalgatlingbarrage'] = 'offensive',
    ['orbitalgas'] = 'offensive',
    ['orbitalstun'] = 'offensive',
    ['orbitalsmoke'] = 'offensive',
    ['orbitalilluminationflare'] = 'offensive',
    ['orbitalconfetti'] = 'offensive',
    ['carpetbomb'] = 'offensive',
    ['nuke'] = 'offensive',
    -- Defensive (Green): Sentries, Emplacements, Mines, Shield Relay
    ['turretmachinegun'] = 'defensive',
    ['turretmachinegungpmg'] = 'defensive',
    ['turretautocannon'] = 'defensive',
    ['turretrocket'] = 'defensive',
    ['turretrocket presidentreward'] = 'defensive',
    ['turretmortar'] = 'defensive',
    ['turretmortar staticfield'] = 'defensive',
    ['turretmortar gas'] = 'defensive',
    ['turretflamethrower'] = 'defensive',
    ['turretlasercannon'] = 'defensive',
    ['turrettesla'] = 'defensive',
    ['turretmanned'] = 'defensive',
    ['turretmannedantitank'] = 'defensive',
    ['cover grenade launcher'] = 'defensive',
    ['energyshield'] = 'defensive',
    ['minedeployer'] = 'defensive',
    ['minedeployer incendiarymines'] = 'defensive',
    ['minedeployer antitank'] = 'defensive',
    ['minedeployer gasmines'] = 'defensive',
    -- Support / Supply (Blue): Support Weapons, Loadout Backpacks & Drones, Vehicles & Exosuits
    ['latoneshot'] = 'support',
    ['latoneshot booster'] = 'support',
    ['expendablenapalmlauncher'] = 'support',
    ['expendablemassiverocketlauncher'] = 'support',
    ['recoilless'] = 'support',
    ['automaticcannon'] = 'support',
    ['railgun'] = 'support',
    ['fafmissilelauncher'] = 'support',
    ['fafmissilelauncherhelghast'] = 'support',
    ['laserguidedmissilelauncher'] = 'support',
    ['air burst rocket launcher'] = 'support',
    ['machinegun'] = 'support',
    ['machinegun presidentreward'] = 'support',
    ['lightmachinegun'] = 'support',
    ['heavy mg'] = 'support',
    ['minigun'] = 'support',
    ['expendable machinegun'] = 'support',
    ['sniper'] = 'support',
    ['sniperrifleduo'] = 'support',
    ['grenadelauncher'] = 'support',
    ['beltfedgrenadelauncher'] = 'support',
    ['grenadelaunchertactical'] = 'support',
    ['flamethrower'] = 'support',
    ['heavy flamethrower'] = 'support',
    ['lasercannon'] = 'support',
    ['laserrifleion'] = 'support',
    ['laserpulsecannon'] = 'support',
    ['arcthrower'] = 'support',
    ['chem gun'] = 'support',
    ['harpoon gun'] = 'support',
    ['plasmablaster'] = 'support',
    ['energy weapon shark'] = 'support',
    ['piercer rifle sting'] = 'support',
    ['carryablebombsting'] = 'support',
    ['c4'] = 'support',
    ['remoteexplosives'] = 'support',
    ['minimissile'] = 'support',
    ['melee flag'] = 'support',
    ['melee chainsaw greatsword'] = 'support',
    ['melee sledge hammer'] = 'support',
    ['ammobackpack'] = 'support',
    ['hellbombbackpack'] = 'support',
    ['medicbackpack presidentreward'] = 'support',
    ['jumppackbackpack'] = 'support',
    ['jumppackbackpack presidentreward'] = 'support',
    ['hoverpackbackpack'] = 'support',
    ['displacementbackpack'] = 'support',
    ['energyshieldbackpack'] = 'support',
    ['ballisticshield'] = 'support',
    ['directionalenergyshield'] = 'support',
    ['dronemg'] = 'support',
    ['drone laser rifle'] = 'support',
    ['drone gasprojector'] = 'support',
    ['drone stun'] = 'support',
    ['drone flamethrower'] = 'support',
    ['dropoffcombatwalker'] = 'support',
    ['dropoffcombatwalker presidentreward'] = 'support',
    ['dropoffcombatwalker autocannon'] = 'support',
    ['dropoffcombatwalkerlumberer'] = 'support',
    ['dropoffcombatwalker breacher'] = 'support',
    ['dropofffrv'] = 'support',
    ['dropofffrv gunner booster'] = 'support',
    ['dropofffrv supply'] = 'support',
    ['dropofffrv supply booster'] = 'support',
    ['dropofffrv flamer'] = 'support',
    ['dropofffrv flamer booster'] = 'support',
    ['dropofftank'] = 'support',
    ['dropofftankstorm'] = 'support',
    -- Mission & Utility (Yellow)
    ['missionhellbombbackpack'] = 'mission',
    ['darkfluidbackpack'] = 'mission',
    ['ammorack'] = 'mission',
    ['ammorack presidentreward'] = 'mission',
    ['healthpackrack'] = 'mission',
    ['healthpackrack presidentreward'] = 'mission',
    ['reinforcementbeacon'] = 'mission',
    ['tutorial reinforcementbeacon'] = 'mission',
    ['sosbeacon'] = 'mission',
    ['dropoffhellbomb'] = 'mission',
    ['seaf gun'] = 'mission',
    ['dropoffseafsquad'] = 'mission',
    ['prospectingdrill'] = 'mission',
    ['dropoffpoisondrill'] = 'mission',
    ['seismicprobe'] = 'mission',
    ['mobilecommsrelay'] = 'mission',
    ['raiseflag'] = 'mission',
    ['raiseflag no clear area'] = 'mission',
    ['shouldermountedcamera'] = 'mission',
    ['spiresterilizer'] = 'mission',
    ['scrambler'] = 'mission',
    ['drillingcharge'] = 'mission',
    ['datajack'] = 'mission',
    ['bugthumper'] = 'mission',
    ['tcs03thumper'] = 'mission',
    ['callindestroyer'] = 'mission',
    ['uploaddiscovery'] = 'mission',
    ['carrydata'] = 'mission',
    ['cyborgcarrydata'] = 'mission',
    ['dropoffcargocontainer'] = 'mission',
    ['dropoffspecialcargocontainer'] = 'mission',
    ['extractionbeacon'] = 'mission',
    ['emergencyextractionbeacon'] = 'mission',
    ['immediateextractionbeacon'] = 'mission',
    ['extract'] = 'mission',
    ['tutorial extract'] = 'mission',
    ['oilrigextract'] = 'mission',
    ['dropoffbugplug'] = 'mission',
    ['tankreloadhe'] = 'mission',
    ['tankreloadat'] = 'mission',
    ['tankreloadcanister'] = 'mission',
    ['jammedpinata'] = 'mission',
}

local WEAPON_KEYS_DESC = {}
for k, _ in pairs(WEAPONS) do
    if #k >= 4 then
        WEAPON_KEYS_DESC[#WEAPON_KEYS_DESC + 1] = k
    end
end
table.sort(WEAPON_KEYS_DESC, function(a, b) return #a > #b end)

for i = 1, #ENEMIES do
    local item = ENEMIES[i]
    item.zh_cn_low = string.lower(item.zh_cn or '')
    item.zh_tw_low = string.lower(item.zh_tw or '')
end

local function strip_source_prefixes(raw)
    if type(raw) ~= 'string' or raw == '' then return '' end
    local s = raw
    local low = string.lower(s)
    if string.sub(low, 1, 8) == 'vehicle/' then
        s = string.sub(s, 9)
        low = string.lower(s)
    end
    if string.sub(low, 1, 15) == 'support_weapon/' then
        s = string.sub(s, 16)
        low = string.lower(s)
    elseif string.sub(low, 1, 9) == 'backpack/' then
        s = string.sub(s, 10)
        low = string.lower(s)
    elseif string.sub(low, 1, 10) == 'throwable/' then
        s = string.sub(s, 11)
        low = string.lower(s)
    elseif string.sub(low, 1, 7) == 'weapon/' then
        s = string.sub(s, 8)
        low = string.lower(s)
    end
    if string.sub(low, 1, 10) == 'stratagem/' then
        s = string.sub(s, 11)
        low = string.lower(s)
        if string.match(low, '^v%d+/') then
            s = string.gsub(s, '^[Vv]%d+/', '', 1)
            low = string.lower(s)
        end
    end
    if string.sub(low, 1, 21) == 'entity/v1/helldivers/' then
        s = string.sub(s, 22)
        low = string.lower(s)
    end
    if string.sub(low, 1, 14) == 'stratagemtype_' then
        s = string.sub(s, 15)
    elseif string.sub(low, 1, 10) == 'stratagem_' then
        s = string.sub(s, 11)
    end
    s = string.gsub(s, '/impact[_%d]*$', '')
    s = string.gsub(s, '/ability[_%d]*$', '')
    s = string.gsub(s, '/vehicle_crash[_%d]*$', '')
    s = string.gsub(s, '/detonation[_%d]*$', '')
    s = string.gsub(s, '/explosive[_%d]*$', '')
    s = string.gsub(s, '/behavior[_%d]*$', '')
    s = string.gsub(s, '/payload_impact[_%d]*$', '')
    s = string.gsub(s, '/payload_expiry[_%d]*$', '')
    s = string.gsub(s, '/shell_impact[_%d]*$', '')
    return s
end

local function sync_lookup_cache(lang)
    if CACHE.lang ~= lang or CACHE.exo ~= ST.active_exosuit then
        CACHE.lang = lang
        CACHE.exo = ST.active_exosuit
        fc_clear(CACHE.wname_full); 
        fc_clear(CACHE.wname_skip); 
        fc_clear(CACHE.wname_noraw); 
    end
end

local function lookup_stratagem_dict(norm)
    if type(norm) ~= 'string' or norm == '' then return nil end
    return STRATAGEM_INTERNAL_NAMES[norm] or STRATAGEM_INTERNAL_NAMES[string.gsub(norm, '%s+', '')]
end

function UTIL.lookup_weapon_type(type_val)
    if type_val == nil or type_val == '' then return nil end
    local key = string.upper(tostring(type_val))
    key = string.gsub(key, '^0X', '')
    local wkey = SOURCE_TYPE_WEAPONS[key]
    if wkey and WEAPONS[wkey] then
        local lang = get_lang()
        return WEAPONS[wkey][lang] or WEAPONS[wkey].en
    end
    local sname = SOURCE_TYPE_NAMES[key] or (ST.source_type_names and ST.source_type_names[key])
    if type(sname) == 'string' and sname ~= '' then
        return UTIL.lookup_weapon_name(sname, true)
    end
    return nil
end

function UTIL.lookup_weapon_name(raw, skip_type, no_raw_fallback)
    if type(raw) ~= 'string' or raw == '' then return nil end
    local lang = get_lang()
    sync_lookup_cache(lang)
    local memo_tbl
    if not skip_type and not no_raw_fallback then
        memo_tbl = CACHE.wname_full
    elseif skip_type and not no_raw_fallback then
        memo_tbl = CACHE.wname_skip
    elseif not skip_type and no_raw_fallback then
        memo_tbl = CACHE.wname_noraw
    end
    if memo_tbl then
        local mv = fc_get(memo_tbl, raw)
        if mv ~= nil then
            return mv or nil
        end
    end

    local res = nil
    if not skip_type then
        res = UTIL.lookup_weapon_type(raw)
    end
    if not res then
        local cleaned = strip_source_prefixes(raw)
        local low = string.lower(cleaned)
        if not (string.find(low, 'avatar', 1, true)
           or string.find(low, 'helldiver', 1, true)
           or string.find(low, 'unresolved', 1, true)
           or string.find(low, 'player', 1, true)) then
            local specific_exo = detect_exosuit_model(cleaned)
            if specific_exo and WEAPONS[specific_exo] then
                ST.active_exosuit = specific_exo
                res = WEAPONS[specific_exo][lang] or WEAPONS[specific_exo].en
            else
                local n = UTIL.norm_str(cleaned)
                local wkey = lookup_stratagem_dict(n)
                if wkey and WEAPONS[wkey] then
                    res = WEAPONS[wkey][lang] or WEAPONS[wkey].en
                elseif n ~= '' and WEAPONS[n] then
                    local entry = WEAPONS[n]
                    if entry == WEAPONS['exosuit'] and ST.active_exosuit and WEAPONS[ST.active_exosuit] then
                        entry = WEAPONS[ST.active_exosuit]
                    end
                    res = entry[lang] or entry.en
                else
                    local n_orig = UTIL.norm_str(raw)
                    if n_orig ~= '' and WEAPONS[n_orig] then
                        local entry = WEAPONS[n_orig]
                        if entry == WEAPONS['exosuit'] and ST.active_exosuit and WEAPONS[ST.active_exosuit] then
                            entry = WEAPONS[ST.active_exosuit]
                        end
                        res = entry[lang] or entry.en
                    elseif n ~= '' then
                        for i = 1, #WEAPON_KEYS_DESC do
                            local k = WEAPON_KEYS_DESC[i]
                            if string.find(n, k, 1, true) then
                                local best_entry = WEAPONS[k]
                                if best_entry == WEAPONS['exosuit'] and ST.active_exosuit and WEAPONS[ST.active_exosuit] then
                                    best_entry = WEAPONS[ST.active_exosuit]
                                end
                                res = best_entry[lang] or best_entry.en
                                break
                            end
                        end
                    end
                end
                if not res and not no_raw_fallback and #raw <= 32 and not string.find(raw, '_', 1, true) and not string.find(raw, '/', 1, true) then
                    res = raw
                end
            end
        end
    end

    if memo_tbl then
        fc_set(memo_tbl, raw, res or false)
    end
    return res
end

function UTIL.is_melee_weapon_name(nm)
    if type(nm) ~= 'string' or nm == '' then return false end
    local n = UTIL.norm_str(nm)
    if n == '' then return false end
    if string.sub(n, 1, 4) == 'cqc ' then return true end
    for i = 1, #PAT.melee_names do
        if string.find(n, PAT.melee_names[i], 1, true) then return true end
    end
    return false
end

function UTIL.has_melee_evidence(ev)
    if type(ev) ~= 'table' or type(ev.means) ~= 'table' then return false end
    if string.lower(tostring(ev.means.kind or '')) == 'melee' then return true end
    local mname = UTIL.lookup_weapon_name(ev.means.name, true)
    if UTIL.is_melee_weapon_name(mname) then return true end
    local mtype = UTIL.lookup_weapon_type(ev.means.type)
    return UTIL.is_melee_weapon_name(mtype)
end

function UTIL.learn_source_type(type_val, name_val)
    if type(type_val) ~= 'string' or type_val == '' then return end
    if type(name_val) ~= 'string' or name_val == '' then return end
    local key = string.gsub(string.upper(type_val), '^0X', '')
    if not string.match(key, '^[0-9A-F]+$') then return end
    if SOURCE_TYPE_NAMES[key] then return end
    if ST.source_type_names[key] == name_val then return end
    ST.source_type_names[key] = name_val
    fc_clear(CACHE.wname_full); 
    fc_clear(CACHE.wname_noraw); 
end

local function match_enemy_item(cand)
    local cached = fc_get(CACHE.enemy_item, cand)
    if cached ~= nil then
        return cached or nil
    end
    local found = nil
    local norm = UTIL.norm_str(cand)
    if norm ~= '' then
        for i = 1, #INTERNAL_ENEMIES do
            local item = INTERNAL_ENEMIES[i]
            if string.find(norm, item.pat, 1, true) then
                found = item
                break
            end
        end
    end
    if not found then
        local low = string.lower(cand)
        for i = 1, #ENEMIES do
            local item = ENEMIES[i]
            if (norm ~= '' and string.find(norm, item.pat, 1, true))
               or (item.zh_cn_low ~= '' and string.find(low, item.zh_cn_low, 1, true))
               or (item.zh_tw_low ~= '' and string.find(low, item.zh_tw_low, 1, true)) then
                found = item
                break
            end
        end
    end
    fc_set(CACHE.enemy_item, cand, found or false)
    return found
end

function UTIL.classify_enemy(ev)
    local lang = get_lang()
    if type(ev) ~= 'table' then
        return T('hostile'), 'normal'
    end
    if type(ev.type) == 'string' and TYPE_HASH_ENEMIES[ev.type] then
        local entry = TYPE_HASH_ENEMIES[ev.type]
        return entry[lang] or entry.en, entry.tier
    end

    local raw_name = nil
    local function check_cand(v)
        if type(v) ~= 'string' or v == '' then return nil end
        if not raw_name and #v <= 32
           and not string.find(v, '_', 1, true)
           and not string.find(v, '/', 1, true)
           and not string.find(string.lower(v), 'unresolved', 1, true) then
            raw_name = v
        end
        return match_enemy_item(v)
    end

    for i = 1, #PAT.enemy_fields do
        local m = check_cand(ev[PAT.enemy_fields[i]])
        if m then return m[lang] or m.en, m.tier end
    end
    if type(ev.entity) == 'table' then
        for i = 1, #PAT.entity_fields do
            local m = check_cand(ev.entity[PAT.entity_fields[i]])
            if m then return m[lang] or m.en, m.tier end
        end
    end
    local eid = ev.entity_id or ev.target_entity or ev.entity or ev.unit
    if eid ~= nil then
        local m = check_cand(ST.entity_names[eid_key(eid)])
        if m then return m[lang] or m.en, m.tier end
    end
    if type(ev.type) == 'string' and TYPE_HASH_ENEMY_NAMES[ev.type] then
        local m = check_cand(TYPE_HASH_ENEMY_NAMES[ev.type])
        if m then return m[lang] or m.en, m.tier end
    end

    local tier = 'normal'
    local th = ev.enemy_tier or ev.tier
    if type(th) == 'string' then
        local tier_hint = string.lower(th)
        if tier_hint == 'heavy' or tier_hint == 'vehicle' or tier_hint == 'boss' then
            tier = 'heavy'
        elseif tier_hint == 'elite' or tier_hint == 'medium' then
            tier = 'elite'
        end
    end
    return raw_name or T('hostile'), tier
end

function UTIL.resolve_ammo_weapon(D)
    if (ST.clock - ST.ammo_cache_at) < 0.12 then
        return ST.ammo_cache_w, ST.ammo_cache_slot, ST.ammo_cache_fp
    end
    if not D or type(D.player_ammo) ~= 'function' then return nil, nil, false end
    local ok, ammo = pcall(D.player_ammo)
    if not ok or type(ammo) ~= 'table' then return nil, nil, false end
    local w = ammo.weapon or ammo
    if type(w) ~= 'table' then return nil, nil, false end
    track_handheld_ammo(w, ammo)

    local lang = get_lang()
    local found = UTIL.lookup_weapon_type(w.type) or UTIL.lookup_weapon_name(w.name or w.entity)
    if found then
        ST.ammo_cache_at = ST.clock
        ST.ammo_cache_w = found
        ST.ammo_cache_slot = nil
        ST.ammo_cache_fp = false
        return found, nil, false
    end

    if w.entity ~= nil and ST.weapon_entity_names[w.entity] then
        local learned = ST.weapon_entity_names[w.entity]
        ST.ammo_cache_at = ST.clock
        ST.ammo_cache_w = learned
        ST.ammo_cache_slot = nil
        ST.ammo_cache_fp = false
        return learned, nil, false
    end

    local slot_raw = string.lower(tostring(w.slot or w.category or ''))
    local slot = 'primary'
    if string.find(slot_raw, 'secondary', 1, true) or string.find(slot_raw, 'sidearm', 1, true) or slot_raw == '2' then
        slot = 'secondary'
    elseif string.find(slot_raw, 'support', 1, true) or slot_raw == '3' then
        slot = 'support'
    elseif string.find(slot_raw, 'stratagem', 1, true) then
        slot = 'stratagem'
    end

    local cap = tonumber(w.capacity)
    local mags = tonumber(w.mags_max or w.spare_magazines or w.spare_rounds)
    local is_heat_weapon = (w.ammo_type == 'heat') or (type(w.heat) == 'table')
    if cap and not is_heat_weapon then
        local wkey = nil
        if mags then
            local k1 = string.format('%s:%d:%d', slot, math.floor(cap), math.floor(mags))
            wkey = WEAPON_FP[k1] or WEAPON_FP[string.format('%d:%d', math.floor(cap), math.floor(mags))]
        end
        if not wkey and not (slot == 'primary' and math.floor(cap) == 100 and mags ~= nil and math.floor(mags) ~= 6) then
            wkey = WEAPON_FP[string.format('%s:%d', slot, math.floor(cap))]
        end
        if wkey and WEAPONS[wkey] then
            local r = WEAPONS[wkey][lang] or WEAPONS[wkey].en
            ST.ammo_cache_at = ST.clock
            ST.ammo_cache_w = r
            ST.ammo_cache_slot = nil
            ST.ammo_cache_fp = true
            return r, nil, true
        end
    end

    local sl = nil
    if slot == 'secondary' then sl = T('secondary')
    elseif slot == 'support' then sl = T('support')
    elseif slot == 'stratagem' then sl = T('stratagem')
    elseif slot_raw ~= '' then sl = T('primary') end
    ST.ammo_cache_at = ST.clock
    ST.ammo_cache_w = nil
    ST.ammo_cache_slot = sl
    ST.ammo_cache_fp = true
    return nil, sl, true
end

local function find_recent_zone_weapon(pos, heavy_only, max_age)
    local has_pos = type(pos) == 'table' and type(pos.x) == 'number' and type(pos.y) == 'number'
    local best_w = nil
    local best_d2 = 1e18
    for i = #ST.recent_zones, 1, -1 do
        local z = ST.recent_zones[i]
        if z.expires > ST.clock and (not heavy_only or (z.is_heavy_expl and (ST.clock - (z.created_at or 0)) <= (max_age or 2.5))) then
            if has_pos and z.x and z.y then
                local dx = pos.x - z.x
                local dy = pos.y - z.y
                local dz = (pos.z or 0) - (z.z or 0)
                local d2 = dx * dx + dy * dy + dz * dz
                local max_r = z.radius or (z.is_dot and 16.0 or 12.0)
                if d2 <= max_r * max_r and d2 < best_d2 then
                    best_d2 = d2
                    best_w = z.weapon
                end
            elseif (z.is_dot or (heavy_only and z.is_heavy_expl)) and not best_w then
                best_w = z.weapon
            end
        end
    end
    return best_w
end

local function is_automated_weapon(w)
    if type(w) ~= 'string' or w == '' then return false end
    local cached = fc_get(CACHE.automated, w)
    if cached ~= nil then return cached end
    local rid = UTIL.classify_ribbon_weapon and UTIL.classify_ribbon_weapon(w, w) or nil
    local res = (rid == 'sentry' or rid == 'orbital' or rid == 'eagle')
    fc_set(CACHE.automated, w, res)
    return res
end

local function is_gunbutt_melee(ev, D, held_w)
    if type(ev) ~= 'table' then return false end
    if UTIL.is_melee_weapon_name(held_w) then return false end
    if get_active_mounted_weapon(get_lang()) ~= nil then return false end
    if (ST.clock - ST.last_non_dot_expl_at) <= 0.40 then return false end
    UTIL.poll_handheld_ammo_delta(D)
    if (ST.clock - ST.last_firearm_src_hit_at) <= 0.25 then return false end
    if (ST.clock - ST.last_handheld_fire_at) <= 0.25 then return false end
    local vpos = ev.position or (type(ev.victim) == 'table' and ev.victim.pos)
    if type(vpos) ~= 'table' or type(vpos.x) ~= 'number' then return false end
    local ppos = ST.cached_player_pos
    if D and type(D.player) == 'function' then
        local ok_p, pl = pcall(D.player)
        if ok_p and type(pl) == 'table' and type(pl.position) == 'table' and type(pl.position.x) == 'number' then
            ppos = pl.position
        end
    end
    if type(ppos) ~= 'table' or type(ppos.x) ~= 'number' then return false end
    local dx = vpos.x - ppos.x
    local dy = vpos.y - ppos.y
    local dz = (vpos.z or 0) - (ppos.z or 0)
    return (dx * dx + dy * dy + dz * dz) <= (3.6 * 3.6)
end

function UTIL.resolve_weapon(ev, D)
    local lang = get_lang()
    local is_avatar_kill = false
    ST.last_kill_was_fallback_melee = false
    ST.last_kill_was_fp_guess = false
    local eid = type(ev) == 'table' and (ev.entity_id or (type(ev.victim) == 'table' and ev.victim.id) or (type(ev.entity) == 'table' and ev.entity.id)) or nil
    local dmg_rec = eid and ST.last_dmg_weapon[eid_key(eid)] or nil
    if dmg_rec and (ST.clock - dmg_rec.at) > 20.0 then
        dmg_rec = nil
    end
    local is_delayed_cookoff = type(ev) == 'table' and (
        ev.killer_self == true
        or ev.killer_from_down == true
        or (dmg_rec ~= nil and (ST.clock - dmg_rec.at) >= 1.0 and type(ev.means) == 'table' and ev.means.confidence == 'held')
    )

    if type(ev) == 'table' then
        if ev.killer_name == 'avatar_helldiver'
           or string.find(string.lower(tostring(ev.killer_semantic_id or '')), 'avatar_helldiver', 1, true) ~= nil then
            is_avatar_kill = true
        end
        -- Step 1: High-confidence ev.means ONLY (owner / explosion / entity, NOT held guess)
        if type(ev.means) == 'table' and ev.means.confidence ~= 'none' and ev.means.confidence ~= 'held' then
            local mfound = UTIL.lookup_weapon_type(ev.means.type) or UTIL.lookup_weapon_name(ev.means.name)
            if mfound then return fix_piercer_misattrib(mfound, D) end
        end
        -- Step 2: Explicit event fields
        for i = 1, #PAT.ev_wtype_keys do
            local found = UTIL.lookup_weapon_type(ev[PAT.ev_wtype_keys[i]])
            if found then return fix_piercer_misattrib(found, D) end
        end
        for i = 1, #PAT.ev_wname_keys do
            local found = UTIL.lookup_weapon_name(ev[PAT.ev_wname_keys[i]])
            if found then return fix_piercer_misattrib(found, D) end
        end
        if type(ev.sources) == 'table' then
            local fallback_s = nil
            for i = 1, #ev.sources do
                local s = ev.sources[i]
                if type(s) == 'table' then
                    local found = UTIL.lookup_weapon_type(s.type) or UTIL.lookup_weapon_name(s.name)
                    if found then
                        if (tonumber(s.kills) or 1) > 0 then
                            return found
                        elseif not fallback_s then
                            fallback_s = found
                        end
                    end
                end
            end
            if fallback_s then return fallback_s end
        end
        -- Step 3: Explicit automated attacker or delayed cook-off from entity_damaged
        if dmg_rec and dmg_rec.weapon and (is_delayed_cookoff or (dmg_rec.explicit and is_automated_weapon(dmg_rec.weapon))) then
            return dmg_rec.weapon
        end
        -- Step 4: Explosion/DoT zone attribution
        if is_delayed_cookoff or (type(ev.means) == 'table' and ev.means.confidence == 'none') then
            local zw = find_recent_zone_weapon(ev.position)
            if zw then return zw end
        end
        -- Step 5: Automated source guard against confidence=='held' guesses
        if ST.last_credit_source and ST.last_credit_source_ttl > 0 then
            local cfound = UTIL.lookup_weapon_name(ST.last_credit_source)
            if cfound and is_automated_weapon(cfound) and (ST.clock - ST.last_held_hit_at) > 0.45 then
                return cfound
            end
        end
        if ST.last_auto_dmg_source and (ST.clock - ST.last_auto_dmg_at) <= 1.2 and (ST.clock - ST.last_held_hit_at) > 0.45 then
            return ST.last_auto_dmg_source
        end
        -- Step 5.5: Heavy standalone explosions, mounted vehicle/emplacement & gun-butt (F) melee before held-gun guess
        if not is_delayed_cookoff then
            UTIL.poll_handheld_ammo_delta(D)
            local heavy_zw = find_recent_zone_weapon(ev.position, true, 2.5)
            if heavy_zw and (ST.clock - ST.last_firearm_src_hit_at) > 0.35 and (ST.clock - ST.last_handheld_fire_at) > 0.35 then
                return heavy_zw
            end
            local mounted_w = get_active_mounted_weapon(lang)
            if mounted_w then
                return mounted_w
            end
            if is_avatar_kill then
                local held_pre = UTIL.resolve_ammo_weapon(D)
                if UTIL.has_melee_evidence(ev) then
                    if UTIL.is_melee_weapon_name(held_pre) then
                        return held_pre
                    end
                    return T('melee')
                end
                if is_gunbutt_melee(ev, D, held_pre) then
                    return T('melee')
                end
            end
        end
        -- Step 6: Low-confidence ev.means ('held') when not delayed cook-off
        if type(ev.means) == 'table' and ev.means.confidence == 'held' and not is_delayed_cookoff then
            local mfound = UTIL.lookup_weapon_type(ev.means.type) or UTIL.lookup_weapon_name(ev.means.name)
            if mfound then return mfound end
        end
    end

    if ST.last_credit_source and ST.last_credit_source_ttl > 0 then
        local cfound = UTIL.lookup_weapon_name(ST.last_credit_source)
        if cfound then return cfound end
    end

    if is_avatar_kill then
        local best_w = find_recent_zone_weapon(type(ev) == 'table' and ev.position or nil)
        if best_w then return best_w end
        if D and type(D.player) == 'function' then
            local ok_p, pl = pcall(D.player)
            if ok_p and type(pl) == 'table' then
                local v = pl.vehicle or pl.mount
                if type(v) == 'table' then
                    local vfound = UTIL.lookup_weapon_name(v.name or v.type or v.semantic_id or v.entity)
                    if vfound then return vfound end
                    local vs = string.lower(tostring(v.name or v.semantic_id or v.kind or ''))
                    if string.find(vs, 'walker', 1, true) or string.find(vs, 'exo', 1, true) then
                        local exo_key = ST.active_exosuit or 'exosuit'
                        return WEAPONS[exo_key][lang] or WEAPONS[exo_key].en
                    elseif string.find(vs, 'tank', 1, true) then
                        return WEAPONS['td 220 bastion mk xvi'][lang] or WEAPONS['td 220 bastion mk xvi'].en
                    end
                elseif type(v) == 'string' and v ~= '' then
                    local vfound = UTIL.lookup_weapon_name(v)
                    if vfound then return vfound end
                end
            end
        end
        if dmg_rec and dmg_rec.weapon then
            return dmg_rec.weapon
        end
        local held_w, held_slot_label, held_is_fp = UTIL.resolve_ammo_weapon(D)
        if held_w then
            ST.last_kill_was_fp_guess = (held_is_fp == true)
            return held_w
        end
        if ST.last_strike and ST.last_strike_ttl > 0 then
            local sfound = UTIL.lookup_weapon_name(ST.last_strike)
            if sfound then return sfound end
        end
        if UTIL.has_melee_evidence(ev) then
            ST.last_kill_was_fallback_melee = true
            return T('melee')
        end
        if held_slot_label then
            ST.last_kill_was_fp_guess = true
            return held_slot_label
        end
        if ST.last_held_weapon and (ST.clock - ST.last_held_hit_at) <= 3.0 then
            return ST.last_held_weapon
        end
        ST.last_kill_was_fp_guess = true
        return T('primary')
    end

    local ammo_w, ammo_slot_label, ammo_is_fp = UTIL.resolve_ammo_weapon(D)
    if ammo_w then
        ST.last_kill_was_fp_guess = (ammo_is_fp == true)
        return ammo_w
    end

    if ST.last_strike and ST.last_strike_ttl > 0 then
        local sfound = UTIL.lookup_weapon_name(ST.last_strike)
        if sfound then return sfound end
    end

    if dmg_rec and dmg_rec.weapon then
        return dmg_rec.weapon
    end
    if ammo_slot_label then
        ST.last_kill_was_fp_guess = true
        return ammo_slot_label
    end
    if ST.last_held_weapon and (ST.clock - ST.last_held_hit_at) <= 3.0 then
        return ST.last_held_weapon
    end

    ST.last_kill_was_fp_guess = true
    return T('primary')
end

function UTIL.push_line(label, pts, is_bonus, color, phase2_info, resolved_by_credit, kill_id)
    local score_str = (pts and pts > 0) and tostring(pts) or ''
    local full = score_str ~= '' and (label .. '  ' .. score_str) or label
    local offsets = UTIL.utf8_offsets(full)
    ST.next_seq = ST.next_seq + 1
    local entry = {
        id = ST.next_seq,
        kill_id = kill_id,
        label = label,
        pts = pts or 0,
        full = full,
        offsets = offsets, chars = offsets,
        total_chars = #offsets,
        revealed = 0,
        type_acc = 0,
        cursor_after = 0.30,
        is_bonus = is_bonus and true or false,
        color = color or { 244, 249, 255 },
        phase = 1,
        phase_delay = CFG.phase_delay,
        phase2 = phase2_info,
        created_at = ST.clock,
        weapon_resolved_by_credit = resolved_by_credit and true or false,
        y_cur = nil,
        enter_alpha = 0,
        exiting = false,
        exit_alpha = 1.0,
        erasing = false,
        erase_acc = 0,
    }
    ST.queue[#ST.queue + 1] = entry
    ST.score_hold = CFG.hold_time
    for i = 1, #ST.lines do
        local ln = ST.lines[i]
        if not ln.exiting and ln.erasing then
            ln.erasing = false
            ln.erase_acc = 0
            ln.revealed = ln.total_chars
        end
    end
    return entry
end

function UTIL.pop_next_queued()
    if #ST.queue == 0 then return end
    local entry = table.remove(ST.queue, 1)
    local base_y = ST.last_sh * CFG.feed_y_frac
    local row_gap = 25 * CFG.feed_scale
    local dir = (CFG.feed_order == 'top') and 1 or -1
    entry.y_cur = base_y - dir * row_gap * 0.85
    entry.enter_alpha = 0.05
    table.insert(ST.lines, 1, entry)

    if entry.pts and entry.pts > 0 then
        ST.score_total = ST.score_total + entry.pts
        ST.score_pulse = 0.24
    end
    ST.score_hold = CFG.hold_time

    local active_count = 0
    for i = 1, #ST.lines do
        local ln = ST.lines[i]
        if not ln.exiting then
            if ln.erasing then
                ln.erasing = false
                ln.erase_acc = 0
                ln.revealed = ln.total_chars
            end
            active_count = active_count + 1
            if active_count > CFG.max_lines then
                ln.exiting = true
                ln.erasing = true
                ln.erase_acc = 0
            end
        end
    end
end

function UTIL.make_phase2(weapon_name, enemy_name)
    local p2_prefix = '[' .. weapon_name .. '] '
    local p2_enemy = enemy_name
    local p2_suffix = '  100'
    local p2_full = p2_prefix .. p2_enemy .. p2_suffix
    return {
        prefix = p2_prefix,
        enemy = p2_enemy,
        suffix = p2_suffix,
        prefix_len = #UTIL.utf8_offsets(p2_prefix),
        enemy_len = #UTIL.utf8_offsets(p2_enemy),
        full = p2_full,
        chars = UTIL.utf8_offsets(p2_full),
    }
end

function UTIL.patch_recent_weapon(weapon_name, count)
    if type(weapon_name) ~= 'string' or weapon_name == '' then return end
    local remaining = count or 1
    local function try_list(list, newest_first)
        local start_i = newest_first and #list or 1
        local end_i = newest_first and 1 or #list
        local step = newest_first and -1 or 1
        for i = start_i, end_i, step do
            if remaining <= 0 then break end
            local ln = list[i]
            if (ln.phase == 1 or ln.phase == 2) and ln.phase2 ~= nil and not ln.weapon_resolved_by_credit
               and (ST.clock - (ln.created_at or 0)) <= 1.50 then
                ln.phase2 = UTIL.make_phase2(weapon_name, ln.phase2.enemy)
                if ln.phase == 2 then
                    ln.full = ln.phase2.full
                    ln.offsets = ln.phase2.offsets
                ln.chars = ln.phase2.offsets
                ln.cached_cfg_ver = -1
                    ln.total_chars = #ln.chars
                    ln.revealed = ln.total_chars
                end
                ln.weapon_resolved_by_credit = true
                local new_rid = UTIL.classify_ribbon_weapon(weapon_name, weapon_name)
                if ln.ribbon_fallback_melee or (ln.ribbon_credited_id ~= new_rid) then
                    if ln.ribbon_credited_id and ST.ribbon_progress[ln.ribbon_credited_id] then
                        ST.ribbon_progress[ln.ribbon_credited_id] = math.max(0, ST.ribbon_progress[ln.ribbon_credited_id] - 1)
                    end
                    ln.ribbon_fallback_melee = false
                    if new_rid then
                        local ok_r, credited_rid = pcall(UTIL.track_ribbon_kill, weapon_name, nil, weapon_name)
                        if ok_r then
                            ln.ribbon_credited_id = credited_rid
                        end
                    else
                        ln.ribbon_credited_id = nil
                    end
                end
                remaining = remaining - 1
                ST.feed_dirty = true
    ST.feed_struct_dirty = true
            end
        end
    end
    try_list(ST.queue, true)
    if remaining > 0 then
        try_list(ST.lines, false)
    end
end

local function learn_held_weapon_entity(D, wname)
    if not wname or is_automated_weapon(wname) or not D or type(D.player_ammo) ~= 'function' then
        return
    end
    local ok, ammo = pcall(D.player_ammo)
    if not ok or type(ammo) ~= 'table' then return end
    local w = ammo.weapon or ammo
    if type(w) == 'table' and w.entity ~= nil then
        ST.weapon_entity_names[w.entity] = wname
        ST.ammo_cache_at = -10
    end
end

function UTIL.patch_line_by_eid(eid, weapon_name)
    if eid == nil or type(weapon_name) ~= 'string' or weapon_name == '' then return end
    local function try_list(list)
        for i = #list, 1, -1 do
            local ln = list[i]
            if ln.entity_id == eid and ln.from_fp_guess == true and ln.phase2 ~= nil
               and (ST.clock - (ln.created_at or 0)) <= 1.50 then
                ln.phase2 = UTIL.make_phase2(weapon_name, ln.phase2.enemy)
                if ln.phase == 2 then
                    ln.full = ln.phase2.full
                    ln.offsets = ln.phase2.offsets
                ln.chars = ln.phase2.offsets
                ln.cached_cfg_ver = -1
                    ln.total_chars = #ln.chars
                    ln.revealed = ln.total_chars
                end
                ln.from_fp_guess = false
                ln.weapon_resolved_by_credit = true
                local new_rid = UTIL.classify_ribbon_weapon(weapon_name, weapon_name)
                if ln.ribbon_credited_id ~= new_rid then
                    if ln.ribbon_credited_id and ST.ribbon_progress[ln.ribbon_credited_id] then
                        ST.ribbon_progress[ln.ribbon_credited_id] = math.max(0, ST.ribbon_progress[ln.ribbon_credited_id] - 1)
                    end
                    if new_rid then
                        local ok_r, credited_rid = pcall(UTIL.track_ribbon_kill, weapon_name, nil, weapon_name)
                        if ok_r then
                            ln.ribbon_credited_id = credited_rid
                        end
                    else
                        ln.ribbon_credited_id = nil
                    end
                end
                ST.feed_dirty = true
    ST.feed_struct_dirty = true
                UTIL.STRATAGEM_INTERNAL_NAMES = STRATAGEM_INTERNAL_NAMES
return true
            end
        end
        return false
    end
    if not try_list(ST.queue) then
        try_list(ST.lines)
    end
end

local function compress_burst_lines(latest_kill_id)
    local active_n = 0
    for i = 1, #ST.lines do
        if not ST.lines[i].exiting then
            active_n = active_n + 1
        end
    end
    for i = #ST.queue, 1, -1 do
        local ln = ST.queue[i]
        if ln.is_bonus and ln.kill_id ~= latest_kill_id then
            if ln.pts and ln.pts > 0 then
                ST.score_total = ST.score_total + ln.pts
            end
            table.remove(ST.queue, i)
        end
    end
    for i = #ST.lines, 1, -1 do
        local ln = ST.lines[i]
        if not ln.exiting and ln.is_bonus and ln.kill_id ~= latest_kill_id then
            table.remove(ST.lines, i)
            active_n = active_n - 1
        end
    end
    while (active_n + #ST.queue) > CFG.max_lines and active_n > 0 do
        local removed = false
        for i = #ST.lines, 1, -1 do
            if not ST.lines[i].exiting then
                table.remove(ST.lines, i)
                active_n = active_n - 1
                removed = true
                break
            end
        end
        if not removed then break end
    end
    while (active_n + #ST.queue) > CFG.max_lines and #ST.queue > 0 do
        local popped = table.remove(ST.queue, 1)
        if popped and popped.pts and popped.pts > 0 then
            ST.score_total = ST.score_total + popped.pts
        end
    end
    ST.feed_dirty = true
    ST.feed_struct_dirty = true
end


function UTIL.emit_kill(ev, D, resolved_weapon_override)
    if not CFG.enabled or (not ST.in_mission and not ST.test_preview) then return end
    ST.kills = ST.kills + 1
    if ST.streak_timer > 0 then
        ST.streak = ST.streak + 1
    else
        ST.streak = 1
    end
    ST.streak_timer = CFG.streak_window

    -- Crosshair killmarker overrides normal hitmarker
    ST.hit_is_kill = true
    ST.hit_dur = 0.32
    ST.hit_timer = ST.hit_dur

    local enemy_name, tier = UTIL.classify_enemy(ev)
    local weapon_name = resolved_weapon_override or UTIL.resolve_weapon(ev, D)
    local phase2_info = UTIL.make_phase2(weapon_name, enemy_name)

    local is_headshot = false
    if type(ev) == 'table' then
        local heid = ev.entity_id or (type(ev.victim) == 'table' and ev.victim.id) or (type(ev.entity) == 'table' and ev.entity.id)
        if heid ~= nil then
            local hkey = eid_key(heid)
            local hts = ST.headshot_marks[hkey]
            if hts and (ST.clock - hts) <= 1.5 then
                is_headshot = true
            end
            ST.headshot_marks[hkey] = nil
            ST.last_dmg_weapon[hkey] = nil
        end
    end

    local step_idx = UTIL.clamp(ST.streak, 1, 9)
    ST.last_kill_sfx_step = step_idx
    local bank = (is_headshot or tier == 'elite' or tier == 'heavy') and 'kill_head' or 'kill_body'
    UTIL.play_sfx(bank .. ':' .. tostring(step_idx), 'kill', 1.0)

    local kid = ST.kills
    local main_line = UTIL.push_line(T('enemy_killed'), 100, false, PAT.col_white, phase2_info, resolved_weapon_override ~= nil, kid)

    local kill_score = 100
    if is_headshot then
        kill_score = kill_score + 25
        UTIL.push_line(T('true_headshot'), 25, true, PAT.col_headshot, nil, false, kid)
    end
    if tier == 'elite' then
        kill_score = kill_score + 25
        UTIL.push_line(T('headshot_bonus'), 25, true, PAT.col_elite, nil, false, kid)
    elseif tier == 'heavy' then
        kill_score = kill_score + 100
        UTIL.push_line(T('vehicle_destroyed'), 100, true, PAT.col_heavy, nil, false, kid)
    end

    if ST.streak == 2 then
        kill_score = kill_score + 50
        UTIL.push_line(T('double_kill'), 50, true, PAT.col_double, nil, false, kid)
    elseif ST.streak == 3 then
        kill_score = kill_score + 100
        UTIL.push_line(T('triple_kill'), 100, true, PAT.col_triple, nil, false, kid)
    elseif ST.streak >= 4 then
        kill_score = kill_score + 100
        UTIL.push_line(string.format(T('multi_kill'), ST.streak), 100, true, PAT.col_multi, nil, false, kid)
    end

    if not ST.test_preview then
        pcall(UTIL.hl_record_kill, ev, enemy_name, tier, weapon_name, is_headshot, kill_score)
    end

    for i = #ST.burst_kills, 1, -1 do
        if (ST.clock - ST.burst_kills[i]) > 1.0 then
            table.remove(ST.burst_kills, i)
        end
    end
    ST.burst_kills[#ST.burst_kills + 1] = ST.clock
    if #ST.burst_kills > CFG.max_lines then
        compress_burst_lines(kid)
    end

    if not ST.test_preview then
        local raw_w = (type(ev) == 'table' and ((type(ev.means) == 'table' and ev.means.name) or ev.weapon_name or ev.killer_name)) or ST.last_credit_source or ST.last_strike
        local ok_r, credited_id = pcall(UTIL.track_ribbon_kill, weapon_name, tier, raw_w)
        if ok_r and main_line then
            main_line.ribbon_credited_id = credited_id
            main_line.ribbon_fallback_melee = (resolved_weapon_override == nil) and ST.last_kill_was_fallback_melee
        end
    end
    if main_line then
        main_line.from_fp_guess = (resolved_weapon_override == nil) and ST.last_kill_was_fp_guess
        main_line.entity_id = type(ev) == 'table' and (ev.entity_id or (type(ev.victim) == 'table' and ev.victim.id)) or nil
    end
end

local SUBPART_PARENTS = {
    { pat = 'conscript jumppack', name = 'Jet Brigade Trooper', tier = 'normal' },
    { pat = 'lieutenant jetpack', name = 'Jet Brigade Hulk Bruiser', tier = 'elite' },
    { pat = 'conscript backpack lmg', name = 'MG Raider', tier = 'normal' },
    { pat = 'soldier shield ivory legion', name = 'Heavy Devastator', tier = 'elite' },
    { pat = 'soldier shield', name = 'Heavy Devastator', tier = 'elite' },
    { pat = 'lieutenant flag ivory legion', name = 'Hulk', tier = 'elite' },
    { pat = 'lieutenant flag', name = 'Hulk', tier = 'elite' },
    { pat = 'tank turret heavycannon', name = 'Annihilator Tank', tier = 'heavy' },
    { pat = 'tank turret autocannons', name = 'Shredder Tank', tier = 'heavy' },
    { pat = 'tank turret rocketlauncher', name = 'Barrager Tank', tier = 'heavy' },
    { pat = 'tank turret base', name = 'Tank', tier = 'heavy' },
    { pat = 'tank hull mg', name = 'Tank', tier = 'heavy' },
    { pat = 'big walker turret cannon', name = 'Factory Strider', tier = 'heavy' },
    { pat = 'illuminate turret wm cannon', name = 'Leviathan', tier = 'heavy' },
    { pat = 'illuminate warmachine bombball', name = 'Leviathan', tier = 'heavy' },
    { pat = 'shield forcefield', ignore_only = true },
    { pat = 'hexagon shield', ignore_only = true },
    { pat = 'impaler tentacle', ignore_only = true },
}

local SUBPART_JET_DEV = { name = 'Jet Brigade Devastator', tier = 'elite' }

local function match_subpart_str(raw)
    if type(raw) ~= 'string' or raw == '' then return nil end
    local cached = CACHE.subpart[raw]
    if cached ~= nil then return cached or nil end
    local found = nil
    local n = UTIL.norm_str(raw)
    if n ~= '' then
        if string.find(n, 'equipment backpacks', 1, true) and string.find(n, 'soldier jumppack', 1, true) then
            found = SUBPART_JET_DEV
        else
            for i = 1, #SUBPART_PARENTS do
                local item = SUBPART_PARENTS[i]
                if string.find(n, item.pat, 1, true) then
                    found = item
                    break
                end
            end
        end
    end
    if CACHE.subpart_n > 256 then
        CACHE.subpart = {}
        CACHE.subpart_n = 0
    end
    CACHE.subpart[raw] = found or false
    CACHE.subpart_n = CACHE.subpart_n + 1
    return found
end

local function classify_subpart(ev)
    if type(ev) ~= 'table' then return nil end
    local v = type(ev.victim) == 'table' and ev.victim or nil
    return match_subpart_str(ev.semantic_id)
        or match_subpart_str(ev.name)
        or match_subpart_str(ev.display_name)
        or (v and (match_subpart_str(v.semantic_id) or match_subpart_str(v.name)))
        or nil
end

local function match_spawner_str(raw)
    if type(raw) ~= 'string' or raw == '' then return nil end
    local cached = CACHE.spawner[raw]
    if cached ~= nil then return cached or nil end
    local found = nil
    local n = UTIL.norm_str(raw)
    if n ~= '' then
        if not string.find(n, 'door shield', 1, true) and not string.find(n, 'jammer', 1, true) then
            if string.find(n, 'colony spawner', 1, true) or string.find(n, 'bulk fabricator', 1, true) then
                found = 'bulk_fabricator_destroyed'
            elseif string.find(n, 'spawner factory', 1, true) or string.find(n, 'fabricator', 1, true) or n == 'spawner' then
                found = 'fabricator_destroyed'
            elseif string.find(n, 'illuminate dropship', 1, true)
                or string.find(n, 'mothership', 1, true)
                or string.find(n, 'warp ship', 1, true)
                or string.find(n, 'encounter ship landed', 1, true) then
                found = 'warpship_destroyed'
            end
        end
    end
    if CACHE.spawner_n > 256 then
        CACHE.spawner = {}
        CACHE.spawner_n = 0
    end
    CACHE.spawner[raw] = found or false
    CACHE.spawner_n = CACHE.spawner_n + 1
    return found
end

local function classify_spawner_structure(ev)
    if type(ev) ~= 'table' then return nil end
    local v = type(ev.victim) == 'table' and ev.victim or nil
    if ev.type == 'B3C9CDB79DC17937' or (v and v.type == 'B3C9CDB79DC17937') then
        return 'warpship_destroyed'
    end
    return match_spawner_str(ev.semantic_id)
        or match_spawner_str(ev.name)
        or match_spawner_str(ev.display_name)
        or (v and (match_spawner_str(v.semantic_id) or match_spawner_str(v.name)))
        or nil
end

function UTIL.emit_structure_destroyed(ev, struct_key)
    local eid = type(ev) == 'table' and (ev.entity_id or (type(ev.victim) == 'table' and ev.victim.id)) or nil
    if eid ~= nil then
        local key = eid_key(eid)
        if ST.seen_kills[key] then return end
        ST.seen_kills[key] = true
        ST.seen_kill_order[#ST.seen_kill_order + 1] = key
        if #ST.seen_kill_order > 256 then
            local old = table.remove(ST.seen_kill_order, 1)
            ST.seen_kills[old] = nil
        end
    end
    ST.hit_is_kill = true
    ST.hit_dur = 0.32
    ST.hit_timer = ST.hit_dur
    UTIL.play_sfx('kill_head:' .. tostring(UTIL.clamp(math.max(1, ST.streak), 1, 9)), 'kill', 1.0)
    UTIL.push_line(T(struct_key), 150, true, { 255, 205, 96 }, nil)
    pcall(UTIL.hl_record_structure, struct_key)
    pcall(UTIL.track_ribbon_progress, 'mcom')
end

local function pos_dist2(a, b)
    if type(a) ~= 'table' or type(b) ~= 'table' then return 1e18 end
    local ax, ay = tonumber(a.x), tonumber(a.y)
    local bx, by = tonumber(b.x), tonumber(b.y)
    if not ax or not ay or not bx or not by then return 1e18 end
    local dx = ax - bx
    local dy = ay - by
    local dz = (tonumber(a.z) or 0) - (tonumber(b.z) or 0)
    return dx * dx + dy * dy + dz * dz
end

local function get_recent_ref_pos()
    if ST.last_expl_pos and (ST.clock - (ST.last_expl_pos.at or -10)) <= 1.0 then
        return ST.last_expl_pos
    end
    if ST.last_aim_impact and (ST.clock - (ST.last_aim_impact.at or -10)) <= 1.0 then
        return ST.last_aim_impact
    end
    return nil
end

local function record_aim_impact(D)
    if not D or type(D.aim) ~= 'function' then return end
    if (ST.clock - ST.last_aim_query_at) < 0.05 then return end
    ST.last_aim_query_at = ST.clock
    local ok, aim = pcall(D.aim)
    if ok and type(aim) == 'table' then
        local pt = (type(aim.impact) == 'table' and type(aim.impact.x) == 'number') and aim.impact
            or ((type(aim.camera_point) == 'table' and type(aim.camera_point.x) == 'number') and aim.camera_point or nil)
        if pt then
            if not ST.last_aim_impact then
                ST.last_aim_impact = { x = pt.x, y = pt.y, z = pt.z or 0, at = ST.clock }
            else
                ST.last_aim_impact.x = pt.x
                ST.last_aim_impact.y = pt.y
                ST.last_aim_impact.z = pt.z or 0
                ST.last_aim_impact.at = ST.clock
            end
        end
    end
end

local function is_enemy_candidate(ev)
    if type(ev) ~= 'table' or ev.avatar == true then return false end
    if ev.faction == 'helldivers' or ev.faction == 'super_earth' then return false end
    if ev.kind == 'structure' then return false end
    local hash_known = type(ev.type) == 'string'
        and (TYPE_HASH_ENEMIES[ev.type] ~= nil or (TYPE_HASH_ENEMY_NAMES[ev.type] ~= nil and ev.type ~= 'B3C9CDB79DC17937'))
    local unresolved_sid = type(ev.semantic_id) == 'string'
        and string.find(ev.semantic_id, 'entity/v1/unresolved/', 1, true) == 1
    return hash_known or ev.enemy == true or ev.kind == 'enemy' or unresolved_sid
end

local function pick_enemy_candidate(list, ref_pos, max_r)
    for i = #list, 1, -1 do
        local rec = list[i]
        local ekey = rec.entity_id ~= nil and tostring(rec.entity_id) or nil
        if (rec.expires or 0) <= ST.clock or (ekey and ST.seen_kills[ekey]) then
            table.remove(list, i)
        end
    end
    if #list == 0 then return nil end
    local best_idx = nil
    if ref_pos then
        local best_d2 = max_r * max_r
        for i = #list, 1, -1 do
            local pos = list[i].pos
            if type(pos) == 'table' and type(pos.x) == 'number' and type(pos.y) == 'number' then
                local d2 = pos_dist2(ref_pos, pos)
                if d2 <= best_d2 then
                    best_d2 = d2
                    best_idx = i
                end
            end
        end
    end
    if not best_idx then
        best_idx = #list
    end
    local picked = table.remove(list, best_idx)
    if picked.entity_id ~= nil then
        local key = tostring(picked.entity_id)
        if not ST.seen_kills[key] then
            ST.seen_kills[key] = true
            ST.seen_kill_order[#ST.seen_kill_order + 1] = key
            if #ST.seen_kill_order > 256 then
                local old = table.remove(ST.seen_kill_order, 1)
                ST.seen_kills[old] = nil
            end
        end
    end
    return picked.ev, picked.weapon
end

local function recover_credit_weapon(cand, rec_weapon, fallback_weapon)
    if fallback_weapon then return fallback_weapon end
    if type(cand) == 'table' then
        local eid = cand.entity_id or (type(cand.victim) == 'table' and cand.victim.id) or (type(cand.entity) == 'table' and cand.entity.id)
        if eid ~= nil then
            local rec = ST.last_dmg_weapon[eid_key(eid)]
            if rec and rec.weapon and (ST.clock - rec.at) <= 20.0 then
                return rec.weapon
            end
        end
    end
    return rec_weapon
end

function UTIL.resolve_credit_enemy(expired_ev, expired_weapon)
    local ref_pos = get_recent_ref_pos()
    local cand, rec_w = pick_enemy_candidate(ST.recent_uncredited_deaths, ref_pos, 26.0)
    if cand then
        return cand, recover_credit_weapon(cand, rec_w, expired_weapon)
    end
    cand, rec_w = pick_enemy_candidate(ST.recent_vanished_enemies, ref_pos, 24.0)
    if cand then
        return cand, recover_credit_weapon(cand, rec_w, expired_weapon)
    end
    for j = #ST.recent_subparts, 1, -1 do
        local rec = ST.recent_subparts[j]
        if rec.expires > ST.clock then
            table.remove(ST.recent_subparts, j)
            return { display_name = rec.enemy, enemy_tier = rec.tier }, expired_weapon or rec.weapon
        else
            table.remove(ST.recent_subparts, j)
        end
    end
    cand, rec_w = pick_enemy_candidate(ST.recent_damaged_enemies, ref_pos, 24.0)
    if cand then
        return cand, recover_credit_weapon(cand, rec_w, expired_weapon)
    end
    return expired_ev, expired_weapon
end

function UTIL.poll_live_enemies(D)
    if not ST.in_mission or not ST.hub_070 or not D or type(D.entities) ~= 'function' then return end
    if type(D.player) == 'function' and (ST.clock - ST.cached_player_pos_at) >= 0.5 then
        ST.cached_player_pos_at = ST.clock
        local ok_p, pl = pcall(D.player)
        if ok_p and type(pl) == 'table' and type(pl.position) == 'table' and type(pl.position.x) == 'number' then
            if not ST.cached_player_pos then
                ST.cached_player_pos = { x = pl.position.x, y = pl.position.y, z = pl.position.z or 0 }
            else
                ST.cached_player_pos.x = pl.position.x
                ST.cached_player_pos.y = pl.position.y
                ST.cached_player_pos.z = pl.position.z or 0
            end
        end
    end
    local near = get_recent_ref_pos() or ST.cached_player_pos
    local ok_e, list
    if near and type(near.x) == 'number' and type(near.y) == 'number' then
        local qx = math.floor(near.x * 0.0625 + 0.5) * 16
        local qy = math.floor(near.y * 0.0625 + 0.5) * 16
        local qz = math.floor((near.z or 0) * 0.0625 + 0.5) * 16
        if qx ~= CACHE.entity_qx or qy ~= CACHE.entity_qy or qz ~= CACHE.entity_qz then
            CACHE.entity_qx, CACHE.entity_qy, CACHE.entity_qz = qx, qy, qz
            CACHE.entity_filter.near.x = qx
            CACHE.entity_filter.near.y = qy
            CACHE.entity_filter.near.z = qz
            ok_e, list = pcall(D.entities, CACHE.entity_filter)
        else
            ok_e, list = pcall(D.entities)
        end
    else
        ok_e, list = pcall(D.entities)
    end
    if not ok_e or type(list) ~= 'table' then return end

    local expl_fresh = ST.last_expl_pos and (ST.clock - (ST.last_expl_pos.at or -10)) <= 1.0
    local aim_fresh = ST.last_aim_impact and (ST.clock - (ST.last_aim_impact.at or -10)) <= 1.0
    if list == ST.last_entities_list and #list == ST.last_entities_len and not expl_fresh and not aim_fresh then
        return
    end
    ST.last_entities_list = list
    ST.last_entities_len = #list

    local old_live = ST.live_enemies
    local cur = (old_live == ST.live_buf_a) and ST.live_buf_b or ST.live_buf_a
    for k in pairs(cur) do cur[k] = nil end
    local pool = ST.enemy_rec_pool
    local ppos = ST.cached_player_pos
    local best_vkey = nil
    local best_vd2 = 1e18
    for i = 1, #list do
        local x = list[i]
        if type(x) == 'table' then
            local eobj = type(x.entity) == 'table' and x.entity or nil
            local eid = x.entity_id or x.id or (eobj and eobj.id)
                or (type(x.entity) == 'number' and x.entity or nil)
            local pos = x.position or (eobj and eobj.pos)
            local dname = x.display_name or x.name or (eobj and (eobj.display_name or eobj.name))
            local sid = x.semantic_id or (eobj and eobj.semantic_id)
            local etype = x.type or (eobj and eobj.type)
            local kind = x.kind
            local fac = x.faction
            local is_enemy_fac = (fac == 'terminids' or fac == 'automatons' or fac == 'illuminate')
            if not is_enemy_fac and ppos and type(pos) == 'table' and type(pos.x) == 'number' then
                local vkey = detect_vehicle_key(dname)
                    or detect_vehicle_key(sid)
                    or (etype and detect_vehicle_key(SOURCE_TYPE_NAMES[tostring(etype)]))
                if not vkey and (kind == 'vehicle' or kind == 'emplacement') then
                    vkey = detect_vehicle_key(x.name or '')
                end
                if vkey then
                    local max_r = (kind == 'emplacement' or string.sub(vkey, 1, 2) == 'e ') and 2.4 or 4.5
                    local d2 = pos_dist2(ppos, pos)
                    if d2 <= (max_r * max_r) and d2 < best_vd2 then
                        best_vd2 = d2
                        best_vkey = vkey
                    end
                end
            end
            if eid ~= nil and fac ~= 'helldivers' and fac ~= 'super_earth'
               and kind ~= 'vehicle' and kind ~= 'emplacement' and kind ~= 'sentry' then
                local rec = (#pool > 0) and table.remove(pool) or {}
                rec.entity_id = eid
                rec.display_name = dname
                rec.name = x.name or (eobj and eobj.name)
                rec.semantic_id = sid
                rec.type = etype
                rec.kind = kind
                rec.enemy = true
                rec.faction = fac
                rec.seen_at = ST.clock
                if type(pos) == 'table' and type(pos.x) == 'number' then
                    rec.has_pos = true
                    rec.px = pos.x
                    rec.py = pos.y
                    rec.pz = pos.z or 0
                else
                    rec.has_pos = false
                end
                cur[eid_key(eid)] = rec
            end
        end
    end
    if best_vkey then
        latch_mounted_vehicle(best_vkey, true)
    elseif ST.mounted_from_prox and ST.cached_player_pos and (ST.clock - ST.cached_player_pos_at) <= 1.0 then
        ST.mounted_vehicle_key = nil
        ST.mounted_from_prox = false
    end

    for key, prev in pairs(ST.live_enemies) do
        if not cur[key] and not ST.seen_kills[key] and (ST.clock - (prev.seen_at or 0)) <= 0.60 then
            if prev.has_pos and not classify_subpart(prev) and not classify_spawner_structure(prev) then
                local dx_e = expl_fresh and (prev.px - ST.last_expl_pos.x) or 0
                local dy_e = expl_fresh and (prev.py - ST.last_expl_pos.y) or 0
                local dz_e = expl_fresh and (prev.pz - (ST.last_expl_pos.z or 0)) or 0
                local close_expl = expl_fresh and (dx_e * dx_e + dy_e * dy_e + dz_e * dz_e) <= (22.0 * 22.0)
                local dx_a = aim_fresh and (prev.px - ST.last_aim_impact.x) or 0
                local dy_a = aim_fresh and (prev.py - ST.last_aim_impact.y) or 0
                local dz_a = aim_fresh and (prev.pz - (ST.last_aim_impact.z or 0)) or 0
                local close_aim = aim_fresh and (dx_a * dx_a + dy_a * dy_a + dz_a * dz_a) <= (14.0 * 14.0)
                if close_expl or close_aim then
                    local ppos = { x = prev.px, y = prev.py, z = prev.pz }
                    prev.position = ppos
                    ST.recent_vanished_enemies[#ST.recent_vanished_enemies + 1] = {
                        entity_id = prev.entity_id,
                        ev = prev,
                        pos = ppos,
                        expires = ST.clock + 0.85,
                    }
                    if #ST.recent_vanished_enemies > 24 then
                        table.remove(ST.recent_vanished_enemies, 1)
                    end
                    prev = nil
                end
            end
        end
        if prev and #pool < 64 then
            prev.position = nil
            pool[#pool + 1] = prev
        end
    end
    for k in pairs(old_live) do old_live[k] = nil end
    ST.live_enemies = cur
end

function UTIL.on_entity_died(ev, D)
    if not CFG.enabled or not ST.in_mission or type(ev) ~= 'table' then return end
    if ev.avatar == true then
        local eid = ev.entity_id or (type(ev.entity) == 'table' and ev.entity.id) or nil
        local is_local = (ev.local_player == true or ev['local'] == true)
            or (eid ~= nil and ST.local_avatar_id ~= nil and eid == ST.local_avatar_id)
        if is_local then
            UTIL.record_local_death(eid)
        end
        return
    end
    local struct_key = classify_spawner_structure(ev)
    if struct_key then
        if ev.local_killer == true then
            UTIL.emit_structure_destroyed(ev, struct_key)
        elseif ev.killer_peer == nil and type(ev.position) == 'table' then
            local expl_ok = ST.last_expl_pos and (ST.clock - (ST.last_expl_pos.at or -10)) <= 1.5 and pos_dist2(ev.position, ST.last_expl_pos) <= (20.0 * 20.0)
            local strike_ok = false
            if not expl_ok and D and type(D.strikes) == 'function' then
                local ok_s, strikes = pcall(D.strikes)
                if ok_s and type(strikes) == 'table' then
                    for i = 1, #strikes do
                        local s = strikes[i]
                        if type(s) == 'table' and (s.local_player == true or s.is_local == true or s.owner_local == true)
                           and type(s.position) == 'table' and pos_dist2(ev.position, s.position) <= (30.0 * 30.0) then
                            strike_ok = true
                            break
                        end
                    end
                end
            end
            local dmg_ok = false
            if ev.entity_id ~= nil then
                local drec = ST.last_dmg_weapon[eid_key(ev.entity_id)]
                if drec and (ST.clock - drec.at) <= 1.5 then
                    dmg_ok = true
                end
            end
            local aim_ok = dmg_ok and ST.last_aim_impact and (ST.clock - (ST.last_aim_impact.at or -10)) <= 0.45 and pos_dist2(ev.position, ST.last_aim_impact) <= (10.0 * 10.0)
            if expl_ok or strike_ok or aim_ok then
                UTIL.emit_structure_destroyed(ev, struct_key)
            end
        end
        return
    end
    if ev.killer_peer == nil and ev.local_killer ~= true and is_enemy_candidate(ev) and not classify_subpart(ev) then
        local eid = ev.entity_id
        if eid == nil or not ST.seen_kills[eid_key(eid)] then
            ST.recent_uncredited_deaths[#ST.recent_uncredited_deaths + 1] = {
                entity_id = eid,
                ev = ev,
                pos = type(ev.position) == 'table' and ev.position or nil,
                expires = ST.clock + 0.85,
            }
            if #ST.recent_uncredited_deaths > 32 then
                table.remove(ST.recent_uncredited_deaths, 1)
            end
        end
    end
end

function UTIL.on_entity_killed(ev, D)
    if not CFG.enabled or not ST.in_mission or type(ev) ~= 'table' then return end
    pcall(UTIL.cache_entity, ev)
    if ev.local_killer ~= true then return end
    local struct_key = classify_spawner_structure(ev)
    if struct_key then
        UTIL.emit_structure_destroyed(ev, struct_key)
        return
    end
    if ev.avatar == true or ev.kind == 'structure' then return end
    if ev.faction == 'helldivers' or ev.faction == 'super_earth' then return end
    local hash_known = type(ev.type) == 'string'
        and (TYPE_HASH_ENEMIES[ev.type] ~= nil or (TYPE_HASH_ENEMY_NAMES[ev.type] ~= nil and ev.type ~= 'B3C9CDB79DC17937'))
    local unresolved_sid = type(ev.semantic_id) == 'string'
        and string.find(ev.semantic_id, 'entity/v1/unresolved/', 1, true) == 1
    if unresolved_sid and ev.type and not hash_known and not TYPE_HASH_ENEMY_NAMES[ev.type] then
        local tkey = tostring(ev.type)
        if not ST.logged_unknowns[tkey] and ST.logged_unknown_count < 16 then
            ST.logged_unknowns[tkey] = true
            ST.logged_unknown_count = ST.logged_unknown_count + 1
            pcall(function()
                if type(io) == 'table' and type(io.open) == 'function' then
                    local f = io.open('bf4_killfeed_unknown.log', 'ab')
                    if f then
                        f:write(string.format('type=%s mh=%s killer=%s\n', tkey, tostring(ev.max_health), tostring(ev.killer_name)))
                        f:close()
                    end
                end
            end)
        end
    end
    if not hash_known and ev.enemy ~= true and ev.kind ~= 'enemy' and not unresolved_sid then
        return
    end

    local eid = ev.entity_id
    if eid ~= nil then
        local key = eid_key(eid)
        if ST.seen_kills[key] then return end
        ST.seen_kills[key] = true
        ST.seen_kill_order[#ST.seen_kill_order + 1] = key
        if #ST.seen_kill_order > 256 then
            local old = table.remove(ST.seen_kill_order, 1)
            ST.seen_kills[old] = nil
        end
    end

    local sp = classify_subpart(ev)
    if sp then
        if not sp.ignore_only then
            ST.recent_subparts[#ST.recent_subparts + 1] = {
                enemy = sp.name,
                tier = sp.tier,
                weapon = UTIL.resolve_weapon(ev, D),
                expires = ST.clock + 1.5,
            }
            if #ST.recent_subparts > 16 then
                table.remove(ST.recent_subparts, 1)
            end
        end
        return
    end

    local sp_fallback_weapon = nil
    for i = #ST.recent_subparts, 1, -1 do
        local rec = ST.recent_subparts[i]
        if rec.expires <= ST.clock then
            table.remove(ST.recent_subparts, i)
        elseif ev.killer_self == true then
            sp_fallback_weapon = rec.weapon
            table.remove(ST.recent_subparts, i)
            break
        end
    end

    ST.ekills = ST.ekills + 1
    while #ST.pending_credits > 0 and ST.pending_credits[1].expires <= ST.clock do
        local expired = table.remove(ST.pending_credits, 1)
        ST.ckills = ST.ckills + 1
        local pev, pweapon = UTIL.resolve_credit_enemy(expired.ev, expired.weapon)
        UTIL.emit_kill(pev, D, pweapon)
    end
    if #ST.pending_credits > 0 then
        local credit = table.remove(ST.pending_credits, 1)
        UTIL.emit_kill(ev, D, credit.weapon or sp_fallback_weapon)
        return
    end

    ST.recent_ekills[#ST.recent_ekills + 1] = ST.clock
    if #ST.recent_ekills > 64 then
        table.remove(ST.recent_ekills, 1)
    end
    UTIL.emit_kill(ev, D, sp_fallback_weapon)
end

function UTIL.on_kill_credited(ev, D)
    if not CFG.enabled or not ST.in_mission or type(ev) ~= 'table' then return end
    record_aim_impact(D)
    local credit_weapon = nil
    if type(ev.sources) == 'table' then
        local chosen_src = nil
        local chosen_weapon = nil
        for i = 1, #ev.sources do
            local s = ev.sources[i]
            if type(s) == 'table' then
                UTIL.learn_source_type(s.type, s.name)
                local w = UTIL.lookup_weapon_type(s.type) or UTIL.lookup_weapon_name(s.name)
                if w then
                    w = fix_piercer_misattrib(w, D)
                    local rid = UTIL.classify_ribbon_weapon(w, s.name)
                    if rid == 'mbt' or rid == 'exosuit' then
                        latch_mounted_vehicle(w, false)
                    end
                    if (tonumber(s.kills) or 1) > 0 then
                        chosen_src = s
                        chosen_weapon = w
                        break
                    elseif not chosen_weapon then
                        chosen_src = s
                        chosen_weapon = w
                    end
                end
            end
        end
        if not chosen_src and type(ev.sources[1]) == 'table' then
            chosen_src = ev.sources[1]
        end
        if chosen_src then
            local src_key = nil
            if UTIL.lookup_weapon_type(chosen_src.type) then
                src_key = tostring(chosen_src.type)
            elseif type(chosen_src.name) == 'string' and chosen_src.name ~= '' then
                src_key = chosen_src.name
            end
            if src_key then
                ST.last_credit_source = src_key
                ST.last_credit_source_ttl = 1.8
            end
            credit_weapon = chosen_weapon
        end
    end

    local credited = math.max(1, math.floor(tonumber(ev.kills) or 1))
    local patched_any = false
    if type(ev.sources) == 'table' then
        for i = 1, #ev.sources do
            local s = ev.sources[i]
            if type(s) == 'table' and (tonumber(s.kills) or 1) > 0 then
                local w = UTIL.lookup_weapon_type(s.type) or UTIL.lookup_weapon_name(s.name)
                if w then
                    UTIL.patch_recent_weapon(w, tonumber(s.kills) or 1)
                    patched_any = true
                end
            end
        end
    end
    if not patched_any and credit_weapon then
        UTIL.patch_recent_weapon(credit_weapon, credited)
    end

    local cutoff = ST.clock - 1.2
    while #ST.recent_ekills > 0 and ST.recent_ekills[1] < cutoff do
        table.remove(ST.recent_ekills, 1)
    end

    local matched = math.min(credited, #ST.recent_ekills)
    for _ = 1, matched do
        table.remove(ST.recent_ekills, 1)
    end

    local missing = math.min(16, credited - matched)
    for _ = 1, missing do
        ST.pending_credits[#ST.pending_credits + 1] = {
            expires = ST.clock + 0.22,
            ev = ev,
            weapon = credit_weapon,
        }
    end
end

function UTIL.on_bughole(ev, D)
    if not CFG.enabled or not ST.in_mission then return end
    if type(ev) == 'table' then
        if ev.local_player == false then return end
        local bhid = ev.entity_id or ev.unit_id
        if bhid ~= nil then
            local bkey = 'bh:' .. tostring(bhid)
            if ST.seen_kills[bkey] then return end
            ST.seen_kills[bkey] = true
            ST.seen_kill_order[#ST.seen_kill_order + 1] = bkey
            if #ST.seen_kill_order > 256 then
                local old = table.remove(ST.seen_kill_order, 1)
                ST.seen_kills[old] = nil
            end
        end
        if type(ev.position) == 'table' and type(ev.position.x) == 'number' and ev.local_player ~= true then
            local ok_local = false
            if ST.last_expl_pos and (ST.clock - (ST.last_expl_pos.at or -10)) <= 1.8
               and pos_dist2(ev.position, ST.last_expl_pos) <= (20.0 * 20.0) then
                ok_local = true
            end
            if not ok_local and D and type(D.strikes) == 'function' then
                local ok_s, strikes = pcall(D.strikes)
                if ok_s and type(strikes) == 'table' then
                    for i = 1, #strikes do
                        local s = strikes[i]
                        if type(s) == 'table' and (s.local_player == true or s.is_local == true or s.owner_local == true)
                           and type(s.position) == 'table' and pos_dist2(ev.position, s.position) <= (30.0 * 30.0) then
                            ok_local = true
                            break
                        end
                    end
                end
            end
            if not ok_local and ST.last_aim_impact and (ST.clock - (ST.last_aim_impact.at or -10)) <= 0.75
               and (ST.clock - ST.last_held_hit_at) <= 0.75
               and pos_dist2(ev.position, ST.last_aim_impact) <= (12.0 * 12.0) then
                ok_local = true
            end
            if not ok_local then
                local ppos = ST.cached_player_pos
                if D and type(D.player) == 'function' then
                    local ok_p, pl = pcall(D.player)
                    if ok_p and type(pl) == 'table' and type(pl.position) == 'table' and type(pl.position.x) == 'number' then
                        ppos = pl.position
                    end
                end
                if type(ppos) == 'table' and type(ppos.x) == 'number' then
                    local my_d2 = pos_dist2(ev.position, ppos)
                    if my_d2 <= (10.0 * 10.0) then
                        local mate_closer = false
                        if D and type(D.players) == 'function' then
                            local ok_ps, ps = pcall(D.players)
                            if ok_ps and type(ps) == 'table' then
                                for i = 1, #ps do
                                    local p = ps[i]
                                    if type(p) == 'table' and p.is_local ~= true and p.local_player ~= true
                                       and type(p.position) == 'table' and pos_dist2(ev.position, p.position) < my_d2 then
                                        mate_closer = true
                                        break
                                    end
                                end
                            end
                        end
                        if not mate_closer then
                            ok_local = true
                        end
                    end
                end
            end
            if not ok_local then return end
        end
    end
    UTIL.push_line(T('nest_destroyed'), 150, true, { 255, 205, 96 }, nil)
    pcall(UTIL.hl_record_structure, 'nest_destroyed')
    pcall(UTIL.track_ribbon_progress, 'mcom')
end

local RIBBON_DEFS = {
    anti_tank = {
        threshold = 1,
        zh_cn = '反坦克勋带',
        zh_tw = '反裝甲勳帶',
        en = 'ANTI-TANK RIBBON',
    },
    orbital = {
        threshold = 20,
        zh_cn = '轨道火力勋带',
        zh_tw = '軌道火力勳帶',
        en = 'ORBITAL STRIKE RIBBON',
    },
    eagle = {
        threshold = 20,
        zh_cn = '飞鹰勋带',
        zh_tw = '飛鷹勳帶',
        en = 'EAGLE STRIKE RIBBON',
    },
    exosuit = {
        threshold = 20,
        zh_cn = '外骨骼勋带',
        zh_tw = '外骨骼勳帶',
        en = 'EXOSUIT RIBBON',
    },
    mbt = {
        threshold = 20,
        zh_cn = '主战坦克勋带',
        zh_tw = '主戰坦克勳帶',
        en = 'MAIN BATTLE TANK RIBBON',
    },
    sentry = {
        threshold = 20,
        zh_cn = '哨戒炮勋带',
        zh_tw = '哨戒炮勳帶',
        en = 'SENTRY RIBBON',
    },
    mcom = {
        threshold = 3,
        zh_cn = '设施摧毁勋带',
        zh_tw = '設施摧毀勳帶',
        en = 'M-COM DESTROYER RIBBON',
    },
    demolition = {
        threshold = 10,
        zh_cn = '爆破勋带',
        zh_tw = '爆破勳帶',
        en = 'DEMOLITION RIBBON',
    },
    energy = {
        threshold = 10,
        zh_cn = '能量武器勋带',
        zh_tw = '能量武器勳帶',
        en = 'ENERGY WEAPON RIBBON',
    },
    support_weapon = {
        threshold = 10,
        zh_cn = '支援武器勋带',
        zh_tw = '支援武器勳帶',
        en = 'SUPPORT WEAPON RIBBON',
    },
    assault_rifle = {
        threshold = 10,
        zh_cn = '突击步枪勋带',
        zh_tw = '突擊步槍勳帶',
        en = 'ASSAULT RIFLE RIBBON',
    },
    dmr = {
        threshold = 10,
        zh_cn = '精确射手步枪勋带',
        zh_tw = '精確射手步槍勳帶',
        en = 'DMR RIBBON',
    },
    pdw = {
        threshold = 10,
        zh_cn = '冲锋枪勋带',
        zh_tw = '衝鋒槍勳帶',
        en = 'PDW RIBBON',
    },
    shotgun = {
        threshold = 10,
        zh_cn = '霰弹枪勋带',
        zh_tw = '霰彈槍勳帶',
        en = 'SHOTGUN RIBBON',
    },
    handgun = {
        threshold = 10,
        zh_cn = '手枪勋带',
        zh_tw = '手槍勳帶',
        en = 'HANDGUN RIBBON',
    },
    melee = {
        threshold = 5,
        zh_cn = '近战勋带',
        zh_tw = '近戰勳帶',
        en = 'MELEE RIBBON',
    },
}

local function norm_ribbon_str(s)
    if type(s) ~= 'string' or s == '' then return '' end
    local low = string.lower(s)
    low = string.gsub(low, '[^%w]+', ' ')
    low = string.gsub(low, '^%s+', '')
    low = string.gsub(low, '%s+$', '')
    return low
end

local function has_any_word(padded, list)
    for i = 1, #list do
        if string.find(padded, list[i], 1, true) then
            UTIL.STRATAGEM_INTERNAL_NAMES = STRATAGEM_INTERNAL_NAMES
return true
        end
    end
    return false
end

function UTIL.classify_ribbon_weapon(weapon_info, raw_name)
    if not weapon_info and not raw_name then return nil end
    local wname = type(weapon_info) == 'table' and (weapon_info.en or weapon_info.zh_cn or weapon_info.key or '') or tostring(weapon_info or '')
    local rname = type(raw_name) == 'string' and raw_name or ''
    local ckey = wname .. '\0' .. rname
    local cached = fc_get(CACHE.ribbon_class, ckey)
    if cached ~= nil then
        return cached or nil
    end

    local res = nil
    -- Localized checks first (because norm_ribbon_str strips non-ASCII characters)
    if string.find(wname, '轨道', 1, true) or string.find(wname, '軌道', 1, true) then
        res = 'orbital'
    elseif string.find(wname, '飞鹰', 1, true) or string.find(wname, '飛鷹', 1, true)
        or string.find(wname, '秃鹫', 1, true) or string.find(wname, '禿鷹', 1, true) then
        res = 'eagle'
    elseif string.find(wname, '外骨骼', 1, true) then
        res = 'exosuit'
    elseif string.find(wname, '堡垒', 1, true) or string.find(wname, '堡壘', 1, true)
        or string.find(wname, '风暴漩涡', 1, true) or string.find(wname, '風暴渦旋', 1, true) then
        res = 'mbt'
    elseif string.find(wname, '哨戒', 1, true) or string.find(wname, '护卫犬', 1, true) or string.find(wname, '護衛犬', 1, true)
        or string.find(wname, '特斯拉塔', 1, true) or string.find(wname, '部署支架', 1, true) then
        res = 'sentry'
    elseif string.find(wname, '近战', 1, true) or string.find(wname, '近戰', 1, true)
        or string.find(wname, '晶刃匕', 1, true) then
        res = 'melee'
    elseif string.find(wname, '爆炸桶', 1, true) or string.find(wname, '地狱火', 1, true) or string.find(wname, '地獄火', 1, true)
        or string.find(wname, '地雷', 1, true) or string.find(wname, '雷区', 1, true) or string.find(wname, '雷區', 1, true)
        or string.find(wname, '发射井', 1, true) or string.find(wname, '發射井', 1, true)
        or string.find(wname, '大炮', 1, true) or string.find(wname, '毒气喷口', 1, true) or string.find(wname, '毒氣噴口', 1, true)
        or string.find(wname, '破盾器', 1, true) or string.find(wname, '穿盾彈', 1, true)
        or string.find(wname, '石焚器', 1, true) or string.find(wname, '燃岩彈', 1, true) then
        res = 'demolition'
    elseif string.find(wname, '等离子', 1, true) or string.find(wname, '電漿', 1, true)
        or string.find(wname, '激光枪', 1, true) or string.find(wname, '雷射槍', 1, true) then
        res = 'energy'
    elseif string.find(wname, '矛枪', 1, true) or string.find(wname, '矛槍', 1, true)
        or string.find(wname, '快速侦察载具', 1, true) or string.find(wname, '快速偵察載具', 1, true) then
        res = 'support_weapon'
    elseif string.find(wname, '霰弹枪', 1, true) or string.find(wname, '散彈槍', 1, true) then
        res = 'shotgun'
    else
        local k = norm_ribbon_str(rname .. ' ' .. wname)
        if k ~= '' then
            local padded = ' ' .. k .. ' '
            if string.sub(k, 1, 8) == 'orbital ' or has_any_word(padded, PAT.rib_orbital) then
                res = 'orbital'
            elseif string.sub(k, 1, 6) == 'eagle ' or string.sub(k, 1, 8) == 'buzzard ' or has_any_word(padded, PAT.rib_eagle) then
                res = 'eagle'
            elseif string.sub(k, 1, 4) == 'exo ' or has_any_word(padded, PAT.rib_exosuit) then
                res = 'exosuit'
            elseif has_any_word(padded, PAT.rib_mbt) then
                res = 'mbt'
            elseif string.sub(k, 1, 2) == 'a ' or string.sub(k, 1, 2) == 'e ' or string.sub(k, 1, 3) == 'ax '
                or has_any_word(padded, PAT.rib_sentry) then
                res = 'sentry'
            elseif has_any_word(padded, PAT.rib_melee) then
                res = 'melee'
            elseif (string.sub(k, 1, 2) == 'g ' or string.match(k, '^g%d+ ') or string.sub(k, 1, 5) == 'g sh ') and not string.find(k, 'launcher', 1, true) then
                res = nil
            elseif has_any_word(padded, PAT.rib_demolition) then
                res = 'demolition'
            elseif has_any_word(padded, PAT.rib_energy) then
                res = 'energy'
            elseif has_any_word(padded, PAT.rib_support) then
                res = 'support_weapon'
            elseif has_any_word(padded, PAT.rib_ar) then
                res = 'assault_rifle'
            elseif has_any_word(padded, PAT.rib_dmr) then
                res = 'dmr'
            elseif has_any_word(padded, PAT.rib_pdw) then
                res = 'pdw'
            elseif has_any_word(padded, PAT.rib_shotgun) then
                res = 'shotgun'
            elseif has_any_word(padded, PAT.rib_handgun) then
                res = 'handgun'
            end
        end
    end

    fc_set(CACHE.ribbon_class, ckey, res or false)
    return res
end

function UTIL.award_ribbon(id)
    if not CFG.ribbons_enabled then return end
    local def = RIBBON_DEFS[id]
    if not def then return end
    ST.ribbon_earned[id] = (ST.ribbon_earned[id] or 0) + 1
    local lang = get_lang()
    local title = def[lang] or def.en or id
    ST.ribbon_queue[#ST.ribbon_queue + 1] = {
        id = id,
        title = title,
        count = ST.ribbon_earned[id],
    }
    ST.ribbon_dirty = true
    if not ST.test_preview then
        pcall(UTIL.hl_record_ribbon, id)
    end
end

function UTIL.track_ribbon_progress(id)
    if not CFG.ribbons_enabled then return end
    local def = RIBBON_DEFS[id]
    if not def then return end
    local cur = (ST.ribbon_progress[id] or 0) + 1
    if cur >= def.threshold then
        ST.ribbon_progress[id] = cur - def.threshold
        UTIL.award_ribbon(id)
    else
        ST.ribbon_progress[id] = cur
    end
end

function UTIL.track_ribbon_kill(weapon_info, tier, raw_weapon)
    if not CFG.ribbons_enabled then return nil end
    if tier == 'heavy' then
        UTIL.track_ribbon_progress('anti_tank')
    end
    local r_id = UTIL.classify_ribbon_weapon(weapon_info, raw_weapon)
    if r_id then
        UTIL.track_ribbon_progress(r_id)
    end
    return r_id
end

local function is_dot_source_name(s)
    if type(s) ~= 'string' or s == '' then return false end
    local cached = CACHE.dot_src[s]
    if cached ~= nil then return cached end
    local low = string.lower(s)
    local res = false
    for i = 1, #PAT.dot_sources do
        if string.find(low, PAT.dot_sources[i], 1, true) then
            res = true
            break
        end
    end
    if CACHE.dot_src_n > 256 then
        CACHE.dot_src = {}
        CACHE.dot_src_n = 0
    end
    CACHE.dot_src[s] = res
    CACHE.dot_src_n = CACHE.dot_src_n + 1
    return res
end

function UTIL.on_hit(ev, is_dot_tick)
    if not CFG.enabled or not ST.in_mission then return end
    ST.last_any_hit_at = ST.clock
    UTIL.cache_entity(ev)
    if ST.hit_debounce > 0 then return end
    ST.hit_debounce = 0.04
    ST.hits = ST.hits + 1
    pcall(UTIL.hl_record_hit, type(ev) == 'table' and tonumber(ev.damage) or 0)
    if ST.hit_timer > 0 and ST.hit_is_kill then
        return
    end
    ST.hit_is_kill = false
    ST.hit_dur = 0.16
    ST.hit_timer = ST.hit_dur
    if ST.hit_sfx_cd <= 0 and (not is_dot_tick or CFG.dot_sfx_enabled) then
        ST.hit_sfx_cd = 0.06
        UTIL.play_sfx('hit:1', 'hit', 0.75)
    end
end

function UTIL.on_player_hit(ev, D)
    record_aim_impact(D)
    UTIL.cache_entity(ev)
    local is_dot = false
    local saw_auto = false
    local saw_held = false
    if type(ev) == 'table' then
        local unattr = tonumber(ev.unattributed) or 0
        local sources = type(ev.sources) == 'table' and ev.sources or nil
        if (not sources or #sources == 0) and unattr > 0 then
            is_dot = true
        elseif sources then
            for i = 1, #sources do
                local s = sources[i]
                if type(s) == 'table' then
                    UTIL.learn_source_type(s.type, s.name)
                    local w = UTIL.lookup_weapon_type(s.type) or UTIL.lookup_weapon_name(s.name)
                    if w then
                        w = fix_piercer_misattrib(w, D)
                        if is_automated_weapon(w) then
                            saw_auto = true
                            ST.last_auto_dmg_source = w
                            ST.last_auto_dmg_at = ST.clock
                        else
                            local rid = UTIL.classify_ribbon_weapon(w, s.name)
                            if rid == 'mbt' or rid == 'exosuit' then
                                latch_mounted_vehicle(w, false)
                            elseif not UTIL.is_melee_weapon_name(w) then
                                ST.last_firearm_src_hit_at = ST.clock
                            end
                            saw_held = true
                            ST.last_held_weapon = w
                            ST.last_held_hit_at = ST.clock
                            learn_held_weapon_entity(D, w)
                        end
                    end
                end
            end
        end
    end
    if not is_dot then
        ST.last_direct_hit_at = ST.clock
        if saw_held or not saw_auto then
            ST.last_held_hit_at = ST.clock
        end
    end
end

function UTIL.on_damage_dealt(ev, D)
    local dmg = type(ev) == 'table' and (tonumber(ev.damage) or 0) or 0
    if dmg <= 0 then return end
    local unattr = type(ev) == 'table' and (tonumber(ev.unattributed) or 0) or 0
    local sources = type(ev) == 'table' and type(ev.sources) == 'table' and ev.sources or nil
    if sources then
        for i = 1, #sources do
            local s = sources[i]
            if type(s) == 'table' then
                UTIL.learn_source_type(s.type, s.name)
                local w = UTIL.lookup_weapon_type(s.type) or UTIL.lookup_weapon_name(s.name)
                if w then
                    w = fix_piercer_misattrib(w, D)
                    if is_automated_weapon(w) then
                        ST.last_auto_dmg_source = w
                        ST.last_auto_dmg_at = ST.clock
                    else
                        local rid = UTIL.classify_ribbon_weapon(w, s.name)
                        if rid == 'mbt' or rid == 'exosuit' then
                            latch_mounted_vehicle(w, false)
                        elseif not UTIL.is_melee_weapon_name(w) then
                            ST.last_firearm_src_hit_at = ST.clock
                        end
                        ST.last_held_weapon = w
                        ST.last_held_hit_at = ST.clock
                        learn_held_weapon_entity(D, w)
                    end
                end
            end
        end
    end
    local has_dot_src = (unattr > 0) or (not sources or #sources == 0)
    if not has_dot_src then
        for i = 1, #sources do
            local s = sources[i]
            if type(s) ~= 'table' or s.name == nil or is_dot_source_name(s.name) then
                has_dot_src = true
                break
            end
        end
    end
    local is_dot_tick = true
    if (ST.clock - ST.last_direct_hit_at) <= 0.15 then
        is_dot_tick = false
    elseif not has_dot_src and (ST.clock - ST.last_self_dot_at) > 0.30 then
        if (ST.clock - ST.last_non_dot_expl_at) <= 0.45 or (ST.clock - ST.last_direct_melee_at) <= 0.25 then
            is_dot_tick = false
        end
    end
    if not is_dot_tick then
        record_aim_impact(D)
    end
    UTIL.on_hit(ev, is_dot_tick)
end

function UTIL.lookup_stratagem_name(s, _D)
    if type(s) ~= 'table' then return T('stratagem') end
    local lang = get_lang()
    -- Priority 1: Strip prefixes and normalize internal name (spaced + compact)
    local raw_name = (type(s.name) == 'string' and s.name ~= '') and s.name or nil
    if raw_name then
        local stripped = strip_source_prefixes(raw_name)
        local norm = UTIL.norm_str(stripped)
        local wkey = lookup_stratagem_dict(norm)
        if wkey and WEAPONS[wkey] then
            return WEAPONS[wkey][lang] or WEAPONS[wkey].en
        end
    end
    -- Priority 2: Known weapon/type lookup without raw fallback
    local found = (raw_name and UTIL.lookup_weapon_name(raw_name, false, true))
        or UTIL.lookup_weapon_type(s.type)
        or UTIL.lookup_weapon_type(s.id)
    if found then return found end
    -- Priority 3: Log truly unmapped stratagem once for diagnostics, then fallback
    local log_key = 'strat:' .. tostring(s.type or '') .. ':' .. tostring(raw_name or '')
    if not ST.logged_unknowns[log_key] and ST.logged_unknown_count < 32 then
        ST.logged_unknowns[log_key] = true
        ST.logged_unknown_count = ST.logged_unknown_count + 1
        pcall(function()
            if type(io) == 'table' and type(io.open) == 'function' then
                local f = io.open('bf4_killfeed_unknown.log', 'ab')
                if f then
                    f:write(string.format('stratagem type=%s name=%s id=%s\n',
                        tostring(s.type), tostring(raw_name), tostring(s.id)))
                    f:close()
                end
            end
        end)
    end
    return tostring(raw_name or T('stratagem'))
end

local function is_mission_strat_whitelisted(s)
    if type(s) ~= 'table' or type(s.name) ~= 'string' or s.name == '' then
        return false
    end
    local stripped = strip_source_prefixes(s.name)
    local norm = UTIL.norm_str(stripped)
    if norm == '' then return false end
    return PAT.mission_strat_whitelist[norm] == true
        or PAT.mission_strat_whitelist[string.gsub(norm, '%s+', '')] == true
end

function UTIL.classify_stratagem_color(s)
    if not CFG.strat_color_by_type or type(s) ~= 'table' then
        return PAT.col_strat
    end
    local cat = nil
    local raw_name = (type(s.name) == 'string' and s.name ~= '') and s.name or nil
    if raw_name then
        local norm = UTIL.norm_str(strip_source_prefixes(raw_name))
        if norm ~= '' then
            local compact = string.gsub(norm, '%s+', '')
            cat = PAT.strat_colors[norm] or PAT.strat_colors[compact]
            if not cat then
                if s.loadout == false then
                    cat = 'mission'
                elseif string.find(norm, 'eagle', 1, true)
                    or string.find(norm, 'orbital', 1, true)
                    or string.find(norm, 'bomber', 1, true)
                    or string.find(norm, 'buzzard', 1, true) then
                    cat = 'offensive'
                elseif string.find(norm, 'turret', 1, true)
                    or string.find(norm, 'sentry', 1, true)
                    or string.find(norm, 'mine', 1, true)
                    or string.find(norm, 'emplacement', 1, true)
                    or string.find(norm, 'battlement', 1, true)
                    or string.find(norm, 'tesla', 1, true)
                    or string.find(norm, 'relay', 1, true) then
                    cat = 'defensive'
                else
                    cat = 'support'
                end
            end
        end
    end
    if not cat then
        cat = (s.loadout == false) and 'mission' or 'support'
    end
    if cat == 'mission' then return PAT.col_strat_mission end
    if cat == 'defensive' then return PAT.col_strat_defensive end
    if cat == 'offensive' then return PAT.col_strat_offensive end
    return PAT.col_strat_support
end

function UTIL.poll_stratagems(D)
    if not CFG.enabled or not CFG.strat_ready_enabled or not ST.in_mission or not D then
        return
    end
    local getter = (type(D.stratagems) == 'function' and D.stratagems) or (type(D.squad) == 'function' and D.squad) or nil
    if not getter then return end
    local ok, squad = pcall(getter)
    if not ok or type(squad) ~= 'table' then return end
    local local_p = nil
    for i = 1, #squad do
        local p = squad[i]
        if type(p) == 'table' and p.is_local == true then
            local_p = p
            break
        end
    end
    if not local_p or type(local_p.stratagems) ~= 'table' then return end
    local near_ready = false
    local has_any_cd = false
    local s_count = #local_p.stratagems
    local scan_loadout = (not ST.strat_loadout_scanned) or (s_count ~= ST.strat_last_count)
    if scan_loadout then
        ST.strat_loadout_scanned = true
        ST.strat_last_count = s_count
    end
    for i = 1, s_count do
        local s = local_p.stratagems[i]
        if scan_loadout and type(s) == 'table' then
            local sn_low = s_lower(tostring(s.name or ''))
            if s_find(sn_low, 'carryablebombsting', 1, true) or s_find(sn_low, 'stone_burner', 1, true) or s_find(sn_low, 'stone burner', 1, true) then
                ST.has_stone_burner = true
            elseif s_find(sn_low, 'minimissile', 1, true) or s_find(sn_low, 'solo_silo', 1, true) then
                ST.has_solo_silo = true
            elseif s_find(sn_low, 'piercer_rifle_sting', 1, true) or s_find(sn_low, 'shield_piercer', 1, true) then
                ST.has_shield_piercer = true
            end
        end
        if type(s) == 'table' and (s.loadout == true or (CFG.mission_strat_ready_enabled and is_mission_strat_whitelisted(s))) then
            local key = tostring(s.type or s.id or s.name or i)
            local left = tonumber(s.cooldown_left)
            if left ~= nil and left > 0 then
                has_any_cd = true
                if left <= 7.0 then
                    near_ready = true
                end
            end
            local rec = ST.strat_cd[key]
            if not rec then
                ST.strat_cd[key] = {
                    on_cd = (left ~= nil and left > 0.25),
                    last_sec = (left and left > 0) and math.ceil(left) or 0,
                }
            elseif left ~= nil and left > 0.05 then
                rec.on_cd = true
                local sec = math.ceil(left)
                if sec >= 1 and sec <= 5 and rec.last_sec ~= sec then
                    rec.last_sec = sec
                    UTIL.play_sfx('strat_cd:1', 'strat', 1.0)
                elseif sec > 5 then
                    rec.last_sec = sec
                end
            elseif (left == nil and s.ready == true) or (left ~= nil and left <= 0.05 and s.ready ~= false) then
                if rec.on_cd then
                    rec.on_cd = false
                    rec.last_sec = 0
                    local sname = UTIL.lookup_stratagem_name(s, D)
                    local scol = UTIL.classify_stratagem_color(s)
                    UTIL.push_strat_ready(sname, scol)
                    UTIL.play_sfx('strat_ready:1', 'strat', 1.0)
                end
            end
        end
    end
    ST.strat_near_ready = near_ready
    if near_ready then
        ST.strat_poll_interval = 0.10
    elseif has_any_cd then
        ST.strat_poll_interval = 1.0
    else
        ST.strat_poll_interval = 2.0
    end
end

function UTIL.on_strike(ev)
    if type(ev) ~= 'table' then return end
    ST.strat_poll_acc = 999
    ST.strat_poll_interval = 0.10
    ST.last_combat_at = ST.clock
    local sname = ev.name or ev.stratagem or ev.strike_name or ev.kind
    if type(sname) == 'string' and sname ~= '' then
        ST.last_strike = sname
        ST.last_strike_ttl = 8.0
        local exo_key = detect_exosuit_model(sname)
        if exo_key then
            ST.active_exosuit = exo_key
        end
        local sn = UTIL.norm_str(sname)
        if string.find(sn, 'dropofftankstorm', 1, true) then
            ST.active_tank = 'td 110 maelstrom'
        elseif string.find(sn, 'dropofftank', 1, true) then
            ST.active_tank = 'td 220 bastion mk xvi'
        elseif string.find(sn, 'carryablebombsting', 1, true) or string.find(sn, 'carryable bomb sting', 1, true) or string.find(sn, 'stone burner', 1, true) then
            ST.has_stone_burner = true
            ST.stone_burner_called_at = ST.clock
        end
    end
end

local function classify_explosion_zone(wname, raw_tag, is_dot)
    if is_dot then return 16.0, false end
    local blob = string.lower(tostring(wname or '') .. ' ' .. tostring(raw_tag or ''))
    local raw_zh = tostring(wname or '')
    if string.find(blob, 'solo silo', 1, true) or string.find(blob, 'ms 11', 1, true) or string.find(blob, 'ms-11', 1, true) or string.find(blob, 'ms11', 1, true)
        or string.find(blob, 'stone burner', 1, true) or string.find(blob, 'bom 30', 1, true) or string.find(blob, 'bom-30', 1, true)
        or string.find(blob, 'hellbomb', 1, true) or string.find(blob, '500kg', 1, true)
        or string.find(blob, 'eat 411', 1, true) or string.find(blob, 'eat-411', 1, true) or string.find(blob, 'leveller', 1, true)
        or string.find(blob, 'orbital', 1, true)
        or string.find(raw_zh, '单兵导弹发射井', 1, true) or string.find(raw_zh, '单人导弹井', 1, true) or string.find(raw_zh, '單發導彈筒', 1, true) or string.find(raw_zh, '單人飛彈發射井', 1, true)
        or string.find(raw_zh, '石焚器', 1, true) or string.find(raw_zh, '燃岩彈', 1, true)
        or string.find(raw_zh, '地狱火', 1, true) or string.find(raw_zh, '地獄火', 1, true)
        or string.find(raw_zh, '轨道', 1, true) or string.find(raw_zh, '軌道', 1, true) then
        return 36.0, true
    end
    return 12.0, false
end

function UTIL.on_explosion(ev, D)
    if not CFG.enabled or not ST.in_mission or type(ev) ~= 'table' then return end
    local pos = type(ev.position) == 'table' and ev.position or nil
    local has_pos = pos and type(pos.x) == 'number' and type(pos.y) == 'number'
    local allow_unknown_sb = false
    if ev.creditor_peer ~= nil and ev.local_player ~= true then return end
    if ev.creditor_peer == nil and ev.local_player ~= true then
        if ST.has_stone_burner and ST.stone_burner_called_at > 0 and (ST.clock - ST.stone_burner_called_at) <= 180 then
            if not has_pos or not ST.cached_player_pos or pos_dist2(pos, ST.cached_player_pos) <= (80.0 * 80.0) then
                allow_unknown_sb = true
            else
                return
            end
        else
            return
        end
    end
    UTIL.learn_source_type(ev.source_type, ev.source_name)
    UTIL.learn_source_type(ev.owner_type, ev.owner_name)
    local wname = nil
    local raw_tag = ''
    for i = 1, #PAT.expl_keys do
        local k = PAT.expl_keys[i]
        if type(ev[k]) == 'string' and ev[k] ~= '' then
            raw_tag = raw_tag .. ' ' .. string.lower(ev[k])
            if not wname then
                wname = UTIL.lookup_weapon_name(ev[k])
            end
        end
    end
    if wname then
        wname = fix_piercer_misattrib(wname, D)
    end
    if not wname then
        if has_pos then
            ST.last_expl_pos = { x = pos.x, y = pos.y, z = pos.z or 0, at = ST.clock }
        end
        ST.last_non_dot_expl_at = ST.clock
        ST.entity_poll_acc = 0.20
        local sb_active = allow_unknown_sb or ST.has_stone_burner or (ST.stone_burner_called_at > 0 and (ST.clock - ST.stone_burner_called_at) <= 180)
        if sb_active and (ST.clock - ST.last_handheld_fire_at) > 0.35 and (ST.clock - ST.last_firearm_src_hit_at) > 0.35 then
            local sb = WEAPONS['bom 30 stone burner']
            wname = sb and (sb[get_lang()] or sb.en) or nil
        end
        if not wname then return end
    elseif allow_unknown_sb then
        return
    end
    local expl_rid = UTIL.classify_ribbon_weapon(wname, raw_tag)
    if expl_rid == 'mbt' or expl_rid == 'exosuit' then
        latch_mounted_vehicle(wname, false)
    end
    local dot_tag = string.gsub(raw_tag, 'fired[%w_]*', ' ')
    local is_dot = string.find(dot_tag, 'gas', 1, true) ~= nil
        or string.find(dot_tag, 'incendiary', 1, true) ~= nil
        or string.find(dot_tag, 'napalm', 1, true) ~= nil
        or string.find(dot_tag, 'sterilizer', 1, true) ~= nil
        or string.find(dot_tag, 'flam', 1, true) ~= nil
        or string.find(' ' .. string.gsub(dot_tag, '[^a-z0-9]+', ' ') .. ' ', ' fire ', 1, true) ~= nil
    if has_pos then
        ST.last_expl_pos = { x = pos.x, y = pos.y, z = pos.z or 0, at = ST.clock }
    end
    if not is_dot then
        ST.last_non_dot_expl_at = ST.clock
    end
    local z_radius, z_heavy = classify_explosion_zone(wname, raw_tag, is_dot)
    ST.recent_zones[#ST.recent_zones + 1] = {
        weapon = wname,
        x = pos and tonumber(pos.x) or nil,
        y = pos and tonumber(pos.y) or nil,
        z = pos and tonumber(pos.z) or nil,
        is_dot = is_dot,
        is_heavy_expl = z_heavy,
        radius = z_radius,
        created_at = ST.clock,
        expires = ST.clock + (is_dot and 18.0 or (z_heavy and 8.0 or 5.0)),
    }
    if #ST.recent_zones > 16 then
        table.remove(ST.recent_zones, 1)
    end
    ST.entity_poll_acc = 0.20
end

function UTIL.unsubscribe_all()
    for _, h in ipairs(ST.sub_handles) do
        if type(h) == 'table' and type(h.unsubscribe) == 'function' then
            pcall(function() h:unsubscribe() end)
        end
    end
    ST.sub_handles = {}
    ST.subscribed = false
    ST.hub_ref = nil
end

function UTIL.subs_healthy(D)
    if not ST.subscribed or ST.hub_ref ~= D or #ST.sub_handles == 0 then
        return false
    end
    for _, h in ipairs(ST.sub_handles) do
        if type(h) == 'table' and h.state ~= nil and h.state ~= 'active' then
            return false
        end
    end
    UTIL.STRATAGEM_INTERNAL_NAMES = STRATAGEM_INTERNAL_NAMES
return true
end

function UTIL.on_entity_damaged(ev, D)
    if not CFG.enabled or not ST.in_mission or type(ev) ~= 'table' then return end
    if ev.local_attacker ~= true or not is_enemy_candidate(ev) then return end
    local eid = ev.entity_id or (type(ev.entity) == 'table' and ev.entity.id)
    if eid == nil then return end
    local hkey = eid_key(eid)

    local no_zones = (type(ev.zones) ~= 'table' or #ev.zones == 0)
    local is_self_dot = (ev.attacker_entity ~= nil and ev.attacker_entity == eid)
        or (ev.attacker_entity == nil and ev.attacker_name == nil and ev.attacker_type == nil and ev.attacker_semantic_id == nil and no_zones)
    if is_self_dot then
        ST.last_self_dot_at = ST.clock
    elseif ev.attacker_name == 'avatar_helldiver' and not no_zones then
        ST.last_direct_melee_at = ST.clock
    end

    local dmg_rec_entry = nil
    if not classify_subpart(ev) and not classify_spawner_structure(ev) and not ST.seen_kills[hkey] then
        local dpos = (type(ev.entity) == 'table' and ev.entity.pos) or ev.position
        for i = #ST.recent_damaged_enemies, 1, -1 do
            if ST.recent_damaged_enemies[i].entity_id == eid then
                dmg_rec_entry = ST.recent_damaged_enemies[i]
                dmg_rec_entry.ev = ev
                dmg_rec_entry.pos = type(dpos) == 'table' and dpos or dmg_rec_entry.pos
                dmg_rec_entry.expires = ST.clock + 1.5
                break
            end
        end
        if not dmg_rec_entry then
            dmg_rec_entry = {
                entity_id = eid,
                ev = ev,
                pos = type(dpos) == 'table' and dpos or nil,
                expires = ST.clock + 1.5,
            }
            ST.recent_damaged_enemies[#ST.recent_damaged_enemies + 1] = dmg_rec_entry
            if #ST.recent_damaged_enemies > 32 then
                table.remove(ST.recent_damaged_enemies, 1)
            end
        end
    end

    if not is_self_dot then
        local explicit_w = UTIL.lookup_weapon_type(ev.attacker_type)
            or UTIL.lookup_weapon_name(ev.attacker_name)
            or UTIL.lookup_weapon_name(ev.attacker_semantic_id)
        local dmg_w = explicit_w
        if not dmg_w then
            local ammo_w = UTIL.resolve_ammo_weapon(D)
            dmg_w = ammo_w or (ST.last_strike and ST.last_strike_ttl > 0 and UTIL.lookup_weapon_name(ST.last_strike)) or nil
        end
        if dmg_w then
            if not is_automated_weapon(dmg_w) then
                ST.last_held_weapon = dmg_w
                ST.last_held_hit_at = ST.clock
            end
            if dmg_rec_entry then
                dmg_rec_entry.weapon = dmg_w
            end
            if not ST.last_dmg_weapon[hkey] then
                ST.last_dmg_order[#ST.last_dmg_order + 1] = hkey
                if #ST.last_dmg_order > 128 then
                    local old = table.remove(ST.last_dmg_order, 1)
                    ST.last_dmg_weapon[old] = nil
                end
            end
            ST.last_dmg_weapon[hkey] = { weapon = dmg_w, at = ST.clock, explicit = (explicit_w ~= nil) }
        end
    end

    if type(ev.zones) ~= 'table' then return end
    for i = 1, #ev.zones do
        local z = ev.zones[i]
        if type(z) == 'table' and z.name == 'head' and (z.destroyed == true or (tonumber(z.damage) or 0) > 0) then
            if not ST.headshot_marks[hkey] then
                ST.headshot_order[#ST.headshot_order + 1] = hkey
                if #ST.headshot_order > 128 then
                    local old = table.remove(ST.headshot_order, 1)
                    ST.headshot_marks[old] = nil
                end
            end
            ST.headshot_marks[hkey] = ST.clock
            return
        end
    end
end

function UTIL.on_kill_attributed(k, D)
    if not CFG.enabled or not ST.in_mission or type(k) ~= 'table' then return end
    if k.local_killer ~= true then return end
    local v = type(k.victim) == 'table' and k.victim or nil
    local eid = k.victim_id or k.entity_id or (v and v.id) or (type(k.victim) ~= 'table' and k.victim or nil)
    if eid ~= nil and ST.seen_kills[eid_key(eid)] then
        if type(k.means) == 'table' and k.means.confidence ~= 'none' then
            local mw = UTIL.lookup_weapon_type(k.means.type) or UTIL.lookup_weapon_name(k.means.name)
            if mw then
                mw = fix_piercer_misattrib(mw, D)
                if k.means.confidence ~= 'held' then
                    UTIL.patch_recent_weapon(mw, 1)
                elseif get_active_mounted_weapon(get_lang()) == nil then
                    learn_held_weapon_entity(D, mw)
                    if not k.killer_self and (ST.clock - ST.last_auto_dmg_at) > 1.2 then
                        UTIL.patch_line_by_eid(eid, mw)
                    end
                end
            end
        end
        return
    end
    local ev = {
        entity_id = eid,
        victim = v,
        display_name = (v and v.display_name) or k.victim_name,
        name = (v and v.name) or k.victim_name,
        semantic_id = v and v.semantic_id or nil,
        type = (v and v.type) or k.victim_type or nil,
        enemy = k.enemy == true or (v and v.enemy == true) or false,
        faction = (v and v.faction) or k.faction or nil,
        kind = v and v.kind or nil,
        avatar = v and v.avatar or false,
        local_killer = true,
        position = k.position,
        killer_name = k.killer_name,
        killer_type = k.killer_type,
        killer_self = k.killer_self,
        killer_from_down = k.killer_from_down,
        downed_by_type = k.downed_by_type,
        downed_by_name = k.downed_by_name,
        downed_by_semantic_id = k.downed_by_semantic_id,
        means = k.means,
    }
    UTIL.on_entity_killed(ev, D)
end

local function hub_supports_070(D)
    if type(D) ~= 'table' then return false end
    if type(D.zones) == 'function' then return true end
    if type(D.events) == 'function' then
        local ok_e, list = pcall(D.events)
        if ok_e and type(list) == 'table' then
            for _, ename in ipairs(list) do
                if ename == 'kill_attributed' then
                    UTIL.STRATAGEM_INTERNAL_NAMES = STRATAGEM_INTERNAL_NAMES
return true
                end
            end
        end
    end
    return false
end

function UTIL.ensure_subscriptions(D)
    if UTIL.subs_healthy(D) then return end
    UTIL.unsubscribe_all()
    if not D or type(D.on) ~= 'function' then return end

    local ok = true
    local handles = {}
    local function sub(ev_name, id_suffix, fn)
        local s_ok, handle = pcall(D.on, ev_name, function(payload)
            local c_ok, err = pcall(fn, payload, D)
            if not c_ok then
                M.last_error = tostring(err)
            end
        end, { owner = 'bf4_killfeed', id = 'bf4_kf_' .. id_suffix, priority = 50 })
        if not s_ok or (type(handle) == 'table' and handle.state == 'rejected') then
            ok = false
        elseif handle ~= nil then
            handles[#handles + 1] = handle
        end
    end
    local is_070 = hub_supports_070(D)
    ST.hub_070 = is_070
    if is_070 then
        sub('kill_attributed', 'attrib', UTIL.on_kill_attributed)
        sub('entity_damaged', 'zone', UTIL.on_entity_damaged)
    end
    sub('entity_killed', 'ekill', UTIL.on_entity_killed)
    sub('entity_died', 'edied', UTIL.on_entity_died)
    sub('player_kill_credited', 'ckill', UTIL.on_kill_credited)
    sub('bughole_destroyed', 'nest', UTIL.on_bughole)
    sub('player_hit', 'hit', UTIL.on_player_hit)
    sub('player_damage_dealt', 'dmg', UTIL.on_damage_dealt)
    sub('stratagem_called', 'strat', UTIL.on_strike)
    sub('explosion', 'expl', UTIL.on_explosion)
    ST.sub_handles = handles
    if ok then
        ST.subscribed = true
        ST.hub_ref = D
        if type(D.set_rate) == 'function' then
            pcall(D.set_rate, 'entities', 4, 'bf4_killfeed')
        end
    end
end



UTIL.STRATAGEM_INTERNAL_NAMES = STRATAGEM_INTERNAL_NAMES
return true
