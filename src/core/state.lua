-- HD2 BF4 Kill Feedback v1.3.0: Shared state, config, dirty flags, 2-gen flip caches, ring buffers, and palette.
local floor = math.floor
local type = type
local tostring = tostring
local pairs = pairs

local M = {
    last_error = nil,
    last_draw_error = nil,
}

local CFG = {
    enabled = true,
    lang = 'auto', -- 'auto' | 'zh_cn' | 'zh_tw' | 'en'
    feed_y_frac = 0.715,
    feed_order = 'bottom', -- 'bottom' | 'top'
    feed_scale = 1.0,
    anim_mult = 1.0,
    exit_mult = 1.0,
    show_arrow = true,
    crt_enabled = true,
    type_speed = 32,
    phase_delay = 0.55,
    hold_time = 3.4,
    streak_window = 4.0,
    crosshair_enabled = true,
    follow_aim = true,
    hitmarker_scale = 1.0,
    max_lines = 7,
    queue_interval = 0.16,
    scroll_speed = 7.5,
    sfx_enabled = true,
    dot_sfx_enabled = true,
    ribbon_sfx_enabled = true,
    strat_ready_enabled = true,
    mission_strat_ready_enabled = true,
    strat_color_by_type = true,
    strat_scale = 1.0,
    strat_y_frac = 0.25,
    strat_anim_mult = 1.0,
    sfx_volume = 80,
    ribbons_enabled = true,
    ribbon_scale = 1.0,
    ribbon_y_frac = 0.16,
    helllog_export = true,
}


