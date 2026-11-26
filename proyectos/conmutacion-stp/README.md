<div align="center">

<img src="https://capsule-render.vercel.app/api?type=waving&height=220&color=0:F6D3E3,50:E4D8F7,100:C9B6EC&text=Switches%20y%20Spanning%20Tree&fontColor=3B2470&fontSize=42&fontAlignY=38&desc=Dominios%20%C2%B7%20VLSM%20%C2%B7%20Cisco%20IOS%20%C2%B7%20PortFast%20%C2%B7%20STP&descSize=16&descAlignY=58&animation=fadeIn" width="100%"/>

<img src="https://img.shields.io/badge/M%C3%B3dulo-Planificaci%C3%B3n%20y%20Administraci%C3%B3n%20de%20Redes-B9A3E3?style=for-the-badge&labelColor=F1ECFA" alt="Módulo: Planificación y Administración de Redes"/>
<img src="https://img.shields.io/badge/ASIR-1.%C2%BA%20curso-E7A3C3?style=for-the-badge&labelColor=F1ECFA" alt="ASIR: 1.º curso"/>
<img src="https://img.shields.io/badge/Fecha-Noviembre%202026-B9A3E3?style=for-the-badge&labelColor=F1ECFA" alt="Fecha: Noviembre 2026"/>

<sub><a href="https://maite-willinski.github.io">♡ Volver al portafolio</a> &nbsp;·&nbsp; <a href="https://github.com/Maite-Willinski/Maite-Willinski.github.io">❀ Ver todos los proyectos</a></sub>

</div>

<br>

<table align="center"><tr><td align="center">
<br>
<i>Analicé los dominios de colisión y difusión de una red, la dividí con VLSM, configuré un switch Cisco por consola y estudié cómo Spanning Tree rompe el bucle de un anillo de switches.</i>
<br><br>
</td></tr></table>

> [!NOTE]
> **Privacidad ♡** El rango original de la práctica se ha sustituido por uno ficticio, 10.50.0.0/22, con la misma estructura. Las MAC son las que genera Packet Tracer, que son simuladas.


<p align="center">˚ ༘ ♡ ⋆｡˚ ❀ ˚｡⋆ ♡ ༘ ˚</p>

## ❀ Objetivo
Analizar una red con switches, routers, un punto de acceso y un repetidor: contar sus dominios de colisión
y de difusión, repartir un rango de IP con VLSM sin desperdiciar direcciones, configurar un switch Cisco
desde la consola y estudiar cómo Spanning Tree evita los bucles en un anillo de tres switches.


<p align="center">˚ ༘ ♡ ⋆｡˚ ❀ ˚｡⋆ ♡ ༘ ˚</p>

## ✿ Qué he hecho

### ✿ Paso 1 · Switch, hub y punto de acceso
Comparé tres dispositivos con 12 equipos transmitiendo a la vez:

| Dispositivo | Ancho de banda por equipo | Capa | Colisiones |
| --- | --- | --- | --- |
| Switch Multi-Gig (backplane de 12 Gbps) | ~1 Gbps de media (12 / 12), aunque cada puerto llega a 2,5 Gbps | 2 | Full-duplex, sin colisiones |
| Hub FastEthernet | ~8,3 Mbps (100 / 12, compartidos) | 1 | Half-duplex con CSMA/CD |
| Punto de acceso Wi-Fi 7 | Hasta ~3 Gbps, limitado por las antenas 2x2 del cliente | 1 y 2 | Medio compartido con CSMA/CA |

### ✿ Paso 2 · Dominios de colisión y de difusión
Sobre el diagrama de Packet Tracer marqué **12 dominios de colisión** (verde) y **4 de difusión** (rojo).

- **Dominios de colisión:** los crean cada puerto de un switch o un router. No los separan el repetidor, que solo repite la señal, ni los clientes de un mismo punto de acceso, que comparten el aire.
- **Dominios de difusión:** solo los separan los routers.

<p align="center">
  <img src="img/dominios.png" alt="Dominios de colisión (verde) y de difusión (rojo)" width="86%"/>
  <br><sub>⋆ Dominios de colisión (verde) y de difusión (rojo) ⋆</sub>
</p>

