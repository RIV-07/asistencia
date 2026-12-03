<?php
declare(strict_types = 1);
if (PHP_SAPI !== 'cli') exit(1);
require __DIR__ . '/../config/bootstrap.php';
try {
    $mode = $argv[1] ?? '';
    $code = $argv[2] ?? '';
    if (!in_array($mode, ['local', 'pin'], true) || !preg_match('/\A[A-Za-z0-9]{1,32}\z/', $code)) {
        throw new Rejection('Uso: php database/acceso-control.php local|pin CODIGO');
    }
    if ($mode === 'local' && config('APP_ENV') !== 'local') throw new Rejection('Disponible únicamente en modo local.');
    $hash = null;
    if ($mode === 'pin') {
        echo "Introduce un PIN privado de 8 a 20 dígitos en una terminal privada: ";
        $pin = rtrim((string)fgets(STDIN), "\r\n");
        if (!preg_match('/\A[0-9]{8,20}\z/', $pin)) throw new Rejection('PIN inválido.');
        $hash = password_hash($pin, PASSWORD_DEFAULT);
    }
    transaction(function () use ($code, $hash) {
        event(true);
        $access = one('SELECT id FROM accesos_control WHERE codigo_autorizado=?', [$code]);
        if ($access) {
            if ($hash !== null) query('UPDATE accesos_control SET pin_hash=? WHERE id=?', [$hash, $access['id']]);
            return;
        }
        query("INSERT INTO usuarios (nombres,usuario,password_hash,rol) VALUES ('Control de asistencia',?,?,'control')",
            ['control-' . bin2hex(random_bytes(12)), password_hash(bin2hex(random_bytes(32)), PASSWORD_DEFAULT)]);
        $actor = (int)db()->lastInsertId();
        query('INSERT INTO accesos_control (usuario_id,codigo_autorizado,pin_hash) VALUES (?,?,?)', [$actor, $code, $hash]);
        audit($actor, 'configurar_acceso', 'accesos_control', (int)db()->lastInsertId(), null, ['pin_configurado' => $hash !== null]);
    });
    echo "Acceso de control configurado.\n";
} catch (Rejection $error) {
    fwrite(STDERR, $error->getMessage() . PHP_EOL);
    exit(1);
} catch (Throwable) {
    fwrite(STDERR, "No se pudo configurar el acceso. Verifica primero la instalación.\n");
    exit(1);
}