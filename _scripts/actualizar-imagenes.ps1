$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot
$htmlDir = Join-Path $root 'src\html'

$pattern = '(?ms)(?<!</picture>\r?\n\s*)(<img\b(?<attrs>[^>]*?\bsrc="\.\./media/images/(?<name>[a-z0-9-]+-ingame-[12])\.webp"[^>]*?)>)'

foreach ($file in Get-ChildItem $htmlDir -Filter '*.html') {
    $html = Get-Content $file.FullName -Raw

    $updated = [regex]::Replace($html, $pattern, {
        param($match)
        $attrs = $match.Groups['attrs'].Value
        $name = $match.Groups['name'].Value
        $indent = [regex]::Match($match.Value, '(?m)^[ \t]*').Value

        $newAttrs = $attrs -replace ('\bsrc="\.\./media/images/' + [regex]::Escape($name) + '\.webp"'),
            ('src="../media/images/' + $name + '.jpg" srcset="../media/images/' + $name + '.jpg 1x" sizes="(min-width: 992px) 33vw, (min-width: 576px) 50vw, 100vw"')

        @(
            '<picture>'
            "$indent    <source type=`"image/webp`" srcset=`"../media/images/$name.webp 1x`" sizes=`"(min-width: 992px) 33vw, (min-width: 576px) 50vw, 100vw`">"
            "$indent    <img$newAttrs>"
            '</picture>'
        ) -join "`r`n"
    })

    if ($updated -ne $html) {
        Set-Content -Path $file.FullName -Value $updated -NoNewline
        Write-Output "Actualizado: $($file.Name)"
    }
}
