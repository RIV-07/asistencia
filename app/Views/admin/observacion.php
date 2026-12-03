<section class="card stack">
    <p><?= e($observation['hoja']) ?> · fila <?= e($observation['fila']) ?></p>
    <p><?= e(implode(' ', json_decode($observation['motivos'], true))) ?></p>
    <form method="post" class="fields">
        <?= field() ?>
        <input type="hidden" name="id" value="<?= e($observation['id']) ?>">
        <?php personFields(json_decode($observation['datos'], true)); ?>
        <label>Motivo de revisión
        <input name="motivo" required maxlength="500"></label>
        <div class="actions">
            <button name="accion" value="corregir">Guardar como pendiente</button>
            <button class="secondary" name="accion" value="descartar" formnovalidate>Descartar fila</button>
        </div>
    </form>
</section>
