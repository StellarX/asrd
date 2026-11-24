# EscortVIP 挑战指南

> 适用版本：`asrd_points_challenge.vpk` 内全部 9 个挑战版本（其中 `Swarm RNG6 C2 Elite WB Hordes`、`Swarm C2 Elite WB Hordes` 为无护送变体，`Swarm RNG6 C2 Elite WB Hordes Revive`、`Swarm C2 Elite WB Hordes Revive` 为无护送 + 倒地可复活变体）。
> 线上版（掘金）：https://juejin.cn/spost/7707116602840924223
> 本文数据全部来自挑战脚本常量与逻辑（`challenge_asrd_points_c3_hordes.nut` 为基准）、九份 `resource/challenges/*.txt` 的 convar 配置以及各版本 `challenge_asrd_points_*.nut` 的差异。九套脚本共用同一套逻辑，差异只在常量、注释头与五个开关：**精英波间隔**（现存 8 个正式版均为 10~15 秒；任务节点期间统一 5 秒）；**倒地机制**（`C3 WB Hordes Revive`、`Swarm C2 Elite WB Hordes Revive` 与 `Swarm RNG6 C2 Elite WB Hordes Revive` 把 `ESCORT_REVIVE_MODE` 设为 `true`，倒地队员可被扶起、不再被脚本补刀，见 2.3，配置上是 `rd_allow_revive 1`）；**普通怪移速**（`C2 Elite WB Hordes` 与 RNG6 版把普通异形移速对齐官方 ASBI，见 5.5；C3 两版保持引擎默认 1.0）；**精英倍率**（C2 三只精英单独调低，见 5.5）；**护送总开关**（`Swarm RNG6 C2 Elite WB Hordes`、`Swarm C2 Elite WB Hordes` 把 `ESCORT_ENABLED` 置为 `false`，整套要员护送关闭，见下方版本表）。梦魇虫（见 4.9）在九个版本里逻辑相同。

---

## 一、挑战概览

复刻原 SourceMod「积分挑战 + 护送要员」服务器玩法，纯 VScript 实现，不需要 SourceMod。

### 版本命名规则（后缀速查）

挑战名由几个可自由组合的标签拼成，看懂标签就知道差异在哪：

| 标签 | 含义 | 具体做法 | 当前哪些版本带 |
|---|---|---|---|
| **C2 / C3** | 刷怪量档位（`rd_carnage_scale`） | C2 = 每个 spawner 出怪量 ×2；C3 = ×3。只影响引擎原生 horde 的数量，不影响脚本精英波 | C2 全系 / C3 全系 |
| **WB** | Weapons Balancing（武器平衡） | 全局：弱武器伤害上调（步枪/霰弹/手枪等），强化道具数值；所有版本共有 | 全部（除 Test） |
| **Hordes** | 精英波高频 | 精英波间隔从基准 **20~40 秒**收紧到 **10~15 秒**（任务节点期间都加速到 5 秒）。**当前保留的正式版本全部是 Hordes 档**，所以这个后缀已不再区分版本 | 全部（除 Test） |
| **Elite** | 普通异形按 ASBI 精英难度对齐 | 普通怪移速/攻击力对齐官方 ASBI（`ASBI_SPEED_ONLY` / `ASBI_NORMAL_DAMAGE`），不是"多刷精英"；另带独有的寄生爪虫波次（见 5.5 / 4.17） | C2 Elite / RNG6 C2 Elite / Swarm C2 Elite |
| **Revive** | 倒地可扶起 | `ESCORT_REVIVE_MODE true` + `rd_allow_revive 1`：VIP/保镖倒地后流血期间队友可扶起，不再立即补刀阵亡（见 2.3） | C3 Hordes Revive / Swarm C2 Elite WB Hordes Revive / Swarm RNG6 C2 Elite WB Hordes Revive |
| **RNG6** | 叠加 RNG6 三项随机特性 | 开局随机散布物件/虫群、概率封路、运行时随机小潮（详见 `RNG6_随机特性分析.md`）；另加**引擎层开局预刷**（普通爪虫 15 / 萨满 3 / 喷射虫 5 等，见 5.1b） | RNG6 C2 Elite / Swarm RNG6 C2 Elite |

**组合示例**：`EscortVIP C2 Elite WB Hordes` = C2 刷怪量 ×2 + 武器平衡 + 精英波 10~15 秒 + 普通怪对齐 ASBI（不是只刷精英）；`EscortVIP C3 WB Hordes Revive` = C3 刷怪量 ×3 + 武器平衡 + 精英波 10~15 秒 + 倒地可扶起。

> 注：原 `C2 WB Fast Hordes` / `C3 WB Fast Hordes`（普通怪整体移速 ×1.4）两个版本已于 2026-11-19 从包中移除；现存版本里只有 Elite 系会调整普通怪移速（爪虫 1.9 倍 + 加速度 10，盾虫/迫击/收割者回原版 1.0）。

| 版本 | 刷怪量 | 倒地机制 | 说明 |
|---|---|---|---|
| EscortVIP C2 Elite WB Hordes | `rd_carnage_scale 2` | 关闭（`rd_allow_revive 0`） | **以 C2 为底，把普通异形（不含精英）移速与攻击力对齐官方 ASBI**：爪虫/寄生虫实际 1.9 倍 + 加速度 10；盾虫/炮浆虫/收割者 speedboost 回到 1.0；普通异形近战伤害补回人数难度下调差额；刷怪距离 800/1500、director relaxed 10~30 秒；独有第 13 种波次「寄生爪虫」（见 5.6 / 4.17） |
| Swarm C2 Elite WB Hordes | `rd_carnage_scale 2` | 关闭（`rd_allow_revive 0`） | **C2 Elite 的无护送变体**：`ESCORT_ENABLED false`，不点名 VIP、不因 VIP 阵亡判负、无 VIP 血量 0.8 倍 / 爆发 / 辨识特效 / 滑倒 / 击倒奖惩，任务按引擎原生规则判定（全灭/超时/目标失败才判负）；刷怪、普通异形对齐 ASBI、寄生爪虫波次与积分购买与上一行完全一致 |
| Swarm C2 Elite WB Hordes Revive | `rd_carnage_scale 2` | 开启（`rd_allow_revive 1`） | **C2 Elite 的无护送 + 倒地可复活变体**：`ESCORT_ENABLED false` + `ESCORT_REVIVE_MODE true`，无 VIP 机制与上一行完全一致；差别只有队员血量归零后**进入倒地、可被队友扶起**（脚本 `TickDownedRule` 不再对倒地队员补刀），其余刷怪、RNG、积分购买均与上一行相同 |
| **EscortVIP RNG6 C2 Elite WB Hordes** | `rd_carnage_scale 2` | 关闭（`rd_allow_revive 0`） | **在 C2 Elite 基础上叠加 RNG6 三项随机特性**：开局一次性随机散布（爆桶 / 辐射桶 / 木箱 / 纸箱 / 岩石 / 虫群 / 火 / 蛋 / 生物质）、地图固定坐标 60% 概率封路 + 全图 30% 门上锁、每 20~45 秒 `asw_alien_horde 7` + 2088 复合 11 类随机小潮（drone 小潮关闭）。**另有引擎层开局预刷**（`rd_prespawn_scale 1`）：普通爪虫 15 / 萨满 3 / 喷射虫 5 / 寄生虫 4 / 自爆虫 3 / 炮浆虫 2 / 盾虫 2 / 收割者 1 / 精英爪虫 1，散落在离出生点 1000 单位外的休眠位置（见 5.1b）。峰值虫量明显更高 |
| Swarm RNG6 C2 Elite WB Hordes | `rd_carnage_scale 2` | 关闭（`rd_allow_revive 0`） | **RNG6 C2 Elite 的无护送变体**：`ESCORT_ENABLED false`，不点名 VIP、不因 VIP 阵亡判负、无 VIP 血量 0.8 倍 / 爆发 / 辨识特效 / 滑倒 / 击倒奖惩，任务按引擎原生规则判定（全灭/超时/目标失败才判负）；刷怪、RNG6 随机（含引擎层开局预刷）与积分购买与上一行完全一致 |
| Swarm RNG6 C2 Elite WB Hordes Revive | `rd_carnage_scale 2` | 开启（`rd_allow_revive 1`） | **RNG6 C2 Elite 的无护送 + 倒地可复活变体**：`ESCORT_ENABLED false` + `ESCORT_REVIVE_MODE true`，无 VIP 机制与上一行完全一致；差别只有队员血量归零后**进入倒地、可被队友扶起**（脚本 `TickDownedRule` 不再对倒地队员补刀），其余 RNG6 随机、刷怪与积分购买均与上一行相同 |
| EscortVIP C3 WB Hordes | `rd_carnage_scale 3` | 关闭（`rd_allow_revive 0`） | C3 标准虫量，精英波间隔 10~15 秒 |
| EscortVIP C3 WB Hordes Revive | `rd_carnage_scale 3` | 开启（`rd_allow_revive 1`） | C3 标准虫量，精英波 10~15 秒，倒地保镖可被扶起 |
| EscortVIP Test (Fist Damage) | — | — | 拳套伤害测试版 |
核心循环：**击杀虫族 → 全队共享积分 → 用积分买强化/火力 → 保住护送目标走完关卡**。

九个版本都额外带一条**独立的梦魇虫刷新轨**（**每 120~240 秒随机刷 1 只**；场上可以同时存在多只，见 4.9 / 5.1），与引擎 horde、定向精英波并行。

### 消息语言（中英双语）

挑战介绍与**所有**游戏内提示（全服播报、私聊、`#buy` 帮助、任务详情购买说明）都是双语：
**中文在前，空一格，紧跟英文**。

- 例：`检测到泰坦自爆虫！ Titan Boomer detected!`
- 例：`护送成功！VIP安全抵达，干得漂亮！ Escort complete! VIP extracted safely, well done!`
- 脚本写法：统一走 `BroadcastBN(中文, 英文)` / `ReplyBN(player, 中文, 英文)`；英文传 `""` 则只显示中文。
- 精英来袭文案拆成两张同下标表：`ELITE_SPAWN_MSG`（中文）/ `ELITE_SPAWN_MSG_EN`（英文）。
- 武器名同样有中英两份：`WEAPON_NAMES` / `WEAPON_NAMES_EN`，空投表用 `name` / `name_en`。
- **例外**：HUD 常驻状态行（积分/强化/护甲/护送/护盾）保持中文单语——它是窄条覆盖层，双语会把行撑爆。

---

## 二、护送机制（VIP）

### 2.1 点名规则

- 开局从**存活玩家**中随机点名，数量按在场人数固定：
  - **单人局（1 人）不点名**（见 2.4），VIP 数为 0。
  - **2~8 人局：1 名**。
  - **9 人及以上局：2 名**。
- 开局时统计的就是总玩家数；若中途有人阵亡后重新点名，按当时存活人数重算（规则同上）。
- **补选**：护送对象离开服务器导致名单清空时，从剩余存活玩家中按同一规则补选（2~8 人补 1 名、9 人及以上补 2 名），同样按同一套规则设定血量。
- **强化战士（新增，当前暂时禁用）**：开局点名 VIP 的同时，在**剩余人员（非 VIP）**中随机指定 1 名「强化战士」，血量原生 **2 倍**、移速与特效对齐 VIP 爆发后（见 2.7）。（当前 `POWER_WARRIOR_ENABLED = false`，本局不再指定。）
  - 单人局不指定；2 人局 = 1 VIP + 1 强化战士；3 人及以上从剩余人员随机 1 名。
  - 只在**开局点名**时指定一次，补选或中途加入不会重选。
- **点名后私聊**：选完 VIP 后按身份单独通知每位玩家（除全体广播外）——
  - VIP 收到：`你是 VIP，阵亡则任务失败。`
  - 强化战士收到：`你是强化战士，属性与特效同 VIP 爆发后一致，协助护送 VIP`
  - 其他非 VIP 收到：`你是护送人员，护送VIP到达终点`
  - 补选时同样按新名单重新通知。
- **辨识特效（有 VIP 的 5 个版本，所有玩家可见）**：VIP 使用游戏原生粒子，普通护送状态为
  `powerup_increased_speed`，保镖全灭触发 VIP 爆发后切换为 `mortar_explosion_ground_flash`。
  两款都按原生默认尺寸派发，不再使用自定义 PCF、CP1 或候选轮换。
  - 实现走 `hVip.DispatchParticleEffect(name)`，粒子绑定 VIP 实体；每 **0.5 秒**先停止同名旧实例再补发，
    避免叠出残影。普通 → 爆发切换时会先停掉两种旧效果，再只显示当前状态的效果。
  - revive 版本中，VIP 倒地等待救援时血量仍大于 0，因此特效继续保留；真正阵亡、换人、关闭标记或任务结束时，
    两种粒子都会停止。倒地后扶起不会改变普通/爆发状态。
- **相关常量**：`VIP_FX_ENABLE` 是总开关，`VIP_FX_MARKER` 控制脚下标记，
  `VIP_FX_PARTICLE_NORMAL` / `VIP_FX_PARTICLE_BURST` 定义双状态粒子，`VIP_FX_REFRESH_SECS = 0.5` 控制补发间隔。

### 2.2 属性

- 最大血量 = **原生血量 × 0.8**（`ESCORT_HP_RATIO 0.8`）。原生血量 = 点名时的最大血量减去已应用的强化增量
  （每级 `POWER_HP_STEP` 10 点），所以 100 血的队员当 VIP 就是 **80 血**；VIP 也不吃强化加成。
  保镖全灭后的爆发见 2.6（爆发后 = 原生血量 × 2）。
- 移速 = **本人原生移速的 0.9 倍**（`VIP_SLOW_SPEED 0.9`）：比谁都慢，逼保镖回头护驾。
  `m_fSpeedScale` 只是 `MaxSpeed()` 的乘数（`asw_marine_shared.cpp:355`：本人敏捷技能移速 × `m_fSpeedScale`），
  所以 0.9 是「该角色**自己**移速的 0.9 倍」——各角色、各人的敏捷技能点差异都按比例原样保留，
  不会被压成同一个固定速度。保镖全灭后的 1.2 倍爆发见 2.6。
- 护送目标**不参与强化购买**（等级加成对 VIP 无效）。
- HUD 上以 `名字 血量xx%` 显示，**每位护送对象独占一行**（多 VIP 时逐行往下排）。

### 2.3 倒地与失败

| 版本 | VIP 血量归零 | 普通队员血量归零 |
|---|---|---|
| C3 Hordes 系列 | 直接阵亡 → **任务失败** | 直接阵亡 |
| C3 revive / revive / Hordes revive | 进入倒地流血，可被救援 | **进入倒地，可被扶起（倒地仍算存活）** |
| Swarm C2 Elite WB Hordes Revive / Swarm RNG6 C2 Elite WB Hordes Revive（均无护送目标） | —（不设 VIP） | **进入倒地，可被扶起（倒地仍算存活）** |

- 任意一名护送目标彻底阵亡 → **任务失败**（阵亡后延迟 5 秒才结算，留出提示时间），并**从 5 条调侃文案里随机广播一条**（取代原来的“任务失败！别灰心，再接再厉。”；超时/全灭/objective 失败仍用原文案）。
- 其他原因导致的失败（超时、全队阵亡、objective 失败等引擎判负）同样广播这句鼓励语；两条失败路径共用去重标志，只播报一次。
- 任务正常完成时广播胜利消息，并走统一的任务收尾流程（清理自定义实体、停止主循环）。
- 单人模式下（见 2.4）这两条结局文案都不会播报。

### 2.3.1 击倒奖惩（仅 `C3 WB Hordes Revive`；两个 Swarm Revive 版无护送目标，不触发）

- **友军伤害击倒 VIP → 扣 200 积分**（全队积分池，不足 200 则扣到 0 为止）：
  - 判定依据是"把 VIP 血量打到 0 的那一击"的来源——先被队友蹭一下、随后被虫打倒的情况**不会**误判；
  - 击倒来源是**玩家操控的陆战队员**（含其扔出的手雷等）才扣分；哨戒塔、环境伤害、VIP 自伤不扣；
  - 触发时广播：`某某 友军伤害击倒护送对象 某某，扣除积分 200`。
- **VIP 被虫族击倒、随后被队友扶起 → 奖 100 积分**：
  - 只看击倒来源是否为虫族，扶起者是谁都行（积分为全队共享池）；
  - 判定走引擎的 `marine_revived` 游戏事件（扶起动作完成时 fire），不再依赖轮询 `m_bKnockedOut`——后者在"倒地后极短时间被扶起"时会漏检；`TickEscort` 的轮询保留为兜底，两条路径共用同一张待结算表，**同一次倒地只加一次分**；
  - 触发时广播：`护送对象 某某 被队友扶起，奖励积分 100`。
- `rd_allow_revive 1` 且存在护送目标的版本（`C3 WB Hordes Revive`）有上述击倒奖惩；`Swarm C2 Elite WB Hordes Revive`、`Swarm RNG6 C2 Elite WB Hordes Revive` 虽同样开启倒地，但不点名 VIP、`g_escorts` 为空，击倒奖惩不会触发；其余版本（`rd_allow_revive 0`）不存在击倒：VIP 血量归零即彻底阵亡 → 任务失败，无扣分环节。

### 2.4 单人模式（无 VIP）

- **场上只有 1 名玩家时不启用护送模式**：不点名、不扣血、不做 VIP 判定，正常打通关卡即可，结束时也不播报护送成功 / 失败文案。
- **中途掉到 1 人**：老玩家陆续退出到只剩一人时，脚本会当场撤销护送模式——
  - 若剩下的这位原本是 VIP，**最大血量还原为点名前的值**，当前血量按百分比折算（满血仍然是满血）；
  - 名单清空，HUD 的护送行消失，追踪虫/潜猎虫不再强制追杀 VIP（退回普通索敌）。
- **精英波照常刷**：单人模式下没有 VIP，但精英波（现存版本均为 10~15 秒）、任务节点 5 秒加速、波次广播全部保留；追踪虫/潜猎虫没有要员可追，退回普通索敌（伤害仍为强化后的数值）。梦魇虫的独立刷新（120~240 秒随机）也照常（只受任务结束标志 `g_escortDone` 约束）。
- **又有人加入（回到 2 人以上）**：重新走一次开局点名并广播，规则同 2.1。
- 判定依据是**"正在游戏"的玩家数量**（占有 marine 席位 `asw_marine_resource.m_Commander`、或正控制着 `m_hMarine` 的玩家），与是否阵亡、是否倒地无关。
- **中途连入的旁观者不算**：本局开始后才连接到服务器的玩家进不了本局，只能旁观等待，他没有 marine 席位也不控制 marine，所以单人局来了旁观者**不会**被误判成"回到 2 人"而恢复护送模式；等他下一局真正加入时才会参与点名。

### 2.5 概率滑倒（娱乐效果）

> **仅 revive 模式保留**：非 revive 模式已整体关闭此效果（`TickVipSlip()` 开头 `if (!ESCORT_REVIVE_MODE) return`，`ESCORT_REVIVE_MODE` 仅在 `C3 WB Hordes Revive`、`Swarm C2 Elite WB Hordes Revive` 与 `Swarm RNG6 C2 Elite WB Hordes Revive` 为 `true`）。以下描述只适用于有护送目标的 revive 版本——两个 Swarm Revive 版没有 VIP，`g_escorts` 为空，滑倒同样不会触发。

- 每 **120 ~ 300 秒**随机挑 **1 名存活且未倒地的** 护送目标滑倒。
- 触发时：`Knockdown` + 前冲 700 / 上抛 300 的速度，并播报“`某玩家` 滑倒了！！！”。
- 只作用于护送目标，普通玩家不会触发。
- **与精英虫撞倒的区别**：滑倒是"向前滑出去一段"的搞笑效果（额外 `SetVelocity`）；武斗虫 / 重甲虫命中玩家造成的撞倒是**原地摔倒**、不给任何前冲速度，而且对**所有玩家**生效（不只 VIP），详见 4.3 / 4.5。

### 2.6 保镖全灭后的 VIP 爆发

- **触发条件**：场上仅剩 VIP 存活，即所有非 VIP 陆战队员（保镖）**完全阵亡**。revive 版本里倒地流血的保镖仍算存活（此时血量仍 > 0），只有流血耗尽 / 被补刀阵亡才计入"全灭"。
- 判定口径：`asw_marine` 实体有效且 `GetHealth() > 0` = 存活；VIP 倒地同理算存活，VIP 全死则任务失败、不会触发。
- **效果（一次性）**：每位存活 VIP 的**最大血量提升至原生血量的 2 倍并补满**（先按当前上限 ÷ `ESCORT_HP_RATIO 0.8` 反推原生上限，再 × `VIP_BURST_HP_MULT 2.0`）、移速由护送期的 0.9 倍改为 **1.2 倍**（`VIP_BURST_SPEED`，`m_fSpeedScale`），全服广播 `保镖怎么都死了？？VIP要发力了！！！`。
- 实现在 `TickVipBurst()` / `TriggerVipBurst()`：主循环每拍检查一次，触发后由 `g_vipBurstDone` 去重；`TickPower` 每秒重置 VIP 移速时按该标志续上 1.2，`CancelEscort` 在爆发后不再还原血量，避免单人化把爆发加成抹掉。
- 移速三段总结：**点名瞬间写 0.9**（不等 `TickPower` 那一秒的兜底）→ 护送期恒为 0.9（`TickPower` / `StimBaseSpeed` 都读 `g_vipBurstDone` 续期）→ 爆发后恒为 1.2。若护送被撤销（单人化 / 重新点名），`CancelEscort` 会把 0.9 显式改回普通队员基准（`1.0 + 强化移速` 或护甲加成），不会残留减速。
- 肾上腺素对 VIP 同样生效：注射期间按 0.8 × 1.5 = **1.2 倍**（爆发后 1.2 × 1.5 = 1.8），与全队一致，注射结束回到原档。

### 2.7 强化战士（新增，当前暂时禁用）

> 状态：**当前暂时禁用**（脚本 `POWER_WARRIOR_ENABLED = false`），以下机制描述完整保留以便恢复；将 6 个挑战脚本里的该常量改回 `true` 即重新启用。

- **指定规则**：开局点名 VIP 后，立刻在**非 VIP 的存活队员**中随机选 1 名，标记为强化战士（`g_powerWarrior`）。
  - **1 人局不指定**（`PickEscort` 在人数 ≤1 时直接返回，连 VIP 都不点名）。
  - **2 人局**：1 人 VIP，另 1 人必然是强化战士。
  - **3 人及以上**：在剩余人员中随机 1 名；9 人以上有 2 名 VIP 时，从其余 7 人中随机 1 名。
  - 只在开局点名时指定一次；`PickPowerWarrior` 检测到已有有效强化战士就直接返回，不会重复指定。
