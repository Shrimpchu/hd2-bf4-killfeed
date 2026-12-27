-- HD2 BF4 Kill Feedback: Static localization, weapon, enemy, and hash catalogs.
local I18N = {
    zh_cn = {
        enemy_killed = '敌人击毙',
        headshot_bonus = '中型击毙',
        true_headshot = '爆头奖励',
        vehicle_destroyed = '载具摧毁',
        double_kill = '双杀奖励',
        triple_kill = '三杀奖励',
        multi_kill = '连杀 x%d',
        nest_destroyed = '摧毁巢穴',
        fabricator_destroyed = '摧毁机器人构筑者',
        bulk_fabricator_destroyed = '摧毁巨型构筑者',
        warpship_destroyed = '摧毁光能穿梭舰',
        hostile = '敌方单位',
        primary = '主武器',
        secondary = '副武器',
        support = '支援武器',
        stratagem = '战略配备',
        melee = '近战',
        strat_ready_fmt = '%s就绪',
    },
    zh_tw = {
        enemy_killed = '敵人擊斃',
        headshot_bonus = '中型擊斃',
        true_headshot = '爆頭獎勵',
        vehicle_destroyed = '載具摧毀',
        double_kill = '雙殺獎勵',
        triple_kill = '三殺獎勵',
        multi_kill = '連殺 x%d',
        nest_destroyed = '摧毀巢穴',
        fabricator_destroyed = '摧毀機器人製造廠',
        bulk_fabricator_destroyed = '摧毀巨型製造廠',
        warpship_destroyed = '摧毀光能傳送艇',
        hostile = '敵方單位',
        primary = '主武器',
        secondary = '副武器',
        support = '支援武器',
        stratagem = '戰略配備',
        melee = '近戰',
        strat_ready_fmt = '%s就緒',
    },
    en = {
        enemy_killed = 'ENEMY KILLED',
        headshot_bonus = 'MEDIUM KILL',
        true_headshot = 'HEADSHOT BONUS',
        vehicle_destroyed = 'VEHICLE DESTROYED',
        double_kill = 'DOUBLE KILL',
        triple_kill = 'TRIPLE KILL',
        multi_kill = 'MULTI KILL x%d',
        nest_destroyed = 'NEST DESTROYED',
        fabricator_destroyed = 'FABRICATOR DESTROYED',
        bulk_fabricator_destroyed = 'BULK FABRICATOR DESTROYED',
        warpship_destroyed = 'WARP SHIP DESTROYED',
        hostile = 'HOSTILE',
        primary = 'PRIMARY',
        secondary = 'SECONDARY',
        support = 'SUPPORT',
        stratagem = 'STRATAGEM',
        melee = 'MELEE',
        strat_ready_fmt = '%s READY',
    },
}

