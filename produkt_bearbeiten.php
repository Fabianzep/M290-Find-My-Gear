<?php
/**
 * Produkt erfassen (INSERT) oder bearbeiten (UPDATE).
 * Ein Produkt besteht aus einem Datensatz in produkte + genau einem Subtyp (kameras / objektive / zubehoer).
 * Beides wird in einer Transaktion gespeichert, damit nie ein halbes Produkt entsteht.
 */
require_once __DIR__ . '/inc/functions.php';
require_once __DIR__ . '/inc/layout.php';


$id = int_param($_GET, 'id') ?? int_param($_POST, 'id');
$istNeu = $id === null;

$leer = ['Name' => '', 'Beschreibung' => '', 'Preis' => '', 'Lagerbestand' => '0', 'Bild' => '', 'imSortiment' => 1,
         'MarkenNr' => '', 'kategorie' => 'kamera', 'Sensorformat' => '', 'Typ' => '', 'Brennweite' => '', 'Lichtstaerke' => '', 'Art' => ''];
$daten = $leer;

if (!$istNeu) {
    // Produkt laden: zuerst aus produkte, dann aus der passenden Kategorie-Tabelle
    $row = query('SELECT * FROM produkte WHERE ProduktNr = :id', ['id' => $id])->fetch();
    if (!$row) {
        flash('Produkt nicht gefunden.', 'error');
        redirect('index.php');
    }
    $kamera   = query('SELECT * FROM kameras WHERE ProduktNr = :id', ['id' => $id])->fetch();
    $objektiv = query('SELECT * FROM objektive WHERE ProduktNr = :id', ['id' => $id])->fetch();
    $zubehoer = query('SELECT * FROM zubehoer WHERE ProduktNr = :id', ['id' => $id])->fetch();
    if ($kamera) {
        $row = array_merge($row, $kamera);
        $row['kategorie'] = 'kamera';
    } elseif ($objektiv) {
        $row = array_merge($row, $objektiv);
        $row['kategorie'] = 'objektiv';
    } else {
        $row = array_merge($row, $zubehoer ?: []);
        $row['kategorie'] = 'zubehoer';
    }
    $daten = array_merge($leer, array_map(fn($v) => $v ?? '', $row));
}

