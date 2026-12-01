# =====================================================================
# backup.ps1 — Copia de seguridad del WordPress del stack (versión PowerShell de backup.sh)
#
# Guarda en backups\ dos ficheros con la misma marca de fecha:
#   db_AAAAMMDD-HHMMSS.sql.gz          -> volcado de la base de datos
#   wp-content_AAAAMMDD-HHMMSS.tar.gz  -> temas, plugins y medios subidos
# y conserva solo las últimas $Conservar copias.
#
# Uso (desde la raíz del repositorio):  .\scripts\backup.ps1
#
# Nota: PowerShell 5.1 estropea los datos binarios que pasan por una tubería (|) o por >,
# así que el .gz se crea DENTRO del contenedor y se copia fuera con "docker compose cp".
# =====================================================================
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

Push-Location (Join-Path $PSScriptRoot '..')     # raíz del repositorio (donde está docker-compose.yml)
try {
    $Destino   = 'backups'
    $Conservar = 7
    $Fecha     = Get-Date -Format 'yyyyMMdd-HHmmss'
    $FDb       = "$Destino/db_$Fecha.sql.gz"
    $FWp       = "$Destino/wp-content_$Fecha.tar.gz"

    New-Item -ItemType Directory -Force $Destino | Out-Null
    Write-Host "== Copia de seguridad $Fecha =="

    # 0. Comprobar que los servicios necesarios están en marcha
    $enMarcha = docker compose ps --status running --services
    foreach ($servicio in 'db', 'wordpress') {
        if ($enMarcha -notcontains $servicio) {
            throw "El servicio '$servicio' no está en marcha. Ejecuta: docker compose up -d"
        }
    }

    try {
        # 1. Base de datos: mariadb-dump y gzip se ejecutan DENTRO del contenedor db.
        #    (Sin comillas dobles dentro del sh -c: PowerShell 5.1 no las pasa bien a docker.)
        #    Las variables se leen del entorno del contenedor (.env): la contraseña no aparece aquí.
        Write-Host '-> Volcando la base de datos...'
        docker compose exec -T db sh -c 'mariadb-dump --single-transaction --no-tablespaces -u$WP_DB_USER -p$WP_DB_PASSWORD $WP_DB_NAME | gzip > /tmp/copia.sql.gz'
        if ($LASTEXITCODE -ne 0) { throw 'Falló mariadb-dump' }
        docker compose cp db:/tmp/copia.sql.gz $FDb | Out-Null
        docker compose exec -T db rm -f /tmp/copia.sql.gz

        # 2. Ficheros: solo wp-content (el núcleo viene en la imagen / volumen).
        Write-Host '-> Empaquetando wp-content...'
        docker compose exec -T wordpress tar -czf /tmp/copia-wp.tar.gz -C /var/www/html wp-content
        if ($LASTEXITCODE -ne 0) { throw 'Falló tar' }
        docker compose cp wordpress:/tmp/copia-wp.tar.gz $FWp | Out-Null
        docker compose exec -T wordpress rm -f /tmp/copia-wp.tar.gz

        # 3. Verificar que los ficheros existen y no están vacíos
        foreach ($f in $FDb, $FWp) {
            if (-not (Test-Path $f) -or (Get-Item $f).Length -eq 0) { throw "La copia $f está vacía o no existe" }
        }
    } catch {
        Write-Host 'ERROR: la copia no se ha completado.' -ForegroundColor Red
        Remove-Item -Force -ErrorAction SilentlyContinue $FDb, $FWp
        throw
    }

    # 4. Rotación: quedarse con las $Conservar copias más recientes
    foreach ($patron in 'db_*.sql.gz', 'wp-content_*.tar.gz') {
        Get-ChildItem $Destino -Filter $patron | Sort-Object LastWriteTime -Descending |
            Select-Object -Skip $Conservar | Remove-Item -Force
    }

    Write-Host 'OK. Copia guardada:' -ForegroundColor Green
    Get-Item $FDb, $FWp | Format-Table Name, @{n='Tamaño';e={'{0:N0} KB' -f ($_.Length / 1KB)}} -AutoSize | Out-String | Write-Host
    $n = (Get-ChildItem $Destino -Filter 'db_*.sql.gz').Count
    Write-Host "Copias disponibles: $n (se conservan $Conservar)"
} finally {
    Pop-Location
}