local WEAPONS = {
    ['40 k meltagun'] = { en = '40-K MELTAGUN', zh_cn = '40-K Meltagun', zh_tw = '40-K Meltagun' },
    ['a ac 8 autocannon sentry'] = { en = 'A/AC-8 AUTOCANNON SENTRY', zh_cn = 'A/AC-8 自动哨戒炮', zh_tw = 'A/AC-8 哨戒機炮' },
    ['a arc 3 tesla tower'] = { en = 'A/ARC-3 TESLA TOWER', zh_cn = 'A/ARC-3 特斯拉塔', zh_tw = 'A/ARC-3 特斯拉塔' },
    ['a flam 40 flame sentry'] = { en = 'A/FLAM-40 FLAME SENTRY', zh_cn = 'A/FLAM-40 火焰喷射哨戒炮', zh_tw = 'A/FLAM-40 火焰火箭炮' },
    ['a g 16 gatling sentry'] = { en = 'A/G-16 GATLING SENTRY', zh_cn = 'A/G-16 加特林哨戒炮', zh_tw = 'A/G-16 哨戒格林炮' },
    ['a gm 17 gas mortar sentry'] = { en = 'A/GM-17 GAS MORTAR SENTRY', zh_cn = 'A/GM-17 瓦斯迫击哨戒炮', zh_tw = 'A/GM-17 毒氣彈哨戒迫擊炮' },
    ['a las 98 laser sentry'] = { en = 'A/LAS-98 LASER SENTRY', zh_cn = 'A/LAS-98 激光哨戒炮', zh_tw = 'A/LAS-98 雷射哨戒炮' },
    ['a m 12 mortar sentry'] = { en = 'A/M-12 MORTAR SENTRY', zh_cn = 'A/M-12 迫击哨戒炮', zh_tw = 'A/M-12 哨戒迫擊炮' },
    ['a m 23 ems mortar sentry'] = { en = 'A/M-23 EMS MORTAR SENTRY', zh_cn = 'A/M-23 电磁冲击波迫击哨戒炮', zh_tw = 'A/M-23 電磁干擾哨戒迫擊炮' },
    ['a mg 43 machine gun sentry'] = { en = 'A/MG-43 MACHINE GUN SENTRY', zh_cn = 'A/MG-43 哨戒机枪', zh_tw = 'A/MG-43 哨戒機槍' },
    ['a mls 4x rocket sentry'] = { en = 'A/MLS-4X ROCKET SENTRY', zh_cn = 'A/MLS-4X 火箭哨戒炮', zh_tw = 'A/MLS-4X 哨戒火箭炮' },
    ['ac 8'] = { en = 'AC-8 AUTOCANNON', zh_cn = 'AC-8 机炮', zh_tw = 'AC-8 機炮' },
    ['ac 8 autocannon'] = { en = 'AC-8 AUTOCANNON', zh_cn = 'AC-8 机炮', zh_tw = 'AC-8 機炮' },
    ['activate e 711 extraction drill'] = { en = 'ACTIVATE E-711 EXTRACTION DRILL', zh_cn = 'Activate E-711 Extraction Drill', zh_tw = 'Activate E-711 Extraction Drill' },
    ['amw 20'] = { en = 'AMW-20 APEX', zh_cn = 'AMW-20 尖峰', zh_tw = 'AMW-20 巔峰' },
    ['amw 20 apex'] = { en = 'AMW-20 APEX', zh_cn = 'AMW-20 尖峰', zh_tw = 'AMW-20 巔峰' },
    ['april fools budget helldiver'] = { en = 'APRIL FOOLS/BUDGET HELLDIVER', zh_cn = 'April Fools/Budget Helldiver', zh_tw = 'April Fools/Budget Helldiver' },
    ['apw 1'] = { en = 'APW-1 ANTI-MATERIEL RIFLE', zh_cn = 'APW-1 反器材步枪', zh_tw = 'APW-1 反器材步槍' },
    ['apw 1 anti materiel rifle'] = { en = 'APW-1 ANTI-MATERIEL RIFLE', zh_cn = 'APW-1 反器材步枪', zh_tw = 'APW-1 反器材步槍' },
    ['aquifer drill'] = { en = 'AQUIFER DRILL', zh_cn = '含水层钻机', zh_tw = '含水層鑽頭' },
    ['ar 11'] = { en = 'AR-11 ARBITRATOR', zh_cn = 'AR-11 仲裁者', zh_tw = 'AR-11 仲裁者' },
    ['ar 11 arbitrator'] = { en = 'AR-11 ARBITRATOR', zh_cn = 'AR-11 仲裁者', zh_tw = 'AR-11 仲裁者' },
    ['ar 2'] = { en = 'AR-2 COYOTE', zh_cn = 'AR-2 野狼', zh_tw = 'AR-2 郊狼' },
    ['ar 2 coyote'] = { en = 'AR-2 COYOTE', zh_cn = 'AR-2 野狼', zh_tw = 'AR-2 郊狼' },
    ['ar 23'] = { en = 'AR-23 LIBERATOR', zh_cn = 'AR-23 解放者', zh_tw = 'AR-23 解放者' },
    ['ar 23 liberator'] = { en = 'AR-23 LIBERATOR', zh_cn = 'AR-23 解放者', zh_tw = 'AR-23 解放者' },
    ['ar 23a'] = { en = 'AR-23A LIBERATOR CARBINE', zh_cn = 'AR-23A “解放者”卡宾枪', zh_tw = 'AR-23A 卡賓槍解放者' },
    ['ar 23a liberator carbine'] = { en = 'AR-23A LIBERATOR CARBINE', zh_cn = 'AR-23A “解放者”卡宾枪', zh_tw = 'AR-23A 卡賓槍解放者' },
    ['ar 23c'] = { en = 'AR-23C LIBERATOR CONCUSSIVE', zh_cn = 'AR-23C 震荡“解放者”', zh_tw = 'AR-23C 震盪解放者' },
    ['ar 23c liberator concussive'] = { en = 'AR-23C LIBERATOR CONCUSSIVE', zh_cn = 'AR-23C 震荡“解放者”', zh_tw = 'AR-23C 震盪解放者' },
    ['ar 23l'] = { en = 'AR-23L LIBERATOR LEGACY', zh_cn = 'AR-23L “解放者”传承', zh_tw = 'AR-23L 解放者「榮光」' },
    ['ar 23l liberator legacy'] = { en = 'AR-23L LIBERATOR LEGACY', zh_cn = 'AR-23L “解放者”传承', zh_tw = 'AR-23L 解放者「榮光」' },
    ['ar 23p'] = { en = 'AR-23P LIBERATOR PENETRATOR', zh_cn = 'AR-23P 穿甲“解放者”', zh_tw = 'AR-23P 穿甲解放者' },
    ['ar 23p liberator penetrator'] = { en = 'AR-23P LIBERATOR PENETRATOR', zh_cn = 'AR-23P 穿甲“解放者”', zh_tw = 'AR-23P 穿甲解放者' },
    ['ar 32'] = { en = 'AR-32 PACIFIER', zh_cn = 'AR-32 安抚者', zh_tw = 'AR-32 安撫者' },
    ['ar 32 pacifier'] = { en = 'AR-32 PACIFIER', zh_cn = 'AR-32 安抚者', zh_tw = 'AR-32 安撫者' },
    ['ar 59'] = { en = 'AR-59 SUPPRESSOR', zh_cn = 'AR-59 消音器', zh_tw = 'AR-59 消音器' },
    ['ar 59 suppressor'] = { en = 'AR-59 SUPPRESSOR', zh_cn = 'AR-59 消音器', zh_tw = 'AR-59 消音器' },
    ['ar 61'] = { en = 'AR-61 TENDERIZER', zh_cn = 'AR-61 肉锤', zh_tw = 'AR-61 肉錘' },
    ['ar 61 tenderizer'] = { en = 'AR-61 TENDERIZER', zh_cn = 'AR-61 肉锤', zh_tw = 'AR-61 肉錘' },
    ['ar gl 21 one two'] = { en = 'AR/GL-21 ONE-TWO', zh_cn = 'AR/GL-21 幺二', zh_tw = 'AR/GL-21 雙響' },
    ['arc 12'] = { en = 'ARC-12 BLITZER', zh_cn = 'ARC-12 雷霆', zh_tw = 'ARC-12 閃擊者' },
    ['arc 12 blitzer'] = { en = 'ARC-12 BLITZER', zh_cn = 'ARC-12 雷霆', zh_tw = 'ARC-12 閃擊者' },
    ['arc 3'] = { en = 'ARC-3 ARC THROWER', zh_cn = 'ARC-3 电弧发射器', zh_tw = 'ARC-3 電弧發射器' },
    ['arc 3 arc thrower'] = { en = 'ARC-3 ARC THROWER', zh_cn = 'ARC-3 电弧发射器', zh_tw = 'ARC-3 電弧發射器' },
    ['ax ar 23 guard dog'] = { en = 'AX/AR-23 GUARD DOG', zh_cn = 'AX/AR-23 “护卫犬”', zh_tw = 'AX/AR-23 護衛犬' },
    ['ax arc 3 k 9'] = { en = 'AX/ARC-3 K-9', zh_cn = 'AX/ARC-3 K-9', zh_tw = 'AX/ARC-3 K-9' },
    ['ax flam 75 hot dog'] = { en = 'AX/FLAM-75 HOT DOG', zh_cn = 'AX/FLAM-75 热狗', zh_tw = 'AX/FLAM-75 熱狗' },
    ['ax las 5 rover'] = { en = 'AX/LAS-5 ROVER', zh_cn = 'AX/LAS-5 漫游车', zh_tw = 'AX/LAS-5 漫遊者' },
    ['ax tx 13 dog breath'] = { en = 'AX/TX-13 DOG BREATH', zh_cn = 'AX/TX-13 腐息', zh_tw = 'AX/TX-13 腐氣' },
    ['b 1 supply pack'] = { en = 'B-1 SUPPLY PACK', zh_cn = 'B-1 补给背包', zh_tw = 'B-1 補給背包' },
    ['b 100 portable hellbomb'] = { en = 'B-100 PORTABLE HELLBOMB', zh_cn = 'B-100 便携式地狱火炸弹', zh_tw = 'B-100 可攜式絕地彈' },
    ['b flam 80 cremator'] = { en = 'B/FLAM-80 CREMATOR', zh_cn = 'B/FLAM-80 焚燃者', zh_tw = 'B/FLAM-80 火葬者' },
    ['b md c4 pack'] = { en = 'B/MD C4 PACK', zh_cn = 'B/MD C4 Pack', zh_tw = 'B/MD C4 Pack' },
    ['br 14'] = { en = 'BR-14 ADJUDICATOR', zh_cn = 'BR-14 审判者', zh_tw = 'BR-14 審判者' },
    ['br 14 adjudicator'] = { en = 'BR-14 ADJUDICATOR', zh_cn = 'BR-14 审判者', zh_tw = 'BR-14 審判者' },
    ['call in super destroyer'] = { en = 'CALL IN SUPER DESTROYER', zh_cn = '呼叫超级驱逐舰', zh_tw = '呼叫超級驅逐艦' },
    ['cargo container'] = { en = 'CARGO CONTAINER', zh_cn = '货物集装箱', zh_tw = '貨櫃' },
    ['cb 9'] = { en = 'CB-9 EXPLODING CROSSBOW', zh_cn = 'CB-9 爆燃弩', zh_tw = 'CB-9 猛爆十字弓' },
    ['cb 9 exploding crossbow'] = { en = 'CB-9 EXPLODING CROSSBOW', zh_cn = 'CB-9 爆燃弩', zh_tw = 'CB-9 猛爆十字弓' },
    ['cqc 1'] = { en = 'CQC-1 ONE TRUE FLAG', zh_cn = 'CQC-1 唯一真旗', zh_tw = 'CQC-1 唯一真旗' },
    ['cqc 1 one true flag'] = { en = 'CQC-1 ONE TRUE FLAG', zh_cn = 'CQC-1 唯一真旗', zh_tw = 'CQC-1 唯一真旗' },
    ['cqc 19'] = { en = 'CQC-19 STUN LANCE', zh_cn = 'CQC-19 眩晕长矛', zh_tw = 'CQC-19 暈眩長槍' },
    ['cqc 19 stun lance'] = { en = 'CQC-19 STUN LANCE', zh_cn = 'CQC-19 眩晕长矛', zh_tw = 'CQC-19 暈眩長槍' },
    ['cqc 2'] = { en = 'CQC-2 SABER', zh_cn = 'CQC-2 军刀', zh_tw = 'CQC-2 軍刀' },
    ['cqc 2 saber'] = { en = 'CQC-2 SABER', zh_cn = 'CQC-2 军刀', zh_tw = 'CQC-2 軍刀' },
    ['cqc 20'] = { en = 'CQC-20 BREACHING HAMMER', zh_cn = 'CQC-20 破门锤', zh_tw = 'CQC-20 破門戰錘' },
    ['cqc 20 breaching hammer'] = { en = 'CQC-20 BREACHING HAMMER', zh_cn = 'CQC-20 破门锤', zh_tw = 'CQC-20 破門戰錘' },
    ['cqc 30'] = { en = 'CQC-30 STUN BATON', zh_cn = 'CQC-30 眩晕短棍', zh_tw = 'CQC-30 暈眩棍' },
    ['cqc 30 stun baton'] = { en = 'CQC-30 STUN BATON', zh_cn = 'CQC-30 眩晕短棍', zh_tw = 'CQC-30 暈眩棍' },
    ['cqc 42'] = { en = 'CQC-42 MACHETE', zh_cn = 'CQC-42 砍刀', zh_tw = 'CQC-42 彎刀' },
    ['cqc 42 machete'] = { en = 'CQC-42 MACHETE', zh_cn = 'CQC-42 砍刀', zh_tw = 'CQC-42 彎刀' },
    ['cqc 5'] = { en = 'CQC-5 COMBAT HATCHET', zh_cn = 'CQC-5 战斗短柄斧', zh_tw = 'CQC-5 戰鬥斧' },
    ['cqc 5 combat hatchet'] = { en = 'CQC-5 COMBAT HATCHET', zh_cn = 'CQC-5 战斗短柄斧', zh_tw = 'CQC-5 戰鬥斧' },
    ['cqc 72'] = { en = 'CQC-72 ENTRENCHMENT TOOL', zh_cn = 'CQC-72 堑壕工具', zh_tw = 'CQC-72 掘壕工具' },
    ['cqc 72 entrenchment tool'] = { en = 'CQC-72 ENTRENCHMENT TOOL', zh_cn = 'CQC-72 堑壕工具', zh_tw = 'CQC-72 掘壕工具' },
    ['cqc 73'] = { en = 'CQC-73 ENTRENCHMENT TOOL', zh_cn = 'CQC-73 堑壕工具', zh_tw = 'CQC-73 掘壕工具' },
    ['cqc 73 entrenchment tool'] = { en = 'CQC-73 ENTRENCHMENT TOOL', zh_cn = 'CQC-73 堑壕工具', zh_tw = 'CQC-73 掘壕工具' },
    ['cqc 9'] = { en = 'CQC-9 DEFOLIATION TOOL', zh_cn = 'CQC-9 除叶工具', zh_tw = 'CQC-9 除草器' },
    ['cqc 9 defoliation tool'] = { en = 'CQC-9 DEFOLIATION TOOL', zh_cn = 'CQC-9 除叶工具', zh_tw = 'CQC-9 除草器' },
    ['dark fluid vessel'] = { en = 'DARK FLUID VESSEL', zh_cn = '暗液体容器', zh_tw = '暗流體容器' },
    ['dbs 2'] = { en = 'DBS-2 DOUBLE FREEDOM', zh_cn = 'DBS-2 双重自由', zh_tw = 'DBS-2 雙重自由' },
    ['dbs 2 double freedom'] = { en = 'DBS-2 DOUBLE FREEDOM', zh_cn = 'DBS-2 双重自由', zh_tw = 'DBS-2 雙重自由' },
    ['e at 12 anti tank emplacement'] = { en = 'E/AT-12 ANTI-TANK EMPLACEMENT', zh_cn = 'E/AT-12 反坦克炮台', zh_tw = 'E/AT-12 反坦克炮台' },
    ['e gl 21 grenadier battlement'] = { en = 'E/GL-21 GRENADIER BATTLEMENT', zh_cn = 'E/GL-21 掷弹兵防卫墙', zh_tw = 'E/GL-21 擲彈兵掩體' },
    ['e mg 101 hmg emplacement'] = { en = 'E/MG-101 HMG EMPLACEMENT', zh_cn = 'E/MG-101 重机枪部署支架', zh_tw = 'E/MG-101 重機槍炮台' },
    ['eagle 110mm rocket pods'] = { en = 'EAGLE 110MM ROCKET PODS', zh_cn = '“飞鹰”110MM火箭巢', zh_tw = '飛鷹110mm火箭莢艙' },
    ['eagle 500kg bomb'] = { en = 'EAGLE 500KG BOMB', zh_cn = '“飞鹰”500kg炸弹', zh_tw = '飛鷹500kg炸彈' },
    ['eagle airstrike'] = { en = 'EAGLE AIRSTRIKE', zh_cn = '“飞鹰”空袭', zh_tw = '飛鷹空襲' },
    ['eagle cluster bomb'] = { en = 'EAGLE CLUSTER BOMB', zh_cn = '“飞鹰”集束炸弹', zh_tw = '飛鷹集束炸彈' },
    ['eagle fly by'] = { en = 'EAGLE FLY BY', zh_cn = '飞鹰掠过', zh_tw = '飛鷹掠空秀' },
    ['eagle gas airstrike'] = { en = 'EAGLE GAS AIRSTRIKE', zh_cn = '“飞鹰”毒气空袭', zh_tw = '飛鷹毒氣空襲' },
    ['eagle napalm airstrike'] = { en = 'EAGLE NAPALM AIRSTRIKE', zh_cn = '“飞鹰”凝固汽油弹空袭', zh_tw = '飛鷹凝固汽油彈空襲' },
    ['eagle rearm'] = { en = 'EAGLE REARM', zh_cn = '重新武装“飞鹰”', zh_tw = '飛鷹重新武裝' },
    ['eagle smoke strike'] = { en = 'EAGLE SMOKE STRIKE', zh_cn = '“飞鹰”烟雾攻击', zh_tw = '飛鷹煙霧突襲' },
    ['eagle strafing run'] = { en = 'EAGLE STRAFING RUN', zh_cn = '“飞鹰”机枪扫射', zh_tw = '飛鷹機槍掃射' },
    ['eat 17'] = { en = 'EAT-17 EXPENDABLE ANTI-TANK', zh_cn = 'EAT-17 消耗性反坦克武器', zh_tw = 'EAT-17 反坦克消耗品' },
    ['eat 17 expendable anti tank'] = { en = 'EAT-17 EXPENDABLE ANTI-TANK', zh_cn = 'EAT-17 消耗性反坦克武器', zh_tw = 'EAT-17 反坦克消耗品' },
    ['eat 411'] = { en = 'EAT-411 LEVELLER', zh_cn = 'EAT-411 荡平者', zh_tw = 'EAT-411 夷平者' },
    ['eat 411 leveller'] = { en = 'EAT-411 LEVELLER', zh_cn = 'EAT-411 荡平者', zh_tw = 'EAT-411 夷平者' },
    ['eat 700'] = { en = 'EAT-700 EXPENDABLE NAPALM', zh_cn = 'EAT-700 消耗性凝固汽油弹', zh_tw = 'EAT-700 消耗型凝固汽油彈' },
    ['eat 700 expendable napalm'] = { en = 'EAT-700 EXPENDABLE NAPALM', zh_cn = 'EAT-700 消耗性凝固汽油弹', zh_tw = 'EAT-700 消耗型凝固汽油彈' },
    ['equipment traits'] = { en = 'EQUIPMENT TRAITS', zh_cn = 'Equipment Traits', zh_tw = 'Equipment Traits' },
    ['exo 45 patriot exosuit'] = { en = 'EXO-45 PATRIOT EXOSUIT', zh_cn = 'EXO-45 “爱国者”外骨骼装甲', zh_tw = 'EXO-45 愛國者外骨骼裝甲' },
    ['exo 49 emancipator exosuit'] = { en = 'EXO-49 EMANCIPATOR EXOSUIT', zh_cn = 'EXO-49 “解放者”外骨骼装甲', zh_tw = 'EXO-49 解放者外骨骼裝甲' },
    ['exo 51 lumberer exosuit'] = { en = 'EXO-51 LUMBERER EXOSUIT', zh_cn = 'EXO-51 “伐木者”外骨骼装甲', zh_tw = 'EXO-51 伐木工外骨骼裝甲' },
    ['exo 55 breakthrough exosuit'] = { en = 'EXO-55 BREAKTHROUGH EXOSUIT', zh_cn = 'EXO-55 “突破”外骨骼装甲', zh_tw = 'EXO-55 突破外骨骼裝甲' },
    ['exosuit disambiguation'] = { en = 'EXOSUIT (DISAMBIGUATION)', zh_cn = 'Exosuit (disambiguation)', zh_tw = 'Exosuit (disambiguation)' },
    ['faf 14'] = { en = 'FAF-14 SPEAR', zh_cn = 'FAF-14 飞矛', zh_tw = 'FAF-14 長矛' },
    ['faf 14 spear'] = { en = 'FAF-14 SPEAR', zh_cn = 'FAF-14 飞矛', zh_tw = 'FAF-14 長矛' },
    ['flam 40'] = { en = 'FLAM-40 FLAMETHROWER', zh_cn = 'FLAM-40 火焰喷射器', zh_tw = 'FLAM-40 火焰噴射器' },
    ['flam 40 flamethrower'] = { en = 'FLAM-40 FLAMETHROWER', zh_cn = 'FLAM-40 火焰喷射器', zh_tw = 'FLAM-40 火焰噴射器' },
    ['flam 66'] = { en = 'FLAM-66 TORCHER', zh_cn = 'FLAM-66 火炬手', zh_tw = 'FLAM-66 噴火者' },
    ['flam 66 torcher'] = { en = 'FLAM-66 TORCHER', zh_cn = 'FLAM-66 火炬手', zh_tw = 'FLAM-66 噴火者' },
    ['frv disambiguation'] = { en = 'FRV (DISAMBIGUATION)', zh_cn = 'FRV (disambiguation)', zh_tw = 'FRV (disambiguation)' },
    ['fx 12 shield generator relay'] = { en = 'FX-12 SHIELD GENERATOR RELAY', zh_cn = 'FX-12 防护罩生成中继器', zh_tw = 'FX-12 防護罩生成中繼器' },
    ['g 10'] = { en = 'G-10 INCENDIARY', zh_cn = 'G-10 燃烧弹', zh_tw = 'G-10 燃燒彈' },
    ['g 10 incendiary'] = { en = 'G-10 INCENDIARY', zh_cn = 'G-10 燃烧弹', zh_tw = 'G-10 燃燒彈' },
    ['g 109'] = { en = 'G-109 URCHIN', zh_cn = 'G-109 海胆', zh_tw = 'G-109 海膽' },
    ['g 109 urchin'] = { en = 'G-109 URCHIN', zh_cn = 'G-109 海胆', zh_tw = 'G-109 海膽' },
    ['g 11'] = { en = 'G-11 CALTROPS', zh_cn = 'G-11 铁蒺藜', zh_tw = 'G-11 蒺藜' },
    ['g 11 caltrops'] = { en = 'G-11 CALTROPS', zh_cn = 'G-11 铁蒺藜', zh_tw = 'G-11 蒺藜' },
    ['g 12'] = { en = 'G-12 HIGH EXPLOSIVE', zh_cn = 'G-12 高爆弹', zh_tw = 'G-12 高爆彈' },
    ['g 12 high explosive'] = { en = 'G-12 HIGH EXPLOSIVE', zh_cn = 'G-12 高爆弹', zh_tw = 'G-12 高爆彈' },
    ['g 123'] = { en = 'G-123 THERMITE', zh_cn = 'G-123 铝热弹', zh_tw = 'G-123 鋁熱彈' },
    ['g 123 thermite'] = { en = 'G-123 THERMITE', zh_cn = 'G-123 铝热弹', zh_tw = 'G-123 鋁熱彈' },
    ['g 13'] = { en = 'G-13 INCENDIARY IMPACT', zh_cn = 'G-13 燃烧冲击弹', zh_tw = 'G-13 衝擊燃燒彈' },
    ['g 13 incendiary impact'] = { en = 'G-13 INCENDIARY IMPACT', zh_cn = 'G-13 燃烧冲击弹', zh_tw = 'G-13 衝擊燃燒彈' },
    ['g 142'] = { en = 'G-142 PYROTECH', zh_cn = 'G-142 烟花术', zh_tw = 'G-142 煙火表演' },
    ['g 142 pyrotech'] = { en = 'G-142 PYROTECH', zh_cn = 'G-142 烟花术', zh_tw = 'G-142 煙火表演' },
    ['g 16'] = { en = 'G-16 IMPACT', zh_cn = 'G-16 影响', zh_tw = 'G-16 影響力' },
    ['g 16 impact'] = { en = 'G-16 IMPACT', zh_cn = 'G-16 影响', zh_tw = 'G-16 影響力' },
    ['g 23'] = { en = 'G-23 STUN', zh_cn = 'G-23 眩晕弹', zh_tw = 'G-23 暈眩彈' },
    ['g 23 stun'] = { en = 'G-23 STUN', zh_cn = 'G-23 眩晕弹', zh_tw = 'G-23 暈眩彈' },
    ['g 3'] = { en = 'G-3 SMOKE', zh_cn = 'G-3 烟雾弹', zh_tw = 'G-3 煙霧彈' },
    ['g 3 smoke'] = { en = 'G-3 SMOKE', zh_cn = 'G-3 烟雾弹', zh_tw = 'G-3 煙霧彈' },
    ['g 31'] = { en = 'G-31 ARC', zh_cn = 'G-31 电弧', zh_tw = 'G-31 電弧' },
    ['g 31 arc'] = { en = 'G-31 ARC', zh_cn = 'G-31 电弧', zh_tw = 'G-31 電弧' },
    ['g 4'] = { en = 'G-4 GAS', zh_cn = 'G-4 毒气榴弹', zh_tw = 'G-4 毒氣彈' },
    ['g 4 gas'] = { en = 'G-4 GAS', zh_cn = 'G-4 毒气榴弹', zh_tw = 'G-4 毒氣彈' },
    ['g 40 k melta mine'] = { en = 'G/40-K MELTA MINE', zh_cn = 'G/40-K Melta Mine', zh_tw = 'G/40-K Melta Mine' },
    ['g 48'] = { en = 'G-48 GIGA GRENADE', zh_cn = 'G-48 千兆级榴弹', zh_tw = 'G-48 巨型手榴彈' },
    ['g 48 giga grenade'] = { en = 'G-48 GIGA GRENADE', zh_cn = 'G-48 千兆级榴弹', zh_tw = 'G-48 巨型手榴彈' },
    ['g 50'] = { en = 'G-50 SEEKER', zh_cn = 'G-50 寻踪者', zh_tw = 'G-50 追擊者' },
    ['g 50 seeker'] = { en = 'G-50 SEEKER', zh_cn = 'G-50 寻踪者', zh_tw = 'G-50 追擊者' },
    ['g 6'] = { en = 'G-6 FRAG', zh_cn = 'G-6 破片弹', zh_tw = 'G-6 破片彈' },
    ['g 6 frag'] = { en = 'G-6 FRAG', zh_cn = 'G-6 破片弹', zh_tw = 'G-6 破片彈' },
    ['g 60'] = { en = 'G-60 ANTI-TANK SEEKER', zh_cn = 'G-60 反坦克追踪者', zh_tw = 'G-60 反坦克追擊者' },
    ['g 60 anti tank seeker'] = { en = 'G-60 ANTI-TANK SEEKER', zh_cn = 'G-60 反坦克追踪者', zh_tw = 'G-60 反坦克追擊者' },
    ['g 7'] = { en = 'G-7 PINEAPPLE', zh_cn = 'G-7 菠萝', zh_tw = 'G-7 鳳梨' },
    ['g 7 pineapple'] = { en = 'G-7 PINEAPPLE', zh_cn = 'G-7 菠萝', zh_tw = 'G-7 鳳梨' },
    ['g 8'] = { en = 'G-8 IMMOLATION', zh_cn = 'G-8 焚身', zh_tw = 'G-8 焚毀' },
    ['g 8 immolation'] = { en = 'G-8 IMMOLATION', zh_cn = 'G-8 焚身', zh_tw = 'G-8 焚毀' },
    ['g 89'] = { en = 'G-89 SMOKESCREEN', zh_cn = 'G-89 烟幕', zh_tw = 'G-89 煙幕' },
    ['g 89 smokescreen'] = { en = 'G-89 SMOKESCREEN', zh_cn = 'G-89 烟幕', zh_tw = 'G-89 煙幕' },
    ['g sh 39 shield'] = { en = 'G/SH-39 SHIELD', zh_cn = 'G/SH-39 盾雷', zh_tw = 'G/SH-39 防護罩' },
    ['gl 15'] = { en = 'GL-15 EVICTOR', zh_cn = 'GL-15 驱逐者', zh_tw = 'GL-15 驅離者' },
    ['gl 15 evictor'] = { en = 'GL-15 EVICTOR', zh_cn = 'GL-15 驱逐者', zh_tw = 'GL-15 驅離者' },
    ['gl 21'] = { en = 'GL-21 GRENADE LAUNCHER', zh_cn = 'GL-21 榴弹发射器', zh_tw = 'GL-21 榴彈發射器' },
    ['gl 21 grenade launcher'] = { en = 'GL-21 GRENADE LAUNCHER', zh_cn = 'GL-21 榴弹发射器', zh_tw = 'GL-21 榴彈發射器' },
    ['gl 28'] = { en = 'GL-28 BELT-FED GRENADE LAUNCHER', zh_cn = 'GL-28 弹链式榴弹发射器', zh_tw = 'GL-28 彈鏈式榴彈發射器' },
    ['gl 28 belt fed grenade launcher'] = { en = 'GL-28 BELT-FED GRENADE LAUNCHER', zh_cn = 'GL-28 弹链式榴弹发射器', zh_tw = 'GL-28 彈鏈式榴彈發射器' },
    ['gl 52'] = { en = 'GL-52 DE-ESCALATOR', zh_cn = 'GL-52 缓和使者', zh_tw = 'GL-52 緩和使者' },
    ['gl 52 de escalator'] = { en = 'GL-52 DE-ESCALATOR', zh_cn = 'GL-52 缓和使者', zh_tw = 'GL-52 緩和使者' },
    ['gp 20'] = { en = 'GP-20 ULTIMATUM', zh_cn = 'GP-20 最后通牒', zh_tw = 'GP-20 最後通牒' },
    ['gp 20 ultimatum'] = { en = 'GP-20 ULTIMATUM', zh_cn = 'GP-20 最后通牒', zh_tw = 'GP-20 最後通牒' },
    ['gp 31'] = { en = 'GP-31 GRENADE PISTOL', zh_cn = 'GP-31 榴弹手枪', zh_tw = 'GP-31 榴彈槍' },
    ['gp 31 grenade pistol'] = { en = 'GP-31 GRENADE PISTOL', zh_cn = 'GP-31 榴弹手枪', zh_tw = 'GP-31 榴彈槍' },
    ['gr 8'] = { en = 'GR-8 RECOILLESS RIFLE', zh_cn = 'GR-8 无后坐力炮', zh_tw = 'GR-8 無後座力炮' },
    ['gr 8 recoilless rifle'] = { en = 'GR-8 RECOILLESS RIFLE', zh_cn = 'GR-8 无后坐力炮', zh_tw = 'GR-8 無後座力炮' },
    ['hive breaker drill'] = { en = 'HIVE BREAKER DRILL', zh_cn = '“虫窝破裂者”钻机', zh_tw = '破巢鑽' },
    ['jar 5'] = { en = 'JAR-5 DOMINATOR', zh_cn = 'JAR-5 主宰', zh_tw = 'JAR-5 主導者' },
    ['jar 5 dominator'] = { en = 'JAR-5 DOMINATOR', zh_cn = 'JAR-5 主宰', zh_tw = 'JAR-5 主導者' },
    ['k 2'] = { en = 'K-2 THROWING KNIFE', zh_cn = 'K-2 飞刀', zh_tw = 'K-2 飛刀' },
    ['k 2 throwing knife'] = { en = 'K-2 THROWING KNIFE', zh_cn = 'K-2 飞刀', zh_tw = 'K-2 飛刀' },
    ['las 12'] = { en = 'LAS-12 SAI', zh_cn = 'LAS-12 钗', zh_tw = 'LAS-12 釵' },
    ['las 12 sai'] = { en = 'LAS-12 SAI', zh_cn = 'LAS-12 钗', zh_tw = 'LAS-12 釵' },
    ['las 13'] = { en = 'LAS-13 TRIDENT', zh_cn = 'LAS-13“三叉戟”', zh_tw = 'LAS-13 三叉戟' },
    ['las 13 trident'] = { en = 'LAS-13 TRIDENT', zh_cn = 'LAS-13“三叉戟”', zh_tw = 'LAS-13 三叉戟' },
    ['las 16'] = { en = 'LAS-16 SICKLE', zh_cn = 'LAS-16 镰刀', zh_tw = 'LAS-16 鐮刀' },
    ['las 16 sickle'] = { en = 'LAS-16 SICKLE', zh_cn = 'LAS-16 镰刀', zh_tw = 'LAS-16 鐮刀' },
    ['las 17'] = { en = 'LAS-17 DOUBLE-EDGE SICKLE', zh_cn = 'LAS-17 双刃镰刀', zh_tw = 'LAS-17 雙刃鐮刀' },
    ['las 17 double edge sickle'] = { en = 'LAS-17 DOUBLE-EDGE SICKLE', zh_cn = 'LAS-17 双刃镰刀', zh_tw = 'LAS-17 雙刃鐮刀' },
    ['las 44'] = { en = 'LAS-44 NOVA', zh_cn = 'LAS-44 新星', zh_tw = 'LAS-44 新星' },
    ['las 44 nova'] = { en = 'LAS-44 NOVA', zh_cn = 'LAS-44 新星', zh_tw = 'LAS-44 新星' },
    ['las 5'] = { en = 'LAS-5 SCYTHE', zh_cn = 'LAS-5 长柄镰', zh_tw = 'LAS-5 長柄鐮' },
    ['las 5 scythe'] = { en = 'LAS-5 SCYTHE', zh_cn = 'LAS-5 长柄镰', zh_tw = 'LAS-5 長柄鐮' },
    ['las 58'] = { en = 'LAS-58 TALON', zh_cn = 'LAS-58 猛爪', zh_tw = 'LAS-58 利爪' },
    ['las 58 talon'] = { en = 'LAS-58 TALON', zh_cn = 'LAS-58 猛爪', zh_tw = 'LAS-58 利爪' },
    ['las 7'] = { en = 'LAS-7 DAGGER', zh_cn = 'LAS-7 匕首', zh_tw = 'LAS-7 匕首' },
    ['las 7 dagger'] = { en = 'LAS-7 DAGGER', zh_cn = 'LAS-7 匕首', zh_tw = 'LAS-7 匕首' },
    ['las 98'] = { en = 'LAS-98 LASER CANNON', zh_cn = 'LAS-98 激光大炮', zh_tw = 'LAS-98 雷射大炮' },
    ['las 98 laser cannon'] = { en = 'LAS-98 LASER CANNON', zh_cn = 'LAS-98 激光大炮', zh_tw = 'LAS-98 雷射大炮' },
    ['las 99'] = { en = 'LAS-99 QUASAR CANNON', zh_cn = 'LAS-99 类星体加农炮', zh_tw = 'LAS-99 類星體大砲' },
    ['las 99 quasar cannon'] = { en = 'LAS-99 QUASAR CANNON', zh_cn = 'LAS-99 类星体加农炮', zh_tw = 'LAS-99 類星體大砲' },
    ['lift 182 warp pack'] = { en = 'LIFT-182 WARP PACK', zh_cn = 'LIFT-182 传送背包', zh_tw = 'LIFT-182 傳送背包' },
    ['lift 850 jump pack'] = { en = 'LIFT-850 JUMP PACK', zh_cn = 'LIFT-850 喷射背包', zh_tw = 'LIFT-850 彈跳背包' },
    ['lift 860 hover pack'] = { en = 'LIFT-860 HOVER PACK', zh_cn = 'LIFT-860 悬浮背包', zh_tw = 'LIFT-860 懸浮背包' },
    ['m 1000'] = { en = 'M-1000 MAXIGUN', zh_cn = 'M-1000 重装机枪', zh_tw = 'M-1000 麥西極槍' },
    ['m 1000 maxigun'] = { en = 'M-1000 MAXIGUN', zh_cn = 'M-1000 重装机枪', zh_tw = 'M-1000 麥西極槍' },
    ['m 102 gunner frv'] = { en = 'M-102 GUNNER FRV', zh_cn = 'M-102 炮手快速侦察载具', zh_tw = 'M-102 炮手FRV' },
    ['m 103 supply frv'] = { en = 'M-103 SUPPLY FRV', zh_cn = 'M-103 补给型快速侦察载具', zh_tw = 'M-103 補給FRV' },
    ['m 104 incinerator frv'] = { en = 'M-104 INCINERATOR FRV', zh_cn = 'M-104 炽灼型快速侦察载具', zh_tw = 'M-104 焚燒者FRV' },
    ['m 105'] = { en = 'M-105 STALWART', zh_cn = 'M-105 盟友', zh_tw = 'M-105 盟友' },
    ['m 105 stalwart'] = { en = 'M-105 STALWART', zh_cn = 'M-105 盟友', zh_tw = 'M-105 盟友' },
    ['m6c socom pistol'] = { en = 'M6C/SOCOM PISTOL', zh_cn = 'M6C/SOCOM Pistol', zh_tw = 'M6C/SOCOM Pistol' },
    ['m7s smg'] = { en = 'M7S SMG', zh_cn = 'M7S SMG', zh_tw = 'M7S SMG' },
    ['m90a shotgun'] = { en = 'M90A SHOTGUN', zh_cn = 'M90A Shotgun', zh_tw = 'M90A Shotgun' },
    ['ma5c assault rifle'] = { en = 'MA5C ASSAULT RIFLE', zh_cn = 'MA5C Assault Rifle', zh_tw = 'MA5C Assault Rifle' },
    ['md 17 anti tank mines'] = { en = 'MD-17 ANTI-TANK MINES', zh_cn = 'MD-17 反坦克地雷', zh_tw = 'MD-17 反坦克地雷' },
    ['md 6 anti personnel minefield'] = { en = 'MD-6 ANTI-PERSONNEL MINEFIELD', zh_cn = 'MD-6 反步兵雷区', zh_tw = 'MD-6 反步兵雷區' },
    ['md 8 gas mines'] = { en = 'MD-8 GAS MINES', zh_cn = 'MD-8 毒气地雷', zh_tw = 'MD-8 毒氣地雷' },
    ['md i4 incendiary mines'] = { en = 'MD-I4 INCENDIARY MINES', zh_cn = 'MD-I4 Incendiary Mines', zh_tw = 'MD-I4 Incendiary Mines' },
    ['mg 206'] = { en = 'MG-206 HEAVY MACHINE GUN', zh_cn = 'MG-206 重机枪', zh_tw = 'MG-206 重機槍' },
    ['mg 206 heavy machine gun'] = { en = 'MG-206 HEAVY MACHINE GUN', zh_cn = 'MG-206 重机枪', zh_tw = 'MG-206 重機槍' },
    ['mg 43'] = { en = 'MG-43 MACHINE GUN', zh_cn = 'MG-43 机枪', zh_tw = 'MG-43 機槍' },
    ['mg 43 machine gun'] = { en = 'MG-43 MACHINE GUN', zh_cn = 'MG-43 机枪', zh_tw = 'MG-43 機槍' },
    ['mgx 42'] = { en = 'MGX-42 BULLET STORM', zh_cn = 'MGX-42 子弹风暴', zh_tw = 'MGX-42 子彈風暴' },
    ['mgx 42 bullet storm'] = { en = 'MGX-42 BULLET STORM', zh_cn = 'MGX-42 子弹风暴', zh_tw = 'MGX-42 子彈風暴' },
    ['mls 4x'] = { en = 'MLS-4X COMMANDO', zh_cn = 'MLS-4X 突击兵', zh_tw = 'MLS-4X 突擊兵' },
    ['mls 4x commando'] = { en = 'MLS-4X COMMANDO', zh_cn = 'MLS-4X 突击兵', zh_tw = 'MLS-4X 突擊兵' },
    ['mp 98'] = { en = 'MP-98 KNIGHT', zh_cn = 'MP-98 骑士', zh_tw = 'MP-98 騎士' },
    ['mp 98 knight'] = { en = 'MP-98 KNIGHT', zh_cn = 'MP-98 骑士', zh_tw = 'MP-98 騎士' },
    ['ms 11'] = { en = 'MS-11 SOLO SILO', zh_cn = 'MS-11 单兵导弹发射井', zh_tw = 'MS-11 單發導彈筒' },
    ['ms 11 solo silo'] = { en = 'MS-11 SOLO SILO', zh_cn = 'MS-11 单兵导弹发射井', zh_tw = 'MS-11 單發導彈筒' },
    ['nux 223 hellbomb'] = { en = 'NUX-223 HELLBOMB', zh_cn = 'NUX-223 地狱火炸弹', zh_tw = 'NUX-223 絕地彈' },
    ['orbital 120mm he barrage'] = { en = 'ORBITAL 120MM HE BARRAGE', zh_cn = '轨道120mm高爆弹火力网', zh_tw = '軌道120mm高爆彈彈幕' },
    ['orbital 380mm he barrage'] = { en = 'ORBITAL 380MM HE BARRAGE', zh_cn = '轨道380MM高爆弹火力网', zh_tw = '軌道380mm高爆彈彈幕' },
    ['orbital airburst strike'] = { en = 'ORBITAL AIRBURST STRIKE', zh_cn = '轨道空爆攻击', zh_tw = '軌道空爆打擊' },
    ['orbital confetti'] = { en = 'ORBITAL CONFETTI', zh_cn = '轨道彩纸秀', zh_tw = '軌道彩紙秀' },
    ['orbital ems strike'] = { en = 'ORBITAL EMS STRIKE', zh_cn = '轨道电磁冲击波攻击', zh_tw = '軌道電磁干擾打擊' },
    ['orbital gas strike'] = { en = 'ORBITAL GAS STRIKE', zh_cn = '轨道毒气攻击', zh_tw = '軌道毒氣攻擊' },
    ['orbital gatling barrage'] = { en = 'ORBITAL GATLING BARRAGE', zh_cn = '轨道加特林火力网', zh_tw = '軌道格林機槍彈幕' },
    ['orbital illumination flare'] = { en = 'ORBITAL ILLUMINATION FLARE', zh_cn = '轨道照明弹', zh_tw = '軌道照明彈' },
    ['orbital laser'] = { en = 'ORBITAL LASER', zh_cn = '轨道激光炮', zh_tw = '軌道雷射' },
    ['orbital napalm barrage'] = { en = 'ORBITAL NAPALM BARRAGE', zh_cn = '轨道凝固汽油弹火力网', zh_tw = '軌道汽油彈彈幕' },
    ['orbital precision strike'] = { en = 'ORBITAL PRECISION STRIKE', zh_cn = '轨道精准攻击', zh_tw = '軌道精準攻擊' },
    ['orbital railcannon strike'] = { en = 'ORBITAL RAILCANNON STRIKE', zh_cn = '轨道炮攻击', zh_tw = '軌道電磁炮攻擊' },
    ['orbital smoke strike'] = { en = 'ORBITAL SMOKE STRIKE', zh_cn = '轨道烟雾攻击', zh_tw = '軌道煙霧突襲' },
    ['orbital walking barrage'] = { en = 'ORBITAL WALKING BARRAGE', zh_cn = '轨道游走火力网', zh_tw = '軌道步行者彈幕' },
    ['p 11'] = { en = 'P-11 STIM PISTOL', zh_cn = 'P-11 治疗剂手枪', zh_tw = 'P-11 治療槍' },
    ['p 11 stim pistol'] = { en = 'P-11 STIM PISTOL', zh_cn = 'P-11 治疗剂手枪', zh_tw = 'P-11 治療槍' },
    ['p 113'] = { en = 'P-113 VERDICT', zh_cn = 'P-113 裁决', zh_tw = 'P-113 判官' },
    ['p 113 verdict'] = { en = 'P-113 VERDICT', zh_cn = 'P-113 裁决', zh_tw = 'P-113 判官' },
    ['p 19'] = { en = 'P-19 REDEEMER', zh_cn = 'P-19 救世主', zh_tw = 'P-19 救世主' },
    ['p 19 redeemer'] = { en = 'P-19 REDEEMER', zh_cn = 'P-19 救世主', zh_tw = 'P-19 救世主' },
    ['p 2'] = { en = 'P-2 PEACEMAKER', zh_cn = 'P-2 和平制造者', zh_tw = 'P-2 和平製造者' },
    ['p 2 peacemaker'] = { en = 'P-2 PEACEMAKER', zh_cn = 'P-2 和平制造者', zh_tw = 'P-2 和平製造者' },
    ['p 33'] = { en = 'P-33 MISSILE PISTOL', zh_cn = 'P-33 制导手枪', zh_tw = 'P-33 飛彈手槍' },
    ['p 33 missile pistol'] = { en = 'P-33 MISSILE PISTOL', zh_cn = 'P-33 制导手枪', zh_tw = 'P-33 飛彈手槍' },
    ['p 34'] = { en = 'P-34 BREACHER', zh_cn = 'P-34 爆破者', zh_tw = 'P-34 突破者' },
    ['p 34 breacher'] = { en = 'P-34 BREACHER', zh_cn = 'P-34 爆破者', zh_tw = 'P-34 突破者' },
    ['p 35'] = { en = 'P-35 RE-EDUCATOR', zh_cn = 'P-35 思想改造', zh_tw = 'P-35 思想改造' },
    ['p 35 re educator'] = { en = 'P-35 RE-EDUCATOR', zh_cn = 'P-35 思想改造', zh_tw = 'P-35 思想改造' },
    ['p 4'] = { en = 'P-4 SENATOR', zh_cn = 'P-4 参议员', zh_tw = 'P-4 參議員' },
    ['p 4 senator'] = { en = 'P-4 SENATOR', zh_cn = 'P-4 参议员', zh_tw = 'P-4 參議員' },
    ['p 40 k bolt pistol'] = { en = 'P/40-K BOLT PISTOL', zh_cn = 'P/40-K Bolt Pistol', zh_tw = 'P/40-K Bolt Pistol' },
    ['p 44'] = { en = 'P-44 MIST', zh_cn = 'P-44 迷雾', zh_tw = 'P-44 迷霧' },
    ['p 44 mist'] = { en = 'P-44 MIST', zh_cn = 'P-44 迷雾', zh_tw = 'P-44 迷霧' },
    ['p 69'] = { en = 'P-69 VETO', zh_cn = 'P-69 否决者', zh_tw = 'P-69 否決者' },
    ['p 69 veto'] = { en = 'P-69 VETO', zh_cn = 'P-69 否决者', zh_tw = 'P-69 否決者' },
    ['p 72'] = { en = 'P-72 CRISPER', zh_cn = 'P-72 迅击', zh_tw = 'P-72 火舌' },
    ['p 72 crisper'] = { en = 'P-72 CRISPER', zh_cn = 'P-72 迅击', zh_tw = 'P-72 火舌' },
    ['p 92'] = { en = 'P-92 WARRANT', zh_cn = 'P-92 法令', zh_tw = 'P-92 搜查令' },
    ['p 92 warrant'] = { en = 'P-92 WARRANT', zh_cn = 'P-92 法令', zh_tw = 'P-92 搜查令' },
    ['plas 1'] = { en = 'PLAS-1 SCORCHER', zh_cn = 'PLAS-1 焦土', zh_tw = 'PLAS-1 焦土' },
    ['plas 1 scorcher'] = { en = 'PLAS-1 SCORCHER', zh_cn = 'PLAS-1 焦土', zh_tw = 'PLAS-1 焦土' },
    ['plas 101'] = { en = 'PLAS-101 PURIFIER', zh_cn = 'PLAS-101 净化者', zh_tw = 'PLAS-101 淨化者' },
    ['plas 101 purifier'] = { en = 'PLAS-101 PURIFIER', zh_cn = 'PLAS-101 净化者', zh_tw = 'PLAS-101 淨化者' },
    ['plas 15'] = { en = 'PLAS-15 LOYALIST', zh_cn = 'PLAS-15 忠诚者', zh_tw = 'PLAS-15 忠誠者' },
    ['plas 15 loyalist'] = { en = 'PLAS-15 LOYALIST', zh_cn = 'PLAS-15 忠诚者', zh_tw = 'PLAS-15 忠誠者' },
    ['plas 39'] = { en = 'PLAS-39 ACCELERATOR RIFLE', zh_cn = 'PLAS-39 加速步枪', zh_tw = 'PLAS-39 加速步槍' },
    ['plas 39 accelerator rifle'] = { en = 'PLAS-39 ACCELERATOR RIFLE', zh_cn = 'PLAS-39 加速步枪', zh_tw = 'PLAS-39 加速步槍' },
    ['plas 45'] = { en = 'PLAS-45 EPOCH', zh_cn = 'PLAS-45 纪元', zh_tw = 'PLAS-45 紀元' },
    ['plas 45 epoch'] = { en = 'PLAS-45 EPOCH', zh_cn = 'PLAS-45 纪元', zh_tw = 'PLAS-45 紀元' },
    ['portable comms relay'] = { en = 'PORTABLE COMMS RELAY', zh_cn = '便携式通信中继站', zh_tw = '移動型通訊中繼站' },
    ['prospecting drill'] = { en = 'PROSPECTING DRILL', zh_cn = '勘探钻机', zh_tw = '探勘鑽頭' },
    ['r 2'] = { en = 'R-2 AMENDMENT', zh_cn = 'R-2 修正', zh_tw = 'R-2 修正' },
    ['r 2 amendment'] = { en = 'R-2 AMENDMENT', zh_cn = 'R-2 修正', zh_tw = 'R-2 修正' },
    ['r 2124'] = { en = 'R-2124 CONSTITUTION', zh_cn = 'R-2124 宪法', zh_tw = 'R-2124 憲法' },
    ['r 2124 constitution'] = { en = 'R-2124 CONSTITUTION', zh_cn = 'R-2124 宪法', zh_tw = 'R-2124 憲法' },
    ['r 36'] = { en = 'R-36 ERUPTOR', zh_cn = 'R-36 爆裂铳', zh_tw = 'R-36 噴發者' },
    ['r 36 eruptor'] = { en = 'R-36 ERUPTOR', zh_cn = 'R-36 爆裂铳', zh_tw = 'R-36 噴發者' },
    ['r 4'] = { en = 'R-4 HYENA', zh_cn = 'R-4 鬣狗', zh_tw = 'R-4 土狼' },
    ['r 4 hyena'] = { en = 'R-4 HYENA', zh_cn = 'R-4 鬣狗', zh_tw = 'R-4 土狼' },
    ['r 40'] = { en = 'R-40 SIGHTLINER', zh_cn = 'R-40 视界者', zh_tw = 'R-40 視界者' },
    ['r 40 k hot shot marksman rifle'] = { en = 'R/40-K HOT-SHOT MARKSMAN RIFLE', zh_cn = 'R/40-K Hot-Shot Marksman Rifle', zh_tw = 'R/40-K Hot-Shot Marksman Rifle' },
    ['r 40 sightliner'] = { en = 'R-40 SIGHTLINER', zh_cn = 'R-40 视界者', zh_tw = 'R-40 視界者' },
    ['r 6'] = { en = 'R-6 DEADEYE', zh_cn = 'R-6 鹰眼', zh_tw = 'R-6 鷹眼' },
    ['r 6 deadeye'] = { en = 'R-6 DEADEYE', zh_cn = 'R-6 鹰眼', zh_tw = 'R-6 鷹眼' },
    ['r 63'] = { en = 'R-63 DILIGENCE', zh_cn = 'R-63 勤勉', zh_tw = 'R-63 勤勉' },
    ['r 63 diligence'] = { en = 'R-63 DILIGENCE', zh_cn = 'R-63 勤勉', zh_tw = 'R-63 勤勉' },
    ['r 63cs'] = { en = 'R-63CS DILIGENCE COUNTER SNIPER', zh_cn = 'R-63CS 反狙击“勤勉”', zh_tw = 'R-63CS 反狙擊勤勉' },
    ['r 63cs diligence counter sniper'] = { en = 'R-63CS DILIGENCE COUNTER SNIPER', zh_cn = 'R-63CS 反狙击“勤勉”', zh_tw = 'R-63CS 反狙擊勤勉' },
    ['r 72'] = { en = 'R-72 CENSOR', zh_cn = 'R-72 审查官', zh_tw = 'R-72 審查官' },
    ['r 72 censor'] = { en = 'R-72 CENSOR', zh_cn = 'R-72 审查官', zh_tw = 'R-72 審查官' },
    ['rapid acquisition'] = { en = 'RAPID ACQUISITION', zh_cn = '快速夺取', zh_tw = '快速奪取' },
    ['reinforce'] = { en = 'REINFORCE', zh_cn = '增援', zh_tw = '增援' },
    ['reinforcement pods'] = { en = 'REINFORCEMENT PODS', zh_cn = '增援太空舱', zh_tw = '增援太空艙' },
    ['resupply'] = { en = 'RESUPPLY', zh_cn = '重新补给', zh_tw = '重新補給' },
    ['rl 77'] = { en = 'RL-77 AIRBURST ROCKET LAUNCHER', zh_cn = 'RL-77 空爆火箭弹发射器', zh_tw = 'RL-77 空爆火箭發射器' },
    ['rl 77 airburst rocket launcher'] = { en = 'RL-77 AIRBURST ROCKET LAUNCHER', zh_cn = 'RL-77 空爆火箭弹发射器', zh_tw = 'RL-77 空爆火箭發射器' },
    ['rs 422'] = { en = 'RS-422 RAILGUN', zh_cn = 'RS-422 磁轨炮', zh_tw = 'RS-422 磁軌炮' },
    ['rs 422 railgun'] = { en = 'RS-422 RAILGUN', zh_cn = 'RS-422 磁轨炮', zh_tw = 'RS-422 磁軌炮' },
    ['s 11'] = { en = 'S-11 SPEARGUN', zh_cn = 'S-11 矛枪', zh_tw = 'S-11 矛槍' },
    ['s 11 speargun'] = { en = 'S-11 SPEARGUN', zh_cn = 'S-11 矛枪', zh_tw = 'S-11 矛槍' },
    ['seaf artillery'] = { en = 'SEAF ARTILLERY', zh_cn = '超级地球武装部队大炮', zh_tw = 'SEAF大炮' },
    ['seismic probe'] = { en = 'SEISMIC PROBE', zh_cn = '地震探测仪', zh_tw = '地震探測器' },
    ['seize industrial complex'] = { en = 'SEIZE INDUSTRIAL COMPLEX', zh_cn = '占领工业联合体', zh_tw = '佔領複合工廠' },
    ['sg 20'] = { en = 'SG-20 HALT', zh_cn = 'SG-20 止息', zh_tw = 'SG-20 制止者' },
    ['sg 20 halt'] = { en = 'SG-20 HALT', zh_cn = 'SG-20 止息', zh_tw = 'SG-20 制止者' },
    ['sg 22'] = { en = 'SG-22 BUSHWHACKER', zh_cn = 'SG-22 游击兵', zh_tw = 'SG-22 游擊者' },
    ['sg 22 bushwhacker'] = { en = 'SG-22 BUSHWHACKER', zh_cn = 'SG-22 游击兵', zh_tw = 'SG-22 游擊者' },
    ['sg 225'] = { en = 'SG-225 BREAKER', zh_cn = 'SG-225 破裂者', zh_tw = 'SG-225 破裂者' },
    ['sg 225 breaker'] = { en = 'SG-225 BREAKER', zh_cn = 'SG-225 破裂者', zh_tw = 'SG-225 破裂者' },
    ['sg 225ie'] = { en = 'SG-225IE BREAKER INCENDIARY', zh_cn = 'SG-225IE 高燃“破裂者”', zh_tw = 'SG-225IE 燃燒破裂者' },
    ['sg 225ie breaker incendiary'] = { en = 'SG-225IE BREAKER INCENDIARY', zh_cn = 'SG-225IE 高燃“破裂者”', zh_tw = 'SG-225IE 燃燒破裂者' },
    ['sg 225sp'] = { en = 'SG-225SP BREAKER SPRAY&PRAY', zh_cn = 'SG-225SP 千发百中“破裂者”', zh_tw = 'SG-225SP 掃射破裂者' },
    ['sg 225sp breaker spray pray'] = { en = 'SG-225SP BREAKER SPRAY&PRAY', zh_cn = 'SG-225SP 千发百中“破裂者”', zh_tw = 'SG-225SP 掃射破裂者' },
    ['sg 451'] = { en = 'SG-451 COOKOUT', zh_cn = 'SG-451 野炊', zh_tw = 'SG-451 燎原' },
    ['sg 451 cookout'] = { en = 'SG-451 COOKOUT', zh_cn = 'SG-451 野炊', zh_tw = 'SG-451 燎原' },
    ['sg 8'] = { en = 'SG-8 PUNISHER', zh_cn = 'SG-8 制裁者', zh_tw = 'SG-8 制裁者' },
    ['sg 8 punisher'] = { en = 'SG-8 PUNISHER', zh_cn = 'SG-8 制裁者', zh_tw = 'SG-8 制裁者' },
    ['sg 88'] = { en = 'SG-88 BREAK-ACTION SHOTGUN', zh_cn = 'SG-88 中折式霰弹枪', zh_tw = 'SG-88 中折式散彈槍' },
    ['sg 88 break action shotgun'] = { en = 'SG-88 BREAK-ACTION SHOTGUN', zh_cn = 'SG-88 中折式霰弹枪', zh_tw = 'SG-88 中折式散彈槍' },
    ['sg 8p'] = { en = 'SG-8P PUNISHER PLASMA', zh_cn = 'SG-8P 等离子“制裁者”', zh_tw = 'SG-8P 電漿制裁者' },
    ['sg 8p punisher plasma'] = { en = 'SG-8P PUNISHER PLASMA', zh_cn = 'SG-8P 等离子“制裁者”', zh_tw = 'SG-8P 電漿制裁者' },
    ['sg 8s'] = { en = 'SG-8S SLUGGER', zh_cn = 'SG-8S 重炮手', zh_tw = 'SG-8S 制裁者散彈槍' },
    ['sg 8s slugger'] = { en = 'SG-8S SLUGGER', zh_cn = 'SG-8S 重炮手', zh_tw = 'SG-8S 制裁者散彈槍' },
    ['sg 97'] = { en = 'SG-97 SWEEPER', zh_cn = 'SG-97 扫荡者', zh_tw = 'SG-97 掃蕩者' },
    ['sg 97 sweeper'] = { en = 'SG-97 SWEEPER', zh_cn = 'SG-97 扫荡者', zh_tw = 'SG-97 掃蕩者' },
    ['sh 20 ballistic shield backpack'] = { en = 'SH-20 BALLISTIC SHIELD BACKPACK', zh_cn = 'SH-20 防弹护盾背包', zh_tw = 'SH-20 彈道防護罩背包' },
    ['sh 32 shield generator pack'] = { en = 'SH-32 SHIELD GENERATOR PACK', zh_cn = 'SH-32 防护罩生成包', zh_tw = 'SH-32 防護罩生成背包' },
    ['sh 51 directional shield'] = { en = 'SH-51 DIRECTIONAL SHIELD', zh_cn = 'SH-51 定向护盾', zh_tw = 'SH-51 定向護盾' },
    ['smg 203'] = { en = 'SMG-203 GALLANT', zh_cn = 'SMG-203 英勇无畏', zh_tw = 'SMG-203 英勇' },
    ['smg 203 gallant'] = { en = 'SMG-203 GALLANT', zh_cn = 'SMG-203 英勇无畏', zh_tw = 'SMG-203 英勇' },
    ['smg 32'] = { en = 'SMG-32 REPRIMAND', zh_cn = 'SMG-32 训斥', zh_tw = 'SMG-32 懲戒' },
    ['smg 32 reprimand'] = { en = 'SMG-32 REPRIMAND', zh_cn = 'SMG-32 训斥', zh_tw = 'SMG-32 懲戒' },
    ['smg 37'] = { en = 'SMG-37 DEFENDER', zh_cn = 'SMG-37 防卫者', zh_tw = 'SMG-37 防衛者' },
    ['smg 37 defender'] = { en = 'SMG-37 DEFENDER', zh_cn = 'SMG-37 防卫者', zh_tw = 'SMG-37 防衛者' },
    ['smg 72'] = { en = 'SMG-72 PUMMELER', zh_cn = 'SMG-72 暴击斗士', zh_tw = 'SMG-72 猛擊者' },
    ['smg 72 pummeler'] = { en = 'SMG-72 PUMMELER', zh_cn = 'SMG-72 暴击斗士', zh_tw = 'SMG-72 猛擊者' },
    ['smg flam 34 stoker'] = { en = 'SMG/FLAM-34 STOKER', zh_cn = 'SMG/FLAM-34 司炉者', zh_tw = 'SMG/FLAM-34 爆燃者' },
    ['sos beacon'] = { en = 'SOS BEACON', zh_cn = 'S.O.S.求救信标', zh_tw = 'SoS信標' },
    ['spread democracy'] = { en = 'SPREAD DEMOCRACY', zh_cn = '传播民主', zh_tw = '傳播民主' },
    ['sssd delivery'] = { en = 'SSSD DELIVERY', zh_cn = '运送超级固态硬盘', zh_tw = 'SSSD傳遞' },
    ['sta 11'] = { en = 'STA-11 SMG', zh_cn = 'StA-11 冲锋枪', zh_tw = 'StA-11 衝鋒槍' },
    ['sta 11 smg'] = { en = 'STA-11 SMG', zh_cn = 'StA-11 冲锋枪', zh_tw = 'StA-11 衝鋒槍' },
    ['sta 52'] = { en = 'STA-52 ASSAULT RIFLE', zh_cn = 'StA-52 突击步枪', zh_tw = 'StA-52 突擊步槍' },
    ['sta 52 assault rifle'] = { en = 'STA-52 ASSAULT RIFLE', zh_cn = 'StA-52 突击步枪', zh_tw = 'StA-52 突擊步槍' },
    ['sta x3 w a s p launcher'] = { en = 'STA-X3 W.A.S.P. LAUNCHER', zh_cn = 'StA-X3 W.A.S.P. Launcher', zh_tw = 'StA-X3 W.A.S.P. Launcher' },
    ['super earth flag'] = { en = 'SUPER EARTH FLAG', zh_cn = '超级地球旗帜', zh_tw = '超級地球旗' },
    ['tactical video camera'] = { en = 'TACTICAL VIDEO CAMERA', zh_cn = '战术摄像机', zh_tw = '戰術攝影機' },
    ['td 110 maelstrom'] = { en = 'TD-110 MAELSTROM', zh_cn = 'TD-110 风暴漩涡', zh_tw = 'TD-110 風暴渦旋' },
    ['td 220 bastion mk xvi'] = { en = 'TD-220 BASTION MK XVI', zh_cn = 'TD-220 堡垒MK XVI', zh_tw = 'TD-220 堡壘MK XVI' },
    ['tectonic drill'] = { en = 'TECTONIC DRILL', zh_cn = '地壳钻机', zh_tw = '地殼鑽頭' },
    ['ted 63'] = { en = 'TED-63 DYNAMITE', zh_cn = 'TED-63 炸药', zh_tw = 'TED-63 炸藥' },
    ['ted 63 dynamite'] = { en = 'TED-63 DYNAMITE', zh_cn = 'TED-63 炸药', zh_tw = 'TED-63 炸藥' },
    ['tm 1'] = { en = 'TM-1 LURE MINE', zh_cn = 'TM-1 诱饵地雷', zh_tw = 'TM-1 誘餌地雷' },
    ['tm 1 lure mine'] = { en = 'TM-1 LURE MINE', zh_cn = 'TM-1 诱饵地雷', zh_tw = 'TM-1 誘餌地雷' },
    ['tx 41'] = { en = 'TX-41 STERILIZER', zh_cn = 'TX-41 灭菌器', zh_tw = 'TX-41 滅菌者' },
    ['tx 41 sterilizer'] = { en = 'TX-41 STERILIZER', zh_cn = 'TX-41 灭菌器', zh_tw = 'TX-41 滅菌者' },
    ['upload data'] = { en = 'UPLOAD DATA', zh_cn = '上传数据', zh_tw = '上傳資料' },
    ['vg 70'] = { en = 'VG-70 VARIABLE', zh_cn = 'VG-70 变数', zh_tw = 'VG-70 變數' },
    ['vg 70 variable'] = { en = 'VG-70 VARIABLE', zh_cn = 'VG-70 变数', zh_tw = 'VG-70 變數' },
}

