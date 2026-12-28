# Comandos · Switches y Spanning Tree

Comandos y ficheros de configuración tal y como aparecen en las capturas de la práctica.
Solo se incluye lo que se ve en ellas; las IP públicas y las MAC son ficticias.
La configuración completa del switch está en [config/MaitePAR03.txt](config/MaitePAR03.txt).

## Cisco IOS (switch)

```text
enable
show mac-address-table
clear mac-address-table dynamic
show interfaces status
```

Configuración de un grupo de puertos a la vez:

```text
configure terminal
interface range fastEthernet 0/2 - 7
 description Puertos para conectar servidores
 speed 100
 duplex full
 no mdix auto
 shutdown
end
```

## PC del laboratorio (Packet Tracer)

```bat
arp -a
ping 10.50.0.199
arp -a
```
