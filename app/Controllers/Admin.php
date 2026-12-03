<?php
declare(strict_types = 1);
function personInput(array $data): array {
    $person = [];
    foreach (FIELDS as $key => $label) $person[$key] = input($data, $key);
    $issues = validatePerson($person);
    if ($issues) throw new Rejection(implode(' ', $issues));
    return $person;
}
function updatePerson(array $data, int $actor): void {
    $id = integer($data['id'] ?? null, 1, 4294967295);
    $person = personInput($data);
    $status = input($data, 'estado');
    $passAction = input($data, 'pase');
    if (!in_array($status, ['pendiente', 'autorizado', 'bloqueado'], true) || !in_array($passAction, ['', 'revocar', 'renovar'], true)) {
        throw new Rejection('Estado o acción inválida.');
    }
    transaction(function () use ($id, $person, $status, $actor, $passAction) {
        $event = event(true);
        $old = one('SELECT id,estado,' . implode(',', array_keys(FIELDS)) . ' FROM graduandos WHERE id=? FOR UPDATE', [$id]);
        if (!$old) throw new Rejection('Graduando no encontrado.', 404);
        if (one('SELECT id FROM graduandos WHERE id<>? AND codigo_universitario=?', [$id, $person['codigo_universitario']])) {
            throw new Rejection('El código universitario ya está registrado.', 409);
        }
        if ($status === 'autorizado') {
            $observations = query('SELECT datos FROM observaciones_padron WHERE revisado IS NULL')->fetchAll();
            foreach ($observations as $observation) {
                $pending = json_decode($observation['datos'], true, 512, JSON_THROW_ON_ERROR);
                if (strcasecmp($pending['codigo_universitario'], $person['codigo_universitario']) === 0) {
                    throw new Rejection('Resuelve las observaciones de identidad asociadas antes de autorizar.', 409);
                }
            }
        }
        query('UPDATE graduandos SET codigo_universitario=?,nombres=?,apellido_paterno=?,apellido_materno=?,escuela_profesional=?,estado=? WHERE id=?',
            [...array_values($person), $status, $id]);
        audit($actor, 'editar', 'graduandos', $id, array_intersect_key($old, FIELDS+['estado' => true]), $person+['estado' => $status]);
        if ($status === 'autorizado' && $passAction === '') issueMissingPasses($event, $id);
        if ($passAction !== '') {
            $pass = one('SELECT id,estado FROM pases_qr WHERE graduando_id=? AND evento_id=? FOR UPDATE', [$id, $event['id']]);
            if (!$pass) throw new Rejection('Primero emite el pase desde la ficha.', 409);
            if ($passAction === 'renovar' && ($pass['estado'] !== 'revocado' || $status !== 'autorizado')) {
                throw new Rejection('Solo puedes renovar un pase revocado de un graduando autorizado.', 409);
            }
            if ($passAction === 'revocar') query("UPDATE pases_qr SET estado='revocado' WHERE id=?", [$pass['id']]);
            else query("UPDATE pases_qr SET estado='activo',token_seguro=? WHERE id=?", [bin2hex(random_bytes(32)), $pass['id']]);
            audit($actor, $passAction, 'pases_qr', (int)$pass['id'], $pass, ['estado' => $passAction === 'revocar'?'revocado':'activo']);
        }
    });
}
function updateEvent(array $data, int $actor): void {
    $name = input($data, 'nombre'); $place = input($data, 'lugar'); $date = input($data, 'fecha'); $status = input($data, 'estado');
    if ($name === '' || mb_strlen($name)>160 || mb_strlen($place)>160 || !in_array($status, ['activo', 'cerrado'], true)) throw new Rejection('Verifica los datos del evento.');
    if ($date !== '') {
        $parsed = DateTimeImmutable::createFromFormat('!Y-m-d\TH:i', $date);
        if (!$parsed || $parsed->format('Y-m-d\TH:i') !== $date) throw new Rejection('Fecha inválida.');
        $date = $parsed->format('Y-m-d H:i:s');
    }
    $capacity = input($data, 'aforo') === ''?null:integer($data['aforo'], 1, 1000000);
    $reserved = integer($data['reservados'] ?? null, 0, 1000000);
    $limit = integer($data['invitados'] ?? null, 0, 4);
    if (($capacity === null && ($status === 'activo' || $reserved)) || ($capacity !== null && $reserved>$capacity)) {
        throw new Rejection('Configura un aforo compatible con la reserva antes de activar el evento.');
    }
    transaction(function () use ($name, $place, $date, $status, $capacity, $reserved, $limit, $actor) {
        $old = event(true);
        if ($capacity !== null && stats($old)['Ingresos confirmados']+$reserved>$capacity) throw new Rejection('El aforo es inferior a los ingresos confirmados y la reserva.', 409);
        query('UPDATE eventos SET nombre=?,lugar=?,fecha=?,estado=?,aforo_maximo=?,cupos_reservados_personal=?,limite_invitados=? WHERE id=?',
            [$name, $place, $date?:null, $status, $capacity, $reserved, $limit, $old['id']]);
        query('UPDATE pases_qr SET limite_invitados=? WHERE evento_id=?', [$limit, $old['id']]);
        issueMissingPasses(event());
        audit($actor, 'configurar', 'eventos', (int)$old['id'], $old, event());
    });
}
function editStaff(array $data, int $actor): void {
    $id = integer($data['id'] ?? '0', 0, 4294967295);
    $name = input($data, 'nombres'); $login = input($data, 'usuario'); $status = input($data, 'estado');
    $password = $data['password'] ?? '';
    if ($name === '' || mb_strlen($name)>160 || !preg_match('/\A[A-Za-z0-9_.-]{3,64}\z/', $login)
        || !in_array($status, ['activo', 'inactivo'], true) || !is_string($password)
        || ((!$id || $password !== '') && (strlen($password)<12 || strlen($password)>72 || str_contains($password, "\0")))) {
        throw new Rejection('Verifica los datos. Una contraseña nueva debe tener entre 12 y 72 bytes.');
    }
    transaction(function () use ($id, $name, $login, $status, $password, $actor) {
        event(true);
        if (one('SELECT id FROM usuarios WHERE usuario=? AND id<>?', [$login, $id])) throw new Rejection('El usuario ya existe.', 409);
        $old = $id?one("SELECT id,nombres,usuario,estado FROM usuarios WHERE id=? AND rol='control' FOR UPDATE", [$id]):null;
        if ($id && !$old) throw new Rejection('Cuenta de control no encontrada.', 404);
        if ($old) {
            query('UPDATE usuarios SET nombres=?,usuario=?,estado=? WHERE id=?', [$name, $login, $status, $id]);
            if ($password !== '') query('UPDATE usuarios SET password_hash=? WHERE id=?', [password_hash($password, PASSWORD_DEFAULT), $id]);
        } else {
            query("INSERT INTO usuarios (nombres,usuario,estado,password_hash,rol) VALUES (?,?,?,?,'control')",
                [$name, $login, $status, password_hash($password, PASSWORD_DEFAULT)]);
            $id = (int)db()->lastInsertId();
        }
        audit($actor, $old?'editar':'crear', 'usuarios', $id, $old, ['nombres' => $name, 'usuario' => $login, 'estado' => $status, 'cambio_clave' => $password !== '']);
    });
}
function reviewImport(array $data, int $actor): void {
    $id = integer($data['id'] ?? null, 1, PHP_INT_MAX);
    $action = input($data, 'accion');
    if (!in_array($action, ['corregir', 'descartar'], true)) throw new Rejection('Acción inválida.');
    $reason = input($data, 'motivo');
    if ($reason === '' || mb_strlen($reason)>500) throw new Rejection('Indica un motivo de revisión.');
    transaction(function () use ($data, $id, $action, $actor, $reason) {
        event(true);
        $old = one('SELECT * FROM observaciones_padron WHERE id=? AND revisado IS NULL FOR UPDATE', [$id]);
        if (!$old) throw new Rejection('La fila ya fue revisada.', 409);
        $person = null; $graduate = null;
        if ($action === 'corregir') {
            $person = personInput($data);
            if (one('SELECT id FROM graduandos WHERE codigo_universitario=?', [$person['codigo_universitario']])) {
                throw new Rejection('El código universitario ya está registrado.', 409);
            }
            $graduate = createPerson($person);
        }
        query('UPDATE observaciones_padron SET revisado=CURRENT_TIMESTAMP WHERE id=?', [$id]);
        audit($actor, $action, 'observaciones_padron', $id, $old, ['motivo' => $reason, 'graduando' => $graduate, 'datos' => $person]);
    });
}
function admin(string $section, string $method, array $data, array $user): void {
    $actor = (int)$user['id'];
    if ($method === 'POST') {
        $message = 'Cambios guardados.';
        switch ($section) {
            case 'graduando': updatePerson($data, $actor); redirect('admin/graduando?id=' . input($data, 'id'), $message);
            case 'evento': updateEvent($data, $actor); break;
            case 'personal': editStaff($data, $actor); break;
            case 'historial': voidAdmission(integer($data['id'] ?? null, 1, PHP_INT_MAX), $actor, input($data, 'motivo')); break;
            case 'observacion': reviewImport($data, $actor); redirect('admin/importacion', $message);
            case 'importacion':
                if (input($data, 'accion') === 'confirmar') {
                    $filename = $_SESSION['import'] ?? '';
                    if (!preg_match('/\A[a-f0-9]{64}\z/', $filename) || !is_file(ROOT . '/storage/imports/' . $filename . '.xlsx')) {
                        throw new Rejection('Carga primero el padrón.');
                    }
                    [$valid, $issues] = confirmImport($filename, $actor);
                    unset($_SESSION['import']);
                    $message = "Importados: $valid. Observados: $issues. La autorización se realiza desde Graduandos.";
                } else {
                    $file = $_FILES['archivo'] ?? [];
                    if (($file['error'] ?? null) !== UPLOAD_ERR_OK || !is_string($file['name'] ?? null)
                        || strtolower(pathinfo($file['name'], PATHINFO_EXTENSION)) !== 'xlsx') throw new Rejection('Selecciona un archivo XLSX de hasta 5 MB.');
                    inspectExcel($file['tmp_name']);
                    $filename = bin2hex(random_bytes(32));
                    if (!move_uploaded_file($file['tmp_name'], ROOT . '/storage/imports/' . $filename . '.xlsx')) throw new Rejection('No se pudo guardar el archivo.', 503);
                    if (!empty($_SESSION['import'])) unlink(ROOT . '/storage/imports/' . $_SESSION['import'] . '.xlsx');
                    $_SESSION['import'] = $filename;
                    $message = 'Vista previa disponible.';
                }
                break;
            default: throw new Rejection('Acción no encontrada.', 404);
        }
        redirect('admin/' . $section, $message);
    }
    $event = event();
    $state = compact('event', 'user', 'section');
    $page = isset($_GET['pagina'])?integer($_GET['pagina'], 1, 100000):1;
    switch ($section) {
        case 'inicio': $state['stats'] = stats($event); $title = 'Resumen del evento'; break;
        case 'evento': $title = 'Configuración del evento'; break;
        case 'personal':
            $state['accounts'] = query("SELECT id,nombres,usuario,estado FROM usuarios WHERE rol='control' ORDER BY nombres")->fetchAll();
            $title = 'Personal de control'; break;
        case 'historial':
            $state += ['rows' => history($event, ($page-1)*25), 'page' => $page]; $title = 'Control de ingresos'; break;
        case 'graduandos':
            $filters = [];
            foreach (['q', 'escuela', 'asistencia', 'invitados', 'disponibles'] as $key) $filters[$key] = input($_GET, $key);
            $state += ['rows' => graduateRows($event, $filters, ($page-1)*25), 'page' => $page, 'filters' => $filters,
                'schools' => query('SELECT DISTINCT escuela_profesional FROM graduandos ORDER BY escuela_profesional')->fetchAll(PDO::FETCH_COLUMN)];
            $title = 'Graduandos'; break;
        case 'graduando':
        case 'qr':
            $id = integer($_GET['id'] ?? null, 1, 4294967295);
            $person = one('SELECT id,estado,' . implode(',', array_keys(FIELDS)) . ' FROM graduandos WHERE id=?', [$id]);
            if (!$person) throw new Rejection('Graduando no encontrado.', 404);
            if ($section === 'qr') sendQr(passFor($id));
            $pass = one('SELECT id,estado FROM pases_qr WHERE graduando_id=? AND evento_id=?', [$id, $event['id']]);
            $state += compact('person', 'pass');
            $title = 'Ficha del graduando'; break;
        case 'importacion':
            $preview = empty($_SESSION['import'])?null:inspectExcel(ROOT . '/storage/imports/' . $_SESSION['import'] . '.xlsx');
            $observations = query('SELECT id,hoja,fila,motivos FROM observaciones_padron WHERE revisado IS NULL ORDER BY id LIMIT 26 OFFSET ' . (($page-1)*25))->fetchAll();
            $state += compact('preview', 'observations', 'page');
            $title = 'Importación Excel'; break;
        case 'observacion':
            $observation = one('SELECT * FROM observaciones_padron WHERE id=? AND revisado IS NULL', [integer($_GET['id'] ?? null, 1, PHP_INT_MAX)]);
            if (!$observation) throw new Rejection('Observación no encontrada.', 404);
            $state['observation'] = $observation;
            $title = 'Revisión administrativa'; break;
        case 'reportes': $title = 'Reportes'; break;
        case 'exportar': exportReport(input($_GET, 'tipo'), input($_GET, 'formato'));
        default: throw new Rejection('Página no encontrada.', 404);
    }
    view('admin', $title, $state);
}
