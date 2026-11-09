# Rapport — Navigation indoor avec lidar (GSE5)

*État au 9 novembre 2026 — partie 1 : lidar et carte sur PC.*

## Objectif

Construire la carte d'un bâtiment avec un lidar et du SLAM sous ROS2. Cette première partie se fait sur PC, avant le passage au robot TurtleBot3.

## Matériel et logiciels

- Lidar **RPLidar A1** (12 m de portée, environ 7,3 scans par seconde)
- Ubuntu 22.04 (ARM64) dans une VM **UTM** sur MacBook Air
- **ROS2 Humble**, driver `rplidar_ros`, **Cartographer** (SLAM 2D), RViz2

## Ce qui a été fait

| Jalon | Résultat |
|---|---|
| 1.1 Installer ROS2 | Fait. ROS2 Humble installé avec `apt`. |
| 1.2 Démo lidar | Fait. Le driver publie `/scan`, les points s'affichent dans RViz. |
| 1.3 Cartographer | Carte en direct et depuis un bag : fonctionne. |

Détails du 1.3 :
- Config Cartographer en 2D, lidar seul, sans odométrie ni IMU (`lidar_2d.lua`).
- Bag de test : 181 s, 1318 messages sur `/scan`.
- La carte obtenue depuis le bag est identique à celle du direct.
- Un fichier `slam.launch.py` lance Cartographer, la carte et RViz en une commande.

## Problèmes rencontrés

- **Réseau de la VM** : le DNS tombait. Correction : DNS publics (`1.1.1.1`) dans `systemd-resolved`.
- **USB** : le lidar doit être transmis à la VM avec l'icône USB d'UTM (moteur QEMU). Le passage saute à chaque redémarrage de la VM.
- **Port série** : suppression de `brltty`, qui capture les adaptateurs USB-série.

## Résultat actuel et limite

La chaîne complète fonctionne : `lidar → /scan → Cartographer → /map → RViz`.
La carte est encore **floue** (forme en étoile). Causes probables : mouvement trop rapide, lidar pas horizontal, scan-matching sans odométrie.

## Prochaines étapes

1. Obtenir une carte nette : test statique, puis bag en mouvement lent, puis réglages de Cartographer (1.3f).
2. Cartographier Polytech (1.4) : enregistrer un bag, construire la carte, la sauvegarder en `.pgm`/`.yaml` et `.pbstream`.
3. Partie 2 : Raspberry Pi 4, TurtleBot3, SLAM à distance.
4. Ranger le code dans le dépôt GitLab avec un `README.md`.
