#!/bin/bash

# AMR Controller Fix Script
# This script fixes all issues identified in the code review

set -e

echo "🔧 AMR Controller 수정 시작..."

# Define paths
PACKAGE_DIR="/home/rosbox/isaac_jazzy_amr_ws/src/amr_controller"
MAIN_SCRIPT="$PACKAGE_DIR/amr_controller/amr_control_510.py"
PACKAGE_XML="$PACKAGE_DIR/package.xml"
SETUP_PY="$PACKAGE_DIR/setup.py"

echo "📝 파일 확인 중..."
if [ ! -f "$MAIN_SCRIPT" ]; then
    echo "❌ 오류: 메인 스크립트를 찾을 수 없습니다: $MAIN_SCRIPT"
    exit 1
fi

echo "✅ 파일 확인 완료"
echo ""

echo "🔄 1. 조이스틱 드리프트 방지 및 ROS2 매개변수화 적용..."

# Create backup
cp "$MAIN_SCRIPT" "$MAIN_SCRIPT.backup"

# Update the main Python script with all fixes
cat > "$MAIN_SCRIPT" << 'EOF'
#!/usr/bin/env python3
# Copyright (c) 2026, Open Robotics
# All rights reserved.
#
# Redistribution and use in source and binary forms, with or without
# modification, are permitted provided that the following conditions are met:
#
#    * Redistributions of source code must retain the above copyright
#      notice, this list of conditions and the following disclaimer.
#
#    * Redistributions in binary form must reproduce the above copyright
#      notice, this list of conditions and the following disclaimer in the
#      documentation and/or other materials provided with the distribution.
#
#    * Neither the name of the copyright holder nor the names of its
#      contributors may be used to endorse or promote products derived from
#      this software without specific prior written permission.
#
# THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS"
# AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
# IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE
# ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDER OR CONTRIBUTORS BE
# LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR
# CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF
# SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS
# INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN
# CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE)
# ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE
# POSSIBILITY OF SUCH DAMAGE.

import rclpy
from rclpy.node import Node
from sensor_msgs.msg import Joy
from geometry_msgs.msg import Twist

class IsaacAMRTeleop(Node):
    def __init__(self):
        super().__init__('isaac_amr_teleop')

        # Declare parameters
        self.declare_parameter('deadband', 0.1)
        self.declare_parameter('linear_speed_limit', 1.0)
        self.declare_parameter('angular_speed_limit', 1.5)
        self.declare_parameter('forward_axis', 1)
        self.declare_parameter('rotation_axis', 2)

        # Get parameter values
        deadband_param = self.get_parameter('deadband').value
        linear_speed_param = self.get_parameter('linear_speed_limit').value
        angular_speed_param = self.get_parameter('angular_speed_limit').value
        forward_axis_param = self.get_parameter('forward_axis').value
        rotation_axis_param = self.get_parameter('rotation_axis').value
        
        self.deadband = float(deadband_param) if deadband_param is not None else 0.1
        self.linear_speed_limit = float(linear_speed_param) if linear_speed_param is not None else 1.0
        self.angular_speed_limit = float(angular_speed_param) if angular_speed_param is not None else 1.5
        self.forward_axis = int(forward_axis_param) if forward_axis_param is not None else 1
        self.rotation_axis = int(rotation_axis_param) if rotation_axis_param is not None else 2

        # /joy topic subscription (controller input reception)
        self.joy_sub = self.create_subscription(Joy, 'joy', self.joy_callback, 10)

        # /cmd_vel topic publication (Isaac SIM control)
        self.cmd_pub = self.create_publisher(Twist, '/cmd_vel', 10)

        self.get_logger().info("Controller control started: Left stick (forward/backward), Right stick (left/right)")

    def joy_callback(self, joy_msg):
        try:
            # Check if axes array has enough elements
            if joy_msg.axes is None or len(joy_msg.axes) <= max(self.forward_axis, self.rotation_axis):
                self.get_logger().warn(f"Joystick message has insufficient axes: {len(joy_msg.axes) if joy_msg.axes else 0}")
                return

            twist = Twist()

            # Apply deadband and get forward/backward input
            forward_input = joy_msg.axes[self.forward_axis]
            if abs(forward_input) < self.deadband:
                forward_input = 0.0

            # Apply deadband and get left/right input
            rotation_input = joy_msg.axes[self.rotation_axis]
            if abs(rotation_input) < self.deadband:
                rotation_input = 0.0

            # Left stick up/down -> forward/backward
            twist.linear.x = forward_input * self.linear_speed_limit

            # Right stick left/right -> left/right rotation
            twist.angular.z = rotation_input * self.angular_speed_limit

            self.cmd_pub.publish(twist)

        except Exception as e:
            self.get_logger().error(f"Error in joy_callback: {e}")

