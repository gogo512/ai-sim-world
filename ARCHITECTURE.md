# AI模拟世界项目 - 技术架构文档

## 项目概述
将开源安卓3D游戏转化为AI驱动的模拟世界，NPC由大模型智能化驱动，支持任意视角视频录制。

## 核心组件

### 1. 游戏基础
- **选择**: Mindustry (Java, 开源, 支持Android)
- **备选**: Godot Open RPG (Godot引擎, 更适合LLM集成)

### 2. AI-NPC架构 (参考Voyager)
```
┌─────────────────────────────────────────────────────────┐
│                    AI Simulation World                   │
├─────────────────────────────────────────────────────────┤
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────────┐  │
│  │ Curriculum  │  │   Action    │  │     Critic      │  │
│  │   Agent     │  │   Agent     │  │     Agent       │  │
│  │  (任务规划)  │  │  (执行代码)  │  │    (评估反馈)    │  │
│  └──────┬──────┘  └──────┬──────┘  └─────────────────┘  │
│         │                │                               │
│         └────────────────┼───────────────────────────────┘
│                          │                                │
│                   ┌──────▼──────┐                        │
│                   │ Skill Library│                        │
│                   │   (技能库)   │                        │
│                   └─────────────┘                        │
└─────────────────────────────────────────────────────────┘
```

### 3. 视频录制系统
- **Godot MovieWriter**: 内置非实时视频录制
- **多相机系统**: 任意视角切换
- **角色跟随**: 绑定到任意NPC视角

### 4. 技术栈
| 模块 | 技术方案 |
|------|----------|
| 游戏引擎 | Godot 4.x / Unity |
| LLM集成 | GPT-4 API / 本地LLM (llama.cpp) |
| NPC行为 | 行为树 + LLM决策 |
| 视频录制 | Godot MovieWriter / FFmpeg |
| 安卓导出 | Godot Android Export |

## 实现路线图

### Phase 1: 环境搭建
1. 安装Godot 4.x
2. 配置Android导出环境
3. 下载/克隆开源游戏项目

### Phase 2: AI-NPC集成
1. 创建LLM接口模块
2. 实现NPC行为代理
3. 添加记忆系统

### Phase 3: 视频录制
1. 多相机系统
2. 视角切换控制
3. 视频导出功能

### Phase 4: 整合测试
1. 端到端测试
2. 性能优化
3. 安卓打包

## NPC智能化方案

### 方案A: 云端LLM (GPT-4)
- **优点**: 智能程度高, 无需本地计算资源
- **缺点**: 需要API key, 有成本, 需要网络

### 方案B: 本地LLM (llama.cpp)
- **优点**: 离线运行, 无成本, 隐私性好
- **缺点**: 需要GPU, 模型较小

### 方案C: 混合方案
- 复杂决策使用云端LLM
- 简单对话使用本地模型

## 视频录制方案

### 方案1: Godot内置MovieWriter
```gdscript
# 启用Movie Maker模式
ProjectSettings.set_setting("editor/movie_writer/movie_file", "res://output.avi")
ProjectSettings.set_setting("editor/movie_writer/fps", 60)
```

### 方案2: 运行时截图序列
```gdscript
func _process(delta):
    if recording:
        var img = get_viewport().get_texture().get_image()
        img.save_png("res://frames/frame_%08d.png" % frame_count)
        frame_count += 1
```

### 方案3: FFmpeg集成
使用FFmpeg将截图序列编码为视频。

## 文件结构
```
ai-sim-world/
├── assets/              # 游戏资源
├── src/
│   ├── ai/              # AI模块
│   │   ├── llm_client.gd
│   │   ├── npc_agent.gd
│   │   └── memory_system.gd
│   ├── recording/       # 录制模块
│   │   ├── multi_camera.gd
│   │   └── video_recorder.gd
│   └── npc/             # NPC系统
│       ├── intelligent_npc.gd
│       └── behavior_tree.gd
├── scenes/              # 游戏场景
├── addons/              # 插件
└── docs/                # 文档
```
