# BF4 Kill Feedback (`v1.2.7`)

[简体中文](#简体中文) | [English](#english)

![HUD Preview](docs/preview_hud.png)
![Ribbons Showcase](docs/preview_ribbons.png)

---

<a id="简体中文"></a>

## 简体中文

为《绝地潜兵 2》（Helldivers 2）打造的高还原《战地 4》（Battlefield 4）多人模式 HUD 击杀反馈、16 种原生 GPU 贴图勋带、准星命中/击杀标记与《战地 2042》连杀升调音效插件。

### 核心特性

1. **战地 4 两阶段打字机击杀得分条**
   - 第一阶段打印 `敌人击毙  100`，短暂延迟后扫字切换为 `[武器名称] 敌人名称  100`（敌人名称高亮显示）。
   - 底部最多同时保留可调行数（默认 7 行，支持 `2`–`12` 行），多杀时平滑上推滚动；1 秒内爆发击杀超过设定行数时自动压缩早期额外奖励行（总分仍完整保留），仅保留最后设定行数与末次击杀奖励；停留结束时**光标自右向左逐字擦除**。
   - **原生击杀归因与载具/设施追踪**：在 HD2 Data Hub 0.7.0 下自动启用 `kill_attributed`（结合 `means.kind / type / name / confidence` 与 `entity_killed` 自动去重，向下兼容 0.6.6），支持高伤害秒杀/灰飞烟灭单位名称恢复（`entity_died` + `D.entities()` 近场追踪 + `entity_damaged` 关联）、机器人构筑者 / 巨型构筑者 / 光能穿梭舰摧毁提示、喷气旅与炽灼部队全单位识别、致命部件防重复/防漏计归因、毒气/燃烧持续伤害（16m 爆炸区域归因）、`爆炸桶`、友方炮塔过滤，以及外骨骼（`EXO-45` / `EXO-49` / `EXO-51` / `EXO-55`）与坦克（`TD-220 堡垒` / `TD-110 风暴漩涡`）击杀与踩踏识别。

2. **16 种原生 `512×256` GPU 贴图战地4勋带**
   - 使用 `gui_assets.py` 将 16 张高清勋带打包为原生 DDS 贴图与材质，配合 `cv:image()` 硬件滤波渲染。
   - 动画效果：勋带名称在图标**上方**由左向右逐字打印（带发光光标），勋带图标从小到大缩放弹出，随后图文同步淡出；多勋带自动队列依次播放。

   | 勋带 | 触发条件 | 阈值 |
   |---|---|---|
   | 反坦克勋带 | 击杀重型单位 | 每 `1` 个 |
   | 轨道火力勋带 | 轨道战略配备击杀 | 每 `20` 杀 |
   | 飞鹰勋带 | 飞鹰战略配备击杀 | 每 `20` 杀 |
   | 外骨骼勋带 | 外骨骼装甲击杀 / 踩踏 | 每 `20` 杀 |
   | 主战坦克勋带 | `TD-220 堡垒` / `TD-110 风暴漩涡` 击杀 | 每 `20` 杀 |
   | 哨戒炮勋带 | 哨戒炮 / 固定炮台 / 护卫犬 / 特斯拉塔击杀 | 每 `20` 杀 |
   | 设施摧毁勋带 | 摧毁虫洞 / 制造厂 / 传送舰（`bughole_destroyed`） | 每 `3` 个 |
   | 爆破勋带 | 爆炸类武器击杀（弩、发射器、机炮、便携地狱火等） | 每 `10` 杀 |
   | 能量武器勋带 | 电弧 / 激光 / 等离子武器击杀 | 每 `10` 杀 |
   | 支援武器勋带 | 其他支援武器击杀（机枪、反器材、喷火器、磁轨炮等） | 每 `10` 杀 |
   | 突击步枪勋带 | `AR-*` / `BR-14` / `StA-52` 击杀 | 每 `10` 杀 |
   | 精确射手步枪勋带 | 非爆炸类 `R-*` 射手步枪击杀 | 每 `10` 杀 |
   | 冲锋枪勋带 | `SMG-*` / `StA-11` / `MP-98` 击杀 | 每 `10` 杀 |
   | 霰弹枪勋带 | `SG-*` 霰弹枪击杀 | 每 `10` 杀 |
   | 手枪勋带 | 非爆炸/非能量类 `P-*` 副武器击杀 | 每 `10` 杀 |
   | 近战勋带 | 近战攻击或 `CQC-*` 近战武器击杀 | 每 `5` 杀 |

3. **《战地 2042》MS-ADPCM 连杀升调音效 + 独立勋带提示音**
   - 采用 MDL3 dev.67 原生 48 kHz 立体声 MS-ADPCM 压缩音频资产（体积缩减约 74%），连续击杀时尾段自动升调（最多 8 级）。
   - 达成勋带时同步播放专属 `获得勋带` 音效。
   - 在 `ModOptionsMenu` 中提供**独立开关**：`击杀/命中音效`（`bf4_kf_sfx_enabled`）、`持续性伤害音效（火/毒）`（`bf4_kf_dot_sfx_enabled`）与`勋带音效`（`bf4_kf_ribbon_sfx_enabled`）可分别单独开启或关闭。

4. **准星命中/击杀标记、原版 HUD 屏蔽可选项与三语本地化**
   - 命中白色短标记、击杀红色外弹标记，支持跟随动态瞄准点及**命中反馈大小**（`bf4_kf_hitmarker_scale`，`0.5`–`2.0`）缩放调节。
   - 提供两个 Mod 管理器**可选补丁**：
     - **屏蔽原版命中反馈（Hide Vanilla Hitmarker）**：隐藏游戏原版准星命中贴图，避免与本 Mod 准星反馈重叠。
     - **屏蔽原版连杀提示（Hide Vanilla Killstreak）**：隐藏游戏原版底部连杀骷髅图标与 `x连杀` 计数文本（支持全部 15 种游戏语言）。
     > **兼容性提示**：若同时使用其他修改原版 HUD 图集或游戏语言文本表（strings）的 Mod，请按需勾选上述可选补丁，避免资源覆盖冲突。
   - 内置官方简体中文 / 繁體中文 / English 三语名称库，并在 `ModOptionsMenu` 提供总开关、语言切换（`Auto / SC / TC / EN`）、字号、总显示行数、出现/消失独立动画速度、小箭头、垂直位置、准星开关与大小、击杀/命中/持续伤害/勋带音效独立开关、音效音量、勋带开关/大小/位置及船上测试预览。

### 环境依赖与安装

- **前置依赖**：`MDL3 3.6.0+` / `3.0.0-dev.67+` 与 `HD2 Data Hub 0.7.5`（向下兼容 `0.6.6`）
- **安装方式**：从 [Releases](../../releases) 下载最新的 `BF4_Kill_Feedback_v1.2.7.zip`（**切勿**下载 GitHub 页面的 `Code -> Download ZIP` 或 `Source code (zip)` 源码包，源码包不含 `core/` 补丁目录，Mod 管理器无法识别），使用 Mod 管理器导入，按需勾选可选补丁后**部署（Deploy）**。
  > **注意**：由于本 Mod 包含原生 `.gpu_resources` 勋带贴图，请务必通过 Mod 管理器部署后进入游戏测试；若在未部署状态下于 MDL 面板直接热启动，贴图将无法加载。
- **卸载**：在 Mod 管理器中停用并重新部署即可。

### 开源协议

本项目采用 **MIT + NO CLAUDE License（MITNC-1.0 / `LicenseRef-MITNC-1.0`）** 授权，详情见 [LICENSE](LICENSE)。

---

<a id="english"></a>

## English

A Battlefield 4 multiplayer-style kill/score feed, 16 native GPU-textured BF4 Ribbons, crosshair hit/killmarkers, and Battlefield 2042 streak pitch-up SFX mod for **Helldivers 2**.

### Features

1. **BF4 Two-Phase Typewriter Kill & Score Feed**
   - Prints `ENEMY KILLED  100`, then sweeps into `[WEAPON NAME] ENEMY NAME  100` after a short delay.
   - Smooth upward scrolling stack (configurable `2`–`12` lines, default `7`) with a **right-to-left reverse cursor erase** animation on fade; burst kills exceeding `Max Feed Lines` within 1s automatically compress earlier bonus lines while preserving `score_total`.
   - **Native Attribution, Overkill Recovery, Structure & Sub-Part Tracking**: Automatically enables HD2 Data Hub 0.7.0 `kill_attributed` (`means.kind / type / name / confidence`, deduplicated with `entity_killed`, backward compatible with 0.6.6), overkill/vaporization enemy-name recovery (`entity_died` + `D.entities()` near explosion/aim impact + `entity_damaged`), Automaton Fabricator / Bulk Fabricator & Illuminate Warp Ship destruction feeds, full Jet Brigade & Incineration Corps unit names, lethal sub-part deduplication/parent credit resolution, gas/incendiary DoT zone attribution (16m radius), `EXPLOSIVE BARREL`, friendly turret filtering, and Exosuit (`EXO-45` / `EXO-49` / `EXO-51` / `EXO-55`) / Tank (`TD-220 BASTION` / `TD-110 MAELSTROM`) kill and stomp tracking.

2. **16 Native `512×256` GPU-Textured BF4 Ribbons**
   - Packed as native DDS textures & GUI materials via `gui_assets.py` and rendered with hardware filtering via `cv:image()`.
   - Animation: Ribbon title types left-to-right with a glowing cursor **above** the ribbon icon while the icon scales up smoothly (`0.20× → 1.06× → 1.00×`), then both fade out together via an ordered FIFO queue.

   | Ribbon | Trigger Condition | Threshold |
   |---|---|---|
   | Anti-Tank Ribbon | Heavy unit kills | Every `1` kill |
   | Orbital Strike Ribbon | Orbital stratagem kills | Every `20` kills |
   | Eagle Strike Ribbon | Eagle stratagem kills | Every `20` kills |
   | Exosuit Ribbon | Exosuit kills / stomps | Every `20` kills |
   | Main Battle Tank Ribbon | `TD-220 Bastion` / `TD-110 Maelstrom` kills | Every `20` kills |
   | Sentry Ribbon | Sentries / Emplacements / Guard Dogs / Tesla Tower kills | Every `20` kills |
   | M-COM Destroyer Ribbon | Bug holes / Fabricators / Warp Ships destroyed | Every `3` destructions |
   | Demolition Ribbon | Explosive weapons (Crossbow, Eruptor, Launchers, Autocannon, Hellbomb, etc.) | Every `10` kills |
   | Energy Weapon Ribbon | Arc / Laser / Plasma weapons | Every `10` kills |
   | Support Weapon Ribbon | Other support weapons (MGs, AMR, Flamethrower, Railgun, etc.) | Every `10` kills |
   | Assault Rifle Ribbon | `AR-*` / `BR-14` / `StA-52` kills | Every `10` kills |
   | DMR Ribbon | Non-explosive `R-*` marksman rifles | Every `10` kills |
   | PDW Ribbon | `SMG-*` / `StA-11` / `MP-98` kills | Every `10` kills |
   | Shotgun Ribbon | `SG-*` shotguns | Every `10` kills |
   | Handgun Ribbon | Non-explosive / non-energy `P-*` sidearms | Every `10` kills |
   | Melee Ribbon | Melee attacks or `CQC-*` melee weapons | Every `5` kills |

3. **BF2042 MS-ADPCM Streak Pitch-Up SFX & Independent Ribbon Chime**
   - 48 kHz stereo MS-ADPCM compressed audio assets (~74% smaller footprint) with up to 8-step streak pitch escalation on consecutive kills.
   - Dedicated ribbon-earned chime synchronized with each ribbon popup.
   - **Independent SFX Toggles** in `ModOptionsMenu`: `Kill & Hit SFX` (`bf4_kf_sfx_enabled`), `DoT Hit SFX (Fire / Gas)` (`bf4_kf_dot_sfx_enabled`), and `Ribbon SFX` (`bf4_kf_ribbon_sfx_enabled`) can be toggled separately.

4. **Crosshair Hit/Killmarker, Optional Vanilla HUD Suppression & Trilingual `ModOptionsMenu`**
   - White hitmarker and red killmarker with optional dynamic aim-point tracking and adjustable **Hitmarker Size** (`bf4_kf_hitmarker_scale`, `0.5`–`2.0`).
   - Two optional Mod Manager patch options:
     - **Hide Vanilla Hitmarker**: Hides the vanilla crosshair hitmarker texture so it does not overlap with this mod's crosshair markers.
     - **Hide Vanilla Killstreak**: Hides the vanilla bottom killstreak skull icon and `x#COUNT` text across all 15 supported game languages.
     > **Compatibility Note**: If you use other mods that modify the vanilla HUD texture atlas or game localization strings, enable these optional patches selectively to avoid asset conflicts.
   - Official `SC / TC / EN` localization (`Auto / SC / TC / EN`), full `ModOptionsMenu` customization (scale, max feed lines, independent appear/disappear animation speeds, Y-offset, arrow toggle, hitmarker scale, independent kill/hit, DoT & ribbon SFX toggles, SFX volume, ribbon toggles/scale/Y-offset, and in-ship Test Preview).

### Requirements & Installation

- **Requirements**: `MDL3 3.6.0+` / `3.0.0-dev.67+` and `HD2 Data Hub 0.7.5` (backward compatible with `0.6.6`)
- **Installation**: Download `BF4_Kill_Feedback_v1.2.7.zip` from [Releases](../../releases) (**do NOT** download `Code -> Download ZIP` or `Source code (zip)`, which do not contain the `core/` patch folder and cannot be imported into Mod Managers), import it into your Mod Manager, select desired optional patches, and **Deploy**.
  > **Note**: Because this mod ships native `.gpu_resources` ribbon textures, it must be deployed through your Mod Manager rather than hot-started undeployed from the MDL library.
- **Uninstall**: Disable the mod in your Mod Manager and re-deploy.

### License

This project is licensed under the **MIT + NO CLAUDE License (MITNC-1.0 / `LicenseRef-MITNC-1.0`)**. See [LICENSE](LICENSE) for details.
