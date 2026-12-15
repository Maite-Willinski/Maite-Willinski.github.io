<div align="center">

<img src="https://capsule-render.vercel.app/api?type=waving&height=220&color=0:E7A3C3,50:B9A3E3,100:7A4FC0&text=Base%20de%20datos%20en%20MySQL&fontColor=3B2470&fontSize=42&fontAlignY=38&desc=Modelo%20E-R%20%C2%B7%20Claves%20ajenas%20%C2%B7%20CHECK%20%C2%B7%20mysqldump&descSize=16&descAlignY=58&animation=fadeIn" width="100%"/>

<img src="https://img.shields.io/badge/M%C3%B3dulo-Gesti%C3%B3n%20de%20Bases%20de%20Datos-B9A3E3?style=for-the-badge&labelColor=F1ECFA" alt="Módulo: Gestión de Bases de Datos"/>
<img src="https://img.shields.io/badge/ASIR-1.%C2%BA%20curso-E7A3C3?style=for-the-badge&labelColor=F1ECFA" alt="ASIR: 1.º curso"/>
<img src="https://img.shields.io/badge/Fecha-Diciembre%202026-B9A3E3?style=for-the-badge&labelColor=F1ECFA" alt="Fecha: Diciembre 2026"/>

<sub><a href="https://maite-willinski.github.io">♡ Volver al portafolio</a> &nbsp;·&nbsp; <a href="https://github.com/Maite-Willinski/Maite-Willinski.github.io">❀ Ver todos los proyectos</a></sub>

</div>

<br>

<table align="center"><tr><td align="center">
<br>
<i>Diseñé e implementé en MySQL la base de datos de una empresa de expediciones con dispositivos GPS, con integridad referencial, restricciones CHECK, copia de seguridad con mysqldump y diccionario de datos.</i>
<br><br>
</td></tr></table>

> [!NOTE]
> **Privacidad ♡** Todos los datos son ficticios: DNI de prueba (11111111A…), teléfonos inventados y expediciones de ejemplo.


<p align="center">˚ ༘ ♡ ⋆｡˚ ❀ ˚｡⋆ ♡ ༘ ˚</p>

## ❀ Objetivo
Diseñar e implementar en MySQL la base de datos de una empresa ficticia de expediciones de montaña que
equipa a sus clientes con pulseras GPS y balizas satélite: quién lleva cada dispositivo, la telemetría
que envía (posición, temperatura, ritmo cardíaco) y las alertas de emergencia. Después, exportar los
datos con `mysqldump` y generar el diccionario de datos.


<p align="center">˚ ༘ ♡ ⋆｡˚ ❀ ˚｡⋆ ♡ ༘ ˚</p>

## ✿ Qué he hecho

### ✿ Paso 1 · Diseño del modelo
Siete tablas relacionadas. La tabla central, `asignacion_dispositivo`, une cliente, dispositivo y expedición:
<p align="center">
  <img src="img/diagrama.png" alt="Modelo entidad-relación" width="86%"/>
  <br><sub>⋆ Modelo entidad-relación ⋆</sub>
</p>

### ✿ Paso 2 · Script de creación con restricciones
En [`sql/creaSeguridadCimas.sql`](sql/creaSeguridadCimas.sql) creé la base de datos con
`utf8mb4` y collation en español, y las tablas con sus restricciones:

| Restricción | Dónde | Para qué |
| --- | --- | --- |
| `PRIMARY KEY` compuesta | `asignacion_dispositivo` | Que un dispositivo no se asigne dos veces al mismo cliente |
| `AUTO_INCREMENT` | Ids de registros, alertas y puntos | Que MySQL numere solo |
| `CHECK` | `Estado_bateria BETWEEN 0 AND 100`, `Ritmo_cardiaco > 0` | Rechazar valores imposibles |
| `ENUM` | Tipo de expedición, alerta del acelerómetro | Limitar los valores posibles |
| `DECIMAL(10,8)` / `(11,8)` | Latitud y longitud | Coordenadas con precisión, sin errores de redondeo |
| `DEFAULT` | `Activo`, `Atendida`, `Tipo` | Valor por defecto si no se indica |

### ✿ Paso 3 · Qué pasa al borrar: integridad referencial
Cada clave ajena tiene la acción que tiene sentido para el negocio:

