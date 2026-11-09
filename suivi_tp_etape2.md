# Suivi TP — Étape 2 : SLAM sur TurtleBot3 (Raspberry Pi 4)

**Étape actuelle : 2.2 — Préparer la SD (Ubuntu déjà flashé) ; en attente d'un Raspberry Pi**
**Prochaine action : préconfigurer Wi-Fi + SSH sur la SD, puis écrire le script d'installation.**

**Principe : aucun écran ni clavier sur le Pi. Tout se fait en SSH depuis le laptop, sur le Wi-Fi commun.**

## Statut

| Jalon | Étape | Statut |
|---|---|---|
| 2.1 | Simulation Gazebo | ⏭️ sautée (paquet introuvable sur VM ARM64) |
| **2.2** | **Ubuntu / ROS2 sur microSD (Pi 4)** | 🔄 en cours |
| 2.2a | Flasher Ubuntu 22.04 Server | ✅ fait |
| 2.2b | Préconfigurer Wi-Fi + SSH sur la SD | ⬜ à faire |
| 2.2c | Écrire le script d'installation ROS2 (sans Pi) | ⬜ |
| 2.2d | Premier démarrage + SSH depuis le laptop | ⏳ attente Raspberry Pi |
| 2.2e | Installer ROS2 Humble + paquets TurtleBot3 (en SSH) | ⏳ attente Raspberry Pi |
| 2.2f | Configurer OpenCR + lidar + `ROS_DOMAIN_ID` | ⏳ attente Raspberry Pi |
| **2.3** | **Liaison Pi ↔ laptop (Wi-Fi commun)** | ⬜ |
| 2.3a | Trouver l'IP du Pi | ⬜ |
| 2.3b | SSH sans mot de passe (clé) | ⬜ |
| 2.3c | Topics visibles des deux côtés | ⬜ |
| **2.4** | **SLAM + affichage sur le laptop** | ⬜ |
| **2.5** | **Téléopération depuis le laptop** | ⬜ |
| **2.6** | **Carte complète de Polytech (+ données)** | ⬜ |
| 3.x | Navigation autonome + rendu final (25 janvier 2027) | ⬜ |

---

## Étape 2.2 — Raspberry Pi 4

**But** : un robot qu'on pilote entièrement en SSH et qui publie `/scan` et `/odom`.

### 2.2b — Préconfigurer la SD (sans Pi)
1. Brancher la SD sur le Mac, ouvrir la partition `system-boot`.
2. `network-config` : ajouter le SSID et le mot de passe du Wi-Fi commun.
3. `user-data` : utilisateur, mot de passe, SSH activé.
4. Éjecter la SD proprement.
5. Noter le hostname choisi (pour joindre le Pi par son nom).

### 2.2c — Script d'installation (sans Pi)
1. Écrire un script : dépôt ROS2 Humble, `ros-humble-ros-base`, paquets TurtleBot3.
2. Y ajouter les `export` (`TURTLEBOT3_MODEL`, `LDS_MODEL`, `ROS_DOMAIN_ID`).
3. Le tester dans la VM Ubuntu du Mac si possible.

### 2.2d — Premier démarrage
1. Insérer la SD, alimenter le Pi, attendre 2–3 min.
2. Depuis le laptop (même Wi-Fi) : `ssh <user>@<hostname>.local`
3. Sinon, chercher l'IP dans l'interface de la box ou du routeur, ou `nmap -sn <réseau>/24`.

### 2.2e — Installer (en SSH)
1. Copier le script : `scp install.sh <user>@<ip>:~`
2. L'exécuter sur le Pi, laisser finir.
3. `source ~/.bashrc`, puis `ros2 --help` pour vérifier.

### 2.2f — Configurer
1. `export TURTLEBOT3_MODEL=burger` ; `LDS_MODEL=LDS-01` ou `LDS-02` selon le lidar.
2. Même `ROS_DOMAIN_ID` sur le Pi et le laptop (unique par groupe).
3. Flasher le firmware OpenCR si besoin (doc ROBOTIS).
4. `ros2 launch turtlebot3_bringup robot.launch.py` → sans erreur.

---

## Étape 2.3 — Liaison Pi ↔ laptop

**But** : topics ROS2 partagés par le Wi-Fi commun.

1. Pi et laptop sur le **même réseau**.
2. Générer une clé : `ssh-keygen -t ed25519`, puis `ssh-copy-id <user>@<ip>`.
3. Même `ROS_DOMAIN_ID` des deux côtés.
4. Pi (en SSH) : lancer `robot.launch.py`.
5. Laptop : `ros2 topic list` → voir `/scan`, `/odom`.
6. Si rien : multicast bloqué par le Wi-Fi → utiliser un hotspot ou un routeur perso.

---

## Étape 2.4 — SLAM sur le laptop

1. Pi (SSH) : `ros2 launch turtlebot3_bringup robot.launch.py`
2. Laptop : `ros2 launch turtlebot3_cartographer cartographer.launch.py`
3. RViz : la carte se construit.
4. Vérifier `/odom` et les repères `TF`.
5. Carte floue : revoir les réglages du 1.3f.

---

## Étape 2.5 — Téléopération

1. Laptop : `ros2 run turtlebot3_teleop teleop_keyboard`
2. Tester avant, arrière, rotation, arrêt.
3. Vitesse basse pour un SLAM propre.
4. Vérifier que `/cmd_vel` arrive au robot.

---

## Étape 2.6 — Carte complète de Polytech

1. Choisir un parcours en **boucle fermée**.
2. Enregistrer un bag : `ros2 bag record -o ~/slam/bags/polytech_robot /scan /odom /tf /tf_static`
3. Téléopérer lentement, tour complet.
4. `ros2 run nav2_map_server map_saver_cli -f ~/slam/maps/polytech_final`
5. Sauvegarder le `.pbstream` (`/finish_trajectory` puis `/write_state`).
6. Archiver `maps/`, `config/`, `launch/` sur GitLab. Pas de bags.
7. Capture RViz pour le rapport.

---

## Dépannage rapide

| Symptôme | Action |
|---|---|
| Pi introuvable sur le réseau | Attendre 3 min ; vérifier SSID/mot de passe dans `network-config` ; chercher l'IP sur la box |
| `ssh: connection refused` | SSH non activé dans `user-data` |
| Pas de topics du robot sur le laptop | Même `ROS_DOMAIN_ID` ; même réseau ; multicast |
| `/scan` vide | Vérifier `LDS_MODEL` et le câble USB du lidar |
| Robot ne bouge pas | Firmware OpenCR ; batterie |
| Carte qui dérive | Plus lent ; boucle fermée ; vérifier `/odom` |
