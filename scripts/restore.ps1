# =====================================================================
# restore.ps1 — Restauración de una copia de WordPress (versión PowerShell de restore.sh)
#
# Uso:
#   .\scripts\restore.ps1                    -> lista las copias disponibles
#   .\scripts\restore.ps1 AAAAMMDD-HHMMSS    -> restaura la copia indicada
#
# Los ficheros se copian al contenedor con "docker compose cp" y se descomprimen allí,
# porque PowerShell 5.1 estropea los datos binarios que pasan por una tubería.
# =====================================================================
param([string]$Fecha)

$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

Push-Location (Join-Path $PSScriptRoot '..')
try {
    $Destino = 'backups'

    if (-not $Fecha) {
        Write-Host "Copias disponibles en ${Destino}:"
        $copias = Get-ChildItem $Destino -Filter 'db_*.sql.gz' -ErrorAction SilentlyContinue | Sort-Object Name
        if ($copias) { $copias | ForEach-Object { $_.Name -replace '^db_(\d{8}-\d{6})\.sql\.gz$', '$1' } }
        else { Write-Host 'No hay copias disponibles.' }
        Write-Host ''
        Write-Host 'Uso:     .\scripts\restore.ps1 <fecha>'
        Write-Host 'Ejemplo: .\scripts\restore.ps1 20261118-173000'
        return
    }

    $FDb = "$Destino/db_$Fecha.sql.gz"
    $FWp = "$Destino/wp-content_$Fecha.tar.gz"
    if (-not (Test-Path $FDb) -or -not (Test-Path $FWp)) {
        throw "No se encuentran los dos ficheros de la copia $Fecha (buscados: $FDb y $FWp)"
    }

    Write-Host 'ATENCIÓN: Esta acción sobrescribirá la base de datos y la carpeta wp-content.' -ForegroundColor Yellow
    $confirmar = Read-Host '¿Estás seguro de que deseas continuar? Escribe SI para confirmar'
    if ($confirmar -cne 'SI') { Write-Host 'Restauración cancelada.'; return }

    # 0. Comprobar que los servicios necesarios están en marcha
    $enMarcha = docker compose ps --status running --services
    foreach ($servicio in 'db', 'wordpress') {
        if ($enMarcha -notcontains $servicio) {
            throw "El servicio '$servicio' no está en marcha. Ejecuta: docker compose up -d"
        }
    }

    # 1. Base de datos
    Write-Host '-> Restaurando base de datos...'
    docker compose cp $FDb db:/tmp/restaurar.sql.gz | Out-Null
    docker compose exec -T db sh -c 'gunzip -c /tmp/restaurar.sql.gz | mariadb -u$WP_DB_USER -p$WP_DB_PASSWORD $WP_DB_NAME && rm -f /tmp/restaurar.sql.gz'
    if ($LASTEXITCODE -ne 0) { throw 'Falló la restauración de la base de datos' }

    # 2. wp-content
    Write-Host '-> Restaurando wp-content...'
    docker compose cp $FWp wordpress:/tmp/restaurar-wp.tar.gz | Out-Null
    docker compose exec -T wordpress sh -c 'rm -rf /var/www/html/wp-content && tar -xzf /tmp/restaurar-wp.tar.gz -C /var/www/html && chown -R www-data:www-data /var/www/html/wp-content && rm -f /tmp/restaurar-wp.tar.gz'
    if ($LASTEXITCODE -ne 0) { throw 'Falló la restauración de wp-content' }

    Write-Host "OK. Restauración completada con éxito desde la copia $Fecha." -ForegroundColor Green
} finally {
    Pop-Location
}
