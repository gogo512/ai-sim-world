#!/bin/bash

# Android APK 构建脚本 - 适用于已安装 Godot 4 的环境

set -e

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
BUILD_DIR="$PROJECT_DIR/builds/android"
GODOT_CMD="${GODOT_CMD:-godot}"

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# 检查 Godot
check_godot() {
    if ! command -v $GODOT_CMD &> /dev/null; then
        print_error "Godot not found!"
        print_error "Please install Godot 4.2+ and ensure it's in your PATH"
        print_error "Download: https://godotengine.org/download"
        exit 1
    fi
    
    local version=$($GODOT_CMD --version 2>&1)
    print_status "Godot version: $version"
}

# 检查 Android SDK
check_android_sdk() {
    if [ -z "$ANDROID_HOME" ]; then
        print_error "ANDROID_HOME not set!"
        print_error "Please set ANDROID_HOME environment variable"
        print_error "Example: export ANDROID_HOME=\$HOME/Android/Sdk"
        exit 1
    fi
    
    if [ ! -d "$ANDROID_HOME" ]; then
        print_error "Android SDK not found at $ANDROID_HOME"
        exit 1
    fi
    
    print_status "Android SDK found: $ANDROID_HOME"
}

# 检查导出模板
check_templates() {
    local templates_dir=""
    
    if [ -d "$HOME/.local/share/godot/export_templates" ]; then
        templates_dir="$HOME/.local/share/godot/export_templates"
    elif [ -d "$HOME/.godot/export_templates" ]; then
        templates_dir="$HOME/.godot/export_templates"
    elif [ -d "$HOME/AppData/Roaming/Godot/export_templates" ]; then
        templates_dir="$HOME/AppData/Roaming/Godot/export_templates"
    fi
    
    if [ -z "$templates_dir" ]; then
        print_warning "Export templates directory not found"
        return 1
    fi
    
    if [ ! -d "$templates_dir/4.2.1.stable" ] && [ ! -d "$templates_dir/4.2.stable" ]; then
        print_warning "Godot 4.2 export templates not found"
        return 1
    fi
    
    print_status "Export templates found"
    return 0
}

# 创建调试密钥库
create_keystore() {
    if [ -f "$PROJECT_DIR/debug.keystore" ]; then
        print_status "Debug keystore already exists"
        return 0
    fi
    
    print_status "Creating debug keystore..."
    
    keytool -keyalg RSA -genkeypair \
        -alias androiddebugkey \
        -keypass android \
        -keystore "$PROJECT_DIR/debug.keystore" \
        -storepass android \
        -dname "CN=Android Debug,O=Android,C=US" \
        -validity 9999 \
        -deststoretype pkcs12
    
    print_status "Debug keystore created"
}

# 更新导出配置
update_export_config() {
    local keystore_path="$PROJECT_DIR/debug.keystore"
    
    # 确保使用正确的路径分隔符（Windows 使用反斜杠）
    if [[ "$OSTYPE" == "msys" ]] || [[ "$OSTYPE" == "cygwin" ]]; then
        keystore_path=$(echo "$keystore_path" | sed 's/\//\\\\/g')
    fi
    
    print_status "Updating export configuration..."
    
    # 使用 sed 更新密钥库配置
    if [ -f "$PROJECT_DIR/export_presets.cfg" ]; then
        sed -i "s|keystore/debug=\".*\"|keystore/debug=\"$keystore_path\"|" "$PROJECT_DIR/export_presets.cfg"
        sed -i 's/keystore\/debug_user=.*/keystore\/debug_user="androiddebugkey"/' "$PROJECT_DIR/export_presets.cfg"
        sed -i 's/keystore\/debug_password=.*/keystore\/debug_password="android"/' "$PROJECT_DIR/export_presets.cfg"
    fi
}

# 构建 APK
build_apk() {
    print_status "Building Android APK..."
    
    mkdir -p "$BUILD_DIR"
    
    local output_path="$BUILD_DIR/ai-sim-world.apk"
    
    # 执行导出
    $GODOT_CMD --path "$PROJECT_DIR" --export-release "Android" "$output_path"
    
    if [ $? -eq 0 ] && [ -f "$output_path" ]; then
        print_status "Build successful!"
        print_status "APK location: $output_path"
        ls -lh "$output_path"
        return 0
    else
        print_error "Build failed!"
        return 1
    fi
}

# 主函数
main() {
    print_status "AI Simulation World - Android Build Script"
    print_status "=========================================="
    
    # 检查依赖
    check_godot
    check_android_sdk
    
    if ! check_templates; then
        print_error ""
        print_error "Please install Godot Android export templates:"
        print_error "  1. Open Godot Editor"
        print_error "  2. Editor → Manage Export Templates"
        print_error "  3. Click 'Download and Install' for version 4.2.1"
        print_error ""
        exit 1
    fi
    
    # 创建密钥库
    create_keystore
    
    # 更新配置
    update_export_config
    
    # 构建
    if build_apk; then
        print_status ""
        print_status "=========================================="
        print_status "Build completed successfully!"
        print_status ""
        print_status "Install on device:"
        print_status "  adb install -r $BUILD_DIR/ai-sim-world.apk"
        print_status ""
        print_status "Or copy to your Android device and install"
        exit 0
    else
        print_error ""
        print_error "Build failed. Please check the error messages above."
        exit 1
    fi
}

main "$@"
