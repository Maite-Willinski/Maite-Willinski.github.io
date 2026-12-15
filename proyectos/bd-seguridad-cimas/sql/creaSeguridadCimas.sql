-- Maite Willinski Gonzalez

DROP DATABASE IF EXISTS seguridad_cimas;
CREATE DATABASE seguridad_cimas CHARACTER SET utf8mb4 COLLATE utf8mb4_spanish_ci;
USE seguridad_cimas;

CREATE TABLE expediciones (
    Cod_expedicion    CHAR(10)     NOT NULL,
    Nombre_expedicion VARCHAR(100),
    Tipo              ENUM('Trekking','Alta Montaña','Escalada') DEFAULT 'Trekking',
    Fecha_inicio      DATE         NOT NULL,
    Fecha_fin         DATE         NOT NULL,
    PRIMARY KEY (Cod_expedicion)
);

CREATE TABLE clientes (
    DNI_Cliente         CHAR(9)      NOT NULL,
    Nombre              VARCHAR(50)  NOT NULL,
    Apellidos           VARCHAR(100),
    Telefono            VARCHAR(15),
    Contacto_emergencia VARCHAR(100) NOT NULL,
    PRIMARY KEY (DNI_Cliente)
);

CREATE TABLE punto_control (
    Id_punto       INT           NOT NULL AUTO_INCREMENT,
    Nombre_punto   VARCHAR(100),
    Latitud        DECIMAL(10,8) NOT NULL,
    Longitud       DECIMAL(11,8) NOT NULL,
    Altitud_metros INT           NULL,
    PRIMARY KEY (Id_punto)
);

CREATE TABLE dispositivo_sensor (
    Cod_dispositivo  CHAR(20)    NOT NULL,
    Tipo_dispositivo VARCHAR(50) NOT NULL,
    Estado_bateria   INT         NOT NULL CHECK (Estado_bateria BETWEEN 0 AND 100),
    Activo           BOOLEAN     DEFAULT TRUE,
    PRIMARY KEY (Cod_dispositivo)
);

CREATE TABLE asignacion_dispositivo (
    Cod_dispositivo  CHAR(20) NOT NULL,
    DNI_Cliente      CHAR(9)  NOT NULL,
    Cod_expedicion   CHAR(10) NOT NULL,
    Fecha_asignacion DATE     NULL,
    PRIMARY KEY (Cod_dispositivo, DNI_Cliente),
    CONSTRAINT fk_asig_dispositivo FOREIGN KEY (Cod_dispositivo)
        REFERENCES dispositivo_sensor (Cod_dispositivo)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_asig_cliente FOREIGN KEY (DNI_Cliente)
        REFERENCES clientes (DNI_Cliente)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_asig_expedicion FOREIGN KEY (Cod_expedicion)
        REFERENCES expediciones (Cod_expedicion)
        ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE registro_telemetria (
    Id_registro          BIGINT        NOT NULL AUTO_INCREMENT,
    Cod_dispositivo      CHAR(20)      NOT NULL,
    Fecha_hora           DATETIME      NOT NULL,
    Latitud_actual       DECIMAL(10,8) NOT NULL,
    Longitud_actual      DECIMAL(11,8) NOT NULL,
    Temperatura_ambiente DECIMAL(5,2),
    Ritmo_cardiaco       INT           NOT NULL CHECK (Ritmo_cardiaco > 0),
    Alerta_acelerometro  ENUM('SI','NO') DEFAULT 'NO',
    PRIMARY KEY (Id_registro),
    CONSTRAINT fk_tele_dispositivo FOREIGN KEY (Cod_dispositivo)
        REFERENCES dispositivo_sensor (Cod_dispositivo)
        ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE alerta_emergencia (
    Id_alerta         INT         NOT NULL AUTO_INCREMENT,
    Cod_dispositivo   CHAR(20)    NULL,
    Id_punto          INT         NOT NULL,
    Fecha_Hora_Alerta DATETIME    NOT NULL,
    Tipo_Alerta       VARCHAR(50) NOT NULL,
    Atendida          BOOLEAN     DEFAULT FALSE,
    PRIMARY KEY (Id_alerta),
    CONSTRAINT fk_alerta_dispositivo FOREIGN KEY (Cod_dispositivo)
        REFERENCES dispositivo_sensor (Cod_dispositivo)
        ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT fk_alerta_punto FOREIGN KEY (Id_punto)
        REFERENCES punto_control (Id_punto)
        ON DELETE RESTRICT ON UPDATE CASCADE
);