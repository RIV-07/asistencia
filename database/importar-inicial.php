<?php
declare(strict_types = 1);
if (PHP_SAPI !== 'cli') exit(1);
require __DIR__ . '/../config/bootstrap.php';
require ROOT . '/app/Services/Excel.php';

try {
    $argument = $argv[1] ?? '';
    $directory = realpath(ROOT . '/storage/imports');
    $source = realpath($argument);
    if (!$directory || !$source || dirname($source) !== $directory || strtolower(pathinfo($source, PATHINFO_EXTENSION)) !== 'xlsx') {
        throw new Rejection('Indica la ruta de un XLSX situado en storage/imports.');
    }
    $name = hash_file('sha256', $source);
    if ($name === false) throw new Rejection('No se pudo leer el archivo privado.');
    $target = $directory . DIRECTORY_SEPARATOR . $name . '.xlsx';
    if ($source !== $target && !is_file($target)) {
        inspectExcel($source);
        if (!copy($source, $target)) throw new Rejection('No se pudo conservar el XLSX privado.');
    }
    if (hash_file('sha256', $target) !== $name) throw new Rejection('La huella de la copia privada no coincide.');
    [$imported, $observed, $already, $created] = confirmImport($name, null, true);
    $generated = transaction(fn () => issueMissingPasses(event(true)));
    $totals = one("SELECT (SELECT COUNT(*) FROM graduandos WHERE estado='autorizado') autorizados,
        (SELECT COUNT(*) FROM pases_qr p JOIN graduandos g ON g.id=p.graduando_id WHERE p.evento_id=1 AND p.estado='activo' AND g.estado='autorizado') pases_activos");
    echo json_encode(['registros' => $imported+$observed, 'importados' => $imported, 'observados' => $observed,
        'nuevos_en_esta_ejecucion' => $created, 'ya_importado' => $already, 'autorizados' => (int)$totals['autorizados'], 'pases_generados' => $generated,
        'pases_activos' => (int)$totals['pases_activos']], JSON_PRETTY_PRINT|JSON_UNESCAPED_UNICODE|JSON_THROW_ON_ERROR), PHP_EOL;
} catch (Rejection $error) {
    fwrite(STDERR, $error->getMessage() . PHP_EOL);
    exit(1);
} catch (Throwable) {
    fwrite(STDERR, "No se pudo completar la importación inicial. Verifica el esquema, la conexión y los permisos.\n");
    exit(1);
}