| Clave ajena | `ON DELETE` | Por qué |
| --- | --- | --- |
| Asignación → dispositivo | `RESTRICT` | No se puede borrar un dispositivo que alguien lleva asignado |
| Asignación → cliente / expedición | `CASCADE` | Si se borra el cliente o la expedición, sobran sus asignaciones |
| Telemetría → dispositivo | `CASCADE` | Los registros no tienen sentido sin su dispositivo |
| Alerta → dispositivo | `SET NULL` | La alerta se conserva aunque el dispositivo se dé de baja |
| Alerta → punto de control | `RESTRICT` | No se puede borrar un punto con alertas registradas |

Todas las claves ajenas llevan `ON UPDATE CASCADE`, para que un cambio de código se propague solo.

### ✿ Paso 4 · Copia de seguridad de los datos con mysqldump
Exporté solo los datos en [`sql/exportDatosCimas.sql`](sql/exportDatosCimas.sql). El volcado
desactiva temporalmente las comprobaciones de claves ajenas (`FOREIGN_KEY_CHECKS=0`) y bloquea cada
tabla mientras inserta (`LOCK TABLES`), para poder cargar las tablas en cualquier orden y sin
interferencias. Para restaurar la base de datos completa:

```bash
mysql -u root -p < sql/creaSeguridadCimas.sql     # estructura
mysql -u root -p < sql/exportDatosCimas.sql       # datos
```

### ✿ Paso 5 · Diccionario de datos
Lo generé con MySQL Workbench: [diccionario.html](diccionario.html) recoge, por cada tabla, el tipo de
cada columna y si es clave primaria, ajena, `NOT NULL`, autoincremental o tiene valor por defecto.


<p align="center">˚ ༘ ♡ ⋆｡˚ ❀ ˚｡⋆ ♡ ༘ ˚</p>

## ♡ Problemas y cómo los resolví
- **Caracteres raros en el diccionario:** Workbench lo exporta con la codificación de Windows
  (Windows-1252), y en un navegador "Alta Montaña" sale con un símbolo raro. Para publicarlo en GitHub se
  ha convertido a UTF-8, la misma familia de codificación (`utf8mb4`) que usa la base de datos.

<p align="center">˚ ༘ ♡ ⋆｡˚ ❀ ˚｡⋆ ♡ ༘ ˚</p>

## ✦ Tecnologías

<p>
<img src="https://img.shields.io/badge/MySQL%208-B9A3E3?style=flat-square" alt="MySQL 8"/>
<img src="https://img.shields.io/badge/MySQL%20Workbench-E7A3C3?style=flat-square" alt="MySQL Workbench"/>
<img src="https://img.shields.io/badge/SQL%20%28DDL%29-B9A3E3?style=flat-square" alt="SQL (DDL)"/>
<img src="https://img.shields.io/badge/mysqldump-E7A3C3?style=flat-square" alt="mysqldump"/>
<img src="https://img.shields.io/badge/Modelo%20entidad--relaci%C3%B3n-B9A3E3?style=flat-square" alt="Modelo entidad-relación"/>
<img src="https://img.shields.io/badge/Integridad%20referencial-E7A3C3?style=flat-square" alt="Integridad referencial"/>
</p>


<p align="center">˚ ༘ ♡ ⋆｡˚ ❀ ˚｡⋆ ♡ ༘ ˚</p>

## ❁ Qué he aprendido
- A pasar de un modelo entidad-relación a tablas con claves primarias, ajenas y restricciones.
- A elegir qué pasa al borrar o actualizar un registro relacionado (`CASCADE`, `RESTRICT`, `SET NULL`).
- A hacer y restaurar una copia de seguridad con `mysqldump`, algo básico en cualquier administración de sistemas.

<p align="center">˚ ༘ ♡ ⋆｡˚ ❀ ˚｡⋆ ♡ ༘ ˚</p>

<div align="center">

<a href="https://maite-willinski.github.io"><img src="https://img.shields.io/badge/Ver-portafolio-E7A3C3?style=for-the-badge&labelColor=F1ECFA" alt="Ver: portafolio"/></a>
<a href="https://www.linkedin.com/in/maite-willinski-gonz%C3%A1lez-b05706268/"><img src="https://img.shields.io/badge/Hablemos-LinkedIn-B9A3E3?style=for-the-badge&labelColor=F1ECFA&logo=linkedin&logoColor=3B2470" alt="Hablemos: LinkedIn"/></a>

<sub>Hecho con ♡ por Maite Willinski · Técnica SMR y estudiante de ASIR</sub>

<img src="https://capsule-render.vercel.app/api?section=footer&type=waving&height=100&color=0:E7A3C3,50:B9A3E3,100:7A4FC0" width="100%"/>

</div>
