<?php
/**
 * Produkt löschen (DELETE). Nur per POST mit CSRF-Token.
 * Subtyp und Kompatibilitäten werden per ON DELETE CASCADE mitgelöscht.
 * Wurde das Produkt bereits bestellt oder steht es in einem Inventar, verhindert der
 * Fremdschlüssel das Löschen – dann wird es stattdessen ausgelistet (imSortiment = 0).
 */
require_once __DIR__ . '/inc/functions.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    redirect('index.php');
}
csrf_check();
$id = int_param($_POST, 'id');

try {
    $stmt = query('DELETE FROM produkte WHERE ProduktNr = :id', ['id' => $id]);
    flash($stmt->rowCount() ? 'Produkt wurde gelöscht.' : 'Produkt nicht gefunden.', $stmt->rowCount() ? 'ok' : 'error');
} catch (PDOException $e) {
    if (!is_fk_error($e)) {
        throw $e;
    }
    query('UPDATE produkte SET imSortiment = 0 WHERE ProduktNr = :id', ['id' => $id]);
    flash('Das Produkt kommt in Bestellungen oder Inventaren vor und kann nicht gelöscht werden. Es wurde stattdessen ausgelistet.', 'warn');
}
redirect('index.php');
