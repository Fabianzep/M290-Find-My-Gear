<?php
/** Gemeinsamer Seitenkopf und -fuss der internen Produktverwaltung. */
function layout_start(string $titel, string $aktiv = ''): void
{
    $nav = [
        'index.php' => 'Produkte',
    ];
    ?>
<!DOCTYPE html>
<html lang="de-CH">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title><?= e($titel) ?> – FindMyGear Verwaltung</title>
  <link rel="icon" href="img/favicon.png" type="image/png">
  <link rel="stylesheet" href="assets/style.css">
  <script src="assets/app.js" defer></script>
</head>
<body>
<header class="site-header">
  <div class="wrap header-inner">
    <a class="brand" href="index.php"><img src="img/logo-white.png" alt="" width="32" height="32"> FindMyGear</a>
    <nav aria-label="Hauptnavigation">
      <?php foreach ($nav as $url => $label): ?>
        <a href="<?= e($url) ?>"<?= $aktiv === $url ? ' aria-current="page"' : '' ?>><?= e($label) ?></a>
      <?php endforeach; ?>
    </nav>
  </div>
</header>
<main class="wrap">
  <?php foreach ($_SESSION['flash'] ?? [] as $f): ?>
    <p class="flash flash-<?= e($f['typ']) ?>" role="status"><?= e($f['text']) ?></p>
  <?php endforeach; unset($_SESSION['flash']); ?>
<?php
}

function layout_end(): void
{
    ?>
</main>
</body>
</html>
<?php
}