local WEAPON_FP = {
    ['100:4'] = 'tx 41 sterilizer',
    ['10:50'] = 'ac 8 autocannon',
    ['12:90'] = 'p 69 veto',
    ['1:1'] = 'gp 20 ultimatum',
    ['1:10'] = 'cqc 20 breaching hammer',
    ['1:12'] = 's 11 speargun',
    ['1:20'] = 'rs 422 railgun',
    ['1:3'] = 'p 33 missile pistol',
    ['1:313'] = 'p 34 breacher',
    ['1:4'] = 'faf 14 spear',
    ['1:5'] = 'rl 77 airburst rocket launcher',
    ['1:6'] = 'b md c4 pack',
    ['3:30'] = 'sg 22 bushwhacker',
    ['4:32'] = 'gl 15 evictor',
    ['5:100'] = 'r 2124 constitution',
    ['6:24'] = 'p 11 stim pistol',
    ['6:40'] = 'p 4 senator',
    ['8:60'] = 'r 6 deadeye',
    ['primary:10'] = 'r 40 sightliner',
    ['primary:100'] = 'flam 66 torcher',
    ['primary:12'] = 'r 40 k hot shot marksman rifle',
    ['primary:16:7'] = 'sg 225 breaker',
    ['primary:2'] = 'dbs 2 double freedom',
    ['primary:25'] = 'r 63 diligence',
    ['primary:26'] = 'sg 225ie breaker incendiary',
    ['primary:32'] = 'ma5c assault rifle',
    ['primary:35'] = 'ar 61 tenderizer',
    ['primary:4'] = 'gl 15 evictor',
    ['primary:40'] = 'ar 32 pacifier',
    ['primary:45'] = 'ar 23 liberator',
    ['primary:48'] = 'm7s smg',
    ['primary:49'] = 'vg 70 variable',
    ['primary:4:32'] = 'gl 15 evictor',
    ['primary:50'] = 'mp 98 knight',
    ['primary:56'] = 'sta 52 assault rifle',
    ['primary:5:100'] = 'r 2124 constitution',
    ['primary:6'] = 'm90a shotgun',
    ['primary:60'] = 'ar 23c liberator concussive',
    ['primary:7'] = 'sg 97 sweeper',
    ['primary:8:60'] = 'r 6 deadeye',
    ['primary:9'] = 'plas 39 accelerator rifle',
    ['secondary:1'] = 'gp 20 ultimatum',
    ['secondary:10'] = 'p 113 verdict',
    ['secondary:12'] = 'm6c socom pistol',
    ['secondary:12:90'] = 'p 69 veto',
    ['secondary:13'] = 'p 92 warrant',
    ['secondary:15'] = 'p 2 peacemaker',
    ['secondary:1:1'] = 'gp 20 ultimatum',
    ['secondary:1:3'] = 'p 33 missile pistol',
    ['secondary:1:313'] = 'p 34 breacher',
    ['secondary:1:6'] = 'gp 31 grenade pistol',
    ['secondary:25'] = 'p 44 mist',
    ['secondary:3'] = 'sg 22 bushwhacker',
    ['secondary:31'] = 'p 19 redeemer',
    ['secondary:3:30'] = 'sg 22 bushwhacker',
    ['secondary:50'] = 'p 72 crisper',
    ['secondary:6'] = 'p 4 senator',
    ['secondary:6:24'] = 'p 11 stim pistol',
    ['secondary:6:40'] = 'p 4 senator',
    ['secondary:7'] = 'las 58 talon',
    ['secondary:8'] = 'cqc 19 stun lance',
    ['support:1'] = 'gr 8 recoilless rifle',
    ['support:10'] = 'ac 8 autocannon',
    ['support:100'] = 'mg 206 heavy machine gun',
    ['support:1000'] = 'm 1000 maxigun',
    ['support:100:4'] = 'tx 41 sterilizer',
    ['support:10:50'] = 'ac 8 autocannon',
    ['support:12'] = 'las 98 laser cannon',
    ['support:120'] = 'gl 28 belt fed grenade launcher',
    ['support:150'] = 'flam 40 flamethrower',
    ['support:175'] = 'mg 43 machine gun',
    ['support:1:10'] = 'cqc 20 breaching hammer',
    ['support:1:12'] = 's 11 speargun',
    ['support:1:20'] = 'rs 422 railgun',
    ['support:1:4'] = 'faf 14 spear',
    ['support:1:5'] = 'rl 77 airburst rocket launcher',
    ['support:1:6'] = 'b md c4 pack',
    ['support:2'] = 'sg 88 break action shotgun',
    ['support:250'] = 'm 105 stalwart',
    ['support:3'] = '40 k meltagun',
    ['support:300'] = 'mgx 42 bullet storm',
    ['support:4'] = 'mls 4x commando',
    ['support:5'] = 'amw 20 apex',
    ['support:500'] = 'b flam 80 cremator',
    ['support:6'] = 'gl 52 de escalator',
    ['support:6:40'] = 'gl 52 de escalator',
    ['support:7'] = 'apw 1 anti materiel rifle',
    ['throwable:2'] = 'g 48 giga grenade',
    ['throwable:20'] = 'k 2 throwing knife',
    ['throwable:3'] = 'g 123 thermite',
    ['throwable:4'] = 'g 4 gas',
    ['throwable:5'] = 'g 10 incendiary',
    ['throwable:6'] = 'g 142 pyrotech',
}

