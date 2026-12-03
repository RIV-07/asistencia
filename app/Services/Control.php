<?php
declare(strict_types = 1);
function localControlTest(): bool {
    return config('CONTROL_LOCAL_TEST') === '1' && localLoopback();
}
function localLoopback(): bool {
    return config('APP_ENV') === 'local'
        && in_array($_SERVER['REMOTE_ADDR'] ?? '', ['127.0.0.1', '::1'], true)
        && in_array(strtolower($_SERVER['HTTP_HOST'] ?? ''), ['localhost', '127.0.0.1', '[::1]'], true)
        && !isset($_SERVER['HTTP_FORWARDED']) && !isset($_SERVER['HTTP_X_FORWARDED_FOR'])
        && !isset($_SERVER['HTTP_X_REAL_IP']);
}
function controlAccess(string $code): ?array {
    return one("SELECT a.id,a.usuario_id,a.pin_hash,u.password_hash FROM accesos_control a
        JOIN usuarios u ON u.id=a.usuario_id WHERE a.codigo_autorizado=? AND a.estado='activo'
        AND u.estado='activo' AND u.rol='control'", [$code]);
}
function enterControl(array $access, bool $local): never {
    audit((int)$access['usuario_id'], $local?'acceso_prueba_local':'acceso_pin', 'accesos_control', (int)$access['id'], null, null);
    session_regenerate_id(true);
    $_SESSION = [
        'user' => (int)$access['usuario_id'], 'user_until' => time()+3600,
        'user_credential' => hash('sha256', $access['password_hash']),
        'control_access' => (int)$access['id'], 'control_local' => $local,
        'control_version' => hash('sha256', $access['pin_hash'] ?? ''),
    ];
    redirect('control/');
}
function controlUser(): ?array {
    if (empty($_SESSION['control_access']) || (!empty($_SESSION['control_local']) && !localControlTest())) return null;
    $user = currentUser();
    if (!$user || $user['rol'] !== 'control') return null;
    $access = one("SELECT pin_hash FROM accesos_control WHERE id=? AND usuario_id=? AND estado='activo'",
        [$_SESSION['control_access'], $user['id']]);
    return $access && hash_equals(hash('sha256', $access['pin_hash'] ?? ''), $_SESSION['control_version'] ?? '')?$user:null;
}
function controlSummary(array $event): array {
    $counts = one("SELECT COALESCE(SUM(cantidad),0) total,
        COALESCE(SUM(CASE WHEN tipo_ingreso='graduando' THEN cantidad ELSE 0 END),0) graduandos,
        COALESCE(SUM(CASE WHEN tipo_ingreso='invitado' THEN cantidad ELSE 0 END),0) invitados
        FROM ingresos WHERE evento_id=? AND estado='confirmado'", [$event['id']]);
    return [
        'padron' => (int)query('SELECT COUNT(*) FROM graduandos')->fetchColumn(),
        'graduandos' => (int)$counts['graduandos'], 'invitados' => (int)$counts['invitados'], 'total' => (int)$counts['total'],
    ];
}
function controlActivity(array $event): array {
    return query("SELECT tipo_ingreso, cantidad, DATE_FORMAT(fecha_hora,'%H:%i') hora
        FROM ingresos WHERE evento_id=? AND estado='confirmado' ORDER BY id DESC LIMIT 5", [$event['id']])->fetchAll();
}
