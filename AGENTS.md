# Repository Guidelines

## Organisation du projet

Ouvrir `project.godot` avec Godot 4.8 standard. La scène de démarrage est `src/play.tscn`. Son script `src/play.gd` gère uniquement la présentation. Placer les règles dans `src/simulation/`, les échanges entre joueurs dans `src/network/`, les définitions JSON dans `data/` et les ressources graphiques et sonores dans `assets/`. Conserver les tests dans `tests/`.

## Lancement et contrôles

Depuis la racine, avec l’exécutable Godot accessible sous le nom `godot` :

- `godot --editor --path .` ouvre le projet.
- `godot --path .` lance le jeu.
- `godot --headless --path . --script res://tests/test_accueil.gd` vérifie l’accueil, les crédits, le retour et la fermeture.
- `godot --headless --path . --script res://tests/test_world.gd` compare deux simulations et contrôle les déplacements.
- `godot --headless --path . --script res://tests/test_play.gd` vérifie les interactions sur la carte.

Aucun modèle d’export n’est requis pour ces commandes. Le raccourci local `Jouer` dépend du chemin du moteur sur le PC du producteur.

## Conventions de code

Utiliser des tabulations en GDScript. Nommer les fichiers, fonctions et variables en `snake_case`, les classes en `PascalCase` et les constantes en `MAJUSCULES`. Préférer les types explicites aux valeurs Variant ambiguës. Vérifier les diagnostics de Godot. Aucun formateur externe n’est configuré.

La simulation doit rester indépendante du rendu et de la physique Godot. Utiliser des entiers à échelle fixe, une graine explicite et un ordre de traitement stable.

## Tests et contributions

Nommer les scénarios `tests/test_<fonction>.gd`. Utiliser le lanceur natif SceneTree et quitter avec un code non nul en cas d’échec. Pour une modification de simulation, rejouer les mêmes commandes avec la même graine et comparer les empreintes des états.

Rédiger les commits à l’impératif avec le jalon, par exemple `M0 - Initialiser le projet Godot`. Indiquer dans chaque demande de fusion les changements, les vérifications, les tickets liés éventuels et une capture pour les modifications visuelles.

Mettre à jour `PROJET.md` et créer un commit par jalon. Attendre la validation du producteur avant le jalon suivant.