local ENEMIES = {
    { pat = 'jet brigade hulk scorcher', tier = 'elite', en = 'JET BRIGADE HULK SCORCHER', zh_cn = '喷气旅巨型纵火者', zh_tw = '噴氣旅巨型縱火者' },
    { pat = 'conflagration devastator', tier = 'elite', en = 'CONFLAGRATION DEVASTATOR', zh_cn = '烈火蹂躏者', zh_tw = '烈火破壞者' },
    { pat = 'incendiary mg devastator', tier = 'elite', en = 'INCENDIARY MG DEVASTATOR', zh_cn = '燃烧机枪蹂躏者', zh_tw = '燃燒機槍破壞者' },
    { pat = 'incendiary rocket raider', tier = 'normal', en = 'INCENDIARY ROCKET RAIDER', zh_cn = '燃烧火箭掠夺者', zh_tw = '燃燒火箭掠奪者' },
    { pat = 'jet brigade hulk bruiser', tier = 'elite', en = 'JET BRIGADE HULK BRUISER', zh_cn = '喷气旅巨型碾压者', zh_tw = '噴氣旅巨型殲滅者' },
    { pat = 'reinforced scout strider', tier = 'elite', en = 'REINFORCED SCOUT STRIDER', zh_cn = '强化侦察纵步者', zh_tw = '強化偵察闊步者' },
    { pat = 'jet brigade devastator', tier = 'elite', en = 'JET BRIGADE DEVASTATOR', zh_cn = '喷气旅蹂躏者', zh_tw = '噴氣旅破壞者' },
    { pat = 'spore burst bile titan', tier = 'heavy', en = 'SPORE BURST BILE TITAN', zh_cn = '孢爆吐酸泰坦', zh_tw = '孢爆闊步蟲' },
    { pat = 'jet brigade commissar', tier = 'normal', en = 'JET BRIGADE COMMISSAR', zh_cn = '喷气旅机械统帅', zh_tw = '噴射隊統帥' },
    { pat = 'jet brigade mg raider', tier = 'normal', en = 'JET BRIGADE MG RAIDER', zh_cn = '喷气旅机枪掠夺者', zh_tw = '噴氣旅機槍掠奪者' },
    { pat = 'spore burst scavenger', tier = 'normal', en = 'SPORE BURST SCAVENGER', zh_cn = '孢裂食腐虫', zh_tw = '孢裂清掃蟲' },
    { pat = 'jet brigade trooper', tier = 'normal', en = 'JET BRIGADE TROOPER', zh_cn = '喷气旅装甲兵', zh_tw = '噴射隊騎兵' },
    { pat = 'spore burst warrior', tier = 'normal', en = 'SPORE BURST WARRIOR', zh_cn = '孢裂武斗虫', zh_tw = '孢裂武鬥蟲' },
    { pat = 'spore burst hunter', tier = 'normal', en = 'SPORE BURST HUNTER', zh_cn = '孢裂追猎虫', zh_tw = '孢裂狩獵蟲' },
    { pat = 'crescent overseer', tier = 'elite', en = 'CRESCENT OVERSEER', zh_cn = '新月监视者', zh_tw = '新月監督者' },
    { pat = 'elevated overseer', tier = 'elite', en = 'ELEVATED OVERSEER', zh_cn = '崇高监视者', zh_tw = '高級監督者' },
    { pat = 'noxious scavenger', tier = 'normal', en = 'NOXIOUS SCAVENGER', zh_cn = '毒瘴食腐虫', zh_tw = '劇毒清掃蟲' },
    { pat = 'rocket devastator', tier = 'elite', en = 'ROCKET DEVASTATOR', zh_cn = '火箭蹂躏者', zh_tw = '火箭炮破壞者' },
    { pat = 'annihilator tank', tier = 'heavy', en = 'ANNIHILATOR TANK', zh_cn = '湮灭坦克', zh_tw = '殲滅者坦克' },
    { pat = 'charger behemoth', tier = 'heavy', en = 'CHARGER BEHEMOTH', zh_cn = '巨兽级强袭虫', zh_tw = '巨型衝鋒蟲' },
    { pat = 'heavy devastator', tier = 'elite', en = 'HEAVY DEVASTATOR', zh_cn = '重型蹂躏者', zh_tw = '重型破壞者' },
    { pat = 'hulk obliterator', tier = 'elite', en = 'HULK OBLITERATOR', zh_cn = '巨型抹杀者', zh_tw = '巨型消滅者' },
    { pat = 'predator stalker', tier = 'elite', en = 'PREDATOR STALKER', zh_cn = '掠食追踪虫', zh_tw = '掠食者跟蹤蟲' },
    { pat = 'alpha commander', tier = 'elite', en = 'ALPHA COMMANDER', zh_cn = '阿尔法指挥官', zh_tw = '阿爾法蟲族指揮官' },
    { pat = 'brood commander', tier = 'elite', en = 'BROOD COMMANDER', zh_cn = '虫族指挥官', zh_tw = '蟲族指揮官' },
    { pat = 'caustic charger', tier = 'heavy', en = 'CAUSTIC CHARGER', zh_cn = '腐蚀强袭虫', zh_tw = '腐蝕衝鋒蟲' },
    { pat = 'caustic spitter', tier = 'normal', en = 'CAUSTIC SPITTER', zh_cn = '腐蚀吐沫虫', zh_tw = '腐蝕噴濺蟲' },
    { pat = 'caustic warrior', tier = 'normal', en = 'CAUSTIC WARRIOR', zh_cn = '腐蚀武斗虫', zh_tw = '腐蝕武鬥蟲' },
    { pat = 'factory strider', tier = 'heavy', en = 'FACTORY STRIDER', zh_cn = '移动工厂', zh_tw = '移動工廠' },
    { pat = 'hulk firebomber', tier = 'elite', en = 'HULK FIREBOMBER', zh_cn = '巨型烈焰轰炸者', zh_tw = '巨型火焰炸彈兵' },
    { pat = 'predator hunter', tier = 'normal', en = 'PREDATOR HUNTER', zh_cn = '掠食追猎虫', zh_tw = '掠食者狩獵蟲' },
    { pat = 'rupture charger', tier = 'heavy', en = 'RUPTURE CHARGER', zh_cn = '爆裂强袭虫', zh_tw = '裂破衝鋒蟲' },
    { pat = 'rupture warrior', tier = 'normal', en = 'RUPTURE WARRIOR', zh_cn = '爆裂武斗虫', zh_tw = '裂破武鬥蟲' },
    { pat = 'assault raider', tier = 'normal', en = 'ASSAULT RAIDER', zh_cn = '特攻奇袭者', zh_tw = '特攻襲擊者' },
    { pat = 'caustic spewer', tier = 'elite', en = 'CAUSTIC SPEWER', zh_cn = '腐蚀喷涌虫', zh_tw = '腐蝕嘔吐蟲' },
    { pat = 'noxious spewer', tier = 'elite', en = 'NOXIOUS SPEWER', zh_cn = '毒瘴喷涌虫', zh_tw = '劇毒嘔吐蟲' },
    { pat = 'nursing spewer', tier = 'elite', en = 'NURSING SPEWER', zh_cn = '抚育喷涌虫', zh_tw = '噴射蟲' },
    { pat = 'rupture spewer', tier = 'elite', en = 'RUPTURE SPEWER', zh_cn = '爆裂喷涌虫', zh_tw = '裂破嘔吐蟲' },
    { pat = 'vote snatchers', tier = 'normal', en = 'VOTE SNATCHERS', zh_cn = '窃票者', zh_tw = '選票盜賊' },
    { pat = 'alpha warrior', tier = 'normal', en = 'ALPHA WARRIOR', zh_cn = '阿尔法战士虫', zh_tw = '阿爾法戰士蟲' },
    { pat = 'barrager tank', tier = 'heavy', en = 'BARRAGER TANK', zh_cn = '铁幕坦克', zh_tw = '火箭彈幕坦克' },
    { pat = 'hulk scorcher', tier = 'elite', en = 'HULK SCORCHER', zh_cn = '巨型炙炎者', zh_tw = '巨型灼焦者' },
    { pat = 'rocket raider', tier = 'normal', en = 'ROCKET RAIDER', zh_cn = '火箭奇袭者', zh_tw = '火箭襲擊者' },
    { pat = 'scout strider', tier = 'elite', en = 'SCOUT STRIDER', zh_cn = '侦察纵步者', zh_tw = '偵察闊步者' },
    { pat = 'shredder tank', tier = 'heavy', en = 'SHREDDER TANK', zh_cn = '碎裂坦克', zh_tw = '撕裂者坦克' },
    { pat = 'hulk bruiser', tier = 'elite', en = 'HULK BRUISER', zh_cn = '巨型碾压者', zh_tw = '巨型殲滅者' },
    { pat = 'pyro trooper', tier = 'normal', en = 'PYRO TROOPER', zh_cn = '炙焰装甲兵', zh_tw = '焰火騎兵' },
    { pat = 'bile spewer', tier = 'elite', en = 'BILE SPEWER', zh_cn = '吐酸喷吐虫', zh_tw = '吐酸噴吐蟲' },
    { pat = 'dragonroach', tier = 'heavy', en = 'DRAGONROACH', zh_cn = '蟑龙', zh_tw = '龍蟑' },
    { pat = 'war strider', tier = 'elite', en = 'WAR STRIDER', zh_cn = '战争纵步者', zh_tw = '戰爭闊步者' },
    { pat = 'bile titan', tier = 'heavy', en = 'BILE TITAN', zh_cn = '吐酸泰坦', zh_tw = '闊步蟲' },
    { pat = 'devastator', tier = 'elite', en = 'DEVASTATOR', zh_cn = '蹂躏者', zh_tw = '破壞者' },
    { pat = 'gatekeeper', tier = 'normal', en = 'GATEKEEPER', zh_cn = '御门者', zh_tw = '守門者' },
    { pat = 'hive guard', tier = 'elite', en = 'HIVE GUARD', zh_cn = '虫窝护卫', zh_tw = '守穴蟲' },
    { pat = 'vox engine', tier = 'heavy', en = 'VOX ENGINE', zh_cn = '噪轰引擎', zh_tw = '噪轟引擎' },
    { pat = 'berserker', tier = 'elite', en = 'BERSERKER', zh_cn = '狂暴者', zh_tw = '狂暴者' },
    { pat = 'commissar', tier = 'normal', en = 'COMMISSAR', zh_cn = '机械统帅', zh_tw = '統帥' },
    { pat = 'harvester', tier = 'heavy', en = 'HARVESTER', zh_cn = '猎杀器', zh_tw = '收割機' },
    { pat = 'hive lord', tier = 'heavy', en = 'HIVE LORD', zh_cn = '霸王虫', zh_tw = '霸王蟲' },
    { pat = 'leviathan', tier = 'heavy', en = 'LEVIATHAN', zh_cn = '利维坦', zh_tw = '利維坦' },
    { pat = 'mg raider', tier = 'normal', en = 'MG RAIDER', zh_cn = '机枪奇袭者', zh_tw = '機槍襲擊者' },
    { pat = 'scavenger', tier = 'normal', en = 'SCAVENGER', zh_cn = '食腐虫', zh_tw = '清掃蟲' },
    { pat = 'veracitor', tier = 'normal', en = 'VERACITOR', zh_cn = '证真者', zh_tw = '真實者' },
    { pat = 'agitator', tier = 'normal', en = 'AGITATOR', zh_cn = '惑乱者', zh_tw = '煽動者' },
    { pat = 'dropship', tier = 'heavy', en = 'DROPSHIP', zh_cn = '运输舰', zh_tw = '空降艇' },
    { pat = 'fleshmob', tier = 'elite', en = 'FLESHMOB', zh_cn = '肉瘤体', zh_tw = '血肉暴徒' },
    { pat = 'marauder', tier = 'normal', en = 'MARAUDER', zh_cn = '劫掠者', zh_tw = '掠奪者' },
    { pat = 'obtruder', tier = 'normal', en = 'OBTRUDER', zh_cn = '突入者', zh_tw = '攪擾者' },
    { pat = 'overseer', tier = 'elite', en = 'OVERSEER', zh_cn = '监视者', zh_tw = '監督者' },
    { pat = 'shrieker', tier = 'normal', en = 'SHRIEKER', zh_cn = '尖啸虫', zh_tw = '尖叫蟲' },
    { pat = 'stingray', tier = 'elite', en = 'STINGRAY', zh_cn = '刺魟', zh_tw = '魟艦' },
    { pat = 'voteless', tier = 'normal', en = 'VOTELESS', zh_cn = '无票者', zh_tw = '無權者' },
    { pat = 'brawler', tier = 'normal', en = 'BRAWLER', zh_cn = '乱斗者', zh_tw = '鬥士' },
    { pat = 'charger', tier = 'heavy', en = 'CHARGER', zh_cn = '强袭虫', zh_tw = '衝鋒蟲' },
    { pat = 'crusher', tier = 'normal', en = 'CRUSHER', zh_cn = '粉碎者', zh_tw = '粉碎者' },
    { pat = 'gunship', tier = 'heavy', en = 'GUNSHIP', zh_cn = '炮舰', zh_tw = '武裝直升機' },
    { pat = 'impaler', tier = 'heavy', en = 'IMPALER', zh_cn = '穿刺虫', zh_tw = '穿刺蟲' },
    { pat = 'pouncer', tier = 'normal', en = 'POUNCER', zh_cn = '猛扑虫', zh_tw = '食腐蟲' },
    { pat = 'radical', tier = 'normal', en = 'RADICAL', zh_cn = '激进先锋', zh_tw = '激進份子' },
    { pat = 'stalker', tier = 'elite', en = 'STALKER', zh_cn = '追踪虫', zh_tw = '跟蹤蟲' },
    { pat = 'strider', tier = 'elite', en = 'STRIDER', zh_cn = '步行者', zh_tw = '闊步者' },
    { pat = 'trooper', tier = 'normal', en = 'TROOPER', zh_cn = '装甲兵', zh_tw = '騎兵' },
    { pat = 'warrior', tier = 'normal', en = 'WARRIOR', zh_cn = '武斗虫', zh_tw = '武鬥蟲' },
    { pat = 'watcher', tier = 'normal', en = 'WATCHER', zh_cn = '守望者', zh_tw = '看守者' },
    { pat = 'hunter', tier = 'normal', en = 'HUNTER', zh_cn = '追猎虫', zh_tw = '狩獵蟲' },
    { pat = 'spewer', tier = 'elite', en = 'BILE SPEWER', zh_cn = '吐酸喷吐虫', zh_tw = '吐酸噴吐蟲' },
    { pat = 'wretch', tier = 'normal', en = 'WRETCH', zh_cn = '悲怜体', zh_tw = '哀惡者' },
    { pat = 'gazer', tier = 'normal', en = 'GAZER', zh_cn = '凝视者', zh_tw = '凝視者' },
    { pat = 'hulk', tier = 'elite', en = 'HULK', zh_cn = '巨型者', zh_tw = '巨型者' },
    { pat = 'tank', tier = 'heavy', en = 'TANK', zh_cn = '坦克', zh_tw = '坦克' },
}