local ST = {
    enabled = false,
    in_mission = false,
    clock = 0,
    subscribed = false,
    hub_ref = nil,
    sub_handles = {},
    gui_ref = nil,
    audio_reg = nil,
    audio_stage = 0,
    audio_total = 0,
    audio_plays = 0,
    audio_play_fails = 0,
    audio_err = nil,
    audio_retry_at = 0,
    audio_log_state = '',
    audio_log_plays = 0,
    audio_check_acc = 0,
    audio_all_ready = false,
    audio_err_logs = 0,
    last_kill_sfx_step = 0,
    hit_sfx_cd = 0,
    menu_ref = nil,
    opt_ids = {},
    opt_sync_acc = 0,
    ui_open = false,
    ui_check_acc = 0,
    canvas_check_acc = 0,
    gc_acc = 0,
    last_aim_query_at = -10,
    ammo_cache_at = -10,
    ammo_cache_w = nil,
    ammo_cache_slot = nil,
    cached_player_pos = nil,
    cached_player_pos_at = -10,
    last_entities_list = nil,
    last_entities_len = -1,
    enemy_rec_pool = {},
    strat_near_ready = false,
    feed_struct_sig = '',
    last_feed_draw_at = -10,
    last_ribbon_draw_at = -10,
    last_strat_draw_at = -10,
    last_hit_draw_at = -10,
    kills = 0,
    ekills = 0,
    ckills = 0,
    hits = 0,
    streak = 0,
    streak_timer = 0,
    score_total = 0,
    score_hold = 0,
    score_pulse = 0,
    lines = {},
    queue = {},
    queue_timer = 0,
    last_sh = 1080,
    hit_timer = 0,
    hit_dur = 0.16,
    hit_is_kill = false,
    hit_debounce = 0,
    cursor_clock = 0,
    feed_sig = '',
    hit_sig = '',
    feed_cleared = true,
    hit_cleared = true,
    next_seq = 0,
    entity_names = {},
    entity_order = {},
    seen_kills = {},
    seen_kill_order = {},
    recent_ekills = {},
    pending_credits = {},
    last_credit_source = nil,
    last_credit_source_ttl = 0,
    last_strike = nil,
    strat_cd = {},
    strat_poll_acc = 0,
    strat_queue = {},
    strat_active = nil,
    strat_sig = '',
    strat_cleared = true,
    hl = nil,
    last_strike_ttl = 0,
    recent_zones = {},
    logged_unknowns = {},
    logged_unknown_count = 0,
    source_type_names = {},
    test_preview = false,
    preview_timer = 0,
    ribbon_progress = {},
    ribbon_earned = {},
    ribbon_queue = {},
    ribbon_active = nil,
    ribbon_sig = '',
    ribbon_cleared = true,
    last_kill_was_fallback_melee = false,
    last_kill_was_fp_guess = false,
    weapon_entity_names = {},
    ammo_cache_fp = false,
    active_exosuit = nil,
    active_tank = nil,
    mounted_vehicle_key = nil,
    mounted_vehicle_at = -10,
    mounted_from_prox = false,
    prev_handheld_entity = nil,
    prev_handheld_rounds = nil,
    prev_handheld_mags = nil,
    prev_handheld_heat = nil,
    last_handheld_fire_at = -10,
    last_firearm_src_hit_at = -10,
    menu_uses_strings = false,
    menu_last_lang = nil,
    has_stone_burner = false,
    has_solo_silo = false,
    has_shield_piercer = false,
    stone_burner_called_at = -1000,
    last_piercer_fire_at = -10,
    prev_grenades = nil,
    last_grenade_throw_at = -10,
    aim_render_scale = 1.0,
    aim_cal_samples = 0,
    aim_cal_pw = 0,
    aim_cal_ph = 0,
    aim_cal_acc = 0,
    headshot_marks = {},
    headshot_order = {},
    last_dmg_weapon = {},
    last_dmg_order = {},
    last_direct_hit_at = -10,
    last_held_hit_at = -10,
    last_held_weapon = nil,
    last_auto_dmg_source = nil,
    last_auto_dmg_at = -10,
    last_self_dot_at = -10,
    last_any_hit_at = -10,
    last_non_dot_expl_at = -10,
    last_direct_melee_at = -10,
    last_expl_pos = nil,
    last_aim_impact = nil,
    recent_uncredited_deaths = {},
    recent_vanished_enemies = {},
    recent_damaged_enemies = {},
    live_enemies = {},
    entity_poll_acc = 0,
    player_poll_acc = 0,
    local_avatar_id = nil,
    local_player_alive = nil,
    last_death_at = -10,
    last_death_avatar_id = nil,
    burst_kills = {},
    recent_subparts = {},
    hub_070 = false,
    -- v1.3.0 P0/P1: Dirty flags, scalar snapshots, adaptive IPC, double buffers
    cfg_ver = 0,
    feed_dirty = true,
    feed_struct_dirty = true,
    ribbon_dirty = true,
    strat_dirty = true,
    hit_dirty = true,
    last_feed_blink_bit = -1,
    last_feed_alpha_q = -1,
    last_feed_pulse_q = -1,
    last_feed_cfg_ver = -1,
    last_feed_score = -1,
    last_feed_lang = '',
    last_feed_fade = 1.0,
    last_ribbon_id = nil,
    last_ribbon_rev = -1,
    last_ribbon_alpha = -1,
    last_ribbon_pop_q = -1,
    last_ribbon_typing = -1,
    last_ribbon_cfg_ver = -1,
    last_strat_full = nil,
    last_strat_rev = -1,
    last_strat_alpha = -1,
    last_strat_typing = -1,
    last_strat_cfg_ver = -1,
    last_strat_col_id = -1,
    last_hit_cx = -1,
    last_hit_cy = -1,
    last_hit_alpha_q = -1,
    last_hit_is_kill = false,
    last_hit_cfg_ver = -1,
    mission_poll_acc = 999,
    last_mission_val = false,
    last_hub_ref = nil,
    strat_poll_interval = 0.10,
    strat_loadout_scanned = false,
    strat_last_count = 0,
    last_combat_at = -10,
    sfx_body_count = 9,
    sfx_head_count = 9,
    live_buf_a = {},
    live_buf_b = {},
}

