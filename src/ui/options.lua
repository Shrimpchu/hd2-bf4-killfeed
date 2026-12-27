-- HD2 BF4 Kill Feedback v1.3.0: ModOptionsMenu trilingual registration and cfg_ver tracking.
local s_match = string.match
local s_lower = string.lower
local s_find = string.find
local s_format = string.format
local type = type
local tostring = tostring
local tonumber = tonumber
local pairs = pairs
local ipairs = ipairs

local _state = require('mods/local/bf4_killfeed/core/state')
local CFG = _state.CFG
local ST = _state.ST
local CACHE = _state.CACHE
local UTIL = _state.UTIL
local get_lang = UTIL.get_lang
local detect_host_lang = UTIL.detect_host_lang
local T = UTIL.T
local _cat = require('mods/local/bf4_killfeed/data/catalog')
local I18N = _cat.I18N

function UTIL.parse_mult(val, lo, hi, fallback)
    local num = tonumber(val)
    if not num and type(val) == 'string' then
        num = tonumber(string.match(val, '([%d%.]+)'))
    end
    if not num then return fallback end
    return UTIL.clamp(num, lo, hi)
end

local LANG_CHOICES = { 'auto', 'zh_cn', 'zh_tw', 'en' }

local _last_opt_vals = {}
function UTIL.apply_option(key, val)
    if _last_opt_vals[key] == val then return end
    _last_opt_vals[key] = val
    if key == 'bf4_kf_enabled' and type(val) == 'boolean' then
        CFG.enabled = val
        if not val then UTIL.reset_runtime() end
    elseif key == 'bf4_kf_lang' then
        local mapped = nil
        if type(val) == 'number' then
            mapped = LANG_CHOICES[math.floor(val)]
        elseif type(val) == 'string' then
            local low = string.lower(val)
            if low == 'auto' or low == 'zh_cn' or low == 'zh_tw' or low == 'en' then
                mapped = low
            elseif low == 'sc' then
                mapped = 'zh_cn'
            elseif low == 'tc' then
                mapped = 'zh_tw'
            end
        end
        if mapped and mapped ~= CFG.lang then
            CFG.lang = mapped
            ST.cfg_ver = ST.cfg_ver + 1
    ST.feed_dirty = true
    ST.feed_struct_dirty = true
    ST.ribbon_dirty = true
    ST.strat_dirty = true
    ST.hit_dirty = true
        end
    elseif key == 'bf4_kf_font_size' then
        local sc = UTIL.parse_mult(val, 0.7, 1.6, 1.0)
        if sc ~= CFG.feed_scale then
            CFG.feed_scale = sc
            ST.cfg_ver = ST.cfg_ver + 1
    ST.feed_dirty = true
    ST.feed_struct_dirty = true
    ST.ribbon_dirty = true
    ST.strat_dirty = true
    ST.hit_dirty = true
        end
    elseif key == 'bf4_kf_max_lines' then
        local ml = math.floor(UTIL.parse_mult(val, 2, 12, 7) + 0.5)
        if ml ~= CFG.max_lines then
            CFG.max_lines = ml
            ST.cfg_ver = ST.cfg_ver + 1
    ST.feed_dirty = true
    ST.feed_struct_dirty = true
    ST.ribbon_dirty = true
    ST.strat_dirty = true
    ST.hit_dirty = true
        end
    elseif key == 'bf4_kf_anim_speed' then
        CFG.anim_mult = UTIL.parse_mult(val, 0.5, 3.0, 1.0)
    elseif key == 'bf4_kf_exit_speed' then
        CFG.exit_mult = UTIL.parse_mult(val, 0.5, 3.0, 1.0)
    elseif key == 'bf4_kf_show_arrow' and type(val) == 'boolean' then
        if val ~= CFG.show_arrow then
            CFG.show_arrow = val
            ST.cfg_ver = ST.cfg_ver + 1
    ST.feed_dirty = true
    ST.feed_struct_dirty = true
    ST.ribbon_dirty = true
    ST.strat_dirty = true
    ST.hit_dirty = true
        end
    elseif key == 'bf4_kf_y_pos' then
        local yf = UTIL.parse_mult(val, 0.55, 0.85, 0.71)
        if yf ~= CFG.feed_y_frac then
            CFG.feed_y_frac = yf
            ST.cfg_ver = ST.cfg_ver + 1
    ST.feed_dirty = true
    ST.feed_struct_dirty = true
    ST.ribbon_dirty = true
    ST.strat_dirty = true
    ST.hit_dirty = true
        end
    elseif key == 'bf4_kf_feed_order' then
        local next_ord = CFG.feed_order
        if val == 2 or val == 'top' then
            next_ord = 'top'
        elseif val == 1 or val == 'bottom' then
            next_ord = 'bottom'
        elseif type(val) == 'string' then
            local low = string.lower(val)
            if string.find(low, 'top', 1, true) or string.find(val, '上', 1, true) then
                next_ord = 'top'
            elseif string.find(low, 'bottom', 1, true) or string.find(val, '下', 1, true) then
                next_ord = 'bottom'
            end
        end
        if next_ord ~= CFG.feed_order then
            CFG.feed_order = next_ord
            ST.cfg_ver = ST.cfg_ver + 1
    ST.feed_dirty = true
    ST.feed_struct_dirty = true
    ST.ribbon_dirty = true
    ST.strat_dirty = true
    ST.hit_dirty = true
        end
    elseif key == 'bf4_kf_crosshair' and type(val) == 'boolean' then
        CFG.crosshair_enabled = val
        if not val and UI.cv_hit then
            pcall(function() UI.cv_hit:clear() end)
            ST.hit_cleared = true
        end
    elseif key == 'bf4_kf_follow_aim' and type(val) == 'boolean' then
        CFG.follow_aim = val
    elseif key == 'bf4_kf_hitmarker_scale' then
        local hsc = UTIL.parse_mult(val, 0.5, 2.0, 1.0)
        if hsc ~= CFG.hitmarker_scale then
            CFG.hitmarker_scale = hsc
            ST.cfg_ver = ST.cfg_ver + 1
    ST.hit_dirty = true
        end
    elseif key == 'bf4_kf_sfx_enabled' and type(val) == 'boolean' then
        CFG.sfx_enabled = val
    elseif key == 'bf4_kf_dot_sfx_enabled' and type(val) == 'boolean' then
        CFG.dot_sfx_enabled = val
    elseif key == 'bf4_kf_ribbon_sfx_enabled' and type(val) == 'boolean' then
        CFG.ribbon_sfx_enabled = val
    elseif key == 'bf4_kf_strat_ready_enabled' and type(val) == 'boolean' then
        CFG.strat_ready_enabled = val
        if not val and UI.cv_strat then
            ST.strat_active = nil
            ST.strat_queue = {}
            pcall(function() UI.cv_strat:clear() end)
            ST.strat_cleared = true
            ST.cfg_ver = ST.cfg_ver + 1
    ST.strat_dirty = true
        end
    elseif key == 'bf4_kf_mission_strat_ready' and type(val) == 'boolean' then
        CFG.mission_strat_ready_enabled = val
    elseif key == 'bf4_kf_strat_color_by_type' and type(val) == 'boolean' then
        CFG.strat_color_by_type = val
        ST.cfg_ver = ST.cfg_ver + 1
    ST.strat_dirty = true
    elseif key == 'bf4_kf_strat_scale' then
        local ssc = UTIL.parse_mult(val, 0.6, 1.6, 1.0)
        if ssc ~= CFG.strat_scale then
            CFG.strat_scale = ssc
            ST.cfg_ver = ST.cfg_ver + 1
    ST.strat_dirty = true
        end
    elseif key == 'bf4_kf_strat_y' then
        local syf = UTIL.parse_mult(val, 0.05, 0.45, 0.25)
        if syf ~= CFG.strat_y_frac then
            CFG.strat_y_frac = syf
            ST.cfg_ver = ST.cfg_ver + 1
    ST.strat_dirty = true
        end
    elseif key == 'bf4_kf_strat_anim_speed' then
        CFG.strat_anim_mult = UTIL.parse_mult(val, 0.5, 3.0, 1.0)
    elseif key == 'bf4_kf_sfx_volume' then
        CFG.sfx_volume = math.floor(UTIL.parse_mult(val, 0, 100, 80) + 0.5)
    elseif key == 'bf4_kf_ribbons_enabled' and type(val) == 'boolean' then
        CFG.ribbons_enabled = val
        if not val and UI.cv_ribbon then
            ST.ribbon_active = nil
            ST.ribbon_queue = {}
            pcall(function() UI.cv_ribbon:clear() end)
            ST.ribbon_cleared = true
            ST.cfg_ver = ST.cfg_ver + 1
    ST.ribbon_dirty = true
        end
    elseif key == 'bf4_kf_ribbon_scale' then
        local rsc = UTIL.parse_mult(val, 0.6, 1.6, 1.0)
        if rsc ~= CFG.ribbon_scale then
            CFG.ribbon_scale = rsc
            ST.cfg_ver = ST.cfg_ver + 1
    ST.ribbon_dirty = true
        end
    elseif key == 'bf4_kf_ribbon_y' then
        local ryf = UTIL.parse_mult(val, 0.08, 0.35, 0.16)
        if ryf ~= CFG.ribbon_y_frac then
            CFG.ribbon_y_frac = ryf
            ST.cfg_ver = ST.cfg_ver + 1
    ST.ribbon_dirty = true
        end
    elseif key == 'bf4_kf_helllog_export' and type(val) == 'boolean' then
        CFG.helllog_export = val
    elseif key == 'bf4_kf_crt_enabled' and type(val) == 'boolean' then
        if val ~= CFG.crt_enabled then
            CFG.crt_enabled = val
            ST.cfg_ver = ST.cfg_ver + 1
    ST.feed_dirty = true
    ST.feed_struct_dirty = true
    ST.ribbon_dirty = true
    ST.strat_dirty = true
    ST.hit_dirty = true
            ST.cfg_ver = ST.cfg_ver + 1
    ST.ribbon_dirty = true
            ST.cfg_ver = ST.cfg_ver + 1
    ST.strat_dirty = true
        end
    elseif key == 'bf4_kf_test_preview' and type(val) == 'boolean' then
        if val ~= ST.test_preview then
            ST.test_preview = val
            ST.preview_timer = 0
            if not val and not ST.in_mission then
                UTIL.reset_runtime()
            end
        end
    end
