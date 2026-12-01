# =====================================================================
# informe-accesos.ps1 — Informe de accesos a partir del log de nginx
# (versión PowerShell de informe-accesos.sh · RA3 · práctica 5)
#
# 1. Resumen en la terminal (equivalente a awk | sort | uniq -c).
# 2. Informe HTML con GoAccess en informes\accesos_AAAAMMDD-HHMM.html
#
# Uso:  .\scripts\informe-accesos.ps1
# =====================================================================
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

Push-Location (Join-Path $PSScriptRoot '..')
try {
    $Log = 'logs/access.log'
    if (-not (Test-Path $Log) -or (Get-Item $Log).Length -eq 0) {
        throw "$Log no existe o está vacío. ¿Has montado ./logs en el servicio nginx?"
    }
    New-Item -ItemType Directory -Force informes | Out-Null

    # Cada línea se parte por espacios, igual que awk: [0]=IP, [6]=URL, [8]=código
    $lineas = Get-Content $Log -Encoding UTF8
    $campos = $lineas | ForEach-Object { , ($_ -split ' ') }

    Write-Host "== Resumen de $Log =="
    Write-Host ("Peticiones totales:       {0}" -f $lineas.Count)
    Write-Host ("Direcciones IP distintas: {0}" -f ($campos | ForEach-Object { $_[0] } | Sort-Object -Unique).Count)

    Write-Host "`n-- Códigos de respuesta --"
    $campos | ForEach-Object { $_[8] } | Group-Object | Sort-Object Count -Descending |
        ForEach-Object { '{0,7} {1}' -f $_.Count, $_.Name } | Write-Host

    Write-Host "`n-- 10 URL más pedidas --"
    $campos | ForEach-Object { $_[6] } | Group-Object | Sort-Object Count -Descending | Select-Object -First 10 |
        ForEach-Object { '{0,7} {1}' -f $_.Count, $_.Name } | Write-Host

    $logins = $lineas | Select-String -SimpleMatch 'POST /wp-login.php'
    Write-Host "`n-- Intentos de acceso al panel (POST /wp-login.php) --"
    Write-Host @($logins).Count

    Write-Host "`n-- Intentos por código (200 = fallido, 302 = correcto) --"
    $logins | ForEach-Object { ($_.Line -split ' ')[8] } | Group-Object | Sort-Object Name |
        ForEach-Object { '{0,7} {1}' -f $_.Count, $_.Name } | Write-Host

    Write-Host "`n-- IP con más intentos de acceso --"
    $logins | ForEach-Object { ($_.Line -split ' ')[0] } | Group-Object | Sort-Object Count -Descending | Select-Object -First 5 |
        ForEach-Object { '{0,7} {1}' -f $_.Count, $_.Name } | Write-Host

    # Informe HTML con GoAccess (contenedor de usar y tirar)
    $Salida = 'accesos_{0}.html' -f (Get-Date -Format 'yyyyMMdd-HHmm')
    $Raiz   = (Get-Location).Path
    Write-Host "`n-> Generando informe HTML con GoAccess..."
    docker run --rm -v "${Raiz}\logs:/logs:ro" -v "${Raiz}\informes:/informes" `
        allinurl/goaccess /logs/access.log --log-format=COMBINED -o "/informes/$Salida"
    if ($LASTEXITCODE -ne 0) { throw 'GoAccess no ha podido generar el informe' }
    Write-Host "OK. Abre informes\$Salida en el navegador (o: Start-Process informes\$Salida)." -ForegroundColor Green
} finally {
    Pop-Location
}
