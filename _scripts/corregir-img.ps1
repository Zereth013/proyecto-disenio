$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot
$htmlDir = Join-Path $root 'src\html'

foreach ($file in Get-ChildItem $htmlDir -Filter '*.html') {
    $html = Get-Content $file.FullName -Raw
    $updated = $html.Replace('<img<img', '<img')
    if ($updated -ne $html) {
        Set-Content -Path $file.FullName -Value $updated -NoNewline
        Write-Output "Corregido: $($file.Name)"
    }
}