### ✿ Paso 3 · Subnetting con VLSM
Repartí un /22 (1024 direcciones) entre las cuatro subredes, de la más grande a la más pequeña y dando a
cada una el bloque mínimo en el que cabe (2ⁿ − 2 ≥ dispositivos):

| Subred | Dispositivos | Red | Rango útil | Difusión |
| --- | --- | --- | --- | --- |
| Switch1 | 99 | 10.50.0.0/25 | .1 – .126 | .127 |
| Switch0 + punto de acceso | 55 | 10.50.0.128/26 | .129 – .190 | .191 |
| Switch2 | 17 | 10.50.0.192/27 | .193 – .222 | .223 |
| LAN del router inalámbrico | 12 | 10.50.0.224/28 | .225 – .238 | .239 |

El resto del rango, de 10.50.0.240 a 10.50.3.255, queda libre para ampliar. En cada subred el router
tiene la primera IP útil (la puerta de enlace), y los switches, el punto de acceso y el repetidor también
tienen IP para gestionarlos en remoto.

### ✿ Paso 4 · Configuración de un switch Cisco por consola
Desde la CLI del switch:

```
hostname MaitePAR03
interface vlan 1
 ip address 10.50.0.130 255.255.255.192
 no shutdown
ip default-gateway 10.50.0.129
interface range fastEthernet 0/2 - 7
 description Puertos para conectar servidores
 speed 100
 duplex full
 no mdix auto
 spanning-tree portfast
copy running-config startup-config
```

Un switch no tiene IP en sus puertos. Para administrarlo en remoto, la IP se pone en la interfaz virtual
**VLAN 1**.
<p align="center">
  <img src="img/interface_range.png" alt="Configuración del rango de puertos Fa0/2 – Fa0/7" width="86%"/>
  <br><sub>⋆ Configuración del rango de puertos Fa0/2 – Fa0/7 ⋆</sub>
</p>
<p align="center">
  <img src="img/interfaces_status.png" alt="show interfaces status: puertos fijados a 100 Mbps full-duplex" width="86%"/>
  <br><sub>⋆ show interfaces status: puertos fijados a 100 Mbps full-duplex ⋆</sub>
</p>

### ✿ Paso 5 · PortFast
Comparé el estado de los puertos justo después de reiniciarlos:

- **Sin PortFast:** los puertos pasan por los estados *listening* y *learning*, unos 30 segundos en total, antes de reenviar tráfico.
- **Con PortFast:** los puertos pasan directamente a *forwarding*.

<p align="center">
  <img src="img/stp_sin_portfast.png" alt="Sin PortFast: los puertos todavía están aprendiendo (LRN)" width="86%"/>
  <br><sub>⋆ Sin PortFast: los puertos todavía están aprendiendo (LRN) ⋆</sub>
</p>
<p align="center">
  <img src="img/stp_con_portfast.png" alt="Con PortFast: los puertos reenvían al momento (FWD)" width="86%"/>
  <br><sub>⋆ Con PortFast: los puertos reenvían al momento (FWD) ⋆</sub>
</p>

### ✿ Paso 6 · Spanning Tree en un anillo de tres switches
Conecté tres switches formando un anillo, lo que crea un bucle.

- **Elección del root:** los tres tienen la misma prioridad (32769), así que el **root** es el switch con la MAC más baja, el Switch4.
- **Puerto bloqueado:** el Switch2 tiene dos caminos al root. Por el Switch3 el coste es 4 + 4 = 8, y directo por Fa0/10 es 19. Elige el más barato y **bloquea Fa0/10** para romper el bucle.

<p align="center">
  <img src="img/stp_root.png" alt="Switch4 es el root" width="86%"/>
  <br><sub>⋆ Switch4 es el root ⋆</sub>
</p>
<p align="center">
  <img src="img/stp_blk.png" alt="Switch2 bloquea Fa0/10 (Altn BLK)" width="86%"/>
  <br><sub>⋆ Switch2 bloquea Fa0/10 (Altn BLK) ⋆</sub>
</p>

### ✿ Paso 7 · ARP y tabla de MAC
- **Cómo conoce PC2 la MAC de PC19:** con ARP. Al principio la tabla ARP está vacía. Al hacer ping, PC2 pregunta por difusión quién tiene esa IP, PC19 responde con su MAC y PC2 la guarda en su tabla.
- **Por dónde va el ping:** seguí la MAC de PC19 en `show mac-address-table` de cada switch. El camino es PC2 → Switch4 → Switch3 → Switch2 → PC19, sin usar el enlace bloqueado.