local PAT = {
    col_white = { 244, 249, 255, 1 },
    col_enemy = { 255, 62, 38, 2 },
    col_total = { 245, 250, 255, 3 },
    col_strat = { 205, 244, 255, 4 },
    col_strat_mission = { 255, 214, 72, 5 },
    col_strat_defensive = { 102, 232, 128, 6 },
    col_strat_support = { 105, 206, 255, 7 },
    col_strat_offensive = { 255, 92, 74, 8 },
    col_headshot = { 255, 215, 95, 9 },
    col_elite = { 175, 228, 255, 10 },
    col_heavy = { 255, 194, 92, 11 },
    col_double = { 145, 222, 255, 12 },
    col_triple = { 255, 205, 96, 13 },
    col_multi = { 255, 168, 76, 14 },
    melee_names = { 'melee', 'stun lance', 'saber', 'breaching hammer', 'stun baton', 'machete', 'combat hatchet', 'entrenchment tool', 'defoliation tool', 'crysknife' },
    enemy_fields = { 'display_name', 'name', 'semantic_id', 'target_name', 'enemy_name', 'unit_name', 'semantic', 'kind' },
    entity_fields = { 'display_name', 'name', 'semantic_id' },
    ev_wtype_keys = { 'weapon_type', 'source_type', 'killer_type', 'downed_by_type' },
    ev_wname_keys = { 'weapon_name', 'weapon', 'killer_name', 'killer_semantic_id', 'downed_by_name', 'downed_by_semantic_id', 'source_name', 'stratagem', 'strike_name' },
    expl_keys = { 'name', 'source_name', 'owner_name' },
    dot_sources = { 'fire', 'burn', 'gas', 'acid', 'toxic', 'poison', 'status', 'dot', 'incendiary', 'napalm', 'sterilizer', 'flam' },
    rib_orbital = { ' orbital ' },
    rib_eagle = { ' eagle ', ' buzzard ' },
    rib_exosuit = { ' exosuit ', ' exomech ', ' combat walker ', ' exo45 ', ' exo49 ', ' patriot exosuit ', ' emancipator exosuit ', ' lumberer exosuit ', ' breakthrough exosuit ' },
    rib_mbt = { ' td 220 ', ' td220 ', ' bastion ', ' td 110 ', ' td110 ', ' maelstrom ', ' tank storm ' },
    rib_sentry = { ' sentry ', ' tesla tower ', ' guard dog ', ' emplacement ', ' mortar ', ' turret ', ' k 9 ', ' hot dog ', ' rover ', ' dog breath ' },
    rib_melee = { ' melee ', ' cqc ', ' stun lance ', ' stun baton ', ' saber ', ' hatchet ', ' machete ', ' one true flag ', ' breaching hammer ', ' crysknife ', ' cqc 63 ' },
    rib_demolition = {
        ' cb 9 ', ' exploding crossbow ', ' r 36 ', ' eruptor ', ' gl ', ' gp 20 ', ' gp 31 ', ' gr 8 ',
        ' faf 14 ', ' mls 4x ', ' eat ', ' rl 77 ', ' sta x3 ', ' ac 8 ', ' autocannon ', ' b 100 ',
        ' portable hellbomb ', ' b md ', ' c4 ', ' grenade launcher ', ' recoilless ', ' spear ',
        ' airburst ', ' commando ', ' ultimatum ', ' hellbomb ', ' explosive barrel ', ' canister ', ' barrel fuel ',
        ' ms 11 ', ' solo silo ', ' md 6 ', ' md 17 ', ' md 8 ', ' md i4 ', ' mdi4 ', ' md8 ', ' mine ', ' mines ',
        ' minefield ', ' seaf artillery ', ' gas vent ', ' jar 5 ', ' dominator ', ' di 2 ', ' shield piercer ',
        ' bom 30 ', ' stone burner ', ' stoneburner ',
    },
    rib_energy = {
        ' arc ', ' las ', ' plas ', ' plasma ', ' sg 8p ', ' sg8p ', ' blitzer ', ' quasar ', ' sickle ', ' scythe ', ' dagger ',
        ' scorcher ', ' purifier ', ' loyalist ', ' talon ', ' accelerator ', ' double edge ', ' trident ', ' epoch ', ' sai ', ' nova ', ' shear ',
        ' 40 k meltagun ', ' meltagun ', ' ce 96 ', ' lasgun ',
    },
    rib_support = {
        ' mg 43 ', ' m 105 ', ' stalwart ', ' mg 206 ', ' heavy machine gun ', ' mgx 42 ', ' apw 1 ',
        ' anti materiel ', ' flam ', ' flamethrower ', ' tx 41 ', ' sterilizer ', ' rs 422 ', ' railgun ',
        ' m 1000 ', ' maxigun ', ' b flam ', ' harpoon ', ' torcher ', ' crisper ', ' machine gun ',
        ' s 11 ', ' speargun ', ' amw 20 ', ' apex ', ' m 102 ', ' m 103 ', ' m 104 ', ' frv ',
    },
    rib_ar = { ' ar ', ' br 14 ', ' adjudicator ', ' sta 52 ', ' liberator ', ' tenderizer ', ' coyote ', ' arbitrator ', ' pacifier ', ' suppressor ', ' ma5c ', ' assault rifle ', ' vg 70 ', ' variable ' },
    rib_dmr = { ' r 63 ', ' r 63cs ', ' r 2 ', ' r 4 ', ' r 6 ', ' r 40 ', ' r 72 ', ' r 2124 ', ' diligence ', ' amendment ', ' constitution ', ' hyena ', ' deadeye ', ' sightliner ', ' censor ', ' marksman rifle ', ' hot shot ' },
    rib_pdw = { ' smg ', ' sta 11 ', ' mp 98 ', ' knight ', ' defender ', ' pummeler ', ' reprimand ', ' gallant ', ' m7s ' },
    rib_shotgun = { ' sg ', ' breaker ', ' punisher ', ' slugger ', ' halt ', ' cookout ', ' spray ', ' bushwhacker ', ' m90a ', ' shotgun ', ' dbs 2 ', ' double freedom ' },
    rib_handgun = { ' p ', ' peacemaker ', ' redeemer ', ' verdict ', ' senator ', ' warrant ', ' stim pistol ', ' m6c ', ' socom ', ' pistol ' },
}


