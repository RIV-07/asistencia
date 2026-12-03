<form method="post" enctype="multipart/form-data" class="card filters">
    <?= field() ?>
    <label>Archivo XLSX
    <input type="file" name="archivo" accept=".xlsx" required></label>
    <button>Ver vista previa</button>
</form>
<?php if ($preview):
    $valid = count(array_filter($preview['filas'], fn ($row) => !$row['motivos']));
    ?>
    <section class="card stack">
        <h2>Vista previa</h2>
        <p><?= count($preview['filas']) ?> registros · <?= $valid ?> válidos · <?= count($preview['filas'])-$valid ?> observados</p>
        <?php
        $sheetRows = array_map(function (array $sheet): array {
            $sheet['encabezado'] = $sheet['encabezado'] ?: 'Sin encabezado reconocido';
            return $sheet;
        }, $preview['hojas']);
        table(['Hoja', 'Filas', 'Columnas', 'Rangos combinados', 'Fila de encabezado'], $sheetRows);

        $previewRows = array_map(function (array $row): array {
            $person = $row['datos'];
            return [
                $row['hoja'],
                $row['fila'],
                $person['codigo_universitario'],
                $person['nombres'] . ' ' . $person['apellido_paterno'] . ' ' . $person['apellido_materno'],
                $person['escuela_profesional'],
                implode(' ', $row['motivos']) ?: 'Válido',
            ];
        }, array_slice($preview['filas'], 0, 100));
        table(['Hoja', 'Fila', 'Código', 'Graduando', 'Escuela', 'Observaciones'], $previewRows);
        ?>
        <?php if (count($preview['filas'])>100): ?>
            <p>La vista previa muestra las primeras 100 filas. La confirmación procesa el padrón completo.</p>
        <?php endif; ?>
        <form method="post">
            <?= field() ?>
            <input type="hidden" name="accion" value="confirmar">
            <button>Confirmar importación</button>
        </form>
    </section>
<?php endif; ?>
<section class="card stack">
    <h2>Registros observados pendientes</h2>
    <?php if (!$observations): ?>
        <p>Sin observaciones pendientes.</p>
    <?php endif; ?>
    <?php foreach (array_slice($observations, 0, 25) as $row): ?>
        <div class="list-row">
            <div>
                <strong><?= e($row['hoja']) ?> · fila <?= e($row['fila']) ?></strong>
                <p><?= e(implode(' ', json_decode($row['motivos'], true))) ?></p>
            </div>
            <a href="<?= e(url('admin/observacion?id=' . $row['id'])) ?>">Revisar</a>
        </div>
    <?php endforeach; ?>
    <?php pages('admin/importacion', $page, $observations); ?>
</section>
