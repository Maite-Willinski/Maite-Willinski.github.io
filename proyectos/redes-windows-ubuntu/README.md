<div align="center">

<img src="https://capsule-render.vercel.app/api?type=waving&height=220&color=0:F6D3E3,50:E4D8F7,100:C9B6EC&text=Red%20en%20Windows%20y%20Ubuntu&fontColor=3B2470&fontSize=42&fontAlignY=38&desc=IP%20est%C3%A1tica%20%C2%B7%20PowerShell%20%C2%B7%20netplan%20%C2%B7%20Firewall%20%C2%B7%20hosts&descSize=16&descAlignY=58&animation=fadeIn" width="100%"/>

<img src="https://img.shields.io/badge/M%C3%B3dulo-Implantaci%C3%B3n%20de%20Sistemas%20Operativos-B9A3E3?style=for-the-badge&labelColor=F1ECFA" alt="Módulo: Implantación de Sistemas Operativos"/>
<img src="https://img.shields.io/badge/ASIR-1.%C2%BA%20curso-E7A3C3?style=for-the-badge&labelColor=F1ECFA" alt="ASIR: 1.º curso"/>
<img src="https://img.shields.io/badge/Fecha-Noviembre%202026-B9A3E3?style=for-the-badge&labelColor=F1ECFA" alt="Fecha: Noviembre 2026"/>

<sub><a href="https://maite-willinski.github.io">♡ Volver al portafolio</a> &nbsp;·&nbsp; <a href="https://github.com/Maite-Willinski/Maite-Willinski.github.io">❀ Ver todos los proyectos</a></sub>

</div>

<br>

<table align="center"><tr><td align="center">
<br>
<i>Configuré a mano la red de dos máquinas virtuales (PowerShell y netplan), abrí el firewall para el ping, revisé puertos desde la terminal y forcé una resolución DNS con el archivo hosts.</i>
<br><br>
</td></tr></table>

> [!NOTE]
> **Privacidad ♡** Las IP públicas de servidores externos se han sustituido por valores de ejemplo (rangos de documentación). Las IP 192.168.1.x son de mi red doméstica privada y no son sensibles.


<p align="center">˚ ༘ ♡ ⋆｡˚ ❀ ˚｡⋆ ♡ ༘ ˚</p>

## ❀ Objetivo
Configurar a mano la red de dos máquinas virtuales, Windows 11 desde PowerShell y Ubuntu con netplan,
comprobar que se comunican entre sí y con Internet, revisar interfaces y puertos abiertos desde la
línea de comandos, y forzar la resolución de un nombre de dominio editando el archivo `hosts`.


<p align="center">˚ ༘ ♡ ⋆｡˚ ❀ ˚｡⋆ ♡ ༘ ˚</p>

## ✿ Qué he hecho

### ✿ Paso 1 · IP estática en Windows 11 con PowerShell
Consulté la puerta de enlace de mi red con `Get-NetIPConfiguration` (192.168.1.1) y configuré la VM con
una IP fija: **192.168.1.200/24**, esa puerta de enlace y los DNS de Cloudflare (**1.1.1.1** y **1.0.0.1**).
Comprobé la salida a Internet con `Invoke-WebRequest`, que devolvió un **200 OK**.
<p align="center">
  <img src="img/ps_ipconfig.png" alt="Adaptador y configuración IP en PowerShell" width="86%"/>
  <br><sub>⋆ Adaptador y configuración IP en PowerShell ⋆</sub>
</p>

### ✿ Paso 2 · IP estática en Ubuntu con netplan
Edité el archivo YAML de netplan para desactivar DHCP y poner la **192.168.1.201/24**, la ruta por
defecto hacia el router y los mismos DNS. Después apliqué los cambios y lo comprobé con `ip -br addr` e
`ip route`.
<p align="center">
  <img src="img/netplan.png" alt="Archivo de netplan" width="86%"/>
  <br><sub>⋆ Archivo de netplan ⋆</sub>
</p>
<p align="center">
  <img src="img/ip_addr.png" alt="Comprobación con ip addr e ip route" width="86%"/>
  <br><sub>⋆ Comprobación con ip addr e ip route ⋆</sub>
</p>

### ✿ Paso 3 · Comunicación entre las dos máquinas
Hice ping en los dos sentidos. Windows no responde al ping por defecto, así que creé una **regla en el
Firewall de Windows** que permite las solicitudes de eco (ICMP).
<p align="center">
  <img src="img/ping_win.png" alt="Regla de firewall y ping de Windows a Ubuntu" width="86%"/>
  <br><sub>⋆ Regla de firewall y ping de Windows a Ubuntu ⋆</sub>
</p>
<p align="center">
  <img src="img/ping_ubuntu.png" alt="Ping de Ubuntu a Windows" width="86%"/>
  <br><sub>⋆ Ping de Ubuntu a Windows ⋆</sub>
</p>

### ✿ Paso 4 · Interfaces, puertos y DNS desde la terminal
- **Windows:** `Get-NetAdapter` (adaptadores), `Get-NetIPConfiguration` (configuración) y `netstat -ano`
  (conexiones, puertos y el PID del proceso propietario).
