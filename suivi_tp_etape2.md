# Suivi TP — Étape 2 : SLAM sur TurtleBot3 (Raspberry Pi 4)

**Étape actuelle : 2.2 — Préparer la SD (Ubuntu déjà flashé) ; en attente d'un Raspberry Pi**
**Prochaine action : préconfigurer Wi-Fi + SSH sur la SD, puis écrire le script d'installation.**

**Principe : aucun écran ni clavier sur le Pi. Tout se fait en SSH depuis le laptop, sur le Wi-Fi commun.**

## Statut

| Jalon | Étape | Statut |
|---|---|---|
| 2.1 | Simulation Gazebo | ⏭️ sautée |
| **2.2** | **Ubuntu / ROS2 sur microSD (Pi 4)** | ✅ fait |
| 2.2a | Configurer SSH sur la SD | ✅ fait  |
| 2.2b | Configuration et test du ROS2 | ✅ fait |
| **2.3** | **Liaison Pi ↔ laptop (Wi-Fi commun)** |✅ fait |
| 2.3a | Trouver l'IP du Pi | ✅ fait |
| 2.3b | SSH sans mot de passe (clé) | ✅ fait |
| 2.3c | Topics visibles des deux côtés | ✅ fait |
| **2.4** | **SLAM + affichage sur le laptop** | ✅ fait |
| **2.5** | **Téléopération depuis le laptop** | ✅ fait  |
| **2.6** | **Carte complète de Polytech (+ données)** | ⬜ |

---

## Étape 2.2 — Raspberry Pi 4

**But** : un robot qu'on pilote entièrement en SSH et qui publie `/scan` et `/odom`.

### 2.2a —  Configurer SSH sur la SD 
```bash
sudo apt install -y openssh-server
sudo systemctl enable --now ssh
```
connecté au même réseau on fait -> ssh guda@172.20.10.3

### 2.2b — Configuration et test du ROS2

-> ROS2 installé mais pas sourcé 
```bash
echo 'source /opt/ros/humble/setup.bash' >> ~/.bashrc
echo 'export ROS_DOMAIN_ID=30' >> ~/.bashrc
echo 'export TURTLEBOT3_MODEL=burger' >> ~/.bashrc
echo 'export LDS_MODEL=LDS-02' >> ~/.bashrc
source ~/.bashrc
```

->Voir ce qui est déjà configuré
```bash 
grep -E "ROS_DOMAIN_ID|TURTLEBOT3|LDS|humble" ~/.bashrc
sudo apt install -y ros-humble-turtlebot3-bringup
ros2 pkg list | grep turtlebot3_bringup
```
Donner l'accès USB à la carte OpenCR
```bash
sudo cp $(ros2 pkg prefix turtlebot3_bringup)/share/turtlebot3_bringup/script/99-turtlebot3-cdc.rules /etc/udev/rules.d/
sudo udevadm control --reload-rules && sudo udevadm trigger
```

Tester robot
```bash
ros2 launch turtlebot3_bringup robot.launch.py
````

---

## Étape 2.3 — Liaison Pi ↔ laptop

**But** : topics ROS2 partagés par le Wi-Fi commun.
voir le robot depuis le laptop. Laisse robot.launch.py tourner sur le Pi et, dans la VM Ubuntu du Mac : 


1. Pi et laptop sur le **même réseau**.
2. Connection SSH.
3. Même `ROS_DOMAIN_ID` des deux côtés.
4. Pi (en SSH) : lancer `robot.launch.py`.
5. Laptop : `ros2 topic list` → voir `/scan`, `/odom`.
```ssh
echo 'export ROS_DOMAIN_ID=30' >> ~/.bashrc
echo 'export TURTLEBOT3_MODEL=burger' >> ~/.bashrc
source ~/.bashrc
ros2 topic list
````
on doit voir /scan et /odom.  
```bash
ros2 topic echo /odom --once.
``` 


---

## Étape 2.4 — SLAM sur le laptop
une seule fois 
```bash
sudo apt install -y ros-humble-turtlebot3-cartographer ros-humble-turtlebot3-teleop
```
1. Pi (SSH) : `ros2 launch turtlebot3_bringup robot.launch.py`
2. VM : `LIBGL_ALWAYS_SOFTWARE=1 ros2 launch turtlebot3_cartographer cartographer.launch.py`
RViz : la carte se construit.
3. VM : ros2 run turtlebot3_teleop teleop_keyboard. 
Pilote avec w/x (avancer/reculer), a/d (tourner), s (stop).
4. Vérifier `/odom` et les repères `TF`.


---

## Étape 2.5 — Téléopération

1. Laptop : `ros2 run turtlebot3_teleop teleop_keyboard`
2. Tester avant, arrière, rotation, arrêt.
3. Vitesse basse pour un SLAM propre.
4. Vérifier que `/cmd_vel` arrive au robot.

---

## Étape 2.6 — Carte complète de Polytech

1. Choisir un parcours en **boucle fermée**.
2. Enregistrer un bag : 
```bash
ssh guda@172.20.10.3
PI SSH -> ros2 launch turtlebot3_bringup robot.launch.py
VM -> LIBGL_ALWAYS_SOFTWARE=1 ros2 launch turtlebot3_cartographer cartographer.launch.py
VM -> ros2 bag record -o /media/share/Projet-polytech-Turlebot-3/slam/bags/polytech_robot /scan /odom /tf /tf_static
VM -> ros2 run turtlebot3_teleop teleop_keyboard
```
3. Téléopérer lentement, tour complet.
4. `ros2 run nav2_map_server map_saver_cli -f /media/share/Projet-polytech-Turlebot-3/slam/maps/polytech_finalV1 --ros-args -p save_map_timeout:=10.0` //prend la carte que cartographer affiche en ce moment et l'enregistre sous forme d'image
5. Sauvegarder le `.pbstream` (`/finish_trajectory` puis `/write_state`).
ros2 service call /finish_trajectory cartographer_ros_msgs/srv/FinishTrajectory "{trajectory_id: 0}"
ros2 service call /write_state cartographer_ros_msgs/srv/WriteState "{filename: '$HOME/slam/maps/polytech_finalV1.pbstream', include_unfinished_submaps: true}"
6. Archiver `maps/`, `config/`, `launch/` sur GitLab. Pas de bags.
7. Capture RViz pour le rapport.

vocab : 
BAG : enregistrement brut (/scan /odom)
MAP : resultats -> unamge du batiments  (.pgm .yaml)
pas de bag sur git car ca pèse beaucoup 