local UI = {
    cv_feed = nil,
    cv_hit = nil,
    cv_ribbon = nil,
    cv_strat = nil,
}

local function make_flip_cache(limit)
    return { cur = {}, prev = {}, n = 0, limit = limit or 512 }
end

local function fc_get(fc, k)
    local v = fc.cur[k]
    if v ~= nil then return v end
    v = fc.prev[k]
    if v ~= nil then
        if fc.n >= fc.limit then
            fc.prev = fc.cur
            fc.cur = {}
            fc.n = 0
        end
        fc.cur[k] = v
        fc.n = fc.n + 1
        return v
    end
    return nil
end

local function fc_set(fc, k, v)
    if fc.cur[k] == nil then
        if fc.n >= fc.limit then
            fc.prev = fc.cur
            fc.cur = {}
            fc.n = 0
        end
        fc.n = fc.n + 1
    end
    fc.cur[k] = v
    return v
end

local function fc_clear(fc)
    fc.cur = {}
    fc.prev = {}
    fc.n = 0
end

local function make_ring(cap)
    return { buf = {}, head = 1, count = 0, cap = cap or 64 }
end

local function ring_push(rb, val)
    local evicted = nil
    local cap = rb.cap
    if rb.count < cap then
        local idx = ((rb.head + rb.count - 1) % cap) + 1
        rb.buf[idx] = val
        rb.count = rb.count + 1
    else
        evicted = rb.buf[rb.head]
        rb.buf[rb.head] = val
        rb.head = (rb.head % cap) + 1
    end
    return evicted
end

