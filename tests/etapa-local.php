<?php
declare(strict_types=1);
if (PHP_SAPI!=='cli') exit(1);
require __DIR__.'/../config/bootstrap.php';
require ROOT.'/app/Services/Excel.php';

function expect(bool $ok,string $label): void {
    if (!$ok) { fwrite(STDERR,"Falló: $label\n"); exit(1); }
    echo "OK $label\n";
}
function request(string $path,array &$cookies,?array $data=null,bool $json=false,array $requestHeaders=[]): array {
    $headers=[];
    $ch=curl_init(url($path));
    curl_setopt_array($ch,[CURLOPT_RETURNTRANSFER=>true,CURLOPT_TIMEOUT=>10,CURLOPT_COOKIE=>$cookies['cookie']??'',
        CURLOPT_HEADERFUNCTION=>function($ch,$line) use (&$headers,&$cookies) {
            if (preg_match('/^Set-Cookie: ([^;]+)/i',$line,$m)) $cookies['cookie']=$m[1];
            if (stripos($line,'Location: ')===0) $headers['location']=trim(substr($line,10));
            return strlen($line);
        }]);
    if ($data!==null) {
        if ($json) {
            $requestHeaders[]='Content-Type: application/json';
            $requestHeaders[]='X-CSRF-Token: '.($cookies['csrf']??'');
            curl_setopt($ch,CURLOPT_POSTFIELDS,json_encode($data,JSON_THROW_ON_ERROR));
        } else {
            curl_setopt($ch,CURLOPT_POSTFIELDS,http_build_query($data+['csrf'=>$cookies['csrf']??'']));
        }
    }
    if ($requestHeaders) curl_setopt($ch,CURLOPT_HTTPHEADER,$requestHeaders);
    $body=curl_exec($ch);
    $status=curl_getinfo($ch,CURLINFO_RESPONSE_CODE);
    curl_close($ch);
    if (is_string($body) && preg_match('/name="csrf-token" content="([^"]+)"/',$body,$m)) $cookies['csrf']=$m[1];
    return [$status,$body?:'',$headers['location']??''];
}
$code=$argv[1]??'';
expect(config('APP_ENV')==='local' && config('CONTROL_LOCAL_TEST')==='1' && $code!=='','configuración local explícita');
$visitor=[];
[$status,$portal]=request('',$visitor);
expect($status===200 && str_contains($portal,'Campus Tarapoto') && str_contains($portal,'logo-upeu.svg')
    && str_contains($portal,'name="codigo"') && !str_contains($portal,'name="dni"')
    && !str_contains($portal,'href="'.url('control')),'portada HTTP de código único y marca oficial');
expect(request('control/',$visitor)[0]===303 && request('api/resumen-control',$visitor)[0]===403,'panel y API bloquean sesiones anónimas');
$forwarded=[];
request('',$forwarded);
expect(request('',$forwarded,['codigo'=>$code],false,['X-Forwarded-For: 192.0.2.9'])[2]===url('control/pin')
    && request('control/',$forwarded)[0]===303,'petición reenviada exige PIN y no abre el panel');
expect(request('',$visitor,['codigo'=>'ZZINEXISTENTETEST'])[2]===url()
    && str_contains(request('',$visitor)[1],'No se pudo recuperar'),'consulta inexistente rechazada con mensaje genérico');
$before=$visitor['cookie'];
expect(request('',$visitor,['codigo'=>$code])[2]===url('control/'),'código especial dirige al panel de pruebas');
expect($before!==$visitor['cookie'],'la sesión especial se regenera');
[$status,$panel]=request('control/',$visitor);
expect($status===200 && str_contains($panel,'Control de asistencia') && str_contains($panel,'Cerrar panel'),'panel local autorizado');
$student=one("SELECT codigo_universitario,escuela_profesional,estado FROM graduandos WHERE codigo_universitario<>? AND estado='pendiente' ORDER BY id LIMIT 1",[$code]);
expect($student!==null,'estudiante real pendiente consultable en MariaDB');
[$status,$json]=request('api/graduandos',$visitor,['consulta'=>$student['codigo_universitario']],true);
$matches=json_decode($json,true,512,JSON_THROW_ON_ERROR)['resultados']??[];
expect($status===200 && in_array($student['codigo_universitario'],array_column($matches,'codigo_universitario'),true),'buscador encuentra el código real');
[$status,$json]=request('api/buscar',$visitor,['modo'=>'codigo','valor'=>$student['codigo_universitario']],true);
$detail=json_decode($json,true,512,JSON_THROW_ON_ERROR)['pase']??[];
expect($status===200 && ($detail['estado']??'')==='pendiente' && $detail['escuela_profesional']===$student['escuela_profesional'],'ficha real consultable con ingreso deshabilitado');
expect(request('api/salir',$visitor,[])[0]===303 && request('control/',$visitor)[0]===303,'Cerrar panel invalida el acceso');
$book=one("SELECT archivo FROM importaciones i JOIN auditoria a ON a.entidad='importaciones' AND a.entidad_id=i.id
    WHERE a.accion='importar_inicial' ORDER BY i.id DESC LIMIT 1");
expect(request('storage/imports/'.$book['archivo'].'.xlsx',$visitor)[0]===403,'Excel real bloqueado por Apache');
$source=inspectExcel(ROOT.'/storage/imports/'.$book['archivo'].'.xlsx');
$valid=array_filter($source['filas'],fn($row)=>$row['motivos']===[]);
expect(count($valid)===(int)query('SELECT COUNT(*) FROM graduandos')->fetchColumn()
    && count(array_filter($valid,fn($row)=>$row['existente']))===count($valid),'filas válidas coinciden con los cinco campos en MariaDB');
expect(str_contains(request('public/assets/img/logo-upeu.svg',$visitor)[1],'<svg'),'logotipo SVG servido localmente');
echo json_encode(['padron'=>(int)query('SELECT COUNT(*) FROM graduandos')->fetchColumn(),
    'escuelas_en_padron'=>(int)query('SELECT COUNT(DISTINCT escuela_profesional) FROM graduandos')->fetchColumn(),
    'observados'=>(int)query('SELECT COUNT(*) FROM observaciones_padron WHERE revisado IS NULL')->fetchColumn(),
    'autorizados'=>(int)query("SELECT COUNT(*) FROM graduandos WHERE estado='autorizado'")->fetchColumn(),
    'pases'=>(int)query('SELECT COUNT(*) FROM pases_qr')->fetchColumn(),
    'ingresos'=>(int)query('SELECT COUNT(*) FROM ingresos')->fetchColumn()],JSON_THROW_ON_ERROR),PHP_EOL;
