<section class="card">
    <?php foreach (REPORTS as $type => $label): ?>
        <div class="list-row">
            <h2><?= e($label) ?></h2>
            <div class="actions">
                <?php foreach (['csv', 'xlsx'] as $format): ?>
                    <a class="button secondary" aria-label="<?= e($label . ' en ' . strtoupper($format)) ?>" href="<?= e(url('admin/exportar?tipo=' . $type . '&formato=' . $format)) ?>"><?= e(strtoupper($format)) ?></a>
                <?php endforeach; ?>
            </div>
        </div>
    <?php endforeach; ?>
</section>
