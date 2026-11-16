#!/bin/bash
# Usage : bash replayBag.sh scan_static   (bag dans ~/slam ; Ctrl+C arrête tout)
BAG=${1:-scan_static}
SIM="--ros-args -p use_sim_time:=true"
trap 'kill $(jobs -p) 2>/dev/null' EXIT

ros2 run cartographer_ros cartographer_node -configuration_directory $HOME/slam -configuration_basename lidar_2d.lua $SIM &
ros2 run cartographer_ros cartographer_occupancy_grid_node -resolution 0.05 -publish_period_sec 1.0 $SIM &
LIBGL_ALWAYS_SOFTWARE=1 rviz2 $SIM &
sleep 5
cd $HOME/slam && ros2 bag play "$BAG" --clock
echo "Bag terminé. Ctrl+C pour fermer Cartographer et RViz."
wait
