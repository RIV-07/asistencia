<form method="post" class="card fields">
    <?= field() ?>
    <input type="hidden" name="id" value="<?= e($person['id']) ?>">
    <?php personFields($person); ?>
    <label>Elegibilidad<select name="estado"><?php options(['pendiente' => 'Pendiente', 'autorizado' => 'Autorizado', 'bloqueado' => 'Bloqueado'], $person['estado']); ?></select></label>
    <?php if ($pass): ?>
        <label>Acción sobre el pase<select name="pase"><?php options(['' => 'Conservar']+($pass['estado'] === 'activo'?['revocar' => 'Revocar']:['renovar' => 'Renovar pase revocado'])); ?></select></label>
    <?php endif; ?>
    <div class="actions">
        <button>Guardar ficha</button>
    </div>
</form>
<?php if ($person['estado'] === 'autorizado' && ($pass['estado'] ?? 'activo') === 'activo'): ?>
    <section class="card stack qr-card">
        <h2>Pase QR</h2>
        <img class="qr" src="<?= e(url('admin/qr?id=' . $person['id'])) ?>" alt="Código QR del graduando">
        <div>
            <a class="button secondary" href="<?= e(url('admin/qr?id=' . $person['id'] . '&descargar=1')) ?>">Descargar código QR</a>
        </div>
    </section>
<?php endif; ?>
