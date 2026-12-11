<div align="center">

<img src="https://capsule-render.vercel.app/api?type=waving&height=220&color=0:F6D3E3,50:E4D8F7,100:C9B6EC&text=Usuarios%20y%20servicios&fontColor=3B2470&fontSize=42&fontAlignY=38&desc=Windows%20Server%20%C2%B7%20PowerShell%20%C2%B7%20Linux%20%C2%B7%20systemd%20%C2%B7%20AWS&descSize=16&descAlignY=58&animation=fadeIn" width="100%"/>

<img src="https://img.shields.io/badge/M%C3%B3dulo-Implantaci%C3%B3n%20de%20Sistemas%20Operativos-B9A3E3?style=for-the-badge&labelColor=F1ECFA" alt="Módulo: Implantación de Sistemas Operativos"/>
<img src="https://img.shields.io/badge/ASIR-1.%C2%BA%20curso-E7A3C3?style=for-the-badge&labelColor=F1ECFA" alt="ASIR: 1.º curso"/>
<img src="https://img.shields.io/badge/Fecha-Diciembre%202026-B9A3E3?style=for-the-badge&labelColor=F1ECFA" alt="Fecha: Diciembre 2026"/>

<sub><a href="https://maite-willinski.github.io">♡ Volver al portafolio</a> &nbsp;·&nbsp; <a href="https://github.com/Maite-Willinski/Maite-Willinski.github.io">❀ Ver todos los proyectos</a></sub>

</div>

<br>

<table align="center"><tr><td align="center">
<br>
<i>Gestioné usuarios, grupos y políticas de contraseñas en Windows Server y Ubuntu, y controlé servicios con systemd y PowerShell en instancias de AWS.</i>
<br><br>
</td></tr></table>

> [!NOTE]
> **Privacidad ♡** Los usuarios de la práctica son ficticios. No se muestran contraseñas, y las IP que aparecen (172.31.x.x) son privadas de AWS.


<p align="center">˚ ༘ ♡ ⋆｡˚ ❀ ˚｡⋆ ♡ ༘ ˚</p>

## ❀ Objetivo
Administrar cuentas de usuario y grupos en Windows Server 2025 y en Ubuntu, aplicar políticas de
contraseñas y de bloqueo de cuenta, y controlar servicios del sistema (Apache en Linux y OpenSSH en
Windows) en instancias de AWS.


<p align="center">˚ ༘ ♡ ⋆｡˚ ❀ ˚｡⋆ ♡ ༘ ˚</p>

## ✿ Qué he hecho

### ✿ Paso 1 · Usuarios y grupos en Windows Server, de tres formas
Creé los mismos tipos de objetos con tres herramientas distintas, para comparar:

| Herramienta | Ejemplo |
| --- | --- |
| Interfaz gráfica (`lusrmgr.msc`) | Grupo G_Directores y una usuaria miembro de ese grupo |
| CMD | `net localgroup G_Tecnicos /add` y `net user ... /active:no` (cuenta creada deshabilitada) |
| PowerShell | `New-LocalGroup`, `New-LocalUser` con fecha de caducidad de la cuenta y sin poder cambiar la contraseña |

Con PowerShell comprobé el resultado: la cuenta caduca en un año y `UserMayChangePassword` está en `False`.
<p align="center">
  <img src="img/ps_usuario.png" alt="Get-LocalUser con caducidad y sin cambio de contraseña" width="86%"/>
  <br><sub>⋆ Get-LocalUser con caducidad y sin cambio de contraseña ⋆</sub>
</p>

Después gestioné el ciclo de vida de las cuentas con cmdlets: `Get-LocalUser` para listarlas,
`Disable-LocalUser`, `Add-LocalGroupMember` / `Remove-LocalGroupMember` para cambiar de grupo y
`Remove-LocalUser` para eliminar.
<p align="center">
  <img src="img/ps_grupos.png" alt="Cambios de grupo y eliminación de una cuenta" width="86%"/>
  <br><sub>⋆ Cambios de grupo y eliminación de una cuenta ⋆</sub>
