$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot
$images = Join-Path $root 'src\media\images'
$audio = Join-Path $root 'src\media\audio'
$ffmpeg = (Get-Command ffmpeg).Source

$ingame = Get-ChildItem $images -Filter '*-ingame-*.webp'
foreach ($file in $ingame) {
    $dest = Join-Path $images ($file.BaseName + '.jpg')
    if (Test-Path $dest) { continue }
    & $ffmpeg -y -loglevel error -i $file.FullName -q:v 3 $dest
    if ($LASTEXITCODE -ne 0) { throw "No se pudo convertir $($file.Name)" }
}

$mp3 = Join-Path $audio 'login.mp3'
$ogg = Join-Path $audio 'login.ogg'
if (-not (Test-Path $ogg)) {
    & $ffmpeg -y -loglevel error -i $mp3 -c:a libvorbis -q:a 5 $ogg
    if ($LASTEXITCODE -ne 0) { throw 'No se pudo convertir login.mp3 a login.ogg' }
}

Get-ChildItem $images -Filter '*-ingame-*.jpg' | Select-Object Name, Length
Get-Item $ogg | Select-Object Name, Length