- **属性**：最大血量 **×2 并补满**（`POWER_WARRIOR_HP_MULT 2`，作用在自身当前最大血量上），移速固定 **1.2 倍**（`VIP_BURST_SPEED`），脚下特效固定为爆发版 `mortar_explosion_ground_flash`。
  - 血量倍率与 VIP 爆发**不同**：强化战士是原生 **2 倍**，VIP 爆发是 4 倍；移速与特效保持一致。
  - 移速由 `TickPower` 每次循环和 `StimBaseSpeed` 双处兜底为 1.2，不会被强化等级、护甲或肾上腺素结束后的恢复逻辑覆盖（注射期间仍按 1.2 × 1.5 = 1.8）。
  - 仍可正常购买强化等级、可正常倒地/被扶起；它不是 VIP，阵亡**不会**导致任务失败，也不影响「保镖全灭触发 VIP 爆发」的判定（它计入保镖）。
- **特效**：`TickVipFx` 的实时列表里额外加入强化战士，并按 `thisFx` 分支固定派发 `VIP_FX_PARTICLE_BURST`；死亡或离线后与 VIP 一样自动停止。
- **广播**：指定后全服播报 `本局 VIP 是 xxx，xxx 是强化战士`，并单独私聊强化战士本人。

---

## 三、积分与购买

### 3.1 积分获取

- 初始 **1000 分**，全队共享一个积分池。
- 每击杀一只虫：`max(1, floor(最大血量 × 1%))`。
- **哨戒塔 / 哨戒炮**（机枪塔、炮塔、喷火塔、冰冻塔等）造成的击杀**不计分**，伤害也不折算积分。
  - 炮塔榴弹在引擎里把击杀归属记成「部署者陆战队」，会被误当成玩家击杀；脚本另按伤害来源（开火武器 / 投射物 / 攻击者）识别并排除。
  - 玩家自己补最后一刀仍正常计分；能量球、玩家枪械、手雷等其它来源不受影响。
- 守望者脉冲步枪的下挂能量球击杀**正常计分**（球撞击走物理溶解伤害，引擎把 attacker 记成球本身，脚本会用球的开火者兜底结算）。

### 3.2 命令

聊天框输入 `#buy` 查看帮助，`#buy <分类> [编号]` 或直接 `#1` ~ `#5` 购买。

| 命令 | 价格 | 内容 |
|---|---|---|
| `#1` | 300 | 全队强化 +1 级（VIP 除外） |
| ~~`#2`~~ | — | **战术核弹（已暂时关闭，2026-11-23）** |
| `#3 0/1` | 300 | 哨戒塔箱：0 机枪塔 / 1 炮塔 |
| `#4 1~3` | 300 | 武器：1增强型电锯 2守望者脉冲步枪 3增强黏弹（AVK-36 神射手步枪、导轨步枪均已改为开局可携带，不再出售，见 3.7） |
| `#5` | 100 | 弹药掉落 |

**游戏小贴士（随机广播）**：任务进行中每 **20 秒**随机全服播报一条双语小贴士（`HINT_INTERVAL`，**22 条**轮换、不连续重复；其中「挑战指南」链接条目权重 **2**，出现概率是其它条目的 2 倍）——涵盖眩晕手雷防寄生、夜视反隐与自动轰炸及其目标优先级（`#2` 核弹已禁用）、`#buy` / `#1` 升级指令、武器克制（神射手步枪 / 守望者下挂 / 拳套 / 电锯）、蜂窝与智能炸弹每发 300、强化等级与肾上腺素、医疗信标范围、L3a 护甲三层 / 减伤 60% / 移速回血、梦魇虫机制等要点，另有一条指向本文的线上链接（https://juejin.cn/spost/7707116602840924223）；即使不看帮助，新手也能慢慢记住玩法。

**完整小贴士清单（22 条，顺序与脚本 `HINTS` 数组一致，游戏内每 20 秒按权重随机播一条）**：

| # | 中文 | English |
|---|---|---|
| 1 | EC-02 眩晕手雷能解除寄生感染，并短暂防寄生 | EC-02 stun grenades cure infestation and block it briefly |
| 2 | 夜视仪能看见隐身虫族 | Night vision reveals cloaked aliens |
| 3 | 夜视仪开启期间会自动轰炸视野内的目标 | Night vision also auto-bombards targets in your view |
| 4 | ~~输入 #2 呼叫战术核弹~~（已禁用） | ~~Type #2 to call a tactical nuke~~ (disabled) |
| 5 | 输入 #buy 查看全部支援武器与道具 | Type #buy to see all support weapons and gear |
| 6 | 输入 #1 花积分提升全队等级 | Type #1 to spend points on team upgrades |
| 7 | 使用神射手步枪可有效对付重型虫族 | The AVK-36 Marksman Rifle is effective against heavy aliens |
| 8 | 夜视镜轰炸效果优先针对隐身虫族和精英怪 | Night vision bombardment prioritizes cloaked aliens and elites |
| 9 | 守望者步枪下挂可对付超重型虫族，但也可能对友军造成致命一击 | The pulse rifle underbarrel energy ball stops super-heavy aliens, but can be lethal to friendlies |
| 10 | 喜欢近战？带上拳套和增强型电锯 | Prefer melee? Bring the power fists and the enhanced chainsaw |
| 11 | ~~战术核弹冷却时间 60 秒~~（已禁用） | ~~The tactical nuke has a 60-second cooldown~~ (disabled) |
| 12 | 强化等级可提升移速、视野、近战、血量 | Upgrade levels boost speed, camera distance, melee damage and max health |
| 13 | 使用肾上腺素短暂提升移速 | Adrenaline briefly boosts movement speed for the whole team |
| 14 | 医疗信标已增强，可有效治愈大范围友军 | The heal beacon is enhanced and heals friendlies over a large area |
| 15 | 蜂窝和智能炸弹每枚伤害 200 | Hornet Barrage and Smart Bomb rockets deal 200 damage each |
| 16 | L3a 重型护甲 3 层，消耗 1 层减伤 60%，8 秒后恢复 | L3a heavy armor has 3 layers; losing one cuts damage by 60%, and it regenerates after 8 seconds |
| 17 | 穿戴 L3a 动力护甲可提升移速和回血速度 | Wearing L3a powered armor boosts movement speed and health regeneration |
| 18 | 梦魇虫受到 500 点伤害后会开始攻击玩家 | The nightmare alien starts attacking players after taking 500 damage |
| 19 | 梦魇虫和潜猎虫具备隐身能力，携带夜视镜以应对 | Nightmare aliens and stalkers can turn invisible; carry night vision to counter them |
| 20 | 被泰坦自爆虫踹一脚会变得不幸！ | Getting kicked by a Titan Boomer will ruin your day! |
| 21 | 完整挑战指南：https://juejin.cn/spost/7707116602840924223 | Full challenge guide: https://juejin.cn/spost/7707116602840924223 |
| 22 | 挑战指南：http://47.108.217.196/idea/1185（**权重 2**，出现概率翻倍） | Challenge guide: http://47.108.217.196/idea/1185 (weight 2) |


### 3.3 全队强化（#1）

最高 5 级，每级效果：

- 最大血量 +25
- 体型 ×(+0.1)
- 移动速度 ×(+0.1)
- 视角相机距离 +15（`asw_cam_marine_dist`，全队共享，412 起）
- 近战伤害倍率：Lv1 `×1`（无额外加成）/ Lv2 `×2` / Lv3 `×4` / Lv4 `×8` / Lv5 `×16`

### 3.4 战术核弹（#2）— 已暂时关闭

> **2026-11-23 起核弹支援暂时取消**（全部 9 个版本）。调用 `#2` / `#buy 2` 只会收到「核弹支援暂时关闭」提示，不扣积分、不产生任何实体。
> 原因：实测呼叫核弹后服务器崩溃（转储 `srcds_console_crash_2026_11_23T13_20_55C0.mdmp`）。核弹会一次性生成 `env_explosion` 实体并批量击杀场上全部虫族，疑似把实体表推到高位，触发引擎 `server.dll + 0x275B45` 处「实体句柄查表缺 NULL 检查」的引擎级 bug。代码完整保留在 `BuyNuke()` 内（函数入口直接 return），便于后续定位或恢复。

### 3.5 哨戒塔增强（#3）

- 伤害**保持原版**（曾为 ×2，已取消；机枪/喷火钩子倍率 `SENTRY_DMG_MULT 1.0`，炮塔 convar `asw_sentry_top_cannon_dmg_override 60` 即引擎默认值）
- 弹药**无限**（convar `asw_sentry_infinite_ammo 1`，引擎开火不再扣 `m_iAmmo`），不再需要补弹
- 哨戒塔（含哨戒炮塔）击杀与伤害**都不折算积分**
- 射速 **×2**（机枪塔 / 炮塔 / 喷火塔通用：脚本每帧把炮口 `m_fNextFireTime` 的剩余间隔压缩为 1/2，不依赖 convar）
- 部署极快（装配进度预置，按住 E 第一拍即完成）；拆卸只需按住 E 约 0.25 秒

### 3.6 动力护甲（L3a 重型战术护甲，开局可携带）

- **减伤规则**：**每剩 1 层挡 1 次，减伤 60%**（100 伤害实受 40）；**3 层耗尽后不再减伤**（实受 100%）。
  引擎减伤设为中性（`asw_marine_passive_armor_scale 1.0` / `layer_protection_value 0.0`），
  减伤与扣层由挑战脚本的伤害钩子接管：受击时按击前剩余层数判定，有层则实受 40% 并扣 1 层。
  每次受击掉 1 层，8 秒未受击后每 1 秒恢复 1 层。
  （例：满 3 层连续挨 3 下，每下各扣 40；第 4 下起扣满额 100。）
- **免疫与层数无关**：只要穿着护甲，即使层数耗尽，仍免疫火焰与毒气。
  - **免疫火焰**：自然火 / 燃烧地雷（`DMG_BURN`）、燃烧弹 / 喷火（`DMG_PLASMA`）伤害归零；
    由脚本伤害钩子兜底，覆盖 `ASW_Ignite` 的持续伤害路径。
  - **不再免疫寄生吸血**：`DMG_INFEST` 正常结算，寄生虫也可以正常附着。
  - **免疫毒气手雷**（`DMG_NERVEGAS` 毒云持续伤害；毒气弹体 `asw_gas_grenade_projectile` 伤害也拦截）。
  - **免疫爆虫炮弹**：小爆虫的炮弹（`asw_boomer_blob`）爆炸（`DMG_BLAST`）对穿甲队员 **0 伤害**，
    其它人照常受伤；精英自爆虫的脚踢仍然是正常近战伤害。
  - **免疫收割者的崽（`asw_parasite_defanged`）**：它的接触伤害是酸液（`DMG_ACID` = 1<<20 = 1048576，
    `shareddefs.h:365`；`asw_parasite.cpp:1014`），基准 `asw_parasite_defanged_damage` 已恢复原版基础 **15**，
    再由引擎按任务难度缩放。它不是近战 → 引擎的被动电甲（只认
    `DMG_SLASH|DMG_CLUB`，`asw_marine.cpp:1559`）那套 25% 减伤 + 反伤 20 **完全不吃**，
    脚本的"3 次半伤"也挡不住高难度的一口 → 脚本伤害钩子直接归零（与火焰/毒气/小爆虫同一套规则）。
- 移动速度 ×1.3
- 护甲满层时每秒回血 2
- **寄生虫与电击被动（已移除）**：早期版本借用原版电甲字段 `m_flElectrifiedArmorEndTime` 让寄生虫无法附着，
  代价是常驻电弧/电流音、被爪击/脚踢时反伤 20 与 `DMG_SLASH` 吸伤。现按需求全部移除：
  `TickArmorParasite()` 已删除，穿甲时**没有任何电甲视觉/反伤**，寄生虫可以正常附着并吸血。
- **携带方式**：`rd_weapons_extra_allowed` 已把 4（`ASW_EQUIP_NORMAL_ARMOR`）从黑名单移除，开局就能在装备栏直接带上 L3a（`#buy` 商店里已没有护甲购买项）。两条来源拿到的是**同一个 `asw_weapon_normal_armor`**，引擎减伤 convar 与本节所有脚本效果都只认"谁穿着它"，所以开箱携带与原先购买的效果**完全一致**（含 HUD 护甲条、移速、回血、免疫）。

### 3.7 武器（#4）与弹药机制

**开局装备解禁汇总**：常规武器白名单已放出 **10 = 导轨步枪**、**16 = AVK-36 神射手步枪**、**19 = IAF 高速型哨戒炮**；额外道具黑名单已放出 **8 = 肾上腺素**、**13 = 动力拳套**。这五件开局即可携带，其中肾上腺素与动力拳套的功能 / 数值被重配，见 3.7.2 与 §7。导轨步枪携带版与原先的购买版完全一致（弹匣 36 / 伤害 200），因此 `#buy 4` 已移除该武器。

购买/空投的武器带“增强标记”（染色或钩子识别），属性如下：

| 武器 | 弹匣 | 备弹 | 特性 |
|---|---|---|---|
| 增强型电锯 | — | — | **红色染色**（增强标记）；伤害 ×5，按住攻击时锯片转速 ×3 |
| 守望者脉冲步枪 | 200 | 200（+10 能量球） | 共 2 个弹匣； **单发 200**（`rd_ar2_dmg_base 200`，原 88）；下挂能量球 10,000；精度技能加成已写死 0，恒定 200 |
| 增强型黏弹发射器 | 60 | 60 | 单发 120（`asw_skill_grenades_flechette_dmg_base 120`） |
| 导轨步枪 | 36 | 36 | **单发 200**（`rd_railgun_dmg_base 200`，精度技能写死 0）；射速钳制 0.15 秒/发 |
| AVK-36 神射手步枪（仅自动空投） | 12 | 12 | 单发 600（`rd_sniper_dmg_base 600` 覆盖装备表基础 65）；开镜 +3400 = **4000**；**共 2 个弹匣**（`sk_max_asw_sniper 12`）；开镜对门由脚本补回 3400，腰射对门 600 |

**常规武器 AVK-36 神射手步枪 / IAF 高速型哨戒炮**（开局可选，非 `#4` 购买）：

- 武器白名单 `rd_weapons_regular_allowed` 采用 `inverted=1` 黑名单；已从黑名单移除 **16 = `ASW_EQUIP_SNIPER_RIFLE`**（AVK-36）、**19 = `ASW_EQUIP_SENTRY_CANNON`**（IAF 高速型哨戒炮）与 **20 = `ASW_EQUIP_GRENADE_LAUNCHER`**（榴弹发射器，原版单发 80（吃手雷技能加成；Sarge/Crash 加成 ×1.5、Jaeger ×2） / 弹匣原版 6 发），这些现在开局即可携带；**7 = `ASW_EQUIP_AMMO_SATCHEL`（可携带弹药箱）仍在禁用列表**（ID 见 `asw_equipment_list.h` 的 `ASW_Equip_Regular` 枚举）。
- 因此 `#buy 4` 积分购买列表移除 AVK-36：能免费带就不必花 300 分买。购买列表从 5 把缩减为 **4 把**（脚本 `WEAPONS` / `WEAPON_NAMES` 与 `#4` 帮助文本同步）；AVK-36 仍保留在**自动空投** `AUTO_DROPS` 里，空投出的那把带 12 发弹匣 / 12 备弹（共 2 个弹匣）的增强属性。
- AVK-36 单发伤害 **600**（`rd_sniper_dmg_base 600`）；开镜额外 +3400（`rd_sniper_rifle_dmg_zoomed_bonus 3400`，原版 186）= **4000**；高速哨戒炮保持原版属性，未改伤害。
- 门（`asw_door`）在引擎里会主动扣掉这 3400（`asw_door.cpp:1251-1256`），原本开镜只吃 600。脚本在 `TickChainsawDoor` 中检测开镜 AVK 开火与视线对准的门，补回 3400，因此**开镜对门同样是 4000**；腰射对门仍为 600。补的这 3400 走 `TakeDamage(DMG_GENERIC)`，所以伤害数字也会显示（可能分成 600 + 3400 两段）。

**常规武器 22A3-1 突击步枪**（`asw_weapon_rifle`，开局自带，非 `#4` 购买）：

- 单发子弹伤害 **30**（`rd_rifle_dmg_base 30` 覆盖装备表基础伤害 5；`asw_skill_accuracy_rifle_dmg_step 0` 去掉精度技能 0~5 的浮动，恒定 30）。对虫族、门、虫卵都是同一个值。
- 下挂榴弹基础伤害 **3000**（`asw_skill_grenades_dmg_base 3000` + `asw_skill_grenades_dmg_step 0`）。虫族、门、虫卵均保留引擎 `RadiusDamage` 的各自结算（含爆炸距离衰减；门另有原版爆炸加成），已删除把虫族目标钳回满伤 3000 的伤害钩子。
- 该技能 convar 只被 22A3-1 的下挂榴弹使用；其它手雷、Vindicator、集束手雷、哨戒炮塔榴弹伤害不变。
- **下挂榴弹数量恢复**：打完的炮弹按 `PO_REGEN_INTERVAL2` 逐发回填，`asw_weapon_rifle` 为 **16 秒/发**（原 Potato 值 8 秒，本挑战 ×2）；弹仓上限 5 发（`PO_UND_COUNT`）。
- `rd_rifle_dmg_base` 是引擎全局 convar，会覆盖所有未单独重写基础伤害的武器（常规武器里主要是 50 口径机枪）；下挂榴弹的技能 convar 则没有这个连带影响。

**常规武器 PS50 斗牛犬**（`asw_weapon_deagle`，非 `#4` 购买）：

- 单发子弹伤害 **300**（`rd_deagle_dmg_base 300` 覆盖装备表基础伤害 104）。这是 deagle 自己重写的 `GetWeaponBaseDamageOverride()`，属于**专属** convar，不会像 `rd_rifle_dmg_base` 那样连带改到其它武器。
- `asw_skill_accuracy_deagle_dmg_base 0` / `_step 0` 与 `sk_plr_dmg_asw_deagle 300` 显式写死，防上一局残留，保证恒定 300；子弹伤害直接由基类 `PrimaryAttack` 写入，对虫族、虫卵都生效。
- 原版对盾虫、炮浆虫、收割者、精英爪虫、女王有 0.5 倍减伤，本版本把 `rd_deagle_bigalien_dmg_scale` 设为 **1.0** 取消减伤，让所有虫族都吃满 300（想保留原版减伤改回 0.5 即可）。
- 门是硬编码 `damage *= 0.4`（`asw_door.cpp:1249`），convar 关不掉，打门仍是 120；游骑兵被斗牛犬命中一枪秒杀属原版特性，不变。

**常规武器 K80 / 22A4-2 / 22A5 单发伤害**（非 `#4` 购买）：

- **K80 单兵防御武器**（`asw_weapon_pdw`）：单发 **42**（原版 7 × 6）。`rd_pdw_dmg_base 42` 覆盖装备表基础伤害；`asw_skill_accuracy_pdw_dmg_base/step 0/0` 去掉技能点浮动。**射速保持原版**（不再有 ×2，见下）。
- **22A4-2 战斗步枪**（`asw_weapon_combat_rifle`）：单发 **30**（`rd_combat_rifle_dmg_base 30`）；**辅助霰弹（下挂）每弹丸伤害 126，14 颗全中约 1764**。引擎把副武器伤害硬编码成 `GetWeaponDamage() × 6`（当前 = 180，`asw_weapon_combat_rifle_shared.cpp:199`）且弹丸数硬编码 14（`:59`），没有 convar 可调，改由伤害钩子按「弹药名 `ASW_SG_G` + 发射武器 `asw_weapon_combat_rifle`」双判定钳到 `COMBAT_RIFLE_SHOTGUN_PELLET_DMG 126.0`（`ammoName` 来自 `CTakeDamageInfo::GetAmmoName()`，`FirePenetratingBullets` 会写入 ammoType 与 `GetActiveASWWeapon()`）。主武器子弹 30；跳弹步枪也用 `ASW_SG_G` 弹药但武器类名不同，不受影响。**门 / 虫卵等非角色目标不吃该钩子**：门不吃伤害钩子，且对 `DMG_BUCKSHOT` 硬编码 ×0.42（`asw_door.cpp:1230-1233`）；脚本 `TickChainsawDoor` 在下挂开火后的 0.3 秒窗口内，按门的实际掉血折算命中颗数并补齐到 **126/颗**（不依赖视线夹角），所以打门同样是 **126/弹丸**，14 颗全中 = 1764。
- **22A5 重型突击步枪**（`asw_weapon_heavy_rifle`）：基础单发 **30**（`rd_heavy_rifle_dmg_base 30`）；开启辅助下挂（右键 → `m_bFastFire`）后 `GetWeaponDamage()` 再乘 `rd_heavy_rifle_fastfire_dmg_scale 2.0` → **60**。下挂冷却改为与 22A4-2 下挂霰弹一致：引擎原本 0.5 秒（`asw_weapon_heavy_rifle_shared.cpp:138`），脚本 `TickHeavyRifleSecondary` 检测副弹匣减少后钳到 **1.0 秒**（与 `asw_weapon_combat_rifle_shared.cpp:231` 相同）。原版对大型虫另有 1.3 倍加成（`rd_heavy_rifle_bigalien_dmg_scale`），本次未改。
- 三者都是各自重写 `GetWeaponBaseDamageOverride()` 的**专属** convar，互不影响，也不受全局 `rd_rifle_dmg_base` 影响；精度子技能一律写死 0，保证数值恒定（22A4-2 与 22A3-1 共用 `asw_skill_accuracy_rifle_dmg_*`，step 已在上文写死 0）。

**其余常规武器单发伤害**（非 `#4` 购买，均为专属 convar，互不影响）：

- **S23A 新特自动机枪**（`asw_weapon_autogun`）：单发 **40**（原版约 13）。`rd_autogun_dmg_base 40` 覆盖装备表基础 8，`asw_skill_autogun_base/_step 0/0` 去掉技能浮动。加特林走另一套 convar，不受影响。
- **IAF 医疗冲锋枪**（`asw_weapon_medrifle`）：单发 **30**（`rd_medrifle_dmg_base 30`，原版基础 7）。
- **22A7-Z 原型突击步枪**（`asw_weapon_prifle`）：单发 **30**（`rd_prifle_dmg_base 30`）。它的**下挂震撼弹**就是 `asw_grenade_prifle` —— 与 EC-02 眩晕手雷**同一个投射物类**，所以 3.7.1 那套"清寄生 / 解寄生 / 短时防感染"本来就一起生效（脚本按类名追踪，不区分是谁扔的）。
- **火焰喷射器**（`asw_weapon_flamer`）：单发 **30**（原版基础 2 ×15）；持续燃烧 DoT 走 `asw_fire` 的独立数值，未改。射程保持原版（初速 600 / 减速度 650 / 寿命 1 秒都是引擎编译期常量，未做任何脚本干预）。单匣容量 **200 发**（`asw_ammo_count_flamer 200`，引擎默认 80；脚本 `PO_AMMO_COUNT` 同步 200），备弹池 `sk_max_asw_f` 仍为 400，合计 **3 匣 600 发**。

**M42「复仇者」霰弹枪射速 ×2 / K80 射速保持原版**（非 `#4` 购买）：

