# Les Marches d’Ambre

Nom de travail d’un jeu original de stratégie médiévale et Renaissance sur PC Windows.

## M0 — Socle technique

Godot 4.8 stable standard, GDScript et rendu 2D Compatibility. Le moteur fonctionne déjà sur le Bureau du producteur. Aucun téléchargement, compte ni achat nécessaire. Git 2.56.1 suit les fichiers du projet.

L’accueil dessine une forteresse et son paysage par code. Le jeu ne contient encore aucune partie jouable. La fenêtre de référence mesure 1280 × 720 et conserve les proportions de l’illustration.

## Lancement sous Windows

1. Ouvrir `C:\Jeux\MonRTS`.
2. Double-cliquer sur **Jouer**.
3. Appuyer sur **Entrée** pour voir les crédits, puis à nouveau pour revenir.
4. Appuyer sur **Échap** pour fermer la fenêtre.

Si le raccourci local devient invalide, ouvrir Godot 4.8, choisir **Importer**, sélectionner `project.godot`, puis ouvrir le projet et appuyer sur **F5**. Le raccourci est propre à ce PC et reste hors du dépôt.

## Architecture retenue

- `src/main.tscn` et `src/main.gd` contiennent la scène d’accueil et les commandes de présentation.
- `src/simulation/` recevra un état indépendant de l’affichage. Décision initiale pour M1 : 20 pas par seconde, 1 024 subdivisions entières par case, générateur à graine explicite, identifiants stables et départage déterministe des chemins équivalents.
- `src/network/` recevra le mode lockstep pour 2 à 4 joueurs. Chaque pair avancera sur les mêmes commandes triées par pas, joueur et numéro de séquence. Les empreintes périodiques de l’état permettront de détecter les divergences.
- `data/` contiendra les définitions JSON modifiables. Au M4, un fichier par civilisation définira les bonus et les trois exclusivités. Le chargement devra découvrir ces fichiers sans liste codée en dur.
- `assets/` regroupera les créations visuelles et sonores accompagnées de leurs licences.
- `tests/` contient les tests exécutables par Godot.

## Vérification de M0

Le lancement graphique Windows et le scénario clavier automatisé ont été testés. Pour reproduire le test, consulter AGENTS.md. Dans l’environnement isolé, Godot signale un accès impossible à certains dossiers système pendant l’importation et au magasin de certificats Windows pendant les tests. Le lancement local fonctionne. Les connexions réseau restent à vérifier avant le multijoueur.

Objectif futur à mesurer sur une configuration documentée : 60 images par seconde avec 200 unités visibles. Le test de l’accueil ne mesure pas cet objectif.

## Suite convenue

1. M1 après validation de M0. Carte, caméra, sélection, déplacements, recherche de chemin et évitement dans la simulation déterministe.
2. M2. Village, récolte de nourriture, bois, pierre et or, construction et production.
3. M3. Combat, quatre familles militaires, quatre âges et technologies.
4. M4. Ottomans et Français jouables à partir des données.

Le cahier des charges s’interrompt à M5. Restent à planifier les Habsbourg d’Espagne, les Germains du Saint-Empire et les Chinois, la minimap, le brouillard, les groupes, les victoires par destruction ou merveille, l’IA à trois difficultés, l’escarmouche, le multijoueur, les sauvegardes, le son et les tests de charge.
