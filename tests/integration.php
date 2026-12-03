<?php
declare(strict_types=1);
if (PHP_SAPI!=='cli') exit(1);
require __DIR__.'/../config/bootstrap.php';
require ROOT.'/app/Services/Excel.php';
require ROOT.'/app/Services/Qr.php';

if (($argv[1]??'')==='admit') {
    if (!preg_match('/\Aupeu_asistencia_test_[a-f0-9]{12}\z/',config('DB_DATABASE'))) exit(1);
    try { admit((int)$argv[2],(int)$argv[3],'invitado',1,$argv[4]); echo 'accepted'; }
    catch (Rejection $error) { echo $error->getMessage(); }
    exit;
}

function check(bool $ok,string $label): void {
    if (!$ok) throw new RuntimeException('Falló '.$label);
    echo "OK $label\n";
}
function run(array $args, ?array &$pipes, bool $server=false, ?string $stdin=null): mixed {
    $stderr=$server?['file',PHP_OS_FAMILY==='Windows'?'NUL':'/dev/null','a']:['pipe','w'];
    $process=proc_open([PHP_BINARY,...$args],[0=>['pipe','r'],1=>['pipe','w'],2=>$stderr],$pipes,dirname(__DIR__));
    if (!is_resource($process)) throw new RuntimeException('No se inició PHP.');
    if ($stdin!==null) fwrite($pipes[0],$stdin);
    fclose($pipes[0]);
    return $process;
}
function finish(mixed $process,array $pipes): string {
    $out=stream_get_contents($pipes[1]);
    $err=stream_get_contents($pipes[2]);
    fclose($pipes[1]); fclose($pipes[2]);
    if (proc_close($process)!==0) throw new RuntimeException($err);
    return trim($out);
}
function http(string $path,array &$client=[],?array $data=null,bool $json=false, ?string $excel=null): array {
    $curl=curl_init(config('APP_URL').$path);
    $cookies=[];
    $headers=[];
    curl_setopt_array($curl,[CURLOPT_RETURNTRANSFER=>true,CURLOPT_TIMEOUT=>20,CURLOPT_COOKIE=>$client['cookie']??'',
        CURLOPT_HEADERFUNCTION=>function($ch,$line) use (&$cookies,&$headers) {
            if (preg_match('/^Set-Cookie: ([^;]+)/i',$line,$match)) $cookies[]=$match[1];
            if (str_contains($line,':')) { [$key,$value]=explode(':',$line,2); $headers[strtolower($key)]=trim($value); }
            return strlen($line);
    }]);
    if ($data!==null) {
        if ($json) {
            curl_setopt($curl,CURLOPT_HTTPHEADER,['Content-Type: application/json','X-CSRF-Token: '.($client['csrf']??'')]);
            curl_setopt($curl,CURLOPT_POSTFIELDS,json_encode($data,JSON_THROW_ON_ERROR));
        } else {
            $data+=['csrf'=>$client['csrf']??''];
            if ($excel) $data['archivo']=new CURLFile($excel,'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet','padron.xlsx');
            curl_setopt($curl,CURLOPT_POSTFIELDS,$excel?$data:http_build_query($data));
        }
    }
    $body=curl_exec($curl);
    if ($body===false) throw new RuntimeException($path.' '.curl_error($curl));
    $code=curl_getinfo($curl,CURLINFO_RESPONSE_CODE);
    curl_close($curl);
    if ($cookies) $client['cookie']=end($cookies);
    if (preg_match('/name="csrf-token" content="([^"]+)"/',$body,$match)) $client['csrf']=$match[1];
    return [$code,$body,$headers];
}
function apiTest(string $path,array &$client,array $data): array {
    [$code,$body]=http('/api/'.$path,$client,$data,true);
    return [$code,json_decode($body,true,512,JSON_THROW_ON_ERROR)];
}
function signIn(string $route,string $login,string $secret): array {
    $client=[];
    http('/'.$route,$client);
    check(http('/'.$route,$client,['usuario'=>$login,'password'=>$secret])[0]===303,'autenticación '.$route);
    check(http('/'.$route,$client)[0]===200,'panel '.$route);
    return $client;
}
function operationKey(): string {return bin2hex(random_bytes(16));}
function admission(array &$client,int $id,string $type,mixed $count,?string $key=null): array {
    return apiTest('ingresar',$client,['pase'=>$id,'tipo'=>$type,'cantidad'=>$count,'operacion'=>$key??operationKey()]);
}
function raceAdmissions(array $passes,int $actor): array {
    $workers=[];
    db()->beginTransaction();
    try {
        event(true);
        foreach ($passes as [$pass,$key]) {
            $worker=run(['tests/integration.php','admit',(string)$pass,(string)$actor,$key],$pipes);
            $workers[]=[$worker,$pipes];
        }
        usleep(200000);
    } finally {
        db()->commit();
    }
    $results=[];
    foreach ($workers as [$worker,$pipes]) $results[]=finish($worker,$pipes);
    sort($results);
    return $results;
}

