# FindMyGear – interne Produktverwaltung (M290)

Projektarbeit im Modul **M290 – Datenbanken abfragen und verändern** (BBZW Sursee).

FindMyGear verkauft Kameras, Objektive und Zubehör für Content Creator. Diese Website ist **kein Onlineshop**,
sondern eine einfache **interne Verwaltungsoberfläche** für die Mitarbeitenden: Sie können die Produktdatenbank
einsehen, nach Marke filtern und Produkte erfassen, bearbeiten und löschen (CRUD), ohne direkt auf Code oder Datenbank
zuzugreifen. Warenkorb, Checkout, Zahlung und Kundenseiten gehören bewusst nicht dazu.

- Live: https://m290.yanick-koch.bbzwinf.ch
- ER-Diagramm (Chen) und Tabellenmodell: Miro-Board «FindMyGear – ER-Diagramm», Frames 5 und 6 (finale Version)

## Inhalt des Repositorys

| Pfad                                   | Inhalt                                                                |
| -------------------------------------- | --------------------------------------------------------------------- |
| `index.php`                            | Produktdatenbank als Tabelle mit Filter nach Marke (SELECT mit JOIN)  |
| `produkt_bearbeiten.php`               | Produkt erfassen und bearbeiten (INSERT / UPDATE)                     |
| `produkt_loeschen.php`                 | Produkt löschen (DELETE)                                              |
| `inc/`                                 | Datenbankverbindung (PDO), Hilfsfunktionen, Layout                    |
| `assets/`                              | CSS und JavaScript                                                    |
| `img/`                                 | Produktbilder (`img/produkte/<ProduktNr>.jpg`, 600 × 600 px) und Logo |
| `sql/schema.sql`                       | Datenbankstruktur (10 Tabellen)                                       |
| `sql/data.sql`                         | Daten (105 Produkte + Testdaten)                                      |
| `sql/FindMyGear_dump.sql`              | Export der aktuellen Datenbank (SQL-Dump)                             |
| `daten/Normalisierung_FindMyGear.xlsx` | Normalisierung 0NF → 3NF, finale Tabellen, Kontrolle                  |
| `daten/csv/`                           | CSV-Importdateien pro Tabelle (UTF-8, Semikolon)                      |
| `docs/`                                | Tabellen/Beziehungen, SQL-Abfragen, Testprotokoll, Kontrolltabelle    |
| `config.sample.php`                    | Vorlage für die Zugangsdaten                                          |
| Pfad                                   | Inhalt                                                                |
| ---                                    | ---                                                                   |
| `index.php`                            | Produktdatenbank als Tabelle mit Filter nach Marke (SELECT mit JOIN)  |
| `produkt_bearbeiten.php`               | Produkt erfassen und bearbeiten (INSERT / UPDATE)                     |
| `produkt_loeschen.php`                 | Produkt löschen (DELETE)                                              |
| `inc/`                                 | Datenbankverbindung (PDO), Hilfsfunktionen, Layout                    |
| `assets/`                              | CSS und JavaScript                                                    |
| `img/`                                 | Produktbilder (`img/produkte/<ProduktNr>.jpg`, 600 × 600 px) und Logo |
| `sql/schema.sql`                       | Datenbankstruktur (10 Tabellen)                                       |
| `sql/data.sql`                         | Daten (105 Produkte + Testdaten)                                      |
| `sql/FindMyGear_dump.sql`              | Export der aktuellen Datenbank (SQL-Dump)                             |
| `daten/Normalisierung_FindMyGear.xlsx` | Normalisierung 0NF → 3NF, finale Tabellen, Kontrolle                  |
| `daten/csv/`                           | CSV-Importdateien pro Tabelle (UTF-8, Semikolon)                      |
| `config.sample.php`                    | Vorlage für die Zugangsdaten                                          |

## Installation (lokal oder neuer Server)

1. **Datenbank anlegen** (z. B. in Plesk unter _Datenbanken_), Zeichensatz `utf8mb4`.
2. In **phpMyAdmin** die Datenbank wählen → _Importieren_ → zuerst `sql/schema.sql`, dann `sql/data.sql`.
   (Alternativ beides in einem Schritt mit `sql/FindMyGear_dump.sql`.)
3. `config.sample.php` kopieren, als **`config.local.php`** speichern und die Zugangsdaten eintragen.
   Diese Datei ist in `.gitignore` und darf **nie** ins Repository.
4. Website im Browser öffnen. Voraussetzung: PHP 8.1 oder neuer mit `pdo_mysql`.

Lokal geht es auch ohne Webserver: `php -S localhost:8080` im Projektordner.

## Deployment über Plesk

1. Plesk → _Websites & Domains_ → `M290.yanick-koch.bbzwinf.ch` → **Git**.
2. Repository `https://github.com/Fabianzep/M290-Match-my-gear.git`, Branch `main`,
   Bereitstellung automatisch nach `/M290` (Dokumentstamm der Subdomain).
3. Nach jedem Push auf GitHub: **Jetzt Pull ausführen**, danach **Jetzt bereitstellen** (falls nicht automatisch).
4. Einmalig im _Dateimanager_ unter `/M290` die Datei `config.local.php` anlegen:

```php
<?php
return [
    'db_host' => 'localhost',
    'db_port' => 3306,
    'db_name' => 'FindMyGear',
    'db_user' => 'Admin_FindMyGear',
    'db_pass' => 'PASSWORT AUS PLESK',
    'debug'   => false,
];
```

Die `.htaccess` sperrt `inc/`, `sql/`, `daten/` und `config.local.php` für Besucher.

## Testdaten

- 105 Produkte (35 Kameras, 50 Objektive, 20 Zubehör) von 21 Marken
- Die Tabellen für Kunden, Bestellungen, Inventar und Kompatibilität bleiben in der Datenbank bestehen,
  werden in der Verwaltungsoberfläche aber nicht bearbeitet. Ein Produkt, das schon bestellt wurde, kann deshalb
  nicht gelöscht werden; es wird stattdessen als «ausgelistet» markiert.

## Sicherheit

- Alle Abfragen mit **Prepared Statements** (PDO), keine Benutzereingabe direkt im SQL
- Jede Ausgabe mit `htmlspecialchars()` → Schutz vor **XSS**
- Alle POST-Formulare mit **CSRF-Token**
- Zugangsdaten nur in `config.local.php` (nicht versioniert)
