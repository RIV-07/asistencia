# Control de asistencia · Graduación UPeU

Sistema de asistencia en PHP 8.2+, MariaDB/MySQL e interfaces HTML, CSS y JavaScript nativo. Usa la zona horaria `America/Lima`.

## XAMPP

1. Inicia Apache y MariaDB en XAMPP. Conserva el proyecto en `C:\xampp\htdocs\asistencia`.
2. Copia `.env.example` a `.env` si aún no existe. Ajusta la URL y las credenciales de MariaDB. La cuenta `root` sin contraseña del ejemplo corresponde únicamente a una instalación local de XAMPP.
3. Instala las bibliotecas locales y verifica las extensiones. Se requiere PDO MySQL, GD, mbstring, zip, fileinfo y las extensiones XML de PhpSpreadsheet.

   ```powershell
   composer install --no-dev --prefer-dist
   composer check-platform-reqs
   C:\xampp\php\php.exe database/install.php
   C:\xampp\php\php.exe database/install.php admin
   ```

   La última orden solicita nombre, usuario y una contraseña de 12 a 72 bytes. Ejecútala en una terminal privada. La contraseña no forma parte del comando y se guarda con `password_hash`. El instalador crea la base si la cuenta tiene permiso o utiliza la base preexistente. El [esquema SQL](database/schema.sql) se puede importar sobre una base seleccionada.

