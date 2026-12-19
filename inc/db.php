<?php
/**
 * Datenbankverbindung mit PDO.
 * PDO + Prepared Statements schützen vor SQL-Injection.
 */
function config(): array
{
    static $config = null;
    if ($config === null) {
        $file = __DIR__ . '/../config.local.php';
        if (!is_file($file)) {
            http_response_code(500);
            exit('Konfiguration fehlt: config.sample.php nach config.local.php kopieren und Zugangsdaten eintragen.');
        }
        $config = require $file;
    }
    return $config;
}

function db(): PDO
{
    static $pdo = null;
    if ($pdo === null) {
        $c = config();
        $dsn = "mysql:host={$c['db_host']};port={$c['db_port']};dbname={$c['db_name']};charset=utf8mb4";
        try {
            $pdo = new PDO($dsn, $c['db_user'], $c['db_pass'], [
                PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION, // Fehler als Exception
                PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,       // Resultate als Array mit Spaltennamen
                PDO::ATTR_EMULATE_PREPARES   => false,                  // echte Prepared Statements
            ]);
        } catch (PDOException $e) {
            http_response_code(500);
            exit('Keine Verbindung zur Datenbank.' . (!empty($c['debug']) ? ' ' . htmlspecialchars($e->getMessage()) : ''));
        }
    }
    return $pdo;
}

/** Führt eine Abfrage mit Platzhaltern aus und gibt das Statement zurück. */
function query(string $sql, array $params = []): PDOStatement
{
    $stmt = db()->prepare($sql);
    $stmt->execute($params);
    return $stmt;
}
