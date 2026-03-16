# GitHub Actions 设置指南

## 快速开始（3步获取APK）

### 第1步：创建 GitHub 仓库

1. 访问 https://github.com/new
2. 填写仓库信息：
   - **Repository name**: `ai-sim-world`（或其他名称）
   - **Visibility**: 选择 Public 或 Private
   - **Initialize**: 不要勾选任何选项（不要README、.gitignore、license）
3. 点击 **Create repository**
4. 复制仓库地址（例如：`https://github.com/YOUR_USERNAME/ai-sim-world.git`）

### 第2步：推送代码

在服务器上执行：

```bash
cd /root/.openclaw/workspace/ai-sim-world

# 添加远程仓库（替换 YOUR_USERNAME 和 REPO_NAME）
git remote add origin https://github.com/YOUR_USERNAME/ai-sim-world.git

# 推送到 GitHub
git branch -M main
git push -u origin main
```

**需要输入 GitHub 用户名和密码/Token**

> 如果没有 GitHub Token，去 https://github.com/settings/tokens 创建一个（勾选 `repo` 权限）

### 第3步：获取 APK

1. 访问 `https://github.com/YOUR_USERNAME/ai-sim-world/actions`
2. 等待工作流完成（约3-5分钟）
3. 点击最新的 workflow run
4. 在 **Artifacts** 部分下载 `android-apk` 文件
5. 解压后得到 `ai-sim-world.apk`

---

## 完整设置脚本

如果你想要一键设置，复制以下内容到服务器执行：

```bash
#!/bin/bash
set -e

echo "=== AI Simulation World - GitHub Actions 设置 ==="

# 读取用户信息
read -p "输入你的 GitHub 用户名: " USERNAME
read -p "输入仓库名称 (默认: ai-sim-world): " REPO_NAME
REPO_NAME=${REPO_NAME:-ai-sim-world}
read -s -p "输入你的 GitHub Token: " TOKEN
echo ""

cd /root/.openclaw/workspace/ai-sim-world

# 检查 git 状态
if [ ! -d ".git" ]; then
    echo "初始化 Git 仓库..."
    git init
    git config user.email "ai-sim@example.com"
    git config user.name "AI Sim World"
    git add .
    git commit -m "Initial commit: AI Simulation World v1.0"
fi

# 添加远程仓库
echo "添加远程仓库..."
git remote remove origin 2>/dev/null || true
git remote add origin "https://${USERNAME}:${TOKEN}@github.com/${USERNAME}/${REPO_NAME}.git"

# 推送代码
echo "推送代码到 GitHub..."
git branch -M main
git push -u origin main -f

echo ""
echo "✅ 推送完成！"
echo ""
echo "下一步："
echo "  1. 访问 https://github.com/${USERNAME}/${REPO_NAME}/actions"
echo "  2. 等待构建完成（约3-5分钟）"
echo "  3. 下载 APK 文件"
echo ""
```

保存为 `setup-github.sh`，然后执行：
```bash
chmod +x setup-github.sh
./setup-github.sh
```

---

## 工作流程说明

GitHub Actions 会自动执行：

1. **检出代码** - 从仓库获取最新代码
2. **安装 Godot** - 自动下载并安装 Godot 4.2.1
3. **安装 Android SDK** - 配置完整的 Android 构建环境
4. **创建密钥库** - 生成调试签名密钥
5. **构建 APK** - 导出 Android APK
6. **上传产物** - 将 APK 作为可下载的 artifact

### 构建时间
- 首次构建：约 5-8 分钟
- 后续构建：约 3-5 分钟

---

## 发布 Release 版本

如果想创建正式版本：

```bash
# 创建标签
git tag -a v1.0.0 -m "Release version 1.0.0"
git push origin v1.0.0
```

GitHub Actions 会自动将 APK 附加到 Release 页面。

---

## 常见问题

### Q: 推送失败，提示权限错误？
A: 确保你的 Token 有 `repo` 权限。如果是私有仓库，需要 `repo` 和 `workflow` 权限。

### Q: Actions 构建失败？
A: 查看 Actions 日志，常见问题：
- 导出模板问题：检查 `export_presets.cfg` 配置
- 密钥库问题：通常是路径问题，workflow 已自动处理

### Q: 如何更新代码后重新构建？
A: 修改代码后执行：
```bash
git add .
git commit -m "更新描述"
git push
```
GitHub Actions 会自动触发新构建。

### Q: APK 安装失败？
A: 确保：
- 手机开启 "允许安装未知来源应用"
- 手机架构为 arm64-v8a（大多数现代手机）

---

## 手动触发构建

如果想不修改代码就触发构建：
1. 访问 `https://github.com/YOUR_USERNAME/ai-sim-world/actions`
2. 选择 **Build Android APK** 工作流
3. 点击 **Run workflow** → **Run workflow**

---

## 需要帮助？

提供以下信息：
1. GitHub 仓库链接
2. Actions 页面显示的报错信息

我可以帮你排查问题。