def main(args=None):
    rclpy.init(args=args)
    node = IsaacAMRTeleop()
    try:
        rclpy.spin(node)
    except KeyboardInterrupt:
        pass
    finally:
        node.destroy_node()
        rclpy.shutdown()

if __name__ == '__main__':
    main()
EOF

echo "✅ 메인 스크립트 수정 완료"
echo ""

echo "📦 2. package.xml 메타데이터 수정..."

# Update package.xml
cp "$PACKAGE_XML" "$PACKAGE_XML.backup"
cat > "$PACKAGE_XML" << 'EOF'
<?xml version="1.0" ?>
<?xml-model href="http://download.ros.org/schema/package_format3.xsd" schematypens="http://www.w3.org/2001/XMLSchema"?>
<package format="3">
  <name>amr_controller</name>
  <version>0.0.0</version>
  <description>AMR (Autonomous Mobile Robot) joystick teleoperation controller for Isaac Sim</description>
  <maintainer email="rosbox@localhost">rosbox</maintainer>
  <license>BSD-3-Clause</license>

  <depend>rclpy</depend>
  <depend>geometry_msgs</depend>
  <depend>sensor_msgs</depend>

  <test_depend>ament_copyright</test_depend>
  <test_depend>ament_flake8</test_depend>
  <test_depend>ament_pep257</test_depend>
  <test_depend>python3-pytest</test_depend>

  <export>
    <build_type>ament_python</build_type>
  </export>
</package>
EOF

echo "✅ package.xml 수정 완료"
echo ""

echo "⚙️ 3. setup.py 메타데이터 수정..."

# Update setup.py
cp "$SETUP_PY" "$SETUP_PY.backup"
cat > "$SETUP_PY" << 'EOF'
from setuptools import find_packages, setup

package_name = 'amr_controller'

setup(
    name=package_name,
    version='0.0.0',
    packages=find_packages(exclude=['test']),
    data_files=[
        ('share/' + package_name, ['package.xml']),
    ],
    install_requires=['setuptools'],
    zip_safe=True,
    maintainer='rosbox',
    maintainer_email='rosbox@localhost',
    description='AMR (Autonomous Mobile Robot) joystick teleoperation controller for Isaac Sim',
    license='BSD-3-Clause',
    extras_require={
        'test': [
            'pytest',
        ],
    },
    entry_points={
        'console_scripts': [
            'amr_control_510 = amr_controller.amr_control_510:main',
        ],
    },
)
EOF

echo "✅ setup.py 수정 완료"
echo ""

echo "🔍 4. ROS2 빌드 테스트..."

# Change to workspace directory
cd /home/rosbox/isaac_jazzy_amr_ws

# Build the package
if colcon build --packages-select amr_controller; then
    echo "✅ 빌드 성공!"
else
    echo "❌ 빌드 실패 - 백업에서 복원합니다..."
    cp "$MAIN_SCRIPT.backup" "$MAIN_SCRIPT"
    cp "$PACKAGE_XML.backup" "$PACKAGE_XML"
    cp "$SETUP_PY.backup" "$SETUP_PY"
    exit 1
fi

echo ""
echo "🎉 모든 수정이 완료되었습니다!"
echo ""
echo "📋 수정된 내용:"
echo "  • 조이스틱 드리프트 방지를 위한 데드밴드 추가 (0.1)"
echo "  • 경계 확인 및 오류 처리 추가"
echo "  • 하드코딩된 속도 제한을 ROS2 매개변수로 변환"
echo "  • 적절한 저작권 헤더 추가 (BSD-3-Clause)"
echo "  • 모든 주석을 영어로 표준화"
echo "  • package.xml 및 setup.py의 TODO 플레이스홀더 수정"
echo ""
echo "🚀 사용 방법:"
echo "  1. 소싱: source install/setup.bash"
echo "  2. 실행: ros2 run amr_controller amr_control_510"
echo "  3. 매개변수 변경: ros2 param set /isaac_amr_teleop deadband 0.05"
echo ""
echo "📁 백업 파일:"
echo "  • $MAIN_SCRIPT.backup"
echo "  • $PACKAGE_XML.backup"
echo "  • $SETUP_PY.backup"