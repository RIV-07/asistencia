<?php
declare(strict_types = 1);
final class Rejection extends RuntimeException {
    public function __construct(string $message, int $status = 422, public readonly array $data = []) {
        parent::__construct($message, $status);
    }
}
function e(mixed $value): string { return htmlspecialchars((string)$value, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8'); }
function url(string $path = ''): string { return rtrim(config('APP_URL', '/asistencia'), '/') . '/' . ltrim($path, '/'); }
function asset(string $path): string {
    $prefix = realpath($_SERVER['SCRIPT_FILENAME'] ?? '') === realpath(PUBLIC_ENTRY) ? '' : 'public/';
    return url($prefix . 'assets/' . $path);
}
function redirect(string $path = '', string $message = ''): never {
    if ($message !== '') $_SESSION['flash'] = $message;
    header('Location: ' . url($path), true, 303);
    exit;
}
function jsonResponse(array $data, int $status = 200): never {
    http_response_code($status);
    header('Content-Type: application/json; charset=UTF-8');
    echo json_encode($data, JSON_THROW_ON_ERROR | JSON_UNESCAPED_UNICODE);
    exit;
}
function input(array $data, string $key): string {
    return isset($data[$key]) && is_string($data[$key]) ? trim($data[$key]) : '';
}
function integer(mixed $value, int $min, int $max): int {
    if ((!is_int($value) && (!is_string($value) || !preg_match('/\A[0-9]+\z/', $value)))
        || (int)$value < $min || (int)$value > $max) throw new Rejection('Cantidad o identificador inválido.');
    return (int)$value;
}
function csrf(): string { return $_SESSION['csrf'] ??= bin2hex(random_bytes(32)); }
function field(): string { return '<input type="hidden" name="csrf" value="' . e(csrf()) . '">'; }
function staff(array $roles): array {
    $account = currentUser();
    if (!$account || !in_array($account['rol'], $roles, true)) throw new Rejection('Acceso restringido.', 403);
    return $account;
}
function currentUser(): ?array {
    if (empty($_SESSION['user']) || ($_SESSION['user_until'] ?? 0) < time()) return null;
    $account = one("SELECT id,nombres,usuario,rol,password_hash FROM usuarios WHERE id=? AND estado='activo'", [$_SESSION['user']]);
    if (!$account || !hash_equals(hash('sha256', $account['password_hash']), $_SESSION['user_credential'] ?? '')) return null;
    unset($account['password_hash']);
    return $account;
}
function throttle(string $type, int $max, string $identity = ''): void {
    $key = hash('sha256', $type . '|' . ($_SERVER['REMOTE_ADDR'] ?? 'local') . '|' . strtolower(substr($identity, 0, 64)));
    $now = time();
    $attempts = transaction(function () use ($key, $now) {
        query('INSERT INTO intentos VALUES (?,1,?) ON DUPLICATE KEY UPDATE cantidad=IF(expira<=?,1,cantidad+1), expira=IF(expira<=?,VALUES(expira),expira)',
            [$key, $now + 300, $now, $now]);
        return (int)one('SELECT cantidad FROM intentos WHERE clave=?', [$key])['cantidad'];
    });
    if ($attempts > $max) throw new Rejection('Demasiados intentos. Intenta nuevamente en unos minutos.', 429);
}
function audit(?int $actor, string $action, string $entity, ?int $id, ?array $before, ?array $after): void {
    query('INSERT INTO auditoria (usuario_id,accion,entidad,entidad_id,datos_anteriores,datos_nuevos) VALUES (?,?,?,?,?,?)', [
        $actor, $action, $entity, $id, $before === null ? null : json_encode($before, JSON_THROW_ON_ERROR),
        $after === null ? null : json_encode($after, JSON_THROW_ON_ERROR),
    ]);
}