| 武器 | 类名 | 原版射击间隔 | 本挑战间隔 | 实现方式 |
|---|---|---|---|---|
| M42「复仇者」霰弹枪 | `asw_weapon_vindicator` | 0.65 秒 | **0.325 秒（×2）** | 15 个 txt 统一下发 `rd_vindicator_fire_rate 0.325`（= 0.65 / 2）；`GetFireRate()` 在 `> 0` 时直接返回它 |
| K80 单兵防御武器 | `asw_weapon_pdw` | 0.035 秒 | **0.035 秒（不变）** | 脚本 `TickPdwFireRate()` 已停用（`PDW_FIRE_MULT 1.0`，函数开头直接 return） |

- **M42**：`rd_vindicator_fire_rate 0.325` 把射速提到 **×2**（0.65 秒 → 0.325 秒）。依据：该 convar 默认值是 `0`（`asw_weapon_assault_shotgun_shared.cpp:30`），`GetFireRate()` 只在 `> 0` 时才返回它，否则回退霰弹枪基类的 0.65 秒（同文件 `:206-213`）；装备清单里 M42 的 `flFireRate` 就是 `0.65f`（`asw_equipment_list.cpp:194`），射击间隔由 `m_flNextPrimaryAttack = curtime + GetFireRate()` 决定（`asw_weapon_shotgun_shared.cpp:283`）。这是 M42 专属 convar，**35 式泵动霰弹枪不受影响**（那把走 `rd_shotgun_fire_rate`）。
- **M42 打门补伤**：门对 `DMG_BUCKSHOT` 硬编码 ×0.42（`asw_door.cpp:1230-1233`），所以每颗只有 `floor(45×0.42)=18`，和打虫的 45 不一致。脚本 `TickChainsawDoor` 检测到「手持 M42 + 按住开火键」后，按门的实际掉血折算命中颗数，再通过 `TakeDamage(DMG_BULLET)` 补齐到 `颗数 × 45`，打门与打虫一致，且伤害数字正常显示。
- **K80 为什么保持原版**：引擎**没有** PDW 射速 convar（dll 字符串表里只有伤害 convar `rd_pdw_dmg_base`），0.035 秒的射击间隔硬编码在装备清单（`asw_equipment_list.cpp:284`），武器脚本 `asw_weapon_pdw.txt` 也不读射速，基类里 `mod_fire_rate` 属性挂钩已被注释 —— 想改射速只能靠 VScript 钳制 `m_flNextPrimaryAttack`。上一版曾用这套钳制做过 ×2，但会被服务器 tick 量化（0.035 秒跨 2 tick，实际变成每 tick 一发），手感不精确。现在改为**保持原版射速**：`PDW_FIRE_MULT` 设为 `1.0`、`TickPdwFireRate()` 开头直接返回，不再有任何钳制。日后想恢复 ×2，把 `PDW_FIRE_MULT` 改回 2.0 并去掉那行早退即可。
- **K80 只改伤害**（21，见上方「常规武器单发伤害」），弹匣、装填时间、射速全部原版。

**弹药回填（Laidback Potato 机制）**

- 14 种常规武器（步枪、报复者、PRifle、50 机枪、自动炮台等）弹匣永远自动补满。
- 单弹匣武器（地雷、手雷、医疗包等）按各自间隔慢速回填，具体间隔见脚本 `PO_REGEN_INTERVAL`。
- 下挂榴弹 / 副弹匣按 `PO_REGEN_INTERVAL2` 回填：22A3-1 为 **16 秒/发**（原 8 秒 ×2），PRifle / Vindicator 保持原值 9 秒。
- 35 式泵动霰弹枪弹匣上限 **32 发**（`asw_ammo_count_shotgun 32`，引擎默认 4 —— 这就是它"变回 4 发"的原因），弹丸带爆炸效果。
- 空弹武器不自动销毁、副武器自动补充、医疗枪无限弹药、HUD 隐藏弹匣数字。
- 原生被动回血已关闭（`rd_hp_regen 0`）；仅保留 L3a 护甲满层的每秒回血 2。

### 3.7.1 EC-02 眩晕手雷：爆炸范围清寄生

**EC-02 眩晕手雷**（`asw_weapon_stun_grenades`，投掷物 `asw_grenade_prifle`）额外获得类似 **V45 电力护甲**激活后的清寄生效果，由脚本 `TickStunGrenade()` 实现：

- **爆炸检测**：引擎 `Detonate()` 在 `RadiusDamage(1, DMG_SHOCK)` 后直接 `UTIL_Remove`（`asw_grenade_prifle.cpp:55-122`），VScript 没有爆炸事件；脚本每拍记录存活投射物的位置与 `m_DmgRadius`（datamap 字段，`NetProps` 可读），下一拍发现它消失即以最后位置为圆心结算。半径与引擎实际爆炸半径一致，读不到时退回默认 **280**。
- **杀虫**：爆炸半径内所有 `asw_parasite` / `asw_parasite_defanged` 立即电死（`DMG_SHOCK`）；已附着在范围内队员身上的寄生虫按**宿主坐标**判定，同样清除。
- **解寄生**：半径内队员调用 `CureInfestation()` 并把 `m_fInfestedTime` 写 0，立刻停止寄生掉血（引擎下一拍清 `IsInfested()` 状态）。
- **阻止感染**：给半径内队员续期 **6 秒** `m_flElectrifiedArmorEndTime`（与 `asw_stun_grenade_time` 一致），寄生虫 `CheckInfestTarget` 会直接拒绝寄生且靠近即被电死（`asw_parasite.cpp:667`）。动力护甲已不再借用这个字段（见 3.6），因此只有眩晕雷会出现电弧与被动反伤；**主动电击周围只有 V45 才有**。
- 只作用于寄生虫、寄生状态和临时防寄生，不改变眩晕手雷原本的眩晕时间、伤害与半径。

### 3.7.2 加特林 / AVK-36 / 肾上腺素 / 动力拳套

- **加特林机枪**（`asw_weapon_minigun`）：**预热取消**。原版要等枪管转速 ≥ 0.75 才能开火（约 0.75 秒），且射速按转速折算（`asw_weapon_minigun.cpp:155 / :213 / :318-337`）；本挑战设 `asw_minigun_spin_rate_threshold 0.01` + `asw_minigun_spin_up_rate 1000`，按下的同一帧转速即满，只剩约 1 tick 延迟；**单发伤害固定 45**（基础 8 → `rd_minigun_dmg_base 45`，机枪技能加成 `asw_skill_autogun_minigun_dmg_base/_step` 写死 0/0，任意技能等级下都恒定 45）。
- **AVK-36 神射手步枪穿透恢复原版**：引擎硬编码 1（腰射）/ 2（开镜）/ 3（处于伤害增益状态），不是角色 / 职业加成，也没有 convar 可调（`asw_weapon_sniper_rifle.cpp:192-201`）。本挑战**不再做穿透 hack**，脚本里原先给携带者续期 `m_flDamageBuffEndTime` 的 `TickSniperPenetration()` 已停止调用 —— 穿透与伤害都回到原版口径。这样 X-33 的 ×3 才能干净地交回引擎（见 3.7.3）。
- **肾上腺素**（`asw_weapon_stim`，已从道具黑名单解禁）：**只在注射之后**给**全队所有存活队员**加 **1.5 倍移速**，引擎效果结束立即恢复原速；**携带但未使用时完全不加移速**。关掉全队子弹时间（`asw_stim_time_scale 1.0`），**药物技能时长减半**（`asw_skill_drugs_base 5` / `_step 0.8`；此前是 10 / 1.6 = 原版 5 秒的 2 倍，现在回到原版时长）。
  - **判定方式**（已修掉"带着就加速"的 bug）：旧实现靠 `m_iClip1` 递减猜"谁用了"，但开局装备 / 即时重开 / entindex 复用时弹匣会波动，导致携带未使用就被误判。现在 `TickStimSpeed()` 改读 `asw_gamerules` proxy 上的 `DT_ASWGameRules` 字段 —— `InjectStim()` → `CAlienSwarm::StartStim()` 会写 `m_flStimStartTime` / `m_flStimEndTime` / `m_hStartStimPlayer`（`asw_gamerules.cpp:3859-3864`），`netpropmanager.cpp:587-593 / :654-660` 对 `CGameRulesProxy` 会重定向到 `GameRules()` 读取，所以 VScript 可直接用 `NetProps`。
  - 只有 `m_flStimEndTime > 当前时间`、且注射发生在最近 **30 秒**内（`STIM_MAX_START_AGE`，挡住跨局残留时间戳）时，才给 `m_hStartStimPlayer` 对应的 marine 写 `m_fSpeedScale ×2`；其余每拍调 `StimSpeedReset()` 恢复基础移速（保留强化 / 护甲 / VIP 爆发本身的加成）。未注射时 `m_flStimEndTime = 0`，绝不加速。
  - 兜底：若 `m_hStartStimPlayer` 读不到，用 `m_flNextPrimaryAttack`（`InjectStim()` 设为 `curtime + 4.0`，`asw_weapon_stim_shared.cpp:127`）找刚注射过的那把武器定位使用者。
- **动力拳套**（`asw_weapon_fist`，已从道具黑名单解禁）：伤害已从默认（普通一拳 42 / 终结技 1680）改为 **普通一拳 ≈800、连招终结技 ≈3100**。`asw_melee_base_damage 12` × `asw_fist_passive_damage_scale 66.6667` ≈ 800；终结技在 passive 倍率之后**再**乘 `asw_fist_finisher_damage_scale 3.875` ≈ 3100（`asw_marine_shared.cpp:2857-2871`）。两个倍率只作用于装备动力拳套的队员，不影响其它近战 / 武器；挑战的 `MELEE_MULT [1,1,2,4,8,16]` 仍会按强化等级再乘（只放大普通近战 DMG_CLUB，电锯的 DMG_SLASH 不吃这个倍率）。


### 3.7.3 X-33 威力增强器（伤害增益 ×3）

- **数值**：站在增益云里的队员，**子弹伤害 ×3**（挑战里把 `rd_damage_buff_scale` 由原版 2.0 提到 **3.0**）。
  例：突击步枪基础 50 → 开 X-33 后 **150**；霰弹每一颗弹丸、下挂霰弹同样 ×3。
  **只放大子弹**（`DMG_BULLET`），爆炸、近战、火焰不吃加成 —— 与原版只作用于 `FireBullets` 的路径完全一致。
- **生效范围**：X-33 落地后形成半径 **120** 的增益云，持续 **30 秒**（`asw_weapon_buff_grenade.cpp:154-156`）；
  站进云里立即生效，走出云外约 0.35 秒后失效（对齐引擎 `DoAOEDelay` 的脉冲间隔与 `RemoveDamageBuff`）。
- **完全走引擎原版链路**：`rd_damage_buff_scale` 已设为 **3.0**。引擎在执行
  `CASW_Weapon::PrimaryAttack` 时先取 `info.m_flDamage = GetWeaponDamage()`，若队员处于增益状态
  （`GetDamageBuffEndTime() > curtime`）再乘 `rd_damage_buff_scale`，然后才 `FireBullets`
  （`asw_weapon_shared.cpp:693` → `asw_marine_resource.cpp:456-462`）。22A3-1 / 22A4-2 / 22A5 / K80
  都没有自己的 `PrimaryAttack`，直接走基类，所以原版本来就吃这个倍率，只是挑战里把 2 倍提到了 **3 倍**。
- **脚本侧不再重复乘算**：上一版为了让 AVK-36 白拿穿透 +1 而把系数压成 1.0，再用伤害钩子单独复刻 ×2；
  现在穿透恢复原版，系数设为 3.0，钩子里那段 `g_x33Until` 已整段删除，不会出现二次翻倍。


### 3.7.4 道具数值（手雷 / 地雷 / 飞弹 / 夜视镜）

单弹匣道具的"回填间隔"统一按 Potato 口径：**数值 = 补满一次弹匣需要的秒数**（每发间隔 = `0.1 + 数值 / 总备弹`），
表见脚本 `PO_REGEN_INTERVAL`。下列数值八份配置完全一致。

| 道具 | 类名 | 单发伤害 | 携带量 | 回填（补满一匣） | 关键 convar |
|---|---|---|---|---|---|
| FG-01 手雷 | `asw_weapon_grenades` | **4000**（主爆与集束弹同伤害） | 5 | **15 秒/颗**（补满 5 颗 75 秒） | `rd_grenades_dmg_base 4000`＋`asw_skill_grenades_cluster_dmg_base/_step 0/0`＋`asw_skill_grenades_clusters_base 1` |
| 榴弹发射器 | `asw_weapon_grenade_launcher` | **80~130**（0手雷技能点=80 / 满5点=130；Sarge/Crash 加成 ×1.5、Jaeger ×2） | 弹匣 **6 发（原版）** + 备弹池原版 18 | 原版 | `rd_grenade_launcher_dmg_base 0`（原版 80）＋`asw_skill_grenades_cluster_dmg_step 10`＋`asw_ammo_count_grenade_launcher 6`（弹匣，原版值）；已从 `rd_weapons_regular_allowed` 解禁 |
| EC-02 眩晕手雷 | `asw_weapon_stun_grenades` | —（清寄生 / 眩晕） | **7** | **15 秒/颗** | `asw_ammo_count_stun_grenades 7`＋脚本 `PO_AMMO_COUNT` 7＋`PO_REGEN_PERSHOT` 15；开火后立即开始计时（`PO_REGEN_DELAY 0`） |
| 冰冻手雷 | `asw_weapon_freeze_grenades` | —（冰冻） | **7** | **15 秒/颗** | `asw_ammo_count_freeze_grenades 7`＋脚本 `PO_AMMO_COUNT` 7＋`PO_REGEN_PERSHOT` 15；开火后立即开始计时 |
| TG-05 毒气手雷 | `asw_weapon_gas_grenades` | **300 / 秒**（毒云持续伤害） | 原版 | 原版 | `asw_gas_grenade_damage 90`（原 20；interval 0.3s 不变 → 300 DPS） |
| IAF 电磁哨戒线圈 | `asw_weapon_tesla_trap` | **60**（每次电击 / 每次连锁） | 10 | **15 秒/个** | `rd_tesla_trap_dmg 60`（原 5）＋`asw_ammo_count_tesla_trap 10`（原 3）＋脚本兜底；作用半径 **400**（原 200 ×2） |
| 蜂窝飞弹 | `asw_weapon_hornet_barrage` | **300**（每发火箭） | **4** | **15 秒/个** | `asw_skill_grenades_hornet_dmg_base 300`＋`_step 0`、`asw_ammo_count_hornet_barrage 4` |
| MTD6 智能炸弹 | `asw_weapon_smart_bomb` | **300**（每发火箭） | **2** | **30 秒/个**（补满 2 个 60 秒） | 与蜂窝共用伤害 convar；`asw_ammo_count_smart_bomb 2` |
| ML30 激光式跳雷 | `asw_weapon_laser_mines` | **6000** | **3** | **20 秒/颗（3 颗补满 60 秒）** | `rd_laser_mine_dmg 6000`（原 100）＋伤害钩子 ×60 兜底；爆炸半径 **原版 256**；**全场最多 12 颗** |
| V45 电力护甲 | `asw_weapon_electrified_armor` | 电击每虫 5 点 × 每 0.5 秒 | **3（初始就是 3）** | 60 秒（30 秒/个） | `asw_ammo_count_electrified_armor 3`（与引擎默认一致）＋`asw_electrified_armor_duration 6`；见下方"持续电击" |
| 夜视镜 | `asw_weapon_night_vision` | 见下方"范围轰炸" | — | — | `asw_night_vision_duration 60` |
| IAF 治愈信标 | `asw_weapon_heal_grenade` | —（治疗） | 6 | 60 秒 | 治疗半径 ×2（脚本 `TickHealBeacon()` 把投射物 `m_flRadius` 128→256）；**可部署到准星指向处，最远 500 单位**（见 3.7.4） |

- **FG-01 手雷 4000 + 分裂 1 枚集束弹**：`ASW_Weapon_Grenades::GetBoomDamage()` 在 `rd_grenades_dmg_base > 0` 时直接用它替换装备表基础值 80（`asw_weapon_grenades.cpp:78-90`），再加集束手雷子技能 `GRENADE_CLUSTER_DMG`（默认 base 0 / step 10，满级会 +50）。GRENADE_CLUSTER_DMG 的 step 现恢复为 10（让榴弹发射器吃加成），FG-01 基础仍是 4000；脚本在伤害钩子按 creator weapon 识别基础值，并把技能点加成按角色倍率放大（Jaeger ×2 / Sarge ×1.5 / Crash ×1.5），因 4000 基数很大，实际增幅不足 1%；集束 clusters 的 step 仍为 0。集束数量 = `asw_skill_grenades_clusters_base` + step × 技能点（`asw_marine_skills.cpp:269`），这里 **base 1 / step 0 → 恒定分裂 1 枚**（原先 base 0 / step 0 是完全禁止分裂）。**子弹伤害与主爆完全一致**：分裂时 `CASW_Grenade_Cluster` 直接沿用父弹的 `m_flDamage` 与 `m_DmgRadius`（`asw_grenade_cluster.cpp:387`），子弹自身 `SetClusters(0)` 不再二次分裂。注意它和 22A3-1 下挂用的 `GRENADE_DMG` 是两个不同子技能，互不影响；下挂榴弹也不读集束技能（`asw_grenade_vindicator` 路径），所以不受这次改动影响。
- **榴弹发射器（全版本可用，原版单发 80（吃手雷技能加成；Sarge/Crash 加成 ×1.5、Jaeger ×2），弹匣原版 6 发）**：伤害走 `rd_grenade_launcher_dmg_base`（保持默认 0 = 不覆盖装备表基础 80；`asw_weapon_grenade_launcher.cpp:156-159`），再加 `asw_skill_grenades_cluster_dmg_step 10` × 手雷技能点（0点=80，满5点=130；Sarge/Crash 加成 ×1.5、Jaeger ×2，只放大加成部分）；**直击**再乘 `rd_grenade_launcher_direct_hit_damage_mult`（默认 2）→ 直击 160~260，想取消就设 1。弹匣容量走 `asw_ammo_count_grenade_launcher`（`CASW_EquipItem::MaxAmmo1()` 每次读 ConVar）保持引擎默认 **6 发**，备弹池 `sk_max_asw_gl` 不覆盖、保持原版 18；脚本 `PO_AMMO_COUNT` 里 GL 的 capClip 同步为 **6**（否则自动回填会把弹匣顶回 30）。它原本在 `rd_weapons_regular_allowed` 的反向禁用列表里，已把 **20（`ASW_EQUIP_GRENADE_LAUNCHER`）** 去掉。
- **TG-05 毒气手雷 300 DPS**：毒云伤害 = `asw_gas_grenade_damage` ÷ `asw_gas_grenade_damage_interval`（`asw_weapon_gas_grenades_shared.cpp:27-28`，默认 20 / 0.3s ≈ 66.7 DPS，就是原来的 67）。interval 保持 0.3 不变，damage 提到 **90** 即 **300 DPS**。两个 convar 都带 `FCVAR_REPLICATED`，挑战配置里写入能实机生效。
- **IAF 电磁哨戒线圈 60 / 半径 400 / 携带 10**：`rd_tesla_trap_dmg`（默认 5）在 Spawn 时写进 `m_flDamage`（`asw_tesla_trap.cpp:173`），之后每次放电、每次连锁都用这个值。
  但这个 convar **只有 `FCVAR_CHEAT`、没有 `FCVAR_REPLICATED`**，挑战 txt 里写 60 在实机上一律不生效（一直是默认 5，同类的 `rd_laser_mine_dmg` 也一样）。所以脚本 `TickLandmines()` 每 0.5 秒再兜底写一次：
  `m_flDamage = 60`、`m_flRadius = 400`（原版 200 的两倍）——两者都是 `IMPLEMENT_SERVERCLASS_ST` 里的 `SendPropFloat`，`NetProps` 可写。
  携带数量走 `asw_ammo_count_tesla_trap 10`（装备表 `ammo1/ammo2` 都指向它，`asw_equipment_list.cpp:669`，引擎默认 3）。
- **蜂窝飞弹 / MTD6 智能炸弹共用伤害**：两者都走 `CASW_Rocket::Create(fGrenadeDamage, ...)`，伤害取 `GRENADES / GRENADE_HORNET_DMG` 技能值（`asw_weapon_hornet_barrage.cpp:176-184`）；`CASW_Weapon_Smart_Bomb` 继承蜂窝只重写发射数与间隔（`asw_weapon_smart_bomb.h:16-27`），所以一处 convar 同时决定两者伤害。携带量各自有 convar（装备表 `ammo1/ammo2` 指向它们）。
- **ML30 激光式跳雷 6000 / 半径保持原版 256（全场上限 12 颗）**：`rd_laser_mine_dmg`（默认 100）Spawn 时写进 `m_flDamage`（`asw_laser_mine.cpp:79`），起爆按该值 `RadiusDamage`；实机伤害由伤害钩子按 `LASER_MINE_DMG_MULT 60` 兜底（100 × 60 = **6000**）；爆炸半径保持原版 `rd_laser_mine_dmg_radius 256`（脚本 `EnsureLaserMineConvars()` 会显式写回 256，因为该 convar 无 `FCVAR_REPLICATED`、且是服务器级持久，可能残留其它模式设过的值）；携带 **3 颗**，回填 **20 秒/颗**（3 颗补满 60 秒）。
  同样因为 convar 只有 `FCVAR_CHEAT`，实机上一直是 100。而 `m_flDamage` 在跳雷里是 **datamap 字段**（`BEGIN_DATADESC` 的 `DEFINE_FIELD`），`NetProps` 只认网络属性、脚本改不到，所以改走伤害钩子：
  `OnTakeDamage_Alive_Any` 里判断起爆实体类名 `asw_laser_mine`，对**非玩家目标**把伤害 ×60（100 → 6000），并保留距离衰减形状。`damage <= 500` 时才乘，避免哪天 convar 生效再乘一次。
  场上跳雷总数达到 **12 颗**时，`TickPotatoAmmo()` 的闸门会清空跳雷弹匣并提示"由于游戏缺陷，跳雷数量过多会导致崩溃，暂时无法部署"。真正的崩溃点是引擎的全局实体监听者列表（2026-11-15 三次转储都停在 `tier0+0x18EDC`）：跳雷贴到门/道具上时会被注册进该列表，第 9 条扩容会踩坏内存。插件对**贴附的跳雷**会在 0.1 秒内自动回收并返还 1 发弹药（提示"跳雷贴在门或道具上会导致游戏崩溃…"），所以请把跳雷扔在地面或墙面上。雷被消耗或引爆后，再按 20 秒/颗回填。

**V45 电力护甲：持续电击（不再是开一瞬间）**

