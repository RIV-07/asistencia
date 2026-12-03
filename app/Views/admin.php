<header class="heading">
    <div>
        <p class="eyebrow"><?= e($event['nombre']) ?></p>
        <h1><?= e($title) ?></h1>
    </div>
    <span class="badge"><?= e($user['nombres']) ?></span>
</header>
<?php
$sections = ['inicio', 'evento', 'graduandos', 'graduando', 'historial', 'importacion', 'observacion', 'reportes', 'personal'];
if (in_array($section, $sections, true)) {
require __DIR__ . '/admin/' . $section . '.php';
}
