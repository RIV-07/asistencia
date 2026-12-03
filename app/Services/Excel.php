<?php
declare(strict_types = 1);
use PhpOffice\PhpSpreadsheet\Cell\Coordinate;
use PhpOffice\PhpSpreadsheet\Reader\Xlsx;
const FIELDS = [
    'codigo_universitario' => 'Código universitario', 'nombres' => 'Nombres',
    'apellido_paterno' => 'Apellido paterno', 'apellido_materno' => 'Apellido materno', 'escuela_profesional' => 'Escuela profesional',
];
function headerKey(string $value): string {
    $value = strtr(mb_strtolower($value, 'UTF-8'), ['á' => 'a', 'é' => 'e', 'í' => 'i', 'ó' => 'o', 'ú' => 'u', 'ü' => 'u', 'ñ' => 'n']);
    return trim((string)preg_replace('/[^a-z0-9]+/', ' ', $value));
}
function validatePerson(array $p): array {
    $issues = [];
    foreach (['nombres' => 160, 'apellido_paterno' => 100, 'apellido_materno' => 100, 'escuela_profesional' => 160] as $key => $max) {
        if (($key !== 'apellido_materno' && trim($p[$key]) === '') || mb_strlen($p[$key]) > $max || preg_match('/[\x00-\x1F\x7F]/u', $p[$key])) {
            $issues[] = FIELDS[$key] . ' incompleto o inválido.';
        }
    }
    if (!preg_match('/\A[A-Za-z0-9]{1,32}\z/', $p['codigo_universitario'])) $issues[] = 'Código universitario inválido.';
    return $issues;
}
function inspectExcel(string $path): array {
    if (!is_file($path) || filesize($path) > 5 * 1024 * 1024) throw new Rejection('El XLSX debe pesar como máximo 5 MB.');
    $zip = new ZipArchive();
    if ($zip->open($path, ZipArchive::RDONLY) !== true) throw new Rejection('El archivo no es un XLSX válido.');
    try {
        $size = 0;
        for ($i = 0; $i < $zip->numFiles; $i++) $size += $zip->statIndex($i)['size'];
        if ($size > 20 * 1024 * 1024 || $zip->numFiles > 300 || $zip->locateName('xl/workbook.xml') === false) {
            throw new Rejection('El archivo supera los límites de lectura o no es XLSX.');
        }
    } finally { $zip->close(); }
    $reader = new Xlsx();
    try {
        $info = $reader->listWorksheetInfo($path);
        if (count($info) > 20) throw new Rejection('El archivo admite hasta 20 hojas.');
        foreach ($info as $sheet) {
            if ($sheet['totalRows'] > 5000 || $sheet['totalColumns'] > 80) throw new Rejection('Una hoja supera el límite de 5000 filas o 80 columnas.');
        }
        $book = $reader->load($path);
    } catch (\PhpOffice\PhpSpreadsheet\Reader\Exception) {
        throw new Rejection('No se pudo leer el libro XLSX.');
    }
    $aliases = [
        'codigo_universitario' => ['codigo universitario', 'codigo estudiante', 'codigo', 'cod', 'cod estudiante'],
        'nombres' => ['nombres', 'nombre'],
        'apellido_paterno' => ['apellido paterno', 'ap paterno', 'paterno'],
        'apellido_materno' => ['apellido materno', 'ap materno', 'materno'],
        'escuela_profesional' => ['escuela profesional', 'escuela', 'programa de estudios', 'programa', 'carrera'],
    ];
    $rows = []; $sheets = [];
    try {
        foreach ($book->getWorksheetIterator() as $sheet) {
            $map = []; $start = 0;
            $last = $sheet->getHighestDataRow();
            $cols = Coordinate::columnIndexFromString($sheet->getHighestDataColumn());
            for ($r = 1; $r <= $last; $r++) {
                $candidate = [];
                $groupedName = null;
                for ($c = 1; $c <= $cols; $c++) {
                    $value = $sheet->getCell([$c, $r])->getValue();
                    if (!is_scalar($value)) continue;
                    $key = headerKey((string)$value);
                    if ($key === 'apellidos y nombres') $groupedName = $c;
                    foreach ($aliases as $name => $variants) {
                        if (in_array($key, $variants, true)) $candidate[$name] = $c;
                    }
                }
                if ($groupedName !== null && count($candidate) === 2 &&
                    isset($candidate['escuela_profesional'], $candidate['codigo_universitario']) &&
                    $candidate['codigo_universitario'] === $groupedName+3) {
                    $first = Coordinate::stringFromColumnIndex($groupedName) . $r;
                    $lastName = Coordinate::stringFromColumnIndex($groupedName+2) . $r;
                    if (in_array($first . ':' . $lastName, $sheet->getMergeCells(), true)) {
                        $candidate += ['apellido_paterno' => $groupedName, 'apellido_materno' => $groupedName+1, 'nombres' => $groupedName+2];
                    }
                }
                if (count($candidate) === count(FIELDS)) { $map = $candidate; $start = $r; break; }
            }
            $sheets[] = ['nombre' => $sheet->getTitle(), 'filas' => $last, 'columnas' => $cols, 'combinadas' => count($sheet->getMergeCells()), 'encabezado' => $start];
            if (!$start) continue;
            $school = [];
            foreach ($sheet->getMergeCells() as $range) {
                [[$c1, $r1], [$c2, $r2]] = Coordinate::rangeBoundaries($range);
                if ($map['escuela_profesional'] < $c1 || $map['escuela_profesional'] > $c2 || $r1 <= $start) continue;
                for ($r = $r1; $r <= min($last, $r2); $r++) $school[$r] = [$c1, $r1];
            }
            for ($r = $start+1; $r <= $last; $r++) {
                $person = []; $issues = [];
                foreach ($map as $key => $col) {
                    $cell = $sheet->getCell([$col, $r]);
                    if ($cell->isFormula()) {
                        $issues[] = FIELDS[$key] . ' contiene una fórmula.';
                        $person[$key] = (string)$cell->getValue();
                    } else {
                        $person[$key] = trim($cell->getFormattedValue());
                    }
                }
                if (implode('', $person) === '') continue;
                if (isset($school[$r]) && $person['escuela_profesional'] === '') {
                    $anchor = $sheet->getCell($school[$r]);
                    if ($anchor->isFormula()) $issues[] = 'La escuela combinada contiene una fórmula.';
                    else $person['escuela_profesional'] = trim($anchor->getFormattedValue());
                }
                $validation = array_merge($issues, validatePerson($person));
                $rows[] = ['hoja' => $sheet->getTitle(), 'fila' => $r, 'datos' => $person, 'motivos' => $validation, 'validacion' => $validation];
            }
        }
    } finally { $book->disconnectWorksheets(); }
    if (!$rows) throw new Rejection('No se encontraron filas con los cinco campos requeridos.');
    if (count($rows)>10000) throw new Rejection('El archivo supera 10 000 registros.');
    $rows = classifyRows($rows);
    return ['filas' => $rows, 'hojas' => $sheets];
}
function classifyRows(array $rows): array {
    $counts = [];
    foreach ($rows as $row) {
        $code = strtoupper($row['datos']['codigo_universitario']);
        if ($code !== '') $counts[$code] = ($counts[$code] ?? 0)+1;
    }
    $known = [];
    foreach (query('SELECT ' . implode(',', array_keys(FIELDS)) . ' FROM graduandos')->fetchAll() as $person) {
        $known[strtoupper($person['codigo_universitario'])] = $person;
    }
    foreach ($rows as &$row) {
        $code = strtoupper($row['datos']['codigo_universitario']);
        if (($counts[$code] ?? 0)>1) $row['motivos'][] = 'Código universitario duplicado en el libro.';
        $row['existente'] = false;
        if (isset($known[$code])) {
            $row['existente'] = $known[$code] == $row['datos'];
            if (!$row['existente']) $row['motivos'][] = 'El código existe con otros datos. Requiere revisión.';
        }
        $row['motivos'] = array_values(array_unique($row['motivos']));
    }
    return $rows;
}
function createPerson(array $p): int {
    query('INSERT INTO graduandos (codigo_universitario,nombres,apellido_paterno,apellido_materno,escuela_profesional)
        VALUES (?,?,?,?,?)', array_map(fn ($key) => $p[$key], array_keys(FIELDS)));
    return (int)db()->lastInsertId();
}
function confirmImport(string $filename, ?int $actor, bool $initial = false): array {
    if (!preg_match('/\A[a-f0-9]{64}\z/', $filename)) throw new Rejection('Archivo privado inválido.');
    $path = ROOT . '/storage/imports/' . $filename . '.xlsx';
    if (!is_file($path)) throw new Rejection('El archivo privado no existe.');
    $rawHash = hash_file('sha256', $path);
    $hash = hash('sha256', 'solo-codigo:' . $rawHash);
    $data = inspectExcel($path);
    return transaction(function () use ($filename, $hash, $rawHash, $data, $actor, $initial) {
        event(true);
        $existing = one('SELECT id FROM importaciones WHERE huella=?', [$hash]);
        if ($existing) {
            if (!$initial) throw new Rejection('Este archivo ya fue importado.', 409);
            $audit = one("SELECT datos_nuevos FROM auditoria WHERE entidad='importaciones' AND entidad_id=? AND accion IN ('importar','importar_inicial') ORDER BY id DESC LIMIT 1", [$existing['id']]);
            $counts = json_decode($audit['datos_nuevos'] ?? 'null', true, 512, JSON_THROW_ON_ERROR);
            if (!isset($counts['validos'], $counts['observados'])) throw new Rejection('La importación existente requiere revisión de auditoría.', 409);
            return [(int)$counts['validos'], (int)$counts['observados'], true, 0];
        }
        $rows = classifyRows(array_map(function(array $row): array {
            $row['motivos'] = $row['validacion'];
            return $row;
        }, $data['filas']));
        query('INSERT INTO importaciones (huella,archivo,usuario_id) VALUES (?,?,?)', [$hash, $filename, $actor]);
        $batch = (int)db()->lastInsertId();
        $valid = 0; $issues = 0; $created = 0;
        foreach ($rows as $row) {
            if (!$row['motivos']) {
                if (!$row['existente']) {
                    createPerson($row['datos']);
                    $created++;
                }
                $valid++;
            } else {
                query('INSERT INTO observaciones_padron (importacion_id,hoja,fila,datos,motivos) VALUES (?,?,?,?,?)', [
                    $batch, $row['hoja'], $row['fila'], json_encode($row['datos'], JSON_THROW_ON_ERROR), json_encode($row['motivos'], JSON_THROW_ON_ERROR),
                ]);
                $issues++;
            }
        }
        $legacy = one('SELECT id FROM importaciones WHERE huella=?', [$rawHash]);
        if ($legacy) {
            query('UPDATE observaciones_padron SET revisado=CURRENT_TIMESTAMP WHERE importacion_id=? AND revisado IS NULL', [$legacy['id']]);
        }
        audit($actor, $initial?'importar_inicial':'importar', 'importaciones', $batch, null, [
            'validos' => $valid, 'observados' => $issues, 'nuevos' => $created, 'lote_anterior' => $legacy['id'] ?? null,
        ]);
        return [$valid, $issues, false, $created];
    });
}
