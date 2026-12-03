<?php
declare(strict_types = 1);

require __DIR__ . '/components.php';

function view(string $template, string $title, array $vars = []): void
{
    extract($vars, EXTR_SKIP);
    $flash = $_SESSION['flash'] ?? '';
    unset($_SESSION['flash']);
    $admin = $template === 'admin';
    $bodyClass = match ($template) {
        'portal' => 'portal-page ceremony-page',
        'pass' => 'ceremony-page pass-page',
        'control' => 'control-page',
        default => '',
    };
    $adminNavigation = [
        'inicio' => 'Inicio',
        'graduandos' => 'Graduandos',
        'historial' => 'Control de ingresos',
        'importacion' => 'Importación Excel',
        'reportes' => 'Reportes',
        'personal' => 'Personal de control',
        'evento' => 'Configuración del evento',
    ];
    ?><!doctype html>
<html lang="es">
    <head>
        <meta charset="utf-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <meta name="csrf-token" content="<?= e(csrf()) ?>">
        <title><?= e($title) ?> · Hannah More · UPeU</title>
        <link rel="stylesheet" href="<?= e(asset('css/main.css')) ?>">
        <?php if ($template === 'control'): ?>
            <script defer src="<?= e(asset('libraries/jsQR.js')) ?>"></script>
        <?php endif; ?>
        <script type="module" src="<?= e(asset('js/main.js')) ?>"></script>
    </head>
    <body data-base="<?= e(url()) ?>" class="<?= e($bodyClass) ?>">
        <header class="top">
            <a class="brand" href="<?= e(url()) ?>" aria-label="Universidad Peruana Unión"><span class="brand-logo">
            <img src="<?= e(asset('img/logo-upeu.svg')) ?>" alt=""></span><span>Universidad Peruana Unión</span></a>
            <?php if ($template === 'control'): ?>
                <h1 class="control-title">Control de asistencia <em>Hannah More 2026</em></h1>
                <form method="post" action="<?= e(url('api/salir')) ?>">
                    <?= field() ?>
                    <button class="quiet">Cerrar panel</button>
                </form>
            <?php endif; ?>
        </header>
        <div class="<?= $admin?'shell':'wrap' ?>">
            <?php if ($admin): ?>
                <aside class="sidebar">
                    <nav aria-label="Administración">
                        <?php foreach ($adminNavigation as $key => $label):
                            $active = $section === $key
                                || ($key === 'graduandos' && $section === 'graduando')
                                || ($key === 'importacion' && $section === 'observacion');
                            $path = $key === 'inicio' ? 'admin' : 'admin/' . $key;
                            ?>
                            <a <?= $active ? 'aria-current="page"' : '' ?> href="<?= e(url($path)) ?>"><?= e($label) ?></a>
                        <?php endforeach; ?>
                        <form method="post" action="<?= e(url('api/salir')) ?>">
                            <?= field() ?>
                            <button class="quiet">Cerrar sesión</button>
                        </form>
                    </nav>
                </aside>
            <?php endif; ?>
            <main>
                <?php if ($flash): ?>
                    <p class="notice" role="status"><?= e($flash) ?></p>
                <?php endif; ?>
                <?php require __DIR__ . '/' . $template . '.php'; ?>
            </main>
        </div>
        <?php if ($template === 'portal'): ?>
            <footer class="institutional-footer">
                Universidad Peruana Unión · Campus Tarapoto
            </footer>
        <?php endif; ?>
    </body>
</html>
<?php
}
