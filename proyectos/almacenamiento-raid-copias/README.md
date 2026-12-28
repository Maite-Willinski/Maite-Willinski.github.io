<div align="center">

<img src="https://capsule-render.vercel.app/api?type=waving&height=220&color=0:E7A3C3,50:B9A3E3,100:7A4FC0&text=Almacenamiento%2C%20RAID%20y%20copias&fontColor=3B2470&fontSize=42&fontAlignY=38&desc=Particiones%20%C2%B7%20LVM%20%C2%B7%20cuotas%20%C2%B7%20RAID%200%2F1%2F5%20%C2%B7%20copias%20en%20local%20y%20en%20S3&descSize=16&descAlignY=58&animation=fadeIn" width="100%"/>

<img src="https://img.shields.io/badge/M%C3%B3dulo-Implantaci%C3%B3n%20de%20Sistemas%20Operativos-B9A3E3?style=for-the-badge&labelColor=F1ECFA" alt="Módulo: Implantación de Sistemas Operativos"/>
<img src="https://img.shields.io/badge/ASIR-1.%C2%BA%20curso-E7A3C3?style=for-the-badge&labelColor=F1ECFA" alt="ASIR: 1.º curso"/>
<img src="https://img.shields.io/badge/Fecha-diciembre%202026-B9A3E3?style=for-the-badge&labelColor=F1ECFA" alt="Fecha: diciembre 2026"/>

<sub><a href="https://maite-willinski.github.io">♡ Volver al portafolio</a> &nbsp;·&nbsp; <a href="https://github.com/Maite-Willinski/Maite-Willinski.github.io">❀ Ver todos los proyectos</a></sub>

</div>

<br>

<table align="center"><tr><td align="center">
<br>
<i>Gestión completa del almacenamiento de un servidor: discos, LVM, cuotas, RAID en Windows y Linux (también en AWS) y copias de seguridad que he restaurado de verdad.</i>
<br><br>
</td></tr></table>

> [!NOTE]
> **Privacidad ♡** No se muestran el ID de la cuenta de AWS ni los identificadores de propietario de los volúmenes. Las IP 172.31.x.x son privadas de AWS.


<p align="center">˚ ༘ ♡ ⋆｡˚ ❀ ˚｡⋆ ♡ ༘ ˚</p>

## ❀ Objetivo
Gestionar el almacenamiento de un servidor de principio a fin: particionar y montar discos, agrupar
discos con LVM, limitar el espacio de cada usuario con cuotas, montar RAID en Windows y Linux (también
en la nube) y comprobar que se recuperan cuando falla un disco, y hacer y restaurar copias de seguridad
en local y en Amazon S3.


<p align="center">˚ ༘ ♡ ⋆｡˚ ❀ ˚｡⋆ ♡ ༘ ˚</p>

## ✿ Qué he hecho

### ✿ Paso 1 · Particiones y montaje automático en Linux
Con GParted creé tres particiones ext4 en un disco de 20 GB, después eliminé una, reduje otra y extendí
la tercera. Para que se monten solas al arrancar las añadí a `/etc/fstab` usando su **UUID**, que no
cambia aunque el disco pase de `/dev/sdb` a otro nombre:
<p align="center">
  <img src="img/fstab.png" alt="/etc/fstab con las dos particiones" width="86%"/>
  <br><sub>⋆ /etc/fstab con las dos particiones ⋆</sub>
</p>

### ✿ Paso 2 · LVM: dos discos como si fueran uno
Junté dos discos de 15 GB en un grupo de volúmenes (`vg_MWG`) y creé un volumen lógico de 30 GB
(`lv_MWG`). `lvdisplay -m` muestra que el volumen está repartido en dos segmentos, uno en cada disco:
<p align="center">
  <img src="img/lvdisplay.png" alt="lvdisplay -m con los dos segmentos" width="86%"/>
  <br><sub>⋆ lvdisplay -m con los dos segmentos ⋆</sub>
