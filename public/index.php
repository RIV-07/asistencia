<?php
declare(strict_types = 1);
const PUBLIC_ENTRY = __FILE__;
require __DIR__ . '/../config/bootstrap.php';
require ROOT . '/app/Services/Excel.php';
require ROOT . '/app/Services/Qr.php';
require ROOT . '/app/Services/Control.php';
require ROOT . '/app/Services/Reports.php';
require ROOT . '/app/Controllers/Admin.php';
require ROOT . '/app/Views/layout.php';

header('Content-Type: text/html; charset=UTF-8');
header('Cache-Control: no-store');
header('X-Content-Type-Options: nosniff');
header('Referrer-Policy: no-referrer');
header('X-Frame-Options: DENY');
header('Permissions-Policy: camera=(self), microphone=(), geolocation=()');
header("Content-Security-Policy: default-src 'self'; frame-ancestors 'none'; base-uri 'none'; form-action 'self'; object-src 'none'");
$secure = config('APP_ENV') === 'production' || !empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off';
if (config('APP_ENV') === 'production') header('Strict-Transport-Security: max-age=31536000');
$base = rtrim((string)parse_url(url(), PHP_URL_PATH), '/');
session_name('upeu_asistencia');
$path = (string)parse_url($_SERVER['REQUEST_URI'] ?? '/', PHP_URL_PATH);
$route = trim(substr($path, strlen($base)), '/');
if ($route === 'index.php') $route = '';
$method = $_SERVER['REQUEST_METHOD'];
$isApi = str_starts_with($route, 'api/');
try {
    $sessionPath = ROOT . '/storage/sessions';
    if (config('APP_ENV') === 'test') $sessionPath .= '/' . config('DB_DATABASE');
    if (!session_start(['cookie_path' => $base ?: '/', 'cookie_secure' => $secure, 'cookie_httponly' => true, 'cookie_samesite' => 'Lax',
        'use_strict_mode' => true, 'use_only_cookies' => true, 'save_path' => $sessionPath])) throw new RuntimeException('Sesión no disponible.');
    if (!in_array($method, ['GET', 'POST'], true)) throw new Rejection('Método no permitido.', 405);
    $data = $_POST;
    $jsonPost = $isApi && $route !== 'api/salir';
    if ($method === 'POST' && $jsonPost) {
        if ((int)($_SERVER['CONTENT_LENGTH'] ?? 0)>4096) throw new Rejection('Solicitud demasiado grande.', 413);
        $data = json_decode(file_get_contents('php://input'), true);
        if (!is_array($data)) throw new Rejection('Solicitud inválida.');
    }
    if ($method === 'POST' && !hash_equals(csrf(), $jsonPost ? ($_SERVER['HTTP_X_CSRF_TOKEN'] ?? '') : input($data, 'csrf'))) {
        throw new Rejection('La sesión del formulario venció. Actualiza la página.', 403);
    }
    $localDemo = localLoopback() && config('GRADUATE_LOCAL_TEST') === '1'
        && preg_match('/\A[a-f0-9]{64}\z/', config('DEMO_QR_KEY'));
    if ($route === '') {
        if ($method === 'POST') {
            $code = input($data, 'codigo');
            throttle($localDemo?'consulta-prueba-local':'consulta-red', $localDemo?1500:60);
            throttle('consulta-codigo', 12, $code);
            unset($_SESSION['graduate'], $_SESSION['graduate_until'], $_SESSION['graduate_demo']);
            unset($_SESSION['control_code'], $_SESSION['control_challenge_until']);
            if (preg_match('/\A[A-Za-z0-9]{1,32}\z/', $code) && ($access = controlAccess($code))) {
                if (localControlTest()) enterControl($access, true);
                session_regenerate_id(true);
                $_SESSION['control_code'] = $code;
                $_SESSION['control_challenge_until'] = time()+300;
                redirect('control/pin');
            }
            $person = identity($code);
            $demo = false;
            if (!$person && $localDemo && preg_match('/\A[A-Za-z0-9]{1,32}\z/', $code)) {
                $person = one("SELECT id FROM graduandos WHERE codigo_universitario=? AND estado='pendiente'", [$code]);
                $demo = $person !== null;
            }
            try { if ($person && !$demo) passFor((int)$person['id']); } catch (Rejection) { $person = null; }
            if (!$person) redirect('', 'No se pudo recuperar un pase activo con los datos ingresados.');
            session_regenerate_id(true);
            $_SESSION['graduate'] = (int)$person['id'];
            $_SESSION['graduate_until'] = time()+600;
            $_SESSION['graduate_demo'] = $demo;
            redirect('pase');
        }
        view('portal', 'Ceremonia de Graduación');
        exit;
    }
    if ($route === 'pase/cerrar' && $method === 'POST') {
        unset($_SESSION['graduate'], $_SESSION['graduate_until'], $_SESSION['graduate_demo']);
        redirect();
    }
    if (in_array($route, ['pase', 'pase/qr'], true) && $method === 'GET') {
        if (empty($_SESSION['graduate']) || ($_SESSION['graduate_until'] ?? 0)<time()) redirect('', 'La consulta ha vencido.');
        $demo = !empty($_SESSION['graduate_demo']);
        if ($demo && !$localDemo) redirect('', 'La consulta ha vencido.');
        $event = event();
        $pass = $demo?demoPass($_SESSION['graduate'], $event):passFor($_SESSION['graduate']);
        if ($route === 'pase/qr') sendQr($pass, $demo);
        view('pass', 'Mi pase digital', compact('pass', 'event', 'demo'));
        exit;
    }
    if ($route === 'api/salir' && $method === 'POST') {
        $_SESSION = [];
        session_regenerate_id(true);
        redirect();
    }
    if ($route === 'control/pin') {
        if (($_SESSION['control_challenge_until'] ?? 0)<time() || empty($_SESSION['control_code'])) redirect();
        if ($method === 'POST') {
            throttle('pin-red', 12);
            throttle('pin-codigo', 6, $_SESSION['control_code']);
            $access = controlAccess($_SESSION['control_code']);
            $pin = input($data, 'pin');
            if (!$access || !$access['pin_hash'] || !preg_match('/\A[0-9]{8,20}\z/', $pin)
                || !password_verify($pin, $access['pin_hash'])) redirect('control/pin', 'No se pudo confirmar el acceso.');
            enterControl($access, false);
        }
        view('pin', 'Confirmar acceso');
        exit;
    }
    if ($route === 'control') {
        if ($method !== 'GET' || !($user = controlUser())) redirect();
        $event = event();
        view('control', 'Control de asistencia', ['user' => $user, 'event' => $event, 'summary' => controlSummary($event), 'activity' => controlActivity($event)]);
        exit;
    }
    if ($route === 'admin') {
        $role = 'administrador';
        if ($method === 'POST') {
            $login = input($data, 'usuario');
            throttle('login-red', 100);
            throttle('login-usuario', 12, $login);
            $account = one("SELECT * FROM usuarios WHERE usuario=? AND rol=? AND estado='activo'", [$login, $role]);
            $password = $data['password'] ?? null;
            $hash = $account['password_hash'] ?? '$2y$10$Q1wK4vyOOFjtBc1ItTGZf.mhSoYXN.xCZOHuX5BkLoyrkSWa2pQvW';
            if (!is_string($password) || strlen($password)>72 || str_contains($password, "\0") || !password_verify($password, $hash) || !$account) {
                redirect($route, 'Credenciales no válidas.');
            }
            session_regenerate_id(true);
            $_SESSION['user'] = (int)$account['id'];
            $_SESSION['user_until'] = time()+28800;
            $_SESSION['user_credential'] = hash('sha256', $account['password_hash']);
            unset($_SESSION['csrf']);
            redirect($route);
        }
        $user = currentUser();
        if (!$user || $user['rol'] !== $role) view('login', 'Acceso de administración', compact('route'));
        else admin('inicio', $method, $data, $user);
        exit;
    }
    if (str_starts_with($route, 'admin/')) {
        admin(substr($route, 6), $method, $data, staff(['administrador']));
        exit;
    }
    if ($isApi) {
        if ($route === 'api/estadisticas' && $method === 'GET') {
            staff(['administrador']);
            session_write_close();
            jsonResponse(['estadisticas' => stats(event())]);
        }
        $user = controlUser();
        if (!$user) throw new Rejection('Acceso restringido.', 403);
        session_write_close();
        $actor = (int)$user['id'];
        if ($route === 'api/resumen-control' && $method === 'GET') {
            $event = event();
            jsonResponse(['resumen' => controlSummary($event), 'actividad' => controlActivity($event)]);
        }
        if ($route === 'api/graduandos' && $method === 'POST') {
            jsonResponse(['resultados' => searchGraduates(input($data, 'consulta'))]);
        }
        if ($route === 'api/buscar' && $method === 'POST') {
            $mode = input($data, 'modo');
            $value = input($data, 'valor');
            if (!in_array($mode, ['codigo', 'qr'], true) || strlen($value)>64 || $value === '') throw new Rejection('Datos de búsqueda inválidos.');
            jsonResponse(['pase' => lookupPass($value, $mode === 'codigo')]);
        }
        if ($route === 'api/ingresar' && $method === 'POST') {
            jsonResponse(admit(integer($data['pase'] ?? null, 1, 4294967295), $actor, input($data, 'tipo'), $data['cantidad'] ?? null, input($data, 'operacion')));
        }
        if ($route === 'api/operacion' && $method === 'POST') {
            jsonResponse(['operacion' => operation(input($data, 'operacion'), $actor)]);
        }
    }
    throw new Rejection('Página no encontrada.', 404);
} catch (Rejection $error) {
    if ($isApi) jsonResponse(['mensaje' => $error->getMessage()]+$error->data, $error->getCode());
    http_response_code($error->getCode());
    view('error', 'No se pudo continuar', ['message' => $error->getMessage()]);
} catch (Throwable $error) {
    $concurrency = $error instanceof PDOException && in_array((int)($error->errorInfo[1] ?? 0), [1205, 1213], true);
    error_log(get_class($error) . ' [' . $error->getCode() . '] ' . $error->getFile() . ':' . $error->getLine());
    $message = $concurrency?'Hay otra operación en curso. Consulta el resultado antes de reintentar.':'Servicio temporalmente no disponible.';
    if ($isApi) jsonResponse(['mensaje' => $message], 503);
    http_response_code(503);
    view('error', 'Servicio no disponible', ['message' => $message]);
}
function sendQr(array $pass, bool $demo = false): never {
    $png = qrPng($pass['token_seguro']);
    header('Content-Type: image/png');
    if (($_GET['descargar'] ?? '') === '1') {
        header('Content-Disposition: attachment; filename="' . ($demo?'pase-upeu-prueba.png':'pase-upeu.png') . '"');
    }
    echo $png;
    exit;
}
