# Chimera Ant

**Créateur :** Baye Ousseynou Diagne— 420-0SW Programmation jeux et multimédias, Cégep de Shawinigan (automne 2026)

_Chimera Ant_ est un jeu d'action-RPG 2D en vue de côté, fait avec Godot 4. Le héros part d'un camp au pied de la lune rouge. Par des portails, il traverse trois arènes de plus en plus dangereuses : une forêt de fourmis soldats, un désert volcanique envahi par un essaim de fourmis ailées, puis l'antre de la Reine Chimère. L'objectif est de gagner de l'XP pour débloquer chaque portail, de vaincre la Reine avant de perdre ses 3 vies et de faire le meilleur score possible, dans l'une des trois difficultés inspirées des rangs de _Solo Leveling_ (Classe D, A ou S).

## Concepts utilisés

1. Machine à états finis (patron État) : IA des fourmis soldats et de la Reine
2. Algorithme d'essaim (_Boids_) : fourmis ailées — **point saillant n° 2**
3. Défilement parallaxe : décor du camp
4. Portails et état global du jeu (_autoload_/singleton) : progression, niveaux, vies, score, difficulté — **point saillant n° 1**

### 1. Machine à états finis (patron État)

Chaque ennemi a un nœud `StateMachine` qui garde **un seul état actif à la fois**. Chaque état est un nœud enfant avec son propre script, hérité de la classe `State` : `enter()`, `exit()` et `physics_update()`. Un état décide lui-même quand passer à un autre avec `change_state("Chase")`. Le script de l'ennemi (`enemy.gd`) ne contient donc **aucun** `if` de comportement : ajouter un comportement, c'est simplement ajouter un nœud-état.

**La même machine sert à deux ennemis.** La fourmi soldat commence en _Patrouille_. La Reine (le boss) réutilise exactement les mêmes états, avec d'autres valeurs exportées (25 PV, 20 de dégâts, détection sur toute l'arène). Elle commence aussi directement en _Poursuite_. Le boss a été fait **sans une seule ligne de code de plus**.

- **Dans le projet :** `scripts/enemies/state.gd`, `state_machine.gd`, `enemy.gd` et `scripts/enemies/states/` (`patrol`, `chase`, `attack`, `hurt`, `dead`).
- **Sources :** R. Nystrom, _Game Programming Patterns_, chapitre « State » (gameprogrammingpatterns.com/state.html) ; notes du cours 420-0SW (N. Bourré) sur les patrons de conception.

![Diagramme de la machine à états des fourmis](docs/images/machine_etats.png)

### 2. Algorithme d'essaim (_Boids_)

Les 8 fourmis ailées du désert volcanique ne suivent pas un chemin fixe. Chaque fourmi regarde ses voisines (rayon de 220 px) et additionne quatre forces dans `flock_direction()` :

| Force          | Rôle                                           | Poids |
| -------------- | ---------------------------------------------- | ----- |
| **Séparation** | s'écarter des voisines trop proches (< 160 px) | 4,0   |
| **Alignement** | voler dans la même direction que le groupe     | 0,7   |
| **Cohésion**   | rester près du centre du groupe                | 0,4   |
| **Cible**      | aller vers le joueur                           | 1,2   |

Le résultat est lissé (`velocity.lerp`), ce qui donne des virages souples. Deux ajouts rendent l'essaim plus intelligent :

- **Alerte** : dès qu'une fourmi repère le joueur, `alert_swarm()` fait passer tout l'essaim en poursuite.
- **Encerclement** : chaque fourmi vise un point différent autour du joueur (rayon et angle propres). Elles l'entourent au lieu de s'empiler sur lui, puis plongent pour attaquer à tour de rôle (état `DiveAttack`).

Ces états d'essaim (`SwarmPatrol`, `SwarmChase`, `DiveAttack`) tournent dans la **même** machine à états que le concept 1.

- **Dans le projet :** `scripts/enemies/flying_enemy.gd` et les états `swarm_patrol`, `swarm_chase` et `dive_attack`.
- **Sources :** C. Reynolds, « Flocks, Herds, and Schools: A Distributed Behavioral Model », SIGGRAPH 1987 ; page _Boids_ de C. Reynolds (red3d.com/cwr/boids).

![Essaim en jeu : flèches = direction de chaque fourmi, cercles = zone de séparation](docs/images/essaim.jpg)

### 3. Défilement parallaxe