</p>
<p align="center">
  <img src="img/df_lvm.png" alt="El volumen lógico montado en /mnt/lvm_MWG" width="86%"/>
  <br><sub>⋆ El volumen lógico montado en /mnt/lvm_MWG ⋆</sub>
</p>

### ✿ Paso 3 · Cuotas de disco
Limité el espacio de un usuario en Windows Server (4 GB con aviso a 1,46 GB) y en Ubuntu:

| | Límite blando | Límite duro | Periodo de gracia |
| --- | --- | --- | --- |
| Ubuntu (`setquota`) | 1500 MB | 4096 MB | 3 días |

Al superar el límite blando, `quota` marca el uso con un asterisco y empieza a contar el periodo de gracia:
<p align="center">
  <img src="img/repquota.png" alt="repquota con los límites" width="86%"/>
  <br><sub>⋆ repquota con los límites ⋆</sub>
</p>
<p align="center">
  <img src="img/quota_usuario.png" alt="quota -vs: límite blando superado" width="86%"/>
  <br><sub>⋆ quota -vs: límite blando superado ⋆</sub>
</p>

### ✿ Paso 4 · RAID en Windows
- **Espacios de almacenamiento (paridad, equivalente a RAID 5):** desconecté un disco y el grupo siguió
  funcionando en "resistencia reducida". Añadí un disco nuevo para recuperar la redundancia.
- **Discos dinámicos en una instancia EC2:** creé un volumen seccionado (RAID 0) y uno reflejado (RAID 1)
  con dos volúmenes EBS, y desasocié un disco del RAID 1 para comprobar que los datos seguían accesibles.

<p align="center">
  <img src="img/espacios_almacenamiento.png" alt="Espacio de almacenamiento con un disco con advertencia" width="86%"/>
  <br><sub>⋆ Espacio de almacenamiento con un disco con advertencia ⋆</sub>
</p>

### ✿ Paso 5 · RAID 5 por software en Linux con mdadm (AWS)
En una instancia Ubuntu creé un RAID 5 con tres volúmenes EBS de 15 GB, que da 30 GB útiles: la
capacidad de un disco se usa para la paridad.
<p align="center">
  <img src="img/mdadm_raid5.png" alt="RAID 5 creado: tres discos activos" width="86%"/>
  <br><sub>⋆ RAID 5 creado: tres discos activos ⋆</sub>
</p>

Después desasocié uno de los discos desde la consola de AWS, añadí uno nuevo y el RAID empezó a
reconstruirse solo, sin perder datos (`clean, degraded, recovering` · `Rebuild Status: 57%`):
<p align="center">
  <img src="img/mdadm_reconstruyendo.png" alt="RAID 5 reconstruyéndose con el disco nuevo" width="86%"/>
  <br><sub>⋆ RAID 5 reconstruyéndose con el disco nuevo ⋆</sub>
</p>

### ✿ Paso 6 · Discos EBS compartidos entre Windows y Linux
Creé un volumen EBS de 15 GB, lo particioné y lo formateé en NTFS desde Windows Server, lo desasocié y
lo conecté a una instancia Ubuntu, donde lo monté con `mount -t ntfs3` y vi las mismas carpetas:
<p align="center">
  <img src="img/ebs_montaje.png" alt="Volumen NTFS montado en Ubuntu" width="86%"/>
  <br><sub>⋆ Volumen NTFS montado en Ubuntu ⋆</sub>
</p>

### ✿ Paso 7 · Copias de seguridad
- **Windows Server Backup:** una copia programada de la carpeta Users dos veces al día y una copia
  completa del servidor a las 21:00, que después usé para recuperar el sistema entero desde el entorno
  de recuperación.

<p align="center">
  <img src="img/wbadmin_completa.png" alt="Copia completa programada" width="86%"/>
  <br><sub>⋆ Copia completa programada ⋆</sub>
</p>

- **Amazon S3:** subí la copia a un bucket con **control de versiones** activado. Al volver a subir el
  mismo archivo, S3 guarda las dos versiones en lugar de sobrescribir. Al terminar vacié y eliminé el
  bucket para no generar costes.

