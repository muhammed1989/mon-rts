# Origine et licences

- Moteur [Godot](https://godotengine.org/license/) sous licence MIT. M0 utilise l’exécutable déjà installé. Avant de distribuer une version exportée, inclure les mentions du moteur et de ses dépendances selon le [guide des licences Godot](https://docs.godotengine.org/en/stable/about/complying_with_licenses.html).
- [Git](https://git-scm.com/about/free-and-open-source) sous licence GPL v2, utilisé uniquement pour le développement.
- L’illustration de l’accueil est originale. Le script `src/main.gd` la dessine avec des formes géométriques. Le texte utilise la police intégrée à Godot.

Pour toute nouvelle ressource externe, indiquer son chemin, son auteur, son origine, sa licence et les modifications effectuées.

Les soldats, la carte, le décor et les éléments de commande de M1 sont des dessins originaux générés par les scripts du projet.

M2 utilise des formes originales dessinées par le jeu pour les villageois, la halle, les chantiers, les maisons, les fermes, les baies et les gisements. Aucun fichier externe supplémentaire.

Tous les modèles 3D de M2 et leurs couleurs sont générés par les scripts du projet avec Godot (MIT). Aucun modèle, matériau ou fichier de texture externe n’est utilisé.

M3 ajoute les variantes militaires, la tour, le cheval, l’arc, le canon et les effets de tir. Ils sont générés par les scripts du jeu sans importer de ressources externes.

La halle à beffroi, le moulin et les pictogrammes de récolte sont dessinés par le code du jeu, sans ressource externe.

La scierie, le dépôt minier et le manoir sont créés par le jeu. Les miniatures de construction sont des vues des modèles 3D générées localement par Godot, sans image externe.

M4 réutilise le paysage original du jeu. Les écussons, les variantes des troupes, la grange et le caravansérail sont générés par les scripts du projet sans asset externe.

## Audio M4

La musique et les trois bruitages de `assets/audio/` ont été générés pour ce projet avec Sound d’OpenAI. Les [conditions d’utilisation d’OpenAI](https://openai.com/policies/terms-of-use/) s’appliquent aux générations. Aucune licence tierce de banque sonore ni licence Creative Commons revendiquée. Le morceau instrumental `village.wav` a été raccordé pour tourner en boucle. Les effets `marche.wav`, `chantier.wav` et `cloche.wav` ont été séparés et adoucis aux extrémités.

Le producteur a fourni `Sancak_TR_120.zip` pour intégration au jeu. Les 120 WAV ont été réunis sans réencodage des échantillons dans `assets/audio/sancak.wav`. Le catalogue `data/sancak.json` reprend les répliques de `Sancak_Replikleri.csv`. Aucune licence de redistribution distincte n’a été fournie avec l’archive. Vérifier les droits avant diffusion publique.