Le camp est fait de 5 couches d'images (`Parallax2D`). Chaque couche défile à une vitesse différente de la caméra (`scroll_scale`) : plus elle est loin, plus elle est lente, ce qui donne une impression de profondeur. Chaque couche se répète à l'infini (`repeat_size`), et les images ont été retouchées pour que leurs bords se raccordent sans couture.

- **Dans le projet :** `scenes/world/world.tscn` (nœud `Background`) et `assets/backgrounds/hub/`.
- **Source :** documentation Godot, « 2D Parallax » (docs.godotengine.org).

![Les 5 couches du décor du camp](docs/images/parallaxe_couches.jpg)

### 4. Portails et état global du jeu

Le camp contient 3 portails, chacun lié à une arène (`arena_id`) et à un **niveau requis**. Un portail verrouillé s'assombrit et affiche le niveau à atteindre. Une seule scène `arena.tscn` sert aux trois arènes : elle lit `GameState.arena_id` et charge le bon décor, la bonne musique et les bons ennemis à partir d'un dictionnaire. Le _singleton_ `GameState` (autoload) garde ce qui doit survivre aux changements de scène : PV, vies, niveau, XP, score et position de retour au camp. La difficulté choisie dans les Options (Classe D, A ou S) est fixée au lancement de la partie : chaque ennemi multiplie ses PV, ses dégâts et sa vitesse d'attaque dans `_apply_difficulty()`, et le score final est multiplié (×0,5, ×1 ou ×2). Les meilleurs scores (top 5, avec la classe) sont sauvegardés dans `user://scores.cfg`. Dans l'arène de la Reine, une barre de vie de boss s'abonne au signal `health_changed` de l'ennemi.

- **Dans le projet :** `scripts/portal/portal.gd`, `scripts/arena/arena.gd` et `scripts/autoload/game_state.gd`.
- **Source :** documentation Godot, « Singletons (Autoload) » (docs.godotengine.org).

![Combat contre la Reine, avec sa barre de vie (Classe S)](docs/images/reine.jpg)

## Aide intégrée et outils de correction

- **Options > Aide et contrôles** : but du jeu et liste de **toutes** les touches. Le menu Options s'ouvre depuis le menu principal **et en pleine partie** (Échap > Options), donc l'aide est toujours accessible sans quitter le jeu.
- **F12** : mode débogage. Il affiche les FPS, la mémoire, le nombre de nœuds et l'état du joueur. Dans le monde, il montre l'état actif de chaque ennemi, ses zones de détection et d'attaque, la direction de l'essaim et la hitbox de l'épée.
- **Ctrl + K** : tue toutes les fourmis de l'arène. **Ctrl + L** : monte d'un niveau. Avec ces deux triches, on finit le jeu en moins d'une minute : Ctrl+L ×2 → portail 3 → Ctrl+K.
- **F11** : plein écran / fenêtré. **Ctrl + M** : couper le son.

![Aide intégrée : Options > Aide et contrôles, ouverte pendant une partie](docs/images/aide_integree.jpg)

![Mode débogage F12 dans l'arène de l'essaim](docs/images/debug_f12.jpg)

## Crédits

| Élément                                                                      | Auteur / source                                                                                                                                  |
| ---------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------ |
| Moteur                                                                       | Godot 4                                                                                                                                          |
| Musique du camp et des arènes (`theme.ogg`)                                  | « ReawakeR », LiSA feat. Felix (Stray Kids), générique de l'anime _Solo Leveling_ — usage scolaire seulement, droits à leurs auteurs             |
| Musique du boss (`boss_dark_aria.ogg`)                                       | « Dark Aria », SawanoHiroyuki[nZk], trame sonore de _Solo Leveling_ — usage scolaire seulement, droits à leurs auteurs                           |
| Son du coup d'épée (`sword_swing.wav`)                                       | « Skrym - Sword Swing Sound Effect », https://soundinstants.com/sound/skyrim-sword-swing-sound-effect — Le site est gratuit sans droits d'auteur |
| Autres effets sonores                                                        | Synthétisés en Python (NumPy/SciPy), avec l'aide de Claude (Anthropic)                                                                           |
| Personnage, fourmis, Reine, arènes, couches du camp, menu, portail, fontaine | Images générées par ChatGPT                                                                                                                      |
| Découpage des sprite sheets, plateformes, cascade, halo, cœurs du HUD        | Scripts Python (Pillow), avec l'aide de Claude (Anthropic)                                                                                       |
