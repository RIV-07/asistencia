-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Servidor: 127.0.0.1
-- Tiempo de generación: 03-12-2026 a las 06:33:48
-- Versión del servidor: 10.4.32-MariaDB
-- Versión de PHP: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Base de datos: `upeu_asistencia`
--

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `accesos_control`
--

CREATE TABLE `accesos_control` (
  `id` int(10) UNSIGNED NOT NULL,
  `usuario_id` int(10) UNSIGNED NOT NULL,
  `codigo_autorizado` varchar(32) NOT NULL,
  `pin_hash` varchar(255) DEFAULT NULL,
  `estado` enum('activo','inactivo') NOT NULL DEFAULT 'activo',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `accesos_control`
--

INSERT INTO `accesos_control` (`id`, `usuario_id`, `codigo_autorizado`, `pin_hash`, `estado`, `created_at`) VALUES
(1, 1, '202116119', NULL, 'activo', '2026-12-03 02:12:38');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `auditoria`
--

CREATE TABLE `auditoria` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `usuario_id` int(10) UNSIGNED DEFAULT NULL,
  `accion` varchar(60) NOT NULL,
  `entidad` varchar(60) NOT NULL,
  `entidad_id` bigint(20) UNSIGNED DEFAULT NULL,
  `datos_anteriores` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`datos_anteriores`)),
  `datos_nuevos` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`datos_nuevos`)),
  `fecha_hora` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `auditoria`
--

INSERT INTO `auditoria` (`id`, `usuario_id`, `accion`, `entidad`, `entidad_id`, `datos_anteriores`, `datos_nuevos`, `fecha_hora`) VALUES
(1, NULL, 'importar_inicial', 'importaciones', 1, NULL, '{\"validos\":310,\"observados\":10}', '2026-12-03 01:54:26'),
(2, 1, 'configurar_acceso', 'accesos_control', 1, NULL, '{\"pin_configurado\":false}', '2026-12-03 02:12:38'),
(3, NULL, 'importar_inicial', 'importaciones', 2, NULL, '{\"validos\":318,\"observados\":2,\"nuevos\":8,\"lote_anterior\":1}', '2026-12-03 02:13:00'),
(4, 1, 'acceso_prueba_local', 'accesos_control', 1, NULL, NULL, '2026-12-03 02:15:16'),
(5, 1, 'acceso_prueba_local', 'accesos_control', 1, NULL, NULL, '2026-12-03 02:15:33'),
(6, 1, 'acceso_prueba_local', 'accesos_control', 1, NULL, NULL, '2026-12-03 02:17:40'),
(7, 1, 'acceso_prueba_local', 'accesos_control', 1, NULL, NULL, '2026-12-03 02:18:36'),
(8, 1, 'acceso_prueba_local', 'accesos_control', 1, NULL, NULL, '2026-12-03 02:23:10'),
(9, 1, 'acceso_prueba_local', 'accesos_control', 1, NULL, NULL, '2026-12-03 02:41:23'),
(10, 1, 'acceso_prueba_local', 'accesos_control', 1, NULL, NULL, '2026-12-03 02:50:21'),
(11, 1, 'acceso_prueba_local', 'accesos_control', 1, NULL, NULL, '2026-12-03 02:51:10'),
(12, 1, 'acceso_prueba_local', 'accesos_control', 1, NULL, NULL, '2026-12-03 03:28:33'),
(13, 1, 'acceso_prueba_local', 'accesos_control', 1, NULL, NULL, '2026-12-03 03:29:16'),
(14, 1, 'acceso_prueba_local', 'accesos_control', 1, NULL, NULL, '2026-12-03 03:53:05'),
(15, 1, 'acceso_prueba_local', 'accesos_control', 1, NULL, NULL, '2026-12-03 03:54:48'),
(16, 1, 'acceso_prueba_local', 'accesos_control', 1, NULL, NULL, '2026-12-03 04:07:21'),
(17, 1, 'acceso_prueba_local', 'accesos_control', 1, NULL, NULL, '2026-12-03 04:09:24'),
(18, 1, 'acceso_prueba_local', 'accesos_control', 1, NULL, NULL, '2026-12-03 04:13:48'),
(19, 1, 'acceso_prueba_local', 'accesos_control', 1, NULL, NULL, '2026-12-03 04:35:58'),
(20, 1, 'acceso_prueba_local', 'accesos_control', 1, NULL, NULL, '2026-12-03 04:51:11'),
(21, 1, 'acceso_prueba_local', 'accesos_control', 1, NULL, NULL, '2026-12-03 04:56:02'),
(22, 1, 'acceso_prueba_local', 'accesos_control', 1, NULL, NULL, '2026-12-03 05:09:51');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `eventos`
--

