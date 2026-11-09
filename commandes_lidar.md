# Partie 1 — Lidar · ROS2 Humble sur Ubuntu 22.04

Jalons 1.1 (installation ROS2) et 1.2 (démo RPLidar). Tout passe par `apt`, rien à compiler.

---

## 1.1 Installer ROS2 Humble

### Dépôt ROS2

```bash
sudo apt install software-properties-common curl -y
sudo add-apt-repository universe
export ROS_APT_SOURCE_VERSION=$(curl -s https://api.github.com/repos/ros-infrastructure/ros-apt-source/releases/latest | grep -F "tag_name" | awk -F\" '{print $4}')
curl -L -o /tmp/ros2-apt-source.deb "https://github.com/ros-infrastructure/ros-apt-source/releases/download/${ROS_APT_SOURCE_VERSION}/ros2-apt-source_${ROS_APT_SOURCE_VERSION}.$(. /etc/os-release && echo ${UBUNTU_CODENAME:-${VERSION_CODENAME}})_all.deb"
sudo dpkg -i /tmp/ros2-apt-source.deb
```

### ROS2 (RViz2 et rosbag2 inclus)

```bash
sudo apt update && sudo apt upgrade -y
sudo apt install ros-humble-desktop -y
echo "source /opt/ros/humble/setup.bash" >> ~/.bashrc
source ~/.bashrc
```

### Test (deux terminaux)

```bash
# terminal 1
ros2 run demo_nodes_cpp talker
# terminal 2
ros2 run demo_nodes_py listener
```

Le listener reçoit les messages : ROS2 fonctionne.

---

## 1.2 Brancher le lidar

### Paquets

```bash
sudo apt install ros-humble-rplidar-ros ros-humble-cartographer ros-humble-cartographer-ros -y
```

### Droits sur le port série

```bash
sudo usermod -aG dialout $USER
```

Se déconnecter puis se reconnecter ensuite.

### Piège Ubuntu 22.04 : brltty

`brltty` capture les adaptateurs USB-série (CP210x) et `/dev/ttyUSB0` disparaît.

```bash
sudo apt remove brltty -y
```

### Vérifier que le lidar est vu

```bash
ls /dev/ttyUSB*
```

Résultat attendu : `/dev/ttyUSB0`.

### Lancer le driver

Lister les launch files disponibles, puis choisir celui du modèle :

```bash
ls $(ros2 pkg prefix rplidar_ros)/share/rplidar_ros/launch
ros2 launch rplidar_ros rplidar_a1_launch.py
```

Remplacer `a1` par le modèle (`a2m8`, `a3`, `c1`, `s1`…). Le baudrate dépend du modèle : premier suspect si le lidar ne démarre pas.

### Vérifier le flux

```bash
ros2 topic list
ros2 topic hz /scan
```

`/scan` doit sortir à quelques Hz (environ 10 pour un A1).

### Visualiser dans RViz2

```bash
rviz2
```

- Fixed Frame : `laser` (ou `laser_frame` selon la version)
- Add → LaserScan → topic `/scan`
- Reliability Policy : **Best Effort** (sans ça, RViz n'affiche rien alors que les données arrivent)

---

## Plus tard (jalon 2.3)

Wi-Fi Polytech partagé : isoler son groupe des autres.

```bash
export ROS_DOMAIN_ID=<n>
```

---

## Dépannage rapide

| Symptôme | Cause probable | Action |
|---|---|---|
| Pas de `/dev/ttyUSB0` | `brltty` actif | `sudo apt remove brltty -y`, rebrancher |
| `Permission denied` sur le port | pas dans le groupe `dialout` | `sudo usermod -aG dialout $USER`, reconnexion |
| Le driver ne démarre pas | mauvais launch / baudrate | utiliser le launch du bon modèle |
| RViz vide, `/scan` actif | QoS Reliable | mettre Reliability sur Best Effort |
