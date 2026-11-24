// ============================================================
//  RNG6 特性整合 (来源: Weapons Balancing RNG6)
//  仅取: 开局随机散布 / 概率封路 / 运行时随机小潮。
//  不引入 RNG6 的武器数值、刷怪表、全局钩子、医疗包免死。
// ============================================================
IncludeScript("asrd_rng6_utils");

// 工具库 FarFromSpawnOrTeleport() / SpawnPathBlocks() 依赖此全局
mapName <- GetMapName().tolower();

// C2 配置: 2088 复合小潮开, drone 小潮关 (用独立名字避免与 core 冲突)
RNG6_MINI_ON       <- true;
RNG6_DRONE_MINI_ON <- false;
RNG6_nextMini      <- 0.0;
RNG6_nextDrone     <- 0.0;

// 模型/粒子预载只需每图一次
try { PrecacheEverything(); } catch (e) { printl("[RNG6] precache: " + e); }

function Rng6MiniSpawn(cls, nMin, nMax)
{
	local n = RandomInt(nMin, nMax);
	for (local k = 0; k < n; ++k)
	{
		try { Director.SpawnAlienAuto(cls); } catch (e) {}
	}
}

function Rng6TickMiniHordes(now)
{
	if (RNG6_MINI_ON && now >= RNG6_nextMini)
	{
		try { Convars.ExecuteConCommand("asw_alien_horde 7"); } catch (e) {}
		Rng6MiniSpawn("asw_parasite", 3, 6);
		Rng6MiniSpawn("asw_parasite_defanged", 4, 7);
		Rng6MiniSpawn("asw_shaman", 2, 3);
		Rng6MiniSpawn("asw_buzzer", 3, 6);
		Rng6MiniSpawn("asw_boomer", 4, 6);
		Rng6MiniSpawn("asw_mortarbug", 2, 4);
		Rng6MiniSpawn("asw_harvester", 1, 3);
		Rng6MiniSpawn("asw_drone_uber", 3, 6);
		Rng6MiniSpawn("asw_shieldbug", 1, 2);
		Rng6MiniSpawn("npc_antlionguard_cavern", 0, 2);
		Rng6MiniSpawn("npc_antlionguard_normal", 0, 2);
		RNG6_nextMini = now + RandomInt(20, 45);
	}
	if (RNG6_DRONE_MINI_ON && now >= RNG6_nextDrone)
	{
		Rng6MiniSpawn("asw_drone", 10, 20);
		try { Convars.ExecuteConCommand("asw_alien_horde 7"); } catch (e) {}
		RNG6_nextDrone = now + RandomInt(3, 8);
	}
}

function Rng6ScatterAll()
{
	local maxTries = 50;
	local numParasite = RandomInt(1, 5);
	local numXeno = 2;
	local numFires = RandomInt(0, 3);
	local numEggs = RandomInt(0, 15);
	local numBio = RandomInt(0, 5);
	local numUber = RandomInt(0, 2);
	local numBarrel = RandomInt(2, 3);
	local numToxic = RandomInt(1, 4);
	local numWood = RandomInt(3, 8);
	local numPaper = RandomInt(3, 8);
	local numRock = RandomInt(0, 5);

	if (mapName == "rd-par1unexpected_encounter")
	{
		numParasite = RandomInt(1, 2);
		numXeno = 1;
		numFires = 1;
		numUber = RandomInt(0, 1);
		numBarrel = 1;
		numToxic = 1;
	}
	else if (mapName == "asi-jac1-landingbay_02")
	{
		numFires = RandomInt(0, 2);
	}
	else if (mapName == "asi-jac4-residential")
	{
		local secondDoorBlocked = false;
		if (49 > RandomInt(0, 100))
		{
			SpawnGreyCrate(Vector(-1216, -6112, -24), Vector(0, 269, 0));
			secondDoorBlocked = true;
		}
		if (60 > RandomInt(0, 100))
		{
			SpawnGreyCrate(Vector(-888, -5921, -24), Vector(0, 349, 0));
			SpawnGreyCrate(Vector(-967, -5856, -24), Vector(0, 10, 0));
		}
		if (!secondDoorBlocked && 60 > RandomInt(0, 100))
		{
			SpawnGreyCrate(Vector(-744, -6745, -15), Vector(1.53769, 340.057, -22.2704));
			SpawnGreyCrate(Vector(-702, -6632, -24), Vector(0, 224.5, 0));
		}
	}
	else if (mapName == "rd-ocs1storagefacility")
	{
		numParasite = RandomInt(1, 2);
		numXeno = 1;
		numFires = RandomInt(0, 1);
		numUber = RandomInt(0, 1);
		numBarrel = 1;
		numToxic = 1;
	}
	else if (mapName == "rd-par2hostile_places")
	{
		numParasite = RandomInt(1, 2);
		numXeno = 1;
		numFires = RandomInt(0, 2);
		numUber = RandomInt(0, 1);
		numBarrel = RandomInt(0, 2);
		numToxic = RandomInt(0, 2);
	}
	else if (mapName == "asi-jac7-timorstation")
	{
		numParasite = RandomInt(3, 5);
		numXeno = RandomInt(1, 3);
		numFires = RandomInt(0, 5);
		numUber = RandomInt(0, 1);
		numBarrel = RandomInt(2, 4);
		numToxic = RandomInt(2, 4);
	}

	// 有摧毁生物质/虫卵目标的地图不额外散布对应物, 避免目标冲突
	local bioObj = Entities.FindByClassname(null, "asw_objective_destroy_goo");
	if (bioObj || mapName == "asi-jac7-timorstation")
		numBio = 0;
	else
		Convars.SetValue("rd_biomass_ignite_from_explosions", 1);
	local eggObj = Entities.FindByClassname(null, "asw_objective_kill_eggs");
	if (eggObj)
		numEggs = 0;

	SpawnRandomExplosiveBarrels(8, maxTries);
	SpawnRandomPhysExplosiveBarrels(5, maxTries);
	SpawnBarrelPacks(numBarrel, maxTries);
	SpawnRandomToxicBarrelPacks(numToxic, maxTries);
	SpawnRandomWoodCratePacks(numWood, maxTries);
	SpawnRandomPaperBoxPacks(numPaper, maxTries);
	SpawnRandomLaserableRocks(numRock, maxTries);
	SpawnRandomUberCrowds(numUber, maxTries);
	SpawnRandomParasiteCrowds(numParasite, maxTries);
	SpawnRandomXenomiteCrowds(numXeno, maxTries);
	SpawnRandomFires(numFires, maxTries);
	SpawnRandomEggs(numEggs, maxTries);
	SpawnRandomBio(numBio, maxTries);

	// 概率封门: 非不可破坏门、远离出生点 800 单位、30% 概率上锁; temple10 排除 (软锁)
	if (mapName != "asi-bio2-temple10")
	{
		local door = null;
		while (door = Entities.FindByClassname(door, "asw_door"))
		{
			if (NetProps.GetPropInt(door, "m_iDoorType") != 2)
			{
				if (FarFromSpawnOrTeleport(door.GetOrigin(), 640000))
				{
					if (RandomInt(0, 100) < 30)
						NetProps.SetPropFloat(door, "m_flCurrentSealTime", 1);
				}
			}
		}
	}
}
// ============================================================
//  AS:RD 积分挑战  (纯 VScript, 无需 SourceMod)
//
//  玩法:
//    - 击杀虫族获得全队共享积分 (按虫族最大血量 x 5%)
//    - 聊天框 #buy / #1..#9 购买, 与 SourceMod 积分插件一致
//    - 本版本 = 无 VIP 版 + 倒地可复活: 整套要员护送 (点名 / VIP 阵亡即失败 / 护送文案 /
//      VIP 脚下特效与滑倒) 全部关闭, 任务按引擎原生规则判定 (全灭/超时/目标失败才判负);
//      与其他无 VIP 版不同, 本版开启引擎倒地机制 (rd_allow_revive 1): 队员血量归零进入倒地,
//      可被队友扶起, 脚本不再对倒地队员补刀; 其余机制与 EscortVIP RNG6 C2 Elite WB Hordes 完全一致
//    - 全队 HUD 实时显示积分 / 强化 / 护甲
//    - 定向刷虫: 每隔 10~15 秒 (随机) 刷一波精英 (任务节点期间 5 秒), Fast Hordes 高刷版
//      从 6 种精英中随机一种 (红巨/电甲/蓝巨/追踪/自爆/寄生);
//      用 SpawnAlienAuto 实时生成于引擎合法 nav 点, 与原版 horde 节奏解耦;
//      刷怪点远离玩家且不在视线内
//    - 保留自动空投 (每 90 秒随机一件武器 + 一个弹药箱)
//    - 自动力场护盾: 任一存活玩家血量 < 30 时, 血量最低者获得 10 秒
//      斥力护盾 (弹开近身虫族); 全队共享 120 秒冷却
//
//  命令:
//    #buy           显示帮助
//    #buy 1 / #1    全队强化等级 +1        (500)
//    #buy 2 / #2    战术核弹 (已暂时禁用)
//    #buy 3 [0/1]   哨戒塔箱 0=机枪 1=炮塔 (300)
//    #buy 4 [1-4]   武器                   (300)
//    #buy 5         弹药掉落               (100)
// ============================================================

// ── 积分 ────────────────────────────────────────────────
POINTS_START        <- 1000;
POINTS_HP_SCALE     <- 0.01;      // 击杀得分 = 最大血量 x 该比例, 至少 1 分
POINTS_AUTO_INTERVAL<- 60.0;      // 自动空投间隔(秒)

// ── 价格 ────────────────────────────────────────────────
COST_POWER   <- 300;
COST_NUKE    <- 500;
COST_SENTRY  <- 300;
COST_WEAPON  <- 300;
COST_ARMOR   <- 300;
COST_AMMO    <- 100;

// ── 强化等级 ────────────────────────────────────────────
POWER_MAX_LEVEL   <- 5;
POWER_HP_STEP     <- 10;    // 每级 +10 最大血量
POWER_SCALE_STEP  <- 0.05;  // 每级体型 +0.05
POWER_SPEED_STEP  <- 0.02;  // 每级移速 +0.02 (0级1.0 / 5级1.1)
CAM_BASE          <- 412;   // 视角高度基准相机距离 (游戏原生默认)
CAM_STEP          <- 15;    // 每级视角抬升 (asw_cam_marine_dist, 全服统一)
MELEE_MULT        <- [1.0, 1.0, 2.0, 4.0, 8.0, 16.0];   // 等级 0~5 近战倍率 (Lv1 无近战加成)

// ── 核弹 ────────────────────────────────────────────────
NUKE_DELAY    <- 3.0;
NUKE_COOLDOWN <- 60.0;
NUKE_DAMAGE   <- 999999.0;
NUKE_CLASSES <- [
	"asw_drone", "asw_drone_jumper", "asw_drone_uber", "asw_drone_antlion",
	"asw_parasite", "asw_parasite_defanged", "asw_egg",
	"asw_boomer", "asw_boomer_blob", "asw_buzzer",
	"asw_harvester", "asw_mortarbug", "asw_ranger", "asw_shieldbug",
	"asw_grub", "asw_grub_sac", "asw_queen", "asw_mender", "asw_shaman",
	"asw_xenomite", "asw_antlion_guard",
	"npc_antlionguard", "npc_antlionguard_cavern", "npc_antlionguard_normal", "npc_antlion_worker"
];

// ── 自动力场护盾 (原 asrd_points 联动 asrd_repulse 的自动护盾) ──
SHIELD_HP_THRESHOLD <- 30;      // 任一存活玩家血量低于此值触发
SHIELD_ENABLED      <- false;   // 总开关: 暂时关闭自动力场护盾 (不触发, 代码保留; 改回 true 即恢复)
SHIELD_COOLDOWN     <- 120.0;   // 全队共享冷却 (护盾真正加上后才开始计时)
SHIELD_DURATION     <- 10.0;    // 护盾作用时长
SHIELD_RADIUS       <- 300.0;   // 斥力半径
SHIELD_PUSH_SPEED   <- 1000.0;  // 弹开虫族的速度

// ── 护送总开关 ──
// false = 无 VIP 版: 不点名护送对象, 不判定 VIP 阵亡, 不生成 VIP 脚下特效/爆发/滑倒,
// 也不播护送成败文案。下面的护送常量全部保留, 但在此版本中不会被使用。
ESCORT_ENABLED            <- false;

// ── 护送 ────────────────────────────────────────────────
ESCORT_HP_RATIO           <- 0.8;   // 开局 VIP 最大血量 = 原生血量 x 0.8 (爆发见 TickVipBurst)
// ── VIP 辨识特效 (所有版本) ──
// 脚下跟随一个圆盘/圆环: 用实体方法 hVip.DispatchParticleEffect(name) 触发,
// 引擎走 PATTACH_ABSORIGIN_FOLLOW (particle_parse.cpp:486-489), 粒子绑定 VIP 实体,
// 人走到哪圆盘跟到哪; 不创建实体、不在世界坐标发一次性粒子 -> 绝无轨迹残留。
// 旧版三层光球实体实测两版均不可见, 已整体废弃; 更早每 0.45 秒
// DispatchParticleEffect(位置) 的一次性世界光环才会在地面留一串轨迹, 也已废弃。
// 粒子不循环也没关系: 每 VIP_FX_REFRESH_SECS 补发一次, 旧实例自己结束;
// VIP 换人 / 阵亡 / 任务结束用 hVip.StopParticleEffect(name) 一次清干净。
VIP_FX_ENABLE        <- true;
VIP_FX_MARKER        <- true;   // 脚下标记开关
// 两款均使用游戏原生默认尺寸，不传 CP1；普通/爆发切换时先停旧效果再发新效果。
VIP_FX_PARTICLE_NORMAL <- "powerup_increased_speed";
VIP_FX_PARTICLE_BURST  <- "mortar_explosion_ground_flash";
VIP_FX_REFRESH_SECS  <- 0.5;    // 补发前停掉同名旧实例，避免残影
PrecacheParticleSystem(VIP_FX_PARTICLE_NORMAL);
PrecacheParticleSystem(VIP_FX_PARTICLE_BURST);

// ── 保镖全灭后的 VIP 爆发 (开局移速 0.9 倍, 爆发后 = 原生血量 x2) ──
VIP_BURST_HP_MULT   <- 2.0;     // 爆发后最大血量 = 原生血量 x2 (并补满)
VIP_BURST_SPEED     <- 1.2;     // 爆发后移速 (m_fSpeedScale)

// ── 强化战士 (开局在非 VIP 队员中随机指定): 血量按原生 2 倍, 移速与特效对齐 VIP 爆发后 ──
POWER_WARRIOR_HP_MULT <- 2.0;   // 最大血量倍率 (原生血量的 2 倍, 并补满)
POWER_WARRIOR_ENABLED <- false;  // 暂时禁用开局指定强化战士 (改 true 恢复)
// 护送期 VIP 移速倍率。不写死具体速度值: m_fSpeedScale 只是 MaxSpeed() 的乘数
// (asw_marine_shared.cpp:355: 本人敏捷技能移速 x m_fSpeedScale), 所以 0.9
// 天然等于"该角色自己移速的 0.9 倍", 各角色(及个人技能点)的移速差异都会等比保留。
VIP_SLOW_SPEED      <- 0.9;     // 保镖全灭前 VIP 移速 = 本人原生 0.9 倍
// ── 肾上腺素 (asw_weapon_stim) 改造 ──
STIM_SPEED_MULT     <- 1.5;     // 全队移速倍率 (注射期间所有存活队员)
STIM_MAX_START_AGE  <- 30.0;    // 只认可最近 30 秒内发生的注射, 挡住跨局残留的旧时间戳
// 实际持续时间跟随引擎 m_flStimEndTime (txt 里 asw_skill_drugs_base 10 / step 1.6, 原版 5/0.8 的 2 倍)
// ── 本挑战是否 revive 模式: 倒地保镖算存活、不补刀 ──
ESCORT_REVIVE_MODE  <- true;     // 本版开启: 倒地队员可被扶起, TickDownedRule 不补刀
// VIP 击倒奖惩: 友军伤害击倒 VIP 扣分 / 虫族击倒后被队友扶起加分 (积分为全队共享池)
VIP_FF_DOWN_PENALTY       <- 200;
VIP_REVIVE_REWARD         <- 100;
// VIP 阵亡后延迟结算: 引擎 MissionComplete(false) 会立即 SetGameState(ASW_GS_DEBRIEF)
// (asw_gamerules.cpp:4955), 瞬间切到结算界面; 这里留出时间让玩家看到失败提示
ESCORT_FAIL_DELAY         <- 5.0;
// VIP 滑倒 (娱乐效果, 移植自 slip.nut): 每 2~5 分钟随机挑 1 名存活护送目标摔倒
SLIP_MIN_INTERVAL         <- 120.0;
SLIP_MAX_INTERVAL         <- 300.0;
SLIP_PUSH_SPEED           <- 700.0;  // 前冲速度 (slip.nut 原值 700)
SLIP_PUSH_UP              <- 300.0;  // 上抛速度 (slip.nut 原值 300)

// ── 定向刷虫压力 (护送) ─────────────────────────────────
// 用 Director.SpawnAlienAuto 在引擎合法 nav 点实时生成普通虫 (不碰 horde 计时器,
// 与原版刷怪解耦; 引擎选点带路线校验, 绝不卡墙/卡地板), 再把虫变异成精英
// (改染色/体型/血量/特效, 见 drone_mutation 同款做法)
PRESSURE_MIN_INTERVAL <- 10.0;    // 刷虫间隔: 10~15 秒随机 (Fast Hordes 高刷版)
PRESSURE_MAX_INTERVAL <- 15.0;
// 任务节点 (黑客/开门) 期间的高频刷虫
PRESSURE_RUSH_INTERVAL <- 5.0;    // 任务节点期间: 每 5 秒一波 (替代 10~15)
RUSH_WINDOW_SECONDS    <- 15.0;  // 事件型节点 (按钮/焊接门) 触发的高频窗口时长
//  可检测信号: asw_button_area.m_fHackProgress (0<x<1 = 正在黑客) / m_bIsInUse
//  (asw_button_area.cpp:64-66 是 SendProp, VScript 可读);
//  OnGameEvent_button_area_used / door_welded / door_unwelded 事件开窗口。
//  门的 m_eDoorState 非 SendProp, VScript 读不到"正在开门", 故纯等待用事件窗口近似。
ELITE_HP              <- 300;     // 电甲虫血量
RED_GIANT_HP          <- 1500;    // 武斗虫血量
BLUE_GIANT_HP         <- 5000;    // 重甲虫血量
BLUE_GIANT_SPEED_MULT <- 0.5;     // 重甲虫移速倍率 (m_fSpeedScale, 原速 50%)
BLUE_GIANT_SCALE      <- 1.5;     // 重甲虫体型倍数
BLUE_GIANT_DMG        <- 50.0;    // 重甲虫近战固定伤害 (原版爪虫 15; 直接写绝对值, 不吃难度缩放)
BRAWLER_SPEED_MULT    <- 1.4;     // 武斗虫移速倍率 (C1 家族/C2 定制; x1.4 基准 = 实际 1.96)
BRAWLER_SCALE         <- 1.2;     // 武斗虫体型倍数 (沿用原红巨爪的 1.2)
// 武斗虫攻击力: 近战伤害 x BRAWLER_DMG_MULT (在 OnTakeDamage_Alive_Any 里按实体 entindex 放大)。
// 攻速**不再加速**: 爪虫的近战间隔 = 攻击动画长度 / 播放倍率, 而播放倍率每帧都由
// CASW_Drone_Advanced::RunTask 按 ConVar asw_drone_attack_speed(1.25) 重写
// (asw_drone_advanced.cpp:1315-1318), 脚本逐帧抢写既不可靠, 也会和引擎打架, 已放弃。
BRAWLER_DMG_MULT      <- 1.5;     // 武斗虫近战伤害倍数 (1.0 = 原版)
DORMANT_BRAWLER_HP       <- 2300.0;  // 休眠武斗虫血量 (武斗虫 RED_GIANT_HP=1500 -> 2300)
DORMANT_BRAWLER_WAKE_DMG <- 300.0;   // 累计受到玩家伤害 >= 该值才唤醒
DORMANT_BRAWLER_TYPE     <- 9;       // 休眠武斗虫索引 (普通版 9 / C3 Beta 10)
FLAME_CLAW_TYPE          <- 10;      // 烈焰爪虫索引 (普通版 10 / C3 Beta 11)
FLAME_CLAW_HP            <- 600;     // 烈焰爪虫血量
FLAME_CLAW_SCALE         <- 1.2;     // 烈焰爪虫体型
FLAME_CLAW_DMG           <- 30.0;    // 烈焰爪虫近战固定伤害
FLAME_CLAW_SPEED_MULT    <- 1.3;     // 烈焰爪虫脚本移速倍率 (m_fSpeedScale)
FLAME_BODY_IGNITE_SECS   <- 30.0;    // 本体熄灭后补点燃的单次时长
FLAME_TRAIL_SECONDS      <- 3.0;     // 残留火焰从生成到删除严格为 3 秒
FLAME_TRAIL_SPACING      <- 24.0;    // 每移动约 24 单位留下一团原版火焰
FLAME_TRAIL_MIN_INTERVAL <- 0.1;     // 残留火生成节流 (秒)
// 大型蚊蜂 (asw_buzzer 底材): 原版血 30 / 接触伤害 15(按间隔累计) / 最大速度 300。
// 电击免疫: 伤害钩子归零 DMG_SHOCK; 生成前写 teslable=0, 电击不触发 ElectroStun(硬直+减速)。
BUZZER_TYPE              <- 11;      // 大型蚊蜂索引 (普通版 11 / C3 Beta 12)
BUZZER_HP                <- 150;     // 血量
BUZZER_SCALE             <- 1.8;     // 体型倍数
BUZZER_DMG_MULT          <- 3.0;     // 近战伤害倍数
BUZZER_SPEED_MULT        <- 2.0;     // 移速倍率 (ManhackMaxSpeed = 300 x 该值)
BUZZER_POISON_SECS       <- 1.0;     // asw_buzzer_poison_duration (原版默认 0.6)
// 休眠武斗虫: 生成即完全冻结 (m_fSpeedScale=0 + m_flFrozen), 不主动攻击;
// 挨打累计 300 后解冻, 先原地 roar 发怒, 再按武斗虫属性开打。
// 武斗虫 / 重甲虫命中玩家 -> 按概率把人撞倒 (Knockdown)。
// 原地摔: Knockdown 的参数会被归一化成摔倒方向, 同时又当**绝对速度冲量**施加
// (asw_marine.cpp:5714-5735), 所以只传一个单位水平向量 = 有方向没位移;
// VIP 滑倒那种"滑很远"是额外 SetVelocity(700) 造成的, 这里不给。
KNOCK_CHANCE          <- 0.45;    // 命中玩家时的撞倒概率 (0 = 关闭该机制)
KNOCK_COOLDOWN        <- 4.0;     // 同一玩家两次被撞倒的最小间隔 (秒), 防止被围殴永久倒地
STALKER_HP            <- 150;     // 潜猎虫血量 (其余属性同普通爪虫)
// 潜猎虫隐身与暗影蚁狮完全一致: 隐身 = kRenderNone(10) + alpha 0 (完全不可见);
// 显形 = kRenderTransAlpha(4) + ANTGUARD_REVEAL_ALPHA (半透明暗影);
// 触发 = 打中玩家 或 自己受到伤害 -> 显形 SHADOW_REVEAL_SECS (1 秒), 到点立刻恢复隐身。
// STALKER_ALPHA: 0 = 完全不可见; 1~60 = 改用 kRenderTransAlpha(4) + 该 alpha 的朦胧轮廓
STALKER_ALPHA         <- 0;
TRACKER_HP            <- 150;     // 追踪虫血量
TRACKER_SPEED_MULT    <- 1.7;     // 追踪虫移速倍率 (C1 家族/C2 定制; x1.4 基准 = 实际 2.38)
TRACKER_DMG_MULT      <- 2.0;     // 追踪虫攻击力倍数 (近战伤害, 走 OnTakeDamage_Alive_Any 钩子)
STALKER_DMG_MULT      <- 1.2;     // 潜猎虫攻击力倍数 (近战伤害 = 普通爪虫 x1.2, 走同钩子)

// ── 暗影蚁狮精英 (npc_antlionguard_normal 底材) ──
// 速度 = 普通蚁狮守卫 x ANTGUARD_PLAYBACK:
// CNPC_AntlionGuard::GetIdealSpeed = boost * Base::GetIdealSpeed * m_flPlaybackRate
// (npc_antlionguard.cpp:273-278), 默认 1.0; boost 读 asw_shieldbug_speedboost。
// 本版该 ConVar 已按 ASBI 改成 1.0 (原 C2 是 1.4), 为保持暗影蚁狮的实际移速不变,
// 倍率从 1.8 提到 2.52 (= 1.8 x 1.4), 实际仍是 2.52。
// 伤害: 由引擎原生 ConVar 给出 (EnsureAntlionConvars 下发)
//   冲撞 = ANTGUARD_CHARGE_DMG (sk_antlionguard_dmg_charge, 原版 20)
//   近战 = ANTGUARD_MELEE_DMG  (sk_antlionguard_dmg_shove,  原版 10)
ANTGUARD_HP           <- 2000;  // 暗影蚁狮血量 (原版 sk_antlionguard_health=500, 本挑战 4 倍)
ANTGUARD_PLAYBACK     <- 2.52;  // 移速倍率 (本版基准 1.0, 实际 2.52, 与 C1/C2 的 1.4x1.8 一致)
ANTGUARD_CHARGE_DMG   <- 80.0;     // 冲撞伤害 (原版 20)
ANTGUARD_MELEE_DMG    <- 30.0;     // 近战/推撞伤害 (原版 10)
ANTGUARD_MAX_DMG      <- 60.0;     // 冲撞/近战最终上限 (引擎难度放大后封顶 60, 再乘护甲减伤)
ANTGUARD_KNOCK_FORCE  <- 700.0;    // 撞倒水平力度 (asw_shieldbug_knockdown_force, 原版 500)
ANTGUARD_SCALE        <- 1.15;   // 体型倍率 (略微放大以便辨识)
ANTGUARD_TINT         <- "20 20 24";   // 近黑色调 (深色, 与普通蚁狮守卫区分)
ANTGUARD_WAVE_MIN     <- 2;      // 暗影蚁狮体型大, 每波压低数量 (2~5)
ANTGUARD_WAVE_MAX     <- 5;
SHADOW_REVEAL_SECS <- 1.0;   // 对玩家造成伤害后的显形窗口 (秒): 每次打中玩家都刷新, 1 秒没再打到玩家就恢复隐身
ANTGUARD_REVEAL_ALPHA <- 110; // 显形时的不透明度 0~255 (110 = 半透明暗影; 255 = 完全不透明)

// ── 收割者精英 (asw_harvester 底材) ──
HARVESTER_HP           <- 3000;   // 超级收割者血量 (原版 rd_harvester_health=200)
HARVESTER_SCALE        <- 1.6;    // 体型倍数 (原版 1.0)
HARVESTER_BURST_R_MIN <- 20.0;   // 死亡爆崽散布半径下限 (原 8, x2.5)
HARVESTER_BURST_R_MAX <- 70.0;   // 散布半径上限 (原 28, x2.5)
HARVESTER_TOUCH_DMG    <- 20.0;   // 接触伤害 (原版 asw_harvester_touch_damage=5)
HARVESTER_MAX_CRITTERS <- 40;     // 产崽上限 (原版 5, 引擎全局 ConVar)
HARVESTER_SPAWN_INT    <- 1.0;    // 产崽间隔 (原版 1.0, 引擎全局 ConVar; 实测由动画节奏主导)
HARVESTER_CHILD_HP     <- 20;     // 崽血量 = 原版 rd_parasite_defanged_health 10 x2
HARVESTER_CHILD_DMG    <- 15.0;   // 崽酸液伤害恢复原版 asw_parasite_defanged_damage 基础值 15
HARVESTER_DEATH_MIN    <- 10;     // 死亡爆崽总量下限 (引擎自带 4~6)
HARVESTER_DEATH_MAX    <- 20;     // 死亡爆崽总量上限
HARVESTER_MANUAL_SPAWN <- false;  // 脚本直产总开关 (false = 交还引擎, 每秒 1 只)
HARVESTER_KID_RMIN    <- 60.0;   // 脚本直产时的水平散布半径下限
HARVESTER_KID_RMAX    <- 90.0;   // 上限
HARVESTER_KID_LIFT    <- 40.0;   // 生成高度 (靠重力落地, 避免卡在体内)
HARVESTER_WAVE_MIN     <- 1;      // 产崽型, 每波少量
HARVESTER_WAVE_MAX     <- 3;
// 追踪虫色调 (EntFire "Color" 输入写的是 m_clrRender, 引擎按**乘色**渲染,
// 只能压通道不能提亮 —— 所以"白里偏黄"几乎看不出差别, 是方向错了)。
// 虫族本体贴图大约 (120,110,70) 暖橄榄绿, 乘色后:
//   255 0 0   -> (120,0,0)    深红  = 红巨爪 (已占用)
//   0 80 255  -> (0,34,70)    深宝蓝 = 蓝巨虫 (已占用)
//   255 0 255 -> (120,0,70)   玫红/粉 = 上一版, 已否掉
//   255 220 0 -> (120,95,0)   只去蓝通道, 色相几乎没变 -> 仍像橄榄绿 (别用)
// 青色: 把最大的红通道整体清零, 色相从 ~48° 跳到 ~160° (暖橄榄 -> 青绿),
// 是乘色下能拿到的最明显色差, 且与宝蓝 (220°) 仍差 60°, 不会和蓝巨虫混。
// 想再偏蓝一点用 "0 220 255"; 想更偏绿用 "0 255 200"
TRACKER_TINT          <- "0 255 255";
// ── 梦魇虫 (第 8 种精英, 独立刷新且可多只并存, 测试期固定 30s / 正式 120~240s 随机) ──
SLEEPER_HP             <- 15000;   // 血量 (幼虫召唤阈值 SLEEPER_MINION_HP_GATE 不变)
SLEEPER_SPEED_MULT     <- 1.1;     // 惊醒后移速: 普通虫 1.1 倍 (m_fSpeedScale)
SLEEPER_DORMANT_SPEED  <- 0.0;     // 未惊醒时移速 0 -> 原地静止, 不跟随玩家
SLEEPER_SCALE          <- 1.3;     // 体型: 普通虫 1.3 倍
SLEEPER_TINT           <- "0 0 0";     // 全黑 (EntFire Color 写 m_clrRender, 引擎按乘色渲染;
                                       // 三通道全 0 = 纯黑剪影, 只靠轮廓和场景遮挡辨认)
SLEEPER_RAGE_ANIM       <- "roar";             // 发怒动作: 爪虫模型的序列名 (activity=ACT_ALIEN_SHOVER_ROAR)
SLEEPER_RAGE_MIN        <- 0.9;                // 发怒动作最短停留 (秒)
SLEEPER_RAGE_MAX        <- 2.4;                // 最长停留 (秒), 按序列实际时长取, 超了截断
SLEEPER_RAGE_SOUND      <- "ASW_Drone.Alert";  // 引擎自己的爪虫警戒/咆哮音 (asw_drone_advanced.cpp:898)
SLEEPER_RAGE_SHAKE      <- 6.0;                // 发怒时给附近玩家的屏幕抖动幅度
SLEEPER_WAKE_DMG       <- 500.0;   // 累计受到玩家伤害 >= 该值才惊醒
SLEEPER_ATTACK_POWER   <- 100.0;   // 攻击力 (对门 / 非玩家目标, 与玩家同值 100)
SLEEPER_MARINE_DMG     <- 100.0;   // 攻击玩家一下实受 100 伤害
// 两次刷新之间的间隔在 [MIN, MAX] 之间随机 (到点后重掷下一次)。
SLEEPER_SPAWN_MIN      <- 120.0;   // 两次刷新之间的间隔下限 (秒)
SLEEPER_SPAWN_MAX      <- 240.0;   // 间隔上限 (秒); 每次到点后在 [MIN, MAX] 里重掷下一次
SLEEPER_FIRST_VISIBLE   <- 10.0;   // 惊醒后先显形 10 秒, 之后进入隐身/显形交替
SLEEPER_INVIS_DURATION  <- 2.0;    // 每段隐身持续 2 秒
SLEEPER_VISIBLE_DURATION<- 5.0;    // 每段显形持续 5 秒 (隐身 2 + 显形 5 = 7 秒一轮, 无限交替)
SLEEPER_MINION_HP_GATE   <- 10000.0; // 精英血量低于该值才进入"召唤幼虫"状态
SLEEPER_MINION_INTERVAL  <- 3.0;     // 幼虫波间隔 (秒)
SLEEPER_MINION_MIN       <- 3;       // 每波幼虫数量下限
SLEEPER_MINION_MAX       <- 6;       // 每波幼虫数量上限
SLEEPER_MINION_CAP       <- 40;      // 场上幼虫存活硬上限 (防无限叠加卡服)
SLEEPER_MINION_HP        <- 100;     // 幼虫血量
SLEEPER_MINION_SCALE     <- 0.9;     // 幼虫体型: 普通虫 0.9 倍
SLEEPER_MINION_SPEED_MULT<- 1.3;     // 幼虫移速: 普通虫 1.3 倍 (m_fSpeedScale)
SLEEPER_MINION_DMG       <- 30.0;    // 幼虫攻击力: 命中任何目标固定 30
SLEEPER_MINION_RADIUS    <- 160.0;   // 兜底半径: FindHordePosition 取不到点时退回到精英周围该范围内生成
SLEEPER_SENTRY_CHECK     <- 0.25;   // "路径是否被哨戒塔挡住"的检测间隔 (秒)
SLEEPER_SENTRY_WIDTH     <- 70.0;   // 塔中心到"虫->最近玩家"连线的水平距离 <= 该值 视为挡路
SLEEPER_SENTRY_NEAR      <- 48.0;   // 连线两端各让开该距离 (贴在脚下/贴在玩家身上不算挡路)
SLEEPER_SENTRY_Z_TOL     <- 120.0;  // 高度差超过该值视为不同楼层, 不算挡路
// 不主动攻击的实现: 每帧把 m_hEnemy 置空 (ai_basenpc.cpp:10776 DEFINE_FIELD FIELD_EHANDLE,
// netpropmanager.cpp:706-713 确认 SetPropEntity 传 null 会 baseHandle.Set(NULL))。
// 攻击冻结字段 m_flAttackFrozen 是 CBaseAnimating 的普通 C++ 成员 (baseanimating.h:449),
// 不在 sendprop/datamap 里, VScript 写不到; 故不给"只冻攻击不冻移动"的方案。
// 已启用 (用户实测: 清仇恨确实不攻击, 但 AI 仍会跟随玩家):
// 休眠期每帧写 m_flFrozen=1 + 续期 m_flFrozenTime, IsMovementFrozen() = GetFrozenAmount()>0.5
// (asw_inhabitable_npc_shared.cpp:40-43) -> 引擎级完全冻结; 与 m_fSpeedScale=0 双保险。
// m_flFrozen 是 CNetworkVar + SendPropFloat (baseanimating.h:447 / .cpp:270), VScript 可写。
// 惊醒时 WakeSleeper() 解冻并把移速恢复成 1.1 倍; 幼虫见 SpawnSleeperMinions。
// 代价: 客户端按 GetFrozenAmount() 渲染冰霜材质 (c_asw_inhabitable_npc_proxy.cpp:353),
//       会盖掉黑色; 若想保留纯黑外观, 把下面开关改回 false (只靠 0 速原地静止)。
SLEEPER_HARD_FREEZE    <- true;

// ── 精英 BGM (有音源时循环播放: 一首播完 -> 静默 2 秒 -> 换下一首) ──
// 只用两首"实测能被本引擎播放"的游戏自带音乐, 不需要任何额外音频文件 (联机也不用下发):
//   music/hl1_song10.mp3 (104.5 秒) / music/hl1_song17.mp3 (124.0 秒)
// 发声通道与官方地图音乐完全一致: 生成 ambient_generic 实体
//   (Spawn 时引擎自己 PrecacheScriptSound; 之后 UTIL_EmitAmbientSound 发声),
// 不依赖脚本侧 EmitSoundTable / jukebox / preload_file。
// 停止必须先发 StopSound 输入: 循环静态音是独立通道, 只 Kill 实体不会静音。
SLEEPER_BGM_ENABLED  <- true;   // 总开关
SLEEPER_BGM_GAP      <- 2.0;    // 两首之间的静默间隔 (秒)
SLEEPER_BGM_VOLUME   <- 1.0;    // 音量倍率 0.0~1.0 (1.0 = 原音量, 嫌吵就调 0.6 左右)
SLEEPER_BGM_DELAY    <- 0.0;    // 0 = 惊醒(攻击行为触发)当帧立刻起播, 不等发怒动作
SLEEPER_BGM_GRACE    <- 10.0;   // 音源全部消失后再播这么久才停 (避免虫子秒死 -> 音乐刚起就停)
SLEEPER_BGM_SONGS <- [
	// name = 游戏自带音频路径 (客户端本地都有); dur = 时长(秒)
	{ name = "music/hl1_song10.mp3", dur = 104.5 },
	{ name = "music/hl1_song17.mp3", dur = 124.0 }
];

// 精英种类索引 (每波同一种, 波次随机不重复):
//   0 追踪虫 / 1 武斗虫 / 2 电甲虫 / 3 重甲虫 / 4 泰坦自爆虫 / 5 寄生虫 / 6 潜猎虫 / 7 暗影蚁狮 / 8 超级收割者 / 9 休眠武斗虫 / 10 烈焰爪虫 / 11 大型蚊蜂
// ── C2 Elite WB Hordes: 普通怪移速对齐 ASBI, 由挑战 txt 下发 ──
// 见 asrd_points_c2_elite.txt: 爪虫/寄生虫 = 1.4 (再叠加引擎难度倍率),
// 盾虫/炮浆虫/收割者 = 1.0 (与官方 ASBI 完全一致), 额外下发 asw_drone_acceleration 10。
// 这些是引擎自己的 GetIdealSpeed 基数 (drone/shieldbug/mortarbug/parasite/harvester
// 各自的 GetIdealSpeed 里乘它, 蚁狮守卫也读 asw_shieldbug_speedboost), 是全局常量级开关。
// 精英倍率沿用 C1 家族/C2: 追踪 1.7 / 武斗 1.4 / 暗影蚁狮(playbackRate) 2.52,
// 换算后的实际移速与 C2 完全相同 (追踪 2.38 / 武斗 1.96 / 重甲 0.7 / 暗影蚁狮 2.52 /
// 梦魇 1.54 / 幼虫 1.82 / 电甲·潜猎·泰坦 1.4 / 收割者 1.4)。
// 例外: asw_boomer / asw_ranger / asw_shaman 直接继承 CASW_Inhabitable_NPC, 引擎里
// 没有对应的 speedboost ConVar, 只能按实体写 m_fSpeedScale, 见 TickFallbackSpeed()。
NORMAL_SPEED_FALLBACK <- 1.4;    // 精英侧使用的移速倍率 (与 C1/C2 一致)
FALLBACK_SPEED_CLASSES <- ["asw_boomer", "asw_ranger", "asw_shaman"];

// ── C2 Elite WB Hordes: 普通异形对齐 ASBI ────────────────────
// ASBI brutal 的普通爪虫 = 1.9 倍速 + 加速度 10; 本挑战 txt 里 boost 仍是 1.4,
// 由 TickAsbiNormalSpeed() 对"普通(非精英)"个体补 m_fSpeedScale, 精英一律跳过。
ASBI_SPEED_ONLY       <- true;   // 开启普通异形移速对齐
ASBI_NORMAL_DAMAGE    <- true;   // 开启普通异形伤害对齐 (补回人数难度下调的差额)
ASBI_FALLBACK_SPEED   <- 1.0;    // 自爆虫/游侠/萨满: ASBI 里就是原生 1.0 倍速
ELITE_NAMES           <- ["追踪虫", "武斗虫", "电甲虫", "重甲虫", "泰坦自爆虫", "寄生虫", "潜猎虫", "暗影蚁狮", "超级收割者", "休眠武斗虫", "烈焰爪虫", "大型蚊蜂", "寄生爪虫", "喷射虫", "炮浆虫", "幽灵自爆虫"];
// 每波刷出时的全服广播 (下标与 ELITE_NAMES 一一对应)
ELITE_SPAWN_MSG       <- [
	"追踪虫来袭！请保护VIP！",
	"武斗虫来袭！",
	"电甲虫来袭！",
	"重甲虫来袭！不要恋战！",
	"检测到泰坦自爆虫！",
	"寄生虫潮来袭！",
	"潜猎虫来袭！猜猜它在哪？？",
	"检测到暗影蚁狮！！！猜猜它在哪？？",
	"检测到超级收割者！",
	"检测到休眠武斗虫！别惊动它们！",
	"检测到烈焰爪虫！！",
	"检测到大型蚊蜂！！",
	"寄生爪虫来袭！它背上还挂着寄生虫！",
	"精英喷射虫来袭！",
	"检测到精英炮浆虫！！",
	"检测到幽灵自爆虫！！子弹打不中它，躲开自爆！"
];
// 上表对应的英文 (同为一行一条, 播报时中文 + 空格 + 英文)
ELITE_SPAWN_MSG_EN    <- [
	"Tracker incoming! Protect the VIP!",
	"Brawler incoming!",
	"Shockbug incoming!",
	"Heavy Armor incoming! Do not get bogged down!",
	"Titan Boomer detected!",
	"Parasite swarm incoming!",
	"Stalker incoming! Guess where it is??",
	"Shadow Antlion detected!!! Guess where it is??",
	"Super Harvester detected!",
	"Dormant Brawlers detected! Do not wake them!",
	"Flame Clawbug detected!!",
	"Giant Buzzer detected!!",
	"Carrier Drone incoming! Watch the parasite on its back!",
	"Elite Ranger incoming!",
	"Elite Mortarbug detected!!",
	"Ghost Boomer detected!! Bullets pass through - dodge the blast!"
];
ELITE_TRACKER_WEIGHT  <- 2.5;     // 追踪虫刷新权重 (1.0 = 与其他精英相同; 2.5 = 原概率 2.5 倍)
ELITE_WAVE_MIN        <- 5;       // 每波精英数量下限
ELITE_WAVE_MAX        <- 10;      // 每波精英数量上限

// ── 混合精英波: 每次精英波有 MIXED_WAVE_CHANCE 概率转为一次"混合波" ──
// 混合波本质上就是精英波里的一次, 只是把整波拆成 2~4 种不同精英的组合;
// 出现位置随机 (可能是第 3 次, 也可能第 15 次), 总数仍按普通精英波标准。
MIXED_WAVE_CHANCE     <- 0.25;    // 每次精英波转为混合波的概率
MIXED_WAVE_MIN_TYPES  <- 2;       // 混合波最少参与种类
MIXED_WAVE_MAX_TYPES  <- 4;       // 混合波最多参与种类
MIXED_WAVE_EXCLUDE    <- [5];     // 不进混合波的类型索引 (5 = 寄生虫: 20~60 只的虫潮定位)
// ── 精英喷射虫 (asw_ranger 底材) ──
// 追加在 ELITE_NAMES 末尾, 索引用 len() 推导: C3 Beta 多一个"猎手", 索引会整体后移,
// 不能写死 12/13。
RANGER_TYPE           <- 13;   // 固定索引: 追加幽灵自爆虫后不再用 len() 推导   // 精英喷射虫索引 (每波同一种)
RANGER_HP             <- 600;                     // 血量 600
RANGER_SCALE          <- 1.2;                     // 体型 1.2 倍
RANGER_TINT           <- "255 140 140";           // 淡红 (Color 输入为乘色)
RANGER_DMG_MULT       <- 2.5;                     // 伤害 2.5 倍 (伤害钩子统一结算)
RANGER_WAVE_MIN       <- 4;                       // 每波数量下限
RANGER_WAVE_MAX       <- 8;                       // 每波数量上限
// ── 精英炮浆虫 (asw_mortarbug 底材) ──
MORTAR_TYPE           <- 14;   // 固定索引: 追加幽灵自爆虫后不再用 len() 推导   // 精英炮浆虫索引
MORTAR_HP             <- 1000;                    // 血量 1000
MORTAR_SCALE          <- 1.4;                     // 体型 1.4 倍
MORTAR_TINT           <- "255 0 0";               // 红 (Color 输入为乘色)
MORTAR_DMG_MULT       <- 2.0;                     // 伤害 2 倍 (伤害钩子统一结算)
MORTAR_WAVE_MIN       <- 2;                       // 每波数量下限
MORTAR_WAVE_MAX       <- 4;
// ── 幽灵自爆虫 (追加在 ELITE_NAMES 末尾, 索引 = len()-1) ──
// 基于 asw_boomer, 与泰坦自爆虫的区别:
//   1) 无碰撞体积 (PASSABLE): 玩家子弹/近战 trace 命中不到, 但它自己仍能踢人+自爆
//      (踢人 trace 攻击方固定 PROJECTILE 组, 自爆走 RadiusDamage, 都不看自身碰撞组)
//   2) 伤害全原版: 不进 g_eliteIdx (脚踢不吃 200), 不进 g_boomers (不自作主张补 36 炮弹),
//      血量/体型不动, sk_asw_boomer_melee_damage 4~6 / bomb_damage 55 全部保持引擎原值
//   3) 半透明紫色: kRenderTransColor(1) 纯色覆盖, 绕开 boomer 材质无 $color2 的乘色问题
//   4) 自爆条件原版: 进入 200 距离 -> 蓄气 3 秒 -> 自伤致死 -> 喷 1~8 只原版炮弹
GHOST_BOOMER_TYPE     <- ELITE_NAMES.len() - 1;
GHOST_BOOMER_RENDER   <- 1;       // kRenderTransColor (const.h:306) 纯色半透明覆盖
GHOST_BOOMER_COLOR    <- "170 80 255";  // 紫色 RGB
GHOST_BOOMER_ALPHA    <- 110;     // 半透明 (0~255)
GHOST_BOOMER_DAMAGE   <- 20.0;    // 死亡瞬间脚本直伤 (用户决定保留, 少量保底)
GHOST_BOOMER_RADIUS   <- 240.0;   // 直伤半径 (对齐原版 blob radius)
GHOST_BOOMER_BLOB_RADIUS <- 96.0;  // 死亡点附近的炮弹归属判定半径 (owner 句柄失效时的兜底)

// 变异: 只做"不可被击中 + 半透明紫色", 其余全部引擎原版
function MutateGhostBoomer(a)
{
	if (a == null || !a.IsValid())
	{
		return;
	}
	// 不写 g_eliteIdx / g_boomers / g_eliteDamageMul: 保持原版伤害与原版自爆
	// 但要登记到 g_ghostBoomers: 其炮弹爆炸对穿动力护甲队员仍要造成伤害
	g_ghostBoomers[a.entindex()] <- { ent = a, pos = a.GetOrigin(), deadAt = 0.0, damageDone = false };
	// PASSABLE = 48 (ASW_COLLISION_GROUP_PASSABLE, asw_shareddefs.h:317): ShouldCollide 恒 false
	// (asw_gamerules.cpp:6002-6004) -> 玩家打不中; 它自己的攻击/自爆不受影响
	try { a.SetCollisionGroup(48); }
	catch (e) { try { NetProps.SetPropInt(a, "m_CollisionGroup", 48); } catch (e2) {} }
	// kRenderTransColor + 紫色 + 半透明
	try { NetProps.SetPropInt(a, "m_nRenderMode", GHOST_BOOMER_RENDER); } catch (e) {}
	try { EntFireByHandle(a, "Color", GHOST_BOOMER_COLOR, 0, a, a); } catch (e) {}
	try { EntFireByHandle(a, "Alpha", "" + GHOST_BOOMER_ALPHA, 0, a, a); } catch (e) {}
}

// 幽灵自爆虫死亡后: 登记它喷出的炮弹 (asw_boomer_blob), 供伤害钩子识别归属。
//
// 引擎路径 (asw_boomer.cpp:180-181):
//   Event_Killed -> SendBehaviorEvent(BEHAVIOR_EVENT_EXPLODE)
//   -> asw_ai_behavior_explode.cpp:353-420 DoExplosion -> Boomer_Blob_Create (最多 8 只)
//   每只炮弹 3 秒后爆炸 (引信 asw_boomer_blob_fuse, 挑战里改成 3),
//   asw_boomer_blob.cpp:315:
//     ASWGameRules()->RadiusDamage( CTakeDamageInfo(this, m_hFirer.Get(), m_flDamage, DMG_BLAST), ... )
//   m_flDamage = sk_asw_boomer_bomb_damage (55, asw_boomer.cpp:38) x 半径衰减 -> 实测 40+。
//   → 炮弹伤害**完全保持原版**, 脚本不改任何数值。
//
// 但"这颗炮弹是不是幽灵虫的"必须提前记: 炮弹爆炸时爆虫本体已被 UTIL_Remove,
//   m_hFirer 句柄失效 -> CTakeDamageInfo 把 attacker 兜底成 inflictor (炮弹自己,
//   takedamageinfo.cpp:40-48) -> 靠 attacker 认不出归属。
//   炮弹实体在爆炸瞬间还活着 -> 用它自己的 entindex 认领最可靠。
function GhostBoomerMarkBlobs(pos)
{
	local n = 0;
	local blob = null;
	while ((blob = Entities.FindByClassname(blob, "asw_boomer_blob")) != null)
	{
		local mine = false;
		try
		{
			// 最精确: 炮弹的 owner 就是爆虫本体 (asw_boomer_blob.cpp:270 SetOwnerEntity);
			// entity_killed 事件触发时本体还没被移除, owner 句柄仍有效。
			local ow = null;
			try { ow = blob.GetOwner(); } catch (eo) { ow = null; }
			if (ow != null && ow.IsValid())
			{
				mine = (ow.entindex() in g_ghostBoomers);
			}
			else if (pos != null)
			{
				// 兜底: owner 句柄已失效, 按"死亡点附近"判定
				mine = ((blob.GetOrigin() - pos).Length() <= GHOST_BOOMER_BLOB_RADIUS);
			}
		}
		catch (e) {}
		if (mine)
		{
			try { g_ghostBlobs[blob.entindex()] <- { t = Time() }; n = n + 1; } catch (e2) {}
		}
	}
	return n;
}

// 幽灵自爆虫死亡瞬间的脚本直伤 (GHOST_BOOMER_DAMAGE, 半径 240)。
// attacker 传爆虫本体: entity_killed 事件里它还没被 UTIL_Remove, 伤害钩子能把它认成
// 虫族来源 -> VIP 被炸倒时按"虫族击倒"记分 (扶起 +100, 见 FinishDamage)。
function ApplyGhostBoomerDamage(pos, attacker)
{
	local gm = null;
	while ((gm = Entities.FindByClassname(gm, "asw_marine")) != null)
	{
		if (gm == null || !gm.IsValid() || gm.GetHealth() <= 0) { continue; }
		try
		{
			if ((gm.GetOrigin() - pos).Length() <= GHOST_BOOMER_RADIUS)
			{
				gm.TakeDamage(GHOST_BOOMER_DAMAGE, 64, attacker);
			}
		}
		catch (eg) {}
	}
}
                       // 每波数量上限
// 炮浆虫的 4 个引擎全局 ConVar (均为 FCVAR_CHEAT, 只能整局下发, 同局所有炮浆虫一起变)
MORTAR_SPITSPEED      <- 600;                     // asw_mortarbug_spitspeed  (原版 350)
MORTAR_SHELL_FUSE     <- 1.5;                     // asw_mortarbug_shell_fuse (原版 3.0)
MORTAR_SPEEDBOOST     <- 1.3;                     // asw_mortarbug_speedboost (原版 1.0)
MORTAR_SHELL_GRAVITY  <- 1.6;                     // asw_mortarbug_shell_gravity (原版 0.8)
BOOMER_WAVE_MIN       <- 2;       // 自爆虫波数量下限 (炮弹太多会卡, 单独压低)
BOOMER_WAVE_MAX       <- 5;       // 自爆虫波数量上限
PARASITE_WAVE_MIN     <- 20;      // 寄生虫波单独放量下限 (原版 25 血好清, 走"虫潮"定位)
PARASITE_WAVE_MAX     <- 60;      // 寄生虫波单独放量上限
PARASITE_WAVE_CAP     <- 40;      // 寄生虫波数量硬上限: 人数倍率再高也不超过该值
                                 // (0.5x=10~30, 1.0x=20~40, 1.5x=30~40, 不刷出过多卡服)
HEAVY_WAVE_MIN        <- 2;       // 重甲虫波数量下限 (与泰坦自爆虫同为低量波: 5000 血 + 撞倒)
HEAVY_WAVE_MAX        <- 5;       // 重甲虫波数量上限
// 寄生爪虫: ASBI 的 drone_mutation_carrier 同款 (asw_drone_uber 背上挂 parasite 模型,
// 死亡时在原地放出一只真 asw_parasite)。下标必须与 ELITE_NAMES 里"寄生爪虫"的位置一致。
CARRIER_TYPE          <- 12;
CARRIER_WAVE_MIN      <- 3;       // 每波 3~6 只: 武斗虫底材, 每只死亡还额外放一只寄生虫
CARRIER_WAVE_MAX      <- 6;
CARRIER_PROP_MODEL    <- "models/aliens/parasite/parasite.mdl";
CARRIER_TINT          <- "250 103 5";   // 与 ASBI 相同: 橙色染色
CARRIER_ATTACHMENT    <- "blood_spray"; // 爪虫模型背上的挂点

// ── 按在场人数缩放刷怪数量 (观战 / 旁观等待者不计入) ──
// 人数口径 = CountPlayers(): 占 marine resource 席位或当前控制 marine 才算"正在游戏",
// 旁观等待者、bot 都不算 (见 CountPlayers 注释)。每波生成时实时读取,
// 中途有人加入 / 退出, 下一波立即按新人数生效。
SPAWN_SCALE_LOW_MAX_PLAYERS  <- 3;    // <= 3 人  -> 0.6 倍
SPAWN_SCALE_MID_MAX_PLAYERS  <- 6;    // 4~6 人   -> 1.0 倍
SPAWN_SCALE_LOW              <- 0.6;
SPAWN_SCALE_MID              <- 1.0;
SPAWN_SCALE_HIGH             <- 1.5;   // > 6 人  -> 1.5 倍
BOOMER_SCALE          <- 2.0;     // 自爆虫体型倍数
BOOMER_HP             <- 8000;    // 自定义精英自爆虫血量 (仅脚本 MutateElite 变异体, 不改原版 asw_boomer_health)
BOOMER_MELEE_DMG      <- 200.0;   // 精英自爆虫脚踢固定伤害 (原版 sk_asw_boomer_melee_damage 4~6)
                                  // 小炸弹爆炸伤害保持原版 55, 钩子里遇 DMG_BLAST 直接原样放过
BOOMER_EXTRA_BLOBS    <- 36;      // 自爆虫死亡时额外生成的炮弹数 (引擎最多 8 只, 8+36=44)
// 脚本补的炮弹要对齐引擎炮弹数值, 否则会走 CASW_Boomer_Blob::Spawn 的默认值 80 伤害 / 165 半径
// (asw_boomer_blob.cpp:71-72); 引擎走的是 Boomer_Blob_Create 传入的
// sk_asw_boomer_bomb_damage(默认 55) 与 keyvalue radius(240) (asw_boomer.cpp:317-318)
BOOMER_BLOB_DAMAGE    <- 55.0;    // 原版炮弹伤害
BOOMER_BLOB_RADIUS    <- 240.0;   // 原版炮弹爆炸半径

// ── 哨戒塔增强 (原 asrd_sentry_enhancer 复刻) ─────────────
// 伤害保持原版 (1.0): 机枪/喷火伤害放大走 OnTakeDamage 钩子倍率,
//          炮塔走 txt 下发 asw_sentry_top_cannon_dmg_override (原版默认 60)
// 弹药 x4: m_iMaxAmmo/m_iAmmo 网络属性直接写 (原版 机枪450/炮40, 见原插件 GetSentryMaxAmmo)
// 射速 x2: 炮口 m_fNextFireTime (datamap FIELD_TIME) 间隔压缩为 1/2
SENTRY_DMG_MULT       <- 1.0;     // 1.0 = 原版伤害 (用户要求取消 x2)
SENTRY_AMMO_MULT      <- 4;
SENTRY_RATE_MULT      <- 2.0;
SENTRY_MG_AMMO        <- 450;    // 机枪塔原版满弹药 (拾取箱 BulletsInGun 必须写满, 默认 1 会导致部署提示弹药耗尽)
SENTRY_CANNON_AMMO    <- 40;     // 炮塔原版满弹药
// 部署/拆卸加速 (引擎两个时长都是编译期常量, 没有对应 convar, 只能写网络属性绕过):
//   装配时长 #define SENTRY_ASSEMBLE_TIME 7.0f      (asw_sentry_base.cpp:307)
//   拆卸按住时长 #define ASW_USE_KEY_HOLD_SENTRY_TIME 2.0 (asw_player_shared.h:20)
SENTRY_FAST_ASSEMBLE      <- 0.999;  // 装配进度预置值, 按住 E 后第一拍即满
SENTRY_DISMANTLE_HOLD     <- 0.25;   // 按住超过该秒数才视为"要拆卸" (轻点仍为旋转炮塔)
SENTRY_DISMANTLE_BACKDATE <- 3.0;    // 把 m_flUseKeyDownTime 前推到 now-3.0, 一定超过 2.0 秒阈值
ZAP_RADIUS      <- 70.0;    // 电甲爪虫触电半径
ZAP_DAMAGE      <- 8.0;     // 每次触电伤害
ZAP_INTERVAL    <- 1.0;     // 同一只电甲虫的触电间隔

// ── 护甲 ────────────────────────────────────────────────
ARMOR_CLASS       <- "asw_weapon_normal_armor";
ARMOR_LAYERS      <- 3;    // 与 txt 的 rd_marine_passive_armor_layers_amount 必须一致 (引擎回层上限)
ARMOR_HIT_SCALE   <- 0.4;   // 有层时实受伤害倍率 (减伤 60%); 0 层实受 100%
ARMOR_SPEED_BONUS <- 1.3;
ARMOR_REGEN       <- 2.0;

// ── 武器/道具 (增强效果复刻原 SourceMod 插件, 见 challenges/asrd_points.txt convars 块) ──
// 伤害增强由引擎 ConVar 全局下发 (官方 traitors 挑战同款做法):
//   电锯 rd_chainsaw_dmg_base=600 (原插件掉落电锯 x10), 守望者 sk_plr_dmg_ar2=30 (原 x2),
//   导轨 rd_railgun_dmg_base=300 (挑战 txt 下发, 覆盖装备表 105), AVK36 asw_skill_accuracy_sniper_rifle_dmg_base=65,
//   黏弹 asw_skill_grenades_flechette_dmg_base=50 (原插件默认 50)
// 此处负责: 掉落武器染色标记 (引擎会周期性复位 m_clrRender, 故每拍重涂),
//           拾取时弹匣/备弹写满 (m_iClip1/m_iClip2/m_iPrimaryAmmoCount/m_iSecondaryAmmoCount),
//           增强电锯按住攻击键时锯片转速 x3 (原 asrd_chainsaw_turbo 的 m_flPlaybackRate 方案)
WEAPON_ENH <- {
	asw_weapon_chainsaw     = { tint = [255, 0, 0],     clip1 = -1,   clip2 = -1,  ammo1 = -1,  ammo2 = -1  },   // 红色染色 (本挑战增强标记色)
	asw_weapon_ar2          = { tint = [0, 200, 255],   clip1 = 200,  clip2 = 10,  ammo1 = 200, ammo2 = 10  },   // 青色染色; 弹匣 200 + 备弹 200 = 共 2 个弹匣
	asw_weapon_flechette    = { tint = null,            clip1 = 60,   clip2 = -1,  ammo1 = 60,  ammo2 = -1  },
	asw_weapon_railgun      = { tint = null,            clip1 = 36,   clip2 = -1,  ammo1 = 36,  ammo2 = -1  },
	asw_weapon_sniper_rifle = { tint = null,            clip1 = 12,   clip2 = -1,  ammo1 = 12,  ammo2 = -1  }   // 弹匣 12 发 + 备弹 12 = 共 2 个弹匣 (sk_max_asw_sniper 12)
};
CHAINSAW_TURBO_MULT <- 3.0;   // 增强电锯按住攻击键时的锯片转速倍率 (原插件 sm_asrd_chainsaw_speed 默认 3.0)
RAILGUN_FIRE_INTERVAL <- 0.15; // 导轨步枪两次射击最小间隔 0.15 秒/发 (2026-11-20 由 0.2 调整)
AR2_BALL_DAMAGE      <- 10000.0; // 守望者下挂能量球 (prop_combine_ball) 单发伤害
COMBAT_RIFLE_SHOTGUN_PELLET_DMG <- 126.0; // 22A4-2 辅助霰弹: 活目标固定 126; 引擎原始 180, 门为 180x0.42=75.6
SNIPER_DOOR_BONUS   <- 3400.0; // AVK 开镜对门补伤: 引擎在门里扣掉 zoomed bonus, 这里补回
CHAINSAW_DAMAGE_MULT <- 5.0;  // 增强电锯伤害倍率 (2026-11-20 由 10 改为 5; 仅掉落标记电锯生效, 经伤害钩子)
MINE_FIRE_MULT <- 5.0;        // M478 感应式燃烧地雷火焰墙伤害倍率 (原版 x5)
DEVASTATOR_FIRE_INTERVAL <- 0.2; // HAS42 毁灭者原版射击间隔 (asw_equipment_list.cpp:386 m_flFireRate)
DEVASTATOR_FIRE_MULT <- 2.0;     // 毁灭者射速倍率 (2.0 = 原版两倍)
HEAVY_RIFLE_SECONDARY_INTERVAL <- 1.0; // 22A5 下挂冷却, 与 22A4-2 下挂霰弹一致 (引擎原为 0.5s)

// ── EC-02 眩晕手雷 (asw_weapon_stun_grenades -> asw_grenade_prifle) 清寄生 ──
STUN_CURE_RADIUS  <- 280.0;  // 读不到投射物 m_DmgRadius 时的回退半径 (引擎 grenades_radius_base 默认)
STUN_ARMOR_SECS   <- 6.0;    // 爆炸后队员"电甲式"防寄生时长 (与 asw_stun_grenade_time 6s 一致)
STUN_PARASITE_DMG <- 9999.0; // 电死寄生虫的伤害 (配合 DMG_SHOCK=256)

// ── V45 电力护甲 (asw_weapon_electrified_armor) 持续电击 + 50% 减伤 ──
// 引擎原版: 只有 PrimaryAttack 那一下调 ASWGameRules()->ShockNearbyAliens()
// (asw_weapon_electrified_armor.cpp:94; 实现 asw_gamerules.cpp:6922-6983:
//  半径 160, 每只虫 5 点 DMG_SHOCK + 闪电特效); 之后 12 秒里只剩
//  "被近战打时反弹 20" 和 "寄生虫不能寄生" 两个被动 (asw_marine.cpp:1560-1580 /
//  asw_parasite.cpp:667), 中途不再主动放电。
// 本挑战要的是"整个持续时间内都在主动电击": TickShockArmor 每 SHOCK_ARMOR_INTERVAL
// 秒把同款范围电击再放一次, 直到电甲到期。
//
// "真的按下了 V45" 怎么认: 看武器弹匣。PrimaryAttack 里 m_iClip1 -= 1 且把
// m_flNextPrimaryAttack 推后 4 秒 (asw_weapon_electrified_armor.cpp:114-120),
// 所以"弹匣比上一拍少"必然是一次真实使用, 不可能连发误判; 也不受别的写入者干扰
// (m_flElectrifiedArmorEndTime 还会被眩晕雷写过)。
// 只以弹匣消耗登记主动窗口, 不再使用字段阈值兜底。
SHOCK_ARMOR_RADIUS   <- 160.0;  // 电击半径 (与引擎 ShockNearbyAliens 一致)
SHOCK_ARMOR_DMG      <- 5.0;    // 每次电击伤害 (与引擎一致, 靠持续硬直压虫)
SHOCK_ARMOR_INTERVAL <- 0.5;    // 同一队员两次电击的间隔 (秒)
SHOCK_ARMOR_DMG_SCALE<- 0.5;    // 期间的伤害减免: 实受 50% (= 减免 50%)
SHOCK_ARMOR_DURATION <- 6.0;    // 主动电击/减伤窗口 (秒); txt 同步设 asw_electrified_armor_duration=6

// ── 夜视镜 (asw_weapon_night_vision) 强化 ──
// ① 时长 60 秒由 txt 的 asw_night_vision_duration=60 实现 (引擎默认 20)。
// ② 开启期间梦魇虫 / 潜猎虫的隐身对全队失效 (渲染是服务器端状态, 恢复渲染即全员可见);
//    关掉夜视镜 (或电量耗尽自动关) 后隐身立即恢复 —— 见 SetStalkerHidden。
//    是否"开启中"读 SendPropBool m_bVisionActive (asw_weapon_night_vision.cpp:26/33)。
// ③ 开启期间每 2 秒一次定点轰炸: 优先梦魇虫 / 潜猎虫, 否则随机一只虫。
//    爆炸视觉与范围沿用 FG-01 手雷 (asw_skill_grenades_radius 默认 280),
//    对虫族 300 伤害, 对玩家 / 陆战队员不造成任何伤害。
NV_BOMB_INTERVAL <- 2.0;    // 轰炸间隔 (秒) —— 每次只炸一发
NV_BOMB_RADIUS   <- 280.0;  // 爆炸半径 (FG-01 手雷默认 grenades_radius_base)
NV_BOMB_DMG      <- 300.0;  // 对虫族伤害 (对玩家免伤)
NV_BOMB_RANGE    <- 800.0;  // 只炸夜视玩家这个距离内的虫 (不再全图)
NV_BOMB_NEAR     <- 320.0;  // 该距离内不看朝向, 一律算"较近"
NV_BOMB_COS      <- 0.42;   // 视野锥半角约 65 度 (水平点积 >= 该值算在视野内)

// ── K80 单兵防御武器 (asw_weapon_pdw) 射速 ──
// 装备表 flFireRate=0.035s 编译在 server.dll (asw_equipment_list.cpp:284);
// dll 字符串表里 PDW 只有 rd_pdw_dmg_base, 没有射速 convar (不像复仇者有 rd_vindicator_fire_rate),
// 武器脚本 asw_weapon_pdw.txt 也不读 fire_rate -> 要改射速只能由 VScript 干预 m_flNextPrimaryAttack。
// 现在按需求「射速与原版一致」: PDW_FIRE_MULT 设 1.0, TickPdwFireRate 直接返回, 完全不碰引擎。
// 想恢复 x2 射速只改这个常量即可 (机制保留, 见 TickPdwFireRate)。
PDW_FIRE_INTERVAL <- 0.035;   // 装备表原版射击间隔 (秒)
PDW_FIRE_MULT     <- 1.0;     // 射速倍率 (1.0 = 原版; 2 = 间隔减半)

// ── X-33 威力增强器 (asw_weapon_buff_grenade) 伤害增益 ──
// 引擎原版: CASW_Marine_Resource::OnFired_ScaleDamage 在开火时把子弹伤害乘
// rd_damage_buff_scale (asw_marine_resource.cpp:145 默认 2.0, 用在 :460)。
// 本挑战为了压住狙击"穿透 +1" hack 的副作用, 把该 convar 设成 1.0, 于是改在
// 伤害钩子里复刻: 站在 asw_buffgrenade_projectile 的 AOE 半径内 = 增益生效
// (引擎每 DoAOEDelay 秒给范围内队员 AddDamageBuff(≈1.2 秒), 离场立刻
//  RemoveDamageBuff, 见 asw_buffgrenade_projectile.cpp:93/113/131)。
// 只放大 DMG_BULLET (1<<1 = 2), 与原版只作用于 FireBullets 一致, 爆炸/近战不吃。
// 【已停用】X-33 的伤害增益回归引擎: 挑战 txt 里 rd_damage_buff_scale 已设为 3.0,
// OnFired_ScaleDamage 在 PrimaryAttack 里就会乘上去。下面两个常量 + TickX33Buff()
// 只作为历史实现留档, Update() 已不再调用, 不会再参与伤害计算 (避免二次翻倍)。
X33_DAMAGE_MULT <- 2.0;
X33_AOE_RADIUS  <- 120.0;

// ── Laidback Potato 弹药机制 (移植自 challenge_laidback_potato__inc_vars.nut) ──
// 弹匣永远补满的武器 (照搬 Potato 的 infWeapon, 去掉 sniper_rifle 与 minigun; 加特林按需求恢复为子弹不消耗, 重新列入本表)
// AVK-36 保留本挑战自己的 12 发弹匣 + 12 发备弹设定 (共 2 个弹匣), 不走无限弹匣)
PO_INF_WEAPON <- {
	asw_weapon_rifle = 1, asw_weapon_vindicator = 1, asw_weapon_prifle = 1,
	asw_weapon_50calmg = 1, asw_weapon_autogun = 1, asw_weapon_deagle = 1,
	asw_weapon_pdw = 1, asw_weapon_ricochet = 1, asw_weapon_tesla_gun = 1,
	asw_weapon_medrifle = 1, asw_weapon_heavy_rifle = 1, asw_weapon_combat_rifle = 1,
	asw_weapon_pistol = 1
};
// 慢速回填: 数值 = 补满一次弹匣需要的秒数 (每发间隔 = 0.1 + 数值 / 总备弹)
PO_REGEN_INTERVAL <- {
	asw_weapon_mines = 125, asw_weapon_electrified_armor = 148, asw_weapon_freeze_grenades = 70,
	asw_weapon_grenades = 75, asw_weapon_laser_mines = 60, asw_weapon_tesla_trap = 40,
	asw_weapon_hornet_barrage = 40, asw_weapon_smart_bomb = 60,
	asw_weapon_heal_grenade = 60, asw_weapon_gas_grenades = 125,
	asw_weapon_stim = 130, asw_weapon_buff_grenade = 105, asw_weapon_devastator = 10,
	asw_weapon_pistol = 20, asw_weapon_grenade_launcher = 50, asw_weapon_shotgun = 30,
	asw_weapon_medical_satchel = 30, asw_weapon_medkit = 30, asw_weapon_jump_jet = 100,
	asw_weapon_blink = 50, asw_weapon_fire_extinguisher = 25, asw_weapon_flechette = 50,
	asw_weapon_mining_laser = 2, asw_weapon_flashlight = 0, asw_weapon_night_vision = 0,
	asw_weapon_bait = 100, asw_weapon_flares = 100
};
// 单弹匣武器的弹匣上限覆盖 (照搬 Potato 的 ammoCount)
PO_AMMO_COUNT <- {
	asw_weapon_mines = 3, asw_weapon_electrified_armor = 3, asw_weapon_freeze_grenades = 7,
	asw_weapon_stun_grenades = 7,
	asw_weapon_grenades = 5, asw_weapon_laser_mines = 3, asw_weapon_tesla_trap = 10,
	asw_weapon_hornet_barrage = 4, asw_weapon_smart_bomb = 2,
	asw_weapon_medkit = 5, asw_weapon_heal_grenade = 6,
	asw_weapon_gas_grenades = 3, asw_weapon_stim = 3, asw_weapon_buff_grenade = 3,
	asw_weapon_medical_satchel = 30, asw_weapon_sentry = 2105, asw_weapon_devastator = 150,
	asw_weapon_pistol = 300, asw_weapon_flamer = 200, asw_weapon_grenade_launcher = 6,
	asw_weapon_shotgun = 32, asw_weapon_mining_laser = 33, asw_weapon_fire_extinguisher = 140,
	// 加特林: 弹匣上限 250 弹匣单位。它与 S23A 共用 asw_ammo_count_autogun(250),
	// 且每发子弹只消耗 0.5 弹匣单位 (asw_weapon_minigun.cpp:223-233 半子弹机制),
	// 所以视觉弹数 = 250 x 2 = 500 发。
	asw_weapon_minigun = 250,
	// AVK-36: 总弹药 24 / 弹匣 12 = 2 个弹匣, 低于 PO_NOCLIP_PENALTY(4) 会触发单弹匣惩罚
	// 把弹匣压到 ceil(12 * (1 - 0.55/2)) = 9 发; 这里显式固定 12, 保证"12 发弹匣 x 2 个"。
	asw_weapon_sniper_rifle = 12
};
// 副弹匣 (下挂榴弹/手雷) 回填间隔与上限 (照搬 Potato 的 regenInterval2 / undCount)
PO_REGEN_INTERVAL2 <- {
	// asw_weapon_rifle 是 22A3-1 下挂榴弹: 原 Potato 值 8 秒/发, 本挑战改为 16 秒/发 (x2)
	asw_weapon_rifle = 16, asw_weapon_prifle = 9, asw_weapon_vindicator = 9,
	asw_weapon_combat_rifle = 5, asw_weapon_heavy_rifle = 5
};
PO_UND_COUNT <- {
	asw_weapon_rifle = 5, asw_weapon_prifle = 5, asw_weapon_vindicator = 6,
	asw_weapon_combat_rifle = 5, asw_weapon_heavy_rifle = 5
};
// 开火后多久才开始回填 (照搬 Potato 的 regenDelay; 表内没有的武器默认 5 秒)
PO_REGEN_DELAY <- {
	asw_weapon_mines = 0, asw_weapon_electrified_armor = 0, asw_weapon_freeze_grenades = 0, asw_weapon_stun_grenades = 0,
	asw_weapon_grenades = 0, asw_weapon_laser_mines = 0, asw_weapon_tesla_trap = 0,
	asw_weapon_hornet_barrage = 0, asw_weapon_smart_bomb = 0,
	asw_weapon_heal_grenade = 0, asw_weapon_gas_grenades = 0,
	asw_weapon_stim = 0, asw_weapon_buff_grenade = 0, asw_weapon_medkit = 0,
	asw_weapon_medical_satchel = 0, asw_weapon_jump_jet = 0, asw_weapon_blink = 0,
	asw_weapon_flashlight = 0, asw_weapon_bait = 0, asw_weapon_night_vision = 0,
	asw_weapon_flares = 0,
	asw_weapon_minigun = 8      // 加特林: 停火 8 秒后开始回填
};
PO_DEFAULT_REGEN_DELAY <- 5.0;   // 表外武器 (枪械类) 开火后 5 秒延迟
PO_REFILL_TICK         <- 0.1;    // 回填检查间隔 (秒)
PO_SINGLE_CLIP_PENALTY <- 0.55;   // 单弹匣武器弹匣容量惩罚
PO_NOCLIP_PENALTY      <- 4;      // 弹匣数低于该值时套用上面的惩罚
// 精确"每发恢复秒数"覆盖。表里的 PO_REGEN_INTERVAL 是"补满整匣的总秒数",
// 每发间隔 = 总秒数 / maxAmmo, 弹匣容量一变间隔就漂; 这几件装备要求固定的每发秒数,
// 所以在这里写死 (FG-01 手雷 15 秒/颗、MTD6 智能炸弹 30 秒/个、线圈与蜂窝各 15 秒/个、
// 冰冻手雷与 EC-02 眩晕手雷各 15 秒/颗)。
PO_REGEN_PERSHOT <- {
	asw_weapon_tesla_trap     = 15.0,
	asw_weapon_freeze_grenades = 15.0,   // 冰冻手雷: 15 秒/颗
	asw_weapon_stun_grenades   = 15.0,   // EC-02 眩晕手雷: 15 秒/颗
	asw_weapon_hornet_barrage = 15.0,
	asw_weapon_grenades      = 15.0,   // FG-01 手雷: 15 秒/颗 (与 PO_REGEN_INTERVAL 的 75 = 15x5 同口径)
	asw_weapon_smart_bomb    = 30.0,   // MTD6 智能炸弹: 30 秒/个 (与 PO_REGEN_INTERVAL 的 60 = 30x2 同口径)
	asw_weapon_laser_mines   = 20.0,   // ML30 激光式跳雷: 20 秒/颗, 3 颗满匣 = 60 秒补满
	asw_weapon_electrified_armor = 30.0,  // V45 电力护甲: 30 秒/个 (原 PO_REGEN_INTERVAL 148 / 4 = 37 秒/个)
	// 加特林: 实际每发间隔 = PO_REFILL_TICK(0.1) + 本值 = 0.12 秒, 每次 +1 弹匣单位(= 视觉 2 发)
	// => 250 单位(视觉 500 发) x 0.12 秒 = 30 秒补满
	asw_weapon_minigun = 0.02
};

// ── IAF 电磁哨戒线圈 / ML30 激光式跳雷 ──────────────────────────
// rd_tesla_trap_dmg (asw_tesla_trap.cpp:89) 与 rd_laser_mine_dmg (asw_laser_mine.cpp:31)
// 都只有 FCVAR_CHEAT、没有 FCVAR_REPLICATED, 挑战 txt 里写入后在实机上不生效
// (线圈实测仍是默认 5, 跳雷仍是默认 100)。所以两个都在脚本里兜底:
//   · 线圈的 m_flDamage / m_flRadius 是 SendProp (IMPLEMENT_SERVERCLASS_ST 里
//     SendPropFloat), NetProps 可写 -> 每 0.5 秒钳一次;
//   · 跳雷的 m_flDamage 是 datamap 字段 (BEGIN_DATADESC 里 DEFINE_FIELD), 脚本改不到,
//     只能在伤害钩子里按起爆者类名放大 (见 OnTakeDamage_Alive_Any)。
TESLA_DMG            <- 60.0;    // 每次放电伤害 (原版 5)
TESLA_RADIUS         <- 400.0;   // 作用半径, 原版 m_flRadius 200 的两倍
TESLA_TICK           <- 0.5;     // 钳制间隔 (秒)
LASER_MINE_DMG_MULT  <- 60.0;    // 跳雷兜底倍率: 默认 100 -> 6000 (convar 由 EnsureLaserMineConvars 下发, 此处兜底)
// 全场跳雷数量闸门: 布置跳雷时引擎会往一个全局 CUtlVector 追加记录, 记录到 8 条后
// 再次扩容会踩坏内存 (2026-11-15 两次转储都停在 tier0+0x18EDC), 场上雷越多越容易触发。
// 场上总数到 LASER_MINE_FIELD_MAX 就不再允许部署 (再放一颗就是 13, 越过阈值)。
LASER_MINE_FIELD_MAX  <- 12;     // 场上跳雷数量上限
LASER_MINE_GATE_MSG_CN <- "由于游戏缺陷，跳雷数量过多会导致崩溃，暂时无法部署";
LASER_MINE_GATE_MSG_EN <- "Too many laser mines on the field; deployment is temporarily disabled to prevent a crash.";
g_lmFieldCount <- 0;     // 场上 asw_laser_mine 数量 (每 0.1 秒统计一次)
g_lmGateAt     <- 0.0;   // 上次闸门提示时刻 (3 秒节流)
// 贴附在门/道具上的跳雷会被引擎注册进全局实体监听者列表 (asw_laser_mine.cpp:329-333),
// 该列表第 9 条扩容会踩坏内存崩服; 脚本拦不住注册, 只能下一拍立刻回收 (Kill 会触发移除监听者)
LASER_MINE_STICK_MSG_CN <- "跳雷贴在门或道具上会导致游戏崩溃, 已自动回收并返还弹药, 请扔在地面上";
LASER_MINE_STICK_MSG_EN <- "Laser mines attached to props/doors can crash the game; mine removed and ammo refunded. Please deploy on the ground.";
g_lmStickAt <- 0.0;      // 上次贴附回收提示时刻 (3 秒节流)
g_teslaAt            <- 0.0;     // 下次钳制时刻

// #buy 4 购买列表 (3 把)。AVK-36 神射手步枪、导轨步枪已由 rd_weapons_regular_allowed 解禁为
// 常规可携带武器, 不再花积分购买; 自动空投 AUTO_DROPS 仍保留它们 (增强属性表 WEAPON_ENH 同源)。
WEAPONS      <- ["asw_weapon_chainsaw", "asw_weapon_ar2", "asw_weapon_flechette"];
WEAPON_NAMES <- ["增强型电锯", "守望者脉冲步枪", "增强型黏弹发射器"];
WEAPON_NAMES_EN <- ["Enhanced Chainsaw", "Warden Pulse Rifle", "Enhanced Flechette Launcher"];

// 自动空投 (与原积分插件当前候选一致; 电锯不启用高速旋转)
AUTO_DROPS <- [
	{ cls = "asw_weapon_chainsaw",       name = "增强型电锯",          name_en = "Enhanced Chainsaw" },
	{ cls = "asw_weapon_ar2",            name = "守望者脉冲步枪",      name_en = "Warden Pulse Rifle" },
	{ cls = "asw_weapon_railgun",        name = "导轨步枪",            name_en = "Railgun" },
	{ cls = "asw_weapon_sniper_rifle",   name = "AVK-36 神射手步枪",   name_en = "AVK-36 Marksman Rifle" },
	{ cls = "asw_weapon_flechette",      name = "增强型黏弹发射器",    name_en = "Enhanced Flechette Launcher" },
	{ cls = "asw_weapon_jump_jet",       name = "喷气背包",            name_en = "Jetpack" }
];

// ── HUD (纯服务端实现, 玩家本机不需要装任何文件) ────────────────
// rd_hud_vscript 的 client_vscript 只是文件名: 客户端在 OnDataChanged 里
// 用 filesystem->ReadFile("scripts/vscripts/<name>", "GAME", ...) 从**玩家本机**加载,
// 服务器 VPK 不会推给客户端。所以这里只能用游戏本体自带的通用脚本:
//   rd_hudscript_text.nut      文本, '|' 分段, 每段 5 int(r,g,b,a,字体) + 2 float(x,y 比例)
//   rd_hudscript_rectangle.nut 背景, SetInt(62, 数量), 每个 4 int + 4 float(比例)
// 两者 SetInt(63,1) + SetEntity(0, marine) => 只画给正在控制该陆战队的玩家。
// 硬限制: m_szDataString 256 字节; int 数组 0..63 且 63 被过滤位占用
//         => 最多 12 段文本 (5*11+4=59), 拼接总长 <= 250 字节。
HUD_MAX_LINES  <- 12;
HUD_MAX_BYTES  <- 250;
HUD_LINE_BYTES <- 48;
HUD_FONT       <- 10;      // Fonts_t[10] = DefaultMedium
HUD_TEXT_X     <- 0.025;
HUD_TEXT_Y0    <- 0.153;   // = 0.045 + 4*0.027, 整体下移 4 行以避开左上角原版任务信息
HUD_TEXT_DY    <- 0.027;
HUD_BG_X0      <- 0.015;
HUD_BG_Y0      <- 0.142;   // = 0.034 + 4*0.027, 背景框与文本同步下移
HUD_BG_X1      <- 0.235;

function HudLineNeed()
{
	return 2;   // [0] 文本 / [1] 背景矩形, 与护送人数无关, 不再整组重建
}

// 单行净化: '|' 会破坏官方脚本的分段, 换成 '/'; 过长的玩家名按字节截断
function HudSafeLine(s)
{
	local out = s;
	local p = out.find("|");
	while (p != null)
	{
		out = out.slice(0, p) + "/" + out.slice(p + 1);
		p = out.find("|");
	}
	if (out.len() > HUD_LINE_BYTES)
	{
		out = out.slice(0, HUD_LINE_BYTES - 3) + "...";
	}
	return out;
}

// ── 运行时状态 ──────────────────────────────────────────
g_points       <- POINTS_START;
g_huds         <- {};       // player entindex -> [文本, 背景] 两个 rd_hud_vscript
g_hudAt        <- 0.0;
g_powerAt      <- 0.0;
g_lastTick     <- 0.0;
g_nextAutoDrop <- 0.0;
g_nukeAt       <- 0.0;
g_nukeReadyAt  <- 0.0;
// 护送目标集合: marine 实体句柄 -> { player, name, downAt, usedDown, origMax }
// 人数: 单人 0 / 2~8 人 1 / 9 人及以上 2 (见 VipCount); 选人: 完全随机
g_escorts      <- {};
g_vipFxAt     <- {};        // VIP entindex -> 下次补发脚下标记的时刻
g_vipFxName   <- "";        // 当前脚下特效名（普通/爆发切换时更新）
g_escortDone   <- false;
g_failBroadcasted <- false;    // 失败播报去重: VIP 阵亡与引擎 mission_failed 都可能触发, 只播一次
g_escortPicked <- false;    // 是否已完成过开局点名 (true 后护送名单清空 = 补选场景, 补选人数同 VipCount 规则)
g_escortSolo   <- false;    // 单人模式: 场上只有 1 名玩家 -> 不启用护送, 也不播护送成败文案
g_vipBurstDone <- false;    // 保镖全灭后的 VIP 爆发是否已触发 (一次性)
g_powerWarrior <- null;     // 强化战士 marine (开局在非 VIP 队员中随机指定, 属性/特效同 VIP 爆发)
g_stimBoosted  <- {};       // 当前享受 2 倍移速的 marine 表 (entindex -> ent; 注射期间 = 全体存活队员)
// VIP 致死一击归属 (伤害钩子记录, TickEscort 检测到倒地时消费):
//   VIP marine entindex -> { t = 时刻, cause = "ff"|"alien"|"other", name = 肇事玩家名 }
//   只记"这一击会把血打到 <= 0"的一击, 防止先被队友蹭一下、再被虫打倒时误判归属
g_vipDownCause <- {};
// VIP "被虫族击倒" 的持久待结算标记 (marine entindex -> { t, name }):
//   伤害钩子记, 扶起时由 RewardVipRevive 消费。与上面那张表的区别:
//   g_vipDownCause 只活 4 秒 (判友伤扣分用), 这张要一直留到玩家真被扶起来。
g_vipAlienDown <- {};
g_escortFailAt <- -1.0;     // VIP 阵亡后延迟结算的触发时刻 (-1=无待结算失败)
g_pressureAt   <- 0.0;      // 下一次定向刷虫时刻
g_rushUntil    <- 0.0;      // 任务节点高频刷虫窗口到期时刻 (事件型; 0=无窗口)
g_slipAt       <- 0.0;      // 下一次 VIP 滑倒时刻 (2~5 分钟随机)
g_pressureWave <- 0;        // 已刷波数 (决定每波数量)
g_zappers      <- {};       // 电甲爪虫 entindex -> 下次触电时刻
g_flameElites  <- {};       // 烈焰爪虫 entindex -> { ent, lastPos, nextFireAt }
g_flameFires   <- {};       // 残留火 entindex -> { ent, expiresAt } (生成后严格 3 秒删除)
g_bigBuzzers   <- {};       // 大型蚊蜂 entindex -> true (伤害 x3 + 电击免疫)
g_buzzerCvarSet<- false;    // asw_buzzer_poison_duration 是否已下发 (一次性)
g_shieldEnd    <- {};       // marine entindex -> 护盾结束时刻
g_shieldReadyAt<- 0.0;      // 全队共享的护盾冷却截止时刻
g_camDist      <- -1;       // 已下发的相机距离 (-1=未下发)
g_eliteIdx     <- {};       // 已变异精英的 entindex -> true (防重复变异)
g_mortarCvarsSet <- false;  // 炮浆虫 4 个引擎 ConVar 是否已下发 (一次性)
g_eliteDamageMul <- {};     // 精英喷射虫/炮浆虫 entindex -> { ent, mult } (伤害倍率)
g_mutatePending<- 0;        // 本波待变异的精英数量 (引擎 horde 刷出后逐只变异)
g_mutateType   <- 0;        // 本波精英种类 (每波同一种, 波次轮换 6 种, 寄生虫也在其中)
g_trackers     <- {};       // 追踪虫 entindex -> true (攻击力 x2 + 打错人时纠偏仇恨, 见伤害钩子)
g_vipHunters   <- {};       // 强制追杀 VIP 的精英 entindex -> true (追踪虫 + 潜猎虫)
g_huntTarget   <- {};       // entindex -> 上次下令追击的要员句柄 (只在目标变化时重新下令)
g_trackersAt   <- 0.0;      // 追杀仇恨刷新节流
g_brawlers     <- {};       // 武斗虫 entindex -> 实体句柄 (伤害钩子按它放大近战伤害)
g_dormants    <- {};       // 休眠武斗虫 entindex -> { ent, awake, dmg, rageUntil, rageSeq }
g_heavies      <- {};       // 重甲虫 entindex -> 实体句柄 (命中玩家按概率撞倒)
g_antlions     <- {};       // 暗影蚁狮 entindex -> 实体句柄 (近战固定 50 / 移速 x2)
g_antlionReveal <- {};       // 暗影蚁狮 entindex -> 显形截止时刻 (0=隐身中)
g_fallbackSpeedAt <- 0.0;    // 兜底扫描的下次时刻 (C1 版)
g_harvesters   <- {};       // 收割者 entindex -> 实体句柄 (接触伤害/死亡爆崽)
g_harvCvarsSet <- false;    // 收割者全局 ConVar 是否已下发
g_antCvarsSet  <- false;    // 暗影蚁狮全局 ConVar 是否已下发
g_lmCvarsSet  <- false;    // 激光跳雷全局 ConVar 是否已下发 (一次性)
g_doorHp      <- {};       // 门血量缓存 (增强电锯对门补伤: entindex -> hp)
g_sniperClip  <- {};       // AVK 弹匣缓存 (开镜对门补伤检测开火: entindex -> clip1)
g_crShotgunClip <- {};    // 22A4-2 下挂霰弹弹匣缓存 (对门补伤检测: entindex -> clip2)
g_crShotgunPending <- 0.0; // 下挂霰弹开火后的补伤窗口截止时刻 (秒), 供 TickChainsawDoor 用
g_crShotgunOwner <- null;  // 最近一次下挂开火的陆战队 (补伤时作 attacker, 客户端才显示数字)
g_vinPending <- 0.0;       // M42 复仇者对门补伤窗口截止时刻 (秒)
g_vinOwner <- null;        // 最近一次复仇者开火的陆战队
g_harvKidNext  <- {};       // 收割者 entindex -> 下次手动产崽时刻
g_harvSpawnFail <- 0;       // 连续产崽失败次数 (达到阈值就回退引擎产仔)
g_harvSpawnLogged <- 0;     // 已打印的产崽诊断行数 (只打前几行)
g_harvManualOff <- false;   // 脚本直产已放弃, 交还引擎
g_harvKids     <- {};       // 收割者 entindex -> 已产崽句柄数组 (上限 40)
g_beaconDone   <- {};       // 信标投掷物 entindex -> 已处理 (避免重复部署传送)
g_beaconTarget <- {};       // 信标投掷物 entindex -> 目标点 (同步已落地的治疗圈 trigger)
g_knockCd      <- {};       // 玩家陆战队 entindex -> 下次允许被撞倒的时刻 (防围殴锁死)
g_brawlersAt   <- 0.0;      // 武斗虫 / 重甲虫实体表清理节流
g_stalkers     <- {};       // 潜猎虫 entindex -> { ent = 实体句柄, revealAt = 显形截止时刻 }
g_tintWpn      <- {};       // 需每拍重涂染色的实体 entindex -> {r,g,b} (增强武器)
g_sentryEnh    <- {};       // 哨戒塔底座 entindex -> true (弹药已 x4 增强)
g_sentryFire   <- {};       // 哨戒塔炮口 entindex -> 上次压缩后的 m_fNextFireTime (射速 x2 用)
g_sentryHit    <- {};       // 虫族 entindex -> 最后一击是否来自哨戒塔 (entity_killed 据此跳过计分)
SENTRY_POINTS_DEBUG <- false;  // 设 true: 服务器控制台打印被排除的哨戒塔击杀 (排错用)
g_boomers      <- {};       // 精英自爆虫 entindex -> true (死亡瞬间补生成 BOOMER_EXTRA_BLOBS 只炮弹)
g_ghostBoomers <- {};       // 幽灵自爆虫 entindex -> { ent, pos } (死亡检测 + 死亡直伤)
g_ghostBlobs   <- {};       // 幽灵自爆虫的炮弹 entindex -> { t } (伤害钩子认归属; 15 秒后清理)
g_boomerEnt    <- {};       // 精英自爆虫 entindex -> 实体句柄 (TickBoomerDeaths 兜底检测死亡)
g_boomerPos    <- {};       // 精英自爆虫 entindex -> 最后一个存活位置
// 守望者下挂能量球 (prop_combine_ball) 击杀待结算:
//   victim entindex -> { t = 命中时刻, owner = 开火方 (marine/player) }
// 为什么需要: 能量球撞虫走的是**物理碰撞溶解伤害**, attacker 被设成球自己
// (basecombatcharacter.cpp:3185 `CTakeDamageInfo dmgInfo(pOther, pOther, ...)`,
//  只有 HasPhysicsAttacker() 返回玩家时才改成玩家, 陆战队员是 NPC 所以不改),
// 于是 entity_killed 里 attacker = prop_combine_ball, 不是开火者, 积分就丢了。
// 故在伤害钩子看到球打虫族时先记一笔真实归属, entity_killed 里兑现
// (只做兜底, 不重复计分)。
g_ballCredit   <- {};
BALL_CREDIT_TTL <- 6.0;     // 待结算记录有效期 (秒), 超时作废防误记
g_paraPending  <- 0;        // 待替换的寄生虫数量 (引擎 horde 刷出普通虫后逐只 Kill 原位换成寄生虫)
g_paraExpireAt <- 0.0;      // 寄生虫替换超时 (超时清零防卡 pending)
g_boomerPending<- 0;        // 待替换成自爆虫的数量 (引擎 horde 刷出普通虫后逐只 Kill 原位换成 asw_boomer)
g_boomerExpireAt<- 0.0;     // 自爆虫替换超时
g_redPending   <- 0;        // 待替换成红巨爪虫的数量 (需新建实体才能关掉 flinchable, 见 TickMutate)
g_redExpireAt  <- 0.0;      // 红巨爪虫替换超时
g_lastMutateType<- -1;      // 上一波精英种类 (随机时避免连续重复)
g_sleepers     <- {};       // 梦魇虫 entindex -> { ent, awake, dmg, nextInvisAt, invisUntil, invisible }
g_sleeperMinions <- {};     // 梦魇幼虫 entindex -> ent (召唤出的小虫, 只用于伤害钳制与存活上限统计)
g_sleeperAt    <- 0.0;      // 下次刷新时刻 (独立计时, 与精英波无关)
g_bgmOn        <- false;    // BGM 轨道是否在跑 (场上有活着的梦魇虫)
g_bgmCleaned   <- false;    // 本局是否已做过"跨局 BGM 清场" (脚本重建后自动为 false)
g_bgmSong      <- "";       // 当前曲子的音频路径 (空串 = 正处于两首之间的间隔)
g_bgmAmb       <- null;     // 当前发声的 ambient_generic 实体 (换曲/停止时 StopSound + Kill)
g_bgmEndAt     <- 0.0;      // 当前这首该切掉的时刻
g_bgmPlayAt    <- 0.0;      // 该起播的时刻
g_bgmLastIdx   <- -1;       // 上一首索引 (随机时避免连续重复同一首)
g_bgmHasSrc    <- false;    // 上一帧是否存在 BGM 音源 (用于判定“音源刚出现”的拐点)
g_bgmNoSrcAt   <- 0.0;      // 音源全部消失的时刻 (0 = 当前有音源)
g_balls        <- {};       // 能量球 prop_combine_ball entindex -> 上一拍位置 (爆炸时给门补足伤害)
g_rockets      <- {};       // 黏弹火箭 asw_rocket entindex -> 上一拍位置
g_railClip     <- {};       // 导轨步枪 entindex -> 上一拍弹匣数 (检测开火)
g_railFireAt   <- {};       // 导轨步枪 entindex -> 上次开火时刻
g_pdwFireAt    <- {};       // K80 entindex -> 上次开火时刻 (射速 x2 钳制用)
g_devClip      <- {};       // 毁灭者 entindex -> 上一拍弹匣数 (检测开火)
g_devFireAt    <- {};       // 毁灭者 entindex -> 上次开火时刻 (射速 x2 钳制用)
g_hrClip2      <- {};       // 22A5 重型步枪 entindex -> 上一拍副弹匣数 (检测下挂使用)
g_stunGrenades <- {};       // EC-02 眩晕手雷 asw_grenade_prifle entindex -> { pos, radius } (爆炸检测)
g_armorHinted  <- {};       // 已提示过护甲功能的 marine entindex -> true
g_regenAccum   <- {};       // 护甲回血浮点累积: marine entindex -> float (攒够 1 点再加)
g_armorMissing <- {};       // 护甲击前"已损失层数"缓存: marine entindex -> m_iLayersMissing (0..ARMOR_LAYERS)
                            // 引擎先扣层再触发脚本钩子 (asw_marine.cpp:1996 -> 1655), 钩子读到的
                            // m_iLayersMissing 已扣过, 故用上一拍缓存的击前值判定: pre<ARMOR_LAYERS = 还有层。
g_nukeText     <- null;     // 核弹倒计时 game_text 实体 (全员可见红字)
g_nukeEtaShown <- -1;       // 已显示的倒计时秒数 (避免重复刷新)
// Laidback Potato 弹药回填状态
g_poNext       <- {};       // weapon entindex -> 下次回填时刻 (弹匣)
g_poLast       <- {};       // weapon entindex -> 上次看到的弹匣数
g_poNext2      <- {};       // weapon entindex -> 下次回填时刻 (副弹匣)
g_poLast2      <- {};       // weapon entindex -> 上次看到的副弹匣数
g_poAt         <- 0.0;      // 回填节流时刻
// V45 电力护甲 "真激活" 登记: marine entindex -> 结束时刻 (见 TickShockArmor)
// 不用 m_flElectrifiedArmorEndTime 直接判, 因为眩晕雷也会写该字段
g_shockArmor   <- {};
g_shockArmorW  <- {};       // marine entindex -> 触发的那把 V45 武器 entindex (校验记录归属)
g_shockArmorAt <- 0.0;      // 下次放电时刻
g_shockClip    <- {};       // V45 武器 entindex -> 上一拍弹匣数 (识别"按下使用")
// 夜视镜强化状态
g_nvPrevOn     <- false;    // 上一拍的"全队夜视开启"状态 (用于状态翻转时重刷隐身渲染)
g_nvBombAt     <- 0.0;      // 下次轰炸时刻
// X-33 伤害增益生效中的队员: marine entindex -> 失效时刻 (见 TickX33Buff)
g_x33Until     <- {};
g_sniperBuff   <- {};       // 被 TickSniperPenetration 续过 m_flDamageBuffEndTime 的队员
                            // (X-33 判定必须排除他们, 否则 AVK 白吃 2 倍子弹伤害)

// ============================================================
//  入口: 挑战脚本加载时执行
//  注意: ConVar 统一由 resource/challenges/asrd_points.txt 下发 (官方机制),
//        此处顶层只保留无风险语句, 其余初始化推迟到首次 Update
// ============================================================
g_errShown <- {};   // 子系统名 -> true (同一错误只打印一次)
g_booted   <- false;
g_bootAt   <- 0.0;      // 开局玩法广播/购买说明的生成时刻 (0=已完成)

// ── 任务结束清理 ──────────────────────────────────────────
// 挑战脚本绑定在 asw_challenge_thinker 上, 换图时该实体销毁、脚本作用域重建
// (asw_gamerules_vscript.cpp:1297-1350), 引擎没有 shutdown 回调。
// mission_success / mission_failed 在换图前触发 (asw_gamerules.cpp:4781/4797),
// 是可靠的清理时机: 任务结束后停掉主循环并清掉自定义实体, 不再每帧操作实体。
g_finished <- false;    // true = 任务已结束, Update 不再创建或操作任何实体
g_objHelp  <- null;     // 购买说明 asw_objective_dummy 实体句柄 (原先是局部变量, 无法清理)

printl("[要员护送] 脚本加载成功, 等待主循环启动...");

// 子系统保护执行: 单个子系统报错不影响其他功能, 且同名错误只打印一次
function Guard(name, fn)
{
	try { fn(); }
	catch (e)
	{
		if (!(name in g_errShown))
		{
			g_errShown[name] <- true;
			printl("[要员护送] 错误@" + name + ": " + e);
		}
	}
}

// 同一处异常只打印一次 (Guard 的行内版本, 给参数不同的 Tick 用)
function ErrOnce(name, e)
{
	if (!(name in g_errShown))
	{
		g_errShown[name] <- true;
		printl("[要员护送] 错误@" + name + ": " + e);
	}
}

// ============================================================
//  任务结束清理 (换图前调用, 避免自定义实体与失效句柄跨图残留)
//  mission_success / mission_failed 是唯一早于 Host_Changelevel 的回调时机
// ============================================================
function CleanupOnMissionEnd()
{
	// 1) 每名玩家的 HUD: 文本 + 背景两个 rd_hud_vscript (均用游戏本体自带脚本)
	foreach (idx, huds in g_huds)
	{
		if (huds == null)
		{
			continue;
		}
		foreach (h in huds)
		{
			if (h != null && h.IsValid())
			{
				try { DoEntFire("!self", "Kill", "", 0, null, h); } catch (e) {}
			}
		}
	}
	g_huds = {};

	// 2) 核弹倒计时 game_text
	NukeKillText();

	// 3) 任务详情里的购买说明 asw_objective_dummy
	if (g_objHelp != null)
	{
		if (g_objHelp.IsValid())
		{
			try { DoEntFire("!self", "Kill", "", 0, null, g_objHelp); } catch (e) {}
		}
		g_objHelp = null;
	}

	// 4) 清空持有实体句柄 / 实体索引的全局表, 不让失效引用随作用域一起销毁
	//    (其中 g_escorts 的 key、g_boomerEnt 的 value 是实体句柄)
	g_escorts     = {};
	g_vipDownCause = {};
	g_vipAlienDown = {};
	g_boomerEnt   = {};
	g_boomerPos   = {};
	g_boomers     = {};
	g_ghostBoomers = {};
	g_ghostBlobs   = {};
	g_trackers    = {};
	g_vipHunters  = {};
	g_huntTarget  = {};
	g_brawlers    = {};
	g_dormants    = {};
	g_heavies     = {};
	g_antlions    = {};
	g_antlionReveal = {};
	g_harvesters  = {};
	g_harvCvarsSet = false;
	g_antCvarsSet = false;
	g_lmCvarsSet = false;
	g_doorHp     = {};
	g_sniperClip = {};
	g_crShotgunClip = {};
	g_crShotgunPending = 0.0;
	g_crShotgunOwner = null;
	g_vinPending = 0.0;
	g_vinOwner = null;
	g_harvKidNext = {};
	g_harvSpawnFail = 0;
	g_harvSpawnLogged = 0;
	g_harvManualOff = false;
	g_harvKids    = {};
	g_beaconDone  = {};
	g_beaconTarget = {};
	g_knockCd     = {};
	g_x33Until    = {};
	g_stalkers    = {};
	g_zappers     = {};
	foreach (idx, rec in g_flameFires)
	{
		if (rec.ent != null && rec.ent.IsValid())
		{
			try { EntFireByHandle(rec.ent, "Kill", "", 0, null, null); } catch (e) {}
		}
	}
	g_flameFires  = {};
	g_flameElites = {};
	g_bigBuzzers  = {};
	g_shieldEnd   = {};
	g_tintWpn     = {};
	g_sentryEnh   = {};
	g_sentryFire  = {};
	g_sentryHit   = {};
	g_balls       = {};
	g_rockets     = {};
	g_railClip    = {};
	g_railFireAt  = {};
	g_pdwFireAt   = {};
	g_devClip     = {};
	g_devFireAt   = {};
	g_hrClip2     = {};
	g_stunGrenades = {};
	g_vipBurstDone = false;
	g_stimBoosted  = {};
	g_sleepers     = {};
	g_sleeperMinions = {};
	g_sleeperAt    = 0.0;
	SleeperBgmStopAll();
	// VIP 脚下标记是跟随实体的粒子, 任务结束按名字停掉, 不等换图
	foreach (idx, t in g_vipFxAt)
	{
		local h = EntIndexToHScript(idx);
		if (h != null && h.IsValid()) { StopVipFx(h); }
	}
	g_vipFxAt = {};
	g_vipFxName = "";
	g_bgmCleaned = false;   // 同图重试时, 下一局首帧再清一次音轨
	g_bgmHasSrc = false;
	g_armorHinted = {};
	g_regenAccum  = {};
	g_armorMissing = {};
	g_poNext      = {};
	g_poLast      = {};
	g_poNext2     = {};
	g_poLast2     = {};
	g_eliteIdx    = {};

	g_bootAt     = 0.0;
	g_pressureAt = 0.0;
	g_rushUntil  = 0.0;
	g_slipAt     = 0.0;
	g_nukeAt     = 0.0;
	printl("[要员护送] 任务结束: 自定义实体已清理, 主循环已停止, 等待换图");
}

function FinishMission()
{
	if (g_finished)
	{
		return;   // 幂等: 成功与失败事件可能都来
	}
	g_finished = true;
	CleanupOnMissionEnd();
}

// 任务正常完成: 播报胜利 + 走统一收尾流程 (与 VIP 阵亡的 FailEscort 对称)
// 引擎 MissionComplete(true) 里先 fire mission_success 再切 debrief, 故在此广播
function SucceedMission()
{
	if (g_finished)
	{
		return;
	}
	g_escortDone = true;
	// 单人模式不算护送任务, 不播护送成败文案
	if (!g_escortSolo)
	{
		BroadcastBN("护送成功！VIP安全抵达，干得漂亮！", "Escort complete! VIP extracted safely, well done!");
	}
	FinishMission();
}

// 换图会重建脚本作用域 (g_finished 初始即 false);
// 同一张图重试时由此恢复主循环与护送判定, 避免清理后玩法失效
function OnMissionStart()
{
	g_finished     = false;
	g_escortDone   = false;
	g_failBroadcasted = false;
	g_failByVip = false;
	g_escortPicked = false;
	g_escortSolo   = !ESCORT_ENABLED;   // 无 VIP 版恒为 true: 走通用胜负文案, 刷虫不再等点名
	g_escorts      = {};
	g_powerWarrior = null;
	g_vipDownCause = {};
	g_vipAlienDown = {};
	g_beaconDone  = {};
	g_beaconTarget = {};
	g_booted       = false;   // 重新走一次开局广播 + 重建购买说明 (ResetPowerLevels 幂等)
	g_hintNext     = 0.0;      // 小贴士重新计时
	g_hintLastIdx  = -1;

	// ── RNG6: 一次性随机散布 + 概率封路 (新一局重新生成) ──
	try { SpawnPathBlocks(mapName); } catch (e) { printl("[RNG6] pathblocks: " + e); }
	try { Rng6ScatterAll(); } catch (e) { printl("[RNG6] scatter: " + e); }
	RNG6_nextMini  = Time() + RandomInt(20, 45);
	RNG6_nextDrone = Time() + RandomInt(2, 5);

	// 无 VIP 版没有 PickEscort 给第一波精英上弦, 这里自己设定 10~15 秒的初始延迟
	if (!ESCORT_ENABLED)
	{
		g_pressureAt = Time() + RandomFloat(PRESSURE_MIN_INTERVAL, PRESSURE_MAX_INTERVAL);
	}
}

// ============================================================
// ── 游戏小贴士: 任务进行中每 20 秒随机全服广播一条 (双语) ──
HINT_INTERVAL <- 20.0;   // 两条提示的间隔 (秒), 也是开局第一条的延迟
g_hintNext    <- 0.0;    // 下次广播时刻 (0 = 未初始化, 首个 Update 定为 now+间隔)
g_hintLastIdx <- -1;     // 上一条编号 (避免连续重复同一条)

HINTS <- [
	["EC-02 眩晕手雷能解除寄生感染，并短暂防寄生", "EC-02 stun grenades cure infestation and block it briefly"],
	["夜视仪能看见隐身虫族", "Night vision reveals cloaked aliens"],
	["夜视仪开启期间会自动轰炸视野内的目标", "Night vision also auto-bombards targets in your view"],
	// [核弹暂时禁用] 小贴士已移除
	["输入 #buy 查看全部支援武器与道具", "Type #buy to see all support weapons and gear"],
	["输入 #1 花积分提升全队等级", "Type #1 to spend points on team upgrades"],
	["使用神射手步枪可有效对付重型虫族", "The AVK-36 Marksman Rifle is effective against heavy aliens"],
	["夜视镜轰炸效果优先针对隐身虫族和精英怪", "Night vision bombardment prioritizes cloaked aliens and elites"],
	["守望者步枪下挂可对付超重型虫族，但也可能对友军造成致命一击", "The pulse rifle underbarrel energy ball stops super-heavy aliens, but can be lethal to friendlies"],
	["喜欢近战？带上拳套和增强型电锯", "Prefer melee? Bring the power fists and the enhanced chainsaw"],
	// [核弹暂时禁用] 小贴士已移除
	["强化等级可提升移速、视野、近战、血量", "Upgrade levels boost speed, camera distance, melee damage and max health"],
	["使用肾上腺素短暂提升移速", "Adrenaline briefly boosts movement speed for the whole team"],
	["医疗信标已增强，可有效治愈大范围友军", "The heal beacon is enhanced and heals friendlies over a large area"],
	["蜂窝和智能炸弹每枚伤害 300", "Hornet Barrage and Smart Bomb rockets deal 300 damage each"],
	["L3a 重型护甲 3 层，消耗 1 层减伤 60%，8 秒后恢复", "L3a heavy armor has 3 layers; losing one cuts damage by 60%, and it regenerates after 8 seconds"],
	["穿戴 L3a 动力护甲可提升移速和回血速度", "Wearing L3a powered armor boosts movement speed and health regeneration"],
	["梦魇虫受到 500 点伤害后会开始攻击玩家", "The nightmare alien starts attacking players after taking 500 damage"],
	["梦魇虫和潜猎虫具备隐身能力，携带夜视镜以应对", "Nightmare aliens and stalkers can turn invisible; carry night vision to counter them"],
	["被泰坦自爆虫踹一脚会变得不幸！", "Getting kicked by a Titan Boomer will ruin your day!"],
	["完整挑战指南：https://juejin.cn/spost/7707116602840924223", "Full challenge guide: https://juejin.cn/spost/7707116602840924223"],
	// 第三项是权重 (默认 1): 这条要 2 倍出现概率
	["挑战指南：http://47.108.217.196/idea/1185", "Challenge guide: http://47.108.217.196/idea/1185", 2]
];

function TickHints(now)
{
	if (g_hintNext <= 0.0)
	{
		g_hintNext = now + HINT_INTERVAL;   // 首条 = 开局后一个间隔
		return;
	}
	if (now < g_hintNext)
	{
		return;
	}
	g_hintNext = now + HINT_INTERVAL;
	// 按权重抽: 数组第三项是权重, 没写的默认 1 (当前"挑战指南"链接权重 2)
	local total = 0;
	foreach (h in HINTS)
	{
		total += (h.len() > 2) ? h[2] : 1;
	}
	local pick = RandomInt(0, total - 1);
	local idx = 0;
	local acc = 0;
	for (local i = 0; i < HINTS.len(); i++)
	{
		acc += (HINTS[i].len() > 2) ? HINTS[i][2] : 1;
		if (pick < acc)
		{
			idx = i;
			break;
		}
	}
	if (idx == g_hintLastIdx)
	{
		idx = (idx + 1) % HINTS.len();      // 与上一条相同则顺移一位
	}
	g_hintLastIdx = idx;
	BroadcastBN("小贴士：" + HINTS[idx][0], "Tip: " + HINTS[idx][1]);
}
//  主循环 (返回下一次调用间隔, 秒)
// ============================================================
function Update()
{
	// 任务已结束: 不再创建或操作任何实体, 直到换图时作用域重建
	// (否则 mission 结束到 Host_Changelevel 之间仍会每帧重建 HUD / 刷虫 / 生成物品)
	if (g_finished)
	{
		return 0.001;
	}

	local now = Time();

	// 开局 5 秒后: 广播玩法说明 + 生成任务详情里的购买说明 (一次性)
	if (!g_booted)
	{
		g_booted = true;
		g_bootAt = now + 5.0;
		Guard("resetpower", ResetPowerLevels);
	}
	if (g_bootAt > 0 && now >= g_bootAt)
	{
		g_bootAt = 0.0;
		Guard("objhelp", SpawnBuyHelpObjectives);
	}

	// 每一个 Tick 都单独 try/catch: VScript 里一处未捕获异常会中断整个 think,
	// 排在它后面的子系统整帧都不执行。之前 V45 电甲 / 动力护甲免疫寄生 / X-33
	// "全部失效"就是这么来的 —— 前面某个 Tick 抛错, 后面的全被拖死, 而且控制台
	// 不给任何提示。现在每个子系统独立, 出错只会打印一行 [要员护送] 错误@名字,
	// 其余功能照常。
	Guard("huds", EnsureHuds);
	try { UpdateHud(now); } catch (e) { ErrOnce("hud", e); }
	// 弹药系统排在前面: 它只负责补弹匣, 不依赖其它子系统
	try { TickPotatoAmmo(now); } catch (e) { ErrOnce("potatoammo", e); }
	// 收割者精英的引擎全局 ConVar (产崽上限/间隔、崽血量/伤害): 一次性下发
	try { EnsureHarvesterConvars(); } catch (e) { ErrOnce("harvcvars", e); }
	// 暗影蚁狮的冲撞/近战伤害与撞倒力度: 一次性下发
	try { EnsureAntlionConvars(); } catch (e) { ErrOnce("antcvars", e); }
	// 大型蚊蜂: 玩家被毒雾影响的时长 0.6 -> 1.0 (一次性下发)
	try { EnsureBuzzerConvars(); } catch (e) { ErrOnce("buzzercvar", e); }
	// 精英炮浆虫: 弹速/引信/移速/重力 4 个引擎全局 ConVar (一次性下发)
	try { EnsureMortarConvars(); } catch (e) { ErrOnce("mortarcvar", e); }
	// 激光跳雷: 单发 6000; 爆炸半径保持原版 256 (rd_laser_mine_dmg/_dmg_radius 无 REPLICATED, 靠脚本下发)
	try { EnsureLaserMineConvars(); } catch (e) { ErrOnce("lmcvar", e); }
	try { TickPower(now); } catch (e) { ErrOnce("power", e); }
	Guard("stimspeed", TickStimSpeed);
	try { TickArmor(now); } catch (e) { ErrOnce("armor", e); }
	try { TickShockArmor(now); } catch (e) { ErrOnce("shockarmor", e); }
	try { TickHealBeacon(now); } catch (e) { ErrOnce("healbeacon", e); }
	try { TickBeaconDeploy(now); } catch (e) { ErrOnce("beacondeploy", e); }
	try { TickLandmines(now); } catch (e) { ErrOnce("landmines", e); }
	try { TickCrabBugHealth(now); } catch (e) { ErrOnce("crabbughp", e); }
	try { TickNuke(now); } catch (e) { ErrOnce("nuke", e); }
	try { TickNukeEta(now); } catch (e) { ErrOnce("nukeeta", e); }
	try { TickEnhancedWeapons(now); } catch (e) { ErrOnce("enhweapons", e); }
	Guard("chainsawdoor", TickChainsawDoor);
	try { TickRailgun(now); } catch (e) { ErrOnce("railgun", e); }
	try { TickPdwFireRate(now); } catch (e) { ErrOnce("pdwfire", e); }
	try { TickDevastatorFireRate(now); } catch (e) { ErrOnce("devfire", e); }
	try { TickHeavyRifleSecondary(now); } catch (e) { ErrOnce("hrsecondary", e); }
	try { TickAutoDrop(now); } catch (e) { ErrOnce("autodrop", e); }
	try { TickShield(now); } catch (e) { ErrOnce("shield", e); }
	Guard("vipburst", TickVipBurst);
	try { TickEscort(now); } catch (e) { ErrOnce("escort", e); }
	try { TickVipFx(now); } catch (e) { ErrOnce("vipfx", e); }
	try { TickEscortFail(now); } catch (e) { ErrOnce("escortfail", e); }
	try { TickVipSlip(now); } catch (e) { ErrOnce("vipslip", e); }
	Guard("downed", TickDownedRule);
	try { TickPressure(now); } catch (e) { ErrOnce("pressure", e); }
	try { Rng6TickMiniHordes(now); } catch (e) { ErrOnce("rng6mini", e); }
	try { TickFallbackSpeed(now); } catch (e) { ErrOnce("fallbackspeed", e); }
	try { TickAsbiNormalSpeed(now); } catch (e) { ErrOnce("asbispeed", e); }
	// 寄生爪虫: 爪虫死了就在挂件位置放出一只真寄生虫
	try { TickCarriers(); } catch (e) { ErrOnce("carriers", e); }
	try { TickSuperHarvester(now); } catch (e) { ErrOnce("superharv", e); }
	try { TickSleeperSpawn(now); } catch (e) { ErrOnce("sleeperspawn", e); }
	try { TickSleepers(now); } catch (e) { ErrOnce("sleepers", e); }
	try { TickDormantBrawlers(now); } catch (e) { ErrOnce("dormants", e); }
	try { TickSharedBgm(now); } catch (e) { ErrOnce("sharedbgm", e); }
	try { TickSleeperBgm(now); } catch (e) { ErrOnce("sleeperbgm", e); }
	Guard("mutate", TickMutate);
	Guard("boomerdeath", TickBoomerDeaths);
	Guard("sentry", TickSentry);
	Guard("sentrybuild", TickSentryFastBuild);
	Guard("sentrydismantle", TickSentryFastDismantle);
	Guard("doorball", TickDoorBall);
	Guard("stungrenade", TickStunGrenade);
	try { TickTrackers(now); } catch (e) { ErrOnce("trackers", e); }
	try { TickMeleeTables(now); } catch (e) { ErrOnce("meleetables", e); }
	try { TickShadowAntlion(now); } catch (e) { ErrOnce("shadowantlion", e); }
	try { TickStalkers(now); } catch (e) { ErrOnce("stalkers", e); }
	try { TickNightVision(now); } catch (e) { ErrOnce("nightvision", e); }
	try { TickZappers(now); } catch (e) { ErrOnce("zappers", e); }
	try { TickFlameElites(now); } catch (e) { ErrOnce("flameelites", e); }
	try { TickHints(now); } catch (e) { ErrOnce("hints", e); }

	g_lastTick = now;
	return 0.001;   // 远小于 tick 间隔 (0.0303s), 保证每 tick 都执行:
	               // 引擎帧序是 think(本 Update) 先于武器 ItemPostFrame, 每 tick 预钳
	               // m_flNextPrimaryAttack 才能拦住引擎每 tick 的开火检查
	               // (asw_weapon_shared.cpp:447 检查 next<=curtime, 491 行按住时重置 next=curtime)
	               // 其余子系统 (HUD/刷虫/染色等) 均有各自的时间节流, 不受此频率影响
}

// ============================================================
//  HUD
// ============================================================
function EnsureHuds()
{
	local hPlayer = null;
	while ((hPlayer = Entities.FindByClassname(hPlayer, "player")) != null)
	{
		local idx = hPlayer.entindex();
		local huds = (idx in g_huds) ? g_huds[idx] : null;
		local ok = (huds != null && huds.len() == HudLineNeed());
		if (ok)
		{
			foreach (h in huds)
			{
				if (h == null || !h.IsValid())
				{
					ok = false;
					break;
				}
			}
		}
		if (ok)
		{
			continue;
		}
		// 有旧实体残留则清掉, 整组重建
		if (huds != null)
		{
			foreach (h in huds)
			{
				if (h != null && h.IsValid())
				{
					DoEntFire("!self", "Kill", "", 0, null, h);
				}
			}
		}
		huds = [];
		local hMarine = GetMarineOfPlayer(hPlayer);

		// [0] 文本: 游戏本体自带通用脚本, 每个客户端都有
		local hText = Entities.CreateByClassname("rd_hud_vscript");
		if (hText != null)
		{
			hText.__KeyValueFromString("client_vscript", "rd_hudscript_text.nut");
			hText.Spawn();
			hText.Activate();
			hText.SetInt(63, 1);   // 只画给 entity(0) 对应的陆战队
			if (hMarine != null) { hText.SetEntity(0, hMarine); }
			huds.append(hText);
		}

		// [1] 半透明黑底: 同样是游戏本体自带脚本
		local hBg = Entities.CreateByClassname("rd_hud_vscript");
		if (hBg != null)
		{
			hBg.__KeyValueFromString("client_vscript", "rd_hudscript_rectangle.nut");
			hBg.Spawn();
			hBg.Activate();
			hBg.SetInt(63, 1);
			hBg.SetInt(62, 1);     // 画 1 个矩形
			hBg.SetInt(0, 0);
			hBg.SetInt(1, 0);
			hBg.SetInt(2, 0);
			hBg.SetInt(3, 120);
			hBg.SetFloat(0, HUD_BG_X0);
			hBg.SetFloat(1, HUD_BG_Y0);
			hBg.SetFloat(2, HUD_BG_X1);
			hBg.SetFloat(3, HUD_BG_Y0 + HUD_TEXT_DY);
			if (hMarine != null) { hBg.SetEntity(0, hMarine); }
			huds.append(hBg);
		}
		g_huds[idx] <- huds;
	}
}

function UpdateHud(now)
{
	if (now < g_hudAt)
	{
		return;
	}
	g_hudAt = now + 0.5;

	// 护送行对所有玩家相同 (每位 VIP 独占一行)
	local escortLines = [];
	foreach (hVip, e in g_escorts)
	{
		local seg = e.name;
		if (hVip != null && hVip.IsValid())
		{
			if (e.downAt > 0)
			{
				seg = e.name + " 倒地血量" + hVip.GetHealth();
			}
			else
			{
				local eMaxHp = hVip.GetMaxHealth();
				if (eMaxHp > 0)
				{
					seg = e.name + " 血量" + ((hVip.GetHealth() * 100) / eMaxHp) + "%";
				}
			}
		}
		escortLines.append("护送  " + seg);
	}

	local hPlayer = null;
	while ((hPlayer = Entities.FindByClassname(hPlayer, "player")) != null)
	{
		local idx = hPlayer.entindex();
		if (!(idx in g_huds)) { continue; }
		local huds = g_huds[idx];
		if (huds.len() < 2) { continue; }
		local hText = huds[0];
		local hBg = huds[1];
		if (hText == null || !hText.IsValid()) { continue; }

		// 每次刷新都重绑当前陆战队: 倒地/换人/复活后 HUD 会跟着回来
		local hMarine = GetMarineOfPlayer(hPlayer);
		if (hMarine != null)
		{
			hText.SetEntity(0, hMarine);
			if (hBg != null && hBg.IsValid()) { hBg.SetEntity(0, hMarine); }
		}

		local lines = [];
		lines.append("积分  " + g_points);
		if (hMarine != null)
		{
			lines.append("强化  Lv." + GetPowerLevel(hMarine));
			local armor = FindArmor(hMarine);
			if (armor != null)
			{
				local missing = TryGetInt(armor, "m_iLayersMissing", 0);
				local left = ARMOR_LAYERS - missing;
				if (left < 0) { left = 0; }
				lines.append("护甲  " + left + "/" + ARMOR_LAYERS);
			}
		}
		foreach (el in escortLines) { lines.append(el); }
		if (hMarine != null)
		{
			local midx = hMarine.entindex();
			if (midx in g_shieldEnd)
			{
				local left = ((g_shieldEnd[midx].end - now) + 0.5).tointeger();
				if (left < 0) { left = 0; }
				lines.append("护盾  " + left + " 秒");
			}
		}

		// 拼成官方 text 脚本要的 '|' 单串, 严格守住 250 字节 / 12 段;
		// 段数超过 12 会写坏 int63 过滤位, 所以必须硬截断。
		local packed = "";
		local n = 0;
		foreach (line in lines)
		{
			if (n >= HUD_MAX_LINES) { break; }
			local safe = HudSafeLine(line);
			if (safe == "") { continue; }
			local piece = safe;
			if (n > 0) { piece = packed + "|" + safe; }
			if (piece.len() > HUD_MAX_BYTES) { continue; }
			packed = piece;
			n++;
		}
		hText.SetString(0, packed);

		for (local k = 0; k < n; k++)
		{
			hText.SetFloat(2 * k, HUD_TEXT_X);
			hText.SetFloat(2 * k + 1, HUD_TEXT_Y0 + k * HUD_TEXT_DY);
			hText.SetInt(5 * k, 255);
			hText.SetInt(5 * k + 1, 255);
			hText.SetInt(5 * k + 2, 170);
			hText.SetInt(5 * k + 3, 255);
			hText.SetInt(5 * k + 4, HUD_FONT);
		}

		// 背景高度随行数变化; 没有内容就不画
		if (hBg != null && hBg.IsValid())
		{
			if (n > 0)
			{
				hBg.SetInt(62, 1);
				hBg.SetFloat(3, HUD_BG_Y0 + n * HUD_TEXT_DY + 0.008);
			}
			else
			{
				hBg.SetInt(62, 0);
			}
		}
	}
}

// ============================================================
//  通用小工具
// ============================================================
function GetMarineOfPlayer(hPlayer)
{
	if (hPlayer == null || !hPlayer.IsValid())
	{
		return null;
	}
	local m = null;
	try { m = hPlayer.GetMarine(); } catch (e) { m = null; }
	if (m == null || !m.IsValid())
	{
		return null;
	}
	return m;
}

// 从"伤害来源"解析陆战队员: 子弹的 attacker 在不同路径下可能是 asw_marine / player,
// 个别情况下还会是武器本体 -> 三条路都试一遍, 任何一条命中即可。
// (X-33 的 2 倍伤害判定依赖它; 之前只认 GetMarine(), player 那条路一旦失败就整段失效)
function MarineOfPlayerSafe(hPlayer)
{
	if (hPlayer == null || !hPlayer.IsValid())
	{
		return null;
	}
	local m = null;
	try { m = hPlayer.GetMarine(); } catch (e) { m = null; }
	if (m != null && m.IsValid())
	{
		return m;
	}
	try { m = NetProps.GetPropEntity(hPlayer, "m_hMarine"); } catch (e) { m = null; }
	if (m != null && m.IsValid())
	{
		return m;
	}
	local scan = null;
	while ((scan = Entities.FindByClassname(scan, "asw_marine")) != null)
	{
		if (scan == null || !scan.IsValid())
		{
			continue;
		}
		local pc = null;
		try { pc = scan.GetCommander(); } catch (e) { pc = null; }
		if (pc == hPlayer)
		{
			return scan;
		}
	}
	return null;
}

function MarineOfAttacker(attacker, weapon)
{
	if (attacker != null && attacker.IsValid())
	{
		local cls = "";
		try { cls = attacker.GetClassname(); } catch (e) { cls = ""; }
		if (cls == "asw_marine")
		{
			return attacker;
		}
		if (cls == "player")
		{
			local m = MarineOfPlayerSafe(attacker);
			if (m != null)
			{
				return m;
			}
		}
	}
	if (weapon != null && weapon.IsValid())
	{
		local m2 = MarineOfWeapon(weapon);
		if (m2 != null)
		{
			return m2;
		}
	}
	return null;
}

function TrySetFloat(ent, prop, value)
{
	try { NetProps.SetPropFloat(ent, prop, value); } catch (e) {}
}

function TrySetModelScale(ent, scale)
{
	// 第二个参数是变化时长, 必须传 float (int 会让 VScript 绑定类型校验失败, 异常被吞后体型不变)
	try { ent.SetModelScale(scale, 0.0); }
	catch (e)
	{
		if (!("modelscale" in g_errShown))
		{
			g_errShown["modelscale"] <- true;
			printl("[要员护送] SetModelScale 失败: " + e);
		}
	}
}

function TrySetInt(ent, prop, value)
{
	try { NetProps.SetPropInt(ent, prop, value); } catch (e) {}
}

function TryGetInt(ent, prop, def)
{
	local v = def;
	try { v = NetProps.GetPropInt(ent, prop); } catch (e) { v = def; }
	return v;
}

function TryGetEntity(ent, prop)
{
	local v = null;
	try { v = NetProps.GetPropEntity(ent, prop); } catch (e) { v = null; }
	return v;
}

function Reply(hPlayer, msg)
{
	ClientPrint(hPlayer, 3, TextColor(120, 220, 255) + msg);
}

function Broadcast(msg)
{
	ClientPrint(null, 3, TextColor(255, 210, 90) + msg);
}

// ── 双语消息 ──────────────────────────────────────────────
// 所有面向玩家的提示统一走这两个包装: 中文原样, 后接一个空格, 紧跟英文。
// 英文传 "" 时只显示中文 (用于纯动态拼接、无对应译文的场合)。
function ReplyBN(hPlayer, cn, en)
{
	Reply(hPlayer, (en == null || en == "") ? cn : (cn + " " + en));
}

function BroadcastBN(cn, en)
{
	Broadcast((en == null || en == "") ? cn : (cn + " " + en));
}

function Pay(cost, hPlayer)
{
	if (g_points < cost)
	{
		ReplyBN(hPlayer, "积分不足：需要 " + cost + " 分，当前 " + g_points + " 分",
			"Not enough points: need " + cost + ", have " + g_points);
		return false;
	}
	g_points -= cost;
	return true;
}

function JoinStrings(arr, sep)
{
	local s = "";
	for (local i = 0; i < arr.len(); i++)
	{
		if (i > 0)
		{
			s += sep;
		}
		s += arr[i];
	}
	return s;
}

function Tokenize(str)
{
	local out = [];
	local cur = "";
	for (local i = 0; i < str.len(); i++)
	{
		local c = str.slice(i, i + 1);
		if (c == " " || c == "\t")
		{
			if (cur != "")
			{
				out.append(cur);
				cur = "";
			}
		}
		else
		{
			cur += c;
		}
	}
	if (cur != "")
	{
		out.append(cur);
	}
	return out;
}

function GetActivePlayers()
{
	local list = [];
	local hPlayer = null;
	while ((hPlayer = Entities.FindByClassname(hPlayer, "player")) != null)
	{
		if (GetMarineOfPlayer(hPlayer) != null)
		{
			list.append(hPlayer);
		}
	}
	return list;
}

// ============================================================
//  强化等级 (原 asrd_marine_power)
//    等级存在玩家(或 marine)的脚本作用域里, 换 marine 后仍保留
// ============================================================
function GetPowerHolder(hMarine)
{
	local p = null;
	try { p = hMarine.GetCommander(); } catch (e) { p = null; }
	if (p != null && p.IsValid() && p.GetClassname() == "player")
	{
		return p;
	}
	return hMarine;
}

// 重开任务必须把强化等级清零。
// 引擎的"即时重开" (asw_instant_restart 默认 1, asw_gamerules.cpp:1676) 不会重载地图,
// 只销毁地图实体再重新解析 (asw_gamerules.cpp:3241-3291), 而 "player" 在保留名单里
// (asw_gamerules.cpp:1715 AddKeepEntity("player")), 玩家实体与其脚本作用域不会重建,
// 于是 asrdPowerLevel 会残留下上一局的等级。挑战脚本本身随 asw_challenge_thinker
// 重建而重新执行 (asw_gamerules.cpp:10178-10194), 故在脚本首帧统一清零。
function ResetPowerLevels()
{
	local p = null;
	while ((p = Entities.FindByClassname(p, "player")) != null)
	{
		if (p == null || !p.IsValid())
		{
			continue;
		}
		p.ValidateScriptScope();
		p.GetScriptScope().asrdPowerLevel <- 0;
	}
}

function GetPowerLevel(hMarine)
{
	if (hMarine == null || !hMarine.IsValid())
	{
		return 0;
	}
	local holder = GetPowerHolder(hMarine);
	holder.ValidateScriptScope();
	local ss = holder.GetScriptScope();
	if (!("asrdPowerLevel" in ss))
	{
		ss.asrdPowerLevel <- 0;
	}
	return ss.asrdPowerLevel;
}

function SetPowerLevel(hMarine, lvl)
{
	local holder = GetPowerHolder(hMarine);
	holder.ValidateScriptScope();
	holder.GetScriptScope().asrdPowerLevel <- lvl;
}

// 该 marine 已经应用到的强化等级 (存 marine 自身作用域)
// 血量走"增量"而不是"基准血量 + 25 x 等级"重算: 后者的基准缓存一旦被重置
// (GetCommander 在 player / marine 之间切换时 holder 变了), 就会把已经强化过的
// 血量当成新基准, 导致高级时血量暴涨 (例如 4->5 级一次加了 250)
function GetAppliedLvl(hMarine)
{
	hMarine.ValidateScriptScope();
	local ss = hMarine.GetScriptScope();
	if (!("asrdAppliedLvl" in ss))
	{
		ss.asrdAppliedLvl <- 0;
	}
	return ss.asrdAppliedLvl;
}

function ApplyPower(hMarine)
{
	if (hMarine == null || !hMarine.IsValid())
	{
		return;
	}
	if (IsEscort(hMarine))
	{
		return;
	}

	local lvl = GetPowerLevel(hMarine);
	local applied = GetAppliedLvl(hMarine);
	if (lvl > applied)
	{
		// 每级只加 POWER_HP_STEP (10) 点, 4->5 级同样只加 10
		local add = POWER_HP_STEP * (lvl - applied);
		hMarine.SetMaxHealth(hMarine.GetMaxHealth() + add);
		hMarine.SetHealth(hMarine.GetHealth() + add);
		hMarine.GetScriptScope().asrdAppliedLvl <- lvl;
	}

	TrySetModelScale(hMarine, 1.0 + POWER_SCALE_STEP * lvl);

	local speed = 1.0 + POWER_SPEED_STEP * lvl;
	if (FindArmor(hMarine) != null && speed < ARMOR_SPEED_BONUS)
	{
		speed = ARMOR_SPEED_BONUS;
	}
	TrySetFloat(hMarine, "m_fSpeedScale", speed);
}

function TickPower(now)
{
	if (now < g_powerAt)
	{
		return;
	}
	g_powerAt = now + 1.0;

	local maxLvl = 0;
	local m = null;
	while ((m = Entities.FindByClassname(m, "asw_marine")) != null)
	{
		if (m == null || !m.IsValid())
		{
			continue;
		}
		if (m.GetHealth() <= 0)
		{
			continue;
		}

		local lvl = GetPowerLevel(m);
		if (lvl > maxLvl)
		{
			maxLvl = lvl;
		}
		if (IsEscort(m))
		{
			TrySetModelScale(m, 1.0);
			TrySetFloat(m, "m_fSpeedScale", g_vipBurstDone ? VIP_BURST_SPEED : VIP_SLOW_SPEED);
			continue;
		}
		if (lvl > 0)
		{
			// 每秒兜底: 新加入的队员 (applied=0) 或等级已提升但还没应用过血量
			ApplyPower(m);
		}

		// 强化战士: 移速恒为 VIP 爆发版 1.2, 不被强化等级/护甲覆盖
		if (m == g_powerWarrior)
		{
			TrySetFloat(m, "m_fSpeedScale", VIP_BURST_SPEED);
		}
	}

	// 视角高度: 全队共享等级
	// asw_cam_marine_dist 是全服唯一 convar, 无法按玩家区分
	local camDist = CAM_BASE + CAM_STEP * maxLvl;
	if (camDist != g_camDist)
	{
		g_camDist = camDist;
		Convars.SetValue("asw_cam_marine_dist", camDist);
	}
}

function BuyPower(hPlayer)
{
	local marines = [];
	local m = null;
	while ((m = Entities.FindByClassname(m, "asw_marine")) != null)
	{
		if (m == null || !m.IsValid())
		{
			continue;
		}
		if (m.GetHealth() <= 0)
		{
			continue;
		}
		local p = null;
		try { p = m.GetCommander(); } catch (e) { p = null; }
		if (p == null || !p.IsValid())
		{
			continue;
		}
		if (m in g_escorts)
		{
			continue;   // 护送目标不参与强化
		}
		marines.append(m);
	}

	if (marines.len() == 0)
	{
		ReplyBN(hPlayer, "当前没有存活的陆战队员", "No living marines right now");
		return;
	}

	local allMax = true;
	foreach (mm in marines)
	{
		if (GetPowerLevel(mm) < POWER_MAX_LEVEL)
		{
			allMax = false;
		}
	}
	if (allMax)
	{
		ReplyBN(hPlayer, "所有队员均已满级（Lv." + POWER_MAX_LEVEL + "），未扣除积分",
			"All marines are max level (Lv." + POWER_MAX_LEVEL + "), no points charged");
		return;
	}

	if (!Pay(COST_POWER, hPlayer))
	{
		return;
	}

	local upgraded = 0;
	foreach (mm in marines)
	{
		local lvl = GetPowerLevel(mm);
		if (lvl < POWER_MAX_LEVEL)
		{
			SetPowerLevel(mm, lvl + 1);
			ApplyPower(mm);
			upgraded++;
		}
	}
	BroadcastBN(hPlayer.GetPlayerName() + " 购买了全队强化，" + upgraded + " 名队员提升 1 级",
		hPlayer.GetPlayerName() + " bought a team upgrade: " + upgraded + " marine(s) gained 1 level");
}

// ============================================================
//  护甲 (原 asrd_armor: 引擎 ConVar 负责减伤, 这里补移速/回血/HUD)
// ============================================================
function FindArmor(hMarine)
{
	if (hMarine == null || !hMarine.IsValid())
	{
		return null;
	}
	local armor = null;
	while ((armor = Entities.FindByClassname(armor, ARMOR_CLASS)) != null)
	{
		local owner = TryGetEntity(armor, "m_hOwnerEntity");
		if (owner == hMarine)
		{
			return armor;
		}
	}
	return null;
}

function TickArmor(now)
{
	local dt = now - g_lastTick;
	if (dt <= 0)
	{
		return;
	}

	local armor = null;
	while ((armor = Entities.FindByClassname(armor, ARMOR_CLASS)) != null)
	{
		local owner = TryGetEntity(armor, "m_hOwnerEntity");
		if (owner == null || !owner.IsValid())
		{
			continue;
		}
		if (owner.GetClassname() != "asw_marine")
		{
			continue;
		}
		if (owner.GetHealth() <= 0)
		{
			continue;
		}

		// 穿上动力护甲时私聊提示功能 (每件护甲提示一次, 脱下再穿会重新提示)
		local midx = owner.entindex();
		if (!(midx in g_armorHinted))
		{
			g_armorHinted[midx] <- true;
			local pc = null;
			try { pc = owner.GetCommander(); } catch (e) { pc = null; }
			if (pc != null && pc.IsValid())
			{
				ReplyBN(pc, "动力护甲: 每层减伤 60% (层耗尽失效) | 免疫火/毒气 | 移速提升 | 防小爆虫",
					"Power Armor: each layer blocks 60% of one hit (gone once depleted) | immune to fire/gas | +move speed | blocks small boomer blobs");
			}
		}

		// 护甲满层时缓慢回血 (2 生命/秒, 浮点累积攒够 1 点再加, 与原插件一致;
		//  不能每拍取整后保底 +1, 否则每 tick 跑时会变成每秒 +33)
		local missing = TryGetInt(armor, "m_iLayersMissing", 0);
		// 同步击前层数缓存: 引擎的回层/扣层都反映在 m_iLayersMissing 上, 每拍刷新,
		// 供伤害钩子在"引擎已扣本击的层"后仍能判定击前是否还有层可挡。
		g_armorMissing[midx] <- missing;
		if (missing > 0)
		{
			continue;
		}
		// 倒地（濒死流血）状态禁止自动回血: ARMOR_REGEN = 2 生命/秒, 而引擎倒地流血
		// 默认才 7 血 / 5 秒（asw_health_regen.cpp:63 HealthDecreaseThink）; 不排除
		// 倒地者就会净回血、血量不降反升, 永远流不尽、不会阵亡。
		if (TryGetInt(owner, "m_bKnockedOut", 0) != 0)
		{
			continue;
		}
		local hp = owner.GetHealth();
		local maxHp = owner.GetMaxHealth();
		if (hp <= 0 || hp >= maxHp)
		{
			continue;
		}
		local acc = (midx in g_regenAccum) ? g_regenAccum[midx] : 0.0;
		acc += ARMOR_REGEN * dt;
		local gain = acc.tointeger();
		if (gain >= 1)
		{
			g_regenAccum[midx] <- acc - gain;
			local newHp = hp + gain;
			if (newHp > maxHp)
			{
				newHp = maxHp;
			}
			owner.SetHealth(newHp);
		}
		else
		{
			g_regenAccum[midx] <- acc;
		}
	}

	// 脱下护甲后清除提示标记 (再穿会重新提示)
	local am = null;
	while ((am = Entities.FindByClassname(am, "asw_marine")) != null)
	{
		if (am == null || !am.IsValid())
		{
			continue;
		}
		local aidx = am.entindex();
		if ((aidx in g_armorHinted) && FindArmor(am) == null)
		{
			delete g_armorHinted[aidx];
		}
	}
}

// ============================================================
//  EC-02 眩晕手雷: 爆炸范围清寄生 (复刻 V45 电力护甲激活后的效果)
// ============================================================
// 引擎: 眩晕手雷 = asw_weapon_stun_grenades, 投掷物 asw_grenade_prifle;
// Detonate() 先 RadiusDamage(1, DMG_SHOCK) 再 UTIL_Remove(this)
// (asw_grenade_prifle.cpp:55-122)。VScript 没有爆炸事件, 沿用 TickDoorBall
// 的"上一拍还在 / 这一拍消失 = 爆炸"套路追踪投射物。
// 半径取投射物 datamap 的 m_DmgRadius (netpropmanager.cpp:62 支持 datamap 回退),
// 读不到时退回引擎默认 280 (asw_marine_skills.cpp:265)。
// 效果 = V45 电甲: ① 范围内寄生虫立即电死 (含附着在范围内队员身上的);
// ② 已寄生队员 CureInfestation() + 写 0 m_fInfestedTime 立刻解除;
// ③ 给范围内队员续期 m_flElectrifiedArmorEndTime, 让寄生虫
//    CheckInfestTarget 直接拒绝寄生 (asw_parasite.cpp:667), 阻止后续感染。
function TickStunGrenade()
{
	local now = Time();
	local seen = {};
	local g = null;
	while ((g = Entities.FindByClassname(g, "asw_grenade_prifle")) != null)
	{
		if (g == null || !g.IsValid())
		{
			continue;
		}
		local idx = g.entindex();
		seen[idx] <- true;
		local radius = STUN_CURE_RADIUS;
		try
		{
			local r = NetProps.GetPropFloat(g, "m_DmgRadius");
			if (r > 0.0) { radius = r; }
		}
		catch (e) {}
		g_stunGrenades[idx] <- { pos = g.GetOrigin(), radius = radius };
	}
	foreach (idx, rec in g_stunGrenades)
	{
		if (idx in seen)
		{
			continue;
		}
		StunGrenadeCure(rec.pos, rec.radius, now);
		delete g_stunGrenades[idx];
	}
}

function StunGrenadeCure(pos, radius, now)
{
	if (pos == null || radius <= 0.0)
	{
		return;
	}
	// ① 寄生虫: 附着在队员身上时 GetOrigin() 是本地坐标, 改用宿主坐标判距离
	StunGrenadeKillClass(pos, radius, "asw_parasite");
	StunGrenadeKillClass(pos, radius, "asw_parasite_defanged");

	// ②③ 范围内队员: 立刻解寄生 + 短时防感染
	local m = null;
	while ((m = Entities.FindByClassname(m, "asw_marine")) != null)
	{
		if (m == null || !m.IsValid() || m.GetHealth() <= 0)
		{
			continue;
		}
		if ((m.GetOrigin() - pos).Length() > radius)
		{
			continue;
		}
		try { m.CureInfestation(); } catch (e) {}
		TrySetFloat(m, "m_fInfestedTime", 0.0);
		TrySetFloat(m, "m_flElectrifiedArmorEndTime", now + STUN_ARMOR_SECS);
	}
}

function StunGrenadeKillClass(pos, radius, cls)
{
	local p = null;
	while ((p = Entities.FindByClassname(p, cls)) != null)
	{
		if (p == null || !p.IsValid() || p.GetHealth() <= 0)
		{
			continue;
		}
		local holder = null;
		try { holder = p.GetMoveParent(); } catch (e) { holder = null; }
		local world = p.GetOrigin();
		if (holder != null && holder.IsValid())
		{
			world = holder.GetOrigin();
		}
		if ((world - pos).Length() > radius)
		{
			continue;
		}
		// 256 = DMG_SHOCK, 走正常死亡流程 (音效/击杀事件); 若被伤害钩子挡下再强制 Kill
		try { p.TakeDamage(STUN_PARASITE_DMG, 256, null); } catch (e) {}
		try
		{
			if (p.IsValid() && p.GetHealth() > 0)
			{
				DoEntFire("!self", "Kill", "", 0, null, p);
			}
		}
		catch (e) {}
	}
}


// ============================================================
//  V45 电力护甲: 持续电击 + 50% 减伤
// ============================================================
// 引擎原版只在 PrimaryAttack 那一瞬间调 ASWGameRules()->ShockNearbyAliens()
// (asw_weapon_electrified_armor.cpp:94 -> asw_gamerules.cpp:6922-6983:
//  半径 160, 命中的每只虫 5 点 DMG_SHOCK + 闪电特效), 之后 12 秒只剩被动。
// 这里按 SHOCK_ARMOR_INTERVAL 周期复刻同一套, 直到 m_flElectrifiedArmorEndTime 到期。
function IsAlienClassname(cls)
{
	if (cls == null)
	{
		return false;
	}
	foreach (c in NUKE_CLASSES)
	{
		if (c == cls)
		{
			return true;
		}
	}
	return false;
}

// 一次范围放电: 半径内所有虫族吃 SHOCK_ARMOR_DMG 点 DMG_SHOCK
// 单次最多处理 16 只, 避免虫海时一帧里做几千次粒子 dispatch
function ShockArmorZap(m)
{
	// 引擎只把"世界坐标中心"以 GetCenter 这个名字注册给 VScript (baseentity.cpp:2487),
	// 用 C++ 那边的长名字取中心点会每 0.5 秒抛一次运行时错误, 整段放电直接中断,
	// 表现就是"激活后再没有任何电击效果"。
	local org = m.GetCenter();
	local n = 0;
	local e = null;
	while ((e = Entities.FindInSphere(e, org, SHOCK_ARMOR_RADIUS)) != null)
	{
		if (n >= 16)
		{
			break;
		}
		if (e == null || !e.IsValid() || e == m)
		{
			continue;
		}
		if (e.GetHealth() <= 0)
		{
			continue;
		}
		if (!IsAlienClassname(e.GetClassname()))
		{
			continue;
		}
		n++;
		// 256 = DMG_SHOCK: 走正常受击流程, 自带电击硬直与 ASW_Tesla_Laser.Damage 音效
		// (asw_inhabitable_npc.cpp:273), 与引擎 ShockNearbyAliens 的 5 点口径一致
		try { e.TakeDamage(SHOCK_ARMOR_DMG, 256, m); } catch (err) {}
		// electrified_armor_burst 是引擎自己的电甲爆闪粒子 (asw_weapon_electrified_armor.cpp:104)
		try { DispatchParticleEffect("electrified_armor_burst", e.GetOrigin(), Vector(0, 0, 0)); } catch (err) {}
	}
}

function TickShockArmor(now)
{
	// ── ① 监测 V45 被按下 (弹匣少一颗) -> 登记 6 秒持续电击窗口 ──
	local clipNow = {};
	local w = null;
	while ((w = Entities.FindByClassname(w, "asw_weapon_electrified_armor")) != null)
	{
		if (w == null || !w.IsValid())
		{
			continue;
		}
		local widx = w.entindex();
		local clip = 0;
		try { clip = NetProps.GetPropInt(w, "m_iClip1"); } catch (e) { clip = 0; }
		local prev = (widx in g_shockClip) ? g_shockClip[widx] : clip;
		clipNow[widx] <- clip;
		if (clip >= prev)
		{
			continue;
		}
		local owner = MarineOfWeapon(w);
		if (owner == null || !owner.IsValid() || owner.GetHealth() <= 0)
		{
			continue;
		}
		local oidx = owner.entindex();
		local until = now + SHOCK_ARMOR_DURATION;
		local cur = (oidx in g_shockArmor) ? g_shockArmor[oidx] : 0.0;
		if (until > cur)
		{
			g_shockArmor[oidx] <- until;   // 中途又吃一颗 -> 顺延
			g_shockArmorW[oidx] <- widx;  // 记下触发的那把 V45, 供 ② 校验记录归属
		}
	}
	g_shockClip = clipNow;

	// ── ② 登记 / 清理"玩家主动使用"的队员 ──
	local live = {};
	local m = null;
	while ((m = Entities.FindByClassname(m, "asw_marine")) != null)
	{
		if (m == null || !m.IsValid() || m.GetHealth() <= 0)
		{
			continue;
		}
		local idx = m.entindex();
		if (!(idx in g_shockArmor))
		{
			// 不再用 m_flElectrifiedArmorEndTime 反推"玩家是否主动开电甲"。
			// 那个字段是多方共用的: 眩晕雷写 now+6, V45 本体也写 now+6,
			// 都不是"主动开 V45"的可靠判据, 却会被阈值判成持续放电。
			// 现在只有 ① (V45 弹匣真的少一颗) 才登记, 语义唯一:
			//   动力护甲 -> 不再续期该字段, 没有电弧/反伤/防寄生;
			//   眩晕雷   -> 只有 6 秒防寄生 + 电弧视觉;
			//   V45      -> 6 秒主动电击 + 50% 减伤。
			continue;
		}
		// marine 实体被引擎回收后 entindex 会复用给新队员, 旧记录会"传染"给对方。
		// 用"当初触发的那把 V45 武器是否还在、且仍属于该队员"来判定记录归属。
		local wz = (idx in g_shockArmorW) ? g_shockArmorW[idx] : -1;
		local wzEnt = (wz >= 0) ? EntIndexToHScript(wz) : null;
		local wzOwner = (wzEnt != null && wzEnt.IsValid()) ? MarineOfWeapon(wzEnt) : null;
		if (wzOwner == null || !wzOwner.IsValid() || wzOwner.entindex() != idx)
		{
			delete g_shockArmor[idx];
			delete g_shockArmorW[idx];
			continue;
		}
		if (now >= g_shockArmor[idx])
		{
			delete g_shockArmor[idx];   // 到期 -> 电击与减伤同时结束
			delete g_shockArmorW[idx];
			continue;
		}
		live[idx] <- m;
	}
	local del = [];
	foreach (idx, until in g_shockArmor)
	{
		if (!(idx in live))
		{
			del.append(idx);
		}
	}
	foreach (idx in del)
	{
		delete g_shockArmor[idx];
		delete g_shockArmorW[idx];
	}

	// ── ③ 周期放电 ──
	if (g_shockArmor.len() == 0 || now < g_shockArmorAt)
	{
		return;
	}
	g_shockArmorAt = now + SHOCK_ARMOR_INTERVAL;
	foreach (idx, until in g_shockArmor)
	{
		if (!(idx in live))
		{
			continue;
		}
		ShockArmorZap(live[idx]);
	}
}


// ============================================================
//  保镖全灭后的 VIP 爆发
// ============================================================
// 触发: 场上仅剩 VIP 存活 (所有非 VIP 陆战队员完全阵亡)。
//   "存活" = marine 有效且 GetHealth() > 0; revive 版倒地流血期间血量仍 > 0,
//   因此倒地保镖自然算存活, 只有流血耗尽/补刀阵亡才算死 (见 TickDownedRule)。
//   VIP 倒地同理算存活; VIP 全死则任务失败, 不会触发。
// 效果 (一次性): 每位存活 VIP 最大血量 = 原生血量 x VIP_BURST_HP_MULT 并补满, 移速 x VIP_BURST_SPEED,
//   广播指定文案。TickPower 每秒会重置 VIP 的 m_fSpeedScale, 那里读 g_vipBurstDone 续上 1.2。
function TickVipBurst()
{
	if (g_vipBurstDone || g_escortDone || g_escortSolo || g_escorts.len() == 0)
	{
		return;
	}
	local aliveVip = 0;
	local aliveGuard = 0;
	local m = null;
	while ((m = Entities.FindByClassname(m, "asw_marine")) != null)
	{
		if (m == null || !m.IsValid() || m.GetHealth() <= 0)
		{
			continue;
		}
		if (IsEscort(m))
		{
			aliveVip++;
		}
		else
		{
			aliveGuard++;
		}
	}
	if (aliveVip <= 0 || aliveGuard > 0)
	{
		return;
	}
	TriggerVipBurst();
}

function TriggerVipBurst()
{
	g_vipBurstDone = true;
	foreach (hVip, e in g_escorts)
	{
		if (hVip == null || !hVip.IsValid() || hVip.GetHealth() <= 0)
		{
			continue;
		}
		try
		{
			// 以原生血量为基准 x2: 当前上限是原生的 0.8 倍 (ESCORT_HP_RATIO),
			// 先反推原生上限再乘倍率 —— 直接乘当前上限会变成 0.8 x 4 = 3.2 倍。
			local nativeMax = (hVip.GetMaxHealth().tofloat() / ESCORT_HP_RATIO).tointeger();
			if (nativeMax < 1) { nativeMax = hVip.GetMaxHealth(); }
			local newMax = (nativeMax.tofloat() * VIP_BURST_HP_MULT).tointeger();
			if (newMax < 1) { newMax = 1; }
			hVip.SetMaxHealth(newMax);
			hVip.SetHealth(newMax);   // 补满血
			TrySetFloat(hVip, "m_fSpeedScale", VIP_BURST_SPEED);
		}
		catch (ex) {}
	}
	BroadcastBN("保镖怎么都死了？？VIP要发力了！！！",
		"All the bodyguards are dead?! VIP is powering up!!!");
}

// ============================================================
//  肾上腺素 (asw_weapon_stim): 全队 2 倍移速, 引擎效果结束即恢复
// ============================================================
// 旧实现靠 m_iClip1 递减猜"谁用了", 但开局装备 / 即时重开 / entindex 复用时
// 弹匣会波动 -> 携带未使用就被误判成注射 (用户实机反馈)。改用引擎权威状态:
// InjectStim() -> CAlienSwarm::StartStim() 写
//   m_flStimStartTime = curtime; m_flStimEndTime = curtime + duration;
//   m_hStartStimPlayer = pMarine->GetCommander() (asw_gamerules.cpp:3859-3864)
// 三个字段都在 DT_ASWGameRules (asw_gamerules.cpp:1015-1017), 经 asw_gamerules
// proxy 的 "asw_gamerules_data" 子表下发; netpropmanager.cpp:587-593 / :654-660
// 对 CGameRulesProxy 会重定向到 GameRules() 读取, 所以 NetProps 可直接读。
// 判据: endAt > now 且 startAt 落在最近 STIM_MAX_START_AGE 秒内 -> 给场上
// 所有存活 marine 写 m_fSpeedScale x STIM_SPEED_MULT (全队生效);
// 否则 StimSpeedReset() 立刻恢复全部基础移速。未注射时 endAt=0, 绝不加速。
function TickStimSpeed()
{
	local now = Time();
	local rules = null;
	try { rules = Entities.FindByClassname(null, "asw_gamerules"); } catch (e) { rules = null; }
	if (rules == null || !rules.IsValid())
	{
		StimSpeedReset();
		return;
	}
	local endAt = StimRulesFloat(rules, "m_flStimEndTime");
	local startAt = StimRulesFloat(rules, "m_flStimStartTime");
	if (endAt < 0.0 || endAt <= now || startAt < 0.0 || startAt > now || (now - startAt) > STIM_MAX_START_AGE)
	{
		StimSpeedReset();
		return;
	}
	// 全队生效: 注射期间场上所有存活陆战队都吃 STIM_SPEED_MULT 倍移速,
	// 效果结束 (或判定失效) 由 StimSpeedReset 全部恢复; 注射者是谁已不影响范围。
	local alive = {};
	local m = null;
	while ((m = Entities.FindByClassname(m, "asw_marine")) != null)
	{
		if (m == null || !m.IsValid() || m.GetHealth() <= 0)
		{
			continue;
		}
		local idx = m.entindex();
		alive[idx] <- m;
		// TickPower 每秒会按强化等级重设 m_fSpeedScale, 这里每拍覆盖续上
		TrySetFloat(m, "m_fSpeedScale", StimBaseSpeed(m) * STIM_SPEED_MULT);
	}
	// 上一拍加过速、这拍不该加速的 (阵亡/实体失效) -> 立即恢复原速
	foreach (idx, om in g_stimBoosted)
	{
		if (!(idx in alive) && om != null && om.IsValid())
		{
			TrySetFloat(om, "m_fSpeedScale", StimBaseSpeed(om));
		}
	}
	g_stimBoosted = alive;
}

// 读 asw_gamerules proxy 上的 DT_ASWGameRules 字段: 先试裸名 (SearchSendTable
// 会递归 offset=0 的子表), 失败再试完整路径 "asw_gamerules_data.<name>"。
// 取不到时 GetPropFloat 返回 -1.0。
function StimRulesFloat(rules, name)
{
	local v = -1.0;
	try { v = NetProps.GetPropFloat(rules, name); } catch (e) { v = -1.0; }
	if (v >= 0.0)
	{
		return v;
	}
	try { v = NetProps.GetPropFloat(rules, "asw_gamerules_data." + name); } catch (e2) { v = -1.0; }
	return v;
}

function StimUserMarine(rules)
{
	local pc = null;
	try { pc = NetProps.GetPropEntity(rules, "m_hStartStimPlayer"); } catch (e) { pc = null; }
	if (pc == null || !pc.IsValid())
	{
		try { pc = NetProps.GetPropEntity(rules, "asw_gamerules_data.m_hStartStimPlayer"); } catch (e2) { pc = null; }
	}
	if (pc == null || !pc.IsValid())
	{
		return null;
	}
	local m = GetMarineOfPlayer(pc);
	if (m != null && m.IsValid() && m.GetClassname() == "asw_marine")
	{
		return m;
	}
	return null;
}

// 兜底: 若 m_hStartStimPlayer 读不到, 找刚注射过的 stim 武器
// (InjectStim 把 m_flNextPrimaryAttack 设成 curtime + 4.0, asw_weapon_stim_shared.cpp:127)
function StimFallbackUser(now)
{
	local w = null;
	while ((w = Entities.FindByClassname(w, "asw_weapon_stim")) != null)
	{
		if (w == null || !w.IsValid())
		{
			continue;
		}
		local nextFire = 0.0;
		try { nextFire = NetProps.GetPropFloat(w, "m_flNextPrimaryAttack"); } catch (e) { nextFire = 0.0; }
		if (nextFire < now + 3.0 || nextFire > now + 5.0)
		{
			continue;
		}
		local m = MarineOfWeapon(w);
		if (m != null && m.IsValid() && m.GetClassname() == "asw_marine")
		{
			return m;
		}
	}
	return null;
}

function StimSpeedReset()
{
	foreach (idx, m in g_stimBoosted)
	{
		if (m != null && m.IsValid())
		{
			TrySetFloat(m, "m_fSpeedScale", StimBaseSpeed(m));
		}
	}
	g_stimBoosted = {};
}

// 与 ApplyPower 相同的"基础移速"口径, 避免肾上腺素结束后把强化/护甲/爆发加成抹掉
function StimBaseSpeed(m)
{
	if (m == null || !m.IsValid())
	{
		return 1.0;
	}
	if (IsEscort(m))
	{
		return g_vipBurstDone ? VIP_BURST_SPEED : VIP_SLOW_SPEED;
	}
	// 强化战士同样固定为爆发版移速
	if (m == g_powerWarrior)
	{
		return VIP_BURST_SPEED;
	}
	local speed = 1.0 + POWER_SPEED_STEP * GetPowerLevel(m);
	if (FindArmor(m) != null && speed < ARMOR_SPEED_BONUS)
	{
		speed = ARMOR_SPEED_BONUS;
	}
	return speed;
}

// 武器 -> 所属陆战队员: m_hOwnerEntity 优先, 回退"指挥官 -> 当前 marine"
function MarineOfWeapon(w)
{
	local m = TryGetEntity(w, "m_hOwnerEntity");
	if (m != null && m.IsValid() && m.GetClassname() == "asw_marine")
	{
		return m;
	}
	local pc = null;
	try { pc = w.GetCommander(); } catch (e) { pc = null; }
	if (pc != null && pc.IsValid())
	{
		return GetMarineOfPlayer(pc);
	}
	return null;
}

// ============================================================
//  AVK-36 神射手步枪: 穿透目标数 +1
// ============================================================
// 引擎硬编码: iPenetration = 1 (腰射) / 2 (开镜) / 3 (伤害增益状态)
// (asw_weapon_sniper_rifle.cpp:192-201), 没有 convar 可改。
// 故每拍给携带该枪的队员续期 m_flDamageBuffEndTime, 让开镜时 2 -> 3 (+1)。
// 伤害增益会让 OnFired_ScaleDamage 把所有武器伤害乘 rd_damage_buff_scale,
// 该 convar 已在 challenge txt 里设为 1.0, 不会连带加伤害。
function TickSniperPenetration()
{
	local now = Time();
	local seen = {};
	local w = null;
	while ((w = Entities.FindByClassname(w, "asw_weapon_sniper_rifle")) != null)
	{
		if (w == null || !w.IsValid())
		{
			continue;
		}
		local m = MarineOfWeapon(w);
		if (m != null && m.IsValid() && m.GetClassname() == "asw_marine")
		{
			// 记下"这份增益是我们自己续的", X-33 判定要靠它把这类队员排除掉
			// (否则拿 AVK 的人会被误当成站在 X-33 云里, 全武器白吃 2 倍)
			seen[m.entindex()] <- true;
			// 取 MAX: 玩家同时吃了 X-33 时该字段是增益云脉冲给的 now+1.2,
			// 无条件覆盖会把它压成我们的 2 秒值; 只在过期时补, 两者互不干扰。
			local curEnd = 0.0;
			try { curEnd = NetProps.GetPropFloat(m, "m_flDamageBuffEndTime"); } catch (e) { curEnd = 0.0; }
			if (curEnd < now + 2.0)
			{
				TrySetFloat(m, "m_flDamageBuffEndTime", now + 2.0);
			}
		}
	}
	g_sniperBuff = seen;
}


// ============================================================
//  X-33 威力增强器: 每拍标记"站在增益云里"的队员
// ============================================================
// 引擎侧的增益是脉冲式写入 m_flDamageBuffEndTime, 数值上与我们给狙击续期的
// now+2 几乎一样, 无法从时间戳区分来源 -> 改为按"人在不在云里"判定。
function TickX33Buff(now)
{
	// 1) 清掉过期记录
	local stale = [];
	foreach (idx, t in g_x33Until)
	{
		if (now >= t)
		{
			stale.append(idx);
		}
	}
	foreach (idx in stale)
	{
		delete g_x33Until[idx];
	}

	// 2) 收集场上的增益云 (落地后 30 秒内持续脉冲)
	local clouds = [];
	local g = null;
	while ((g = Entities.FindByClassname(g, "asw_buffgrenade_projectile")) != null)
	{
		if (g == null || !g.IsValid())
		{
			continue;
		}
		local pos = null;
		try { pos = g.GetOrigin(); } catch (e) { pos = null; }
		if (pos == null)
		{
			continue;
		}
		local r = X33_AOE_RADIUS;
		try
		{
			local rr = NetProps.GetPropFloat(g, "m_flRadius");
			if (rr > 1.0)
			{
				r = rr;
			}
		}
		catch (e) {}
		clouds.append({ pos = pos, r = r });
	}
	if (clouds.len() == 0)
	{
		return;
	}

	// 3) 云里的队员续期 (留 0.35 秒余量, 对齐引擎 DoAOEDelay 的脉冲间隔)
	local m = null;
	while ((m = Entities.FindByClassname(m, "asw_marine")) != null)
	{
		if (m == null || !m.IsValid() || m.GetHealth() <= 0)
		{
			continue;
		}
		local mp = m.GetOrigin();
		foreach (c in clouds)
		{
			// 引擎的范围触发体是个边长 2r 的立方体 (asw_aoegrenade_projectile.cpp:260-261
			// 用 UTIL_SetSize(-radius..+radius)), 所以按盒判定; 用球判定会在角落漏掉,
			// 这也是"站在圈边上打不出双倍"的可能原因之一。Z 方向给 16 余量 (陆战队
			// 原点在脚底, 判定体以信标为中心上下各 r)。
			local ddx = mp.x - c.pos.x;
			local ddy = mp.y - c.pos.y;
			local ddz = mp.z - c.pos.z;
			if (ddx < 0.0) { ddx = -ddx; }
			if (ddy < 0.0) { ddy = -ddy; }
			if (ddz < 0.0) { ddz = -ddz; }
			if (ddx <= c.r && ddy <= c.r && ddz <= c.r + 16.0)
			{
				g_x33Until[m.entindex()] <- now + 0.35;
				break;
			}
		}
	}
}


// ============================================================
//  梦魇虫 (第 8 种精英, 独立刷新)
// ============================================================
// 独立刷新: 两次刷新间隔在 SLEEPER_SPAWN_MIN~MAX 之间随机 (120~240 秒);
// 不再判断场上是否已有存活 -> 多只梦魇虫可以同时存在, 各自独立计时/刷点/惊醒。
// 刷点用 Director.FindHordePosition (引擎验证过的合法远点), 底材 asw_drone (普通爪虫)
// 并在 Spawn 前写 flinchable=0 免硬直 (与武斗虫同款, m_bFlinchable 非网络属性)。
// 未惊醒: 每帧清 m_hEnemy -> 不主动攻击玩家; 同时把 m_fSpeedScale 压 0
//         (GetIdealSpeed = BaseClass::GetIdealSpeed() * m_fSpeedScale, asw_inhabitable_npc.cpp:466)
//         -> 原地静止, 不会跟随玩家; 惊醒后恢复 1.1 倍移速。
//         累计受到 SLEEPER_WAKE_DMG 点伤害后 WakeSleeper 解锁索敌 + 红字广播。
// 惊醒后: 先显形 SLEEPER_FIRST_VISIBLE(10 秒), 之后按隐身 2 秒 / 显形 5 秒无限循环;
//         隐身期间被打中也绝不显形 (不进 g_stalkers 表, 钩子里只有潜猎虫会显形)。

// 下一次刷新的间隔: 每次到点就在 [MIN, MAX] 里重新掷一个随机秒数
function SleeperSpawnDelay()
{
	return RandomFloat(SLEEPER_SPAWN_MIN, SLEEPER_SPAWN_MAX);
}

function TickSleeperSpawn(now)
{
	if (g_escortDone)
	{
		return;
	}
	if (g_sleeperAt <= 0.0)
	{
		g_sleeperAt = now + SleeperSpawnDelay();
		return;
	}
	if (now < g_sleeperAt)
	{
		return;
	}
	g_sleeperAt = now + SleeperSpawnDelay();
	// 不再判断"场上已有存活的梦魇虫就跳过": 允许同时存在多只。
	// 每只独立计时 / 刷点 / 惊醒 / 召唤幼虫 (幼虫总数仍受 SLEEPER_MINION_CAP 硬上限约束)。
	local pos = null;
	try { pos = Director.FindHordePosition(RandomInt(0, 1) == 0); } catch (e) {}
	if (pos == null)
	{
		return;
	}
	// 2026-11-24: 不再写 freezable=0 —— m_bFreezable 默认 true (asw_inhabitable_npc.cpp:170),
	// 冰雷的 FreezeAliensInRadius -> Freeze() 现在能冻住梦魇虫 (惊醒后同样有效)。
	local a = SpawnAlien("asw_drone", pos, { flinchable = "0", teslable = "0" });
	if (a == null)
	{
		return;
	}
	MutateSleeper(a);
	// 红字广播: 这条提示单独走 ClientPrint, 不用 Broadcast (那条是金色)
	ClientPrint(null, 3, TextColor(255, 0, 0) + "检测到未知虫族，攻击力：？血量：？建议：不要攻击它  Unknown alien detected, attack: ?, health: ?, advice: do not attack it");
}

// ============================================================
//  梦魇虫 BGM
// ============================================================
// 发声位置用 worldspawn: ambient_generic 设了 spawnflags=1 (全图可闻), 位置本身不影响听感。
function SleeperBgmSpeaker()
{
	local ws = null;
	try { ws = Entities.FindByClassname(null, "worldspawn"); } catch (e) { ws = null; }
	return ws;
}

// 停止当前 ambient_generic。
// 只 Kill 实体不足以停声 (循环静态音是独立通道), 必须先发 StopSound 输入
// (InputStopSound -> ToggleSound -> SendSound(SND_STOP)), 再延迟 Kill 掉实体。
function SleeperBgmKillAmb()
{
	local amb = g_bgmAmb;
	if (amb != null && amb.IsValid())
	{
		try { EntFireByHandle(amb, "StopSound", "", 0, null, null); } catch (e) {}
		try { EntFireByHandle(amb, "Kill", "", 0.2, null, null); } catch (e2) {}
	}
	g_bgmAmb = null;
}

function SleeperBgmStopSong()
{
	if (g_bgmSong == "")
	{
		return;
	}
	printl("[BGM] 停曲 " + g_bgmSong);
	SleeperBgmKillAmb();
	g_bgmSong = "";
}

// 跨局/收尾清场: 先停当前句柄, 再按名字清掉可能残留的孤儿实体
// (脚本作用域重建后 g_bgmAmb 会变回 null, 只清句柄会漏掉上一局留下的 ambient_generic)。
function SleeperBgmStopAllSongs()
{
	if (g_bgmSong != "")
	{
		printl("[BGM] 全停 " + g_bgmSong);
	}
	SleeperBgmKillAmb();
	local e = null;
	while ((e = Entities.FindByName(e, "asrd_bgm_amb")) != null)
	{
		try { EntFireByHandle(e, "StopSound", "", 0, null, null); } catch (e2) {}
		try { EntFireByHandle(e, "Kill", "", 0.2, null, null); } catch (e3) {}
	}
	g_bgmSong = "";
	g_bgmOn = false;
	g_bgmPlayAt = 0.0;
	g_bgmEndAt = 0.0;
	g_bgmNoSrcAt = 0.0;
}

function SleeperBgmStopAll()
{
	SleeperBgmStopAllSongs();
}

function SleeperBgmPick()
{
	local n = SLEEPER_BGM_SONGS.len();
	if (n <= 0)
	{
		return -1;
	}
	if (n == 1)
	{
		return 0;
	}
	local i = RandomInt(0, n - 1);
	if (i == g_bgmLastIdx)
	{
		i = (i + 1) % n;          // 上一首就是它, 顺延一个, 避免连着放同一首
	}
	return i;
}

function SleeperBgmPlayNext(now)
{
	local i = SleeperBgmPick();
	if (i < 0)
	{
		return;
	}
	local song = SLEEPER_BGM_SONGS[i].name;
	local dur  = SLEEPER_BGM_SONGS[i].dur;
	// ambient_generic: 与官方地图音乐同一条通道。
	// health = 音量 (0~10, 10 = 满), radius = 0 (无衰减), spawnflags = 1 (全图可闻 + 默认循环)。
	SleeperBgmKillAmb();
	local amb = null;
	local bgmErr = null;
	try
	{
		amb = Entities.CreateByClassname("ambient_generic");
		if (amb != null)
		{
			local ws = SleeperBgmSpeaker();
			if (ws != null) { amb.SetOrigin(ws.GetOrigin()); }
			amb.__KeyValueFromString("message", song);
			amb.__KeyValueFromInt("health", 10);
			amb.__KeyValueFromFloat("radius", 0.0);
			amb.__KeyValueFromInt("spawnflags", 1);
			amb.__KeyValueFromInt("pitch", 100);
			amb.__KeyValueFromInt("pitchstart", 100);
			amb.__KeyValueFromInt("pitchrun", 100);
			amb.SetName("asrd_bgm_amb");
			amb.Spawn();
			amb.Activate();
		}
	}
	catch (err) { bgmErr = err; }
	if (bgmErr != null || amb == null)
	{
		// 起播失败不要标记"在播": 否则整首歌时长内都不会再尝试。
		ErrOnce("bgmamb", "BGM ambient_generic 生成失败(" + song + "): " + bgmErr);
		g_bgmPlayAt = now + 1.0;
		return;
	}
	g_bgmAmb = amb;
	printl("[BGM] 起播 idx=" + i + " " + song);
	g_bgmSong = song;
	g_bgmLastIdx = i;
	g_bgmEndAt = now + dur;
}

function StartSleeperBgm(now)
{
	if (!SLEEPER_BGM_ENABLED)
	{
		return;
	}
	g_bgmOn = true;
	if (g_bgmSong != "")
	{
		return;                        // 已经在播, 不打断当前这首
	}
	if (g_bgmPlayAt > now)
	{
		return;                        // 已经在倒计时里
	}
	if (SLEEPER_BGM_DELAY <= 0.0)
	{
		// 梦魇虫一旦进入攻击行为 (索敌 + 发怒) 就当场起播, 不等 roar 音效播完
		g_bgmPlayAt = now;
		SleeperBgmPlayNext(now);
		return;
	}
	g_bgmPlayAt = now + SLEEPER_BGM_DELAY;
}

function TickSleeperBgm(now)
{
	if (!SLEEPER_BGM_ENABLED || !g_bgmOn)
	{
		return;
	}
	if (g_escortDone)
	{
		SleeperBgmStopAll();           // 任务已结束
		return;
	}
	if (g_bgmSong != "")
	{
		if (now >= g_bgmEndAt)
		{
			// 先 StopMusic, 等 SLEEPER_BGM_GAP(2 秒) 再起下一首。
			// jukebox 内部换曲是 StopTrack(淡出 fadeInTime) + 1 秒后起播; 若 FadeInTime >= 1 秒,
			// 旧音的销毁时刻会和新音起播撞在同一帧, 把新音一起停掉 (实测周期性丢歌)。
			// 这里改成外部停 + 足够长的间隔, 保证新音起播时旧 patch 早已销毁。
			SleeperBgmStopSong();
			g_bgmPlayAt = now + SLEEPER_BGM_GAP;
		}
		return;
	}
	if (now >= g_bgmPlayAt)
	{
		SleeperBgmPlayNext(now);
	}
}

// 共享 BGM 音源: "已惊醒且存活的梦魇虫" / "场上有存活的暗影蚁狮" / "场上有存活的潜猎虫" 任一成立就继续播。
// 三类怪共用同一条 g_bgmOn 轨道, 谁最后死谁负责停, 不会中途断歌, 也不会叠两首。
// 场上是否「仅剩 VIP」: 至少 1 名存活 VIP, 且没有任何存活的保镖 (与 TickVipBurst 同口径)。
// 作为共享 BGM 的第四个音源; 与梦魇虫 / 暗影蚁狮 / 潜猎虫共用同一条轨道, 不会叠歌。
function VipAloneNow()
{
	if (g_escortDone || g_escorts.len() == 0) { return false; }
	local aliveVip = 0;
	local aliveGuard = 0;
	local m = null;
	while ((m = Entities.FindByClassname(m, "asw_marine")) != null)
	{
		if (m == null || !m.IsValid() || m.GetHealth() <= 0) { continue; }
		if (IsEscort(m))
		{
			aliveVip++;
		}
		else
		{
			aliveGuard++;
		}
	}
	return (aliveVip > 0 && aliveGuard == 0);
}

function BgmHasSource()
{
	if (VipAloneNow()) { return true; }   // 场上仅剩 VIP (保镖全灭) 也算音源
	foreach (idx, a in g_antlions)
	{
		if (a != null && a.IsValid() && a.GetHealth() > 0) { return true; }
	}
	foreach (sidx, srec in g_stalkers)
	{
		if (!("ent" in srec)) { continue; }
		local s = srec.ent;
		if (s != null && s.IsValid() && s.GetHealth() > 0) { return true; }
	}
	foreach (bidx, brec in g_sleepers)
	{
		if (!("awake" in brec) || !brec.awake) { continue; }
		if (!("ent" in brec)) { continue; }
		local e = brec.ent;
		if (e != null && e.IsValid() && e.GetHealth() > 0) { return true; }
	}
	return false;
}

function TickSharedBgm(now)
{
	// 本局第一次 tick: 无条件清掉可能从上一局遗留下来的静态音乐。
	// 此时 worldspawn 已存在、还没判定任何音源, 不会误停本局刚起播的曲子。
	if (!g_bgmCleaned)
	{
		g_bgmCleaned = true;
		SleeperBgmStopAllSongs();
	}
	if (!SLEEPER_BGM_ENABLED) { return; }
	if (g_escortDone)
	{
		if (g_bgmOn)
		{
			SleeperBgmStopAll();
		}
		return;
	}
	// 任意音源在场 (存活的暗影蚁狮 / 存活的潜猎虫 / 已惊醒的梦魇虫 / 保镖全灭只剩 VIP) 都算"应该有 BGM"。
	// 旧实现只在 !g_bgmOn 时认 VipAloneNow(), 暗影蚁狮仅靠刷新那一帧调一次 StartSleeperBgm;
	// 那一次被退避 / "已经在播" 挡掉后, 之后场上还有多少暗影蚁狮都不会再起播。
	local src = BgmHasSource();
	// 记录"音源全部消失"的起始时刻: 音乐要再撑 SLEEPER_BGM_GRACE 秒才停。
	// 否则潜猎虫这类 250 血的虫一旦在音乐刚起的同一两秒内被打死, 就会"起了个音就停", 听感上等于没播。
	if (src)
	{
		g_bgmNoSrcAt = 0.0;
	}
	else if (g_bgmNoSrcAt <= 0.0)
	{
		g_bgmNoSrcAt = now;
	}
	// 音源刚出现 (拐点): 清掉上一轮留下的退避时刻, 保证当场起播, 不空等曲间间隙 / 重试退避
	if (src && !g_bgmHasSrc && g_bgmSong == "")
	{
		g_bgmPlayAt = 0.0;
		StartSleeperBgm(now);
	}
	g_bgmHasSrc = src;
	if (!g_bgmOn)
	{
		if (src) { StartSleeperBgm(now); }
		return;
	}
	if (!src && g_bgmNoSrcAt > 0.0 && (now - g_bgmNoSrcAt) >= SLEEPER_BGM_GRACE)
	{
		SleeperBgmStopAll();
	}
}

// ============================================================
//  休眠武斗虫 (第 10 种波次精英; C3 Beta 为第 11 种)
//  底材/体型/免硬直/伤害倍率/撞倒全部沿用武斗虫, 血量 2300;
//  生成即冻结不动, 累计 300 点伤害唤醒 -> 原地 roar 发怒 -> 正常攻击。
// ============================================================
function MutateDormantBrawler(a)
{
	a.SetMaxHealth(DORMANT_BRAWLER_HP);
	a.SetHealth(DORMANT_BRAWLER_HP);
	try { EntFireByHandle(a, "Color", "255 0 0", 0, a, a); } catch (e) {}
	TrySetModelScale(a, BRAWLER_SCALE);
	try { NetProps.SetPropFloat(a, "m_fSpeedScale", 0.0); } catch (e) {}
	g_brawlers[a.entindex()] <- a;
	local idx = a.entindex();
	g_dormants[idx] <- {
		ent = a,
		awake = false,
		dmg = 0.0,
		rageUntil = 0.0,
		rageSeq = -1
	};
	ClearSleeperAggro(a);
}

function WakeDormantBrawler(rec, now)
{
	if (rec.awake) { return; }
	rec.awake = true;
	local a = rec.ent;
	if (a == null || !a.IsValid()) { return; }
	try { NetProps.SetPropFloat(a, "m_flFrozen", 0.0); } catch (e) {}
	try { NetProps.SetPropFloat(a, "m_flFrozenTime", 0.0); } catch (e) {}
	try { NetProps.SetPropFloat(a, "m_fSpeedScale", BRAWLER_SPEED_MULT); } catch (e) {}
	try { a.ChaseNearestMarine(); } catch (e) {}
	local best = NearestAliveMarine(a);
	if (best != null) { try { NetProps.SetPropEntity(a, "m_hEnemy", best); } catch (e) {} }
	// 先原地发怒: 复用梦魇虫的 roar 序列 / 咆哮音 / 屏幕抖动 (发怒期移速 0)
	StartSleeperRage(rec, now);
}

function TickDormantBrawlers(now)
{
	if (g_dormants.len() == 0) { return; }
	local del = [];
	foreach (idx, rec in g_dormants)
	{
		local a = rec.ent;
		if (a == null || !a.IsValid() || a.GetHealth() <= 0) { del.append(idx); continue; }
		if (!rec.awake)
		{
			ClearSleeperAggro(a);
			try { NetProps.SetPropFloat(a, "m_fSpeedScale", 0.0); } catch (e) {}
			try { NetProps.SetPropFloat(a, "m_flFrozen", 1.0); } catch (e) {}
			try { NetProps.SetPropFloat(a, "m_flFrozenTime", now + 60.0); } catch (e) {}
			continue;
		}
		if (rec.rageUntil > 0.0)
		{
			if (now < rec.rageUntil)
			{
				try { NetProps.SetPropFloat(a, "m_fSpeedScale", 0.0); } catch (e) {}
				if (rec.rageSeq >= 0)
				{
					local curSeq = -1;
					try { curSeq = a.GetSequence(); } catch (e2) { curSeq = -1; }
					if (curSeq != rec.rageSeq) { try { a.SetSequence(rec.rageSeq); } catch (e2) {} }
				}
			}
			else
			{
				rec.rageUntil = 0.0;
				try { NetProps.SetPropFloat(a, "m_fSpeedScale", BRAWLER_SPEED_MULT); } catch (e) {}
			}
		}
	}
	foreach (idx in del) { delete g_dormants[idx]; }
}


function MutateSleeper(a)
{
	a.SetMaxHealth(SLEEPER_HP);
	a.SetHealth(SLEEPER_HP);
	try { EntFireByHandle(a, "Color", SLEEPER_TINT, 0, a, a); } catch (e) {}
	TrySetModelScale(a, SLEEPER_SCALE);
	try { NetProps.SetPropFloat(a, "m_fSpeedScale", SLEEPER_DORMANT_SPEED); } catch (e) {}
	local idx = a.entindex();
	g_sleepers[idx] <- {
		ent = a,
		awake = false,
		dmg = 0.0,
		rageUntil = 0.0,
		rageSeq = -1,
		nextInvisAt = 0.0,
		invisUntil = 0.0,
		invisible = false,
		nextMinionAt = 0.0,
		sentryTarget = null,
		nextSentryCheck = 0.0
	};
	ClearSleeperAggro(a);
}

function ClearSleeperAggro(a)
{
	// m_hEnemy 是 CAI_BaseNPC 的 datamap FIELD_EHANDLE; 传 null 时
	// netpropmanager.cpp:710-711 会 baseHandle.Set(NULL), 等价于失去敌人。
	try { NetProps.SetPropEntity(a, "m_hEnemy", null); } catch (e) {}
}

function WakeSleeper(rec, now)
{
	if (rec.awake)
	{
		return;
	}
	rec.awake = true;
	rec.nextInvisAt = now + SLEEPER_FIRST_VISIBLE;
	local a = rec.ent;
	if (a == null || !a.IsValid())
	{
		return;
	}
	// 惊醒后恢复 1.1 倍移速 (休眠期是 0, 原地静止)
	try { NetProps.SetPropFloat(a, "m_fSpeedScale", SLEEPER_SPEED_MULT); } catch (e) {}
	// 解除硬冻结兜底 (若开过), 再把仇恨指向最近存活队员
	if (SLEEPER_HARD_FREEZE)
	{
		try { NetProps.SetPropFloat(a, "m_flFrozen", 0.0); } catch (e) {}
		try { NetProps.SetPropFloat(a, "m_flFrozenTime", 0.0); } catch (e) {}
	}
	try { a.ChaseNearestMarine(); } catch (e) {}
	local best = null;
	local bestD = 0.0;
	local m = null;
	while ((m = Entities.FindByClassname(m, "asw_marine")) != null)
	{
		if (m.GetHealth() > 0)
		{
			local d = (a.GetOrigin() - m.GetOrigin()).Length();
			if (best == null || d < bestD)
			{
				best = m;
				bestD = d;
			}
		}
	}
	if (best != null)
	{
		try { NetProps.SetPropEntity(a, "m_hEnemy", best); } catch (e) {}
	}
	// BGM 立刻起播: 攻击行为触发的同一刻就压上音乐, 不等发怒动作 / roar 音效播完
	StartSleeperBgm(now);
	// 先原地发怒 (爪虫模型的 roar 序列) 再冲, 见 StartSleeperRage
	StartSleeperRage(rec, now);
	// 红色字广播: TextColor(R,G,B) 是引擎 VScript 全局函数 (vscript_server.cpp:1224)
	ClientPrint(null, 3, TextColor(255, 0, 0) + "你惊扰了梦魇虫，有什么遗言吗？？？\nYou disturbed the Nightmare. Any last words???");
}

// 惊醒瞬间先做一个"发怒"动作, 再进入追逐/攻击。
// 动作来自爪虫 (CASW_Drone_Advanced) 模型自带的序列:
//   models/swarm/drone/Drone.mdl 里有 roar (activity = ACT_ALIEN_SHOVER_ROAR),
//   引擎自己也用这条序列做 SHED_ALIEN_SHOVER_ROAR (asw_alien_shover.cpp:1391)。
// VScript 侧只用 LookupSequence/GetSequenceDuration/ResetSequence/SetSequence/
// GetSequence —— 这几个都注册在 baseanimating.cpp:284-296。
// 发怒期间把 m_fSpeedScale 压 0 (GetIdealSpeed = BaseClass::GetIdealSpeed() * m_fSpeedScale),
// 所以它站在原地吼完再动; 时长取序列实际长度 (0.9~2.4 秒)。
function StartSleeperRage(rec, now)
{
	local a = rec.ent;
	if (a == null || !a.IsValid())
	{
		return;
	}
	local seq = -1;
	try { seq = a.LookupSequence(SLEEPER_RAGE_ANIM); } catch (e) { seq = -1; }
	local dur = SLEEPER_RAGE_MIN;
	if (seq >= 0)
	{
		try { dur = a.GetSequenceDuration(seq); } catch (e) { dur = SLEEPER_RAGE_MIN; }
		if (dur < SLEEPER_RAGE_MIN) { dur = SLEEPER_RAGE_MIN; }
		if (dur > SLEEPER_RAGE_MAX) { dur = SLEEPER_RAGE_MAX; }
		try { a.ResetSequence(seq); } catch (e) {}
	}
	rec.rageSeq = seq;
	rec.rageUntil = now + dur;
	// 原地不动 (发怒期间不追人)
	try { NetProps.SetPropFloat(a, "m_fSpeedScale", 0.0); } catch (e) {}
	// 咆哮音 + 屏幕抖动, 让动作有反馈
	try { a.EmitSound(SLEEPER_RAGE_SOUND); } catch (e) {}
	// 全局 ScreenShake(center, amplitude, frequency, duration, radius, eCommand, bAirShake)
	// (vscript_server.cpp:1798; eCommand 0 = SHAKE_START)
	try { ScreenShake(a.GetOrigin(), SLEEPER_RAGE_SHAKE, 120.0, 0.6, 600.0, 0, true); } catch (e) {}
}

// 最近的存活陆战队员 (与 WakeSleeper 内联索敌同款, 抽出来给拆塔判定复用)
function NearestAliveMarine(a)
{
	local best = null;
	local bestD = 0.0;
	local m = null;
	while ((m = Entities.FindByClassname(m, "asw_marine")) != null)
	{
		if (m == null || !m.IsValid() || m.GetHealth() <= 0)
		{
			continue;
		}
		local d = (a.GetOrigin() - m.GetOrigin()).Length();
		if (best == null || d < bestD)
		{
			best = m;
			bestD = d;
		}
	}
	return best;
}

// 判断 "虫 -> 最近玩家" 这条路径是否被哨戒塔挡住; 是则返回挡路的那座塔 (asw_sentry_base), 否则 null。
// 只做水平面几何判定 (塔和虫都站在地面): 塔中心到这根线段的垂直距离 <= SLEEPER_SENTRY_WIDTH,
// 投影落在两者之间 (两端各让开 SLEEPER_SENTRY_NEAR), 高度差 <= SLEEPER_SENTRY_Z_TOL。
// 不用 TraceLineTable: 那是细射线, 塔的碰撞体很小, 稍微偏一点就漏判; 纯标量几何也不依赖
// Dot/Cross/Normalize 这些脚本里没用过的向量接口 (本项目只验证过 Vector 的加减/取长度/乘标量)。
function SleeperSentryBlocker(a, m)
{
	local apos = a.GetOrigin();
	local mpos = m.GetOrigin();
	local dx = mpos.x - apos.x;
	local dy = mpos.y - apos.y;
	local len2 = dx * dx + dy * dy;
	if (len2 < 1.0)
	{
		return null;
	}
	local len = sqrt(len2);
	local ux = dx / len;
	local uy = dy / len;
	local best = null;
	local bestT = 0.0;
	local s = null;
	while ((s = Entities.FindByClassname(s, "asw_sentry_base")) != null)
	{
		if (s == null || !s.IsValid() || s.GetHealth() <= 0)
		{
			continue;
		}
		local spos = s.GetOrigin();
		local dz = spos.z - apos.z;
		if (dz > SLEEPER_SENTRY_Z_TOL || dz < -SLEEPER_SENTRY_Z_TOL)
		{
			continue;   // 不同楼层, 不算挡路
		}
		local rx = spos.x - apos.x;
		local ry = spos.y - apos.y;
		local t = rx * ux + ry * uy;                       // 沿路径的投影距离
		if (t <= SLEEPER_SENTRY_NEAR || t >= len - SLEEPER_SENTRY_NEAR)
		{
			continue;
		}
		local perp2 = rx * rx + ry * ry - t * t;           // 垂距平方
		if (perp2 < 0.0)
		{
			perp2 = 0.0;
		}
		if (sqrt(perp2) > SLEEPER_SENTRY_WIDTH)
		{
			continue;
		}
		if (best == null || t < bestT)
		{
			best = s;      // 多座都挡路时优先拆最近的
			bestT = t;
		}
	}
	return best;
}

// 在精英附近召出一波梦魇幼虫 (每波 1~4 只):
// 底材 asw_drone + Spawn 前写 flinchable=0 -> 免硬直 (与武斗虫/精英同款)
// 位置: 以精英为圆心, 半径 SLEEPER_MINION_RADIUS 的环形随机点 (比精英波的远点近得多),
//       内圈从 0.35R 起, 避免几只叠在同一点卡住。
// 属性: 血量 100 / 体型 0.9 / 移速 1.1 / 黑色 / 不隐身 (不写任何 m_nRenderMode)。
// 伤害: 伤害钩子里按 SLEEPER_MINION_DMG 固定 30 (见 OnTakeDamage_Alive_Any)。
function SpawnSleeperMinions(a, count)
{
	if (a == null || !a.IsValid())
	{
		return 0;
	}
	local spawned = 0;
	for (local i = 0; i < count; i++)
	{
		// 刷新点与精英波一致: 走 Director.FindHordePosition 的合法远点
		local pos = null;
		try { pos = Director.FindHordePosition(RandomInt(0, 1) == 0); } catch (e) {}
		if (pos == null)
		{
			// 取不到合法点就退回"精英身边"兜底, 至少不丢这一只
			local org = a.GetOrigin();
			local ang = 3.14159265 * 2.0 * RandomFloat(0.0, 1.0);
			local rad = RandomFloat(SLEEPER_MINION_RADIUS * 0.35, SLEEPER_MINION_RADIUS);
			pos = Vector(org.x + cos(ang) * rad, org.y + sin(ang) * rad, org.z + 8.0);
		}
		local mini = SpawnAlien("asw_drone", pos, { flinchable = "0" });
		if (mini == null)
		{
			continue;
		}
		mini.SetMaxHealth(SLEEPER_MINION_HP);
		mini.SetHealth(SLEEPER_MINION_HP);
		try { EntFireByHandle(mini, "Color", SLEEPER_TINT, 0, mini, mini); } catch (e) {}
		TrySetModelScale(mini, SLEEPER_MINION_SCALE);
		try { NetProps.SetPropFloat(mini, "m_fSpeedScale", SLEEPER_MINION_SPEED_MULT); } catch (e) {}
		try { mini.ChaseNearestMarine(); } catch (e) {}
		g_sleeperMinions[mini.entindex()] <- mini;
		spawned++;
	}
	return spawned;
}

function TickSleepers(now)
{
	// 先清掉已死亡/失效的幼虫句柄, 让 SLEEPER_MINION_CAP 只统计活着的
	local mdel = [];
	foreach (midx, ment in g_sleeperMinions)
	{
		if (ment == null || !ment.IsValid() || ment.GetHealth() <= 0)
		{
			mdel.append(midx);
		}
	}
	foreach (midx in mdel)
	{
		delete g_sleeperMinions[midx];
	}
	local del = [];
	foreach (idx, rec in g_sleepers)
	{
		local a = rec.ent;
		if (a == null || !a.IsValid() || a.GetHealth() <= 0)
		{
			del.append(idx);
			continue;
		}
		// 电击/受伤减速免疫: ShouldMoveSlow() 的唯一判据就是这个时间戳
		// (asw_inhabitable_npc_shared.cpp:47 `curtime < m_fHurtSlowMoveTime`),
		// 而 GetIdealSpeed / ModifyAutoMovement 里的 asw_alien_stunned_speed
		// 与 asw_alien_hurt_speed 都写在 `if (ShouldMoveSlow())` 内部 -> 每拍清 0 即失效
		// (与电甲虫抵消减速的写法一致)。不清 m_bElectroStunned, 电死特效照旧。
		try { NetProps.SetPropFloat(a, "m_fHurtSlowMoveTime", 0.0); } catch (e) {}

		if (!rec.awake)
		{
			ClearSleeperAggro(a);
			try { NetProps.SetPropFloat(a, "m_fSpeedScale", SLEEPER_DORMANT_SPEED); } catch (e) {}
			if (SLEEPER_HARD_FREEZE)
			{
				try { NetProps.SetPropFloat(a, "m_flFrozen", 1.0); } catch (e) {}
				try { NetProps.SetPropFloat(a, "m_flFrozenTime", now + 60.0); } catch (e) {}
			}
			continue;
		}
		// 发怒阶段: 原地把 roar 序列播完 (AI 每拍会改序列, 这里每拍按回来)
		if (rec.rageUntil > 0.0)
		{
			if (now < rec.rageUntil)
			{
				try { NetProps.SetPropFloat(a, "m_fSpeedScale", 0.0); } catch (e) {}
				if (rec.rageSeq >= 0)
				{
					local curSeq = -1;
					try { curSeq = a.GetSequence(); } catch (e) { curSeq = -1; }
					if (curSeq != rec.rageSeq)
					{
						try { a.SetSequence(rec.rageSeq); } catch (e) {}
					}
				}
			}
			else
			{
				rec.rageUntil = 0.0;
				// 吼完恢复 1.1 倍移速, 正式开打
				try { NetProps.SetPropFloat(a, "m_fSpeedScale", SLEEPER_SPEED_MULT); } catch (e) {}
			}
		}
		if (rec.invisible)
		{
			if (now >= rec.invisUntil)
			{
				rec.invisible = false;
				SetStalkerHidden(a, false);
				// 显形 SLEEPER_VISIBLE_DURATION 秒后再隐身 -> 隐身 2 秒 / 显形 5 秒循环
				rec.nextInvisAt = now + SLEEPER_VISIBLE_DURATION;
			}
		}
		else if (now >= rec.nextInvisAt)
		{
			rec.invisible = true;
			rec.invisUntil = now + SLEEPER_INVIS_DURATION;
			SetStalkerHidden(a, true);
		}
		// 惊醒 + 血量低于 SLEEPER_MINION_HP_GATE(10000): 每 SLEEPER_MINION_INTERVAL(3 秒)
		// 在它附近召一波梦魇幼虫 (每波 1~4 只, 场上最多 SLEEPER_MINION_CAP 只)。
		if (a.GetHealth() < SLEEPER_MINION_HP_GATE)
		{
			if (rec.nextMinionAt <= 0.0)
			{
				rec.nextMinionAt = now;   // 刚跌破阈值: 立刻来一波
			}
			if (now >= rec.nextMinionAt)
			{
				rec.nextMinionAt = now + SLEEPER_MINION_INTERVAL;
				local live = g_sleeperMinions.len();
				if (live < SLEEPER_MINION_CAP)
				{
					local n = RandomInt(SLEEPER_MINION_MIN, SLEEPER_MINION_MAX);
					if (live + n > SLEEPER_MINION_CAP)
					{
						n = SLEEPER_MINION_CAP - live;
					}
					if (n > 0)
					{
						SpawnSleeperMinions(a, n);
					}
				}
			}
		}
		// 路径被哨戒塔挡住 -> 先去拆塔 (SleeperSentryBlocker 每 SLEEPER_SENTRY_CHECK 秒判一次)。
		// 塔在引擎默认关系里对虫族是"中立"(rd_drones_attack_sentry 是 cheat concommand),
		// 所以必须每拍重申 m_hEnemy; 塔没了 / 不再挡路就把仇恨还给最近的玩家。
		// 拆塔伤害走伤害钩子: 塔不是 asw_marine -> SLEEPER_ATTACK_POWER(100)。
		if (now >= rec.nextSentryCheck)
		{
			rec.nextSentryCheck = now + SLEEPER_SENTRY_CHECK;
			if (rec.sentryTarget != null && (!rec.sentryTarget.IsValid() || rec.sentryTarget.GetHealth() <= 0))
			{
				rec.sentryTarget = null;
			}
			local nm = NearestAliveMarine(a);
			if (nm != null)
			{
				local blocker = SleeperSentryBlocker(a, nm);
				if (blocker != null)
				{
					rec.sentryTarget = blocker;
					try { NetProps.SetPropEntity(a, "m_hEnemy", blocker); } catch (e) {}
				}
				else if (rec.sentryTarget != null)
				{
					rec.sentryTarget = null;
					try { NetProps.SetPropEntity(a, "m_hEnemy", nm); } catch (e) {}
				}
			}
		}
	}
	foreach (idx in del)
	{
		delete g_sleepers[idx];
	}
	// BGM 的停止条件统一由 TickSharedBgm() 每帧判断 (见梦魇虫 BGM 区块):
	// 音源 = 已惊醒且存活的梦魇虫, 或场上有存活的暗影蚁狮; 两类都消失才停。
}


// ============================================================
//  核弹 (原 asrd_nuke: 3 秒后全图清虫)
// ============================================================
function TickNuke(now)
{
	if (g_nukeAt <= 0 || now < g_nukeAt)
	{
		return;
	}
	g_nukeAt = 0;
	g_nukeReadyAt = now + NUKE_COOLDOWN;
	NukeKillText();
	NukeFlash();

	local killed = 0;
	foreach (cls in NUKE_CLASSES)
	{
		local ent = null;
		while ((ent = Entities.FindByClassname(ent, cls)) != null)
		{
			if (ent == null || !ent.IsValid())
			{
				continue;
			}
			if (ent.GetHealth() <= 0)
			{
				continue;
			}
			if (killed < 120)
			{
				SpawnExplosion(ent.GetOrigin());
			}
			// TakeDamage(..., null) 会把 attacker 兜底成 ent 自己, 误入精英攻击者分支;
			// TakeDamageParams(null, null, ...) 保留空 attacker, 避免核弹被改写成精英攻击伤害。
			ent.TakeDamageParams(null, null, null, Vector(0, 0, 0), ent.GetOrigin(), NUKE_DAMAGE, 64);   // 64 = DMG_BLAST
			killed++;
		}
	}
	BroadcastBN("核弹轰炸结束，共清除 " + killed + " 只虫族",
		"Nuke strike complete: " + killed + " aliens eliminated");
}

function SpawnExplosion(pos)
{
	local boom = Entities.CreateByClassname("env_explosion");
	if (boom == null)
	{
		return;
	}
	boom.SetOrigin(pos);
	boom.__KeyValueFromInt("iMagnitude", 0);
	boom.__KeyValueFromInt("fireballsprite", 1);
	EntFireByHandle(boom, "Explode", "", 0, null, null);
	EntFireByHandle(boom, "Kill", "", 1.0, null, null);
}

function BuyNuke(hPlayer)
{
	// [临时禁用] 核弹支援已取消 (2026-11-23): 呼叫核弹会瞬间生成大量实体,
	// 疑似触发引擎 EHANDLE 查表空指针崩溃。保留全部代码便于以后恢复。
	ReplyBN(hPlayer, "核弹支援暂时关闭", "Nuke support is temporarily disabled");
	return;

	// 以下为保留的原始实现 (不会执行):
	local now = Time();
	if (g_nukeAt > 0)
	{
		ReplyBN(hPlayer, "核弹已在倒计时中", "Nuke is already counting down");
		return;
	}
	if (now < g_nukeReadyAt)
	{
		ReplyBN(hPlayer, "核弹冷却中，还需 " + (g_nukeReadyAt - now).tointeger() + " 秒",
			"Nuke cooling down: " + (g_nukeReadyAt - now).tointeger() + "s remaining");
		return;
	}
	if (!Pay(COST_NUKE, hPlayer))
	{
		return;
	}
	g_nukeAt = now + NUKE_DELAY;
	g_nukeEtaShown = -1;
	NukeEnsureText();
	BroadcastBN(hPlayer.GetPlayerName() + " 发射了强化核弹，3 秒后全图轰炸！",
		hPlayer.GetPlayerName() + " launched an enhanced nuke: full-map strike in 3 seconds!");
}

// ============================================================
//  核弹倒计时红字 (复刻原 asrd_nuke: game_text 实体, channel 5,
//  红色居中偏上, 每秒刷新 "呼叫战术核弹 ETA n 秒", 逐玩家 Display 全员可见)
// ============================================================
function NukeEnsureText()
{
	if (g_nukeText != null && g_nukeText.IsValid())
	{
		return g_nukeText;
	}
	local t = Entities.CreateByClassname("game_text");
	if (t == null)
	{
		return null;
	}
	t.__KeyValueFromString("targetname", "asrd_nuke_eta");
	t.__KeyValueFromInt("spawnflags", 0);
	t.__KeyValueFromInt("channel", 5);
	t.__KeyValueFromFloat("x", -1.0);    // -1 = 水平居中
	t.__KeyValueFromFloat("y", 0.10);
	t.__KeyValueFromInt("effect", 0);
	t.__KeyValueFromString("color", "255 0 0");
	t.__KeyValueFromFloat("fadein", 0.05);
	t.__KeyValueFromFloat("fadeout", 0.1);
	t.__KeyValueFromFloat("holdtime", 1.0);
	t.Spawn();
	g_nukeText = t;
	return t;
}

function NukeKillText()
{
	if (g_nukeText != null)
	{
		if (g_nukeText.IsValid())
		{
			DoEntFire("!self", "Kill", "", 0, null, g_nukeText);
		}
		g_nukeText = null;
	}
	g_nukeEtaShown = -1;
}

function TickNukeEta(now)
{
	if (g_nukeAt <= 0)
	{
		return;
	}
	local eta = (g_nukeAt - now + 0.9).tointeger();
	if (eta < 1)
	{
		eta = 1;
	}
	if (eta == g_nukeEtaShown)
	{
		return;
	}
	g_nukeEtaShown = eta;
	local t = NukeEnsureText();
	if (t == null)
	{
		return;
	}
	t.__KeyValueFromString("message", "战术核弹 ETA " + eta + " 秒 Tactical Nuke ETA " + eta + "s");
	local p = null;
	while ((p = Entities.FindByClassname(p, "player")) != null)
	{
		EntFireByHandle(t, "Display", "", 0, p, null);
	}
}

// 引爆时的全屏白色炫光 (复刻原 asrd_nuke 的 ScreenFlashAll: Fade 用户消息
// FFADE_IN 全白 -> 淡出; 此处用 env_fade 实体实现, 不设 ONLYONE 即全员可见)
function NukeFlash()
{
	local f = Entities.CreateByClassname("env_fade");
	if (f == null)
	{
		return;
	}
	f.__KeyValueFromInt("spawnflags", 1);          // 1 = FADE_IN (从全白淡出到正常画面)
	f.__KeyValueFromFloat("duration", 2.0);        // 淡出时长 (原插件 512/255 秒 ≈ 2)
	f.__KeyValueFromFloat("holdtime", 1.0);        // 全白保持 (原插件 256/255 秒 ≈ 1)
	f.__KeyValueFromString("rendercolor", "255 244 180");   // 白中带黄 (原插件同款颜色)
	f.__KeyValueFromInt("renderamt", 255);
	f.Spawn();
	EntFireByHandle(f, "Fade", "", 0, null, null);
	EntFireByHandle(f, "Kill", "", 3.5, null, null);
}

// ============================================================
//  增强武器 (复刻原插件的掉落增强: 染色标记 + 弹匣/备弹写满 + 电锯转速)
//  伤害倍率部分由 challenges/asrd_points.txt 的 convars 块全局下发
// ============================================================
function SpawnWeaponEnhanced(hPlayer, cls, dist)
{
	local wpn = SpawnNear(hPlayer, cls, dist);
	if (wpn == null || !(cls in WEAPON_ENH))
	{
		return wpn;
	}
	local enh = WEAPON_ENH[cls];
	if (enh.clip1 >= 0)
	{
		TrySetInt(wpn, "m_iClip1", enh.clip1);
	}
	if (enh.clip2 >= 0)
	{
		TrySetInt(wpn, "m_iClip2", enh.clip2);
	}
	if (enh.ammo1 >= 0)
	{
		TrySetInt(wpn, "m_iPrimaryAmmoCount", enh.ammo1);   // 拾取时加入弹药池的备弹 (原 railgun 插件同款写法)
	}
	if (enh.ammo2 >= 0)
	{
		TrySetInt(wpn, "m_iSecondaryAmmoCount", enh.ammo2);
	}
	if (enh.tint != null)
	{
		g_tintWpn[wpn.entindex()] <- { r = enh.tint[0], g = enh.tint[1], b = enh.tint[2] };
	}
	return wpn;
}

function TintColorValue(c)
{
	return (c.r & 255) | ((c.g & 255) << 8) | ((c.b & 255) << 16) | (255 << 24);
}

function TickEnhancedWeapons(now)
{
	// 1) 重涂染色 (增强武器)
	local del = [];
	foreach (idx, c in g_tintWpn)
	{
		local ent = EntIndexToHScript(idx);
		if (ent == null || !ent.IsValid())
		{
			del.append(idx);
			continue;
		}
		TrySetInt(ent, "m_clrRender", TintColorValue(c));
	}
	foreach (idx in del)
	{
		delete g_tintWpn[idx];
	}

	// 2) 增强电锯: 手持标记电锯且按住攻击键时, 锯片转速 x3 (原 asrd_chainsaw_turbo 的 m_flPlaybackRate 方案)
	local p = null;
	while ((p = Entities.FindByClassname(p, "player")) != null)
	{
		local m = GetMarineOfPlayer(p);
		if (m == null || m.GetHealth() <= 0)
		{
			continue;
		}
		local w = TryGetEntity(m, "m_hActiveWeapon");
		if (w == null || !w.IsValid())
		{
			continue;
		}
		if (!(w.entindex() in g_tintWpn) || w.GetClassname() != "asw_weapon_chainsaw")
		{
			continue;
		}
		local buttons = TryGetInt(p, "m_nButtons", 0);
		local rate = ((buttons & 1) != 0) ? CHAINSAW_TURBO_MULT : 1.0;   // 1 = IN_ATTACK
		TrySetFloat(w, "m_flPlaybackRate", rate);
	}
}

// ============================================================
//  增强电锯 / AVK 开镜对门补伤
//  门 (asw_door) 不是 CBaseCombatCharacter, 伤害钩子 OnTakeDamage_Alive_Any
//  收不到它, 只能按门"实际掉血"额外扣血。
//  - 电锯: 手持标记电锯锯门时再补 4 份 (合计 5 倍), 最低留 1 点。
//  - AVK: 引擎在门里主动扣掉 zoomed bonus (asw_door.cpp:1251-1256),
//    开镜对门只吃 600; 这里检测开镜开火, 对视线对准的门补回 3400。
//    腰射不补, 仍按 600 结算。
// ============================================================
function TickChainsawDoor()
{
	local hit = {};

	local d = null;
	while ((d = Entities.FindByClassname(d, "asw_door")) != null)
	{
		if (d == null || !d.IsValid())
			continue;
		local idx = d.entindex();
		local hp = 0;
		try { hp = d.GetHealth(); } catch (e) { continue; }
		local last = hp;
		if (idx in g_doorHp)
			last = g_doorHp[idx];
		g_doorHp[idx] <- hp;
		if (last > hp)
			hit[idx] <- { ent = d, hp = hp, delta = last - hp };
	}

	// 找正在锯门的增强电锯玩家, 以及本帧开火的开镜 AVK 玩家
	local saw = [];
	local snipers = [];
	local shotguns = [];
	local p = null;
	while ((p = Entities.FindByClassname(p, "player")) != null)
	{
		local m = GetMarineOfPlayer(p);
		if (m == null || m.GetHealth() <= 0)
			continue;
		local w = TryGetEntity(m, "m_hActiveWeapon");
		if (w == null || !w.IsValid())
			continue;
		local cls = w.GetClassname();
		if (cls == "asw_weapon_chainsaw")
		{
			if (!(w.entindex() in g_tintWpn))
				continue;
			local buttons = TryGetInt(p, "m_nButtons", 0);
			if ((buttons & 1) == 0)   // 1 = IN_ATTACK
				continue;
			saw.append({ pos = m.GetOrigin(), marine = m });
		}
		else if (cls == "asw_weapon_sniper_rifle")
		{
			local clip = TryGetInt(w, "m_iClip1", -1);
			local widx = w.entindex();
			if (clip < 0)
				continue;
			local prev = (widx in g_sniperClip) ? g_sniperClip[widx] : clip;
			g_sniperClip[widx] <- clip;
			if (prev - clip != 1)          // 本帧没开火 (换弹/回填会让 clip 变大)
				continue;
			if (TryGetInt(w, "m_bZoomed", 0) == 0)
				continue;                  // 腰射不补, 保持 600
			local eye = m.GetOrigin() + Vector(0, 0, 64);
			local ang = Vector(0, 0, 0);
			try { ang = NetProps.GetPropVector(p, "m_angEyeAngles"); } catch (e) {}
			local yaw = ang.y * 0.0174533;
			local pitch = ang.x * 0.0174533;
			snipers.append({ eye = eye, fwd = Vector(cos(yaw) * cos(pitch), sin(yaw) * cos(pitch), -sin(pitch)), marine = m });
		}
		else if (cls == "asw_weapon_combat_rifle")
		{
			// 22A4-2 下挂霰弹: 引擎对门把 DMG_BUCKSHOT 硬编码 x0.42 (asw_door.cpp:1230-1233),
			// 而打虫由伤害钩子固定成 126/弹丸 -> 打门只有 GetWeaponDamage()*6*0.42。
			// 这里只检测副弹匣 -1 (本帧打了霰弹), 开一个 0.3 秒补伤窗口;
			// 具体补多少由 TickChainsawDoor 按门的实际掉血折算颗数, 不依赖视线夹角。
			local clip2 = TryGetInt(w, "m_iClip2", -1);
			local widx2 = w.entindex();
			if (clip2 < 0)
				continue;
			local prev2 = (widx2 in g_crShotgunClip) ? g_crShotgunClip[widx2] : clip2;
			g_crShotgunClip[widx2] <- clip2;
			if (prev2 - clip2 != 1)
				continue;
			local eye2 = m.GetOrigin() + Vector(0, 0, 64);
			local ang2 = Vector(0, 0, 0);
			try { ang2 = NetProps.GetPropVector(p, "m_angEyeAngles"); } catch (e2) {}
			local yaw2 = ang2.y * 0.0174533;
			local pitch2 = ang2.x * 0.0174533;
			shotguns.append({ eye = eye2, fwd = Vector(cos(yaw2) * cos(pitch2), sin(yaw2) * cos(pitch2), -sin(pitch2)) });
			g_crShotgunPending = Time() + 0.3;   // 门血量变化可能晚一拍才被看到, 留 0.3 秒窗口
			g_crShotgunOwner = m;
		}
		else if (cls == "asw_weapon_vindicator")
		{
			// M42 复仇者: 弹匣在 PO_INF_WEAPON 里被无限补满, clip1 看不出开火,
			// 改用"手持该武器 + 按住开火键"判定。门吃 DMG_BUCKSHOT x0.42, 同样要补齐。
			local buttons2 = TryGetInt(p, "m_nButtons", 0);
			if ((buttons2 & 1) == 0)
				continue;
			g_vinPending = Time() + 0.4;
			g_vinOwner = m;
		}
	}
	if (hit.len() <= 0)
		return;
	if (saw.len() <= 0 && snipers.len() <= 0 && shotguns.len() <= 0
		&& Time() > g_crShotgunPending && Time() > g_vinPending)
		return;

	foreach (idx, it in hit)
	{
		if (it.hp <= 1)
			continue;
		local dpos = it.ent.GetOrigin();
		local extra = 0.0;
		local useTakeDamage = false;
		local tdOwner = null;
		local tdType = 2;   // 2 = DMG_BULLET; AVK 补伤必须用 0 (见下)
		foreach (s in saw)
		{
			if ((dpos - s.pos).Length() <= 160)
			{
				extra = it.delta * 4;   // 引擎已扣 1 份, 再补 4 份 = 合计 5 倍 (与 CHAINSAW_DAMAGE_MULT 一致)
				// 走 TakeDamage 才会显示数字; 电锯本身打的就是 DMG_SLASH(4), 门不减免
				tdType = 4;
				tdOwner = s.marine;
				useTakeDamage = true;
				break;
			}
		}
		if (extra <= 0.0 && snipers.len() > 0 && it.delta <= 650)
		{
			// 开镜 AVK 对门被引擎扣掉 3400; 用视线夹角排除"朝别处开枪"
			foreach (s in snipers)
			{
				local toDoor = dpos - s.eye;
				local dist = toDoor.Length();
				if (dist > 1 && dist < 6000 && (toDoor.Dot(s.fwd) / dist) > 0.7)
				{
					extra = SNIPER_DOOR_BONUS;
					// 必须用 DMG_GENERIC(0): 门的 DMG_BULLET 分支会对开镜狙击手
					// 再扣一次 zoomed bonus (asw_door.cpp:1251-1256), 用 2 会把补伤清零。
					tdType = 0;
					tdOwner = s.marine;
					useTakeDamage = true;
					break;
				}
			}
		}
		if (extra <= 0.0 && g_crShotgunPending > 0.0 && Time() <= g_crShotgunPending)
		{
			// 下挂霰弹: 门对 DMG_BUCKSHOT 硬编码 x0.42 (asw_door.cpp:1230-1233), 每颗只掉
			// floor(GetWeaponDamage()*6*0.42) = 75 (30 -> 180 -> 75.6, 整数截断)。
			// 不依赖视线夹角 (门的 GetOrigin 是基部, 命中点常偏离), 直接用掉血折算命中颗数,
			// 再把这一发补齐到 126/颗。14 颗全中: 1050 -> 1764。
			local baseDmg = 30.0;
			try { baseDmg = Convars.GetFloat("rd_combat_rifle_dmg_base"); } catch (eB) {}
			if (baseDmg <= 0.0) { baseDmg = 30.0; }
			local pelletDoor = floor(baseDmg * 6.0 * 0.42);   // 门每颗实际按整数截断 (75.6 -> 75)
			if (pelletDoor < 1.0) { pelletDoor = 1.0; }
			local pellets = (it.delta / pelletDoor).tointeger();
			if (pellets >= 1 && pellets <= 14)
			{
				local target = pellets.tofloat() * COMBAT_RIFLE_SHOTGUN_PELLET_DMG;
				if (target > it.delta)
				{
					extra = target - it.delta;
					g_crShotgunPending = 0.0;   // 这一发只补一次
					useTakeDamage = true;
					tdOwner = g_crShotgunOwner;
				}
			}
		}
		if (extra <= 0.0 && g_vinPending > 0.0 && Time() <= g_vinPending)
		{
			// M42 复仇者: 每颗 raw = rd_vindicator_dmg_base (45), 门只吃 floor(45*0.42)=18;
			// 按掉血折算命中颗数后补齐到 颗数 x 45, 与打虫一致。
			local vinBase = 45.0;
			try { vinBase = Convars.GetFloat("rd_vindicator_dmg_base"); } catch (eV1) {}
			if (vinBase <= 0.0) { vinBase = 45.0; }
			local vinPellet = floor(vinBase * 0.42);
			if (vinPellet < 1.0) { vinPellet = 1.0; }
			local vinCount = (it.delta / vinPellet).tointeger();
			if (vinCount >= 1 && vinCount <= 16)
			{
				local vinTarget = vinCount.tofloat() * vinBase;
				if (vinTarget > it.delta)
				{
					extra = vinTarget - it.delta;
					g_vinPending = 0.0;
					useTakeDamage = true;
					tdOwner = g_vinOwner;
				}
			}
		}
		if (extra <= 0.0)
			continue;
		if (useTakeDamage)
		{
			// 必须走 TakeDamage: 引擎在 CASW_Door::OnTakeDamage 末尾调 UTIL_RD_HitConfirm
			// (asw_door.cpp:1373) 才会给客户端发 RDHitConfirm -> 显示伤害数字。
			// 直接写 m_iHealth 只改血量、不产生伤害事件, 数字会停在引擎那份 (1050)。
			g_doorHp[idx] = it.hp - extra;
			try { it.ent.TakeDamage(extra, tdType, tdOwner); } catch (eTD) {}
			continue;
		}
		local hp = it.hp - extra;
		if (hp < 1)
			hp = 1;
		try { NetProps.SetPropInt(it.ent, "m_iHealth", hp); } catch (e) {}
		g_doorHp[idx] = hp;
	}
}

// ============================================================
//  Laidback Potato 弹药系统 (每 0.1 秒检查一次)
//  - PO_INF_WEAPON 内的武器弹匣始终补满 (无限弹匣)
//  - 其余武器按 PO_REGEN_INTERVAL 逐发回填 (弹药耗尽后自动恢复)
//  - 副弹匣 (下挂榴弹等) 按 PO_REGEN_INTERVAL2 回填
//  - 单弹匣武器套用 Potato 的弹匣容量惩罚
// ============================================================
function TickPotatoAmmo(now)
{
	if (now < g_poAt)
	{
		return;
	}
	g_poAt = now + PO_REFILL_TICK;

	// 场上跳雷清点 + 回收贴附在门/道具上的跳雷
	// 引擎在跳雷贴到非世界实体时会把它注册进全局实体监听者列表 (asw_laser_mine.cpp:329-333),
	// 该列表第 9 条扩容会踩坏内存直接崩服 (2026-11-15 三次转储都停在 tier0+0x18EDC)。
	// 注册动作脚本拦不住, 只能在下一拍 (0.1 秒) 立刻 Kill: 删除时 UpdateOnRemove ->
	// StopLoopingSounds -> RemoveListenerEntity, 监听者随之移除。
	local lmCount = 0;
	local lmRefunded = {};
	local lme = null;
	while ((lme = Entities.FindByClassname(lme, "asw_laser_mine")) != null)
	{
		if (lme == null || !lme.IsValid())
		{
			continue;
		}

		local lmparent = null;
		try { lmparent = lme.GetMoveParent(); } catch (eP) { lmparent = null; }
		if (lmparent != null && lmparent.IsValid())
		{
			// 贴附雷: 先返还弹药 (一发 3 颗, 每次投掷最多补 1 发), 再移除
			local lmowner = null;
			try { lmowner = lme.GetOwner(); } catch (eO) { lmowner = null; }
			if (lmowner != null && lmowner.IsValid())
			{
				local oidx = lmowner.entindex();
				if (!(oidx in lmRefunded))
				{
					lmRefunded[oidx] <- true;
					local lw = null;
					for (lw = lmowner.FirstMoveChild(); lw != null; lw = lw.NextMovePeer())
					{
						if (lw == null || !lw.IsValid())
						{
							continue;
						}
						if (lw.GetClassname() == "asw_weapon_laser_mines")
						{
							local capAmmo = 3;
							if ("asw_weapon_laser_mines" in PO_AMMO_COUNT)
							{
								capAmmo = PO_AMMO_COUNT["asw_weapon_laser_mines"];
							}
							if (lw.Clip1() < capAmmo)
							{
								lw.SetClip1(lw.Clip1() + 1);
							}
							break;
						}
					}
				}
				if (now >= g_lmStickAt)
				{
					g_lmStickAt = now + 3.0;
					local pc = null;
					try { pc = lmowner.GetCommander(); } catch (eC) { pc = null; }
					ReplyBN(pc, LASER_MINE_STICK_MSG_CN, LASER_MINE_STICK_MSG_EN);
				}
			}
			try { EntFireByHandle(lme, "Kill", "", 0, null, null); } catch (eK) {}
			continue;
		}

		lmCount++;
	}
	g_lmFieldCount = lmCount;

	local m = null;
	while ((m = Entities.FindByClassname(m, "asw_marine")) != null)
	{
		if (m == null || !m.IsValid() || m.GetHealth() <= 0)
		{
			continue;
		}

		local w = null;
		for (w = m.FirstMoveChild(); w != null; w = w.NextMovePeer())
		{
			if (w == null || !w.IsValid())
			{
				continue;
			}

			local cls = w.GetClassname();
			local idx = w.entindex();
			// 用 try 探测, 不用 `"GetMaxClip1" in w`: 后者依赖 VScript 的 in 运算符对
			// 实体句柄的行为, 一旦判假/抛错整个循环就中断, 弹药系统会整体失效
			// (表现: 步枪弹匣开始掉、35 式弹匣只剩引擎默认的 4 发)。
			local maxClip1 = 0;
			local okClip1 = true;
			try { maxClip1 = w.GetMaxClip1(); } catch (e1) { okClip1 = false; }
			// AS:RD (INFESTED_DLL) 的 CBaseCombatWeapon::GetMaxClip1() 恒返回 0
			// (basecombatweapon_shared.cpp:338-346), 武器 txt 也不再写 clip_size,
			// 所以 0 不代表"没有弹匣"。只有需要无限弹匣的武器在这里换用
			// GetMaxAmmo1() (= AmmoDef::MaxCarry, basecombatweapon_shared.cpp:2433-2443)
			// 或 PO_AMMO_COUNT 的自定义上限; 其余武器维持原来的跳过行为, 弹药机制不变。
			local bUnlimited = (cls in PO_INF_WEAPON) || cls == "asw_weapon_minigun";
			if (okClip1 && maxClip1 < 1)
			{
				if (!bUnlimited)
				{
					continue;
				}
				if (cls in PO_AMMO_COUNT)
				{
					// 加特林: m_iClip1 是半单位且是 8bit 网络属性 (SendPropIntWithMinusOneFlag, 上限 254),
					// 必须用 PO_AMMO_COUNT 的 250 (视觉 500 发), 不能再 x2 -> 会溢出到客户端,
					// 表现为客户端弹匣数错乱、有开火预告却没真正出弹。
					maxClip1 = PO_AMMO_COUNT[cls];
				}
				else
				{
					try { maxClip1 = w.GetMaxAmmo1(); } catch (eCap) { maxClip1 = 0; }
				}
			}
			// m_iClip1 是 SendPropIntWithMinusOneFlag(8): 可表示 -1..254。超过 254 会溢出,
			// 客户端拿到的弹匣数与服务器不一致 (表现: 有开火动作/声音却没子弹)。
			if (maxClip1 > 254)
			{
				maxClip1 = 254;
			}
			if (!okClip1 || maxClip1 < 1)
			{
				continue;
			}

			// 跳雷投掷是"按下后延迟 0.2 秒才 m_iClip1 -= 1" (asw_weapon_laser_mines.cpp:320),
			// 闸门若在这 0.2 秒内清零, 延迟投掷会把弹匣压成 -1, HUD 就会显示负数; 统一夹回 0
			if (cls == "asw_weapon_laser_mines" && w.Clip1() < 0)
			{
				w.SetClip1(0);
			}

			// 跳雷闸门: 场上已达上限 -> 清空弹匣阻止继续部署 (本拍不参与回填)
			if (cls == "asw_weapon_laser_mines" && g_lmFieldCount >= LASER_MINE_FIELD_MAX)
			{
				if (w.Clip1() != 0)
				{
					w.SetClip1(0);
				}
				g_poLast[idx] = 0;
				g_poNext[idx] = now + PO_REFILL_TICK;
				if (now >= g_lmGateAt)
				{
					g_lmGateAt = now + 3.0;
					local gp = null;
					try { gp = m.GetCommander(); } catch (eG) { gp = null; }
					ReplyBN(gp, LASER_MINE_GATE_MSG_CN, LASER_MINE_GATE_MSG_EN);
				}
				continue;
			}

			// 加特林独立子弹不消耗: 不通过 PO_INF_WEAPON 表, 避免影响其他武器
			if (cls == "asw_weapon_minigun")
			{
				if (w.Clip1() < maxClip1)
				{
					w.SetClip1(maxClip1);
				}
				// 防"卡壳": 引擎 PrimaryAttack 里
				//   fireRate = m_flFireRate / MAX(spin, threshold)          (asw_weapon_minigun.cpp:213)
				// 转速掉到 0.01 附近时这值会被放大到好几秒; 而 ItemPostFrame 只有在
				//   m_flNextPrimaryAttack <= curtime                        (asw_weapon_shared.cpp:447)
				// 时才会再调 PrimaryAttack, 一次跳进未来就会长时间"有声音没子弹"(弹匣还是满的)。
				// 这里按住开火时把转速钉回 1.0, 并把异常遥远的攻击时刻拉回当前。
				local cmd = null;
				try { cmd = m.GetCommander(); } catch (eCmd) { cmd = null; }
				local holding = false;
				if (cmd != null && cmd.IsValid())
				{
					try { holding = (NetProps.GetPropInt(cmd, "m_nButtons") & 1) != 0; } catch (eBtn) { holding = false; }
				}
				if (holding)
				{
					local reloading = false;
					try { reloading = NetProps.GetPropInt(w, "m_bInReload") != 0; } catch (eRel) { reloading = false; }
					if (!reloading)
					{
						local spin = 0.0;
						try { spin = NetProps.GetPropFloat(w, "m_flSpinRate"); } catch (eSp) { spin = 0.0; }
						if (spin < 0.99)
						{
							try { NetProps.SetPropFloat(w, "m_flSpinRate", 1.0); } catch (eSp2) {}
						}
						local nxt = 0.0;
						try { nxt = NetProps.GetPropFloat(w, "m_flNextPrimaryAttack"); } catch (eNp) { nxt = 0.0; }
						if (nxt > now + 0.35)
						{
							try { NetProps.SetPropFloat(w, "m_flNextPrimaryAttack", now); } catch (eNp2) {}
						}
					}
				}
				continue;
			}
			if (cls in PO_INF_WEAPON)
			{
				if (w.Clip1() < maxClip1)
				{
					w.SetClip1(maxClip1);
				}
			}
			else
			{
				local maxAmmo = w.GetMaxAmmo1();
				if (maxAmmo < maxClip1)
				{
					maxAmmo = maxClip1;
				}

				local capClip = maxClip1;
				local clips = maxAmmo / maxClip1;
				if (clips < PO_NOCLIP_PENALTY)
				{
					if (cls in PO_AMMO_COUNT)
					{
						capClip = PO_AMMO_COUNT[cls];
					}
					else
					{
						local scaled = ceil(maxClip1 * (1.0 - PO_SINGLE_CLIP_PENALTY / clips));
						capClip = scaled.tointeger();
					}
				}
				if (capClip < 1)
				{
					capClip = 1;
				}
				if (w.Clip1() > capClip)
				{
					w.SetClip1(capClip);
				}

				local rate = (cls in PO_REGEN_INTERVAL) ? PO_REGEN_INTERVAL[cls] : 50;
				// 表内有精确秒/发就用它, 否则按"总秒数 / 总弹药"折算
				local perShot = (cls in PO_REGEN_PERSHOT) ? PO_REGEN_PERSHOT[cls] : (rate.tofloat() / maxAmmo);
				// 开火后延迟: 手雷/护甲类 0 秒, 枪械类 5 秒 (与 Potato regenDelay 一致)
				local delay0 = (cls in PO_REGEN_DELAY) ? PO_REGEN_DELAY[cls].tofloat() : PO_DEFAULT_REGEN_DELAY;

				if (!(idx in g_poNext))
				{
					// 首次拿到这件装备时直接把弹匣补到上限 (只在这个武器实体第一次被看到时做一次,
					// 后续激活/开火不会再补, 不会变成无限弹药):
					//   35 式泵动霰弹枪 — 引擎给新枪的 m_iClip1 是原版 4 发, 本挑战把弹匣上限
					//     提到 16 (PO_AMMO_COUNT), 不补的话只能靠逐发回填慢慢涨到 16;
					//   V45 电力护甲 — 引擎按 asw_ammo_count_electrified_armor 给数量。挑战 txt 已把它
					//     写成 3, 这里再兜一层: 万一 convar 没吃到 (或旧存档的装备表缓存), 数量会对不上,
					//     首次拿到时直接补到 capClip(3) —— 用户要的是"一拿到就是 3"。
					if ((cls == "asw_weapon_shotgun" || cls == "asw_weapon_electrified_armor") && w.Clip1() < capClip)
					{
						w.SetClip1(capClip);
					}
					g_poNext[idx] <- now + perShot;
					g_poLast[idx] <- w.Clip1();
				}
				else if (w.Clip1() != g_poLast[idx])
				{
					// 刚开过枪: 重置回填计时 (含开火后延迟)
					g_poLast[idx] = w.Clip1();
					g_poNext[idx] = now + delay0 + perShot;
				}
				else if (g_poNext[idx] <= now && w.Clip1() < capClip)
				{
					w.SetClip1(w.Clip1() + 1);
					g_poLast[idx] = w.Clip1();
					g_poNext[idx] = now + PO_REFILL_TICK + perShot;
				}
			}

			// 副弹匣 (下挂榴弹/手雷)
			local clip2max = 0;
			local okClip2 = true;
			try { clip2max = w.GetMaxClip2(); } catch (e2) { okClip2 = false; }
			if (!okClip2) { continue; }
			local cap2 = (cls in PO_UND_COUNT) ? PO_UND_COUNT[cls] : clip2max;
			if (cap2 < 1)
			{
				continue;
			}
			if (w.Clip2() > cap2)
			{
				w.SetClip2(cap2);
			}
			if ((cls in PO_REGEN_INTERVAL2) && w.Clip2() < cap2)
			{
				local rate2 = PO_REGEN_INTERVAL2[cls].tofloat();
				if (!(idx in g_poNext2))
				{
					g_poNext2[idx] <- now + rate2;
					g_poLast2[idx] <- w.Clip2();
				}
				else if (w.Clip2() != g_poLast2[idx])
				{
					g_poLast2[idx] = w.Clip2();
					g_poNext2[idx] = now + rate2;
				}
				else if (g_poNext2[idx] <= now)
				{
					w.SetClip2(w.Clip2() + 1);
					g_poLast2[idx] = w.Clip2();
					g_poNext2[idx] = now + rate2;
				}
			}
		}
	}
}

// ============================================================
//  导轨步枪射速钳制 (原 asrd_railgun 的 fire_interval 方案:
//  弹匣减少视为开火并记录时刻, 每拍把 m_flNextPrimaryAttack 钳到
//  max(当前值, 上次开火 + 0.2); 弹匣空时 (换弹中) 不干预, 保持引擎 1.3 秒节奏)
// ============================================================
function TickRailgun(now)
{
	local w = null;
	while ((w = Entities.FindByClassname(w, "asw_weapon_railgun")) != null)
	{
		if (w == null || !w.IsValid())
		{
			continue;
		}
		local idx = w.entindex();
		local clip = TryGetInt(w, "m_iClip1", -1);
		if (clip < 0)
		{
			continue;
		}
		local prev = (idx in g_railClip) ? g_railClip[idx] : clip;
		if (clip < prev)
		{
			g_railFireAt[idx] <- now;   // 弹匣减少 = 开火了
		}
		g_railClip[idx] <- clip;
		if (clip > 0 && (idx in g_railFireAt))
		{
			local minNext = g_railFireAt[idx] + RAILGUN_FIRE_INTERVAL;
			local cur = 0.0;
			try { cur = NetProps.GetPropFloat(w, "m_flNextPrimaryAttack"); } catch (e) { cur = 0.0; }
			if (cur < minNext)
			{
				TrySetFloat(w, "m_flNextPrimaryAttack", minNext);
			}
		}
	}
	// 清理已销毁武器的跟踪记录
	local live = {};
	w = null;
	while ((w = Entities.FindByClassname(w, "asw_weapon_railgun")) != null)
	{
		if (w != null && w.IsValid())
		{
			live[w.entindex()] <- true;
		}
	}
	foreach (idx, v in g_railClip)
	{
		if (!(idx in live))
		{
			delete g_railClip[idx];
			if (idx in g_railFireAt)
			{
				delete g_railFireAt[idx];
			}
		}
	}
}

// ============================================================
//  K80 单兵防御武器射速 x2 (引擎无 PDW 射速 convar, 只能钳制 m_flNextPrimaryAttack)
// ============================================================
function TickPdwFireRate(now)
{
	// 射速倍率 1.0 = 与原版一致: 完全不动 m_flNextPrimaryAttack
	if (PDW_FIRE_MULT >= 0.999)
	{
		return;
	}
	local w = null;
	while ((w = Entities.FindByClassname(w, "asw_weapon_pdw")) != null)
	{
		if (w == null || !w.IsValid())
		{
			continue;
		}
		local idx = w.entindex();
		if (!(idx in g_pdwFireAt))
		{
			continue;
		}
		// 只把 next 提前, 不推后: 引擎设的是 fireAt + 0.035, 这里钳到 fireAt + 0.0175
		local cap = g_pdwFireAt[idx] + PDW_FIRE_INTERVAL / PDW_FIRE_MULT;
		if (cap > now)
		{
			continue;   // 间隔还没走完, 不干扰引擎
		}
		local cur = 0.0;
		try { cur = NetProps.GetPropFloat(w, "m_flNextPrimaryAttack"); } catch (e) { continue; }
		if (cur > cap)
		{
			TrySetFloat(w, "m_flNextPrimaryAttack", cap);
		}
	}
	// 清理已销毁武器的跟踪记录
	local live = {};
	w = null;
	while ((w = Entities.FindByClassname(w, "asw_weapon_pdw")) != null)
	{
		if (w != null && w.IsValid())
		{
			live[w.entindex()] <- true;
		}
	}
	foreach (idx, v in g_pdwFireAt)
	{
		if (!(idx in live))
		{
			delete g_pdwFireAt[idx];
		}
	}
}

// 22A5 重型突击步枪下挂 (SecondaryAttack -> m_bFastFire) 的冷却
// 引擎 asw_weapon_heavy_rifle_shared.cpp:138 把 m_flNextSecondaryAttack 设为 curtime + 0.5s;
// 22A4-2 战斗步枪下挂霰弹 (asw_weapon_combat_rifle_shared.cpp:231) 为 curtime + 1.0s。
// 本挑战要求两者一致: 检测到副弹匣减少 (用掉一次下挂) 后, 把冷却拉到 1.0s。
function TickHeavyRifleSecondary(now)
{
	local w = null;
	while ((w = Entities.FindByClassname(w, "asw_weapon_heavy_rifle")) != null)
	{
		if (w == null || !w.IsValid())
		{
			continue;
		}
		local idx = w.entindex();
		local clip2 = TryGetInt(w, "m_iClip2", -1);
		if (clip2 < 0)
		{
			continue;
		}
		local prev = (idx in g_hrClip2) ? g_hrClip2[idx] : clip2;
		if (clip2 < prev)
		{
			local cur = 0.0;
			try { cur = NetProps.GetPropFloat(w, "m_flNextSecondaryAttack"); } catch (e) { cur = 0.0; }
			local target = now + HEAVY_RIFLE_SECONDARY_INTERVAL;
			if (cur < target)
			{
				TrySetFloat(w, "m_flNextSecondaryAttack", target);
			}
		}
		g_hrClip2[idx] <- clip2;
	}
	// 清理已销毁武器的跟踪记录
	local live = {};
	local w2 = null;
	while ((w2 = Entities.FindByClassname(w2, "asw_weapon_heavy_rifle")) != null)
	{
		if (w2 != null && w2.IsValid())
		{
			live[w2.entindex()] <- true;
		}
	}
	foreach (idx, v in g_hrClip2)
	{
		if (!(idx in live))
		{
			delete g_hrClip2[idx];
		}
	}
}

// ============================================================
//  HAS42 毁灭者射速 x2 (引擎无射速 convar, 只能钳制 m_flNextPrimaryAttack)
//  原版 m_flFireRate = 0.2s (asw_equipment_list.cpp:386);
//  弹匣减少视为开火, 每拍把 next 提前到 开火时刻 + 0.2/2 = 0.1s。
//  换弹中 (弹匣 0) 不干预, 保持引擎换弹节奏。
// ============================================================

function TickDevastatorFireRate(now)
{
	if (DEVASTATOR_FIRE_MULT >= 0.999)
	{
		return;
	}

	local w = null;
	while ((w = Entities.FindByClassname(w, "asw_weapon_devastator")) != null)
	{
		if (w == null || !w.IsValid())
		{
			continue;
		}
		local idx = w.entindex();
		local clip = TryGetInt(w, "m_iClip1", -1);
		if (clip < 0)
		{
			continue;
		}
		local prev = (idx in g_devClip) ? g_devClip[idx] : clip;
		if (clip < prev)
		{
			g_devFireAt[idx] <- now;   // 弹匣减少 = 开火了
		}
		g_devClip[idx] <- clip;
		if (clip > 0 && (idx in g_devFireAt))
		{
			local cap = g_devFireAt[idx] + DEVASTATOR_FIRE_INTERVAL / DEVASTATOR_FIRE_MULT;
			if (cap > now)
			{
				continue;   // 半间隔还没走完, 不干扰引擎
			}
			local cur = 0.0;
			try { cur = NetProps.GetPropFloat(w, "m_flNextPrimaryAttack"); } catch (e) { continue; }
			if (cur > cap)
			{
				TrySetFloat(w, "m_flNextPrimaryAttack", cap);
			}
		}
	}
	// 清理已销毁武器的跟踪记录
	local live = {};
	w = null;
	while ((w = Entities.FindByClassname(w, "asw_weapon_devastator")) != null)
	{
		if (w != null && w.IsValid())
		{
			live[w.entindex()] <- true;
		}
	}
	foreach (idx, v in g_devClip)
	{
		if (!(idx in live))
		{
			delete g_devClip[idx];
			if (idx in g_devFireAt)
			{
				delete g_devFireAt[idx];
			}
		}
	}
}

// ============================================================
//  精英虫生成 (供 TickMutate 原位替换用)
// ============================================================
// kv 可选: 生成前写入的 KeyValue (字符串->字符串), 只对 Spawn 前的实体有效
function SpawnAlien(cls, org, kv = null)
{
	local alien = Entities.CreateByClassname(cls);
	if (alien == null)
	{
		return null;
	}
	if (kv != null)
	{
		foreach (k, v in kv)
		{
			try { alien.__KeyValueFromString(k, v); } catch (e) {}
		}
	}
	alien.SetOrigin(org);
	alien.SetAngles(0, RandomFloat(0.0, 360.0), 0);
	alien.Spawn();
	try { alien.Activate(); } catch (e) {}
	return alien;
}

// ============================================================
//  生成物品
// ============================================================
function SpawnNear(hPlayer, cls, dist)
{
	local hMarine = GetMarineOfPlayer(hPlayer);
	if (hMarine == null)
	{
		return null;
	}

	local fwd = hMarine.GetForwardVector();
	local org = hMarine.GetOrigin();
	local pos = Vector(org.x + fwd.x * dist, org.y + fwd.y * dist, org.z + 12.0);

	local ent = Entities.CreateByClassname(cls);
	if (ent == null)
	{
		return null;
	}
	ent.SetOrigin(pos);
	ent.SetAngles(0, 0, 0);
	ent.Spawn();
	try { ent.Activate(); } catch (e) {}
	return ent;
}

function BuySentry(hPlayer, opt)
{
	local hMarine0 = GetMarineOfPlayer(hPlayer);
	if (hMarine0 == null)
	{
		ReplyBN(hPlayer, "你当前没有陆战队员", "You have no marine right now");
		return;
	}
	local cls = (opt == "1") ? "asw_pickup_sentry_cannon" : "asw_pickup_sentry";
	if (!Pay(COST_SENTRY, hPlayer))
	{
		return;
	}
	// 手工生成: BulletsInGun 必须在 Spawn() 前写入 (原插件 asrd_sentry_enhancer.sp:2203:
	// 拾取箱默认近乎空弹 BulletsInGun=1, 拾取后部署会提示"弹药耗尽"而无法部署)
	local fwd = hMarine0.GetForwardVector();
	local org = hMarine0.GetOrigin();
	local ent = Entities.CreateByClassname(cls);
	if (ent == null)
	{
		g_points += COST_SENTRY;
		ReplyBN(hPlayer, "生成哨戒塔箱失败，积分已退还", "Failed to spawn sentry box, points refunded");
		return;
	}
	ent.SetOrigin(Vector(org.x + fwd.x * 60.0, org.y + fwd.y * 60.0, org.z + 12.0));
	ent.SetAngles(0, 0, 0);
	try { ent.__KeyValueFromInt("BulletsInGun", (opt == "1") ? SENTRY_CANNON_AMMO : SENTRY_MG_AMMO); } catch (e) {}
	ent.Spawn();
	try { ent.Activate(); } catch (e) {}
	BroadcastBN(hPlayer.GetPlayerName() + " 购买了" + ((opt == "1") ? "炮塔" : "机枪塔") + "哨戒塔箱",
		hPlayer.GetPlayerName() + " bought a " + ((opt == "1") ? "cannon" : "machine gun") + " sentry box");
}

// ============================================================
//  哨戒塔增强 (伤害 x2 见 OnTakeDamage 钩子 + txt 炮塔 ConVar; 此处每拍):
//    弹药 x4 (首次见到塔时记录原版 m_iMaxAmmo 再放大, 并把当前弹药补满)
//    射速 x2 (引擎开火时重设 m_fNextFireTime, 检测其跳变后把剩余间隔压缩为 1/2)
// ============================================================
// 门 (asw_door) 不是 CBaseCombatCharacter, 引擎不会调 VScript 的 OnTakeDamage_Alive_Any
// (basecombatcharacter.cpp:2304), 所以伤害钩子里的武器增强对门一律无效。
// 改为: 追踪增强武器的投射物, 在它消失(爆炸/命中)时给附近门补足伤害。
function TickDoorBall()
{
	local seenB = {};
	local b = null;
	while ((b = Entities.FindByClassname(b, "prop_combine_ball")) != null)
	{
		if (b == null || !b.IsValid())
		{
			continue;
		}
		local idx = b.entindex();
		seenB[idx] <- true;
		g_balls[idx] <- b.GetOrigin();
	}
	foreach (idx, pos in g_balls)
	{
		if (idx in seenB)
		{
			continue;
		}
		DoorBurst(pos, 400.0, AR2_BALL_DAMAGE);
		delete g_balls[idx];
	}

	local seenR = {};
	local r = null;
	while ((r = Entities.FindByClassname(r, "asw_rocket")) != null)
	{
		if (r == null || !r.IsValid())
		{
			continue;
		}
		local ridx = r.entindex();
		seenR[ridx] <- true;
		g_rockets[ridx] <- r.GetOrigin();
	}
	foreach (ridx, rpos in g_rockets)
	{
		if (ridx in seenR)
		{
			continue;
		}
		DoorBurst(rpos, 220.0, 120.0);
		delete g_rockets[ridx];
	}
}

// 对 pos 半径内的门补足伤害: 门血量 1800/2400, 补足后最低留 1 点
// (直接写 0 不会触发门的倒塌逻辑, 留 1 血玩家再补一枪即倒)
function DoorBurst(pos, radius, dmg)
{
	local d = null;
	while ((d = Entities.FindByClassname(d, "asw_door")) != null)
	{
		if (d == null || !d.IsValid() || d.GetHealth() <= 0)
		{
			continue;
		}
		if ((d.GetOrigin() - pos).Length() > radius)
		{
			continue;
		}
		local hp = d.GetHealth() - dmg;
		if (hp < 1)
		{
			hp = 1;
		}
		try { NetProps.SetPropInt(d, "m_iHealth", hp); } catch (e) {}
	}
}

function TickSentry()
{
	local now = Time();
	local b = null;
	while ((b = Entities.FindByClassname(b, "asw_sentry_base")) != null)
	{
		if (b == null || !b.IsValid() || b.GetHealth() <= 0)
		{
			continue;
		}
		local bidx = b.entindex();
		if (!(bidx in g_sentryEnh))
		{
			g_sentryEnh[bidx] <- true;
			try
			{
				local maxa = NetProps.GetPropInt(b, "m_iMaxAmmo");
				if (maxa > 0)
				{
					NetProps.SetPropInt(b, "m_iMaxAmmo", maxa * SENTRY_AMMO_MULT);
					b.SetAmmo(maxa * SENTRY_AMMO_MULT);
				}
			}
			catch (e) {}
		}
		// 射速: 炮口实体要等装配完成才出现
		local top = null;
		try { top = b.GetSentryTop(); } catch (e) { top = null; }
		if (top == null || !top.IsValid())
		{
			continue;
		}
		local tidx = top.entindex();
		local nf = 0.0;
		try { nf = NetProps.GetPropFloat(top, "m_fNextFireTime"); } catch (e) { continue; }
		if (!(tidx in g_sentryFire))
		{
			g_sentryFire[tidx] <- nf;   // 首次只记录基准, 不压缩
			continue;
		}
		if (nf != g_sentryFire[tidx])
		{
			// 引擎刚更新了下次开火时间 (开火瞬间) -> 剩余间隔压缩为 1/2
			if (nf > now)
			{
				local comp = now + (nf - now) / SENTRY_RATE_MULT;
				try { NetProps.SetPropFloat(top, "m_fNextFireTime", comp); } catch (e) {}
				g_sentryFire[tidx] <- comp;
			}
			else
			{
				g_sentryFire[tidx] <- nf;
			}
		}
	}
}

// 哨戒塔部署加速: 未装配的 asw_sentry_base 装配进度预置到 99.9%,
// 玩家按住 E 后 NPCUsing 第一拍 (deltatime/7) 就跨过 1.0 完成装配并生成炮头
function TickSentryFastBuild()
{
	local b = null;
	while ((b = Entities.FindByClassname(b, "asw_sentry_base")) != null)
	{
		if (b == null || !b.IsValid())
		{
			continue;
		}
		try
		{
			if (NetProps.GetPropBool(b, "m_bAssembled"))
			{
				continue;
			}
			if (NetProps.GetPropFloat(b, "m_fAssembleProgress") < SENTRY_FAST_ASSEMBLE)
			{
				NetProps.SetPropFloat(b, "m_fAssembleProgress", SENTRY_FAST_ASSEMBLE);
			}
		}
		catch (e) {}
	}
}

// 哨戒塔拆卸加速: 原版要按住 E 满 2 秒 (asw_player_shared.h:20) 才判定 ASW_USE_HOLD_RELEASE_FULL。
// 玩家按住的实体是已装配的哨戒塔、且已按住 SENTRY_DISMANTLE_HOLD 秒时,
// 把玩家网络属性 m_flUseKeyDownTime 往前推, 让 "curtime - 按下时刻 >= 2.0" 立刻成立
function TickSentryFastDismantle()
{
	local now = Time();
	local p = null;
	while ((p = Entities.FindByClassname(p, "player")) != null)
	{
		if (p == null || !p.IsValid())
		{
			continue;
		}
		local holdEnt = null;
		local t0 = 0.0;
		try
		{
			holdEnt = NetProps.GetPropEntity(p, "m_hUseKeyDownEnt");
			t0 = NetProps.GetPropFloat(p, "m_flUseKeyDownTime");
		}
		catch (e) { continue; }
		if (holdEnt == null || !holdEnt.IsValid() || holdEnt.GetClassname() != "asw_sentry_base")
		{
			continue;
		}
		try
		{
			if (!NetProps.GetPropBool(holdEnt, "m_bAssembled"))
			{
				continue;   // 正在装配的不处理, 那是部署流程
			}
		}
		catch (e) { continue; }
		// 轻点 E 是旋转炮塔, 按满 SENTRY_DISMANTLE_HOLD 秒才算想拆卸
		if (now - t0 < SENTRY_DISMANTLE_HOLD)
		{
			continue;
		}
		if (t0 > now - SENTRY_DISMANTLE_BACKDATE)
		{
			try { NetProps.SetPropFloat(p, "m_flUseKeyDownTime", now - SENTRY_DISMANTLE_BACKDATE); } catch (e) {}
		}
	}
}

function BuyWeapon(hPlayer, opt)
{
	if (opt == "")
	{
		for (local i = 0; i < WEAPONS.len(); i++)
		{
			ReplyBN(hPlayer, "#buy 4 " + (i + 1) + " = " + WEAPON_NAMES[i],
				WEAPON_NAMES_EN[i]);
		}
		return;
	}
	if (GetMarineOfPlayer(hPlayer) == null)
	{
		ReplyBN(hPlayer, "你当前没有陆战队员", "You have no marine right now");
		return;
	}

	local idx = opt.tointeger();
	if (idx < 1 || idx > WEAPONS.len())
	{
		ReplyBN(hPlayer, "武器编号只能是 1~" + WEAPONS.len(), "Weapon index must be 1~" + WEAPONS.len());
		return;
	}
	if (!Pay(COST_WEAPON, hPlayer))
	{
		return;
	}
	if (SpawnWeaponEnhanced(hPlayer, WEAPONS[idx - 1], 60.0) == null)
	{
		g_points += COST_WEAPON;
		ReplyBN(hPlayer, "生成武器失败，积分已退还", "Failed to spawn weapon, points refunded");
		return;
	}
	BroadcastBN(hPlayer.GetPlayerName() + " 购买了 " + WEAPON_NAMES[idx - 1],
		hPlayer.GetPlayerName() + " bought a " + WEAPON_NAMES_EN[idx - 1]);
}

function BuyAmmo(hPlayer)
{
	if (GetMarineOfPlayer(hPlayer) == null)
	{
		ReplyBN(hPlayer, "你当前没有陆战队员", "You have no marine right now");
		return;
	}
	if (!Pay(COST_AMMO, hPlayer))
	{
		return;
	}
	if (SpawnNear(hPlayer, "asw_ammo_drop", 60.0) == null)
	{
		g_points += COST_AMMO;
		ReplyBN(hPlayer, "生成弹药失败，积分已退还", "Failed to spawn ammo, points refunded");
		return;
	}
	BroadcastBN(hPlayer.GetPlayerName() + " 掉落了弹药箱",
		hPlayer.GetPlayerName() + " dropped an ammo crate");
}

// ============================================================
//  自动力场护盾 (原 asrd_points 的自动护盾; 斥力效果简化自 asrd_repulse)
//    触发: 任一存活且未倒地的玩家血量 < 30 → 血量最低者获得 10 秒护盾
//    冷却: 全队共享 120 秒, 只在护盾真正加上后才开始计时
//    倒地玩家不参与 (既不触发也不当选目标); 目标已有护盾时本轮跳过
// ============================================================
function TickShield(now)
{
	if (!SHIELD_ENABLED) return;  // 总开关关闭时不触发 (保留 TickShield 全部代码)
	// ── 维持已有护盾: 持续弹开半径内的虫族 + 维护特效信标 ──
	local del = [];
	foreach (idx, sh in g_shieldEnd)
	{
		local m = EntIndexToHScript(idx);
		if (m == null || !m.IsValid() || now >= sh.end || m.GetHealth() <= 0)
		{
			del.append(idx);
			continue;
		}
		PushAliensAway(m);

		// X-33 同款特效信标 (涟漪+光晕, 无增益): 没有就创建, 燃烧截止=护盾结束,
		// 到期由引擎自动燃尽移除, 无需手动删
		local beacon = (sh.beacon > 0) ? EntIndexToHScript(sh.beacon) : null;
		if (beacon == null || !beacon.IsValid())
		{
			beacon = FindMarineBeacon(m);
			if (beacon == null)
			{
				beacon = CreateShieldBeacon(m, sh.end);
			}
			sh.beacon = (beacon != null) ? beacon.entindex() : 0;
			sh.disarmed = false;
		}
		if (beacon != null && beacon.IsValid())
		{
			TrySetFloat(beacon, "m_flTimeBurnOut", sh.end);
			TrySetFloat(beacon, "m_flModelScale", 0.0);   // 引擎可能重置缩放, 每拍压回 0
			if (!sh.disarmed)
			{
				sh.disarmed = DisarmShieldBeacon(beacon);
			}
			// 不能用 SetParent: 带 parent 的实体被引擎 PhysicsPushEntity 推动时会刷
			// "pushing entity (asw_buffgrenade_projectile) that has parent"
			// (physics_main.cpp:1343-1347), 改为每拍传送到 marine 脚下跟随
			// (必须每拍都传, 只传一次的话人一走特效就留在原地)
			try { beacon.SetOrigin(m.GetOrigin()); } catch (e) {}
		}
	}
	foreach (idx in del)
	{
		delete g_shieldEnd[idx];
	}

	// ── 冷却未到不触发 ──
	if (now < g_shieldReadyAt)
	{
		return;
	}

	// ── 找血量最低的存活未倒地玩家 ──
	local target = null;
	local lowest = 999999;
	local m = null;
	while ((m = Entities.FindByClassname(m, "asw_marine")) != null)
	{
		if (m == null || !m.IsValid())
		{
			continue;
		}
		local hp = m.GetHealth();
		if (hp <= 0)
		{
			continue;
		}
		if (TryGetInt(m, "m_bKnockedOut", 0) != 0)
		{
			continue;
		}
		local p = null;
		try { p = m.GetCommander(); } catch (e) { p = null; }
		if (p == null || !p.IsValid())
		{
			continue;
		}
		if (hp < lowest)
		{
			lowest = hp;
			target = m;
		}
	}

	if (target == null || lowest >= SHIELD_HP_THRESHOLD)
	{
		return;
	}

	// 目标已有护盾: 本轮静默跳过, 不消耗冷却
	if (target.entindex() in g_shieldEnd)
	{
		return;
	}

	g_shieldEnd[target.entindex()] <- { end = now + SHIELD_DURATION, beacon = 0, disarmed = false };
	g_shieldReadyAt = now + SHIELD_COOLDOWN;

	local name = "陆战队员";
	local p = null;
	try { p = target.GetCommander(); } catch (e) { p = null; }
	if (p != null && p.IsValid())
	{
		name = p.GetPlayerName();
	}
	BroadcastBN("局势危急，" + name + " 开启紧急力场护盾（" + SHIELD_DURATION + " 秒）！",
		"Critical situation! " + name + " activated an emergency force shield (" + SHIELD_DURATION + "s)!");
}

// 找 marine 名下已存在的增益信标 (与 repulse 的 FindMarineBeacon 一致)
function FindMarineBeacon(hMarine)
{
	local ent = null;
	while ((ent = Entities.FindByClassname(ent, "asw_buffgrenade_projectile")) != null)
	{
		if (ent == null || !ent.IsValid())
		{
			continue;
		}
		if (TryGetEntity(ent, "m_hOwnerEntity") == hMarine)
		{
			return ent;
		}
	}
	return null;
}

// 创建特效信标: 放 marine 脚下、零速度, 燃烧截止 = 护盾结束 (repulse 的 CreateTimedShieldBeacon)
function CreateShieldBeacon(hMarine, endAt)
{
	local ent = Entities.CreateByClassname("asw_buffgrenade_projectile");
	if (ent == null)
	{
		return null;
	}
	ent.SetOrigin(hMarine.GetOrigin());
	ent.SetAngles(0, 0, 0);
	ent.Spawn();
	try { ent.Activate(); } catch (e) {}
	try { NetProps.SetPropEntity(ent, "m_hOwnerEntity", hMarine); } catch (e) {}
	try { ent.SetVelocity(Vector(0, 0, 0)); } catch (e) {}
	local dur = endAt - Time();
	if (dur < 0.1)
	{
		dur = 0.1;
	}
	TrySetFloat(ent, "m_flTimeBurnOut", endAt);
	TrySetFloat(ent, "m_flDuration", dur);
	TrySetFloat(ent, "m_flModelScale", 0.0);   // 隐藏中心的 X-33 道具模型, 只留波纹/光环粒子
	return ent;
}

// 解除信标的增益能力: 把它落地生成的触发盒移到地图外 (repulse 的 DisarmShieldBeacon)
// 返回 true = 已移走 (触发盒要等信标落地才生成, 没找到时下帧再试)
function DisarmShieldBeacon(beacon)
{
	local trig = null;
	while ((trig = Entities.FindByClassname(trig, "asw_aoegrenade_touch_trigger")) != null)
	{
		if (trig == null || !trig.IsValid())
		{
			continue;
		}
		if (TryGetEntity(trig, "m_hOwnerEntity") != beacon)
		{
			continue;
		}
		trig.SetOrigin(Vector(16384.0, 16384.0, -16384.0));
		return true;
	}
	return false;
}

function PushAliensAway(hMarine)
{
	local origin = hMarine.GetOrigin();
	local ent = null;
	while ((ent = Entities.FindInSphere(ent, origin, SHIELD_RADIUS)) != null)
	{
		if (ent == null || !ent.IsValid())
		{
			continue;
		}
		local isAlien = false;
		try { isAlien = ent.IsAlien(); } catch (e) { isAlien = false; }
		if (!isAlien || ent.GetHealth() <= 0)
		{
			continue;
		}
		local d = ent.GetOrigin() - origin;
		local flat = Vector(d.x, d.y, 0.0);
		if (flat.Length() < 1.0)
		{
			continue;
		}
		flat.Norm();
		try { ent.SetVelocity(flat * SHIELD_PUSH_SPEED); } catch (e) {}
	}
}

// ============================================================
//  护送模式 (默认开启, 原 asrd_escort 简化版)
// ============================================================
function IsEscort(hMarine)
{
	return (hMarine != null && (hMarine in g_escorts));
}

// "正在游戏"的玩家数 —— 不是连接数!
// 本局开始后才连进服务器的玩家进不了本局(旁观等待), 不能算进来, 否则单人局会被
// 误判成"回到 2 人"而重新点名 VIP。口径 = 以下两条满足任意一条即算在游戏:
//   1. 占有 marine resource 席位: asw_marine_resource 的 m_Commander (SendPropEHandle,
//      asw_marine_resource.cpp:120)。marine 阵亡后 resource 仍保留 commander
//      (只记死亡时间, 不清归属), 只有断开连接才让句柄失效 —— 所以阵亡玩家仍算在游戏;
//   2. 当前控制着 marine: asw_player 的 m_hMarine (SendPropEhandle, asw_player.cpp:152)。
//      覆盖"临时释放 marine / 旁观自己 marine"的边缘情况。
// 旁观等待者两条都不满足(没席位也没 marine); bot 的 resource 无 commander, 也不算。
function CountPlayers()
{
	local inGame = {};
	local res = null;
	while ((res = Entities.FindByClassname(res, "asw_marine_resource")) != null)
	{
		local cmdr = null;
		try { cmdr = NetProps.GetPropEntity(res, "m_Commander"); } catch (e) { cmdr = null; }
		if (cmdr != null && cmdr.IsValid())
		{
			inGame[cmdr.entindex()] <- true;
		}
	}
	local p = null;
	while ((p = Entities.FindByClassname(p, "player")) != null)
	{
		if (!p.IsValid())
		{
			continue;
		}
		local m = null;
		try { m = NetProps.GetPropEntity(p, "m_hMarine"); } catch (e) { m = null; }
		if (m != null && m.IsValid())
		{
			inGame[p.entindex()] <- true;
		}
	}
	return inGame.len();
}

// 撤销护送模式 (单人): 把每位 VIP 的最大血量还原为点名前的值, 再清空名单。
// 当前血量按"还原前后占比不变"折算 —— 满血的人还是满血, 不会因为撤销变半血。
// 强化等级在 VIP 期间不会增长 (ApplyPower 里 IsEscort 直接 return), 故 origMax 可直接用。
function CancelEscort()
{
	// 爆发后不再还原血量/移速, 避免单人化把爆发加成抹掉
	if (g_vipBurstDone)
	{
		g_escorts = {};
		return;
	}

	foreach (hVip, e in g_escorts)
	{
		if (hVip == null || !hVip.IsValid())
		{
			continue;
		}
		try
		{
			local curMax = hVip.GetMaxHealth();
			local curHp = hVip.GetHealth();
			local origMax = e.origMax;
			if (origMax < 1)
			{
				origMax = curMax;
			}
			hVip.SetMaxHealth(origMax);
			local newHp = origMax;
			if (curMax > 0)
			{
				newHp = ((curHp.tofloat() / curMax.tofloat()) * origMax).tointeger();
			}
			if (newHp < 1)
			{
				newHp = 1;
			}
			if (newHp > origMax)
			{
				newHp = origMax;
			}
			hVip.SetHealth(newHp);
		}
		catch (ex) {}

		// 已不是 VIP: 撤掉 VIP_SLOW_SPEED。必须显式恢复 —— TickPower 只对
		// lvl > 0 的人调 ApplyPower, 强化等级为 0 的队员不会被自动纠正,
		// 否则单人化/重新点名后他会一直保持 0.9 倍移速。
		local speed = 1.0 + POWER_SPEED_STEP * GetPowerLevel(hVip);
		if (FindArmor(hVip) != null && speed < ARMOR_SPEED_BONUS)
		{
			speed = ARMOR_SPEED_BONUS;
		}
		TrySetFloat(hVip, "m_fSpeedScale", speed);
	}
	g_escorts = {};
}

// 进入单人模式: 撤销已点名的 VIP 并播报一次
function EnterSoloMode()
{
	g_escortSolo = true;
	CancelEscort();
	BroadcastBN("当前只有 1 名玩家，本局不启用 VIP 护送，正常完成任务即可。",
		"Only 1 player online: VIP escort is disabled this round, just complete the mission normally.");
}

// 退出单人模式 (有正在游戏的新玩家出现, 人数回升到 2+): 重新走一次开局点名
// 触发条件基于"正在游戏"口径 —— 旁观等待的连接者不触发 (见 CountPlayers)
function LeaveSoloMode()
{
	g_escortSolo = false;
	g_escorts = {};
	g_escortPicked = false;   // 名单已撤销, 下次按"开局点名"处理 (而非补选 1 名)
}

// 结算"VIP 被虫族击倒后又被队友扶起"的 +分 (幂等: 没有待结算记录就直接返回 false)。
// 两个入口都会调它:
//   1) OnGameEvent_marine_revived —— 引擎在扶起动作完成时主动 fire
//      (asw_marine.cpp:744 SetKnockedOut(false) 之后), 这是最权威的"扶起"信号;
//   2) TickEscort 里 m_bKnockedOut 1->0 的轮询 —— 兜底老路径。
// 谁先到谁结算, 结算时把两边的记录一起清掉, 所以不会重复加分。
function RewardVipRevive(vidx)
{
	if (vidx == null || vidx < 0)
	{
		return false;
	}

	local nm = null;
	if (vidx in g_vipAlienDown)
	{
		local rv = g_vipAlienDown[vidx];
		delete g_vipAlienDown[vidx];
		try { nm = rv.name; } catch (e) { nm = null; }
	}

	// 同步清掉轮询侧的 downCause; 若持久表没记录, 用轮询记下的来源兜底
	foreach (h, e in g_escorts)
	{
		local i2 = -1;
		try { i2 = h.entindex(); } catch (ex2) { i2 = -1; }
		if (i2 != vidx)
		{
			continue;
		}
		if (nm == null && e.downCause == "alien")
		{
			nm = e.name;
		}
		e.downCause = "other";
		break;
	}

	if (nm == null || nm == "")
	{
		return false;
	}

	g_points += VIP_REVIVE_REWARD;
	BroadcastBN("护送对象 " + nm + " 被队友扶起，奖励积分 " + VIP_REVIVE_REWARD,
		"VIP " + nm + " was revived by a teammate, +" + VIP_REVIVE_REWARD + " points");
	return true;
}

// ============================================================
//  VIP 辨识特效: 脚下跟随的圆盘/圆环 (所有玩家可见)
//  · hVip.DispatchParticleEffect(name) => PATTACH_ABSORIGIN_FOLLOW, 粒子绑定 VIP 实体,
//    人走到哪圆盘跟到哪, 不创建实体、不在地面留痕 (particle_parse.cpp:486-489)。
//  · hVip.StopParticleEffect(name) 按名字停掉该实体上这个效果的全部实例
//    (particle_parse.cpp:518-521), 用于 VIP 换人 / 阵亡 / 任务结束。
//  · g_vipFxAt 的 key 是 entindex 整数; g_escorts 的 key 是实体句柄,
//    判定"是否仍是 VIP"必须用 entindex 集合 (写 idx in g_escorts 恒 false)。
//  · 旧的三层光球实体方案实测两版均不可见, 已整体移除。
// ============================================================
function StopVipFx(hMarine)
{
	// 两种都停，覆盖普通→爆发切换、换人、阵亡和任务结束。
	try { hMarine.StopParticleEffect(VIP_FX_PARTICLE_NORMAL); } catch (e) {}
	try { hMarine.StopParticleEffect(VIP_FX_PARTICLE_BURST); } catch (e) {}
}

function TickVipFx(now)
{
	if (!VIP_FX_ENABLE) { return; }

	// 当前存活 VIP: entindex -> 句柄。revive 倒地期间血量仍 > 0，因此特效继续保留。
	local live = {};
	foreach (hVip, e in g_escorts)
	{
		if (hVip != null && hVip.IsValid() && hVip.GetHealth() > 0) { live[hVip.entindex()] <- hVip; }
	}
	// 强化战士也带脚下特效 (固定为爆发版, 见下方 thisFx)
	local hPw = g_powerWarrior;
	if (hPw != null && hPw.IsValid() && hPw.GetHealth() > 0)
	{
		local pidx = hPw.entindex();
		if (!(pidx in live)) { live[pidx] <- hPw; }
	}

	// 过期 VIP（换人 / 真正阵亡 / 任务结束 / 开关关闭）：两种粒子都停并删记录。
	local del = [];
	foreach (idx, t in g_vipFxAt)
	{
		if (g_escortDone || !VIP_FX_MARKER || !(idx in live))
		{
			local h = EntIndexToHScript(idx);
			if (h != null && h.IsValid()) { StopVipFx(h); }
			del.append(idx);
		}
	}
	foreach (idx in del) { delete g_vipFxAt[idx]; }

	local anyPw = (g_powerWarrior != null && g_powerWarrior.IsValid() && g_powerWarrior.GetHealth() > 0);
	if (g_escortDone || !VIP_FX_MARKER || (g_escorts.len() == 0 && !anyPw)) { return; }

	// 爆发后永久切换为锯齿能量环，直到重开；倒地/扶起不改变 g_vipBurstDone。
	local fxName = g_vipBurstDone ? VIP_FX_PARTICLE_BURST : VIP_FX_PARTICLE_NORMAL;
	if (fxName != g_vipFxName)
	{
		foreach (idx2, h2 in live)
		{
			StopVipFx(h2);
			if (idx2 in g_vipFxAt) { g_vipFxAt[idx2] = 0.0; } else { g_vipFxAt[idx2] <- 0.0; }
		}
		g_vipFxName = fxName;
	}

	foreach (idx, hVip in live)
	{
		local nextAt = (idx in g_vipFxAt) ? g_vipFxAt[idx] : 0.0;
		if (now < nextAt) { continue; }
		local nextTick = now + VIP_FX_REFRESH_SECS;
		if (idx in g_vipFxAt) { g_vipFxAt[idx] = nextTick; } else { g_vipFxAt[idx] <- nextTick; }
		// 强化战士固定用爆发版特效, 与 VIP 爆发后一致
		local thisFx = (hVip == g_powerWarrior) ? VIP_FX_PARTICLE_BURST : fxName;
		// 同名也先停再发，保证同一时刻只有一个实例；两款均按原生默认尺寸派发。
		try { hVip.StopParticleEffect(thisFx); } catch (err) {}
		try { hVip.DispatchParticleEffect(thisFx); } catch (err) {}
	}
}

function TickEscort(now)
{
	if (!ESCORT_ENABLED || g_escortDone)
	{
		return;
	}

	// 单人 (或老玩家陆续退出只剩 1 人): 不属于 VIP 护送模式
	// 0 人时只是还没进人, 不做任何判定, 等下一个玩家进来再决定
	// 注意 CountPlayers 是"正在游戏"的人数: 中途连入、旁观等待的玩家不算,
	// 所以单人局来了旁观者不会被误判成"回到 2 人"而恢复护送
	local nPlayers = CountPlayers();
	if (nPlayers <= 1)
	{
		if (nPlayers == 1 && !g_escortSolo)
		{
			EnterSoloMode();
		}
		return;
	}

	// 单人开局后又有"能加入本局"的玩家出现 (拿到 marine/席位): 恢复护送模式并重新点名
	if (g_escortSolo)
	{
		LeaveSoloMode();
	}

	// 开局立即指定 (陆战队员尚未生成时每次 Update 重试, 无延迟);
	// 中途最后一名护送对象离开导致名单清空时, 从剩余玩家补选恰好 1 名
	if (g_escorts.len() == 0)
	{
		PickEscort(g_escortPicked);
		return;
	}

	local dropList = [];
	foreach (hVip, e in g_escorts)
	{
		if (hVip == null || !hVip.IsValid())
		{
			// marine 实体被移除: 玩家已掉线则移除该护送名额; 玩家还在则视为彻底阵亡
			if (e.player == null || !e.player.IsValid())
			{
				BroadcastBN("护送对象 " + e.name + " 已离开服务器，护送名额移除",
					"VIP " + e.name + " left the server, escort slot removed");
				dropList.append(hVip);
				continue;
			}
			FailEscort();
			return;
		}

		// 玩家掉线 (其陆战队转为 AI): 该 VIP 已无人类操控, 移除名额并稍后补选
		if (e.player == null || !e.player.IsValid())
		{
			BroadcastBN("护送对象 " + e.name + " 已离开服务器，其陆战队转为 AI，护送名额移除",
				"VIP " + e.name + " left the server; their marine turned into AI, escort slot removed");
			dropList.append(hVip);
			continue;
		}


		// ── 倒地 (VIP 特权: 仅第一次血量归零时倒地; 倒地后由引擎原生流血, 耗尽即阵亡) ──
		if (TryGetInt(hVip, "m_bKnockedOut", 0) != 0)
		{
			if (e.downAt <= 0)
			{
				if (e.usedDown)
				{
					// 第二次血量归零: 不再享有倒地特权, 直接阵亡
					hVip.TakeDamage(99999.0, 64, null);   // 64 = DMG_BLAST
					continue;
				}
			e.usedDown = true;
			e.downAt = now;
			e.downHp = hVip.GetHealth();   // 倒地瞬间血量 = 之后的单调上限
			BroadcastBN("护送对象 " + e.name + " 倒地！血量持续流失，耗尽即阵亡！",
				"VIP " + e.name + " is down! Health is draining, death at zero!");
			// 击倒来源结算: 消费伤害钩子记下的致死一击 (4 秒内有效, 防陈旧误判)。
			// 来源存进 e.downCause, 扶起时再判奖; 记录无论是否用上都立即删除。
			local dvidx = -1;
			try { dvidx = hVip.entindex(); } catch (ex) { dvidx = -1; }
			e.downCause = "other";
			if (dvidx >= 0 && (dvidx in g_vipDownCause))
			{
				local rec = g_vipDownCause[dvidx];
				delete g_vipDownCause[dvidx];
				if ((now - rec.t) <= 4.0)
				{
					e.downCause = rec.cause;
					if (rec.cause == "ff")
					{
						local pen = VIP_FF_DOWN_PENALTY;
						if (g_points < pen) { pen = g_points; }
						if (pen > 0)
						{
							g_points -= pen;
							BroadcastBN(rec.name + " 友军伤害击倒护送对象 " + e.name + "，扣除积分 " + pen,
								rec.name + " knocked out VIP " + e.name + " with friendly fire, -" + pen + " points");
						}
						else
						{
							BroadcastBN(rec.name + " 友军伤害击倒护送对象 " + e.name + "，积分已为 0，未再扣除",
								rec.name + " knocked out VIP " + e.name + " with friendly fire, points already 0, nothing deducted");
						}
					}
				}
			}
		}
		// 倒地血量只允许下降, 不允许回升。
		// 引擎每 5 秒扣 7 血, 但医疗信标/医疗包 slow heal、rd_hp_regen、动力护甲回血
		// 都可能把血加回来, 净速率一超过流失就会看到「倒地血量自动回复」甚至永不阵亡。
		// 这里用单调上限兜底所有来源: 涨了立刻压回历史最低值, 掉了则同步下调上限。
		local downHpNow = hVip.GetHealth();
		if (e.downHp <= 0 || downHpNow < e.downHp)
		{
			e.downHp = downHpNow;
		}
		else if (downHpNow > e.downHp)
		{
			try { hVip.SetHealth(e.downHp); } catch (ex) {}
			try { NetProps.SetPropInt(hVip, "m_iSlowHealAmount", 0); } catch (ex) {}
		}
		// 血量流失由引擎倒地机制处理, 脚本只检测耗尽阵亡
		if (hVip.GetHealth() <= 0)
		{
			FailEscort();
			return;
		}
		continue;
	}

	// 刚从倒地中站起 (m_bKnockedOut 1 -> 0 且此前在倒地): 被队友扶起
	// 结算统一交给 RewardVipRevive —— 它和 marine_revived 事件共用, 内部去重,
	// 两条路径谁先到就谁加, 同一次倒地只加一次分。
	if (e.downAt > 0)
	{
		local revidx = -1;
		try { revidx = hVip.entindex(); } catch (ex) { revidx = -1; }
		RewardVipRevive(revidx);
		e.downCause = "other";
	}
	e.downAt = 0.0;   // 未倒地: 复位倒地标记
	e.downHp = 0;     // 复位单调上限, 下次倒地重新记录

		// 未倒地且血量 <= 0 = 彻底阵亡
		if (hVip.GetHealth() <= 0)
		{
			FailEscort();
			return;
		}
	}
		foreach (h in dropList)
	{
		g_escorts.rawdelete(h);
	}

	// 掉线 (陆战队转 AI) 导致 VIP 名额空缺: 按当前在线人数补选到满额
	if (g_escorts.len() < VipCount(CountPlayers()))
	{
		RefillEscorts();
	}

	// g_vipDownCause 只活 4 秒 (判友伤扣分用, 见上面消费端 (now - rec.t) <= 4.0), 过期条目清掉防表无限增长。
	// 注意: 原来这里误写成一个根本不存在的全局 staleFF, 每帧抛
	// "the index 'staleFF' does not exist", 把 TickEscort 后半段 (倒地结算 / 补选 / 过期清理) 全打断。
	local staleFF = [];
	foreach (vidx, rec in g_vipDownCause)
	{
		if (!("t" in rec) || (now - rec.t) > 4.0)
		{
			staleFF.append(vidx);
		}
	}
	foreach (vidx in staleFF)
	{
		delete g_vipDownCause[vidx];
	}

	// 扶起标记超时清理: 倒地后 60 秒仍没被扶起 (多半已被补刀或放弃救援), 丢掉防泄漏
	local staleRevive = [];
	foreach (vidx, rv in g_vipAlienDown)
	{
		if (now - rv.t > 60.0)
		{
			staleRevive.append(vidx);
		}
	}
	foreach (vidx in staleRevive)
	{
		delete g_vipAlienDown[vidx];
	}
}

// 失败播报 (统一出口, 去重): VIP 阵亡走 FailEscort, 其余失败 (超时/全灭/objective)
// 由引擎 fire mission_failed 走 OnGameEvent_mission_failed, 两条路径都必须广播。
// VIP 阵亡调侃文案 (随机一条), 取代原来的通用"任务失败！别灰心"。
// 只在 VIP 阵亡 (FailEscort) 时使用; 超时/全灭/objective 失败仍走原来的文案。
VIP_DEATH_TAUNTS <- [
	["VIP 死了啊，你们都是干什么吃的？？？",
	 "The VIP is dead. What exactly were you all doing?!"],
	["护送失败——VIP 爆发前移速较慢，不要全员冲在前头清怪，把 VIP 留在后方无人区",
	 "Escort failed - before the VIP's last-stand burst, the VIP moves slowly. Don't all rush ahead to clear; keep the VIP back in empty ground."],
	["VIP 阵亡，任务失败。需要时刻关注 VIP 动向确保其安全。",
	 "VIP down, mission failed. Keep constant track of where the VIP is."],
	["VIP 已阵亡，任务失败。建议 VIP 移动时，至少一人贴身跟随。",
	 "VIP is dead, mission failed. Suggest at least one escort stays glued to the VIP while it moves."],
	["VIP 已死亡，任务失败。将重型护甲提供给 VIP 可提升存活概率。",
	 "VIP is dead, mission failed. Handing the heavy armor to the VIP improves their survival odds."]
];
g_failByVip    <- false;       // 本次失败是否由 VIP 阵亡引起 (决定播调侃还是通用文案)

function BroadcastFail()
{
	if (g_failBroadcasted)
	{
		return;
	}
	g_failBroadcasted = true;
	// 单人模式不算护送任务, 不播护送失败文案 (无 VIP 版仍要播通用失败文案)
	if (g_escortSolo && ESCORT_ENABLED)
	{
		return;
	}
	if (g_failByVip)
	{
		local t = VIP_DEATH_TAUNTS[RandomInt(0, VIP_DEATH_TAUNTS.len() - 1)];
		BroadcastBN(t[0], t[1]);
		return;
	}
	BroadcastBN("任务失败！别灰心，再接再厉。", "Mission failed. Don't give up, try again!");
}

function FailEscort()
{
	if (g_escortDone)
	{
		return;
	}
	g_escortDone = true;
	g_failByVip = true;   // VIP 阵亡: 失败播报改走调侃文案
	BroadcastFail();
	// 不立即 MissionComplete: 引擎会当场 SetGameState(ASW_GS_DEBRIEF) 直接切结算界面,
	// 改为延迟结算, 由 TickEscortFail 到点触发
	g_escortFailAt = Time() + ESCORT_FAIL_DELAY;
}

// VIP 掉线 (陆战队转为 AI) 后补选: 把名额补到当前在线人数对应的满额 (VipCount)
// 只从"非 VIP 的在线玩家"里随机选, 不重复选已有的 VIP, 也不会选中已转 AI 的陆战队
function RefillEscorts()
{
	local target = VipCount(CountPlayers());
	local names = [];
	while (g_escorts.len() < target)
	{
		local list = [];
		local hPlayer = null;
		while ((hPlayer = Entities.FindByClassname(hPlayer, "player")) != null)
		{
			local m = GetMarineOfPlayer(hPlayer);
			if (m == null || m.GetHealth() <= 0)
			{
				continue;
			}
			if (TryGetInt(m, "m_bKnockedOut", 0) != 0)
			{
				continue;
			}
			if (m in g_escorts)
			{
				continue;	// 已经是 VIP, 跳过
			}
			list.append({ player = hPlayer, marine = m });
		}
		if (list.len() == 0)
		{
			break;	// 没有更多可补选的玩家
		}
		local j = RandomInt(0, list.len() - 1);
		local pick = list[j];
		local pname = "陆战队员";
		try { pname = pick.player.GetPlayerName(); } catch (e2) {}
		g_escorts[pick.marine] <- {
			player = pick.player,
			name = pname,
			downAt = 0.0,
			downHp = 0,
			usedDown = false,
			origMax = 0,
			downCause = "other"
		};
		local appliedLvl = GetAppliedLvl(pick.marine);
		local baseHp = pick.marine.GetMaxHealth() - POWER_HP_STEP * appliedLvl;
		if (baseHp < 1)
		{
			baseHp = pick.marine.GetMaxHealth();
		}
		g_escorts[pick.marine].origMax = pick.marine.GetMaxHealth();
		local newMax = (baseHp * ESCORT_HP_RATIO).tointeger();
		if (newMax < 1)
		{
			newMax = 1;
		}
		pick.marine.SetMaxHealth(newMax);
		if (pick.marine.GetHealth() > newMax)
		{
			pick.marine.SetHealth(newMax);
		}
		TrySetFloat(pick.marine, "m_fSpeedScale", VIP_SLOW_SPEED);
		names.append(pname);
	}
	if (names.len() > 0)
	{
		BroadcastBN("护送对象掉线，其陆战队已转为 AI，重新选择新护送目标：" + JoinStrings(names, "、"),
			"A VIP disconnected (their marine turned into AI). New escort target picked: " + JoinStrings(names, ", "));
	}
}

// VIP 阵亡延迟结算: 到点后才真正结束任务
function TickEscortFail(now)
{
	if (g_escortFailAt < 0.0)
	{
		return;
	}
	if (now < g_escortFailAt)
	{
		return;
	}
	g_escortFailAt = -1.0;
	Director.MissionComplete(false);
}

// ============================================================
//  强化战士 (新增): 开局在非 VIP 队员中随机指定 1 名, 属性与特效完全对齐 VIP 爆发后
// ============================================================
// 规则: 单人局不指定 (PickEscort 开头已 return); 2 人局 = 1 VIP + 1 强化战士;
//       3 人及以上从剩余人员随机 1 名。只在开局点名时指定一次, 补选/中途加入不重选。
// 属性: 最大血量 x POWER_WARRIOR_HP_MULT(2) 并补满, 移速 VIP_BURST_SPEED(1.2),
// 脚下特效固定 VIP_FX_PARTICLE_BURST (见 TickVipFx 的 thisFx 分支)。
// 注意: 血量是原生 2 倍 (不是 VIP 爆发的 4 倍), 其余移速/特效与爆发后一致。
function ApplyPowerWarrior(m)
{
	if (m == null || !m.IsValid())
	{
		return;
	}
	try
	{
		local newMax = (m.GetMaxHealth().tofloat() * POWER_WARRIOR_HP_MULT).tointeger();
		if (newMax < 1) { newMax = 1; }
		m.SetMaxHealth(newMax);
		m.SetHealth(newMax);
		TrySetFloat(m, "m_fSpeedScale", VIP_BURST_SPEED);
	}
	catch (ex) {}
}

function PickPowerWarrior(list)
{
	if (!POWER_WARRIOR_ENABLED)
	{
		return;   // 暂时禁用: 开局不再指定强化战士
	}
	if (g_powerWarrior != null && g_powerWarrior.IsValid())
	{
		return;   // 已指定过, 不重复
	}
	local pool = [];
	for (local i = 0; i < list.len(); i++)
	{
		local m = list[i].marine;
		if (m == null || !m.IsValid() || m.GetHealth() <= 0)
		{
			continue;
		}
		if (IsEscort(m))
		{
			continue;
		}
		pool.append(list[i]);
	}
	if (pool.len() == 0)
	{
		return;
	}
	local pick = pool[RandomInt(0, pool.len() - 1)];
	g_powerWarrior = pick.marine;
	ApplyPowerWarrior(pick.marine);
	local pname = "陆战队员";
	try { pname = pick.player.GetPlayerName(); } catch (e) {}
	local vipNames = [];
	foreach (hVip, e in g_escorts)
	{
		vipNames.append(e.name);
	}
	BroadcastBN("本局 VIP 是 " + JoinStrings(vipNames, "、") + "，" + pname + " 是强化战士",
		"VIP: " + JoinStrings(vipNames, ", ") + "  |  Power warrior: " + pname);
}

// 护送点名人数: 单人 0 / 2~8 人 1 / 9 人及以上 2
function VipCount(nPlayers)
{
	if (nPlayers <= 1) return 0;
	if (nPlayers <= 8) return 1;
	return 2;
}

// single = false: 开局点名, 按当前在场人数固定 1~2 名 (VipCount), 完全随机选人
// single = true : 补选 (最后一名护送对象离开后), 同样按 VipCount 从剩余玩家补选;
//                 两种路径都走同一套血量比例 (ESCORT_HP_RATIO) 与强化排除逻辑
function PickEscort(single)
{
	// 单人局不点名 (TickEscort 已提前拦截, 这里再兜一层)
	if (CountPlayers() <= 1)
	{
		return;
	}

	local list = [];
	local hPlayer = null;
	while ((hPlayer = Entities.FindByClassname(hPlayer, "player")) != null)
	{
		local m = GetMarineOfPlayer(hPlayer);
		if (m == null || m.GetHealth() <= 0)
		{
			continue;
		}
		if (TryGetInt(m, "m_bKnockedOut", 0) != 0)
		{
			continue;
		}
		list.append({ player = hPlayer, marine = m });
	}

	if (list.len() == 0)
	{
		return;   // 陆战队员还没生成, 下一次 Update 再试
	}

	// 完全随机选人: 洗牌后取前 N 个
	for (local i = list.len() - 1; i > 0; i--)
	{
		local j = RandomInt(0, i);
		local tmp = list[i];
		list[i] = list[j];
		list[j] = tmp;
	}

	// 人数: 按当前在场玩家数固定 (单人 0 / 2~8 人 1 / 9 人及以上 2); 开局与补选同规则
	local nVip = VipCount(list.len());

	local names = [];
	for (local i = 0; i < nVip; i++)
	{
		local pick = list[i];
		local pname = "陆战队员";
		try { pname = pick.player.GetPlayerName(); } catch (e) {}
		g_escorts[pick.marine] <- {
			player = pick.player,
			name = pname,
			downAt = 0.0,
			downHp = 0,        // 倒地期间血量单调上限（任何回血都会被压回）
			usedDown = false,
			origMax = 0,       // 点名前的最大血量 (单人化时按它还原)
			downCause = "other"   // 本轮倒地的击倒来源 (ff/alien/other), 扶起时判奖用
		};

		// 护送对象不再吃强化加成; 最大生命 = 原生血量 x 比例
		// 原生血量 = 当前最大血量 - 已应用的强化增量 (introduced by GetAppliedLvl),
		// 避免把已经被强化过的血量当成原生值
		local appliedLvl = GetAppliedLvl(pick.marine);
		local baseHp = pick.marine.GetMaxHealth() - POWER_HP_STEP * appliedLvl;
		if (baseHp < 1)
		{
			baseHp = pick.marine.GetMaxHealth();
		}
		// 还原用: 设比例之前的真实上限 (= 原生血量 + 已应用强化增量)
		g_escorts[pick.marine].origMax = pick.marine.GetMaxHealth();
		local newMax = (baseHp * ESCORT_HP_RATIO).tointeger();
		if (newMax < 1)
		{
			newMax = 1;
		}
		pick.marine.SetMaxHealth(newMax);
		if (pick.marine.GetHealth() > newMax)
		{
			pick.marine.SetHealth(newMax);
		}

		// 立刻生效, 不等 TickPower 那一秒的兜底; 爆发后由 g_vipBurstDone 分支改成 1.3
		TrySetFloat(pick.marine, "m_fSpeedScale", VIP_SLOW_SPEED);

		names.append(pname);
	}

	g_pressureAt = Time() + RandomFloat(PRESSURE_MIN_INTERVAL, PRESSURE_MAX_INTERVAL);
	g_escortPicked = true;

	if (single)
	{
		BroadcastBN("最后一名护送对象已离开，从剩余队员中补选新护送目标：" + JoinStrings(names, "、"),
			"The last VIP left. New escort target picked from remaining players: " + JoinStrings(names, ", "));
	}
	else
	{
		BroadcastBN("护送目标 " + nVip + " 名：" + JoinStrings(names, "、"),
			nVip + " VIP(s): " + JoinStrings(names, ", "));
		BroadcastBN("任意护送目标阵亡则任务失败，积分可用于购买支援武器，输入#buy查看",
			"If any VIP dies the mission fails. Points can buy support weapons, type #buy for help");
	}

	// 开局在剩余人员 (非 VIP) 中随机指定 1 名强化战士 (单人局已在函数开头 return)
	if (!single)
	{
		PickPowerWarrior(list);
	}

	// 选完 VIP 后按身份单独私聊每位玩家 (上面两条是全体广播, 这里是各收各的)
	// 遍历 list (本次全部存活玩家); g_escorts 的 key 就是 VIP 的 marine 实体,
	// 用 IsEscort 判定身份。补选场景同样适用: 新 VIP 收 VIP 提示, 其余收护送提示。
	for (local i = 0; i < list.len(); i++)
	{
		local pick = list[i];
		local pc = pick.player;
		if (pc == null || !pc.IsValid())
		{
			continue;
		}
		if (IsEscort(pick.marine))
		{
			ReplyBN(pc, "你是 VIP，阵亡则任务失败。",
				"You are the VIP, and your death fails the mission.");
		}
		else if (pick.marine == g_powerWarrior)
		{
			ReplyBN(pc, "你是强化战士，属性与特效同 VIP 爆发后一致，协助护送 VIP",
				"You are the Power Warrior: same stats and effects as a burst VIP. Help escort the VIP.");
		}
		else
		{
			ReplyBN(pc, "你是护送人员，护送VIP到达终点",
				"You are an escort: get the VIP to the extraction point.");
		}
	}
}

// ============================================================
//  VIP 滑倒 (娱乐): 移植自 slip.nut 的 Collapse + 冲量写法
//  - 每 SLIP_MIN_INTERVAL ~ SLIP_MAX_INTERVAL 秒 (2~5 分钟) 随机一次
//  - 每次只作用于 1 名存活的护送目标, 其他玩家/非 VIP 一律不受影响
//  - Knockdown 是引擎原生脚本函数 (asw_marine.cpp:409 ScriptKnockdown 绑定为 "Knockdown")
// ============================================================
function TickVipSlip(now)
{
	// 仅 revive 模式保留 VIP 滑倒娱乐效果, 非 revive 模式直接关闭
	if (!ESCORT_REVIVE_MODE) { return; }
	// 开局先上弦: 第一次滑倒也要等满 2~5 分钟, 不能开局就摔
	if (g_slipAt <= 0)
	{
		g_slipAt = now + RandomFloat(SLIP_MIN_INTERVAL, SLIP_MAX_INTERVAL);
		return;
	}
	if (now < g_slipAt)
	{
		return;
	}
	g_slipAt = now + RandomFloat(SLIP_MIN_INTERVAL, SLIP_MAX_INTERVAL);

	if (g_escortDone || g_escorts.len() == 0)
	{
		return;
	}

	// 收集存活且未倒地的护送目标
	local vips = [];
	foreach (hVip, e in g_escorts)
	{
		if (hVip == null || !hVip.IsValid())
		{
			continue;
		}
		if (e.downAt > 0 || hVip.GetHealth() <= 0)
		{
			continue;
		}
		vips.append(hVip);
	}
	if (vips.len() == 0)
	{
		return;
	}

	local v = vips[RandomInt(0, vips.len() - 1)];
	// 摔倒: 先给 knockdown 状态 (播摔倒动画), 再按 slip.nut 给前冲 + 上抛速度
	try { v.Knockdown(Vector(2, 2, 2)); } catch (e) { return; }
	try { v.SetVelocity(v.GetForwardVector() * SLIP_PUSH_SPEED + Vector(0, 0, SLIP_PUSH_UP)); } catch (e) {}
	BroadcastBN(g_escorts[v].name + " 滑倒了！！！怎么这么不小心？？？",
		g_escorts[v].name + " slipped!!! How careless can you be???");
}

// ============================================================
//  倒地规则: 非 revive 版只有 VIP 能倒地, 其他玩家倒地立即补刀阵亡;
//  revive 版 (rd_allow_revive 1) 倒地保镖仍算存活、可被扶起,
//  只有流血耗尽/完全阵亡才算死 —— TickVipBurst 等所有保镖真死后才触发爆发。
// ============================================================
function TickDownedRule()
{
	local m = null;
	while ((m = Entities.FindByClassname(m, "asw_marine")) != null)
	{
		if (m == null || !m.IsValid())
		{
			continue;
		}
		if (TryGetInt(m, "m_bKnockedOut", 0) == 0)
		{
			continue;
		}
		if (IsEscort(m))
		{
			continue;   // VIP 的倒地由 TickEscort 管理
		}
		// revive 版: 倒地保镖仍算存活 (可被扶起), 不补刀
		if (ESCORT_REVIVE_MODE)
		{
			continue;
		}
		local p = null;
		try { p = m.GetCommander(); } catch (e) { p = null; }
		if (p == null || !p.IsValid())
		{
			continue;
		}
		m.TakeDamage(99999.0, 64, null);   // 64 = DMG_BLAST
	}
}

// ============================================================
//  定向刷虫压力: 每隔 10~15 秒 (随机) 刷一波精英
//    用 Director.SpawnAlienAuto 在引擎合法 nav 节点实时生成普通虫 (不碰 horde 计时器,
//    与原版刷怪节奏解耦), 再由 TickMutate 把刷出的普通虫逐只变异/替换成精英。
//    引擎选点自带路线校验, 不会卡墙/卡地板。
// ============================================================

// 判断此刻是否处于"任务节点" (黑客面板进行中 / 事件型高频窗口未过期)
//  黑客面板: asw_button_area 的 m_fHackProgress (0<x<1) 或 m_bIsInUse (均为 SendProp)
// 当前在场人数对应的刷怪量倍率 (不含观战 / 旁观等待者 / bot)。
function GetSpawnScale()
{
	local n = CountPlayers();
	if (n <= SPAWN_SCALE_LOW_MAX_PLAYERS)
	{
		return SPAWN_SCALE_LOW;
	}
	if (n <= SPAWN_SCALE_MID_MAX_PLAYERS)
	{
		return SPAWN_SCALE_MID;
	}
	return SPAWN_SCALE_HIGH;
}

// 把基础数量区间 [lo, hi] 的两端整体乘倍率后取整, 再随机抽一个数量。
// 倍率作用于区间两端 (不是抽完再乘); tointeger() 对正数即 floor:
//   5~10  x 0.5 = 2~5,   x 1.0 = 5~10,   x 1.5 = 7~15
//   2~5   x 0.5 = 1~2,   x 1.0 = 2~5,    x 1.5 = 3~7
//   20~60 x 0.5 = 10~30, x 1.0 = 20~60,  x 1.5 = 30~60 (寄生虫受硬上限 60 钳制)
// cap > 0 时先把上限夹到 cap 再随机 (不是先抽后夹, 避免概率堆在 cap 上); cap=0 表示不封顶。
// 至少刷 1 只; 下限超过上限时夹到相等, 保证 RandomInt(a, b) 参数合法。
function ScaledWaveCount(lo, hi, scale, cap)
{
	local a = (lo * scale).tointeger();
	local b = (hi * scale).tointeger();
	if (cap > 0 && b > cap)
	{
		b = cap;
	}
	if (a < 1)
	{
		a = 1;
	}
	if (b < a)
	{
		b = a;
	}
	return RandomInt(a, b);
}

function IsTaskRush(now)
{
	if (now < g_rushUntil)
	{
		return true;
	}
	local btn = null;
	while ((btn = Entities.FindByClassname(btn, "asw_button_area")) != null)
	{
		if (btn == null || !btn.IsValid())
		{
			continue;
		}
		local progress = 0.0;
		try { progress = NetProps.GetPropFloat(btn, "m_fHackProgress"); } catch (e) {}
		local inUse = TryGetInt(btn, "m_bIsInUse", 0);
		if ((progress > 0.0 && progress < 1.0) || inUse != 0)
		{
			return true;
		}
	}
	return false;
}

function TickPressure(now)
{
	if (g_escortDone)
	{
		return;
	}
	// 单人模式 (场上只有 1 名玩家): 没有 VIP, 但精英波照常刷 —— 精英怪是这套挑战的核心内容
	if (!g_escortSolo && g_escorts.len() == 0)
	{
		return;   // 多人局但还没点名完成, 等点名
	}
	if (now < g_pressureAt)
	{
		return;
	}
	// 仅在有存活 VIP 时才刷 (引擎 horde 自行选择玩家附近的合法刷点); 单人模式不受此限
	if (!g_escortSolo)
	{
		local liveVips = 0;
		foreach (hVip, e in g_escorts)
		{
			if (hVip != null && hVip.IsValid() && hVip.GetHealth() > 0)
			{
				liveVips++;
			}
		}
		if (liveVips == 0)
		{
			return;
		}
	}
	// 任务节点期间加速到每 5 秒一波, 节点过后恢复 10~15 秒
	if (IsTaskRush(now))
	{
		g_pressureAt = now + PRESSURE_RUSH_INTERVAL;
	}
	else
	{
		g_pressureAt = now + RandomFloat(PRESSURE_MIN_INTERVAL, PRESSURE_MAX_INTERVAL);
	}
	g_pressureWave++;

	// 数量: 基础区间 5~10 只 (不再随波次递增), 再按在场人数倍率整体缩放;
	// 每波精英同一种, 波次随机不重复 (寄生虫第 1 波起就有概率抽到)。
	// 泰坦自爆虫 / 重甲虫同为 2~5 只低量波 (前者每只死亡补 36 只炮弹会卡, 后者 5000 血 + 撞倒);
	// 寄生虫波单独放量到 20~60 只 (原版 25 血, 走"虫潮"定位)。
	// 倍率每波实时取 CountPlayers() (不含观战者), 所以中途人数变化下一波就生效。
	local scale = GetSpawnScale();
	// 混合精英波: 命中概率时整波改为多种精英组合, 生成后直接返回
	if (RandomFloat(0.0, 1.0) < MIXED_WAVE_CHANCE)
	{
		TickMixedEliteWave(scale);
		return;
	}
	local count = ScaledWaveCount(ELITE_WAVE_MIN, ELITE_WAVE_MAX, scale, 0);
	// 精英种类每波加权随机 (追踪虫 ELITE_TRACKER_WEIGHT 倍; 不与上一波重复)
	local nTypes = ELITE_NAMES.len();
	local t = RandomEliteType((nTypes > 1) ? g_lastMutateType : -1);
	g_mutateType = t;
	g_lastMutateType = t;
	if (g_mutateType == 4)
	{
		// 泰坦自爆虫波单独压低数量 (炮弹太多会卡)
		count = ScaledWaveCount(BOOMER_WAVE_MIN, BOOMER_WAVE_MAX, scale, 0);
	}
	else if (g_mutateType == 5)
	{
		// 寄生虫波单独放量: 原版 25 血, 少了没"潮"的感觉。
		// 但硬上限 PARASITE_WAVE_CAP=40: >6 人时倍率 1.5 会把 20~60 放大成 30~90,
		// 这里先钳住上限再随机, 保证最多 40 只 (同屏寄生虫过多会明显掉帧)。
		count = ScaledWaveCount(PARASITE_WAVE_MIN, PARASITE_WAVE_MAX, scale, PARASITE_WAVE_CAP);
	}
	else if (g_mutateType == 3)
	{
		// 重甲虫波: 与泰坦自爆虫同为 2~5 只基础量, 同样吃人数倍率
		count = ScaledWaveCount(HEAVY_WAVE_MIN, HEAVY_WAVE_MAX, scale, 0);
	}
	else if (g_mutateType == 7)
	{
		// 暗影蚁狮波: 大体型 NPC, 每波压低数量 (2~5), 同样吃人数倍率
		count = ScaledWaveCount(ANTGUARD_WAVE_MIN, ANTGUARD_WAVE_MAX, scale, 0);
	}
	else if (g_mutateType == 8)
	{
		// 收割者波: 产崽型, 少量即可滚成虫潮
		count = ScaledWaveCount(HARVESTER_WAVE_MIN, HARVESTER_WAVE_MAX, scale, 0);
	}
	else if (g_mutateType == CARRIER_TYPE)
	{
		// 寄生爪虫波: 武斗虫底材 + 背上的寄生虫挂件, 每只死亡还会放出一只真寄生虫,
		// 所以数量压到 3~6 (与 ASBI 的 PRESPAWN 1~5 只同量级)。
		count = ScaledWaveCount(CARRIER_WAVE_MIN, CARRIER_WAVE_MAX, scale, 0);
	}
	else if (g_mutateType == RANGER_TYPE)
	{
		// 精英喷射虫波: 远程点射, 数量适中 (4~8), 同样吃人数倍率
		count = ScaledWaveCount(RANGER_WAVE_MIN, RANGER_WAVE_MAX, scale, 0);
	}
	else if (g_mutateType == MORTAR_TYPE)
	{
		// 精英炮浆虫波: 抛射炮弹+爆炸物, 数量压低 (2~4), 同样吃人数倍率
		count = ScaledWaveCount(MORTAR_WAVE_MIN, MORTAR_WAVE_MAX, scale, 0);
	}
	// 实时生成精英波: 在引擎验证过的合法远点直接生成目标精英 (SpawnEliteDirect)。
	// 关键: 不再用 Entities.FindByClassname 全场扫描普通虫来变异 —— 那会把地图预刷虫
	// (txt 的 rm_prespawn_num_uber_drones / boomers 等) 和引擎自然刷的虫一起变异,
	// 导致精英在玩家附近"突然冒出来"。现在只动本次生成的虫, 预刷虫完全不碰。
	// 刷怪点由 Director.FindHordePosition 提供 (距离区间 + 路线校验 + 防不可破坏门后),
	// 且**不碰 director 的 horde 计时器** —— 精英波与原版刷怪节奏彻底解耦。
	local spawned = 0;
	for (local i = 0; i < count; i++)
	{
		if (SpawnEliteDirect(g_mutateType))
		{
			spawned++;
		}
	}
	// 波次广播: 每种精英一句专属提示 (ELITE_SPAWN_MSG 与 ELITE_NAMES 同下标)
	// 只在真的刷出至少一只时播, 避免"喊了却没人来"
	if (spawned > 0 && g_mutateType >= 0 && g_mutateType < ELITE_SPAWN_MSG.len())
	{
		local en = "";
		if (g_mutateType < ELITE_SPAWN_MSG_EN.len())
		{
			en = ELITE_SPAWN_MSG_EN[g_mutateType];
		}
		BroadcastBN(ELITE_SPAWN_MSG[g_mutateType], en);
	}
}

// ============================================================
//  精英种类加权抽取: 追踪虫 (索引 0) 权重 ELITE_TRACKER_WEIGHT, 其余 1.0
//  prevType >= 0 时排除该类型 (避免连续两波同种); 只剩一种候选时等价于必选它。
// ============================================================
function EliteTypeWeight(t)
{
	return (t == 0) ? ELITE_TRACKER_WEIGHT : 1.0;
}

function RandomEliteType(prevType)
{
	local nTypes = ELITE_NAMES.len();
	if (nTypes <= 1)
	{
		return 0;
	}
	local totalW = 0.0;
	for (local i = 0; i < nTypes; i++)
	{
		if (i != prevType)
		{
			totalW += EliteTypeWeight(i);
		}
	}
	if (totalW <= 0.0)
	{
		return 0;
	}
	local r = RandomFloat(0.0, totalW);
	for (local i = 0; i < nTypes; i++)
	{
		if (i == prevType)
		{
			continue;
		}
		r -= EliteTypeWeight(i);
		if (r <= 0.0)
		{
			return i;
		}
	}
	return 0;
}

// 生成一波混合精英: 总数按普通精英波标准 (ELITE_WAVE_MIN~MAX x 人数倍率),
// 从候选池 (ELITE_NAMES 排除 MIXED_WAVE_EXCLUDE) 随机挑 2~4 种, 数量随机分配,
// 复用 SpawnEliteDirect, 刷点/变异/锁敌逻辑与单一精英波完全一致。
function TickMixedEliteWave(scale)
{
	local nTypes = ELITE_NAMES.len();
	// 候选池: 排除指定索引
	local pool = [];
	for (local i = 0; i < nTypes; i++)
	{
		local skip = false;
		foreach (ex in MIXED_WAVE_EXCLUDE)
		{
			if (i == ex)
			{
				skip = true;
				break;
			}
		}
		if (!skip)
		{
			pool.append(i);
		}
	}
	if (pool.len() < 1)
	{
		return;
	}
	// 总数: 与普通精英波同一标准
	local total = ScaledWaveCount(ELITE_WAVE_MIN, ELITE_WAVE_MAX, scale, 0);
	if (total < 1)
	{
		return;
	}
	// 参与种类数: 2~4, 受总数与候选池大小约束
	local k = RandomInt(MIXED_WAVE_MIN_TYPES, MIXED_WAVE_MAX_TYPES);
	if (k > pool.len()) { k = pool.len(); }
	if (k > total) { k = total; }
	if (k < 1) { k = 1; }
	// 加权不放回抽取前 k 个 (追踪虫 ELITE_TRACKER_WEIGHT 倍权重)
	local picked = [];
	while (picked.len() < k && pool.len() > 0)
	{
		local totalW = 0.0;
		foreach (i in pool)
		{
			totalW += EliteTypeWeight(i);
		}
		local r = RandomFloat(0.0, totalW);
		local pickAt = 0;
		for (local i = 0; i < pool.len(); i++)
		{
			r -= EliteTypeWeight(pool[i]);
			if (r <= 0.0)
			{
				pickAt = i;
				break;
			}
		}
		picked.append(pool[pickAt]);
		for (local i = pickAt; i < pool.len() - 1; i++)
		{
			pool[i] = pool[i + 1];
		}
		pool.resize(pool.len() - 1);
	}
	pool = picked;
	// 每种先分 1 只, 剩余随机追加
	local used = [];
	for (local i = 0; i < k; i++)
	{
		used.append(1);
	}
	for (local i = 0; i < (total - k); i++)
	{
		local idx = RandomInt(0, k - 1);
		used[idx] = used[idx] + 1;
	}
	// 生成并统计实际刷出数量
	local spawned = 0;
	local names = "";
	for (local i = 0; i < k; i++)
	{
		local t = pool[i];
		local ok = 0;
		for (local n = 0; n < used[i]; n++)
		{
			if (SpawnEliteDirect(t))
			{
				ok++;
				spawned++;
			}
		}
		if (ok > 0)
		{
			if (names != "")
			{
				names = names + " + ";
			}
			names = names + ELITE_NAMES[t] + "x" + ok;
		}
	}
	if (spawned > 0)
	{
		BroadcastBN("【混合精英波】" + names, "[MIXED ELITE WAVE]");
	}
}

// 在引擎验证过的合法刷怪点直接生成一只精英 (不扫描全场, 不动地图预刷虫)。
// Director.FindHordePosition 内部 UpdateCandidateNodes + FindHordePos: 带距离区间
// (asw_horde_min/max_distance) + BuildRouteForHull 路线校验 + 防刷在不可破坏门后,
// 返回的点是远的、合法的、玩家视野外的 (asw_gamerules_vscript.cpp:253-272)。
function SpawnEliteDirect(t)
{
	local pos = null;
	try { pos = Director.FindHordePosition(RandomInt(0, 1) == 0); } catch (e) {}
	if (pos == null)
	{
		return false;   // 无合法点则本只放弃, 下一波再试 (不会误伤预刷虫)
	}

	local a = null;
	if (t == 4)       // 泰坦自爆虫
	{
		a = SpawnAlien("asw_boomer", pos);
	}
	else if (t == GHOST_BOOMER_TYPE)  // 幽灵自爆虫: 同底材, 独立变异
	{
		a = SpawnAlien("asw_boomer", pos);
	}
	else if (t == 5)  // 寄生虫
	{
		a = SpawnAlien("asw_parasite", pos);
	}
	else if (t == 1)  // 武斗虫: 必须生成前写 flinchable=0 (免硬直)
	{
		a = SpawnAlien("asw_drone_uber", pos, { flinchable = "0", teslable = "0" });
	}
	else if (t == BUZZER_TYPE)  // 大型蚊蜂: 生成前写 teslable=0 (电击不硬直/不减速)
	{
		a = SpawnAlien("asw_buzzer", pos, { teslable = "0" });
	}
	else if (t == DORMANT_BRAWLER_TYPE)  // 休眠武斗虫: 底材同武斗虫, 免硬直
	{
		a = SpawnAlien("asw_drone_uber", pos, { flinchable = "0", teslable = "0" });
	}
	else if (t == 7)  // 暗影蚁狮 (HL2 系 NPC, 已注册为 npc_antlionguard_normal)
	{
		a = SpawnAlien("npc_antlionguard_normal", pos);
	}
	else if (t == 8)  // 收割者
	{
		a = SpawnAlien("asw_harvester", pos);
	}
	else if (t == CARRIER_TYPE)  // 寄生爪虫: 武斗虫底材, 背上挂 parasite 模型 (同 ASBI)
	{
		a = SpawnAlien("asw_drone_uber", pos);
	}
	else if (t == RANGER_TYPE)  // 精英喷射虫: asw_ranger 底材 (远程点射)
	{
		a = SpawnAlien("asw_ranger", pos);
	}
	else if (t == MORTAR_TYPE)  // 精英炮浆虫: asw_mortarbug 底材 (抛射炮弹)
	{
		a = SpawnAlien("asw_mortarbug", pos);
	}
	else              // 追踪/电甲/重甲/潜猎/烈焰: 普通爪虫底材
	{
		a = SpawnAlien("asw_drone", pos);
	}
	if (a == null)
	{
		return false;
	}
	if (t == GHOST_BOOMER_TYPE)
	{
		// 幽灵自爆虫: 这里直接变异(无碰撞+半透明紫, 其余原版), 不进 MutateElite/g_eliteIdx
		MutateGhostBoomer(a);
		try { a.ChaseNearestMarine(); } catch (e) {}
	}
	else 	if (t == CARRIER_TYPE)
	{
		// 寄生爪虫: 走 ASBI 原版行为 —— 不套脚本精英变异 (保持武斗虫原版血量/体型),
		// 只做橙色染色 + 背上挂 parasite 模型, 死亡时放出一只真寄生虫。
		// 因为它不算脚本精英, TickAsbiNormalSpeed / 伤害补偿都会按"普通异形"处理。
		try { a.ChaseNearestMarine(); } catch (e) {}
		AttachCarrierParasite(a);
	}
	else if (t == 5)
	{
		// 寄生虫: 保持原语义 —— 不进 g_eliteIdx, 不加变异特效, 只锁敌
		try { a.ChaseNearestMarine(); } catch (e) {}
	}
	else
	{
		MutateElite(a, t);
	}
	return true;
}

// 旧机制 (全场扫描普通虫变异) 已废弃, 由 SpawnEliteDirect 直接生成精英替代。
// 保留函数体仅为回退参考; 立刻返回, 不执行任何实体操作。
// 废弃原因: Entities.FindByClassname 会扫到地图预刷虫 (uber_drones=15 / boomers=5)
// 和引擎自然刷的虫, 导致精英在玩家附近突然冒出来。
function TickMutate()
{
	return;

	/* 以下为废弃的旧实现 (不可达)
	// 寄生虫波: 引擎 horde 刷出的普通虫 Kill 掉, 原位换成 asw_parasite
	// (引擎不刷寄生虫; 引擎选点合法, 替换后绝不卡墙)
	if (g_paraPending > 0)
	{
		if (Time() > g_paraExpireAt)
		{
			g_paraPending = 0;
		}
		else
		{
			local killed = {};   // 本拍已 Kill 的实体 (Kill 下一帧才移除, 防同拍重复处理)
			foreach (cls in ["asw_drone", "asw_drone_jumper", "asw_drone_uber"])
			{
				local a = null;
				while (g_paraPending > 0 && (a = Entities.FindByClassname(a, cls)) != null)
				{
					if (a == null || !a.IsValid() || a.GetHealth() <= 0)
					{
						continue;
					}
					local aidx = a.entindex();
					if ((aidx in g_eliteIdx) || (aidx in killed))
					{
						continue;
					}
					killed[aidx] <- true;
					local pos = a.GetOrigin();
					try { EntFireByHandle(a, "Kill", "", 0, null, null); } catch (e) {}
					local p = SpawnAlien("asw_parasite", pos);
					if (p != null)
					{
						try { p.ChaseNearestMarine(); } catch (e) {}
					}
					g_paraPending--;
				}
			}
		}
	}
	// 自爆虫波: 引擎 horde 刷出的普通虫 Kill 掉, 原位换成 asw_boomer 再变异成精英
	// (引擎选点合法, 不会出现 "NPC asw_boomer stuck in wall")
	if (g_boomerPending > 0)
	{
		if (Time() > g_boomerExpireAt)
		{
			g_boomerPending = 0;
		}
		else
		{
			local bKilled = {};
			foreach (cls in ["asw_drone", "asw_drone_jumper", "asw_drone_uber"])
			{
				local ba = null;
				while (g_boomerPending > 0 && (ba = Entities.FindByClassname(ba, cls)) != null)
				{
					if (ba == null || !ba.IsValid() || ba.GetHealth() <= 0)
					{
						continue;
					}
					local bidx = ba.entindex();
					if ((bidx in g_eliteIdx) || (bidx in bKilled))
					{
						continue;
					}
					bKilled[bidx] <- true;
					local bpos = ba.GetOrigin();
					try { EntFireByHandle(ba, "Kill", "", 0, null, null); } catch (e) {}
					local nb = SpawnAlien("asw_boomer", bpos);
					if (nb != null)
					{
						MutateElite(nb, 4);
					}
					g_boomerPending--;
				}
			}
		}
	}
	// 红巨爪虫波: 引擎 horde 刷出的普通虫 Kill 掉, 原位换成 asw_drone_uber
	// 只有新建实体才能在 Spawn 前写 flinchable=0 (m_bFlinchable 非网络属性, 已刷出的虫改不了)
	if (g_redPending > 0)
	{
		if (Time() > g_redExpireAt)
		{
			g_redPending = 0;
		}
		else
		{
			local rKilled = {};
			foreach (cls in ["asw_drone", "asw_drone_jumper", "asw_drone_uber"])
			{
				local ra = null;
				while (g_redPending > 0 && (ra = Entities.FindByClassname(ra, cls)) != null)
				{
					if (ra == null || !ra.IsValid() || ra.GetHealth() <= 0)
					{
						continue;
					}
					local ridx = ra.entindex();
					if ((ridx in g_eliteIdx) || (ridx in rKilled))
					{
						continue;
					}
					rKilled[ridx] <- true;
					local rpos = ra.GetOrigin();
					try { EntFireByHandle(ra, "Kill", "", 0, null, null); } catch (e) {}
					local nr = SpawnAlien("asw_drone_uber", rpos, { flinchable = "0", teslable = "0" });
					if (nr != null)
					{
						MutateElite(nr, 1);
					}
					g_redPending--;
				}
			}
		}
	}
	if (g_mutatePending <= 0)
	{
		return;
	}
	local pool = (g_mutateType == 4) ? ["asw_boomer"] : ["asw_drone", "asw_drone_jumper", "asw_drone_uber"];
	foreach (cls in pool)
	{
		local a = null;
		while (g_mutatePending > 0 && (a = Entities.FindByClassname(a, cls)) != null)
		{
			if (a == null || !a.IsValid() || a.GetHealth() <= 0)
			{
				continue;
			}
			local aidx = a.entindex();
			if (aidx in g_eliteIdx)
			{
				continue;   // 已是精英, 跳过
			}
			MutateElite(a, g_mutateType);
			g_mutatePending--;
		}
	}
	*/
}

// 把一只虫变异为本波指定精英类型 (血量均以顶部常量为准):
// 0 追踪虫(TRACKER_HP,速度x1.7,优先咬VIP) / 1 武斗虫(RED_GIANT_HP,免硬直,速度x1.4,近战伤害x1.5,撞倒玩家) /
// 2 电甲虫(ELITE_HP) / 3 重甲虫(BLUE_GIANT_HP,体型1.5,速度x0.5,撞倒玩家) /
// 4 泰坦自爆虫(BOOMER_HP,体型2倍,炮弹62只) / 6 潜猎虫(STALKER_HP,隐身,追杀VIP)
function MutateElite(a, t)
{
	g_eliteIdx[a.entindex()] <- true;
	if (t == 0)
	{
		// 追踪虫: 青色 (TRACKER_TINT, 乘色把红通道清零 -> 暖橄榄变青绿) + TRACKER_HP + 移速 x1.7,
		// 仇恨由 TickTrackers 每拍指向最近存活要员; 引擎在两次刷新之间若顺手打了别人,
		// 伤害照常结算 (虫族对任何玩家都必须有伤害), 伤害钩子只会立刻把仇恨纠偏回要员
		try { EntFireByHandle(a, "Color", TRACKER_TINT, 0, a, a); } catch (e) {}
		a.SetMaxHealth(TRACKER_HP);
		a.SetHealth(TRACKER_HP);
		// 移速 x2: m_fSpeedScale 直接参与 GetIdealSpeed() 计算 (asw_inhabitable_npc.cpp:466)
		try { NetProps.SetPropFloat(a, "m_fSpeedScale", TRACKER_SPEED_MULT); } catch (e) {}
		g_trackers[a.entindex()] <- true;
		g_vipHunters[a.entindex()] <- true;
	}
	else if (t == 1)
	{
		// 武斗虫 (原红巨爪): 红色 + 体型 1.2 + RED_GIANT_HP + 移速 x1.4 + 近战伤害 x1.5
		// 免硬直: 实体是由 SpawnAlien(..., {flinchable="0"}) 新建的,
		// m_bFlinchable=False 后 ShouldStumble 直接返回 false (asw_ai_behavior_flinch.cpp:221)
		a.SetMaxHealth(RED_GIANT_HP);
		a.SetHealth(RED_GIANT_HP);
		try { EntFireByHandle(a, "Color", "255 0 0", 0, a, a); } catch (e) {}
		TrySetModelScale(a, BRAWLER_SCALE);
		try { NetProps.SetPropFloat(a, "m_fSpeedScale", BRAWLER_SPEED_MULT); } catch (e) {}
		// 登记为武斗虫: 伤害钩子按 BRAWLER_DMG_MULT 放大 + 命中玩家按概率撞倒;
		// TickMeleeTables 只负责清理失效句柄
		g_brawlers[a.entindex()] <- a;
	}
	else if (t == 2)
	{
		// 电甲虫: 真电甲虫 = 普通虫颜色 + 周身电环绕材质 (不染色!)
		// 电材质 = 引擎客户端按 m_bElectroStunned 渲染 (c_asw_inhabitable_npc.cpp:194),
		// 但 NPCThink 会在 m_flElectroStunSlowMoveTime < curtime 时清掉该标志
		// (asw_inhabitable_npc.cpp:259-266), 故必须同时把时间戳设为极大值
		// 副作用: ElectroStun 期间移速乘 asw_alien_stunned_speed, txt 已下发为 1 (不减速)
		a.SetMaxHealth(ELITE_HP);
		a.SetHealth(ELITE_HP);
		TrySetModelScale(a, 1.2);
		try { a.__KeyValueFromInt("Teslable", 0); } catch (e) {}
		// 注意: __KeyValueFrom* 只对 Spawn 前的实体有效, 已刷出的虫必须走 NetProps 写网络属性
		try { NetProps.SetPropBool(a, "m_bElectroStunned", true); }
		catch (e) { try { a.__KeyValueFromInt("m_bElectroStunned", 1); } catch (e2) {} }
		try { NetProps.SetPropFloat(a, "m_flElectroStunSlowMoveTime", Time() + 60.0); } catch (e) {}
		g_zappers[a.entindex()] <- 0.0;
	}
	else if (t == 3)
	{
		// 重甲虫 (原蓝巨虫): 高饱和蓝 0 80 255 + 体型 1.5 + BLUE_GIANT_HP + 移速 0.5
		a.SetMaxHealth(BLUE_GIANT_HP);
		a.SetHealth(BLUE_GIANT_HP);
		try { EntFireByHandle(a, "Color", "0 80 255", 0, a, a); } catch (e) {}
		TrySetModelScale(a, BLUE_GIANT_SCALE);
		// 移速 0.5 倍: m_fSpeedScale 默认 1.0, 直接乘进 GetIdealSpeed()
		// (asw_inhabitable_npc.cpp:466), 设 0.5 即原速一半
		try { NetProps.SetPropFloat(a, "m_fSpeedScale", BLUE_GIANT_SPEED_MULT); } catch (e) {}
		// 登记为重甲虫: 伤害不放大, 但命中玩家时按 KNOCK_CHANCE 把人撞倒 (见 TryKnockdownMarine)
		g_heavies[a.entindex()] <- a;
	}
	else if (t == 6)
	{
		// 潜猎虫: 普通爪虫底材 + STALKER_HP + 完全隐身 (打中玩家/受击显形 1 秒, 与暗影蚁狮一致), 追杀 VIP
		a.SetMaxHealth(STALKER_HP);
		a.SetHealth(STALKER_HP);
		local sidx = a.entindex();
		g_stalkers[sidx] <- { ent = a, revealAt = 0.0 };
		g_vipHunters[sidx] <- true;
		SetStalkerHidden(a, true);
		// 刷新即随机起播共享 BGM (曲目与梦魇虫 / 暗影蚁狮一致; 已在播则不打断当前这首)
		StartSleeperBgm(Time());
	}
	else if (t == 7)
	{
		// 暗影蚁狮: 血量 ANTGUARD_HP + 移速 x1.8 (C1 家族/C2 定制, m_flPlaybackRate 直接乘进 GetIdealSpeed)
		// + 冲撞/近战封顶 60 (伤害钩子按 g_antlions 处理); 体型略放大 + 青蓝染色便于辨识
		a.SetMaxHealth(ANTGUARD_HP);
		a.SetHealth(ANTGUARD_HP);
		TrySetModelScale(a, ANTGUARD_SCALE);
		try { EntFireByHandle(a, "Color", ANTGUARD_TINT, 0, a, a); } catch (e) {}
		try { NetProps.SetPropFloat(a, "m_flPlaybackRate", ANTGUARD_PLAYBACK); } catch (e) {}
		g_antlions[a.entindex()] <- a;
		g_antlionReveal[a.entindex()] <- 0.0;
		SetShadowAntlionHidden(a, true);
		// 刷新即随机起播共享 BGM (曲目与梦魇虫一致; 已在播则不打断当前这首)
		StartSleeperBgm(Time());
	}
	else if (t == 8)
	{
		// 超级收割者: 血量 HARVESTER_HP; 产崽上限/间隔/崽属性由 EnsureHarvesterConvars 全局下发
		a.SetMaxHealth(HARVESTER_HP);
		a.SetHealth(HARVESTER_HP);
		TrySetModelScale(a, HARVESTER_SCALE);
		// 本版 asw_harvester_speedboost 已按 ASBI 改成 1.0 (原 C2 是 1.4),
		// 用 m_fSpeedScale 补回 1.4, 超级收割者移速与 C2 完全一致。
		try { NetProps.SetPropFloat(a, "m_fSpeedScale", NORMAL_SPEED_FALLBACK); } catch (e) { ErrOnce("harvspeed", e); }
		g_harvesters[a.entindex()] <- a;
		try { printl("[护送][收割者] 超级收割者已登记 idx=" + a.entindex() + " hp=" + a.GetHealth()); } catch (e) {}
	}
	else if (t == FLAME_CLAW_TYPE)
	{
		// 烈焰爪虫: 独立脚本移速倍率 1.3
		a.SetMaxHealth(FLAME_CLAW_HP);
		a.SetHealth(FLAME_CLAW_HP);
		TrySetModelScale(a, FLAME_CLAW_SCALE);
		try { NetProps.SetPropFloat(a, "m_fSpeedScale", FLAME_CLAW_SPEED_MULT); } catch (e) { ErrOnce("flamespeed", e); }
		local fidx = a.entindex();
		g_flameElites[fidx] <- { ent = a, lastPos = a.GetOrigin(), nextFireAt = 0.0 };
		try { a.Ignite(FLAME_BODY_IGNITE_SECS); } catch (e) { ErrOnce("flameignite", e); }
	}
	else if (t == BUZZER_TYPE)
	{
		// 大型蚊蜂: 血 250 / 体型 1.8 / 移速 2 倍 / 原版外观; 伤害 x3 由伤害钩子处理
		a.SetMaxHealth(BUZZER_HP);
		a.SetHealth(BUZZER_HP);
		TrySetModelScale(a, BUZZER_SCALE);
		try { NetProps.SetPropFloat(a, "m_fSpeedScale", BUZZER_SPEED_MULT); } catch (e) { ErrOnce("buzzerspeed", e); }
		g_bigBuzzers[a.entindex()] <- true;
	}
	else if (t == DORMANT_BRAWLER_TYPE)
	{
		// 休眠武斗虫: 属性同武斗虫, 血量 2300; 生成即冻结, 累计 300 伤害唤醒
		MutateDormantBrawler(a);
	}
	else if (t == RANGER_TYPE)
	{
		// 精英喷射虫: 血 600 / 体型 1.2 / 淡红; 伤害 x2.5 由伤害钩子处理。
		// 只换底材与属性, 攻击方式(远程抛射 asw_mortar_round)保持引擎原样。
		a.SetMaxHealth(RANGER_HP);
		a.SetHealth(RANGER_HP);
		TrySetModelScale(a, RANGER_SCALE);
		try { EntFireByHandle(a, "Color", RANGER_TINT, 0, a, a); } catch (e) {}
		g_eliteDamageMul[a.entindex()] <- { ent = a, mult = RANGER_DMG_MULT };
	}
	else if (t == MORTAR_TYPE)
	{
		// 精英炮浆虫: 血 1000 / 体型 1.4 / 红; 伤害 x2 由伤害钩子处理
		// (炮弹 RadiusDamage 的 attacker 就是炮弹 owner = 本体, 所以能吃到倍率)。
		// 弹速/引信/移速/重力由 EnsureMortarConvars 全局下发。
		a.SetMaxHealth(MORTAR_HP);
		a.SetHealth(MORTAR_HP);
		TrySetModelScale(a, MORTAR_SCALE);
		try { EntFireByHandle(a, "Color", MORTAR_TINT, 0, a, a); } catch (e) {}
		g_eliteDamageMul[a.entindex()] <- { ent = a, mult = MORTAR_DMG_MULT };
	}
	else if (t == GHOST_BOOMER_TYPE)
	{
		// 幽灵自爆虫: 无碰撞(打不中) + 半透明紫, 其余全原版(伤害/血量/体型/自爆)
		MutateGhostBoomer(a);
	}
	else
	{
		// 泰坦自爆虫 (asw_boomer 底材): 体型 2 倍, 脚踢固定 200 (OnTakeDamage 钩子按 g_eliteIdx 改写),
		// 死亡瞬间补生成 BOOMER_EXTRA_BLOBS 只炮弹 (引擎硬编码最多 8 只, 8+36=44)
		TrySetModelScale(a, BOOMER_SCALE);
		// 血量 BOOMER_HP (仅此精英变异体; 原版 asw_boomer 由 txt 的 asw_boomer_health 控制, 未改)
		a.SetMaxHealth(BOOMER_HP);
		a.SetHealth(BOOMER_HP);
		local bidx = a.entindex();
		g_boomers[bidx] <- true;
		g_boomerEnt[bidx] <- a;
		g_boomerPos[bidx] <- a.GetOrigin();
		// 自爆虫没有引擎速度 ConVar, 生成时就写好 1.4 倍 (兜底扫描重复写无害)
		try { NetProps.SetPropFloat(a, "m_fSpeedScale", NORMAL_SPEED_FALLBACK); } catch (e) {}
	}
	// 强制锁敌: 引擎索敌有距离限制, 远距刷出的精英会一直发呆;
	// 直接把仇恨指向最近的存活陆战队员 (m_hEnemy, 与追踪虫同一接口)
	try { a.ChaseNearestMarine(); } catch (e) {}
	local best = null;
	local bestD = 0.0;
	local hm = null;
	while ((hm = Entities.FindByClassname(hm, "asw_marine")) != null)
	{
		if (hm.GetHealth() > 0)
		{
			local d = (a.GetOrigin() - hm.GetOrigin()).Length();
			if (best == null || d < bestD)
			{
				best = hm;
				bestD = d;
			}
		}
	}
	if (best != null)
	{
		try { NetProps.SetPropEntity(a, "m_hEnemy", best); } catch (e) {}
	}
}


// 大型蚊蜂的引擎全局 ConVar: 玩家被毒雾影响的时长 (原版默认 0.6)
function EnsureBuzzerConvars()
{
	if (g_buzzerCvarSet)
	{
		return;
	}
	g_buzzerCvarSet = true;
	try { Convars.SetValue("asw_buzzer_poison_duration", BUZZER_POISON_SECS); } catch (e) { ErrOnce("buzzercvar", e); }
}

// 精英炮浆虫的 4 个引擎全局 ConVar (无 per-entity 字段, 只能整局下发)
// 注意: 这些是全局值 —— 同一局内普通炮浆虫也会一起变成这些数值。
function EnsureMortarConvars()
{
	if (g_mortarCvarsSet)
	{
		return;
	}
	g_mortarCvarsSet = true;
	try { Convars.SetValue("asw_mortarbug_spitspeed", MORTAR_SPITSPEED); } catch (e) { ErrOnce("mortarcvar", e); }
	try { Convars.SetValue("asw_mortarbug_shell_fuse", MORTAR_SHELL_FUSE); } catch (e) { ErrOnce("mortarcvar", e); }
	try { Convars.SetValue("asw_mortarbug_speedboost", MORTAR_SPEEDBOOST); } catch (e) { ErrOnce("mortarcvar", e); }
	try { Convars.SetValue("asw_mortarbug_shell_gravity", MORTAR_SHELL_GRAVITY); } catch (e) { ErrOnce("mortarcvar", e); }
}

// 收割者的引擎全局 ConVar: 产崽上限/间隔、崽血量/伤害 (无 per-entity 字段, 只能全局下发)
function EnsureHarvesterConvars()
{
	if (g_harvCvarsSet)
	{
		return;
	}
	g_harvCvarsSet = true;
	try { Convars.SetValue("asw_harvester_max_critters", HARVESTER_MAX_CRITTERS); } catch (e) {}
	try { Convars.SetValue("asw_harvester_spawn_interval", HARVESTER_SPAWN_INT); } catch (e) {}
	// 引擎原生产仔: suppress 必须为 0, 为 1 时引擎完全不产崽 (asw_harvester.cpp:430)
	try { Convars.SetValue("asw_harverter_suppress_children", 0); } catch (e) {}
	try { Convars.SetValue("rd_parasite_defanged_health", HARVESTER_CHILD_HP); } catch (e) {}
	try { Convars.SetValue("asw_parasite_defanged_damage", HARVESTER_CHILD_DMG); } catch (e) {}
}

// 暗影蚁狮相关全局 ConVar (引擎侧没有 per-entity 字段)
//   sk_antlionguard_dmg_charge / dmg_shove: 冲撞 / 近战伤害 (FCVAR_CHEAT, 挑战允许写)
//   asw_shieldbug_knockdown_force: 撞倒的水平力度 —— 同一个 ConVar 也被电甲虫(盾虫)
//   的近战撞倒使用, 所以电甲虫撞人也会一起变强 (全局副作用)。
function EnsureAntlionConvars()
{
	if (g_antCvarsSet)
	{
		return;
	}
	g_antCvarsSet = true;
	try { Convars.SetValue("sk_antlionguard_dmg_charge", ANTGUARD_CHARGE_DMG); } catch (e) {}
	try { Convars.SetValue("sk_antlionguard_dmg_shove", ANTGUARD_MELEE_DMG); } catch (e) {}
	try { Convars.SetValue("asw_shieldbug_knockdown_force", ANTGUARD_KNOCK_FORCE); } catch (e) {}
}

// ML30 激光跳雷: 单发伤害 6000; 爆炸半径保持原版 256
// rd_laser_mine_dmg / rd_laser_mine_dmg_radius 都只有 FCVAR_CHEAT 没有 REPLICATED,
// 挑战 txt 写了在实机也不生效 (仍默认 100 / 256), 必须靠脚本 Convars.SetValue 下发。
// 半径在 Spawn 时写入 m_flDamageRadius (asw_laser_mine.cpp:78), 必须在部署前下发;
// 这里显式写回 256: convar 是服务器级持久, 可能残留其它模式/上一局设过的值。
function EnsureLaserMineConvars()
{
	if (g_lmCvarsSet)
	{
		return;
	}
	g_lmCvarsSet = true;
	try { Convars.SetValue("rd_laser_mine_dmg", 6000); } catch (e) { ErrOnce("lmcvar", e); }
	try { Convars.SetValue("rd_laser_mine_dmg_radius", 256); } catch (e) { ErrOnce("lmcvar", e); }
}

// 精英收割者死亡爆崽: 在尸体周围圆形撒 count 只 xenomite (asw_parasite_defanged)
function SpawnHarvesterDeathBurst(pos, count)
{
	for (local i = 0; i < count; i++)
	{
		local ang = RandomFloat(0.0, 6.2831853);
		local r = RandomFloat(HARVESTER_BURST_R_MIN, HARVESTER_BURST_R_MAX);
		local cpos = Vector(pos.x + cos(ang) * r, pos.y + sin(ang) * r, pos.z + 24.0);
		local c = SpawnAlien("asw_parasite_defanged", cpos);
		if (c != null)
		{
			try { c.ChaseNearestMarine(); } catch (e) {}
		}
	}
}

// 超级收割者产崽: 默认交还引擎 (asw_harverter_suppress_children=0, 间隔 1.0 秒), 原版节奏。
// 引擎产仔速率受 laying_egg 动画长度 (1~2 秒) 主导, 调 spawn_interval 无法再快;
// 要加快只能改为脚本直产 (HARVESTER_MANUAL_SPAWN = true, 按 HARVESTER_SPAWN_INT 直产)。
// C1 版兜底: asw_boomer / asw_ranger / asw_shaman 直接继承 CASW_Inhabitable_NPC,
// 引擎里没有对应的 speedboost ConVar, 只能按实体写 m_fSpeedScale。
// 这三类数量很少 (自爆虫/游侠/萨满), 每 2 秒扫一遍并写一次, 开销可忽略;
// 重复写同一个值无害, 所以不做"只写一次"的簿记 (避免 entindex 复用带来的误判)。
// 本版的普通爪虫/寄生虫移速由 TickAsbiNormalSpeed() 另行处理, 盾虫/炮浆虫/收割者走 txt。
function TickFallbackSpeed(now)
{
	if (now < g_fallbackSpeedAt) { return; }
	g_fallbackSpeedAt = now + 2.0;

	foreach (cls in FALLBACK_SPEED_CLASSES)
	{
		local a = null;
		while ((a = Entities.FindByClassname(a, cls)) != null)
		{
			if (a == null || !a.IsValid() || a.GetHealth() <= 0) { continue; }
			// 本版: 普通自爆虫/游侠/萨满回到 ASBI 的原生 1.0 倍速;
			// 精英 (泰坦自爆虫) 继续用 1.4, 不能被这次对齐拖慢。
			local mult = IsScriptEliteAlien(a.entindex()) ? NORMAL_SPEED_FALLBACK : ASBI_FALLBACK_SPEED;
			try { NetProps.SetPropFloat(a, "m_fSpeedScale", mult); } catch (e) {}
		}
	}
}

// ============================================================
//  C2 Elite WB Hordes: 普通异形移速对齐 ASBI
// ============================================================
// 引擎换算:
//   爪虫(asw_drone_*)/寄生虫 = *_speedboost x 难度系数 x 基础速 x m_fSpeedScale
//     (asw_drone_advanced.cpp:295-330, asw_parasite.cpp:UpdatePlaybackRate)
//   盾虫/炮浆虫/收割者 = 自己的 speedboost x 基础速 x m_fSpeedScale (无难度系数)
// ASBI brutal 的普通爪虫 = 1.9 倍 (asw_alien_speed_scale_insane 1.9, boost 1.0)。
// 本挑战 txt 仍保留 boost 1.4, 所以这里把"非精英"爪虫/寄生虫的 m_fSpeedScale
// 补成 1.9 / (1.4 x 难度系数), 结果与 ASBI 的实际倍速一致;
// 盾虫/炮浆虫/收割者已在 txt 里把 speedboost 直接写成 1.0, 不需要脚本介入。
ASBI_DRONE_SPEED_CLASSES    <- ["asw_drone", "asw_drone_jumper", "asw_drone_uber", "asw_mender"];
ASBI_PARASITE_SPEED_CLASSES <- ["asw_parasite", "asw_parasite_defanged", "asw_xenomite"];
g_asbiSpeedAt <- 0.0;

// 当前技能档位 1..5 (= 引擎 GetSkillLevel: asw_skill 1/2/3/4/5 -> 3/5/7/10/13)
function SkillLevelIndex()
{
	local v = Convars.GetFloat("asw_skill");
	if (v <= 1.0) { return 1; }
	if (v < 3.0) { return 2; }
	if (v < 4.0) { return 3; }
	if (v < 5.0) { return 4; }
	return 5;
}

// 引擎当前对爪虫生效的难度移速系数 (asw_drone_advanced.cpp:303-323)
function EngineAlienSpeedScale()
{
	local tier = 0;
	try { tier = Convars.GetFloat("rd_difficulty_tier").tointeger(); } catch (e) {}
	local insane = 1.2;
	try { insane = Convars.GetFloat("asw_alien_speed_scale_insane"); } catch (e) {}
	local skill = SkillLevelIndex();
	if (tier != 0)
	{
		return insane + (skill - 4) * 0.1 + tier * 0.5;
	}
	if (skill >= 4) { return insane; }
	if (skill == 3)
	{
		local hard = 1.1;
		try { hard = Convars.GetFloat("asw_alien_speed_scale_hard"); } catch (e) {}
		return hard;
	}
	if (skill == 2)
	{
		local normal = 1.0;
		try { normal = Convars.GetFloat("asw_alien_speed_scale_normal"); } catch (e) {}
		return normal;
	}
	local easy = 0.7;
	try { easy = Convars.GetFloat("asw_alien_speed_scale_easy"); } catch (e) {}
	return easy;
}

// ASBI 各难度下普通爪虫的实际倍数 (challenge_asbi.nut: easy 0.7 / normal 1.0 / hard 1.7 /
// insane 1.8 (skill4) / 1.9 (skill5)); tier>0 时引擎在 insane(1.9) 基础上再加档位
function AsbiAlienSpeedTarget()
{
	local tier = 0;
	try { tier = Convars.GetFloat("rd_difficulty_tier").tointeger(); } catch (e) {}
	local skill = SkillLevelIndex();
	if (tier != 0) { return 1.9 + (skill - 4) * 0.1 + tier * 0.5; }
	if (skill >= 5) { return 1.9; }
	if (skill == 4) { return 1.8; }
	if (skill == 3) { return 1.7; }
	if (skill == 2) { return 1.0; }
	return 0.7;
}

// 脚本登记的精英 (变异精英 / 梦魇虫 / 幼虫 / 休眠武斗虫):
// 移速与伤害都不允许被本文件的"普通异形"逻辑碰到
function IsScriptEliteAlien(idx)
{
	if (idx in g_eliteIdx) { return true; }
	if (idx in g_sleepers) { return true; }
	if (idx in g_sleeperMinions) { return true; }
	if (idx in g_dormants) { return true; }
	return false;
}

function TickAsbiNormalSpeed(now)
{
	if (!ASBI_SPEED_ONLY) { return; }
	if (now < g_asbiSpeedAt) { return; }
	g_asbiSpeedAt = now + 2.0;

	local scale = EngineAlienSpeedScale();
	local target = AsbiAlienSpeedTarget();
	local droneRatio = 1.0;
	local paraRatio = 1.0;
	try
	{
		local db = Convars.GetFloat("asw_drone_speedboost") * scale;
		if (db > 0.01) { droneRatio = target / db; }
		local pb = Convars.GetFloat("asw_parasite_speedboost") * scale;
		if (pb > 0.01) { paraRatio = target / pb; }
	}
	catch (e) { return; }

	local groups = [[ASBI_DRONE_SPEED_CLASSES, droneRatio], [ASBI_PARASITE_SPEED_CLASSES, paraRatio]];
	foreach (g in groups)
	{
		local ratio = g[1];
		if (ratio > 0.999 && ratio < 1.001) { continue; }
		foreach (cls in g[0])
		{
			local a = null;
			while ((a = Entities.FindByClassname(a, cls)) != null)
			{
				if (a == null || !a.IsValid() || a.GetHealth() <= 0) { continue; }
				if (IsScriptEliteAlien(a.entindex())) { continue; }
				// 只改速度倍率 m_fSpeedScale, 不碰 m_flPlaybackRate (动画节奏保持引擎原样)
				try { NetProps.SetPropFloat(a, "m_fSpeedScale", ratio); } catch (e) {}
			}
		}
	}
}

// ============================================================
//  C2 Elite WB Hordes: 寄生爪虫 (= ASBI 的 drone_mutation_carrier)
// ============================================================
// ASBI 的 resource/alien_selection_asbi.txt 里有一条 PRESPAWN:
//   "AlienClass" "asw_drone_uber" / "VScript" "drone_mutation_carrier"
// 官方脚本 drone_mutation_carrier.nut 的做法:
//   建一个 prop_dynamic (parasite.mdl, DefaultAnim=ragdoll, 无碰撞/无阴影),
//   挂到爪虫模型的 blood_spray 骨骼上, 爪虫染色 250 103 5;
//   爪虫死亡时在挂件位置生成一只真的 asw_parasite。
// 本挑战没有 alien_selection_<挑战名>.txt, 也无法给单个 NPC 绑 VScript 作用域,
// 所以在 SpawnEliteDirect 里用同样手法挂件, 死亡由 TickCarriers 统一处理。
g_carriers <- [];

function AttachCarrierParasite(drone)
{
	if (drone == null) { return; }

	local prop = null;
	try
	{
		prop = Entities.CreateByClassname("prop_dynamic");
		if (prop == null) { return; }
		prop.__KeyValueFromString("model", CARRIER_PROP_MODEL);
		prop.__KeyValueFromString("DefaultAnim", "ragdoll");
		prop.__KeyValueFromInt("DisableBoneFollowers", 1);
		prop.__KeyValueFromInt("solid", 0);
		prop.__KeyValueFromInt("disableshadows", 1);
		prop.SetOrigin(drone.GetOrigin());
		prop.Spawn();
		prop.SetOwner(drone);
		try { prop.SetParent(drone); }
		catch (e) { EntFireByHandle(prop, "SetParent", "!activator", 0, drone, drone); }
		EntFireByHandle(prop, "SetParentAttachment", CARRIER_ATTACHMENT, 0, drone, drone);
		EntFireByHandle(drone, "Color", CARRIER_TINT, 0, drone, drone);
	}
	catch (e)
	{
		ErrOnce("carrierprop", e);
		return;
	}

	// SetParentAttachment 下一帧才生效, 之后再让挂件转正 (官方脚本用 FireUser1 做同一步)
	local fixAt = 0.0;
	try { fixAt = Time() + 0.2; } catch (e) {}
	g_carriers.append({ drone = drone, prop = prop, fixAt = fixAt });
}

// 每帧检查: 爪虫死了就在挂件位置放一只真寄生虫, 然后删掉挂件。
function TickCarriers()
{
	if (g_carriers.len() == 0) { return; }

	local keep = [];
	foreach (c in g_carriers)
	{
		local d = c.drone;
		local dead = true;
		try { dead = (d == null || !d.IsValid() || d.GetHealth() <= 0); } catch (e) { dead = true; }

		if (!dead)
		{
			if (c.fixAt > 0.0)
			{
				local t = 0.0;
				try { t = Time(); } catch (e) {}
				if (t >= c.fixAt)
				{
					c.fixAt = 0.0;
					try { if (c.prop != null && c.prop.IsValid()) { c.prop.SetLocalAngles(0, 90, 0); } } catch (e) {}
				}
			}
			keep.append(c);
			continue;
		}

		local pos = null;
		try { if (c.prop != null && c.prop.IsValid()) { pos = c.prop.GetOrigin(); } } catch (e) {}
		try { if (c.prop != null && c.prop.IsValid()) { c.prop.Destroy(); } } catch (e) {}
		if (pos != null)
		{
			local p = SpawnAlien("asw_parasite", pos);
			if (p != null) { try { p.ChaseNearestMarine(); } catch (e) {} }
		}
	}
	g_carriers = keep;
}

// 普通异形伤害补偿系数 = 全人数难度系数 / 当前(按人数下调后)难度系数
// (asw_gamerules.cpp: asw_adjust_difficulty_by_number_of_marines=1 时 3 人 -1 级, <=2 人 -2 级;
//  普通爪虫近战 = 15 x (1 + (难度-5) x 0.2), brutal 单人 33 / 3 人 36 / 4 人以上 39)
// 命中很频繁, 所以结果缓存 1 秒: 只有人数变化才会变, 不必每次挨打都扫一遍实体。
g_asbiDmgRatioAt <- -100.0;
g_asbiDmgRatio <- 1.0;

// 读 asw_gamerules proxy 上的 DT_ASWGameRules 整数字段: 先试裸名 (SearchSendTable
// 会递归 offset=0 的子表), 失败再试完整路径 "asw_gamerules_data.<name>"。
// 取不到返回 -1。参照 StimRulesFloat 的写法 (asw_gamerules.cpp:1000 就有
// SendPropInt(SENDINFO(m_iMissionDifficulty)))。
function RulesInt(rules, name)
{
	local v = -1;
	try { v = NetProps.GetPropInt(rules, name); } catch (e) { v = -1; }
	if (v >= 0)
	{
		return v;
	}
	try { v = NetProps.GetPropInt(rules, "asw_gamerules_data." + name); } catch (e2) { v = -1; }
	return v;
}

// 引擎当前生效的任务难度 (开局快照): 技能档 + tier*12 + 战役修正 + 开局人数调整。
// 返回 -1 表示读不到。
function EngineMissionDifficulty()
{
	local rules = null;
	try { rules = Entities.FindByClassname(null, "asw_gamerules"); } catch (e) { rules = null; }
	if (rules == null || !rules.IsValid())
	{
		return -1;
	}
	return RulesInt(rules, "m_iMissionDifficulty");
}

function AsbiNormalDamageRatio()
{
	local now = 0.0;
	try { now = Time(); } catch (e) {}
	if (now - g_asbiDmgRatioAt < 1.0) { return g_asbiDmgRatio; }
	g_asbiDmgRatioAt = now;

	local diff = 13;
	local skill = Convars.GetFloat("asw_skill");
	if (skill <= 1.0) { diff = 3; }
	else if (skill < 3.0) { diff = 5; }
	else if (skill < 4.0) { diff = 7; }
	else if (skill < 5.0) { diff = 10; }
	try { diff += Convars.GetFloat("rd_difficulty_tier").tointeger() * 12; } catch (e) {}
	if (diff < 2) { diff = 2; }

	local step = 0.2;
	try { step = Convars.GetFloat("asw_difficulty_alien_damage_step"); } catch (e) {}
	if (step <= 0.0) { step = 0.2; }
	local full = 1.0 + (diff - 5) * step;

	// ── cur = 引擎实际用的难度系数: 直接读引擎权威值, 不再靠数人数去猜 ──
	// 引擎在 OnSkillLevelChanged (asw_gamerules.cpp:7457-7491) 里把难度算好并缓存进
	// m_iMissionDifficulty: 技能档 + rd_difficulty_tier*12 + 战役修正 +
	// 开局人数调整 (asw_adjust_difficulty_by_number_of_marines: 3 人 -1, <=2 人 -2)。
	// 那是**开局快照**, 中途有人进出/掉线都不会重算。
	// 旧实现每秒数 asw_marine_resource 实体猜人数, 与引擎快照口径不一致:
	// 中途有人进来就变成"引擎已降级、脚本以为没降" -> 补回系数算成 1 ->
	// 伤害停在引擎降级后的值 (实测 defanged parasite 一口 72, 而非 ASBI 口径的 75)。
	local cur = 0.0;
	local dEngine = EngineMissionDifficulty();
	if (dEngine >= 2)
	{
		cur = 1.0 + (dEngine - 5) * step;
	}
	else
	{
		// 读不到引擎难度 -> 退回旧的按人数估算 (仅兜底)
		local n = 0;
		local r = null;
		while ((r = Entities.FindByClassname(r, "asw_marine_resource")) != null) { n++; }
		local adj = 0;
		if (n == 3) { adj = 1; }
		else if (n <= 2) { adj = 2; }
		cur = 1.0 + (diff - adj - 5) * step;
	}
	if (cur <= 0.05) { g_asbiDmgRatio = 1.0; return g_asbiDmgRatio; }
	g_asbiDmgRatio = full / cur;
	// 每秒一行, 方便实机核对"引擎难度"与"脚本口径"是否一致
	try
	{
		printl("[ASBI难度] 引擎=" + dEngine + " 脚本=" + diff + " cur=" + cur
			+ " full=" + full + " ratio=" + g_asbiDmgRatio);
	}
	catch (eL) {}
	return g_asbiDmgRatio;
}

function TickSuperHarvester(now)
{
	if (g_escortDone) { return; }
	if (!HARVESTER_MANUAL_SPAWN || g_harvManualOff) { return; }   // 默认关: 由引擎原生产仔

	// 清理已不属于任何活收割者的孤儿产仔计时/句柄表
	local orphan = [];
	foreach (hidx, t in g_harvKidNext)
	{
		if (!(hidx in g_harvesters)) { orphan.append(hidx); }
	}
	foreach (hidx in orphan)
	{
		delete g_harvKidNext[hidx];
		if (hidx in g_harvKids) { delete g_harvKids[hidx]; }
	}

	local dead = [];
	foreach (hidx, h in g_harvesters)
	{
		if (h == null || !h.IsValid() || h.GetHealth() <= 0)
		{
			dead.append(hidx);
			continue;
		}
		local kids = (hidx in g_harvKids) ? g_harvKids[hidx] : [];
		local alive = [];
		foreach (k in kids)
		{
			if (k != null && k.IsValid() && k.GetHealth() > 0) { alive.append(k); }
		}
		g_harvKids[hidx] = alive;
		if (!(hidx in g_harvKidNext))
		{
			g_harvKidNext[hidx] = now + HARVESTER_SPAWN_INT;
			continue;
		}
		if (now < g_harvKidNext[hidx]) { continue; }
		g_harvKidNext[hidx] = now + HARVESTER_SPAWN_INT;
		if (alive.len() >= HARVESTER_MAX_CRITTERS) { continue; }
		// 产崽点必须落在 1.8 倍体型的外壳之外: 原来 ±24 单位会生成在收割者体内,
		// 崽被挤在碰撞体里, 看起来就像"根本没产崽"。改为圆周散布 + 抬高靠重力落地。
		local org = h.GetOrigin();
		local ang = RandomFloat(0.0, 6.2831853);
		local rad = RandomFloat(HARVESTER_KID_RMIN, HARVESTER_KID_RMAX);
		local cpos = Vector(org.x + cos(ang) * rad, org.y + sin(ang) * rad, org.z + HARVESTER_KID_LIFT);
		local c = SpawnAlien("asw_parasite_defanged", cpos);
		if (c != null)
		{
			alive.append(c);
			g_harvSpawnFail = 0;
			if (g_harvSpawnLogged < 6)
			{
				g_harvSpawnLogged++;
				try { printl("[护送][收割者] 产崽 #" + c.entindex() + " hp=" + c.GetHealth() + " 存活=" + alive.len()); } catch (e) {}
			}
			try { c.ChaseNearestMarine(); } catch (e) {}
		}
		else
		{
			// 脚本创建不出来 -> 关掉抑制, 交还引擎原生产仔 (动画节奏, 约 1 秒 1 只)
			g_harvSpawnFail++;
			if (g_harvSpawnFail >= 8)
			{
				try { Convars.SetValue("asw_harverter_suppress_children", 0); } catch (e) {}
				g_harvManualOff = true;
				try { printl("[护送][收割者] 脚本产崽连续失败, 已回退引擎原生产仔"); } catch (e) {}
			}
		}
	}
	foreach (hidx in dead)
	{
		delete g_harvesters[hidx];
		if (hidx in g_harvKidNext) { delete g_harvKidNext[hidx]; }
		if (hidx in g_harvKids) { delete g_harvKids[hidx]; }
	}
}

// ============================================================
//  精英自爆虫: 死亡补生成炮弹
// ============================================================
// 引擎自身爆炸最多 8 只炮弹 (asw_boomer.cpp:310 max_projectiles="8";
// 实际数量 = (8+1)*蓄气进度 再 clamp 到 1~8, 见 asw_ai_behavior_explode.cpp:374-376),
// 这里在死亡瞬间补 BOOMER_EXTRA_BLOBS 只, 合计 8+36=44。
// 生成顺序必须与 Boomer_Blob_Create 一致 (asw_boomer_blob.cpp:261-281):
// 先 Spawn 再 SetOrigin/SetVelocity; 否则 Spawn() 内的模型/移动类型/引信初始化会覆盖先前设置。
// 必须给初速度: 引擎的炮弹是朝四周甩出去的 (min_velocity 150 / max_velocity 450),
// 若速度为零会全部堆在自爆虫脚下、同一帧一起炸, 看起来和原版几只没有区别。
function SpawnBoomerExtraBlobs(pos, owner)
{
	if (g_escortDone)
	{
		return 0;
	}
	local n = 0;
	for (local i = 0; i < BOOMER_EXTRA_BLOBS; i++)
	{
		local blob = null;
		try { blob = Entities.CreateByClassname("asw_boomer_blob"); } catch (e) { blob = null; }
		if (blob == null)
		{
			continue;
		}
		try { blob.Spawn(); } catch (e) { blob = null; }
		if (blob == null)
		{
			continue;
		}
		local ang = RandomFloat(0.0, 6.2831853);
		local spd = RandomFloat(150.0, 450.0);
		try
		{
			// Spawn() 内部会把 m_flDamage/m_DmgRadius 写成 80/165, 必须之后覆盖
			// (两者都在 CBaseGrenade 的 datamap 与 sendtable 里, basegrenade_shared.cpp:37-41/65-66)
			NetProps.SetPropFloat(blob, "m_flDamage", BOOMER_BLOB_DAMAGE);
			NetProps.SetPropFloat(blob, "m_DmgRadius", BOOMER_BLOB_RADIUS);
			blob.SetOrigin(Vector(pos.x + RandomFloat(-16.0, 16.0), pos.y + RandomFloat(-16.0, 16.0), pos.z + 40.0));
			blob.SetVelocity(Vector(cos(ang) * spd, sin(ang) * spd, RandomFloat(150.0, 450.0)));
			if (owner != null && owner.IsValid())
			{
				blob.SetOwner(owner);
			}
		}
		catch (e) {}
		n++;
	}
	if (n > 0)
	{
		printl("[escort VIP] 自爆虫死亡, 额外生成炮弹 " + n + " 只");
	}
	return n;
}

// 兜底: 伤害钩子没拦到的自爆虫 (例如被引擎行为直接 Kill) 每拍检查一次,
// 句柄失效或血量归零即视为死亡, 在最后存活位置补炮弹
function TickBoomerDeaths()
{
	// 幽灵虫炮弹登记清理: 引信 3 秒 (asw_boomer_blob_fuse), 留 15 秒足够;
	// 之后 entindex 可能被引擎回收给别的实体, 留着会误判归属。
	if (g_ghostBlobs.len() > 0)
	{
		local bgone = [];
		foreach (bidx, brec in g_ghostBlobs)
		{
			if (Time() - brec.t > 15.0) { bgone.append(bidx); }
		}
		foreach (bidx in bgone) { delete g_ghostBlobs[bidx]; }
	}
	// ── 幽灵自爆虫: 死亡瞬间对范围内玩家补少量直伤 ──
	// 原版死亡无直伤 (只喷 blob); 这里按用户决定保留 GHOST_BOOMER_DAMAGE 点保底伤害。
	// inflictor=null 绕开动力护甲的"防小爆虫"blob 免伤, 但仍走正常护甲减伤。
	if (g_ghostBoomers.len() > 0)
	{
		local ggone = [];
		foreach (gidx, grec in g_ghostBoomers)
		{
			if (grec.ent != null && grec.ent.IsValid() && grec.ent.GetHealth() > 0)
			{
				grec.pos = grec.ent.GetOrigin();
				continue;
			}
			// 死亡: 正常路径已由 entity_killed 事件处理 (炮弹归零 + 直伤);
			// 这里只做兜底 (事件没触发时), damageDone 保证不重复结算。
			if (!grec.damageDone)
			{
				grec.damageDone = true;
				grec.deadAt = Time();
				local gpos = (grec.pos != null) ? grec.pos : Vector(0, 0, 0);
				try { GhostBoomerMarkBlobs(gpos); } catch (eg) {}
				ApplyGhostBoomerDamage(gpos, null);
			}
			else if (Time() - grec.deadAt > 4.0)
			{
				ggone.append(gidx);
			}
		}
		foreach (gidx in ggone) { delete g_ghostBoomers[gidx]; }
	}
	if (g_boomerEnt.len() < 1)
	{
		return;
	}
	local gone = [];
	foreach (idx, e in g_boomerEnt)
	{
		if (e != null && e.IsValid() && e.GetHealth() > 0)
		{
			g_boomerPos[idx] = e.GetOrigin();
			continue;
		}
		gone.append(idx);
		local pos = (idx in g_boomerPos) ? g_boomerPos[idx] : Vector(0, 0, 0);
		SpawnBoomerExtraBlobs(pos, null);
	}
	foreach (idx in gone)
	{
		if (idx in g_boomerEnt) { delete g_boomerEnt[idx]; }
		if (idx in g_boomers) { delete g_boomers[idx]; }
		if (idx in g_boomerPos) { delete g_boomerPos[idx]; }
	}
}

// 追踪虫 / 潜猎虫打错人时的即时纠偏: 把仇恨拉回最近的要员。
// 口径是"优先", 不是"只打" —— 伤害照常结算, 这里只负责让它下一拍立刻掉头去找 VIP。
// 挂在伤害钩子里, 属于事件驱动, 没有轮询开销。
function PullAggroToVip(a)
{
	if (a == null || !a.IsValid()) { return; }
	local best = null;
	local bestD = 0.0;
	foreach (hVip, e in g_escorts)
	{
		if (hVip == null || !hVip.IsValid() || hVip.GetHealth() <= 0)
		{
			continue;
		}
		local d = (a.GetOrigin() - hVip.GetOrigin()).Length();
		if (best == null || d < bestD)
		{
			best = hVip;
			bestD = d;
		}
	}
	if (best == null) { return; }
	local idx = a.entindex();
	try { NetProps.SetPropEntity(a, "m_hEnemy", best); } catch (e) {}
	// 同步 g_huntTarget, 免得 TickTrackers 认为目标没变而跳过 OrderMoveTo
	local cur = (idx in g_huntTarget) ? g_huntTarget[idx] : null;
	local same = false;
	if (cur != null)
	{
		try { same = (cur.IsValid() && cur == best); } catch (e) { same = false; }
	}
	if (idx in g_huntTarget)
	{
		g_huntTarget[idx] = best;
	}
	else
	{
		g_huntTarget[idx] <- best;
	}
	if (!same && bestD > 600.0)
	{
		try { a.OrderMoveTo(best, false); } catch (e) {}
	}
}

// 追踪虫 / 潜猎虫: 每 0.5 秒把仇恨强制指向最近的存活要员。
// 两条腿一起上:
//   1) netprop m_hEnemy = 该要员 (决定它扑谁);
//   2) OrderMoveTo(要员) —— 引擎的 SetAlienOrders(AOT_MoveTo, 目标), 比 ChaseNearestMarine
//      (AOT_MoveToNearestMarine) 更明确, 覆盖出生时下的"追最近陆战队"指令。
//      只在目标变化时下一次, 避免每 0.5 秒重排一次寻路。
// 目标表 g_vipHunters (entindex -> true = 参与追杀) / g_huntTarget (entindex -> 上次下令的目标)
function TickTrackers(now)
{
	if (now < g_trackersAt)
	{
		return;
	}
	g_trackersAt = now + 0.5;
	if (g_vipHunters.len() == 0)
	{
		return;
	}
	local del = [];
	local newTargets = {};
	foreach (idx, v in g_vipHunters)
	{
		local curTarget = (idx in g_huntTarget) ? g_huntTarget[idx] : null;
		local a = EntIndexToHScript(idx);
		if (a == null || !a.IsValid() || a.GetHealth() <= 0)
		{
			del.append(idx);
			continue;
		}
		local best = null;
		local bestD = 0.0;
		foreach (hVip, e in g_escorts)
		{
			if (hVip == null || !hVip.IsValid() || hVip.GetHealth() <= 0)
			{
				continue;
			}
			local d = (a.GetOrigin() - hVip.GetOrigin()).Length();
			if (best == null || d < bestD)
			{
				best = hVip;
				bestD = d;
			}
		}
		if (best != null)
		{
			try { NetProps.SetPropEntity(a, "m_hEnemy", best); } catch (e) {}
			local changed = true;
			if (curTarget != null)
			{
				try { changed = (!curTarget.IsValid() || curTarget != best); } catch (e) { changed = true; }
			}
			if (changed)
			{
				newTargets[idx] <- best;
				// 只在离得远的时候下一道"走到目标"的指令 (远距刷出的精英不锁敌会原地发呆);
				// 贴近后交给引擎自己的战斗 AI, 免得"移动指令"压住近战
				if (bestD > 600.0)
				{
					try { a.OrderMoveTo(best, false); } catch (e) {}
				}
			}
		}
		else
		{
			// 没有 VIP (单人模式 / 护送名单为空): 退回普通索敌, 否则这些虫会站着发呆
			try { a.ChaseNearestMarine(); } catch (e) {}
		}
	}
	foreach (idx, tgt in newTargets)
	{
		if (idx in g_vipHunters)
		{
			g_huntTarget[idx] <- tgt;
		}
	}
	foreach (idx in del)
	{
		if (idx in g_trackers) { delete g_trackers[idx]; }
		if (idx in g_stalkers) { delete g_stalkers[idx]; }
		if (idx in g_huntTarget) { delete g_huntTarget[idx]; }
		delete g_vipHunters[idx];
	}
}

// 武斗虫 / 重甲虫命中玩家 -> 按概率把人撞倒 (原地摔倒, 不给前冲速度)。
//  - 只对玩家操控的陆战队生效 (IsInhabited(): true=玩家, false=AI 队友), AI 队友不摔;
//  - KNOCK_COOLDOWN 内同一玩家只摔一次 —— 否则三四只围上来会把人永久锁在地上;
//  - 摔倒方向 = 攻击者 -> 受害者 (被撞退的方向), 归一化成单位向量: 有方向、几乎无位移。
//    Knockdown 内部对参数做 Normalized 算朝向, 但 ApplyAbsVelocityImpulse 用的是原值,
//    所以幅度必须压到 1, 否则会把玩家撞飞 (asw_marine.cpp:5714-5735)。
function TryKnockdownMarine(victim, attacker)
{
	if (KNOCK_CHANCE <= 0 || victim == null || !victim.IsValid())
	{
		return;
	}
	local inhabited = false;
	try { inhabited = victim.IsInhabited(); } catch (e) { inhabited = false; }
	if (!inhabited)
	{
		return;
	}
	// 已经倒地 (濒死) 的别再摔, 免得干扰救援
	if (TryGetInt(victim, "m_bKnockedOut", 0) != 0)
	{
		return;
	}
	local vidx = victim.entindex();
	local now = Time();
	if (vidx in g_knockCd)
	{
		if (now < g_knockCd[vidx])
		{
			return;
		}
	}
	if (RandomFloat(0.0, 1.0) > KNOCK_CHANCE)
	{
		return;
	}

	local dx = 0.0;
	local dy = 0.0;
	try
	{
		local d = victim.GetOrigin() - attacker.GetOrigin();
		dx = d.x;
		dy = d.y;
	}
	catch (e) { dx = 0.0; dy = 0.0; }
	local len = sqrt(dx * dx + dy * dy);
	if (len < 1.0)
	{
		// 贴太近算不出方向: 让它朝自己背后摔
		local f = victim.GetForwardVector();
		dx = -f.x;
		dy = -f.y;
		len = sqrt(dx * dx + dy * dy);
		if (len < 0.001)
		{
			dx = 1.0;
			dy = 0.0;
			len = 1.0;
		}
	}
	try { victim.Knockdown(Vector(dx / len, dy / len, 0)); } catch (e) { return; }
	if (vidx in g_knockCd)
	{
		g_knockCd[vidx] = now + KNOCK_COOLDOWN;
	}
	else
	{
		g_knockCd[vidx] <- now + KNOCK_COOLDOWN;
	}
}

// 武斗虫 / 重甲虫实体表维护: 只做"句柄失效就摘掉"的清理, 外加顺手清掉过期的撞倒冷却。
// (历史上这里逐帧抢写 m_flPlaybackRate 加速攻击动画, 但引擎每帧用
//  ConVar asw_drone_attack_speed 覆盖, 不可靠 —— 武斗虫的强化已改为近战伤害 x1.5,
//  见 OnTakeDamage_Alive_Any 的 g_brawlers 分支。)
function TickMeleeTables(now)
{
	if (now < g_brawlersAt)
	{
		return;
	}
	g_brawlersAt = now + 0.5;

	local delB = [];
	foreach (idx, a in g_brawlers)
	{
		if (a == null || !a.IsValid() || a.GetHealth() <= 0)
		{
			delB.append(idx);
		}
	}
	foreach (idx in delB)
	{
		delete g_brawlers[idx];
	}

	local delH = [];
	foreach (idx, a in g_heavies)
	{
		if (a == null || !a.IsValid() || a.GetHealth() <= 0)
		{
			delH.append(idx);
		}
	}
	foreach (idx in delH)
	{
		delete g_heavies[idx];
	}

	local delK = [];
	foreach (idx, t in g_knockCd)
	{
		if (now > t + 30.0)
		{
			delK.append(idx);
		}
	}

	// 暗影蚁狮: m_flPlaybackRate 会被逐段动作重写, 每 0.5 秒补写一次定制倍率 (C1 家族/C2 = 1.8);
	// 同时清理已死亡 / 失效句柄
	local delA = [];
	foreach (idx, a in g_antlions)
	{
		if (a == null || !a.IsValid() || a.GetHealth() <= 0)
		{
			delA.append(idx);
		}
		else
		{
			try { NetProps.SetPropFloat(a, "m_flPlaybackRate", ANTGUARD_PLAYBACK); } catch (e) {}
		}
	}
	foreach (idx in delA)
	{
		delete g_antlions[idx];
		if (idx in g_antlionReveal) { delete g_antlionReveal[idx]; }
	}

	// 收割者: 清理死亡/失效句柄
	local delHr = [];
	foreach (idx, a in g_harvesters)
	{
		if (a == null || !a.IsValid() || a.GetHealth() <= 0)
		{
			delHr.append(idx);
		}
	}
	foreach (idx in delHr)
	{
		delete g_harvesters[idx];
	}
	foreach (idx in delK)
	{
		delete g_knockCd[idx];
	}
}

// ============================================================
//  夜视镜强化: 破隐身 + 范围轰炸
// ============================================================
// ① 破隐身: 全队任意一人开着夜视镜 -> 服务器端把所有梦魇虫/潜猎虫渲染回正常,
//    关掉 (或电量耗尽自动关) 立刻恢复。渲染是服务器状态, 恢复后所有人都看得见,
//    正好实现"对全队都无效"。
// ② 轰炸: 每 NV_BOMB_INTERVAL(2) 秒一发, **不再全图** —— 只在夜视玩家的视野锥
//    (水平半角约 65 度) 或近身 NV_BOMB_NEAR(320) 内挑目标, 且总距离不超过
//    NV_BOMB_RANGE(800)。优先级: 隐身虫 (梦魇虫/潜猎虫) > 血量高 > 距离近。
//    爆炸半径沿用 FG-01 手雷 (280), 对虫族 NV_BOMB_DMG(300), 只遍历虫族白名单,
//    玩家/陆战队员天然免伤。
// 是否"开着"读 SendPropBool m_bVisionActive (asw_weapon_night_vision.cpp:26 / :33)。
g_nvCacheAt <- 0.0;      // NightVisionOn 的缓存时刻 (多处每帧调用, 0.1s 内复用结果)
g_nvCacheVal <- false;

function NightVisionOn()
{
	local now = Time();
	if (now < g_nvCacheAt)
	{
		return g_nvCacheVal;
	}
	g_nvCacheAt = now + 0.1;
	local on = false;
	local w = null;
	while ((w = Entities.FindByClassname(w, "asw_weapon_night_vision")) != null)
	{
		if (w == null || !w.IsValid())
		{
			continue;
		}
		local act = false;
		try { act = NetProps.GetPropBool(w, "m_bVisionActive"); } catch (e) { act = false; }
		if (!act)
		{
			continue;
		}
		// 必须是存活陆战队员身上的那副 (地上被丢掉的夜视镜 m_bVisionActive 可能仍是 true)
		local m = MarineOfWeapon(w);
		if (m == null || !m.IsValid() || m.GetHealth() <= 0)
		{
			continue;
		}
		on = true;
		break;
	}
	g_nvCacheVal = on;
	return on;
}

// 夜视开关瞬间重刷所有隐身单位的渲染, 不必等它们各自的状态机切换
function RefreshInvisRender()
{
	local t = Time();
	local nv = NightVisionOn();
	foreach (idx, rec in g_sleepers)
	{
		local a = rec.ent;
		if (a != null && a.IsValid() && a.GetHealth() > 0)
		{
			SetStalkerHidden(a, rec.invisible);
		}
	}
	foreach (idx, rec in g_stalkers)
	{
		local a = rec.ent;
		if (a == null || !a.IsValid() || a.GetHealth() <= 0)
		{
			continue;
		}
		// 夜视开启 或 revealAt > now (正处在"打中玩家/受击显形"窗口内) -> 半透明暗影显形
		local show = nv || (rec.revealAt > 0.0 && t < rec.revealAt);
		SetStalkerHidden(a, !show, show);
	}
}

// 开着夜视镜的队员 (可能多人同时开)
function NightVisionMarines()
{
	local list = [];
	local w = null;
	while ((w = Entities.FindByClassname(w, "asw_weapon_night_vision")) != null)
	{
		if (w == null || !w.IsValid())
		{
			continue;
		}
		local act = false;
		try { act = NetProps.GetPropBool(w, "m_bVisionActive"); } catch (e) { act = false; }
		if (!act)
		{
			continue;
		}
		local m = MarineOfWeapon(w);
		if (m == null || !m.IsValid() || m.GetHealth() <= 0)
		{
			continue;
		}
		list.append(m);
	}
	return list;
}

// 这只虫此刻是不是隐身状态 (梦魇虫的隐身循环 / 潜猎虫的隐身)
function IsInvisAlien(e)
{
	local idx = e.entindex();
	if (idx in g_sleepers)
	{
		return g_sleepers[idx].invisible;
	}
	if (idx in g_stalkers)
	{
		local rec = g_stalkers[idx];
		return !(rec.revealAt > 0.0 && Time() < rec.revealAt);
	}
	return false;
}

// 夜视轰炸的"休眠保护": 尚未触发攻击行为的梦魇虫 / 休眠武斗虫,
// 既不能被选为目标, 也不能被爆炸的范围伤害波及 (300 伤害会直接打醒它们,
// 跳过"累计伤害唤醒 -> 原地发怒"的机关)。唤醒后 awake=true 才解除保护。
function NightVisionBombSkip(e)
{
	local idx = e.entindex();
	if (idx in g_sleepers)
	{
		local rs = g_sleepers[idx];
		if (!("awake" in rs) || !rs.awake) { return true; }
	}
	if (idx in g_dormants)
	{
		local rd = g_dormants[idx];
		if (!("awake" in rd) || !rd.awake) { return true; }
	}
	return false;
}

// 选轰炸目标: 只在夜视玩家视野锥 / 近身范围内挑, 优先隐身虫, 其次血厚
function NightVisionBombTarget(users)
{
	if (users.len() == 0)
	{
		return null;
	}
	local best = null;
	local bestScore = -1.0;
	foreach (cls in NUKE_CLASSES)
	{
		local e = null;
		while ((e = Entities.FindByClassname(e, cls)) != null)
		{
			if (e == null || !e.IsValid() || e.GetHealth() <= 0)
			{
				continue;
			}
			// 未触发攻击行为的休眠类精英不炸 (梦魇虫 / 休眠武斗虫):
			// 提前炸会直接把它打醒、跳过机关, 玩家开夜视不该白送击杀。
			// 唤醒后 awake=true 才进入可轰炸池。
			if (NightVisionBombSkip(e))
			{
				continue;
			}
			local ep = e.GetOrigin();
			local nearest = -1.0;
			local visible = false;
			foreach (u in users)
			{
				if (u == null || !u.IsValid() || u.GetHealth() <= 0)
				{
					continue;
				}
				local up = u.GetOrigin();
				local dx = ep.x - up.x;
				local dy = ep.y - up.y;
				local d = sqrt(dx * dx + dy * dy);
				if (d > NV_BOMB_RANGE)
				{
					continue;
				}
				if (nearest < 0.0 || d < nearest)
				{
					nearest = d;
				}
				if (d <= NV_BOMB_NEAR)
				{
					visible = true;   // 近身, 不管朝哪都算看得见
					continue;
				}
				// 视野锥: 只看水平方向, 抬头/低头不影响判定
				local f = u.GetForwardVector();
				local fl = sqrt(f.x * f.x + f.y * f.y);
				if (fl < 0.01 || d < 1.0)
				{
					continue;
				}
				local dot = (dx * f.x + dy * f.y) / (d * fl);
				if (dot >= NV_BOMB_COS)
				{
					visible = true;
				}
			}
			if (!visible)
			{
				continue;
			}
			// 优先级: 隐身虫 (权重极高) > 当前血量 > 距离
			local score = e.GetHealth() * 1000.0 - nearest;
			if (IsInvisAlien(e))
			{
				score += 1000000000.0;
			}
			if (score > bestScore)
			{
				bestScore = score;
				best = e;
			}
		}
	}
	return best;
}

function NightVisionBomb(users)
{
	local target = NightVisionBombTarget(users);
	if (target == null || !target.IsValid())
	{
		return;
	}
	local pos = target.GetOrigin();
	SpawnExplosion(pos);
	// 只打虫族白名单 -> 玩家 / 陆战队员天然免伤
	local e = null;
	while ((e = Entities.FindInSphere(e, pos, NV_BOMB_RADIUS)) != null)
	{
		if (e == null || !e.IsValid() || e.GetHealth() <= 0)
		{
			continue;
		}
		if (!IsAlienClassname(e.GetClassname()))
		{
			continue;
		}
		// 未唤醒的休眠类精英完全免疫这次轰炸 (含范围伤害), 只有 awake 后才可被打
		if (NightVisionBombSkip(e))
		{
			continue;
		}
		try { e.TakeDamage(NV_BOMB_DMG, 64, null); } catch (err) {}   // 64 = DMG_BLAST
	}
}

function TickNightVision(now)
{
	local users = NightVisionMarines();
	local on = (users.len() > 0);
	if (on != g_nvPrevOn)
	{
		g_nvPrevOn = on;
		RefreshInvisRender();
	}
	if (!on || now < g_nvBombAt)
	{
		return;
	}
	g_nvBombAt = now + NV_BOMB_INTERVAL;
	NightVisionBomb(users);
}

// ============================================================
//  IAF 治愈信标: 治疗范围 x2
// ============================================================
// 引擎 m_flRadius 在构造函数里写死 128 (asw_aoegrenade_projectile.cpp:130),
// 落地时按 GetEffectRadius() 建一个同尺寸的 touch trigger (同文件:260), 之后
// 范围判定全靠那个 trigger —— 所以必须趁信标还在飞的时候把 m_flRadius 改大,
// 落地后 trigger 才会按 256 建出来。每帧扫一遍, 只在还是 128 时放大一次。
HEAL_BEACON_RADIUS_BASE <- 128.0;
HEAL_BEACON_RADIUS_MULT <- 2.0;
BEACON_DEPLOY_MAX_DIST <- 500.0;   // 信标最远可部署距离 (游戏单位); 超出的落在朝准星方向的 500 处

// 线圈: 引擎在 Spawn 时用 convar 写死 m_flDamage / m_flRadius (=5 / 200),
// convar 在实机上不生效, 所以这里每 0.5 秒重新写一遍 (两者都是 SendProp)。
g_nextCrabFix <- 0.0;

// ── 普通爪虫 (asw_drone) 血量对齐官方 ASBI ──
// ASBI 的 asbi.txt 里只关了 "人少降难度" (asw_adjust_difficulty_by_number_of_marines 0),
// 并没有单独的爪虫血量设置; 所以它的爪虫血量 = 40 × (1 + (任务难度 - 5) × 0.2),
// 与人数无关 (brutal 难度 13 -> 104; 我们单人默认是难度 11 -> 88)。
// 这里只给普通爪虫补这个差额: 精英 / 梦魇虫 / 收割者的 MaxHealth 远大于 200, 直接跳过,
// 其他异形与 "人少降难度" 的原有表现完全不变。
function CrabBugHealthTarget()
{
	local diff = 5;
	local skill = Convars.GetFloat("asw_skill");
	if (skill <= 1.0)
	{
		diff = 3;
	}
	else if (skill < 3.0)
	{
		diff = 5;
	}
	else if (skill < 4.0)
	{
		diff = 7;
	}
	else if (skill < 5.0)
	{
		diff = 10;
	}
	else
	{
		diff = 13;
	}
	try { diff += Convars.GetFloat("rd_difficulty_tier").tointeger() * 12; } catch (e) {}
	if (diff < 2) { diff = 2; }
	return (40.0 * (1.0 + (diff - 5) * 0.2)).tointeger();
}

function TickCrabBugHealth(now)
{
	// 每 0.2 秒扫一次: 只看满血且 MaxHealth 还没到目标值的普通爪虫
	if (now < g_nextCrabFix) { return; }
	g_nextCrabFix = now + 0.2;

	local target = CrabBugHealthTarget();
	local e = null;
	while ((e = Entities.FindByClassname(e, "asw_drone")) != null)
	{
		if (e == null || !e.IsValid()) { continue; }
		local mx = e.GetMaxHealth();
		if (mx <= 0 || mx > 200) { continue; }	// 精英 / 梦魇虫 / 收割者等, 不动
		// 只认引擎自己的难度血量: 目标值(=满人数) / 目标值-8(=3人) / 目标值-16(<=2人);
		// 别的数值说明是脚本自设血量(例如幼虫 100 血), 一律不动
		if (mx != target - 8 && mx != target - 16) { continue; }
		local hp = e.GetHealth();
		if (hp <= 0 || hp != mx) { continue; }	// 只处理刚生成满血的, 已受伤的不管
		e.SetMaxHealth(target);
		e.SetHealth(target);
	}
}

function TickLandmines(now)
{
	if (now < g_teslaAt)
	{
		return;
	}
	g_teslaAt = now + TESLA_TICK;

	local t = null;
	while ((t = Entities.FindByClassname(t, "asw_tesla_trap")) != null)
	{
		if (t == null || !t.IsValid())
		{
			continue;
		}
		TrySetFloat(t, "m_flDamage", TESLA_DMG);
		TrySetFloat(t, "m_flRadius", TESLA_RADIUS);
	}
}

function TickHealBeacon(now)
{
	local want = HEAL_BEACON_RADIUS_BASE * HEAL_BEACON_RADIUS_MULT;
	local g = null;
	while ((g = Entities.FindByClassname(g, "asw_healgrenade_projectile")) != null)
	{
		if (g == null || !g.IsValid())
		{
			continue;
		}
		local r = 0.0;
		try { r = NetProps.GetPropFloat(g, "m_flRadius"); } catch (e) { r = 0.0; }
		if (r > 0.0 && r <= HEAL_BEACON_RADIUS_BASE + 0.5)
		{
			try { NetProps.SetPropFloat(g, "m_flRadius", want); } catch (e) {}
		}
	}
}

// ============================================================
//  IAF 治愈信标: 部署式投放 (落到准星指向处, 最远 BEACON_DEPLOY_MAX_DIST)
// ============================================================
// 2026-11-13 实机失败后查源码修正。旧版有两个硬伤:
//  (1) asw_weapon_healgrenade_shared.cpp:362 的 newVel 是
//      CShotManipulator.ApplySpread() 返回的**单位方向向量** (长度 ~1), 引擎
//      Grenade_Projectile_Create():235 直接拿它 SetAbsVelocity —— 原版本来就是
//      "就地部署", 投掷物几乎不飞。旧版用 vel.Length() < 200 判"已落地",
//      第一帧就 100% 命中并把 idx 写进 g_beaconDone 永久跳过 => 功能从不执行。
//  (2) m_hFiringWeapon 既不在 SendTable 也不在 BEGIN_DATADESC
//      (asw_aoegrenade_projectile.cpp:86-101), NetProps 读不到, 归属解析必然 null。
//      真正可用的是 m_hOwnerEntity (baseentity.cpp:628 SendProp / :2296 datamap),
//      由 Grenade_Projectile_Create():232 的 SetOwnerEntity(pMarine) 写入。
// 准星点 m_vecCrosshairTracePos 是 CASW_Player 的 datamap FIELD_VECTOR
// (asw_player.cpp:273; asw_playermove.cpp:222 每帧从 UserCmd 写入),
// netpropmanager.cpp:140-210 默认先搜 SendTable 再搜 DataMap,
// FIELD_VECTOR -> Type_Vector (:318), 所以 NetProps.GetPropVector 读得到。
// 做法: 投掷物 entindex 首次出现就搬到准星点并清零速度; 引擎随后在目标点落地,
// AOEGrenadeTouch (asw_aoegrenade_projectile.cpp:259-262) 按新位置建 touch trigger。
BEACON_DEBUG <- true;   // 每次投放打一行服务器控制台诊断; 确认生效后可改 false

function BeaconLog(msg)
{
	if (BEACON_DEBUG) { printl("[信标] " + msg); }
}

// 解析"投掷者对应的玩家 + 陆战队员": 优先 m_hOwnerEntity, 回退 m_hOwner,
// 再回退"场上唯一玩家" (单人房兜底)。返回 [player, marine], 失败返回 [null, null]。
function BeaconThrower(g)
{
	local m = TryGetEntity(g, "m_hOwnerEntity");
	if (m == null || !m.IsValid()) { m = TryGetEntity(g, "m_hOwner"); }
	if (m != null && m.IsValid())
	{
		local cls = m.GetClassname();
		if (cls == "asw_marine")
		{
			local p = null;
			try { p = m.GetCommander(); } catch (e) { p = null; }
			if (p != null && p.IsValid()) { return [p, m]; }
		}
		else if (cls == "player")
		{
			return [m, GetMarineOfPlayer(m)];
		}
	}
	// 兜底: 场上只有一个有效玩家时直接用他 (多人时不猜, 避免搬错人)
	local only = null;
	local cnt = 0;
	local pl = null;
	while ((pl = Entities.FindByClassname(pl, "player")) != null)
	{
		if (pl == null || !pl.IsValid()) { continue; }
		cnt++;
		only = pl;
	}
	if (cnt == 1) { return [only, GetMarineOfPlayer(only)]; }
	return [null, null];
}

function TickBeaconDeploy(now)
{
	local g = null;
	while ((g = Entities.FindByClassname(g, "asw_healgrenade_projectile")) != null)
	{
		if (g == null || !g.IsValid()) { continue; }
		local idx = g.entindex();
		if (idx in g_beaconDone) { continue; }
		g_beaconDone[idx] <- true;   // 无论成败只处理一次, 避免刷屏/反复搬动
		local from = g.GetOrigin();
		local pair = BeaconThrower(g);
		local p = pair[0];
		local m = pair[1];
		if (p == null)
		{
			BeaconLog("idx=" + idx + " 归属解析失败, 保持原部署");
			continue;
		}
		if (m != null && m.IsValid()) { from = m.GetOrigin(); }
		// 准星指向的世界坐标 (datamap FIELD_VECTOR; 读不到时返回 (0,0,0))
		local aim = null;
		try { aim = NetProps.GetPropVector(p, "m_vecCrosshairTracePos"); } catch (e) { aim = null; }
		if (aim == null || aim.Length() < 0.5)
		{
			BeaconLog("idx=" + idx + " 准星点无效(0,0,0), 保持原部署");
			continue;
		}
		local to = aim - from;
		local dist = to.Length();
		if (dist < 1.0)
		{
			BeaconLog("idx=" + idx + " 准星就在脚下, 保持原部署");
			continue;
		}
		local target = aim;
		if (dist > BEACON_DEPLOY_MAX_DIST)
		{
			local s = BEACON_DEPLOY_MAX_DIST / dist;
			target = Vector(from.x + to.x * s, from.y + to.y * s, from.z + to.z * s);
		}
		// Z 钳制 (防止瞄到天上/深坑), 并抬高 12 让信标从空中自然落地建圈
		local tz = target.z + 12.0;
		if (tz > from.z + 120.0) { tz = from.z + 120.0; }
		else if (tz < from.z - 300.0) { tz = from.z - 300.0; }
		target = Vector(target.x, target.y, tz);
		try { g.SetOrigin(target); } catch (e) { BeaconLog("SetOrigin 失败: " + e); continue; }
		try { g.SetVelocity(Vector(0, 0, 0)); } catch (e) {}
		try { NetProps.SetPropVector(g, "m_vecAbsVelocity", Vector(0, 0, 0)); } catch (e) {}
		g_beaconTarget[idx] <- target;
		BeaconLog("idx=" + idx + " aim=(" + aim.x + "," + aim.y + "," + aim.z + ")"
			+ " dist=" + dist + " -> (" + target.x + "," + target.y + "," + target.z + ")");
	}
	// 清理已消失的投掷物记录 (否则表会随投掷次数无限增长)
	local del = [];
	foreach (idx, v in g_beaconDone)
	{
		local e = EntIndexToHScript(idx);
		if (e == null || !e.IsValid()) { del.append(idx); }
	}
	foreach (idx in del)
	{
		delete g_beaconDone[idx];
		if (idx in g_beaconTarget) { delete g_beaconTarget[idx]; }
	}
	// 兜底: 投掷物若在捕获前已落地, AOEGrenadeTouch 已经按旧位置建好治疗圈 trigger,
	// 此时光搬投掷物没用 —— 把 owner == 该信标的 trigger 一起搬到目标点。
	if (g_beaconTarget.len() > 0)
	{
		local trig = null;
		while ((trig = Entities.FindByClassname(trig, "asw_aoegrenade_touch_trigger")) != null)
		{
			if (trig == null || !trig.IsValid()) { continue; }
			local own = TryGetEntity(trig, "m_hOwnerEntity");
			if (own == null || !own.IsValid()) { continue; }
			local oi = own.entindex();
			if (!(oi in g_beaconTarget)) { continue; }
			local tp = g_beaconTarget[oi];
			if ((trig.GetOrigin() - tp).Length() > 4.0)
			{
				trig.SetOrigin(tp);
				BeaconLog("idx=" + oi + " 治疗圈 trigger 已同步到目标点");
			}
		}
	}
}

// 潜猎虫隐身: m_nRenderMode 是 SendProp (baseentity.cpp:617), 可直接写。
//   STALKER_ALPHA == 0 -> kRenderNone(10) 完全不渲染 (连阴影都没有)
//   STALKER_ALPHA >  0 -> kRenderTransAlpha(4) + 半透明, 隐约可见轮廓
// 显形规则与暗影蚁狮完全一致: 打中玩家 或 自己受到伤害 -> 显形 SHADOW_REVEAL_SECS 秒,
// TickStalkers 每帧检查, 到点立刻恢复隐身; 夜视镜开启期间强制显形。
// semi = true 时用 ANTGUARD_REVEAL_ALPHA 的半透明暗影外观 (潜猎虫显形用);
// 梦魇虫复用本函数做隐身循环, 走 semi = false 的不透明外观, 互不影响。
// 暗影蚁狮渲染: 隐身 = kRenderNone(10) + alpha 0; 显形 = 半透明暗影。
// 为什么不用染色: npc_antlionguard 的材质 (materials/models/antlion_guard/antlionguard.vmt)
// 是 RDCharacter 着色器且**没有 $color2**, 引擎的 m_clrRender 根本不参与着色 ->
// EntFire "Color" 写了也看不出来 (青蓝/近黑都没生效, 用户实测确认)。
// 唯一可靠的"变暗"手段是透明度: kRenderTransAlpha + 低 alpha, 远看就是一团暗影。
function SetShadowAntlionHidden(a, hidden)
{
	if (a == null || !a.IsValid()) { return; }
	if (hidden)
	{
		try { NetProps.SetPropInt(a, "m_nRenderMode", 10); } catch (e) {}
		try { EntFireByHandle(a, "Alpha", "0", 0, a, a); } catch (e) {}
		return;
	}
	// 显形: 必须显式把 m_nRenderMode 从 kRenderNone(10) 改回 kRenderTransAlpha(4)。
	// EntFire "Alpha" 只写 m_clrRender.a (baseentity.cpp:4594 InputAlpha -> SetRenderAlpha),
	// 不改 RenderMode; 之前只发 Alpha 会让实体一直停在 kRenderNone, 夜视/受击都看不见。
	// alpha=255 时等价于不透明, 想调半透明就改 ANTGUARD_REVEAL_ALPHA (0~255)
	try { NetProps.SetPropInt(a, "m_nRenderMode", 4); } catch (e) {}
	try { EntFireByHandle(a, "Alpha", "" + ANTGUARD_REVEAL_ALPHA, 0, a, a); } catch (e) {}
}

// 是否处于冻结状态: 冰雷 Freeze() 会写 m_flFrozen=1, 之后随时间衰减/到期归 0
// (baseanimating.h:447 是 CNetworkVar + SendPropFloat, VScript 可读)。
// 冻结期间强制显形, 解冻当帧恢复隐身 —— 完全跟随冻结状态, 不是固定 1 秒窗口。
function FrozenNow(ent)
{
	local f = 0.0;
	try { f = NetProps.GetPropFloat(ent, "m_flFrozen"); } catch (e) { f = 0.0; }
	return f > 0.01;
}

// 暗影蚁狮: 打中玩家或受到伤害后显形 SHADOW_REVEAL_SECS 秒, 超时恢复隐身 (主循环每帧检查, 做到"立刻")
function TickShadowAntlion(now)
{
	if (g_antlions.len() == 0) { return; }
	local nv = NightVisionOn();   // 夜视镜开启: 隐身一律失效, 全部显形
	foreach (idx, a in g_antlions)
	{
		if (a == null || !a.IsValid() || a.GetHealth() <= 0) { continue; }
		local rt = (idx in g_antlionReveal) ? g_antlionReveal[idx] : 0.0;
		// 夜视开启 / 仍在"打中玩家"显形窗口 / 正被冰雷冻住 -> 每帧补写显形 (防引擎复位 RenderMode)
		if (nv || (rt > 0.0 && now < rt) || FrozenNow(a))
		{
			SetShadowAntlionHidden(a, false);
			continue;
		}
		if (rt > 0.0) { g_antlionReveal[idx] = 0.0; }
		SetShadowAntlionHidden(a, true);
	}
}

function SetStalkerHidden(a, hidden, semi = false)
{
	if (a == null || !a.IsValid())
	{
		return;
	}
	// 夜视镜开启期间: 隐身一律失效 —— 直接按显形渲染 (mode 0 / alpha 255)。
	// 关掉夜视后由 TickNightVision 的翻转检测调 RefreshInvisRender 恢复。
	if (hidden && NightVisionOn())
	{
		hidden = false;
	}
	local mode = 0;
	local alpha = 255;
	if (hidden)
	{
		if (STALKER_ALPHA <= 0)
		{
			mode = 10;   // kRenderNone: Don't render (const.h:317)
		}
		else
		{
			mode = 4;    // kRenderTransAlpha (const.h:311)
			alpha = (STALKER_ALPHA < 1) ? 1 : ((STALKER_ALPHA > 255) ? 255 : STALKER_ALPHA);
		}
	}
	else if (semi)
	{
		// 与暗影蚁狮完全一致: 显形 = kRenderTransAlpha(4) + ANTGUARD_REVEAL_ALPHA (半透明暗影)
		mode = 4;
		alpha = ANTGUARD_REVEAL_ALPHA;
	}
	try { NetProps.SetPropInt(a, "m_nRenderMode", mode); }
	catch (e)
	{
		if (!("rendermode" in g_errShown))
		{
			g_errShown["rendermode"] <- true;
			printl("[护送] m_nRenderMode 写入失败 (潜猎虫隐身无效): " + e);
		}
	}
	try { EntFireByHandle(a, "Alpha", "" + alpha, 0, a, a); } catch (e) {}
}

function TickStalkers(now)
{
	if (g_stalkers.len() == 0)
	{
		return;
	}
	local nv = NightVisionOn();   // 夜视镜开启: 隐身一律失效, 全部按半透明暗影显形
	local del = [];
	foreach (idx, rec in g_stalkers)
	{
		local a = rec.ent;
		if (a == null || !a.IsValid() || a.GetHealth() <= 0)
		{
			del.append(idx);
			continue;
		}
		// 与 TickShadowAntlion 同款: 夜视开启 / 仍在"打中玩家/受到伤害"的显形窗口内 /
		// 正被冰雷冻住 -> 每帧补写显形; 解冻当帧立刻恢复隐身 (不额外计时)
		if (nv || (rec.revealAt > 0.0 && now < rec.revealAt) || FrozenNow(a))
		{
			SetStalkerHidden(a, false, true);
			continue;
		}
		if (rec.revealAt > 0.0)
		{
			rec.revealAt = 0.0;
		}
		SetStalkerHidden(a, true);
	}
	foreach (idx in del)
	{
		delete g_stalkers[idx];
		if (idx in g_vipHunters) { delete g_vipHunters[idx]; }
		if (idx in g_huntTarget) { delete g_huntTarget[idx]; }
	}
}

// 烈焰爪虫近战命中玩家时, 使用原版当前难度对应的燃烧时长。
// VScript Ignite 不替脚本选择难度 ConVar, 因此这里与原版自然火一样按 asw_skill 选择。
function FlameMarineBurnSeconds()
{
	local skill = Convars.GetFloat("asw_skill");
	local cvar = "asw_marine_burn_time_normal";
	if (skill <= 1.0)
	{
		cvar = "asw_marine_burn_time_easy";
	}
	else if (skill >= 4.0)
	{
		cvar = "asw_marine_burn_time_insane";
	}
	else if (skill >= 3.0)
	{
		cvar = "asw_marine_burn_time_hard";
	}
	return Convars.GetFloat(cvar);
}

// 烈焰爪虫: 本体保持燃烧; 移动路径留下原版 env_fire, 玩家接触后由引擎执行原版点燃/灭火。
// StartFire 的 flags=28 = START_ON(4)|START_FULL(8)|DONT_DROP(16), 不含 INFINITE。
// env_fire 燃料耗尽还会额外淡出 1 秒, 所以同时安排 3 秒整 Kill, 保证残留不超时。
function TickFlameElites(now)
{
	local fireDel = [];
	foreach (fidx, fireRec in g_flameFires)
	{
		if (fireRec.ent == null || !fireRec.ent.IsValid() || now >= fireRec.expiresAt)
		{
			if (fireRec.ent != null && fireRec.ent.IsValid())
			{
				try { EntFireByHandle(fireRec.ent, "Kill", "", 0, null, null); } catch (e) {}
			}
			fireDel.append(fidx);
		}
	}
	foreach (fidx in fireDel)
	{
		delete g_flameFires[fidx];
	}

	local del = [];
	foreach (idx, rec in g_flameElites)
	{
		local a = rec.ent;
		if (a == null || !a.IsValid() || a.GetHealth() <= 0)
		{
			del.append(idx);
			continue;
		}

		// 已燃烧时不能重复 Ignite: 引擎会走 ExtendBurning 累积时长。
		local burning = false;
		try { burning = NetProps.GetPropBool(a, "m_bOnFire"); } catch (e) {}
		if (!burning)
		{
			try { a.Ignite(FLAME_BODY_IGNITE_SECS); } catch (e) { ErrOnce("flameignite", e); }
		}

		if (now < rec.nextFireAt)
		{
			continue;
		}
		local pos = a.GetOrigin();
		if ((pos - rec.lastPos).Length() < FLAME_TRAIL_SPACING)
		{
			continue;
		}
		rec.lastPos = pos;
		rec.nextFireAt = now + FLAME_TRAIL_MIN_INTERVAL;
		local fire = null;
		try { fire = StartFire(pos, FLAME_TRAIL_SECONDS, 28); }
		catch (e) { ErrOnce("flametrail", e); }
		if (fire != null && fire.IsValid())
		{
			g_flameFires[fire.entindex()] <- { ent = fire, expiresAt = now + FLAME_TRAIL_SECONDS };
			try { EntFireByHandle(fire, "Kill", "", FLAME_TRAIL_SECONDS, null, null); } catch (e) {}
		}
	}
	foreach (idx in del)
	{
		delete g_flameElites[idx];
	}
}

// 电甲爪虫: 贴近的玩家每秒被电 8 点血 (伤害类型 256=DMG_SHOCK, 音效用游戏原生电击声)
function TickZappers(now)
{
	local del = [];
	foreach (idx, nextZap in g_zappers)
	{
		local a = EntIndexToHScript(idx);
		if (a == null || !a.IsValid() || a.GetHealth() <= 0)
		{
			del.append(idx);
			continue;
		}
		// 电甲虫: 每拍续期电晕时间戳, 否则 NPCThink 判定超时后会清掉 m_bElectroStunned
		// (asw_inhabitable_npc.cpp:259-266), 客户端的 FX_ElectroStun 电环绕就消失
		try { NetProps.SetPropFloat(a, "m_flElectroStunSlowMoveTime", now + 60.0); } catch (e) {}
		try { NetProps.SetPropBool(a, "m_bElectroStunned", true); } catch (e) {}
		// 抵消电晕减速: m_fHurtSlowMoveTime 是 ShouldMoveSlow() 的判据, 清成 0 后
		// 即使 m_bElectroStunned=true, 速度也不会乘 asw_alien_stunned_speed;
		// 这样 asw_alien_stunned_speed 可保持原版 0.3, 电枪/电炸弹对普通虫仍有减速效果
		try { NetProps.SetPropFloat(a, "m_fHurtSlowMoveTime", 0.0); } catch (e) {}
		if (now < nextZap)
		{
			continue;
		}
		local org = a.GetOrigin();
		local victim = null;
		local m = null;
		while ((m = Entities.FindInSphere(m, org, ZAP_RADIUS)) != null)
		{
			if (m == null || !m.IsValid() || m.GetClassname() != "asw_marine")
			{
				continue;
			}
			if (m.GetHealth() <= 0 || TryGetInt(m, "m_bKnockedOut", 0) != 0)
			{
				continue;
			}
			victim = m;
			break;
		}
		if (victim != null)
		{
			g_zappers[idx] <- now + ZAP_INTERVAL;
			victim.TakeDamage(ZAP_DAMAGE, 256, a);
		}
	}
	foreach (idx in del)
	{
		delete g_zappers[idx];
	}
}

// ============================================================
//  自动空投
// ============================================================
function TickAutoDrop(now)
{
	if (now < g_nextAutoDrop)
	{
		return;
	}
	g_nextAutoDrop = now + POINTS_AUTO_INTERVAL;

	local players = GetActivePlayers();
	if (players.len() == 0)
	{
		return;
	}

	local p = players[RandomInt(0, players.len() - 1)];
	local item = AUTO_DROPS[RandomInt(0, AUTO_DROPS.len() - 1)];

	// 每轮同时丢「1 件随机增强武器 + 1 个弹药箱」。
	// 弹药箱走 SpawnNear("asw_ammo_drop")，与 #buy 购买弹药 (BuyAmmo) 是同一个生成路径,
	// 效果完全一致 (同样的 percent_remaining / 弹药单位数)。
	// 武器箱在身前 60, 弹药箱在身后 60, 错开放置避免两箱重叠导致拾取判定互相遮挡。
	local gotWeapon = (SpawnWeaponEnhanced(p, item.cls, 60.0) != null);
	local gotAmmo = (SpawnNear(p, "asw_ammo_drop", -60.0) != null);
	if (gotWeapon && gotAmmo)
	{
		BroadcastBN("自动空投：" + item.name + " + 弹药箱 已掉落在 " + p.GetPlayerName() + " 附近",
			"Auto-drop: " + item.name_en + " + ammo crate landed near " + p.GetPlayerName());
	}
	else if (gotWeapon)
	{
		BroadcastBN("自动空投：" + item.name + " 已掉落在 " + p.GetPlayerName() + " 附近",
			"Auto-drop: " + item.name_en + " landed near " + p.GetPlayerName());
	}
	else if (gotAmmo)
	{
		BroadcastBN("自动空投：弹药箱 已掉落在 " + p.GetPlayerName() + " 附近",
			"Auto-drop: ammo crate landed near " + p.GetPlayerName());
	}
}

// ============================================================
//  任务节点事件: 玩家使用面板 / 焊接门 -> 开 15 秒高频刷虫窗口
//  (button_area_used / door_welded / door_unwelded 均在 VScript 事件白名单内,
//   see ScriptGameEventListener.cpp:415-417, 383-386)
// ============================================================
// 开任务窗口: 同时把"下一次刷怪"提前到最多 5 秒后, 让玩家立刻感到压力上升
function StartTaskRush()
{
	if (g_finished)
	{
		return;
	}
	g_rushUntil = Time() + RUSH_WINDOW_SECONDS;
	local due = Time() + PRESSURE_RUSH_INTERVAL;
	if (g_pressureAt > due)
	{
		g_pressureAt = due;
	}
}

function OnGameEvent_button_area_used(params) { StartTaskRush(); }
function OnGameEvent_door_welded(params)      { StartTaskRush(); }
function OnGameEvent_door_unwelded(params)    { StartTaskRush(); }

// ============================================================
//  击杀计分
// ============================================================
function OnGameEvent_entity_killed(params)
{
	if (!("entindex_killed" in params))
	{
		return;
	}

	// ── 精英标记清理: entindex 会被新刷的虫复用 ──
	// g_eliteIdx 只在 OnMissionStart 整表清空, 精英死后 idx 永久残留;
	// 引擎把该 idx 分配给新的普通自爆虫后, 它的脚踢会命中 BOOMER_MELEE_DMG(200)
	// 分支 (条件 bidx in g_eliteIdx) 把满血 VIP 一脚踢死。这里按击杀事件的
	// 数值 idx 立即注销, 不依赖已失效的实体句柄。
	local killedIdx = params["entindex_killed"];
	try { if (killedIdx in g_eliteIdx) { delete g_eliteIdx[killedIdx]; } } catch (e) {}

	// ── 幽灵自爆虫死亡: 炮弹伤害归零 + 死亡瞬间脚本直伤 ──
	// 引擎顺序 (asw_boomer.cpp:180-181): Event_Killed 里先 SendBehaviorEvent(EXPLODE)
	// 把炮弹建好, 再 BaseClass::Event_Killed -> SendOnKilledGameEvent
	// (basecombatcharacter.cpp:1476) 才发 entity_killed, 最后才 UTIL_Remove 本体。
	// 所以这个事件是"炮弹已存在、本体还在"的唯一窗口, 能靠 GetOwner 精确认领炮弹。
	try
	{
		local gk = params["entindex_killed"];
		if (gk in g_ghostBoomers)
		{
			local grec = g_ghostBoomers[gk];
			local gpos = (grec.pos != null) ? grec.pos : Vector(0, 0, 0);
			local nb = 0;
			try { nb = GhostBoomerMarkBlobs(gpos); } catch (eg) {}
			if (!grec.damageDone)
			{
				grec.damageDone = true;
				grec.deadAt = Time();
				local hv = null;
				try { hv = EntIndexToHScript(gk); } catch (eh) { hv = null; }
				ApplyGhostBoomerDamage(gpos, hv);
			}
			// 立即注销表项: 本体马上被 UTIL_Remove, entindex 会被新虫复用;
			// 留着 4 秒会把新刷的**普通**自爆虫误认成幽灵虫 (它的炮弹会被误归零)。
			// 死亡结算 (炮弹归零 + 脚本直伤) 已在本事件里当场做完, 不再需要保留。
			try { delete g_ghostBoomers[gk]; } catch (e3) {}
			try { printl("[幽灵自爆虫] idx=" + gk + " 死亡: 登记炮弹 " + nb + " 只 (伤害原版), 脚本直伤 " + GHOST_BOOMER_DAMAGE); } catch (e2) {}
		}
	}
	catch (e) {}

	local victim = EntIndexToHScript(params["entindex_killed"]);
	if (victim == null || !victim.IsValid())
	{
		return;
	}

	local isAlien = false;
	try { isAlien = victim.IsAlien(); } catch (e) { isAlien = false; }
	if (!isAlien)
	{
		return;
	}

	local attacker = null;
	if ("entindex_attacker" in params)
	{
		attacker = EntIndexToHScript(params["entindex_attacker"]);
	}

	// ── 击杀归属补挂 ────────────────────────────────────
	// 引擎给的 attacker 有时不是真实开火者, 两个已确认的漏洞:
	//   1) 守望者下挂能量球: 撞虫走物理碰撞溶解伤害, attacker 被写成球自己
	//      (basecombatcharacter.cpp:3185), 陆战队员是 NPC 所以 HasPhysicsAttacker()
	//      不会把它改回玩家 → attacker = prop_combine_ball, 积分丢失;
	//   2) 若走的是球的 StrikeEntity 路径, attacker 取球的 owner, 而球在
	//      InputKill / Socketed / 被 spawner 回收时会把 owner 置空
	//      (prop_combine_ball.cpp:576 / 594 / 2031)。
	// 故 attacker 不可用时依次尝试: 伤害 inflictor 是球 -> 球的 owner;
	// 仍不行 -> 用伤害钩子当场记下的 g_ballCredit。
	local killedIdx = params["entindex_killed"];
	// 哨戒塔 / 哨戒炮造成的击杀不计积分。
	// 炮塔榴弹的 attacker 是部署者陆战队, 会骗过 IsPlayerSource, 故以伤害钩子里
	// 记下的"最后一击来源"为准; 事件自带的 attacker / inflictor 作第二重兜底。
	local bySentry = false;
	if (killedIdx in g_sentryHit)
	{
		bySentry = g_sentryHit[killedIdx];
		delete g_sentryHit[killedIdx];
	}
	if (!bySentry && IsSentryEnt(attacker)) { bySentry = true; }
	if (!bySentry && ("entindex_inflictor" in params))
	{
		local kInf = EntIndexToHScript(params["entindex_inflictor"]);
		if (IsSentryEnt(kInf)) { bySentry = true; }
	}
	if (bySentry)
	{
		if (killedIdx in g_ballCredit) { delete g_ballCredit[killedIdx]; }
		if (SENTRY_POINTS_DEBUG)
		{
			try { printl("[积分][哨戒塔] 不计分 victim=" + victim.GetClassname() + "#" + killedIdx
				+ " attacker=" + (attacker != null ? attacker.GetClassname() : "null")); } catch (eD) {}
		}
		return;
	}
	local credited = attacker;
	local viaBall = false;

	if (!IsPlayerSource(credited))
	{
		try
		{
			if ("entindex_inflictor" in params)
			{
				local inf = EntIndexToHScript(params["entindex_inflictor"]);
				if (inf != null && inf.IsValid() && inf.GetClassname() == "prop_combine_ball")
				{
					local own = BallOwner(inf);
					if (IsPlayerSource(own))
					{
						credited = own;
						viaBall = true;
					}
				}
			}
		}
		catch (e) {}
	}

	if (!IsPlayerSource(credited) && (killedIdx in g_ballCredit))
	{
		local rec = g_ballCredit[killedIdx];
		if ((Time() - rec.t) <= BALL_CREDIT_TTL && IsPlayerSource(rec.owner))
		{
			credited = rec.owner;
			viaBall = true;
		}
	}
	// 无论用不用得上, 这条待结算记录都作废 (虫死了就不会再有第二次)
	if (killedIdx in g_ballCredit)
	{
		delete g_ballCredit[killedIdx];
	}

	if (!IsPlayerSource(credited))
	{
		return;
	}

	if (viaBall)
	{
		try
		{
			local vcls = "";
			try { vcls = victim.GetClassname(); } catch (e) { vcls = ""; }
			printl("[护送][能量球] 击杀计分 victim=" + vcls + "#" + killedIdx
				+ " attacker=" + (attacker != null ? attacker.GetClassname() : "null")
				+ " -> 归属 " + credited.GetClassname() + "#" + credited.entindex());
		}
		catch (e) {}
	}

	local hp = victim.GetMaxHealth();
	if (hp <= 0)
	{
		hp = 1;
	}
	local gain = (hp * POINTS_HP_SCALE).tointeger();
	if (gain < 1)
	{
		gain = 1;
	}
	g_points += gain;
}

// 取能量球的归属者 (开火方): prop_combine_ball 用 m_hOwnerEntity 记 owner
// (CreateCombineBall 里 SetOwnerEntity(pOwner), prop_combine_ball.cpp:74)
function BallOwner(ball)
{
	if (ball == null || !ball.IsValid())
	{
		return null;
	}
	local o = null;
	try { o = NetProps.GetPropEntity(ball, "m_hOwnerEntity"); } catch (e) { o = null; }
	if (o == null)
	{
		try { o = ball.GetOwner(); } catch (e) { o = null; }
	}
	if (o != null && o.IsValid())
	{
		return o;
	}
	return null;
}

// ── 哨戒塔 / 哨戒炮伤害识别 (这类击杀不计积分) ───────────────
// 引擎把炮塔榴弹的 attacker 写成"部署者陆战队":
//   asw_sentry_top_cannon.cpp:66/94/100 取 m_hDeployer 当 owner 传给
//   Rifle_Grenade_Create, asw_rifle_grenade.cpp:354
//   `CTakeDamageInfo(this, pOwner, ...)` -> attacker = asw_marine。
// 单看 attacker 会被 IsPlayerSource 当成玩家击杀而计分。可靠证据是
// CTakeDamageInfo 的 weapon: 同文件 :355 `info.SetWeapon(m_hCreatorWeapon)`
// -> 哨戒炮塔 top 实体。机枪塔则是 asw_sentry_top_machinegun.cpp:83
// `info.m_pAttacker = this` -> top 实体。
// 故按 attacker / inflictor / weapon 三者任一属于哨戒塔来判定。
function IsSentryEnt(ent)
{
	if (ent == null || !ent.IsValid())
	{
		return false;
	}
	local cls = "";
	try { cls = ent.GetClassname(); } catch (e) { return false; }
	if (cls == "asw_sentry_base" || cls == "asw_sentry_top"
		|| cls == "asw_sentry_top_machinegun" || cls == "asw_sentry_top_cannon"
		|| cls == "asw_sentry_top_flamer" || cls == "asw_sentry_top_icer"
		|| cls == "asw_sentry_top_railgun"
		|| cls == "asw_weapon_sentry" || cls == "asw_weapon_sentry_cannon"
		|| cls == "asw_weapon_sentry_flamer" || cls == "asw_weapon_sentry_freeze"
		|| cls == "asw_weapon_sentry_railgun")
	{
		return true;
	}
	return false;
}

// 伤害钩子里调用: 这一击是否由哨戒塔/哨戒炮造成
function IsSentryDamageSource(inflictor, attacker, weapon)
{
	if (IsSentryEnt(weapon) || IsSentryEnt(attacker) || IsSentryEnt(inflictor))
	{
		return true;
	}
	// 投射物 (榴弹/火焰弹/冰冻弹/火墙) 的 creator weapon 或 owner 指向塔时也算
	if (inflictor != null && inflictor.IsValid())
	{
		local cw = null;
		try { cw = NetProps.GetPropEntity(inflictor, "m_hCreatorWeapon"); } catch (e) { cw = null; }
		if (IsSentryEnt(cw)) { return true; }
		local ow = null;
		try { ow = NetProps.GetPropEntity(inflictor, "m_hOwnerEntity"); } catch (e) { ow = null; }
		if (IsSentryEnt(ow)) { return true; }
	}
	return false;
}

// 读某 marine 在 GRENADES 技能上已投入的点数 (含升级加点)
// profile: 0=Sarge(槽2) 3=Crash(槽4) 4=Jaeger(槽2); 其余角色无 GRENADES 槽 -> 0
// 数据: asw_game_resource 的 m_iSkillSlot0..4 网络数组 (asw_game_resource.cpp:35)
//       marine 的 m_nMarineProfile (asw_marine.cpp:273)
function GetMarineGrenadeSkillPoints(marine)
{
	if (marine == null || !marine.IsValid()) return 0;
	local profile = -1;
	try { profile = NetProps.GetPropInt(marine, "m_nMarineProfile"); } catch (e) { profile = -1; }
	if (profile < 0) return 0;
	local slot = -1;
	if (profile == 0 || profile == 4) slot = 2;   // Sarge, Jaeger
	else if (profile == 3) slot = 4;               // Crash
	if (slot < 0) return 0;
	local gr = null;
	try { gr = Entities.FindByClassname(null, "asw_game_resource"); } catch (e) { gr = null; }
	if (gr == null || !gr.IsValid()) return 0;
	local pts = 0;
	try { pts = NetProps.GetPropIntArray(gr, "m_iSkillSlot" + slot.tostring(), profile); } catch (e) { pts = 0; }
	return pts;
}

// 榴弹发射器 / FG-01 手雷都走 GRENADE_CLUSTER_DMG 子技能, 每个手雷技能点 +10 伤害。
// 这里把"技能点加成"按角色放大, 基础伤害保持原版:
//   Jaeger(profile 4) x2, Sarge(0) x1.5, Crash(3) x1.5, 其余 x1
// 按伤害占比缩放, 自动带上距离衰减:
//   damage = (base + bonus) * 衰减  ->  (base + bonus*mult) * 衰减
// base: 榴弹发射器 = 装备表 80; FG-01 = rd_grenades_dmg_base 4000。
EXPLOSIVE_BONUS_MULT <- { [0] = 1.5, [3] = 1.5, [4] = 2.0 };

function GetMarineExplosiveBonusMult(marine)
{
	if (marine == null || !marine.IsValid()) return 1.0;
	local profile = -1;
	try { profile = NetProps.GetPropInt(marine, "m_nMarineProfile"); } catch (e) { profile = -1; }
	if (profile in EXPLOSIVE_BONUS_MULT) return EXPLOSIVE_BONUS_MULT[profile];
	return 1.0;
}

function AdjustExplosiveGrenadeDamage(inflictor, attacker, damage)
{
	if (damage <= 0) return damage;
	if (inflictor == null || !inflictor.IsValid()) return damage;
	local cw = null;
	try { cw = NetProps.GetPropEntity(inflictor, "m_hCreatorWeapon"); } catch (e) { cw = null; }
	if (cw == null || !cw.IsValid()) return damage;
	local cwCls = "";
	try { cwCls = cw.GetClassname(); } catch (e) { cwCls = ""; }
	local fbase = 0.0;
	if (cwCls == "asw_weapon_grenade_launcher") fbase = 80.0;        // 装备表基础
	else if (cwCls == "asw_weapon_grenades") fbase = 4000.0;         // rd_grenades_dmg_base
	else return damage;
	local pts = GetMarineGrenadeSkillPoints(attacker);
	local bonus = 10.0 * pts.tofloat();
	local mult = GetMarineExplosiveBonusMult(attacker);
	if (bonus <= 0.0 || mult == 1.0) return damage;
	return damage * (fbase + bonus * mult) / (fbase + bonus);
}

function IsPlayerSource(ent)
{
	if (ent == null || !ent.IsValid())
	{
		return false;
	}
	local cls = ent.GetClassname();
	if (cls == "player" || cls == "asw_marine")
	{
		return true;
	}
	local isAlien = false;
	try { isAlien = ent.IsAlien(); } catch (e) { isAlien = false; }
	if (isAlien)
	{
		local cmd = null;
		try { cmd = ent.GetCommander(); } catch (e) { cmd = null; }
		return (cmd != null && cmd.IsValid());
	}
	return false;
}

// 从伤害 attacker 解析责任玩家 (player 实体); 非玩家来源 (虫族/哨戒塔/环境) 返回 null
function FFPlayerOf(attacker)
{
	if (attacker == null || !attacker.IsValid())
	{
		return null;
	}
	local cls = "";
	try { cls = attacker.GetClassname(); } catch (e) { cls = ""; }
	if (cls == "player")
	{
		return attacker;
	}
	if (cls == "asw_marine")
	{
		local p = null;
		try { p = attacker.GetCommander(); } catch (e) { p = null; }
		return (p != null && p.IsValid()) ? p : null;
	}
	return null;
}

// 伤害收尾 (所有放大伤害的分支都必须从这儿 return):
//   1) 预测这一击是否把 VIP 血量打到 <= 0 (引擎随即倒地, asw_marine.cpp:1225
//      rd_allow_revive 时 SetKnockedOut(true)), 记下击倒来源, TickEscort 结算时用:
//        友军(玩家) -> 扣 VIP_FF_DOWN_PENALTY 分; 虫族 -> 扶起后奖 VIP_REVIVE_REWARD 分。
//      自伤 / 哨戒塔 (FFPlayerOf 解析不出玩家) -> 记 "other", 不奖不罚。
//   2) 返回最终伤害。
// 之所以抽成函数: 早期版本把这段写在钩子末尾, 但自爆虫脚踢 / 追踪虫 / 武斗虫都会
// 提前 return, 结果它们打死 VIP 时来源根本没被记录 → 扶起拿不到 100 分。
function FinishDamage(victim, attacker, finalDmg)
{
	try
	{
		local isMarine2 = false;
		try { isMarine2 = (victim.GetClassname() == "asw_marine"); } catch (e) { isMarine2 = false; }
		if (isMarine2 && IsEscort(victim) && (victim.GetHealth() - finalDmg) <= 0)
		{
			local vidx = victim.entindex();
			local rec = null;
			local src = FFPlayerOf(attacker);
			local selfP = null;
			try { selfP = victim.GetCommander(); } catch (e) { selfP = null; }
			if (src != null && src.IsValid() && src != selfP)
			{
				local nm = "队友";
				try { nm = src.GetPlayerName(); } catch (e) {}
				rec = { t = Time(), cause = "ff", name = nm };
			}
			else
			{
				local byAlien = false;
				try { byAlien = (attacker != null && attacker.IsValid() && attacker.IsAlien()); } catch (e) { byAlien = false; }
				rec = { t = Time(), cause = byAlien ? "alien" : "other", name = "" };
			}
			if (vidx in g_vipDownCause) { delete g_vipDownCause[vidx]; }
			g_vipDownCause[vidx] <- rec;
			// 持久标记: 只有"虫族击倒"才记, 扶起时加分。不能靠上面那张表 —— 它 4 秒就过期,
			// 而倒地后等待救援往往远超 4 秒; 也不能只靠 m_bKnockedOut 轮询, 倒地->扶起
			// 间隔过短时轮询可能一帧都没看到。
			if (rec.cause == "alien")
			{
				local nmDown = "护送对象";
				try { if (victim in g_escorts) { nmDown = g_escorts[victim].name; } } catch (e) {}
				g_vipAlienDown[vidx] <- { t = Time(), name = nmDown };
			}
			else if (vidx in g_vipAlienDown)
			{
				delete g_vipAlienDown[vidx];
			}
		}
	}
	catch (e) {}
	return finalDmg;
}

// ============================================================
//  伤害钩子: 守望者 x2 / 近战按强化等级倍率
// ============================================================
function OnTakeDamage_Alive_Any(victim, inflictor, attacker, weapon, damage, damageType, ammoName)
{
	if (victim == null || !victim.IsValid())
	{
		return damage;
	}
	// 爆炸加成: 榴弹发射器 / FG-01 手雷按角色放大手雷技能点加成
	damage = AdjustExplosiveGrenadeDamage(inflictor, attacker, damage);
	// ── 诊断: 落到玩家身上的爆炸伤害一律打印来源 ──
	// 用来实机核对"幽灵自爆虫爆炸瞬间掉 40 多血"到底来自哪条路径:
	//   inflictor=asw_boomer_blob -> 引擎炮弹 (asw_boomer_blob.cpp:315)
	//   inflictor=asw_boomer      -> 爆虫本体的自爆半径伤害 (仅 suicide 类型, 原版 boomer 不用)
	//   inflictor=null/其它       -> 脚本直伤 (TakeDamage(20, DMG_BLAST, ...))
	// 只在伤害 >= 20 时打印, 不刷屏。
	// DMG_BLAST = 64 (爆炸) / DMG_ACID = 1048576 (酸液: defanged parasite 的接触伤害就是它)
	// 注意位值: 32 = 1<<5 = DMG_FALL (坠落), 不是酸液 (shareddefs.h:340-370)
	if (((damageType & 64) != 0) || ((damageType & 1048576) != 0))
	{
		try
		{
			local dvcls = "";
			try { dvcls = victim.GetClassname(); } catch (e0) { dvcls = ""; }
			if (dvcls == "asw_marine" && damage >= 20.0)
			{
				local dicls = "null", dacls = "null";
				try { if (inflictor != null && inflictor.IsValid()) { dicls = inflictor.GetClassname(); } } catch (e1) {}
				try { if (attacker != null && attacker.IsValid()) { dacls = attacker.GetClassname(); } } catch (e2) {}
				printl("[伤害诊断] victim=" + victim.entindex() + " dmg=" + damage + " dtype=" + damageType
					+ " inflictor=" + dicls + " attacker=" + dacls);
			}
		}
		catch (e3) {}
	}
	// 火焰免疫: 烈焰爪虫 / 武斗虫 / 休眠武斗虫 / 暗影蚁狮 / 梦魇虫。
	// DMG_BURN=8, DMG_PLASMA=16777216。
	// 必须早于下面的攻击者专属提前 return, 否则部分火焰伤害会绕过免疫。
	// 伤害归零后 result=0, 引擎 (asw_inhabitable_npc.cpp:737) 的点燃条件不成立,
	// 因此这几类虫也不会出现身上着火的特效。
	try
	{
		local fividx = victim.entindex();
		// 大型蚊蜂: 完全免疫电击伤害 (teslable=0 已阻止 ElectroStun, 这里再把伤害归零)
		if ((fividx in g_bigBuzzers) && ((damageType & 256) != 0))
		{
			return 0.0;
		}
		if ((damageType & (8 | 16777216)) != 0)
		{
			// 2026-11-24: 暗影蚁狮 / 武斗虫 / 休眠武斗虫 / 梦魇虫 均已移出火焰免疫名单。
			// 火焰对它们正常造成伤害并按引擎原版规则点燃; 暗影蚁狮还会因此触发显形,
			// 休眠武斗虫与梦魇虫的火焰伤害计入各自的唤醒累计。
			// 目前只剩烈焰爪虫 (g_flameElites) 免疫火焰。
			if (fividx in g_flameElites)
			{
				return 0.0;
			}
		}
	}
	catch (e) {}
	// 暗影蚁狮: 受到伤害也显形 (与下面"打中玩家显形"并存, 共用同一个 1 秒窗口)
	try
	{
		local avidx = victim.entindex();
		if (avidx in g_antlions)
		{
			g_antlionReveal[avidx] = Time() + SHADOW_REVEAL_SECS;
			SetShadowAntlionHidden(victim, false);
		}
	}
	catch (eA0) {}
	// 暗影蚁狮: 对玩家造成伤害后 SHADOW_REVEAL_SECS 秒内显形 (到点由 TickShadowAntlion 恢复隐身)
	// 触发条件有两个: 它打到玩家, 或它自己受到伤害; 两种都会把显形窗口刷新到 1 秒。
	try
	{
		local mcls = "";
		try { mcls = victim.GetClassname(); } catch (eM0) { mcls = ""; }
		if (mcls == "asw_marine" || mcls == "player")
		{
			local aei = -1;
			try
			{
				if (attacker != null && attacker.IsValid())
				{
					aei = attacker.entindex();
				}
			}
			catch (eM1) { aei = -1; }
			if (aei >= 0 && (aei in g_antlions))
			{
				g_antlionReveal[aei] = Time() + SHADOW_REVEAL_SECS;
				SetShadowAntlionHidden(attacker, false);
			}
		}
	}
	catch (eA) {}

	// 记录本击来源 (哨戒塔/哨戒炮 -> entity_killed 跳过计分)。
	// 必须放在最前面: 下面多个伤害倍率分支会提前 return, 放后面会漏记。
	try
	{
		local sAlien = false;
		try { sAlien = victim.IsAlien(); } catch (eS1) { sAlien = false; }
		if (sAlien)
		{
			local sidx = victim.entindex();
			local sSentry = IsSentryDamageSource(inflictor, attacker, weapon);
			if (g_sentryHit.len() > 256) { g_sentryHit.clear(); }
			g_sentryHit[sidx] <- sSentry;
		}
	}
	catch (eS2) {}

	// ML30 激光式跳雷: m_flDamage 是 datamap 字段, NetProps 摸不到; 而
	// rd_laser_mine_dmg 只有 FCVAR_CHEAT 没有 REPLICATED, 挑战 txt 里写 6000 在实机上
	// 不生效 (仍是默认 100)。这里按起爆实体类名兜底放大: 100 x 60 = 6000。
	// damage <= 500 时才乘, 避免 convar 哪天生效了(已经是 5000)再乘一次。
	// 只放大虫族等非角色目标, 友军(marine / 要员)照旧吃原版伤害。
	try
	{
		local lmicls = "";
		if (inflictor != null && inflictor.IsValid())
		{
			lmicls = inflictor.GetClassname();
		}
		if (lmicls == "asw_laser_mine" && damage <= 500.0)
		{
			local lmvcls = "";
			try { lmvcls = victim.GetClassname(); } catch (e9) { lmvcls = ""; }
			if (lmvcls != "asw_marine" && lmvcls != "asw_inhabitable_npc")
			{
				damage = damage * LASER_MINE_DMG_MULT;
			}
		}
	}
	catch (e) {}

	// 22A4-2 战斗步枪副武器(下挂霰弹): 引擎硬编码每弹丸伤害 = GetWeaponDamage() * 6
	// (asw_weapon_combat_rifle_shared.cpp:199), 没有 convar 可调。
	// rd_combat_rifle_dmg_base 30 -> 180/弹丸; 活目标按"弹药名 + 发射武器"双判定钳到 126。
	// 门不经过 OnTakeDamage_Alive_Any (asw_door 不是 CBaseCombatCharacter), 由 TickChainsawDoor
	// 检测"下挂副弹匣 -1 + 视线对准门"后按比例补伤, 使门同样为 126/弹丸。
	// ammoName 来自 CTakeDamageInfo::GetAmmoName() (takedamageinfo.cpp:141-148);
	// FirePenetratingBullets 会 dmgInfo.SetAmmoType(info.m_iAmmoType) 且
	// dmgInfo.SetWeapon(GetActiveASWWeapon()) (asw_marine_shared.cpp:1379-1380)。
	// 副武器弹药名 = "ASW_SG_G" (asw_equipment_list.cpp:392 / asw_gamerules.cpp:1461)。
	// 跳弹步枪 ASW_EQUIP_RICOCHET 也用 ASW_SG_G (asw_equipment_list.cpp:476), 故必须
	// 再用 weapon 类名区分; weapon 读不到时才按伤害量级兜底 (主武器子弹 30, 霰弹 180)。
	if (ammoName == "ASW_SG_G")
	{
		local crsCls = "";
		try
		{
			if (weapon != null && weapon.IsValid()) { crsCls = weapon.GetClassname(); }
		}
		catch (e) { crsCls = ""; }
		if (crsCls == "asw_weapon_combat_rifle" || (crsCls == "" && damage > 132.0))
		{
			damage = COMBAT_RIFLE_SHOTGUN_PELLET_DMG;
		}
	}

	// 潜猎虫显形规则与暗影蚁狮完全一致 (共用 SHADOW_REVEAL_SECS 窗口 + 半透明暗影外观):
	//   1) 它自己受到伤害 -> 显形
	//   2) 它打到玩家       -> 显形
	// 放在最前面: 即使这一击最终被护甲/免疫归零, 挨打就该露个脸 (否则打不着也看不见)
	try
	{
		local svidx = victim.entindex();
		if (svidx in g_stalkers)
		{
			SetStalkerHidden(victim, false, true);
			g_stalkers[svidx].revealAt = Time() + SHADOW_REVEAL_SECS;
		}
	}
	catch (e) {}
	// 潜猎虫打中玩家: 同样显形 (与上面"受到伤害"共用同一个 1 秒窗口)
	try
	{
		local smcls = "";
		try { smcls = victim.GetClassname(); } catch (eMS0) { smcls = ""; }
		if (smcls == "asw_marine" || smcls == "player")
		{
			local sei = -1;
			try
			{
				if (attacker != null && attacker.IsValid())
				{
					sei = attacker.entindex();
				}
			}
			catch (eMS1) { sei = -1; }
			if (sei >= 0 && (sei in g_stalkers))
			{
				SetStalkerHidden(attacker, false, true);
				g_stalkers[sei].revealAt = Time() + SHADOW_REVEAL_SECS;
			}
		}
	}
	catch (eMS2) {}

	// 动力护甲免伤 (原插件 asrd_armor.sp:283-287 同款):
	//   寄生吸血 DMG_INFEST=1<<25 (33554432)
	//   火焰     DMG_BURN=1<<3 (8) / DMG_PLASMA=1<<24 (16777216)
	// 火焰 DoT 常带 DMG_DIRECT(1<<28) 走 ASW_Ignite 持续伤害路径, 引擎
	// ApplyPassiveArmorEffects 覆盖不到, 故在 VScript 钩子里直接归零。
	// asw_fire.cpp:1185 确认自然火/燃烧地雷=DMG_BURN, 其它火=DMG_PLASMA。
	local isMarine = false;
	try { isMarine = (victim.GetClassname() == "asw_marine"); } catch (e) { isMarine = false; }

	// ── 动力护甲减伤判定 ──────────────────────────────────
	// 引擎 ApplyPassiveArmorEffects 在 VScript 钩子之前先扣层 (asw_marine.cpp:1996
	// 再 1655 调 BaseClass), 钩子里直接读 m_iLayersMissing 拿到的是击后值。
	// 故用 TickArmor 每拍同步的击前缓存 pre (已损失层数) 判定: pre<10 有层实受 40%,
	// pre>=10 (0 层) 实受 100%。
	// 引擎 ConVar 已设中性 (armor_scale=1, protection=0), 减伤全由这里接管。
	local armorEnt = null;
	local armorMul = 1.0;
	if (isMarine)
	{
		armorEnt = FindArmor(victim);
		if (armorEnt != null)
		{
			local vidx = victim.entindex();
			local pre = (vidx in g_armorMissing) ? g_armorMissing[vidx] : TryGetInt(armorEnt, "m_iLayersMissing", ARMOR_LAYERS);
			armorMul = (pre < ARMOR_LAYERS) ? ARMOR_HIT_SCALE : 1.0;
			// 同步缓存到击后值, 保证同帧多击/下一击判定正确 (引擎每击扣 1 层, 上限层数)
			g_armorMissing[vidx] <- (pre < ARMOR_LAYERS) ? (pre + 1) : ARMOR_LAYERS;
		}
	}

	// ── V45 电力护甲减伤 50% ──────────────────────────────
	// 只对"玩家主动使用 V45"生效 (g_shockArmor 只由 TickShockArmor ① 登记, 即弹匣真少一颗),
	// 不认挑战自身为动力护甲/眩晕雷写的 now+2 / now+6 续期值 —— 那些只是引擎的被动判定。
	// 与动力护甲层层叠加: 有层 40% x 50% = 20%, 无层 100% x 50% = 50%。
	if (isMarine)
	{
		local vidx2 = victim.entindex();
		if ((vidx2 in g_shockArmor) && Time() < g_shockArmor[vidx2])
		{
			armorMul = armorMul * SHOCK_ARMOR_DMG_SCALE;
			// V45 激活期间对电甲虫完全免疫 (电甲虫 = g_zappers 里登记的电击精英, 底材 asw_drone)
			if (attacker != null && attacker.IsValid())
			{
				local zidx = -1;
				try { zidx = attacker.entindex(); } catch (e) { zidx = -1; }
				if (zidx >= 0 && (zidx in g_zappers)) { return 0.0; }
			}
		}
	}

	// 梦魇虫:
	//  ① 它攻击: 惊醒后对玩家固定 SLEEPER_MARINE_DMG(100), 对门/其它目标 SLEEPER_ATTACK_POWER(100);
	//     玩家伤害再乘动力护甲/V45 减伤 (armorMul), 门等非玩家目标不受影响。
	//     未惊醒时理论上不会攻击 (每帧清仇恨), 这里兜底把伤害归零。
	//  ② 玩家打它: 累计伤害 >= SLEEPER_WAKE_DMG(500) -> 惊醒 + 红字广播。
	//     (累计已移到本函数末尾 return 之前, 用放大后的最终伤害累计)
	try
	{
		if (attacker != null && attacker.IsValid())
		{
			local saidx = attacker.entindex();
			if (saidx in g_sleepers)
			{
				if (!g_sleepers[saidx].awake)
				{
					return 0.0;
				}
				local svcls = "";
				try { svcls = victim.GetClassname(); } catch (e2) { svcls = ""; }
				local hit = (svcls == "asw_marine") ? SLEEPER_MARINE_DMG : SLEEPER_ATTACK_POWER;
				return FinishDamage(victim, attacker, hit * armorMul);
			}
			// 梦魇幼虫: 命中任何目标固定 SLEEPER_MINION_DMG(30)
			if (saidx in g_sleeperMinions)
			{
				return FinishDamage(victim, attacker, SLEEPER_MINION_DMG * armorMul);
			}
		}
	}
	catch (e) {}

	// 休眠武斗虫: 未唤醒时攻击伤害归零; 玩家累计打满 300 唤醒 (解冻 + 原地发怒)
	try
	{
		if (attacker != null && attacker.IsValid())
		{
			local dbidx = attacker.entindex();
			if (dbidx in g_dormants && !g_dormants[dbidx].awake) { return 0.0; }
		}
		local dbv = victim.entindex();
		if (dbv in g_dormants && !g_dormants[dbv].awake)
		{
			local rec = g_dormants[dbv];
			rec.dmg = rec.dmg + damage;
			if (rec.dmg >= DORMANT_BRAWLER_WAKE_DMG) { WakeDormantBrawler(rec, Time()); }
		}
	}
	catch (e) {}

	// 动力护甲免伤 (火焰/毒气手雷): 只要穿着护甲就免疫, 与层数无关
	//   火焰     DMG_BURN    =1<<3  (8) / DMG_PLASMA=1<<24 (16777216)
	//   毒气手雷 DMG_NERVEGAS=1<<16 (65536)
	// 寄生吸血 (DMG_INFEST) 已恢复为正常伤害。
	// 火焰 DoT 常带 DMG_DIRECT(1<<28) 走 ASW_Ignite 持续伤害路径, 引擎
	// ApplyPassiveArmorEffects 覆盖不到, 故在 VScript 钩子里直接归零。
	// asw_fire.cpp:1185 确认自然火/燃烧地雷=DMG_BURN, 其它火=DMG_PLASMA。
	// 毒气: asw_gamerules.cpp:1509 弹药类型=DMG_NERVEGAS; 毒云伤害由
	// asw_radiation_volume.cpp:142-145 设置 (weapon=asw_gas_grenade_projectile)。
	// 类名兜底: 防 DMG_NERVEGAS 位值在不同二进制有差异 (原插件 asrd_armor.sp:80
	// 的免伤列表同时含 asw_gas_grenade_projectile)。
	if (armorEnt != null)
	{
		local immune = (damageType & (8 | 16777216 | 65536)) != 0;
		if (!immune)
		{
			try
			{
				if (weapon != null && weapon.IsValid() && weapon.GetClassname() == "asw_gas_grenade_projectile")
				{
					immune = true;
				}
			}
			catch (e) {}
		}
		// L3a 重型护甲: 免疫收割者的崽 (asw_parasite_defanged) 的酸液接触伤害。
		// 它的接触伤害是 DMG_ACID = 1<<20 = 1048576 (shareddefs.h:365;
		// asw_parasite.cpp:1014 CalcDamageInfo 设的), 基准 asw_parasite_defanged_damage
		// 已恢复原版基础值 15, 再乘引擎难度系数。
		// 它不是近战 -> 引擎的被动电甲 (只认 DMG_SLASH|DMG_CLUB, asw_marine.cpp:1559)
		// 那套 25% 减伤 + 反伤 20 完全不吃, 脚本的"3 次半伤"也挡不住高难度的一口,
		// 所以这里对穿 L3a 的队员直接归零 (与火焰/毒气/小爆虫同一套免伤规则)。
		if (!immune && (damageType & 1048576) != 0)
		{
			try
			{
				local acidSrc = "";
				if (inflictor != null && inflictor.IsValid()) { acidSrc = inflictor.GetClassname(); }
				if (acidSrc == "" && attacker != null && attacker.IsValid()) { acidSrc = attacker.GetClassname(); }
				if (acidSrc == "asw_parasite_defanged") { immune = true; }
			}
			catch (e) {}
		}

		// 防小爆虫: 爆虫炮弹 (asw_boomer_blob) 的半径爆炸对穿甲队员完全免伤。
		// 引擎里没有任何"电甲挡炮弹"的判定, 旧提示里的这条其实是靠电甲 20 点反伤 + 击退
		// 把爆虫推开来实现的; 电甲字段不再续期后, 改为按爆炸来源直接免伤 (更稳, 且无电弧)。
		// DMG_BLAST = 1<<6 = 64 (shareddefs.h:349); 爆炸的 attacker 是爆虫本体,
		// inflictor 才是炮弹 (asw_boomer_blob.cpp:315 CTakeDamageInfo(this, m_hFirer, ...))。
		// 例外: 幽灵自爆虫的炮弹不吃这条免伤 (伤害保持原版, 穿甲按 armorMul 减半)。
		if (!immune && (damageType & 64) != 0)
		{
			try
			{
				if (inflictor != null && inflictor.IsValid() && inflictor.GetClassname() == "asw_boomer_blob")
				{
					// 幽灵自爆虫的炮弹: 伤害保持原版 (穿甲按 armorMul 减半, 不额外免伤)
					// 归属靠炮弹自己的 entindex (爆炸瞬间炮弹实体还活着, 认得准;
					// 靠 attacker 认不准 —— 母体已被 UTIL_Remove, 句柄失效)。
					local isGhostBlob = false;
					try { isGhostBlob = (inflictor.entindex() in g_ghostBlobs); } catch (eg) {}
					if (!isGhostBlob)
					{
						// 普通自爆虫炮弹: 穿动力护甲的队员完全免伤 (原设计)
						immune = true;
					}
				}
			}
			catch (e) {}
		}
		if (immune)
		{
			return 0.0;
		}
	}

	// 烈焰爪虫近战: 固定 30, 命中陆战队员后按原版当前难度时长点燃。
	// 燃烧 DoT、冰雷/医疗灭火和自然熄灭全部由引擎原版 Ignite 流程处理。
	if (attacker != null && attacker.IsValid())
	{
		try
		{
			if ((attacker.entindex() in g_flameElites) && ((damageType & 4) != 0))
			{
				if (isMarine && victim.GetHealth() > 0)
				{
					victim.Ignite(FlameMarineBurnSeconds());
				}
				return FinishDamage(victim, attacker, FLAME_CLAW_DMG * armorMul);
			}
		}
		catch (e) {}
	}

	// 精英自爆虫脚踢: 固定 200 (引擎原版 sk_asw_boomer_melee_damage 4~6, asw_boomer.cpp:39-40);
	// 仅精英波变异出的自爆虫 (g_eliteIdx), 地图预刷的普通自爆虫保持原版。
	//
	// 位值 (shareddefs.h:345-350 逐条核对):
	//   DMG_SLASH = 1<<2 = 4   近战爪击 -> 自爆虫脚踢走这个 (实测 dtype=4, raw 1~5)
	//   DMG_BLAST = 1<<6 = 64  小炸弹半径爆炸 (asw_boomer_blob.cpp:315 的 RadiusDamage,
	//                          attacker 传的是 m_hFirer 即爆虫本体) -> 必须原样放过, 保持 55
	//   DMG_GENERIC = 0        asw_ai_behavior_explode.cpp:264/275 自爆时给自己
	//                          GetMaxHealth()*2 = 16000 的自伤 -> 必须原样放过,
	//                          否则精英自爆虫自爆只吃 200 不死
	// 早前把 DMG_SLASH 误当成 DMG_BLAST (写成 & 4), 结果脚踢被跳过、爆炸被放大成 200。
	if (attacker != null && attacker.IsValid() && victim != attacker)
	{
		try
		{
			if (attacker.GetClassname() == "asw_boomer")
			{
				local bidx = attacker.entindex();
				local isKick = ((damageType & 4) != 0);
				local isBlast = ((damageType & 64) != 0);
				if (isKick && !isBlast && (bidx in g_eliteIdx))
				{
					// 诊断日志: 只在真正判定为脚踢时打一行, 便于实机复核
					try
					{
						local vcls = "";
						try { vcls = victim.GetClassname(); } catch (e) { vcls = ""; }
						printl("[护送][脚踢] boomer idx=" + bidx + " -> " + vcls
							+ " vidx=" + victim.entindex()
							+ " dtype=" + damageType + " raw=" + damage
							+ " armorMul=" + armorMul + " => " + (BOOMER_MELEE_DMG * armorMul));
					}
					catch (e) {}
					return FinishDamage(victim, attacker, BOOMER_MELEE_DMG * armorMul);
				}
			}
		}
		catch (e) {}
	}

	// 精英追踪虫: 攻击力 x2 + 优先咬 VIP
	//  - 优先咬 VIP: AI 端每 0.5 秒把 m_hEnemy 指向最近要员 (TickTrackers)。引擎在两次刷新
	//    之间仍可能顺手抓到别人, 这时**伤害照常结算** (虫族对任何玩家都必须有伤害, 不能变无敌),
	//    只是立刻把仇恨拉回最近的要员 (PullAggroToVip), 让它下一拍就掉头。
	//  - 攻击力 x2: 原版爪虫近战 ~10 -> 20
	if (attacker != null && attacker.IsValid())
	{
		try
		{
			if (attacker.entindex() in g_trackers)
			{
				local victimIsMarine = false;
				try { victimIsMarine = (victim.GetClassname() == "asw_marine"); } catch (e) { victimIsMarine = false; }
				if (victimIsMarine && !g_escortSolo && g_escorts.len() > 0 && !(victim in g_escorts))
				{
					PullAggroToVip(attacker);
				}
				return FinishDamage(victim, attacker, damage * TRACKER_DMG_MULT * armorMul);
			}
		}
		catch (e) {}
	}

	// 精英武斗虫: 近战伤害 x BRAWLER_DMG_MULT (1.5), 攻速保持原版, 命中玩家按概率撞倒
	if (attacker != null && attacker.IsValid())
	{
		try
		{
			if (attacker.entindex() in g_brawlers)
			{
				TryKnockdownMarine(victim, attacker);
				return FinishDamage(victim, attacker, damage * BRAWLER_DMG_MULT * armorMul);
			}
		}
		catch (e) {}
	}

	// 大型蚊蜂: 近战伤害 x3 (原版 buzzer 为持续接触累计, 保留原版结算节奏)
	if (attacker != null && attacker.IsValid())
	{
		try
		{
			if (attacker.entindex() in g_bigBuzzers)
			{
				return FinishDamage(victim, attacker, damage * BUZZER_DMG_MULT * armorMul);
			}
		}
		catch (e) {}
	}

	// 精英重甲虫: 近战固定 50 点 (原版爪虫 15 -> BLUE_GIANT_DMG), 命中玩家按概率撞倒
	// (它本身是 5000 血的肉盾, 撞人最合逻辑)。伤害写绝对值, 不随难度缩放。
	if (attacker != null && attacker.IsValid())
	{
		try
		{
			if (attacker.entindex() in g_heavies)
			{
				TryKnockdownMarine(victim, attacker);
				return FinishDamage(victim, attacker, BLUE_GIANT_DMG * armorMul);
			}
		}
		catch (e) {}
	}

	// 暗影蚁狮: 伤害数值由引擎原生 ConVar 给出 (EnsureAntlionConvars 下发)
	//   冲撞 = ANTGUARD_CHARGE_DMG(80, 原版 20) / 近战 = ANTGUARD_MELEE_DMG(30, 原版 10)
	// 引擎里冲撞与近战都打 DMG_CLUB(128), 钩子内无法区分, 所以这里不改写数值, 只把
	// 引擎难度放大后的伤害封顶到 ANTGUARD_MAX_DMG(60), 再乘护甲层/V45 减伤。
	if (attacker != null && attacker.IsValid())
	{
		try
		{
			if (attacker.entindex() in g_antlions)
			{
				if (((damageType & 4) != 0) || ((damageType & 128) != 0))
				{
					local dmg = (damage > ANTGUARD_MAX_DMG) ? ANTGUARD_MAX_DMG : damage;
					return FinishDamage(victim, attacker, dmg * armorMul);
				}
			}
		}
		catch (e) {}
	}

	// 精英喷射虫/炮浆虫: 伤害倍率 (x2.5 / x2.0)。两者的远程攻击都是抛射物爆炸:
	//   asw_mortarbug_shell 的 RadiusDamage attacker = GetOwnerEntity() = 炮浆虫本体
	//   asw_mortar_round    的 RadiusDamage attacker = m_hFirer      = 喷射虫本体
	// 所以按 attacker.entindex 乘倍率能覆盖炮弹伤害; 表项在实体失效后清掉。
	if (attacker != null && attacker.IsValid())
	{
		try
		{
			local dIdx = attacker.entindex();
			if (dIdx in g_eliteDamageMul)
			{
				local dRec = g_eliteDamageMul[dIdx];
				if (dRec.ent != null && dRec.ent.IsValid())
				{
					return FinishDamage(victim, attacker, damage * dRec.mult * armorMul);
				}
				delete g_eliteDamageMul[dIdx];
			}
		}
		catch (e) {}
	}

	// 精英收割者: 接触伤害固定 20 (原版 5; 走 DMG_SLASH=4)
	if (attacker != null && attacker.IsValid())
	{
		try
		{
			if ((attacker.entindex() in g_harvesters) && ((damageType & 4) != 0))
			{
				return FinishDamage(victim, attacker, HARVESTER_TOUCH_DMG * armorMul);
			}
		}
		catch (e) {}
	}
	// 潜猎虫: 伤害 = 普通爪虫 x1.2, 打错人同样立刻纠偏仇恨 (与追踪虫同一套"优先咬 VIP"口径)
	if (attacker != null && attacker.IsValid())
	{
		try
		{
			local aidx = attacker.entindex();
			if (!(aidx in g_trackers) && (aidx in g_vipHunters))
			{
				local vIsMarine = false;
				try { vIsMarine = (victim.GetClassname() == "asw_marine"); } catch (e) { vIsMarine = false; }
				if (vIsMarine && !g_escortSolo && g_escorts.len() > 0 && !(victim in g_escorts))
				{
					PullAggroToVip(attacker);
				}
				// 攻击力 = 普通爪虫 x1.2 (其余属性仍同普通爪虫)
				return FinishDamage(victim, attacker, damage * STALKER_DMG_MULT * armorMul);
			}
		}
		catch (e) {}
	}

	// 精英自爆虫被打死: 引擎爆炸炮弹数硬编码最多 8 只 (asw_boomer.cpp:310 max_projectiles="8",
	// 实际数量 = (8+1)*buildup进度, 上限 8, 见 asw_ai_behavior_explode.cpp:374-377),
	// 死亡瞬间在此补生成 BOOMER_EXTRA_BLOBS 只, 凑到 8+36=44
	try
	{
		local vidx = victim.entindex();
		if ((vidx in g_boomers) && victim.GetClassname() == "asw_boomer" && (victim.GetHealth() - damage) <= 0)
		{
			// 先注销记录, TickBoomerDeaths 就不会再补一次
			delete g_boomers[vidx];
			if (vidx in g_boomerEnt) { delete g_boomerEnt[vidx]; }
			SpawnBoomerExtraBlobs(victim.GetOrigin(), victim);
		}
	}
	catch (e) {}

	// 哨戒塔伤害: 机枪/喷火走钩子倍率 SENTRY_DMG_MULT (现 1.0 = 原版);
	// 炮塔伤害由 txt 下发的 asw_sentry_top_cannon_dmg_override 决定 (现 60 = 原版), 此处不叠乘
	if (attacker != null && attacker.IsValid())
	{
		local scls = "";
		try { scls = attacker.GetClassname(); } catch (e) { scls = ""; }
		if (scls == "asw_sentry_top_machinegun" || scls == "asw_sentry_top_flamer")
		{
			damage = damage * SENTRY_DMG_MULT;
		}
		else if (scls == "asw_sentry_base")
		{
			// 子弹 attacker 也可能是底座: 按枪型区分, 炮塔(1)跳过防与 ConVar 叠乘
			local gt = 0;
			try { gt = NetProps.GetPropInt(attacker, "m_nGunType"); } catch (e) { gt = 0; }
			if (gt != 1)
			{
				damage = damage * SENTRY_DMG_MULT;
			}
		}
	}

	// 增强黏弹发射器: 火箭 (asw_rocket) 对门的伤害对齐对虫伤害 (引擎半径 50 衰减后对门远低于 120)
	if (inflictor != null && inflictor.IsValid())
	{
		local vcls = "";
		try { vcls = victim.GetClassname(); } catch (e) { vcls = ""; }
		if (vcls == "asw_door")
		{
			try { if (inflictor.GetClassname() == "asw_rocket") { damage = 120.0; } } catch (e) {}
		}
	}

	// 增强武器伤害 (仅购买/空投掉落的标记武器生效, 与原插件"仅掉落枪增强"一致):
	// 增强电锯 x10。守望者脉冲步枪不在这里处理: 它的基础伤害统一由挑战 convar
	// rd_ar2_dmg_base=200 抬高 (见 asrd_points_c3.txt), 这样对虫子/虫卵/门 都是同一个值
	if (weapon != null && weapon.IsValid() && (weapon.entindex() in g_tintWpn))
	{
		local wcls = weapon.GetClassname();
		if (wcls == "asw_weapon_chainsaw")
		{
			damage = damage * CHAINSAW_DAMAGE_MULT;
		}
	}

	// M478 感应式燃烧地雷: 火焰墙伤害 x5 (原版).
	// 地雷火焰的 info.weapon = 放置它的 asw_weapon_mines
	// (asw_mine.cpp:126/152 传入 -> asw_fire.cpp:1244 SetWeapon), 伤害类型 DMG_BURN=8;
	// 自然火 (env_fire) 的 weapon 为空, 不会被这条放大.
	if ((damageType & 8) != 0)
	{
		try
		{
			if (weapon != null && weapon.IsValid() && weapon.GetClassname() == "asw_weapon_mines")
				damage = damage * MINE_FIRE_MULT;
		}
		catch (e) {}
	}

	// 守望者下挂能量球 (prop_combine_ball, 见 asw_weapon_ar2_shared.cpp) 单发 10000
	// 顺便记一笔归属: 球击杀的 attacker 在部分路径上会丢 (owner 被置空 / DISSOLVE 死亡
	// 被改记到 player 1), 由 entity_killed 用这条记录兜底结算积分
	if (inflictor != null && inflictor.IsValid() && inflictor.GetClassname() == "prop_combine_ball")
	{
		damage = AR2_BALL_DAMAGE;
		try
		{
			local isAl2 = false;
			try { isAl2 = victim.IsAlien(); } catch (e) { isAl2 = false; }
			if (isAl2)
			{
				local own = BallOwner(inflictor);
				if (own == null || !own.IsValid())
				{
					own = attacker;
				}
				// 极少见的残留 (虫没死/被回收): 表大了直接清空, 防无界增长
				if (g_ballCredit.len() > 64)
				{
					g_ballCredit.clear();
				}
				g_ballCredit[victim.entindex()] <- { t = Time(), owner = own };
			}
		}
		catch (e) {}
	}
	// VIP 致死一击归属已移入 FinishDamage, 下面的 return 统一走它 (见函数注释)

	local isAlien = false;
	try { isAlien = victim.IsAlien(); } catch (e) { isAlien = false; }
	if (!isAlien)
	{
		// ── C2 Elite WB Hordes: 普通异形伤害对齐 ASBI ──
		// 本挑战开了 asw_adjust_difficulty_by_number_of_marines=1: 3 人难度 -1, <=2 人难度 -2,
		// 引擎 ModifyAlienDamageBySkillLevel 会把普通爪虫近战 15 从 39 压到 36/33。
		// ASBI 关掉了这条修正 (恒为 39), 这里只对"普通(非精英)异形 -> 玩家"的近战伤害
		// (SLASH/CLUB/ACID) 乘上 全人数系数/当前系数: 单人 2.6/2.2, 3 人 2.6/2.4, 4 人以上 1.0。
		// 爆炸 (DMG_BLAST: 自爆虫炮弹/迫击炮弹) 不吃难度加成, 保持原样;
		// 收割者接触伤害也不吃难度加成, 一并排除; 精英都在各自分支里提前 return, 这里再排一次防漏。
		if (ASBI_NORMAL_DAMAGE)
		{
			try
			{
				local isAtkAlien = false;
				try { isAtkAlien = (attacker != null && attacker.IsValid() && attacker != victim && attacker.IsAlien()); } catch (e) { isAtkAlien = false; }
				local meleeKind = ((damageType & 4) != 0) || ((damageType & 128) != 0) || ((damageType & 32) != 0);
				local blast = (damageType & 64) != 0;
				if (isAtkAlien && meleeKind && !blast)
				{
					local skip = false;
					try { skip = IsScriptEliteAlien(attacker.entindex()); } catch (e) { skip = true; }
					if (!skip)
					{
						try { skip = (attacker.GetClassname() == "asw_harvester"); } catch (e) {}
					}
					if (!skip)
					{
						damage = damage * AsbiNormalDamageRatio();
					}
				}
			}
			catch (e) {}
		}
		return FinishDamage(victim, attacker, damage * armorMul);
	}


	// 普通近战 (DMG_CLUB=128) 按攻击者强化等级加成; 电锯是 DMG_SLASH, 不受影响
	if (attacker != null && attacker.IsValid() && (damageType & 128) != 0)
	{
		local m = null;
		if (attacker.GetClassname() == "asw_marine")
		{
			m = attacker;
		}
		else if (attacker.GetClassname() == "player")
		{
			m = GetMarineOfPlayer(attacker);
		}
		if (m != null)
		{
			local lvl = GetPowerLevel(m);
			if (lvl > 0 && lvl <= POWER_MAX_LEVEL)
			{
				damage = damage * MELEE_MULT[lvl];
			}
		}
	}

	// 精英收割者死亡: 引擎自带 4~6 只 xenomite, 这里补到总量 10~20
	try
	{
		local hvidx = victim.entindex();
		if ((hvidx in g_harvesters) && (victim.GetHealth() - damage) <= 0)
		{
			delete g_harvesters[hvidx];
			local isBigBlast = (((damageType & 64) != 0) && (damage > 125.0));
			local targetN = RandomInt(HARVESTER_DEATH_MIN, HARVESTER_DEATH_MAX);
			local extra = isBigBlast ? targetN : (targetN - 5);
			if (extra < 0) { extra = 0; }
			SpawnHarvesterDeathBurst(victim.GetOrigin(), extra);
		}
	}
	catch (e) {}

	// 哨戒塔伤害不折算积分 (哨戒塔消耗靠购买时的积分, 击杀也不给分, 见 IsPlayerSource)

	// 梦魇虫唤醒累计: 放在所有武器伤害放大 (增强电锯 x10 / 近战强化) 之后、最终 return 之前,
	// 用放大后的最终伤害累计, 保证打满 SLEEPER_WAKE_DMG(500) 就醒。sleeper 非 marine, armorMul=1。
	try
	{
		local svidx = victim.entindex();
		if (svidx in g_sleepers && !g_sleepers[svidx].awake)
		{
			local total = g_sleepers[svidx].dmg + damage;
			g_sleepers[svidx].dmg = total;
			if (total >= SLEEPER_WAKE_DMG)
			{
				WakeSleeper(g_sleepers[svidx], Time());
			}
		}
	}
	catch (e) {}

	return damage * armorMul;
}

// ============================================================
//  导轨步枪射速 (原 asrd_railgun 的 fire_interval) + K80 射速 x2 开火时刻记录
// ============================================================
function OnGameEvent_weapon_fire(params)
{
	if (!("weapon" in params))
	{
		return;
	}
	local w = EntIndexToHScript(params["weapon"]);
	if (w == null || !w.IsValid())
	{
		return;
	}
	local cls = w.GetClassname();
	local now = Time();
	// K80 单兵防御武器: 记录开火时刻, 由 TickPdwFireRate 把射击间隔压到 1 / PDW_FIRE_MULT
	if (cls == "asw_weapon_pdw")
	{
		g_pdwFireAt[w.entindex()] <- now;
		return;
	}
	if (cls != "asw_weapon_railgun")
	{
		return;
	}
	g_railFireAt[w.entindex()] <- now;   // 记录开火时刻 (每拍兜底钳制用)
	TrySetFloat(w, "m_flNextPrimaryAttack", now + RAILGUN_FIRE_INTERVAL);
}

// ============================================================
//  任务结束: 停止护送判定 + 清理自定义实体 (必须早于换图, 否则残留实体跨作用域)
// ============================================================
function OnGameEvent_mission_success(params)
{
	SucceedMission();
}

// 扶起事件: 引擎在队友按住扶起倒地者、SetKnockedOut(false) 之后 fire
// (asw_marine.cpp:744, 字段 entindex=被扶起者 / reviver=救人者)。
// 轮询 m_bKnockedOut 会漏掉"倒地后极短时间内被扶起"的情况, 所以以事件为主判定。
function OnGameEvent_marine_revived(params)
{
	local idx = -1;
	try { idx = params.entindex; } catch (e) { idx = -1; }
	if (idx == null || idx < 0)
	{
		return;
	}
	RewardVipRevive(idx);
}

function OnGameEvent_mission_failed(params)
{
	// 引擎判负 (超时/全灭/objective 失败) 不经过 FailEscort, 必须在这里补播失败文案
	BroadcastFail();
	g_escortDone = true;
	FinishMission();
}

// 即时重开 (!restart) 会直接 ChangeLevel, 且不会触发 mission_success/failed
// (asw_gamerules.cpp:3191 发事件, 3221-3225 换图), 必须同样清理
function OnGameEvent_asw_mission_restart(params)
{
	FinishMission();
}

// ============================================================
//  聊天命令
// ============================================================
function OnGameEvent_player_say(params)
{
	if (!("text" in params) || params["text"] == null)
	{
		return;
	}
	if (!("userid" in params) || params["userid"] == null)
	{
		return;
	}

	local raw = params["text"];
	if (raw.len() < 1)
	{
		return;
	}

	local prefix = raw.slice(0, 1);
	if (prefix != "#" && prefix != "/" && prefix != "!")
	{
		return;
	}

	local hPlayer = GetPlayerFromUserID(params["userid"]);
	if (hPlayer == null || !hPlayer.IsValid())
	{
		return;
	}

	// 购买限制: 阵亡 / 倒地 / 观战(含中途加入未获得陆战队) 一律禁止发出任何购买或操作指令
	local buyMarine = GetMarineOfPlayer(hPlayer);
	if (buyMarine == null || !buyMarine.IsValid())
	{
		ReplyBN(hPlayer, "你当前无法操作（已阵亡或正在观战）", "You cannot act right now (dead or spectating)");
		return;
	}
	if (buyMarine.GetHealth() <= 0 || TryGetInt(buyMarine, "m_bKnockedOut", 0) != 0)
	{
		ReplyBN(hPlayer, "你当前无法购买（阵亡或倒地中）", "You cannot buy right now (dead or downed)");
		return;
	}

	local tokens = Tokenize(raw.slice(1, raw.len()).tolower());
	if (tokens.len() < 1)
	{
		ShowHelp(hPlayer);
		return;
	}

	local cmd = tokens[0];
	local opt = (tokens.len() > 1) ? tokens[1] : "";

	if (cmd == "buy")
	{
		if (opt == "")
		{
			ShowHelp(hPlayer);
			return;
		}
		local opt2 = (tokens.len() > 2) ? tokens[2] : "";
		Buy(opt, opt2, hPlayer);
		return;
	}
	if (cmd == "1") { BuyPower(hPlayer); return; }
	if (cmd == "2") { BuyNuke(hPlayer); return; }
	if (cmd == "3") { BuySentry(hPlayer, opt); return; }
	if (cmd == "4") { BuyWeapon(hPlayer, opt); return; }
	if (cmd == "5") { BuyAmmo(hPlayer); return; }

	if (cmd == "points")
	{
		ReplyBN(hPlayer, "当前全队积分：" + g_points, "Team points: " + g_points);
		return;
	}

	// 兼容原功能命令
	if (cmd == "nukepub") { BuyNuke(hPlayer); return; }
	if (cmd == "power_up" || cmd == "powerup") { BuyPower(hPlayer); return; }
	if (cmd == "power_down" || cmd == "powerdown")
	{
		ReplyBN(hPlayer, "积分挑战不支持降级", "This point challenge does not support downgrading");
		return;
	}
	if (cmd == "power_reset" || cmd == "powerreset")
	{
		ReplyBN(hPlayer, "积分挑战不支持重置等级", "This point challenge does not support resetting levels");
		return;
	}

	// 单独输入 #1 之类已被上面处理; 其它未知命令忽略 (不刷屏)
}

function Buy(cat, opt, hPlayer)
{
	local n = cat.tointeger();
	switch (n)
	{
		case 1: BuyPower(hPlayer); return;
		case 2: BuyNuke(hPlayer); return;
		case 3: BuySentry(hPlayer, opt); return;
		case 4: BuyWeapon(hPlayer, opt); return;
		case 5: BuyAmmo(hPlayer); return;
	}
	ReplyBN(hPlayer, "未知购买分类：" + cat + "（#buy 查看帮助）",
		"Unknown buy category: " + cat + " (type #buy for help)");
}

function ShowHelp(hPlayer)
{
	ReplyBN(hPlayer, "当前积分：" + g_points + "  |  输入 #buy <分类> [编号] 购买",
		"Points: " + g_points + "  |  type #buy <category> [index] to buy");
	ReplyBN(hPlayer, "#1 全队强化 +1 (" + COST_POWER + ")",
		"#1 Team upgrade +1 (" + COST_POWER + ")");
	// [核弹暂时禁用] #2 帮助已移除
	ReplyBN(hPlayer, "#3 [0/1] 哨戒塔箱 (300):", "#3 [0/1] Sentry box (300):");
	ReplyBN(hPlayer, "　　0机枪 1炮塔", "    0 machine gun  1 cannon");
	ReplyBN(hPlayer, "#4 [1-3] 武器 (300):", "#4 [1-3] Weapons (300):");
	ReplyBN(hPlayer, "　　1增强型电锯 2守望者脉冲步枪 3增强黏弹发射器",
		"    1 Enhanced Chainsaw  2 Warden Pulse Rifle  3 Enhanced Flechette Launcher");
	ReplyBN(hPlayer, "#5 弹药掉落 (100)", "#5 Ammo drop (100)");
	ReplyBN(hPlayer, "#points 查询积分", "#points check points");
}

// ============================================================
//  任务详情购买说明 (复刻原 asrd_points 插件的 SpawnBuyHelpObjectives:
//  asw_objective_dummy 是游戏自带的纯文字目标实体, 标题经 SendProp 下发,
//  显示在任务详情的目标列表里 (简报/准备阶段也能看到), 点击后右侧面板
//  显示 4 段说明 (objectivedescription1~4, 段内 \n 换行);
//  m_bOptional=1 + m_bComplete=1: 不参与通关判定, 不拉低任务统计)
// ============================================================
function SpawnBuyHelpObjectives()
{
	local d1 = "#buy 1 全队强化+1级 (" + COST_POWER + "分) Team upgrade +1 level (" + COST_POWER + "pts)\n"
		+ "";  // [核弹暂时禁用] #buy 2 帮助已移除
	local d2 = "#buy 3 0/1 哨戒塔箱 (" + COST_SENTRY + "分): 0机枪 1炮塔 Sentry box (" + COST_SENTRY + "pts): 0 machine gun, 1 cannon\n"
		+ "#buy 4 1 增强型电锯 (" + COST_WEAPON + "分) Enhanced Chainsaw (" + COST_WEAPON + "pts)\n"
		+ "#buy 4 2 守望者脉冲步枪 (" + COST_WEAPON + "分) Warden Pulse Rifle (" + COST_WEAPON + "pts)";
	local d3 = "#buy 4 3 增强型黏弹发射器 (" + COST_WEAPON + "分) Enhanced Flechette Launcher (" + COST_WEAPON + "pts)";
	local d4 = "#buy 5 掉落弹药 (" + COST_AMMO + "分) Ammo drop (" + COST_AMMO + "pts)\n"
		+ "积分来源: 击杀虫族 (血量越多积分越多) Points come from killing aliens (more HP = more points)";

	local ent = Entities.CreateByClassname("asw_objective_dummy");
	if (ent == null)
	{
		return;
	}
	ent.__KeyValueFromString("objectivetitle", "积分购买说明 (点击看详情) Points Shop (click for details)");
	ent.__KeyValueFromString("objectivedescription1", d1);
	ent.__KeyValueFromString("objectivedescription2", d2);
	ent.__KeyValueFromString("objectivedescription3", d3);
	ent.__KeyValueFromString("objectivedescription4", d4);
	ent.Spawn();
	try { NetProps.SetPropInt(ent, "m_bOptional", 1); } catch (e) {}
	try { NetProps.SetPropInt(ent, "m_bComplete", 1); } catch (e) {}
	g_objHelp = ent;   // 保存句柄, 供换图前 CleanupOnMissionEnd() 清理
}
