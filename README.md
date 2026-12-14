# Indoor real-time navigation for a Turtlebot3

Final year project, Embedded Systems Minor, Polytech Nice Sophia (GSE5, 2026-2027).

## Description

A real-time indoor navigation system for a Turtlebot3 Burger running ROS2 Humble on Ubuntu 22.04.
A lidar-based SLAM (Cartographer) builds a map of the Polytech buildings, then the robot navigates autonomously inside that map.

## Architecture

```
Turtlebot3 (Raspberry Pi 4)                 Remote PC (Ubuntu / ROS2)
  lidar + motors        --- /scan, /odom -->  Cartographer, RViz
  (publishes only)      <--- /cmd_vel ------  teleop, Nav2
                              Wi-Fi (ROS2 topics)
```

The robot only publishes sensor data and executes motion commands. All heavy computation runs on the PC.

## Milestones

1. Lidar and map on the PC (ROS2, RPLidar, Cartographer, first map of Polytech)
2. SLAM on the Turtlebot3 (Gazebo simulation, Raspberry Pi 4 setup, Wi-Fi link, SLAM in RViz, teleoperation, final map)
3. Autonomous navigation on the saved map, final demo and report

## Quick start (simulation)

```bash
export TURTLEBOT3_MODEL=burger
ros2 launch turtlebot3_gazebo turtlebot3_world.launch.py
ros2 launch turtlebot3_cartographer cartographer.launch.py use_sim_time:=True
ros2 run turtlebot3_teleop teleop_keyboard
ros2 run nav2_map_server map_saver_cli -f ~/sim_map
```

## Deadline

Report (5 pages), code and demo video due on 25 January 2027.

## Logs Raspberry Pi 4

//ssh guda@172.20.10.3



### pour le rappot 

enregistrement de l'écran pour vidéo du robot qui avance pour faire la démo 
et pour le rapport : 
* 5 à 7 pages 
* décrire la partie technique du projet (software, partie logicielle). 
* décrire la partie hardware (lidar, la carte, batterie) 
* une partie sur le slam (rviz)
* Analyse du fonctionnement du robot (conditions de tests et points à améliorer)


le renre sous la forme d'un projet github. dépot git avant 25 janvier. 

Une soutenance le 25 janvier avec au moins 10 min de présentation par binôme. quelques slides 
Le dépôt git avant cette date. 