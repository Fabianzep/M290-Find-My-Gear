<?php
/**
 * Vorlage für die Datenbank-Zugangsdaten.
 * 1. Datei kopieren und als config.local.php speichern
 * 2. Werte aus Plesk (Datenbanken) eintragen
 * config.local.php ist in .gitignore und kommt NICHT ins Repository.
 */
return [
    'db_host' => 'localhost',
    'db_port' => 3306,
    'db_name' => 'NAME_DER_DATENBANK',
    'db_user' => 'BENUTZERNAME',
    'db_pass' => 'PASSWORT',
    'debug'   => false,   // true zeigt technische Fehlermeldungen (nur lokal verwenden)
];
