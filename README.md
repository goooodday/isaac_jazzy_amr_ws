# Isaac Jazzy AMR Workspace

ROS2 workspace for Autonomous Mobile Robot (AMR) development using Isaac Sim and Jazzy Jalopy with complete automation and robust joystick control.

## 🚀 Quick Start

### Manual Setup (Recommended)

```bash
# 1. Build workspace
colcon build --packages-select amr_controller

# 2. Source workspace
source install/setup.bash

# 3. Start Isaac Sim (separate terminal)
# Navigate to your Isaac Sim installation and run:
./isaac-sim.sh --empty --ros-ros2-bridge

# 4. Run joystick node (separate terminal)
source install/setup.bash
ros2 joy

# 5. Run AMR controller (separate terminal)
source install/setup.bash
ros2 run amr_controller amr_control_510
```

### Using Automation Scripts (Optional)

```bash
# Apply all bug fixes and enhancements
./fix_amr_controller.sh

# Launch with automation (experimental)
./launch_amr_system.sh
```

## 📋 Overview

This workspace provides a complete AMR control system with:
- **Robust joystick teleoperation** with drift prevention
- **Configurable parameters** for different controllers and robots
- **Automated system launcher** for Isaac Sim integration
- **Comprehensive error handling** and monitoring
- **Production-ready code** with proper licensing

## 🏗️ Project Structure

```
isaac_jazzy_amr_ws/
├── src/
│   └── amr_controller/              # Main AMR control package
│       ├── amr_controller/
│       │   ├── __init__.py
│       │   └── amr_control_510.py    # Enhanced control logic
│       ├── package.xml              # Complete metadata
│       ├── setup.py                 # Proper configuration
│       ├── test/                    # Unit tests
│       └── resource/                # Resources
├── build/                          # Build artifacts
├── install/                        # Installation files
├── log/                           # Build logs
├── sim_file/                       # Simulation files
├── fix_amr_controller.sh           # Automated bug fix script
└── launch_amr_system.sh           # Complete system launcher
```

## ⚙️ Features

### 🎮 Enhanced Joystick Control
- **Deadband threshold** (0.1) prevents drift when centered
- **Bounds checking** prevents crashes from malformed messages
- **Error handling** with comprehensive logging
- **Configurable axes** for different controllers
- **Automatic recovery** from disconnections

### 🔧 Configurable Parameters
| Parameter | Default | Description |
|-----------|---------|-------------|
| `deadband` | 0.1 | Joystick threshold to prevent drift |
| `linear_speed_limit` | 1.0 m/s | Maximum forward/backward speed |
| `angular_speed_limit` | 1.5 rad/s | Maximum rotation speed |
| `forward_axis` | 1 | Joystick axis for forward/backward |
| `rotation_axis` | 2 | Joystick axis for left/right rotation |

### 🤖 Automation Scripts

#### `launch_amr_system.sh` - Complete System Launcher
- **Isaac Sim** auto-launch with ROS2 bridge
- **Joystick node** auto-start and monitoring
- **AMR controller** auto-start and monitoring
- **Process recovery** when components crash
- **Clean shutdown** with Ctrl+C

#### `fix_amr_controller.sh` - Automated Bug Fixes
- **One-click** application of all improvements
- **Backup creation** before changes
- **Build validation** after fixes
- **Rollback** on failure

## 🛠️ Dependencies

- **ROS2 Jazzy** or Humble
- **Python 3.12+**
- **Isaac Sim** (tested with latest)
- **colcon build tools**
- **Compatible joystick** (Xbox, PlayStation, etc.)

## 📖 Detailed Usage

### Basic Operation
```bash
# Check joystick connection
ls /dev/input/js*

# Monitor joystick input
ros2 topic echo /joy

# Monitor velocity commands
ros2 topic echo /cmd_vel

# Adjust parameters in real-time
ros2 param set /isaac_amr_teleop deadband 0.05
ros2 param set /isaac_amr_teleop linear_speed_limit 2.0
```