WEAPONS['las 22 shear'] = { en = 'LAS-22 SHEAR', zh_cn = 'LAS-22 切变', zh_tw = 'LAS-22 雷射剪' }
WEAPONS['g4 gas'] = WEAPONS['g 4 gas']
WEAPONS['g10 incendiary'] = WEAPONS['g 10 incendiary']
WEAPONS['g13 incendiary impact'] = WEAPONS['g 13 incendiary impact']
WEAPONS['md8 gas mines'] = WEAPONS['md 8 gas mines']
WEAPONS['mdi4 incendiary mines'] = WEAPONS['md i4 incendiary mines']
WEAPONS['agm17 gas mortar sentry'] = WEAPONS['a gm 17 gas mortar sentry']
WEAPONS['a las 98'] = WEAPONS['a las 98 laser sentry']
WEAPONS['a las 98 laser cannon sentry'] = WEAPONS['a las 98 laser sentry']
WEAPONS['las 98 laser sentry'] = WEAPONS['a las 98 laser sentry']
WEAPONS['alas98'] = WEAPONS['a las 98 laser sentry']
WEAPONS['alas98 laser sentry'] = WEAPONS['a las 98 laser sentry']
WEAPONS['laser sentry'] = WEAPONS['a las 98 laser sentry']
WEAPONS['sentry laser'] = WEAPONS['a las 98 laser sentry']
WEAPONS['turret laser'] = WEAPONS['a las 98 laser sentry']
WEAPONS['laser cannon turret'] = WEAPONS['a las 98 laser sentry']
WEAPONS['sentry mg'] = WEAPONS['a mg 43 machine gun sentry']
WEAPONS['turret mg'] = WEAPONS['a mg 43 machine gun sentry']
WEAPONS['sentry machine gun'] = WEAPONS['a mg 43 machine gun sentry']
WEAPONS['turret machine gun'] = WEAPONS['a mg 43 machine gun sentry']
WEAPONS['machine gun sentry'] = WEAPONS['a mg 43 machine gun sentry']
WEAPONS['sentry gatling'] = WEAPONS['a g 16 gatling sentry']
WEAPONS['turret gatling'] = WEAPONS['a g 16 gatling sentry']
WEAPONS['gatling sentry'] = WEAPONS['a g 16 gatling sentry']
WEAPONS['sentry autocannon'] = WEAPONS['a ac 8 autocannon sentry']
WEAPONS['turret autocannon'] = WEAPONS['a ac 8 autocannon sentry']
WEAPONS['autocannon sentry'] = WEAPONS['a ac 8 autocannon sentry']
WEAPONS['sentry rocket'] = WEAPONS['a mls 4x rocket sentry']
WEAPONS['turret rocket'] = WEAPONS['a mls 4x rocket sentry']
WEAPONS['rocket sentry'] = WEAPONS['a mls 4x rocket sentry']
WEAPONS['sentry mortar'] = WEAPONS['a m 12 mortar sentry']
WEAPONS['turret mortar'] = WEAPONS['a m 12 mortar sentry']
WEAPONS['mortar sentry'] = WEAPONS['a m 12 mortar sentry']
WEAPONS['sentry ems mortar'] = WEAPONS['a m 23 ems mortar sentry']
WEAPONS['turret ems mortar'] = WEAPONS['a m 23 ems mortar sentry']
WEAPONS['ems mortar sentry'] = WEAPONS['a m 23 ems mortar sentry']
WEAPONS['sentry flame'] = WEAPONS['a flam 40 flame sentry']
WEAPONS['turret flame'] = WEAPONS['a flam 40 flame sentry']
WEAPONS['flame sentry'] = WEAPONS['a flam 40 flame sentry']
WEAPONS['sentry gas mortar'] = WEAPONS['a gm 17 gas mortar sentry']
WEAPONS['turret gas mortar'] = WEAPONS['a gm 17 gas mortar sentry']
WEAPONS['gas mortar sentry'] = WEAPONS['a gm 17 gas mortar sentry']
WEAPONS['tesla tower'] = WEAPONS['a arc 3 tesla tower']
WEAPONS['hmg emplacement'] = WEAPONS['e mg 101 hmg emplacement']
WEAPONS['anti tank emplacement'] = WEAPONS['e at 12 anti tank emplacement']
WEAPONS['grenadier battlement'] = WEAPONS['e gl 21 grenadier battlement']
WEAPONS['a ac 8'] = WEAPONS['a ac 8 autocannon sentry']
WEAPONS['a arc 3'] = WEAPONS['a arc 3 tesla tower']
WEAPONS['a flam 40'] = WEAPONS['a flam 40 flame sentry']
WEAPONS['a g 16'] = WEAPONS['a g 16 gatling sentry']
WEAPONS['a gm 17'] = WEAPONS['a gm 17 gas mortar sentry']
WEAPONS['a m 12'] = WEAPONS['a m 12 mortar sentry']
WEAPONS['a m 23'] = WEAPONS['a m 23 ems mortar sentry']
WEAPONS['a mg 43'] = WEAPONS['a mg 43 machine gun sentry']
WEAPONS['a mls 4x'] = WEAPONS['a mls 4x rocket sentry']
WEAPONS['ax las 5'] = WEAPONS['ax las 5 rover']
WEAPONS['ax arc 3'] = WEAPONS['ax arc 3 k 9']
WEAPONS['e at 12'] = WEAPONS['e at 12 anti tank emplacement']
WEAPONS['e mg 101'] = WEAPONS['e mg 101 hmg emplacement']
WEAPONS['eat700 expendable napalm'] = WEAPONS['eat 700 expendable napalm']
WEAPONS['canister'] = { en = 'EXPLOSIVE BARREL', zh_cn = '爆炸桶', zh_tw = '爆炸桶' }
WEAPONS['habs barrel fuel'] = WEAPONS['canister']
WEAPONS['barrel fuel'] = WEAPONS['canister']
WEAPONS['explosive barrel'] = WEAPONS['canister']
WEAPONS['explosive gas chimney'] = { en = 'GAS VENT', zh_cn = '毒气喷口', zh_tw = '毒氣噴口' }
WEAPONS['hellbomb'] = { en = 'HELLBOMB', zh_cn = '地狱火炸弹', zh_tw = '絕地彈' }
-- Exosuit & Tank internal entity/explosion aliases
WEAPONS['exosuit'] = { en = 'EXOSUIT', zh_cn = '外骨骼装甲', zh_tw = '外骨骼裝甲' }
WEAPONS['combat walker'] = WEAPONS['exosuit']
WEAPONS['combat walker shield'] = WEAPONS['exosuit']
WEAPONS['combat walker breacher'] = WEAPONS['exosuit']
WEAPONS['combat walker obsidian'] = WEAPONS['exo 49 emancipator exosuit']
WEAPONS['combat walker turret'] = WEAPONS['exo 45 patriot exosuit']
WEAPONS['combat walker missle launcher'] = WEAPONS['exo 45 patriot exosuit']
WEAPONS['combat walker missile launcher'] = WEAPONS['exo 45 patriot exosuit']
WEAPONS['exo45 patriot exosuit'] = WEAPONS['exo 45 patriot exosuit']
WEAPONS['exo45 patriot exosuit slot 0'] = WEAPONS['exo 45 patriot exosuit']
WEAPONS['dropoff combat walker'] = WEAPONS['exo 45 patriot exosuit']
WEAPONS['dropoff combat walker presidentreward'] = WEAPONS['exo 45 patriot exosuit']
WEAPONS['dropoff combat walker patriot'] = WEAPONS['exo 45 patriot exosuit']
WEAPONS['combat walker autocannon left'] = WEAPONS['exo 49 emancipator exosuit']
WEAPONS['combat walker autocannon right'] = WEAPONS['exo 49 emancipator exosuit']
WEAPONS['exo49 emancipator exosuit'] = WEAPONS['exo 49 emancipator exosuit']
WEAPONS['exo49 emancipator exosuit attach turret l'] = WEAPONS['exo 49 emancipator exosuit']
WEAPONS['exo49 emancipator exosuit attach turret r'] = WEAPONS['exo 49 emancipator exosuit']
WEAPONS['dropoff combat walker autocannon'] = WEAPONS['exo 49 emancipator exosuit']
WEAPONS['dropoff combat walker emancipator'] = WEAPONS['exo 49 emancipator exosuit']
WEAPONS['combat walker lumberer'] = WEAPONS['exo 51 lumberer exosuit']
WEAPONS['combat walker flamethrower'] = WEAPONS['exo 51 lumberer exosuit']
WEAPONS['combat walker anti tank cannon'] = WEAPONS['exo 51 lumberer exosuit']
WEAPONS['dropoff combat walkerlumberer'] = WEAPONS['exo 51 lumberer exosuit']
WEAPONS['dropoff combat walker lumberer'] = WEAPONS['exo 51 lumberer exosuit']
WEAPONS['combat walker flak cannon'] = WEAPONS['exo 55 breakthrough exosuit']
WEAPONS['dropoff combat walker breacher'] = WEAPONS['exo 55 breakthrough exosuit']
WEAPONS['tank'] = WEAPONS['td 220 bastion mk xvi']
WEAPONS['td220'] = WEAPONS['td 220 bastion mk xvi']
WEAPONS['td220 bastion'] = WEAPONS['td 220 bastion mk xvi']
WEAPONS['td220 bastion mk xvi'] = WEAPONS['td 220 bastion mk xvi']
WEAPONS['bastion'] = WEAPONS['td 220 bastion mk xvi']
WEAPONS['bastion mk xvi'] = WEAPONS['td 220 bastion mk xvi']
WEAPONS['bastion mk xvi heavy cannon'] = WEAPONS['td 220 bastion mk xvi']
WEAPONS['bastion mk xvi hmg'] = WEAPONS['td 220 bastion mk xvi']
WEAPONS['td220 bastion mk xvi attach tank gun'] = WEAPONS['td 220 bastion mk xvi']
WEAPONS['oilrig tank'] = WEAPONS['td 220 bastion mk xvi']
WEAPONS['tank storm'] = WEAPONS['td 110 maelstrom']
WEAPONS['td110'] = WEAPONS['td 110 maelstrom']
WEAPONS['td110 maelstrom'] = WEAPONS['td 110 maelstrom']
WEAPONS['td110 maelstrom slot 2'] = WEAPONS['td 110 maelstrom']
WEAPONS['maelstrom'] = WEAPONS['td 110 maelstrom']
WEAPONS['td110 maelstrom slot 3'] = WEAPONS['td 110 maelstrom']
WEAPONS['td110 maelstrom slot 3 fired explosive 40'] = WEAPONS['td 110 maelstrom']
WEAPONS['td110 maelstrom slot 3 fired ability'] = WEAPONS['td 110 maelstrom']
WEAPONS['lav autocannon'] = WEAPONS['td 110 maelstrom']
WEAPONS['m 102 fast recon vehicle'] = WEAPONS['m 102 gunner frv']

