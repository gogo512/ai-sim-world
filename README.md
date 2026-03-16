# AI Simulation World - 智能模拟世界

将开源3D游戏转化为AI驱动的模拟世界，NPC由大语言模型智能化驱动，支持任意视角视频录制。

## 项目架构

```
ai-sim-world/
├── godot-project/          # Godot游戏项目
│   ├── src/
│   │   ├── ai/            # AI模块 (LLM客户端、记忆系统)
│   │   ├── npc/           # NPC系统
│   │   └── recording/     # 视频录制系统
│   ├── scenes/            # 游戏场景
│   └── project.godot      # Godot项目配置
├── Mindustry/             # 开源安卓游戏 (可选)
└── ARCHITECTURE.md        # 详细架构文档
```

## 核心功能

### 1. 智能NPC系统
- **LLM驱动**: 每个NPC都有独立的人格和记忆
- **记忆系统**: 短期记忆 + 长期记忆
- **自然对话**: 基于GPT-4或其他LLM的自然语言交互
- **行为自主**: NPC可以自主决定行动

### 2. 多视角录制系统
- **自由飞行视角**: WASD+鼠标控制
- **NPC跟随视角**: 第一/第三人称跟随任意NPC
- **电影模式**: 预设镜头路径和动画
- **高质量录制**: PNG序列或AVI视频输出

### 3. 模拟世界
- 3D开放世界环境
- 多个AI NPC同时运行
- 实时交互和观察

## 快速开始

### 环境要求
- Godot 4.2+
- OpenAI API Key (用于GPT-4)
- 或本地LLM (llama.cpp)

### 安装步骤

1. **安装Godot 4.2+**
   ```bash
   # Ubuntu/Debian
   wget https://downloads.tuxfamily.org/godotengine/4.2.1/Godot_v4.2.1-stable_linux.x86_64.zip
   unzip Godot_v4.2.1-stable_linux.x86_64.zip
   sudo mv Godot_v4.2.1-stable_linux.x86_64 /usr/local/bin/godot
   ```

2. **克隆项目**
   ```bash
   cd /root/.openclaw/workspace/ai-sim-world
   ```

3. **配置API Key**
   ```bash
   export OPENAI_API_KEY="your-api-key-here"
   ```

4. **打开项目**
   ```bash
   godot --path godot-project/
   ```

### 运行游戏

1. 点击编辑器中的 **Play** 按钮
2. 或使用快捷键 F6 运行当前场景

### 控制说明

| 按键 | 功能 |
|------|------|
| WASD | 自由相机移动 |
| Q/E | 上升/下降 |
| 右键按住 | 鼠标视角控制 |
| ESC | 释放/捕获鼠标 |
| F5 | 截图 |
| F6 | 开始/停止录制 |
| 1-9 | 跟随对应NPC |

## 配置说明

### 1. LLM配置 (project.godot)
```ini
[ai]
llm/provider="openai"        # openai, local
llm/model="gpt-4"            # 使用的模型
llm/temperature=0.7          # 创造性程度
llm/max_tokens=500           # 最大响应长度
```

### 2. 录制配置
```ini
[recording]
output_path="res://recordings/"
formats=PackedStringArray("avi", "png_sequence")
enable_audio=true
```

## NPC配置示例

```gdscript
# 创建一个商人NPC
var merchant = preload("res://scenes/intelligent_npc_scene.tscn").instantiate()
merchant.npc_name = "老约翰"
merchant.personality = "精明、健谈、爱讲价"
merchant.role = "商人"
merchant.position = Vector3(10, 0, 10)
add_child(merchant)
```

## 视频录制

### 方法1: 使用内置MovieWriter
```bash
godot --path godot-project --write-movie output.avi --fixed-fps 60
```

### 方法2: PNG序列转视频
```bash
# 录制完成后使用FFmpeg编码
ffmpeg -framerate 60 -i recording_%08d.png -c:v libx264 -pix_fmt yuv420p output.mp4
```

## 扩展开发

### 添加新的NPC行为
1. 在 `src/npc/intelligent_npc.gd` 中添加行为函数
2. 在LLM提示词中包含可用动作
3. 实现 `_execute_action` 中的新动作类型

### 添加新的相机模式
1. 创建新的相机控制器脚本
2. 在 `MultiCameraSystem` 中注册
3. 实现切换逻辑

## 技术参考

### 参考项目
- **Voyager**: Minecraft LLM Agent (arxiv.org/abs/2305.16291)
- **Smallville**: Stanford Generative Agents
- **NobodyWho**: Godot本地LLM插件

### 关键论文
- "Voyager: An Open-Ended Embodied Agent with Large Language Models"
- "Generative Agents: Interactive Simulacra of Human Behavior"

## 许可证

本项目采用 MIT 许可证

## 问题反馈

如有问题或建议，请提交 Issue 或 PR
