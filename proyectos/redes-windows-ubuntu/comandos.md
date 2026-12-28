# Comandos · Red en Windows y Ubuntu

Comandos y ficheros de configuración tal y como aparecen en las capturas de la práctica.
Solo se incluye lo que se ve en ellas; las IP públicas y las MAC son ficticias.
El fichero de netplan está en [config/00-installer-config.yaml](config/00-installer-config.yaml).

## Windows (PowerShell como administrador)

```powershell
# Adaptadores y configuración IP
Get-NetAdapter
Get-NetIPConfiguration

# Probar la conexión con una web
Invoke-WebRequest "https://fpadinformatica.es/"

# Conexiones y puertos abiertos con el proceso propietario
netstat -ano

# Comprobar que llega a la máquina Ubuntu
ping 192.168.1.201
```

Redirigir un dominio con el fichero hosts:

```powershell
Clear-DnsClientCache
ping -n 2 www.moodlefpad.es
nslookup educacionadistancia.juntadeandalucia.es
(Get-Content "C:\Windows\System32\drivers\etc\hosts") -replace "^.*www\.moodlefpad\.es.*$", "198.51.100.50 www.moodlefpad.es" | Set-Content "C:\Windows\System32\drivers\etc\hosts"
Clear-DnsClientCache
Get-Content "C:\Windows\System32\drivers\etc\hosts" | Select-Object -Last 5
```

## Ubuntu (terminal)

```bash
# Editar la configuración de red (después se aplican los cambios con netplan)
sudo nano /etc/netplan/00-installer-config.yaml

# Ver interfaces, rutas y puertos
ip -br addr
ip route
ip a
ss -tuln

# Resolver un nombre y comprobar la conexión con Windows
host www.iesaguadulce.es
ping -c 4 192.168.1.200
```
