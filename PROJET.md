# Les Marches d’Ambre

Nom de travail d’un jeu original de stratégie médiévale et Renaissance sur PC Windows.

## M4 — Étape visuelle 2, modèles libres

1. Lancer **Jouer** pour retrouver la carte normale. La maison de l’âge I conserve son chaume. Les trois âges suivants utilisent des maisons à colombages différentes.
2. Ouvrir **Galerie des modèles** sur le PC du producteur, ou lancer `godot --path . res://tests/galerie.tscn` après import dans Godot 4.8. Les touches **1 à 4** changent l’âge, **Tab** change de civilisation et **Échap** ferme la galerie. La scène présente les modèles hors partie, même avant leur déblocage.
3. Vérifier les silhouettes, les couleurs des écus, les drapeaux et la lisibilité à chaque zoom. Les Français et les Ottomans sont jouables. Les teintes de Charles Quint, des Germains et des Chinois sont réservées dans le catalogue.

### Organisation

- Les 20 GLB sont répartis entre `assets/models/units/`, `buildings/` et `nature/`. Les sources, licences et adaptations figurent dans [CREDITS.md](CREDITS.md). Aucune dépendance payante ni installation de Blender n’est nécessaire au lancement.
- Pour remplacer un modèle, importer un GLB statique centré, debout et tourné vers +Z puis changer le chemin dans `data/modeles.json`. Le nombre associé est la hauteur pour les unités et l’encombrement horizontal pour les bâtiments. Les environnements utilisent les dimensions de `src/land.gd`. Les couleurs explicites des civilisations priment sur la palette.
- `src/models.gd` regroupe les surfaces, prépare les matériaux, les textures et leurs niveaux de filtrage. `src/cloth.gdshader` colore et anime les unités instanciées. La marche est simplifiée et le moulin reste fixe. Certains matériaux externes absents des fichiers Blender ont été remplacés par des couleurs. Le terrain conserve son relief visuel procédural et reçoit de la végétation et des éléments de sol Kenney.
- Aucune règle de simulation modifiée pour cette étape. Le test `tests/test_modeles.gd` charge les modèles et vérifie que les deux galeries restent figées aux quatre âges. Les 11 autres scénarios passent aussi. En qualité Élevée sur RTX 2070 SUPER à 1280 × 720, l’essai court de 200 unités atteint 94,4 images/s en moyenne et 12,59 ms au 95e centile. Ce résultat ne garantit pas la même cadence en bataille.

Prochaine étape après validation du producteur. Les notifications turques supplémentaires restent séparées de cette livraison visuelle.

## M4 — Interface compacte et détails du village

1. Lancer **Jouer**. En haut à gauche, survoler une icône pour lire le nom et le montant de la ressource. Le survol des compteurs continue de faire remonter la caméra.
2. En haut au centre, le médaillon montre le numéro et le nom de l’âge en cours. Cliquer pour ouvrir la halle. La barre sous le nom indique la progression du changement d’âge.
3. En bas à gauche, cliquer sur la minicarte pour déplacer la vue. Les six boutons voisins commandent la halle (**H**), la caserne (**B**), les villageois (**V**), l’armée (**T**), les tours adverses (**E**) et les villageois disponibles (**I**). Survoler ces boutons affiche leur fonction sans déplacer la caméra.
4. Les fiches de sélection et le bouton **Construire** se trouvent à droite de la minicarte. Le menu de construction s’ouvre toujours près du villageois.

Les cadres et les pictogrammes sont dessinés par `src/ornaments.gd`. Les sapins ont des branches étagées, la halle comporte des assises de pierre et des boiseries. La prairie présente un chemin de terre purement visuel. Ces détails ne modifient ni les déplacements ni les règles. Aucun modèle externe n’a été importé.

Contrôle graphique sur RTX 2070 SUPER, 1280 × 720, qualité Élevée, 200 unités dont 184 en mouvement, 100,1 images/s en moyenne et 11,82 ms au 95e centile sur cinq secondes. Le scénario `tests/test_play.gd` vérifie le recentrage de la carte, le médaillon d’âge et les commandes de sélection. Attendre la validation du producteur avant le passage aux modèles externes.

