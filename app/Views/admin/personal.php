<details class="card" open>
    <summary>Crear cuenta de control</summary>
    <?php staffForm(['id' => 0, 'nombres' => '', 'usuario' => '', 'estado' => 'activo']); ?>
</details>
<?php foreach ($accounts as $account): ?>
    <details class="card">
        <summary><?= e($account['nombres'] . ' · ' . $account['estado']) ?></summary>
        <?php staffForm($account); ?>
    </details>
<?php endforeach; ?>
<?php function staffForm(array $account): void { ?>
<form method="post" class="fields">
    <?= field() ?>
    <input type="hidden" name="id" value="<?= e($account['id']) ?>">
    <label>Nombres
    <input name="nombres" required maxlength="160" value="<?= e($account['nombres']) ?>"></label>
    <label>Usuario
    <input name="usuario" required pattern="[A-Za-z0-9_.\-]{3,64}" value="<?= e($account['usuario']) ?>"></label>
    <label><?= $account['id']?'Nueva contraseña (opcional)':'Contraseña' ?>
    <input name="password" type="password" minlength="12" maxlength="72" autocomplete="new-password" <?= $account['id']?'':'required' ?>></label>
    <label>Estado<select name="estado"><?php options(['activo' => 'Activo', 'inactivo' => 'Inactivo'], $account['estado']); ?></select></label>
    <div class="actions">
        <button>Guardar cuenta</button>
    </div>
</form>
<?php } ?>
