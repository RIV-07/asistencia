<?php
declare(strict_types = 1);
const ROOT = __DIR__ . '/..';
date_default_timezone_set('America/Lima');
ini_set('display_errors', '0');
ini_set('log_errors', '1');
ini_set('zend.exception_ignore_args', '1');
if (is_dir(ROOT . '/storage/logs')) {
    ini_set('error_log', ROOT . '/storage/logs/php.log');
}
$config = is_file(ROOT . '/.env') ? parse_ini_file(ROOT . '/.env', false, INI_SCANNER_RAW) : [];
function config(string $key, string $default = ''): string {
    global $config;
    $value = getenv($key);
    return $value === false ? ($config[$key] ?? $default) : $value;
}
function connect(bool $withDatabase = true): PDO {
    $name = config('DB_DATABASE', 'upeu_asistencia');
    if (!preg_match('/\A[A-Za-z0-9_]+\z/', $name)) {
        throw new RuntimeException('Nombre de base de datos inválido.');
    }
    $dsn = 'mysql:host=' . config('DB_HOST', '127.0.0.1') . ';port=' . config('DB_PORT', '3306')
         . ($withDatabase ? ';dbname=' . $name : '') . ';charset=utf8mb4';
    return new PDO($dsn, config('DB_USERNAME'), config('DB_PASSWORD'), [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        PDO::ATTR_EMULATE_PREPARES => false,
        PDO::MYSQL_ATTR_MULTI_STATEMENTS => false,
        PDO::MYSQL_ATTR_INIT_COMMAND => "SET time_zone = '-05:00'",
    ]);
}
function db(): PDO {
    static $pdo;
    return $pdo ??= connect();
}
function query(string $sql, array $args = []): PDOStatement {
    $stmt = db()->prepare($sql);
    $stmt->execute($args);
    return $stmt;
}
function one(string $sql, array $args = []): ?array {
    return query($sql, $args)->fetch() ?: null;
}
function transaction(callable $work): mixed {
    db()->beginTransaction();
    try {
        $result = $work();
        db()->commit();
        return $result;
    } catch (Throwable $error) {
        if (db()->inTransaction()) db()->rollBack();
        throw $error;
    }
}
if (is_file(ROOT . '/vendor/autoload.php')) require ROOT . '/vendor/autoload.php';
require ROOT . '/app/Helpers/http.php';
require ROOT . '/app/Models/attendance.php';
