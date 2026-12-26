param([string]$Voice='Paul',[string]$Rate='1.12',[string]$Pitch='+0%')
# Voix francaise locale de Windows (aucun envoi sur internet)
[void][Windows.Media.SpeechSynthesis.SpeechSynthesizer,Windows.Media.SpeechSynthesis,ContentType=WindowsRuntime]
Add-Type -AssemblyName System.Runtime.WindowsRuntime
$asTask = ([System.WindowsRuntimeSystemExtensions].GetMethods() | ? { $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1' })[0]
$s = New-Object Windows.Media.SpeechSynthesis.SpeechSynthesizer
$s.Voice = [Windows.Media.SpeechSynthesis.SpeechSynthesizer]::AllVoices | ? { $_.DisplayName -like "*$Voice*" } | Select -First 1
$dir = Split-Path $MyInvocation.MyCommand.Path
$i = 0
foreach ($l in [IO.File]::ReadAllLines("$dir\texte.txt",[Text.Encoding]::UTF8)) {
  if (-not $l.Trim()) { continue }
  $i++
  $x = "<speak version='1.0' xmlns='http://www.w3.org/2001/10/synthesis' xml:lang='fr-FR'><prosody rate='$Rate' pitch='$Pitch'>$l</prosody></speak>"
  $t = $asTask.MakeGenericMethod([Windows.Media.SpeechSynthesis.SpeechSynthesisStream]).Invoke($null, @($s.SynthesizeSsmlToStreamAsync($x)))
  $t.Wait()
  $in = [System.IO.WindowsRuntimeStreamExtensions]::AsStreamForRead($t.Result)
  $o = [IO.File]::Create("$dir\v_${Voice}_$i.wav"); $in.CopyTo($o); $o.Close()
}
