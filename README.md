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

## Évolution future

Priorité : Nav2 d'abord (rendu le 25 janvier 2027). La suite est en bonus, à comparer à Nav2 dans le même couloir.

1. **Évitement réactif.** Un nœud lit `/scan` et publie `/cmd_vel` : s'il y a un obstacle devant, le robot tourne vers le côté le plus libre. Léger, il tourne sur la Pi 4.
2. **Vraie IA.** Un petit réseau de neurones appris par imitation : entrée les 360 points du lidar, sortie `/cmd_vel`.
   - Entraînement sur le Mac, à partir de bags enregistrés en teleop qui contiennent `/cmd_vel`. Les bags actuels (`polytech_robot2`, `polytech_robot3`) n'ont que `/scan`, `/odom`, `/tf`, `/tf_static` : il faut en enregistrer de nouveaux.
   - Inférence sur la Pi en ONNX ou TFLite.
   - Apprentissage par renforcement écarté : pas de simulateur (Gazebo sauté).

## Deadline

Report (5 pages), code and demo video due on 25 January 2027.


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

## info 
bags/robot_polytech3 - batB etage1
bags/robot_polytech4 - batB etage2
bags/robot_polytech5 - batA etage1
