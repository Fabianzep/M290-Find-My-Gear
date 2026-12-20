<?php
/**
 * Produktdatenbank: alle Produkte in einer Tabelle (SELECT), mit Filter nach Marke (GET).
 */
require_once __DIR__ . '/inc/functions.php';
require_once __DIR__ . '/inc/layout.php';


// Filter nach Marke (GET): index.php?marke=3 zeigt nur Produkte von Marke 3
$marke = int_param($_GET, 'marke');

// Alle Marken für die Auswahlliste
$marken = query('SELECT * FROM marken')->fetchAll();


// Produkte mit Marke und den Angaben aus der passenden Kategorie-Tabelle.
// JOIN: holt den Markennamen aus der Tabelle marken (jedes Produkt hat genau eine Marke).
// LEFT JOIN: holt die Angaben aus kameras, objektive und zubehoer. Ein Produkt steht nur in
// einer dieser Tabellen, bei den anderen zwei sind die Spalten NULL.
// AS: marken.Name heisst im Resultat «Marke», sonst gäbe es zweimal die Spalte «Name».
$sql = 'SELECT produkte.*, marken.Name AS Marke,
               kameras.Sensorformat, kameras.Typ,
               objektive.Brennweite, objektive.Lichtstaerke,
               zubehoer.Art
          FROM produkte
          JOIN marken         ON marken.MarkenNr     = produkte.MarkenNr
          LEFT JOIN kameras   ON kameras.ProduktNr   = produkte.ProduktNr
          LEFT JOIN objektive ON objektive.ProduktNr = produkte.ProduktNr
          LEFT JOIN zubehoer  ON zubehoer.ProduktNr  = produkte.ProduktNr';
$params = [];
if ($marke !== null) {
    $sql .= ' WHERE produkte.MarkenNr = :marke';
    $params['marke'] = $marke;
}
$sql .= ' ORDER BY produkte.ProduktNr';   // sortiert nach Produktnummer

$produkte = query($sql, $params)->fetchAll();

/** Kategorie bestimmen: Ist Sensorformat nicht NULL, steht das Produkt in kameras usw. */
function kategorie(array $p): string
{
    if ($p['Sensorformat'] !== null) return 'Kamera';
    if ($p['Brennweite'] !== null)   return 'Objektiv';
    return 'Zubehör';
}


/** Kurzinfo je nach Kategorie (Sensorformat, Brennweite/Lichtstärke oder Art). */
function details(array $p): string
{
    if ($p['Sensorformat'] !== null) return $p['Sensorformat'] . ', ' . $p['Typ'];
    if ($p['Brennweite'] !== null)   return $p['Brennweite'] . ' ' . $p['Lichtstaerke'];
    return (string)$p['Art'];
}


layout_start('Produkte', 'index.php');
?>
<h1>Produktdatenbank</h1>

<form class="toolbar" method="get" action="index.php">
  <a class="btn" href="produkt_bearbeiten.php">+ Neues Produkt</a>
  <label for="marke">Marke</label>
  <select id="marke" name="marke">
    <option value="">alle Marken</option>
    <?php foreach ($marken as $m): ?>
      <option value="<?= e($m['MarkenNr']) ?>"<?= $marke === (int)$m['MarkenNr'] ? ' selected' : '' ?>><?= e($m['Name']) ?></option>
    <?php endforeach; ?>
  </select>
  <button class="btn btn-light" type="submit">Filtern</button>
  <?php if ($marke !== null): ?><a href="index.php">Filter zurücksetzen</a><?php endif; ?>
</form>

<p><?= count($produkte) ?> Produkte</p>

<?php if (!$produkte): ?>
  <p>Keine Produkte gefunden.</p>
<?php else: ?>
<div class="table-wrap">
  <table>
    <thead>
      <tr>
        <th scope="col">Bild</th><th scope="col">Nr</th><th scope="col">Produkt</th><th scope="col">Marke</th>
        <th scope="col">Kategorie</th><th scope="col">Details</th><th scope="col" class="num">Preis</th>
        <th scope="col" class="num">Lager</th><th scope="col">Status</th><th scope="col">Aktionen</th>
      </tr>
    </thead>
    
    <tbody>
    <?php foreach ($produkte as $p): ?>
      <tr>
        <td><img class="thumb" src="<?= e(produkt_bild($p['Bild'])) ?>" alt="" width="40" height="40" loading="lazy"></td>
        <td><?= e($p['ProduktNr']) ?></td>
        <td><?= e($p['Name']) ?></td>
        <td><?= e($p['Marke']) ?></td>
        <td><?= e(kategorie($p)) ?></td>
        <td><?= e(details($p)) ?></td>
        <td class="num"><?= e(chf($p['Preis'])) ?></td>
        <td class="num"><?= e($p['Lagerbestand']) ?></td>
        <td class="nowrap"><?= $p['imSortiment'] ? 'im Sortiment' : 'ausgelistet' ?></td>
        <td class="actions">
          <a href="produkt_bearbeiten.php?id=<?= e($p['ProduktNr']) ?>">Bearbeiten</a>
          <form method="post" action="produkt_loeschen.php" class="js-confirm" data-confirm="Produkt «<?= e($p['Name']) ?>» wirklich löschen?">
            <?= csrf_field() ?>
            <input type="hidden" name="id" value="<?= e($p['ProduktNr']) ?>">
            <button type="submit" class="btn btn-danger">Löschen</button>
          </form>
        </td>
      </tr>
    <?php endforeach; ?>
    </tbody>
  </table>
</div>
<?php endif; ?>
<?php layout_end();
