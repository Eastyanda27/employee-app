<?php
/**
 * Layout utama.
 * @var string $view   nama file di Views/pages
 * @var string $title  judul halaman
 * @var string $active menu yang aktif
 * @var array<string, string> $menu
 */
$e = static fn (string $text): string => htmlspecialchars($text, ENT_QUOTES, 'UTF-8');
$pageScript = '/js/pages/' . $view . '.js';
?>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title><?= $e($title) ?> - Employee App</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css">
    <link rel="stylesheet" href="/css/app.css">
</head>
<body>
<nav class="navbar navbar-dark bg-dark px-3">
    <button class="navbar-toggler d-md-none" type="button" data-bs-toggle="collapse" data-bs-target="#sidebar">
        <span class="navbar-toggler-icon"></span>
    </button>
    <a class="navbar-brand" href="/">Employee App</a>
    <div class="d-flex align-items-center gap-3">
        <div id="loading" class="spinner-border spinner-border-sm text-light d-none" role="status">
            <span class="visually-hidden">Memuat...</span>
        </div>
        <a class="link-light small" href="/docs" target="_blank">API Docs</a>
    </div>
</nav>

<div class="container-fluid">
    <div class="row">
        <aside id="sidebar" class="col-md-3 col-lg-2 bg-light border-end collapse d-md-block sidebar">
            <div class="list-group list-group-flush py-2">
                <a href="/" class="list-group-item list-group-item-action <?= $active === '' && $view === 'dashboard' ? 'active' : '' ?>">Dashboard</a>
                <?php foreach ($menu as $url => $label): ?>
                    <a href="/<?= $e($url) ?>" class="list-group-item list-group-item-action <?= $active === $url ? 'active' : '' ?>">
                        <?= $e($label) ?>
                    </a>
                <?php endforeach; ?>
            </div>
        </aside>

        <main class="col-md-9 col-lg-10 p-4">
            <h1 class="h4 mb-4"><?= $e($title) ?></h1>
            <?php require __DIR__ . '/pages/' . $view . '.php'; ?>
        </main>
    </div>
</div>

<!-- notifikasi -->
<div id="toast-area" class="toast-container position-fixed top-0 end-0 p-3"></div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script src="/js/ui.js"></script>
<script src="/js/api.js"></script>
<script src="/js/crud.js"></script>
<?php if (is_file(BASE_PATH . '/public' . $pageScript)): ?>
    <script src="<?= $e($pageScript) ?>"></script>
<?php endif; ?>
</body>
</html>