</p>

### ✿ Paso 2 · Directivas de seguridad local
Con `secpol.msc` configuré:

| Directiva | Valor |
| --- | --- |
| Vigencia máxima de la contraseña | 15 días |
| Longitud mínima | 6 caracteres |
| Umbral de bloqueo | 2 intentos fallidos |
| Duración del bloqueo | 5 minutos |
| Restablecer el contador tras | 1 minuto |

<p align="center">
  <img src="img/directiva_contrasenas.png" alt="Directiva de contraseñas" width="86%"/>
  <br><sub>⋆ Directiva de contraseñas ⋆</sub>
</p>
<p align="center">
  <img src="img/directiva_bloqueo.png" alt="Directiva de bloqueo de cuenta" width="86%"/>
  <br><sub>⋆ Directiva de bloqueo de cuenta ⋆</sub>
</p>

### ✿ Paso 3 · Usuarios y grupos en Linux
Con un único comando por tarea:

```bash
sudo groupadd directivos
sudo useradd -m -s /bin/bash -g directivos -G adm,cdrom -c "Directora de la empresa" ana_willinski_gonzalez
sudo useradd -m -g administrativos -e 2027-12-31 alejandro   # cuenta que caduca
sudo passwd -e alejandro                                     # cambio de contraseña obligatorio
sudo gpasswd -d alejandro directivos                         # sacarlo de un grupo
```

<p align="center">
  <img src="img/useradd.png" alt="useradd con grupo principal, secundarios, shell y comentario" width="86%"/>
  <br><sub>⋆ useradd con grupo principal, secundarios, shell y comentario ⋆</sub>
</p>

`chage -l` confirma que la cuenta caduca el 31/12/2027 y que tendrá que cambiar la contraseña al entrar:
<p align="center">
  <img src="img/chage.png" alt="chage -l alejandro" width="86%"/>
  <br><sub>⋆ chage -l alejandro ⋆</sub>
</p>

También consulté `/etc/passwd`, `members` y `groups`, y moví el directorio personal de una usuaria a
otra ruta con `usermod -d ... -m`, que actualiza `/etc/passwd` y mueve los archivos conservando
propietario y permisos:
<p align="center">
  <img src="img/usermod.png" alt="usermod -d -m" width="86%"/>
  <br><sub>⋆ usermod -d -m ⋆</sub>
</p>
<p align="center">
  <img src="img/perfil_ana.png" alt="Nuevo directorio personal con sus permisos" width="86%"/>
  <br><sub>⋆ Nuevo directorio personal con sus permisos ⋆</sub>
</p>

### ✿ Paso 4 · Servicios con systemd en AWS (Ubuntu)
En una instancia EC2 con Apache practiqué todo el ciclo de un servicio:

| Comando | Qué hace |
| --- | --- |
| `systemctl stop` / `start` | Lo para o lo arranca ahora |
| `systemctl enable` / `disable` | Decide si arranca solo al encender el servidor |
| `systemctl status` | Muestra si está activo, su PID, memoria y los últimos registros |
| `systemctl mask` / `unmask` | Lo bloquea por completo enlazándolo a `/dev/null`, para que nada pueda arrancarlo |

<p align="center">
  <img src="img/apache_status.png" alt="systemctl status apache2" width="86%"/>
  <br><sub>⋆ systemctl status apache2 ⋆</sub>
</p>
<p align="center">
  <img src="img/apache_mask.png" alt="systemctl mask apache2" width="86%"/>
  <br><sub>⋆ systemctl mask apache2 ⋆</sub>
</p>

También accedí a la instancia por SSH con un usuario propio y comprobé que podía usar `sudo`.

### ✿ Paso 5 · OpenSSH en Windows Server (AWS)
En una instancia de Windows Server entré por Escritorio remoto con un usuario propio y por SSH como
Administrator. Detuve el servicio `sshd` desde la consola de Servicios y lo volví a arrancar con PowerShell:
<p align="center">
  <img src="img/sshd_windows.png" alt="Start-Service y Get-Service sshd" width="86%"/>
  <br><sub>⋆ Start-Service y Get-Service sshd ⋆</sub>
