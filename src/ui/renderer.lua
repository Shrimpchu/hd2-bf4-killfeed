-- HD2 BF4 Kill Feedback v1.3.0: Canvas renderer with UTF-8 byte offsets, 2-level measure cache,
-- row layout cache, CRT 6-Pass palette LUT, and zero-allocation dirty-flag rendering.
local floor = math.floor
local min = math.min
local max = math.max
local abs = math.abs
local sqrt = math.sqrt
local s_sub = string.sub
local s_byte = string.byte
local s_format = string.format
local type = type
local tostring = tostring
local tonumber = tonumber

local _state = require('mods/local/bf4_killfeed/core/state')
local CFG = _state.CFG
local ST = _state.ST
local CACHE = _state.CACHE
local PAT = _state.PAT
local UI = _state.UI
local UTIL = _state.UTIL
local get_gui = UTIL.get_gui
local get_audio = UTIL.get_audio
local probe_audio_host = UTIL.probe_audio_host
local get_lang = UTIL.get_lang
local T = UTIL.T
local fc_get = UTIL.fc_get
local fc_set = UTIL.fc_set
local make_flip_cache = UTIL.make_flip_cache
local clamp = UTIL.clamp

function UTIL.utf8_offsets(s)
    local out = {}
    if type(s) ~= 'string' or s == '' then
        return out
    end
    local i = 1
    local n = #s
    local k = 0
    while i <= n do
        local b = s_byte(s, i)
        local step = 1
        if b >= 240 then
            step = 4
        elseif b >= 224 then
            step = 3
        elseif b >= 192 then
            step = 2
        end
        local j = i + step - 1
        if j > n then j = n end
        k = k + 1
        out[k] = j
        i = j + 1
    end
    return out
end

-- Keep utf8_chars alias for backwards compatibility if any caller still expects it
UTIL.utf8_chars = UTIL.utf8_offsets

function UTIL.utf8_prefix(full, offsets, count)
    if count <= 0 or type(full) ~= 'string' or #offsets == 0 then return '' end
    if count >= #offsets then return full end
    return s_sub(full, 1, offsets[count])
end

function UTIL.utf8_slice(full, offsets, s_idx, e_idx)
    local n = #offsets
    if n == 0 or e_idx < s_idx or e_idx < 1 or s_idx > n then return '' end
    local a = (s_idx > 1) and (offsets[s_idx - 1] + 1) or 1
    local b = (e_idx >= n) and offsets[n] or offsets[e_idx]
    return s_sub(full, a, b)
end

function UTIL.rgba(r, g, b, a)
    local ri = floor(clamp(r, 0, 255))
    local gi = floor(clamp(g, 0, 255))
    local bi = floor(clamp(b, 0, 255))
    local ai = floor(clamp(a or 255, 0, 255))
    if ai > 0 and ai < 255 then
        ai = floor((ai + 1) / 3) * 3
        if ai > 255 then ai = 255 end
    end
    local key = ((ri * 256 + gi) * 256 + bi) * 256 + ai
    local cached = fc_get(CACHE.rgba, key)
    if cached ~= nil then return cached end
    local col = { ri, gi, bi, ai }
    return fc_set(CACHE.rgba, key, col)
end

local function text_opt(sz, r, g, b, a)
    local col = UTIL.rgba(r, g, b, a)
    local ckey = ((col[1] * 256 + col[2]) * 256 + col[3]) * 256 + col[4]
    local key = sz * 4294967296 + ckey
    local cached = fc_get(CACHE.text_opt, key)
    if cached ~= nil then return cached end
    local opt = { size = sz, color = col }
    return fc_set(CACHE.text_opt, key, opt)
end

