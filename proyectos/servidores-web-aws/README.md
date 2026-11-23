<div align="center">

<img src="https://capsule-render.vercel.app/api?type=waving&height=220&color=0:F6D3E3,50:E4D8F7,100:C9B6EC&text=Servidores%20en%20AWS&fontColor=3B2470&fontSize=42&fontAlignY=38&desc=EC2%20%C2%B7%20nginx%20e%20IIS%20%C2%B7%20VPC%20con%20red%20p%C3%BAblica%20y%20privada&descSize=16&descAlignY=58&animation=fadeIn" width="100%"/>

<img src="https://img.shields.io/badge/M%C3%B3dulo-Implantaci%C3%B3n%20de%20Sistemas%20Operativos-B9A3E3?style=for-the-badge&labelColor=F1ECFA" alt="Módulo: Implantación de Sistemas Operativos"/>
<img src="https://img.shields.io/badge/ASIR-1.%C2%BA%20curso-E7A3C3?style=for-the-badge&labelColor=F1ECFA" alt="ASIR: 1.º curso"/>
<img src="https://img.shields.io/badge/Fecha-Oct%20%E2%80%93%20Nov%202026-B9A3E3?style=for-the-badge&labelColor=F1ECFA" alt="Fecha: Oct – Nov 2026"/>

<sub><a href="https://maite-willinski.github.io">♡ Volver al portafolio</a> &nbsp;·&nbsp; <a href="https://github.com/Maite-Willinski/Maite-Willinski.github.io">❀ Ver todos los proyectos</a></sub>

</div>

<br>

<table align="center"><tr><td align="center">
<br>
<i>Desplegué servidores en Amazon EC2 con nginx e IIS, y monté una VPC con una subred pública y otra privada a la que solo se llega por SSH a través de un bastión.</i>
<br><br>
</td></tr></table>

> [!NOTE]
> **Privacidad ♡** Las IP públicas de las instancias y la huella de la clave SSH se han sustituido por valores de ejemplo. Las IP 10.0.x.x son privadas de la VPC y no son sensibles. Las instancias de AWS Academy son temporales y ya no existen.


<p align="center">˚ ༘ ♡ ⋆｡˚ ❀ ˚｡⋆ ♡ ༘ ˚</p>

## ❀ Objetivo
Crear máquinas virtuales en la nube con Amazon EC2, conectarme a ellas de forma remota y publicar una
página web en cada una. Después, diseñar una red propia (VPC) con una subred pública y otra privada, y
acceder a un servidor que no tiene salida a Internet pasando por otro que sí la tiene.


<p align="center">˚ ༘ ♡ ⋆｡˚ ❀ ˚｡⋆ ♡ ༘ ˚</p>

## ✿ Qué he hecho

### ✿ Paso 1 · Crear las instancias
Lancé las dos instancias desde EC2 con su **par de claves** y su **grupo de seguridad** (el firewall de
AWS). En la de Ubuntu añadí un script en **datos de usuario**, que se ejecuta solo al arrancar la máquina
por primera vez y deja nginx instalado:
<p align="center">
  <img src="img/userdata.png" alt="Script de datos de usuario para instalar nginx" width="86%"/>
  <br><sub>⋆ Script de datos de usuario para instalar nginx ⋆</sub>
</p>

### ✿ Paso 2 · Acceso remoto
- **Ubuntu:** por **SSH** con la clave privada `.pem` (sin contraseña), abriendo el puerto 22 en el grupo de seguridad.
- **Windows Server:** por **Escritorio remoto (RDP)**.

<p align="center">
  <img src="img/ssh.png" alt="Conexión SSH a la instancia de Ubuntu" width="86%"/>
  <br><sub>⋆ Conexión SSH a la instancia de Ubuntu ⋆</sub>
</p>

### ✿ Paso 3 · Servidor web en Ubuntu (nginx)
Comprobé que nginx estaba en marcha, abrí el puerto **80 (HTTP)** en el grupo de seguridad y modifiqué la
página de inicio en `/var/www/html`.
<p align="center">
  <img src="img/nginx.png" alt="Página servida por nginx" width="86%"/>
  <br><sub>⋆ Página servida por nginx ⋆</sub>
</p>

### ✿ Paso 4 · Servidor web en Windows Server (IIS)
Instalé el rol **Internet Information Services (IIS)**, abrí el puerto 80 y creé mi propio `index.html` en
`C:\inetpub\wwwroot`, que sustituye a la página de bienvenida sin borrar `iisstart.htm` (IIS da prioridad
a `index.html`).
<p align="center">
  <img src="img/iis.png" alt="Página servida por IIS" width="86%"/>
  <br><sub>⋆ Página servida por IIS ⋆</sub>
</p>

### ✿ Paso 5 · VPC propia con subred pública y privada
Creé una **VPC 10.0.0.0/16** con dos subredes de tamaño **/20** (4096 direcciones cada una):

| Subred | Rango | Qué hay dentro |
| --- | --- | --- |
| Pública | 10.0.192.0/20 | Windows Server, con IP pública y privada (10.0.193.111) |
| Privada | 10.0.32.0/20 | Ubuntu, solo con IP privada (10.0.37.201), sin acceso desde Internet |

Como a Ubuntu no se puede llegar desde fuera, me conecté primero a Windows Server por RDP y **desde ahí**,
por SSH, a Ubuntu. Windows Server hace de **bastión**: la única puerta de entrada a la red privada.
Para eso copié la clave `.pem` de Ubuntu a Windows Server, la preparé para OpenSSH y me conecté.
<p align="center">
  <img src="img/bastion_ssh.png" alt="SSH desde Windows Server a la Ubuntu de la red privada" width="86%"/>
  <br><sub>⋆ SSH desde Windows Server a la Ubuntu de la red privada ⋆</sub>
</p>

Desde Ubuntu comprobé la comunicación con un ping a la IP privada de Windows Server:
<p align="center">
  <img src="img/bastion_ping.png" alt="Ping de Ubuntu a Windows Server dentro de la VPC" width="86%"/>
  <br><sub>⋆ Ping de Ubuntu a Windows Server dentro de la VPC ⋆</sub>
</p>


<p align="center">˚ ༘ ♡ ⋆｡˚ ❀ ˚｡⋆ ♡ ༘ ˚</p>

## ♡ Problemas y cómo los resolví
- **Puertos cerrados por defecto:** AWS bloquea todo el tráfico de entrada que no se haya permitido en el
  grupo de seguridad, así que para ver las webs hubo que abrir expresamente el puerto 80 (HTTP) en las dos
  instancias.
- **Preparar la clave en Windows para OpenSSH:** el cliente SSH de Windows es exigente con el archivo de
  la clave. Convertí los saltos de línea al formato de Linux (`\n`) y lo guardé en ASCII, y con `icacls`
  quité los permisos heredados para que solo mi usuario pudiera leerla. Si otros usuarios pueden leer la
  clave privada, SSH se niega a usarla por seguridad.
- **Aviso de "host desconocido" al conectar por SSH la primera vez:** es normal. El cliente guarda la
  huella del servidor en `known_hosts` para avisar si cambia en futuras conexiones (podría ser un ataque
  de intermediario).

<p align="center">˚ ༘ ♡ ⋆｡˚ ❀ ˚｡⋆ ♡ ༘ ˚</p>

## ✦ Tecnologías

<p>
<img src="https://img.shields.io/badge/AWS%20EC2-B9A3E3?style=flat-square" alt="AWS EC2"/>
<img src="https://img.shields.io/badge/VPC-E7A3C3?style=flat-square" alt="VPC"/>
<img src="https://img.shields.io/badge/Subredes%20p%C3%BAblicas%20y%20privadas-B9A3E3?style=flat-square" alt="Subredes públicas y privadas"/>
<img src="https://img.shields.io/badge/Ubuntu%20Server-E7A3C3?style=flat-square" alt="Ubuntu Server"/>
<img src="https://img.shields.io/badge/Windows%20Server-B9A3E3?style=flat-square" alt="Windows Server"/>
<img src="https://img.shields.io/badge/nginx-E7A3C3?style=flat-square" alt="nginx"/>
<img src="https://img.shields.io/badge/IIS-B9A3E3?style=flat-square" alt="IIS"/>
<img src="https://img.shields.io/badge/SSH%20con%20claves-E7A3C3?style=flat-square" alt="SSH con claves"/>
<img src="https://img.shields.io/badge/RDP-B9A3E3?style=flat-square" alt="RDP"/>
<img src="https://img.shields.io/badge/Grupos%20de%20seguridad-E7A3C3?style=flat-square" alt="Grupos de seguridad"/>
</p>


<p align="center">˚ ༘ ♡ ⋆｡˚ ❀ ˚｡⋆ ♡ ༘ ˚</p>

## ❁ Qué he aprendido
- A desplegar y administrar servidores en la nube y a controlar el acceso con grupos de seguridad.
- A separar una red en zona pública y privada y a entrar en la privada a través de un bastión.
- La diferencia entre autenticarse por SSH con clave y por contraseña.
- A montar un servidor web básico tanto en Linux como en Windows.

<p align="center">˚ ༘ ♡ ⋆｡˚ ❀ ˚｡⋆ ♡ ༘ ˚</p>

<div align="center">

<a href="https://maite-willinski.github.io"><img src="https://img.shields.io/badge/Ver-portafolio-E7A3C3?style=for-the-badge&labelColor=F1ECFA" alt="Ver: portafolio"/></a>
<a href="https://www.linkedin.com/in/maite-willinski-gonz%C3%A1lez-b05706268/"><img src="https://img.shields.io/badge/Hablemos-LinkedIn-B9A3E3?style=for-the-badge&labelColor=F1ECFA&logo=linkedin&logoColor=3B2470" alt="Hablemos: LinkedIn"/></a>

<sub>Hecho con ♡ por Maite Willinski · Técnica SMR y estudiante de ASIR</sub>

<img src="https://capsule-render.vercel.app/api?section=footer&type=waving&height=100&color=0:F6D3E3,50:E4D8F7,100:C9B6EC" width="100%"/>

</div>
