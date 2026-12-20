-- =====================================================================
-- FindMyGear – Datenbankschema (M290)
-- Grundlage: finales Tabellenmodell im Miro-Board (Frame 6, 10 Tabellen)
-- MySQL 8 / MariaDB 10.6+, InnoDB, utf8mb4
--
-- Achtung: Die DROP-Befehle löschen bestehende Tabellen mit gleichem Namen.
-- Vor dem Ausführen auf dem Server ein Backup (Export) machen.
-- Die Datenbank selbst wird in Plesk angelegt, deshalb kein CREATE DATABASE.
-- =====================================================================
SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS inventareintraege, bestellpositionen, bestellungen, kunden,
                     kamera_objektiv, zubehoer, objektive, kameras, produkte, marken;
SET FOREIGN_KEY_CHECKS = 1;

-- ---------------------------------------------------------------------
-- Entitäten ohne Abhängigkeiten
-- ---------------------------------------------------------------------
CREATE TABLE marken (
  MarkenNr  INT          NOT NULL AUTO_INCREMENT,
  Name      VARCHAR(60)  NOT NULL,
  Land      VARCHAR(60)  NULL,
  Website   VARCHAR(255) NULL,
  PRIMARY KEY (MarkenNr),
  UNIQUE KEY uq_marken_name (Name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE kunden (
  KundenNr      INT          NOT NULL AUTO_INCREMENT,
  Vorname       VARCHAR(60)  NOT NULL,
  Nachname      VARCHAR(60)  NOT NULL,
  Email         VARCHAR(120) NOT NULL,
  Telefon       VARCHAR(30)  NULL,
  Passworthash  VARCHAR(255) NOT NULL,          -- nur Hash (password_hash), nie Klartext
  Strasse       VARCHAR(100) NOT NULL,
  PLZ           VARCHAR(10)  NOT NULL,
  Ort           VARCHAR(60)  NOT NULL,
  PRIMARY KEY (KundenNr),
  UNIQUE KEY uq_kunden_email (Email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------
-- Produkte (Supertyp) und Subtypen (1:1, PK ist zugleich FK)
-- ---------------------------------------------------------------------

CREATE TABLE produkte (
  ProduktNr     INT           NOT NULL AUTO_INCREMENT,
  Name          VARCHAR(120)  NOT NULL,
  Beschreibung  TEXT          NULL,
  Preis         DECIMAL(10,2) NOT NULL,
  Lagerbestand  INT           NOT NULL DEFAULT 0,
  Bild          VARCHAR(255)  NULL,
  imSortiment   BOOLEAN       NOT NULL DEFAULT TRUE,
  MarkenNr      INT           NOT NULL,
  PRIMARY KEY (ProduktNr),
  KEY idx_produkte_marke (MarkenNr),
  KEY idx_produkte_name (Name),
  CONSTRAINT chk_produkte_preis CHECK (Preis >= 0),
  CONSTRAINT chk_produkte_lager CHECK (Lagerbestand >= 0),
  CONSTRAINT fk_produkte_marke FOREIGN KEY (MarkenNr) REFERENCES marken (MarkenNr)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE kameras (
  ProduktNr     INT         NOT NULL,
  Sensorformat  VARCHAR(40) NOT NULL,
  Typ           VARCHAR(40) NOT NULL,
  PRIMARY KEY (ProduktNr),
  CONSTRAINT fk_kameras_produkt FOREIGN KEY (ProduktNr) REFERENCES produkte (ProduktNr)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE objektive (
  ProduktNr     INT         NOT NULL,
  Brennweite    VARCHAR(20) NOT NULL,
  Lichtstaerke  VARCHAR(20) NOT NULL,
  PRIMARY KEY (ProduktNr),
  CONSTRAINT fk_objektive_produkt FOREIGN KEY (ProduktNr) REFERENCES produkte (ProduktNr)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE zubehoer (
  ProduktNr  INT         NOT NULL,
  Art        VARCHAR(40) NOT NULL,
  PRIMARY KEY (ProduktNr),
  KEY idx_zubehoer_art (Art),
  CONSTRAINT fk_zubehoer_produkt FOREIGN KEY (ProduktNr) REFERENCES produkte (ProduktNr)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- n:m Kamera <-> Objektiv (Kompatibilitäts-Check)
CREATE TABLE kamera_objektiv (
  KameraNr    INT          NOT NULL,
  ObjektivNr  INT          NOT NULL,
  Hinweis     VARCHAR(100) NULL,
  PRIMARY KEY (KameraNr, ObjektivNr),
  KEY idx_ko_objektiv (ObjektivNr),
  CONSTRAINT fk_ko_kamera FOREIGN KEY (KameraNr) REFERENCES kameras (ProduktNr)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_ko_objektiv FOREIGN KEY (ObjektivNr) REFERENCES objektive (ProduktNr)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------
-- Bestellungen
-- ---------------------------------------------------------------------
CREATE TABLE bestellungen (
  BestellNr      INT          NOT NULL AUTO_INCREMENT,
  KundenNr       INT          NOT NULL,
  Bestelldatum   DATE         NOT NULL,
  Status         VARCHAR(20)  NOT NULL DEFAULT 'offen',
  Zahlungsart    VARCHAR(30)  NOT NULL,
  Versandart     VARCHAR(30)  NOT NULL,
  Lieferstrasse  VARCHAR(100) NOT NULL,  -- Adresse zum Bestellzeitpunkt
  LieferPLZ      VARCHAR(10)  NOT NULL,
  Lieferort      VARCHAR(60)  NOT NULL,
  PRIMARY KEY (BestellNr),
  KEY idx_bestellungen_kunde (KundenNr),
  CONSTRAINT fk_bestellungen_kunde FOREIGN KEY (KundenNr) REFERENCES kunden (KundenNr)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- n:m Bestellung <-> Produkt
CREATE TABLE bestellpositionen (
  BestellNr    INT           NOT NULL,
  ProduktNr    INT           NOT NULL,
  Menge        INT           NOT NULL DEFAULT 1,
  Stueckpreis  DECIMAL(10,2) NOT NULL,   -- Preis zum Bestellzeitpunkt
  PRIMARY KEY (BestellNr, ProduktNr),
  KEY idx_bp_produkt (ProduktNr),
  CONSTRAINT chk_bp_menge CHECK (Menge > 0),
  CONSTRAINT fk_bp_bestellung FOREIGN KEY (BestellNr) REFERENCES bestellungen (BestellNr)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_bp_produkt FOREIGN KEY (ProduktNr) REFERENCES produkte (ProduktNr)
    ON UPDATE CASCADE ON DELETE RESTRICT   -- bestellte Produkte nicht löschen -> imSortiment = FALSE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Ausrüstung, die ein Kunde besitzt (Basis für den Kompatibilitäts-Check)
CREATE TABLE inventareintraege (
  InventarNr    INT          NOT NULL AUTO_INCREMENT,
  KundenNr      INT          NOT NULL,
  ProduktNr     INT          NOT NULL,
  BestellNr     INT          NULL,       -- NULL = extern gekauft
  Seriennummer  VARCHAR(60)  NULL,
  Kaufdatum     DATE         NULL,
  Herkunft      VARCHAR(30)  NOT NULL DEFAULT 'extern',
  Zustand       VARCHAR(30)  NULL,
  PRIMARY KEY (InventarNr),
  KEY idx_inv_kunde (KundenNr),
  KEY idx_inv_produkt (ProduktNr),
  KEY idx_inv_bestellung (BestellNr),
  CONSTRAINT fk_inv_kunde FOREIGN KEY (KundenNr) REFERENCES kunden (KundenNr)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_inv_produkt FOREIGN KEY (ProduktNr) REFERENCES produkte (ProduktNr)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_inv_bestellung FOREIGN KEY (BestellNr) REFERENCES bestellungen (BestellNr)
    ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