WEAPONS['ar 23l liberator legacy'] = { en = 'AR-23L LIBERATOR LEGACY', zh_cn = 'AR-23L 解放者传承', zh_tw = 'AR-23L 解放者傳承' }
WEAPONS['ar 23l'] = WEAPONS['ar 23l liberator legacy']
WEAPONS['m90a shotgun'] = { en = 'M90A SHOTGUN', zh_cn = 'M90A 霰弹枪', zh_tw = 'M90A 散彈槍' }
WEAPONS['m90a'] = WEAPONS['m90a shotgun']
WEAPONS['ma5c assault rifle'] = { en = 'MA5C ASSAULT RIFLE', zh_cn = 'MA5C 突击步枪', zh_tw = 'MA5C 突擊步槍' }
WEAPONS['ma5c'] = WEAPONS['ma5c assault rifle']
WEAPONS['m6c socom pistol'] = { en = 'M6C/SOCOM PISTOL', zh_cn = 'M6C/特种作战手枪', zh_tw = 'M6C/SOCOM 手槍' }
WEAPONS['m6c socom'] = WEAPONS['m6c socom pistol']
WEAPONS['m6c'] = WEAPONS['m6c socom pistol']
WEAPONS['m7s smg'] = { en = 'M7S SMG', zh_cn = 'M7S 冲锋枪', zh_tw = 'M7S 衝鋒槍' }
WEAPONS['m7s'] = WEAPONS['m7s smg']
WEAPONS['md i4 incendiary mines'] = { en = 'MD-I4 INCENDIARY MINES', zh_cn = 'MD-I4 燃烧地雷', zh_tw = 'MD-I4 燃燒地雷' }
WEAPONS['mdi4 incendiary mines'] = WEAPONS['md i4 incendiary mines']
WEAPONS['sta x3 w a s p launcher'] = { en = 'STA-X3 W.A.S.P. LAUNCHER', zh_cn = 'StA-X3 W.A.S.P.发射器', zh_tw = 'StA-X3 W.A.S.P.火箭發射器' }
WEAPONS['b md c4 pack'] = { en = 'B/MD C4 PACK', zh_cn = 'B/MD C4背包', zh_tw = 'B/MD C4背包' }
-- Patch 8.0.x / Buzzard / Utility / Mission Stratagem localization (verified from live game strings)
WEAPONS['40 k meltagun'] = { en = '40-K MELTAGUN', zh_cn = '40-K 热熔枪', zh_tw = '40-K 熱熔槍' }
WEAPONS['p 40 k bolt pistol'] = { en = 'P/40-K BOLT PISTOL', zh_cn = 'P/40-K 爆弹手枪', zh_tw = 'P/40-K 爆彈手槍' }
WEAPONS['r 40 k hot shot marksman rifle'] = { en = 'R/40-K HOT-SHOT MARKSMAN RIFLE', zh_cn = 'R/40-K 高能精确射手步枪', zh_tw = 'R/40-K 火燙神射手步槍' }
WEAPONS['g 40 k melta mine'] = { en = 'G/40-K MELTA MINE', zh_cn = 'G/40-K 热熔地雷', zh_tw = 'G/40-K 熱熔地雷' }
WEAPONS['eagle air to air missiles'] = { en = 'EAGLE AIR-TO-AIR MISSILES', zh_cn = '“飞鹰”空对空导弹', zh_tw = '飛鷹空對空飛彈' }
WEAPONS['eagle gas strike'] = WEAPONS['eagle gas airstrike']
WEAPONS['eagle fast strike'] = { en = 'EAGLE FAST STRIKE', zh_cn = '“飞鹰”快速打击', zh_tw = '飛鷹快速打擊' }
WEAPONS['orbital railcannon'] = WEAPONS['orbital railcannon strike']
WEAPONS['orbital walking barrage smoke'] = { en = 'ORBITAL WALKING BARRAGE SMOKE', zh_cn = '轨道游走烟雾火力网', zh_tw = '軌道步行者煙霧彈彈幕' }
WEAPONS['buzzard 200kg bombing run'] = { en = 'BUZZARD 200KG BOMBING RUN', zh_cn = '“秃鹫”200KG轰炸', zh_tw = '禿鷹200KG轟炸' }
WEAPONS['buzzard heavy strafing run'] = { en = 'BUZZARD HEAVY STRAFING RUN', zh_cn = '“秃鹫”重火力扫射', zh_tw = '禿鷹重型掃射' }
WEAPONS['buzzard mini nuke strike'] = { en = 'BUZZARD MINI-NUKE STRIKE', zh_cn = '“秃鹫”迷你核打击', zh_tw = '禿鷹迷你核彈空襲' }
WEAPONS['buzzard napalm barrage'] = { en = 'BUZZARD NAPALM BARRAGE', zh_cn = '“秃鹫”凝固汽油弹火力网', zh_tw = '禿鷹凝固汽油彈幕' }
WEAPONS['buzzard pursuit missile strike'] = { en = 'BUZZARD PURSUIT MISSILE STRIKE', zh_cn = '“秃鹫”追踪导弹打击', zh_tw = '禿鷹追蹤飛彈空襲' }
WEAPONS['buzzard rearm'] = { en = 'BUZZARD REARM', zh_cn = '重新武装“秃鹫”', zh_tw = '禿鷹重新武裝' }
WEAPONS['buzzard 500kg bombing run'] = { en = 'BUZZARD 500KG BOMBING RUN', zh_cn = '“秃鹫”500KG轰炸', zh_tw = '禿鷹500KG轟炸' }
WEAPONS['buzzard gas strike'] = { en = 'BUZZARD GAS STRIKE', zh_cn = '“秃鹫”毒气攻击', zh_tw = '禿鷹毒氣空襲' }
WEAPONS['buzzard smoke strike'] = { en = 'BUZZARD SMOKE STRIKE', zh_cn = '“秃鹫”烟雾攻击', zh_tw = '禿鷹煙霧突襲' }
WEAPONS['di 2 shield piercer'] = { en = 'DI-2 SHIELD PIERCER', zh_cn = 'DI-2 破盾器', zh_tw = 'DI-2 穿盾彈' }
WEAPONS['di 2'] = WEAPONS['di 2 shield piercer']
WEAPONS['di2'] = WEAPONS['di 2 shield piercer']
WEAPONS['shield piercer'] = WEAPONS['di 2 shield piercer']
WEAPONS['st 1 stinger'] = { en = 'ST-1 STINGER', zh_cn = 'ST-1 毒刺', zh_tw = 'ST-1 螫針' }
WEAPONS['st 1'] = WEAPONS['st 1 stinger']
WEAPONS['e m 105 defense wall'] = { en = 'E/M-105 DEFENSE WALL', zh_cn = 'E/M-105 防御墙', zh_tw = 'E/M-105 防護牆' }
WEAPONS['gl 45 grenade launcher incendiary'] = { en = 'GL-45 GRENADE LAUNCHER INCENDIARY', zh_cn = 'GL-45 燃烧榴弹发射器', zh_tw = 'GL-45 燃燒彈發射器' }
WEAPONS['ce 96 lasgun'] = { en = 'CE-96 LASGUN', zh_cn = 'CE-96 激光枪', zh_tw = 'CE-96 雷射槍' }
WEAPONS['ce 96'] = WEAPONS['ce 96 lasgun']
WEAPONS['ce96'] = WEAPONS['ce 96 lasgun']
WEAPONS['lasgun'] = WEAPONS['ce 96 lasgun']
WEAPONS['lasgun sting'] = WEAPONS['ce 96 lasgun']
WEAPONS['cqc 63 crysknife'] = { en = 'CQC-63 CRYSKNIFE', zh_cn = 'CQC-63 晶刃匕', zh_tw = 'CQC-63 晶刃匕' }
WEAPONS['cqc 63'] = WEAPONS['cqc 63 crysknife']
WEAPONS['cqc63'] = WEAPONS['cqc 63 crysknife']
WEAPONS['crysknife'] = WEAPONS['cqc 63 crysknife']
WEAPONS['crysknife sting'] = WEAPONS['cqc 63 crysknife']
WEAPONS['bom 30 stone burner'] = { en = 'BOM-30 STONE BURNER', zh_cn = 'BOM-30 石焚器', zh_tw = 'BOM-30 燃岩彈' }
WEAPONS['bom 30'] = WEAPONS['bom 30 stone burner']
WEAPONS['bom30'] = WEAPONS['bom 30 stone burner']
WEAPONS['stone burner'] = WEAPONS['bom 30 stone burner']
WEAPONS['stoneburner'] = WEAPONS['bom 30 stone burner']
WEAPONS['carryable bomb sting'] = WEAPONS['bom 30 stone burner']
WEAPONS['ms11 solo silo'] = WEAPONS['ms 11 solo silo']
WEAPONS['mini missile silo'] = WEAPONS['ms 11 solo silo']
WEAPON_FP['support:3:12'] = 'di 2 shield piercer'
WEAPONS['portable hellbomb'] = { en = 'PORTABLE HELLBOMB', zh_cn = '便携式地狱火炸弹', zh_tw = '可攜式絕地彈' }
WEAPONS['seaf squad'] = { en = 'SEAF SQUAD', zh_cn = '超级地球武装小队', zh_tw = 'SEAF小隊' }
WEAPONS['medic backpack'] = { en = 'MEDIC BACKPACK', zh_cn = '医疗背包', zh_tw = '醫療背包' }
WEAPONS['medical supplies'] = { en = 'MEDICAL SUPPLIES', zh_cn = '医疗补给', zh_tw = '醫療物資' }
WEAPONS['spire sterilizer'] = { en = 'SPIRE STERILIZER', zh_cn = '虫塔杀菌器', zh_tw = '尖塔滅菌器' }
WEAPONS['scrambler'] = { en = 'SCRAMBLER', zh_cn = '扰频器', zh_tw = '擾頻器' }
WEAPONS['drilling charge'] = { en = 'DRILLING CHARGE', zh_cn = '强钻炸药', zh_tw = '穿破炸藥' }
WEAPONS['data jack'] = { en = 'DATA JACK', zh_cn = '数据接口', zh_tw = '資料插孔' }
WEAPONS['thumper'] = { en = 'THUMPER', zh_cn = '桩锤', zh_tw = '捶樁' }
WEAPONS['carpet bomb'] = { en = 'CARPET BOMB', zh_cn = '地毯式轰炸', zh_tw = '地毯式轟炸' }
WEAPONS['nuke'] = { en = 'NUKE', zh_cn = '核弹', zh_tw = '核彈' }
WEAPONS['extraction beacon'] = { en = 'EXTRACTION BEACON', zh_cn = '撤离信标', zh_tw = '撤離信標' }
WEAPONS['extract'] = { en = 'EXTRACT', zh_cn = '撤离', zh_tw = '撤離' }
WEAPONS['jammed pinata'] = { en = 'JAMMED PINATA', zh_cn = '满载惊喜的皮纳塔', zh_tw = '裝有物資的皮納塔' }
WEAPONS['tank reload he'] = { en = 'TANK HE SHELL RELOAD', zh_cn = '坦克高爆弹补给', zh_tw = '坦克高爆彈補給' }
WEAPONS['tank reload at'] = { en = 'TANK AT SHELL RELOAD', zh_cn = '坦克反坦克弹补给', zh_tw = '坦克反坦克彈補給' }
WEAPONS['tank reload canister'] = { en = 'TANK CANISTER SHELL RELOAD', zh_cn = '坦克霰弹补给', zh_tw = '坦克霰彈補給' }
WEAPONS['bug plug'] = { en = 'BUG HOLE SEALANT', zh_cn = '虫洞封堵装置', zh_tw = '蟲洞封堵裝置' }

local SOURCE_TYPE_WEAPONS = {
    ['8347508405287998274'] = 'las 44 nova',
    ['73D84EAAE8C75342'] = 'las 44 nova',
    ['13261220132843116788'] = 'ar 23l liberator legacy',
    ['B80951732A5F58F4'] = 'ar 23l liberator legacy',
    ['4752105698603780953'] = 'r 40 sightliner',
    ['41F2DEF484634B59'] = 'r 40 sightliner',
    ['179559337717557904'] = 'p 44 mist',
    ['027DEC442CC26A90'] = 'p 44 mist',
    ['13264489371434957764'] = 'amw 20 apex',
    ['B814EECE17533BC4'] = 'amw 20 apex',
}

local TYPE_HASH_ENEMIES = {
    ['13557003672051169255'] = { tier = 'heavy', en = 'VOX ENGINE', zh_cn = '噪轰引擎', zh_tw = '噪轟引擎' },
    ['13557003672051170680'] = { tier = 'heavy', en = 'VOX ENGINE', zh_cn = '噪轰引擎', zh_tw = '噪轟引擎' },
    ['BC242702FB46B7E7'] = { tier = 'heavy', en = 'VOX ENGINE', zh_cn = '噪轰引擎', zh_tw = '噪轟引擎' },
    ['6914D7705E2E23C5'] = { tier = 'normal', en = 'CYBORG HOUND', zh_cn = '生化猎犬', zh_tw = '生化獵犬' },
    ['4C9A462B334458E7'] = { tier = 'heavy', en = 'AUTONOMOUS STRAFER', zh_cn = '自动扫射机', zh_tw = '自動掃射機' },
    ['6E77E3BC9AAB2282'] = { tier = 'heavy', en = 'FLEET CARRIER', zh_cn = '舰队航母', zh_tw = '艦隊運輸艦' },
}

