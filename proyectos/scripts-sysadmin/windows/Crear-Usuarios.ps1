<#
    Crear-Usuarios.ps1 · Maite Willinski González
    Crea grupos y usuarios locales en Windows a partir de un CSV.
    Automatiza lo que hice a mano con New-LocalGroup, New-LocalUser y
    Add-LocalGroupMember en la práctica "Usuarios, grupos y servicios"
    (ISO, tarea 4).

    Uso:      .\Crear-Usuarios.ps1 -Csv .\usuarios.csv
    Formato:  usuario;grupo;caducidad   (caducidad AAAA-MM-DD o vacía)
    Hay que abrir PowerShell como administrador.
#>
#Requires -RunAsAdministrator
param(
    [Parameter(Mandatory)]
    [string]$Csv
)

if (-not (Test-Path $Csv)) {
    Write-Error "No encuentro el fichero $Csv"
    exit 1
}

# Genera una contraseña temporal de 12 caracteres (letras y números)
function New-ClaveTemporal {
    $caracteres = [char[]]'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnpqrstuvwxyz23456789'
    -join (1..12 | ForEach-Object { $caracteres | Get-Random })
}

$creados = 0
$saltados = 0

foreach ($fila in Import-Csv -Path $Csv -Delimiter ';') {
    $usuario = $fila.usuario.Trim()
    $grupo   = $fila.grupo.Trim()
    if (-not $usuario) { continue }

    # 1. Crea el grupo si no existe
    if (-not (Get-LocalGroup -Name $grupo -ErrorAction SilentlyContinue)) {
        New-LocalGroup -Name $grupo | Out-Null
        Write-Host "+ grupo creado: $grupo"
    }

    # 2. Si el usuario ya existe, no lo toca
    if (Get-LocalUser -Name $usuario -ErrorAction SilentlyContinue) {
        Write-Host "= $usuario ya existe, lo salto"
        $saltados++
        continue
    }

    # 3. Crea el usuario con una contraseña temporal
    $clave = New-ClaveTemporal
    $datos = @{
        Name     = $usuario
        Password = ConvertTo-SecureString $clave -AsPlainText -Force
    }
    if ($fila.caducidad) { $datos.AccountExpires = [datetime]$fila.caducidad }
    New-LocalUser @datos | Out-Null

    # 4. Lo añade a su grupo y le obliga a cambiar la contraseña al entrar
    Add-LocalGroupMember -Group $grupo -Member $usuario
    net user $usuario /logonpasswordchg:yes | Out-Null

    $caduca = if ($fila.caducidad) { $fila.caducidad } else { 'nunca' }
    Write-Host ("+ {0,-22} grupo: {1,-16} caduca: {2,-11} clave temporal: {3}" -f $usuario, $grupo, $caduca, $clave)
    $creados++
}

Write-Host '------------------------------------------------------------'
Write-Host "Usuarios creados: $creados · ya existían: $saltados"
Write-Host 'Entrega las claves temporales en persona y no guardes esta salida.'