- 引擎原版只在 `PrimaryAttack` 那一瞬调一次 `ShockNearbyAliens()`（半径 160、每只虫 5 点 `DMG_SHOCK`，`asw_gamerules.cpp:6922-6983`），原版默认后续 12 秒内**一次都不再放电**。本挑战把引擎被动电甲与脚本主动窗口统一缩短为 **6 秒**（`asw_electrified_armor_duration 6` / `SHOCK_ARMOR_DURATION 6.0`），并由 `TickShockArmor()` 按 **0.5 秒**周期复刻一次：同样的半径、伤害、电击硬直，另加 `ASW_Tesla_Laser.Damage` 音效与 `electrified_armor_burst` 粒子。
- **携带 3 发、初始就是 3**：数量来自 `asw_ammo_count_electrified_armor`（`asw_equipment_list.cpp:139`，引擎默认 **3**；装备表 `ammo1/ammo2` 都指向它，`:679`）。挑战 txt 显式写成 **3**，所以买到手就是 3 发。`TickPotatoAmmo()` 里还有一层"首次拿到这件装备时补满弹匣"的兜底（与 35 式霰弹枪同一处逻辑），会把它补到 3。
- **伤害减免 50%**：期间的伤害钩子把 `armorMul` 再乘 `0.5`（`SHOCK_ARMOR_DMG_SCALE`）。它与动力护甲**叠乘**：有护甲层时 40% × 50% = 实受 20%，层耗尽后 100% × 50% = 实受 50%。6 秒一到，电击与减伤同时结束。
- **开启期间免疫电甲虫**：激活期间（`g_shockArmor` 有效期内），伤害钩子发现攻击者登记在 `g_zappers`（电甲虫 = 电击精英，底材 `asw_drone`，由 `TickZappers` 每秒放电 8 点）时直接 `return 0`，**电击与近战撞倒都完全免疫**。只有玩家主动开 V45 才生效；动力护甲已不再续期该字段。
- **"真激活"怎么识别**：改为**看武器弹匣** —— `PrimaryAttack` 里 `m_iClip1 -= 1` 且把 `m_flNextPrimaryAttack` 推后 4 秒（`asw_weapon_electrified_armor.cpp:114-120`），所以"弹匣比上一拍少一颗"必然是一次真实使用，不会连发误判，也不受 `m_flElectrifiedArmorEndTime` 的其他写入者（眩晕雷 `now+6`）干扰。命中后登记到 `g_shockArmor` 记住 6 秒结束时刻；旧的字段阈值判据已删除。（上一版就是因为只靠字段判据、识别不到玩家开甲，才会出现"只有开的那一下有电"。）

**夜视镜：解禁 + 时长 60 秒 + 反隐 + 范围轰炸**

- **解禁**：`rd_weapons_extra_allowed` 从 `"1 2 4 12 15"` 改为 **`"1 2 4 12"`**，去掉 15（夜视）即不再禁用；开局即可携带。
- **时长**：`asw_night_vision_duration` 从 20 改为 **60**。电量上限就是该值，开启时每秒 −1、关闭时每秒 +1.4（`asw_weapon_night_vision.cpp:230-252`），所以满电可用 60 秒。
- **反隐**：开启期间，梦魇虫与潜猎虫的隐身对**该玩家**失效 —— 判定读 `m_bVisionActive`（SendPropBool），`SetStalkerHidden()` 内一旦发现有人开夜视就按显形渲染，关掉或电量耗尽后由每拍翻转检测重刷全部隐身单位。**注意**（引擎限制）：隐身写的是 `m_nRenderMode`，属全局网络状态，VScript 无法按客户端区分，所以实际表现是"**一人开夜视，全队都看得见**"，而不是只对开夜视的人生效。真正逐玩家只能靠 SourceMod 的 `SDKHook_SetTransmit` 过滤。
- **范围轰炸**：夜视持续期间**每 2 秒炸一发**（`NV_BOMB_INTERVAL 2.0`），**不再全图**，只在夜视玩家的**视野锥（水平半角约 65°）或近身 320 单位内**挑目标，且距离不超过 **800**（`NV_BOMB_RANGE`）。优先级：**隐身中的虫（梦魇虫 / 潜猎虫）> 当前血量最高 > 距离最近**。**未触发攻击行为的梦魇虫 / 休眠武斗虫不会被选中，也免疫爆炸的范围伤害**（`NightVisionBombSkip()` 查 `g_sleepers` / `g_dormants` 的 `awake`；单次 300 点伤害若波及会推高「累计伤害 → 惊醒」的进度，所以目标筛选和范围结算两处都要排除）。**只有被唤醒（`awake=true`）之后才可轰炸**。每次在目标位置 `SpawnExplosion`（`iMagnitude 0`，只有视觉），半径 **280**（`NV_BOMB_RADIUS`，FG-01 手雷默认爆炸半径）、对虫族伤害 **300**（`NV_BOMB_DMG`）。**对玩家免伤**：范围结算只遍历虫族白名单 `NUKE_CLASSES`，玩家 / 陆战队员天然不在名单里。
- **启用/关闭瞬间不再白闪（护眼）**：引擎原版在开关夜视的一瞬叠一层 `effects/nightvision_flash` **纯白 additive 全屏**（`c_asw_marine.cpp:2107-2122`：`UpdateFlashAlpha()` 翻转时置 `m_flFlashAlpha = asw_night_vision_flash_max(220)`，按 `flash_speed(1000)`/秒淡出，约 0.22 秒），同时 `effects/nightvision_noise` 噪点层被 `MAX(flFlashAlpha, 16)` 一起拉满。控制它的 `asw_night_vision_flash_*` / `fade_*` 都是**只在 client.dll 注册**的 `FCVAR_CHEAT` ConVar，服务端根本没有（服务器控制台 `sm_cvar` 会报「无法找到 cvar」），挑战 txt 与 VScript 也改不到。因此走 **VPK 材质覆盖**：把两张 VMT 的 `$basetexture` 换成引擎自带的 1×1 纯黑纹理 `vgui/black`（`materials/vgui/black.vtf` 在 pak02 里），additive 混合下「加黑 = 画面不变」，白闪与噪点闪一起消失；绿色夜视滤镜、反隐、每 2 秒轰炸全部不变。**注意**：早期只加 `$color` / `$alpha` 的版本实测无效 —— `ViewDrawFade()` 每帧用 `ColorModulate/AlphaModulate` 动态调制材质，会盖掉 VMT 里的 modulation 参数；纹理内容不受影响，所以必须换 `$basetexture`。删掉这两个 VMT 即恢复原版。这是同名覆盖，对该客户端**所有模式**的夜视镜生效，不止本挑战；本机另在 `reactivedrop/materials/effects/` 放了一份散文件（磁盘路径优先级最高），用于绕开 addons VPK 挂载优先级的不确定性。

### 3.8 全队支援（自动触发）

- **自动空投**：每 **60 秒**随机丢下一件支援武器 **+ 一个弹药箱**（弹药箱与 `#buy 5` 购买弹药走同一条生成路径 `asw_ammo_drop`，效果完全一致）。
- **自动力场护盾**（**当前已关闭**，全部 9 个版本）：原设计是任一存活玩家血量低于 30 时，给血量最低者 **10 秒**斥力护盾（半径 300，弹开近身虫族速度 1000），全队共享 120 秒冷却。现在脚本里加了总开关 `SHIELD_ENABLED <- false`，`TickShield()` 开头直接 `return`，机制完全不触发；全部实现代码保留，把该常量改回 `true` 即可恢复。`#buy` 帮助里已不再宣传该功能。

---

## 四、精英虫图鉴

### 4.1 总览

| 精英 | 底材 | 血量 | 体型 | 外观 | 核心特性 |
|---|---|---|---|---|---|
| 追踪虫 | 普通虫（工蜂/跳虫/红跑者） | 150 | 1.0 | 青色 `0 255 255` | 移速 ×2（`C2` 为 **×1.7**），近战伤害 ×2，**优先咬 VIP** |
| 武斗虫 | 新建 `asw_drone_uber`（`flinchable=0`） | 1500 | 1.2 | 红色 `255 0 0` | **不会硬直**，移速 ×1.5（`C2` 为 **×1.4**），近战伤害 ×1.5，命中玩家约 **45%** 撞倒 |
| 电甲虫 | 普通虫 | 300 | 1.2 | 不染色 + 电环绕材质 | 每秒电击半径 70 内队员 8 点，自身免疫电击 |
| 重甲虫 | 普通虫 | 5000 | 1.5 | 蓝色 `0 80 255` | 高血量肉盾，移速 ×0.5（很慢）；近战固定 **50** 点（原版爪虫 15），命中玩家约 **45%** 撞倒 |
| 泰坦自爆虫 | `asw_boomer` | 8000 | 2.0 | 原版 | 脚本自定义的精英自爆虫（不改原版血量）；脚踢固定 200，死亡补 54 只炮弹，炮弹引信 3 秒 |
| 幽灵自爆虫 | `asw_boomer` | 原版 800 | 原版 1.0 | **半透明紫色**（`kRenderTransColor`） | **无碰撞（打不中）+ 能攻击 + 脚踢原版伤害**；靠近蓄气 3 秒后原版自爆：**自爆瞬间 20 点脚本直伤**（半径 240）+ **自爆后的小炸弹伤害完全原版**（55 / 半径 240，穿甲按护甲减半）；不进 `g_eliteIdx`/`g_boomers` |
| 寄生虫 | `asw_parasite` | 原版 25（受难度加成） | 1.0 | 原版 | 无额外强化，**每波最多 60 只**虫潮压制（人数倍率放大后硬封顶） |
| 潜猎虫 | 普通虫 | 150 | 1.0 | **完全隐身** | **打中玩家 / 受到伤害都显形 1 秒**（半透明暗影），到点立刻重新隐身，**追杀 VIP** |
| 暗影蚁狮 | `npc_antlionguard_normal` | 2000 | 1.15 | 原版（材质不吃染色） | **生成即完全隐身，打中玩家或自身受到伤害后显形 1 秒**（半透明暗影；**任一触发都刷新窗口，1 秒内没有再次触发就恢复隐身**）；**开夜视镜时强制显形**；移速为普通蚁狮守卫 **×2**（`C2` 为 **×1.8**）；**冲撞 80 / 近战 30**（原版 20/10），引擎难度放大后**统一封顶 60**，撞倒水平力度 700；每波 2~5 只；**刷新即起播战斗 BGM**（与梦魇虫共用同一条轨道） |
| 超级收割者 | `asw_harvester` | 3000 | 1.6 | 原版（放大） | 接触 **20**；**引擎原生产仔**（约 1 秒 1 只）、上限 **40**；崽（xenomite）血量 **×2**、伤害恢复原版基础 **15**；死亡爆崽 **10~20 只**（散布半径 ×2.5）；每波 1~3 只 |
| 休眠武斗虫 | `asw_drone_uber`（`flinchable=0`） | **2300** | 1.2 | 同武斗虫 | **生成即完全冻结、不会主动攻击**；累计挨打 **300** 才唤醒，唤醒后**先原地发怒**再按武斗虫属性开打；每波 5~10 只（见 4.14） |
| 烈焰爪虫 | `asw_drone` | **1200** | **1.2** | 本体持续燃烧 | 免疫火焰与燃烧地雷；移动留下 **3 秒**原版火焰；近战基础伤害 **30** 并点燃玩家；踩火或被咬后的持续燃烧、冰雷/医疗灭火、自然熄灭均走原版机制；脚本移速倍率 **1.3**，每波数量同电甲虫（见 4.15） |
| 大型蚊蜂 | `asw_buzzer` | **150** | **1.8** | 原版（不染色） | 近战/接触伤害 **×3**（原版 `sk_asw_buzzer_melee_dmg`=15）；移速 **×2**（300 → **600**，正好等于引擎 `LimitSpeed(300×2)` 的上限）；**完全免疫电击伤害**，且**被电击不会硬直/减速**；毒雾致盲时长 `asw_buzzer_poison_duration` 0.6 → **1.0** 秒；每波 5~10 只（见 4.16） |
| 寄生爪虫（**仅 C2 Elite 与 RNG6 版**） | `asw_drone_uber` | **1300**（brutal；基础 500 ×2.6） | **1.3**（原版模型缩放） | 橙色 `250 103 5` + 背上 parasite 挂件 | 复刻 ASBI 的 `drone_mutation_carrier`：**不套精英变异**（按普通异形吃 ASBI 移速/伤害补偿）；移速只有普通爪虫的一半（`asw_uber_speed_scale 0.5`）；死亡时在挂件位置放出一只真 `asw_parasite`；每波 **3~6 只**（见 4.17） |
| 喷射虫 | `asw_ranger` | **300** | **1.2** | 淡红 `255 140 140` | 远程抛射（`asw_mortar_round`，原版攻击方式不变）；**伤害 ×2.5**（炮弹爆炸的 attacker 就是本体）；移速沿用精英侧兜底 1.4（`asw_ranger` 无 speedboost ConVar）；每波 **4~8 只**（见 4.18） |
| 炮浆虫 | `asw_mortarbug` | **1000** | **1.4** | 红 `255 0 0` | 抛射 `asw_mortarbug_shell`；**伤害 ×2**；弹速 **600** / 引信 **1.5 秒** / 移速 **1.3** / 炮弹重力 **1.6**（4 个全局 ConVar，见 4.19）；每波 **2~4 只** |
| 梦魇虫 | 新建 `asw_drone`（`flinchable=0`） | 15000 | 1.3 | 纯黑 `0 0 0`（乘色三通道归零 → 纯黑剪影） | **独立刷 1 只、可多只并存**（120~240 秒随机；不进波次轮换）；未惊醒时不攻击、**原地静止 + 完全冻结**，累计挨打 500 才暴走（解冻并恢复 1.1 倍移速）；惊醒后先显形 10 秒，之后隐身 2 秒 / 显形 5 秒交替；**血量跌破 10000 后每 3 秒召 3~6 只梦魇幼虫**（见 4.9） |

> 所有精英生成后都会强制锁定最近的存活队员为仇恨目标，避免远距生成时原地发呆。 **梦魇虫 / 休眠武斗虫例外**：未唤醒时每帧清空仇恨（不攻击，**梦魇虫已实机验证**）、把移速压 0、写 `m_flFrozen=1` 完全冻结 → 原地静止、不跟随玩家（梦魇虫的代价是冰霜材质盖掉黑色，详见 4.9）。
> 每一波刷出时会全服广播对应提示（`ELITE_SPAWN_MSG`）：追踪虫来袭！请保护VIP！ / 武斗虫来袭！ / 电甲虫来袭！ / 重甲虫来袭！不要恋战！ / 检测到泰坦自爆虫！ / 寄生虫潮来袭！ / 潜猎虫来袭！猜猜它在哪？？ / 检测到暗影蚁狮！！！猜猜它在哪？？ / 检测到休眠武斗虫！别惊动它们！ / 检测到烈焰爪虫！！ / 检测到大型蚊蜂！！ / 寄生爪虫来袭！它背上还挂着寄生虫！（仅 `C2 Elite WB Hordes`） / 精英喷射虫来袭！ / 检测到精英炮浆虫！！（后两条全部 7 个版本）

### 4.2 追踪虫

- **血量** 150，**移速** 原版 ×2（`m_fSpeedScale` 直接参与 `GetIdealSpeed()`）。
- **近战伤害 ×2**（按实体 entindex 记录判定，不依赖 classname）。
- 每 0.5 秒把仇恨强制改到**距离最近的存活护送目标**。
- **优先咬 VIP（不是只打 VIP）**：AI 端强制仇恨之外，伤害钩子再做一道纠偏——它打到非护送名单的队员时，**伤害照常结算**（虫族对任何玩家都必须有伤害），但会立刻把仇恨拉回最近的要员并重新下达移动指令，所以它下一拍就掉头，几乎不会在普通队员身上纠缠。
- 单人模式（无 VIP）时没有要员可追，退回普通索敌，伤害仍为 ×2。

### 4.3 武斗虫

- **血量** 1500，**体型** ×1.2，红色染色。
- **移速** 原版 ×1.5（`m_fSpeedScale`）。
- **近战伤害 ×1.5**（`BRAWLER_DMG_MULT`，在伤害钩子里按实体 entindex 放大，不依赖 classname）。
- **攻击速度保持原版**：爪虫近战间隔由攻击动画长度决定，而播放倍率每帧被引擎用全局 convar `asw_drone_attack_speed`（1.25）重写，脚本抢写不可靠，已放弃该方案。
- **撞倒玩家**：命中玩家操控的陆战队时有 **45%** 概率把人摔倒（`KNOCK_CHANCE`），**原地摔**、不会被击飞或滑走；同一玩家 **4 秒**内最多摔一次（`KNOCK_COOLDOWN`），避免多只围殴时被永久锁在地上。只对玩家生效，AI 队友不摔。这是引擎的 `Knockdown` 摔倒动作，**不是**血量归零的倒地濒死，不涉及救援/扣分逻辑。
- **免疫硬直**：实体以 `flinchable=0` 在生成前写入（`m_bFlinchable` 是普通 C++ 成员，已刷出的虫无法修改，所以采用“击杀引擎虫 → 原位新建 `asw_drone_uber`”的方式）。此外生成时写 **`teslable="0"`**：电击类（EC-02 眩晕雷 / 22A7-Z 震撼弹 / 电磁线圈 / 电枪 / V45 电甲）的 `DMG_SHOCK` 伤害照常结算，但**不会触发 `ElectroStun` 电晕硬直**，也不会吃电击减速。

- **火焰有效（2026-11-24 调整）**：不再免疫火焰——`DMG_BURN`(8) / `DMG_PLASMA`(16777216) 正常造成伤害并按引擎原版规则点燃（会有着火特效）。目前只有烈焰爪虫保留火焰免疫。

### 4.4 电甲虫

- **血量** 300，**体型** ×1.2，保留普通虫颜色，外加引擎电击环绕材质（`m_bElectroStunned`）。
- `Teslable=0`：不会被其它电击类效果控制。
- 每秒对半径 **70** 内的存活队员造成 **8** 点伤害，同时持续续期电击材质。
- convar `asw_alien_stunned_speed` 保持原版 **0.3**（电系武器对普通虫仍有减速）；电甲虫自身的减速由脚本每帧清 `m_fHurtSlowMoveTime` 抵消（`ShouldMoveSlow()` 判据），既保留电环绕视觉又不被减速。

### 4.5 重甲虫

- **血量** 5000，**体型** ×1.5，蓝色染色。
- **移速** 原版 ×0.5（`m_fSpeedScale`，直接乘进 `GetIdealSpeed()`）——又大又慢的肉盾，适合放风筝。
- **近战伤害 50**：原版爪虫近战是 15（`sk_asw_drone_damage`），脚本在伤害钩子里按 `g_heavies` 改写成固定 **50** 点（`BLUE_GIANT_DMG`，绝对值、不随难度缩放）。受击方的 L3a 护甲层减伤照常叠乘。
- **撞倒玩家**：与武斗虫同一套规则——命中玩家操控的陆战队时 **45%** 概率原地摔倒，同一玩家 4 秒内最多一次。
- **每波数量** 2 ~ 5 只（`HEAVY_WAVE_MIN/MAX`，与泰坦自爆虫同为低量波），同样按在场人数倍率缩放（见 5.3）。

### 4.6 泰坦自爆虫

- **血量** 8000（仅脚本自定义的精英自爆虫，`BOOMER_HP`；地图预刷的原版自爆虫血量不受影响），**体型** ×2。
- **脚踢**：精英波的自爆虫固定 **200** 伤害（引擎原版 `sk_asw_boomer_melee_damage` 为 4~6，脚本在 `OnTakeDamage_Alive_Any` 里按 `g_eliteIdx` 改写；地图预刷的普通自爆虫仍为 4~6）。
- **小炸弹**：保持原版 **55** 伤害 / 半径 240，不做放大（按距离衰减）。
- **炮弹数量**：蓄气完成自然爆炸时引擎生成 8 只，脚本再补 54 只，合计 **62 只**；若蓄气未满就被打死，引擎只出 1 只，加补的 54 只共 **55 只**。
- **炮弹引信**：convar `asw_boomer_blob_fuse 3` → 实际 **2.75~3.66 秒**（引擎另加 `RandomFloat(-0.25, 0.66)`，原版为 2.75）。
- 注意：该引信 convar 对**所有**自爆虫炮弹生效（含普通自爆虫）。

### 4.6b 幽灵自爆虫（第 14/15 种波次精英，全部版本）

与泰坦自爆虫同为 `asw_boomer` 底材，但走的是"幽灵"路线 —— **四项特性**：

| 项目 | 行为 | 实现 |
|---|---|---|
| 无碰撞体积 | 玩家子弹 / 近战 trace 打不中它；但它自己仍能踢人、仍会自爆 | `a.SetCollisionGroup(48)`（`ASW_COLLISION_GROUP_PASSABLE`）；`ShouldCollide` 对该组恒返回 false（`asw_gamerules.cpp:6002-6004`）。它踢人时攻击方碰撞组固定为 `COLLISION_GROUP_PROJECTILE`、自爆走 `RadiusDamage`，都不看自身碰撞组，所以攻击照常生效 |
| 伤害原版（脚踢） | 脚踢 4~6（原版 `sk_asw_boomer_melee_damage`）、血量 / 体型原版 | **不写 `g_eliteIdx`**（脚踢不吃泰坦的 200）、**不写 `g_boomers`**（不自作主张补 36 炮弹）；血量 / 体型 / 脚踢伤害 ConVar 全不动 |
| 爆炸伤害 | **自爆瞬间 20 点 + 小炸弹原版** | 原版自爆**没有直伤**，只喷 1~8 只炮弹；本挑战补 **20 点脚本直伤**（半径 240，`ApplyGhostBoomerDamage`，`TakeDamage(20, DMG_BLAST, 爆虫本体)`）；炮弹伤害**完全保持原版**（`sk_asw_boomer_bomb_damage`=55 / 半径 240，`asw_boomer_blob.cpp:315`），脚本不改任何数值。归属识别：爆虫死亡同帧（`entity_killed` 事件，此时炮弹刚建好、本体还没被 `UTIL_Remove`）用 `blob.GetOwner()` 把炮弹 entindex 登记进 `g_ghostBlobs`（`GhostBoomerMarkBlobs`）——**不能靠 attacker 认**：炮弹爆炸时母体已被移除，`m_hFirer` 句柄失效，`CTakeDamageInfo` 会把 attacker 兜底成 inflictor（炮弹自己，`takedamageinfo.cpp:40-48`） |
| 小炸弹 vs 动力护甲 | 幽灵虫的炮弹**不吃**护甲的"防小爆虫"免伤，按护甲层数减半（= 原版）；普通自爆虫的炮弹仍对穿甲队员完全免伤 | 伤害钩子护甲块按 `inflictor.entindex() in g_ghostBlobs` 区分（爆炸瞬间炮弹实体仍有效，认得准） |
| 半透明紫色 | 整体紫色半透明剪影，`kRenderTransColor` 纯色覆盖 | `m_nRenderMode = 1`（`GHOST_BOOMER_RENDER`）、`Color "170 80 255"`、`Alpha 110`；用纯色覆盖绕开 boomer 材质无 `$color2` 的乘色问题 |
| 自爆条件原版 | 靠近 200 单位 → 蓄气 3 秒 → 自伤致死 → 喷 1~8 只原版炮弹 | 完全不改引擎 `ExplodeBehavior`（`asw_ai_behavior_explode.cpp:153,242,262-271`） |
| 死亡瞬间直伤 | **20**（半径 240） | 脚本补 `TakeDamage(20, DMG_BLAST, 爆虫本体)`；attacker 传爆虫本体（`entity_killed` 事件里它还没被移除），伤害钩子能认成虫族来源 → VIP 被炸倒仍按"虫族击倒"记分（扶起 +100） |

