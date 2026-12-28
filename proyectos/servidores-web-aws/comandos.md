# Comandos · Servidores y VPC en AWS

Comandos y ficheros de configuración tal y como aparecen en las capturas de la práctica.
Solo se incluye lo que se ve en ellas; las IP públicas y las MAC son ficticias.
El script de datos de usuario está en [config/user-data.sh](config/user-data.sh).

## Conexión SSH a la instancia Ubuntu (PowerShell en mi equipo)

```powershell
cd $HOME\Downloads
ssh -i "WS_P1_Keys_MWG.pem" ubuntu@ec2-203-0-113-25.compute-1.amazonaws.com
```

## Desde el bastión Windows hacia la máquina privada (PowerShell)

La clave copiada tenía saltos de línea de Windows y permisos demasiado abiertos, así que primero
se corrige y después se conecta:

```powershell
# Pasar los saltos de línea a formato Linux y guardar en ASCII
$txt = [System.IO.File]::ReadAllText("C:\Users\Administrator\ubuntu_ssh.pem") -replace "`r`n", "`n"
[System.IO.File]::WriteAllText("C:\Users\Administrator\ubuntu_ssh.pem", $txt.Trim() + "`n", [System.Text.Encoding]::ASCII)

# Dejar la clave solo para mi usuario
icacls "C:\Users\Administrator\ubuntu_ssh.pem" /inheritance:r /grant:r "$($env:USERNAME):(R)"

# Conectar a la Ubuntu de la subred privada
ssh -i "C:\Users\Administrator\ubuntu_ssh.pem" ubuntu@10.0.37.201
```

## Desde la máquina privada hacia el bastión (Ubuntu)

```bash
ping -c 4 10.0.193.111
```
