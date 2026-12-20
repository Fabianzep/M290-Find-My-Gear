-- FindMyGear: vollständiger SQL-Dump (Struktur + Daten), Stand 04.12.2026
-- Inhalt identisch mit der Server-Datenbank FindMyGear (per Prüfsummen verglichen)
-- MariaDB dump 10.19  Distrib 10.11.14-MariaDB, for debian-linux-gnu (x86_64)
--
-- Host: localhost    Database: findmygear
-- ------------------------------------------------------
-- Server version	10.11.14-MariaDB-0ubuntu0.24.04.1

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `bestellpositionen`
--



DROP TABLE IF EXISTS `bestellpositionen`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `bestellpositionen` (
  `BestellNr` int(11) NOT NULL,
  `ProduktNr` int(11) NOT NULL,
  `Menge` int(11) NOT NULL DEFAULT 1,
  `Stueckpreis` decimal(10,2) NOT NULL,
  PRIMARY KEY (`BestellNr`,`ProduktNr`),
  KEY `idx_bp_produkt` (`ProduktNr`),
  CONSTRAINT `fk_bp_bestellung` FOREIGN KEY (`BestellNr`) REFERENCES `bestellungen` (`BestellNr`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_bp_produkt` FOREIGN KEY (`ProduktNr`) REFERENCES `produkte` (`ProduktNr`) ON UPDATE CASCADE,
  CONSTRAINT `chk_bp_menge` CHECK (`Menge` > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `bestellpositionen`
--

LOCK TABLES `bestellpositionen` WRITE;
/*!40000 ALTER TABLE `bestellpositionen` DISABLE KEYS */;
INSERT INTO `bestellpositionen` VALUES
(1,1,1,2299.00),
(1,36,1,2199.00),
(1,101,2,119.00),
(2,27,1,1799.00),
(2,70,1,599.00),
(3,86,1,189.00),
(3,89,1,99.00),
(4,12,1,2399.00),
(4,54,1,1299.00),
(4,104,2,99.00),
(5,34,1,2099.00),
(5,85,1,949.00),
(6,9,1,999.00),
(6,77,1,529.00),
(6,90,1,399.00);
/*!40000 ALTER TABLE `bestellpositionen` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `bestellungen`
--


DROP TABLE IF EXISTS `bestellungen`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `bestellungen` (
  `BestellNr` int(11) NOT NULL AUTO_INCREMENT,
  `KundenNr` int(11) NOT NULL,
  `Bestelldatum` date NOT NULL,
  `Status` varchar(20) NOT NULL DEFAULT 'offen',
  `Zahlungsart` varchar(30) NOT NULL,
  `Versandart` varchar(30) NOT NULL,
  `Lieferstrasse` varchar(100) NOT NULL,
  `LieferPLZ` varchar(10) NOT NULL,
  `Lieferort` varchar(60) NOT NULL,
  PRIMARY KEY (`BestellNr`),
  KEY `idx_bestellungen_kunde` (`KundenNr`),
  CONSTRAINT `fk_bestellungen_kunde` FOREIGN KEY (`KundenNr`) REFERENCES `kunden` (`KundenNr`) ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `bestellungen`
--


LOCK TABLES `bestellungen` WRITE;
/*!40000 ALTER TABLE `bestellungen` DISABLE KEYS */;
INSERT INTO `bestellungen` VALUES
(1,1,'2026-10-03','geliefert','TWINT','Post A-Post','Bahnhofstrasse 12','6210','Sursee'),
(2,2,'2026-10-15','geliefert','Kreditkarte','Post A-Post','Pilatusstrasse 5','6003','Luzern'),
(3,1,'2026-11-02','versendet','Rechnung','Post B-Post','Bahnhofstrasse 12','6210','Sursee'),
(4,3,'2026-11-20','bezahlt','TWINT','Abholung','Dorfweg 3','6010','Kriens'),
(5,4,'2026-11-28','offen','Vorkasse','Post A-Post','Seeallee 21','6020','Emmenbrücke'),
(6,5,'2026-12-01','offen','Kreditkarte','Post A-Post','Hauptstrasse 88','6280','Hochdorf');
/*!40000 ALTER TABLE `bestellungen` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `inventareintraege`
--

DROP TABLE IF EXISTS `inventareintraege`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `inventareintraege` (
  `InventarNr` int(11) NOT NULL AUTO_INCREMENT,
  `KundenNr` int(11) NOT NULL,
  `ProduktNr` int(11) NOT NULL,
  `BestellNr` int(11) DEFAULT NULL,
  `Seriennummer` varchar(60) DEFAULT NULL,
  `Kaufdatum` date DEFAULT NULL,
  `Herkunft` varchar(30) NOT NULL DEFAULT 'extern',
  `Zustand` varchar(30) DEFAULT NULL,
  PRIMARY KEY (`InventarNr`),
  KEY `idx_inv_kunde` (`KundenNr`),
  KEY `idx_inv_produkt` (`ProduktNr`),
  KEY `idx_inv_bestellung` (`BestellNr`),
  CONSTRAINT `fk_inv_bestellung` FOREIGN KEY (`BestellNr`) REFERENCES `bestellungen` (`BestellNr`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_inv_kunde` FOREIGN KEY (`KundenNr`) REFERENCES `kunden` (`KundenNr`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_inv_produkt` FOREIGN KEY (`ProduktNr`) REFERENCES `produkte` (`ProduktNr`) ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `inventareintraege`
--

LOCK TABLES `inventareintraege` WRITE;
/*!40000 ALTER TABLE `inventareintraege` DISABLE KEYS */;
INSERT INTO `inventareintraege` VALUES
(1,1,1,1,'SN-A74-100231','2026-10-03','FindMyGear','neu'),
(2,1,36,1,'SN-GM2-554120','2026-10-03','FindMyGear','neu'),
(3,1,40,NULL,'SN-35GM-77812','2025-06-14','extern','gebraucht'),
(4,2,27,2,'SN-XT5-30012','2026-10-15','FindMyGear','neu'),
(5,2,70,2,'SN-XF35-88120','2026-10-15','FindMyGear','neu'),
(6,3,12,NULL,'SN-R6M2-41007','2024-12-20','extern','gebraucht'),
(7,4,34,NULL,'SN-GH7-12093','2025-09-01','extern','sehr gut'),
(8,5,9,NULL,NULL,'2025-03-11','extern','gut');
/*!40000 ALTER TABLE `inventareintraege` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `kamera_objektiv`
--

DROP TABLE IF EXISTS `kamera_objektiv`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `kamera_objektiv` (
  `KameraNr` int(11) NOT NULL,
  `ObjektivNr` int(11) NOT NULL,
  `Hinweis` varchar(100) DEFAULT NULL,
  PRIMARY KEY (`KameraNr`,`ObjektivNr`),
  KEY `idx_ko_objektiv` (`ObjektivNr`),
  CONSTRAINT `fk_ko_kamera` FOREIGN KEY (`KameraNr`) REFERENCES `kameras` (`ProduktNr`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_ko_objektiv` FOREIGN KEY (`ObjektivNr`) REFERENCES `objektive` (`ProduktNr`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `kamera_objektiv`
--

LOCK TABLES `kamera_objektiv` WRITE;
/*!40000 ALTER TABLE `kamera_objektiv` DISABLE KEYS */;
INSERT INTO `kamera_objektiv` VALUES
(1,36,'passt nativ'),
(1,37,'passt nativ'),
(1,38,'passt nativ'),
(1,39,'passt nativ'),
(1,40,'passt nativ'),
(1,41,'passt nativ'),
(1,42,'passt nativ'),
(1,43,'passt nativ'),
(1,44,'passt, nur im APS-C-Crop-Modus'),
(1,45,'passt, nur im APS-C-Crop-Modus'),
(1,46,'passt, nur im APS-C-Crop-Modus'),
(1,73,'passt nativ'),
(1,74,'passt nativ'),
(1,75,'passt nativ'),
(1,76,'passt nativ'),
(1,77,'passt, nur im APS-C-Crop-Modus'),
(1,80,'passt nativ'),
(1,81,'passt nativ'),
(1,82,'passt, nur im APS-C-Crop-Modus'),
(2,36,'passt nativ'),
(2,37,'passt nativ'),
(2,38,'passt nativ'),
(2,39,'passt nativ'),
(2,40,'passt nativ'),
(2,41,'passt nativ'),
(2,42,'passt nativ'),
(2,43,'passt nativ'),
(2,44,'passt, nur im APS-C-Crop-Modus'),
(2,45,'passt, nur im APS-C-Crop-Modus'),
(2,46,'passt, nur im APS-C-Crop-Modus'),
(2,73,'passt nativ'),
(2,74,'passt nativ'),
(2,75,'passt nativ'),
(2,76,'passt nativ'),
(2,77,'passt, nur im APS-C-Crop-Modus'),
(2,80,'passt nativ'),
(2,81,'passt nativ'),
(2,82,'passt, nur im APS-C-Crop-Modus'),
(3,36,'passt nativ'),
(3,37,'passt nativ'),
(3,38,'passt nativ'),
(3,39,'passt nativ'),
(3,40,'passt nativ'),
(3,41,'passt nativ'),
(3,42,'passt nativ'),
(3,43,'passt nativ'),
(3,44,'passt, nur im APS-C-Crop-Modus'),
(3,45,'passt, nur im APS-C-Crop-Modus'),
(3,46,'passt, nur im APS-C-Crop-Modus'),
(3,73,'passt nativ'),
(3,74,'passt nativ'),
(3,75,'passt nativ'),
(3,76,'passt nativ'),
(3,77,'passt, nur im APS-C-Crop-Modus'),
(3,80,'passt nativ'),
(3,81,'passt nativ'),
(3,82,'passt, nur im APS-C-Crop-Modus'),
(4,36,'passt nativ'),
(4,37,'passt nativ'),
(4,38,'passt nativ'),
(4,39,'passt nativ'),
(4,40,'passt nativ'),
(4,41,'passt nativ'),
(4,42,'passt nativ'),
(4,43,'passt nativ'),
(4,44,'passt, nur im APS-C-Crop-Modus'),
(4,45,'passt, nur im APS-C-Crop-Modus'),
(4,46,'passt, nur im APS-C-Crop-Modus'),
(4,73,'passt nativ'),
(4,74,'passt nativ'),
(4,75,'passt nativ'),
(4,76,'passt nativ'),
(4,77,'passt, nur im APS-C-Crop-Modus'),
(4,80,'passt nativ'),
(4,81,'passt nativ'),
(4,82,'passt, nur im APS-C-Crop-Modus'),
(5,36,'passt nativ'),
(5,37,'passt nativ'),
(5,38,'passt nativ'),
(5,39,'passt nativ'),
(5,40,'passt nativ'),
(5,41,'passt nativ'),
(5,42,'passt nativ'),
(5,43,'passt nativ'),
(5,44,'passt, nur im APS-C-Crop-Modus'),
(5,45,'passt, nur im APS-C-Crop-Modus'),
(5,46,'passt, nur im APS-C-Crop-Modus'),
(5,73,'passt nativ'),
(5,74,'passt nativ'),
(5,75,'passt nativ'),
(5,76,'passt nativ'),
(5,77,'passt, nur im APS-C-Crop-Modus'),
(5,80,'passt nativ'),
(5,81,'passt nativ'),
(5,82,'passt, nur im APS-C-Crop-Modus'),
(6,36,'passt nativ'),
(6,37,'passt nativ'),
(6,38,'passt nativ'),
(6,39,'passt nativ'),
(6,40,'passt nativ'),
(6,41,'passt nativ'),
(6,42,'passt nativ'),
(6,43,'passt nativ'),
(6,44,'passt, nur im APS-C-Crop-Modus'),
(6,45,'passt, nur im APS-C-Crop-Modus'),
(6,46,'passt, nur im APS-C-Crop-Modus'),
(6,73,'passt nativ'),
(6,74,'passt nativ'),
(6,75,'passt nativ'),
(6,76,'passt nativ'),
(6,77,'passt, nur im APS-C-Crop-Modus'),
(6,80,'passt nativ'),
(6,81,'passt nativ'),
(6,82,'passt, nur im APS-C-Crop-Modus'),
(7,36,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(7,37,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(7,38,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(7,39,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(7,40,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(7,41,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(7,42,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(7,43,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(7,44,'passt nativ'),
(7,45,'passt nativ'),
(7,46,'passt nativ'),
(7,73,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(7,74,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(7,75,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(7,76,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(7,77,'passt nativ'),
(7,80,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(7,81,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(7,82,'passt nativ'),
(8,36,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(8,37,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(8,38,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(8,39,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(8,40,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(8,41,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(8,42,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(8,43,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(8,44,'passt nativ'),
(8,45,'passt nativ'),
(8,46,'passt nativ'),
(8,73,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(8,74,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(8,75,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(8,76,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(8,77,'passt nativ'),
(8,80,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(8,81,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(8,82,'passt nativ'),
(9,36,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(9,37,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(9,38,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(9,39,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(9,40,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(9,41,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(9,42,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(9,43,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(9,44,'passt nativ'),
(9,45,'passt nativ'),
(9,46,'passt nativ'),
(9,73,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(9,74,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(9,75,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(9,76,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(9,77,'passt nativ'),
(9,80,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(9,81,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(9,82,'passt nativ'),
(10,36,'passt nativ'),
(10,37,'passt nativ'),
(10,38,'passt nativ'),
(10,39,'passt nativ'),
(10,40,'passt nativ'),
(10,41,'passt nativ'),
(10,42,'passt nativ'),
(10,43,'passt nativ'),
(10,44,'passt, nur im APS-C-Crop-Modus'),
(10,45,'passt, nur im APS-C-Crop-Modus'),
(10,46,'passt, nur im APS-C-Crop-Modus'),
(10,73,'passt nativ'),
(10,74,'passt nativ'),
(10,75,'passt nativ'),
(10,76,'passt nativ'),
(10,77,'passt, nur im APS-C-Crop-Modus'),
(10,80,'passt nativ'),
(10,81,'passt nativ'),
(10,82,'passt, nur im APS-C-Crop-Modus'),
(11,47,'passt nativ'),
(11,48,'passt nativ'),
(11,49,'passt nativ'),
(11,50,'passt nativ'),
(11,51,'passt nativ'),
(11,52,'passt nativ'),
(11,53,'passt nativ'),
(11,54,'passt nativ'),
(11,55,'passt, nur im APS-C-Crop-Modus'),
(11,56,'passt, nur im APS-C-Crop-Modus'),
(11,57,'passt mit Adapter EF-EOS R'),
(11,58,'passt mit Adapter EF-EOS R'),
(11,78,'passt, nur im APS-C-Crop-Modus'),
(12,47,'passt nativ'),
(12,48,'passt nativ'),
(12,49,'passt nativ'),
(12,50,'passt nativ'),
(12,51,'passt nativ'),
(12,52,'passt nativ'),
(12,53,'passt nativ'),
(12,54,'passt nativ'),
(12,55,'passt, nur im APS-C-Crop-Modus'),
(12,56,'passt, nur im APS-C-Crop-Modus'),
(12,57,'passt mit Adapter EF-EOS R'),
(12,58,'passt mit Adapter EF-EOS R'),
(12,78,'passt, nur im APS-C-Crop-Modus'),
(13,47,'passt nativ'),
(13,48,'passt nativ'),
(13,49,'passt nativ'),
(13,50,'passt nativ'),
(13,51,'passt nativ'),
(13,52,'passt nativ'),
(13,53,'passt nativ'),
(13,54,'passt nativ'),
(13,55,'passt, nur im APS-C-Crop-Modus'),
(13,56,'passt, nur im APS-C-Crop-Modus'),
(13,57,'passt mit Adapter EF-EOS R'),
(13,58,'passt mit Adapter EF-EOS R'),
(13,78,'passt, nur im APS-C-Crop-Modus'),
(14,47,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(14,48,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(14,49,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(14,50,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(14,51,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(14,52,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(14,53,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(14,54,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(14,55,'passt nativ'),
(14,56,'passt nativ'),
(14,57,'passt mit Adapter EF-EOS R'),
(14,58,'passt mit Adapter EF-EOS R'),
(14,78,'passt nativ'),
(15,47,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(15,48,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(15,49,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(15,50,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(15,51,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(15,52,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(15,53,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(15,54,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(15,55,'passt nativ'),
(15,56,'passt nativ'),
(15,57,'passt mit Adapter EF-EOS R'),
(15,58,'passt mit Adapter EF-EOS R'),
(15,78,'passt nativ'),
(16,47,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(16,48,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(16,49,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(16,50,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(16,51,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(16,52,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(16,53,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(16,54,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(16,55,'passt nativ'),
(16,56,'passt nativ'),
(16,57,'passt mit Adapter EF-EOS R'),
(16,58,'passt mit Adapter EF-EOS R'),
(16,78,'passt nativ'),
(17,47,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(17,48,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(17,49,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(17,50,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(17,51,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(17,52,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(17,53,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(17,54,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(17,55,'passt nativ'),
(17,56,'passt nativ'),
(17,57,'passt mit Adapter EF-EOS R'),
(17,58,'passt mit Adapter EF-EOS R'),
(17,78,'passt nativ'),
(18,57,'passt nativ'),
(18,58,'passt nativ'),
(19,57,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(19,58,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(20,59,'passt nativ'),
(20,60,'passt nativ'),
(20,61,'passt nativ'),
(20,62,'passt nativ'),
(20,63,'passt nativ'),
(20,64,'passt nativ'),
(20,65,'passt, nur im APS-C-Crop-Modus'),
(20,66,'passt, nur im APS-C-Crop-Modus'),
(20,67,'passt mit Adapter FTZ II'),
(20,83,'passt nativ'),
(21,59,'passt nativ'),
(21,60,'passt nativ'),
(21,61,'passt nativ'),
(21,62,'passt nativ'),
(21,63,'passt nativ'),
(21,64,'passt nativ'),
(21,65,'passt, nur im APS-C-Crop-Modus'),
(21,66,'passt, nur im APS-C-Crop-Modus'),
(21,67,'passt mit Adapter FTZ II'),
(21,83,'passt nativ'),
(22,59,'passt nativ'),
(22,60,'passt nativ'),
(22,61,'passt nativ'),
(22,62,'passt nativ'),
(22,63,'passt nativ'),
(22,64,'passt nativ'),
(22,65,'passt, nur im APS-C-Crop-Modus'),
(22,66,'passt, nur im APS-C-Crop-Modus'),
(22,67,'passt mit Adapter FTZ II'),
(22,83,'passt nativ'),
(23,59,'passt nativ'),
(23,60,'passt nativ'),
(23,61,'passt nativ'),
(23,62,'passt nativ'),
(23,63,'passt nativ'),
(23,64,'passt nativ'),
(23,65,'passt, nur im APS-C-Crop-Modus'),
(23,66,'passt, nur im APS-C-Crop-Modus'),
(23,67,'passt mit Adapter FTZ II'),
(23,83,'passt nativ'),
(24,59,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(24,60,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(24,61,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(24,62,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(24,63,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(24,64,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(24,65,'passt nativ'),
(24,66,'passt nativ'),
(24,67,'passt mit Adapter FTZ II'),
(24,83,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(25,59,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(25,60,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(25,61,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(25,62,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(25,63,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(25,64,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(25,65,'passt nativ'),
(25,66,'passt nativ'),
(25,67,'passt mit Adapter FTZ II'),
(25,83,'passt nativ (Bildwinkel durch Crop-Faktor enger)'),
(26,67,'passt nativ'),
(27,68,'passt nativ'),
(27,69,'passt nativ'),
(27,70,'passt nativ'),
(27,71,'passt nativ'),
(28,68,'passt nativ'),
(28,69,'passt nativ'),
(28,70,'passt nativ'),
(28,71,'passt nativ'),
(29,68,'passt nativ'),
(29,69,'passt nativ'),
(29,70,'passt nativ'),
(29,71,'passt nativ'),
(30,68,'passt nativ'),
(30,69,'passt nativ'),
(30,70,'passt nativ'),
(30,71,'passt nativ'),
(31,72,'passt nativ'),
(32,79,'passt nativ'),
(32,84,'passt nativ'),
(33,79,'passt nativ'),
(33,84,'passt nativ'),
(34,85,'passt nativ'),
(35,85,'passt nativ');
/*!40000 ALTER TABLE `kamera_objektiv` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `kameras`
--

DROP TABLE IF EXISTS `kameras`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `kameras` (
  `ProduktNr` int(11) NOT NULL,
  `Sensorformat` varchar(40) NOT NULL,
  `Typ` varchar(40) NOT NULL,
  PRIMARY KEY (`ProduktNr`),
  CONSTRAINT `fk_kameras_produkt` FOREIGN KEY (`ProduktNr`) REFERENCES `produkte` (`ProduktNr`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `kameras`
--

LOCK TABLES `kameras` WRITE;
/*!40000 ALTER TABLE `kameras` DISABLE KEYS */;
INSERT INTO `kameras` VALUES
(1,'Vollformat','Systemkamera (DSLM)'),
(2,'Vollformat','Systemkamera (DSLM)'),
(3,'Vollformat','Systemkamera (DSLM)'),
(4,'Vollformat','Systemkamera (DSLM)'),
(5,'Vollformat','Systemkamera (DSLM)'),
(6,'Vollformat','Systemkamera (DSLM)'),
(7,'APS-C','Systemkamera (DSLM)'),
(8,'APS-C','Systemkamera (DSLM)'),
(9,'APS-C','Systemkamera (DSLM)'),
(10,'Vollformat','Systemkamera (DSLM)'),
(11,'Vollformat','Systemkamera (DSLM)'),
(12,'Vollformat','Systemkamera (DSLM)'),
(13,'Vollformat','Systemkamera (DSLM)'),
(14,'APS-C','Systemkamera (DSLM)'),
(15,'APS-C','Systemkamera (DSLM)'),
(16,'APS-C','Systemkamera (DSLM)'),
(17,'APS-C','Systemkamera (DSLM)'),
(18,'Vollformat','Spiegelreflex (DSLR)'),
(19,'APS-C','Spiegelreflex (DSLR)'),
(20,'Vollformat','Systemkamera (DSLM)'),
(21,'Vollformat','Systemkamera (DSLM)'),
(22,'Vollformat','Systemkamera (DSLM)'),
(23,'Vollformat','Systemkamera (DSLM)'),
(24,'APS-C','Systemkamera (DSLM)'),
(25,'APS-C','Systemkamera (DSLM)'),
(26,'Vollformat','Spiegelreflex (DSLR)'),
(27,'APS-C','Systemkamera (DSLM)'),
(28,'APS-C','Systemkamera (DSLM)'),
(29,'APS-C','Systemkamera (DSLM)'),
(30,'APS-C','Systemkamera (DSLM)'),
(31,'Mittelformat','Systemkamera (DSLM)'),
(32,'Vollformat','Systemkamera (DSLM)'),
(33,'Vollformat','Systemkamera (DSLM)'),
(34,'Micro Four Thirds','Systemkamera (DSLM)'),
(35,'Micro Four Thirds','Systemkamera (DSLM)');
/*!40000 ALTER TABLE `kameras` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `kunden`
--

DROP TABLE IF EXISTS `kunden`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `kunden` (
  `KundenNr` int(11) NOT NULL AUTO_INCREMENT,
  `Vorname` varchar(60) NOT NULL,
  `Nachname` varchar(60) NOT NULL,
  `Email` varchar(120) NOT NULL,
  `Telefon` varchar(30) DEFAULT NULL,
  `Passworthash` varchar(255) NOT NULL,
  `Strasse` varchar(100) NOT NULL,
  `PLZ` varchar(10) NOT NULL,
  `Ort` varchar(60) NOT NULL,
  PRIMARY KEY (`KundenNr`),
  UNIQUE KEY `uq_kunden_email` (`Email`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `kunden`
--

LOCK TABLES `kunden` WRITE;
/*!40000 ALTER TABLE `kunden` DISABLE KEYS */;
INSERT INTO `kunden` VALUES
(1,'Lena','Meier','lena.meier@example.ch','079 111 22 33','$2y$10$GvQClktRjAjOqGvv/41eL.npLsoPldAcDTPr53Ly0.h/uSvvmDkpe','Bahnhofstrasse 12','6210','Sursee'),
(2,'Luca','Bianchi','luca.bianchi@example.ch','078 222 33 44','$2y$10$GvQClktRjAjOqGvv/41eL.npLsoPldAcDTPr53Ly0.h/uSvvmDkpe','Pilatusstrasse 5','6003','Luzern'),
(3,'Mia','Schürch','mia.schuerch@example.ch',NULL,'$2y$10$GvQClktRjAjOqGvv/41eL.npLsoPldAcDTPr53Ly0.h/uSvvmDkpe','Dorfweg 3','6010','Kriens'),
(4,'Noah','Keller','noah.keller@example.ch','076 444 55 66','$2y$10$GvQClktRjAjOqGvv/41eL.npLsoPldAcDTPr53Ly0.h/uSvvmDkpe','Seeallee 21','6020','Emmenbrücke'),
(5,'Sara','Ramadani','sara.ramadani@example.ch','077 555 66 77','$2y$10$GvQClktRjAjOqGvv/41eL.npLsoPldAcDTPr53Ly0.h/uSvvmDkpe','Hauptstrasse 88','6280','Hochdorf');
/*!40000 ALTER TABLE `kunden` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `marken`
--

DROP TABLE IF EXISTS `marken`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `marken` (
  `MarkenNr` int(11) NOT NULL AUTO_INCREMENT,
  `Name` varchar(60) NOT NULL,
  `Land` varchar(60) DEFAULT NULL,
  `Website` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`MarkenNr`),
  UNIQUE KEY `uq_marken_name` (`Name`)
) ENGINE=InnoDB AUTO_INCREMENT=22 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `marken`
--

LOCK TABLES `marken` WRITE;
/*!40000 ALTER TABLE `marken` DISABLE KEYS */;
INSERT INTO `marken` VALUES
(1,'Sony','Japan','https://www.sony.com'),
(2,'Canon','Japan','https://www.canon.com'),
(3,'Nikon','Japan','https://www.nikon.com'),
(4,'Fujifilm','Japan','https://www.fujifilm.com'),
(5,'Panasonic','Japan','https://www.panasonic.com'),
(6,'OM System','Japan','https://explore.omsystem.com'),
(7,'Sigma','Japan','https://www.sigma-global.com'),
(8,'Tamron','Japan','https://www.tamron.com'),
(9,'Manfrotto','Italien','https://www.manfrotto.com'),
(10,'Peak Design','USA','https://www.peakdesign.com'),
(11,'Joby','USA','https://joby.com'),
(12,'Røde','Australien','https://rode.com'),
(13,'Sennheiser','Deutschland','https://www.sennheiser.com'),
(14,'B+W','Deutschland',NULL),
(15,'Hoya','Japan',NULL),
(16,'PolarPro','USA','https://www.polarpro.com'),
(17,'K&F Concept','China',NULL),
(18,'Godox','China','https://www.godox.com'),
(19,'Aputure','China','https://www.aputure.com'),
(20,'DJI','China','https://www.dji.com'),
(21,'SanDisk','USA','https://www.sandisk.com');
/*!40000 ALTER TABLE `marken` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `objektive`
--

DROP TABLE IF EXISTS `objektive`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `objektive` (
  `ProduktNr` int(11) NOT NULL,
  `Brennweite` varchar(20) NOT NULL,
  `Lichtstaerke` varchar(20) NOT NULL,
  PRIMARY KEY (`ProduktNr`),
  CONSTRAINT `fk_objektive_produkt` FOREIGN KEY (`ProduktNr`) REFERENCES `produkte` (`ProduktNr`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `objektive`
--

LOCK TABLES `objektive` WRITE;
/*!40000 ALTER TABLE `objektive` DISABLE KEYS */;
INSERT INTO `objektive` VALUES
(36,'24-70mm','f/2.8'),
(37,'70-200mm','f/2.8'),
(38,'16-35mm','f/2.8'),
(39,'50mm','f/1.2'),
(40,'35mm','f/1.4'),
(41,'85mm','f/1.4'),
(42,'20-70mm','f/4.0'),
(43,'50mm','f/1.8'),
(44,'16-55mm','f/2.8'),
(45,'70-350mm','f/4.5-6.3'),
(46,'11mm','f/1.8'),
(47,'24-70mm','f/2.8'),
(48,'70-200mm','f/2.8'),
(49,'15-35mm','f/2.8'),
(50,'50mm','f/1.2'),
(51,'85mm','f/1.2'),
(52,'50mm','f/1.8'),
(53,'35mm','f/1.8'),
(54,'24-105mm','f/4.0'),
(55,'18-150mm','f/3.5-6.3'),
(56,'10-18mm','f/4.5-6.3'),
(57,'50mm','f/1.8'),
(58,'24-70mm','f/2.8'),
(59,'24-70mm','f/2.8'),
(60,'70-200mm','f/2.8'),
(61,'24-120mm','f/4.0'),
(62,'50mm','f/1.8'),
(63,'85mm','f/1.8'),
(64,'14-30mm','f/4.0'),
(65,'16-50mm','f/3.5-6.3'),
(66,'50-250mm','f/4.5-6.3'),
(67,'50mm','f/1.8'),
(68,'16-55mm','f/2.8'),
(69,'50-140mm','f/2.8'),
(70,'35mm','f/1.4'),
(71,'23mm','f/1.4'),
(72,'45mm','f/2.8'),
(73,'24-70mm','f/2.8'),
(74,'28-70mm','f/2.8'),
(75,'35mm','f/1.4'),
(76,'85mm','f/1.4'),
(77,'18-50mm','f/2.8'),
(78,'18-50mm','f/2.8'),
(79,'24-70mm','f/2.8'),
(80,'28-75mm','f/2.8'),
(81,'70-180mm','f/2.8'),
(82,'17-70mm','f/2.8'),
(83,'28-75mm','f/2.8'),
(84,'24-70mm','f/2.8'),
(85,'12-40mm','f/2.8');
/*!40000 ALTER TABLE `objektive` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `produkte`
--

DROP TABLE IF EXISTS `produkte`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `produkte` (
  `ProduktNr` int(11) NOT NULL AUTO_INCREMENT,
  `Name` varchar(120) NOT NULL,
  `Beschreibung` text DEFAULT NULL,
  `Preis` decimal(10,2) NOT NULL,
  `Lagerbestand` int(11) NOT NULL DEFAULT 0,
  `Bild` varchar(255) DEFAULT NULL,
  `imSortiment` tinyint(1) NOT NULL DEFAULT 1,
  `MarkenNr` int(11) NOT NULL,
  PRIMARY KEY (`ProduktNr`),
  KEY `idx_produkte_marke` (`MarkenNr`),
  KEY `idx_produkte_name` (`Name`),
  CONSTRAINT `fk_produkte_marke` FOREIGN KEY (`MarkenNr`) REFERENCES `marken` (`MarkenNr`) ON UPDATE CASCADE,
  CONSTRAINT `chk_produkte_preis` CHECK (`Preis` >= 0),
  CONSTRAINT `chk_produkte_lager` CHECK (`Lagerbestand` >= 0)
) ENGINE=InnoDB AUTO_INCREMENT=106 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `produkte`
--

LOCK TABLES `produkte` WRITE;
/*!40000 ALTER TABLE `produkte` DISABLE KEYS */;
INSERT INTO `produkte` VALUES
(1,'Alpha 7 IV','Systemkamera (DSLM) mit Vollformat-Sensor, Bajonett Sony E.',2299.00,8,'img/produkte/1.jpg',1,1),
(2,'Alpha 7R V','Systemkamera (DSLM) mit Vollformat-Sensor, Bajonett Sony E.',3899.00,15,'img/produkte/2.jpg',1,1),
(3,'Alpha 7C II','Systemkamera (DSLM) mit Vollformat-Sensor, Bajonett Sony E.',2099.00,2,'img/produkte/3.jpg',1,1),
(4,'Alpha 7CR','Systemkamera (DSLM) mit Vollformat-Sensor, Bajonett Sony E.',2999.00,9,'img/produkte/4.jpg',1,1),
(5,'Alpha 9 III','Systemkamera (DSLM) mit Vollformat-Sensor, Bajonett Sony E.',6299.00,16,'img/produkte/5.jpg',1,1),
(6,'Alpha 1','Systemkamera (DSLM) mit Vollformat-Sensor, Bajonett Sony E.',6499.00,3,'img/produkte/6.jpg',1,1),
(7,'Alpha 6700','Systemkamera (DSLM) mit APS-C-Sensor, Bajonett Sony E.',1499.00,10,'img/produkte/7.jpg',1,1),
(8,'Alpha 6400','Systemkamera (DSLM) mit APS-C-Sensor, Bajonett Sony E.',899.00,17,'img/produkte/8.jpg',1,1),
(9,'ZV-E10 II','Systemkamera (DSLM) mit APS-C-Sensor, Bajonett Sony E.',999.00,4,'img/produkte/9.jpg',1,1),
(10,'ZV-E1','Systemkamera (DSLM) mit Vollformat-Sensor, Bajonett Sony E.',2199.00,11,'img/produkte/10.jpg',1,1),
(11,'EOS R5 Mark II','Systemkamera (DSLM) mit Vollformat-Sensor, Bajonett Canon RF.',4499.00,18,'img/produkte/11.jpg',1,2),
(12,'EOS R6 Mark II','Systemkamera (DSLM) mit Vollformat-Sensor, Bajonett Canon RF.',2399.00,5,'img/produkte/12.jpg',1,2),
(13,'EOS R8','Systemkamera (DSLM) mit Vollformat-Sensor, Bajonett Canon RF.',1499.00,12,'img/produkte/13.jpg',1,2),
(14,'EOS R7','Systemkamera (DSLM) mit APS-C-Sensor, Bajonett Canon RF.',1399.00,19,'img/produkte/14.jpg',1,2),
(15,'EOS R10','Systemkamera (DSLM) mit APS-C-Sensor, Bajonett Canon RF.',949.00,6,'img/produkte/15.jpg',1,2),
(16,'EOS R50','Systemkamera (DSLM) mit APS-C-Sensor, Bajonett Canon RF.',749.00,13,'img/produkte/16.jpg',1,2),
(17,'EOS R100','Systemkamera (DSLM) mit APS-C-Sensor, Bajonett Canon RF.',549.00,0,'img/produkte/17.jpg',1,2),
(18,'EOS 5D Mark IV','Spiegelreflex (DSLR) mit Vollformat-Sensor, Bajonett Canon EF.',2599.00,7,'img/produkte/18.jpg',1,2),
(19,'EOS 90D','Spiegelreflex (DSLR) mit APS-C-Sensor, Bajonett Canon EF.',1199.00,14,'img/produkte/19.jpg',1,2),
(20,'Z8','Systemkamera (DSLM) mit Vollformat-Sensor, Bajonett Nikon Z.',3899.00,1,'img/produkte/20.jpg',1,3),
(21,'Z6 III','Systemkamera (DSLM) mit Vollformat-Sensor, Bajonett Nikon Z.',2699.00,8,'img/produkte/21.jpg',1,3),
(22,'Zf','Systemkamera (DSLM) mit Vollformat-Sensor, Bajonett Nikon Z.',2199.00,15,'img/produkte/22.jpg',1,3),
(23,'Z5','Systemkamera (DSLM) mit Vollformat-Sensor, Bajonett Nikon Z.',1299.00,2,'img/produkte/23.jpg',1,3),
(24,'Z50 II','Systemkamera (DSLM) mit APS-C-Sensor, Bajonett Nikon Z.',949.00,9,'img/produkte/24.jpg',1,3),
(25,'Z fc','Systemkamera (DSLM) mit APS-C-Sensor, Bajonett Nikon Z.',999.00,16,'img/produkte/25.jpg',1,3),
(26,'D850','Spiegelreflex (DSLR) mit Vollformat-Sensor, Bajonett Nikon F.',2799.00,3,'img/produkte/26.jpg',1,3),
(27,'X-T5','Systemkamera (DSLM) mit APS-C-Sensor, Bajonett Fujifilm X.',1799.00,10,'img/produkte/27.jpg',1,4),
(28,'X-T50','Systemkamera (DSLM) mit APS-C-Sensor, Bajonett Fujifilm X.',1399.00,17,'img/produkte/28.jpg',1,4),
(29,'X-S20','Systemkamera (DSLM) mit APS-C-Sensor, Bajonett Fujifilm X.',1299.00,4,'img/produkte/29.jpg',1,4),
(30,'X-H2S','Systemkamera (DSLM) mit APS-C-Sensor, Bajonett Fujifilm X.',2499.00,11,'img/produkte/30.jpg',1,4),
(31,'GFX 100S II','Systemkamera (DSLM) mit Mittelformat-Sensor, Bajonett Fujifilm G.',5199.00,18,'img/produkte/31.jpg',1,4),
(32,'Lumix S5 II','Systemkamera (DSLM) mit Vollformat-Sensor, Bajonett L-Mount.',1899.00,5,'img/produkte/32.jpg',1,5),
(33,'Lumix S5 IIX','Systemkamera (DSLM) mit Vollformat-Sensor, Bajonett L-Mount.',2199.00,12,'img/produkte/33.jpg',1,5),
(34,'Lumix GH7','Systemkamera (DSLM) mit Micro Four Thirds-Sensor, Bajonett Micro Four Thirds.',2099.00,0,'img/produkte/34.jpg',1,5),
(35,'OM-1 Mark II','Systemkamera (DSLM) mit Micro Four Thirds-Sensor, Bajonett Micro Four Thirds.',2199.00,6,'img/produkte/35.jpg',1,6),
(36,'FE 24-70mm GM II','Objektiv 24-70mm f/2.8, Anschluss Sony E (Vollformat).',2199.00,13,'img/produkte/36.jpg',1,1),
(37,'FE 70-200mm GM OSS II','Objektiv 70-200mm f/2.8, Anschluss Sony E (Vollformat).',2699.00,20,'img/produkte/37.jpg',1,1),
(38,'FE 16-35mm GM II','Objektiv 16-35mm f/2.8, Anschluss Sony E (Vollformat).',2399.00,7,'img/produkte/38.jpg',1,1),
(39,'FE 50mm GM','Objektiv 50mm f/1.2, Anschluss Sony E (Vollformat).',2099.00,14,'img/produkte/39.jpg',1,1),
(40,'FE 35mm GM','Objektiv 35mm f/1.4, Anschluss Sony E (Vollformat).',1499.00,1,'img/produkte/40.jpg',1,1),
(41,'FE 85mm GM II','Objektiv 85mm f/1.4, Anschluss Sony E (Vollformat).',1999.00,8,'img/produkte/41.jpg',1,1),
(42,'FE 20-70mm G','Objektiv 20-70mm f/4.0, Anschluss Sony E (Vollformat).',1399.00,15,'img/produkte/42.jpg',1,1),
(43,'FE 50mm','Objektiv 50mm f/1.8, Anschluss Sony E (Vollformat).',219.00,2,'img/produkte/43.jpg',1,1),
(44,'E 16-55mm G','Objektiv 16-55mm f/2.8, Anschluss Sony E (APS-C).',1149.00,9,'img/produkte/44.jpg',1,1),
(45,'E 70-350mm G OSS','Objektiv 70-350mm f/4.5-6.3, Anschluss Sony E (APS-C).',849.00,16,'img/produkte/45.jpg',1,1),
(46,'E 11mm','Objektiv 11mm f/1.8, Anschluss Sony E (APS-C).',549.00,3,'img/produkte/46.jpg',1,1),
(47,'RF 24-70mm L IS USM','Objektiv 24-70mm f/2.8, Anschluss Canon RF (Vollformat).',2399.00,10,'img/produkte/47.jpg',1,2),
(48,'RF 70-200mm L IS USM','Objektiv 70-200mm f/2.8, Anschluss Canon RF (Vollformat).',2799.00,17,'img/produkte/48.jpg',1,2),
(49,'RF 15-35mm L IS USM','Objektiv 15-35mm f/2.8, Anschluss Canon RF (Vollformat).',2449.00,4,'img/produkte/49.jpg',1,2),
(50,'RF 50mm L USM','Objektiv 50mm f/1.2, Anschluss Canon RF (Vollformat).',2349.00,11,'img/produkte/50.jpg',1,2),
(51,'RF 85mm L USM','Objektiv 85mm f/1.2, Anschluss Canon RF (Vollformat).',2899.00,0,'img/produkte/51.jpg',1,2),
(52,'RF 50mm STM','Objektiv 50mm f/1.8, Anschluss Canon RF (Vollformat).',219.00,5,'img/produkte/52.jpg',1,2),
(53,'RF 35mm Macro IS STM','Objektiv 35mm f/1.8, Anschluss Canon RF (Vollformat).',529.00,12,'img/produkte/53.jpg',1,2),
(54,'RF 24-105mm L IS USM','Objektiv 24-105mm f/4.0, Anschluss Canon RF (Vollformat).',1299.00,19,'img/produkte/54.jpg',1,2),
(55,'RF-S 18-150mm IS STM','Objektiv 18-150mm f/3.5-6.3, Anschluss Canon RF-S (APS-C).',529.00,6,'img/produkte/55.jpg',1,2),
(56,'RF-S 10-18mm IS STM','Objektiv 10-18mm f/4.5-6.3, Anschluss Canon RF-S (APS-C).',379.00,13,'img/produkte/56.jpg',1,2),
(57,'EF 50mm STM','Objektiv 50mm f/1.8, Anschluss Canon EF (DSLR).',139.00,20,'img/produkte/57.jpg',1,2),
(58,'EF 24-70mm L II USM','Objektiv 24-70mm f/2.8, Anschluss Canon EF (DSLR).',1899.00,7,'img/produkte/58.jpg',1,2),
(59,'NIKKOR Z 24-70mm S','Objektiv 24-70mm f/2.8, Anschluss Nikon Z (Vollformat).',2299.00,14,'img/produkte/59.jpg',1,3),
(60,'NIKKOR Z 70-200mm VR S','Objektiv 70-200mm f/2.8, Anschluss Nikon Z (Vollformat).',2599.00,1,'img/produkte/60.jpg',1,3),
(61,'NIKKOR Z 24-120mm S','Objektiv 24-120mm f/4.0, Anschluss Nikon Z (Vollformat).',1099.00,8,'img/produkte/61.jpg',1,3),
(62,'NIKKOR Z 50mm S','Objektiv 50mm f/1.8, Anschluss Nikon Z (Vollformat).',599.00,15,'img/produkte/62.jpg',1,3),
(63,'NIKKOR Z 85mm S','Objektiv 85mm f/1.8, Anschluss Nikon Z (Vollformat).',799.00,2,'img/produkte/63.jpg',1,3),
(64,'NIKKOR Z 14-30mm S','Objektiv 14-30mm f/4.0, Anschluss Nikon Z (Vollformat).',1299.00,9,'img/produkte/64.jpg',1,3),
(65,'NIKKOR Z DX 16-50mm VR','Objektiv 16-50mm f/3.5-6.3, Anschluss Nikon Z (APS-C).',329.00,16,'img/produkte/65.jpg',1,3),
(66,'NIKKOR Z DX 50-250mm VR','Objektiv 50-250mm f/4.5-6.3, Anschluss Nikon Z (APS-C).',399.00,3,'img/produkte/66.jpg',1,3),
(67,'AF-S 50mm G','Objektiv 50mm f/1.8, Anschluss Nikon F (DSLR).',229.00,10,'img/produkte/67.jpg',1,3),
(68,'XF 16-55mm R LM WR','Objektiv 16-55mm f/2.8, Anschluss Fujifilm X (APS-C).',1149.00,0,'img/produkte/68.jpg',1,4),
(69,'XF 50-140mm R LM OIS WR','Objektiv 50-140mm f/2.8, Anschluss Fujifilm X (APS-C).',1499.00,4,'img/produkte/69.jpg',1,4),
(70,'XF 35mm R','Objektiv 35mm f/1.4, Anschluss Fujifilm X (APS-C).',599.00,11,'img/produkte/70.jpg',1,4),
(71,'XF 23mm R LM WR','Objektiv 23mm f/1.4, Anschluss Fujifilm X (APS-C).',899.00,18,'img/produkte/71.jpg',1,4),
(72,'GF 45mm R WR','Objektiv 45mm f/2.8, Anschluss Fujifilm G (Mittelformat).',1699.00,5,'img/produkte/72.jpg',1,4),
(73,'24-70mm DG DN II Art','Objektiv 24-70mm f/2.8, Anschluss Sony E (Vollformat).',1299.00,12,'img/produkte/73.jpg',1,7),
(74,'28-70mm DG DN Contemporary','Objektiv 28-70mm f/2.8, Anschluss Sony E (Vollformat).',849.00,19,'img/produkte/74.jpg',1,7),
(75,'35mm DG DN Art','Objektiv 35mm f/1.4, Anschluss Sony E (Vollformat).',849.00,6,'img/produkte/75.jpg',1,7),
(76,'85mm DG DN Art','Objektiv 85mm f/1.4, Anschluss Sony E (Vollformat).',1099.00,13,'img/produkte/76.jpg',1,7),
(77,'18-50mm DC DN Contemporary','Objektiv 18-50mm f/2.8, Anschluss Sony E (APS-C).',529.00,20,'img/produkte/77.jpg',1,7),
(78,'18-50mm DC DN Contemporary','Objektiv 18-50mm f/2.8, Anschluss Canon RF-S (APS-C).',549.00,7,'img/produkte/78.jpg',1,7),
(79,'24-70mm DG DN II Art','Objektiv 24-70mm f/2.8, Anschluss L-Mount (Vollformat).',1299.00,14,'img/produkte/79.jpg',1,7),
(80,'28-75mm Di III VXD G2','Objektiv 28-75mm f/2.8, Anschluss Sony E (Vollformat).',849.00,1,'img/produkte/80.jpg',1,8),
(81,'70-180mm Di III VC VXD G2','Objektiv 70-180mm f/2.8, Anschluss Sony E (Vollformat).',1249.00,8,'img/produkte/81.jpg',1,8),
(82,'17-70mm Di III-A VC RXD','Objektiv 17-70mm f/2.8, Anschluss Sony E (APS-C).',699.00,15,'img/produkte/82.jpg',1,8),
(83,'28-75mm Di III VXD G2','Objektiv 28-75mm f/2.8, Anschluss Nikon Z (Vollformat).',949.00,2,'img/produkte/83.jpg',1,8),
(84,'Lumix S Pro 24-70mm','Objektiv 24-70mm f/2.8, Anschluss L-Mount (Vollformat).',2199.00,9,'img/produkte/84.jpg',1,5),
(85,'M.Zuiko 12-40mm PRO II','Objektiv 12-40mm f/2.8, Anschluss Micro Four Thirds.',949.00,0,'img/produkte/85.jpg',1,6),
(86,'Befree Advanced Alu Reisestativ','Stativ. Anschluss/Kompatibilität: 1/4\"-Zoll-Gewinde (Universal).',189.00,3,'img/produkte/86.jpg',1,9),
(87,'Travel Tripod Aluminium','Stativ. Anschluss/Kompatibilität: 1/4\"-Zoll-Gewinde (Universal).',399.00,10,'img/produkte/87.jpg',1,10),
(88,'GorillaPod 3K Kit','Stativ. Anschluss/Kompatibilität: 1/4\"-Zoll-Gewinde (bis 3 kg Traglast).',79.00,17,'img/produkte/88.jpg',1,11),
(89,'VideoMic GO II','Mikrofon. Anschluss/Kompatibilität: Blitzschuh (Cold Shoe) & 3.5mm Klinke.',99.00,4,'img/produkte/89.jpg',1,12),
(90,'Wireless PRO (2-Personen-Set)','Mikrofon. Anschluss/Kompatibilität: Blitzschuh (Cold Shoe) & 3.5mm / USB-C.',399.00,11,'img/produkte/90.jpg',1,12),
(91,'MKE 400 (2. Generation)','Mikrofon. Anschluss/Kompatibilität: Blitzschuh (Cold Shoe) & 3.5mm Klinke.',199.00,18,'img/produkte/91.jpg',1,13),
(92,'ECM-B1M Digitales Richtmikrofon','Mikrofon. Anschluss/Kompatibilität: Sony Multi-Interface-Schuh (MI-Shoe).',349.00,5,'img/produkte/92.jpg',1,1),
(93,'XS-Pro Digital UV-Haze MRC nano (77mm)','Filter. Anschluss/Kompatibilität: Objektiv-Filtergewinde 77mm.',69.00,12,'img/produkte/93.jpg',1,14),
(94,'HD Nano Mk II CIR-PL Polfilter (82mm)','Filter. Anschluss/Kompatibilität: Objektiv-Filtergewinde 82mm.',129.00,19,'img/produkte/94.jpg',1,15),
(95,'Peter McKinnon Variable ND 2-5 Stops (77mm)','Filter. Anschluss/Kompatibilität: Objektiv-Filtergewinde 77mm.',249.00,6,'img/produkte/95.jpg',1,16),
(96,'Nano-X Black Diffusion 1/4 Filter (67mm)','Filter. Anschluss/Kompatibilität: Objektiv-Filtergewinde 67mm.',49.00,13,'img/produkte/96.jpg',1,17),
(97,'V1 Aufsteckblitz (Sony-Version)','Blitz. Anschluss/Kompatibilität: Sony Multi-Interface-Schuh.',259.00,20,'img/produkte/97.jpg',1,18),
(98,'Speedlite EL-5','Blitz. Anschluss/Kompatibilität: Canon Multifunktions-Zubehörschuh (RF).',429.00,7,'img/produkte/98.jpg',1,2),
(99,'Amaran MC RGBWW Mini-LED','Videolicht. Anschluss/Kompatibilität: 1/4\"-Zoll-Gewinde / Cold Shoe.',99.00,14,'img/produkte/99.jpg',1,19),
(100,'RS 4','Gimbal. Anschluss/Kompatibilität: 1/4\"-Zoll-Gewinde (bis 3 kg Nutzlast).',499.00,1,'img/produkte/100.jpg',1,20),
(101,'Extreme PRO SDXC UHS-II 128 GB (300 MB/s)','Speicherkarte. Anschluss/Kompatibilität: SD / SDXC-Kartenslot.',119.00,8,'img/produkte/101.jpg',1,21),
(102,'TOUGH CFexpress Typ A 160 GB','Speicherkarte. Anschluss/Kompatibilität: CFexpress Typ A Slot (Sony Alpha).',349.00,0,'img/produkte/102.jpg',1,1),
(103,'NP-FZ100 Original-Akku','Akku. Anschluss/Kompatibilität: Sony Alpha Vollformat & Alpha 6700.',85.00,2,'img/produkte/103.jpg',1,1),
(104,'LP-E6P Lithium-Ionen-Akku','Akku. Anschluss/Kompatibilität: Canon EOS R5 Mark II / R6 Mark II / R7.',99.00,9,'img/produkte/104.jpg',1,2),
(105,'Slide Lite Kameragurt (Schwarz)','Kameragurt. Anschluss/Kompatibilität: Kameragurt-Ösen (Universal).',69.00,16,'img/produkte/105.jpg',1,10);
/*!40000 ALTER TABLE `produkte` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `zubehoer`
--

DROP TABLE IF EXISTS `zubehoer`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `zubehoer` (
  `ProduktNr` int(11) NOT NULL,
  `Art` varchar(40) NOT NULL,
  PRIMARY KEY (`ProduktNr`),
  KEY `idx_zubehoer_art` (`Art`),
  CONSTRAINT `fk_zubehoer_produkt` FOREIGN KEY (`ProduktNr`) REFERENCES `produkte` (`ProduktNr`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `zubehoer`
--

LOCK TABLES `zubehoer` WRITE;
/*!40000 ALTER TABLE `zubehoer` DISABLE KEYS */;
INSERT INTO `zubehoer` VALUES
(103,'Akku'),
(104,'Akku'),
(97,'Blitz'),
(98,'Blitz'),
(93,'Filter'),
(94,'Filter'),
(95,'Filter'),
(96,'Filter'),
(100,'Gimbal'),
(105,'Kameragurt'),
(89,'Mikrofon'),
(90,'Mikrofon'),
(91,'Mikrofon'),
(92,'Mikrofon'),
(101,'Speicherkarte'),
(102,'Speicherkarte'),
(86,'Stativ'),
(87,'Stativ'),
(88,'Stativ'),
(99,'Videolicht');
/*!40000 ALTER TABLE `zubehoer` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping routines for database 'findmygear'
--
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed
