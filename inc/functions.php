<?php
/**
 * Hilfsfunktionen: Ausgabe, Sicherheit, Formular-Validierung, Meldungen.
 */
session_start();
require_once __DIR__ . '/db.php';

/** Schutz vor Cross-Site-Scripting: jede Ausgabe aus der DB oder vom Benutzer escapen. */
function e($value): string
{
    return htmlspecialchars((string)($value ?? ''), ENT_QUOTES, 'UTF-8');
}

function chf($betrag): string
{
    return 'CHF ' . number_format((float)$betrag, 2, '.', "'");
}

function redirect(string $url): void
{
    header('Location: ' . $url);
    exit;
}

/** Meldung für die nächste Seite merken (z. B. nach dem Speichern). */
function flash(string $text, string $typ = 'ok'): void
{
    $_SESSION['flash'][] = ['text' => $text, 'typ' => $typ];
}

/** CSRF-Schutz: jedes POST-Formular enthält ein geheimes Token aus der Session. */
function csrf_token(): string
{
    if (empty($_SESSION['csrf'])) {
        $_SESSION['csrf'] = bin2hex(random_bytes(32));
    }
    return $_SESSION['csrf'];
}

function csrf_field(): string
{
    return '<input type="hidden" name="csrf" value="' . e(csrf_token()) . '">';
}

function csrf_check(): void
{
    if (!hash_equals(csrf_token(), $_POST['csrf'] ?? '')) {
        http_response_code(400);
        exit('Ungültige Anfrage (Formular abgelaufen). Bitte Seite neu laden.');
    }
}

/** Ganzzahl aus GET/POST lesen, sonst null. */
function int_param(array $src, string $key): ?int
{
    $v = filter_var($src[$key] ?? null, FILTER_VALIDATE_INT);
    return $v === false ? null : $v;
}

/** Text aus POST lesen und Leerzeichen am Rand entfernen. */
function post_text(string $key): string
{
    return trim((string)($_POST[$key] ?? ''));
}

/** Fehlermeldung, wenn ein Datensatz wegen eines Fremdschlüssels nicht gelöscht werden kann. */
function is_fk_error(PDOException $e): bool
{
    return ($e->errorInfo[1] ?? 0) === 1451;
}

function produkt_bild(?string $bild): string
{
    return ($bild !== null && $bild !== '' && is_file(__DIR__ . '/../' . $bild)) ? $bild : 'img/produkte/platzhalter.png';
}