- **Ubuntu:** `ip a` (interfaces), `ss -tuln` (puertos TCP/UDP en escucha) y `host` (resolución DNS de un dominio).

<p align="center">
  <img src="img/ss_host.png" alt="ip a, ss -tuln y host en Ubuntu" width="86%"/>
  <br><sub>⋆ ip a, ss -tuln y host en Ubuntu ⋆</sub>
</p>

### ✿ Paso 5 · Resolución manual con el archivo hosts
Obtuve con `nslookup` la IP del servidor de la plataforma de FP y añadí una línea al archivo `hosts` de
Windows para que **www.moodlefpad.es** resolviera a esa IP. Lo hice desde PowerShell con
`Get-Content … -replace … | Set-Content`, vacié la caché DNS con `Clear-DnsClientCache` y lo comprobé en
el navegador.
<p align="center">
  <img src="img/hosts.png" alt="Edición del archivo hosts desde PowerShell" width="86%"/>
  <br><sub>⋆ Edición del archivo hosts desde PowerShell ⋆</sub>
</p>
<p align="center">
  <img src="img/navegador.png" alt="www.moodlefpad.es abriendo la plataforma de FP" width="86%"/>
  <br><sub>⋆ www.moodlefpad.es abriendo la plataforma de FP ⋆</sub>
</p>


<p align="center">˚ ༘ ♡ ⋆｡˚ ❀ ˚｡⋆ ♡ ༘ ˚</p>

## ♡ Problemas y cómo los resolví
- **El ping de Ubuntu a Windows no llega sin abrir el firewall:** Windows bloquea por defecto las
  respuestas ICMP. Lo resolví con una regla de entrada que permite el eco, en lugar de desactivar el firewall entero.
- **Aviso "No seguro" en el navegador:** el archivo `hosts` solo cambia a qué IP apunta un nombre; no es una
  redirección. El servidor presenta un certificado para su propio dominio, no para www.moodlefpad.es, y por
  eso el navegador avisa. Es justo lo que pasa en un ataque de suplantación de DNS, y por eso HTTPS lo detecta.

<p align="center">˚ ༘ ♡ ⋆｡˚ ❀ ˚｡⋆ ♡ ༘ ˚</p>

## ✦ Tecnologías

<p>
<img src="https://img.shields.io/badge/Windows%2011-B9A3E3?style=flat-square" alt="Windows 11"/>
<img src="https://img.shields.io/badge/PowerShell-E7A3C3?style=flat-square" alt="PowerShell"/>
<img src="https://img.shields.io/badge/Ubuntu-B9A3E3?style=flat-square" alt="Ubuntu"/>
<img src="https://img.shields.io/badge/netplan-E7A3C3?style=flat-square" alt="netplan"/>
<img src="https://img.shields.io/badge/Firewall%20de%20Windows-B9A3E3?style=flat-square" alt="Firewall de Windows"/>
<img src="https://img.shields.io/badge/ICMP-E7A3C3?style=flat-square" alt="ICMP"/>
<img src="https://img.shields.io/badge/DNS-B9A3E3?style=flat-square" alt="DNS"/>
<img src="https://img.shields.io/badge/Archivo%20hosts-E7A3C3?style=flat-square" alt="Archivo hosts"/>
<img src="https://img.shields.io/badge/ss-B9A3E3?style=flat-square" alt="ss"/>
<img src="https://img.shields.io/badge/netstat-E7A3C3?style=flat-square" alt="netstat"/>
</p>


<p align="center">˚ ༘ ♡ ⋆｡˚ ❀ ˚｡⋆ ♡ ༘ ˚</p>

## ❁ Qué he aprendido
- A configurar una IP estática en Windows y en Linux sin entorno gráfico.
- Por el TTL de la respuesta a un ping se puede intuir el sistema: 64 en Linux y 128 en Windows.
- Cómo se resuelve un nombre: primero el archivo `hosts`, luego la caché y por último el servidor DNS.

<p align="center">˚ ༘ ♡ ⋆｡˚ ❀ ˚｡⋆ ♡ ༘ ˚</p>

<div align="center">

<a href="https://maite-willinski.github.io"><img src="https://img.shields.io/badge/Ver-portafolio-E7A3C3?style=for-the-badge&labelColor=F1ECFA" alt="Ver: portafolio"/></a>
<a href="https://www.linkedin.com/in/maite-willinski-gonz%C3%A1lez-b05706268/"><img src="https://img.shields.io/badge/Hablemos-LinkedIn-B9A3E3?style=for-the-badge&labelColor=F1ECFA&logo=linkedin&logoColor=3B2470" alt="Hablemos: LinkedIn"/></a>

<sub>Hecho con ♡ por Maite Willinski · Técnica SMR y estudiante de ASIR</sub>

<img src="https://capsule-render.vercel.app/api?section=footer&type=waving&height=100&color=0:F6D3E3,50:E4D8F7,100:C9B6EC" width="100%"/>

</div>