## M4 — Étape visuelle 1, Forward+

1. Double-cliquer sur **Jouer**, choisir une civilisation, puis ouvrir **Options vidéo** en haut à droite ou appuyer sur **F4**. Le choix reste enregistré dans `user://graphismes.cfg`. Le jeu continue pendant le réglage.
2. Double-cliquer sur **Comparer le rendu** dans le dossier du jeu. Le raccourci est local au PC. Autre lancement après import dans Godot 4.8 avec `godot --path . res://tests/comparaison.tscn`.
3. **Espace** alterne entre une capture OpenGL du commit `2ba21ba` et le rendu Forward+ en direct. **Tab** change de cadrage. **1**, **2**, **3** changent la qualité sans modifier la préférence du jeu. **Échap** ferme la comparaison. Les deux images de référence sont des captures originales du projet.

### Rendu et performances

- `src/daylight.gd` règle le WorldEnvironment, le soleil, les ombres en cascades, AgX et le ciel procédural. Une brume de profondeur préserve la lisibilité de la vue orthographique et limite le coût GPU. Les shaders de prairie et de rivière sont originaux.
- Bas privilégie la fluidité. Moyen, par défaut, ajoute SSAO, halo et MSAA 2×. Élevé ajoute MSAA 4×, quatre cascades, reflets SSR sur l’eau et SDFGI avec occlusion, cellules de 0,16 et biais adaptés. Les sols secs restent mats.
- `src/unit_batch.gd` rassemble corps, outils et jambes dans des MultiMesh par modèle et camp. Le zoom commande le niveau de détail. Les bâtiments opaques masquent les objets cachés et le terrain est découpé en lots d’herbes. Aucun changement dans `src/simulation/`.

Essai Windows, Godot 4.8 Vulkan, RTX 2070 SUPER, 1280 × 720, 200 unités alliées dont 184 en mouvement. Cinq secondes mesurées après deux secondes de chauffe. Relancer avec `godot --path . --script res://tests/mesure_200.gd -- 1` (0 Bas, 1 Moyen, 2 Élevé).

| Profil | Images/s moyennes | Temps par image au 95e centile |
| --- | ---: | ---: |
| Bas | 126,5 | 10,01 ms |
| Moyen | 121,4 | 10,09 ms |
| Élevé | 113,1 | 11,00 ms |

Ces mesures courtes ne garantissent pas 60 images/s en bataille, à une résolution supérieure ou sur un autre PC. Les 11 scénarios passent, dont `tests/test_vue_3d.gd` qui contrôle projection, profils, niveaux de détail et empreinte de la simulation. La comparaison et la sauvegarde des options ont aussi été vérifiées en mode graphique.

En attente de validation avant l’étape 2. Les modèles existants restent en place. Les nouvelles notifications turques de Sancak_2_TR.zip restent à intégrer séparément.

## M4 — Choisir une civilisation

### Correctif M4 — Riposte aux tirs et fiches des unités

1. Dans `src/simulation/battle.gd`, un tir à distance qui touche une tour ou un de ses défenseurs alerte les soldats de ce camp. Ils se rapprochent du tireur et peuvent combattre son escorte. La cible de l’alerte est abandonnée au-delà de 18 cases du centre du camp. La tour conserve sa portée de 5 cases. Une tour isolée reste vulnérable au siège.
2. Ouvrir la caserne ou la halle et survoler une miniature pour lire le rôle, le coût, la durée et les conditions. La progression apparaît sur l’icône. Cliquer sur un bâtiment sans production pour consulter sa fonction et son coût.
3. Survoler un soldat ou une tour pour lire ses caractéristiques. La sélection conserve une fiche par type en bas à gauche, avec les effectifs et les points de vie cumulés. Les portraits réutilisent les modèles 3D du jeu.

Les 11 scénarios Godot passent. `tests/test_combat.gd` compare deux simulations à chaque portée (9 et 11 cases) et vérifie que les autres camps restent à l’écart. `tests/test_play.gd` contrôle les portraits, les coûts, les prérequis, les fiches et le recrutement. Prochaine étape après validation du producteur.

