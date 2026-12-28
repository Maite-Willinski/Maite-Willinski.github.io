<div align="center">

<img src="img/portada.png" alt="Portada del proyecto: Scripts de administración" width="100%"/>

<img src="https://img.shields.io/badge/M%C3%B3dulo-Implantaci%C3%B3n%20de%20Sistemas%20Operativos-B9A3E3?style=for-the-badge&labelColor=F1ECFA" alt="Módulo: Implantación de Sistemas Operativos"/>
<img src="https://img.shields.io/badge/ASIR-1.%C2%BA%20curso-E7A3C3?style=for-the-badge&labelColor=F1ECFA" alt="ASIR: 1.º curso"/>
<img src="https://img.shields.io/badge/Fecha-diciembre%202026-B9A3E3?style=for-the-badge&labelColor=F1ECFA" alt="Fecha: diciembre 2026"/>

<sub><a href="https://maite-willinski.github.io">♡ Volver al portafolio</a> &nbsp;·&nbsp; <a href="https://github.com/Maite-Willinski/Maite-Willinski.github.io">❀ Ver todos los proyectos</a></sub>

</div>

<br>

<table align="center"><tr><td align="center">
<br>
<i>Scripts en Bash y PowerShell que automatizan lo que hice a mano en las prácticas: altas de usuarios desde un CSV, copias de seguridad con cron y revisión de discos, RAID y red.</i>
<br><br>
</td></tr></table>

> [!NOTE]
> **Privacidad ♡** Las contraseñas no se guardan en ningún fichero: se generan al momento y solo se muestran una vez. El CSV de ejemplo usa los usuarios ficticios de las prácticas.

> **Estado ✦** Los scripts de Linux están probados. Los de PowerShell están pendientes de probar en Windows Server.


<p align="center">˚ ༘ ♡ ⋆｡˚ ❀ ˚｡⋆ ♡ ༘ ˚</p>

## ❀ Objetivo
Automatizar tareas que en las prácticas hice a mano, comando a comando: dar de alta usuarios, hacer
copias de seguridad y revisar el estado de un equipo. En un servidor real estas tareas se repiten
cada semana, y un script las hace igual cada vez y sin olvidar ningún paso.


<p align="center">˚ ༘ ♡ ⋆｡˚ ❀ ˚｡⋆ ♡ ༘ ˚</p>

## ✿ Qué he hecho

### ✿ Paso 1 · Alta de usuarios desde un CSV (Linux y Windows)
`linux/crear_usuarios.sh` y `windows/Crear-Usuarios.ps1` leen un CSV con usuario, grupo y fecha de
caducidad y, por cada fila:
- crean el grupo si no existe,
- crean el usuario (si ya existe, lo saltan sin tocarlo),
- le ponen una contraseña temporal aleatoria y le obligan a cambiarla al entrar.

```
sudo ./linux/crear_usuarios.sh ejemplos/usuarios.csv
.\windows\Crear-Usuarios.ps1 -Csv .\ejemplos\usuarios.csv
```

Son los mismos comandos de la práctica de usuarios (`useradd`, `chage -d 0`, `New-LocalUser`,
`Add-LocalGroupMember`), pero recorriendo una lista.

### ✿ Paso 2 · Copias de seguridad con rotación (Linux)
`linux/copia_seguridad.sh` comprime una carpeta con la fecha en el nombre, comprueba que el archivo
se puede leer, borra las copias con más días de los indicados y, si se le da un bucket, la sube a S3.
Deja un registro en `copias.log`.

```
./linux/copia_seguridad.sh /home /copias 7
BUCKET=mi-bucket ./linux/copia_seguridad.sh /home /copias 7
```

Para que se haga sola todos los días a las 21:00, igual que la copia programada de Windows Server
Backup de la práctica, se añade a cron (`crontab -e`):

```
0 21 * * * /usr/local/bin/copia_seguridad.sh /home /copias 7
```

### ✿ Paso 3 · Estado de discos, RAID y cuotas (Linux)
`linux/estado_discos.sh` revisa:
- el espacio de cada disco, y avisa a partir de un umbral (80 % por defecto),
- los RAID de mdadm, leyendo `/proc/mdstat`: si un disco falta lo marca como degradado y muestra
  el porcentaje de reconstrucción,
- los usuarios que han superado su cuota (`repquota`).

Termina con código 1 si encuentra algún problema, así se puede lanzar desde cron o desde una
herramienta de monitorización.

```
== RAID por software (mdadm) ==
  [!] /dev/md0 degradado [UU_]
      reconstruyendo: 57.0%
  [ok] /dev/md1 [UU]
```

### ✿ Paso 4 · Revisión rápida de un equipo Windows
`windows/Estado-Sistema.ps1` hace la primera revisión que haría ante una incidencia de soporte:
espacio en los discos, servicios que deberían estar en marcha y la red por pasos (puerta de enlace,
Internet y DNS), para saber en qué punto falla la conexión.

