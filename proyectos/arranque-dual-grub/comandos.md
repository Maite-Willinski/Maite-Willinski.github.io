# Comandos · Arranque dual y GRUB

Comandos y ficheros de configuración tal y como aparecen en las capturas de la práctica.
Solo se incluye lo que se ve en ellas; las IP públicas y las MAC son ficticias.

## Comprobar la máquina virtual (Windows, Símbolo del sistema)

```bat
"c:\Program Files\Oracle\VirtualBox\vboxmanage" showvminfo ISODual26-27 --machinereadable | findstr /i "memory cpus firmware SecureBoot"
```

## Ver las particiones del disco (Ubuntu)

```bash
sudo lsblk /dev/sda -o NAME,FSTYPE,FSVER,SIZE,TYPE,MOUNTPOINTS
```

## Recuperar GRUB desde el live de Ubuntu

```bash
# Montar el sistema instalado y la partición EFI
sudo mount /dev/sda5 /mnt
sudo mount /dev/sda1 /mnt/boot/efi

# Dar acceso a los dispositivos y al núcleo desde dentro
sudo mount --bind /dev  /mnt/dev
sudo mount --bind /proc /mnt/proc
sudo mount --bind /sys  /mnt/sys

# Entrar en el sistema instalado
sudo chroot /mnt

# Reinstalar GRUB para UEFI y regenerar el menú
grub-install --target=x86_64-efi /dev/sda
update-grub
```

> `grub-install /dev/sda` sin `--target` falló porque intentaba instalar la versión para BIOS
> (`/usr/lib/grub/i386-pc/modinfo.sh doesn't exist`); la máquina arranca en modo UEFI.