- **刷新**：走常规精英波轮换（种类随机、不与上一波重复），每波 **5~10 只**（`ELITE_WAVE_MIN/MAX`，吃 5.3 的人数倍率）。
- **实机自检（控制台日志）**：
  - `[幽灵自爆虫] idx=NN 死亡: 登记炮弹 N 只 (伤害原版), 脚本直伤 20` —— 死亡结算走通了（登记数 ≥1 即说明炮弹归属已标记，小炸弹按原版结算）。
  - `[爆炸诊断] victim=NN dmg=NN dtype=64 inflictor=... attacker=...` —— 任何落到玩家身上的爆炸伤害都会打印（≥20 点才打），用来核对伤害来源：
    - `inflictor=asw_boomer_blob` → 引擎炮弹（原版 55×衰减；幽灵虫的与普通虫的数值相同，差别只在穿甲是否免伤）
    - `inflictor=asw_boomer` → 爆虫本体的自爆半径伤害（仅 suicide 类型，原版 boomer 不用）
    - `inflictor=null` → 脚本直伤（`TakeDamage(20, DMG_BLAST, 爆虫本体)` 的 inflictor 是玩家自己、attacker 是爆虫）
- **刷新广播**：`检测到幽灵自爆虫！！子弹打不中它，躲开自爆！ Ghost Boomer detected!! Bullets pass through - dodge the blast!`
- **实战提示**：打不中，只能躲开它的自爆范围；闸门触发前（进入蓄气前）远程也打不到它，所以不要浪费弹药，靠走位。

### 4.7 寄生虫

- 直接生成原版 `asw_parasite`（基础血 25，随难度系数加成），不染色、不放大。
- 直接生成于 `Director.FindHordePosition` 返回的合法远点，不扫描/替换场上已有的虫。
- 从**第 1 波**起就有概率被抽中，与其它精英同级。
- **数量单独放量**：每波 **20 ~ 60 只**（`PARASITE_WAVE_MIN/MAX`；常规精英 5~10 只，重甲虫与泰坦自爆虫 2~5 只）——原版 25 血好清，走"虫潮"定位，靠数量压制。所有类型都会再乘 5.3 的在场人数倍率，**但寄生虫另有硬上限 `PARASITE_WAVE_CAP 40`**：>6 人时倍率 1.5 会把区间放大成 30~90，脚本先钳住上限再随机，变成 **30~40**，最多不超过 40 只（避免同屏过多寄生虫掉帧）。

### 4.8 潜猎虫

- **血量** 150，其余属性同普通爪虫（不染色、不放大、不放速）。
- **完全隐身**：`m_nRenderMode` 写 `kRenderNone(10)`，客户端整个模型不渲染（连阴影都没有），只能靠听声辨位。
- `STALKER_ALPHA` 改成 1~60 则改用 `kRenderTransAlpha(4)` + 半透明，能看到朦胧轮廓（推荐 20）。
- **隐身机制与暗影蚁狮完全一致**：**打中玩家** 或 **自己受到伤害**都会显形 **1 秒**（`SHADOW_REVEAL_SECS`，与暗影蚁狮共用同一个窗口），显形时是 **`ANTGUARD_REVEAL_ALPHA`（110）的半透明暗影**；`TickStalkers()` 每帧检查，到点**立刻**恢复完全隐身。夜视镜开启期间强制显形。显形由伤害钩子触发，与伤害大小无关（即使这一击被护甲/免疫归零，挨打同样露脸）。**被冰雷冻住的整段时间也会显形**：`TickStalkers()` 每帧读 `m_flFrozen`（`FrozenNow()`），冻结中按半透明暗影渲染，**解冻当帧立刻恢复隐身**——因为冰雷只冻结、不造成伤害，不经过伤害钩子，所以单独补了这条判定。
- **BGM 音源**：与暗影蚁狮 / 梦魇虫共用同一条 BGM 轨道 —— **刷新即随机起播**，只要场上还有存活潜猎虫就一首接一首循环，潜猎虫全部消失（且没有其它音源）才停（见 4.9）。
- 与追踪虫一样**优先追杀 VIP**，但**没有**伤害加成（原版近战伤害）。

### 4.9 梦魇虫（独立刷新，不进波次轮换）

- **刷新**：独立计时器取下一次刷新时刻 —— **`SLEEPER_SPAWN_MIN` = 120、`SLEEPER_SPAWN_MAX` = 240，即每 120~240 秒随机一只**（每次到点后重掷下一次）。到点就刷 **1 只**，**不再检查场上是否已有存活的梦魇虫** —— 多只可以同时存在，各自独立计时、刷点、惊醒、召幼虫；刷点用 `Director.FindHordePosition` 的合法远点。刷新时全服广播 `检测到？？？，攻击力：？，血量：？`（按需求原样保留问号，**红色字** `TextColor(255, 0, 0)`）。
- **基础属性**：血量 **15000**、体型 **1.3 倍**、**纯黑**（`EntFire Color "0 0 0"`，乘色三通道归零 → 纯黑剪影，只靠轮廓与遮挡辨认）、**免疫硬直**（`asw_drone` 底材 + Spawn 前写 `flinchable=0`）。移速分两段：**未惊醒 0**（`SLEEPER_DORMANT_SPEED`，原地静止），**惊醒后 1.1 倍**（`SLEEPER_SPEED_MULT`，`WakeSleeper` 里恢复）。
- **可被冰雷冻结（2026-11-24 调整）**：生成时不再写 `freezable=0`（`m_bFreezable` 默认 true，`asw_inhabitable_npc.cpp:170`），冰雷的 `FreezeAliensInRadius -> Freeze()` 现在能冻住它：未惊醒时本来就每帧强制冻结（外观带冰霜），**惊醒后同样能被冰雷定住**（冻结时长按冰雷自身 `m_flFreezeAmount`，基础 1 秒 + 手雷冰冻时长技能加成）。
- **免疫减速（电击 / 受伤）**：每帧把 **`m_fHurtSlowMoveTime` 清 0**。它是 `ShouldMoveSlow()` 的唯一判据（`asw_inhabitable_npc_shared.cpp:47`），而 `GetIdealSpeed()` 和 `ModifyAutoMovement()` 里的 `asw_alien_stunned_speed`（电击 0.3×）与 `asw_alien_hurt_speed`（受伤减速）**都写在 `if (ShouldMoveSlow())` 内部** → 清 0 即完全失效（与电甲虫抵消减速同一写法）。不清 `m_bElectroStunned`，所以电击的视觉/电死特效照旧，只是不减速。**2026-11-24 起生成时再写 `teslable="0"`**：`DMG_SHOCK` 伤害照常，但引擎不会调用 `ElectroStun`，连电晕硬直也不会出现。
- 结果：电枪、电甲虫电弧的“减速”压不住梦魇虫（每帧清 `m_fHurtSlowMoveTime`）；但**冰雷现在可以直接冻住它**（`Freeze()` 不是减速，走 `IsMovementFrozen()`，清 `m_fHurtSlowMoveTime` 拦不住），冻结期间完全不能移动。能拖住它的还有爆炸的物理击退，以及它自己 15000 的血量。
- **不攻击 + 不跟随**：脚本每帧把 `m_hEnemy` 置空（datamap `FIELD_EHANDLE`；`SetPropEntity(..., null)` 会 `baseHandle.Set(NULL)`）→ AI 失去敌人、不攻击玩家（**已实机验证**）；同时把 `m_fSpeedScale` 压 **0**（`GetIdealSpeed() = BaseClass::GetIdealSpeed() * m_fSpeedScale`，`asw_inhabitable_npc.cpp:466`）→ 理想速度 0。再按实测反馈**启用完全冻结**：`SLEEPER_HARD_FREEZE <- true`，休眠期每帧写 `m_flFrozen=1` + 续期 `m_flFrozenTime`，`IsMovementFrozen()`（`GetFrozenAmount()>0.5`，`asw_inhabitable_npc_shared.cpp:40-43`）让引擎级 `GetIdealSpeed()` 直接返回 0 —— 两层双保险，确保不跟随玩家。`m_flFrozen` 是 `CNetworkVar` + `SendPropFloat`（`baseanimating.h:447 / .cpp:270`），VScript 可写。惊醒时 `WakeSleeper()` 解冻并把移速恢复成 1.1 倍。**代价**：客户端按 `GetFrozenAmount()` 渲染冰霜材质，会盖掉黑色；若想保留纯黑外观，把开关改回 `false`（只靠 0 速静止）。
- **火焰有效（2026-11-24 调整）**：不再免疫火焰——`DMG_BURN` / `DMG_PLASMA` 正常造成伤害并按引擎原版规则点燃（会有着火特效），火焰伤害也会计入 `SLEEPER_WAKE_DMG`（500）的惊醒累计。目前只有烈焰爪虫保留火焰免疫。
- **惊醒**：累计受到玩家 **500** 点伤害后触发，**红色字**广播 `你惊扰了梦魇虫，有什么遗言吗？？？` / `You disturbed the Nightmare. Any last words???`（中英双行），立刻把仇恨指向最近存活队员并开始攻击。
- **惊醒先发怒**：`StartSleeperRage()` 会先播爪虫模型自带的 **`roar`** 序列（activity = `ACT_ALIEN_SHOVER_ROAR`，引擎自己也用它做 `SCHED_ALIEN_SHOVER_ROAR`），时长取序列实际长度（**0.9~2.4 秒**，`SLEEPER_RAGE_MIN/MAX`）。发怒期间 `m_fSpeedScale` 压 **0**（原地不动、不追人），AI 每拍会改序列，脚本每拍按回 `roar`；同时 `EmitSound("ASW_Drone.Alert")` + 半径 600 内 `ScreenShake` 6 幅度 0.6 秒。吼完恢复 1.1 倍移速正式开打。

- **背景音乐（BGM，梦魇虫 / 暗影蚁狮 / 潜猎虫 / 仅剩 VIP 共用一条轨道）**：梦魇虫**一进入攻击行为（惊醒）**、**暗影蚁狮被刷出**、**潜猎虫被刷出**、或**场上仅剩 VIP（保镖全灭）**时立刻随机起播（`SLEEPER_BGM_DELAY <- 0.0`，当帧起播），**一首播完 → 静默 2 秒**（`SLEEPER_BGM_GAP`）**→ 随机换下一首**，一直循环到**四类音源都消失后再宽限 10 秒**（`SLEEPER_BGM_GRACE`）才停：场上既没有「已惊醒且存活」的梦魇虫、没有存活的暗影蚁狮、没有存活的潜猎虫、也不再是「仅剩 VIP」状态（例如有队友复活加入）才停。这样潜猎虫这类 250 血的虫被打死时，音乐不会「刚起个音就停」而被听成没播。多个音源同时存在时**谁最后死谁负责停**，不会中途断歌、也不会叠两首；只剩沉睡梦魇虫同样会停，任务结束 `g_escortDone` 也收轨。曲库 2 首，**全部是游戏自带音乐**，不需要任何额外音频文件、联机也不用下发：

  | 文件 | 时长 |
  |---|---|
  | `music/hl1_song10.mp3` | 104.5 秒 |
  | `music/hl1_song17.mp3` | 124.0 秒 |

  选曲结论（实测）：同一台机器上，`play music/hl1_song10.mp3`、`play music/hl1_song17.mp3` 有声音；`vlvx_song11`、`parking_battle`、`hl2_song12_long`、`hl2_song20_submix0`、`hl2_song14/16`、`combine_battle_*`、`timor_battle.wav` 等无论用 `play`、jukebox、`EmitSoundTable` 还是 `ambient_generic` 都无声（文件本身完整、参数一致，ffmpeg 解码 0 错误，属引擎解码器只认部分编码批次）。因此固定用这两首，其它曲目不要再加入曲库。

  实现要点：随机时**不会连着放同一首**（抽中上一首就顺延一个）；**发声通道与官方地图音乐完全一致**——生成 `ambient_generic` 实体（`health=10` 满音量、`radius=0` 无衰减、`spawnflags=1` 全图可闻+循环），`Spawn()` 时引擎自己 `PrecacheScriptSound`，之后 `UTIL_EmitAmbientSound` 发声；**停止必须先发 `StopSound` 输入、再延迟 `Kill`**（循环静态音是独立通道，只 `Kill` 实体不会静音）。**共用同一条 BGM 轨**：`BgmHasSource()` 每帧检查「存活的暗影蚁狮」「存活的潜猎虫」「已惊醒且存活的梦魇虫」「`VipAloneNow()` = 至少 1 名存活 VIP 且 0 名存活保镖」，任一存在就继续放；`TickSharedBgm()` 在**没在播**时只要 `BgmHasSource()` 成立（**任意一类音源**）就会 `StartSleeperBgm()` 随机起播 —— 所以**场上只要还有存活的暗影蚁狮 / 潜猎虫，每一帧都会保证音乐在播**；音源从无到有的那一帧还会清掉退避时刻、当场起播，不空等。四类都清空时才 `SleeperBgmStopAll()`；已在播时新刷出的虫**不打断当前这首**（不重新抽曲、不叠音轨）。实体生成失败会打印一次 `错误@bgmamb`，且不会把状态标成「在播」（1 秒后重试）。音量由 `health`（0~10）与游戏「音乐音量」共同决定；`SLEEPER_BGM_ENABLED <- false` 可整体关掉。
  **跨局不遗留**：任务结束 `CleanupOnMissionEnd()` 调 `SleeperBgmStopAll()` → 先对当前 `ambient_generic` 发
  `StopSound` 再延迟 `Kill`，并按名字 `asrd_bgm_amb` 清掉所有残留实体，不依赖 `g_bgmSong`；脚本每局重新编译执行后，`TickSharedBgm()` 首帧还会无条件再清一次
  （`SleeperBgmStopAllSongs()` + `g_bgmCleaned` 标志），同图重试也会在局末重置该标志。
  原因是循环静态音不会随脚本作用域重建而消失，而新一局 `g_bgmSong` 会重置为空串、根本查不到上一局播的是哪首，
  必须全曲库停场才不会把音乐带进下一局。
- **攻击力**：惊醒后每一下对玩家固定 **100** 伤害；对门 / 破坏物 / 哨戒塔等非玩家目标同样是 **100**（`SLEEPER_ATTACK_POWER`）。未惊醒时伤害钩子里兜底归零。
- **隐身循环**：惊醒后先显形 **10 秒**（`SLEEPER_FIRST_VISIBLE`），之后按「隐身 **2 秒** + 显形 **5 秒**」无限交替（`SLEEPER_INVIS_DURATION` / `SLEEPER_VISIBLE_DURATION`，7 秒一轮）。隐身复用潜猎虫的 `m_nRenderMode = kRenderNone(10)`，**即便被打中也不显形**（不进 `g_stalkers` 表，钩子里只有潜猎虫会显形）。
- **梦魇幼虫召唤**：惊醒后血量跌破 **10000**（`SLEEPER_MINION_HP_GATE`，正好半血）起，每 **3 秒**（`SLEEPER_MINION_INTERVAL`）召出一波 **3~6 只**梦魇幼虫（`SLEEPER_MINION_MIN` / `_MAX`，每次在区间里随机）；**刷新点与精英波完全一致**，走 `Director.FindHordePosition` 的合法远点（取不到时才退回 `SLEEPER_MINION_RADIUS` = 160 单位的身边兜底）；跌破阈值的第一拍立刻召一波，之后按 3 秒节奏一直召到精英死亡。场上存活幼虫硬上限 **40** 只（`SLEEPER_MINION_CAP`，防无限叠加卡服），死亡句柄每帧清理、不占额度。
- **梦魇幼虫属性**：血量 **100**、体型 **0.9 倍**（接近普通虫大小，一眼能认出但不再是小点）、移速 **1.3 倍**、**纯黑**（沿用 `SLEEPER_TINT` = `0 0 0`）、**免疫硬直**（底材 `asw_drone` + Spawn 前写 `flinchable=0`）、**不会隐身**（不写任何 `m_nRenderMode`，与精英的隐身循环无关）。攻击力固定 **30**（`SLEEPER_MINION_DMG`，伤害钩子里直接改写，对玩家 / 门 / 任何目标都是 30）。
- **挡路的哨戒塔会先被拆**：每 **0.25 秒**（`SLEEPER_SENTRY_CHECK`）判一次「它到最近存活玩家的水平连线」是否被哨戒塔挡住 —— 判定用的是几何距离：塔中心到这条线段**垂直距离 ≤ 70**（`SLEEPER_SENTRY_WIDTH`）、投影落在两人之间（两端各让开 48，`SLEEPER_SENTRY_NEAR`）、高度差 ≤ 120（`SLEEPER_SENTRY_Z_TOL`，避免跨楼层误判）。命中就把仇恨改成那座 `asw_sentry_base`（每拍重申 `m_hEnemy`，防止引擎清掉），塔死掉或不再挡路则把仇恨还给最近的玩家。拆塔伤害走伤害钩子：塔不是 `asw_marine` → `SLEEPER_ATTACK_POWER` **100**（默认 300 血的塔需 3 下，开了 `sm_asrd_sentry_health_mult 5.0` 的 1500 血塔需 15 下）。
- 不参与 `ELITE_NAMES` 波次轮换，也不吃波次广播；与精英波轮换（现存版本均为 10~15 秒）完全独立。

---

### 4.10 暗影蚁狮（HL2 系 NPC，第 8 种波次精英）

- **底材**：`npc_antlionguard_normal`（模型 `models/antlion_guard.mdl`，引擎注册为 `CNPC_AntlionGuard`）。RD 已在其代码里做了 `CASW_Marine::AsMarine()` 适配（`npc_antlionguard.cpp:1408`），会正常把陆战队当敌人。
- **隐身（核心特性）**：生成即**完全隐身**（`m_nRenderMode = 10` / kRenderNone，连影子都没有）；**只有在它打中玩家、或它自己受到伤害后才显形，窗口 `SHADOW_REVEAL_SECS` = 1.0 秒**：伤害钩子判断 `victim` 是玩家、`attacker` 是这只暗影蚁狮时，把截止时间重写为 `Time() + 1.0`，所以**持续打到玩家就持续显形**，只要 1 秒内没有再打到玩家，`TickShadowAntlion()` 每帧检查到点就**立刻恢复隐身**。玩家打中它同样会显形，两种触发共用同一个 1 秒窗口。**被冰雷冻住的整段时间也会显形**：`TickShadowAntlion()` 每帧读 `m_flFrozen`（`FrozenNow()`），冻结期间按半透明暗影渲染，解冻当帧立刻恢复隐身（冰雷不造成伤害，不经过伤害钩子，故单独判定）。**开夜视镜时强制显形**（每帧查 `NightVisionOn()`，关掉夜视立刻恢复隐身）。
- **火焰有效（2026-11-24 调整）**：不再免疫火焰——`DMG_BURN` / `DMG_PLASMA` 正常造成伤害并按引擎原版规则点燃（会有着火特效），且火焰伤害同样触发显形 1 秒（暗影蚁狮已从伤害钩子的火焰免疫名单移除，后面"受到伤害 → 显形"分支会执行）。
- **血量** 2000（`ANTGUARD_HP`，原版 `sk_antlionguard_health` = 500，本挑战 4 倍），**体型** ×1.15。
- **刷新即起播 BGM**：曲目、随机规则、音量与梦魇虫完全一致（共用 `SLEEPER_BGM_*` 与同一条 `g_bgmOn` 轨道，见 4.9）。只要**场上仍有存活暗影蚁狮**就算音源 —— `TickSharedBgm()` 每帧按 `BgmHasSource()` 兜底起播，不只是刷出那一帧；若同时有已惊醒的梦魇虫、存活的潜猎虫或「仅剩 VIP」状态，要**四类音源都消失**音乐才停；已在播时不重新抽曲，不叠两首。另外**场上仅剩 VIP 时也会随机起播**同一套曲目（第四个音源，见 4.9）。
- **颜色改不了（材质限制）**：`models/antlion_guard/antlionguard.vmt` 是 `RDCharacter` 着色器且**没有 `$color2`**，引擎的 `m_clrRender` 不参与着色 → `EntFire "Color"` 对它完全无效（青色、近黑都试过，实测都是原版颜色）。所以只能用**透明度**这一个杠杆：`ANTGUARD_REVEAL_ALPHA` 控制显形时的不透明度（现在 **110 = 半透明暗影**）；想要完全不透明就设 255。
- **夜视镜可强制显形**：`TickShadowAntlion()` 每帧查 `NightVisionOn()`，夜视开启期间所有暗影蚁狮按显形渲染（不看显形窗口），关掉夜视瞬间恢复隐身。显形时必须显式把 `m_nRenderMode` 从 `kRenderNone(10)` 改回 `kRenderTransAlpha(4)`（`EntFire "Alpha"` 只写 alpha、不改 RenderMode，`baseentity.cpp:4594`），否则实体仍不渲染，夜视与受击显形都看不到。
- **移速 ×2**：`CNPC_AntlionGuard::GetIdealSpeed()` = `boost × Base::GetIdealSpeed × m_flPlaybackRate`，脚本把 `m_flPlaybackRate` 写成 **2.0**（`C2` 为 **1.8**）；该字段可能被逐段动作重写，`TickMeleeTables` 每 0.5 秒补写一次。注意它同时会加快动作播放速度。
- **伤害**：**冲撞 80 / 近战 30**（原版 `sk_antlionguard_dmg_charge` = 20、`dmg_shove` = 10）。由 `EnsureAntlionConvars()` 开局把这两个引擎 ConVar 下发为 80 / 30，**由引擎自己区分冲撞与近战**；注意引擎里这两者的伤害类型**都是 `DMG_CLUB`(128)**，VScript 钩子无法区分，所以钩子不改写基准数值，只把**引擎难度放大后的伤害封顶到 60**（`ANTGUARD_MAX_DMG`），再叠加护甲层/V45 减伤。物理撞击、爆炸按原版走。
- **撞倒力度**：命中陆战队后引擎调用 `Knockdown`，水平力度取 `asw_shieldbug_knockdown_force`（脚本设为 **700**，原版 500）、上抛取 `asw_shieldbug_knockdown_lift`（原版 300）。**这个 ConVar 是全局的，电甲虫（盾虫）近战撞倒也会一起变成 700。**
- **冲撞的起手距离是引擎写死的 256~2048**（`npc_antlionguard.cpp` 的 `ANTLIONGUARD_CHARGE_MIN/MAX` 宏），没有对应 ConVar，VScript 改不了。
- **刷怪**：与其它精英同一套 `SpawnEliteDirect` + `Director.FindHordePosition` 远点生成；由于体型大，每波单独压低到 **2~5 只**（`ANTGUARD_WAVE_MIN/MAX`），同样吃人数倍率。
- **注意**：它是 HL2 AI，不认 AS 异形的 `ChaseNearestMarine()`（该调用会被 try/catch 吞掉），依赖引擎自身索敌；若地图 nav 不连通，大体型可能卡门。

### 4.11 超级收割者（`asw_harvester` 底材，第 9 种波次精英）

