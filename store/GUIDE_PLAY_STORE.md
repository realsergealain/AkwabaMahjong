# Publier Akwaba Mahjong sur le Play Store

## 1. Mettre le site en ligne

Le dossier `store/site` est un site complet, prêt à envoyer tel quel :

- `index.html` : la page du jeu, avec le téléchargement de l'APK.
- `confidentialite.html` : la politique de confidentialité. C'est cette adresse qu'il faut donner à Google.
- `app-ads.txt` : prouve à AdMob que tu es bien le propriétaire du jeu. Il doit être à la racine du site.

Solution gratuite : un compte GitHub, un dépôt public nommé `tonpseudo.github.io`, et tout le contenu de `store/site` dedans. L'adresse sera `https://tonpseudo.github.io`. Dans la fiche Play Store, mets cette même adresse comme site web du développeur.

## 2. Créer ta clé, puis le fichier à envoyer

Dans PowerShell, une seule fois :

    C:\Lab\GameDev\LAB\akwaba-mahjong\creer_cle.ps1

Puis pour chaque version :

    C:\Lab\GameDev\LAB\akwaba-mahjong\exporter_playstore.ps1 -Version 1.4.0 -Code 5

Le fichier est `build\AkwabaMahjong.aab`. Augmente `-Code` de 1 à chaque nouvel envoi.

Sauvegarde le dossier `Documents\Akwaba-cle` ailleurs que sur ce PC. Accepte la « signature d'application Play » proposée par Google : elle permet de remplacer ta clé si tu la perds.

## 3. Fiche du jeu

**Nom** (30 caractères maximum)

    Akwaba Mahjong

**Description courte** (80 caractères maximum)

    Le mahjong solitaire aux couleurs de la Côte d'Ivoire. Détends-toi et joue !

**Description complète**

    Akwaba ! Bienvenue dans un mahjong solitaire pas comme les autres, aux couleurs de la Côte d'Ivoire.

    Trouve les paires de tuiles identiques et vide le plateau. Mangue, cacao, djembé, éléphant, pagne, alloco : chaque tuile raconte un petit bout du pays.

    COMMENT JOUER
    • Touche deux tuiles identiques pour les retirer.
    • Une tuile est libre si rien ne la couvre et si un de ses côtés est dégagé.
    • Vide le plateau pour gagner jusqu'à 3 étoiles.

    CE QUI T'ATTEND
    • 16 symboles ivoiriens dessinés pour le jeu
    • De grandes tuiles faciles à lire
    • Des niveaux de Facile à Expert, sans fin
    • Des combos pour faire grimper ton score
    • Des indices, des mélanges et des retours en arrière
    • Une musique originale inspirée du balafon
    • Un proverbe à chaque victoire
    • Pas de compte, et on peut jouer sans connexion

    Les publicités sont facultatives : tu les regardes seulement si tu veux des aides en plus.

    Une idée ou un problème ? Écris-moi depuis les réglages du jeu.

    Créé en Côte d'Ivoire par @realsergealain.

**Catégorie** : Jeux, puis Jeux de société (ou Casse-tête).

**Images**, dans `store/images` : `icone_512.png`, `banniere_1024x500.png`, et les captures `capture_1` à `capture_5`.

## 4. Questionnaires de la Play Console

| Question | Réponse |
|---|---|
| Contient des annonces | Oui |
| Utilise un identifiant publicitaire | Oui, pour la publicité |
| Accès à l'application | Tout est accessible sans identifiant |
| Public cible | 13 ans et plus (coche 13-15, 16-17, 18 et plus) |
| Classification du contenu | Jeu, sans violence, sexe, drogue ni jeu d'argent |
| Achats intégrés | Non |

Ne coche pas les tranches de moins de 13 ans : cela impose des règles publicitaires spéciales pour les enfants, que le jeu ne suit pas.

**Sécurité des données**

- Collecte ou partage de données : **oui**, à cause d'AdMob.
- Types : position approximative, interactions avec l'application, diagnostics, identifiants de l'appareil. Collectés et partagés.
- Raisons : publicité ou marketing, analyse, prévention de la fraude.
- Données chiffrées pendant le transfert : oui.
- Le niveau, les étoiles et les réglages restent sur le téléphone : ils ne sont pas à déclarer.

Compare avec la page officielle de Google avant de valider, car elle peut changer : https://developers.google.com/admob/android/privacy/play-data-disclosure

## 5. Dans AdMob

1. **Confidentialité et messages** : crée le message pour le règlement européen, choisis Akwaba Mahjong, et colle l'adresse de ta page.
2. **Paramètres de l'application** : quand le jeu est publié, associe-le à sa fiche Play Store. Avant ça, les vraies pubs restent limitées.
3. **Appareils de test** : ajoute ton téléphone avant d'installer la version publique, pour ne jamais voir tes propres vraies pubs.

## 6. Ordre conseillé

1. Tester l'APK sur ton téléphone.
2. Mettre le site en ligne.
3. Ouvrir le compte Play Console (25 $) et faire vérifier ton identité.
4. Créer la clé et le fichier AAB.
5. Lancer le test fermé avec tes testeurs. Pour un compte personnel récent, Google demande en général 12 testeurs pendant 14 jours : la Play Console affiche la règle exacte.
6. Demander l'accès à la production, puis publier.
