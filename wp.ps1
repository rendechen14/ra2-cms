# =====================================================================
# wp.ps1 — Atajo de WP-CLI para PowerShell (equivale a ./wp en bash)
#
# Uso:  .\wp.ps1 post list --post_type=page --fields=ID,post_title
#
# - Pone la consola en UTF-8 para que las tildes salgan bien.
# - PowerShell convierte "a,b" en una lista; aquí se vuelve a unir con comas
#   para que --fields=ID,post_title llegue a WP-CLI tal cual.
# =====================================================================
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = New-Object System.Text.UTF8Encoding $false   # UTF-8 sin BOM al encadenar con |

$argumentos = foreach ($a in $args) {
    if ($a -is [System.Array]) { $a -join ',' } else { "$a" }
}

Push-Location $PSScriptRoot      # docker compose necesita estar junto a docker-compose.yml
try {
    docker compose run --rm -T wpcli wp @argumentos
    $codigo = $LASTEXITCODE
} finally {
    Pop-Location
}
exit $codigo
