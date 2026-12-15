-- Maite Willinski Gonzalez
USE seguridad_cimas;
-- MySQL dump 10.13  Distrib 8.0.46, for Win64 (x86_64)
--
-- Host: localhost    Database: seguridad_cimas
-- ------------------------------------------------------
-- Server version	8.0.46

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Dumping data for table `alerta_emergencia`
--

LOCK TABLES `alerta_emergencia` WRITE;
/*!40000 ALTER TABLE `alerta_emergencia` DISABLE KEYS */;
INSERT INTO `alerta_emergencia` VALUES (1,'GPS-0001',7,'2026-06-02 10:20:00','Boton SOS pulsado',0),(2,'GPS-0002',8,'2026-07-11 08:35:00','Ritmo cardiaco elevado',1),(3,'SAT-0001',9,'2026-08-03 12:01:00','Caida detectada',1),(4,'SAT-0002',10,'2026-09-16 16:50:00','Bateria baja',0);
/*!40000 ALTER TABLE `alerta_emergencia` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping data for table `asignacion_dispositivo`
--

LOCK TABLES `asignacion_dispositivo` WRITE;
/*!40000 ALTER TABLE `asignacion_dispositivo` DISABLE KEYS */;
INSERT INTO `asignacion_dispositivo` VALUES ('GPS-0001','11111111A','EXP0000001','2026-05-30'),('GPS-0002','22222222B','EXP0000002','2026-07-09'),('SAT-0001','33333333C','EXP0000003',NULL),('SAT-0002','44444444D','EXP0000004','2026-09-14');
/*!40000 ALTER TABLE `asignacion_dispositivo` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping data for table `clientes`
--

LOCK TABLES `clientes` WRITE;
/*!40000 ALTER TABLE `clientes` DISABLE KEYS */;
INSERT INTO `clientes` VALUES ('11111111A','Laura','Garcia Lopez','600111222','Pedro Garcia 600999888'),('22222222B','Carlos','Ruiz Martin','600222333','Ana Ruiz 611222333'),('33333333C','Elena','Sanchez Perez','600333444','Luis Sanchez 622333444'),('44444444D','Javier','Moreno Diaz','600444555','Marta Diaz 633444555');
/*!40000 ALTER TABLE `clientes` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping data for table `dispositivo_sensor`
--

LOCK TABLES `dispositivo_sensor` WRITE;
/*!40000 ALTER TABLE `dispositivo_sensor` DISABLE KEYS */;
INSERT INTO `dispositivo_sensor` VALUES ('GPS-0001','Pulsera GPS',95,1),('GPS-0002','Pulsera GPS',80,1),('GPS-0003','Pulsera GPS',100,1),('SAT-0001','Baliza satelite',60,1),('SAT-0002','Baliza satelite',15,0);
/*!40000 ALTER TABLE `dispositivo_sensor` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping data for table `expediciones`
--

LOCK TABLES `expediciones` WRITE;
/*!40000 ALTER TABLE `expediciones` DISABLE KEYS */;
INSERT INTO `expediciones` VALUES ('EXP0000001','Ruta Picos de Europa','Trekking','2026-06-01','2026-06-05'),('EXP0000002','Ascenso al Mulhacen','Alta Montaña','2026-07-10','2026-07-12'),('EXP0000003','Via ferrata Montserrat','Escalada','2026-08-03','2026-08-03'),('EXP0000004','Travesia Ordesa','Trekking','2026-09-15','2026-09-18');
/*!40000 ALTER TABLE `expediciones` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping data for table `punto_control`
--

LOCK TABLES `punto_control` WRITE;
/*!40000 ALTER TABLE `punto_control` DISABLE KEYS */;
INSERT INTO `punto_control` VALUES (7,'Refugio Collado Jermoso',43.14560000,-4.88330000,2064),(8,'Cima Mulhacen',37.05310000,-3.31140000,3479),(9,'Montserrat',41.59340000,1.83760000,1236),(10,'Pradera de Ordesa',42.64950000,-0.05590000,NULL);
/*!40000 ALTER TABLE `punto_control` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping data for table `registro_telemetria`
--

LOCK TABLES `registro_telemetria` WRITE;
/*!40000 ALTER TABLE `registro_telemetria` DISABLE KEYS */;
INSERT INTO `registro_telemetria` VALUES (1,'GPS-0001','2026-06-02 10:15:00',43.14500000,-4.88300000,12.50,95,'NO'),(2,'GPS-0002','2026-07-11 08:30:00',37.05300000,-3.31100000,-2.00,110,'NO'),(3,'SAT-0001','2026-08-03 12:00:00',41.59300000,1.83700000,18.75,130,'SI'),(4,'SAT-0002','2026-09-16 16:45:00',42.64900000,-0.05500000,9.00,88,'NO');
/*!40000 ALTER TABLE `registro_telemetria` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-14 17:18:45
