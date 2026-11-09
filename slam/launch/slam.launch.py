import os
from launch import LaunchDescription
from launch.actions import DeclareLaunchArgument
from launch.substitutions import LaunchConfiguration
from launch_ros.actions import Node

CONFIG = os.path.join(os.path.dirname(os.path.realpath(__file__)), '..', 'config')


def generate_launch_description():
    sim = {'use_sim_time': LaunchConfiguration('use_sim_time')}
    return LaunchDescription([
        DeclareLaunchArgument('use_sim_time', default_value='false'),
        Node(package='cartographer_ros', executable='cartographer_node',
             parameters=[sim],
             arguments=['-configuration_directory', CONFIG,
                        '-configuration_basename', 'lidar_2d.lua']),
        Node(package='cartographer_ros', executable='cartographer_occupancy_grid_node',
             parameters=[sim],
             arguments=['-resolution', '0.05', '-publish_period_sec', '1.0']),
        Node(package='rviz2', executable='rviz2',
             parameters=[sim],
             arguments=['-d', os.path.join(CONFIG, 'slam.rviz')],
             additional_env={'LIBGL_ALWAYS_SOFTWARE': '1'}),  # utile dans la VM
    ])