local function ring_clear(rb)
    local buf = rb.buf
    for i = 1, rb.cap do
        buf[i] = nil
    end
    rb.head = 1
    rb.count = 0
end

local function eid_key(eid)
    local te = type(eid)
    if te == 'number' or te == 'string' then return eid end
    if eid ~= nil then return tostring(eid) end
    return nil
end

local CACHE = {
    lang = nil,
    exo = nil,
    wname_full = make_flip_cache(512),
    wname_skip = make_flip_cache(512),
    wname_noraw = make_flip_cache(512),
    ribbon_class = make_flip_cache(256),
    automated = make_flip_cache(256),
    enemy_item = make_flip_cache(512),
    rgba = make_flip_cache(512),
    text_opt = make_flip_cache(1024),
    measure = {},
    dot_src = {},
    dot_src_n = 0,
    spawner = {},
    spawner_n = 0,
    subpart = {},
    subpart_n = 0,
    vehicle = {},
    vehicle_n = 0,
    entity_filter = { kinds = { 'vehicle', 'emplacement', 'sentry', 'enemy', 'enemy_turret' }, max = 48, near = { x = 0, y = 0, z = 0 }, radius = 72 },
    entity_qx = nil,
    entity_qy = nil,
    entity_qz = nil,
}

local UTIL = {
    make_flip_cache = make_flip_cache,
    fc_get = fc_get,
    fc_set = fc_set,
    fc_clear = fc_clear,
    make_ring = make_ring,
    ring_push = ring_push,
    ring_clear = ring_clear,
    eid_key = eid_key,
}

ST.live_enemies = ST.live_buf_a

local _cat_for_i18n = nil
local function get_i18n()
    if not _cat_for_i18n then
        _cat_for_i18n = require('mods/local/bf4_killfeed/data/catalog').I18N
    end
    return _cat_for_i18n
end
local function get_gui()
    local m = rawget(_G, 'MDL3')
    if type(m) == 'table' and type(m.gui) == 'table' then return m.gui end
    local mdl = rawget(_G, 'MDL')
    if type(mdl) == 'table' and type(mdl.gui) == 'table' then return mdl.gui end
    return nil
end

local function get_audio()
    local m3 = rawget(_G, 'MDL3')
    if type(m3) == 'table' and type(m3.audio) == 'table' and type(m3.audio.play) == 'function' then
        return m3.audio
    end
    local ml = rawget(_G, 'MDL')
    if type(ml) == 'table' and type(ml.audio) == 'table' and type(ml.audio.play) == 'function' then
        return ml.audio
    end
    return nil
end

