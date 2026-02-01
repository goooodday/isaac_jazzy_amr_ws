#!/usr/bin/env python3
import rclpy
from rclpy.node import Node
from sensor_msgs.msg import Joy
from geometry_msgs.msg import Twist

class IsaacAMRTeleop(Node):
    def __init__(self):
        super().__init__('isaac_amr_teleop')

        # /joy 토픽 구독 (프로콘 입력 수신)
        self.joy_sub = self.create_subscription(Joy, 'joy', self.joy_callback, 10)

        # /cmd_vel 토픽 발행 (아이작 심 제어)
        self.cmd_pub = self.create_publisher(Twist, '/cmd_vel', 10)

        self.get_logger().info("프로콘 제어 시작: 왼쪽(전후), 오른쪽(좌우)")

    def joy_callback(self, joy_msg):
        twist = Twist()

        # 속도 민감도 설정 (필요에 따라 조절)
        linear_speed_limit = 1.0   # 최대 전진 속도 (m/s)
        angular_speed_limit = 1.5  # 최대 회전 속도 (rad/s)

        # 왼쪽 스틱 상/하 (axes[1]) -> 전진/후진
        twist.linear.x = joy_msg.axes[1] * linear_speed_limit

        # 오른쪽 스틱 좌/우 (axes[3]) -> 좌우 회전
        # 만약 오른쪽 스틱이 반응 없으면 axes[2]로 바꿔보세요.
        twist.angular.z = joy_msg.axes[2] * angular_speed_limit

        self.cmd_pub.publish(twist)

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
