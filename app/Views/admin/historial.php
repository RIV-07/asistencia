<div class="scroll">
    <table>
        <thead>
            <tr>
                <?php foreach (['Código', 'Graduando', 'Tipo', 'Cantidad', 'Fecha', 'Hora', 'Encargado', 'Estado', 'Motivo', 'Corrección'] as $label): ?>
                    <th scope="col"><?= e($label) ?></th>
                <?php endforeach; ?>
            </tr>
        </thead>
        <tbody>
            <?php foreach (array_slice($rows, 0, 25) as $row): ?>
                <tr>
                    <?php foreach (array_slice($row, 1) as $value): ?>
                        <td><?= e($value) ?></td>
                    <?php endforeach; ?>
                    <td>
                    <?php if ($row['Estado'] === 'confirmado'): ?>
                        <details>
                            <summary>Corregir</summary>
                            <form method="post" class="stack correction">
                                <?= field() ?>
                                <input type="hidden" name="id" value="<?= e($row['id']) ?>">
                                <label>Motivo
                                <input name="motivo" required maxlength="500"></label>
                                <button class="danger">Anular ingreso</button>
                            </form>
                        </details>
                    <?php endif; ?>
                    </td>
                </tr>
            <?php endforeach; ?>
            <?php if (!$rows): ?>
                <tr>
                    <td colspan="10">Sin ingresos registrados.</td>
                </tr>
            <?php endif; ?>
        </tbody>
    </table>
</div>
<?php pages('admin/historial', $page, $rows); ?>
