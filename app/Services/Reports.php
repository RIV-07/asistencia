<?php
declare(strict_types = 1);
use PhpOffice\PhpSpreadsheet\Spreadsheet;
use PhpOffice\PhpSpreadsheet\Cell\DataType;
use PhpOffice\PhpSpreadsheet\Writer\Xlsx;
const REPORTS = ['padron' => 'Padrón de graduandos', 'asistentes' => 'Graduandos asistentes', 'pendientes' => 'Graduandos pendientes',
    'invitados' => 'Invitados por graduando', 'escuelas' => 'Resumen por escuela', 'historial' => 'Historial de ingresos', 'evento' => 'Resumen general'];
function graduateRows(array $event, array $filters = [], ?int $offset = null): array {
    $args = [$event['limite_invitados'], $event['limite_invitados'], $event['id']];
    $where = [];
    if (($filters['q'] ?? '') !== '') {
        $where[] = "(codigo_universitario LIKE ? OR nombre LIKE ?)";
        $pattern = '%' . $filters['q'] . '%';
        array_push($args, $pattern, $pattern);
    }
    if (($filters['escuela'] ?? '') !== '') { $where[] = 'escuela_profesional=?'; $args[] = $filters['escuela']; }
    if (in_array($filters['asistencia'] ?? '', ['0', '1'], true)) { $where[] = 'personal=?'; $args[] = $filters['asistencia']; }
    foreach (['invitados', 'disponibles'] as $column) {
        if (in_array($filters[$column] ?? '', ['0', '1', '2', '3', '4'], true)) {
            $where[] = $column . '=?';
            $args[] = $filters[$column];
        }
    }
    $sql = "SELECT * FROM (SELECT g.id,g.codigo_universitario,
        CONCAT_WS(' ',g.nombres,g.apellido_paterno,NULLIF(g.apellido_materno,'')) nombre,
        g.escuela_profesional,g.estado,
        COALESCE(p.estado,'sin emitir') pase,COALESCE(i.personal,0) personal,
        COALESCE(i.invitados,0) invitados,
        IF(g.estado<>'autorizado' OR p.estado='revocado',0,GREATEST(0,LEAST(COALESCE(p.limite_invitados,?),?)-COALESCE(i.invitados,0))) disponibles
        FROM graduandos g LEFT JOIN pases_qr p ON p.graduando_id=g.id AND p.evento_id=?
        LEFT JOIN (SELECT pase_id,SUM(IF(tipo_ingreso='graduando',cantidad,0)) personal,SUM(IF(tipo_ingreso='invitado',cantidad,0)) invitados
            FROM ingresos WHERE estado='confirmado' GROUP BY pase_id) i ON i.pase_id=p.id) detalle";
    if ($where) $sql .= ' WHERE ' . implode(' AND ', $where);
    $sql .= ' ORDER BY nombre,id';
    if ($offset !== null) $sql .= ' LIMIT 26 OFFSET ' . $offset;
    return query($sql, $args)->fetchAll();
}
function history(array $event, ?int $offset = null): array {
    return query("SELECT i.id,g.codigo_universitario AS Código,
        CONCAT_WS(' ',g.nombres,g.apellido_paterno,NULLIF(g.apellido_materno,'')) AS Graduando,
        i.tipo_ingreso AS Tipo,i.cantidad AS Cantidad,DATE(i.fecha_hora) AS Fecha,TIME(i.fecha_hora) AS Hora,
        u.nombres AS Encargado,i.estado AS Estado,i.observaciones AS Motivo
        FROM ingresos i JOIN pases_qr p ON p.id=i.pase_id JOIN graduandos g ON g.id=p.graduando_id
        JOIN usuarios u ON u.id=i.usuario_id WHERE i.evento_id=? ORDER BY i.id DESC"
        . ($offset === null?'':' LIMIT 26 OFFSET ' . $offset), [$event['id']])->fetchAll();
}
function reportData(string $type): array {
    $event = event();
    if ($type === 'evento') {
        $summary = stats($event);
        return [['Indicador', 'Valor'], array_map(fn ($key, $value) => [$key, $value ?? 'Sin configurar'], array_keys($summary), array_values($summary))];
    }
    if ($type === 'historial') {
        return [['Código', 'Graduando', 'Tipo', 'Cantidad', 'Fecha', 'Hora', 'Encargado', 'Estado', 'Motivo'],
            array_map(function($row){unset($row['id']);return array_values($row);}, history($event))];
    }
    $rows = graduateRows($event);
    if ($type === 'escuelas') {
        $schools = [];
        foreach ($rows as $row) {
            $key = $row['escuela_profesional'];
            $schools[$key] ??= [$key, 0, 0, 0, 0];
            $schools[$key][1] += (int)($row['estado'] === 'autorizado');
            $schools[$key][2] += (int)$row['personal'];
            $schools[$key][3] += (int)$row['invitados'];
            $schools[$key][4] += (int)$row['disponibles'];
        }
        ksort($schools, SORT_NATURAL);
        return [['Escuela', 'Autorizados', 'Asistentes', 'Invitados registrados', 'Invitaciones disponibles'], array_values($schools)];
    }
    if ($type === 'asistentes') $rows = array_filter($rows, fn ($r) => (int)$r['personal'] === 1);
    if ($type === 'pendientes') $rows = array_filter($rows, fn ($r) => $r['estado'] === 'autorizado' && !(int)$r['personal']);
    return [['Código', 'Graduando', 'Escuela', 'Elegibilidad', 'Pase', 'Asistencia', 'Invitados registrados', 'Invitaciones disponibles'],
        array_map(function($row){unset($row['id']);return array_values($row);}, $rows)];
}
function exportReport(string $type, string $format): never {
    if (!isset(REPORTS[$type]) || !in_array($format, ['csv', 'xlsx'], true)) throw new Rejection('Reporte inválido.', 404);
    [$headers, $rows] = reportData($type);
    header('Content-Disposition: attachment; filename="' . $type . '.' . $format . '"');
    if ($format === 'csv') {
        header('Content-Type: text/csv; charset=UTF-8');
        $out = fopen('php://output', 'wb');
        fwrite($out, "\xEF\xBB\xBF");
        foreach ([$headers, ...$rows] as $row) {
            $safe = array_map(fn ($value) => preg_match('/\A(?:[\x00-\x20]*[=+@-]|[\t\r\n])/u', (string)$value) ? "'" . $value : $value, $row);
            fputcsv($out, $safe, ',', '"', '');
        }
        fclose($out);
    } else {
        header('Content-Type: application/vnd.openxmlformats-officedocument.spreadsheetml.sheet');
        $book = new Spreadsheet();
        $sheet = $book->getActiveSheet();
        foreach ([$headers, ...$rows] as $i => $row) {
            foreach ($row as $j => $value) {
                $sheet->setCellValueExplicit([$j+1, $i+1], (string)$value, DataType::TYPE_STRING);
            }
        }
        $sheet->freezePane('A2');
        (new Xlsx($book))->save('php://output');
    }
    exit;
}
