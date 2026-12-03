<?php
declare(strict_types = 1);
if (PHP_SAPI !== 'cli') exit(1);
require __DIR__ . '/../config/bootstrap.php';
require ROOT . '/app/Services/Excel.php';

try {
    $path = realpath($argv[1] ?? '');
    $directory = realpath(ROOT . '/storage/imports');
    if (!$path || !$directory || dirname($path) !== $directory || strtolower(pathinfo($path, PATHINFO_EXTENSION)) !== 'xlsx') {
        throw new Rejection('Coloca el XLSX en storage/imports e indica su ruta.');
    }
    $result = inspectExcel($path);
    $counts = []; $valid = 0;
    foreach ($result['filas'] as $row) {
        if (!$row['motivos']) $valid++;
        foreach ($row['motivos'] as $reason) $counts[$reason] = ($counts[$reason] ?? 0)+1;
    }
    echo json_encode(['hojas' => $result['hojas'], 'registros' => count($result['filas']), 'validos' => $valid,
        'observados' => count($result['filas'])-$valid, 'motivos' => $counts], JSON_PRETTY_PRINT|JSON_UNESCAPED_UNICODE|JSON_THROW_ON_ERROR), PHP_EOL;
} catch (Rejection $error) {
    fwrite(STDERR, $error->getMessage() . PHP_EOL);
    exit(1);
}