- **底材**：`asw_harvester`（原版血量 200）。它会主动与陆战队保持距离、原地"产崽"，本身只有接触伤害。
- **血量** 3000（`HARVESTER_HP`），体型 **×1.6**（`HARVESTER_SCALE`），外观保持原版。
- **接触伤害** 20（原版 `asw_harvester_touch_damage` = 5），伤害钩子按 `g_harvesters` 精确改写，地图里的普通收割者仍是 5。
- **产崽：交还引擎原生逻辑**（`asw_harverter_suppress_children=0`、`asw_harvester_spawn_interval=1.0`），节奏与普通收割者一致，约 **1 秒 1 只**；同时 `asw_harvester_max_critters=40` 把引擎自带上限从 5 提到 **40**（三个都是全局 ConVar，无 per-entity 字段，由 `EnsureHarvesterConvars()` 开局下发）。
  - 为什么不再用脚本直产：引擎每次产仔要播完 `laying_egg` 动画（1~2 秒），`spawn_interval` 只能去掉动画后的冷却，**改 ConVar 到 0.3 秒不会更快**；脚本直产（`HARVESTER_MANUAL_SPAWN = true`，每 0.3 秒 `SpawnAlien("asw_parasite_defanged")`）实测没能稳定出崽，故默认关闭，开关保留备用。注意 `asw_harverter_suppress_children` 的拼写是引擎里的真实写法（`harver**t**er`）。

- **崽的属性**：崽是 `asw_parasite_defanged`（xenomite），原版 10 血 / 15 酸液伤害；脚本把 `rd_parasite_defanged_health` 设为 20（血量 ×2），`asw_parasite_defanged_damage` 保持原版基础 15（同样全局）。
  - **⚠ 全局副作用（注意）**：`asw_parasite_defanged_damage` / `rd_parasite_defanged_health` 是**引擎全局 ConVar**，没有 per-entity 字段 → **地图上普通收割者产的崽也吃 15 点酸液**，比普通收割者本体的接触伤害（原版 5）高 3 倍；本挑战只想要"超级收割者的崽"更强，却把全场 defanged 一起抬了。
  - **单次伤害口径**：`15 × 难度系数`。难度系数 = `1 + (引擎难度 - 5) × 0.2`（`asw_difficulty_alien_damage_step` 默认 0.2），引擎难度 = 技能档（easy3/normal5/hard7/insane10/imba13）+ **开局人数调整**（`asw_adjust_difficulty_by_number_of_marines`：5 个版本都设为 1 → 3 人 −1、≤2 人 −2；**开局快照、之后不再重算**）。`rd_difficulty_tier` **我们的挑战没有设置**，引擎默认 **0**（只有官方 `difficulty_tier1/2` 挑战或玩家手动改才会 +12/级）。
    - 非 Elite 模式（无 ASBI 补偿）：brutal 下 **4 人 39 / 3 人 36 / ≤2 人 33**。
    - **C2 Elite / RNG6 模式**：酸液（`DMG_ACID`）**不在** ASBI 补偿的近战判定里（该判定只有 `DMG_SLASH`/`DMG_CLUB`），所以 defanged 在两个模式下**数值相同**，仍是 3 人 36 / 4 人 39。
    - **穿 L3a 动力护甲：仍会受伤**（见 3.6）→ 正常吃 15 基础酸液。
- **死亡爆崽 10~20 只**：引擎 `Event_Killed` 硬编码爆 4~6 只，脚本在伤害钩子里补到总量 10~20（被大爆炸击杀时引擎不爆，脚本补满目标）。4~6 只的低量是引擎写死的，脚本只能"补"不能"减"。**散布半径 ×2.5**（原 8~28 → `HARVESTER_BURST_R_MIN/MAX` 20~70）。
- **每波 1~3 只**（`HARVESTER_WAVE_MIN/MAX`）：产崽型单位，少量就足以滚起虫潮。

### 4.14 休眠武斗虫（第 10 种波次精英；`C3 WB Hordes` 系列 为第 11 种）

- **底材 / 属性**：与武斗虫完全一致 —— `asw_drone_uber` 且 Spawn 前写 `flinchable="0"`（免畏缩硬直）、**`teslable="0"`（免电晕硬直，电击伤害照常）**、体型 ×1.2、近战伤害 ×1.5、命中玩家约 45% 撞倒、移速 `BRAWLER_SPEED_MULT`（常规版 1.5 / `C2` 为 1.4）。唯一不同的属性是**血量 2300**（`DORMANT_BRAWLER_HP`，武斗虫为 1500）。
- **火焰有效（2026-11-24 调整）**：不再免疫火焰——`DMG_BURN` / `DMG_PLASMA` 正常造成伤害并点燃；火焰伤害也会计入 `DORMANT_BRAWLER_WAKE_DMG`（300）的唤醒累计，可以用喷火把它提前唤醒。
- **休眠**：生成即完全冻结 —— 每帧清 `m_hEnemy`、`m_fSpeedScale=0`、`m_flFrozen=1` + 续期 `m_flFrozenTime`，与梦魇虫同款；不会主动攻击，伤害钩子还把它休眠期的攻击伤害兜底归零。每波 **5~10 只**（常规精英档 `ELITE_WAVE_MIN/MAX`，同样吃人数倍率）。
- **唤醒**：累计受到玩家 **300** 点伤害（`DORMANT_BRAWLER_WAKE_DMG`）后解冻，把仇恨指向最近存活队员，并**先原地发怒**再开打：复用梦魇虫的 `roar` 序列 + 咆哮音 + 屏幕抖动（`StartSleeperRage`，0.9~2.4 秒），发怒期间移速为 0，吼完恢复武斗虫移速。
- **与梦魇虫的区别**：它是波次轮换里的普通精英（不是 120~240 秒独立刷 1 只），没有隐身循环、不召幼虫、不拆塔、唤醒也不起播 BGM；唤醒后就是一只 2300 血的武斗虫。

### 4.15 烈焰爪虫（第 11 种波次精英；`C3 WB Hordes` 系列 为第 12 种）

- **底材 / 属性**：新建 `asw_drone`，血量 **600**、体型 **1.2**、近战基础伤害 **30**（既有护甲减伤照常）。
  生成时写入 `m_fSpeedScale = 1.3`（`FLAME_CLAW_SPEED_MULT`）；每波数量走电甲虫相同的常规精英档 **5~10 只**，再按 5.3 的人数倍率缩放。
- **本体燃烧与火焰免疫**：生成时点燃，本体熄灭后会自动重新点燃；`DMG_BURN` / `DMG_PLASMA` 伤害归零，因此免疫原版火焰攻击和燃烧地雷。其它伤害类型不免疫。
- **路径残留火焰**：每移动约 **24** 单位在当前位置生成一团原版 `env_fire`，每团在生成后 **3 秒**删除。精英死亡后不再产生新火，已经留下的火仍会保留到各自的 3 秒期限；任务结束会立即清理所有残留火。
- **玩家燃烧规则**：玩家碰到残留火时，由引擎原版自然火接触逻辑点燃；被烈焰爪虫近战命中也会点燃。持续燃烧伤害、冰雷或医疗灭火、一定时间后自然熄灭都遵循原版机制。近战点燃时长按当前难度读取原版 ConVar：简单 **6 秒**、普通 **8 秒**、困难 **12 秒**、疯狂/残酷 **15 秒**。
- **刷新广播**：`检测到烈焰爪虫！！ Flame Clawbug detected!!`

### 4.16 大型蚊蜂（第 12 种波次精英；`C2 Elite WB Hordes` 与 RNG6 版的第 14 种是寄生爪虫）

- **底材 / 属性**：`asw_buzzer`，血量 **150**（`BUZZER_HP`，原版 `sk_asw_buzzer_health` = 30）、体型 **×1.8**（`BUZZER_SCALE`），外观保持原版（不做染色）。
- **移速 ×2**：生成时写 `m_fSpeedScale = 2.0`（`BUZZER_SPEED_MULT`），`ManhackMaxSpeed()` 返回 `ASW_BUZZER_MAX_SPEED(300) × 2 = 600`；同时引擎自身有 `LimitSpeed(-1, ASW_BUZZER_MAX_SPEED * 2.0)` 的 600 上限，所以 2 倍正好是它可达到的最高速度。
- **伤害 ×3**：原版近战/接触伤害取自 `sk_asw_buzzer_melee_dmg`（15），按帧间隔累计、对玩家**每 1.5 秒**结算一次（`sk_asw_buzzer_melee_interval`）；伤害钩子把大型蚊蜂造成的伤害整体 **×3**（`BUZZER_DMG_MULT`），护甲减伤照常参与结算。
- **免疫电击且被电击不减速**：生成前写 KeyValue `teslable = "0"`（对应 `m_bTeslable`，见 `asw_inhabitable_npc.cpp`），引擎的 `ElectroStun()` 因此不会被调用 —— 既不硬直，也不会进入 `m_flElectroStunSlowMoveTime` 的 **×0.1** 减速；伤害钩子再把 `DMG_SHOCK` 伤害归零，做到完全免疫电击伤害。
- **毒雾时长**：`EnsureBuzzerConvars()` 一次性下发 `asw_buzzer_poison_duration = 1.0`（原版默认 0.6；该 ConVar 会按任务难度最高翻倍）。
- **刷新**：走常规精英波（`ELITE_WAVE_MIN/MAX` **5~10 只**，吃 5.3 的人数倍率），种类随机且不与上一波重复，与其它波次精英完全一致。
- **刷新广播**：`检测到大型蚊蜂！！ Giant Buzzer detected!!`

---

### 4.17 寄生爪虫（第 13 种波次；仅 `C2 Elite WB Hordes`）

复刻官方 ASBI 的 `drone_mutation_carrier` —— 来源是 `resource/alien_selection_asbi.txt` 里的一条 PRESPAWN（`AlienClass = asw_drone_uber` + `VScript = drone_mutation_carrier`）与游戏自带的 `scripts/vscripts/drone_mutation_carrier.nut`。

| 项目 | 数值 / 行为 | 来源 |
|---|---|---|
| 模型 | `models/aliens/drone/uberdrone.mdl`（`asw_new_drone 1`，RD 默认）；`asw_new_drone 0` 时 `models/swarm/drone/UberDrone.mdl`；模型缩放 `rd_drone_uber_model_scale 1.3` | `asw_drone_uber.cpp:16-23, 54` |
| 血量 | 基础 **500**（`asw_drone_uber_health`）× 难度系数 2.6 = **1300**（brutal，4 人以上）；本挑战 `asw_adjust_difficulty_by_number_of_marines 1` → **3 人 1200 / 1~2 人 1100** | `asw_drone_uber.cpp:13, 73-76` |
| 碰撞 / 体型 | `HULL_MEDIUMBIG`，`UTIL_SetSize(-17,-17,0, 17,17,69)` —— 模型 1.3 倍但碰撞与普通爪虫同级（原版故意改小以防卡门） | `asw_drone_uber.cpp:56-59` |
| 移速 | `CASW_Drone_Uber::GetIdealSpeed() = 爪虫基类 × asw_uber_speed_scale 0.5` → **只有普通爪虫的一半**；本挑战给非精英补 `m_fSpeedScale`，最终 = 0.5 × 1.9 = **0.95 倍**基础爪虫速，与 ASBI 完全一致；近战自动位移再乘 `asw_uber_auto_speed_scale 0.3` | `asw_drone_uber.cpp:14-15, 78-81, 137-156` |
| 近战伤害 | `sk_asw_drone_damage 15` × 难度系数 → **39**（brutal）；推力 `asw_drone_melee_force 1.67`，伤害类型 `DMG_SLASH`；**不享受武斗虫精英的 ×1.5** | `asw_drone_advanced.cpp:48, 864-873, 973` |
| 受到伤害（原版特性） | 能量武器 ×0.5、突击霰弹（AA12）**×0.45**、其他霰弹 ×0.6、沙鹰 / 重机枪分别按 `rd_deagle_bigalien_dmg_scale` / `rd_heavy_rifle_bigalien_dmg_scale` 缩放 → 实际比 1300 血更耐打 | `asw_drone_uber.cpp:83-135` |
| 命中硬直 | 原版（`flinchable` 默认 1），与武斗虫精英的 `flinchable 0` 不同 | 脚本未改 |
| 死亡掉落 | 1 只 `asw_parasite`：基础血 **25**（`rd_parasite_health`）→ brutal **65**；会跳脸寄生，不是异形螨（`asw_parasite_defanged`）的酸液自爆 | `asw_parasite.cpp:37, 1254-1262` |

> 注意：它不是「武斗虫精英」。虽然同一底材，但武斗虫精英被脚本改成 1500 血、1.5 倍近战、`flinchable 0`、脚本染色；寄生爪虫只染橙色 + 挂寄生虫，其余全按原版，所以血量反而比武斗虫精英低（1300 vs 1500，且受霰弹减伤）。

- **底材 / 属性**：`asw_drone_uber`，**不套任何脚本精英变异**（血量、体型、命中硬直全部保持原版），也**不进 `g_eliteIdx`** —— 所以在 `C2 Elite` 里按「普通异形」处理：吃 `TickAsbiNormalSpeed()` 的 1.9 倍实际移速，近战伤害也吃 ASBI 补偿。
- **外观（背上的寄生虫）**：整只虫用 `Color` 输入染成橙色 `250 103 5`；再 `Entities.CreateByClassname("prop_dynamic")` 建一个 `models/aliens/parasite/parasite.mdl`（`DefaultAnim ragdoll`、`DisableBoneFollowers 1`、`solid 0`、`disableshadows 1`），`SetParent` 到爪虫、再 `SetParentAttachment blood_spray` 挂到背上；0.2 秒后 `SetLocalAngles(0, 90, 0)` 转正（官方脚本用 `FireUser1` 完成同一步）。
- **死亡放出寄生虫**：`TickCarriers()` 每帧遍历 `g_carriers` 表，爪虫血量归零或实体失效时，取挂件当前坐标用 `SpawnAlien("asw_parasite", pos)` 生成一只真寄生虫（随后 `ChaseNearestMarine()` 锁敌），再销毁挂件；`g_carriers` 里只剩存活的爪虫。
- **刷新**：走常规精英波轮换（种类随机、不与上一波重复），每波 **3~6 只**（`CARRIER_WAVE_MIN/MAX`，吃 5.3 的人数倍率）——数量压低是因为每只死亡还会额外放出一只寄生虫。
- **刷新广播**：`寄生爪虫来袭！它背上还挂着寄生虫！ Carrier Drone incoming! Watch the parasite on its back!`
- **与 ASBI 的差别**：①官方是任务开局 PRESPAWN 1~5 只（由 ASBI 自己的 spawn-set 文件驱动），本挑战没有 `alien_selection_<挑战名>.txt` 覆盖文件，所以只能按波次刷；②官方还会在爪虫被点燃时让挂件跳出寄生虫（`OnIgnite` → `JumpAttack`），RD 的 VScript 没有可靠的燃烧状态查询接口，这里未实现。

### 4.18 喷射虫（第 14 种波次；全部 7 个版本）

- **底材**：`asw_ranger`（远程抛射虫）。攻击方式保持引擎原样 —— 走 `asw_mortar_round`，射程约 600、每轮间隔 4 秒，落点先给 2 秒预警再爆炸，爆炸半径/伤害都按原版。
- **属性（`MutateElite` 生成后写入）**：血量 **300**（原版 `asw_ranger_health` = 101）、体型 **1.2** 倍（`SetModelScale`）、`Color` 染 **淡红** `255 140 140`（`Color` 输入是**乘色**：红通道保留、绿/蓝压到 140，整体偏浅红；不能真正"提亮"贴图）。
- **伤害 ×2.5**：`OnTakeDamage_Alive_Any` 里按 attacker 的 entindex 查 `g_eliteDamageMul`，把最终伤害 ×2.5（护甲层/V45 减伤照常参与）。`asw_mortar_round` 爆炸的 `RadiusDamage` attacker 是 `m_hFirer` = 喷射虫本体，所以**炮弹爆炸伤害同样吃倍率**。
- **移速**：`asw_ranger` 直接继承 `CASW_Inhabitable_NPC`，引擎没有对应 speedboost ConVar，由 `TickFallbackSpeed()` 按实体写 `m_fSpeedScale = 1.4`（与其他精英一致；`C2 Elite` 里普通喷射虫是 1.0，精英仍是 1.4）。
- **数量**：每波 **4~8 只**（`RANGER_WAVE_MIN/MAX`，吃 5.3 的人数倍率）。
- **刷新广播**：`精英喷射虫来袭！ Elite Ranger incoming!`

### 4.19 炮浆虫（第 15 种波次；全部 7 个版本）

- **底材**：`asw_mortarbug`，抛射 `asw_mortarbug_shell`（`rda_mortarbug_shells_by_alien_sizescale` 默认 0 → 每轮齐射 **3 发**）。
- **属性（`MutateElite` 生成后写入）**：血量 **1000**（原版 `rd_mortarbug_health` = 350，再乘难度系数）、体型 **1.4** 倍、`Color` 染 **红** `255 0 0`。
- **伤害 ×2**：同一个伤害钩子；`asw_mortarbug_shell` 的 `RadiusDamage` attacker = `GetOwnerEntity()` = 炮浆虫本体。
- **4 个引擎全局 ConVar**：由 `EnsureMortarConvars()` 在 `Update()` 里一次性下发（`Convars.SetValue`，均为 `FCVAR_CHEAT`）：

| ConVar | 原版默认 | 本挑战 | 作用 |
|---|---|---|---|
| `asw_mortarbug_spitspeed` | 350 | **600** | 炮弹初速 |
| `asw_mortarbug_shell_fuse` | 3.0 | **1.5** | 炮弹引信时长（秒） |
| `asw_mortarbug_speedboost` | 1.0 | **1.3** | 移速倍率（`CASW_Mortarbug::GetIdealSpeed()` 直接乘） |
| `asw_mortarbug_shell_gravity` | 0.8 | **1.6** | 炮弹重力（弹道更陡） |

> 注意：这 4 项是**全局** ConVar，脚本一写就整局生效 —— **同一局内普通炮浆虫也会一起变成这些数值**（txt 里原本写的 1.0 / 1.4 移速会被 1.3 覆盖）。引擎没有 per-entity 字段，无法只改精英个体。

- **数量**：每波 **2~4 只**（`MORTAR_WAVE_MIN/MAX`，吃 5.3 的人数倍率）。
- **刷新广播**：`检测到精英炮浆虫！！ Elite Mortarbug detected!!`

---

## 五、刷怪机制

### 5.1 三轨刷怪（引擎 horde / 定向精英波 / 梦魇虫）

1. **引擎原生 horde**：按 `rd_carnage_scale`（C2 全系=2、C3 全系=3）、`asw_horde_interval_min/max` 等 convar 刷普通虫（C3 Hordes 系列 15~60 秒；C2 Elite 与 RNG6 版 15~30 秒）；选点距最近存活队员 `asw_horde_min_distance 1200` ~ `asw_horde_max_distance 2000`。**例外**：`C2 Elite WB Hordes`、`Swarm C2 Elite`、`Swarm C2 Elite WB Hordes Revive` 与 RNG6 版改成 **800 / 1500**、director `relaxed` 改 10~30 秒（见 5.5）。
2. **定向精英波**：脚本每 **20 ~ 40 秒**（`PRESSURE_MIN_INTERVAL / MAX`，任务节点期间 5 秒）在有存活 VIP 时触发一波。刷怪点由 `Director.FindHordePosition()` 提供（引擎验证过的合法远点），**直接生成目标精英虫**，与引擎 horde（第 1 条）完全解耦。
   - **`Hordes` 档（全部保留版本：`C2 Elite WB Hordes` / `Swarm C2 Elite` / `Swarm C2 Elite WB Hordes Revive` / RNG6 版 / `C3 WB Hordes` / `C3 WB Hordes Revive`）**：这两个常量是 `10.0 / 15.0`，即每 **10~15 秒**一波，其余逻辑、数量、种类规则与常规版完全一致。这是**刷怪节奏**上的唯一差异（另有 revive 版的 `ESCORT_REVIVE_MODE` 倒地分支，见 2.3）。
   - `C2 Elite WB Hordes`、`Swarm C2 Elite`、`Swarm C2 Elite WB Hordes Revive` 与 RNG6 版用"C2 定制节奏 + Hordes 刷精英"；`C3 WB Hordes` / `C3 WB Hordes Revive` 用 C3 刷怪区块（`rd_carnage_scale 3` / 开局预刷 / `rd_horde_two_sided 1` / 猛攻波 15~60 秒），见文首版本表。
   - `FindHordePosition` 内部 `UpdateCandidateNodes` + `FindHordePos`：带距离区间（`asw_horde_min/max_distance`）、路线校验、防"刷在不可破坏门后"；**不碰 director 的 horde 计时器**，所以"每 5 秒一波"可精确生效。
   - **只动本次生成的虫，不扫描场上已有实体**：早期版本用 `Entities.FindByClassname` 全场找普通虫来变异/替换，会误伤地图预刷虫（`rm_prespawn_num_uber_drones 15` / `boomers 5`）和引擎自然刷的虫，导致精英在玩家附近"突然冒出来"。现已废弃该机制。
   - 生成后引擎自动设 `AOT_MoveToNearestMarine`，虫会主动朝队员移动。
3. **梦魇虫独立刷新**（不进波次轮换，见 4.9）：与上面两轨完全解耦的独立计时器（**120~240 秒随机**），到点就刷 **1 只**（不判断场上是否已有存活，可多只并存），刷点同样用 `Director.FindHordePosition`。只受任务结束标志 `g_escortDone` 约束，**单人模式下照常刷**；不参与 5.3 的人数倍率、不参与 5.4 的种类轮换与波次广播，有自己的专属刷新广播。

### 5.1b 引擎层开局预刷（仅两个 RNG6 版本）

这是**第四层**刷怪，与上面三轨完全独立——由引擎的 `PrespawnAliens()` 执行，不由脚本控制。

- **触发**：`rd_prespawn_scale 1`。引擎在 `CASW_Director::OnMissionStarted()`（`asw_director.cpp:602-604`）读这个值，为正就调 `ASWSpawnManager()->PrespawnAliens(multiplier)`。
- **落点**：每类虫在随机 nav 节点上生成，**离 `info_player_start` 至少 1000 单位**（`asw_spawn_manager.cpp:1409`），并检查 `ValidSpawnPoint`。
- **初始状态**：`AOT_SpreadThenHibernate`（`asw_spawn_manager.cpp:1421`）——先散开、再休眠，**不主动攻击**，玩家靠近才醒。
- **数量**（RNG6 两个版本的 txt，与原版工坊包 `weapons_balancing_rng6.txt` 完全一致）：

| convar | 值 | 虫种 |
|---|---|---|
| `rm_prespawn_num_drones` | **15**（引擎默认，未覆盖） | 普通爪虫 |
| `rm_prespawn_num_shamans` | **3** | 萨满（治疗虫） |
| `rm_prespawn_num_rangers` | **5**（引擎默认，未覆盖） | 喷射虫 |
| `rm_prespawn_num_parasites` | **4** | 寄生虫 |
| `rm_prespawn_num_boomers` | **3**（引擎默认，未覆盖） | 自爆虫 |
| `rm_prespawn_num_mortars` | **2**（引擎默认，未覆盖） | 炮浆虫 |
| `rm_prespawn_num_shieldbugs` | **2** | 盾虫 |
| `rm_prespawn_num_harvesters` | **1** | 收割者 |
| `rm_prespawn_num_uber_drones` | **1** | 精英爪虫 |
| `rm_prespawn_num_biomass` | **0** | 生物质（关闭） |

