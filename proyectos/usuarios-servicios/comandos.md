# Comandos · Usuarios, grupos y servicios

Comandos y ficheros de configuración tal y como aparecen en las capturas de la práctica.
Solo se incluye lo que se ve en ellas; las IP públicas y las MAC son ficticias.
No se incluyen las contraseñas que se usaron en la práctica.

## Windows Server: grupos y usuarios

```bat
:: CMD
net localgroup G_Tecnicos /add
```

```powershell
# PowerShell
New-LocalGroup -Name "G_Administrativos"
Get-LocalUser U_Adm_Alejandro | Select *
Get-LocalGroupMember G_Administrativos
Add-LocalGroupMember -Group "G_Directores" -Member "U_Tec_Sofia_WilGon"
Remove-LocalGroupMember -Group "G_Tecnicos" -Member "U_Tec_Sofia_WilGon"
Remove-LocalUser -Name "U_Dir_WilGon"
```

## Linux: grupos y usuarios

```bash
sudo groupadd directivos
sudo useradd -m -s /bin/bash -g directivos -G adm,cdrom -c "Directora de la empresa" ana_willinski_gonzalez
sudo useradd -m -g administrativos -e 2027-12-31 alejandro   # cuenta que caduca
sudo passwd -e alejandro                                     # cambio de contraseña obligatorio
sudo chage -l alejandro                                      # ver caducidad de cuenta y contraseña
sudo gpasswd -d alejandro directivos                         # sacarlo de un grupo

# Mover la carpeta personal de ana a otra ruta (con su contenido)
sudo usermod -d /home/perfiles/ana -m ana_willinski_gonzalez
sudo ls -la /home/perfiles/ana
```

## Linux en AWS: servicios con systemd

```bash
sudo systemctl stop apache2
sudo systemctl start apache2
sudo systemctl enable apache2     # arranca solo al encender
sudo systemctl status apache2
sudo systemctl disable apache2
sudo systemctl mask apache2       # bloqueado: no se puede arrancar ni a mano
sudo systemctl unmask apache2
```

## Windows en AWS: servicio SSH

```powershell
Start-Service sshd
Get-Service sshd
```
