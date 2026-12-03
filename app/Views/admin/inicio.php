<div id="stats" class="stats">
    <?php foreach ($stats as $key => $value): ?>
        <article class="card stat">
            <h2><?= e($key) ?></h2>
            <strong data-stat="<?= e($key) ?>"><?= e($value === null?'Sin configurar':($key === 'Porcentaje de capacidad'?$value . ' %':$value)) ?></strong>
        </article>
    <?php endforeach; ?>
</div>
<section class="card capacity">
    <h2>Ingresos acumulados</h2>
    <progress id="capacity" max="100" value="<?= e($stats['Porcentaje de capacidad'] ?? 0) ?>" aria-label="Porcentaje del aforo correspondiente a ingresos confirmados"></progress>
    <p id="stats-status" aria-live="polite"></p>
</section>
<section class="card stack">
    <h2>Avance de ingresos</h2>
    <?php foreach (['Graduandos', 'Invitados'] as $group): ?>
        <label><?= e($group) ?>
        <progress data-progress="<?= e($group) ?>"
        max="<?= max(1, $stats[$group . ' autorizados'], $stats[$group . ' registrados']) ?>" value="<?= e($stats[$group . ' registrados']) ?>"></progress>
        </label>
    <?php endforeach; ?>
</section>