$fehler = [];
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    csrf_check();
    foreach (array_keys($leer) as $feld) {
        if ($feld !== 'imSortiment') {
            $daten[$feld] = post_text($feld);
        }
    }
    $daten['imSortiment'] = isset($_POST['imSortiment']) ? 1 : 0;
    if (!$istNeu) {
        $daten['kategorie'] = $row['kategorie'];   // Kategorie kann nachträglich nicht geändert werden
    }

    // --- Validierung
    if ($daten['Name'] === '' || mb_strlen($daten['Name']) > 120) $fehler['Name'] = 'Name ist erforderlich (max. 120 Zeichen).';
    $preis = str_replace([',', "'"], ['.', ''], $daten['Preis']);
    if (!is_numeric($preis) || (float)$preis < 0 || (float)$preis > 99999999) $fehler['Preis'] = 'Preis muss eine Zahl ab 0 sein.';
    if (filter_var($daten['Lagerbestand'], FILTER_VALIDATE_INT, ['options' => ['min_range' => 0]]) === false) $fehler['Lagerbestand'] = 'Lagerbestand muss eine ganze Zahl ab 0 sein.';
    $markeOk = query('SELECT * FROM marken WHERE MarkenNr = :m', ['m' => (int)$daten['MarkenNr']])->fetch();
    if (!$markeOk) $fehler['MarkenNr'] = 'Bitte eine Marke wählen.';
    if ($daten['Bild'] !== '' && !preg_match('~^img/[A-Za-z0-9_\-/]+\.(svg|png|jpe?g|webp)$~', $daten['Bild'])) $fehler['Bild'] = 'Bildpfad z. B. img/produkte/106.jpg';
    // Bild-Upload: nur JPG, PNG oder WebP bis 5 MB; der Inhalt wird geprüft, nicht nur die Endung
    $upload = $_FILES['bildDatei'] ?? null;
    $neuesBild = null;
    if ($upload && $upload['error'] !== UPLOAD_ERR_NO_FILE) {
        $erlaubt = [IMAGETYPE_JPEG => 'jpg', IMAGETYPE_PNG => 'png', IMAGETYPE_WEBP => 'webp'];
        $info = $upload['error'] === UPLOAD_ERR_OK ? @getimagesize($upload['tmp_name']) : false;
        if ($upload['error'] === UPLOAD_ERR_INI_SIZE || $upload['error'] === UPLOAD_ERR_FORM_SIZE || $upload['size'] > 5 * 1024 * 1024) {
            $fehler['bildDatei'] = 'Das Bild ist zu gross (max. ' . ini_get('upload_max_filesize') . ').';
        } elseif (!$info || !isset($erlaubt[$info[2]])) {
            $fehler['bildDatei'] = 'Bitte ein Bild im Format JPG, PNG oder WebP wählen.';
        } else {
            // zufälliger Dateiname, damit nichts überschrieben wird
            $neuesBild = 'img/produkte/' . bin2hex(random_bytes(8)) . '.' . $erlaubt[$info[2]];
        }
    }
    if (!in_array($daten['kategorie'], ['kamera', 'objektiv', 'zubehoer'], true)) $fehler['kategorie'] = 'Ungültige Kategorie.';
    if ($daten['kategorie'] === 'kamera') {
        if ($daten['Sensorformat'] === '') $fehler['Sensorformat'] = 'Sensorformat ist erforderlich.';
        if ($daten['Typ'] === '') $fehler['Typ'] = 'Typ ist erforderlich.';
    } elseif ($daten['kategorie'] === 'objektiv') {
        if ($daten['Brennweite'] === '') $fehler['Brennweite'] = 'Brennweite ist erforderlich.';
        if ($daten['Lichtstaerke'] === '') $fehler['Lichtstaerke'] = 'Lichtstärke ist erforderlich.';
    } elseif ($daten['Art'] === '') {
        $fehler['Art'] = 'Art ist erforderlich (z. B. Stativ).';
    }

    if (!$fehler && $neuesBild !== null) {
        if (move_uploaded_file($upload['tmp_name'], __DIR__ . '/' . $neuesBild)) {
            $daten['Bild'] = $neuesBild;
        } else {
            $fehler['bildDatei'] = 'Das Bild konnte nicht gespeichert werden.';
        }
    }

         
    if (!$fehler) {
        $werte = [
            'name' => $daten['Name'], 'beschreibung' => $daten['Beschreibung'] === '' ? null : $daten['Beschreibung'],
            'preis' => round((float)$preis, 2), 'lager' => (int)$daten['Lagerbestand'],
            'bild' => $daten['Bild'] === '' ? null : $daten['Bild'], 'sortiment' => $daten['imSortiment'], 'marke' => (int)$daten['MarkenNr'],
        ];
        // Transaktion: Produkt und Kategorie-Eintrag werden zusammen gespeichert (alles oder nichts)
        $pdo = db();
        try {
            $pdo->beginTransaction();
            if ($istNeu) {
                query('INSERT INTO produkte (Name, Beschreibung, Preis, Lagerbestand, Bild, imSortiment, MarkenNr)
                       VALUES (:name, :beschreibung, :preis, :lager, :bild, :sortiment, :marke)', $werte);
                $id = (int)$pdo->lastInsertId();   // neue ProduktNr (AUTO_INCREMENT)
                if ($daten['kategorie'] === 'kamera') {
                    query('INSERT INTO kameras (ProduktNr, Sensorformat, Typ) VALUES (:id, :s, :t)', ['id' => $id, 's' => $daten['Sensorformat'], 't' => $daten['Typ']]);
                } elseif ($daten['kategorie'] === 'objektiv') {
                    query('INSERT INTO objektive (ProduktNr, Brennweite, Lichtstaerke) VALUES (:id, :b, :l)', ['id' => $id, 'b' => $daten['Brennweite'], 'l' => $daten['Lichtstaerke']]);
                } else {
                    query('INSERT INTO zubehoer (ProduktNr, Art) VALUES (:id, :a)', ['id' => $id, 'a' => $daten['Art']]);
                }
            } else {
                query('UPDATE produkte SET Name = :name, Beschreibung = :beschreibung, Preis = :preis, Lagerbestand = :lager,
                              Bild = :bild, imSortiment = :sortiment, MarkenNr = :marke
                        WHERE ProduktNr = :id', $werte + ['id' => $id]);
                if ($daten['kategorie'] === 'kamera') {
                    query('UPDATE kameras SET Sensorformat = :s, Typ = :t WHERE ProduktNr = :id', ['id' => $id, 's' => $daten['Sensorformat'], 't' => $daten['Typ']]);
                } elseif ($daten['kategorie'] === 'objektiv') {
                    query('UPDATE objektive SET Brennweite = :b, Lichtstaerke = :l WHERE ProduktNr = :id', ['id' => $id, 'b' => $daten['Brennweite'], 'l' => $daten['Lichtstaerke']]);
                } else {
                    query('UPDATE zubehoer SET Art = :a WHERE ProduktNr = :id', ['id' => $id, 'a' => $daten['Art']]);
                }
            }
            $pdo->commit();
            flash($istNeu ? 'Produkt wurde erfasst.' : 'Änderungen wurden gespeichert.');
            redirect('index.php');
        } catch (PDOException $e) {
            $pdo->rollBack();
            $fehler['allgemein'] = 'Speichern fehlgeschlagen.' . (!empty(config()['debug']) ? ' ' . $e->getMessage() : '');
        }
    }
}


$marken = query('SELECT * FROM marken')->fetchAll();

/** Ein Eingabefeld mit Label und Fehlermeldung ausgeben. */
function feld(string $name, string $label, array $daten, array $fehler, string $typ = 'text', string $extra = ''): void
{
    $id = 'f_' . $name;
    echo '<div class="field' . (isset($fehler[$name]) ? ' has-error' : '') . '">';
    echo '<label for="' . $id . '">' . e($label) . '</label>';
    echo '<input id="' . $id . '" type="' . $typ . '" name="' . e($name) . '" value="' . e($daten[$name]) . '" ' . $extra . '>';
    if (isset($fehler[$name])) echo '<p class="error">' . e($fehler[$name]) . '</p>';
    echo '</div>';
}

layout_start($istNeu ? 'Neues Produkt' : 'Produkt bearbeiten', $istNeu ? 'produkt_bearbeiten.php' : '');
?>
<p><a href="index.php">← Zurück zur Liste</a></p>
<h1><?= $istNeu ? 'Neues Produkt erfassen' : 'Produkt #' . e($id) . ' bearbeiten' ?></h1>
<?php if (isset($fehler['allgemein'])): ?><p class="flash flash-error"><?= e($fehler['allgemein']) ?></p><?php endif; ?>
<?php if ($fehler && !isset($fehler['allgemein'])): ?><p class="flash flash-error">Bitte die markierten Felder korrigieren.</p><?php endif; ?>

<form method="post" class="form" enctype="multipart/form-data" novalidate>
  <?= csrf_field() ?>
  <?php if (!$istNeu): ?><input type="hidden" name="id" value="<?= e($id) ?>"><?php endif; ?>

  <fieldset>
    <legend>Allgemein</legend>
    <?php feld('Name', 'Name *', $daten, $fehler, 'text', 'required maxlength="120"'); ?>
    <div class="field<?= isset($fehler['MarkenNr']) ? ' has-error' : '' ?>">
      <label for="f_MarkenNr">Marke *</label>
      <select id="f_MarkenNr" name="MarkenNr" required>
        <option value="">– wählen –</option>
        <?php foreach ($marken as $m): ?>
          <option value="<?= e($m['MarkenNr']) ?>"<?= (string)$daten['MarkenNr'] === (string)$m['MarkenNr'] ? ' selected' : '' ?>><?= e($m['Name']) ?></option>
        <?php endforeach; ?>
      </select>
      <?php if (isset($fehler['MarkenNr'])): ?><p class="error"><?= e($fehler['MarkenNr']) ?></p><?php endif; ?>
    </div>
    <?php feld('Preis', 'Preis in CHF *', $daten, $fehler, 'text', 'required inputmode="decimal"'); ?>
    <?php feld('Lagerbestand', 'Lagerbestand *', $daten, $fehler, 'number', 'required min="0" step="1"'); ?>
    <div class="field<?= isset($fehler['bildDatei']) || isset($fehler['Bild']) ? ' has-error' : '' ?>">
      <label for="f_bildDatei">Bild (JPG, PNG oder WebP)</label>
      <?php if ($daten['Bild'] !== ''): ?>
        <img class="vorschau" src="<?= e(produkt_bild($daten['Bild'])) ?>" alt="Aktuelles Bild" width="120" height="120">
      <?php endif; ?>
      <input id="f_bildDatei" type="file" name="bildDatei" accept="image/jpeg,image/png,image/webp">
      <input type="hidden" name="Bild" value="<?= e($daten['Bild']) ?>">
      <?php if ($daten['Bild'] !== ''): ?><p class="muted">Ohne neue Datei bleibt das aktuelle Bild.</p><?php endif; ?>
      <?php if (isset($fehler['bildDatei'])): ?><p class="error"><?= e($fehler['bildDatei']) ?></p><?php endif; ?>
      <?php if (isset($fehler['Bild'])): ?><p class="error"><?= e($fehler['Bild']) ?></p><?php endif; ?>
    </div>
    <div class="field">
      <label for="f_Beschreibung">Beschreibung</label>
      <textarea id="f_Beschreibung" name="Beschreibung" rows="3"><?= e($daten['Beschreibung']) ?></textarea>
    </div>
    <label class="check"><input type="checkbox" name="imSortiment" value="1"<?= $daten['imSortiment'] ? ' checked' : '' ?>> im Sortiment</label>
  </fieldset>

  <fieldset>
    <legend>Kategorie</legend>
    <?php if ($istNeu): ?>
      <div class="radio-row js-kategorie">
        <?php foreach (['kamera' => 'Kamera', 'objektiv' => 'Objektiv', 'zubehoer' => 'Zubehör'] as $v => $l): ?>
          <label class="check"><input type="radio" name="kategorie" value="<?= e($v) ?>"<?= $daten['kategorie'] === $v ? ' checked' : '' ?>> <?= e($l) ?></label>
        <?php endforeach; ?>
      </div>
    <?php else: ?>
      <p class="muted">Kategorie: <strong><?= e(['kamera' => 'Kamera', 'objektiv' => 'Objektiv', 'zubehoer' => 'Zubehör'][$daten['kategorie']]) ?></strong> (nicht änderbar)</p>
      <input type="hidden" name="kategorie" value="<?= e($daten['kategorie']) ?>">
    <?php endif; ?>

    <div class="subtyp" data-kategorie="kamera"<?= $daten['kategorie'] === 'kamera' ? '' : ' hidden' ?>>
      <?php feld('Sensorformat', 'Sensorformat *', $daten, $fehler, 'text', 'list="sensorformate"'); ?>
      <?php feld('Typ', 'Typ *', $daten, $fehler, 'text', 'list="kameratypen"'); ?>
    </div>
    <div class="subtyp" data-kategorie="objektiv"<?= $daten['kategorie'] === 'objektiv' ? '' : ' hidden' ?>>
      <?php feld('Brennweite', 'Brennweite * (z. B. 24-70mm)', $daten, $fehler); ?>
      <?php feld('Lichtstaerke', 'Lichtstärke * (z. B. f/2.8)', $daten, $fehler); ?>
    </div>
    <div class="subtyp" data-kategorie="zubehoer"<?= $daten['kategorie'] === 'zubehoer' ? '' : ' hidden' ?>>
      <?php feld('Art', 'Art * (z. B. Stativ, Mikrofon)', $daten, $fehler); ?>
    </div>
    <datalist id="sensorformate"><option value="Vollformat"><option value="APS-C"><option value="Micro Four Thirds"><option value="Mittelformat"></datalist>
    <datalist id="kameratypen"><option value="Systemkamera (DSLM)"><option value="Spiegelreflex (DSLR)"></datalist>
  </fieldset>

  <p class="actions"><button class="btn" type="submit">Speichern</button> <a href="index.php">Abbrechen</a></p>
</form>
<?php layout_end();