CREATE TABLE `eventos` (
  `id` int(10) UNSIGNED NOT NULL,
  `nombre` varchar(160) NOT NULL,
  `fecha` datetime DEFAULT NULL,
  `lugar` varchar(160) NOT NULL DEFAULT '',
  `aforo_maximo` int(10) UNSIGNED DEFAULT NULL,
  `cupos_reservados_personal` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `limite_invitados` tinyint(3) UNSIGNED NOT NULL DEFAULT 4 CHECK (`limite_invitados` <= 4),
  `estado` enum('activo','cerrado') NOT NULL DEFAULT 'cerrado',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ;

--
-- Volcado de datos para la tabla `eventos`
--

INSERT INTO `eventos` (`id`, `nombre`, `fecha`, `lugar`, `aforo_maximo`, `cupos_reservados_personal`, `limite_invitados`, `estado`, `created_at`, `updated_at`) VALUES
(1, 'Ceremonia de Graduación', NULL, '', NULL, 0, 4, 'cerrado', '2026-12-03 01:27:31', '2026-12-03 04:05:35');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `graduandos`
--

CREATE TABLE `graduandos` (
  `id` int(10) UNSIGNED NOT NULL,
  `codigo_universitario` varchar(32) NOT NULL,
  `dni` char(8) DEFAULT NULL,
  `nombres` varchar(160) NOT NULL,
  `apellido_paterno` varchar(100) NOT NULL,
  `apellido_materno` varchar(100) NOT NULL,
  `escuela_profesional` varchar(160) NOT NULL,
  `estado` enum('pendiente','autorizado','bloqueado') NOT NULL DEFAULT 'pendiente',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `graduandos`
--

INSERT INTO `graduandos` (`id`, `codigo_universitario`, `dni`, `nombres`, `apellido_paterno`, `apellido_materno`, `escuela_profesional`, `estado`, `created_at`, `updated_at`) VALUES
(1, '202220228', '71875861', 'Shirley Vanesa', 'Beltran', 'Valles', 'EP Administración - Seccion 11', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(2, '202211414', '62522615', 'Luz Mirian', 'Camizan', 'Campos', 'EP Administración - Seccion 11', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(3, '202116444', '42005332', 'Rosa Pryscilia', 'Cardenas', 'Urrelo', 'EP Administración - Seccion 11', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(4, '201912238', '42712372', 'Alaín Miguel', 'Cipra', 'Zavaleta', 'EP Administración - Seccion 11', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(5, '202211469', '46895140', 'Lady Elizabeth', 'Cubas', 'Aguilar', 'EP Administración - Seccion 11', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(6, '201321782', '43476985', 'Maly', 'Del Aguila', 'Flores', 'EP Administración - Seccion 11', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(7, '202014865', '71821387', 'Jessy Vanessa', 'Del Aguila', 'Samaniego', 'EP Administración - Seccion 11', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(8, '202212218', '48770627', 'Lleisi Medalith', 'Galindo', 'Tineo', 'EP Administración - Seccion 11', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(9, '202220232', '43427523', 'Rojana', 'Gonzáles', 'Delgado', 'EP Administración - Seccion 11', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(10, '202210498', '72232650', 'María De Lourdes', 'Huancas', 'Facundo', 'EP Administración - Seccion 11', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(11, '202210469', '71739652', 'Quinto Manuel', 'Isuiza', 'Mozombite', 'EP Administración - Seccion 11', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(12, '202211380', '44390190', 'Cecilia Karina', 'Panduro', 'Cruz', 'EP Administración - Seccion 11', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(13, '202220225', '70617306', 'Jorge Bernardo', 'Paredes', 'Ruíz', 'EP Administración - Seccion 11', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(14, '202211377', '43082697', 'Ivony', 'Paredes', 'Lozano', 'EP Administración - Seccion 11', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(15, '202220224', '75066629', 'Catherine Nivianin', 'Pinedo', 'Pisco', 'EP Administración - Seccion 11', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(16, '202212269', '74498002', 'José Carlos', 'Rinza', 'Fernández', 'EP Administración - Seccion 11', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(17, '202013844', '77415146', 'Milton', 'Rodriguez', 'Armijos', 'EP Administración - Seccion 11', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(18, '201912612', '76170826', 'Sacda Liberia', 'Rodriguez', 'Vela', 'EP Administración - Seccion 11', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(19, '202220233', '73066042', 'Shirlie Irene', 'Sangama', 'Fasabi', 'EP Administración - Seccion 11', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(20, '201811582', '46225874', 'Jorge Arturo', 'Serquén', 'Falen', 'EP Administración - Seccion 11', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(21, '202210497', '71057986', 'Zulema Esmeralda', 'Silva', 'Jimenez', 'EP Administración - Seccion 11', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(22, '202220230', '75008832', 'Heidy Rubí', 'Tuesta', 'Marín', 'EP Administración - Seccion 11', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(23, '201521103', '75224942', 'Marian Scarleth', 'Espinoza', 'Trauco', 'EP Administración - Seccion 11', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(24, '201620067', '75627909', 'Ezequiel Rotlan', 'Sánchez', 'Mena', 'EP Administración - Seccion 11', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(25, '202116451', '71887276', 'Giancarlo Renato', 'Tapullima', 'Vela', 'EP Administración - Seccion 11', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(26, '201610950', '74746022', 'Lady Mishel', 'Morales', 'Pinchi', 'EP Administración - Seccion 11', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(27, '202220211', '71228678', 'Silvia Elizabeth', 'Pizango', 'Camán', 'EP Administración - Seccion 11', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(28, '202212296', '77153948', 'Nilton César', 'Apaestegui', 'Cubas', 'EP Administración - Mención : Gestión Empresaríal', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(29, '202212350', '73148162', 'Angela Lorena', 'Barboza', 'Fernandez', 'EP Administración - Mención : Gestión Empresaríal', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(30, '202210734', '71376625', 'Luz Noemi', 'Bartra', 'Paredes', 'EP Administración - Mención : Gestión Empresaríal', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(31, '202014351', '70157776', 'Alessandra', 'Bernales', 'Córdova', 'EP Administración - Mención : Gestión Empresaríal', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(32, '202212180', '75373670', 'Jose Daniel', 'Carmona', 'Tejada', 'EP Administración - Mención : Gestión Empresaríal', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(33, '202211372', '75440744', 'Josue Eduardo', 'Castillo', 'Neira', 'EP Administración - Mención : Gestión Empresaríal', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(34, '201812239', '72447967', 'Jose Cristian', 'Conde', 'Huaman', 'EP Administración - Mención : Gestión Empresaríal', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(35, '202211249', '71695767', 'Daniela Fernanda', 'Cortegana', 'Abad', 'EP Administración - Mención : Gestión Empresaríal', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(36, '202020313', '71961598', 'Sergio Jack', 'Del Aguila', 'Linares', 'EP Administración - Mención : Gestión Empresaríal', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(37, '202211269', '73217130', 'Maria Esther', 'Delgado', 'Requejo', 'EP Administración - Mención : Gestión Empresaríal', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(38, '202211376', '77344155', 'Jhoane', 'Escobedo', 'Ortiz', 'EP Administración - Mención : Gestión Empresaríal', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(39, '202014813', '72374048', 'Reyshell Gianella', 'Fasabi', 'Garate', 'EP Administración - Mención : Gestión Empresaríal', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(40, '202211069', '75856466', 'Brighit Mirelly', 'Fernandez', 'Chumacero', 'EP Administración - Mención : Gestión Empresaríal', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(41, '202010703', '74249728', 'Raquel Katherine', 'Garcia', 'Quiroz', 'EP Administración - Mención : Gestión Empresaríal', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(42, '202212221', '74686324', 'Marycielo', 'Gonzales', 'Hidalgo', 'EP Administración - Mención : Gestión Empresaríal', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(43, '202116943', '61598703', 'Pedro Enrrique', 'Gonzales', 'Cabanillas', 'EP Administración - Mención : Gestión Empresaríal', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(44, '202121389', '75063529', 'Abner', 'Heredia', 'Toro', 'EP Administración - Mención : Gestión Empresaríal', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(45, '202123170', '74435489', 'Mayely', 'Hernandez', 'Castillo', 'EP Administración - Mención : Gestión Empresaríal', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(46, '202211263', '60484884', 'Yuliza Smith', 'Idrogo', 'Carrasco', 'EP Administración - Mención : Gestión Empresaríal', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(47, '202211065', '74442358', 'Josué David', 'Jiménez', 'Macedo', 'EP Administración - Mención : Gestión Empresaríal', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(48, '202220212', '71503877', 'Christian Ivan', 'López', 'Montalvo', 'EP Administración - Mención : Gestión Empresaríal', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(49, '202210735', '71636296', 'Yulisa', 'Lulimache', 'Chingo', 'EP Administración - Mención : Gestión Empresaríal', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(50, '202212257', '70580437', 'Noelia Nathaly', 'Navarro', 'Torres', 'EP Administración - Mención : Gestión Empresaríal', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(51, '201612503', '71087768', 'Walter Nilton', 'Navarro', 'Gamonal', 'EP Administración - Mención : Gestión Empresaríal', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(52, '202100255', '71724726', 'Carlos Manuel', 'Olivera', 'Vallejos', 'EP Administración - Mención : Gestión Empresaríal', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(53, '202210733', '71224992', 'Orfelinda', 'Paico', 'Ramirez', 'EP Administración - Mención : Gestión Empresaríal', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(54, '202213100', '71064252', 'Marco Antonio', 'Peralta', 'Quispe', 'EP Administración - Mención : Gestión Empresaríal', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(55, '202118552', '74450599', 'Mel Samira', 'Portilla', 'Vidal', 'EP Administración - Mención : Gestión Empresaríal', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(56, '202210334', '77132544', 'Maricielo', 'Quintana', 'Guevara', 'EP Administración - Mención : Gestión Empresaríal', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(57, '202212227', '75707986', 'Abel', 'Ramirez', 'Cardenas', 'EP Administración - Mención : Gestión Empresaríal', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(58, '202211316', '73422958', 'Jinly Marisol', 'Rodriguez', 'Garay', 'EP Administración - Mención : Gestión Empresaríal', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(59, '202121258', '72742662', 'Luz Neri', 'Rojas', 'Huamán', 'EP Administración - Mención : Gestión Empresaríal', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(60, '202210732', '75767399', 'Anderson', 'Salazar', 'Vega', 'EP Administración - Mención : Gestión Empresaríal', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(61, '202211275', '72577374', 'Jenifer Natalia', 'Sánchez', 'Paredes', 'EP Administración - Mención : Gestión Empresaríal', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(62, '202210871', '75836170', 'Dilma Liset', 'Sanchez', 'Heredia', 'EP Administración - Mención : Gestión Empresaríal', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(63, '202210390', '73677259', 'Kattia Marcela', 'Silva', 'Potenciano', 'EP Administración - Mención : Gestión Empresaríal', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(64, '202211238', '72675501', 'Cecilia Arleth', 'Silva', 'Esquivel', 'EP Administración - Mención : Gestión Empresaríal', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(65, '201410740', '73778793', 'Roiser', 'Zoto', 'Sanchez', 'EP Administración - Mención : Gestión Empresaríal', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(66, '202211634', '61081692', 'Max Joel', 'Tapullima', 'Dávila', 'EP Administración - Mención : Gestión Empresaríal', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(67, '202115610', '76019185', 'Jordy Jesús', 'Téran', 'Amambal', 'EP Administración - Mención : Gestión Empresaríal', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(68, '202211332', '76008931', 'Yeysi Yessdel', 'Vasquez', 'Salazar', 'EP Administración - Mención : Gestión Empresaríal', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(69, '202100034', '74586068', 'Thania Vanessa', 'Villanueva', 'Bobadilla', 'EP Administración - Mención : Gestión Empresaríal', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(70, '202212337', '75076557', 'Jhan Marco', 'Yoplac', 'Salazar', 'EP Administración - Mención : Gestión Empresaríal', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(71, '202115613', '71640750', 'César Alexander', 'Alfaro', 'Sinarahua', 'EP de Contabilidad y Gestión Tributaria', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(72, '202121587', '73698292', 'Sandy Rosbith', 'Baca', 'Mendoza', 'EP de Contabilidad y Gestión Tributaria', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(73, '202210453', '71376615', 'Luz Almendra', 'Bartra', 'Paredes', 'EP de Contabilidad y Gestión Tributaria', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(74, '202212191', '76056118', 'Yeferson Javier', 'Becerra', 'Carrero', 'EP de Contabilidad y Gestión Tributaria', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(75, '202116123', '75088269', 'Nelly Brizeth', 'Becerril', 'Sopla', 'EP de Contabilidad y Gestión Tributaria', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(76, '202210421', '71342078', 'Fernanda Malú', 'Boyer', 'Rojas', 'EP de Contabilidad y Gestión Tributaria', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(77, '202210355', '71593360', 'Jose Dario Roberto', 'Cabello', 'Marin', 'EP de Contabilidad y Gestión Tributaria', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(78, '202211251', '73595542', 'Alvaro Aridaid', 'Carranza', 'Cieza', 'EP de Contabilidad y Gestión Tributaria', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(79, '202211365', '76730927', 'Deysi Liseth', 'Carrasco', 'Cruz', 'EP de Contabilidad y Gestión Tributaria', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(80, '202211068', '73948170', 'Rose Nathalie', 'Chuquilin', 'Vasquez', 'EP de Contabilidad y Gestión Tributaria', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(81, '202212179', '61081603', 'Karla Veronica', 'Elera', 'Julca', 'EP de Contabilidad y Gestión Tributaria', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(82, '202212279', '81569329', 'Abraham', 'Falcon', 'Pasmiño', 'EP de Contabilidad y Gestión Tributaria', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(83, '202210449', '74932659', 'Sashenka Lisbeth', 'Flores', 'Gómez', 'EP de Contabilidad y Gestión Tributaria', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(84, '202116126', '73868486', 'Victor Jean Pierre', 'Gomez', 'Orosco', 'EP de Contabilidad y Gestión Tributaria', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(85, '202211276', '71891037', 'Sintia Carola', 'Hoyos', 'Ribadeneyra', 'EP de Contabilidad y Gestión Tributaria', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(86, '202121705', '70575757', 'Gesli Nallely', 'Huamán', 'Bacalla', 'EP de Contabilidad y Gestión Tributaria', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(87, '202011922', '75909377', 'Martha', 'Huayac', 'Aguilar', 'EP de Contabilidad y Gestión Tributaria', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(88, '201912310', '72934511', 'Keith Collins', 'Paredes', 'Ushiñahua', 'EP de Contabilidad y Gestión Tributaria', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(89, '202100205', '73146554', 'Liliana', 'Ramirez', 'Rengifo', 'EP de Contabilidad y Gestión Tributaria', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(90, '202211356', '77041064', 'Kiara Gabriela', 'Reátegui', 'Flores', 'EP de Contabilidad y Gestión Tributaria', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(91, '202123219', '75268665', 'Alexis Alexander', 'Rengifo', 'Davila', 'EP de Contabilidad y Gestión Tributaria', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(92, '202212715', '76188075', 'Diana Elizabeth', 'Rojas', 'Bazán', 'EP de Contabilidad y Gestión Tributaria', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(93, '202210452', '76905110', 'Geyner', 'Rojas', 'Delgado', 'EP de Contabilidad y Gestión Tributaria', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(94, '202212317', '73307693', 'Elis Omar', 'Romero', 'Chuquimango', 'EP de Contabilidad y Gestión Tributaria', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(95, '202211064', '76258446', 'Carol Giomara', 'Saavedra', 'Alanya', 'EP de Contabilidad y Gestión Tributaria', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(96, '202211313', '74239264', 'Leydi Yaqueline', 'Sánchez', 'Vásquez', 'EP de Contabilidad y Gestión Tributaria', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(97, '202212297', '75779771', 'Jose Andres', 'Umbo', 'Morales', 'EP de Contabilidad y Gestión Tributaria', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(98, '202212216', '60890307', 'Luis Angel', 'Vasquez', 'Chuquihuanga', 'EP de Contabilidad y Gestión Tributaria', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(99, '202120846', '73665378', 'Karola Dayanne', 'Vela', 'Salas', 'EP de Contabilidad y Gestión Tributaria', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(100, '202212345', '76570707', 'Rossicela Vanesa', 'Velásquez', 'Capa', 'EP de Contabilidad y Gestión Tributaria', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(101, '202211245', '77682283', 'Oscar Junior', 'Zevallos', 'Cespedes', 'EP de Contabilidad y Gestión Tributaria', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(102, '202211283', '76829240', 'Nely', 'Zurita', 'Mijahuanca', 'EP de Contabilidad y Gestión Tributaria', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(103, '202013502', '70096716', 'Dalila', 'Castillo', 'Castillo', 'EP de Contabilidad y Gestión Tributaria - Seccion 11', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(104, '202014874', '71712048', 'Marilin', 'Hernandez', 'Aspajo', 'EP de Contabilidad y Gestión Tributaria - Seccion 11', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(105, '202211404', '73686521', 'Micaela Beldad', 'Hinostroza', 'Javier', 'EP de Contabilidad y Gestión Tributaria - Seccion 11', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(106, '202212204', '60712905', 'Eudis Esperanza', 'Huancas', 'Facundo', 'EP de Contabilidad y Gestión Tributaria - Seccion 11', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(107, '202210480', '72252939', 'Luz Edith', 'Huaroc', 'Cardenas', 'EP de Contabilidad y Gestión Tributaria - Seccion 11', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(108, '202211392', '70171016', 'Pamela', 'Lazo', 'Grandez', 'EP de Contabilidad y Gestión Tributaria - Seccion 12', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(109, '202118525', '70167133', 'Daniela Lucía', 'López', 'Pisco', 'EP de Contabilidad y Gestión Tributaria - Seccion 11', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(110, '201323346', '73794688', 'Vanessa', 'Meza', 'Chanchari', 'EP de Contabilidad y Gestión Tributaria - Seccion 11', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(111, '201912469', '75687778', 'Rocío Del Pilar', 'Navarro', 'Goicochea', 'EP de Contabilidad y Gestión Tributaria - Seccion 11', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(112, '202121187', '73605963', 'Cynthia Vanessa', 'Rengifo', 'Amasifén', 'EP de Contabilidad y Gestión Tributaria - Seccion 11', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(113, '202211474', '47173268', 'Blanca', 'Rios', 'Cordova', 'EP de Contabilidad y Gestión Tributaria - Seccion 11', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(114, '202210499', '73480684', 'Lisbeth', 'Salas', 'Salas', 'EP de Contabilidad y Gestión Tributaria - Seccion 11', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(115, '202211394', '74612684', 'Gloria Esthefany', 'Sangama', 'Sangama', 'EP de Contabilidad y Gestión Tributaria - Seccion 11', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(116, '201420760', '47963395', 'Rider Jhonatan', 'Soto', 'Ruidias', 'EP de Contabilidad y Gestión Tributaria - Seccion 11', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(117, '202116998', '46474324', 'Johan Alexander', 'Valles', 'Hidalgo', 'EP de Contabilidad y Gestión Tributaria - Seccion 11', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(118, '202117515', '73198353', 'Claudia Ysabel', 'Vasquez', 'Sánchez', 'EP de Contabilidad y Gestión Tributaria - Seccion 11', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(119, '202211374', '75945969', 'Wilmer Rodrigo', 'Arrascue', 'Gastelo', 'EP Marketing y Negocios Internacionales', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(120, '202212298', '73483824', 'Mishelle Antonella', 'Castillo', 'Ramirez', 'EP Marketing y Negocios Internacionales', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(121, '201912690', '72104545', 'Angella Liceth', 'Chilcon', 'Tarrillo', 'EP Marketing y Negocios Internacionales', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(122, '202212182', '71891055', 'Gabriela Nicolle', 'Cruzalegui', 'Jugo', 'EP Marketing y Negocios Internacionales', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(123, '202211066', '71726499', 'Greys Patricia', 'Espino', 'Vela', 'EP Marketing y Negocios Internacionales', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(124, '202212166', '72793314', 'Delmhy Milena', 'Galvez', 'Llatas', 'EP Marketing y Negocios Internacionales', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(125, '202210450', '76760996', 'María De Los Angeles', 'García', 'Shapiama', 'EP Marketing y Negocios Internacionales', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(126, '202211072', '73175651', 'Elizabeth Antuanet', 'García', 'Sánchez', 'EP Marketing y Negocios Internacionales', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(127, '202118643', '71065622', 'Evelyn Rosa', 'Gavilan', 'Diaz', 'EP Marketing y Negocios Internacionales', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(128, '202211361', '73210913', 'María Fernanda', 'Greenwich', 'Réategui', 'EP Marketing y Negocios Internacionales', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(129, '201812238', '77175731', 'Magdiel Maily', 'Goicochea', 'Jibaja', 'EP Marketing y Negocios Internacionales', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(130, '202010070', '73700880', 'Luz Elena', 'Guerrero', 'Cano', 'EP Marketing y Negocios Internacionales', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(131, '202211342', '75395602', 'Grenda Thais', 'Llanos', 'Gaona', 'EP Marketing y Negocios Internacionales', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(132, '202211255', '75241996', 'Maria Julia', 'Macedo', 'Cometivos', 'EP Marketing y Negocios Internacionales', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(133, '202212171', '75922717', 'Julia Del Carmen', 'Ocaña', 'Diaz', 'EP Marketing y Negocios Internacionales', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(134, '202210352', '72450305', 'Alexandra Anthuaneth', 'Olano', 'Vallejos', 'EP Marketing y Negocios Internacionales', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(135, '202212167', '71064265', 'Sandy Sheila', 'Perez', 'Saldaña', 'EP Marketing y Negocios Internacionales', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(136, '202210374', '73751866', 'Grey Andrea', 'Ramirez', 'Pinedo', 'EP Marketing y Negocios Internacionales', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(137, '202121213', '73543947', 'Jadira Haysu', 'Ramos', 'Correa', 'EP Marketing y Negocios Internacionales', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(138, '202210414', '72870904', 'Beria Jesabel', 'Reátegui', 'Sangama', 'EP Marketing y Negocios Internacionales', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(139, '202211258', '76031191', 'Jhocser Jhan', 'Romero', 'Nuñez', 'EP Marketing y Negocios Internacionales', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(140, '202212276', '71291801', 'Andree Jameel', 'Ruiz', 'Arce', 'EP Marketing y Negocios Internacionales', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(141, '202212156', '77422658', 'Linder', 'Saboya', 'Espinoza', 'EP Marketing y Negocios Internacionales', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(142, '202212357', '73064236', 'Adith', 'Sangama', 'Perez', 'EP Marketing y Negocios Internacionales', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(143, '202117478', '73959651', 'Liliana', 'Silva', 'Arista', 'EP Marketing y Negocios Internacionales', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(144, '201310548', '74689308', 'Cindy Gheraldine', 'Soto', 'Pinedo', 'EP Marketing y Negocios Internacionales', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(145, '202212188', '74890495', 'Kiara Yadira', 'Tineo', 'GarcÍa', 'EP Marketing y Negocios Internacionales', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(146, '202212232', '60713584', 'Alex Fabricio', 'Torres', 'Pinedo', 'EP Marketing y Negocios Internacionales', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(147, '202212303', '75245779', 'Lesly Rakel', 'Vacalla', 'Medina', 'EP Marketing y Negocios Internacionales', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(148, '202210372', '73386305', 'Mell Zalet', 'Vasquez', 'Ubillaz', 'EP Marketing y Negocios Internacionales', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(149, '202212245', '74225341', 'Franco Mateo', 'Vela', 'Fasanando', 'EP Marketing y Negocios Internacionales', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(150, '202012158', '71504165', 'Diana Paola', 'Vela', 'Tello', 'EP Marketing y Negocios Internacionales', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(151, '201912616', '75599018', 'Alicia', 'Velasquez', 'Espinoza', 'EP Marketing y Negocios Internacionales', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(152, '202212152', '73100668', 'Massiel Nicole', 'Vizalote', 'Ramirez', 'EP Marketing y Negocios Internacionales', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(153, '201320819', '71494561', 'Vasthy Miluska', 'Aguilar', 'Chuquibala', 'EP Arquitectura', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(154, '202117296', '60720620', 'Jonathan', 'Castillo', 'Huaman', 'EP Arquitectura', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(155, '202210358', '72742679', 'Josué Abraham', 'Flores', 'Julca', 'EP Arquitectura', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(156, '202012060', '73697918', 'Jesus Eduardo', 'Fernandez', 'Diaz', 'EP Arquitectura', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(157, '202123255', '71865867', 'Gresly Yesmid', 'Garcia', 'Jaramillo', 'EP Arquitectura', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(158, '202121137', '74448868', 'Robinson David', 'Gomez', 'Quiroz', 'EP Arquitectura', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(159, '202210874', '73944649', 'Anthony', 'Guzman', 'Campos', 'EP Arquitectura', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(160, '202212306', '70209604', 'Cristian Esau', 'Huarcusi', 'Chipana', 'EP Arquitectura', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(161, '202212284', '76058535', 'Páris Padmé', 'Hurtado', 'Ramirez', 'EP Arquitectura', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(162, '202210370', '72169723', 'Alisson Milagros', 'Miranda', 'Soplin', 'EP Arquitectura', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(163, '202211289', '70781620', 'Lisbeth', 'Montero', 'Linares', 'EP Arquitectura', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(164, '202123159', '75058523', 'Marleny Hilda', 'Pintado', 'Córdova', 'EP Arquitectura', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(165, '202115614', '74969540', 'Luis Arturo', 'Prado', 'Fernandez', 'EP Arquitectura', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(166, '202011766', '77014529', 'Maykol Ulises', 'Rangel', 'Castillo', 'EP Arquitectura', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(167, '202123175', '77440593', 'Shirley Dayana', 'Romero', 'Guevara', 'EP Arquitectura', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(168, '202211267', '77494837', 'Jesus Mayeline', 'Romero', 'Soria', 'EP Arquitectura', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(169, '202118573', '74963899', 'Carlos Humberto', 'Saavedra', 'Muñoz', 'EP Arquitectura', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(170, '202212314', '73367561', 'Wendhy Jhonica', 'Soncco', 'Mendoza', 'EP Arquitectura', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(171, '202011768', '71197863', 'Edwin Jhonson', 'Vasquez', 'Cervera', 'EP Arquitectura', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(172, '202212150', '48608067', 'Jean Marcos', 'Vásquez', 'Barboza', 'EP Arquitectura', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(173, '202010387', '72793307', 'Teddy Britman', 'Villanueva', 'Tenorio', 'EP Arquitectura', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(174, '202220157', '73971547', 'Bruno Esteban', 'Villoslada', 'Romero', 'EP Arquitectura', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(175, '202320359', '74119080', 'Jeremy Frank', 'Alvarado', 'Diaz', 'EP Ingeniería Ambiental', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(176, '202211071', '73436121', 'José Leandro', 'Alvarez', 'García', 'EP Ingeniería Ambiental', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(177, '202210342', '72759953', 'André Josué', 'Baca', 'Cáceres', 'EP Ingeniería Ambiental', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(178, '202213135', '60533758', 'Ivan Jhunior', 'Bazan', 'Mendoza', 'EP Ingeniería Ambiental', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(179, '202123147', '70351093', 'Joselyn Jofanny', 'Caballero', 'Solier', 'EP Ingeniería Ambiental', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(180, '202123171', '71999686', 'Marisol', 'Cachique', 'Sangama', 'EP Ingeniería Ambiental', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(181, '201810735', '70350386', 'Brad Jhacson', 'Cárdenas', 'Diaz', 'EP Ingeniería Ambiental', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(182, '202220162', '71339000', 'Jina Maylí', 'Chávez', 'Vasquez', 'EP Ingeniería Ambiental', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(183, '202220204', '71596979', 'Angel Matías', 'Chota', 'Armas', 'EP Ingeniería Ambiental', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(184, '202211157', '43433409', 'Lloyson', 'Fasanando', 'Del Aguila', 'EP Ingeniería Ambiental', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(185, '202211105', '76544408', 'Jefry Nawel', 'Gonzales', 'Shapiama', 'EP Ingeniería Ambiental', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(186, '202213099', '73790855', 'Angie Aracelly', 'Guerra', 'Yalta', 'EP Ingeniería Ambiental', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(187, '202210437', '71791740', 'Lina Nayely', 'Melho', 'Chota', 'EP Ingeniería Ambiental', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(188, '202210435', '73190485', 'Arye Mayred', 'Molina', 'Marichin', 'EP Ingeniería Ambiental', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(189, '201711631', '76697432', 'Eduardo', 'Orihuela', 'Flores', 'EP Ingeniería Ambiental', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(190, '202210451', '75831448', 'Alberto Adrian', 'Ramirez', 'Olano', 'EP Ingeniería Ambiental', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(191, '202212215', '73079870', 'Blanca Maribel', 'Reyes', 'Díaz', 'EP Ingeniería Ambiental', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(192, '202211210', '75172777', 'Flor Maricarmen', 'Rodriguez', 'Velasco', 'EP Ingeniería Ambiental', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(193, '202212178', '73511519', 'Nathaly Cristina', 'Ruíz', 'Castro', 'EP Ingeniería Ambiental', 'pendiente', '2026-12-03 01:54:25', '2026-12-03 01:54:25'),
(194, '202211247', '74865110', 'Wilter', 'Silva', 'Mori', 'EP Ingeniería Ambiental', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(195, '202211260', '73308860', 'Mary Paola', 'Urrunaga', 'Hidalgo', 'EP Ingeniería Ambiental', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(196, '202123172', '73763243', 'Daniela', 'Valentin', 'Santillan', 'EP Ingeniería Ambiental', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(197, '202212198', '62157207', 'Josue Elias', 'Algarate', 'Rubio', 'EP Ingeniería de Sistemas', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(198, '202211299', '75088270', 'Medalith', 'Becerril', 'Sopla', 'EP Ingeniería de Sistemas', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(199, '202212220', '60443379', 'Yoli', 'Bueno', 'Tulumba', 'EP Ingeniería de Sistemas', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(200, '202123178', '71821349', 'Sergio Andree', 'Cachique', 'Rodas', 'EP Ingeniería de Sistemas', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(201, '202123162', '73756876', 'Isait', 'Camizan', 'Ojeda', 'EP Ingeniería de Sistemas', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(202, '202211246', '74244458', 'Liz Nery', 'Cieza', 'Cruz', 'EP Ingeniería de Sistemas', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(203, '202212349', '73148217', 'Elias', 'Fernandez', 'Llanos', 'EP Ingeniería de Sistemas', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(204, '202211242', '75091375', 'Carlos Omar', 'Garcia', 'Santos', 'EP Ingeniería de Sistemas', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(205, '202123155', '70522747', 'Miguel Adrian', 'Gonzales', 'Rengifo', 'EP Ingeniería de Sistemas', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(206, '202210345', '75562066', 'Mark Angelo', 'Landeo', 'Mejia', 'EP Ingeniería de Sistemas', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(207, '202014833', '72535236', 'Josué Jesus', 'López', 'Reátegui', 'EP Ingeniería de Sistemas', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(208, '202210439', '71376630', 'Jozef Aarón', 'López', 'Díaz', 'EP Ingeniería de Sistemas', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(209, '202010163', '72891963', 'Alejandro', 'Macedo', 'Paredes', 'EP Ingeniería de Sistemas', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(210, '202123169', '71055316', 'Romulo Renato', 'Panduro', 'Pinedo', 'EP Ingeniería de Sistemas', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(211, '202123154', '75058524', 'Cesia Keren', 'Pintado', 'Córdova', 'EP Ingeniería de Sistemas', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(212, '202211270', '73440644', 'Maycol Miller', 'Rafael', 'Lopez', 'EP Ingeniería de Sistemas', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(213, '202210418', '72743166', 'Diego Alonso', 'Rengifo', 'Valles', 'EP Ingeniería de Sistemas', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(214, '202210354', '73071386', 'Jerika Anthonella', 'Reyna', 'Ramirez', 'EP Ingeniería de Sistemas', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(215, '202211282', '72621405', 'Luis Eduardo', 'Saldaña', 'Amacifuen', 'EP Ingeniería de Sistemas', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(216, '202212344', '74286684', 'Leoncio', 'Sánchez', 'Córdova', 'EP Ingeniería de Sistemas', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(217, '202212341', '72425897', 'Andy Roel', 'Vasquez', 'Bueno', 'EP Ingeniería de Sistemas', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(218, '202212302', '73616056', 'Rosalyn Mariela', 'Vela', 'Vargas', 'EP Ingeniería de Sistemas', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(219, '202212811', '73525700', 'Yomer', 'Ysidro', 'Santos', 'EP Ingeniería de Sistemas', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(220, '202212332', '76076360', 'Carlita', 'Alvarado', 'Zurita', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(221, '202211063', '75451392', 'Keysi', 'Amasifen', 'Llanos', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(222, '202116384', '75335032', 'Andy', 'Araujo', 'Briceño', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(223, '201912276', '18150159', 'Teresa Natividad', 'Arce', 'García', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(224, '201913070', '75774660', 'Milagros Noemí', 'Arévalo', 'Morales', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(225, '202211252', '76398013', 'Anabelí', 'Ascona', 'Cruz', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(226, '202116431', '71635788', 'Gaby Talía', 'Barboza', 'Malca', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(227, '202120955', '74438833', 'Licy Janeth', 'Bardales', 'Hidalgo', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(228, '202312561', '73891089', 'Aixa Kimberly', 'Bardalez', 'Valles', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(229, '202211328', '73785465', 'Zarahi', 'Calderon', 'Olivos', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(230, '202122561', '76931272', 'Maryuri Tatiana', 'Calopino', 'Julca', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(231, '202211357', '71498132', 'Bianka Lucia', 'Campos', 'Lozano', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(232, '202211315', '73590996', 'Anthony Alvaro', 'Carranza', 'Cieza', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(233, '202212652', '61683684', 'Jherson', 'Casas', 'Vasquez', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(234, '202100331', '73979154', 'Adela', 'Casquina', 'Sacsi', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(235, '202210382', '71977986', 'Kerin Abigail', 'Castillo', 'Ramos', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(236, '202010114', '75210522', 'Erick Brayan', 'Castillo', 'Vasquez', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(237, '202212169', '71865845', 'Angie Norely', 'Chinchay', 'Lizana', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(238, '202212214', '72321537', 'Keli', 'Chocan', 'Garcia', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(239, '202210407', '72253928', 'Jhonn Alexander', 'Chuchon', 'Heredia', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(240, '202122484', '76004026', 'Er Clara', 'Chugnas', 'Malimba', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(241, '202212320', '75725678', 'Alicia', 'Contreras', 'Vera', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(242, '202211070', '72188693', 'Grisell', 'Coral', 'Saldaña', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(243, '202211290', '73801989', 'Jhudit Maricela', 'Cruz', 'Correa', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(244, '201612648', '71579510', 'Alina Celeste', 'Díaz', 'Dávila', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(245, '202210392', '71848760', 'Massyel Dayanna', 'Erazo', 'Campos', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(246, '202211355', '71802290', 'Evelin Gianina', 'Flores', 'Aching', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(247, '202212224', '76870169', 'Gladis Sofia', 'Flores', 'Aspajo', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(248, '202116436', '70693582', 'Angie Fiorella', 'Flores', 'Gonzáles', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(249, '202211221', '71417326', 'Ana Claudia', 'Flores', 'Grandez', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(250, '202212153', '76400409', 'Anali', 'Flores', 'Onorbe', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(251, '201710850', '75841382', 'Jamil Josue', 'Gadea', 'Coro', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(252, '202011952', '71666094', 'Anali', 'Gonzales', 'Díaz', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(253, '202211253', '61124693', 'Ruth Manuela', 'Grandez', 'Flores', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(254, '202211213', '73779188', 'Sandra Eveling', 'Guerrero', 'Sanchez', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(255, '201720010', '74803502', 'Joel', 'Guevara', 'Huamani', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(256, '202211298', '78290189', 'Sintia Vanessa', 'Guevara', 'Ysuisa', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(257, '202211310', '72547193', 'Trilce Antuané', 'Herrera', 'Carlos', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(258, '202210337', '71981463', 'Tatiana', 'Hidalgo', 'Alva', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(259, '202011953', '71822681', 'Aisela', 'Huamanta', 'Edquén', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(260, '202211339', '77324978', 'Danixa', 'Huancas', 'Huaman', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(261, '200910248', '43256518', 'Rosa Angelica', 'Huaraca', 'Huanaco', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(262, '202210394', '72434616', 'Carmen Juliana', 'Inocente', 'Bonifacio', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(263, '202210381', '75973508', 'Jhared Sarai', 'Jimenez', 'Paima', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(264, '202212175', '71579213', 'Jenifer Alessandra', 'López', 'De La Cruz', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(265, '202211330', '61345769', 'Grecia', 'Maca', 'Macedo', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(266, '201912614', '77031031', 'Jose Edward', 'Maita', 'Flores', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(267, '202010128', '74473102', 'Hailer House', 'Medina', 'Barrena', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(268, '202210397', '71609062', 'Febe Olenka', 'Mori', 'Ruiz', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(269, '202210395', '77462535', 'Mercy Jhanina', 'Murga', 'Gaslac', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(270, '202212324', '76292225', 'Jhonatan Jair', 'Orrego', 'Delgado', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(271, '201520404', '45874956', 'Daniel', 'Orrillo', 'Torres', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(272, '202116088', '73666916', 'Maricielo', 'Padilla', 'Amasifuén', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(273, '202211244', '72871670', 'Jesus Angel', 'Peña', 'Inuma', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(274, '202212327', '71875507', 'Maricely Nagely', 'Peña', 'Huaman', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(275, '202211280', '77344022', 'Joao Hamilton', 'Pereira', 'Muñoz', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(276, '201910499', '48259589', 'Rusbel Ronal', 'Perez', 'Nuñez', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(277, '202010087', '70747275', 'Mery Lizbeth', 'Perez', 'Pacaya', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(278, '201920300', '72499243', 'Rosa Evelyn', 'Pinchi', 'Flores', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(279, '202211217', '71499998', 'Zaira Nadir', 'Pinedo', 'Dávila', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(280, '202211259', '74867359', 'Erlita Jasmith', 'Rafael', 'Grández', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(281, '202121292', '73224179', 'Miriam', 'Ramos', 'Heredia', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(282, '202210365', '72801281', 'Priscilla Alexandra', 'Rimarachin', 'Tipian', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(283, '202211370', '73248178', 'Tabita Ysabel', 'Rios', 'Altamirano', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(284, '201712265', '73744433', 'Lisseth Reyna', 'Rivera', 'Huaracha', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(285, '202210349', '72621393', 'Juan Daniel', 'Rodríguez', 'Meléndez', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(286, '202211248', '74285664', 'Anita Maria', 'Rodriguez', 'Lucano', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(287, '202013449', '75019483', 'Volney Caleb', 'Rojas', 'Angulo', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(288, '202210423', '77246890', 'Lisbeth Yulisa', 'Rojas', 'Chucuya', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(289, '202011868', '77463543', 'Ruth Maria', 'Roman', 'Flores', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(290, '202212696', '70687546', 'Elder Yen', 'Rosas', 'Flores', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(291, '202210428', '76945543', 'Wesley', 'Ruiz', 'Vilcarromero', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(292, '202210443', '60394301', 'Bonnie Milagros', 'Ruiz', 'Manihuari', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(293, '202116145', '76345776', 'Angelica', 'Salas', 'Gebol', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(294, '202212275', '72625067', 'Ana Briggitte', 'Sanchez', 'Cabanillas', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(295, '201810314', '76859948', 'Sara', 'Sánchez', 'Lescano', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(296, '202210888', '73145662', 'Claudia Grecia', 'Silva', 'Ramirez', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(297, '202121168', '76074200', 'Mayerly', 'Sinti', 'Hernández', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(298, '202122490', '74598551', 'Wendy Lorian', 'Solano', 'Paredes', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(299, '202210380', '73824093', 'Jheison David', 'Sucse', 'Guevara', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(300, '202210396', '71107577', 'Kevin Gabriel', 'Tafur', 'Ruiz', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(301, '202210429', '75655144', 'Katty Selene', 'Torres', 'Flores', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(302, '202211321', '72490207', 'Jean Daniel', 'Torres', 'Garcia', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(303, '202116375', '72680066', 'Francis Neill', 'Tuesta', 'Vasquez', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(304, '201812187', '75080770', 'Diego Berti', 'Ullilén', 'Huilca', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(305, '202212251', '74865044', 'Kevin Anthony', 'Valera', 'Ramirez', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(306, '202210408', '72178879', 'Maria Cristina', 'Valles', 'Campos', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(307, '202020230', '70765396', 'Ariana Xaviera', 'Vela', 'Rojas', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(308, '202212292', '75616636', 'Vilma Consuelo', 'Villar', 'Vellido', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(309, '202116155', '72801393', 'Karen Nicole', 'Zagaceta', 'Jalk', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(310, '202116434', '70931422', 'Adrian', 'Zegarra', 'Murrieta', 'EP Psicología', 'pendiente', '2026-12-03 01:54:26', '2026-12-03 01:54:26'),
(311, '202211386', NULL, 'Nehemias', 'Flores', 'Calle', 'EP Administración - Seccion 11', 'pendiente', '2026-12-03 02:12:59', '2026-12-03 02:12:59'),
(312, '202212870', NULL, 'Paquita', 'Shupingahua', 'Salas', 'EP de Contabilidad y Gestión Tributaria', 'pendiente', '2026-12-03 02:12:59', '2026-12-03 02:12:59'),
(313, '202117747', NULL, 'Merit', 'Meléndez', 'Castro', 'EP de Contabilidad y Gestión Tributaria - Seccion 11', 'pendiente', '2026-12-03 02:12:59', '2026-12-03 02:12:59'),
(314, '202014806', NULL, 'Cesar Emmanuel', 'Solorzano', 'Ibarra', 'EP Arquitectura', 'pendiente', '2026-12-03 02:12:59', '2026-12-03 02:12:59'),
(315, '202212353', NULL, 'Anderson Gustavo', 'Chanaluisa', 'Taipe', 'EP Ingeniería Ambiental', 'pendiente', '2026-12-03 02:12:59', '2026-12-03 02:12:59');
INSERT INTO `graduandos` (`id`, `codigo_universitario`, `dni`, `nombres`, `apellido_paterno`, `apellido_materno`, `escuela_profesional`, `estado`, `created_at`, `updated_at`) VALUES
(316, '202212272', NULL, 'Moises Stalyn', 'Manzano', 'Lutuala', 'EP Psicología', 'pendiente', '2026-12-03 02:12:59', '2026-12-03 02:12:59'),
(317, '202212309', NULL, 'Delia Reveca', 'Nishve', 'Coro', 'EP Psicología', 'pendiente', '2026-12-03 02:12:59', '2026-12-03 02:12:59'),
(318, '202011872', NULL, 'Byron Jefferson', 'Vega', 'Pastuña', 'EP Psicología', 'pendiente', '2026-12-03 02:12:59', '2026-12-03 02:12:59');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `importaciones`
--

CREATE TABLE `importaciones` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `huella` char(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `archivo` char(64) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL,
  `usuario_id` int(10) UNSIGNED DEFAULT NULL,
  `fecha_hora` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `importaciones`
--

INSERT INTO `importaciones` (`id`, `huella`, `archivo`, `usuario_id`, `fecha_hora`) VALUES
(1, '584257c4cac33a8bbe8f8dc41f301ac869600f6848145a81dbd5ae233c3e38c3', '584257c4cac33a8bbe8f8dc41f301ac869600f6848145a81dbd5ae233c3e38c3', NULL, '2026-12-03 01:54:25'),
(2, '900872beb1f4db5e6ccfdbb6228d998a7b0601331d7de1dc3a431ad666fe3e16', '584257c4cac33a8bbe8f8dc41f301ac869600f6848145a81dbd5ae233c3e38c3', NULL, '2026-12-03 02:12:51');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `ingresos`
--

CREATE TABLE `ingresos` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `pase_id` int(10) UNSIGNED NOT NULL,
  `evento_id` int(10) UNSIGNED NOT NULL,
  `usuario_id` int(10) UNSIGNED NOT NULL,
  `tipo_ingreso` enum('graduando','invitado') NOT NULL,
  `cantidad` tinyint(3) UNSIGNED NOT NULL,
  `identificador_operacion` char(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `estado` enum('confirmado','anulado') NOT NULL DEFAULT 'confirmado',
  `fecha_hora` timestamp NOT NULL DEFAULT current_timestamp(),
  `observaciones` varchar(500) DEFAULT NULL,
  `personal_confirmado` int(10) UNSIGNED GENERATED ALWAYS AS (if(`tipo_ingreso` = 'graduando' and `estado` = 'confirmado',`pase_id`,NULL)) STORED
) ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `intentos`
--

CREATE TABLE `intentos` (
  `clave` char(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `cantidad` int(10) UNSIGNED NOT NULL,
  `expira` bigint(20) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `intentos`
--

INSERT INTO `intentos` (`clave`, `cantidad`, `expira`) VALUES
('011690fced601cc36620ad6d69bfe13041f9081ae879a0ab3bff368c480060df', 1, 1796264931),
('0120d170af5b6ffa34a865d2e16e84f1efff451daaa7b3480b8aa5347dff97e8', 1, 1796264998),
('022002821ca2efbf1d078deff0c0b39ea71c407d66b92d37137ba29a7bf63eda', 1, 1796264991),
('0c6de9730056558808ca762f2950bcb764526d5426bb1e72a4cb1f7e34e3c2ab', 1, 1796264933),
('0d5697f3ffa6e363c37e0fc479210dad3eec302b94398b1e4c331fa5dea549a5', 1, 1796265035),
('0e036df5cf7097c01cdf519fb8d1732fdf50ee72e98a4e52f09e98bf9ba2d891', 1, 1796264978),
('0f5f7d759262992a6c2d5d7c42ab58c5430802834c295c8e6a3a37d34db52765', 1, 1796264999),
('0fa75a155e5626d66011702dd249f4a7a6c2f79d13d30656dfc2b5946b5ea8f3', 1, 1796265199),
('1003a32b28f644d1b4d05826b69d45d7124a973292a5a56008603168937cda09', 1, 1796265015),
('101f01a4a1f9b7089b8022d8fe594ede5802ac8a4acad74259841ed0fbc816a4', 1, 1796265037),
('107b6f746499b37e373b1dc1cfe64c92a2758cc63920fcff27cfcc36fd273ce1', 1, 1796264981),
('10e82161ba4591f463f203b659187d278455e6ab0d9e56b2d5a38877cd71131d', 1, 1796264921),
('12451e2794e50ef6acea5f3ed75cc1b25287e6bcb626f9a28c4251a7162f1c77', 1, 1796264892),
('1365ac4629b5b46f0f0ec9f35a04bfd20624f6f99cd4f8c60a77f302554a94fd', 1, 1796264930),
('1366f98f8f1ddd20a589c6a32819d190e6de8a2d140ed1d4e21c6ea5ea2c5b45', 1, 1796264975),
('1375a3e4a68e3d2da7c53c5ceb9e72efd7d6b02467fe8a94d8b04da3a015032a', 1, 1796264921),
('14704dabfcf100b2ec24070950e43f18dd755c97c319fc842b571cbb6146b13c', 1, 1796264991),
('1563371f2b9467b4407029e3d83781af527aa6d13cb993a2ad416a1f520f2f9f', 1, 1796265042),
('16396759211e1597066326e3477c646d97aa2e3f2102f1618e0bf93082029a40', 1, 1796265057),
('176e0caee27f1de439fd20f62962b8d759392177f7f1c8fea148b41a75af736c', 1, 1796265045),
('177bfb4b05f0ec9e54517b56e7cbcfe4ccec2b6bce516e54f2a7651a4cba0365', 1, 1796264923),
('17951f3a6730d60e1fd012d62f8284420d8317f7f6077f5485cf263ba865c20e', 1, 1796265018),
('18a447540d0b1ba96994d6a71d6cbda415733d2af88d4e1f8336081678a82317', 1, 1796265054),
('19114f6b4460c8ead657567b0fab942b18223ae4b82eaa3db2732863953b3a9e', 1, 1796264950),
('1925c66bb6ce4536112970dfa63af39c842e3a2431cd68eb2c7d3ff694d9a4d6', 1, 1796265052),
('1a5bbf59c01f666119240bbc47c3a6890173ac69020b70b1a35753d65a18e58a', 1, 1796265014),
('1b65a902b28771de7e43fa345ce27ff47a921acf6bb7a5ee3629f2b3347850d0', 1, 1796265197),
('1bbbf68fec5c7b0ff94aa815188c9ef63269830a4768b4d2aab01f2804caea1b', 1, 1796265064),
('1c2e1614eb23c8c64fc3f65cfd9fd1dd4748e003624553b81b7a4de90a898c90', 1, 1796265013),
('1cbc26d825bf69dd64a205763a6baed33e2489c61af481e50e89ca7c17be960a', 1, 1796265051),
('1cc90f3001109d4d1359d645288e050b8653965bcec01cde070f5c11003c48b9', 1, 1796265199),
('1e8012373be46dc01d57e05d5651a8f7f7c40c6a46826da26c9be1a52924accb', 1, 1796265198),
('1e9b1d38d2061f7c10bb5eb65f17530423b1a201ae1d6b68c7b345b1be54e09c', 1, 1796264989),
('21b2935b72eccf230610fcc4328de9cf462ed2252bda0f6a7788d75d603d3105', 1, 1796264925),
('220c77933059b5d5c4ab4e5efcba52de3bbf42cda9d6393c2c07693b122ac54b', 1, 1796264928),
('22cc59657221350778b6066e0af5a80f334189b1f9334522477bbf55acdba48e', 1, 1796265197),
('23ef373b8c6d9162598141b6134418aabbce82cfb8fdc4a696a3f0c5c4cf3fd2', 1, 1796264972),
('26ce0c1840b0502ed8462c4568323434b4cca0090f4ac41b50816cdbf8b07162', 1, 1796264932),
('2730e602b81f08623389696fddf3fc7dd533fed1febc46d3e2112b59f7eda503', 1, 1796265059),
('274d025f7d9ee21bbf54f2bbb5646f22455e475f11bc1fa05ec812b6ccd03acd', 1, 1796264995),
('283782175e60a000352a34f87e486ac40df1ca492e9ad3f9220eae74eb047cbd', 1, 1796264980),
('293818e07dd400b1d85eb0bd690b950fd6388af66692639327677440c9dbf225', 1, 1796265002),
('2a9bf12977920861f14a66a793d34074209c9740a4dcde8a17c7f0d3da44f5c2', 1, 1796264999),
('2c1f1fda6ed8ddc0f836e6920cd293eaeec4cf83370c789f7097f40b8bdb83f7', 1, 1796264923),
('2e3c239c9f99b73b4aaa298f38e13c9178684a5ac958dd80f6b7dfc74023034c', 1, 1796265014),
('2e5ccc34ac64b5262f316e958728188598dab78b05f8fe1e4fe032099013e436', 1, 1796264962),
('2e650e2331d5918044c7f8d6afa5328952222a02aac723b807314e85ee1fc471', 1, 1796264892),
('2e90ab585be6307592a963d6537809c5d4baa36fc70875d801425ff3bdb05148', 1, 1796264990),
('2ed17a3d94e1841539ee1323a33cde22321b0438b8f3ac88f1d3ecaf4fa958d0', 1, 1796265004),
('2f81854ffa89619e0c4e3e58997168d107f748ef30e8b9316585b15bb1052abc', 1, 1796265045),
('3032cb249dcf002b6401ecd809077aca0ce83df258b58f122eb8dd7856bb2e7b', 1, 1796264982),
('31b3082647b6712644e30f9c45d7afe103f25f76516823f5955d9055fc2cb826', 1, 1796264987),
('31c7b80341e2571d063c46fdeca83f6010c50dd2e1f033d9f59fcdf438ace933', 1, 1796264920),
('336b17626c103d5a373bf11bbd2ba967d821691cd4d2b5734c71df5b805699b6', 1, 1796265201),
('33e97f76e9593ccb408cdf3614f4cdecd21de362872c48de219622edd46c4be7', 1, 1796264972),
('35544d7f22cb2c547de9a82a76083a7de7b9e726238add5a426947979bec3738', 1, 1796264976),
('366b6c66ab38ae722772dc74ec34acd0a34cd18cd62f1bb2fe6629e0c5200bfc', 1, 1796264924),
('36fd4005f92b6dfa80ceb62cfe41fc0e4f1ae91a48f11d3ccaee5589176b2fde', 1, 1796264992),
('372bf7e3e3bfa30d4f4c84f055d659b8f437d5f499ef17288fa08b4405e22639', 1, 1796264901),
('3807d70ee1397019b559085af01c326fef5458b8c6211fdf78ec02c87414b335', 1, 1796265050),
('380cc894b174109815562f9cc0422a2804063006f72b5cf8038b75450734f8e7', 1, 1796265199),
('396d0fff3e16372ff2fdc0152001cc19fdb92d466c6d6916c62dd1e84ba4a3a0', 1, 1796265062),
('39c1369cee352a19f27f00d29fad03ca600d166f7fc88f436605bddbdc5e751c', 1, 1796264975),
('3a88b69666a685af8af315247f3121f362804e5ca15a5859fea78908226b2270', 1, 1796264908),
('3b52874f6b1bd2b9742831c968f944af17f0da7289900bb0e31a74619e053ec5', 1, 1796264966),
('3be1ac60aa42b6cb4237836e256fe14ba4b7b8bd0a985f5eeb1814cae7e97d1a', 1, 1796264898),
('3cc19100a084ec5df196d8731886755308c8837052cce47d9c367784ede3df7a', 1, 1796264970),
('3de91e0dc3cee01ea048054ec51f8225e6fdb445f476202bbaa8a637ed1d7ded', 1, 1796265003),
('3e138e0e034be9ee0bbdc165e2156521c6153a61cef6826c510a3209025a8ced', 1, 1796264987),
('3e1acced102a69b5bf87adbd945feb53f40ccc01e78930eea38e08d036c9a843', 1, 1796264974),
('3e221f788c2ff49500b3e4e534447d7f755a8a9a3f416a9b4fc43a12ec7b7e90', 1, 1796264688),
('3e4bbb774687b4e4d03f05e593bb39f959e4169a6e9e000edc7cb3ba5e60ed65', 1, 1796264978),
('3efa49f20f4e2da063e2da6e393a6154241ba9bc4fcf5d304aa7543482446ba1', 1, 1796265059),
('406f3e31dd3b0bbc4c6e2141235211f41334e49278c4d67a4e972c5bf735c959', 1, 1796264971),
('4134e779068f9d4066895eaccb3287158cc59489088e7b9e86338e39b3ec1552', 1, 1796264903),
('414535df1e1c6e23395a39c70629a3802c6a0f0bbedf0b31b18276d21e2dd97e', 1, 1796265036),
('4361f25b9c61122ff6745c8ed7ce0186a246da70e90bc1cb8e98cdbd5d7aadb1', 1, 1796265200),
('4448fb43c752ae53fb5a6624c81e227043dd5e5021bbfbee7f64d317b399df41', 1, 1796265055),
('460c41617234dd985abcfc636b5a465b5e3a1c38b75831806b995f7f4197748c', 1, 1796264955),
('46144d61a78454e2ff2b7284c5deef6bfba137e2c22e0a3aaef49f880a6e0e6a', 1, 1796264962),
('462cd4801ffd9ce5ff003a09a12bdb052fe1d37d4cead73945a0af2280787750', 1, 1796265044),
('47564964cfa1a775f74bc559cdcb1a55a2a252107e63c10d5591ec4102bf0066', 1, 1796265194),
('478651b164e7986cb749a8ce529f409df098c7d1b3e4934c426a4aba363c4234', 1, 1796264979),
('4789a9899947121d55de45518b0abfaa018436b8fb87243c644809faffb6c6d0', 1, 1796265019),
('497e3e3a9655c2751940e4ea0fdb74426103e3667edfdc03380b552c05d7bc88', 1, 1796265203),
('49ecf88a8e11b683e2cc792b5f9e2b2d0f6643c06219a4dabda6f66beec658b2', 1, 1796264956),
('4b191e24b5bf4d3c4c89283f5b4f35f17d30d24945bb0853d438a9adafd7da79', 1, 1796265058),
('4ca5c1d401982f24d6761f11984109cd2a9290f20da52df8a76a7067a625e129', 1, 1796265002),
('4d190aec16d2cda34217352a5dd130fd7e17dece16313887f777bc1a8ec8778d', 1, 1796264899),
('4e000e265c1c37092032f6f28da821d95fbaf3a42694ea7d58c5e9bcf8b78afa', 1, 1796264947),
('4ed454ae662acc0aee73ae29a8894b1927f8bf673e2e365a168e5a60df9df4bd', 1, 1796264907),
('50151db3eb1c630f6c8eb5beeb33ad0398accf2779d80d0fe128b0e85c7de2a0', 1, 1796264963),
('508abadad97464a966fef833ed654db78683a528cb1ca64f9e8845531331817f', 1, 1796264973),
('5148d5908585a8f4772e6c34e9e016d8c7ff23b67356d24c721060273c50bfe4', 1, 1796264911),
('518dbe631b90bee447cd19ff4afcdd20bf70d9a3e212be04496af1cd155e835e', 1, 1796265000),
('51c11db7b87cdf604e08d682d857da7fc6100146fea34c24e397c405dd1b11d7', 1, 1796265000),
('529f322eb12832ee054b34633c01fbb6c205a6338c6fa0e9f2b9a822734d211f', 1, 1796265062),
('52ea31fbdc96cf44a2ee6ee7faaf3913addb863d596a778e222236b721235225', 1, 1796264909),
('54f5649eec27cbe491598f062670ec8f968c582dafa326639f6c92a2e7ca1424', 1, 1796265048),
('550d176b1d26bd37f5c65c006b8b00a57f50941547c15d5121ab9ad9f2c94d20', 1, 1796264941),
('555b39b96532c747fa4c859654ce36ab3692a7c121b64c60707471a155a0af22', 1, 1796264932),
('562fc644d5da71c75a95261236858ea1b7ee7e310b49c496df8c782e93e7e5ed', 1, 1796264923),
('5630c73e0c372084770ad4ae41d05ab3bb04a899cce4a25aed3944c3c82d169a', 1, 1796264908),
('573140124da84523e6ad3358145d52b9c9aed8cefc93c248c27f1080abcfdcff', 1, 1796264964),
('57763fad54de8fa7804c31b5a52fe3c1cb7033fef9545a664866edf37b850fe0', 1, 1796264909),
('584f63745419d33b19d08f085c824575b9ac04c2f4bc1a8df3f62999d446326d', 1, 1796265196),
('58c065e4642547b816a1e6038c84a535be792391e3bb804b59c1b63ac940a375', 1, 1796265044),
('5a96a44583cd1fe60200b0cb9d78080a78dfb41720d44e973010cabdebab295e', 1, 1796265062),
('5b6bf2ea53e329e1521ecf931e8bb69b68d5946b7036de97ebd4322d1a161ed3', 1, 1796265059),
('5cbeb1b03976962d9c0f8ba533ae8603d88c0cc644f5243a12e0b668866e0ebe', 1, 1796264958),
('5cc53220194596af97b058c284a71d60275c57af655306c98b06a3231c972fbf', 1, 1796264990),
('5d771d36df345b16c98cb6890926ed5d120016b87068aa77a31d3417c07b2011', 1, 1796265024),
('5e4c98bcf2b15f8799f26964e961d7e467a64e0ebfbe6450d789d79c1a07a63e', 1, 1796265028),
('5f1c48995d431073809b20faea28cdaa9c7c41985984935328aed2ff12f44dcc', 1, 1796265040),
('5f212cf3d648ea268e479e7030a9a3eded42850ef1ba87ef2fdf48c2fab22f9e', 1, 1796264902),
('5f6d7897f0debe36d0c7ac3afb965446ce43c2dd44bf46a38134d8bfc8041898', 1, 1796265060),
('5fe740fd81a617a75de5d6b558efc6ccbe9501eba8188ddb82f08d76be3bb33a', 1, 1796264899),
('6052d328f9cd960ebfd5d446286371e2957ddd48af064ded1156635e92e25728', 1, 1796264900),
('6134aea36272100855c836bf1cfa37802003e5f1c0d72763a61949300ff65c97', 1, 1796265056),
('6192806f786f62f3ffb43f3d7fdd79010ea80a981d6e91588ab25f65b5bcaf3b', 1, 1796264977),
('626788ed2e1f35951a597e98fd02a76e40361cebe3e03eae7c0f9b52486089f8', 1, 1796265058),
('62a668329b4c76b938156c73b3521a8bd319345e4ae9ee89e0e7ed870709ede0', 1, 1796265203),
('6311f5fbba15e70907d9ed653769d4078b2dd93984d65da2115d5de2f2cca26d', 1, 1796264961),
('63d1d7080ce0444b2f6a642ad06f9009e8fc4e6be19f38c33cd75c8c0885f7b0', 1, 1796264999),
('645d0670398bf0f9ff66205dc19efb64afd3532b882c0d4cebc081a011d1ec22', 1, 1796264979),
('64b3ce371f7a46d88e28aa1daf43a71ece9e9cd528f781561a3b6f62dd5b7f05', 1, 1796264996),
('65f318fb910b16b380e3fad3cfa43fefad96caca120c3a3a939f22d69cbf7471', 1, 1796265060),
('660f5deee661f7a29075fb763582db4dc11c324e819ddbf1340ebbec274a3822', 1, 1796265002),
('674d54f9c587679ce540f1be6f9d5fd25b56e9f65417635daac56f9591d2ac31', 1, 1796265050),
('67b983c291c1fa6ca6e46de8efe294b7399796b280e33d2795b10c84cde42c34', 1, 1796264975),
('689060e8aaf9151fd2f56fbaa518e3fafef2b9dc4408654791f4329e9533e5f8', 1, 1796264905),
('68ee25c630574c37b666884298e709dede4e19bc20f397ce6d279fbb9a3e3477', 1, 1796271527),
('6a12006067db515bc354dd4a2754cc7017f193ba7649f1a3a9f9aa8ef5e7fe00', 1, 1796264929),
('6a5342a048c2ce4c4ab8303d03ad88dbd420ad4d98745138a6b5612fdceaa263', 1, 1796264906),
('6b10c21f4790dbcf805f901ac5045699ec1a525d881cb985dc865c82ce060dac', 1, 1796264908),
('6b4bbdf6a886ad506472d34213e5560437b1d95bb72b9c5df4c035a38e714e67', 1, 1796265201),
('6b6292996e65edee5261f63cc6c65c97b0702bee51a78f16096c9da66d2aa0ec', 1, 1796265023),
('6c70ebcfdb4ac6707a7db1d186f8b6a1e496f436e7b1e7396a1f8482ceaba635', 1, 1796265020),
('6cd7e2b7906b84f02251ee04e06b77512849c676096f3c1f931865d76cc81f82', 1, 1796264972),
('6dc0c61ddf138b253ee7d436b687711e9167bcc12e729d636ffb1f6907c66ef3', 1, 1796264892),
('6ed1071db12b04fbf006f420588be621ad45428f80a15084e44cc5d593ef8af1', 1, 1796264929),
('6f54551e2772b6aeabc2be19617b7fbadaf1be41b013b784c51de9163e12aa5e', 1, 1796264942),
('6f622c9d6c3eabcf9cf2927c49c0f454287aa4a52f8b5aea2b025799f7c45403', 1, 1796264994),
('7007d423645681622ba5241f5c8010663f573ea7c524e5984cf56bc322021b51', 1, 1796264973),
('70b8fafe20648f70d8263093859a109643a081b1ad99fb1c29b64ab1c0705fa8', 1, 1796264912),
('716074bf88b84ed06b19796d4a92d15b684a06c20307246ee5e9aeeef8f86b4c', 1, 1796264913),
('73e9a6d96631d4979a5f265e0f52bd0e0530a9433c58203ec2c7cced9593d87c', 1, 1796265039),
('74750e17e36fca9adee66dd1dafaf948c3a07ca93b3860af17af9ac76a309ab8', 1, 1796264922),
('756cb68946f4103db3acb6e9b0d9ca99e2371fff75aaa6797157685b0f9914c7', 1, 1796264954),
('75e4c2ebf39973e44b31e362091f1e48c63aa82013a9d0c6a69a24227c3bfff6', 1, 1796264994),
('7667e317546bfc5e46d4b559262aed1ec3be82fc0cc52f01d7614bb5c8757dca', 1, 1796264915),
('76b3fec46b7cee8af0ffd3d708492ca3168db6b48b400f14ce9680dcb565e548', 1, 1796264907),
('77d1c1c1fe64220049ce8d658fb4341c41d4cd3df4748207ab3dcdaea6580aa0', 1, 1796264891),
('784f090da6171fc75981b796c26c0aba86f64cbb35a5888b775a02b0fb677a88', 1, 1796265057),
('79b5b9fd2b9e46e34ef87e2aa735330db4f8a416eeb7e83670c9c62c185d4461', 1, 1796265047),
('7add63bb86c9d6126141d26fa5e7dba2a002813c4a38f40bcbc21282158c3c42', 1, 1796265047),
('7c0845db8192e83b5c59470cdd146558a5bbf52a9e61dbe685f4f15ba2e0968d', 1, 1796265197),
('7cae022066104b8971b7d745a20abcb4f1f9274777978303f13dc0a4da085e9a', 1, 1796264978),
('7dcb62457f2e927604c11a33b047ecd13236076b91ec12a22f0d3c274e8defca', 1, 1796264985),
('7e4c453133d562d88b48675ae50d345efd46faf5f8ee332fd646c6154a0d8378', 1, 1796265056),
('7f2558901738cd92ec5180a327cd0950c2b739245f00e94c4fd92b4077d00bff', 1, 1796265060),
('7fdc8b02011dc83fb30fc16457d8dfd5e75ab6f4a8f9458d74beb747be540142', 1, 1796264997),
('7ffde2cfedad7814d276362bfe9a29e7e2bc3249edbd36c8c1e2b6faea6b70e4', 1, 1796264927),
('80b0e603459b110f697b40047154b86eeadf6c2ac3f8cea4425f4570eebf8a4a', 1, 1796265046),
('80c8a098aef8527a790e4192db8f68b99e96d9e09f77ae8315ec0ad5e6c76262', 1, 1796265047),
('811ce3197bd7db7ad545fac2861ece63b02cb1c3477194955db3e15bd77b5a23', 1, 1796264998),
('81246fb017ec41b4a99c3c3678ccf68e62f1ad74cab56afd350376bb0103df51', 1, 1796264927),
('81838f8f25a8ae32d55c2d4e9fe0b0f72cf959eca20192bfc2e0628bf4ec9484', 1, 1796264940),
('81e7159582b806c38fd6d584f889717f62a5fd02c17ee16b08324ce48dd27710', 1, 1796265000),
('8286f0f41d16d754a55ccca9c1a2efe0be80ebdb13dabc77e02b408a89a0e696', 1, 1796265061),
('830a2e73b1833359a99a16ada1bd378545e432c848ffff5af95b797f3f605545', 1, 1796265196),
('84bf3c4e627b761286bdda7fd9bac331d54dffe3605a2dd01984643e829cf494', 1, 1796265013),
('8754a9d38f59177c46330eb707ccd3579e170c41631bdb356a0c392d607b7783', 1, 1796264950),
('8a960d25c90225bba4cc4c24dfece9a039d89017967adba93b4a8c9c08d11e0c', 1, 1796264906),
('8afc5c51583ecb57e3573dae7bc2f7d0d7752895144c141fc17320f6ecd9b461', 1, 1796264924),
('8f53c0a2493b9ecd04897048b0f39ae3e4aad5f1b179d6588e3d35502075e8ad', 1, 1796264923),
('8f8181b30801ba3c01427d2fbc907208e99631083707e43374d91b8fbc13c9b3', 1, 1796264927),
('9097a22ea539df1ebd1f5b7fd21d72aaac4b5f6f61e31b428328f82433a05050', 1, 1796274887),
('918c76cdaaad9cdb737e6c32761dabcfb452cf6822507294ffbebceae73c78af', 1, 1796264997),
('91b639df82ebedc49466e99acc363c629f9a9ab59751b58aafd0c041995e655c', 1, 1796265011),
('9210b009900ed23c45d78988ba26c11cc5e89e873f48ef0b59a04fe3ff7c514c', 1, 1796264978),
('921cc8f341cf70ef139a6332edfd62468ad62ab19958fb15140c6fa8cf323406', 1, 1796264974),
('931c82e61d47b6a15b1d30ebc9dacef27ceb3b155df1222fd2353d434375a7f1', 1, 1796264891),
('932387a629294762afa0abce18c4c8062e213c2f2fc514fc40db7f369287817b', 1, 1796264928),
('938ec8f0281dbcb5cf257f5b772d8361c9bb5baa403c64eaa9635813b8c4690e', 1, 1796265201),
('93e6bd0d1140c4d3dc0c2daac0e54458f85ccb9e32c762a3d320509478ced954', 1, 1796264932),
('943866f3804b60879e804e5235914fe51e5f7b7743075b4e95f48c334650d96f', 1, 1796264988),
('950e09f5e9345a96e6c18696d5fe18713c5c00e7540763511a48d31e6fff7b54', 1, 1796264976),
('9551f99b6a58fe24e0159951d765a323c742d62fdbadd497ba523e3a202793c5', 1, 1796274891),
('95e036ea23a10f3ce8d260a3fcc19369ff3e962aceda1c33f3ab664942a792f4', 1, 1796264904),
('9781b6e786b6b4400f1607b0a50bb23a0603eff065d3009dcbf7c3c8da4426af', 1, 1796264930),
('97a28a605ef7a59b3e8f05a0f362c2855a976a19bf6933f0c516d7f9e7e38473', 1, 1796264992),
('97a3b57fa339a9a56f99e5da4247dcabd434414678f4d46df31712db70d9d8f4', 1, 1796264953),
('9813b473d2cbae8b3280608d5a15e31de2f634dc71cc4c54f5d561511fa05da1', 1, 1796264891),
('9857dbbd3812f4295e3752e6001eb8c647f1a3b75550cfc38a6245f1d4c1c968', 1, 1796264975),
('993846e47910f7a571b25ecf92fdcde3642a62fed5f32e2a6960782f043082c9', 1, 1796264977),
('9b674a6a0971c584848401b8dfcd44f42a1bb4a4a3245b6229dc39f6074c7323', 1, 1796264922),
('9c8ab32c7da2b94be229d7ed8641f6dd2769c144a08badc1b310ca7d07230215', 1, 1796264945),
('9d9e3fa92215f12552a44b236e525248ed23c04c4b491f791b3c393164c1907e', 1, 1796264907),
('9dc1834c838b4c502e87bbd5874b3ba5c454f7abcf8586e8100634b61bd16992', 1, 1796264892),
('9ecb7259cdd714438cf51669fd6d3f01ea3f0494668e665fa7f4870ab04425d7', 1, 1796265049),
('9ee4be7cd368ea5f50628a561d4ff162c86ccf0ebae4846171addabf34d5433a', 1, 1796265058),
('9f34fe337278355bf5388a88daa60c64bd3f9d794d191a4776f23fafeb27ddd4', 1, 1796264971),
('9f565f5cbd53ef22b7be0b634ce4d1413b5fc764eabea86c4e67c5b9175d26fd', 1, 1796264976),
('9f5a5420b098d7e66d306cc7e77e8ffadda0cd07a0df9c67174a013c8c1b895b', 1, 1796264941),
('a0f960dc526701f505a7112c379abdacd18a29563fb3ed4b9f2671ec44ca0c2c', 1, 1796265200),
('a20809d013c94f3879e72e0b3487dc31fff1347b93e6dde93ab8591a5ff813d2', 1, 1796264989),
('a57c4eb7fa87062264f686ae9163589df3d70468b13a2e031fabdfe106a42b0a', 1, 1796264949),
('a5ab0fd4614cb0242c4cb4917192e503ae6b3bdb3d85aa08e6e4ff6172fd0586', 1, 1796265060),
('a73bf64857cdd117508e9e9965153c07b2c5f53d24eac5f561c3bc1b1f5209a1', 1, 1796265029),
('a8dc2fd5fdb0fa9e07b94095006a47cbf8005ce8382664a272b82841f47a9c70', 1, 1796264941),
('aa69c016bbcb0580461837cc01b6e5df944ca88a036c389f825f4cdadd93248b', 1, 1796264938),
('ab0869598e30f628ea35504b3e338eae8884756212b831e3622b425c9641db83', 1, 1796264991),
('ab42b1cea5373aa82c266d53acd3c7c35d4585e2b2ddc2877931cc0c7a94fbe5', 1, 1796265202),
('ac0edcd7e5cd8ad12509931064644f1f8014d032d5ecd2cd3950052a79a40d5b', 1, 1796264928),
('ac3a5067063f4fd09d6b8baeee593c330cdc7a16d402abfd3f1251c2517848f8', 1, 1796264972),
('adcfce697c782f6adeea6c35f6a5d125dfe08cb94e45b36bfecadc29f13cb1e2', 1, 1796264909),
('afabf2b165bafa0b8d373b9ad9dd8d13496d7cf76d047c44e6b2655a2b47a857', 1, 1796265001),
('b141a67e6aa617ce47d198a4ca455c9df8dccd8e4b97c57813eee14786ef9a0e', 1, 1796264950),
('b16f94d98b6462cbc76d4b165d67519de18de9b74c5cde88aafd5622291f4d19', 1, 1796264991),
('b333bbe566318b5498738f1ad8e0c47731651474b5310e0dbb5b81d5cbde66be', 1, 1796265056),
('b450b5d8c2f9d318c1f43c354c1ff474620d0b9207d3c00e1ca1ca0a1b28920f', 1, 1796264993),
('b53c540c3d42ab954c81a84bfd4d234e2f21bece01eca28ede2d46ae50ceed7a', 1, 1796264936),
('b57a6524aae12c535aca322685de6ff3e010b820b5ad5c476b6d4d24e6a389be', 1, 1796264976),
('b5ec4dfc2499107ccf092509abeb1d26c536bde07bca926c24c2144e08407f28', 1, 1796265050),
('b6a56c2d75b9d9a38a50bd366fcee59a2cd654024b8c0ea003fb899ca9ad03f4', 1, 1796264931),
('b6ce61bf6e4a1a193a345fd3d1238fd178adf298a1787aeaa4e083c2f4543fda', 1, 1796265054),
('b76b9d618197937d7d56eda224c0e46aaaa3f63ad0fb5edbb0c4c02de7c041fd', 1, 1796265052),
('b7b4ead0d5cfbd00fd34da0927fd5e1c4b4e056429e1d2be26a6fc4fbc5fdf11', 1, 1796264910),
('b8716f8e47301ac45a8b671f3a2262cca5b910124b396db62ddb829f919fbc00', 1, 1796264941),
('b8f0a8d691b9d8de1dc0cc39b7623d605d64fc68569403bb00f6bd31274a2d3a', 1, 1796264916),
('ba9b3d1948b8fbb282ac9e393619c8a6ef674d2a52d53845b23cc170f71633b6', 2, 1796265065),
('bb4186878810708afd43bd33dfb1042c8fa7f0e95cdc0004434a84d7bcd006d5', 1, 1796264995),
('bb59a59a69a1a76d2500cabef115617a3402f14db706fc1d1aa3f4ea09cc69fc', 1, 1796264906),
('bb835f69badc39263c631eff8e5e4a9e799c8614a19185e69f0f200f03326feb', 1, 1796264905),
('bba03ebd814d7830d3254cf443439acedbb2030385f3e5634dc06c5b5e58807b', 1, 1796264994),
('bc6fbdc9dbb5f66de580d3c19fe29292a0aa098d6d3b0bf0d5963f22a6854a65', 1, 1796264967),
('bcc3fb4aed2fab20af6d44c607b2e54ce46be131e887cc1b8df2989a24e7533b', 1, 1796264974),
('bccf078b192a3c8e1a2b77a43c989d19c96e84d4a366a8b3d6aa528eb01f8b6b', 1, 1796264974),
('bcd122cb521b047aac0b1988bbb91bc5dcf58daf5abebe970d9473d72e86971e', 1, 1796264950),
('be017719ceafc7422b4c2c1ccea04db83108f99d465bf98a8a26a33636367d0a', 1, 1796264986),
('bf31f89a4265f4010ad5e480ee02e9d2d5865e7df679956f7d48d0fa3047cd97', 1, 1796264968),
('bf8f3d86f8078213483b6484a7a07130f3366aba01b2a99d3bfd41082027f65a', 1, 1796264993),
('bfecfd8ab4a2e2a6a9d7aa2177e4faaca5fe588df0f3432fffd59a6715740d75', 1, 1796265051),
('c13e5b0656090ea137899774b036a52f9bdf4c0829b701b21b527bf4f5b91727', 1, 1796265025),
('c2d7467492bfda602f04a7a060614da425cc5ad7cff57d3b067c3ff32b9f7b4d', 1, 1796265002),
('c49c42aff20376611b9aca3124682aa5d644133d46f92588bb3223b0e9a14f36', 1, 1796265194),
('c536078ee667fafa21f5eebc726f7fa5fb8ff008b999934a01e70a2de3f72281', 1, 1796264998),
('c59b188fd1eb7cf43b08914d4af3fe044228440f4588fffefebc5738f4490252', 1, 1796264893),
('c5cf5a42e54c54490f4b9a4ecddba8ce46755fe499be66e4ed5d7da904d133d1', 1, 1796265055),
('c5dae4098d5f385b4f4a6f0d5732fc78919ed90fe646f4e1084a8413725e126e', 1, 1796264929),
('c5f903ef657d3704e94b730ebd4dbdddd3e9967216c2a2b12ea5b983788844ee', 1, 1796264911),
('c6c92e618fe0909afa974f6745f53b14b74d95d338e944ab7b7917c5e070d2e7', 1, 1796265022),
('c79c43d99a4d9de2cf339d29ecc54eee860ac81961e38cd875c8ffb1ca1cfb6c', 1, 1796265198),
('c9936912593e9eb0c4095d93feee39b88ead7b064408ca55b71fa301eddabf7c', 1, 1796264995),
('ca39f0dd69e5e2f8720d2bdbc7ea900a76e085e487bfdf863169170b97f4cd93', 1, 1796264988),
('cb78c40949dbdc6ff59fabb0abb60836279f62fbaaa05dfa6166a0e23cd4d730', 1, 1796264910),
('cc623ce9a3a7fb5451c8ff3014f66a4ab038aecd7eef92a67788dfecad2b4950', 1, 1796265001),
('cd0464e8e46f571d007b3dceffbacc73637edf241a55d728351ef364f948c61b', 1, 1796265012),
('cd36c3a66d9ae7cb06847cf5d00d6515f395e813fd737338d9da18e95ca2754c', 1, 1796264964),
('cebcdcbf7a593859f0130fa5e29f2626761988da2e00a23583574eec3d339fc1', 1, 1796264989),
('d07f3e5892c38a8b90ae3b3ffa22b0e98253c3216a554f5f52f6f8b00f3d5529', 1, 1796265053),
('d13d4b7ca1495df7bfbb1ddf49c28188c5f5e21a557e3602a8e0d74dd7f28beb', 1, 1796264920),
('d150f2ab7d310ff40e438c72c0aca6bc11f1d4bee07057ea53b22efa88ad11c1', 1, 1796265049),
('d1e8618942b9379978a0f7824516b67d5ac8b9019cd18a042f972d9a0f13fad6', 1, 1796265195),
('d36851a4d7f9c436ede822f573290def37f06cfa3b1b98440fd70dc442de6cad', 1, 1796264901),
('d4aae0f90ac13dac2c327457784f74e5687d33d47445915de08ebcea0882cab9', 1, 1796264893),
('d67db26c19c657d2e0ba5e7852fbb50267a47b3bcbd60c179fa1781c77508e0a', 1, 1796264906),
('d6ce757c939a9c6e03e3017467b42b7255aca9ad6ace7fc73e3d9a630ee66836', 1, 1796265202),
('d6e093f74ec3f520410946dadf8677fa110f83ba84b4864c925587b6cf780b95', 1, 1796265198),
('d845718cff71fcde61ca279f3a06ddbe164d8893dc6dad26507a96b3005d40d0', 1, 1796265008),
('d907e330a3d412991aff946892329e7cfcd2ba03b46d13357bcae06b8ab1f63e', 1, 1796265052),
('d9360e94c3f9ee2ae681b2436d18c4185458b7ed1bab83afdccf1a4f887acda0', 1, 1796264992),
('da6f2f86ef7e252673fd7c45ea9ffc0925f68e44364fcc78aedcacf04a09fc6c', 1, 1796265001),
('db1ca89354b3acc7ce5edd5102a9a0bade28ff7ced6c3033095bc89ff566c15c', 1, 1796264996),
('dc20448a2e1b7f977c9edba421189888a518c8a4bbcec09315a8878b2e4bc0f5', 1, 1796264924),
('dc995950e7743559f455696a98aa4cb7359129b78495a9bb2b55bf269af973a5', 1, 1796264930),
('dd90f2ca2f32a03e1ee19d1b451450f00568387c8c1ace3d67c51df05aefd83e', 1, 1796264917),
('def1e1ce7a0ed4b0b2c3db64dd3b9e60729c9803d23bd15621d5137a0d74b95b', 1, 1796264951),
('e140db7ac9b510b20dfea023ad9f25f2636ab0399500031dac9cbd5efdff8c87', 1, 1796264956),
('e189cf368991f4fb4c2db3718b463942a8df9bd265c9502d9b3c0e4e2df5fe61', 1, 1796265003),
('e2a0ab5518570978641e5990fb07a46a9d42fdccc2b59e6b1a0da7a7f105940b', 1, 1796264903),
('e317ef8f498bb8c8e1de1871441a49d583401c70ff38532585e7d133f956e846', 1, 1796264959),
('e3d39516d56c2d2d95e4d8ff843949753a2ed218502cb269f506f91bd12c43e6', 1, 1796271526),
('e4e9e4bcc2a31da8ad4286187c66aee2b90e4938350fe86ee7c4dfd7568bb767', 1, 1796264891),
('e5104c1c54ca355998bed8dd8f70f8c340576420af120fa5332691c0b41ced93', 1, 1796264974),
('e579d0ae7f2f665fd6b29059d15723652d1eb5af9d0a91824ad60f1f2d3d1cf0', 1, 1796264943),
('e57bb6394154b6a8ea565e88edf6c05de47a9addf8ca61568bd5982447a0c5c4', 1, 1796265200),
('e626eae03e3ef201fd48301ff434cc995a4f09eb45b2c81aec5958bba64ee0f0', 1, 1796264988),
('e7e37197d73b8605ed85e647cdc657d9b9ec1742d6edb3579f792779f2594143', 1, 1796264897),
('e8c9f8c157bea83cf471d34da28a33fa0faa70cf533099ea5bc144aaf013de6a', 1, 1796265011),
('ea312150b63339b9200b05521c98124bcba06ab9583a8f244cbeea3ef7fa9d33', 1, 1796264909),
('eabb59043a234922e8d56b4d7a27a4e3a5d2281743fd0b0b62504641df8f6252', 1, 1796265061),
('eb6ae02614f2fa6ab671ddf041f49162c506a779c701566082aeb02fe89a784f', 1, 1796264957),
('ebc71d4132cb4954d69764be698071ad3c9abd72babe3b7ce88cc545964b4c0f', 1, 1796264994),
('ed889f26f55a8ee9698ad0a80462ae2918b12e3bd69dee744f0cd548083a2f34', 1, 1796265012),
('edbbe909cc67fa6bdc8492c0197b53e74d0c0cc6db7ba125f7dc929091bf54d8', 1, 1796264991),
('edd263ac05f3719e3d44eaf5fa8eb99a21152f20b4585a97065acbc90235884b', 1, 1796264926),
('ee01100ae3e6f6f20b321a9eb624ebffd61205e3fa6a779e3719893a7360fa12', 1, 1796264951),
('ee079326047010c0d339b79719c4714591e904ec898ee04794df76bd14b1fbf2', 1, 1796265054),
('f1312d91ec1603a16e212c7a38d6d8821be1b1917ce886d51023b57de7fa00cb', 1, 1796265044),
('f1404eb42bc3362e391b97db20fc8e200e1f84b19f699c33285589ae2ed186a0', 1, 1796265057),
('f149647ab3f85bb76ba9bdb8e1c4187af99b41e51fb4d13f05ca439503da8558', 1, 1796264925),
('f2521c82da3494e8b105972daaccc696d772e9c6a24d494dc2bd7fcac911c58b', 1, 1796264993),
('f2cb22adb39cafa1fdea6ff643b3f3bf1090c35072e9beb20587e516584eb5d6', 1, 1796264911),
('f3688c51008f1c0226e35a4386046c1e6c3df80a56f0e0163a04ee3c289d4b64', 1, 1796264915),
('f3c780d07a3327d3af39290e9b91c7225732f335a0b6f42a5f36de38fc45a08c', 1, 1796264977),
('f3f2c417b8d24fdc22dd276e89dad7bcc5f0e240abf8a78ab64ea807c6310af4', 1, 1796265009),
('f63fa1e491dbfd31d09037b5822d1d394f4e0ff1c2cc31ab5d88963c48b99063', 1, 1796264996),
('f8e4efca686b7b4ac6006bc9541e49923d3b0557f75bc025bfc7ab65227f5b8e', 1, 1796264929),
('f9317c0efef7fcd887dec6be62fda4e62c4a94a1217cc83d9a9de33c2863f7ab', 1, 1796264997),
('faf926154eef6e5b9ca1bdd14f9f53bfe1497b318f0af0b5257acdcb0e67e038', 1, 1796265060),
('fb3a149cb81b158d2ded70b0710ac8730a89bd46219e56d6f762768d0b80167c', 1, 1796264987),
('fc3cc9bcedbb798ce0b787c77047fbbb5069af339a2616918580b6f2636f53dc', 1, 1796265059),
('fc5e44ac04266fa3c6c68ec7609663816a52f5bcb004e89761e522924085b409', 1, 1796264960),
('fcbf82b8945481afc764105f5ad0d4ca731d6383f39117b257c35ed82aee88be', 1, 1796264923),
('fd192aab0cad436a33a27da03b8385a02f703c24f57f8108bcc134ce60efcfc2', 1, 1796265057),
('fd395e7169b2b062d29547d2dd8ffef9e0e5947fdbf2f1fde3b309cfdfee8d63', 1, 1796265011),
('fe640e480893ad94dcaeb40aea53b840b8e9a3962c032adfb219016b5eac7688', 1, 1796264926),
('ff3ba646e9ad41681a9b883f6e409e2ec7c634d8584964249d6492601229243a', 1, 1796265012),
('ff4c30dad4b2347851d6f439562923573a79045c8790bab7a8f6804e1ec96ddb', 1, 1796265048),
('ffb262bb1d3b82e4ef40e843e83d9603a40db124704aa67686217711a5b76783', 2, 1796274887),
('ffbc4583ab27ea327ddc2eb23e1112a6adc05de35778bf576bc35955a1c311e3', 1, 1796265026);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `observaciones_padron`
--

CREATE TABLE `observaciones_padron` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `importacion_id` bigint(20) UNSIGNED NOT NULL,
  `hoja` varchar(100) NOT NULL,
  `fila` int(10) UNSIGNED NOT NULL,
  `datos` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`datos`)),
  `motivos` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`motivos`)),
  `revisado` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `observaciones_padron`
--

INSERT INTO `observaciones_padron` (`id`, `importacion_id`, `hoja`, `fila`, `datos`, `motivos`, `revisado`) VALUES
(1, 1, '2026-2', 6, '{\"escuela_profesional\":\"EP Administraci\\u00f3n -  Secci\\u00f3n 11\",\"codigo_universitario\":\"201710945\",\"dni\":\"40415089\",\"apellido_paterno\":\"C\\u00e1mara\",\"apellido_materno\":\"Tuanama\",\"nombres\":\"C\\u00e9sar Luis\"}', '[\"C\\u00f3digo universitario duplicado en el libro.\",\"DNI duplicado en el libro.\"]', '2026-12-03 02:12:59'),
(2, 1, '2026-2', 13, '{\"escuela_profesional\":\"EP Administraci\\u00f3n - Seccion 11\",\"codigo_universitario\":\"202211386\",\"dni\":\"5386991\",\"apellido_paterno\":\"Flores\",\"apellido_materno\":\"Calle\",\"nombres\":\"Nehemias\"}', '[\"DNI inv\\u00e1lido o con ceros iniciales ausentes en el archivo.\"]', '2026-12-03 02:12:59'),
(3, 1, '2026-2', 31, '{\"escuela_profesional\":\"EP Administraci\\u00f3n - Seccion 11\",\"codigo_universitario\":\"201710945\",\"dni\":\"40415089\",\"apellido_paterno\":\"C\\u00e1mara\",\"apellido_materno\":\"Tuanama\",\"nombres\":\"C\\u00e9sar Luis\"}', '[\"C\\u00f3digo universitario duplicado en el libro.\",\"DNI duplicado en el libro.\"]', '2026-12-03 02:12:59'),
(4, 1, '2026-2', 104, '{\"escuela_profesional\":\"EP de Contabilidad y Gesti\\u00f3n Tributaria\",\"codigo_universitario\":\"202212870\",\"dni\":\"\",\"apellido_paterno\":\"Shupingahua\",\"apellido_materno\":\"Salas\",\"nombres\":\"Paquita\"}', '[\"DNI inv\\u00e1lido o con ceros iniciales ausentes en el archivo.\"]', '2026-12-03 02:12:59'),
(5, 1, '2026-2', 118, '{\"escuela_profesional\":\"EP de Contabilidad y Gesti\\u00f3n Tributaria - Seccion 11\",\"codigo_universitario\":\"202117747\",\"dni\":\"0 1133462\",\"apellido_paterno\":\"Mel\\u00e9ndez\",\"apellido_materno\":\"Castro\",\"nombres\":\"Merit\"}', '[\"DNI inv\\u00e1lido o con ceros iniciales ausentes en el archivo.\"]', '2026-12-03 02:12:59'),
(6, 1, '2026-2', 179, '{\"escuela_profesional\":\"EP Arquitectura\",\"codigo_universitario\":\"202014806\",\"dni\":\"0943870592\",\"apellido_paterno\":\"Solorzano\",\"apellido_materno\":\"Ibarra\",\"nombres\":\"Cesar Emmanuel\"}', '[\"DNI inv\\u00e1lido o con ceros iniciales ausentes en el archivo.\"]', '2026-12-03 02:12:59'),
(7, 1, '2026-2', 192, '{\"escuela_profesional\":\"EP Ingenier\\u00eda Ambiental\",\"codigo_universitario\":\"202212353\",\"dni\":\"5994373\",\"apellido_paterno\":\"Chanaluisa\",\"apellido_materno\":\"Taipe\",\"nombres\":\"Anderson Gustavo\"}', '[\"DNI inv\\u00e1lido o con ceros iniciales ausentes en el archivo.\"]', '2026-12-03 02:12:59'),
(8, 1, '2026-2', 278, '{\"escuela_profesional\":\"EP Psicolog\\u00eda\",\"codigo_universitario\":\"202212272\",\"dni\":\"504240185\",\"apellido_paterno\":\"Manzano\",\"apellido_materno\":\"Lutuala\",\"nombres\":\"Moises Stalyn\"}', '[\"DNI inv\\u00e1lido o con ceros iniciales ausentes en el archivo.\"]', '2026-12-03 02:12:59'),
(9, 1, '2026-2', 282, '{\"escuela_profesional\":\"EP Psicolog\\u00eda\",\"codigo_universitario\":\"202212309\",\"dni\":\"1728413145\",\"apellido_paterno\":\"Nishve\",\"apellido_materno\":\"Coro\",\"nombres\":\"Delia Reveca\"}', '[\"DNI inv\\u00e1lido o con ceros iniciales ausentes en el archivo.\"]', '2026-12-03 02:12:59'),
(10, 1, '2026-2', 320, '{\"escuela_profesional\":\"EP Psicolog\\u00eda\",\"codigo_universitario\":\"202011872\",\"dni\":\"9028657\",\"apellido_paterno\":\"Vega\",\"apellido_materno\":\"Pastu\\u00f1a\",\"nombres\":\"Byron Jefferson\"}', '[\"DNI inv\\u00e1lido o con ceros iniciales ausentes en el archivo.\"]', '2026-12-03 02:12:59'),
(11, 2, '2026-2', 6, '{\"escuela_profesional\":\"EP Administraci\\u00f3n -  Secci\\u00f3n 11\",\"codigo_universitario\":\"201710945\",\"apellido_paterno\":\"C\\u00e1mara\",\"apellido_materno\":\"Tuanama\",\"nombres\":\"C\\u00e9sar Luis\"}', '[\"C\\u00f3digo universitario duplicado en el libro.\"]', NULL),
(12, 2, '2026-2', 31, '{\"escuela_profesional\":\"EP Administraci\\u00f3n - Seccion 11\",\"codigo_universitario\":\"201710945\",\"apellido_paterno\":\"C\\u00e1mara\",\"apellido_materno\":\"Tuanama\",\"nombres\":\"C\\u00e9sar Luis\"}', '[\"C\\u00f3digo universitario duplicado en el libro.\"]', NULL);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `pases_qr`
--

CREATE TABLE `pases_qr` (
  `id` int(10) UNSIGNED NOT NULL,
  `graduando_id` int(10) UNSIGNED NOT NULL,
  `evento_id` int(10) UNSIGNED NOT NULL,
  `token_seguro` char(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `limite_invitados` tinyint(3) UNSIGNED NOT NULL CHECK (`limite_invitados` <= 4),
  `estado` enum('activo','revocado') NOT NULL DEFAULT 'activo',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `usuarios`
--

CREATE TABLE `usuarios` (
  `id` int(10) UNSIGNED NOT NULL,
  `nombres` varchar(160) NOT NULL,
  `usuario` varchar(64) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `rol` enum('administrador','control') NOT NULL,
  `estado` enum('activo','inactivo') NOT NULL DEFAULT 'activo',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `usuarios`
--

INSERT INTO `usuarios` (`id`, `nombres`, `usuario`, `password_hash`, `rol`, `estado`, `created_at`, `updated_at`) VALUES
(1, 'Control de asistencia', 'control-cf9318c009fe7c9b524583cb', '$2y$10$I1G4RuoRgD/luTv7sNv87emE64sC1ZlgYxwt4QjAeVjresWOP6dEa', 'control', 'activo', '2026-12-03 02:12:38', '2026-12-03 02:12:38');

--
-- Índices para tablas volcadas
--

--
-- Indices de la tabla `accesos_control`
--
ALTER TABLE `accesos_control`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `usuario_id` (`usuario_id`),
  ADD UNIQUE KEY `codigo_autorizado` (`codigo_autorizado`);

--
-- Indices de la tabla `auditoria`
--
ALTER TABLE `auditoria`
  ADD PRIMARY KEY (`id`),
  ADD KEY `usuario_id` (`usuario_id`),
  ADD KEY `entidad` (`entidad`,`entidad_id`);

--
-- Indices de la tabla `eventos`
--
ALTER TABLE `eventos`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `graduandos`
--
ALTER TABLE `graduandos`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `codigo_universitario` (`codigo_universitario`),
  ADD UNIQUE KEY `dni` (`dni`),
  ADD KEY `escuela_profesional` (`escuela_profesional`,`estado`);

--
-- Indices de la tabla `importaciones`
--
ALTER TABLE `importaciones`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `huella` (`huella`),
  ADD KEY `usuario_id` (`usuario_id`);

--
-- Indices de la tabla `ingresos`
--
ALTER TABLE `ingresos`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `identificador_operacion` (`identificador_operacion`),
  ADD UNIQUE KEY `personal_confirmado` (`personal_confirmado`),
  ADD KEY `pase_id` (`pase_id`,`evento_id`),
  ADD KEY `usuario_id` (`usuario_id`),
  ADD KEY `evento_id` (`evento_id`,`estado`,`tipo_ingreso`),
  ADD KEY `pase_id_2` (`pase_id`,`estado`,`tipo_ingreso`);

--
-- Indices de la tabla `intentos`
--
ALTER TABLE `intentos`
  ADD PRIMARY KEY (`clave`),
  ADD KEY `expira` (`expira`);

--
-- Indices de la tabla `observaciones_padron`
--
ALTER TABLE `observaciones_padron`
  ADD PRIMARY KEY (`id`),
  ADD KEY `importacion_id` (`importacion_id`),
  ADD KEY `revisado` (`revisado`);

--
-- Indices de la tabla `pases_qr`
--
ALTER TABLE `pases_qr`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `token_seguro` (`token_seguro`),
  ADD UNIQUE KEY `graduando_id` (`graduando_id`,`evento_id`),
  ADD UNIQUE KEY `id` (`id`,`evento_id`),
  ADD KEY `evento_id` (`evento_id`);

--
-- Indices de la tabla `usuarios`
--
ALTER TABLE `usuarios`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `usuario` (`usuario`);

--
-- AUTO_INCREMENT de las tablas volcadas
--

--
-- AUTO_INCREMENT de la tabla `accesos_control`
--
ALTER TABLE `accesos_control`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT de la tabla `auditoria`
--
ALTER TABLE `auditoria`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=23;

--
-- AUTO_INCREMENT de la tabla `eventos`
--
ALTER TABLE `eventos`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `graduandos`
--
ALTER TABLE `graduandos`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=319;

--
-- AUTO_INCREMENT de la tabla `importaciones`
--
ALTER TABLE `importaciones`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT de la tabla `ingresos`
--
ALTER TABLE `ingresos`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `observaciones_padron`
--
ALTER TABLE `observaciones_padron`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=13;

--
-- AUTO_INCREMENT de la tabla `pases_qr`
--
ALTER TABLE `pases_qr`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `usuarios`
--
ALTER TABLE `usuarios`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- Restricciones para tablas volcadas
--

--
-- Filtros para la tabla `accesos_control`
--
ALTER TABLE `accesos_control`
  ADD CONSTRAINT `accesos_control_ibfk_1` FOREIGN KEY (`usuario_id`) REFERENCES `usuarios` (`id`);

--
-- Filtros para la tabla `auditoria`
--
ALTER TABLE `auditoria`
  ADD CONSTRAINT `auditoria_ibfk_1` FOREIGN KEY (`usuario_id`) REFERENCES `usuarios` (`id`);

--
-- Filtros para la tabla `importaciones`
--
ALTER TABLE `importaciones`
  ADD CONSTRAINT `importaciones_ibfk_1` FOREIGN KEY (`usuario_id`) REFERENCES `usuarios` (`id`);

--
-- Filtros para la tabla `ingresos`
--
ALTER TABLE `ingresos`
  ADD CONSTRAINT `ingresos_ibfk_1` FOREIGN KEY (`pase_id`,`evento_id`) REFERENCES `pases_qr` (`id`, `evento_id`),
  ADD CONSTRAINT `ingresos_ibfk_2` FOREIGN KEY (`usuario_id`) REFERENCES `usuarios` (`id`);

--
-- Filtros para la tabla `observaciones_padron`
--
ALTER TABLE `observaciones_padron`
  ADD CONSTRAINT `observaciones_padron_ibfk_1` FOREIGN KEY (`importacion_id`) REFERENCES `importaciones` (`id`);

--
-- Filtros para la tabla `pases_qr`
--
ALTER TABLE `pases_qr`
  ADD CONSTRAINT `pases_qr_ibfk_1` FOREIGN KEY (`graduando_id`) REFERENCES `graduandos` (`id`),
  ADD CONSTRAINT `pases_qr_ibfk_2` FOREIGN KEY (`evento_id`) REFERENCES `eventos` (`id`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