```
.\windows\Estado-Sistema.ps1 -Umbral 85 -Servicios sshd,Spooler
```


<p align="center">˚ ༘ ♡ ⋆｡˚ ❀ ˚｡⋆ ♡ ༘ ˚</p>

## ✿ Comandos de cada práctica

Además de estos scripts, cada práctica del portafolio tiene los comandos que usé en ella:

| Práctica | Qué hay |
| --- | --- |
| [Redes y Wireshark](../redes-wireshark/comandos.md) | arp, ipconfig, netstat y filtros de Wireshark |
| [Switches y Spanning Tree](../conmutacion-stp/comandos.md) | Cisco IOS y configuración del switch |
| [Arranque dual y GRUB](../arranque-dual-grub/comandos.md) | VBoxManage, lsblk, chroot y grub-install |
| [Servidores y VPC en AWS](../servidores-web-aws/comandos.md) | ssh, icacls y datos de usuario de EC2 |
| [Red en Windows y Ubuntu](../redes-windows-ubuntu/comandos.md) | PowerShell, netplan, ip, ss y hosts |
| [Usuarios, grupos y servicios](../usuarios-servicios/comandos.md) | useradd, usermod, chage, LocalUser y systemctl |
| [Almacenamiento, RAID y copias](../almacenamiento-raid-copias/comandos.md) | fstab, LVM, cuotas, EBS y mdadm |
| [Base de datos en MySQL](../bd-seguridad-cimas/sql/creaSeguridadCimas.sql) | script SQL de creación de la base de datos |

## ❀ Problemas que tienen en cuenta los scripts
- **CSV guardado desde Excel:** en Windows cada línea termina en `\r\n`, y ese `\r` se quedaría
  pegado a la fecha de caducidad y `useradd` la rechazaría. El script lo quita antes de usarla.
- **Ejecutar el script dos veces:** si un usuario ya existe, `useradd` da error. El script lo
  comprueba antes con `id` y lo salta.
- **Probar el aviso de RAID sin tener uno:** la ruta de `/proc/mdstat` se puede cambiar con la
  variable `MDSTAT` para probarlo con una copia de la salida de un RAID 5 degradado.

<p align="center">˚ ༘ ♡ ⋆｡˚ ❀ ˚｡⋆ ♡ ༘ ˚</p>

## ✦ Tecnologías

<p>
<img src="https://img.shields.io/badge/Bash-B9A3E3?style=flat-square" alt="Bash"/>
<img src="https://img.shields.io/badge/PowerShell-E7A3C3?style=flat-square" alt="PowerShell"/>
<img src="https://img.shields.io/badge/cron-B9A3E3?style=flat-square" alt="cron"/>
<img src="https://img.shields.io/badge/tar-E7A3C3?style=flat-square" alt="tar"/>
<img src="https://img.shields.io/badge/mdadm-B9A3E3?style=flat-square" alt="mdadm"/>
<img src="https://img.shields.io/badge/cuotas-E7A3C3?style=flat-square" alt="cuotas"/>
<img src="https://img.shields.io/badge/AWS%20CLI%20%28S3%29-B9A3E3?style=flat-square" alt="AWS CLI (S3)"/>
</p>


<p align="center">˚ ༘ ♡ ⋆｡˚ ❀ ˚｡⋆ ♡ ༘ ˚</p>

## ❁ Qué he aprendido
- A comprobar todo antes de actuar (si existe el grupo, si existe el usuario, si la copia se puede
  leer), para que un script se pueda ejecutar varias veces sin romper nada.
- A devolver un código de salida distinto de 0 cuando algo va mal, que es lo que miran cron y las
  herramientas de monitorización.
- A no dejar contraseñas escritas en los scripts ni en los ficheros.

<p align="center">˚ ༘ ♡ ⋆｡˚ ❀ ˚｡⋆ ♡ ༘ ˚</p>

<div align="center">

<a href="https://maite-willinski.github.io"><img src="https://img.shields.io/badge/Ver-portafolio-E7A3C3?style=for-the-badge&labelColor=F1ECFA" alt="Ver: portafolio"/></a>
<a href="https://www.linkedin.com/in/maite-willinski-gonz%C3%A1lez-b05706268/"><img src="https://img.shields.io/badge/Hablemos-LinkedIn-B9A3E3?style=for-the-badge&labelColor=F1ECFA&logo=linkedin&logoColor=3B2470" alt="Hablemos: LinkedIn"/></a>

<sub>Hecho con ♡ por Maite Willinski · Técnica SMR y estudiante de ASIR</sub>

<img src="https://capsule-render.vercel.app/api?section=footer&type=waving&height=100&color=0:E7A3C3,50:B9A3E3,100:7A4FC0" width="100%"/>

</div>
