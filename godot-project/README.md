# 🤖 AI Simulation World

将开源3D游戏转化为AI驱动的模拟世界，NPC由大语言模型智能化驱动，支持任意视角视频录制。

![Version](https://img.shields.io/badge/version-1.0.0-blue.svg)
![Godot](https://img.shields.io/badge/Godot-4.2+-blue.svg)
![License](https://img.shields.io/badge/license-MIT-green.svg)

## ✨ 核心功能

### 1. 智能NPC系统
- **LLM驱动**: 每个NPC都有独立的人格和记忆
- **自然对话**: 基于GPT-4或其他LLM的自然语言交互
- **行为自主**: NPC可以自主决定行动，不只是预设脚本

### 2. 多视角录制系统
| 模式 | 描述 |
|------|------|
| 🎮 自由飞行 | WASD+鼠标控制，任意角度观察 |
| 👤 NPC跟随 | 第一/第三人称跟随任意NPC |
| 🎬 电影模式 | 预设镜头路径，自动运镜 |
| 📷 静态视角 | 固定观察点 |

### 3. 高质量录制
- PNG无损序列
- AVI视频输出
- 批量自动化录制

## 🚀 快速开始

### 环境要求
- Godot 4.2+
- OpenAI API Key (可选，用于AI NPC)
- 或本地LLM (llama.cpp等)

### 安装运行

```bash
# 1. 进入项目目录
cd ai-sim-world/godot-project

# 2. 启动（交互式菜单）
./start.sh

# 3. 或直接运行
./start.sh run
```

### 配置API Key（可选）
```bash
export OPENAI_API_KEY="your-api-key-here"
```

无API Key时，NPC使用简化行为模式。

## 🎮 操作指南

### 基础控制
| 按键 | 功能 |
|------|------|
| `W/A/S/D` | 移动（自由相机模式） |
| `Q/E` | 上升/下降 |
| `右键按住` | 鼠标视角控制 |
| `ESC` | 释放/捕获鼠标 |
| `F5` | 截图 |
| `F6` | 开始/停止录制 |
| `1-9` | 跟随对应NPC |

### UI按钮
- **Start Recording**: 开始录制当前视角
- **Stop Recording**: 停止录制
- **Free**: 切换到自由飞行相机
- **Follow**: 切换到NPC跟随模式
- **Cinema**: 切换到电影模式

## 📁 项目结构

```
godot-project/
├── src/
│   ├── ai/                    # AI模块
│   │   ├── llm_client.gd     # LLM API客户端
│   │   └── npc_memory.gd     # NPC记忆系统
│   ├── npc/
│   │   └── intelligent_npc.gd # 智能NPC
│   ├── recording/             # 录制系统
│   │   ├── multi_camera.gd   # 多相机管理
│   │   ├── free_fly_controller.gd
│   │   ├── npc_follow_controller.gd
│   │   ├── cinematic_controller.gd
│   │   └── video_recorder.gd
│   ├── world_generator.gd    # 世界生成
│   ├── batch_recorder.gd     # 批量录制
│   └── game_state.gd         # 游戏状态
├── scenes/
│   ├── main_world.tscn       # 主场景
│   └── intelligent_npc_scene.tscn
├── project.godot
├── build.sh                   # 构建脚本
└── start.sh                   # 启动脚本
```

## 🔧 构建与导出

### 构建当前平台
```bash
./build.sh linux      # Linux
./build.sh windows    # Windows
./build.sh android    # Android
./build.sh web        # Web
./build.sh all        # 所有平台
```

### 导出Android APK
1. 安装Android导出模板（Godot Editor → Manage Export Templates）
2. 配置Android SDK
3. 运行 `./build.sh android`

### 打包发布
```bash
./build.sh release 1.0.0
```

## ⚙️ 配置说明

### LLM配置 (`project.godot`)
```ini
[ai]
llm/provider="openai"        # openai, local
llm/model="gpt-4"            # 使用的模型
llm/temperature=0.7          # 创造性程度
llm/max_tokens=500           # 最大响应长度
```

### 录制配置
```ini
[recording]
output_path="res://recordings/"
formats=PackedStringArray("avi", "png_sequence")
enable_audio=true
```

## 🎯 使用场景

### 1. AI研究
- 多智能体交互研究
- 涌现行为观察
- 社会模拟实验

### 2. 内容创作
- 游戏宣传片录制
- AI角色演示
- 教程制作

### 3. 娱乐体验
- 与AI NPC对话
- 观察AI社会
- 创作故事

## 📚 技术参考

### 核心论文
- [Voyager: An Open-Ended Embodied Agent with Large Language Models](https://voyager.minedojo.org/)
- [Generative Agents: Interactive Simulacra of Human Behavior](https://arxiv.org/abs/2304.03442)

### 相关项目
- [NobodyWho](https://github.com/nobodywho-ooo/nobodywho) - Godot本地LLM插件
- [Player2 AI NPC](https://github.com/Player2Player/player2-godot) - Godot AI NPC插件
- [Dialogic](https://github.com/dialogic-godot/dialogic) - Godot对话系统

## 🤝 贡献

欢迎提交Issue和PR！

## 📄 许可证

MIT License

---

**作者**: AI Simulation World Team  
**版本**: 1.0.0  
**Godot版本**: 4.2+