-- 2-level measurement cache: CACHE.measure[sz] -> flip cache keyed directly by str (zero concat)
function UTIL.measure_text(cv, str, sz)
    if type(str) ~= 'string' or str == '' then return 0 end
    local bucket = CACHE.measure[sz]
    if not bucket then
        bucket = make_flip_cache(512)
        CACHE.measure[sz] = bucket
    end
    local cached = fc_get(bucket, str)
    if cached ~= nil then return cached end
    local mw = cv:measure(str, sz)
    local w = tonumber(mw) or (#str * sz * 0.52)
    return fc_set(bucket, str, w)
end

-- CRT 6-Pass Palette LUT: CRT_LUT[sz][color_id][alpha_q]
-- alpha_q in 0..32 (step 8; >= 248 snaps to 255 to avoid unintended persist_boost)
local CRT_LUT = {}

local function get_crt_entry(sz, rgb, alpha)
    local cid = rgb[4]
    if not cid then return nil end
    local a = clamp(alpha, 0, 255)
    local aq
    local qa
    if a >= 248 then
        aq = 32
        qa = 255
    else
        aq = floor(a * 0.125)
        qa = aq * 8
    end
    local by_sz = CRT_LUT[sz]
    if not by_sz then
        by_sz = {}
        CRT_LUT[sz] = by_sz
    end
    local by_col = by_sz[cid]
    if not by_col then
        by_col = {}
        by_sz[cid] = by_col
    end
    local entry = by_col[aq]
    if entry then return entry end

    local r, g, b = rgb[1], rgb[2], rgb[3]
    local persist_boost = (qa < 245) and 1.25 or 1.0
    local has_bloom = qa >= 48
    local bloom_opt = nil
    if has_bloom then
        local bloom_a = min(255, qa * 0.36 * persist_boost)
        bloom_opt = { size = sz, color = { floor(r), floor(g), floor(b), floor(bloom_a) } }
    end
    local halo_f = min(1.0, 0.36 * persist_boost)
    local comb_a = min(255, qa * (1.0 - (1.0 - halo_f) * 0.82))
    local w_rgb = 0.18 / (halo_f * 0.82 + 0.18)
    local w_base = 1.0 - w_rgb
    local left_rgb_opt = {
        size = sz,
        color = { floor(r * w_base + 255 * w_rgb), floor(g * w_base + 72 * w_rgb), floor(b * w_base + 72 * w_rgb), floor(comb_a) },
    }
    local right_rgb_opt = {
        size = sz,
        color = { floor(r * w_base + 72 * w_rgb), floor(g * w_base + 235 * w_rgb), floor(b * w_base + 255 * w_rgb), floor(comb_a) },
    }
    local shadow_opt = { size = sz, color = { 0, 0, 0, floor(qa * 0.78) } }
    local main_opt = { size = sz, color = { floor(r), floor(g), floor(b), floor(qa) } }
    entry = { has_bloom, bloom_opt, left_rgb_opt, right_rgb_opt, shadow_opt, main_opt }
    by_col[aq] = entry
    return entry
end

function UTIL.clear_canvases()
    if UI.cv_feed and not ST.feed_cleared then
        pcall(function() UI.cv_feed:clear() end)
        ST.feed_cleared = true
        ST.feed_dirty = true; ST.feed_struct_dirty = true
    end
    if UI.cv_hit and not ST.hit_cleared then
        pcall(function() UI.cv_hit:clear() end)
        ST.hit_cleared = true
        ST.hit_dirty = true
    end
    if UI.cv_ribbon and not ST.ribbon_cleared then
        pcall(function() UI.cv_ribbon:clear() end)
        ST.ribbon_cleared = true
        ST.ribbon_dirty = true
    end
    if UI.cv_strat and not ST.strat_cleared then
        pcall(function() UI.cv_strat:clear() end)
        ST.strat_cleared = true
        ST.strat_dirty = true
    end
end

function UTIL.drop_canvases()
    if UI.cv_feed then
        pcall(function() UI.cv_feed:destroy() end)
        UI.cv_feed = nil
    end
    if UI.cv_hit then
        pcall(function() UI.cv_hit:destroy() end)
        UI.cv_hit = nil
    end
    if UI.cv_ribbon then
        pcall(function() UI.cv_ribbon:destroy() end)
        UI.cv_ribbon = nil
    end
    if UI.cv_strat then
        pcall(function() UI.cv_strat:destroy() end)
        UI.cv_strat = nil
    end
    ST.gui_ref = nil
    ST.feed_cleared = true
    ST.hit_cleared = true
    ST.ribbon_cleared = true
    ST.strat_cleared = true
    ST.feed_dirty = true; ST.feed_struct_dirty = true
    ST.feed_struct_sig = ''
    ST.hit_dirty = true
    ST.ribbon_dirty = true
    ST.strat_dirty = true
    ST.canvas_check_acc = 0
    CACHE.measure = {}
    CACHE.measure_n = 0
end

local function canvas_healthy(cv)
    if not cv then return false end
    if type(cv.status) ~= 'function' then return true end
    local ok, st = pcall(cv.status, cv)
    if not ok then return false end
    if type(st) == 'table' and st.problem ~= nil then return false end
    return true
end

function UTIL.ensure_canvases()
    local api = get_gui()
    if api ~= ST.gui_ref then
        UTIL.drop_canvases()
    end
    if not api or (api.api or 0) < 1 or type(api.canvas) ~= 'function' then
        return false
    end
    if UI.cv_feed and UI.cv_hit and UI.cv_ribbon and UI.cv_strat then
        if ST.canvas_check_acc < 1.0 then
            return true
        end
        ST.canvas_check_acc = 0
    end
    if (UI.cv_feed and not canvas_healthy(UI.cv_feed)) or (UI.cv_hit and not canvas_healthy(UI.cv_hit)) or (UI.cv_ribbon and not canvas_healthy(UI.cv_ribbon)) or (UI.cv_strat and not canvas_healthy(UI.cv_strat)) then
        UTIL.drop_canvases()
    end
    if not UI.cv_feed then
        local ok, c = pcall(api.canvas, { layer = 72, units = 'reference' })
        if ok and c then UI.cv_feed = c end
    end
    if not UI.cv_hit then
        local ok, c = pcall(api.canvas, { layer = 76, units = 'reference' })
        if ok and c then UI.cv_hit = c end
    end
    if not UI.cv_ribbon then
        local ok, c = pcall(api.canvas, { layer = 74, units = 'reference' })
        if ok and c then UI.cv_ribbon = c end
    end
    if not UI.cv_strat then
        local ok, c = pcall(api.canvas, { layer = 75, units = 'reference' })
        if ok and c then UI.cv_strat = c end
    end
    if UI.cv_feed or UI.cv_hit or UI.cv_ribbon or UI.cv_strat then
        ST.gui_ref = api
    end
    return UI.cv_feed ~= nil
end



function UTIL.draw_up_arrow(cv, x, y, size, alpha)
    local half = size * 0.5
    local col = UTIL.rgba(255, 196, 56, alpha)
    cv:triangle(x + half, y, x, y + size * 0.55, x + size, y + size * 0.55, col)
    cv:rect(x + size * 0.30, y + size * 0.52, size * 0.40, size * 0.45, col)
end

function UTIL.draw_crt_text(cv, str, x, y, sz, rgb, alpha, measured_w)
    if not str or str == '' then return 0 end
    local w = measured_w or UTIL.measure_text(cv, str, sz)
    local lut = get_crt_entry(sz, rgb, alpha)
    if lut then
        if CFG.crt_enabled and alpha > 4 then
            if lut[1] then
                local bopt = lut[2]
                cv:text(str, x - 2, y - 1.1, bopt)
                cv:text(str, x + 2, y + 1.1, bopt)
            end
            cv:text(str, x - 1, y - 0.35, lut[3])
            cv:text(str, x + 1, y + 0.35, lut[4])
        end
        cv:text(str, x + 1.5, y + 1.5, lut[5])
        cv:text(str, x, y, lut[6])
        return w
    end
    local r, g, b = rgb[1], rgb[2], rgb[3]
    if CFG.crt_enabled and alpha > 4 then
        local persist_boost = (alpha < 245) and 1.25 or 1.0
        if alpha >= 48 then
            local bloom_a = min(255, alpha * 0.36 * persist_boost)
            local bopt = text_opt(sz, r, g, b, bloom_a)
            cv:text(str, x - 2, y - 1.1, bopt)
            cv:text(str, x + 2, y + 1.1, bopt)
        end
        local halo_f = min(1.0, 0.36 * persist_boost)
        local comb_a = min(255, alpha * (1.0 - (1.0 - halo_f) * 0.82))
        local w_rgb = 0.18 / (halo_f * 0.82 + 0.18)
        local w_base = 1.0 - w_rgb
        cv:text(str, x - 1, y - 0.35, text_opt(sz, r * w_base + 255 * w_rgb, g * w_base + 72 * w_rgb, b * w_base + 72 * w_rgb, comb_a))
        cv:text(str, x + 1, y + 0.35, text_opt(sz, r * w_base + 72 * w_rgb, g * w_base + 235 * w_rgb, b * w_base + 255 * w_rgb, comb_a))
        cv:text(str, x + 1.5, y + 1.5, text_opt(sz, 0, 0, 0, alpha * 0.78))
    else
        cv:text(str, x + 1.5, y + 1.5, text_opt(sz, 0, 0, 0, alpha * 0.78))
    end
    cv:text(str, x, y, text_opt(sz, r, g, b, alpha))
    return w
end

function UTIL.draw_segment(cv, str, x, y, sz, rgb, alpha, measured_w)
    return UTIL.draw_crt_text(cv, str, x, y, sz, rgb, alpha, measured_w)
end

function UTIL.draw_feed()
    local cv = UI.cv_feed
    if not cv then return end
    local nlines = #ST.lines
    if nlines == 0 or ST.score_hold <= 0 then
        if not ST.feed_cleared then
            cv:clear()
            ST.feed_cleared = true
            ST.feed_dirty = false
            ST.feed_struct_dirty = false
        end
        return
    end

    -- Zero-allocation fast exit when nothing visible changed
    if not ST.feed_dirty and not ST.feed_cleared and ST.last_feed_cfg_ver == ST.cfg_ver then
        return
    end
    if not ST.feed_struct_dirty and not ST.feed_cleared and ST.last_feed_cfg_ver == ST.cfg_ver
       and (ST.clock - ST.last_feed_draw_at) < 0.0155 then
        return
    end

    ST.feed_dirty = false
    ST.feed_struct_dirty = false
    ST.last_feed_cfg_ver = ST.cfg_ver
    ST.last_feed_draw_at = ST.clock

    local s = cv:screen()
    local sw = (s and s.w) or 1920
    local sh = (s and s.h) or 1080
    ST.last_sh = sh

    local any_erasing = false
    for i = 1, nlines do
        local ln = ST.lines[i]
        if ln.erasing and ln.revealed > 0 then
            any_erasing = true
            break
        end
    end

    local fade = 1.0
    if not any_erasing and ST.score_hold < 0.25 and #ST.queue == 0 then
        fade = clamp(ST.score_hold / 0.25, 0, 1)
    end
    local cx = sw * 0.5
    local sc = CFG.feed_scale
    local base_y = sh * CFG.feed_y_frac
    local alpha = floor(255 * fade)
    local blink_on = (floor(ST.cursor_clock * 10) % 2) == 0
    local cfg_ver = ST.cfg_ver

    cv:begin()

    local total_str = tostring(ST.score_total)
    local total_sz = floor(34 * sc)
    local total_w = 0
    if ST.score_total > 0 then
        total_w = UTIL.measure_text(cv, total_str, total_sz)
    end

    local block_right = cx + 110 * sc

    for i = 1, nlines do
        local ln = ST.lines[i]
        local y_pos = ln.y_cur or base_y
        local line_alpha = alpha * (ln.enter_alpha or 1) * (ln.exit_alpha or 1)
        if line_alpha > 2 and not (ln.erasing and ln.revealed <= 0) then
            local sz = ln.is_bonus and floor(18 * sc) or floor(21 * sc)
            if ln.cached_cfg_ver ~= cfg_ver or ln.cached_sz ~= sz or not ln.cached_full_w then
                ln.cached_cfg_ver = cfg_ver
                ln.cached_sz = sz
                ln.cached_full_w = UTIL.measure_text(cv, ln.full, sz)
                if ln.phase == 2 and ln.phase2 then
                    local p2 = ln.phase2
                    ln.cached_p2_w1 = (p2.prefix ~= '') and UTIL.measure_text(cv, p2.prefix, sz) or 0
                    ln.cached_p2_w2 = (p2.enemy ~= '') and UTIL.measure_text(cv, p2.enemy, sz) or 0
                    ln.cached_p2_w3 = (p2.suffix ~= '') and UTIL.measure_text(cv, p2.suffix, sz) or 0
                else
                    ln.cached_p2_w1 = nil
                    ln.cached_p2_w2 = nil
                    ln.cached_p2_w3 = nil
                end
            end
            local full_w = ln.cached_full_w
            local text_x = block_right - full_w - (total_w > 0 and (total_w + 26 * sc) or 0)
            if text_x < 40 then text_x = 40 end

            local seg1, seg2, seg3, w1, w2, w3, vis_w, visible
            if ln.phase == 2 and ln.phase2 then
                local p2 = ln.phase2
                local rev = ln.revealed
                local p_end = p2.prefix_len
                local e_end = p_end + p2.enemy_len
                local offs = ln.offsets or ln.chars
                if rev >= p_end then
                    seg1 = p2.prefix
                    w1 = ln.cached_p2_w1 or UTIL.measure_text(cv, seg1, sz)
                else
                    seg1 = UTIL.utf8_slice(ln.full, offs, 1, rev)
                    w1 = (seg1 ~= '') and UTIL.measure_text(cv, seg1, sz) or 0
                end
                if rev <= p_end then
                    seg2 = ''
                    w2 = 0
                elseif rev >= e_end then
                    seg2 = p2.enemy
                    w2 = ln.cached_p2_w2 or UTIL.measure_text(cv, seg2, sz)
                else
                    seg2 = UTIL.utf8_slice(ln.full, offs, p_end + 1, rev)
                    w2 = (seg2 ~= '') and UTIL.measure_text(cv, seg2, sz) or 0
                end
                if rev <= e_end then
                    seg3 = ''
                    w3 = 0
                elseif rev >= ln.total_chars then
                    seg3 = p2.suffix
                    w3 = ln.cached_p2_w3 or UTIL.measure_text(cv, seg3, sz)
                else
                    seg3 = UTIL.utf8_slice(ln.full, offs, e_end + 1, rev)
                    w3 = (seg3 ~= '') and UTIL.measure_text(cv, seg3, sz) or 0
                end
                vis_w = w1 + w2 + w3
            else
                if ln.revealed >= ln.total_chars then
                    visible = ln.full
                    vis_w = full_w
                else
                    visible = UTIL.utf8_prefix(ln.full, ln.offsets or ln.chars, ln.revealed)
                    vis_w = (visible ~= '') and UTIL.measure_text(cv, visible, sz) or 0
                end
            end

            cv:rect(text_x - 6 * sc, y_pos - 2 * sc, vis_w + 28 * sc, sz + 6 * sc, UTIL.rgba(8, 12, 18, line_alpha * 0.40))

            local drawn_w = 0
            if ln.phase == 2 and ln.phase2 then
                if w1 > 0 then
                    drawn_w = drawn_w + UTIL.draw_segment(cv, seg1, text_x + drawn_w, y_pos, sz, PAT.col_white, line_alpha, w1)
                end
                if w2 > 0 then
                    drawn_w = drawn_w + UTIL.draw_segment(cv, seg2, text_x + drawn_w, y_pos, sz, PAT.col_enemy, line_alpha, w2)
                end
                if w3 > 0 then
                    drawn_w = drawn_w + UTIL.draw_segment(cv, seg3, text_x + drawn_w, y_pos, sz, PAT.col_white, line_alpha, w3)
                end
            else
                drawn_w = UTIL.draw_segment(cv, visible, text_x, y_pos, sz, ln.color, line_alpha, vis_w)
            end

            local cur_x = text_x + drawn_w + 3 * sc
            local typing_active = (ln.erasing and ln.revealed > 0) or (ln.revealed < ln.total_chars) or (ln.phase == 1 and ln.phase2 ~= nil) or (ln.cursor_after > 0 and blink_on)
            if typing_active then
                local cw = max(5, 8 * sc)
                local ch = sz + 1
                cv:rect(cur_x - 2, y_pos - 1, cw + 4, ch + 2, UTIL.rgba(140, 225, 255, line_alpha * 0.35))
                cv:rect(cur_x, y_pos, cw, ch, UTIL.rgba(238, 250, 255, line_alpha))
            elseif CFG.show_arrow and ln.pts and ln.pts > 0 then
                UTIL.draw_up_arrow(cv, cur_x + 2, y_pos + sz * 0.16, sz * 0.62, line_alpha)
            end
        end
    end

    if ST.score_total > 0 then
        local pulse_boost = ST.score_pulse > 0 and (1.0 + 0.14 * (ST.score_pulse / 0.24)) or 1.0
        local tsz = floor(total_sz * pulse_boost)
        local tx = block_right - total_w + 6 * sc
        local ty = base_y - (tsz - 21 * sc) * 0.45
        UTIL.draw_crt_text(cv, total_str, tx, ty, tsz, PAT.col_total, alpha, total_w)
    end

    if ST.test_preview then
        local A = ST.audio_reg or get_audio()
        local dbg
        if A then
            local astate = (type(A.state) == 'function') and select(2, pcall(A.state)) or 'nil'
            local ast = (type(A.status) == 'function') and select(2, pcall(A.status, 'bf4_killfeed')) or nil
            dbg = s_format(
                'AUDIO:%s phase=%s pool=%s ready=%s/%d plays=%d err=%s',
                tostring(astate),
                tostring(type(ast) == 'table' and ast.phase or 'nil'),
                tostring(type(ast) == 'table' and ast.pool or 'nil'),
                tostring(type(ast) == 'table' and ast.ready or 0),
                ST.audio_total,
                ST.audio_plays,
                tostring(ST.audio_err or 'none')
            )
        else
            dbg = 'AUDIO:NONE ' .. probe_audio_host()
        end
        local dsz = max(12, floor(14 * sc))
        local dy = base_y + 34 * sc
        cv:text(dbg, cx - 260 * sc + 1, dy + 1, { size = dsz, color = UTIL.rgba(0, 0, 0, 200) })
        cv:text(dbg, cx - 260 * sc, dy, { size = dsz, color = UTIL.rgba(175, 228, 255, 230) })
    end

    cv:finish()
    ST.feed_cleared = false
end

function UTIL.update_ribbon(dt)
    if not CFG.ribbons_enabled then
        if ST.ribbon_active ~= nil or #ST.ribbon_queue > 0 then
            ST.ribbon_active = nil
            ST.ribbon_queue = {}
            ST.ribbon_dirty = true
        end
        return
    end
    if not ST.ribbon_active then
        if #ST.ribbon_queue == 0 then return end
        local nxt = table.remove(ST.ribbon_queue, 1)
        local rtitle = tostring(nxt.title or nxt.id or '')
        local offsets = UTIL.utf8_offsets(rtitle)
        ST.ribbon_active = {
            id = nxt.id,
            full = rtitle,
            offsets = offsets,
            chars = offsets,
            total_chars = #offsets,
            revealed = 0,
            type_acc = 0,
            t = 0,
            cursor_after = 0.35,
        }
        ST.ribbon_dirty = true
        UTIL.play_sfx('ribbon:1', 'ribbon', 1.0)
        return
    end
    local act = ST.ribbon_active
    local prev_rev = act.revealed
    act.t = act.t + dt
    if act.t >= 0.10 then
        if act.revealed < act.total_chars then
            act.type_acc = act.type_acc + dt * 24
            local add = floor(act.type_acc)
            if add > 0 then
                act.type_acc = act.type_acc - add
                act.revealed = min(act.total_chars, act.revealed + add)
            end
        elseif act.cursor_after > 0 then
            act.cursor_after = max(0, act.cursor_after - dt)
        end
    end
    if act.t >= 3.35 then
        ST.ribbon_active = nil
        ST.ribbon_dirty = true
        return
    end
    if act.revealed ~= prev_rev or act.t < 0.30 or act.t > 2.55 or act.cursor_after > 0 then
        ST.ribbon_dirty = true
    end
end

function UTIL.draw_ribbon()
    local cv = UI.cv_ribbon
    if not cv then return end
    local act = ST.ribbon_active
    if not CFG.ribbons_enabled or not act then
        if not ST.ribbon_cleared then
            cv:clear()
            ST.ribbon_cleared = true
            ST.ribbon_dirty = false
        end
        return
    end

    local t = act.t
    local pop_scale = 1.0
    if t < 0.28 then
        local p = clamp(t / 0.28, 0, 1)
        if p < 0.72 then
            pop_scale = 0.20 + (p / 0.72) * 0.86
        else
            pop_scale = 1.06 - ((p - 0.72) / 0.28) * 0.06
        end
    end

    local alpha = 255
    if t > 2.60 then
        alpha = floor(255 * clamp(1 - (t - 2.60) / 0.75, 0, 1))
    end
    if alpha <= 2 then
        if not ST.ribbon_cleared then
            cv:clear()
            ST.ribbon_cleared = true
            ST.ribbon_dirty = false
        end
        return
    end

    local pop_q = floor(pop_scale * 100)
    local blink_on = (floor(ST.cursor_clock * 11) % 2) == 0
    local typing_active = (t >= 0.10 and t < 2.60) and ((act.revealed < act.total_chars) or (act.cursor_after > 0 and blink_on))
    local typing_i = typing_active and 1 or 0
    if not ST.ribbon_cleared and not ST.ribbon_dirty
       and act.id == ST.last_ribbon_id and act.revealed == ST.last_ribbon_rev
       and alpha == ST.last_ribbon_alpha and pop_q == ST.last_ribbon_pop_q
       and typing_i == ST.last_ribbon_typing and ST.last_ribbon_cfg_ver == ST.cfg_ver then
        return
    end
    if not ST.ribbon_cleared and (ST.clock - ST.last_ribbon_draw_at) < 0.0155
       and act.revealed > 0 and act.revealed >= act.total_chars then
        return
    end
    ST.last_ribbon_id = act.id
    ST.last_ribbon_rev = act.revealed
    ST.last_ribbon_alpha = alpha
    ST.last_ribbon_pop_q = pop_q
    ST.last_ribbon_typing = typing_i
    ST.last_ribbon_cfg_ver = ST.cfg_ver
    ST.ribbon_dirty = false
    ST.last_ribbon_draw_at = ST.clock

    local s = cv:screen()
    local sw = (s and s.w) or 1920
    local sh = (s and s.h) or 1080
    local sc = CFG.ribbon_scale or 1.0
    local cx = sw * 0.5
    local cy = sh * (CFG.ribbon_y_frac or 0.16)

    local base_w = 240 * sc
    local base_h = base_w * 0.5
    local draw_w = base_w * pop_scale
    local draw_h = base_h * pop_scale
    local ox = cx - draw_w * 0.5
    local oy = cy - draw_h * 0.5

    local sz = max(14, floor(21 * sc))
    local typed = (act.revealed >= act.total_chars) and act.full or UTIL.utf8_prefix(act.full, act.offsets or act.chars, act.revealed)

    cv:begin()

    local title_y = cy - base_h * 0.34 - sz - 8 * sc
    local full_w = UTIL.measure_text(cv, act.full, sz)
    local drawn_w = 0
    if #typed > 0 then
        local tx = cx - full_w * 0.5
        drawn_w = UTIL.draw_crt_text(cv, typed, tx, title_y, sz, PAT.col_white, alpha)
    end

    if typing_active then
        local cur_x = (cx - full_w * 0.5) + drawn_w + 3 * sc
        local cw = max(5, 7 * sc)
        local ch = sz + 1
        cv:rect(cur_x - 2, title_y - 1, cw + 4, ch + 2, UTIL.rgba(140, 225, 255, alpha * 0.35))
        cv:rect(cur_x, title_y, cw, ch, UTIL.rgba(238, 250, 255, alpha))
    end

    cv:image('mods/local/bf4_killfeed/img/' .. act.id, ox, oy, draw_w, draw_h, { color = UTIL.rgba(255, 255, 255, alpha) })

    cv:finish()
    ST.ribbon_cleared = false
end

function UTIL.push_strat_ready(sname, scol)
    if not CFG.strat_ready_enabled then return end
    local full = s_format(T('strat_ready_fmt'), tostring(sname or T('stratagem')))
    ST.strat_queue[#ST.strat_queue + 1] = { text = full, color = scol or PAT.col_strat }
    ST.strat_dirty = true
end

function UTIL.update_strat_ready(dt)
    if not CFG.strat_ready_enabled then
        if ST.strat_active ~= nil or #ST.strat_queue > 0 then
            ST.strat_active = nil
            ST.strat_queue = {}
            ST.strat_dirty = true
        end
        return
    end
    if not ST.strat_active then
        if #ST.strat_queue == 0 then return end
        local nxt = table.remove(ST.strat_queue, 1)
        local offsets = UTIL.utf8_offsets(nxt.text)
        ST.strat_active = {
            full = nxt.text,
            color = nxt.color or PAT.col_strat,
            offsets = offsets,
            chars = offsets,
            total_chars = #offsets,
            revealed = 0,
            type_acc = 0,
            t = 0,
            cursor_after = 0.28,
        }
        ST.strat_dirty = true
        return
    end

    local act = ST.strat_active
    local prev_rev = act.revealed
    local spd = CFG.strat_anim_mult or 1.0
    act.t = act.t + dt * spd
    if act.t >= 0.05 then
        if act.revealed < act.total_chars then
            act.type_acc = act.type_acc + dt * 26 * spd
            local add = floor(act.type_acc)
            if add > 0 then
                act.type_acc = act.type_acc - add
                act.revealed = min(act.total_chars, act.revealed + add)
            end
        elseif act.cursor_after > 0 then
            act.cursor_after = max(0, act.cursor_after - dt * spd)
        end
    end
    if act.t >= 3.15 then
        ST.strat_active = nil
        ST.strat_dirty = true
        return
    end
    if act.revealed ~= prev_rev or act.t > 2.35 or act.cursor_after > 0 then
        ST.strat_dirty = true
    end
end

function UTIL.draw_strat_ready()
    local cv = UI.cv_strat
    if not cv then return end
    local act = ST.strat_active
    if not CFG.strat_ready_enabled or not act then
        if not ST.strat_cleared then
            cv:clear()
            ST.strat_cleared = true
            ST.strat_dirty = false
        end
        return
    end

    local t = act.t
    local alpha = 255
    if t > 2.40 then
        alpha = floor(255 * clamp(1 - (t - 2.40) / 0.75, 0, 1))
    end
    if alpha <= 2 then
        if not ST.strat_cleared then
            cv:clear()
            ST.strat_cleared = true
            ST.strat_dirty = false
        end
        return
    end

    local col = (CFG.strat_color_by_type and act.color) or PAT.col_strat
    local col_id = col[4] or 0
    local blink_on = (floor(ST.cursor_clock * 11) % 2) == 0
    local typing_active = (t >= 0.05 and t < 2.40) and ((act.revealed < act.total_chars) or (act.cursor_after > 0 and blink_on))
    local typing_i = typing_active and 1 or 0
    if not ST.strat_cleared and not ST.strat_dirty
       and act.full == ST.last_strat_full and act.revealed == ST.last_strat_rev
       and alpha == ST.last_strat_alpha and typing_i == ST.last_strat_typing
       and col_id == ST.last_strat_col_id and ST.last_strat_cfg_ver == ST.cfg_ver then
        return
    end
    if not ST.strat_cleared and (ST.clock - ST.last_strat_draw_at) < 0.0155 and act.revealed >= act.total_chars then
        return
    end
    ST.last_strat_full = act.full
    ST.last_strat_rev = act.revealed
    ST.last_strat_alpha = alpha
    ST.last_strat_typing = typing_i
    ST.last_strat_col_id = col_id
    ST.last_strat_cfg_ver = ST.cfg_ver
    ST.strat_dirty = false
    ST.last_strat_draw_at = ST.clock

    local s = cv:screen()
    local sw = (s and s.w) or 1920
    local sh = (s and s.h) or 1080
    local sc = CFG.strat_scale or 1.0
    local yf = CFG.strat_y_frac or 0.25
    local cx = sw * 0.5
    local cy = sh * yf
    local sz = max(14, floor(24 * sc))
    local typed = (act.revealed >= act.total_chars) and act.full or UTIL.utf8_prefix(act.full, act.offsets or act.chars, act.revealed)

    cv:begin()

    local full_w = UTIL.measure_text(cv, act.full, sz)
    local tx = cx - full_w * 0.5
    local ty = cy - sz * 0.5
    local drawn_w = 0
    if #typed > 0 then
        drawn_w = UTIL.draw_crt_text(cv, typed, tx, ty, sz, col, alpha)
    end

    if typing_active then
        local cur_x = tx + drawn_w + 3 * sc
        local cw = max(5, 7 * sc)
        local ch = sz + 1
        cv:rect(cur_x - 2, ty - 1, cw + 4, ch + 2, UTIL.rgba(col[1], col[2], col[3], alpha * 0.35))
        cv:rect(cur_x, ty, cw, ch, UTIL.rgba(min(255, col[1] + 45), min(255, col[2] + 45), min(255, col[3] + 45), alpha))
    end

    cv:finish()
    ST.strat_cleared = false
end

function UTIL.update_aim_scale(aim, pw, ph)
    if type(pw) ~= 'number' or type(ph) ~= 'number' or pw <= 0 or ph <= 0 then return end
    if pw ~= ST.aim_cal_pw or ph ~= ST.aim_cal_ph then
        ST.aim_cal_pw = pw
        ST.aim_cal_ph = ph
        ST.aim_render_scale = 1.0
        ST.aim_cal_samples = 0
    end
    if type(aim) ~= 'table' or type(aim.screen) ~= 'table' then return end
    local ax = tonumber(aim.screen.x)
    local ay = tonumber(aim.screen.y)
    if not ax or not ay or ax <= 1 or ay <= 1 then return end
    local kx = ax / (pw * 0.5)
    local ky = ay / (ph * 0.5)
    if kx < 0.25 or kx > 2.2 or ky < 0.25 or ky > 2.2 then return end
    local centered = false
    local cam = type(aim.camera) == 'table' and aim.camera or nil
    local fwd = type(aim.forward) == 'table' and aim.forward or nil
    local pt = (type(aim.impact) == 'table' and aim.impact)
        or (type(aim.target) == 'table' and aim.target)
        or (type(aim.camera_point) == 'table' and aim.camera_point)
        or nil
    if cam and fwd and pt
       and type(cam.x) == 'number' and type(fwd.x) == 'number' and type(pt.x) == 'number' then
        local dx = pt.x - cam.x
        local dy = pt.y - cam.y
        local dz = (pt.z or 0) - (cam.z or 0)
        local len = math.sqrt(dx * dx + dy * dy + dz * dz)
        local flen = math.sqrt(fwd.x * fwd.x + fwd.y * fwd.y + (fwd.z or 0) * (fwd.z or 0))
        if len > 0.5 and flen > 0.5 then
            local cos_a = (dx * fwd.x + dy * fwd.y + dz * (fwd.z or 0)) / (len * flen)
            if cos_a >= 0.9995 then
                centered = true
            end
        end
    elseif aim.aiming == true and math.abs(kx - ky) <= 0.025 then
        centered = true
    end
    if not centered or math.abs(kx - ky) > 0.04 then return end
    local k = (kx + ky) * 0.5
    if math.abs(k - 1.0) <= 0.03 then
        k = 1.0
    end
    if ST.aim_cal_samples == 0 or math.abs(k - ST.aim_render_scale) > 0.08 then
        ST.aim_render_scale = k
        ST.aim_cal_samples = 1
    else
        ST.aim_render_scale = ST.aim_render_scale * 0.75 + k * 0.25
        if math.abs(ST.aim_render_scale - 1.0) <= 0.025 then
            ST.aim_render_scale = 1.0
        end
        ST.aim_cal_samples = math.min(64, ST.aim_cal_samples + 1)
    end
end



local function safe_aim(D)
    local ok, aim = pcall(D.aim)
    if ok and type(aim) == 'table' then return aim end
    return nil
end

function UTIL.draw_hitmarker(D)
    local cv = UI.cv_hit
    if not cv then return end
    if not CFG.crosshair_enabled or ST.hit_timer <= 0 then
        if not ST.hit_cleared then
            cv:clear()
            ST.hit_cleared = true
            ST.hit_dirty = false
        end
        return
    end

    local s = cv:screen()
    local sw = (s and s.w) or 1920
    local sh = (s and s.h) or 1080
    local pw = (s and s.pixel_w) or sw
    local ph = (s and s.pixel_h) or sh
    local cx, cy = sw * 0.5, sh * 0.5

    if CFG.follow_aim and D and type(D.aim) == 'function' then
        local aim = safe_aim(D)
        if aim and type(aim.screen) == 'table' then
            UTIL.update_aim_scale(aim, pw, ph)
            local ax = tonumber(aim.screen.x)
            local ay = tonumber(aim.screen.y)
            if ax and ay and pw > 0 and ph > 0 then
                local k = ST.aim_render_scale or 1.0
                local rx = ax * (sw / (pw * k))
                local ry = ay * (sh / (ph * k))
                if rx > 20 and rx < (sw - 20) and ry > 20 and ry < (sh - 20) then
                    cx, cy = rx, ry
                end
            end
        end
    end

    local frac = clamp(ST.hit_timer / max(0.01, ST.hit_dur), 0, 1)
    local alpha = floor(255 * frac)
    local aq = floor(frac * 24)
    local icx = floor(cx)
    local icy = floor(cy)
    local is_k = ST.hit_is_kill and true or false
    if not ST.hit_cleared and not ST.hit_dirty
       and is_k == ST.last_hit_is_kill and aq == ST.last_hit_alpha_q
       and icx == ST.last_hit_cx and icy == ST.last_hit_cy
       and ST.last_hit_cfg_ver == ST.cfg_ver then
        return
    end
    if not ST.hit_cleared and not is_k and (ST.clock - ST.last_hit_draw_at) < 0.0155 then
        return
    end
    ST.last_hit_is_kill = is_k
    ST.last_hit_alpha_q = aq
    ST.last_hit_cx = icx
    ST.last_hit_cy = icy
    ST.last_hit_cfg_ver = ST.cfg_ver
    ST.hit_dirty = false
    ST.last_hit_draw_at = ST.clock

    local hsc = CFG.hitmarker_scale or 1.0
    local gap, len, thick, col
    if is_k then
        local pop = (1.0 - frac) * 5.0 * hsc
        gap = 8 * hsc + pop
        len = 13 * hsc
        thick = 2.6 * hsc
        col = UTIL.rgba(255, 59, 31, alpha)
    else
        gap = 7 * hsc
        len = 9 * hsc
        thick = 2.0 * hsc
        col = UTIL.rgba(255, 255, 255, alpha)
    end

    local d1 = gap * 0.7071
    local d2 = (gap + len) * 0.7071

    cv:begin()
    cv:line(cx - d2, cy - d2, cx - d1, cy - d1, thick, col)
    cv:line(cx + d1, cy - d1, cx + d2, cy - d2, thick, col)
    cv:line(cx - d2, cy + d2, cx - d1, cy + d1, thick, col)
    cv:line(cx + d1, cy + d1, cx + d2, cy + d2, thick, col)
    cv:finish()
    ST.hit_cleared = false
end

return true
