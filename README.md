# Isaac Jazzy AMR Workspace

ROS2 workspace for Autonomous Mobile Robot (AMR) development using Isaac Sim and Jazzy Jalopy.

## Overview

This workspace contains AMR control packages for autonomous navigation and robot control systems.

## Structure

```
isaac_jazzy_amr_ws/
├── src/
│   └── amr_controller/          # Main AMR control package
│       ├── amr_controller/
│       │   ├── __init__.py
│       │   └── amr_control_510.py    # Main control logic
│       ├── package.xml
│       ├── setup.py
│       ├── setup.cfg
│       ├── resource/
│       └── test/                     # Unit tests
├── build/                     # Build artifacts (ignored by git)
├── install/                   # Installation files (ignored by git)
├── log/                      # Build logs (ignored by git)
└── sim_file/                 # Simulation files
```

## Dependencies

- ROS2 Jazzy
- Python 3.12
- Isaac Sim
- colcon build tools

## Build Instructions

```bash
# Build the workspace
colcon build --symlink-install 

# Source the workspace
source install/setup.bash
```

## Usage

```bash
# Run the AMR controller
ros2 run amr_controller amr_control_510
```

## Features

- Autonomous mobile robot control
- Integration with Isaac Sim for simulation
- ROS2 Jazzy compatibility
- Unit testing framework

## License

[Add your license here]

## Contributing

1. Fork this repository
2. Create a feature branch
3. Make your changes
4. Run tests
5. Submit a pull request
