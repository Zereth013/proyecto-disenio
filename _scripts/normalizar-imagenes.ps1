$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot
$htmlDir = Join-Path $root 'src\html'

# Normaliza los bloques <picture> de capturas: sangrado consistente y un atributo por línea.
$pattern = '(?ms)(?m)^(?<indent>[ \t]*)<picture>\r?\n(?<body>.*?)\r?\n[ \t]*</picture>'

foreach ($file in Get-ChildItem $htmlDir -Filter '*.html') {
    $html = Get-Content $file.FullName -Raw

    $updated = [regex]::Replace($html, $pattern, {
        param($match)
        $indent = $match.Groups['indent'].Value
        $body = $match.Groups['body'].Value

        if ($body -notmatch '-ingame-') { return $match.Value }

        $source = [regex]::Match($body, '<source\b[^>]*>').Value
        $source = $source -replace '^\s*', '' -replace '\s+', ' '

        $img = [regex]::Match($body, '<img\b[^>]*>').Value
        $img = $img -replace '^\s*', '' -replace '\s+', ' '
        $img = $img -replace '><', "> `n$indent    <"
        $img = $img -replace '^<img\s+', "<img`n$indent        "
        $img = $img -replace '\s+([a-z-]+=")', "`n$indent        `$1"
        $img = $img -replace '\s+>$', "`n$indent    >"

        @(
            "$indent<picture>"
            "$indent    $source"
            "$indent    <img$img"
            "$indent</picture>"
        ) -join "`r`n"
    })

    if ($updated -ne $html) {
        Set-Content -Path $file.FullName -Value $updated -NoNewline
        Write-Output "Normalizado: $($file.Name)"
    }
}