<p align="center">
  <img src="img/arp_ping.png" alt="arp -a antes y después del ping" width="86%"/>
  <br><sub>⋆ arp -a antes y después del ping ⋆</sub>
</p>
<p align="center">
  <img src="img/mac_table.png" alt="Tabla de MAC del Switch4" width="86%"/>
  <br><sub>⋆ Tabla de MAC del Switch4 ⋆</sub>
</p>


<p align="center">˚ ༘ ♡ ⋆｡˚ ❀ ˚｡⋆ ♡ ༘ ˚</p>

## ♡ Problemas y cómo los resolví
- **Packet Tracer no recalculó el árbol al bajar un enlace Gigabit a 100 Mbps:** el coste STP se quedó en
  4. Lo comprobé borrando las tablas de MAC (`clear mac-address-table dynamic`) y repitiendo el ping, y el
  camino seguía igual. En un switch real el coste pasaría a 19, y el Switch2 usaría Fa0/10 como puerto
  raíz y bloquearía el enlace con el Switch3. Lo dejé explicado de forma teórica.
- **Orden de los comandos:** `no mdix auto` va después de fijar `speed` y `duplex`, porque Auto-MDIX
  necesita que velocidad y dúplex estén en automático.

<p align="center">˚ ༘ ♡ ⋆｡˚ ❀ ˚｡⋆ ♡ ༘ ˚</p>

## ✦ Tecnologías

<p>
<img src="https://img.shields.io/badge/Packet%20Tracer-B9A3E3?style=flat-square" alt="Packet Tracer"/>
<img src="https://img.shields.io/badge/Cisco%20IOS-E7A3C3?style=flat-square" alt="Cisco IOS"/>
<img src="https://img.shields.io/badge/VLSM-B9A3E3?style=flat-square" alt="VLSM"/>
<img src="https://img.shields.io/badge/Spanning%20Tree%20%28STP%29-E7A3C3?style=flat-square" alt="Spanning Tree (STP)"/>
<img src="https://img.shields.io/badge/PortFast-B9A3E3?style=flat-square" alt="PortFast"/>
<img src="https://img.shields.io/badge/ARP-E7A3C3?style=flat-square" alt="ARP"/>
<img src="https://img.shields.io/badge/Tabla%20de%20MAC-B9A3E3?style=flat-square" alt="Tabla de MAC"/>
<img src="https://img.shields.io/badge/CSMA%2FCD-E7A3C3?style=flat-square" alt="CSMA/CD"/>
<img src="https://img.shields.io/badge/CSMA%2FCA-B9A3E3?style=flat-square" alt="CSMA/CA"/>
</p>


<p align="center">˚ ༘ ♡ ⋆｡˚ ❀ ˚｡⋆ ♡ ༘ ˚</p>

## ❁ Qué he aprendido
- La diferencia entre dominio de colisión y dominio de difusión, y qué dispositivo separa cada uno.
- A configurar un switch Cisco desde la consola y guardar la configuración.
- Cómo STP elige el root y qué puerto bloquea, y por qué PortFast solo se usa en puertos de equipos finales.

<p align="center">˚ ༘ ♡ ⋆｡˚ ❀ ˚｡⋆ ♡ ༘ ˚</p>

<div align="center">

<a href="https://maite-willinski.github.io"><img src="https://img.shields.io/badge/Ver-portafolio-E7A3C3?style=for-the-badge&labelColor=F1ECFA" alt="Ver: portafolio"/></a>
<a href="https://www.linkedin.com/in/maite-willinski-gonz%C3%A1lez-b05706268/"><img src="https://img.shields.io/badge/Hablemos-LinkedIn-B9A3E3?style=for-the-badge&labelColor=F1ECFA&logo=linkedin&logoColor=3B2470" alt="Hablemos: LinkedIn"/></a>

<sub>Hecho con ♡ por Maite Willinski · Técnica SMR y estudiante de ASIR</sub>

<img src="https://capsule-render.vercel.app/api?section=footer&type=waving&height=100&color=0:F6D3E3,50:E4D8F7,100:C9B6EC" width="100%"/>

</div>