end

function UTIL.sync_options(context)
    local menu = ST.menu_ref
    if menu and type(menu.get) == 'function' then
        for _, id in ipairs(ST.opt_ids) do
            local ok, v = pcall(menu.get, id)
            if ok and v ~= nil then
                UTIL.apply_option(id, v)
            end
        end
        if ST.menu_uses_strings and ST.menu_ref and get_lang() ~= ST.menu_last_lang then
            UTIL.register_options(context, true)
        end
    elseif type(context) == 'table' and type(context.settings) == 'table' then
        for k, v in pairs(context.settings) do
            UTIL.apply_option(k, v)
        end
    end
end

function UTIL.register_options(context, force_refresh)
    local cand = rawget(_G, 'ModOptionsMenu')
    if type(cand) ~= 'table' or type(cand.provider) ~= 'string' or string.sub(cand.provider, 1, 3) ~= 'MDL' then return end
    if type(cand.register_option) ~= 'function' or type(cand.get) ~= 'function' then return end
    if ST.menu_ref == cand and not force_refresh then return end

    local ok_lang, saved_lang = pcall(cand.get, 'bf4_kf_lang')
    if ok_lang and saved_lang ~= nil then
        UTIL.apply_option('bf4_kf_lang', saved_lang)
    end

    ST.menu_ref = cand
    if not force_refresh then
        ST.opt_ids = {}
        ST.menu_uses_strings = false
    end

    local function tr_now(en_s, cn_s, tw_s)
        local l = get_lang()
        if l == 'zh_cn' then return cn_s end
        if l == 'zh_tw' then return tw_s end
        return en_s
    end
    local function tr(en_s, cn_s, tw_s)
        return { en_s, cn_s, tw_s }
    end
    local function eval_tr(t)
        if type(t) == 'table' then
            return tr_now(t[1], t[2], t[3])
        end
        return t
    end
    local function fn_tr(t)
        return function()
            return tr_now(t[1], t[2], t[3])
        end
    end
    local mod_title = tr('BF4 Kill Feedback', 'BF4 击杀反馈', 'BF4 擊殺回饋')

    local defs = {
        {
            id = 'bf4_kf_enabled',
            spec = {
                mod = mod_title,
                mod_id = 'mods/local/bf4_killfeed',
                type = 'toggle',
                label = tr('Enable Kill Feedback', '启用击杀反馈', '啟用擊殺回饋'),
                description = tr('Master switch for BF4 kill feed and hitmarkers.', '总开关：战地4风格击杀得分条与准星反馈。', '總開關：戰地4風格擊殺得分條與準星回饋。'),
                default = true,
            },
        },
        {
            id = 'bf4_kf_lang',
            spec = {
                mod = mod_title,
                mod_id = 'mods/local/bf4_killfeed',
                type = 'choice',
                label = tr('Language (SC/TC/EN)', '简繁英切换', '簡繁英切換'),
                description = tr('Switch feed text language: Auto / SC / TC / EN.', '切换击杀信息语言：自动 / 简体中文 / 繁體中文 / English。', '切換擊殺訊息語言：自動 / 簡體中文 / 繁體中文 / English。'),
                choices = { tr('Auto', '自动', '自動'), tr('SC', '简体中文', '简体中文'), tr('TC', '繁體中文', '繁體中文'), tr('EN', 'English', 'English') },
                default = 1,
            },
        },
        {
            id = 'bf4_kf_font_size',
            spec = {
                mod = mod_title,
                mod_id = 'mods/local/bf4_killfeed',
                type = 'slider',
                label = tr('Font Size Scale', '字体大小', '字體大小'),
                description = tr('Scale the bottom kill feed text and score counter.', '调整底部击杀信息与得分的字体大小倍率。', '調整底部擊殺訊息與得分的字體大小倍率。'),
                min = 0.7,
                max = 1.6,
                step = 0.05,
                default = 1.0,
            },
        },
        {
            id = 'bf4_kf_max_lines',
            spec = {
                mod = mod_title,
                mod_id = 'mods/local/bf4_killfeed',
                type = 'slider',
                label = tr('Max Feed Lines', '总显示行数', '總顯示行數'),
                description = tr('Maximum number of visible kill/bonus feed lines (2 - 12).', '调整底部击杀反馈最多同时显示的总行数（2 ~ 12）。', '調整底部擊殺回饋最多同時顯示的總行數（2 ~ 12）。'),
                min = 2,
                max = 12,
                step = 1,
                default = 7,
            },
        },
        {
            id = 'bf4_kf_anim_speed',
            spec = {
                mod = mod_title,
                mod_id = 'mods/local/bf4_killfeed',
                type = 'slider',
                label = tr('Appear Animation Speed', '出现动画速度', '出現動畫速度'),
                description = tr('Adjust typewriter printing, phase transition, and scroll-in speed.', '调整打字机打印、阶段变形与滚动出现的动画速度。', '調整打字機列印、階段變形與捲動出現的動畫速度。'),
                min = 0.5,
                max = 3.0,
                step = 0.1,
                default = 1.0,
            },
        },
        {
            id = 'bf4_kf_exit_speed',
            spec = {
                mod = mod_title,
                mod_id = 'mods/local/bf4_killfeed',
                type = 'slider',
                label = tr('Disappear Animation Speed', '消失动画速度', '消失動畫速度'),
                description = tr('Adjust reverse cursor erase and fade-out speed.', '调整光标自右向左擦除与淡出消失的动画速度。', '調整游標自右向左擦除與淡出消失的動畫速度。'),
                min = 0.5,
                max = 3.0,
                step = 0.1,
                default = 1.0,
            },
        },
        {
            id = 'bf4_kf_show_arrow',
            spec = {
                mod = mod_title,
                mod_id = 'mods/local/bf4_killfeed',
                type = 'toggle',
                label = tr('Score Arrow Icon', '小箭头标志', '小箭頭標誌'),
                description = tr('Show the BF4 gold upward arrow icon after each score line.', '在每条得分行末尾显示战地4金色小箭头标志。', '在每條得分行末尾顯示戰地4金色小箭頭標誌。'),
                default = true,
            },
        },
        {
            id = 'bf4_kf_y_pos',
            spec = {
                mod = mod_title,
                mod_id = 'mods/local/bf4_killfeed',
                type = 'slider',
                label = tr('Vertical Position', '垂直位置', '垂直位置'),
                description = tr('Vertical anchor position on screen (0.55 higher - 0.85 lower).', '调整击杀反馈在屏幕下方的垂直高度（0.55 偏高 ~ 0.85 偏低）。', '調整擊殺回饋在螢幕下方的垂直高度（0.55 偏高 ~ 0.85 偏低）。'),
                min = 0.55,
                max = 0.85,
                step = 0.01,
                default = 0.71,
            },
        },
        {
            id = 'bf4_kf_feed_order',
            spec = {
                mod = mod_title,
                mod_id = 'mods/local/bf4_killfeed',
                type = 'choice',
                label = tr('Feed Stack Order', '击杀反馈排序方向', '擊殺回饋排序方向'),
                description = tr('Choose whether the newest kill line appears at the bottom (stacking upward) or at the top (stacking downward).', '选择最新击杀反馈显示在最下方（向上滚动）还是最上方（向下滚动）。', '選擇最新擊殺回饋顯示在最下方（向上捲動）還是最上方（向下捲動）。'),
                choices = { tr('Newest at Bottom', '最下为最新', '最下為最新'), tr('Newest at Top', '最上为最新', '最上為最新') },
                default = 1,
            },
        },
        {
            id = 'bf4_kf_crosshair',
            spec = {
                mod = mod_title,
                mod_id = 'mods/local/bf4_killfeed',
                type = 'toggle',
                label = tr('Crosshair Hit/Killmarker', '准星命中/击杀反馈', '準星命中/擊殺回饋'),
                description = tr('Show white hitmarker on hit and red marker on kill.', '命中时显示白色准星标记，击杀时显示红色外弹标记。', '命中時顯示白色準星標記，擊殺時顯示紅色外彈標記。'),
                default = true,
            },
        },
        {
            id = 'bf4_kf_follow_aim',
            spec = {
                mod = mod_title,
                mod_id = 'mods/local/bf4_killfeed',
                type = 'toggle',
                label = tr('Hitmarker Follow Aim', '准星反馈跟随瞄准点', '準星回饋跟隨瞄準點'),
                description = tr('Follow dynamic aim reticle instead of fixed screen center.', '跟随动态瞄准准星位置而非固定屏幕正中。', '跟隨動態瞄準準星位置而非固定螢幕正中。'),
                default = true,
            },
        },
        {
            id = 'bf4_kf_hitmarker_scale',
            spec = {
                mod = mod_title,
                mod_id = 'mods/local/bf4_killfeed',
                type = 'slider',
                label = tr('Hitmarker Size', '命中反馈大小', '命中回饋大小'),
                description = tr('Scale the crosshair hit and killmarker size (0.5 - 2.0).', '调整准星命中与击杀反馈标记的大小倍率（0.5 ~ 2.0）。', '調整準星命中與擊殺回饋標記的大小倍率（0.5 ~ 2.0）。'),
                min = 0.5,
                max = 2.0,
                step = 0.05,
                default = 1.0,
            },
        },
        {
            id = 'bf4_kf_sfx_enabled',
            spec = {
                mod = mod_title,
                mod_id = 'mods/local/bf4_killfeed',
                type = 'toggle',
                label = tr('Kill & Hit SFX', '击杀/命中音效', '擊殺/命中音效'),
                description = tr('Play BF2042 kill and hit sounds with up to 8-step streak pitch-up.', '播放战地2042击杀与命中音效，连杀时音效尾段自动升调（最多8级）。', '播放戰地2042擊殺與命中音效，連殺時音效尾段自動升調（最多8級）。'),
                default = true,
            },
        },
        {
            id = 'bf4_kf_dot_sfx_enabled',
            spec = {
                mod = mod_title,
                mod_id = 'mods/local/bf4_killfeed',
                type = 'toggle',
                label = tr('DoT Hit SFX (Fire / Gas)', '持续性伤害音效（火/毒）', '持續性傷害音效（火/毒）'),
                description = tr('Play hit SFX on fire/gas damage-over-time ticks (disable to mute DoT ticks).', '燃烧、毒气等持续性伤害跳字时是否播放命中音效（关闭可屏蔽持续伤害音效）。', '燃燒、毒氣等持續性傷害跳字時是否播放命中音效（關閉可屏蔽持續傷害音效）。'),
                default = true,
            },
        },
        {
            id = 'bf4_kf_ribbon_sfx_enabled',
            spec = {
                mod = mod_title,
                mod_id = 'mods/local/bf4_killfeed',
                type = 'toggle',
                label = tr('Ribbon SFX', '勋带音效', '勳帶音效'),
                description = tr('Play sound effect when a BF4 ribbon is awarded.', '获得战地4勋带时播放提示音效。', '獲得戰地4勳帶時播放提示音效。'),
                default = true,
            },
        },
        {
            id = 'bf4_kf_strat_ready_enabled',
            spec = {
                mod = mod_title,
                mod_id = 'mods/local/bf4_killfeed',
                type = 'toggle',
                label = tr('Stratagem Ready Alert & SFX', '战备就绪提示与音效', '戰備就緒提示與音效'),
                description = tr('Play 5s cooldown countdown SFX and show a top-screen ready banner when carried stratagems finish recharging.', '携带的战备冷却最后5秒播放倒数音效，就绪时在屏幕上方打印提示并播放就绪音效。', '攜帶的戰略配備冷卻最後5秒播放倒數音效，就緒時在螢幕上方列印提示並播放就緒音效。'),
                default = true,
            },
        },
        {
            id = 'bf4_kf_mission_strat_ready',
            spec = {
                mod = mod_title,
                mod_id = 'mods/local/bf4_killfeed',
                type = 'toggle',
                label = tr('Mission Stratagem Ready Alert', '任务战备就绪提示', '任務戰略配備就緒提示'),
                description = tr('Also alert for mission stratagems: Reinforce (after depletion), Resupply, Hellbomb, Mission Portable Hellbomb Backpack, and SEAF Artillery.', '同时为任务战备显示就绪提示与倒数音效：增援（耗尽后冷却）、重新补给、地狱火炸弹、任务地狱火背包、SEAF大炮。', '同時為任務戰略配備顯示就緒提示與倒數音效：增援（耗盡後冷卻）、重新補給、地獄火炸彈、任務地獄火背包、SEAF大砲。'),
                default = true,
            },
        },
        {
            id = 'bf4_kf_strat_color_by_type',
            spec = {
                mod = mod_title,
                mod_id = 'mods/local/bf4_killfeed',
                type = 'toggle',
                label = tr('Color Stratagem Alert by Type', '战备就绪文字按图标分色', '戰備就緒文字按圖示分色'),
                description = tr('Color stratagem ready text by icon category: Yellow (Mission), Green (Mines/Sentries), Blue (Support/Backpacks), Red (Eagle/Orbital).', '按战备图标颜色显示就绪文字：任务类黄色、地雷/哨戒炮绿色、背包/支援武器/载具蓝色、飞鹰/轨道攻击红色。', '按戰略配備圖示顏色顯示就緒文字：任務類黃色、地雷/哨戒砲綠色、背包/支援武器/載具藍色、飛鷹/軌道攻擊紅色。'),
                default = true,
            },
        },
        {
            id = 'bf4_kf_strat_scale',
            spec = {
                mod = mod_title,
                mod_id = 'mods/local/bf4_killfeed',
                type = 'slider',
                label = tr('Stratagem Ready Size', '战备就绪字体大小', '戰備就緒字體大小'),
                description = tr('Scale the top-screen stratagem ready subtitle size (0.6 - 1.6).', '调整屏幕上方战备就绪提示文字的缩放倍率（0.6 ~ 1.6）。', '調整螢幕上方戰備就緒提示文字的縮放倍率（0.6 ~ 1.6）。'),
                min = 0.6,
                max = 1.6,
                step = 0.05,
                default = 1.0,
            },
        },
        {
            id = 'bf4_kf_strat_y',
            spec = {
                mod = mod_title,
                mod_id = 'mods/local/bf4_killfeed',
                type = 'slider',
                label = tr('Stratagem Ready Vertical Position', '战备就绪垂直位置', '戰備就緒垂直位置'),
                description = tr('Vertical anchor position for stratagem ready banner (0.05 higher - 0.45 lower).', '调整战备就绪提示在屏幕上方的垂直位置（0.05 偏高 ~ 0.45 偏低）。', '調整戰備就緒提示在螢幕上方的垂直位置（0.05 偏高 ~ 0.45 偏低）。'),
                min = 0.05,
                max = 0.45,
                step = 0.01,
                default = 0.25,
            },
        },
        {
            id = 'bf4_kf_strat_anim_speed',
            spec = {
                mod = mod_title,
                mod_id = 'mods/local/bf4_killfeed',
                type = 'slider',
                label = tr('Stratagem Ready Animation Speed', '战备就绪动画速度', '戰備就緒動畫速度'),
                description = tr('Adjust typewriter print and fade-out speed for the stratagem ready banner (0.5 - 3.0).', '调整战备就绪提示的打印与淡出动画速度倍率（0.5 ~ 3.0）。', '調整戰備就緒提示的列印與淡出動畫速度倍率（0.5 ~ 3.0）。'),
                min = 0.5,
                max = 3.0,
                step = 0.1,
                default = 1.0,
            },
        },
        {
            id = 'bf4_kf_sfx_volume',
            spec = {
                mod = mod_title,
                mod_id = 'mods/local/bf4_killfeed',
                type = 'slider',
                label = tr('SFX Volume', '音效音量', '音效音量'),
                description = tr('Adjust kill, hit, and ribbon sound effect volume (0 - 100).', '调整击杀、命中与勋带音效的播放音量（0 ~ 100）。', '調整擊殺、命中與勳帶音效的播放音量（0 ~ 100）。'),
                min = 0,
                max = 100,
                step = 5,
                default = 80,
            },
        },
        {
            id = 'bf4_kf_ribbons_enabled',
            spec = {
                mod = mod_title,
                mod_id = 'mods/local/bf4_killfeed',
                type = 'toggle',
                label = tr('BF4 Ribbons', '战地4 勋带提示', '戰地4 勳帶提示'),
                description = tr('Show top-center BF4 ribbon banners when kill or destruction thresholds are reached.', '达成武器、配备或摧毁条件时在屏幕上方显示战地4勋带。', '達成武器、配備或摧毀條件時在螢幕上方顯示戰地4勳帶。'),
                default = true,
            },
        },
        {
            id = 'bf4_kf_ribbon_scale',
            spec = {
                mod = mod_title,
                mod_id = 'mods/local/bf4_killfeed',
                type = 'slider',
                label = tr('Ribbon Scale', '勋带大小', '勳帶大小'),
                description = tr('Scale the top-center BF4 ribbon icon and title.', '调整顶部勋带图标与名称的缩放倍率。', '調整頂部勳帶圖示與名稱的縮放倍率。'),
                min = 0.6,
                max = 1.6,
                step = 0.05,
                default = 1.0,
            },
        },
        {
            id = 'bf4_kf_ribbon_y',
            spec = {
                mod = mod_title,
                mod_id = 'mods/local/bf4_killfeed',
                type = 'slider',
                label = tr('Ribbon Vertical Position', '勋带垂直位置', '勳帶垂直位置'),
                description = tr('Vertical anchor position for ribbon banners (0.08 higher - 0.35 lower).', '调整勋带在屏幕上方的垂直位置（0.08 偏高 ~ 0.35 偏低）。', '調整勳帶在螢幕上方的垂直位置（0.08 偏高 ~ 0.35 偏低）。'),
                min = 0.08,
                max = 0.35,
                step = 0.01,
                default = 0.16,
            },
        },
        {
            id = 'bf4_kf_helllog_export',
            spec = {
                mod = mod_title,
                mod_id = 'mods/local/bf4_killfeed',
                type = 'toggle',
                label = tr('HELLLOG Data Export', 'HELLLOG 数据导出', 'HELLLOG 資料匯出'),
                description = tr('Export real-time mission telemetry (JSONL/JSON) to Documents\\HELLLOG for the HELLLOG companion app.', '将实时战绩数据（JSONL/JSON）导出到 文档\\HELLLOG，供外部 HELLLOG 战绩面板读取與彙整。', '將即時戰績資料（JSONL/JSON）匯出至 文件\\HELLLOG，供外部 HELLLOG 戰績面板讀取與彙整。'),
                default = true,
            },
        },
        {
            id = 'bf4_kf_crt_enabled',
            spec = {
                mod = mod_title,
                mod_id = 'mods/local/bf4_killfeed',
                type = 'toggle',
                label = tr('CRT Phosphor Glow', 'CRT 荧光辉光特效', 'CRT 螢光輝光特效'),
                description = tr('Apply multi-layer CRT phosphor glow and subtle RGB chromatic aberration to HUD text.', '为击杀得分条、勋带标题与战备就绪横幅启用多层 CRT 荧光辉光与微弱 RGB 色差效果。', '為擊殺得分條、勳帶標題與戰備就緒橫幅啟用多層 CRT 螢光輝光與微弱 RGB 色差效果。'),
                default = true,
            },
        },
        {
            id = 'bf4_kf_test_preview',
            spec = {
                mod = mod_title,
                mod_id = 'mods/local/bf4_killfeed',
                type = 'toggle',
                label = tr('Test Preview (Works on Ship)', '测试预览（船上可用）', '測試預覽（船上可用）'),
                description = tr('Loop a sample 3-kill sequence to preview layout and verify HUD rendering.', '循环播放3连击杀示例，便于在船上或实战中调整位置与检查渲染。', '循環播放3連擊殺範例，便於在船上或實戰中調整位置與檢查渲染。'),
                default = false,
            },
        },
    }

    local function build_spec(raw_spec, use_fn, keep_val)
        local sp = {}
        for k, v in pairs(raw_spec) do
            if k == 'mod' or k == 'label' or k == 'description' then
                sp[k] = use_fn and fn_tr(v) or eval_tr(v)
            elseif k == 'choices' and type(v) == 'table' then
                local ch = {}
                for i = 1, #v do
                    ch[i] = use_fn and fn_tr(v[i]) or eval_tr(v[i])
                end
                sp[k] = ch
            else
                sp[k] = v
            end
        end
        if keep_val ~= nil then
            sp.default = keep_val
        end
        return sp
    end

    for _, d in ipairs(defs) do
        local keep_val = nil
        if force_refresh and type(cand.get) == 'function' then
            local ok_g, gv = pcall(cand.get, d.id)
            if ok_g and gv ~= nil then
                keep_val = gv
            end
        end
        local ok, accepted = false, false
        if not force_refresh and not ST.menu_uses_strings then
            ok, accepted = pcall(cand.register_option, d.id, build_spec(d.spec, true, nil))
            if not ok or accepted == false then
                ST.menu_uses_strings = true
            end
        end
        if ST.menu_uses_strings or force_refresh then
            ok, accepted = pcall(cand.register_option, d.id, build_spec(d.spec, false, keep_val))
        end
        if not force_refresh and ok and accepted ~= false then
            ST.opt_ids[#ST.opt_ids + 1] = d.id
            if type(cand.on_change) == 'function' then
                local oid = d.id
                pcall(cand.on_change, oid, function(v)
                    UTIL.apply_option(oid, v)
                end)
            end
        end
    end

    ST.menu_last_lang = get_lang()
    if not force_refresh then
        UTIL.sync_options(context)
    end
end


return true