-- HD2 Data Hub 0.7.5 CATALOG.sources: type hash -> source name (weapon / throwable / stratagem)
local SOURCE_TYPE_NAMES = {
    ['006E44327BB953FE'] = 'GL-15 Evictor', -- weapon
    ['0080869506299773'] = 'G-23 Stun', -- throwable
    ['02EECD0B1FA49630'] = 'GL-21 Grenade Launcher', -- weapon
    ['03E67A19B07C6523'] = 'R-63 Diligence', -- weapon
    ['03F31CAF3A7D8F4E'] = 'G-142 Pyrotech', -- throwable
    ['0416984F4922757B'] = 'G-4 Gas', -- throwable
    ['04653AB33F3FFB44'] = 'G-10 Incendiary', -- throwable
    ['05D8D8C073B9D502'] = 'SG-8P Punisher Plasma', -- weapon
    ['05E4E5C2DB6E44A2'] = 'P-2 Peacemaker', -- weapon
    ['05F3C83A91075766'] = 'Orbital Gas Strike', -- stratagem
    ['0736BEE2D6328726'] = 'EXO-51 Lumberer Exosuit', -- vehicle weapon (combat_walker_flamethrower)
    ['075B19B068FB1045'] = 'G-7 Pineapple', -- throwable
    ['076DD5D4F4360204'] = 'ARC-12 Blitzer', -- weapon
    ['0807AEA5217E4767'] = 'SMG-72 Pummeler', -- weapon
    ['085C1EDB038EC24E'] = 'MG-206 Heavy Machine Gun', -- weapon
    ['0A60397B7409995E'] = 'StA-X3 W.A.S.P. Launcher', -- stratagem
    ['0AC9CDDBE8C64851'] = 'B/MD C4 Pack', -- stratagem
    ['0B882808C6F498E8'] = 'P-35 Re-Educator', -- weapon
    ['0C8257D1C0255593'] = 'E/GL-21 Grenadier Battlement', -- stratagem
    ['0DC7A18342B62BEC'] = 'EAT-17 Expendable Anti-Tank', -- stratagem
    ['0E977C49DB7604F9'] = 'E/MG-101 HMG Emplacement', -- stratagem
    ['0F83639AB8C86165'] = 'R-2 Amendment', -- weapon
    ['0FD8B759412815DD'] = 'MG-206 Heavy Machine Gun', -- stratagem
    ['11C27D3BABB38956'] = 'MG-43 Machine Gun', -- weapon
    ['14368DC8784220B0'] = 'TED-63 Dynamite', -- throwable
    ['14D5D4506056C7A4'] = 'P-33 Missile Pistol', -- weapon
    ['186EA95DE7306B1A'] = 'SMG-203 Gallant', -- weapon
    ['1980D92B619FF5FE'] = 'LAS-98 Laser Cannon', -- weapon
    ['1A437158E1B8D2A1'] = 'P-113 Verdict', -- weapon
    ['1ABBFF60D26BA391'] = 'R/40-K Hot-Shot Marksman Rifle', -- weapon
    ['1B3BCADABC7EF8D6'] = 'Eagle Smoke Strike', -- stratagem
    ['1B9AC59697006337'] = 'G/SH-39 Shield', -- throwable
    ['20225DEE487C9F5F'] = 'GL-21 Grenade Launcher', -- stratagem
    ['20AAFC3A504D2E5F'] = 'EAT-700 Expendable Napalm', -- stratagem
    ['2152D5147B0AC418'] = 'MG-206 Heavy Machine Gun', -- weapon
    ['23A60681DD4383EC'] = 'Eagle Strafing Run', -- stratagem
    ['25A2FD037B6ED25C'] = 'MD-17 Anti-Tank Mines', -- stratagem
    ['25AA2FD4643CF4EE'] = 'FAF-14 Spear', -- weapon
    ['26E40437EA275296'] = 'RL-77 Airburst Rocket Launcher', -- weapon
    ['27BB558C893383CC'] = 'Eagle Napalm Airstrike', -- stratagem
    ['27EE1ED8F6FB6356'] = 'LAS-5 Scythe', -- weapon
    ['295BEB26DC4F8FF1'] = 'LAS-17 Double-Edge Sickle', -- weapon
    ['299C0D3DFD2F0994'] = 'A/GM-17 Gas Mortar Sentry', -- stratagem
    ['2B11C9E4980EC479'] = 'E/AT-12 Anti-Tank Emplacement', -- stratagem
    ['2B28E17FFED05F7C'] = 'SG-22 Bushwhacker', -- weapon
    ['2D398D1EC35E0838'] = 'G-50 Seeker', -- throwable
    ['2D3BD00B1ED411B1'] = 'Orbital 120mm HE Barrage', -- stratagem
    ['2E9D0BDC48B09E60'] = 'RS-422 Railgun', -- weapon
    ['2EA01CB1676ACA29'] = 'Eagle Airstrike', -- stratagem
    ['2F257B91037AC421'] = 'Orbital Gatling Barrage', -- stratagem
    ['2F67BF9C4F560C02'] = 'GL-52 De-Escalator', -- stratagem
    ['30061F91AF477F5E'] = 'PLAS-39 Accelerator Rifle', -- weapon
    ['31C4DD88C1450282'] = 'M-105 Stalwart', -- stratagem
    ['3575AABC5F1F9326'] = 'P-19 Redeemer', -- weapon
    ['35A61296619CC47E'] = 'LAS-99 Quasar Cannon', -- weapon
    ['37079568DC86E9C6'] = 'A/MLS-4X Rocket Sentry', -- stratagem
    ['37CDE43876BA26BB'] = 'A/MG-43 Machine Gun Sentry', -- stratagem
    ['3828E2051AA9E897'] = 'S-11 Speargun', -- weapon
    ['397792815583DA29'] = 'Eagle 110mm Rocket Pods', -- stratagem
    ['39AB99895147A3BF'] = 'FLAM-40 Flamethrower', -- weapon
    ['3C86E871923F3970'] = 'LAS-13 Trident', -- weapon
    ['3F92BA65EF65CCA9'] = 'P-72 Crisper', -- weapon
    ['3FA94F58F596BC0B'] = 'G-109 Urchin', -- throwable
    ['416D053372C4E433'] = 'LAS-58 Talon', -- weapon
    ['41EAC4A03987FAA0'] = 'SG-8 Punisher', -- weapon
    ['43A58CB89CFA197C'] = 'M-1000 Maxigun', -- weapon
    ['43CB1033961A2276'] = 'AR-23P Liberator Penetrator', -- weapon
    ['46183B50961D1328'] = 'SG-225 Breaker', -- weapon
    ['46333FC9E3D4BD34'] = 'G-48 Giga Grenade', -- throwable
    ['46B9E3BE0AE9972E'] = 'PLAS-45 Epoch', -- stratagem
    ['4BA41B6F9F405CC2'] = 'StA-11 SMG', -- weapon
    ['4C786785C79D44E7'] = 'R-63CS Diligence Counter Sniper', -- weapon
    ['4CE9EAB785A79B7B'] = 'G-6 Frag', -- throwable
    ['4CF9D9B3F6813F52'] = 'ARC-3 Arc Thrower', -- stratagem
    ['4D58C77087B774C5'] = 'M6C/SOCOM Pistol', -- weapon
    ['4DBD74F49C8FFC13'] = 'MA5C Assault Rifle', -- weapon
    ['4E310B1FE4C52B52'] = 'SG-20 Halt', -- weapon
    ['4E4A613EB9BF5C24'] = 'SMG-37 Defender', -- weapon
    ['4E52F730432CDB1E'] = '40-K Meltagun', -- stratagem
    ['4F749E2EE26F532D'] = 'SG-8S Slugger', -- weapon
    ['4FB0F8C02F55C82B'] = 'FLAM-66 Torcher', -- weapon
    ['51A0812E3BCE2D74'] = 'A/M-12 Mortar Sentry', -- stratagem
    ['52071F49263415E4'] = 'SG-88 Break-Action Shotgun', -- weapon
    ['52CDBFBACA3CB397'] = 'CQC-30 Stun Baton', -- weapon
    ['52E4334E6A128CAF'] = 'GP-31 Grenade Pistol', -- weapon
    ['54D86057F5DACFB9'] = 'A/AC-8 Autocannon Sentry', -- stratagem
    ['55F3747B8C27AEF6'] = 'Orbital EMS Strike', -- stratagem
    ['56070F36CFFFA8A8'] = 'A/LAS-98 Laser Sentry', -- sentry (laser_cannon_turret)
    ['587878FB76F4B9B1'] = 'MG-43 Machine Gun', -- weapon
    ['5990123D142B16CB'] = 'MLS-4X Commando', -- weapon
    ['5C14F27759DD3BE0'] = 'G-8 Immolation', -- throwable
    ['5C54E81A4AAA31FC'] = 'EAT-17 Expendable Anti-Tank', -- weapon
    ['5CAF553BA7EA1429'] = 'S-11 Speargun', -- stratagem
    ['5DE8FD02A05B4B0A'] = 'G-3 Smoke', -- throwable
    ['5EBAEA70C0D060B9'] = 'SG-225SP Breaker Spray&Pray', -- weapon
    ['5F3EC9BDA2BD8553'] = 'CQC-20 Breaching Hammer', -- weapon
    ['5F41C4DCABE95421'] = 'AC-8 Autocannon', -- stratagem
    ['5FECAB819F96A3E8'] = 'BR-14 Adjudicator', -- weapon
    ['67AC082FF6D142F3'] = 'LAS-99 Quasar Cannon', -- stratagem
    ['6B11FC757618C57E'] = 'G-12 High Explosive', -- throwable
    ['6CFCC7F8801A0266'] = '40-K Meltagun', -- weapon
    ['708EA298C82093D0'] = 'AR-59 Suppressor', -- weapon
    ['72170A55A1F37FF1'] = 'DBS-2 Double Freedom', -- weapon
    ['73B63D637973C7A4'] = 'M-1000 Maxigun', -- stratagem
    ['74599E56F72F9D7E'] = 'A/ARC-3 Tesla Tower', -- stratagem
    ['75816077C139C850'] = 'CQC-5 Combat Hatchet', -- weapon
    ['75B131DC1DDC02D5'] = 'Orbital Airburst Strike', -- stratagem
    ['7617642765AC38C7'] = 'EAT-411 Leveller', -- weapon
    ['7686544F539BB9B7'] = 'G-16 Impact', -- throwable
    ['78A8185F63A70795'] = 'B/FLAM-80 Cremator', -- weapon
    ['792D5D2A340FD6E6'] = 'CQC-42 Machete', -- weapon
    ['7B06196E90154C88'] = 'LAS-7 Dagger', -- weapon
    ['7B75E5132FFD4CA6'] = 'R-2124 Constitution', -- weapon
    ['7E1F76163C667E4B'] = 'CQC-73 Entrenchment Tool', -- weapon
    ['7E3145A5BAA4B948'] = 'LAS-22 Shear', -- weapon
    ['7FA006885812A756'] = 'CQC-9 Defoliation Tool', -- stratagem
    ['80932FA0ED6901D3'] = 'EAT-17 Expendable Anti-Tank', -- weapon
    ['80F1A156D9FA1E36'] = 'JAR-5 Dominator', -- weapon
    ['820CC3BAFE962858'] = 'A/FLAM-40 Flame Sentry', -- stratagem
    ['84354339522C932D'] = 'AR-2 Coyote', -- weapon
    ['8645F167B3C813A2'] = 'LAS-16 Sickle', -- weapon
    ['88C2D09AD85A7C9F'] = 'GL-28 Belt-Fed Grenade Launcher', -- weapon
    ['88F61AFFF48AC8A4'] = 'TX-41 Sterilizer', -- weapon
    ['891ADA7D553B69DB'] = 'APW-1 Anti-Materiel Rifle', -- stratagem
    ['89C5493E08CA4207'] = 'APW-1 Anti-Materiel Rifle', -- weapon
    ['8A307BD1811A5FE9'] = 'SMG/FLAM-34 Stoker', -- weapon
    ['8A9E543022C18092'] = 'EAT-411 Leveller', -- stratagem
    ['8D3D52A3B2F19402'] = 'P-4 Senator', -- weapon
    ['8DB8B823889324F9'] = 'CQC-20 Breaching Hammer', -- stratagem
    ['8E325C933E55BF62'] = 'G-60 Anti-Tank Seeker', -- throwable
    ['90DDC374F4E3D756'] = 'M90A Shotgun', -- weapon
    ['94BD931B5FB4EE95'] = 'SMG-32 Reprimand', -- weapon
    ['94C5114EBA59AA21'] = 'MG-43 Machine Gun', -- stratagem
    ['9571CA51F0DAF35B'] = 'MP-98 Knight', -- weapon
    ['968211C0033DCE64'] = 'AR-23 Liberator', -- weapon
    ['96DE9CD50F7306E6'] = 'ARC-3 Arc Thrower', -- weapon
    ['9B75217D8312DD67'] = 'B/MD C4 Pack', -- weapon
    ['9D4F7CB4EB34515D'] = 'Eagle Cluster Bomb', -- stratagem
    ['9EB160830321BFD6'] = 'GP-20 Ultimatum', -- weapon
    ['9F80D67A12A7E40F'] = 'GR-8 Recoilless Rifle', -- weapon
    ['A0E691598F32932F'] = 'MLS-4X Commando', -- stratagem
    ['A16AB4FF66AE6970'] = 'Orbital Napalm Barrage', -- stratagem
    ['A20683199DFC19E8'] = 'TM-1 Lure Mine', -- throwable
    ['A6A735ACCB4A327F'] = 'M-105 Stalwart', -- weapon
    ['A7EE1EBF58FCDF1F'] = 'AR-23A Liberator Carbine', -- weapon
    ['A8A91EB54892B6B2'] = 'AR-11 Arbitrator', -- weapon
    ['A8CFFB316F0B5C5F'] = 'AC-8 Autocannon', -- weapon
    ['A955C4EA6F6D4203'] = 'AR/GL-21 One-Two', -- weapon
    ['A9982969137F3D77'] = 'MD-8 Gas Mines', -- stratagem
    ['AA69A60D74A3EC54'] = 'PLAS-15 Loyalist', -- weapon
    ['AC129AA2DB5EABC9'] = 'Orbital Railcannon Strike', -- stratagem
    ['B0F1B354BA1D38D8'] = 'CQC-1 One True Flag', -- weapon
    ['B16C9D490AA59B77'] = 'MGX-42 Bullet Storm', -- weapon
    ['B2053A1838092F8B'] = 'A/M-23 EMS Mortar Sentry', -- stratagem
    ['B2B5E0D185605F9E'] = 'EAT-700 Expendable Napalm', -- weapon
    ['B43235DBD493750C'] = 'M-105 Stalwart', -- weapon
    ['B62620AE2CD89F49'] = 'RS-422 Railgun', -- stratagem
    ['B6AFF2195568767F'] = 'R-36 Eruptor', -- weapon
    ['B7791DA91F13488C'] = 'GL-28 Belt-Fed Grenade Launcher', -- stratagem
    ['B9606C5AAB32C3C2'] = 'M-105 Stalwart', -- weapon
    ['BBD57DF3E5B15ED8'] = 'TX-41 Sterilizer', -- stratagem
    ['BC29613666DF696B'] = 'AR-32 Pacifier', -- weapon
    ['BE70EE0D8D44028E'] = 'M7S SMG', -- weapon
    ['BF32E12923A9A252'] = 'MD-I4 Incendiary Mines', -- stratagem
    ['BF4CFD2AEABFB5A4'] = 'CQC-9 Defoliation Tool', -- weapon
    ['C12A34F375BD5A87'] = 'SG-225IE Breaker Incendiary', -- weapon
    ['C57F85252B7D853B'] = 'FAF-14 Spear', -- stratagem
    ['C5C05FCB5747C799'] = 'G-123 Thermite', -- throwable
    ['C780BCD79547DA0F'] = 'P-69 Veto', -- weapon
    ['C85F576D5E086147'] = 'LAS-12 Sai', -- weapon
    ['C87555EED1E9F092'] = 'MGX-42 Bullet Storm', -- stratagem
    ['C897C0D84448AB2C'] = 'Orbital Precision Strike', -- stratagem
    ['CA4F3FC268F449D5'] = 'B/FLAM-80 Cremator', -- stratagem
    ['CA6E81E2B3E22B18'] = 'RL-77 Airburst Rocket Launcher', -- stratagem
    ['CB7F154719F331EC'] = 'Orbital Walking Barrage', -- stratagem
    ['CC786F6491FE7E65'] = 'StA-X3 W.A.S.P. Launcher', -- weapon
    ['CD00BDC1149C2928'] = 'MG-206 Heavy Machine Gun', -- weapon
    ['CDF28BE026BB7D84'] = 'StA-52 Assault Rifle', -- weapon
    ['CE063AA33D95A812'] = 'AR-61 Tenderizer', -- weapon
    ['CF5F176E0E322BE1'] = 'AR-23C Liberator Concussive', -- weapon
    ['CF8934FF6567A42D'] = 'P-92 Warrant', -- weapon
    ['D323DE60855898AC'] = 'SG-451 Cookout', -- weapon
    ['D53EE03481AE73FD'] = 'M-105 Stalwart', -- weapon
    ['D54B9505C0F72873'] = 'LAS-98 Laser Cannon', -- weapon
    ['D6B1FB05B9109353'] = 'P-11 Stim Pistol', -- weapon
    ['DA76A06325E692C9'] = 'Orbital Smoke Strike', -- stratagem
    ['DAB81B0D80B511C7'] = 'G-89 Smokescreen', -- throwable
    ['DB922A7AFC42894B'] = 'G-31 Arc', -- throwable
    ['DBB286AD7ED9DF96'] = 'Eagle Gas Airstrike', -- stratagem
    ['DBB6C961C59FADC1'] = 'P/40-K Bolt Pistol', -- weapon
    ['DCD1C835407EF7BA'] = 'SG-97 Sweeper', -- weapon
    ['DDEE9646723E09D3'] = 'GR-8 Recoilless Rifle', -- stratagem
    ['DE18775FA447A9BF'] = 'MS-11 Solo Silo', -- weapon
    ['E3B6AEDD07FCB464'] = 'CQC-19 Stun Lance', -- weapon
    ['E44B691DC039A505'] = 'Eagle 500kg Bomb', -- stratagem
    ['E5796355A8FD67E0'] = 'R-4 Hyena', -- weapon
    ['E6D932BE83729076'] = 'R-6 Deadeye', -- weapon
    ['E85E623F93F96FB3'] = 'CQC-72 Entrenchment Tool', -- weapon
    ['E8D5F49AD7780E54'] = 'PLAS-45 Epoch', -- weapon
    ['E90F771A36FB441E'] = 'FLAM-40 Flamethrower', -- stratagem
    ['E91F569C2AD8AF01'] = 'P-34 Breacher', -- weapon
    ['EB725C39FC38B87C'] = 'G-13 Incendiary Impact', -- throwable
    ['EB95609DCBAD53FE'] = 'CQC-1 One True Flag', -- stratagem
    ['EC3575E7A93793BB'] = 'Orbital Laser', -- stratagem
    ['ED13DDC480EC6910'] = 'FX-12 Shield Generator Relay', -- stratagem
    ['EE4C107B941AB7F4'] = 'G/40-K Melta Mine', -- throwable
    ['EEA5E3CEF1E12C14'] = 'PLAS-1 Scorcher', -- weapon
    ['EF66B417EDC3B1D6'] = 'Orbital 380mm HE Barrage', -- stratagem
    ['EF85D6CF58E31D70'] = 'A/G-16 Gatling Sentry', -- stratagem
    ['F00C349422E8E320'] = 'MD-6 Anti-Personnel Minefield', -- stratagem
    ['F0338468DCDB6A6C'] = 'R-72 Censor', -- weapon
    ['F49227A0630A3F7F'] = 'CB-9 Exploding Crossbow', -- weapon
    ['F7B35A9C5AE340B6'] = 'K-2 Throwing Knife', -- throwable
    ['F992CE97577C8A7F'] = 'VG-70 Variable', -- weapon
    ['FB3A19078694708A'] = 'PLAS-101 Purifier', -- weapon
    ['FBE75EC44E7C9A50'] = 'MS-11 Solo Silo', -- stratagem
    ['FCD8A6E67EAC635A'] = 'CQC-2 Saber', -- weapon
    ['FDE262593307CA2F'] = 'LAS-98 Laser Cannon', -- stratagem
    ['FE3B29B2CFA63F9B'] = 'GL-52 De-Escalator', -- weapon
    ['16474112801385B6'] = 'TD-220 Bastion MK XVI', -- vehicle
    ['1FA1F596769225C2'] = 'Bastion MK XVI Heavy Cannon', -- vehicle weapon
    ['439F9E65C18567DA'] = 'Bastion MK XVI HMG', -- vehicle weapon
    ['130574E0FFFE0058'] = 'TD-220 Bastion MK XVI', -- vehicle
    ['B0C9FAF4AF8903F9'] = 'TD-110 Maelstrom', -- vehicle
    ['D336BA1CAD16769F'] = 'TD-110 Maelstrom', -- vehicle weapon
    ['CC21C7FFD3EBEFB9'] = 'M-102 Gunner FRV', -- vehicle
    ['E9CD1D0D118886AF'] = 'M-103 Supply FRV', -- vehicle
    ['9B2140378640432E'] = 'M-104 Incinerator FRV', -- vehicle
    ['4DF41F84668D07FB'] = 'M-103 Supply FRV', -- vehicle weapon (M-103 Supply FRV AR Sentry)
    ['2D85BFE3D8717FE5'] = 'M-104 Incinerator FRV', -- vehicle (frv_flamer)
    ['444880F62CA7EAE8'] = 'M-104 Incinerator FRV', -- vehicle weapon (M-104 Incinerator FRV Flamer)
    ['35DBF54F016F3624'] = 'EXO-55 Breakthrough Exosuit', -- vehicle (combat_walker_breacher)
    ['DF51FE8D62F294BE'] = 'EXO-55 Breakthrough Exosuit', -- vehicle weapon (combat_walker_flak_cannon)
    ['79E4B3D2DA5E45E3'] = 'EXO-45 Patriot Exosuit', -- vehicle (combat_walker)
    ['08F6089289C83D22'] = 'EXO-45 Patriot Exosuit', -- vehicle weapon (combat_walker_turret)
    ['824B7E0C4C879EB5'] = 'EXO-45 Patriot Exosuit', -- vehicle weapon (combat_walker_missle_launcher)
    ['C2D449ECF7FACAB1'] = 'EXO-49 Emancipator Exosuit', -- vehicle (combat_walker_obsidian)
    ['E5F64DCC3BFE9DD1'] = 'EXO-49 Emancipator Exosuit', -- vehicle weapon (combat_walker_autocannon_left)
    ['FF9878576A4C543B'] = 'EXO-49 Emancipator Exosuit', -- vehicle weapon (combat_walker_autocannon_right)
    ['7B2326F6FD9C8069'] = 'EXO-51 Lumberer Exosuit', -- vehicle weapon (combat_walker_lumberer)
    ['17C5D12D8D5DEE2C'] = 'EXO-51 Lumberer Exosuit', -- vehicle weapon (combat_walker_anti_tank_cannon)
    ['DDDB2910FF2B24E9'] = 'MS-11 Solo Silo', -- stratagem (mini_missile_silo)
}

-- Unresolved enemy type hashes in HD2 Data Hub 0.7.5 (entity/v1/unresolved/<hash>)
local TYPE_HASH_ENEMY_NAMES = {
    ['089833D2880D9E06'] = 'Incendiary MG Raider',
    ['09DFB04B2E578BC3'] = 'Incendiary Rocket Trooper',
    ['1B5B9AC4F96B36E5'] = 'Incendiary Commissar',
    ['2A12104F2853AE16'] = 'Rocket Raider',
    ['32CDEADA234FB8DF'] = 'Jet Brigade Hulk Bruiser',
    ['34DFD23365472E9E'] = 'Obtruder',
    ['9076EEED17FCEE35'] = 'Reinforced Scout Strider',
    ['91EBD77931110AFC'] = 'Heavy Devastator MK3',
    ['98152772A72F7838'] = 'Dropship',
    ['9926876B2375A1BB'] = 'Bunker Turret',
    ['A4552F97033392F4'] = 'Jet Brigade MG Raider',
    ['AE57FCDB49F74E98'] = 'Trooper MK2 MG',
    ['B3C9CDB79DC17937'] = 'Warp Ship Landed',
    ['B4ED319B39F5457B'] = 'MG Raider',
    ['D1E990BAF22D5A52'] = 'Predator Stalker',
    ['E44EC9F9B3FE1D2A'] = 'Jet Brigade Hulk Scorcher',
    ['FC8DEC78BE8AB47D'] = 'Devastator MK2 Spawn',
}