<p align="center">
  <img src="img/s3_versiones.png" alt="Dos versiones del mismo archivo en S3" width="86%"/>
  <br><sub>⋆ Dos versiones del mismo archivo en S3 ⋆</sub>
</p>


<p align="center">˚ ༘ ♡ ⋆｡˚ ❀ ˚｡⋆ ♡ ༘ ˚</p>

## ♡ Problemas y cómo los resolví
- **El RAID 5 se reconstruye solo, pero tarda:** después de añadir el disco nuevo, `mdadm --detail`
  muestra el progreso (`Rebuild Status`). Hasta que llega al 100 % el RAID está degradado y, si fallara
  otro disco, se perderían los datos.
- **Mensajes `Cannot stat() mounted device tmpfs` en quota:** son avisos sobre sistemas de archivos
  temporales en memoria, que no tienen cuotas. No afectan al resultado.

<p align="center">˚ ༘ ♡ ⋆｡˚ ❀ ˚｡⋆ ♡ ༘ ˚</p>

## ✦ Tecnologías

<p>
<img src="https://img.shields.io/badge/GParted-B9A3E3?style=flat-square" alt="GParted"/>
<img src="https://img.shields.io/badge/fstab-E7A3C3?style=flat-square" alt="fstab"/>
<img src="https://img.shields.io/badge/LVM-B9A3E3?style=flat-square" alt="LVM"/>
<img src="https://img.shields.io/badge/Cuotas%20%28Windows%20y%20Linux%29-E7A3C3?style=flat-square" alt="Cuotas (Windows y Linux)"/>
<img src="https://img.shields.io/badge/Espacios%20de%20almacenamiento-B9A3E3?style=flat-square" alt="Espacios de almacenamiento"/>
<img src="https://img.shields.io/badge/RAID%200%2C%201%20y%205-E7A3C3?style=flat-square" alt="RAID 0, 1 y 5"/>
<img src="https://img.shields.io/badge/mdadm-B9A3E3?style=flat-square" alt="mdadm"/>
<img src="https://img.shields.io/badge/AWS%20EBS-E7A3C3?style=flat-square" alt="AWS EBS"/>
<img src="https://img.shields.io/badge/Windows%20Server%20Backup-B9A3E3?style=flat-square" alt="Windows Server Backup"/>
<img src="https://img.shields.io/badge/Amazon%20S3-E7A3C3?style=flat-square" alt="Amazon S3"/>
</p>


<p align="center">˚ ༘ ♡ ⋆｡˚ ❀ ˚｡⋆ ♡ ༘ ˚</p>

## ❁ Qué he aprendido
- La diferencia entre RAID 0, 1 y 5: cuánto espacio se aprovecha y cuántos discos pueden fallar.
- Que un RAID **no es una copia de seguridad**: protege de un disco averiado, no de borrar un archivo.
  Para eso están las copias programadas y el versionado de S3.
- A ampliar espacio con LVM y a repartirlo con cuotas para que un usuario no llene el servidor.

<p align="center">˚ ༘ ♡ ⋆｡˚ ❀ ˚｡⋆ ♡ ༘ ˚</p>

<div align="center">

<a href="https://maite-willinski.github.io"><img src="https://img.shields.io/badge/Ver-portafolio-E7A3C3?style=for-the-badge&labelColor=F1ECFA" alt="Ver: portafolio"/></a>
<a href="https://www.linkedin.com/in/maite-willinski-gonz%C3%A1lez-b05706268/"><img src="https://img.shields.io/badge/Hablemos-LinkedIn-B9A3E3?style=for-the-badge&labelColor=F1ECFA&logo=linkedin&logoColor=3B2470" alt="Hablemos: LinkedIn"/></a>

<sub>Hecho con ♡ por Maite Willinski · Técnica SMR y estudiante de ASIR</sub>

<img src="https://capsule-render.vercel.app/api?section=footer&type=waving&height=100&color=0:E7A3C3,50:B9A3E3,100:7A4FC0" width="100%"/>

</div>