- **与脚本刷怪的关系**：引擎预刷在 `Director::OnMissionStarted()`（`asw_gamerules.cpp:2888`）执行，脚本 `OnMissionStart`（`:2971`）在**之后**才跑 `Rng6ScatterAll()` —— 两者并存、互不干扰。
- **不占 horde 配额**：休眠虫不计入 `m_nAwakeAliens`（`asw_spawn_manager.cpp:105-116` 的 `OnAlienWokeUp`/`OnAlienSleeping`），只有醒了才计数，所以不会压制引擎 horde 的触发。
- **会被我们的 ASBI 对齐规则覆盖**：预刷虫和普通虫走同一套逻辑，`TickAsbiNormalSpeed()` 会把它们的 `m_fSpeedScale` 改到 ASBI 倍速（原版用 `asw_alien_speed_scale_insane` 全局生效，行为一致）。
- **其余版本没有这一层**：`C2 Elite` / `Swarm C2 Elite` / `Swarm RNG6 C2 Elite` 系列（含各自 Revive） / `C3 Hordes` / `C3 Hordes Revive` / `Test` 的 `rd_prespawn_scale` 为 **0**，开局不预刷。

### 5.2 任务节点加速

玩家执行任务期间，定向精英波从常态间隔（现存版本均为 10~15 秒）**加速到每 5 秒一波**（`PRESSURE_RUSH_INTERVAL`），节点结束后恢复。检测信号：

- **黑客/开锁面板**（持续状态）：`asw_button_area` 的 `m_fHackProgress`（0<x<1 = 黑客中）或 `m_bIsInUse`（使用中）——只要面板处于进行中，全程高频。
- **事件型窗口**（15 秒，`RUSH_WINDOW_SECONDS`）：按下面板按钮 `button_area_used`、焊接/解焊门 `door_welded` / `door_unwelded` 时开启，用于覆盖“按了按钮等待开门”这类没有持续状态可读的场景；事件触发时会把下一波提前到最多 5 秒后。

> 限制：门的 `m_eDoorState`（是否正在打开）**不是网络属性，VScript 读不到**，所以“纯等待开门”只能靠上面的事件窗口近似，不能精确覆盖整个等待过程。（刷怪本身已改用 `FindHordePosition` + 直接生成，不受引擎 horde 节奏制约。）

### 5.3 每波精英数量（按在场人数动态缩放）

每波数量**完全随机**，与波次无关。各类精英先有自己的基础区间，再整体乘一个**人数倍率**：

| 精英类型 | 基础区间 | 常量 |
|---|---|---|
| 追踪虫 / 武斗虫 / 电甲虫 / 潜猎虫 / 休眠武斗虫 / 烈焰爪虫 / 大型蚊蜂 | 5 ~ 10 只 | `ELITE_WAVE_MIN/MAX` |
| 重甲虫 / 泰坦自爆虫 / 幽灵自爆虫 | 2 ~ 5 只 | `HEAVY_WAVE_MIN/MAX` / `BOOMER_WAVE_MIN/MAX`（幽灵走常规 5~10 档） |
| 寄生爪虫（**仅 C2 Elite 与 RNG6 版**） | 3 ~ 6 只 | `CARRIER_WAVE_MIN/MAX` |
| 喷射虫 | 4 ~ 8 只 | `RANGER_WAVE_MIN/MAX` |
| 炮浆虫 | 2 ~ 4 只 | `MORTAR_WAVE_MIN/MAX` |
| 寄生虫 | 20 ~ 60 只（硬上限 40） | `PARASITE_WAVE_MIN/MAX` / `PARASITE_WAVE_CAP` |

**人数倍率**（`GetSpawnScale()`）：**≤3 人 0.6**、**4~6 人 1.0**、**>6 人 1.5**（三档）。倍率作用于区间两端后取整（正数向下取整，`tointeger()`），不是抽出数量后再乘 —— 所以 5~10 在 0.6 倍下是 **3~6**、1.0 倍下是 **5~10**、1.5 倍下变 **7~15**：

| 在场人数 | 倍率 | 常规精英 5~10 | 重甲虫 / 泰坦自爆虫 2~5 | 寄生虫 20~60（封顶 40） |
|---|---|---|---|---|
| ≤ 3 人 | 0.6 | 3 ~ 6 | 1 ~ 3 | 12 ~ 36 |
| 4 ~ 6 人 | 1.0 | 5 ~ 10 | 2 ~ 5 | 20 ~ 60（封顶 40） |
| > 6 人 | 1.5 | 7 ~ 15 | 3 ~ 7 | **30 ~ 40**（原 30~90，已封顶） |

- **人数口径**：`CountPlayers()` —— 占有 marine resource 席位（`m_Commander`）或当前控制 marine（`m_hMarine`）才算「正在游戏」；**观战 / 旁观等待者、bot 都不算**，阵亡玩家仍算（席位保留）。
- **动态生效**：倍率在每波生成时实时读取，中途有人加入或退出，**下一波**立即按新人数结算；刷怪间隔不变。
- 缩放下限至少 1 只；若下限被夹到大于上限则取相同值，保证随机区间合法。
- **寄生虫硬上限**：`ScaledWaveCount()` 的第 4 个参数 `cap` > 0 时，先把上限夹到 `cap` 再随机（不是先抽数量后夹，避免概率堆在 40 上）；只有寄生虫波传 `PARASITE_WAVE_CAP = 40`，其余类型传 0 表示不封顶。
- **引擎原生 horde 不参与这个动态倍率**：`rd_carnage_scale` 只在地图加载时读一次（`asw_gamerules.cpp:2845` → `ASW_ApplyCarnage_f` 直接放大地图 spawner），运行时改 convar 无效；引擎自带 `rd_alien_num_min/max_players`（默认 4 / 8 人）与 `rd_alien_num_min/max_scale`（默认 1 / 2）已按开局选定人数对 spawner 做一次性线性缩放。想让普通虫总量也随人数变，只能改这组 convar（加载时生效、非实时三档）。

### 5.4 种类规则与来袭广播

- **普通精英波**每波只用一种精英；另有 **25% 概率**出现的「**混合精英波**」，见本节末尾。
- 种类从 **15 种**（追踪虫 / 武斗虫 / 电甲虫 / 重甲虫 / 泰坦自爆虫 / 寄生虫 / 潜猎虫 / 暗影蚁狮 / 超级收割者 / 休眠武斗虫 / 烈焰爪虫 / 大型蚊蜂 / 喷射虫 / 炮浆虫 / 幽灵自爆虫）中随机，且**不会与上一波重复**；`C2 Elite WB Hordes` 与 RNG6 版再多一个寄生爪虫，共 **16 种**（见 4.17）。
- **独立刷新的「梦魇虫」不在这套轮换里**：它有独立计时器（120~240 秒随机）与专属刷新广播（见 5.1 第 3 条 / 4.9），上述精英波广播都不适用于它。
- 各类型（含寄生虫/泰坦自爆虫）均在 `FindHordePosition` 返回的合法远点直接生成，保证出生点合法、不卡墙，且不会误伤地图预刷虫。
- 每波**至少成功刷出 1 只**时，全服广播该类型的专属提示（`ELITE_SPAWN_MSG` + `ELITE_SPAWN_MSG_EN`，两张表同下标，输出为「中文 英文」）；一只都没刷出（找不到合法点）就不喊。

**混合精英波**

- 每次精英波生成时有 **25%** 概率（`MIXED_WAVE_CHANCE`）整波转为混合波。它本质**就是精英波里的一次**，只是把这一波拆成多种精英的组合；出现位置随机——可能是第 3 次，也可能是第 15 次，频率不固定。
- 总数**仍按普通精英波标准**（`ELITE_WAVE_MIN/MAX` 5~10 只 × 人数倍率），再随机拆给 **2~4 种**不同精英（`MIXED_WAVE_MIN/MAX_TYPES`）；每种至少 1 只，剩余随机分配。
- 候选池为 `ELITE_NAMES` **排除寄生虫**（`MIXED_WAVE_EXCLUDE = [5]`）：寄生虫是 20~60 只的「虫潮」定位，在混合波里只刷几只既没压迫感又破坏定位。
- 与普通精英波共用 `SpawnEliteDirect`：同样在 `FindHordePosition` 的合法远点生成，同样带变异/锁敌；刷出后全服广播「【混合精英波】追踪虫x3 + 武斗虫x2 …」。
- 混合波不参与「不与上一波重复」的判定（因为它本身就是多种组合）。

| 种类 | 广播文案 |
|---|---|
| 追踪虫 | 追踪虫来袭！请保护VIP！ Tracker incoming! Protect the VIP! |
| 武斗虫 | 武斗虫来袭！ Brawler incoming! |
| 电甲虫 | 电甲虫来袭！ Shockbug incoming! |
| 重甲虫 | 重甲虫来袭！不要恋战！ Heavy Armor incoming! Do not get bogged down! |
| 泰坦自爆虫 | 检测到泰坦自爆虫！ Titan Boomer detected! |
| 寄生虫 | 寄生虫潮来袭！ Parasite swarm incoming! |
| 潜猎虫 | 潜猎虫来袭！猜猜它在哪？？ Stalker incoming! Guess where it is?? |
| 暗影蚁狮 | 检测到暗影蚁狮！！！猜猜它在哪？？ Shadow Antlion detected!!! Guess where it is?? |
| 超级收割者 | 检测到超级收割者！ Super Harvester detected! |
| 休眠武斗虫 | 检测到休眠武斗虫！别惊动它们！ Dormant Brawlers detected! Do not wake them! |
| 烈焰爪虫 | 检测到烈焰爪虫！！ Flame Clawbug detected!! |
| 大型蚊蜂 | 检测到大型蚊蜂！！ Giant Buzzer detected!! |
| 寄生爪虫（仅 `C2 Elite`） | 寄生爪虫来袭！它背上还挂着寄生虫！ Carrier Drone incoming! Watch the parasite on its back! |
| 喷射虫 | 精英喷射虫来袭！ Elite Ranger incoming! |
| 炮浆虫 | 检测到精英炮浆虫！！ Elite Mortarbug detected!! |

---

### 5.5 普通异形对齐 ASBI（`C2 Elite WB Hordes`）

这一版不以 ×1.4 整体抬速，而是**只把普通异形（不含精英）的移速与攻击力对齐官方 ASBI**，刷怪节奏、精英倍率、倒地机制与 C2 完全相同。

| 项 | 做法 |
|---|---|
| 移速 ConVar | `asw_drone_speedboost` / `asw_parasite_speedboost` 保留 1.4（精英共用这条基数），`asw_shieldbug_speedboost` / `asw_mortarbug_speedboost` / `asw_harvester_speedboost` 改为 1.0，并下发 `asw_drone_acceleration 10`（ASBI 值） |
| 爪虫 / 寄生虫 | 脚本 `TickAsbiNormalSpeed()` 每 2 秒对非精英个体写 `m_fSpeedScale = 1.9 / (1.4 × 难度系数)`，brutal 下实际就是 **1.9 倍**（= ASBI）；`IsScriptEliteAlien()` 排除变异精英、梦魇虫、幼虫、休眠武斗虫 |
| 盾虫 / 炮浆虫 / 收割者 | `speedboost = 1.0` 本身就是 ASBI 的原生速度；两处精英为此补偿：暗影蚁狮 `ANTGUARD_PLAYBACK` 1.8 → **2.52**（蚁狮守卫也读 `asw_shieldbug_speedboost`），超级收割者在 `MutateElite` 里补写 `m_fSpeedScale = 1.4` |
| 自爆虫 / 游侠 / 萨满 | `TickFallbackSpeed()` 对普通个体写 **1.0**（ASBI 原生速度），精英泰坦自爆虫仍写 1.4 |
| 攻击力 | 本挑战开了 `asw_adjust_difficulty_by_number_of_marines 1`，开局单人 / 3 人时引擎难度比 ASBI 低 2 / 1 级，普通爪虫近战 39 → **33 / 36**。`AsbiNormalDamageRatio()` 在 `OnTakeDamage_Alive_Any` 里把普通异形对玩家的近战伤害（`DMG_SLASH` 4 / `DMG_CLUB` 128 / `DMG_ACID` 32）乘回 `全人数系数 / 引擎当前系数`，结果恒等于 **ASBI 口径**（brutal 普通爪虫 39、defanged parasite 一口 15×5.0=75 带 tier）。**分母直接读引擎权威值 `m_iMissionDifficulty`**（`asw_gamerules.cpp:1000` 的 sendprop，`EngineMissionDifficulty()`），不再靠数人数去猜 —— 引擎的任务难度是**开局快照**（`OnSkillLevelChanged`，`asw_gamerules.cpp:7457-7491` 一次性算好技能档 + tier×12 + 战役修正 + 开局人数调整），中途有人进出/掉线都不会重算；旧实现每拍按当前人数重算会与之错位，导致伤害停在引擎降级后的值（实测 defanged parasite 一口 72 而非 75）。爆炸（`DMG_BLAST`）与收割者接触伤害不补，精英伤害规则完全不变 |
| 刷怪距离 | `asw_horde_min_distance` / `asw_horde_max_distance` = **800 / 1500**（ASBI 用引擎默认值；其余版本是 1200 / 2000） |
| director 节奏 | `asw_director_relaxed_min_time` / `max_time` = **10 / 30**（ASBI brutal 值；非 brutal 的 ASBI 是 15~30，txt 无法按难度分支）；`peak` 仍为引擎默认 1~3（ASBI 是 2~4） |
| 寄生爪虫 | 独有的第 13 种波次（其余类型见 5.3 / 5.4），复刻 ASBI 的 `drone_mutation_carrier`：底材 `asw_drone_uber`，橙色染色 `250 103 5`，`prop_dynamic`（`models/aliens/parasite/parasite.mdl`，`DefaultAnim ragdoll`、无碰撞/无阴影）通过 `SetParentAttachment blood_spray` 挂在背上，`TickCarriers()` 每帧检测，爪虫死亡时在挂件位置生成一只真 `asw_parasite` 并销毁挂件。每波 3~6 只（吃人数倍率）。不套精英变异、不进 `g_eliteIdx`，所以它吃"普通异形"的 ASBI 移速/伤害规则 |

> 已知偏差：伤害补偿里的第三位 `damageType & 32` 在 Source 里是 `DMG_FALL`，而酸液是 `DMG_ACID = 1<<20`。所以**寄生虫 / 异形螨的酸伤目前没有被补偿**（爪虫近战 SLASH、武斗冲撞等 CLUB 已覆盖）。

> 精英实际移速与 C2 一致：追踪 2.38 / 武斗 1.96 / 重甲 0.7 / 暗影蚁狮 2.52 / 梦魇 1.54 / 幼虫 1.82 / 电甲·潜猎·泰坦·收割者 1.4。
> 加速度是全局 ConVar，精英爪虫也会一起变灵敏（最高速不变）。

## 六、HUD 显示

服务端为**每名玩家**创建独立的 5 行 VScript HUD，只有本人能看到自己的 HUD；整块信息位于屏幕左上角，已**整体下移 4 行**（`HUD_TEXT_Y0` 0.153 / `HUD_BG_Y0` 0.142，行距 `HUD_TEXT_DY` 0.027），避开原版任务信息：

| 行 | 内容 | 可见范围 |
|---|---|---|
| 1 | `积分  N`（全队共享） | 所有人数字相同 |
| 2 | 强化等级 `Lv.N` | 自己的陆战队员 |
| 3 | `护甲  层数/3` | 仅自己 |
| 4 | `护送  名字 血量xx% \| 名字 倒地血量N` | 所有人可见全部 VIP |
| 5 | `护盾  剩余秒数` | 仅自己 |

---

## 七、关卡 convar 要点

| convar | 值 | 作用 |
|---|---|---|
| `rd_carnage_scale` | 3 / 5 | 引擎刷怪量（C3 Hordes 系列） |
| `rd_allow_revive` | 0 / 1 | 是否允许倒地（`C3 WB Hordes Revive`、`Swarm C2 Elite WB Hordes Revive`、`Swarm RNG6 C2 Elite WB Hordes Revive` 为 1；其余为 0） |
| `rd_ar2_dmg_base` | 200 | 守望者脉冲步枪单发基础伤害（覆盖装备表默认；原 88） |
| `sk_plr_dmg_ar2` | 200 | 玩家实体开火时的 AR2 弹药表回退值（含对虫卵） |
| `asw_skill_accuracy_ar2_dmg_base` / `_step` | 0 / 0 | 去掉 AR2 精度技能 0~10 的加成浮动（默认 step=2），保证恒定 200 |
| `rd_rifle_dmg_base` | 30 | 22A3-1 突击步枪单发子弹伤害（覆盖装备表基础值 5） |
| `rd_pdw_dmg_base` | 42 | K80 单兵防御武器单发伤害（原版 7 ×6） |
| `asw_skill_accuracy_pdw_dmg_base` / `_step` | 0 / 0 | 去掉 K80 精度技能浮动，恒定 42 |
| `rd_combat_rifle_dmg_base` | 30 | 22A4-2 战斗步枪单发伤害；辅助霰弹由脚本钳到 126 / 弹丸（见 3.7 / 7.1） |
| `rd_heavy_rifle_dmg_base` | 30 | 22A5 重型突击步枪基础单发伤害 |
| `rd_heavy_rifle_fastfire_dmg_scale` | 2.0 | 22A5 开启辅助下挂后单发 ×2 = 60 |
| `asw_skill_accuracy_heavy_rifle_dmg_base` / `_step` | 0 / 0 | 去掉 22A5 精度技能浮动，恒定 30 / 60 |
| `asw_skill_accuracy_rifle_dmg_base` / `_step` | 0 / 0 | 去掉 22A3-1 / 22A4-2 共用精度技能的加成浮动，保证恒定 30 |
| `asw_skill_grenades_dmg_base` | 3000 | 22A3-1 下挂榴弹伤害（原 128 + 技能点加成） |
| `asw_skill_grenades_dmg_step` | 0 | 去掉技能点浮动，保证下挂榴弹恒定 3000 |
| `rd_grenades_dmg_base` | 4000 | FG-01 手雷单发伤害（覆盖装备表基础 80）；集束弹继承同一伤害 |
| `asw_skill_grenades_cluster_dmg_base` / `_step` | 0 / 0 | 集束手雷子技能写死 0，保证 FG-01 恒定 4000 |
| `asw_skill_grenades_clusters_base` / `_step` | 1 / 0 | 主爆后分裂的集束弹数量（base + step × 技能点）→ 恒定 1 枚 |
| `rd_tesla_trap_dmg` | 44 | IAF 电磁哨戒线圈每次电击 / 每次连锁伤害（原 5）；该 convar 实机不生效，实际由脚本 `TickLandmines()` 兜底写 `m_flDamage` / `m_flRadius` |
| `asw_skill_grenades_hornet_dmg_base` / `_step` | 300 / 0 | 蜂窝飞弹 + MTD6 智能炸弹共用火箭伤害（原 base 50 / step 1） |
| `asw_ammo_count_hornet_barrage` | 4 | 蜂窝飞弹携带量 |
| `asw_ammo_count_smart_bomb` | 2 | MTD6 智能炸弹携带量 |
| `rd_laser_mine_dmg` | 6000 | ML30 激光式跳雷起爆伤害（原 100）；该 convar 实机不生效，实际由伤害钩子按 `asw_laser_mine` 类名 ×60 兜底 |
| `rd_laser_mine_dmg_radius` | 256（原版） | 跳雷爆炸半径；该 convar 无 REPLICATED，由脚本 `EnsureLaserMineConvars()` 用 `Convars.SetValue` 显式写回 256，防止残留其它模式设过的值 |
| `asw_night_vision_duration` | 60 | 夜视镜电量上限 = 可用时长（原版 20 秒，本挑战改为 60 秒） |
| `rd_deagle_dmg_base` | 300 | PS50 斗牛犬单发伤害（覆盖装备表基础 104，deagle 专属） |
| `asw_skill_accuracy_deagle_dmg_base` / `_step` | 0 / 0 | 去掉精度技能浮动，保证斗牛犬恒定 300 |
| `sk_plr_dmg_asw_deagle` | 300 | 斗牛犬弹药表回退伤害值 |
| `rd_deagle_bigalien_dmg_scale` | 1.0 | 取消斗牛犬对大型虫的 0.5 倍减伤（原版 0.5） |
| `rd_sniper_dmg_base` | 600 | AVK-36 基础单发伤害（覆盖装备表 65） |
| `rd_sniper_rifle_dmg_zoomed_bonus` | 3400 | AVK-36 开镜额外加成（原版 186）；开镜单发 = 600 + 3400 = 4000 |
| `asw_skill_accuracy_sniper_rifle_dmg_base` / `_step` | 0 / 0 | 去掉 AVK-36 精度技能 0~100 的加成浮动，保证恒定 600 |
| `rd_vindicator_fire_rate` | 0.325 | M42「复仇者」射速 0.325 秒（原版 0.65 秒的 ×2）；K80 射速保持原版 0.035 秒（无 convar） |
| `asw_skill_grenades_flechette_dmg_base` | 120 | 增强黏弹单发伤害 |
| `asw_sentry_top_cannon_dmg_override` | 60 | 炮塔榴弹伤害（原版值，显式写死防残留） |
| `asw_sentry_infinite_ammo` | 1 | 哨戒塔弹药无限（引擎不再扣 `m_iAmmo`） |
| `asw_boomer_blob_fuse` | 3 | 自爆虫炮弹引信（秒，实际 2.75~3.66，原版 2.75） |
| `asw_horde_min_distance` / `asw_horde_max_distance` | 1200 / 2000 | 引擎 horde/精英波离最近队员的刷怪距离区间（原版 800 / 1500；`C2 Elite WB Hordes` 用原版 800 / 1500） |
| `asw_alien_stunned_speed` | 0.3 | 电系武器对虫族的减速系数（原版值，电甲虫自身由脚本抵消） |
| `asw_drone_attack_speed` | 1.25 | 爪虫攻击动画的播放倍率（引擎每次 NPC think 写入，脚本无法按实体覆盖 → 所有精英虫攻速保持原版） |
| `rd_biomass_ignite_from_explosions` | 1 | 爆炸伤害点燃生物质（原版 0 关闭；开启后 DMG_BLAST 命中生物质即燃烧 30 秒） |
| `sk_max_asw_sg` | 0 | 35 式泵动霰弹枪 32 发弹匣生效的前置条件（备弹由脚本回填） |
| `asw_ammo_count_shotgun` | 32 | 35 式泵动霰弹枪弹匣容量（装备表 `ammo1/ammo2`，引擎默认 4） |
| `asw_ammo_count_tesla_trap` | 8 | IAF 电磁哨戒线圈携带数量（引擎默认 3） |
| `asw_ammo_count_railgun` / `sk_max_asw_rg` | 36 / 72 | 导轨步枪弹匣 / 携带上限 |
| `rd_railgun_dmg_base` / `asw_skill_accuracy_railgun_dmg_base` / `_step` | 200 / 0 / 0 | 导轨单发基础伤害 200（覆盖装备表 105）；精度技能加成清零，恒定 200 |
| `asw_ammo_count_ar2` / `sk_max_ar2` | 200 / 400 | 守望者弹匣 / 携带上限（共 2 个弹匣） |
| `asw_ammo_count_sniper_rifle` / `sk_max_asw_sniper` | 12 / 12 | AVK 弹匣容量 / 弹药上限（12 弹匣 + 12 备弹 = 共 2 个弹匣） |
| `sk_max_ar2_altfire` | 10 | 守望者能量球备弹 |
| `rd_marine_passive_armor_layers_amount` | 3 | 动力护甲层数（引擎回层上限，须与脚本 `ARMOR_LAYERS` 一致）；原版默认 10，本挑战改为 3 |
| `asw_marine_passive_armor_scale` | 1.0 | 引擎减伤中性化（实际减伤由脚本按层数判定） |
| `rd_marine_passive_armor_layer_protection_value` | 0.0 | 引擎每层减伤中性化（同上） |
| `rd_techreq` / `rd_hackall` | 0 / 1 | 全员可当技术员（破解电脑/门） |
| `rd_weapon_requirement_override` | 1 | 取消职业武器限制 |
| `rd_weapons_regular_allowed` | `4 7 17`（inverted） | 禁用：双持手枪/弹药箱/燃烧哨戒；**已解禁 10 导轨步枪、16 AVK-36 神射手步枪、19 IAF 高速型哨戒炮、20 榴弹发射器**（开局可携带；编号见 `ASW_Equip_Regular` 枚举） |
| `rd_weapons_extra_allowed` | `1 2 12`（inverted） | 禁用道具只剩：焊枪/照明弹/手电；**已解禁 4 L3a 战术重甲（开局可携带）、8 肾上腺素、13 动力拳套、15 夜视镜** |
| `asw_minigun_spin_rate_threshold` / `asw_minigun_spin_up_rate` | 0.01 / 1000 | 取消加特林预热 |
| `rd_minigun_dmg_base` / `asw_skill_autogun_minigun_dmg_base` / `_step` | 45 / 0 / 0 | 加特林单发伤害固定 45（基础 8；技能加成写死 0，恒定 45） |
| `rd_autogun_dmg_base` / `asw_skill_autogun_base` / `_step` | 40 / 0 / 0 | S23A 新特自动机枪单发 40（原约 13） |
| `rd_medrifle_dmg_base` / `asw_skill_accuracy_medrifle_dmg_base` / `_step` | 30 / 0 / 0 | IAF 医疗冲锋枪单发 30（原版基础 7） |
| `rd_prifle_dmg_base` / `asw_skill_accuracy_prifle_dmg_base` / `_step` | 30 / 0 / 0 | 22A7-Z 原型突击步枪单发 30（原 7 ×2） |
| `rd_devastator_dmg_base` / `asw_skill_accuracy_devastator_dmg_base` / `_step` | 39 / 0 / 0 | HAS42 毁灭者单发 39 = 原版 13 / 弹丸 ×3；技能浮动写死 0 |
| `asw_ammo_count_devastator` | 150 | HAS42 毁灭者弹匣 / 上限（引擎默认 70；与脚本 `PO_AMMO_COUNT[devastator]` 对齐，避免回填超过引擎上限导致 HUD 异常） |
| `rd_flamer_dmg_base` / `asw_skill_accuracy_flamer_dmg_base` / `_step` | 30 / 0 / 0 | 火焰喷射器单发 30（原版基础 2 ×15） |
| `rd_damage_buff_scale` | 3.0 | X-33 威力增强器的子弹伤害倍率（原版 2.0，本挑战 ×3）；见 3.7.3 |
| `asw_stim_time_scale` | 1.0 | 关闭肾上腺素的全队子弹时间 |
| `asw_skill_drugs_base` / `_step` | 5 / 0.8 | 肾上腺素持续时间 = 原版（此前 10 / 1.6 = 原版 2 倍，已减半） |
| `asw_marine_speed_scale_adrenaline` | 1.0 | 关闭子弹时间下的全队速度补偿（改用脚本给使用者单体 2 倍） |
| `asw_fist_passive_damage_scale` | 66.6667 | 动力拳套被动倍率：12 × 66.6667 ≈ 普通一拳 800（原 3.5 → 42） |
| `asw_fist_finisher_damage_scale` | 3.875 | 连招终结技额外倍率：800 × 3.875 ≈ 3100（原 40 → 1680） |
| `rm_destroy_empty_weapon` / `rd_refill_secondary` | 0 / 1 | 空弹武器不销毁 / 副武器自动补充 |
| `rd_medgun_infinite_ammo` / `rd_hud_hide_clips` | 1 / 1 | 医疗枪无限弹药 / 隐藏弹匣数字 |
| `rd_hp_regen` / `rm_health_regen_amount` / `rm_health_regen_interval` | 0 / 1 / 2 | 原生被动回血已关闭；仅保留护甲满层回血 |
| `rd_explosive_shotgun_pellets` | 1 | 霰弹枪弹丸爆炸 |
| `rd_notify_about_out_of_ammo` | 0 | 关闭空弹提示 |