local INTERNAL_ENEMIES = {
    -- Automatons (most specific first)
    { pat = 'autonomous strafer', tier = 'heavy', en = 'AUTONOMOUS STRAFER', zh_cn = '自动扫射机', zh_tw = '自動掃射機' },
    { pat = 'strafer', tier = 'heavy', en = 'AUTONOMOUS STRAFER', zh_cn = '自动扫射机', zh_tw = '自動掃射機' },
    { pat = 'fleet carrier', tier = 'heavy', en = 'FLEET CARRIER', zh_cn = '舰队航母', zh_tw = '艦隊運輸艦' },
    { pat = 'siege cruiser', tier = 'heavy', en = 'SIEGE CRUISER', zh_cn = '围攻巡洋舰', zh_tw = '圍攻巡洋艦' },
    { pat = 'bunker turret', tier = 'elite', en = 'BUNKER TURRET', zh_cn = '碉堡炮台', zh_tw = '地堡炮台' },
    { pat = 'big walker turret cannon', tier = 'heavy', en = 'FACTORY STRIDER', zh_cn = '移动工厂', zh_tw = '移動工廠' },
    { pat = 'siege engine', tier = 'heavy', en = 'VOX ENGINE', zh_cn = '噪轰引擎', zh_tw = '噪轟引擎' },
    { pat = 'assault walker', tier = 'elite', en = 'WAR STRIDER', zh_cn = '战争纵步者', zh_tw = '戰爭闊步者' },
    { pat = 'walker scout', tier = 'elite', en = 'SCOUT STRIDER', zh_cn = '侦察纵步者', zh_tw = '偵察闊步者' },
    { pat = 'tank heavycannon', tier = 'heavy', en = 'ANNIHILATOR TANK', zh_cn = '湮灭坦克', zh_tw = '殲滅者坦克' },
    { pat = 'tank turret heavycannon', tier = 'heavy', en = 'ANNIHILATOR TANK', zh_cn = '湮灭坦克', zh_tw = '殲滅者坦克' },
    { pat = 'tank autocannons', tier = 'heavy', en = 'SHREDDER TANK', zh_cn = '撕裂者坦克', zh_tw = '粉碎者坦克' },
    { pat = 'tank turret autocannons', tier = 'heavy', en = 'SHREDDER TANK', zh_cn = '撕裂者坦克', zh_tw = '粉碎者坦克' },
    { pat = 'tank rocketlauncher', tier = 'heavy', en = 'BARRAGER TANK', zh_cn = '弹幕坦克', zh_tw = '彈幕坦克' },
    { pat = 'tank turret rocketlauncher', tier = 'heavy', en = 'BARRAGER TANK', zh_cn = '弹幕坦克', zh_tw = '彈幕坦克' },
    { pat = 'tank base', tier = 'heavy', en = 'TANK', zh_cn = '坦克', zh_tw = '坦克' },
    { pat = 'tank turret base', tier = 'heavy', en = 'TANK', zh_cn = '坦克', zh_tw = '坦克' },
    { pat = 'tank hull mg', tier = 'heavy', en = 'TANK', zh_cn = '坦克', zh_tw = '坦克' },
    { pat = 'lieutenant assault', tier = 'elite', en = 'HULK SCORCHER', zh_cn = '巨型炙炎者', zh_tw = '巨型灼焦者' },
    { pat = 'lieutenant artillery', tier = 'elite', en = 'HULK BRUISER', zh_cn = '巨型碾压者', zh_tw = '巨型殲滅者' },
    { pat = 'lieutenant suppressor', tier = 'elite', en = 'HULK OBLITERATOR', zh_cn = '巨型抹杀者', zh_tw = '巨型消滅者' },
    { pat = 'lieutenant ivory legion assault', tier = 'elite', en = 'HULK FIREBOMBER', zh_cn = '巨型烈焰轰炸者', zh_tw = '巨型火焰炸彈兵' },
    { pat = 'lieutenant ivory legion', tier = 'elite', en = 'HULK FIREBOMBER', zh_cn = '巨型烈焰轰炸者', zh_tw = '巨型火焰炸彈兵' },
    { pat = 'lieutenant', tier = 'elite', en = 'HULK', zh_cn = '巨型者', zh_tw = '巨型者' },
    { pat = 'soldier shotgun ivory legion', tier = 'elite', en = 'CONFLAGRATION DEVASTATOR', zh_cn = '烈火蹂躏者', zh_tw = '烈火破壞者' },
    { pat = 'soldier mg ivory legion', tier = 'elite', en = 'INCENDIARY MG DEVASTATOR', zh_cn = '燃烧机枪蹂躏者', zh_tw = '燃燒機槍破壞者' },
    { pat = 'soldier rpg ivory legion', tier = 'elite', en = 'ROCKET DEVASTATOR', zh_cn = '火箭蹂躏者', zh_tw = '火箭炮破壞者' },
    { pat = 'soldier ivory legion', tier = 'elite', en = 'CONFLAGRATION DEVASTATOR', zh_cn = '烈火蹂躏者', zh_tw = '烈火破壞者' },
    { pat = 'conflagration devastator', tier = 'elite', en = 'CONFLAGRATION DEVASTATOR', zh_cn = '烈火蹂躏者', zh_tw = '烈火破壞者' },
    { pat = 'incendiary mg devastator', tier = 'elite', en = 'INCENDIARY MG DEVASTATOR', zh_cn = '燃烧机枪蹂躏者', zh_tw = '燃燒機槍破壞者' },
    { pat = 'advanced devastator', tier = 'elite', en = 'ADVANCED DEVASTATOR', zh_cn = '进阶蹂躏者', zh_tw = '高階破壞者' },
    { pat = 'berserker ivory legion', tier = 'elite', en = 'BERSERKER', zh_cn = '狂战士', zh_tw = '狂戰士' },
    { pat = 'berserker jumppack', tier = 'elite', en = 'JET BRIGADE BERSERKER', zh_cn = '喷气旅狂战士', zh_tw = '噴射隊狂戰士' },
    { pat = 'cha soldier jumppack', tier = 'elite', en = 'JET BRIGADE DEVASTATOR', zh_cn = '喷气旅蹂躏者', zh_tw = '噴氣旅破壞者' },
    { pat = 'soldier iron fleet', tier = 'elite', en = 'DEVASTATOR', zh_cn = '蹂躏者', zh_tw = '破壞者' },
    { pat = 'soldier shield', tier = 'elite', en = 'HEAVY DEVASTATOR', zh_cn = '重型蹂躏者', zh_tw = '重型破壞者' },
    { pat = 'soldier rpg', tier = 'normal', en = 'ROCKET RAIDER', zh_cn = '火箭奇袭者', zh_tw = '火箭襲擊者' },
    { pat = 'soldier mg', tier = 'normal', en = 'MG RAIDER', zh_cn = '机枪奇袭者', zh_tw = '機槍襲擊者' },
    { pat = 'conscript backpack lmg', tier = 'normal', en = 'MG RAIDER', zh_cn = '机枪奇袭者', zh_tw = '機槍襲擊者' },
    { pat = 'conscript flamer', tier = 'normal', en = 'PYRO TROOPER', zh_cn = '炙焰装甲兵', zh_tw = '焰火騎兵' },
    { pat = 'conscript shotgun', tier = 'normal', en = 'PYRO TROOPER', zh_cn = '炙焰装甲兵', zh_tw = '焰火騎兵' },
    { pat = 'conscript ivory legion', tier = 'normal', en = 'PYRO TROOPER', zh_cn = '炙焰装甲兵', zh_tw = '焰火騎兵' },
    { pat = 'pyro trooper', tier = 'normal', en = 'PYRO TROOPER', zh_cn = '炙焰装甲兵', zh_tw = '焰火騎兵' },
    { pat = 'soldier jumppack', tier = 'elite', en = 'JET BRIGADE DEVASTATOR', zh_cn = '喷气旅蹂躏者', zh_tw = '噴氣旅破壞者' },
    { pat = 'conscript commander jump', tier = 'normal', en = 'JET BRIGADE COMMISSAR', zh_cn = '喷气旅机械统帅', zh_tw = '噴射隊統帥' },
    { pat = 'conscript jump melee', tier = 'normal', en = 'JET BRIGADE RAIDER', zh_cn = '喷气旅奇袭者', zh_tw = '噴射隊襲擊者' },
    { pat = 'conscript jump', tier = 'normal', en = 'JET BRIGADE TROOPER', zh_cn = '喷气旅装甲兵', zh_tw = '噴射隊騎兵' },
    { pat = 'conscript commander', tier = 'normal', en = 'COMMISSAR', zh_cn = '机械统帅', zh_tw = '統帥' },
    { pat = 'conscript elite', tier = 'normal', en = 'MARAUDER', zh_cn = '劫掠者', zh_tw = '掠奪者' },
    { pat = 'conscript', tier = 'normal', en = 'TROOPER', zh_cn = '装甲兵', zh_tw = '騎兵' },
    { pat = 'soldier', tier = 'elite', en = 'DEVASTATOR', zh_cn = '蹂躏者', zh_tw = '破壞者' },
    { pat = 'cyborg elite rusher', tier = 'elite', en = 'RADICAL', zh_cn = '激进先锋', zh_tw = '激進份子' },
    { pat = 'cyborg elite', tier = 'elite', en = 'AGITATOR', zh_cn = '惑乱者', zh_tw = '煽動者' },
    { pat = 'cyborg hound', tier = 'normal', en = 'CYBORG HOUND', zh_cn = '生化猎犬', zh_tw = '生化獵犬' },
    { pat = 'radical', tier = 'elite', en = 'RADICAL', zh_cn = '激进先锋', zh_tw = '激進份子' },
    { pat = 'agitator', tier = 'elite', en = 'AGITATOR', zh_cn = '惑乱者', zh_tw = '煽動者' },
    { pat = 'turret', tier = 'elite', en = 'CANNON TURRET', zh_cn = '炮塔', zh_tw = '砲塔' },
    { pat = 'colony spawner', tier = 'heavy', en = 'BULK FABRICATOR', zh_cn = '巨型构筑者', zh_tw = '巨型製造廠' },
    { pat = 'bulk fabricator', tier = 'heavy', en = 'BULK FABRICATOR', zh_cn = '巨型构筑者', zh_tw = '巨型製造廠' },
    { pat = 'spawner factory', tier = 'heavy', en = 'AUTOMATON FABRICATOR', zh_cn = '机器人构筑者', zh_tw = '機器人製造廠' },
    { pat = 'spawner', tier = 'heavy', en = 'AUTOMATON FABRICATOR', zh_cn = '机器人构筑者', zh_tw = '機器人製造廠' },

    -- Illuminate
    { pat = 'illuminate war machine', tier = 'heavy', en = 'LEVIATHAN', zh_cn = '利维坦', zh_tw = '利維坦' },
    { pat = 'illuminate turret wm cannon', tier = 'heavy', en = 'LEVIATHAN', zh_cn = '利维坦', zh_tw = '利維坦' },
    { pat = 'illuminate warmachine', tier = 'heavy', en = 'LEVIATHAN', zh_cn = '利维坦', zh_tw = '利維坦' },
    { pat = 'tripod', tier = 'heavy', en = 'HARVESTER', zh_cn = '猎杀器', zh_tw = '收割機' },
    { pat = 'illuminate attack ship', tier = 'heavy', en = 'STINGRAY', zh_cn = '刺魟', zh_tw = '魟艦' },
    { pat = 'illuminate dropship', tier = 'heavy', en = 'WARP SHIP', zh_cn = '穿梭舰', zh_tw = '傳送艇' },
    { pat = 'bodyhorror helmetguy', tier = 'heavy', en = 'CRUSHER', zh_cn = '粉碎者', zh_tw = '粉碎者' },
    { pat = 'crusher', tier = 'heavy', en = 'CRUSHER', zh_cn = '粉碎者', zh_tw = '粉碎者' },
    { pat = 'exomech melee', tier = 'heavy', en = 'VERACITOR', zh_cn = '证真者', zh_tw = '真實者' },
    { pat = 'veracitor', tier = 'heavy', en = 'VERACITOR', zh_cn = '证真者', zh_tw = '真實者' },
    { pat = 'exomech ranged', tier = 'heavy', en = 'GATEKEEPER', zh_cn = '御门者', zh_tw = '守門者' },
    { pat = 'gatekeeper', tier = 'heavy', en = 'GATEKEEPER', zh_cn = '御门者', zh_tw = '守門者' },
    { pat = 'outcast seeker', tier = 'normal', en = 'OUTCAST SEEKER', zh_cn = '逐觅光弃者', zh_tw = '光棄追尋者' },
    { pat = 'outcast slasher', tier = 'normal', en = 'OUTCAST SLASHER', zh_cn = '狂刃光弃者', zh_tw = '光棄殺戮者' },
    { pat = 'outcast tracker', tier = 'normal', en = 'OUTCAST TRACKER', zh_cn = '循踪光弃者', zh_tw = '光棄追蹤者' },
    { pat = 'baneful sentinel', tier = 'elite', en = 'BANEFUL SENTINEL', zh_cn = '祸患光能哨兵', zh_tw = '邪惡哨兵' },
    { pat = 'prophet illusionist', tier = 'heavy', en = 'PROPHET ILLUSIONIST', zh_cn = '先知幻光大师', zh_tw = '先知幻光大師' },
    { pat = 'zealot', tier = 'elite', en = 'ZEALOT', zh_cn = '狂热战士', zh_tw = '狂熱者' },
    { pat = 'bodyhorror bladed', tier = 'elite', en = 'FLESHMOB', zh_cn = '肉瘤体', zh_tw = '血肉暴徒' },
    { pat = 'meatglue', tier = 'elite', en = 'FLESHMOB', zh_cn = '肉瘤体', zh_tw = '血肉暴徒' },
    { pat = 'jet champion', tier = 'elite', en = 'ELEVATED OVERSEER', zh_cn = '崇高监视者', zh_tw = '高級監督者' },
    { pat = 'beamer champion', tier = 'elite', en = 'CRESCENT OVERSEER', zh_cn = '新月监视者', zh_tw = '新月監督者' },
    { pat = 'illuminate guy staff', tier = 'elite', en = 'OVERSEER', zh_cn = '监视者', zh_tw = '監督者' },
    { pat = 'observer', tier = 'normal', en = 'WATCHER', zh_cn = '守望者', zh_tw = '看守者' },
    { pat = 'corrupted', tier = 'normal', en = 'VOTELESS', zh_cn = '无票者', zh_tw = '無權者' },
    { pat = 'shield forcefield', tier = 'normal', en = 'ENERGY SHIELD', zh_cn = '能量护盾', zh_tw = '能量護盾' },
    { pat = 'hexagon shield', tier = 'normal', en = 'ENERGY SHIELD', zh_cn = '能量护盾', zh_tw = '能量護盾' },

    -- Terminids
    { pat = 'hive lord', tier = 'heavy', en = 'HIVE LORD', zh_cn = '霸王虫', zh_tw = '霸王蟲' },
    { pat = 'dragon', tier = 'heavy', en = 'DRAGONROACH', zh_cn = '蟑龙', zh_tw = '龍蟑' },
    { pat = 'charger burrower', tier = 'heavy', en = 'RUPTURE CHARGER', zh_cn = '爆裂强袭虫', zh_tw = '裂破衝鋒蟲' },
    { pat = 'rupture charger', tier = 'heavy', en = 'RUPTURE CHARGER', zh_cn = '爆裂强袭虫', zh_tw = '裂破衝鋒蟲' },
    { pat = 'charger acid', tier = 'heavy', en = 'SPORE CHARGER', zh_cn = '孢子强袭虫', zh_tw = '孢子衝鋒蟲' },
    { pat = 'spore charger', tier = 'heavy', en = 'SPORE CHARGER', zh_cn = '孢子强袭虫', zh_tw = '孢子衝鋒蟲' },
    { pat = 'charger bull', tier = 'heavy', en = 'CHARGER BEHEMOTH', zh_cn = '巨兽级强袭虫', zh_tw = '巨型衝鋒蟲' },
    { pat = 'charger tier2', tier = 'heavy', en = 'CHARGER BEHEMOTH', zh_cn = '巨兽级强袭虫', zh_tw = '巨型衝鋒蟲' },
    { pat = 'boomer burrower', tier = 'elite', en = 'RUPTURE SPEWER', zh_cn = '爆裂喷涌虫', zh_tw = '裂破嘔吐蟲' },
    { pat = 'rupture spewer', tier = 'elite', en = 'RUPTURE SPEWER', zh_cn = '爆裂喷涌虫', zh_tw = '裂破嘔吐蟲' },
    { pat = 'boomer nurser', tier = 'elite', en = 'NURSING SPEWER', zh_cn = '抚育喷涌虫', zh_tw = '噴射蟲' },
    { pat = 'boomer', tier = 'elite', en = 'BILE SPEWER', zh_cn = '吐酸喷涌虫', zh_tw = '膽汁噴吐蟲' },
    { pat = 'warrior big tier2', tier = 'elite', en = 'ALPHA COMMANDER', zh_cn = '阿尔法指挥官', zh_tw = '阿爾法蟲族指揮官' },
    { pat = 'warrior big', tier = 'elite', en = 'BROOD COMMANDER', zh_cn = '虫族指挥官', zh_tw = '蟲族指揮官' },
    { pat = 'warrior tier 2 guard', tier = 'elite', en = 'HIVE GUARD', zh_cn = '虫窝护卫', zh_tw = '守穴蟲' },
    { pat = 'warrior plus', tier = 'elite', en = 'HIVE GUARD', zh_cn = '虫窝护卫', zh_tw = '守穴蟲' },
    { pat = 'brood warden', tier = 'elite', en = 'BROOD WARDEN', zh_cn = '虫族守卫', zh_tw = '蟲族看守者' },
    { pat = 'warrior acid', tier = 'normal', en = 'BILE WARRIOR', zh_cn = '吐酸武斗虫', zh_tw = '膽汁武鬥蟲' },
    { pat = 'warrior burrower', tier = 'normal', en = 'RUPTURE WARRIOR', zh_cn = '爆裂武斗虫', zh_tw = '裂破武鬥蟲' },
    { pat = 'predator hunter', tier = 'normal', en = 'PREDATOR HUNTER', zh_cn = '掠食追猎虫', zh_tw = '掠食者狩獵蟲' },
    { pat = 'predator stalker', tier = 'elite', en = 'PREDATOR STALKER', zh_cn = '掠食追踪虫', zh_tw = '掠食者跟蹤蟲' },
    { pat = 'scavenger spitter', tier = 'normal', en = 'BILE SPITTER', zh_cn = '吐酸虫', zh_tw = '膽汁噴吐幼蟲' },
    { pat = 'scavenger gloom', tier = 'normal', en = 'SPORE BURST SCAVENGER', zh_cn = '孢裂食腐虫', zh_tw = '孢裂清掃蟲' },
    { pat = 'impaler tentacle', tier = 'heavy', en = 'IMPALER', zh_cn = '穿刺虫', zh_tw = '穿刺蟲' },
}


return {
    I18N = I18N,
    WEAPONS = WEAPONS,
    WEAPON_FP = WEAPON_FP,
    ENEMIES = ENEMIES,
    SOURCE_TYPE_WEAPONS = SOURCE_TYPE_WEAPONS,
    TYPE_HASH_ENEMIES = TYPE_HASH_ENEMIES,
    SOURCE_TYPE_NAMES = SOURCE_TYPE_NAMES,
    TYPE_HASH_ENEMY_NAMES = TYPE_HASH_ENEMY_NAMES,
    INTERNAL_ENEMIES = INTERNAL_ENEMIES,
}
