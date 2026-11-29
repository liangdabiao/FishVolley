# Fish Volley 🐟🏐 鱼类排球

**一句话：两条鱼在水中排球——跳出水面用身体把球撞过网，球落在对方水面就得分，先得 7 分获胜。**

原作者 **GAD（Nicolas Bize）**，Godot 4.2，MIT 许可。已完成 R36S 掌机移植（见下方移植章节）。

![比赛](assets/preview/gameplay.png)

---

## 🧠 核心机制（读懂这四条，你就懂了整个游戏）

### 1. 鱼有"两套物理"——水里像潜艇，空中像导弹

鱼是一个 `CharacterBody2D`，用两个探测区判断自己在**水里还是空中**（`is_in_air()`），两套完全不同的运动模型实时切换（`fish.gd`）：

| | 在水中（默认） | 在空中（跳出水面） |
|---|---|---|
| 移动 | 朝鱼头方向游，加速到 `max_speed=700`，松手=水摩擦滑行 | 重力 `200/s²` 往下坠 |
| 转向 | 摇杆方向=鱼头朝向（`rotate_toward`） | 左右摇杆=空中转体（速率 5） |
| 空中推进 | — | **按"上"键**：沿鱼头方向再加速 50——这就是"海豚二次跳" |
| 音效/特效 | 冒泡泡 | 拖尾粒子；入水时浪花（飞得高于 y=150 才有大浪花） |

**玩法的全部技巧就在这里**：水下蓄力冲出水面 → 空中调整姿态 → 用身体侧面撞球 → 落水前按住"上"再跳一次。

### 2. 击球没有按钮——撞击本身就是击球

`fish.gd` 的碰撞回调里只有一行公式，**没有任何射门键**：

```gdscript
target.apply_central_impulse(-碰撞法线 × max(120 + 鱼当前速度÷2, 球当前速度))
```

- 撞击力度 = **鱼的速度换算**：慢慢蹭过去，球轻轻飘；全速撞上去，球飞过天
- 反弹方向 = 碰撞法线——用鱼的哪个部位撞，决定球往哪个方向飞
- 球被击中后进入"轻重力"模式（`gravity_scale=0.1`，像水里的球一样缓缓飘落）

所以这个游戏没有按键连打，**比的是走位和出撞击瞬间的速度**。

### 3. 球落水 = 失分（Water 节点是裁判）

场地左右各挂一个 `Water` 区域节点。**球碰到哪边的水面，哪边就丢分**（`lost_point` 信号 → 对方 +1 → 球在发球点重新漂浮）。`limit_score = 7`，**先得 7 分赢下整场**。

发球规则：球开局漂浮在网顶不动（`gravity_scale=0`），等任何一条鱼碰到它，比赛才真正开始。

### 4. CPU 有四档"脑子"，从莽夫到棋手

`fish.gd` 里四档难度是四种独立的移动策略（不是数值缩放）：

| 难度 | 策略 | 代码 |
|---|---|---|
| 0 | **直线莽**：永远朝球的坐标冲 | `get_cpu_0`：sign 向量直行 |
| 1 | **追水平**：只在球比自身低时才上浮 | `get_cpu_1` |
| 2 | **会刹车**：距球 20px 内减速防冲过头 | `get_cpu_2` |
| 3 | **回防型状态机**：失分后回出生点 → 转头面向球 → 再出击 | `get_cpu_3`：Idle→GoToDestination→TurnTowardsBall→GoTowardsBall |

四种鱼（鲤鱼/小丑鱼/蝴蝶鱼/通用）的 accel/speed/strength 三维属性差异，全部作用在这套公式上。

---

## 📸 游戏截图

| 主菜单 | 选鱼与难度 |
|---|---|
| ![主菜单](assets/preview/menu.png) | ![选人](assets/preview/player_select.png) |

| 比赛进行 | 比分 |
|---|---|
| ![比赛](assets/preview/gameplay.png) | ![比分](assets/preview/score.png) |

---

## 🕹️ 操作

| | 上（空中推进/上浮） | 左 | 下（下潜） | 右 |
|---|---|---|---|---|
| **玩家 1** | E | S | D | F |
| **玩家 2** | ↑ | ← | ↓ | → |

- **空格 / 回车**：菜单确认（没有攻击键——见核心机制 2）
- 四种鱼（鲤鱼/小丑鱼/蝴蝶鱼/通用）三维属性不同，选鱼界面用左右键切换

## 🚀 快速开始

1. 安装 Godot 4.2+（4.3/4.4 实测兼容），打开 `project.godot`，F5 运行
2. 命令行构建（**无需下载导出模板，已实测**）：

```bash
godot4.exe --path "<项目路径>" --headless --import      # 首次可能段错误一次，重跑即净
godot4.exe --path "<项目路径>" --headless --export-pack "Linux" out.pck
```

## 🏗️ 代码地图（22 个 GDScript）

```
game.gd                # 比赛：计分/发球/Water 裁判信号/胜负判定（limit_score=7）
game_state.gd          # Autoload：point_started/point_stopped 全局信号（鱼与球的连接线）
scenes/fish/fish.gd    # ⭐ 核心：双相物理 + 击球公式 + 四档 CPU 策略（184 行，全游戏最重要的文件）
scenes/ball/ball.gd    # 球：RigidBody2D，gravity_scale 0↔0.1 切换漂浮/比赛态
scenes/game/water*     # 水面裁判节点（lost_point 信号源）
scenes/master/         # 总调度：logo → 主菜单 → 选鱼 → 比赛的状态机
scenes/ui/ui_option.gd # 菜单按钮（支持鼠标点击 + 键盘导航高亮，见下方移植章节）
```

**双权限菜单**：主菜单与选鱼界面同时支持鼠标点击和键盘操作（ui_up/down 移动高亮、ui_accept 确认、0.3 秒输入宽限期防跨屏误触）——这是 R36S 移植时补上的能力，PC 端鼠标不受影响。

## 📱 R36S 掌机移植（已完成，实跑验证）

Godot 4 官方构建需要 X11/Wayland，而掌机只有 framebuffer——解法是 PortMaster 官方 **weston 显示层配方**（详见 [Titan Tactics 移植指南](https://github.com/liangdabiao/titan_tactics)）：

```
gptokeyb（手柄→键盘映射）→ weston_pkg_0.2（framebuffer 上的合成器）
→ godot_4.4.1 官方构建 → --rendering-driver opengl3_es --audio-driver ALSA
```

- 掌机键位（`port/fishvolley.gptk`）：**D-pad = E/S/D/F 移动**，A/B = 菜单确认，Start = 返回
- 键位按 P1 的 ESDF 原生绑定映射（2P 方向键保留给双人对战）
- RGB32 float 纹理在 Mali GPU 上自动降级 RGB16（引擎自动处理，仅日志可见）

## 🙏 致谢

- **GAD / Nicolas Bize** — 游戏设计与开发（主菜单署名 BY GAD）
- [Godot Engine](https://godotengine.org) — MIT 许可开源引擎

## 📄 许可

代码：[MIT License](LICENSE)