</p>


<p align="center">˚ ༘ ♡ ⋆｡˚ ❀ ˚｡⋆ ♡ ༘ ˚</p>

## ♡ Problemas y cómo los resolví
En esta práctica no tuve errores que resolver, pero hay dos detalles que conviene tener muy claros:
- **Enable y start no son lo mismo:** `enable` solo hace que el servicio arranque en el próximo
  encendido; para que funcione ya hay que hacer también `start` (o `enable --now`). Y `mask` va más allá
  de `disable`: ni siquiera se puede arrancar a mano hasta hacer `unmask`.
- **Mover un directorio personal:** si solo se cambia la ruta en `/etc/passwd`, los archivos se quedan en
  la carpeta antigua. Con `-m` el propio `usermod` los mueve.

<p align="center">˚ ༘ ♡ ⋆｡˚ ❀ ˚｡⋆ ♡ ༘ ˚</p>

## ✦ Tecnologías

<p>
<img src="https://img.shields.io/badge/Windows%20Server%202025-B9A3E3?style=flat-square" alt="Windows Server 2025"/>
<img src="https://img.shields.io/badge/PowerShell-E7A3C3?style=flat-square" alt="PowerShell"/>
<img src="https://img.shields.io/badge/CMD-B9A3E3?style=flat-square" alt="CMD"/>
<img src="https://img.shields.io/badge/secpol.msc-E7A3C3?style=flat-square" alt="secpol.msc"/>
<img src="https://img.shields.io/badge/Ubuntu-B9A3E3?style=flat-square" alt="Ubuntu"/>
<img src="https://img.shields.io/badge/useradd-E7A3C3?style=flat-square" alt="useradd"/>
<img src="https://img.shields.io/badge/chage-B9A3E3?style=flat-square" alt="chage"/>
<img src="https://img.shields.io/badge/systemd-E7A3C3?style=flat-square" alt="systemd"/>
<img src="https://img.shields.io/badge/Apache-B9A3E3?style=flat-square" alt="Apache"/>
<img src="https://img.shields.io/badge/OpenSSH-E7A3C3?style=flat-square" alt="OpenSSH"/>
<img src="https://img.shields.io/badge/AWS%20EC2-B9A3E3?style=flat-square" alt="AWS EC2"/>
</p>


<p align="center">˚ ༘ ♡ ⋆｡˚ ❀ ˚｡⋆ ♡ ༘ ˚</p>

## ❁ Qué he aprendido
- A gestionar usuarios y grupos en Windows con interfaz, CMD y PowerShell, y en Linux desde la terminal.
- A aplicar políticas de contraseñas y bloqueo de cuentas para endurecer un servidor.
- A controlar servicios con systemd y con PowerShell, y la diferencia entre parar, deshabilitar y enmascarar.

<p align="center">˚ ༘ ♡ ⋆｡˚ ❀ ˚｡⋆ ♡ ༘ ˚</p>

<div align="center">

<a href="https://maite-willinski.github.io"><img src="https://img.shields.io/badge/Ver-portafolio-E7A3C3?style=for-the-badge&labelColor=F1ECFA" alt="Ver: portafolio"/></a>
<a href="https://www.linkedin.com/in/maite-willinski-gonz%C3%A1lez-b05706268/"><img src="https://img.shields.io/badge/Hablemos-LinkedIn-B9A3E3?style=for-the-badge&labelColor=F1ECFA&logo=linkedin&logoColor=3B2470" alt="Hablemos: LinkedIn"/></a>

<sub>Hecho con ♡ por Maite Willinski · Técnica SMR y estudiante de ASIR</sub>

<img src="https://capsule-render.vercel.app/api?section=footer&type=waving&height=100&color=0:F6D3E3,50:E4D8F7,100:C9B6EC" width="100%"/>

</div>
