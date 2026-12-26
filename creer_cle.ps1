# Crée ta clé personnelle de signature pour le Play Store. À lancer une seule fois.
# Le mot de passe est demandé ici, sur ton PC : ne le donne à personne.
$dossier = Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'Akwaba-cle'
$cle = "$dossier\akwaba-upload.keystore"
$keytool = 'C:\Lab\GameDev\android-tools\jdk17\bin\keytool.exe'

if (Test-Path $cle) { "La clé existe déjà : $cle"; exit 0 }

function Lire([string]$texte) { [Net.NetworkCredential]::new('', (Read-Host $texte -AsSecureString)).Password }
do {
    $mdp = Lire 'Choisis un mot de passe (8 caractères minimum)'
    $ok = $mdp.Length -ge 8 -and $mdp -ceq (Lire 'Retape le même mot de passe')
    if (-not $ok) { 'Trop court ou différent. Recommence.' }
} until ($ok)

New-Item -ItemType Directory -Force $dossier | Out-Null
$env:AKWABA_MDP = $mdp   # passé par variable pour ne pas apparaître dans la ligne de commande
& $keytool -genkeypair -keystore $cle -storetype PKCS12 -alias akwaba -keyalg RSA -keysize 4096 -validity 10950 `
    '-storepass:env' AKWABA_MDP -dname 'CN=Bleu Serge Alain, O=Akwaba Mahjong, C=CI'
$code = $LASTEXITCODE
Remove-Item Env:AKWABA_MDP
if ($code -or -not (Test-Path $cle)) { Write-Error 'La clé n''a pas été créée.'; exit 1 }
"Clé créée : $cle"
'IMPORTANT : copie ce fichier sur une clé USB ou un Drive privé, et note le mot de passe.'
