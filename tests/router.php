<?php
declare(strict_types=1);
if (PHP_SAPI !== 'cli-server' || getenv('APP_ENV') !== 'test'
    || !preg_match('/\Aupeu_asistencia_test_[a-f0-9]{12}\z/', getenv('DB_DATABASE') ?: '')) {
    http_response_code(403);
    exit;
}
$path=parse_url($_SERVER['REQUEST_URI'],PHP_URL_PATH);
if (preg_match('~\A/public/assets/(css|js|libraries)/[a-zA-Z0-9_.-]+\.(css|js)\z~',$path)) return false;
if (!preg_match('~\A/(?:((admin|control|api|pase)(/[a-z0-9-]+)*)/?)?\z~',$path)) {
    http_response_code(403);
    exit;
}
$_SERVER['SCRIPT_FILENAME']=__DIR__.'/../index.php';
require __DIR__.'/../index.php';