extends RefCounted
## Tout ce qui se règle sans toucher au reste du jeu.

## Aides offertes au départ de chaque nouveau niveau (minimum garanti).
const FREE_HELPS := 3
## Aides gagnées en regardant une publicité jusqu'au bout.
const AD_REWARD := 3

## Bloc d'annonces AdMob « Avec récompense » (ca-app-pub-…/…).
## Utilisé seulement dans la version publique (exporter_apk.ps1 -Public). Les autres versions
## affichent les publicités de test de Google : cliquer sur ses propres vraies publicités
## peut faire fermer le compte AdMob.
## L'ID d'application (ca-app-pub-…~…) se règle dans project.godot, admob/general/android/app_id.
const AD_UNIT_ANDROID := "ca-app-pub-7615396021754499/1656812427"
## Vrai si le jeu vise les enfants de moins de 13 ans (règles publicitaires spéciales).
const FOR_CHILDREN := false

## Contact du développeur. Une ligne vide n'est pas affichée dans le jeu.
const DEVELOPER := "Bleu Serge Alain"
const CONTACT := {
	"email": "realsergealain@gmail.com",       # exemple : contact@exemple.com
	"whatsapp": "2250711113420",    # numéro international sans + ni espaces : 2250700000000
	"instagram": "",   # pseudo sans @
	"tiktok": "",      # pseudo sans @
	"facebook": "",    # adresse complète de la page
}

## Progression : [plateau, nombre de symboles]. L'ordre vient d'une mesure du taux
## de réussite d'un joueur qui choisit ses paires au hasard (de 90 % à 30 %).
const LEVELS := [
	[1, 16], [1, 12], [1, 7], [6, 5], [7, 5],
	[2, 16], [6, 7], [3, 12], [4, 16], [7, 12], [2, 7], [3, 9],
	[7, 9], [6, 16], [2, 9], [6, 9], [8, 12], [5, 5], [5, 7], [8, 16],
]
## Après le dernier niveau de la liste, ces plateaux tournent sans fin.
const EXPERT := [[5, 12], [8, 16], [5, 16], [5, 9]]


static func level_setup(level: int) -> Array:
	if level <= LEVELS.size():
		return LEVELS[level - 1]
	return EXPERT[(level - LEVELS.size() - 1) % EXPERT.size()]


static func difficulty(level: int) -> Array:
	if level <= 5:
		return ["Facile", Color("7be495")]
	if level <= 12:
		return ["Moyen", Color("ffd257")]
	if level <= LEVELS.size():
		return ["Difficile", Color("ff9a3d")]
	return ["Expert", Color("ff6b5e")]
