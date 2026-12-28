<#
    Estado-Sistema.ps1 · Maite Willinski González
    Revisión rápida de un equipo Windows, la primera que haría ante una
    incidencia de soporte: espacio en disco, servicios importantes y red.
    Reúne comandos de las prácticas de red (ISO, tarea 3) y de servicios
    (ISO, tarea 4).

    Uso:  .\Estado-Sistema.ps1 [-Umbral 80] [-Servicios sshd,Spooler]
#>
param(
    [int]$Umbral = 80,
    [string[]]$Servicios = @('sshd', 'Spooler', 'W32Time', 'Dnscache')
)

$avisos = 0

Write-Host "== Espacio en disco (aviso a partir del $Umbral %) =="
Get-Volume | Where-Object { $_.DriveLetter -and $_.Size -gt 0 } | ForEach-Object {
    $uso = [math]::Round(100 - ($_.SizeRemaining / $_.Size * 100))
    $libre = [math]::Round($_.SizeRemaining / 1GB, 1)
    if ($uso -ge $Umbral) {
        Write-Host "  [!] $($_.DriveLetter): al $uso % ($libre GB libres)" -ForegroundColor Yellow
        $avisos++
    } else {
        Write-Host "  [ok] $($_.DriveLetter): al $uso % ($libre GB libres)"
    }
}

Write-Host "`n== Servicios =="
foreach ($nombre in $Servicios) {
    $servicio = Get-Service -Name $nombre -ErrorAction SilentlyContinue
    if (-not $servicio) {
        Write-Host "  [-] $nombre no está instalado"
    } elseif ($servicio.Status -ne 'Running') {
        Write-Host "  [!] $nombre está $($servicio.Status)" -ForegroundColor Yellow
        $avisos++
    } else {
        Write-Host "  [ok] $nombre en marcha"
    }
}

Write-Host "`n== Red =="
Get-NetIPConfiguration | Where-Object { $_.IPv4DefaultGateway } | ForEach-Object {
    Write-Host "  Adaptador: $($_.InterfaceAlias)"
    Write-Host "  IP:        $($_.IPv4Address.IPAddress)"
    Write-Host "  Puerta:    $($_.IPv4DefaultGateway.NextHop)"
    Write-Host "  DNS:       $($_.DNSServer.ServerAddresses -join ', ')"
}

# Comprueba por pasos: puerta de enlace, Internet y resolución de nombres
$puerta = (Get-NetIPConfiguration | Where-Object { $_.IPv4DefaultGateway } | Select-Object -First 1).IPv4DefaultGateway.NextHop
$pruebas = [ordered]@{
    'Puerta de enlace'        = { Test-Connection $puerta -Count 1 -Quiet }
    'Internet (1.1.1.1)'      = { Test-Connection 1.1.1.1 -Count 1 -Quiet }
    'DNS (resolver nombres)'  = { [bool](Resolve-DnsName example.com -ErrorAction SilentlyContinue) }
}
foreach ($prueba in $pruebas.GetEnumerator()) {
    if ($puerta -and (& $prueba.Value)) {
        Write-Host "  [ok] $($prueba.Key)"
    } else {
        Write-Host "  [!] $($prueba.Key) no responde" -ForegroundColor Yellow
        $avisos++
    }
}

Write-Host ''
if ($avisos) { Write-Host "Resultado: $avisos aviso(s)." -ForegroundColor Yellow; exit 1 }
Write-Host 'Resultado: todo correcto.' -ForegroundColor Green
