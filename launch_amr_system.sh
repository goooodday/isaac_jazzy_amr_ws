#!/bin/bash

# Complete AMR System Launcher
# This script launches the complete AMR system including Isaac Sim, joystick, and controller

set -e

# Configuration
ISAAC_SIM_PATH="${ISAAC_SIM_PATH:-$HOME/isaac-sim}"
WORKSPACE_PATH="/home/rosbox/isaac_jazzy_amr_ws"
CONTROLLER_NAME="amr_control_510"
SCENE_PATH="${SCENE_PATH:-$HOME/isaac_jazzy_amr_ws/assets/worlds/amr_world.usd}"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Log function
log() {
    echo -e "${BLUE}[$(date '+%H:%M:%S')] $1${NC}"
}

error() {
    echo -e "${RED}[ERROR] $1${NC}"
}

success() {
    echo -e "${GREEN}[SUCCESS] $1${NC}"
}

warning() {
    echo -e "${YELLOW}[WARNING] $1${NC}"
}

# Cleanup function
cleanup() {
    log "🧹 정리 시작..."
    
    # Kill all processes
    if [ ! -z "$ISAAC_PID" ]; then
        log "Isaac Sim 종료 중..."
        kill $ISAAC_PID 2>/dev/null || true
    fi
    
    if [ ! -z "$JOY_PID" ]; then
        log "조이스틱 노드 종료 중..."
        kill $JOY_PID 2>/dev/null || true
    fi
    
    if [ ! -z "$CONTROLLER_PID" ]; then
        log "컨트롤러 노드 종료 중..."
        kill $CONTROLLER_PID 2>/dev/null || true
    fi
    
    # Kill any remaining processes
    pkill -f "ros2 run amr_controller" 2>/dev/null || true
    pkill -f "ros2 joy" 2>/dev/null || true
    pkill -f "isaac-sim" 2>/dev/null || true
    
    success "정리 완료"
    exit 0
}

# Set up signal handlers
trap cleanup SIGINT SIGTERM

# Function to check if Isaac Sim is installed
check_isaac_sim() {
    if [ ! -d "$ISAAC_SIM_PATH" ]; then
        error "Isaac Sim을 찾을 수 없습니다: $ISAAC_SIM_PATH"
        echo "환경변수를 설정하세요: export ISAAC_SIM_PATH=/path/to/isaac-sim"
        exit 1
    fi
    
    if [ ! -f "$ISAAC_SIM_PATH/isaac-sim.sh" ]; then
        error "Isaac Sim 실행 파일을 찾을 수 없습니다: $ISAAC_SIM_PATH/isaac-sim.sh"
        exit 1
    fi
    
    success "Isaac Sim 확인 완료: $ISAAC_SIM_PATH"
}

# Function to setup ROS2 workspace
setup_workspace() {
    log "🔧 ROS2 워크스페이스 설정..."
    
    if [ ! -d "$WORKSPACE_PATH" ]; then
        error "ROS2 워크스페이스를 찾을 수 없습니다: $WORKSPACE_PATH"
        exit 1
    fi
    
    cd "$WORKSPACE_PATH"
    
    # Source ROS2
    if [ -f "/opt/ros/jazzy/setup.bash" ]; then
        source /opt/ros/jazzy/setup.bash
    elif [ -f "/opt/ros/humble/setup.bash" ]; then
        source /opt/ros/humble/setup.bash
    else
        warning "ROS2를 찾을 수 없습니다. ROS2가 설치되어 있는지 확인하세요."
    fi
    
    # Build if needed
    if [ ! -d "install/amr_controller" ]; then
        log "📦 AMR 컨트롤러 빌드 중..."
        colcon build --packages-select amr_controller
    fi
    
    # Source workspace
    source install/setup.bash
    
    success "ROS2 워크스페이스 설정 완료"
}

# Function to check joystick
check_joystick() {
    log "🎮 조이스틱 확인 중..."
    
    if ls /dev/input/js* 1> /dev/null 2>&1; then
        success "조이스틱 감지됨:"
        ls -la /dev/input/js*
        return 0
    else
        warning "조이스틱을 찾을 수 없습니다."
        warning "조이스틱을 연결하고 다시 시도하세요."
        return 1
    fi
}

# Function to launch Isaac Sim
launch_isaac_sim() {
    log "🚀 Isaac Sim 시작 중..."
    
    cd "$ISAAC_SIM_PATH"
    
    # Launch Isaac Sim with ROS2 bridge
    ./isaac-sim.sh --empty --ros-ros2-bridge &
    ISAAC_PID=$!
    
    log "Isaac Sim PID: $ISAAC_PID"
    
    # Wait for Isaac Sim to start
    log "Isaac Sim 시작 대기 중..."
    sleep 10
    
    # Check if Isaac Sim is running
    if ! kill -0 $ISAAC_PID 2>/dev/null; then
        error "Isaac Sim 시작 실패"
        return 1
    fi
    
    success "Isaac Sim 시작 완료"
}

