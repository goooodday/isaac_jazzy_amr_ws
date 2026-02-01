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
