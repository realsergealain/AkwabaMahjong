<p align="center">
  <img src="docs/banniere.jpg" alt="Akwaba Mahjong" width="800">
</p>

# Akwaba Mahjong

Un jeu de **mahjong solitaire aux couleurs de la Côte d'Ivoire**, pour téléphone Android. On associe des tuiles identiques (mangue, cacao, djembé, alloco, éléphant…) jusqu'à vider le plateau.

**Télécharger et jouer : [realsergealain.github.io/AkwabaMahjong](https://realsergealain.github.io/AkwabaMahjong/)**

Créé par **Bleu Serge Alain** ([@realsergealain](https://github.com/realsergealain)). Version actuelle : **1.5.0** (bêta).

<p align="center">
  <img src="docs/capture_1.webp" alt="Accueil" width="200">
  <img src="docs/capture_2.webp" alt="Partie en cours, niveau moyen" width="200">
  <img src="docs/capture_4.webp" alt="Niveau difficile" width="200">
  <img src="docs/capture_5.webp" alt="Niveau réussi" width="200">
</p>

[Voir la vidéo de présentation (30 s)](store/video/AkwabaMahjong-pub-telephone.mp4)

## Sommaire

- [Le jeu](#le-jeu)
- [Installer le jeu sur Android](#installer-le-jeu-sur-android)
- [Ouvrir le projet dans Godot](#ouvrir-le-projet-dans-godot)
- [Organisation des fichiers](#organisation-des-fichiers)
- [Régler le jeu](#régler-le-jeu)
- [Fabriquer l'APK](#fabriquer-lapk)
- [Publicités AdMob](#publicités-admob)
- [Refaire les images, les sons et la vidéo](#refaire-les-images-les-sons-et-la-vidéo)
- [Mettre à jour le site](#mettre-à-jour-le-site)
- [État du projet](#état-du-projet)
- [Contact](#contact)
- [Droits et licences](#droits-et-licences)

## Le jeu

### Règles

1. Touche deux tuiles qui portent **le même symbole** : elles disparaissent.
2. Une tuile est **libre** si rien n'est posé dessus et si son côté gauche ou son côté droit est dégagé. Les tuiles bloquées sont grisées.
3. Le niveau est gagné quand le plateau est vide.

Chaque plateau est construit avec au moins une solution : on peut toujours gagner, à condition de choisir les bonnes paires.

### Contenu

- **16 symboles** : mangue, éléphant, cacao, ananas, djembé, noix de cola, hibiscus, banane plantain, poisson, bijou en or, noix de coco, pagne, café, palmier, alloco, piment.
- **8 formes de plateau**, de 1 à 4 couches de tuiles et plus de difficulté au fil des niveaux.
- **Combos** et score, de 1 à 3 étoiles selon le nombre d'aides utilisées.
- Un **proverbe** à chaque victoire.
- Musique de balafon et effets sonores originaux.
- Réglages : sons, musique, vibrations, contact du développeur.
- Le jeu fonctionne **sans connexion** ; internet ne sert qu'aux publicités.

### Difficulté

| Niveaux | Difficulté |
|---|---|
| 1 à 5 | Facile |
| 6 à 12 | Moyen |
| 13 à 20 | Difficile |
| 21 et plus | Expert (sans fin) |

### Aides

| Aide | Effet |
|---|---|
| Mélanger | Redistribue les symboles des tuiles restantes |
| Indice | Montre une paire possible |
| Annuler | Revient en arrière d'une paire |

Le joueur a au moins **3 aides de chaque** au début d'un nouveau niveau. Quand il n'en a plus, il peut regarder une publicité pour en gagner 3.

## Installer le jeu sur Android

Android 7.0 ou plus récent, environ 73 Mo.

1. Ouvre [le site du jeu](https://realsergealain.github.io/AkwabaMahjong/) avec Chrome sur ton téléphone.
2. Touche **Télécharger le jeu**, puis ouvre le fichier `AkwabaMahjong.apk`.
3. Android demande d'autoriser l'installation depuis cette source, car le jeu ne vient pas du Play Store. Accepte, puis touche **Installer**.

Une nouvelle version s'installe par-dessus l'ancienne : la progression est gardée.

## Ouvrir le projet dans Godot

Il faut **Godot 4.7.2** (version standard, pas .NET), à prendre sur [godotengine.org](https://godotengine.org/download).

```sh
git clone https://github.com/realsergealain/AkwabaMahjong.git
```

1. Lance Godot, choisis **Importer**, puis le fichier `project.godot`.
2. Attends la fin de l'importation des images (seulement la première fois).
3. Appuie sur **F5** pour jouer.

Sur PC, la publicité est remplacée par un écran de test : aucun compte AdMob n'est nécessaire pour développer.

## Organisation des fichiers

```text
main.tscn, main.gd        Écrans, menus, score, aides, sauvegarde
scripts/
  config.gd               Tous les réglages : niveaux, aides, contact, publicité
  board_logic.gd          Règles du mahjong et création des plateaux, sans affichage
  board_view.gd           Affichage du plateau, touches, animations
  tile_view.gd            Dessin d'une tuile
  ads.gd                  Publicités récompensées et consentement
  ui.gd                   Boutons, textes et images communs
assets/                   Images et sons utilisés par le jeu
art_src/                  Programmes qui créent ces images et ces sons
addons/admob/             Module AdMob pour Godot (Poing Studios)
exporter_apk.ps1          Fabrique l'APK
creer_cle.ps1             Crée la clé de signature du Play Store
exporter_playstore.ps1    Fabrique le fichier .aab du Play Store
store/
  GUIDE_PLAY_STORE.md     Étapes pour publier sur le Play Store
  images/                 Icône, bannière et captures
  site_modele.html        Modèle de la page de téléchargement
  construire_site.py      Fabrique le site à partir du modèle et de l'APK
  video/                  Vidéo publicitaire et ses sources
docs/                     Images de ce README
```

**Branches du dépôt**

- `main` : le code du jeu (cette page).
- `gh-pages` : le site de téléchargement, avec l'APK publié.

## Régler le jeu

Presque tout se change dans [`scripts/config.gd`](scripts/config.gd), sans toucher au reste :

| Réglage | Rôle |
|---|---|
| `FREE_HELPS` | Aides garanties au début d'un nouveau niveau |
| `AD_REWARD` | Aides gagnées avec une publicité |
| `LEVELS` | Plateau et nombre de symboles de chaque niveau |
| `EXPERT` | Plateaux qui tournent après le niveau 20 |
| `AD_UNIT_ANDROID` | Bloc d'annonces AdMob |
| `DEVELOPER`, `CONTACT` | Nom et contacts affichés dans le jeu |

Les formes de plateau sont dans `LAYOUTS`, au début de [`scripts/board_logic.gd`](scripts/board_logic.gd).

## Fabriquer l'APK

Les scripts sont prévus pour Windows et PowerShell 7. Il faut :

- Godot 4.7.2 et ses **modèles d'export Android** ;
- un **JDK 17** ;
- le **SDK Android** (plateforme 36, build-tools 36.1.0) ;
- une clé de signature de test (`debug.keystore`).

Les emplacements sont écrits au début de `exporter_apk.ps1` (`$tools` et `$godot`) : adapte-les à ton PC.

```powershell
# Version de test : publicités de test de Google
.\exporter_apk.ps1 -Version 1.5.1 -Code 7

# Version publique : vraies publicités
.\exporter_apk.ps1 -Version 1.5.1 -Code 7 -Public
```

Le résultat est dans `build\`. Le numéro `-Code` doit **augmenter à chaque version**, sinon Android refuse la mise à jour.

Pour le Play Store, suis [`store/GUIDE_PLAY_STORE.md`](store/GUIDE_PLAY_STORE.md).

> **Clés de signature :** ne les mets jamais dans ce dépôt et garde une copie en lieu sûr. Sans la même clé, il est impossible de mettre à jour un jeu déjà installé.

## Publicités AdMob

Le jeu affiche seulement des **publicités récompensées**, quand le joueur le demande.

- Version de test et PC : aucune vraie publicité.
- Version publique (`-Public`) : vraies publicités, avec demande de consentement quand la loi l'impose.
- **Ne clique jamais sur tes propres vraies publicités** : AdMob peut fermer le compte. Déclare ton téléphone comme appareil de test.
- Si tu réutilises ce code, remplace les identifiants AdMob par les tiens dans `scripts/config.gd`, `project.godot` et `exporter_apk.ps1`.

## Refaire les images, les sons et la vidéo

Tout est créé par programme, donc modifiable. Il faut Node.js, Google Chrome, Python 3 et ffmpeg.

```powershell
node art_src/build.js                 # toutes les images du jeu
python art_src/audio.py               # musique et effets sonores

cd store/video
python son.py son.wav                 # musique et voix de la vidéo
node rendu.mjs video AkwabaMahjong-pub-30s.mp4 son.wav
```

La vidéo utilise la police Cooper Black, installée avec Microsoft Office. Le texte de la voix off est dans `store/video/voix/texte.txt`.

## Mettre à jour le site

Le dossier `store/site` contient une copie de la branche `gh-pages`. La première fois :

```powershell
git clone -b gh-pages https://github.com/realsergealain/AkwabaMahjong.git store/site
```

Ensuite, à chaque nouvelle version (il faut Python et `pip install pillow`) :

```powershell
.\exporter_apk.ps1 -Version 1.5.1 -Code 7 -Public
python store/construire_site.py
git -C store/site add -A
git -C store/site commit -m "Akwaba Mahjong 1.5.1"
git -C store/site push origin gh-pages
```

## État du projet

- [x] Jeu Android complet, téléchargeable sur le site
- [x] Publicités récompensées intégrées
- [x] Dossier Play Store préparé (textes, images, confidentialité)
- [ ] Publication sur le Play Store
- [ ] Version jouable sur iPhone dans le navigateur

## Contact

Une idée, un bug, une question ?

- Email : [realsergealain@gmail.com](mailto:realsergealain@gmail.com)
- WhatsApp : [+225 07 11 11 34 20](https://wa.me/2250711113420)
- Ou ouvre une [issue](https://github.com/realsergealain/AkwabaMahjong/issues) sur ce dépôt.

## Droits et licences

© 2026 Bleu Serge Alain. Tous droits réservés : le code, les images, les sons et le nom du jeu ne peuvent pas être republiés sans autorisation.

Éléments d'autres auteurs :

- [Godot Engine](https://godotengine.org/license), licence MIT
- [Module AdMob de Poing Studios](https://github.com/poingstudios/godot-admob-plugin), licence MIT ([texte](addons/admob/LICENSE))
