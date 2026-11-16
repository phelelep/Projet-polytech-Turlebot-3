# Suivi TP — Navigation indoor (GSE5)

**Étape actuelle : 1.3 — Carte avec Cartographer + démo depuis un bag** (pipeline validé ; il reste le launch et la qualité de la carte)
**Prochaine action : tester `slam.launch.py` (1.3e), puis régler Cartographer sur le bag pour obtenir une carte nette (1.3f).**

## Statut

| Jalon | Étape | Statut |
|---|---|---|
| 1.1 | Installer ROS2 Humble | ✅ fait |
| 1.2 | Démo RPLidar : `/scan` visible dans RViz | ✅ fait |
| **1.3** | **Carte avec Cartographer + démo bag** | 🔄 en cours |
| 1.3a | Enregistrer un bag de `/scan` | ✅ fait (181 s, 1318 messages, 7,3 Hz) |
| 1.3b | Config Cartographer `~/slam/lidar_2d.lua` | ✅ fait |
| 1.3c | Carte en direct dans RViz | ✅ fonctionne (carte encore floue → 1.3f) |
| 1.3d | Démo depuis le bag | ✅ fait (même résultat qu'en direct) |
| 1.3e | Launch file (une seule commande) | ✅ fait |
| 1.3f | Carte nette : régler Cartographer sur le bag | ✅ fait |
| **1.4** | **Première carte des bâtiments Polytech** | ✅ fait |
| 1.4a | Préparer outils et parcours | ⬜ |
| 1.4b | Enregistrer le parcours (bag) | ⬜ |
| 1.4c | Construire la carte depuis le bag | ⬜ |
| 1.4d | Sauvegarder la carte (`.pgm`/`.yaml` + `.pbstream`) | ⬜ |
| 1.4e | Vérifier et archiver (GitLab, capture pour le rapport) | ⬜ |
| 2.x | SLAM sur Raspberry Pi 4 + TurtleBot3 | ⬜ |
| 3.x | Navigation autonome + rendu final (25 janvier 2027) | ⬜ |

---

## Étape 1.3 — Cartographer

Chaîne complète : `lidar → driver → /scan → Cartographer → /map → RViz`

### 1.3a — Enregistrer un bag

**But** : un « film » de `/scan` à rejouer sans lidar (demandé par le sujet).

```bash
cd ~/slam
ros2 bag record -o scan_bag /scan     # driver lancé ; Ctrl+C pour arrêter
ros2 bag info scan_bag                # ~7 messages/s attendus
```

À refaire si la carte en direct est floue : un bag enregistré avec de mauvais mouvements garde le défaut.

### 1.3b — Config Cartographer

**But** : dire à Cartographer « un seul lidar 2D, pas de roues, pas d'IMU, repère `laser`, portée 0,15–12 m ».
Fichier : `~/slam/lidar_2d.lua` (déjà créé). Ligne clé : `use_online_correlative_scan_matching = true`.

### 1.3c — Carte en direct

**But** : voir la carte se construire pendant que le lidar bouge.

```bash
# terminal 1 — driver (le laisser ouvert)
ros2 launch rplidar_ros rplidar_a1_launch.py

# terminal 2 — Cartographer
ros2 run cartographer_ros cartographer_node -configuration_directory $HOME/slam -configuration_basename lidar_2d.lua

# terminal 3 — génération de la carte
ros2 run cartographer_ros cartographer_occupancy_grid_node -resolution 0.05 -publish_period_sec 1.0

# terminal 4 — affichage
LIBGL_ALWAYS_SOFTWARE=1 rviz2
```

Réglages RViz :
- Fixed Frame : `map`
- Add → By topic → `/map` → Map → dérouler Topic → Durability Policy : `Transient Local`
- Add → By topic → `/scan` → LaserScan → Topic → Reliability Policy : `Best Effort`, Size `0.05`

Pour une carte propre :
1. Test statique : lidar à plat 10 s, sans y toucher → murs nets attendus.
2. Garder le lidar **horizontal**.
3. Tourner lentement (un tour complet en ~15 s ou moins vite), avancer très lentement.
4. Repartir de zéro : `Ctrl+C` terminaux 2 et 3, relancer, supprimer puis rajouter le display Map.
5. Surveiller le CPU avec `top` (`rviz2` / `cartographer_node` à 100 % = VM trop juste).

### 1.3d — Démo depuis le bag

**But** : reconstruire la carte à partir du bag, sans lidar branché (driver arrêté).

```bash
# terminal 1
ros2 run cartographer_ros cartographer_node -configuration_directory $HOME/slam -configuration_basename lidar_2d.lua --ros-args -p use_sim_time:=true

# terminal 2
ros2 run cartographer_ros cartographer_occupancy_grid_node -resolution 0.05 -publish_period_sec 1.0 --ros-args -p use_sim_time:=true

# terminal 3
LIBGL_ALWAYS_SOFTWARE=1 rviz2 --ros-args -p use_sim_time:=true

# terminal 4 — en dernier
cd ~/slam && ros2 bag play scan_bag --clock
```

### 1.3e — Launch file

**But** : remplacer les terminaux 2 à 4 (Cartographer, carte, RViz) (4 terminaux → 2). Le même fichier sert en direct et depuis le bag (argument `use_sim_time`). 

en fonction du type de lydar il faut lancer
```bash
ros2 launch rplidar_ros rplidar_a1_launch.py                    # RPLidar
ros2 launch hls_lfcd_lds_driver hlds_laser.launch.py            # LDS-01
ros2 launch ld08_driver ld08.launch.py                          # LDS-02
```

```bash
# En direct
ros2 launch rplidar_ros rplidar_a1_launch.py          # terminal 1 ## lidar standalone
ros2 launch /media/share/Projet-polytech-Turlebot-3/slam/launch/slam.launch.py       #terminal 2
```

### 1.3f — Carte nette

**But** : des murs nets sur la carte, indispensable avant le 1.4 (carte de Polytech). Le bag sert de banc d'essai : on règle Cartographer et on rejoue, sans bouger le lidar.

```bash
# lancer le lider 
ros2 launch rplidar_ros rplidar_a1_launch.py 

# 1. Test statique : lidar à plat 10 s, puis rejouer ce bag
ros2 bag record -o scan_static /scan 
#Enregistre tous les messages du topic /scan
# → murs nets ? alors la config est bonne

# 2. Nouveau bag en mouvement lent (lidar horizontal, tour complet en ~15 s)
ros2 bag record -o scan_slow /scan
#Même chose, mais en déplaçant le lidar lentement (horizontal, un tour complet en ~15 s).

# 3. Si toujours flou : ajuster lidar_2d.lua, puis rejouer le bag
```

**Rejouer un bag** (lidar débranché, driver arrêté). Remplacer `scan_static` par `scan_slow` ou `scan_bag` selon le bag.

```bash
bash /media/share/Projet-polytech-Turlebot-3/replayBag.sh scan_static
```

Options utiles de `bag play` :
- `--rate 0.5` : rejoue deux fois plus lentement (VM trop juste)
- `--loop` : rejoue en boucle
- `--start-offset 20` : démarre à la 20e seconde

Avant chaque nouvel essai (après avoir modifié `lidar_2d.lua`) : `Ctrl+C` sur les terminaux 1 à 3, relancer, supprimer puis rajouter le display Map dans RViz. Attendre la **fin du bag** avant de juger la carte.

---

## Étape 1.4 — Première carte de Polytech

**Prérequis** : 1.3f validé (carte nette sur un petit test), sinon la carte de Polytech sera inutilisable.

**Principe** : on enregistre le parcours dans un bag (la VM reste peu chargée pendant la marche), puis on construit la carte depuis ce bag, autant de fois que nécessaire avec les réglages ajustés. Le bag est la donnée de référence.

### 1.4a — Préparer

```bash
sudo apt install ros-humble-nav2-map-server -y     # fournit map_saver_cli
mkdir -p ~/slam/bags ~/slam/maps
```

- Choisir un trajet en **boucle fermée** (revenir au point de départ) et le noter.
- Mac chargé : le lidar est alimenté par son USB.

### 1.4b — Enregistrer le parcours

```bash
# terminal 1
ros2 launch rplidar_ros rplidar_a1_launch.py

# terminal 2
ros2 bag record -o ~/slam/bags/polytech_01 /scan
```

Consignes :
- lidar **horizontal**, à hauteur constante ;
- marcher lentement, tourner doucement dans les angles ;
- éviter les vitres, les miroirs et les groupes de personnes collés au lidar ;
- les longs couloirs uniformes font dériver le SLAM : passer par des portes et des salles pour donner des repères ;
- une zone par bag (`polytech_01`, `polytech_02`…), puis `ros2 bag info` pour contrôler.

### 1.4c — Construire la carte

```bash
bash /media/share/Projet-polytech-Turlebot-3/replayBag.sh bags/polytech_01
```

Attendre la **fin du bag** avant d'arrêter quoi que ce soit.

### 1.4d — Sauvegarder

Cartographer doit tourner encore, bag terminé.

```bash
# carte pour la navigation (.pgm + .yaml)
ros2 run nav2_map_server map_saver_cli -f ~/slam/maps/polytech_01

# état Cartographer (.pbstream)
ros2 service call /finish_trajectory cartographer_ros_msgs/srv/FinishTrajectory "{trajectory_id: 0}"
ros2 service call /write_state cartographer_ros_msgs/srv/WriteState "{filename: '/home/ubuntu/slam/maps/polytech_01.pbstream', include_unfinished_submaps: true}"
```

Ces fichiers resserviront pour 2.6 et 3.1 (navigation). Commandes non testées : en cas d'erreur, noter le message.

### 1.4e — Vérifier et archiver

```bash
cat ~/slam/maps/polytech_01.yaml        # resolution: 0.05, origin, image: polytech_01.pgm
xdg-open ~/slam/maps/polytech_01.pgm    # murs nets, pas de doublons
```

- Capture d'écran de la carte dans RViz pour le rapport (5 pages max, section « Tests et résultats »).
- Mettre `maps/`, `config/`, `launch/` et le `README.md` dans le dépôt GitLab. Les bags sont volumineux : ne pas les versionner.

---

## Dépannage rapide

| Symptôme | Action |
|---|---|
| `ros2: command not found` | `source ~/.bashrc` (ou ouvrir un nouveau terminal) |
| `rviz2` introuvable | `sudo apt install ros-humble-rviz2 -y` |
| Pas de `/dev/ttyUSB0` | UTM : sortir du plein écran → icône USB → choisir « CP2102 » (à refaire à chaque redémarrage de la VM) |
| `Temporary failure resolving` | `sudo resolvectl dns enp0s1 1.1.1.1 8.8.8.8` |
| Display Map : « No map received » | Durability Policy sur `Transient Local` ; vérifier que le terminal 3 tourne |
| Carte floue / en étoile | voir « Pour une carte propre » (1.3c) |
