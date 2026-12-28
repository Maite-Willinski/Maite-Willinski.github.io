# Comandos · Redes y Wireshark

Comandos y ficheros de configuración tal y como aparecen en las capturas de la práctica.
Solo se incluye lo que se ve en ellas; las IP públicas y las MAC son ficticias.

## Windows (Símbolo del sistema)

```bat
:: Ver la tabla ARP (IP → MAC de los equipos con los que he hablado)
arp -a

:: Vaciar la tabla ARP para obligar al equipo a preguntar de nuevo (como administradora)
arp -d *

:: Vaciar la caché DNS para que vuelva a hacer la consulta
ipconfig /flushdns

:: Conexiones abiertas con su puerto y el PID del proceso
netstat -ano
```

## Filtros de Wireshark

```text
arp
dns
http.request.method == "GET"
```
