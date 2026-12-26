# Crée build\AkwabaMahjong.aab, le fichier à envoyer sur le Play Store (vraies publicités).
# Chaque envoi sur le Play Store demande un -Code plus grand que le précédent.
param([Parameter(Mandatory)][string]$Version, [Parameter(Mandatory)][int]$Code)
$cle = Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'Akwaba-cle\akwaba-upload.keystore'
if (-not (Test-Path $cle)) { Write-Error 'Lance d''abord creer_cle.ps1.'; exit 1 }
$mdp = [Net.NetworkCredential]::new('', (Read-Host 'Mot de passe de ta clé' -AsSecureString)).Password
& "$PSScriptRoot\exporter_apk.ps1" -Version $Version -Code $Code -Public -Aab -Keystore $cle -Alias 'akwaba' -Password $mdp
exit $LASTEXITCODE
