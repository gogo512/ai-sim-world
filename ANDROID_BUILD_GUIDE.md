# AI Simulation World - Android 构建指南

## 环境配置状态

### ✅ 已完成
- [x] Android SDK 安装 (`/root/android-sdk`)
- [x] Android NDK 安装 (`/root/android-sdk/ndk/25.2.9519653`)
- [x] 平台工具 (android-33, android-34)
- [x] 构建工具 (build-tools 33.0.0)
- [x] Godot 项目导出配置

### ⏳ 需要用户完成
由于网络限制，以下步骤需要您在本地完成：

---

## 本地构建步骤

### 1. 安装 Godot 4.2+

**Windows:**
```powershell
# 下载并解压
# https://godotengine.org/download
```

**Mac:**
```bash
brew install godot
```

**Linux:**
```bash
# 下载
wget https://downloads.tuxfamily.org/godotengine/4.2.1/Godot_v4.2.1-stable_linux.x86_64.zip
unzip Godot_v4.2.1-stable_linux.x86_64.zip
sudo mv Godot_v4.2.1-stable_linux.x86_64 /usr/local/bin/godot
```

### 2. 下载 Android 导出模板

在 Godot 编辑器中：
1. 打开 Editor → Manage Export Templates
2. 点击 "Download and Install"
3. 选择版本 4.2.1

或手动下载：
```bash
# 下载模板
wget https://downloads.tuxfamily.org/godotengine/4.2.1/Godot_v4.2.1-stable_export_templates.tpz

# 安装到 Godot
# Linux/Mac: ~/.local/share/godot/export_templates/4.2.1.stable/
# Windows: %APPDATA%\Godot\export_templates\4.2.1.stable\
```

### 3. 配置 Android 环境

设置环境变量：
```bash
# Linux/Mac
export ANDROID_HOME=$HOME/Android/Sdk
export PATH=$PATH:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools

# Windows (PowerShell)
$env:ANDROID_HOME = "$env:LOCALAPPDATA\Android\Sdk"
$env:PATH = "$env:PATH;$env:ANDROID_HOME\platform-tools"
```

### 4. 生成调试密钥库

```bash
keytool -keyalg RSA -genkeypair -alias androiddebugkey -keypass android -keystore debug.keystore -storepass android -dname "CN=Android Debug,O=Android,C=US" -validity 9999 -deststoretype pkcs12
```

将生成的 `debug.keystore` 放在项目目录中。

### 5. 导出 APK

#### 方式一：使用 Godot 编辑器
1. 打开项目 (`ai-sim-world/godot-project`)
2. Project → Export
3. 选择 Android → Export Project
4. 选择输出路径

#### 方式二：命令行
```bash
# 进入项目目录
cd ai-sim-world/godot-project

# 导出 APK
godot --export-release "Android" ./builds/android/ai-sim-world.apk
```

---

## 项目 Android 配置

### 已配置的设置 (`export_presets.cfg`)

```ini
[preset.0]
name="Android"
platform="Android"
android/architecture=1  # arm64-v8a
android/package/unique_name="org.ai.simulation.world"
android/package/name="AI Simulation World"
android/package/signed=true
```

### 权限配置
- Internet ✅
- Network State ✅
- External Storage ✅

### 支持的架构
- arm64-v8a ✅ (推荐)
- armeabi-v7a ❌ (已禁用，提高兼容性)

---

## 疑难解答

### 问题1: "Android SDK not found"
**解决:**
```bash
export ANDROID_HOME=/path/to/android-sdk
```

### 问题2: "Export template not found"
**解决:**
在 Godot 编辑器中下载模板，或手动解压到正确位置。

### 问题3: "Keystore not found"
**解决:**
```bash
keytool -genkey -v -keystore debug.keystore -alias androiddebugkey -keyalg RSA -keysize 2048 -validity 10000
```

### 问题4: 构建失败
**检查清单:**
- [ ] Android SDK 已安装
- [ ] NDK 已安装
- [ ] 导出模板已下载
- [ ] 密钥库已创建
- [ ] Godot 版本与模板版本匹配

---

## 当前服务器环境

Android SDK 路径: `/root/android-sdk`
- Platform: android-33, android-34
- Build-tools: 33.0.0
- NDK: 25.2.9519653

您可以将此 SDK 复制到本地使用：
```bash
scp -r root@your-server:/root/android-sdk ~/Android/Sdk
```

---

## 预构建 APK

由于网络限制，无法在此服务器上完成 Godot 4 的下载。

您需要：
1. 按照上述步骤在本地安装 Godot 4
2. 克隆项目代码
3. 运行构建命令

或使用 CI/CD（GitHub Actions）自动构建。

---

## 下一步

1. 在本地安装 Godot 4.2+
2. 下载 Android 导出模板
3. 生成密钥库
4. 导出 APK

如需帮助，请提供具体的错误信息。
