cd /media/share/Projet-polytech-Turlebot-3/slam
ros2 run nav2_map_server map_saver_cli -f /media/share/Projet-polytech-Turlebot-3/slam/maps/polytech_01
ros2 service call /finish_trajectory cartographer_ros_msgs/srv/FinishTrajectory "{trajectory_id: 0}"
ros2 service call /write_state cartographer_ros_msgs/srv/WriteState "{filename: '/media/share/Projet-polytech-Turlebot-3/slam/maps/polytech_01.pbstream', include_unfinished_submaps: true}"
ls -l maps
