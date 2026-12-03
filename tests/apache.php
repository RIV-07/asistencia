<?php
declare(strict_types=1);
if (PHP_SAPI!=='cli') exit(1);
require __DIR__.'/../config/bootstrap.php';
$checks=[''=>200,'admin'=>200,'control/'=>303,'control/pin'=>303,'api/resumen-control'=>403,
    'public/assets/img/logo-upeu.svg'=>200,'public/assets/css/main.css'=>200,'public/assets/js/main.js'=>200,
    'public/assets/libraries/jsQR.js'=>200,'.env'=>403,'.env.example'=>403,'app/Models/attendance.php'=>403,
    'config/bootstrap.php'=>403,'database/schema.sql'=>403,'storage/imports/'=>403,'storage/sessions/'=>403,
    'storage/logs/php.log'=>403,'vendor/autoload.php'=>403,'composer.lock'=>403,'tests/router.php'=>403];
foreach ($checks as $path=>$expected) {
    $request=curl_init(url($path));
    curl_setopt_array($request,[CURLOPT_RETURNTRANSFER=>true,CURLOPT_TIMEOUT=>5]);
    curl_exec($request);
    $status=curl_getinfo($request,CURLINFO_RESPONSE_CODE);
    curl_close($request);
    if ($status!==$expected) {
        fwrite(STDERR,"Error en /$path, HTTP $status en lugar de $expected.\n");
        exit(1);
    }
    echo "OK HTTP $status /$path\n";
}