### System Launcher Commands
```bash
# Launch complete system
./launch_amr_system.sh

# Check system status
./launch_amr_system.sh status

# Clean up all processes
./launch_amr_system.sh clean

# Show help
./launch_amr_system.sh help
```

### Environment Configuration
```bash
# Set Isaac Sim path (if not in default location)
export ISAAC_SIM_PATH=/path/to/isaac-sim

# Set custom scene file
export SCENE_PATH=/path/to/your_scene.usd

# Run with custom configuration
./launch_amr_system.sh
```

## 🔍 Troubleshooting

### Common Issues

#### Joystick Not Detected
```bash
# Check if joystick is connected
ls /dev/input/js*

# Check permissions
sudo chmod 666 /dev/input/js*

# Install joystick drivers if needed
sudo apt install joystick
```

#### Isaac Sim Not Starting
```bash
# Check Isaac Sim installation
ls $ISAAC_SIM_PATH/isaac-sim.sh

# Verify NVIDIA drivers
nvidia-smi

# Check display settings
echo $DISPLAY
```

#### Permission Errors
```bash
# Fix colcon permissions
sudo chown -R $USER:$USER install/ build/ log/

# Fix script permissions
chmod +x *.sh
```

### Debug Mode
```bash
# Enable verbose logging
export RCUTILS_LOGGING_SEVERITY=DEBUG

# Run with debug output
./launch_amr_system.sh

# Check node status
ros2 node list
ros2 node info /isaac_amr_teleop
```

## 🧪 Testing

### Unit Tests
```bash
# Run all tests
colcon test --packages-select amr_controller

# Check test results
colcon test-result --verbose

# Run specific test
python3 -m pytest test/
```

### Integration Tests
```bash
# Test joystick input
ros2 topic pub --once /joy sensor_msgs/msg/Joy '{axes: [0.0, 0.5, 0.0, 0.0]}'

# Verify output
ros2 topic echo /cmd_vel --once
```

## 📊 Performance Monitoring

### System Metrics
```bash
# Monitor CPU usage
htop

# Monitor ROS2 topics
ros2 topic hz /joy
ros2 topic hz /cmd_vel

# Monitor node performance
ros2 node info /isaac_amr_teleop
```

### Logging
```bash
# View controller logs
ros2 log info /isaac_amr_teleop

# Change log level
ros2 param set /isaac_amr_teleop log_level DEBUG
```

## 🔄 Version History

### v1.0.0 (Current)
- ✅ Robust joystick control with deadband
- ✅ Configurable ROS2 parameters
- ✅ Comprehensive error handling
- ✅ Automated system launcher
- ✅ Complete automation scripts
- ✅ BSD-3-Clause licensing
- ✅ English documentation

### v0.0.1 (Initial)
- ✅ Basic AMR controller
- ✅ Isaac Sim integration
- ✅ ROS2 Jazzy compatibility

## 🤝 Contributing

1. **Fork** the repository
2. **Create** a feature branch: `git checkout -b feature/amazing-feature`
3. **Make** your changes with proper testing
4. **Run** the test suite: `colcon test`
5. **Commit** with descriptive messages
6. **Push** to your fork and submit a Pull Request

### Code Style
- Follow PEP 8 for Python code
- Use English for all comments and documentation
- Include type hints where appropriate
- Add comprehensive error handling

## 📄 License

This project is licensed under the **BSD-3-Clause License** - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- **NVIDIA Isaac Sim** for simulation platform
- **Open Robotics** for ROS2 framework
- **ROS Community** for continuous inspiration

## 📞 Support

- **Issues**: [GitHub Issues](https://github.com/goooodday/isaac_jazzy_amr_ws/issues)
- **Discussions**: [GitHub Discussions](https://github.com/goooodday/isaac_jazzy_amr_ws/discussions)
- **Email**: rosbox@localhost

---

**🚀 Ready for production deployment with comprehensive automation and robust error handling!**