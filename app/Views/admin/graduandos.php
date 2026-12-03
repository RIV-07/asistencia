<?php $guestCounts = ['0' => '0', '1' => '1', '2' => '2', '3' => '3', '4' => '4']; ?>
<form method="get" class="card filters">
    <label>Nombre o código
    <input name="q" value="<?= e($filters['q']) ?>" maxlength="160"></label>
    <label>Escuela<select name="escuela"><?php options(['' => 'Todas']+array_combine($schools, $schools), $filters['escuela']); ?></select></label>
    <label>Asistencia<select name="asistencia"><?php options(['' => 'Todas', '0' => 'Pendiente', '1' => 'Registrado'], $filters['asistencia']); ?></select></label>
    <label>
        Invitados registrados
        <select name="invitados"><?php options(['' => 'Todos'] + $guestCounts, $filters['invitados']); ?></select>
    </label>
    <label>
        Invitaciones disponibles
        <select name="disponibles"><?php options(['' => 'Todas'] + $guestCounts, $filters['disponibles']); ?></select>
    </label>
    <button>Filtrar</button>
</form>
<div class="scroll">
    <table>
        <thead>
            <tr>
                <?php foreach (['Código', 'Graduando', 'Escuela', 'Elegibilidad', 'Pase', 'Asistencia', 'Invitados', 'Disponibles', 'Acciones'] as $label): ?>
                    <th scope="col"><?= e($label) ?></th>
                <?php endforeach; ?>
            </tr>
        </thead>
        <tbody>
            <?php foreach (array_slice($rows, 0, 25) as $row): ?>
                <tr>
                    <?php foreach (['codigo_universitario', 'nombre', 'escuela_profesional', 'estado', 'pase'] as $key): ?>
                        <td><?= e($row[$key]) ?></td>
                    <?php endforeach; ?>
                    <td><?= $row['personal']?'Registrado':'Pendiente' ?></td>
                    <td><?= e($row['invitados']) ?></td>
                    <td><?= e($row['disponibles']) ?></td>
                    <td><a href="<?= e(url('admin/graduando?id=' . $row['id'])) ?>">Ver ficha</a></td>
                </tr>
            <?php endforeach; ?>
            <?php if (!$rows): ?>
                <tr>
                    <td colspan="9">Sin registros para estos filtros.</td>
                </tr>
            <?php endif; ?>
        </tbody>
    </table>
</div>
<?php pages('admin/graduandos', $page, $rows, $filters); ?>
