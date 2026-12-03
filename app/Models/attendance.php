<?php
declare(strict_types = 1);
function event(bool $lock = false): array {
    return one('SELECT * FROM eventos WHERE id=1' . ($lock ? ' FOR UPDATE' : ''))
        ?? throw new Rejection('Configura el evento.', 409);
}
function identity(string $code): ?array {
    if (!preg_match('/\A[A-Za-z0-9]{1,32}\z/', $code)) return null;
    return one("SELECT id FROM graduandos WHERE codigo_universitario=? AND estado='autorizado'", [$code]);
}
function demoPass(int $id, array $event): array {
    $person = one("SELECT codigo_universitario,escuela_profesional,
        CONCAT_WS(' ',nombres,apellido_paterno,NULLIF(apellido_materno,'')) nombre
        FROM graduandos WHERE id=? AND estado='pendiente'", [$id]);
    if (!$person) throw new Rejection('La consulta de prueba ha vencido.', 404);
    return $person+[
        'token_seguro' => 'prueba:' . hash_hmac('sha256', $event['id'] . ':' . $id, config('DEMO_QR_KEY')),
        'limite_invitados' => (int)$event['limite_invitados'], 'invitados' => 0,
        'disponibles' => (int)$event['limite_invitados'], 'personal' => 0,
    ];
}
// Call inside a transaction that has locked the event row.
function issueMissingPasses(array $event, ?int $graduate = null): int {
    $args = [$event['id']];
    $sql = "SELECT g.id FROM graduandos g LEFT JOIN pases_qr p ON p.graduando_id=g.id AND p.evento_id=?
        WHERE g.estado='autorizado' AND p.id IS NULL";
    if ($graduate !== null) {
        $sql .= ' AND g.id=?';
        $args[] = $graduate;
    }
    $ids = query($sql . ' ORDER BY g.id', $args)->fetchAll(PDO::FETCH_COLUMN);
    foreach ($ids as $id) {
        query('INSERT INTO pases_qr (graduando_id,evento_id,token_seguro,limite_invitados) VALUES (?,?,?,?)',
            [$id, $event['id'], bin2hex(random_bytes(32)), $event['limite_invitados']]);
    }
    return count($ids);
}
function passFor(int $graduate): array {
    return transaction(function () use ($graduate) {
        $event = event(true);
        $person = one('SELECT estado FROM graduandos WHERE id=? FOR UPDATE', [$graduate]);
        if (($person['estado'] ?? '') !== 'autorizado') {
            throw new Rejection('No se pudo recuperar un pase activo.', 404);
        }
        $pass = one('SELECT id,estado FROM pases_qr WHERE graduando_id=? AND evento_id=?', [$graduate, $event['id']]);
        if (!$pass) {
            issueMissingPasses($event, $graduate);
            $pass = ['id' => (int)db()->lastInsertId(), 'estado' => 'activo'];
        }
        if ($pass['estado'] !== 'activo') throw new Rejection('No se pudo recuperar un pase activo.', 404);
        return passDetails((int)$pass['id'], $event);
    });
}
function passDetails(int $id, array $event): array {
    $pass = one("SELECT p.id,p.token_seguro,p.limite_invitados,p.estado,g.estado AS elegibilidad,
        g.codigo_universitario,g.escuela_profesional,
        CONCAT_WS(' ',g.nombres,g.apellido_paterno,NULLIF(g.apellido_materno,'')) AS nombre
        FROM pases_qr p JOIN graduandos g ON g.id=p.graduando_id WHERE p.id=? AND p.evento_id=?", [$id, $event['id']]);
    if (!$pass) throw new Rejection('Pase inválido o de otro evento.', 404);
    $totals = one("SELECT COALESCE(SUM(IF(tipo_ingreso='graduando',cantidad,0)),0) personal,
        COALESCE(SUM(IF(tipo_ingreso='invitado',cantidad,0)),0) invitados
        FROM ingresos WHERE pase_id=? AND estado='confirmado'", [$id]);
    $pass['limite_invitados'] = min((int)$pass['limite_invitados'], (int)$event['limite_invitados']);
    $pass['personal'] = (int)$totals['personal'];
    $pass['invitados'] = (int)$totals['invitados'];
    $pass['disponibles'] = max(0, $pass['limite_invitados'] - $pass['invitados']);
    return $pass;
}
function publicDetails(array $pass): array {
    unset($pass['token_seguro'], $pass['elegibilidad']);
    return $pass;
}
function searchGraduates(string $term): array {
    if (!mb_check_encoding($term, 'UTF-8') || mb_strlen($term)>80) throw new Rejection('Búsqueda inválida.');
    if (mb_strlen($term)<2) return [];
    $terms = preg_split('/\s+/u', $term, -1, PREG_SPLIT_NO_EMPTY);
    $conditions = [];
    $args = [];
    foreach ($terms as $word) {
        $conditions[] = "CONCAT_WS(' ',g.nombres,g.apellido_paterno,g.apellido_materno,g.codigo_universitario) LIKE ? ESCAPE '!'";
        $args[] = '%' . strtr($word, ['!' => '!!', '%' => '!%', '_' => '!_']) . '%';
    }
    if (!$conditions) return [];
    return query("SELECT g.codigo_universitario,g.escuela_profesional,
        CONCAT_WS(' ',g.nombres,g.apellido_paterno,NULLIF(g.apellido_materno,'')) AS nombre
        FROM graduandos g WHERE " . implode(' AND ', $conditions)
        . ' ORDER BY g.apellido_paterno,g.apellido_materno,g.nombres,g.id LIMIT 20', $args)->fetchAll();
}
function lookupPass(string $value, bool $manual): array {
    $event = event();
    if ($manual) {
        $person = one("SELECT id,codigo_universitario,escuela_profesional,estado,
            CONCAT_WS(' ',nombres,apellido_paterno,NULLIF(apellido_materno,'')) nombre
            FROM graduandos WHERE codigo_universitario=?", [$value]);
        if (!$person) throw new Rejection('Graduando no encontrado.', 404);
        $pass = one('SELECT id FROM pases_qr WHERE graduando_id=? AND evento_id=?', [$person['id'], $event['id']]);
        if (!$pass && $person['estado'] !== 'autorizado') {
            return $person+['personal' => 0, 'invitados' => 0, 'disponibles' => 0, 'limite_invitados' => 0];
        }
        $detail = $pass?passDetails((int)$pass['id'], $event):passFor((int)$person['id']);
        if ($detail['estado'] === 'activo') {
            $detail['estado'] = $person['estado'] !== 'autorizado'?$person['estado']:($event['estado'] === 'activo'?'activo':'cerrado');
        }
        return publicDetails($detail);
    }
    $row = preg_match('/\A[a-f0-9]{64}\z/', $value)
        ? one('SELECT id FROM pases_qr WHERE evento_id=? AND token_seguro=?', [$event['id'], $value]) : null;
    if (!$row || $event['estado'] !== 'activo') throw new Rejection('Pase inválido o inactivo.', 404);
    $pass = passDetails((int)$row['id'], $event);
    if ($pass['estado'] !== 'activo' || $pass['elegibilidad'] !== 'autorizado') throw new Rejection('Pase inválido o inactivo.', 404);
    return publicDetails($pass);
}
function stats(array $event): array {
    $counts = one("SELECT COALESCE(SUM(cantidad),0) total,
        COALESCE(SUM(IF(tipo_ingreso='graduando',cantidad,0)),0) graduandos,
        COALESCE(SUM(IF(tipo_ingreso='invitado',cantidad,0)),0) invitados
        FROM ingresos WHERE evento_id=? AND estado='confirmado'", [$event['id']]);
    $eligible = one("SELECT COUNT(*) autorizados,COALESCE(SUM(
        IF(p.estado='revocado',0,LEAST(COALESCE(p.limite_invitados,?),?))),0) invitados
        FROM graduandos g LEFT JOIN pases_qr p ON p.graduando_id=g.id AND p.evento_id=?
        WHERE g.estado='autorizado'", [$event['limite_invitados'], $event['limite_invitados'], $event['id']]);
    $total = (int)$counts['total'];
    return [
        'Graduandos autorizados' => (int)$eligible['autorizados'],
        'Graduandos registrados' => (int)$counts['graduandos'],
        'Graduandos pendientes' => (int)one("SELECT COUNT(*) n FROM graduandos g WHERE g.estado='autorizado'
            AND NOT EXISTS(SELECT 1 FROM pases_qr p JOIN ingresos i ON i.personal_confirmado=p.id WHERE p.graduando_id=g.id AND p.evento_id=?)", [$event['id']])['n'],
        'Invitados autorizados' => (int)$eligible['invitados'],
        'Invitados registrados' => (int)$counts['invitados'],
        'Invitaciones disponibles' => (int)one("SELECT COALESCE(SUM(
            IF(p.estado='revocado',0,GREATEST(0,LEAST(COALESCE(p.limite_invitados,?),?) -
            (SELECT COALESCE(SUM(cantidad),0) FROM ingresos WHERE pase_id=p.id AND estado='confirmado' AND tipo_ingreso='invitado')))),0) n
            FROM graduandos g LEFT JOIN pases_qr p ON p.graduando_id=g.id AND p.evento_id=? WHERE g.estado='autorizado'",
            [$event['limite_invitados'], $event['limite_invitados'], $event['id']])['n'],
        'Ingresos confirmados' => $total, 'Aforo máximo' => $event['aforo_maximo'],
        'Cupos reservados' => (int)$event['cupos_reservados_personal'],
        'Cupos restantes' => $event['aforo_maximo'] === null ? null : max(0, (int)$event['aforo_maximo'] - (int)$event['cupos_reservados_personal'] - $total),
        'Porcentaje de capacidad' => $event['aforo_maximo'] ? round($total * 100 / (int)$event['aforo_maximo'], 1) : null,
    ];
}
function operation(string $key, int $actor): ?array {
    if (!preg_match('/\A[a-f0-9]{32}\z/', $key)) throw new Rejection('Identificador de operación inválido.');
    return one('SELECT id,pase_id,tipo_ingreso,cantidad,estado FROM ingresos WHERE identificador_operacion=? AND usuario_id=?', [$key, $actor]);
}
function admit(int $id, int $actor, string $type, mixed $quantity, string $key): array {
    if (!in_array($type, ['graduando', 'invitado', 'grupo'], true)) throw new Rejection('Tipo de ingreso inválido.');
    $count = integer($quantity, $type === 'grupo'?2:1, match ($type){'graduando' => 1, 'grupo' => 5, default => 4});
    $includesGraduate = $type !== 'invitado';
    $guests = $count-(int)$includesGraduate;
    $groupKey = substr(hash('sha256', 'acompanantes:' . $key), 0, 32);
    $primary = $includesGraduate?'graduando':'invitado';
    return transaction(function () use ($id, $actor, $count, $key, $includesGraduate, $guests, $groupKey, $primary) {
        $event = event(true);
        if (!one("SELECT id FROM usuarios WHERE id=? AND estado='activo' AND rol='control'", [$actor])) {
            throw new Rejection('Acceso restringido.', 403);
        }
        $previous = operation($key, $actor);
        if ($previous) {
            $companion = $includesGraduate?operation($groupKey, $actor):null;
            if ((int)$previous['pase_id'] !== $id || $previous['tipo_ingreso'] !== $primary
                || (int)$previous['cantidad'] !== ($includesGraduate?1:$count)
                || ($includesGraduate && (int)($companion['cantidad'] ?? 0) !== $guests)
                || ($companion && ((int)$companion['pase_id'] !== $id || $companion['tipo_ingreso'] !== 'invitado'))) {
                throw new Rejection('La operación ya se utilizó con otros datos.', 409);
            }
            return ['operacion' => $previous, 'pase' => publicDetails(passDetails($id, $event))];
        }
        if (one('SELECT id FROM ingresos WHERE identificador_operacion=?', [$key])) throw new Rejection('Identificador de operación ocupado.', 409);
        one('SELECT id FROM pases_qr WHERE id=? AND evento_id=? FOR UPDATE', [$id, $event['id']]);
        $pass = passDetails($id, $event);
        $state = ['pase' => publicDetails($pass)];
        if ($event['estado'] !== 'activo' || $pass['estado'] !== 'activo' || $pass['elegibilidad'] !== 'autorizado') {
            throw new Rejection('Evento o pase inactivo.', 409, $state);
        }
        if ($includesGraduate && $pass['personal']) throw new Rejection('El graduando ya registró su ingreso.', 409, $state);
        if ($guests > $pass['disponibles']) {
            throw new Rejection($pass['disponibles'] ? 'La cantidad supera el saldo actualizado.' : 'INVITACIONES AGOTADAS', 409, $state);
        }
        if ($event['aforo_maximo'] === null) throw new Rejection('El aforo del evento está pendiente de configuración.', 409, $state);
        $total = (int)one("SELECT COALESCE(SUM(cantidad),0) n FROM ingresos WHERE evento_id=? AND estado='confirmado'", [$event['id']])['n'];
        if ($total + $count + (int)$event['cupos_reservados_personal'] > (int)$event['aforo_maximo']) {
            throw new Rejection('Aforo insuficiente. Cupos restantes: ' . ((int)$event['aforo_maximo'] - (int)$event['cupos_reservados_personal'] - $total), 409, $state);
        }
        query('INSERT INTO ingresos (pase_id,evento_id,usuario_id,tipo_ingreso,cantidad,identificador_operacion) VALUES (?,?,?,?,?,?)',
            [$id, $event['id'], $actor, $primary, $includesGraduate?1:$count, $key]);
        if ($includesGraduate && $guests) {
            query("INSERT INTO ingresos (pase_id,evento_id,usuario_id,tipo_ingreso,cantidad,identificador_operacion) VALUES (?,?,?,'invitado',?,?)",
                [$id, $event['id'], $actor, $guests, $groupKey]);
        }
        return ['operacion' => operation($key, $actor), 'pase' => publicDetails(passDetails($id, $event))];
    });
}
function voidAdmission(int $id, int $actor, string $reason): void {
    if ($reason === '' || mb_strlen($reason) > 500) throw new Rejection('Indica un motivo de hasta 500 caracteres.');
    transaction(function () use ($id, $actor, $reason) {
        $event = event(true);
        $old = one('SELECT * FROM ingresos WHERE id=? AND evento_id=? FOR UPDATE', [$id, $event['id']]);
        if (!$old || $old['estado'] !== 'confirmado') throw new Rejection('El ingreso ya no puede anularse.', 409);
        query("UPDATE ingresos SET estado='anulado',observaciones=? WHERE id=?", [$reason, $id]);
        audit($actor, 'anular', 'ingresos', $id, $old, array_replace($old, ['estado' => 'anulado', 'observaciones' => $reason]));
    });
}
