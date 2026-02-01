# AMR (Autonomous Mobile Robot) Joystick Teleoperation Controller

A ROS 2 joystick teleoperation controller package designed for controlling autonomous mobile robots in Isaac Sim. This package converts joystick input into velocity commands for robot navigation.

## Features

- **Joystick Control**: Converts joystick input to `/cmd_vel` commands
- **Configurable Parameters**: Adjustable deadband, speed limits, and axis mappings
- **ROS 2 Compatible**: Built with `rclpy` for Jazzy distribution
- **Error Handling**: Robust error handling and logging

## Components

### Core Node: `IsaacAMRTeleop`
- **Subscribes to**: `/joy` (sensor_msgs/Joy)
- **Publishes to**: `/cmd_vel` (geometry_msgs/Twist)
- **Function**: Maps joystick axes to robot motion

### Control Mapping
- **Left Stick**: Forward/Backward motion
- **Right Stick**: Left/Right rotation
- **Deadband**: Configurable threshold to prevent drift

## Installation

```bash
# Clone this repository into your ROS 2 workspace
cd ~/ros2_ws/src
git clone <repository_url>

# Build the package
cd ~/ros2_ws
colcon build --packages-select amr_controller

# Source the workspace
source install/setup.bash
```

## Usage

### Basic Usage
```bash
# Run the teleoperation controller
ros2 run amr_controller amr_control_510
```

### With Parameters
```bash
# Launch with custom parameters
ros2 run amr_controller amr_control_510 --ros-args -p deadband:=0.2 -p linear_speed_limit:=2.0
```

### Available Parameters
- `deadband`: Threshold below which joystick input is ignored (default: 0.1)
- `linear_speed_limit`: Maximum forward/backward speed (default: 1.0 m/s)
- `angular_speed_limit`: Maximum rotation speed (default: 1.5 rad/s)
- `forward_axis`: Joystick axis for forward/backward (default: 1)
- `rotation_axis`: Joystick axis for rotation (default: 2)

## Dependencies

- `rclpy`: ROS 2 Python client library
- `geometry_msgs`: ROS 2 geometry message types
- `sensor_msgs`: ROS 2 sensor message types

## Isaac Sim Setup and Usage

### Prerequisites
- Isaac Sim 2024.x or later
- ROS 2 Jazzy installed
- NVIDIA GPU with appropriate drivers

### Isaac Sim Installation
1. Install Isaac Sim from NVIDIA:
```bash
# Download Isaac Sim (requires NVIDIA account)
# Extract to /opt/nvidia/isaac_sim or preferred location
```

### Running Isaac Sim with ROS 2 Bridge

#### Method 1: Using Isaac Sim GUI
```bash
# Launch Isaac Sim
cd /opt/nvidia/isaac_sim
./python.sh isaac-sim.sh

# In Isaac Sim, navigate to:
# Extensions → ROS Bridge → Enable
```

#### Method 2: Headless Mode
```bash
# Launch Isaac Sim headless with ROS bridge
cd /opt/nvidia/isaac_sim
./python.sh scripts/ros2_bridge.py --headless
```

### Loading Robot Files in Isaac Sim

#### Loading a Robot Model
```python
# In Isaac Sim Python console or script
from omni.isaac.core import World
from omni.isaac.core.robots import Robot

# Create world
world = World()

# Load robot (example with Clearpath Jackal)
robot = world.scene.add(
    Robot(
        prim_path="/World/jackal",
        robot_description_path="/path/to/robot_description",  # ROS robot_description
        name="jackal"
    )
)
```

#### Loading from URDF/XACRO
```python
from omni.isaac.core import World
from omni.isaac.core.utils import nucleus

# Load URDF from file
urdf_path = "/path/to/robot.urdf"
robot = world.scene.add(
    Robot(
        prim_path="/World/my_robot",
        usd_path=None,  # Let Isaac Sim generate USD from URDF
        robot_description_path=urdf_path,
        name="my_robot"
    )
)
```

### Complete Workflow Example

#### Step 1: Start ROS 2 Components
```bash
# Terminal 1: Source ROS 2 and start core
source /opt/ros/jazzy/setup.bash
ros2 run joy joy_node

# Terminal 2: Start AMR controller
source ~/ros2_ws/install/setup.bash
ros2 run amr_controller amr_control_510

# Terminal 3: Start ROS 2 bridge monitoring
ros2 topic echo /cmd_vel
```

#### Step 2: Start Isaac Sim with ROS Bridge
```bash
# Terminal 4: Start Isaac Sim with ROS bridge
cd /opt/nvidia/isaac_sim
./python.sh scripts/ros2_bridge.py
```

#### Step 3: Configure Robot in Isaac Sim
```python
# In Isaac Sim Python console:
import carb
from omni.isaac.core import World
from omni.isaac.core.robots import Robot
from omni.isaac.core.utils.nucleus import get_assets_root_path

# Create world
world = World()

# Add a differential drive robot (example)
robot = world.scene.add(
    Robot(
        prim_path="/World/diff_robot",
        robot_description_path="",  # Can load from ROS param /robot_description
        name="diff_robot"
    )
)

# Enable ROS 2 communication
from omni.isaac.ros2_bridge import ROS2Bridge
ros_bridge = ROS2Bridge()

# The robot should now respond to /cmd_vel commands
```

#### Step 4: Test Control
- Move joystick axes to send velocity commands
- Monitor `/cmd_vel` topic in ROS 2 terminal
- Observe robot movement in Isaac Sim

### Troubleshooting

#### Common Issues
1. **ROS Bridge Connection**: Ensure ROS bridge is enabled in Isaac Sim
2. **Topic Mismatch**: Verify `/cmd_vel` topic is being published and received
3. **Robot Configuration**: Check robot is properly configured with differential drive
4. **Simulation Step**: Ensure simulation is running (`world.simulate()`)

#### Verification Commands
```bash
# Check ROS 2 topics
ros2 topic list | grep cmd_vel

# Monitor velocity commands
ros2 topic echo /cmd_vel

# Check ROS bridge status in Isaac Sim
# View: Extensions → ROS Bridge → Status
```

## Launch Setup

For complete teleoperation:

```bash
# Terminal 1: Start ROS core and joystick
source /opt/ros/jazzy/setup.bash
ros2 run joy joy_node

# Terminal 2: Start this controller
source ~/ros2_ws/install/setup.bash
ros2 run amr_controller amr_control_510

# Terminal 3: Start Isaac Sim with ROS bridge
cd /opt/nvidia/isaac_sim
./python.sh scripts/ros2_bridge.py
```

## License

BSD-3-Clause License

## Maintainer

- rosbox@localhost

## ROS 2 Compatibility

This package is compatible with ROS 2 Jazzy distribution and follows modern ROS 2 Python package conventions.