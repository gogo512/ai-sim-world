#!/bin/bash

# AI Simulation World - 构建脚本
# 用于构建各个平台的可执行文件

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
GODOT_CMD="godot"
BUILD_DIR="$PROJECT_DIR/builds"

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# 检查Godot是否安装
check_godot() {
    if ! command -v $GODOT_CMD &> /dev/null; then
        print_error "Godot not found. Please install Godot 4.2+ and add it to PATH."
        exit 1
    fi
    
    print_status "Godot found: $($GODOT_CMD --version)"
}

# 创建构建目录
setup_build_dir() {
    mkdir -p "$BUILD_DIR"
    print_status "Build directory: $BUILD_DIR"
}

# 构建Linux版本
build_linux() {
    print_status "Building Linux version..."
    
    local output_name="ai-sim-world-linux"
    local output_path="$BUILD_DIR/linux/$output_name"
    
    mkdir -p "$BUILD_DIR/linux"
    
    $GODOT_CMD --path "$PROJECT_DIR" --export-release "Linux" "$output_path" --headless
    
    if [ $? -eq 0 ]; then
        print_status "Linux build successful: $output_path"
        chmod +x "$output_path"
    else
        print_error "Linux build failed"
    fi
}

# 构建Windows版本
build_windows() {
    print_status "Building Windows version..."
    
    local output_name="ai-sim-world-windows.exe"
    local output_path="$BUILD_DIR/windows/$output_name"
    
    mkdir -p "$BUILD_DIR/windows"
    
    $GODOT_CMD --path "$PROJECT_DIR" --export-release "Windows" "$output_path" --headless
    
    if [ $? -eq 0 ]; then
        print_status "Windows build successful: $output_path"
    else
        print_error "Windows build failed"
    fi
}

# 构建Android版本
build_android() {
    print_status "Building Android version..."
    
    # 检查Android导出模板
    if [ ! -d "$HOME/.local/share/godot/export_templates" ]; then
        print_warning "Android export templates not found. Please install them through Godot Editor."
        print_warning "Editor -> Manage Export Templates -> Download and Install"
        return 1
    fi
    
    local output_name="ai-sim-world-android.apk"
    local output_path="$BUILD_DIR/android/$output_name"
    
    mkdir -p "$BUILD_DIR/android"
    
    $GODOT_CMD --path "$PROJECT_DIR" --export-release "Android" "$output_path" --headless
    
    if [ $? -eq 0 ]; then
        print_status "Android build successful: $output_path"
    else
        print_error "Android build failed"
        print_warning "Make sure you have:"
        print_warning "  1. Android SDK installed"
        print_warning "  2. Debug keystore configured in export settings"
        print_warning "  3. Android export templates installed"
    fi
}

# 构建Web版本
build_web() {
    print_status "Building Web version..."
    
    local output_dir="$BUILD_DIR/web"
    
    mkdir -p "$output_dir"
    
    $GODOT_CMD --path "$PROJECT_DIR" --export-release "Web" "$output_dir/index.html" --headless
    
    if [ $? -eq 0 ]; then
        print_status "Web build successful: $output_dir/"
    else
        print_error "Web build failed"
    fi
}

# 打包发布版本
package_release() {
    local version=$1
    local release_dir="$BUILD_DIR/release-$version"
    
    print_status "Packaging release v$version..."
    
    mkdir -p "$release_dir"
    
    # 复制各平台构建
    cp -r "$BUILD_DIR/linux" "$release_dir/" 2>/dev/null || true
    cp -r "$BUILD_DIR/windows" "$release_dir/" 2>/dev/null || true
    cp -r "$BUILD_DIR/android" "$release_dir/" 2>/dev/null || true
    cp -r "$BUILD_DIR/web" "$release_dir/" 2>/dev/null || true
    
    # 创建README
    cat > "$release_dir/README.txt" << EOF
AI Simulation World v$version
==============================

3D Game with LLM-powered NPCs and Multi-perspective Recording

Platforms:
- Linux: Run ./linux/ai-sim-world-linux
- Windows: Run ./windows/ai-sim-world-windows.exe
- Android: Install ./android/ai-sim-world-android.apk
- Web: Serve ./web/ directory with a web server

Requirements:
- OpenAI API key for NPC intelligence (set OPENAI_API_KEY environment variable)
- Or configure local LLM in project settings

Controls:
- WASD: Move
- Mouse: Look (hold Right Click)
- Q/E: Up/Down
- F5: Screenshot
- F6: Toggle Recording

For more info: https://github.com/yourusername/ai-sim-world
EOF

    # 创建zip包
    cd "$BUILD_DIR"
    zip -r "ai-sim-world-v$version.zip" "release-$version/"
    
    print_status "Release packaged: $BUILD_DIR/ai-sim-world-v$version.zip"
}

# 显示帮助
show_help() {
    echo "AI Simulation World - Build Script"
    echo ""
    echo "Usage: $0 [command]"
    echo ""
    echo "Commands:"
    echo "  all          Build all platforms"
    echo "  linux        Build Linux version"
    echo "  windows      Build Windows version"
    echo "  android      Build Android version"
    echo "  web          Build Web version"
    echo "  release      Package a release (requires version argument)"
    echo "  clean        Clean build directory"
    echo "  help         Show this help"
    echo ""
    echo "Examples:"
    echo "  $0 all                    # Build all platforms"
    echo "  $0 linux                  # Build only Linux"
    echo "  $0 release 1.0.0          # Package release v1.0.0"
}

# 清理构建目录
clean_build() {
    print_status "Cleaning build directory..."
    rm -rf "$BUILD_DIR"
    print_status "Build directory cleaned"
}

# 主函数
main() {
    local command=$1
    
    check_godot
    setup_build_dir
    
    case $command in
        all)
            build_linux
            build_windows
            build_android
            build_web
            ;;
        linux)
            build_linux
            ;;
        windows)
            build_windows
            ;;
        android)
            build_android
            ;;
        web)
            build_web
            ;;
        release)
            if [ -z "$2" ]; then
                print_error "Version argument required (e.g., $0 release 1.0.0)"
                exit 1
            fi
            package_release "$2"
            ;;
        clean)
            clean_build
            ;;
        help|--help|-h)
            show_help
            ;;
        *)
            print_error "Unknown command: $command"
            show_help
            exit 1
            ;;
    esac
}

main "$@"
