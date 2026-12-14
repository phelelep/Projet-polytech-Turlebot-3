# Suivi TP — Étape 3 : Navigation autonome (Nav2)

**Étape actuelle : 3.1 — Navigation depuis le laptop avec les cartes de Polytech**
**Prochaine action : installer Nav2 sur la VM, puis premier objectif dans RViz sur `polytech_finalV1`.**

**Principe : le Pi ne fait que le bringup (moteurs + lidar). Nav2, la carte et RViz tournent sur la VM.**

## Statut

| Jalon | Étape | Statut |
|---|---|---|
| **3.1** | **Navigation autonome depuis le laptop** | 🔄 en cours |
| 3.1a | Installer Nav2 | ⬜ |
| 3.1b | Bringup du robot | ⬜ |
| 3.1c | Lancer Nav2 avec une carte | ⬜ |
| 3.1d | Pose initiale puis objectif | ⬜ |
| 3.1e | Parcours par waypoints | ⬜ |
| **3.2** | **Démo finale filmée** | ⬜ |
| **3.3** | **Rapport, vidéo, GitLab (25 janvier 2027)** | ⬜ |

## Cartes retenues

| Carte | Zone | Bags d'origine |
|---|---|---|
| `polytech_finalV1` | salle + couloir (carte principale) | `polytech_robot` + `polytech_robot2` |
| `polytech_robot3` | long couloir (secours) | `polytech_robot3` |

> ⚠️ `polytech_robot2` seul ne permet pas de refaire `polytech_finalV1` : `robot` et `robot2` forment un seul trajet. Garder les fichiers `.yaml`/`.pgm` de `polytech_finalV1`.

---

## Étape 3.1 — Navigation avec Nav2

Chaîne : `carte (.yaml) → AMCL (où suis-je ?) → planificateur (chemin) → contrôleur → /cmd_vel → robot`

### 3.1a — Installer Nav2 (VM)

```bash
sudo apt install -y ros-humble-navigation2 ros-humble-nav2-bringup ros-humble-turtlebot3-navigation2
echo 'export TURTLEBOT3_MODEL=burger' >> ~/.bashrc     # si pas déjà fait
```

### 3.1b — Bringup (Pi, en SSH)

**But** : publier `/scan`, `/odom`, `/tf` et écouter `/cmd_vel`.

```bash
ssh guda@172.20.10.3
ros2 launch turtlebot3_bringup robot.launch.py     # LDS_MODEL=LDS-02, ROS_DOMAIN_ID=30
```

Contrôle sur la VM : `ros2 topic list` → `/scan`, `/odom` visibles.

### 3.1c — Lancer Nav2 avec la carte (VM)

**But** : charger la carte, la localisation (AMCL) et RViz en une commande.

```bash
LIBGL_ALWAYS_SOFTWARE=1 ros2 launch turtlebot3_navigation2 navigation2.launch.py \
  map:=/media/share/Projet-polytech-Turlebot-3/slam/maps/polytech_finalV1.yaml
```

Pour le couloir : remplacer par `polytech_robot3.yaml`.
Ce launch appelle `nav2_bringup` avec les paramètres du Burger et ouvre RViz.

### 3.1d — Pose initiale puis objectif (RViz)

1. Poser le robot à un endroit reconnaissable de la carte.
2. **2D Pose Estimate** : cliquer sa position sur la carte, glisser dans le sens où il regarde.
3. Vérifier que le scan (rouge) se superpose aux murs. Sinon, recommencer, ou tourner un peu le robot en téléop puis arrêter la téléop.
4. **Nav2 Goal** : cliquer la destination, glisser pour l'orientation finale → le robot part seul.

Ce qu'on voit : chemin global (vert), costmaps (zones gonflées autour des murs), particules AMCL qui se resserrent.

### 3.1e — Waypoints (option)

**But** : enchaîner plusieurs points (salle → couloir → retour) sans retoucher le robot.

1. Panneau Nav2 de RViz → **Waypoint / Nav Through Poses Mode**.
2. Placer plusieurs points avec **Nav2 Goal**.
3. **Start Waypoint Following**.

---

## Étape 3.2 — Démo finale

- Parcours dans Polytech sur `polytech_finalV1` (2 ou 3 waypoints, si possible un obstacle posé en cours de route).
- Filmer en même temps le robot et l'écran RViz (téléphone + capture d'écran).
- Batterie chargée, couloir dégagé, vitesse par défaut.

## Étape 3.3 — Rendu (25 janvier 2027)

- Rapport 5 pages : Intro / Spécification / Vue système, Conception, Tests et résultats, Conclusion critique, Références, Annexes.
- Captures RViz : carte, chemin planifié, robot arrivé.
- GitLab : `maps/` (yaml + pgm), `config/`, `launch/`, `README.md`, lien vidéo. Pas de bags.

---

## Dépannage rapide

| Symptôme | Action |
|---|---|
| Carte absente dans RViz | Chemin du `map:=` ; champ `image:` du `.yaml` pointe vers le `.pgm` |
| « Robot pose not available » / Goal refusé | Faire d'abord la **2D Pose Estimate** |
| Scan décalé des murs | Refaire la pose initiale ; vérifier que le robot est bien sur la zone cartographiée |
| Robot ne bouge pas | Bringup lancé ? `ros2 topic echo /cmd_vel` ; batterie |
| Robot bloqué dans une porte | Couloir trop étroit pour la marge : réduire `inflation_radius` dans une copie de `burger.yaml` (`params_file:=`) |
| RViz lent | VM trop juste : fermer le reste, `top` |