local function probe_audio_host()
    local m3 = rawget(_G, 'MDL3')
    local ml = rawget(_G, 'MDL')
    local a3 = type(m3) == 'table' and m3.audio or nil
    local al = type(ml) == 'table' and ml.audio or nil
    local extra = {}
    for _, pair in ipairs({ { 'M3', m3 }, { 'M', ml } }) do
        local tag, tbl = pair[1], pair[2]
        if type(tbl) == 'table' then
            for k in pairs(tbl) do
                local kl = string.lower(tostring(k))
                if string.find(kl, 'aud', 1, true)
                   or string.find(kl, 'snd', 1, true)
                   or string.find(kl, 'sfx', 1, true)
                   or string.find(kl, 'voic', 1, true)
                   or string.find(kl, 'play', 1, true) then
                    extra[#extra + 1] = tag .. '.' .. tostring(k)
                end
            end
        end
    end
    table.sort(extra)
    return string.format(
        'M3=%s M3.a=%s(api=%s) M=%s M.a=%s(api=%s) keys=[%s]',
        type(m3), type(a3), tostring(type(a3) == 'table' and a3.api or 'nil'),
        type(ml), type(al), tostring(type(al) == 'table' and al.api or 'nil'),
        table.concat(extra, ',')
    )
end

local function log_audio(msg, is_error)
    if not is_error then return end
    if ST.audio_err_logs >= 12 then return end
    ST.audio_err_logs = ST.audio_err_logs + 1
    pcall(function()
        if type(io) ~= 'table' or type(io.open) ~= 'function' then return end
        local f = io.open('bf4_killfeed_audio.log', 'ab')
        if f then
            local ts = (type(os) == 'table' and type(os.date) == 'function') and os.date('%H:%M:%S ') or ''
            f:write(ts .. tostring(msg) .. '\n')
            f:close()
        end
    end)
end


local function norm_lang_code(v)
    if type(v) ~= 'string' or v == '' then return nil end
    local low = string.gsub(string.lower(v), '-', '_')
    if low == 'auto' or low == 'system' or low == 'default' then return nil end
    if string.find(low, 'tw', 1, true) or string.find(low, 'hk', 1, true)
        or string.find(low, 'hant', 1, true) or string.find(low, 'tchinese', 1, true)
        or string.find(low, 'traditional', 1, true) or low == 'tc' then
        return 'zh_tw'
    end
    if string.find(low, 'zh', 1, true) or string.find(low, 'cn', 1, true)
        or string.find(low, 'hans', 1, true) or string.find(low, 'schinese', 1, true)
        or string.find(low, 'simplified', 1, true) or low == 'sc' then
        return 'zh_cn'
    end
    if string.sub(low, 1, 2) == 'en' or string.find(low, 'english', 1, true) then
        return 'en'
    end
    return nil
end

local function detect_host_lang()
    for _, gname in ipairs({ 'MDL3', 'MDL' }) do
        local mdl = rawget(_G, gname)
        if type(mdl) == 'table' and type(mdl.ui) == 'table' then
            local r = norm_lang_code(mdl.ui.language) or norm_lang_code(mdl.ui.language_code) or norm_lang_code(mdl.ui.lang)
            if r then return r end
        end
    end
    for _, gname in ipairs({ 'MDL3', 'MDL' }) do
        local mdl = rawget(_G, gname)
        if type(mdl) == 'table' and type(mdl.i18n) == 'table' then
            local r = norm_lang_code(mdl.i18n.code) or norm_lang_code(mdl.i18n.language) or norm_lang_code(mdl.i18n.lang)
            if r then return r end
        end
    end
    for _, gname in ipairs({ 'MDL3', 'MDL' }) do
        local mdl = rawget(_G, gname)
        if type(mdl) == 'table' then
            for _, cname in ipairs({ 'config', 'cfg', 'settings' }) do
                local ct = mdl[cname]
                if type(ct) == 'table' and type(ct.ui) == 'table' then
                    local r = norm_lang_code(ct.ui.language) or norm_lang_code(ct.ui.language_code) or norm_lang_code(ct.ui.lang)
                    if r then return r end
                end
            end
        end
    end
    local bt = rawget(_G, 'BingusTranslations')
    if type(bt) == 'table' then
        local r = norm_lang_code(bt.game_language) or norm_lang_code(bt.language) or norm_lang_code(bt.lang)
        if r then return r end
    end
    return 'en'
end

local function get_lang()
    if CFG.lang == 'zh_cn' or CFG.lang == 'zh_tw' or CFG.lang == 'en' then
        return CFG.lang
    end
    return detect_host_lang()
end

local function T(key)
    local lang = get_lang()
    local tbl = get_i18n()[lang] or get_i18n().en
    return tbl[key] or get_i18n().en[key] or key
end


UTIL.get_gui = get_gui
UTIL.get_audio = get_audio
UTIL.probe_audio_host = probe_audio_host
UTIL.log_audio = log_audio
UTIL.detect_host_lang = detect_host_lang
UTIL.get_lang = get_lang
UTIL.T = T

function UTIL.clamp(v, lo, hi)
    if v < lo then return lo end
    if v > hi then return hi end
    return v
end

return {
    M = M,
    CFG = CFG,
    ST = ST,
    CACHE = CACHE,
    PAT = PAT,
    UI = UI,
    UTIL = UTIL,
}
