-- HD2 BF4 Kill Feedback v1.3.0: HELLLOG JSONL/JSON telemetry exporter (zero-temp-table serializer).
local floor = math.floor
local huge = math.huge
local s_gsub = string.gsub
local s_format = string.format
local s_lower = string.lower
local s_find = string.find
local t_concat = table.concat
local type = type
local tostring = tostring
local pairs = pairs

local _state = require('mods/local/bf4_killfeed/core/state')
local CFG = _state.CFG
local ST = _state.ST
local UTIL = _state.UTIL

local JSON_ESC = {
    ['\\'] = '\\\\',
    ['"'] = '\\"',
    ['\n'] = '\\n',
    ['\r'] = '\\r',
    ['\t'] = '\\t',
}

local function hl_json_str(s)
    return '"' .. s_gsub(tostring(s or ''), '[\\"\n\r\t]', JSON_ESC) .. '"'
end

local HL_SER_BUF = {}

local function hl_write_val(buf, n, v)
    local tv = type(v)
    if tv == 'nil' then
        n = n + 1; buf[n] = 'null'
        return n
    elseif tv == 'boolean' then
        n = n + 1; buf[n] = v and 'true' or 'false'
        return n
    elseif tv == 'number' then
        n = n + 1
        if v ~= v or v == huge or v == -huge then
            buf[n] = '0'
        elseif floor(v) == v then
            buf[n] = s_format('%.0f', v)
        else
            buf[n] = s_format('%.3f', v)
        end
        return n
    elseif tv == 'string' then
        n = n + 1; buf[n] = hl_json_str(v)
        return n
    elseif tv == 'table' then
        local len = #v
        local is_arr = len > 0
        if is_arr then
            for k, _ in pairs(v) do
                if type(k) ~= 'number' or k < 1 or k > len or floor(k) ~= k then
                    is_arr = false
                    break
                end
            end
        end
        if is_arr then
            n = n + 1; buf[n] = '['
            for i = 1, len do
                if i > 1 then n = n + 1; buf[n] = ',' end
                n = hl_write_val(buf, n, v[i])
            end
            n = n + 1; buf[n] = ']'
            return n
        else
            n = n + 1; buf[n] = '{'
            local first = true
            for k, val in pairs(v) do
                local tk = type(k)
                if tk == 'string' or tk == 'number' then
                    if not first then n = n + 1; buf[n] = ',' end
                    first = false
                    n = n + 1; buf[n] = hl_json_str(k)
                    n = n + 1; buf[n] = ':'
                    n = hl_write_val(buf, n, val)
                end
            end
            n = n + 1; buf[n] = '}'
            return n
        end
    end
    n = n + 1; buf[n] = 'null'
    return n
end

local function hl_json_val(v)
    local n = hl_write_val(HL_SER_BUF, 0, v)
    return t_concat(HL_SER_BUF, '', 1, n)
end

local function hl_get_base_dir()
    if type(os) ~= 'table' or type(os.getenv) ~= 'function' then return nil end
    local up = os.getenv('USERPROFILE') or os.getenv('HOME')
    if type(up) == 'string' and up ~= '' then
        return up .. '\\Documents\\HELLLOG'
    end
    return nil
end

local function hl_open_write(primary_path, fallback_path, mode)
    if type(io) ~= 'table' or type(io.open) ~= 'function' then return nil, nil end
    if primary_path then
        local ok, f = pcall(io.open, primary_path, mode)
        if ok and f then return f, primary_path end
    end
    if fallback_path then
        local ok2, f2 = pcall(io.open, fallback_path, mode)
        if ok2 and f2 then return f2, fallback_path end
    end
    return nil, nil
end

function UTIL.hl_flush(force)
    if not CFG.helllog_export or not ST.hl or ST.test_preview then return end
    local hl = ST.hl
    if not hl.buf or #hl.buf == 0 then return end
    local age = ST.clock - (hl.last_flush or 0)
    if not force then
        if #hl.buf < 48 and not (age >= 2.5 and (ST.clock - ST.last_any_hit_at) > 0.25) and age < 5.0 then
            return
        end
    end
    local buf = hl.buf
    local payload = t_concat(buf)
    for i = #buf, 1, -1 do
        buf[i] = nil
    end
    hl.last_flush = ST.clock
    local f, used = hl_open_write(hl.jsonl_primary, hl.jsonl_fallback, 'ab')
    if f then
        pcall(function()
            f:write(payload)
            f:close()
        end)
        hl.jsonl_used = used
    end
end

