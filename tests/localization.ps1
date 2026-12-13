param([string]$OutputDirectory = (Join-Path $PSScriptRoot '../.build/localization'))
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$rows = Get-Content "$root/app/assets/locales.tsv" -Encoding UTF8 | Where-Object { $_.Trim() }
$keys = @{}
foreach ($row in $rows) {
    $fields = $row.Split('|')
    if ($fields.Count -ne 5 -or ($fields | Where-Object { -not $_.Trim() })) { throw "Incomplete locale row: $row" }
    if ($keys.ContainsKey($fields[0])) { throw "Duplicate locale key: $($fields[0])" }
    $keys[$fields[0]] = $true
}
$output = [IO.Path]::GetFullPath($OutputDirectory)
New-Item -ItemType Directory -Force $output | Out-Null
$app = [Reflection.Assembly]::LoadFile((Resolve-Path "$root/release/StadiaLink.exe").Path)
$resolve = $app.GetType('StadiaStudio.I18n').GetMethod('ResolveLanguage', [Reflection.BindingFlags]'Static,NonPublic')
foreach ($case in @(
    @{ Saved = $null; Windows = 'es-MX'; Expected = 'es' }
    @{ Saved = $null; Windows = 'fr-CA'; Expected = 'fr' }
    @{ Saved = $null; Windows = 'zh-CN'; Expected = 'zh-CN' }
    @{ Saved = $null; Windows = 'zh-SG'; Expected = 'zh-CN' }
    @{ Saved = $null; Windows = 'zh-TW'; Expected = 'en' }
    @{ Saved = 'invalid'; Windows = 'ja-JP'; Expected = 'en' }
    @{ Saved = 'zh-CN'; Windows = 'de-DE'; Expected = 'zh-CN' }
)) {
    $culture = [Globalization.CultureInfo]::GetCultureInfo($case.Windows)
    if ($resolve.Invoke($null, @($case.Saved, $culture)) -cne $case.Expected) {
        throw "Unexpected language for Windows culture $($case.Windows) and saved preference '$($case.Saved)'"
    }
}
$process = Start-Process "$root/release/StadiaLink.exe" -ArgumentList '--languages-test',('"'+$output+'"') -Wait -PassThru -WindowStyle Hidden
if ($process.ExitCode -or -not (Test-Path "$output/result.txt")) { throw 'Language rendering checks failed. Close any other StadiaLink instance before running.' }
$leaks = Get-ChildItem $output -Filter '*.txt' | Where-Object Name -Match '^(en|fr|de|zh-CN)-' | Select-String -Pattern '\b(Estándar|Mando|Ajustes|Perfiles|Batería|Cargando|Entrada|Salida|Umbral|Sin guardar|Zona muerta|Gatillo izquierdo|Gatillo derecho|Asistente|Preferencias|Conectado por|Recorrido analógico)\b'
if ($leaks) { throw ($leaks | Out-String) }
Get-Content "$output/result.txt"
Write-Output "PASS: $($rows.Count) complete locale entries; no Spanish UI labels in English, French, German or Simplified Chinese."