### Correctif M4 — Dépôts de proximité dès l’âge I

1. Sélectionner un villageois et poser le bâtiment sur un terrain libre près de la ressource. **X** prépare la scierie pour le bois, **G** le dépôt minier pour l’or et la pierre, **L** le moulin pour les baies et les champs. Les mêmes choix figurent dans les miniatures de construction.
2. À chaque départ en livraison, les travailleurs choisissent automatiquement une entrée libre du bâtiment compatible achevé qui nécessite le moins de cases à parcourir. La halle et les bâtiments propres aux civilisations participent à ce choix. Le villageois sélectionné affiche sa destination pendant le trajet. Le stock augmente à la livraison.
3. La simulation parcourt la grille en largeur dans un ordre fixe. Le test `tests/test_quartier.gd` contrôle les livraisons, la reprise de la récolte, les détours et l’exclusion des chantiers.

### Correctif M4 — Voix ottomanes et évolution du village

1. Choisir les Turcs ottomans. Sélection, marche, attaque, chute de tour, construction et travail déclenchent des répliques adaptées. Une voix répond par groupe. Les variantes alternent et un nouvel ordre peut interrompre la réponse précédente.
2. À la fin d’une tâche, un point d’exclamation indique chaque villageois libre. Une notification dure cinq secondes. Pendant ce délai, **I** ou **Sans tâche** sélectionne en priorité le nouveau villageois disponible, même quand un autre a repris le travail simultanément.
3. Ouvrir la halle avec **H** et survoler le bouton de l’âge suivant. La liste montre les bâtiments à construire ou finir, les déficits exacts et la recherche éventuelle en cours.
4. Les maisons existantes, les aperçus et les icônes évoluent avec l’âge. Le village commence par des huttes en terre et chaume, puis adopte le bois, les colombages à tuiles rouges et enfin la pierre à étage avec ardoises.

Le champ `voices` du fichier ottoman active la banque `assets/audio/sancak.wav`. Conserver son import PCM mono 48 kHz, 16 bits, sans découpe ni compression. Les positions et longueurs de `data/sancak.json` sont en octets. Les correspondances de `src/game_audio.gd` restent indépendantes de la simulation. Les actions absentes du jeu, dont la navigation et la chasse, gardent leurs répliques en réserve.

### Correctif M4 — Rythme du village, commandes et ambiance sonore