function UTIL.hl_append_jsonl(obj)
    if not CFG.helllog_export or not ST.hl or ST.test_preview then return end
    local hl = ST.hl
    local buf = hl.buf
    buf[#buf + 1] = hl_json_val(obj) .. '\n'
    if obj.type == 'session_start' then
        UTIL.hl_flush(true)
    end
end

function UTIL.hl_infer_faction(ev, enemy_name)
    if type(ev) == 'table' and type(ev.faction) == 'string' and ev.faction ~= '' then
        local f = string.lower(ev.faction)
        if string.find(f, 'terminid', 1, true) or string.find(f, 'bug', 1, true) then return 'terminids' end
        if string.find(f, 'automaton', 1, true) or string.find(f, 'bot', 1, true) or string.find(f, 'cyborg', 1, true) then return 'automatons' end
        if string.find(f, 'illuminate', 1, true) or string.find(f, 'squid', 1, true) then return 'illuminate' end
    end
    local s = string.lower(tostring(enemy_name or '') .. ' ' .. tostring(type(ev) == 'table' and (ev.semantic_id or ev.name or '') or ''))
    if string.find(s, 'terminid', 1, true) or string.find(s, 'scavenger', 1, true) or string.find(s, 'hunter', 1, true)
        or string.find(s, 'charger', 1, true) or string.find(s, 'titan', 1, true) or string.find(s, 'stalker', 1, true)
        or string.find(s, 'brood', 1, true) or string.find(s, 'shrieker', 1, true) or string.find(s, 'impaler', 1, true)
        or string.find(s, '虫', 1, true) or string.find(s, '蟲', 1, true) or string.find(s, '泰坦', 1, true) then
        return 'terminids'
    elseif string.find(s, 'automaton', 1, true) or string.find(s, 'devastator', 1, true) or string.find(s, 'hulk', 1, true)
        or string.find(s, 'strider', 1, true) or string.find(s, 'tank', 1, true) or string.find(s, 'trooper', 1, true)
        or string.find(s, 'berserker', 1, true) or string.find(s, 'raider', 1, true) or string.find(s, 'gunship', 1, true)
        or string.find(s, 'hound', 1, true) or string.find(s, 'strafer', 1, true) or string.find(s, 'carrier', 1, true) or string.find(s, 'cruiser', 1, true)
        or string.find(s, '机器人', 1, true) or string.find(s, '毀滅者', 1, true) or string.find(s, '毁灭者', 1, true) or string.find(s, '巨型', 1, true)
        or string.find(s, '猎犬', 1, true) or string.find(s, '扫射机', 1, true) or string.find(s, '航母', 1, true) then
        return 'automatons'
    elseif string.find(s, 'illuminate', 1, true) or string.find(s, 'voteless', 1, true) or string.find(s, 'overseer', 1, true)
        or string.find(s, 'harvester', 1, true) or string.find(s, 'leviathan', 1, true) or string.find(s, 'watcher', 1, true)
        or string.find(s, '无票者', 1, true) or string.find(s, '監察者', 1, true) or string.find(s, '监察者', 1, true) or string.find(s, '收割者', 1, true) then
        return 'illuminate'
    end
    return nil
end

function UTIL.hl_start_session(D)
    if not CFG.helllog_export or ST.hl then return end
    local stamp = (type(os) == 'table' and type(os.date) == 'function') and os.date('%Y%m%d_%H%M%S') or tostring(math.floor(ST.clock * 1000))
    local iso = (type(os) == 'table' and type(os.date) == 'function') and os.date('%Y-%m-%dT%H:%M:%S') or ''
    local sid = stamp .. '_' .. tostring(math.random(1000, 9999))
    local base = hl_get_base_dir()
    ST.hl = {
        session_id = sid,
        started_at = iso,
        start_clock = ST.clock,
        mod_version = '1.2.7',
        jsonl_primary = base and (base .. '\\sessions\\' .. sid .. '.jsonl') or nil,
        jsonl_fallback = 'helllog_session_' .. sid .. '.jsonl',
        report_primary = base and (base .. '\\reports\\' .. sid .. '.json') or nil,
        report_fallback = 'helllog_report_' .. sid .. '.json',
        buf = {},
        last_flush = ST.clock,
        kills = 0,
        deaths = 0,
        headshots = 0,
        hits = 0,
        damage_dealt = 0,
        score_total = 0,
        max_streak = 0,
        events_count = 0,
        weapons = {},
        enemies = {},
        factions = { terminids = 0, automatons = 0, illuminate = 0 },
        structures = { nest = 0, fabricator = 0, bulk_fabricator = 0, warpship = 0 },
        ribbons = {},
    }
    UTIL.hl_append_jsonl({
        t = 0,
        type = 'session_start',
        session_id = sid,
        started_at = iso,
        mod_version = '1.2.7',
    })
end

function UTIL.hl_record_kill(ev, enemy_name, tier, weapon_name, is_headshot, score_delta)
    if not CFG.helllog_export or not ST.hl or ST.test_preview then return end
    local hl = ST.hl
    local t = math.max(0, math.floor((ST.clock - hl.start_clock) * 100 + 0.5) / 100)
    local wkey = tostring(weapon_name or 'Primary')
    local ekey = tostring(enemy_name or 'Hostile')
    local fac = UTIL.hl_infer_faction(ev, ekey)
    hl.kills = hl.kills + 1
    hl.events_count = hl.events_count + 1
    if is_headshot then hl.headshots = hl.headshots + 1 end
    hl.score_total = hl.score_total + (score_delta or 100)
    if ST.streak > hl.max_streak then hl.max_streak = ST.streak end
    if fac and hl.factions[fac] ~= nil then
        hl.factions[fac] = hl.factions[fac] + 1
    end
    local wrec = hl.weapons[wkey]
    if not wrec then
        wrec = { kills = 0, headshots = 0, heavy = 0, elite = 0 }
        hl.weapons[wkey] = wrec
    end
    wrec.kills = wrec.kills + 1
    if is_headshot then wrec.headshots = wrec.headshots + 1 end
    if tier == 'heavy' then wrec.heavy = wrec.heavy + 1
    elseif tier == 'elite' then wrec.elite = wrec.elite + 1 end
    hl.enemies[ekey] = (hl.enemies[ekey] or 0) + 1
    UTIL.hl_append_jsonl({
        t = t,
        type = 'kill',
        enemy = ekey,
        weapon = wkey,
        tier = tier or 'normal',
        hs = is_headshot and true or false,
        streak = ST.streak,
        score = score_delta or 100,
        faction = fac or 'unknown',
    })
end

function UTIL.hl_record_structure(struct_key)
    if not CFG.helllog_export or not ST.hl or ST.test_preview then return end
    local hl = ST.hl
    local kind = 'nest'
    if struct_key == 'fabricator_destroyed' then
        kind = 'fabricator'
        hl.factions.automatons = hl.factions.automatons + 1
    elseif struct_key == 'bulk_fabricator_destroyed' then
        kind = 'bulk_fabricator'
        hl.factions.automatons = hl.factions.automatons + 1
    elseif struct_key == 'warpship_destroyed' then
        kind = 'warpship'
        hl.factions.illuminate = hl.factions.illuminate + 1
    else
        hl.factions.terminids = hl.factions.terminids + 1
    end
    hl.structures[kind] = (hl.structures[kind] or 0) + 1
    hl.score_total = hl.score_total + 150
    hl.events_count = hl.events_count + 1
    local t = math.max(0, math.floor((ST.clock - hl.start_clock) * 100 + 0.5) / 100)
    UTIL.hl_append_jsonl({
        t = t,
        type = 'structure',
        kind = kind,
        score = 150,
    })
end

function UTIL.hl_record_ribbon(id)
    if not CFG.helllog_export or not ST.hl or ST.test_preview then return end
    local hl = ST.hl
    hl.ribbons[id] = (hl.ribbons[id] or 0) + 1
    hl.events_count = hl.events_count + 1
    local t = math.max(0, math.floor((ST.clock - hl.start_clock) * 100 + 0.5) / 100)
    UTIL.hl_append_jsonl({
        t = t,
        type = 'ribbon',
        id = id,
        count = hl.ribbons[id],
    })
end

function UTIL.hl_record_death()
    if not CFG.helllog_export or not ST.hl or ST.test_preview then return end
    local hl = ST.hl
    hl.deaths = hl.deaths + 1
    hl.events_count = hl.events_count + 1
    local t = math.max(0, math.floor((ST.clock - hl.start_clock) * 100 + 0.5) / 100)
    UTIL.hl_append_jsonl({
        t = t,
        type = 'death',
    })
end

function UTIL.record_local_death(avatar_id)
    if not ST.in_mission then return end
    if (ST.clock - ST.last_death_at) < 2.5 then return end
    if avatar_id ~= nil and avatar_id == ST.last_death_avatar_id and (ST.clock - ST.last_death_at) < 10.0 then
        return
    end
    ST.last_death_at = ST.clock
    if avatar_id ~= nil then
        ST.last_death_avatar_id = avatar_id
    end
    pcall(UTIL.hl_record_death)
end

function UTIL.poll_local_player_life(D)
    if not ST.in_mission or ST.test_preview or not D then return end
    local is_alive = nil
    local avatar_id = nil
    if type(D.player) == 'function' then
        local ok_p, pl = pcall(D.player)
        if ok_p and type(pl) == 'table' then
            if type(pl.entity) == 'number' and pl.entity ~= 0 then
                avatar_id = pl.entity
                ST.local_avatar_id = pl.entity
            end
            if type(pl.position) == 'table' and type(pl.position.x) == 'number' then
                ST.cached_player_pos_at = ST.clock
                if not ST.cached_player_pos then
                    ST.cached_player_pos = { x = pl.position.x, y = pl.position.y, z = pl.position.z or 0 }
                else
                    ST.cached_player_pos.x = pl.position.x
                    ST.cached_player_pos.y = pl.position.y
                    ST.cached_player_pos.z = pl.position.z or 0
                end
            end
            if pl.alive ~= nil then
                is_alive = (pl.alive == true)
            elseif pl.life ~= nil then
                is_alive = (pl.life ~= 'dead')
            elseif type(pl.health) == 'number' then
                is_alive = (pl.health > 0)
            end
        end
    end
    if is_alive == nil and type(D.player_health) == 'function' then
        local ok_h, hp = pcall(D.player_health)
        if ok_h and type(hp) == 'table' then
            if hp.alive ~= nil then
                is_alive = (hp.alive == true)
            elseif hp.life ~= nil then
                is_alive = (hp.life ~= 'dead')
            elseif type(hp.current) == 'number' then
                is_alive = (hp.current > 0)
            elseif type(hp.health) == 'number' then
                is_alive = (hp.health > 0)
            end
        end
    end
    if is_alive ~= nil then
        if ST.local_player_alive == true and is_alive == false then
            UTIL.record_local_death(avatar_id or ST.local_avatar_id)
        end
        ST.local_player_alive = is_alive
    end
    if UTIL.poll_handheld_ammo_delta then UTIL.poll_handheld_ammo_delta(D) end
end

function UTIL.hl_record_hit(dmg)
    if not CFG.helllog_export or not ST.hl or ST.test_preview then return end
    ST.hl.hits = ST.hl.hits + 1
    if type(dmg) == 'number' and dmg > 0 then
        ST.hl.damage_dealt = ST.hl.damage_dealt + math.floor(dmg + 0.5)
    end
end

function UTIL.hl_end_session(reason)
    if not ST.hl then return end
    local hl = ST.hl
    ST.hl = nil
    if not CFG.helllog_export then return end
    local dur = math.max(1, math.floor(ST.clock - hl.start_clock + 0.5))
    local fac = 'unknown'
    local best_f = 0
    for k, v in pairs(hl.factions) do
        if v > best_f then
            best_f = v
            fac = k
        end
    end
    local struct_pts = (hl.structures.nest or 0) * 50
        + (hl.structures.fabricator or 0) * 50
        + (hl.structures.bulk_fabricator or 0) * 100
        + (hl.structures.warpship or 0) * 50
    local xp_est = math.floor(150 + hl.kills * 2 + struct_pts + math.min(600, dur * 0.4))
    local ended_at = (type(os) == 'table' and type(os.date) == 'function') and os.date('%Y-%m-%dT%H:%M:%S') or ''
    local end_line = hl_json_val({
        t = dur,
        type = 'session_end',
        reason = reason or 'mission_end',
        kills = hl.kills,
        deaths = hl.deaths,
        score_total = hl.score_total,
    }) .. '\n'
    local payload = end_line
    if hl.buf and #hl.buf > 0 then
        hl.buf[#hl.buf + 1] = end_line
        payload = table.concat(hl.buf)
        hl.buf = {}
    end
    local jf = select(1, hl_open_write(hl.jsonl_primary, hl.jsonl_fallback, 'ab'))
    if jf then
        pcall(function()
            jf:write(payload)
            jf:close()
        end)
    end
    if hl.kills > 0 or hl.events_count > 0 or dur >= 15 then
        local report = {
            session_id = hl.session_id,
            mod_version = hl.mod_version,
            started_at = hl.started_at,
            ended_at = ended_at,
            duration_sec = dur,
            faction = fac,
            kills = hl.kills,
            deaths = hl.deaths,
            headshots = hl.headshots,
            hits = hl.hits,
            damage_dealt = hl.damage_dealt,
            max_streak = hl.max_streak,
            score_total = hl.score_total,
            xp_estimated = xp_est,
            weapons = hl.weapons,
            enemies = hl.enemies,
            factions = hl.factions,
            structures = hl.structures,
            ribbons = hl.ribbons,
        }
        local rf = select(1, hl_open_write(hl.report_primary, hl.report_fallback, 'wb'))
        if rf then
            pcall(function()
                rf:write(hl_json_val(report))
                rf:close()
            end)
        end
    end
end


return true
