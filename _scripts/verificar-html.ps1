$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot
$htmlDir = Join-Path $root 'src\html'
$imageDir = Join-Path $root 'src\media\images'
$errors = [System.Collections.Generic.List[string]]::new()

foreach ($file in Get-ChildItem $htmlDir -Filter '*.html') {
    $html = Get-Content $file.FullName -Raw

    foreach ($m in [regex]::Matches($html, '(?:src|href)="(\.\./media/[^"]+)"')) {
        $relative = $m.Groups[1].Value.Replace('/', '\').Replace('../media\', '')
        $path = if ($relative -like 'images\*' -or $relative -like 'audio\*' -or $relative -like 'videos\*') {
            Join-Path (Join-Path $root 'src\media') $relative
        }
        if ($path -and -not (Test-Path $path)) {
            $errors.Add("$($file.Name): recursos no encontrado $relative")
        }
    }

    foreach ($m in [regex]::Matches($html, '<img\b[^>]*>')) {
        $tag = $m.Value
        foreach ($attribute in @('src', 'alt', 'width', 'height', 'loading', 'decoding')) {
            if ($tag -notmatch "\b$attribute=""") {
                $errors.Add("$($file.Name): <img> sin $attribute -> $($tag.Substring(0, [Math]::Min(100, $tag.Length)))")
            }
        }
        if ($tag -notmatch '\bsrcset="' -and $html.Substring(0, $m.Index) -notmatch '<picture>\s*$') {
            $errors.Add("$($file.Name): <img> fuera de <picture> sin srcset")
        }
    }

    foreach ($m in [regex]::Matches($html, '<picture>(?<body>.*?)</picture>', 'Singleline')) {
        $body = $m.Groups['body'].Value
        if ($body -notmatch 'type="image/webp"') { $errors.Add("$($file.Name): <picture> sin WebP") }
        if ($body -notmatch '<img') { $errors.Add("$($file.Name): <picture> sin <img>") }
        if ($body -notmatch '\.(jpg|png)"') { $errors.Add("$($file.Name): <picture> sin fallback JPG/PNG") }
    }
}

$index = Get-Content (Join-Path $htmlDir 'index.html') -Raw
if ($index -notmatch '<video[^>]*controls[\s\S]*?<source[^>]*trailer\.webm[\s\S]*?<source[^>]*trailer\.mp4') {
    $errors.Add('index.html: falta <video controls> con WebM y MP4')
}
$login = Get-Content (Join-Path $htmlDir 'login.html') -Raw
if ($login -notmatch '<audio[^>]*controls[\s\S]*?<source[^>]*login\.ogg[\s\S]*?<source[^>]*login\.mp3') {
    $errors.Add('login.html: falta <audio controls> con OGG y MP3')
}

if ($errors.Count) {
    $errors | ForEach-Object { Write-Error $_ }
    exit 1
}

Write-Output 'Verificación OK: rutas, atributos, fallbacks y reproductores.'
