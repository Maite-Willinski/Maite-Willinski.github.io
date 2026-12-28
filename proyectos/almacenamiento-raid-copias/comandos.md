# Comandos · Almacenamiento, RAID y copias

Comandos y ficheros de configuración tal y como aparecen en las capturas de la práctica.
Solo se incluye lo que se ve en ellas; las IP públicas y las MAC son ficticias.
El fichero fstab está en [config/fstab](config/fstab). Las cuotas, los RAID de Windows y las copias de Windows Server Backup se hicieron desde la interfaz gráfica.

## Particiones y montaje automático

```bash
cat /etc/fstab
df -h
```

## LVM

```bash
sudo lvs
sudo lvdisplay -m
```

## Cuotas de disco

```bash
sudo repquota -s /mnt/disco2particion1   # informe de cuotas de todos los usuarios
quota -vs                                # cuota del usuario actual (como maite)
```

## Disco EBS formateado en Windows y montado en Ubuntu (AWS)

```bash
lsblk
sudo mkdir /mnt/ebs
sudo mount -t ntfs3 /dev/nvme1n1p2 /mnt/ebs
ls -l /mnt/ebs
```

## RAID 5 con mdadm (AWS)

```bash
sudo mdadm --detail /dev/md0
```
