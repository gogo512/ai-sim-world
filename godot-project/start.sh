#!/bin/bash

# AI Simulation World - 快速启动脚本

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
GODOT_CMD="godot"

# 颜色输出
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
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

# 检查Godot
check_godot() {
    if ! command -v $GODOT_CMD &> /dev/null; then
        print_error "Godot not found!"
        print_error "Please install Godot 4.2+ from https://godotengine.org/"
        exit 1
    fi
}

# 检查API Key
check_api_key() {
    if [ -z "$OPENAI_API_KEY" ]; then
        print_warning "OPENAI_API_KEY not set"
        print_warning "NPCs will use fallback behavior (no LLM intelligence)"
        print_warning ""
        print_warning "To enable AI NPCs, set your API key:"
        print_warning "  export OPENAI_API_KEY='your-key-here'"
        echo ""
        read -p "Continue without AI? (y/n) " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            exit 1
        fi
    else
        print_status "OpenAI API Key configured"
    fi
}

# 显示菜单
show_menu() {
    clear
    echo "======================================"
    echo "  AI Simulation World"
    echo "  LLM-Powered NPC Simulation"
    echo "======================================"
    echo ""
    echo "  [1] Run in Editor (development)"
    echo "  [2] Run exported project"
    echo "  [3] Build for current platform"
    echo "  [4] Build for Android"
    echo "  [5] Build for all platforms"
    echo "  [6] Run tests"
    echo "  [7] View documentation"
    echo "  [8] Clean build files"
    echo "  [0] Exit"
    echo ""
    echo "======================================"
}

# 运行编辑器
run_editor() {
    print_status "Starting Godot Editor..."
    $GODOT_CMD --path "$PROJECT_DIR" &
}

# 运行项目
run_project() {
    print_status "Running project..."
    $GODOT_CMD --path "$PROJECT_DIR" --main-pack "$PROJECT_DIR/export_presets.cfg" 2>/dev/null || \
    $GODOT_CMD --path "$PROJECT_DIR" scenes/main_world.tscn
}

# 构建当前平台
build_current() {
    print_status "Building for current platform..."
    "$PROJECT_DIR/build.sh" linux
}

# 构建Android
build_android() {
    print_status "Building for Android..."
    "$PROJECT_DIR/build.sh" android
}

# 构建所有平台
build_all() {
    print_status "Building for all platforms..."
    "$PROJECT_DIR/build.sh" all
}

# 运行测试
run_tests() {
    print_status "Running tests..."
    $GODOT_CMD --path "$PROJECT_DIR" --headless --script src/tests/run_tests.gd
}

# 查看文档
view_docs() {
    if command -v xdg-open &> /dev/null; then
        xdg-open "$PROJECT_DIR/README.md"
    elif command -v open &> /dev/null; then
        open "$PROJECT_DIR/README.md"
    else
        cat "$PROJECT_DIR/README.md" | less
    fi
}

# 清理构建
clean_build() {
    print_status "Cleaning build files..."
    "$PROJECT_DIR/build.sh" clean
}

# 主菜单循环
main_menu() {
    check_godot
    check_api_key
    
    while true; do
        show_menu
        read -p "Select option: " choice
        
        case $choice in
            1) run_editor; break ;;
            2) run_project; break ;;
            3) build_current ;;
            4) build_android ;;
            5) build_all ;;
            6) run_tests ;;
            7) view_docs ;;
            8) clean_build ;;
            0) exit 0 ;;
            *) print_error "Invalid option" ;;
        esac
        
        echo
        read -p "Press Enter to continue..."
    done
}

# 命令行模式
if [ $# -gt 0 ]; then
    case $1 in
        editor)
            check_godot
            run_editor
            ;;
        run)
            check_godot
            check_api_key
            run_project
            ;;
        build)
            check_godot
            build_current
            ;;
        android)
            check_godot
            build_android
            ;;
        test)
            check_godot
            run_tests
            ;;
        *)
            echo "Usage: $0 [editor|run|build|android|test]"
            exit 1
            ;;
    esac
else
    # 交互式菜单
    main_menu
fi
