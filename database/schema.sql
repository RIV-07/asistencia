CREATE TABLE IF NOT EXISTS eventos (
 id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY, nombre VARCHAR(160) NOT NULL,
 fecha DATETIME NULL, lugar VARCHAR(160) NOT NULL DEFAULT '',
 aforo_maximo INT UNSIGNED NULL, cupos_reservados_personal INT UNSIGNED NOT NULL DEFAULT 0,
 limite_invitados TINYINT UNSIGNED NOT NULL DEFAULT 4 CHECK (limite_invitados <= 4),
 estado ENUM('activo','cerrado') NOT NULL DEFAULT 'cerrado',
 created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
 CHECK (aforo_maximo IS NULL OR cupos_reservados_personal <= aforo_maximo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS graduandos (
 id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY, codigo_universitario VARCHAR(32) NOT NULL UNIQUE,
 nombres VARCHAR(160) NOT NULL, apellido_paterno VARCHAR(100) NOT NULL,
 apellido_materno VARCHAR(100) NOT NULL, escuela_profesional VARCHAR(160) NOT NULL,
 estado ENUM('pendiente','autorizado','bloqueado') NOT NULL DEFAULT 'pendiente',
 created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
 INDEX (escuela_profesional, estado)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS usuarios (
 id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY, nombres VARCHAR(160) NOT NULL,
 usuario VARCHAR(64) NOT NULL UNIQUE, password_hash VARCHAR(255) NOT NULL,
 rol ENUM('administrador','control') NOT NULL, estado ENUM('activo','inactivo') NOT NULL DEFAULT 'activo',
 created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS accesos_control (
 id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY, usuario_id INT UNSIGNED NOT NULL UNIQUE,
 codigo_autorizado VARCHAR(32) NOT NULL UNIQUE, pin_hash VARCHAR(255) NULL,
 estado ENUM('activo','inactivo') NOT NULL DEFAULT 'activo', created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 FOREIGN KEY (usuario_id) REFERENCES usuarios(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS pases_qr (
 id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY, graduando_id INT UNSIGNED NOT NULL, evento_id INT UNSIGNED NOT NULL,
 token_seguro CHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL UNIQUE,
 limite_invitados TINYINT UNSIGNED NOT NULL CHECK (limite_invitados <= 4),
 estado ENUM('activo','revocado') NOT NULL DEFAULT 'activo',
 created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
 UNIQUE (graduando_id, evento_id), UNIQUE (id, evento_id),
 FOREIGN KEY (graduando_id) REFERENCES graduandos(id), FOREIGN KEY (evento_id) REFERENCES eventos(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS ingresos (
 id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, pase_id INT UNSIGNED NOT NULL, evento_id INT UNSIGNED NOT NULL,
 usuario_id INT UNSIGNED NOT NULL, tipo_ingreso ENUM('graduando','invitado') NOT NULL,
 cantidad TINYINT UNSIGNED NOT NULL, identificador_operacion CHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL UNIQUE,
 estado ENUM('confirmado','anulado') NOT NULL DEFAULT 'confirmado', fecha_hora TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 observaciones VARCHAR(500) NULL,
 personal_confirmado INT UNSIGNED AS (IF(tipo_ingreso='graduando' AND estado='confirmado', pase_id, NULL)) STORED UNIQUE,
 CHECK ((tipo_ingreso='graduando' AND cantidad=1) OR (tipo_ingreso='invitado' AND cantidad BETWEEN 1 AND 4)),
 FOREIGN KEY (pase_id, evento_id) REFERENCES pases_qr(id, evento_id), FOREIGN KEY (usuario_id) REFERENCES usuarios(id),
 INDEX (evento_id, estado, tipo_ingreso), INDEX (pase_id, estado, tipo_ingreso)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS auditoria (
 id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, usuario_id INT UNSIGNED NULL,
 accion VARCHAR(60) NOT NULL, entidad VARCHAR(60) NOT NULL, entidad_id BIGINT UNSIGNED NULL,
 datos_anteriores JSON NULL, datos_nuevos JSON NULL, fecha_hora TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 FOREIGN KEY (usuario_id) REFERENCES usuarios(id), INDEX (entidad, entidad_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS intentos (
 clave CHAR(64) CHARACTER SET ascii COLLATE ascii_bin PRIMARY KEY,
 cantidad INT UNSIGNED NOT NULL, expira BIGINT UNSIGNED NOT NULL, INDEX (expira)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS importaciones (
 id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, huella CHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL UNIQUE,
 archivo CHAR(64) CHARACTER SET ascii NOT NULL, usuario_id INT UNSIGNED NULL, fecha_hora TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 FOREIGN KEY (usuario_id) REFERENCES usuarios(id)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS observaciones_padron (
 id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, importacion_id BIGINT UNSIGNED NOT NULL,
 hoja VARCHAR(100) NOT NULL, fila INT UNSIGNED NOT NULL, datos JSON NOT NULL, motivos JSON NOT NULL,
 revisado TIMESTAMP NULL, FOREIGN KEY (importacion_id) REFERENCES importaciones(id), INDEX (revisado)
) ENGINE=InnoDB;
INSERT IGNORE INTO eventos (id,nombre) VALUES (1,'Ceremonia de Graduación');