1. Cliquer sur un villageois pour afficher les miniatures. Passer directement sur une icône pour construire. Éloigner la souris referme cette fenêtre. **+ Construire** permet aussi une ouverture manuelle.
2. Le bouton **Sans tâche** indique les villageois arrêtés sans travail. Un clic ou la touche **I** sélectionne le suivant et recentre la caméra. Une cloche signale les nouveaux villageois libres, au maximum toutes les six secondes.
3. La caméra relit la position du pointeur sur les compteurs à chaque image, même sans mouvement de souris.
4. **F2** coupe ou reprend la musique. **F3** commande les voix et les bruitages de marche, chantier et disponibilité. La lecture reste dans la présentation.
5. Les valeurs entières de `yield_per_100_seconds` dans `data/economie.json` donnent la récolte pour 100 secondes de travail. Bois et ferme 65, baies 52, pierre 60, or 64. Ces valeurs s’inspirent des [cadences de référence](https://idletc.com/fundamentals) avec une accélération de jeu approximative. La simulation conserve les fractions entre les livraisons.

### Correctif M4 — Récolte automatique

Un clic droit sur un arbre, un buisson, de l’or ou de la pierre lance la récolte. À chaque épuisement, les villageois livrent leur chargement et poursuivent sur la source accessible la plus proche du même type dans un rayon de cinq cases. Ils ne passent pas des buissons aux fermes. Sans nouvelle source, ils terminent la livraison puis deviennent disponibles. Un ordre manuel reste prioritaire. Le test de récolte vérifie les quatre ressources, les livraisons à deux, l’arrêt en fin de groupe et la répétition déterministe.

### Correctif M4 — Réserves individuelles et défilement

Survoler les compteurs du haut fait remonter la caméra immédiatement. Chaque arbre, buisson ou case de minerai a sa propre réserve. Le survol encadre la case et indique la quantité restante sur sa capacité initiale. Une jauge reste visible sur chaque ressource exploitée, même pendant la livraison. Le groupe de départ comprend cinq buissons de 125, soit 625 unités au total. Les compteurs du village augmentent à la livraison.

### Correctif M4 — Chantiers successifs

Garder le même villageois sélectionné et répéter **M** puis un clic gauche par maison. Chaque chantier accepté est payé une fois et ajouté à sa file. Le villageois termine les bâtiments dans l’ordre de pose et ignore ceux déjà achevés par un autre. Le compteur affiche le nombre de travaux en attente. Un ordre explicite de déplacement ou de récolte interrompt la file de cet ouvrier. Les fondations restent disponibles pour une reprise par clic droit.

La simulation inclut les files dans son empreinte. Le scénario `tests/test_village.gd` vérifie cinq maisons contiguës, un chantier partagé, les coûts, l’interruption et la répétition déterministe.

### Lancer une partie

1. Ouvrir **Jouer** et cliquer sur la carte des Français ou des Turcs ottomans. Les touches 1 et 2 sélectionnent les cartes visibles. Relancer le jeu pour changer de peuple.
2. Sélectionner un villageois et cliquer sur **+ Construire**. La dernière miniature est le bâtiment exclusif, disponible dès l’âge I pour 75 bois et 25 pierres. Prévoir du bois supplémentaire pour la ferme, la caserne et l’âge II.
3. À l’âge II, ouvrir la caserne avec B pour former l’unité spéciale, puis H pour la recherche exclusive. Les deux options sont en turquoise. Les unités spéciales ont un casque doré.

| Civilisation | Bonus initiaux | Bâtiment | Unité | Technologie |
| --- | --- | --- | --- | --- |
| Français | +50 nourriture, +20 pierre | Grange seigneuriale, dépôt de nourriture et 6 places | Éperon du Val, cavalerie | Lances de frêne, +5 dégâts à toute la cavalerie |
| Turcs ottomans | +40 or, +20 bois | Caravansérail, dépôt de bois, pierre et or et 3 places | Arc du Bosphore, archer | Cordes de soie, +1 de portée à tous les tirs alliés |

### Vérification M4

Les 11 scénarios Godot passent. Sur ce PC avec une RTX 2070 SUPER en 1280 × 720, la mesure de cinq secondes après deux secondes de chauffe donne 68,2 images/s en moyenne et 16,421 ms au 95e centile. Elle utilise 200 alliés dont 184 en marche sur des trajets d’une case. Une bataille complète reste à mesurer.

### Ajouter une civilisation

Dupliquer un fichier dans `data/civilisations/`, lui donner un nom de fichier distinct en minuscules et modifier ses valeurs. Relancer le jeu. Le catalogue de `src/simulation/civilisations.gd` trie les fichiers JSON par nom. Le sélecteur de `src/choice.gd` propose deux cartes par page. Les flèches et la molette changent de page.

- `color` définit la couleur des troupes. `bonus` augmente les stocks initiaux. Les ressources possibles sont `wood`, `gold`, `food`, `stone`.
- `unit`, `building` et `tech` ont un nom, un âge, un coût et une durée entière en pas de 1/20 s. Pour l’unité, choisir le modèle `guard`, `bow` ou `rider`. Pour le bâtiment, choisir `gable` ou `dome`, le nombre de places `beds` et les dépôts `accepts`.
- La recherche modifie `damage`, `reach` pour les tirs ou `armor`. Le champ facultatif `target` limite le bonus à un modèle, y compris `engine`. Adapter le texte `effect` aux effets configurés. Des modèles ou mécaniques entièrement nouveaux demandent du code.
- La simulation intègre la définition choisie à son empreinte. `tests/test_civilisations.gd` compare deux parties par peuple et vérifie la sélection, la construction, les dépôts, les améliorations et la formation. Les camps ennemis restent ceux de M3.

## M3 — Les trois tours

La carte passe de 64 × 48 à 96 × 72 cases, soit 2,25 fois la surface initiale. La zone de départ conserve la halle, les quatre villageois et les douze soldats. La rivière compte six ponts. Les nouvelles régions abritent des ressources, des forêts et deux des trois camps.

### Correctif M3 — Carte dégagée

- Sélectionner un villageois, puis cliquer sur **+ Construire** près de la fiche de sélection pour ouvrir les miniatures près de lui. **Fermer** ou **Échap** masque la palette. Un clic droit donne un ordre à travers la palette et la ferme. Un chantier accepté la ferme également.
- Placer la souris sur les deux rangées du haut fait défiler la carte vers le nord, sans délai depuis le correctif M4.
- Le premier camp passe de (44, 23) à (60, 30). La zone au débouché du pont est libre. Les deux camps plus éloignés restent en place.

### Correctif M3 — Place du village et construction

1. Les bois au nord et au sud sont plus éloignés de la halle. Les recrues cherchent une place libre devant la porte, puis sur les côtés. Si toutes les sorties sont bloquées, la formation attend une place.
2. Les trajets de livraison s’ajoutent au temps de travail. Les rendements actualisés figurent dans la section M4.
3. Cliquer sur **+ Construire** et survoler une miniature pour voir le rôle du bâtiment, son coût et l’âge requis. Les images grises se colorent au déblocage. Depuis le correctif M4, tous les dépôts sont disponibles dès l’âge I. Le manoir ajoute 12 places à l’âge IV.
4. Cliquer sur la halle pour suivre le recrutement, les technologies et le changement d’âge. Ouvrir la caserne concernée pour suivre la formation militaire. Les barres indiquent la progression de la commande active.
5. Le test `tests/test_quartier.gd` vérifie les sorties, les restrictions par âge, les livraisons spécialisées et la capacité du manoir dans deux simulations identiques.

### Correctif M3 — Récolte et interface compacte

1. Déplacer le pointeur près du bord de la fenêtre pour explorer la carte. Les raccourcis H, B, E, V et T figurent près de la minicarte.
2. Sélectionner un villageois pour afficher le bouton de construction. M construit une maison, F une ferme, C une caserne et L un moulin. La grande halle a désormais un beffroi, un escalier et des bannières.
3. Survoler une ressource pour lire sa réserve, puis faire un clic droit avec un villageois sélectionné. Les symboles représentent les baies, la hache, la pioche, le blé ou la livraison. Les travailleurs transportent 10 unités au maximum. Seule la livraison augmente le stock. Une fois le groupe épuisé, réaffecter le villageois avec la touche **I** puis un clic droit.
4. La halle accepte toutes les ressources. La nourriture est aussi livrée au moulin achevé le plus proche. Ce bâtiment facultatif coûte 55 bois et 15 pierres. Les fermes sont cultivées par leurs constructeurs dès la fin des travaux. Un clic droit sur un champ permet de réaffecter des villageois. Sans travailleurs, un champ ne produit rien.
5. Les buissons (125), les arbres (100), la pierre (350) et les filons d’or (800 par case) sont limités. Leurs modèles disparaissent à épuisement. Les champs restent cultivables pour assurer la suite. Les ressources et capacités sont réglables dans `data/economie.json`. La mini-carte indique les gisements d’or en jaune.
6. La halle affiche le déficit exact de chaque ressource, les bâtiments inachevés et les recherches en attente. Le test `tests/test_recolte.gd` contrôle les livraisons, l’épuisement, le travail au champ, le moulin et les empreintes des états.

### Correctif M3 — Halle et caserne

- Placer le pointeur dans les 44 derniers pixels d’un bord de la fenêtre active fait défiler la carte. La caméra s’arrête quand le curseur sort de la fenêtre pendant la pause ou au survol des commandes.
- Une épée apparaît près de la souris au survol d’un ennemi. Les unités humaines tombées restent visibles huit secondes, sans occuper de case. Les tours et canons détruits disparaissent directement.
- Les maisons et la halle commencent en bois et chaume, dans un style librement inspiré du haut Moyen Âge. Leur aspect évolue avec les âges.
- Le passage à l’âge suivant demande une ferme et une caserne achevées, les ressources affichées et une file de recherche libre. Les bâtiments restent valables aux âges suivants. Les prérequis sont contrôlés par la simulation et par le panneau.

### Essai du jalon

1. Fermer l’ancienne partie puis lancer **Jouer**. Appuyer sur T pour sélectionner les soldats bleus.
2. Appuyer sur E pour voir la première tour rouge. Faire un clic droit sur la tour pour lancer l’assaut. Les défenseurs ripostent et les soldats engagent les adversaires proches. Un clic droit au sol donne un ordre de déplacement.
3. Appuyer sur V puis F et poser une ferme (80 bois, 20 pierres). Attendre la fin du chantier. Avec V puis C, construire une caserne (60 bois, 20 pierres). Cliquer sur la maison principale au drapeau bleu ou appuyer sur H. Le bouton gris devient vert quand les conditions sont remplies. Cliquer sur **Passer à l’âge 2** (90 nourriture, 40 bois). Attendre six secondes.
4. Cliquer sur la caserne pour former des troupes à cet endroit. B ouvre par défaut la première caserne terminée. Les files de soldats et de villageois partagent les places des maisons. Récolter les ressources nécessaires et agrandir le village.
5. Les quatre âges débloquent successivement les Veilleurs d’ambre, les Arcs des landes, les Courriers cuirassés et les Foudres de bronze. Ces dernières ont un bonus contre les tours. Acier trempé augmente les dégâts, Mailles rivetées réduit les dégâts reçus et Systèmes de visée augmente la portée des tirs.
6. Appuyer à nouveau sur E pour passer à la prochaine tour encore debout. La destruction des trois tours valide l’objectif de l’exercice. La partie reste ouverte.

### Architecture et limites

- `src/simulation/battle.gd` ajoute les équipes, les points de vie, les attaques au pas fixe, les pertes, la formation et les recherches. Les dégâts sont appliqués ensemble à la fin du pas. Les traits et boulets sont des effets visuels.
- `data/unites.json` et `data/technologies.json` contiennent les caractéristiques, coûts et durées en pas. Les bâtiments économiques restent dans `data/economie.json`.
- `src/simulation/world.gd` utilise désormais A* à coûts entiers avec distance de Manhattan. Les liens entre cases sont précalculés et invalidés lors des changements de bâtiments.
- Les garnisons défendent leurs positions. Elles ne développent pas de village. Les modes contre IA, la destruction générale des bases et la victoire par merveille restent prévus pour la suite.
- Tests complémentaires avec `tests/test_combat.gd` et `tests/test_progression.gd`. Ils couvrent les empreintes des assauts, les pertes, les refus d’achat, les déblocages, les bonus et l’objectif des trois tours. `tests/test_play.gd` contrôle également le recrutement et le ciblage à la souris.

### Mesure graphique

Lancer `godot --path . --script res://tests/mesure_200.gd` avec le rendu graphique. Essai local sous Windows, Godot 4.8 Compatibility, RTX 2070 SUPER, 1280 × 720. Sur cinq secondes après deux secondes de chauffe, 200 unités alliées dont 184 en allers-retours sur une case ont donné 63,2 images/s en moyenne et un 95e centile de 17,6 ms par image. Cette mesure courte n’établit pas 60 images/s constantes en bataille ou sur un autre PC.



## Historique M2 — Vue 3D du village

Le producteur a confirmé la sortie des villageois encerclés et la construction des maisons et des fermes. Pour tester la refonte, fermer la partie puis rouvrir **Jouer**. Les commandes restent identiques. Zoomer avec la molette, déplacer les soldats sur le pont, puis sélectionner un villageois et choisir Maison ou Ferme. Un modèle translucide montre le bâtiment avant le clic sur un emplacement vert.

La caméra orthographique a une inclinaison fixe de 43 degrés. La profondeur de la carte compense cette inclinaison pour conserver les coordonnées des clics et de la sélection de M2. La simulation reste en deux dimensions et en nombres entiers. Aucune physique 3D ne participe aux règles.

- `src/stage.gd` assure la caméra, l’éclairage, les ombres, les animations, le remplacement des chantiers et l’aperçu de placement.
- `src/geometry.gd` génère les maillages et regroupe les formes répétées avec MultiMesh.
- `src/land.gd` produit le terrain, les rives, les ponts et les ressources. `src/village_art.gd` définit les bâtiments et les personnages.
- `src/play.gd` conserve les commandes et les panneaux 2D. Le menu de pause et la mini-carte restent en 2D.

Le test `tests/test_vue_3d.gd` vérifie la correspondance entre écran et terrain à quatre zooms, l’aperçu et l’absence de modification de la simulation par le rendu. Le test de charge à 200 unités reste à réaliser.

## M2 — Le village

M1 validé sur le PC du producteur. Fermer la fenêtre de M1 et relancer **Jouer**. La carte conserve ses douze soldats. Quatre villageois orange commencent devant la halle au toit bleu.

1. Appuyer sur V ou cliquer sur Villageois pour les sélectionner. T reste réservé aux soldats.
2. Faire un clic droit sur des baies rouges, des pins, des rochers gris ou un gisement jaune pour récolter nourriture, bois, pierre ou or. Le travail commence à proximité du dépôt. Un nouvel ordre remplace la tâche en cours.
3. Choisir Maison (M) ou Ferme (F), puis cliquer sur un emplacement vert. Un clic droit annule la pose. Un clic droit sur le chantier avec des villageois reprend les travaux. Plusieurs ouvriers accélèrent la construction.
4. Appuyer sur R pour recruter à la halle. Chaque villageois coûte 40 nourritures et se forme en cinq secondes. La file réserve les places. H recentre sur la halle.

Une maison coûte 60 bois et ajoute cinq places. Une ferme coûte 80 bois et 20 pierres. Les règles de récolte de M2 ont été remplacées au M3.

### Correctif M2 — Construction et circulation

Sélectionner un villageois orange ou appuyer sur V ouvre le panneau **Construire** en bas à droite. Cliquer sur Maison ou Ferme, puis sur un emplacement vert. Le texte près du curseur indique si le terrain est libre. Un clic droit annule la pose.

Quand un villageois est encerclé, les alliés au repos se décalent en chaîne depuis une case libre. Le test `tests/test_passage.gd` reproduit deux rangées de douze soldats au total et contrôle quatre directions de sortie, les réservations et le déterminisme. Le scénario de commandes teste aussi le panneau et la construction à la souris.

### Architecture et vérification

Les règles économiques de `src/simulation/village.gd` étendent la simulation de M1. Les coûts, durées en pas et rendements se règlent dans `data/economie.json`. Le rendu de la halle, des maisons, des fermes et des gisements se trouve dans `src/village_art.gd`.

Le scénario `tests/test_village.gd` rejoue deux fois la récolte, le refus d’un chantier invalide, les dépenses, la construction et le recrutement. Les empreintes finales doivent correspondre. `tests/test_play.gd` vérifie les raccourcis et les clics. L’objectif de performance avec 200 unités reste à mesurer.

Prochaine étape après validation du producteur — M3, combats, familles militaires, âges et technologies.

## Historique M1 — Le gué d’Ambre

Le raccourci **Jouer** ouvre directement la carte. Fermer d’abord toute ancienne fenêtre du jeu. L’exercice comprend douze soldats, des bosquets, des rochers et une rivière traversée par quatre ponts. Aucune économie ni attaque à ce stade.

1. Cliquer sur un soldat ou tracer un rectangle avec le bouton gauche. Maj permet de modifier la sélection et T sélectionne les douze soldats.
2. Cliquer avec le bouton droit sur un pré. Les cercles indiquent les places visées. Essayer de passer sur l’autre rive en cliquant à droite du pont. Les alliés peuvent faire un pas de côté pour libérer un passage.
3. Déplacer la vue avec les flèches, ZQSD ou le bouton central maintenu. La molette zoome vers le curseur. Espace recentre sur le premier soldat sélectionné ou le premier du groupe.
4. Sur la mini-carte, le clic gauche déplace la vue et le clic droit donne un ordre.
5. F1 met en pause et affiche le titre. Entrée y affiche les crédits. F1 reprend la marche. Sur la carte, Échap désélectionne puis quitte si la sélection est vide.

### Fonctionnement et validation

La scène `src/play.tscn` affiche le terrain de `src/land.gd` mis en cache et interpole les positions des unités. Le script `src/simulation/world.gd` gère une grille de 64 × 48, un générateur entier de graine initiale 1777, 20 pas par seconde et 1 024 subdivisions par case. La recherche en largeur traite quatre directions dans un ordre fixe. Chaque marcheur réserve ses cases de départ et d’arrivée. La simulation ne dépend ni de la caméra ni du moteur physique.

Tests Godot de la sélection, du zoom, de la pause et du déplacement. Deux mondes reçoivent les mêmes ordres avec contrôle des empreintes et des collisions. Les essais portent sur douze unités. Les embouteillages de grands groupes restent à évaluer, ainsi que l’objectif de 60 images par seconde avec 200 unités. Aucun test réseau au M1.

M2 réalisé après validation.

## M0 — Historique

Godot 4.8 stable standard, GDScript et rendu 2D Compatibility. Le moteur fonctionne déjà sur le Bureau du producteur. Aucun téléchargement, compte ni achat nécessaire. Git 2.56.1 suit les fichiers du projet.

L’accueil dessine une forteresse et son paysage par code. Au M0, seul cet accueil était accessible. La fenêtre de référence mesure 1280 × 720 et conserve les proportions de l’illustration.

Si le raccourci local devient invalide, ouvrir Godot 4.8, choisir **Importer**, sélectionner `project.godot`, puis ouvrir le projet et appuyer sur **F5**. Le raccourci est propre à ce PC et reste hors du dépôt.

## Architecture retenue

- `src/main.tscn` et `src/main.gd` contiennent la scène d’accueil et les commandes de présentation.
- `src/simulation/` contient un état indépendant de l’affichage. Décision initiale pour M1 : 20 pas par seconde, 1 024 subdivisions entières par case, générateur à graine explicite, identifiants stables et départage déterministe des chemins équivalents.
- `src/network/` recevra le mode lockstep pour 2 à 4 joueurs. Chaque pair avancera sur les mêmes commandes triées par pas, joueur et numéro de séquence. Les empreintes périodiques de l’état permettront de détecter les divergences.
- `data/` contient les définitions JSON modifiables et un fichier par civilisation dans `data/civilisations/`.
- `assets/` regroupera les créations visuelles et sonores accompagnées de leurs licences.
- `tests/` contient les tests exécutables par Godot.

## Vérification de M0

Le lancement graphique Windows et le scénario clavier automatisé ont été testés. Pour reproduire le test, consulter AGENTS.md. Dans l’environnement isolé, Godot signale un accès impossible à certains dossiers système pendant l’importation et au magasin de certificats Windows pendant les tests. Le lancement local fonctionne. Les connexions réseau restent à vérifier avant le multijoueur.

Objectif futur à mesurer sur une configuration documentée : 60 images par seconde avec 200 unités visibles. Le test de l’accueil ne mesure pas cet objectif.

## Suite convenue

1. M1 réalisé. Carte, caméra, sélection, déplacements, recherche de chemin et évitement dans la simulation déterministe.
2. M2. Village, récolte de nourriture, bois, pierre et or, construction et production.
3. M3 réalisé. Combat, quatre familles militaires, quatre âges et technologies.
4. M4 réalisé. Ottomans et Français jouables à partir des données. En attente de validation avant M5.

Le cahier des charges s’interrompt à M5. Restent à planifier les Habsbourg d’Espagne, les Germains du Saint-Empire et les Chinois, le brouillard, les groupes, les victoires par destruction ou merveille, l’IA à trois difficultés, l’escarmouche, le multijoueur, les sauvegardes, le son et les tests de charge.
