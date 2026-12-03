<?php
declare(strict_types = 1);
if (PHP_SAPI !== 'cli') { http_response_code(403); exit; }
require __DIR__ . '/../config/bootstrap.php';
try {
    foreach (['imports', 'logs', 'sessions'] as $directory) {
        $path = ROOT . '/storage/' . $directory;
        if (!is_dir($path) && !mkdir($path, 0700, true)) throw new RuntimeException('No se pudo preparar storage.');
    }
    try { db(); } catch (PDOException $error) {
        if (($error->errorInfo[1] ?? 0) !== 1049) throw $error;
        $name = config('DB_DATABASE', 'upeu_asistencia');
        if (!preg_match('/\A[A-Za-z0-9_]+\z/', $name)) throw new RuntimeException('Base inválida.');
        connect(false)->exec("CREATE DATABASE IF NOT EXISTS `$name` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci");
    }
    foreach (explode(';', file_get_contents(__DIR__ . '/schema.sql')) as $sql) {
        if (trim($sql) !== '') db()->exec($sql);
    }
    foreach (['auditoria', 'importaciones'] as $table) {
        $column = one('SELECT IS_NULLABLE FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=? AND COLUMN_NAME=?',
            [$table, 'usuario_id']);
        if ($column && $column['IS_NULLABLE'] === 'NO') db()->exec("ALTER TABLE `$table` MODIFY usuario_id INT UNSIGNED NULL");
    }
    if (one("SELECT COLUMN_NAME FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='graduandos' AND COLUMN_NAME='dni' AND IS_NULLABLE='NO'")) {
        db()->exec('ALTER TABLE graduandos MODIFY dni CHAR(8) NULL');
    }
    foreach (['eventos', 'pases_qr'] as $table) {
        if (one("SELECT 1 FROM information_schema.CHECK_CONSTRAINTS
            WHERE CONSTRAINT_SCHEMA=DATABASE() AND TABLE_NAME=? AND CHECK_CLAUSE LIKE '%<= 3%' AND CONSTRAINT_NAME='limite_invitados'", [$table])) {
            $default = $table === 'eventos'?' DEFAULT 4':'';
            db()->exec("ALTER TABLE `$table` MODIFY limite_invitados TINYINT UNSIGNED NOT NULL$default CHECK (limite_invitados <= 4)");
        }
    }
    $constraint = one("SELECT CONSTRAINT_NAME FROM information_schema.CHECK_CONSTRAINTS
        WHERE CONSTRAINT_SCHEMA=DATABASE() AND TABLE_NAME='ingresos' AND LOWER(CHECK_CLAUSE) LIKE '%between 1 and 3%'");
    if ($constraint) {
        $name = str_replace('`', '``', $constraint['CONSTRAINT_NAME']);
        db()->exec("ALTER TABLE ingresos DROP CONSTRAINT `$name`, ADD CONSTRAINT chk_ingresos_cupos
            CHECK ((tipo_ingreso='graduando' AND cantidad=1) OR (tipo_ingreso='invitado' AND cantidad BETWEEN 1 AND 4))");
    }
    echo "Esquema instalado.\n";
    if (($argv[1] ?? '') === 'admin') {
        $name = trim((string)readline('Nombre: '));
        $login = trim((string)readline('Usuario: '));
        echo "Contraseña (12–72 bytes; evita compartir la pantalla): ";
        $password = rtrim((string)fgets(STDIN), "\r\n");
        if ($name === '' || mb_strlen($name) > 160 || !preg_match('/\A[A-Za-z0-9_.-]{3,64}\z/', $login)
            || strlen($password) < 12 || strlen($password) > 72 || str_contains($password, "\0")) {
            throw new RuntimeException('Nombre, usuario o contraseña inválidos.');
        }
        query("INSERT INTO usuarios (nombres,usuario,password_hash,rol) VALUES (?,?,?,'administrador')",
            [$name, $login, password_hash($password, PASSWORD_DEFAULT)]);
        echo "Cuenta creada.\n";
    }
} catch (Throwable $error) {
    fwrite(STDERR, $error->getMessage() . PHP_EOL);
    exit(1);
}
