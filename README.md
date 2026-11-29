# Fish Volley 🐟🏐 鱼类排球

一款 Godot 像素风**鱼类排球**游戏：控制一条鱼，在水面上下穿梭，把沙滩球顶过球网。
原作者 **GAD（Nicolas Bize）**，MIT 许可，**已完成 R36S 掌机移植**。

> 引擎：Godot 4.2+（实测 4.4.1 构建运行完全兼容）｜渲染：GL Compatibility（无 Vulkan 依赖）

## 📸 游戏截图

### 主菜单

![主菜单](assets/preview/menu.png)
*单人表演赛 / 同屏双人 / 设置*

### 选鱼与难度

![选人](assets/preview/player_select.png)
*四种鱼各有加速度/速度/力量属性，CPU 难度可调*

### 比赛进行

![比赛](assets/preview/gameplay.png)
*水面上下穿梭，用身体把球顶过球网*

### 比分

![比分](assets/preview/score.png)
*先得分的鱼获胜*

## 🕹️ 操作

**纯移动玩法**——鱼碰到球就会自动顶回去，没有攻击键，比拼的是走位和时机。

| | 上 | 左 | 下 | 右 |
|---|---|---|---|---|
| **玩家 1** | E | S | D | F |
| **玩家 2** | ↑ | ← | ↓ | → |

- **空格 / 回车**：菜单确认（开始比赛、选鱼）
- 方向键选择鱼的种类：**鲤鱼稳、小丑鱼快、蝴蝶鱼灵敏**（加速度/速度/力量三维属性不同）

## 🚀 快速开始

1. 安装 Godot 4.2+（4.3/4.4 实测兼容），打开 `project.godot`，F5 运行
2. 命令行构建（**无需下载导出模板，已实测**）：

```bash
godot4.exe --path "<项目路径>" --headless --import      # 首次可能段错误一次，重跑即净
godot4.exe --path "<项目路径>" --headless --export-pack "Linux" out.pck
```

## 🏗️ 架构（22 个 GDScript，小而完整）

```
scenes/
├── master/          # 总调度状态机：logo → 主菜单 → 选鱼 → 比赛
├── splash/          # 入水浪花粒子特效
├── game/            # 比赛场景（球网 / 计分）
├── ball/            # 沙滩球：本体 + 水面探测器 + 阴影（上下两层渲染）
├── fish/            # 四种鱼：butterfly / carp / clownfish / 通用 fish
├── explosion/       # 球触水爆炸特效
└── ui/              # logo / 主菜单 / 选鱼 / 难度 / 过场转场

game_state.gd        # Autoload：全局比分与设置
audio/               # Autoload：GameMusic / GameSounds
```

**双权限菜单**：主菜单与选鱼界面同时支持**鼠标点击**和**键盘操作**（ui_up/down 导航、ui_accept 确认、带选中高亮与 0.3 秒输入宽限期），R36S 掌机经 gptokeyb 键位映射驱动键盘事件即可完整走通全部界面。

## 📱 R36S 掌机移植（已完成，实跑验证）

移植配方（weston 显示层 + 官方 Godot 4 运行时）与踩坑实录详见 [Titan Tactics 同款方案](https://github.com/liangdabiao/titan_tactics)。要点：

- 设备无 X11，Godot 4 官方构建需 **weston_pkg_0.2** 提供显示层
- 运行时 `godot_4.4.1.squashfs`，内部二进制 `godot441.aarch64`（启动脚本自动探测）
- 掌机键位（`port/fishvolley.gptk`）：**D-pad = E/S/D/F 移动**，A/B = 菜单确认，Start = 返回
- RGB32 float 纹理在 Mali GPU 上自动降级为 RGB16（引擎自动处理，仅日志可见）

## 🙏 致谢

- **GAD / Nicolas Bize** — 游戏设计与开发（主菜单署名 BY GAD）
- [Godot Engine](https://godotengine.org) — MIT 许可开源引擎

## 📄 许可

代码：[MIT License](LICENSE)