# Function to launch joystick node
launch_joystick_node() {
    log "🎮 조이스틱 노드 시작 중..."
    
    cd "$WORKSPACE_PATH"
    source install/setup.bash
    
    # Start joystick node in background
    ros2 joy &
    JOY_PID=$!
    
    log "조이스틱 노드 PID: $JOY_PID"
    
    # Wait a bit for the node to start
    sleep 3
    
    success "조이스틱 노드 시작 완료"
}

# Function to launch AMR controller
launch_amr_controller() {
    log "🤖 AMR 컨트롤러 시작 중..."
    
    cd "$WORKSPACE_PATH"
    source install/setup.bash
    
    # Start AMR controller in background
    ros2 run amr_controller $CONTROLLER_NAME &
    CONTROLLER_PID=$!
    
    log "AMR 컨트롤러 PID: $CONTROLLER_PID"
    
    # Wait a bit for the node to start
    sleep 3
    
    success "AMR 컨트롤러 시작 완료"
}

# Function to show system status
show_status() {
    log "📊 시스템 상태:"
    echo ""
    echo "🔥 실행 중인 프로세스:"
    if [ ! -z "$ISAAC_PID" ] && kill -0 $ISAAC_PID 2>/dev/null; then
        echo "  ✅ Isaac Sim (PID: $ISAAC_PID)"
    fi
    
    if [ ! -z "$JOY_PID" ] && kill -0 $JOY_PID 2>/dev/null; then
        echo "  ✅ 조이스틱 노드 (PID: $JOY_PID)"
    fi
    
    if [ ! -z "$CONTROLLER_PID" ] && kill -0 $CONTROLLER_PID 2>/dev/null; then
        echo "  ✅ AMR 컨트롤러 (PID: $CONTROLLER_PID)"
    fi
    
    echo ""
    echo "🎮 조이스틱 토픽 확인:"
    echo "  ros2 topic echo /joy"
    
    echo ""
    echo "🚀 컨트롤러 토픽 확인:"
    echo "  ros2 topic echo /cmd_vel"
    
    echo ""
    echo "⚙️  매개변수 조정:"
    echo "  ros2 param set /isaac_amr_teleop deadband 0.05"
    echo "  ros2 param set /isaac_amr_teleop linear_speed_limit 2.0"
    echo ""
}

# Function to monitor and keep running
monitor_system() {
    log "👀 시스템 모니터링 시작 (Ctrl+C로 종료)"
    
    while true; do
        sleep 5
        
        # Check if processes are still running
        if [ ! -z "$ISAAC_PID" ] && ! kill -0 $ISAAC_PID 2>/dev/null; then
            error "Isaac Sim이 종료되었습니다."
            break
        fi
        
        if [ ! -z "$JOY_PID" ] && ! kill -0 $JOY_PID 2>/dev/null; then
            warning "조이스틱 노드가 종료되었습니다. 재시작합니다..."
            launch_joystick_node
        fi
        
        if [ ! -z "$CONTROLLER_PID" ] && ! kill -0 $CONTROLLER_PID 2>/dev/null; then
            warning "AMR 컨트롤러가 종료되었습니다. 재시작합니다..."
            launch_amr_controller
        fi
    done
}

# Main execution
main() {
    echo "🤖 AMR 전체 시스템 실행기"
    echo "=========================="
    echo ""
    
    # Check prerequisites
    check_isaac_sim
    setup_workspace
    
    # Check joystick (optional)
    if ! check_joystick; then
        read -p "조이스틱 없이 계속하시겠습니까? (y/N): " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            exit 1
        fi
    fi
    
    echo ""
    log "🚀 모든 시스템 시작..."
    echo ""
    
    # Launch all components
    launch_isaac_sim
    launch_joystick_node
    launch_amr_controller
    
    # Show status
    show_status
    
    # Monitor system
    monitor_system
}

# Handle command line arguments
case "${1:-}" in
    "clean")
        log "🧹 정리 모드"
        cleanup
        ;;
    "status")
        log "📊 상태 확인 모드"
        setup_workspace
        show_status
        ;;
    "help"|"-h"|"--help")
        echo "AMR 전체 시스템 실행기"
        echo ""
        echo "사용법:"
        echo "  $0          - 전체 시스템 실행"
        echo "  $0 clean    - 모든 프로세스 정리"
        echo "  $0 status   - 시스템 상태 확인"
        echo "  $0 help     - 도움말"
        echo ""
        echo "환경변수:"
        echo "  ISAAC_SIM_PATH - Isaac Sim 설치 경로 (기본: ~/isaac-sim)"
        echo "  SCENE_PATH     - 씬 파일 경로"
        echo ""
        echo "예시:"
        echo "  export ISAAC_SIM_PATH=/opt/nvidia/isaac-sim"
        echo "  $0"
        ;;
    *)
        main
        ;;
esac