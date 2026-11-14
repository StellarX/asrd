# VIP 脚下原生特效调用说明

## 1. 当前定案

| VIP 状态 | 原生粒子系统 | 外观 | 尺寸 |
|---|---|---|---|
| 普通状态 | `powerup_increased_speed` | 简单波纹光圈 | 原生默认尺寸 |
| 爆发之后 | `mortar_explosion_ground_flash` | 锯齿能量环 | 原生默认尺寸 |
| revive 模式倒地 | 保持倒地前对应状态的特效 | 普通光圈或爆发能量环 | 不变 |
| 真正死亡 | 两种粒子都停止 | 特效消失 | — |

约束：只使用游戏原生粒子，不包含自定义 PCF，不要求其他玩家安装 VPK、创意工坊 Mod 或其他客户端资源。两款特效都不传 `CP1`，不调整直径。

## 2. 已应用版本

以下 12 个脚本均使用同一套配置和函数：

- `challenge_asrd_points_c1.nut`
- `challenge_asrd_points_c1_beta.nut`
- `challenge_asrd_points_c1_revive.nut`
- `challenge_asrd_points_c2.nut`
- `challenge_asrd_points_c3.nut`
- `challenge_asrd_points_c3_beta.nut`
- `challenge_asrd_points_c3_hordes.nut`
- `challenge_asrd_points_c3_hordes_revive.nut`
- `challenge_asrd_points_c3_revive.nut`
- `challenge_asrd_points_c5.nut`
- `challenge_asrd_points_c5_hordes_revive.nut`
- `challenge_asrd_points_c5_revive.nut`

源码目录：`D:\game\asrd-plugins\vpk_build\asrd_points_challenge\scripts\vscripts`

## 3. 必需配置

在脚本加载时定义粒子名并预缓存：

```squirrel
VIP_FX_ENABLE        <- true;
VIP_FX_MARKER        <- true;
VIP_FX_PARTICLE_NORMAL <- "powerup_increased_speed";
VIP_FX_PARTICLE_BURST  <- "mortar_explosion_ground_flash";
VIP_FX_REFRESH_SECS  <- 0.5;

PrecacheParticleSystem(VIP_FX_PARTICLE_NORMAL);
PrecacheParticleSystem(VIP_FX_PARTICLE_BURST);
```

`PrecacheParticleSystem` 必须在脚本加载阶段执行，不能只放在首次使用粒子的临时分支里。

## 4. 核心调用方式

### 实体跟随派发

```squirrel
hVip.DispatchParticleEffect(fxName);
```

对 marine 实体调用时，引擎使用 `PATTACH_ABSORIGIN_FOLLOW`，粒子跟随 VIP 实体原点移动。不要用世界坐标的一次性派发代替，否则移动后可能在地面留下连续残影。

### 按名字停止

```squirrel
hVip.StopParticleEffect("powerup_increased_speed");
hVip.StopParticleEffect("mortar_explosion_ground_flash");
```

普通与爆发切换、VIP 换人、真正死亡、任务结束时，建议两种名字都停止，避免旧状态粒子残留。

### 根据爆发状态选择

```squirrel
local fxName = g_vipBurstDone
    ? VIP_FX_PARTICLE_BURST
    : VIP_FX_PARTICLE_NORMAL;
```

`g_vipBurstDone` 由现有 `TriggerVipBurst()` 设置为 `true`，重开一局时恢复为 `false`。倒地和扶起不修改这个变量，因此 revive 倒地后仍保持对应状态。

## 5. 刷新与清理机制

### 刷新记录

```squirrel
g_vipFxAt   <- {};  // VIP entindex -> 下次补发时刻
g_vipFxName <- ""; // 当前粒子名，用于检测普通/爆发切换
```

每 0.5 秒补发一次。补发前先停止同名旧实例：

```squirrel
hVip.StopParticleEffect(fxName);
hVip.DispatchParticleEffect(fxName);
```

这样不会不断叠加粒子实例。普通/爆发状态发生变化时，先对所有存活 VIP 调用 `StopVipFx`，再把补发时间清零，使新状态立即生效。

### revive 倒地保留

当前存活筛选为：

```squirrel
hVip != null && hVip.IsValid() && hVip.GetHealth() > 0
```

revive 倒地流血期间血量仍大于 0，所以 VIP 仍在 `live` 集合中，特效继续刷新。真正死亡后血量不再满足条件，该 entindex 会从记录中删除，并调用 `StopVipFx` 停止两种粒子。

### 其他清理条件

以下情况也会清理特效：

- VIP 换人或实体失效
- `g_escortDone == true`
- `VIP_FX_MARKER == false`
- 重开任务时清空 `g_vipFxAt` 并重置 `g_vipFxName`

## 6. 移植到其他脚本的最小步骤

1. 复制第 3 节的两项粒子配置和两项预缓存。
2. 增加 `g_vipFxAt`、`g_vipFxName`，并在重开任务时重置。
3. 复制现有脚本中的 `StopVipFx(hMarine)` 和 `TickVipFx(now)` 完整实现。
4. 确保主循环已经注册 `TickVipFx(now)`。
5. 用脚本已有的爆发布尔值替换 `g_vipBurstDone`；如果没有爆发机制，可始终使用普通粒子。
6. 保留 `GetHealth() > 0` 的存活筛选，确保 revive 倒地不会误清特效。
7. 死亡、换人、任务结束必须调用 `StopVipFx`，且两种粒子名都停止。

完整实现可直接参考任意一个上述挑战脚本中的 `StopVipFx` 和 `TickVipFx`。

## 7. 已确认的问题与注意事项

- 两款选定特效均已实机确认可见。
- 当前两款均按原生默认尺寸调用，没有可靠的统一直径参数。
- 不要把 `null` 传给 `DispatchParticleEffectCP1`。Squirrel 中即使 `cp1 = null`，`"cp1" in table` 仍为真；必须同时判断 `table.cp1 != null`。
- 不要用空的 `catch` 掩盖尚未定位的派发错误，否则会出现“脚本在运行但粒子完全没有发出”的假象。当前定案不抛 CP1 参数，因此已移除整套候选/CP1 测试逻辑。
- 状态切换时不要只停止新粒子名，否则旧状态粒子可能继续残留。
- `g_vipFxAt` 使用 entindex 为键；`g_escorts` 使用实体句柄为键，不能直接用 `idx in g_escorts` 判断 VIP 是否仍有效。
- 不需要在聊天栏广播粒子名；正式版本已删除测试轮换和提示。

## 8. 实机验收清单

1. VIP 普通状态显示简单波纹光圈，移动时跟随且不留下轨迹。
2. 保镖全灭、VIP 爆发后切换为锯齿能量环，两种光圈不重叠。
3. revive 模式中 VIP 倒地后特效仍保留，扶起后保持原状态。
4. VIP 真正死亡后特效消失。
5. 重开一局后恢复普通光圈，不保留上一局爆发状态。
6. 未安装挑战 VPK 或其他 Mod 的客户端也能看到原生粒子。