4. En [Administración](http://localhost/asistencia/admin), configura la fecha, lugar, aforo real, reserva para personal y número máximo de invitados. El evento comienza cerrado, con tres invitados por graduando y aforo sin configurar.
5. En **Graduandos**, autoriza cada ficha después de verificar la elegibilidad. Introduce el código de ese estudiante en el portal para comprobar su pase. Activa el evento desde su configuración cuando estén listas las puertas.

| Acceso | URL |
| --- | --- |
| Portal de graduandos | [localhost/asistencia](http://localhost/asistencia/) |
| Administración | [localhost/asistencia/admin](http://localhost/asistencia/admin) |
| Personal de control | Formulario del portal y código especial |

### Acceso interno

Para verificar el portal con fichas pendientes, habilita `GRADUATE_LOCAL_TEST=1` y configura `DEMO_QR_KEY` con 32 bytes aleatorios en hexadecimal dentro de `.env`. Con `APP_ENV=local`, las peticiones desde localhost pueden mostrar y descargar pases de prueba. Sus QR están marcados y quedan fuera del flujo de ingresos. Conserva `GRADUATE_LOCAL_TEST=0` en producción.

Para preparar una instalación local, configura `APP_ENV=local` y `CONTROL_LOCAL_TEST=1` en el archivo privado `.env`. Registra el código autorizado con `php database/acceso-control.php local CODIGO`. Introduce ese código en el formulario del portal. La excepción se limita a peticiones locales por loopback con un host local y sin cabeceras de reenvío.

Para producción, configura `APP_ENV=production`, `CONTROL_LOCAL_TEST=0` y HTTPS. Ejecuta `php database/acceso-control.php pin CODIGO` desde una terminal privada. Introduce el PIN cuando el comando lo solicite. MariaDB guarda su hash. Al enviar el código especial desde el portal se solicita el PIN antes de iniciar una sesión de control de una hora.

## Importación del padrón

### Carga inicial por terminal

Tras instalar el esquema, coloca el XLSX en `storage/imports/` y ejecuta:

```powershell
C:\xampp\php\php.exe database/importar-inicial.php "storage/imports/VALIDACIÓN DE CICLO 2026-2 (2).xlsx"
```

El comando guarda una copia privada identificada por su huella y carga las filas a MariaDB. Se puede repetir con el archivo de origen o con la copia privada. La huella evita registrar el mismo libro otra vez. El comando informa cifras agregadas y puede ejecutarse antes de crear la primera cuenta administrativa.

El formato original usa un encabezado combinado para las tres columnas de apellidos y nombres. Se importan las identidades válidas como pendientes de autorización y las filas ambiguas quedan en la cola de revisión. La autorización administrativa emite el pase al guardar la ficha. Al guardar la configuración del evento o repetir la carga inicial, el sistema también emite en lote los pases faltantes de graduandos ya autorizados. Cada pase conserva su token y su historial. Los graduandos autorizados pueden descargar el pase mientras el evento sigue cerrado para el personal de control.

### Actualizaciones administrativas

El importador utiliza código universitario, nombres, apellido paterno, apellido materno y escuela profesional. Aplica los rangos combinados de escuela y conserva los códigos como texto, incluidos los ceros presentes en el valor o en el formato de Excel. La consulta pública utiliza exclusivamente el código. Los DNI de la carga anterior permanecen en las columnas y registros históricos de la base preexistente por la restricción de evitar eliminaciones. El flujo vigente omite DNI y celular.

El archivo confirmado queda en `storage/imports`, con nombre aleatorio. Un libro idéntico no se importa dos veces. Los registros válidos quedan pendientes de autorización. Los observados se conservan en la cola de revisión con su hoja, fila y motivos. Al corregir una observación se crea una ficha pendiente. Si corresponde a una ficha existente, usa **Descartar fila** con un motivo y aplica las correcciones necesarias en la ficha original.

Para inspeccionar un archivo sin importar registros, coloca el XLSX en `storage/imports` y ejecuta:

```powershell
C:\xampp\php\php.exe database/inspect-padron.php "storage/imports/VALIDACIÓN DE CICLO 2026-2 (2).xlsx"
```

El comando muestra cantidades y motivos agregados y consulta los duplicados existentes en la base. Conserva el padrón y los respaldos en almacenamiento privado.

## Operación en puertas

El QR se genera localmente con un token aleatorio. La ficha aparece al escanear con cámara, pegar un QR desde un lector de teclado o seleccionar un resultado en la búsqueda parcial por nombres, apellidos y código universitario. Las tres opciones muestran la misma ficha y el mismo saldo. El encargado selecciona el tipo y confirma. Si se pierde la respuesta, el navegador conserva el identificador de la operación y permite consultar y reintentar la misma solicitud.

La transacción bloquea primero el evento y después el pase, recalcula el saldo y el aforo y confirma el ingreso una sola vez. Los ingresos confirmados son la fuente de los contadores. La reserva reduce los cupos que pueden confirmar las puertas. El histórico cuenta entradas acumuladas y no gestiona salidas.

Para corregir un ingreso, el administrador registra el motivo en **Control de ingresos**. El sistema anula el registro, recupera el saldo correspondiente y conserva la auditoría. Un pase revocado puede renovarse explícitamente desde la ficha sin borrar los ingresos asociados.

## Despliegue en Hostinger

1. En hPanel, selecciona una versión compatible de PHP y habilita las extensiones. Configura `upload_max_filesize` en al menos 5 MB y `post_max_size` por encima de ese valor para recibir el formulario completo. [Configuración de PHP](https://www.hostinger.com/support/1575755-how-to-change-the-php-version-of-your-hostinger-hosting-plan/)
2. Crea una base MariaDB/MySQL y un usuario dedicado. Usa los nombres completos asignados en hPanel. Importa `database/schema.sql` en la base seleccionada o ejecuta `php database/install.php` por SSH. [Configuración e importación de la base](https://www.hostinger.com/support/1864324-how-to-upload-and-set-up-your-database-at-hostinger/)
3. La opción preferida es configurar `public/` como raíz del sitio. Si la raíz es `public_html` fija, coloca allí el contenido de `public/`, sube `app/`, `config/`, `storage/`, `vendor/`, `database/` y `.env` al directorio inmediatamente superior y conserva las rutas relativas de `public/index.php`. Como alternativa, sube el árbol completo al directorio del sitio con el `.htaccess` de la raíz y comprueba que el hosting aplica sus reglas antes de cargar datos. Excluye los scripts `.cjs` preexistentes, `Microsoft/`, `tests/`, el padrón y los archivos locales de ejecución.
4. Instala las dependencias con Composer antes de subir `vendor/` si el hosting carece de Composer. Configura `APP_ENV=production`, `APP_URL=https://tu-dominio.example` y los valores de base de datos en `.env`. Usa el esquema relacional de base preexistente del alojamiento.
5. Da al proceso PHP permiso de escritura en `storage/imports`, `storage/logs` y `storage/sessions`. Crea el administrador por SSH con `php database/install.php admin`. Si el plan no tiene terminal SSH, crea el administrador en una instalación local aislada y migra la base de instalación mediante phpMyAdmin.
6. Activa el certificado TLS y redirige HTTP a HTTPS desde hPanel. Comprueba que la cámara funciona en un móvil real. Las IP de red local por HTTP normalmente no se consideran un contexto seguro para la cámara. Verifica las tres rutas y confirma que la raíz web devuelve 403 o 404 para `.env`, `database/schema.sql` y los datos privados. [Configuración de SSL en Hostinger](https://cdn.hostinger.com/tutorials/pdf/Guide-To-Using-Hostinger.pdf#page=19)

## Pruebas

```powershell
C:\xampp\php\php.exe tests/integration.php
C:\xampp\php\php.exe tests/apache.php
C:\xampp\php\php.exe tests/etapa-local.php CODIGO
powershell.exe -NoProfile -File tests/mobile.ps1 -BaseUrl http://localhost/asistencia
```

La primera suite inicia un servidor PHP temporal en loopback y crea una base nueva de nombre aleatorio con un padrón ficticio. Requiere permiso para crear y retirar esa base aislada. La segunda comprueba rutas, recursos públicos y restricciones de Apache usando `APP_URL`. La suite de integración no autoriza graduandos ni registra ingresos en la base operativa.

La prueba de Edge en Windows comprueba el portal y las pantallas de inicio de sesión a 320, 390 y 1366 píxeles. Guarda una captura del portal a 390 píxeles en `storage/logs/portal-mobile.png`. El ejercicio con la cámara de un móvil por HTTPS y un lector físico corresponde a la verificación en el lugar de la ceremonia.