$name='upeu_asistencia_test_'.bin2hex(random_bytes(6));
putenv('APP_ENV=test');
putenv('DB_DATABASE='.$name);
$listener=stream_socket_server('tcp://127.0.0.1:0',$errno,$errstr);
if (!$listener) throw new RuntimeException($errstr);
$address=stream_socket_get_name($listener,false);
fclose($listener);
putenv('APP_URL=http://'.$address);
$server=null;
$fixture=null;
$storedFiles=[];
$sessionDirectory=ROOT.'/storage/sessions/'.$name;
try {
    check(connect(false)->query('SELECT 1')->fetchColumn()===1,'conexión a MariaDB');
    $p=run(['database/install.php'],$pipes);
    check(str_contains(finish($p,$pipes),'Esquema instalado'),'creación del esquema aislado');
    if (!mkdir($sessionDirectory,0700)) throw new RuntimeException('No se pudo aislar la sesión de prueba.');
    $secret=bin2hex(random_bytes(12));
    $p=run(['database/install.php','admin'],$pipes,false,"Persona ficticia\nadminprueba\n$secret\n");
    check(str_contains(finish($p,$pipes),'Cuenta creada.'),'alta segura por CLI');
    query("INSERT INTO usuarios (nombres,usuario,password_hash,rol) VALUES (?,?,?,'control')",
        ['Persona ficticia','controlprueba',password_hash($secret,PASSWORD_DEFAULT)]);
    $adminId=(int)one("SELECT id FROM usuarios WHERE rol='administrador'")['id'];
    $controlId=(int)one("SELECT id FROM usuarios WHERE rol='control'")['id'];
    $pin=(string)random_int(10000000,99999999);
    query('INSERT INTO accesos_control (usuario_id,codigo_autorizado,pin_hash) VALUES (?,?,?)',
        [$controlId,'CONTROLPRUEBA',password_hash($pin,PASSWORD_DEFAULT)]);
    $server=run(['-d','upload_tmp_dir='.realpath(ROOT.'/storage/imports'),'-S',$address,'tests/router.php'],$serverPipes,true);
    for ($i=0;$i<50;$i++) {
        $probe=@stream_socket_client('tcp://'.$address,$errno,$errstr,.1);
        if ($probe) { fclose($probe); break; }
        usleep(50000);
    }
    $admin=signIn('admin','adminprueba',$secret);
    $control=[];
    check(http('/control/',$control)[0]===303,'ruta de control protegida');
    http('/',$control);
    [$status,,$headers]=http('/',$control,['codigo'=>'CONTROLPRUEBA']);
    check($status===303 && str_ends_with($headers['location'],'/control/pin'),'modo de pruebas aislado exige PIN');
    check(http('/control/pin',$control)[0]===200,'desafío de PIN');
    [$status,,$headers]=http('/control/pin',$control,['pin'=>'00000000']);
    check($status===303 && str_ends_with($headers['location'],'/control/pin'),'PIN inválido');
    check(http('/control/pin',$control,['pin'=>$pin])[0]===303 && http('/control/',$control)[0]===200,'acceso con PIN y sesión');
    $visitor=[];
    check(http('/admin/historial',$control)[0]===403 && http('/api/estadisticas',$control)[0]===403,'restricciones de roles');
    check(http('/api/buscar',$visitor,['modo'=>'qr','valor'=>'x'],true)[0]===403,'protección CSRF');
    check(apiTest('graduandos',$admin,['consulta'=>'Ana'])[0]===403,'buscador exclusivo de control');

    $book=new \PhpOffice\PhpSpreadsheet\Spreadsheet();
    $book->getActiveSheet()->setTitle('Notas')->setCellValue('A1','Datos sintéticos');
    $sheet=$book->createSheet()->setTitle('Padrón');
    $sheet->fromArray([
        ['DNI','Nombres','Escuela profesional','Apellido paterno','Apellido materno','Código universitario','Celular'],
        [123,'Ana','Escuela ficticia','Prueba','Uno','000001','900000000'],
        ['00000124','Eva',null,'Prueba','Dos','000002','900000000'],
        ['00000125','Leo',null,'Prueba','Tres','000003','900000000'],
        ['00000126','Sol',null,'Prueba','Cuatro','000003','900000000'],
        ['00000125','Paz',null,'Prueba','Cinco','000 005','900000000'],
        ['123',null,null,'Prueba','Seis','000006','900000000'],
    ],null,'A4');
    $sheet->mergeCells('C5:C10')->getStyle('A5')->getNumberFormat()->setFormatCode('00000000');
    $fixture=ROOT.'/storage/imports/test-'.bin2hex(random_bytes(12)).'.xlsx';
    (new \PhpOffice\PhpSpreadsheet\Writer\Xlsx($book))->save($fixture);
    $inspect=inspectExcel($fixture);
    check(count($inspect['hojas'])===2 && count($inspect['filas'])===6 && $inspect['filas'][0]['datos']['codigo_universitario']==='000001'
        && !array_key_exists('dni',$inspect['filas'][0]['datos'])
        && $inspect['filas'][1]['datos']['escuela_profesional']==='Escuela ficticia','lectura de hojas, encabezados, ceros y combinadas');
    check(count(array_filter($inspect['filas'],fn($row)=>$row['motivos']))===4,'duplicados, códigos inválidos y nombres ausentes');
    check(http('/admin/importacion',$admin,[],false,$fixture)[0]===303,'carga multipart');
    check(str_contains(http('/admin/importacion',$admin)[1],'6 registros'),'vista previa');
    check(http('/admin/importacion',$admin,['accion'=>'confirmar'])[0]===303,'confirmación de importación');
    $storedFiles=query('SELECT archivo FROM importaciones')->fetchAll(PDO::FETCH_COLUMN);
    check((int)query('SELECT COUNT(*) FROM graduandos')->fetchColumn()===2 &&
        (int)query('SELECT COUNT(*) FROM observaciones_padron')->fetchColumn()===4,'persistencia de válidos y observados');
    try { confirmImport($storedFiles[0],$adminId); check(false,'reimportación'); }
    catch (Rejection $error) { check($error->getCode()===409,'reimportación bloqueada'); }
    check(!identity('000001'),'sin pases activos antes de autorización');
    $people=query('SELECT * FROM graduandos ORDER BY id')->fetchAll();
    foreach ($people as $person) {
        $payload=array_intersect_key($person,FIELDS)+['id'=>(string)$person['id'],'estado'=>'autorizado'];
        check(http('/admin/graduando',$admin,$payload)[0]===303,'autorización administrativa auditada');
    }
    check((int)query('SELECT COUNT(*) FROM pases_qr')->fetchColumn()===2,'emisión automática al autorizar');
    check(transaction(fn()=>issueMissingPasses(event(true)))===0,'emisión masiva idempotente');
    http('/',$visitor);
    check(http('/',$visitor,['codigo'=>'000001'])[0]===303
        && http('/pase',$visitor)[0]===200,'consulta del pase antes de abrir las puertas');
    check(http('/control/',$visitor)[0]===303,'graduando normal sin acceso a control');
    check(apiTest('buscar',$control,['modo'=>'codigo','valor'=>'000001'])[1]['pase']['estado']==='cerrado','ficha visible sin ingresos antes del evento');
    $settings=['nombre'=>'Ceremonia de prueba','fecha'=>'','lugar'=>'','aforo'=>'6','reservados'=>'1','invitados'=>'3','estado'=>'activo'];
    check(http('/admin/evento',$admin,$settings)[0]===303,'configuración del evento');
    http('/',$visitor);
    check(http('/',$visitor,['codigo'=>'INEXISTENTE'])[0]===303 &&
        str_contains(http('/',$visitor)[1],'No se pudo recuperar'),'consulta inválida genérica');
    check(http('/',$visitor,['codigo'=>'000001'])[0]===303 && http('/pase',$visitor)[0]===200,'consulta válida por código');
    [$code,$png]=http('/pase/qr?descargar=1',$visitor);
    check($code===200 && str_starts_with($png,"\x89PNG"),'generación QR PNG');
    $pass=passFor((int)$people[0]['id']);
    check(http('/pase/qr',$visitor)[1]===$png,'recuperación del mismo QR');
    $qrReader=new \chillerlan\QRCode\QRCode();
    check($qrReader->readFromBlob($png)->data===$pass['token_seguro'],'decodificación del QR y token opaco');
    $other=passFor((int)$people[1]['id']);
    foreach (['An Prue','Uno','00000'] as $term) {
        [$status,$matches]=apiTest('graduandos',$control,['consulta'=>$term]);
        check($status===200 && in_array('000001',array_column($matches['resultados'],'codigo_universitario'),true)
            && !isset($matches['resultados'][0]['dni'],$matches['resultados'][0]['token_seguro']),'búsqueda parcial '.$term);
    }
    check(apiTest('buscar',$control,['modo'=>'qr','valor'=>str_repeat('f',64)])[0]===404,'QR inválido');
    foreach ([1,2] as $repeat) {
        check(apiTest('buscar',$control,['modo'=>'qr','valor'=>$pass['token_seguro']])[0]===200,'escaneo válido '.$repeat);
    }
    check(stats(event())['Ingresos confirmados']===0,'escaneos sin confirmación no crean ingresos');
    $key=operationKey();
    [$status,$payload]=admission($control,(int)$pass['id'],'graduando',1,$key);
    check($status===200 && $payload['pase']['disponibles']===3,'ingreso del graduando');
    check(admission($control,(int)$pass['id'],'graduando',1,$key)[1]['operacion']['id']===$payload['operacion']['id'],'reintento idempotente');
    check(admission($control,(int)$pass['id'],'graduando',1)[0]===409,'segundo ingreso personal rechazado');
    check(apiTest('operacion',$control,['operacion'=>$key])[1]['operacion']['id']===$payload['operacion']['id'],'recuperación tras respuesta perdida');
    check(apiTest('operacion',$control,['operacion'=>operationKey()])[1]['operacion']===null,'consulta de una operación sin confirmar');
    foreach ([-1,0,1.5,'2.0',5] as $invalid) {
        check(admission($control,(int)$pass['id'],'invitado',$invalid)[0]===422,'cantidad inválida '.json_encode($invalid));
    }
    check(admission($control,(int)$pass['id'],'invitado',1)[1]['pase']['disponibles']===2,'registro de un invitado');
    $scan=apiTest('buscar',$control,['modo'=>'qr','valor'=>$pass['token_seguro']])[1]['pase'];
    $manual=apiTest('buscar',$control,['modo'=>'codigo','valor'=>'000001'])[1]['pase'];
    check($scan===$manual && $manual['disponibles']===2,'búsqueda manual y QR comparten ficha y saldo');
    check(admission($control,(int)$pass['id'],'invitado',2)[1]['pase']['disponibles']===0,'entrada simultánea de dos invitados');
    check(admission($control,(int)$pass['id'],'invitado',1)[1]['mensaje']==='INVITACIONES AGOTADAS','cuarto invitado rechazado');
    check(admission($control,(int)$other['id'],'invitado',3)[0]===409,'bloqueo por aforo incluyendo reserva');
    $settings['aforo']='12';
    http('/admin/evento',$admin,$settings);
    $group=admission($control,(int)$other['id'],'invitado',3);
    check($group[0]===200 && $group[1]['pase']['personal']===0,'tres invitados antes del graduando');
    $arrivalId=$group[1]['operacion']['id'];
    check(http('/admin/historial',$control,['id'=>(string)$arrivalId,'motivo'=>'Prueba'])[0]===403,'personal sin permiso de corrección');
    check(http('/admin/historial',$admin,['id'=>(string)$arrivalId,'motivo'=>'Corrección ficticia'])[0]===303 &&
        one("SELECT id FROM auditoria WHERE accion='anular' AND entidad_id=?",[$arrivalId])!==null,'corrección conservada en auditoría');
    check(admission($control,(int)$other['id'],'invitado',2)[1]['pase']['disponibles']===1,'saldo restaurado al corregir');
    $results=raceAdmissions([[$other['id'],operationKey()],[$other['id'],operationKey()]],$controlId);
    check($results===['INVITACIONES AGOTADAS','accepted'],'dos procesos compiten por el último cupo');
    [$status,$statsBody]=http('/api/estadisticas',$admin);
    check($status===200 && json_decode($statsBody,true)['estadisticas']['Ingresos confirmados']===7,'estadísticas tras corrección y concurrencia');
    [$status,$listing]=http('/admin/graduandos?q=000001&asistencia=1&invitados=3&disponibles=0',$admin);
    check($status===200 && str_contains($listing,'Ana Prueba Uno'),'filtros del padrón');
    foreach (['padron','asistentes','pendientes','invitados','escuelas','historial','evento'] as $type) {
        [$status,$csv]=http('/admin/exportar?tipo='.$type.'&formato=csv',$admin);
        check($status===200 && str_starts_with($csv,"\xEF\xBB\xBF"),'CSV '.$type);
    }
    [$status,$xlsx]=http('/admin/exportar?tipo=padron&formato=xlsx',$admin);
    check($status===200 && str_starts_with($xlsx,"PK\x03\x04"),'exportación XLSX');
    $settings['aforo']='9';
    check(http('/admin/evento',$admin,$settings)[0]===303,'un solo cupo global restante');
    $pending=[];
    foreach (['00000127','00000128'] as $dni) {
        $id=createPerson(['codigo_universitario'=>'TEST'.$dni,'dni'=>$dni,'nombres'=>'Persona',
            'apellido_paterno'=>'Ficticia','apellido_materno'=>'Prueba','escuela_profesional'=>'Escuela ficticia']);
        query("UPDATE graduandos SET estado='autorizado' WHERE id=?",[$id]);
        $pending[]=$id;
    }
    check(transaction(fn()=>issueMissingPasses(event(true)))===2,'emisión masiva para dos graduandos autorizados sin pase');
    $pending=array_map(fn($id)=>passFor($id)['id'],$pending);
    $duplicate=operationKey();
    check(raceAdmissions([[$pending[0],$duplicate],[$pending[0],$duplicate]],$controlId)===['accepted','accepted']
        && stats(event())['Ingresos confirmados']===8,'doble clic simultáneo aplica una sola operación');
    $used=operation($duplicate,$controlId);
    voidAdmission((int)$used['id'],$adminId,'Prueba ficticia de aforo simultáneo');
    $results=raceAdmissions([[$pending[0],operationKey()],[$pending[1],operationKey()]],$controlId);
    check($results===['Aforo insuficiente. Cupos restantes: 0','accepted'],'dos pases compiten por el último cupo global');
    $groupId=createPerson(['codigo_universitario'=>'GRUPOFICTICIO','nombres'=>'Prueba','apellido_paterno'=>'Grupo',
        'apellido_materno'=>'Local','escuela_profesional'=>'Escuela ficticia']);
    query("UPDATE graduandos SET estado='autorizado' WHERE id=?",[$groupId]);
    $settings['invitados']='4';
    check(http('/admin/evento',$admin,$settings)[0]===303,'evento admite cuatro acompañantes');
    $groupPass=passFor($groupId);
    $groupKey=operationKey();
    check(admission($control,(int)$groupPass['id'],'grupo',5,$groupKey)[0]===409
        && passFor($groupId)['personal']===0 && passFor($groupId)['invitados']===0,'aforo insuficiente deja el grupo íntegro');
    $settings['aforo']='20';
    check(http('/admin/evento',$admin,$settings)[0]===303,'aforo suficiente para el grupo');
    [$status,$groupResult]=admission($control,(int)$groupPass['id'],'grupo',5,$groupKey);
    check($status===200 && $groupResult['pase']['personal']===1 && $groupResult['pase']['invitados']===4
        && $groupResult['pase']['disponibles']===0,'registro de cinco personas con un QR');
    check(admission($control,(int)$groupPass['id'],'grupo',5,$groupKey)[0]===200
        && stats(event())['Ingresos confirmados']===13,'reintento grupal no duplica ingresos');
    $guestId=createPerson(['codigo_universitario'=>'INVITADOSFICTICIOS','nombres'=>'Prueba','apellido_paterno'=>'Invitados',
        'apellido_materno'=>'Local','escuela_profesional'=>'Escuela ficticia']);
    query("UPDATE graduandos SET estado='autorizado' WHERE id=?",[$guestId]);
    [$status,$guestResult]=admission($control,(int)passFor($guestId)['id'],'invitado',4);
    check($status===200 && $guestResult['pase']['personal']===0 && $guestResult['pase']['invitados']===4
        && $guestResult['pase']['disponibles']===0,'cuatro acompañantes juntos sin el graduando');
    check(http('/pase/cerrar',$visitor,[])[0]===303 && http('/pase',$visitor)[0]===303,'cierre de consulta');
} finally {
    if (is_resource($server)) {
        proc_terminate($server);
        fclose($serverPipes[1]);
        proc_close($server);
    }
    if ($fixture && is_file($fixture)) unlink($fixture);
    foreach ($storedFiles as $filename) {
        if (preg_match('/\A[a-f0-9]{64}\z/',$filename)) unlink(ROOT.'/storage/imports/'.$filename.'.xlsx');
    }
    if (is_dir($sessionDirectory)) {
        foreach (glob($sessionDirectory.'/sess_*') as $session) unlink($session);
        rmdir($sessionDirectory);
    }
    if (preg_match('/\Aupeu_asistencia_test_[a-f0-9]{12}\z/',$name)) {
        connect(false)->exec('DROP DATABASE IF EXISTS `'.$name.'`');
    }
}
