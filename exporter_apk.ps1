# Exporte build\AkwabaMahjong.apk avec les publicités de test de Google.
# Option -Public : vraies publicités (build\AkwabaMahjong-public.apk). Ne jamais cliquer dessus soi-même.
param([string]$Version = '1.4.0', [int]$Code = 5, [switch]$Public,
    [switch]$Aab, [string]$Keystore, [string]$Alias = 'androiddebugkey', [string]$Password = 'android')   # voir exporter_playstore.ps1
$tools = 'C:\Lab\GameDev\android-tools'
$godot = 'C:\Lab\GameDev\godot.exe'
$project = $PSScriptRoot
$apk = "$project\build\AkwabaMahjong$(if ($Public) { '-public' }).apk"
if ($Aab) { $apk = "$project\build\AkwabaMahjong.aab" }
if (-not $Keystore) { $Keystore = "$tools\debug.keystore" }

# Les réglages d'export sont réécrits à chaque fois : l'éditeur Godot peut rester ouvert.
function Set-Lines([string]$file, $values, [string]$separator) {
    $text = [IO.File]::ReadAllText($file)
    foreach ($key in $values.Keys) {
        $pattern = '(?m)^' + [regex]::Escape($key) + '\s*=[^\r\n]*'
        if ($text -notmatch $pattern) { throw "Réglage introuvable dans ${file} : $key" }
        $line = "$key$separator$($values[$key])"
        $text = [regex]::Replace($text, $pattern, { $line })
    }
    [IO.File]::WriteAllText($file, $text)
}

$t = $tools -replace '\\', '/'
Set-Lines "$env:APPDATA\Godot\editor_settings-4.7.tres" @{
    'export/android/java_sdk_path'    = "`"$t/jdk17`""
    'export/android/android_sdk_path' = "`"$t/sdk`""
    'export/android/debug_keystore'   = "`"$t/debug.keystore`""
} ' = '
Set-Lines "$project\export_presets.cfg" @{
    'export_path'                                 = '"build/AkwabaMahjong.apk"'
    'custom_features'                             = $(if ($Public) { '"pubs_reelles"' } else { '""' })
    'architectures/armeabi-v7a'                   = 'true'
    'version/code'                                = "$Code"
    'version/name'                                = "`"$Version`""
    'package/unique_name'                         = '"com.realsergealain.akwabamahjong"'
    'package/name'                                = '"Akwaba Mahjong"'
    'launcher_icons/main_192x192'                 = '"res://assets/android_192.png"'
    'launcher_icons/adaptive_foreground_432x432'  = '"res://assets/android_fg.png"'
    'launcher_icons/adaptive_background_432x432'  = '"res://assets/android_bg.png"'
    'splash_screen/background_color'              = 'Color(0.0235, 0.1608, 0.1216, 1)'
    'permissions/vibrate'                         = 'true'
    'permissions/internet'                        = 'true'
    'permissions/access_network_state'            = 'true'
    'gradle_build/use_gradle_build'               = 'true'
    'gradle_build/export_format'                  = $(if ($Aab) { '1' } else { '0' })
    'gradle_build/compress_native_libraries'      = $(if ($Aab) { 'false' } else { 'true' })   # APK bien plus léger à télécharger
} '='

Set-Lines "$project\project.godot" @{
    'general/android/app_id' = '"ca-app-pub-7615396021754499~4799493852"'
    'config/version'         = "`"$Version`""
} '='

# Clé de test : garder ce fichier pour pouvoir mettre à jour le jeu sur les téléphones des testeurs.
$env:GODOT_ANDROID_KEYSTORE_RELEASE_PATH = $Keystore
$env:GODOT_ANDROID_KEYSTORE_RELEASE_USER = $Alias
$env:GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD = $Password
$env:JAVA_HOME = "$tools\jdk17"
$env:ANDROID_HOME = "$tools\sdk"
$env:GRADLE_USER_HOME = "$tools\gradle"
$env:GRADLE_OPTS = "-Dorg.gradle.daemon=false"   # sinon Gradle reste ouvert et bloque le script

$start = Get-Date
# Première fois : installe le modèle de compilation Android dans android\build
[string[]]$install = @()
if (-not (Test-Path "$project\android\build\build.gradle")) { $install = @('--install-android-build-template') }
$log = "$project\build\export.log"
& $godot --headless --path $project @install --export-release Android $apk 2>&1 | Out-File $log   # le tuyau fait attendre la fin de Godot
Select-String $log -Pattern 'ERROR|FAILED|What went wrong' -Context 0,3
if (-not (Test-Path $apk) -or (Get-Item $apk).LastWriteTime -lt $start) { Write-Error "Export échoué."; exit 1 }
Remove-Item Env:GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD
if ($Aab) { & "$tools\jdk17\bin\jarsigner.exe" -verify $apk | Out-Null } else { & "$tools\sdk\build-tools\36.1.0\apksigner.bat" verify $apk }
if ($LASTEXITCODE) { Write-Error "Signature invalide."; exit 1 }
"Fichier prêt : $apk ($([math]::Round((Get-Item $apk).Length / 1MB)) Mo, version $Version)"