### 7.1 脚本常量（新增机制，不在 convar 里）

上表只列关卡 convar。以下几组机制由 `challenge_*.nut` 的常量驱动，改数值要改脚本并重新打包 VPK：

| 机制 | 常量 | 值 | 说明 |
|---|---|---|---|
| VIP 爆发（2.6） | `ESCORT_HP_RATIO` | 0.8 | 开局 VIP 最大血量 = 原生 × 0.8；爆发后 = 原生 × 2 |
| | `VIP_BURST_HP_MULT` / `VIP_BURST_SPEED` | 2.0 / 1.2 | 保镖全灭后最大血量提升至原生 ×2 并补满、移速 ×1.2 |
| | `VIP_SLOW_SPEED` | 0.9 | 护送期 VIP 移速 = 本人原生 0.9 倍（`m_fSpeedScale` 是 `MaxSpeed()` 的乘数，各角色移速加成因比例保留）；爆发后改回 `VIP_BURST_SPEED 1.2` |
| | `ESCORT_REVIVE_MODE` | false / true | 三个 revive 版为 true（`C3 WB Hordes Revive`、`Swarm C2 Elite WB Hordes Revive`、`Swarm RNG6 C2 Elite WB Hordes Revive`）：倒地队员算存活、可被扶起；无护送目标时只影响补刀判定 |
| 肾上腺素（3.7.2） | `STIM_SPEED_MULT` / `STIM_MAX_START_AGE` | 1.5 / 30.0 | 全队存活队员移速 ×1.5；30 秒是"注射时间戳有效期"上限，用于挡住跨局残留，不是持续时间。实际持续时间跟随引擎 `m_flStimEndTime`（`asw_skill_drugs_base 5` / `_step 0.8`，即原版时长） |
| EC-02 清寄生（3.7.1） | `STUN_CURE_RADIUS` / `STUN_ARMOR_SECS` / `STUN_PARASITE_DMG` | 280 / 6.0 / 9999 | 读不到 `m_DmgRadius` 时的回退半径 / 临时防寄生时长 / 电死寄生虫的伤害 |
| X-33 增益（3.7.3） | `X33_DAMAGE_MULT` / `X33_AOE_RADIUS` | 2.0 / 120 | 历史留档常量（`TickX33Buff` 已停用，实机走 convar `rd_damage_buff_scale=3.0`）；云半径回退值 120 |
| | `MIXED_WAVE_CHANCE` / `MIXED_WAVE_MIN_TYPES` / `MIXED_WAVE_MAX_TYPES` / `MIXED_WAVE_EXCLUDE` | 0.25 / 2 / 4 / `[5]` | 精英波转为混合波概率 / 最少种类 / 最多种类 / 排除索引（5 = 寄生虫） |
| 强化战士（当前暂时禁用） | `g_powerWarrior`（全局，非常量） | 实体句柄 | 开局在非 VIP 队员中随机指定的强化战士；血量用 `POWER_WARRIOR_HP_MULT 2`，移速/特效复用 `VIP_BURST_SPEED 1.2` / `VIP_FX_PARTICLE_BURST` |
| 梦魇虫（4.9） | `SLEEPER_HP` / `SLEEPER_SCALE` / `SLEEPER_TINT` | 15000 / 1.3 / `0 0 0` | 血量 / 体型 / 纯黑染色（乘色三通道归零，成纯黑剪影；幼虫同色） |
| 休眠武斗虫（4.14） | `DORMANT_BRAWLER_HP` / `DORMANT_BRAWLER_WAKE_DMG` / `DORMANT_BRAWLER_TYPE` | 2300 / 300 / 9 | 血量 / 累计唤醒伤害 / `ELITE_NAMES` 中的休眠武斗虫索引 |
| 烈焰爪虫（4.15） | `FLAME_CLAW_HP` / `FLAME_CLAW_SCALE` / `FLAME_CLAW_DMG` / `FLAME_CLAW_SPEED_MULT` / `FLAME_CLAW_TYPE` | 600 / 1.2 / 30 / 1.3 / 10 | 血量 / 体型 / 近战基础伤害 / 脚本移速倍率 / `ELITE_NAMES` 索引；`FLAME_TRAIL_SECONDS=3.0`、`FLAME_TRAIL_SPACING=24.0` 控制残留火寿命与生成间距 |
| 大型蚊蜂（4.16） | `BUZZER_HP` / `BUZZER_SCALE` / `BUZZER_DMG_MULT` / `BUZZER_SPEED_MULT` / `BUZZER_TYPE` | 150 / 1.8 / 3.0 / 2.0 / 11 | 血量 / 体型 / 近战伤害倍数 / 移速倍率 / `ELITE_NAMES` 索引；`BUZZER_POISON_SECS=1.0` 下发 `asw_buzzer_poison_duration` |
| 寄生爪虫（4.17，仅 C2 Elite） | `CARRIER_WAVE_MIN` / `CARRIER_WAVE_MAX` / `CARRIER_TYPE` / `CARRIER_TINT` / `CARRIER_ATTACHMENT` / `CARRIER_PROP_MODEL` | 3 / 6 / 12 / `250 103 5` / `blood_spray` / `models/aliens/parasite/parasite.mdl` | 每波数量区间 / `ELITE_NAMES` 索引 / 橙色染色 / 挂件骨骼 / 挂件模型 |
| VIP 特效 | `VIP_FX_MARKER` / `VIP_FX_PARTICLE_NORMAL` / `VIP_FX_PARTICLE_BURST` / `VIP_FX_REFRESH_SECS` | true / `powerup_increased_speed` / `mortar_explosion_ground_flash` / 0.5 | 普通护送与爆发双状态原生粒子 / 补发间隔秒数；无自定义 PCF、CP1 或轮换；`VIP_FX_ENABLE` 为总开关 |
| | `SLEEPER_DORMANT_SPEED` / `SLEEPER_SPEED_MULT` | 0.0 / 1.1 | 未惊醒 0 速（原地静止）/ 惊醒后 1.1 倍移速 |
| | `SLEEPER_HARD_FREEZE` | true | 休眠期完全冻结（`m_flFrozen=1`）双保险；改 false 可保住纯黑外观 |
| | `SLEEPER_WAKE_DMG` / `SLEEPER_MARINE_DMG` / `SLEEPER_ATTACK_POWER` | 500 / 100 / 100 | 累计挨打惊醒阈值 / 对玩家每下伤害（再乘护甲/V45 减伤）/ 对门等非玩家目标（不减伤） |
| | `SLEEPER_SPAWN_MIN` / `SLEEPER_SPAWN_MAX` / `SLEEPER_FIRST_VISIBLE` / `SLEEPER_INVIS_DURATION` / `SLEEPER_VISIBLE_DURATION` | **120 / 240** / 10 / 2 / 5 | 刷新间隔区间（秒，随机；每次到点后重掷下一次） / 惊醒后首次显形 / 每段隐身 / 每段显形（秒） |
| 梦魇幼虫（4.9） | `SLEEPER_MINION_HP_GATE` / `SLEEPER_MINION_INTERVAL` | 10000 / 3 | 精英血量跌破 10000 后每 3 秒召一波 |
| | `SLEEPER_MINION_MIN` / `_MAX` / `_CAP` | 3 / 6 / 40 | 每波 3~6 只，场上存活上限 40；刷新点走 `Director.FindHordePosition`（与精英波一致） |
| | `SLEEPER_MINION_HP` / `_SCALE` / `_SPEED_MULT` / `_DMG` | 100 / 0.5 / 1.1 / 30 | 幼虫血量 / 体型 / 移速 / 每下伤害 |
| | `SLEEPER_MINION_RADIUS` | 160 | 在精英周围该半径内随机生成（比精英波的远点近） |
| 暗影蚁狮伤害（4.10） | `ANTGUARD_CHARGE_DMG` / `_MELEE_DMG` / `_MAX_DMG` | 80 / 30 / 60 | 冲撞 / 近战基准（引擎 ConVar 下发）；经难度放大后封顶 **60**，再乘护甲层与 V45 减伤 |
| 暗影蚁狮显形（4.10） | `SHADOW_REVEAL_SECS` / `ANTGUARD_REVEAL_ALPHA` | 1.0 / 110 | 打中玩家 / 受到伤害后的显形窗口（秒，每次触发刷新）/ 显形不透明度 |
| 共享 BGM（4.9 梦魇虫 / 4.8 潜猎虫 / 4.10 暗影蚁狮 / 仅剩 VIP） | `SLEEPER_BGM_ENABLED` / `SLEEPER_BGM_GAP` / `SLEEPER_BGM_GRACE` / `SLEEPER_BGM_VOLUME` / `SLEEPER_BGM_DELAY` | true / 2.0 / 10.0 / 1.0 / 0.0 | BGM 总开关 / 两首之间静默秒数 / **音源全消失后继续播的宽限秒数** / 音量倍率（叠在 soundscript volume 与游戏「音乐音量」之上） / 惊醒后延迟起播（**0 = 当帧立刻起播**，不等发怒动作）；起播条件是 `BgmHasSource()`（存活暗影蚁狮 / 存活潜猎虫 / 已惊醒梦魇虫 / 仅剩 VIP）**任一成立**，每帧检查，不依赖刷新瞬间；所有停止路径都按名字 `StopSound` 清场、不跨局遗留 |
| | `SLEEPER_BGM_SONGS` | 2 条 | 曲库数组（`name` = 游戏自带音乐路径、`dur` = 时长秒）：`music/hl1_song10.mp3` 104.5 秒、`music/hl1_song17.mp3` 124.0 秒；由 `ambient_generic` 实体 `Spawn()` 时自行预缓存，**不需要** soundscript、`asrd_bgm_music.txt` 或 `game_sounds_manifest.txt` |
| 梦魇虫拆塔（4.9） | `SLEEPER_SENTRY_CHECK` | 0.25 | 挡路检测间隔（秒） |
| | `SLEEPER_SENTRY_WIDTH` / `_NEAR` / `_Z_TOL` | 70 / 48 / 120 | 塔中心到「虫→玩家」连线的垂距阈值 / 两端让开距离 / 跨层高度差 |
| V45 电甲（3.7.4） | `SHOCK_ARMOR_RADIUS` / `_DMG` / `_INTERVAL` | 160 / 5.0 / 0.5 | 持续电击半径 / 每只虫每次伤害 / 两次电击间隔（秒）；与引擎 `ShockNearbyAliens` 同值 |
| | `SHOCK_ARMOR_DURATION` | 6.0 | 主动电击与 50% 减伤窗口；与挑战 txt 的 `asw_electrified_armor_duration 6` 同步 |
| | `SHOCK_ARMOR_DMG_SCALE` | 0.5 | 电甲期间的伤害系数：实受 50% = 减免 50%（与动力护甲层减伤叠乘） |
| 夜视镜（3.7.4） | `NV_BOMB_INTERVAL` / `_RADIUS` / `_DMG` | 2.0 / 280 / 300 | 轰炸间隔（秒）/ 爆炸半径（= FG-01 默认）/ 对虫族伤害（只打虫族白名单，玩家天然免伤）；`NightVisionBombSkip()` 让未唤醒的梦魇虫 / 休眠武斗虫连范围伤害都免疫 |
| 夜视镜防闪（材质覆盖） | `materials/effects/nightvision_flash.vmt` | `$basetexture "vgui/black"` | 纯白层换成 1×1 纯黑纹理，additive 加黑 = 画面不变；不受 `ColorModulate` 覆盖影响 |
| | `materials/effects/nightvision_noise.vmt` | `$basetexture "vgui/black"` | 噪点层同步换黑，消除开关瞬间被 flash alpha 拉满的噪点闪 |
| | `NV_BOMB_RANGE` / `_NEAR` / `_COS` | 800 / 320 / 0.42 | 最大距离 / 近身免朝向半径 / 视野锥半角余弦（≈65°） |
| IAF 治愈信标（3.7.4） | `HEAL_BEACON_RADIUS_BASE` / `_MULT` | 128 / 2.0 | 引擎基准半径与倍率（飞行中就改写 `m_flRadius`，落地触发电筒才按 256 建） |
| | `BEACON_DEPLOY_MAX_DIST` | 500.0 | 信标最远可部署距离（游戏单位）；超出则落在朝准星方向的 500 处 |
| 弹药回填（3.7） | `PO_REGEN_INTERVAL`（相关项） | 手雷 75 / 蜂窝 40 / 智能炸弹 60 / 激光跳雷 60 / 线圈 40 / 电甲 100 | 数值 = 补满一次弹匣的秒数；手雷 = 75 秒 5 颗即 **15 秒/颗**、智能炸弹 = 60 秒 2 个即 **30 秒/个**、跳雷 = 60 秒 3 颗即 **20 秒/颗**（这三件另由 `PO_REGEN_PERSHOT` 写死每发秒数，不随弹匣容量漂移）；电甲由 `PO_REGEN_PERSHOT` 写死 **30 秒/个**（补满 2 个共 60 秒）；冰冻手雷与 EC-02 眩晕手雷由 `PO_REGEN_PERSHOT` 写死 **15 秒/颗**（携带 7 个，开火后立即计时） |
| 游戏小贴士（3.2） | `HINT_INTERVAL` | 20.0 | 随机广播间隔（秒）；首条 = 开局 20 秒后，22 条双语按权重随机、不连续重复；「挑战指南」条目权重 2（`HINTS` 第三项 / `TickHints()`） |
| 近战倍率（3.3） | `MELEE_MULT` | 1 / 1 / 2 / 4 / 8 / 16 | 等级 0~5 的近战伤害倍率（索引 0 为等级 0）；只作用于普通近战 DMG_CLUB，电锯 DMG_SLASH 不受影响 |
| 相机距离（2.5） | `CAM_STEP` | 15 | 全队强化每提升一级，视角相机距离 +15（`asw_cam_marine_dist`，全队共享，412 起） |
| K80 射速（3.7） | `PDW_FIRE_MULT` | 1.0 | 1.0 = 不干预（保持原版 0.035 秒）；改 2.0 并去掉 `TickPdwFireRate()` 开头早退可恢复 ×2 钳制 |
| 22A4-2 辅助霰弹（3.7） | `COMBAT_RIFLE_SHOTGUN_PELLET_DMG` | 126.0 | 每弹丸伤害；引擎硬编码 14 颗弹丸、`GetWeaponDamage() × 6`（当前 = 180），由伤害钩子按 `ASW_SG_G` 弹药名钳制到 126；14 颗全中约 1764，与门 300×0.42 一致 |

---

## 八、实战建议

1. **优先保 VIP**：VIP 血量只有原生血量的 0.8 倍（100 血的队员只剩 80）且不吃强化，追踪虫会优先绕过其它人直扑 VIP——但挡在它路上的队友照样会挨打，别指望用身体白挡。
2. **VIP 走得比谁都慢（本人移速的 0.9 倍）**：护送到开阔地带时别一路狂奔把 VIP 甩在后面，提前回头清掉从侧翼绕过来的虫；等保镖全灭、VIP 爆发（1.3 倍 + 血量 ×4）之后才需要跟着他冲。
3. **武斗虫不要贴脸硬砍**：它不会硬直、移速 1.5 倍、近战伤害 1.5 倍，而且命中还有 45% 概率把人撞倒（原地摔 2 秒左右站不起来），贴身对拼会被它反复打断，用导轨/AVK/炮塔远程处理。
4. **电甲虫别用群站**：它每秒对半径 70 内所有人扣血，队伍要拉开。
5. **泰坦自爆虫的 3 秒炮弹**：看到大片炮弹落地不要急着往前踩，先清路或绕开爆炸半径（240）。
6. **重甲虫不要恋战**：5000 血 + 1.5 倍体型 + 半速，近战 50 点，撞人还有 45% 概率倒地，绕过去推任务比硬打划算。
7. **潜猎虫靠听**：完全隐身没有任何视觉提示，只有它打中你、或你打中它才显形 1 秒（半透明暗影）；注意脚步声并扫射试探，优先集火免得它贴到 VIP 身上。
8. **积分优先级建议**：前期 `#1` 强化（视野 + 血 + 移速）→ 中期带好护甲 → 后期 `#3` 哨戒塔解场（`#2` 核弹已暂时关闭）。
9. **哨戒塔弹药无限**：`#3` 放一座就能一直打，但塔的击杀不计分，别指望靠塔刷分。
10. **梦魇虫别手贱**：它独立刷新（**每 120~240 秒随机 1 只**，场上可以同时存在多只），未惊醒时不攻击、原地静止（被完全冻结，外观带冰霜），但累计吃到 **500** 点伤害就会惊醒 —— 解冻、恢复 1.1 倍移速、每下 **100** 伤害（重甲/V45 可减伤），先显形 10 秒后进入「隐身 2 秒 / 显形 5 秒」循环且挨打不显形。绕开最省事；真要打就集中火力一轮带走 15000 血，别用低伤害武器一点点蹭到惊醒阈值。**血量跌破 10000（约三分之一）后它会每 3 秒召 3~6 只梦魇幼虫**（100 血、0.9 体型、1.3 移速、纯黑、免硬直、不隐身、每下 30 伤害），清不过来会被围死 —— 要么在 10000 以上一口气打穿，要么提前准备好 AoE。
11. **烈焰爪虫别踩火线**：喷火器和燃烧地雷对它无效，应换其它武器集火；它的路径火焰会残留 3 秒，被咬或踩火后按原版规则持续燃烧，可用冰雷、医疗救助或等待自然熄灭。

---

*文档依据：`D:\game\asrd-plugins\vpk_build\asrd_points_challenge\scripts\vscripts\challenge_asrd_points_c3.nut`（及 c3_revive / c5 / c5_revive / c5_hordes_revive 同步版本）、`resource\challenges\asrd_points_c3.txt` / `_c3_revive.txt` / `_c5.txt` / `_c5_revive.txt` / `_c5_hordes_revive.txt`。*
