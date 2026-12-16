-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Servidor: 127.0.0.1
-- Tiempo de generación: 16-12-2026 a las 14:37:34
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
-- Base de datos: `heladeria_gr01`
--

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `hecom_compl`
--

CREATE TABLE `hecom_compl` (
  `HECOM_CODIGO` char(3) NOT NULL COMMENT 'Código del complemento',
  `HECOM_DESCRI` varchar(50) NOT NULL COMMENT 'Descripción del complemento',
  `HECOM_PRECIO` decimal(6,2) NOT NULL COMMENT 'Precio unitario vigente en dólares',
  `HECOM_IMAGEN` varchar(100) NOT NULL DEFAULT 'default.png' COMMENT 'Nombre del archivo de imagen',
  `XEEST_CODIGO` char(1) NOT NULL DEFAULT 'A' COMMENT 'Estado (A activo, I inactivo)'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='Entidad que registra los complementos (extras) que se agregan al helado';

--
-- Volcado de datos para la tabla `hecom_compl`
--

INSERT INTO `hecom_compl` (`HECOM_CODIGO`, `HECOM_DESCRI`, `HECOM_PRECIO`, `HECOM_IMAGEN`, `XEEST_CODIGO`) VALUES
('GAL', 'Galletas', 0.40, 'galleta.jpg', 'A'),
('GRA', 'Grageas', 0.25, 'grageas.jpg', 'A'),
('PAS', 'Pasas', 0.30, 'pasas.jpg', 'A'),
('QUE', 'Queso', 0.50, 'queso.jpg', 'A');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `hesab_sabor`
--

CREATE TABLE `hesab_sabor` (
  `HESAB_CODIGO` char(3) NOT NULL COMMENT 'Código del sabor',
  `HESAB_DESCRI` varchar(50) NOT NULL COMMENT 'Descripción del sabor',
  `HESAB_PRECIO` decimal(6,2) NOT NULL COMMENT 'Precio unitario vigente en dólares',
  `HESAB_IMAGEN` varchar(100) NOT NULL DEFAULT 'default.png' COMMENT 'Nombre del archivo de imagen',
  `XEEST_CODIGO` char(1) NOT NULL DEFAULT 'A' COMMENT 'Estado (A activo, I inactivo)'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='Entidad que registra los sabores de helado de la carta (combobox de sabores)';

--
-- Volcado de datos para la tabla `hesab_sabor`
--

INSERT INTO `hesab_sabor` (`HESAB_CODIGO`, `HESAB_DESCRI`, `HESAB_PRECIO`, `HESAB_IMAGEN`, `XEEST_CODIGO`) VALUES
('ALM', 'Almendras', 1.75, 'almendras.jpg', 'A'),
('CHI', 'Chicle', 1.50, 'chicle.jpg', 'A'),
('MEN', 'Menta', 1.50, 'menta.jpg', 'A'),
('VAI', 'Vainilla', 1.25, 'vainilla.jpg', 'A');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `hetco_tipco`
--

CREATE TABLE `hetco_tipco` (
  `HETCO_CODIGO` char(3) NOT NULL COMMENT 'Código del tipo cono',
  `HETCO_DESCRI` varchar(50) NOT NULL COMMENT 'Descripción del tipo cono',
  `HETCO_PRECIO` decimal(6,2) NOT NULL COMMENT 'Precio unitario vigente en dólares',
  `HETCO_IMAGEN` varchar(100) NOT NULL DEFAULT 'default.png' COMMENT 'Nombre del archivo de imagen',
  `XEEST_CODIGO` char(1) NOT NULL DEFAULT 'A' COMMENT 'Estado (A activo, I inactivo)'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='Entidad que registra los tipos de cono de la carta (combobox de conos)';

--
-- Volcado de datos para la tabla `hetco_tipco`
--

INSERT INTO `hetco_tipco` (`HETCO_CODIGO`, `HETCO_DESCRI`, `HETCO_PRECIO`, `HETCO_IMAGEN`, `XEEST_CODIGO`) VALUES
('CHO', 'Chocolate', 0.75, 'chocolate.jpg', 'A'),
('MIX', 'Mixto', 1.00, 'mixto.jpg', 'A'),
('VAI', 'Vainilla', 0.50, 'vainilla.jpg', 'A');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `pecar_cargo`
--

CREATE TABLE `pecar_cargo` (
  `PEDEP_CODIGO` char(3) NOT NULL COMMENT 'Código del departamento asociado',
  `PECAR_CODIGO` char(3) NOT NULL COMMENT 'Código del cargo dentro del departamento',
  `PECAR_DESCRI` varchar(50) DEFAULT NULL COMMENT 'Descripción del cargo'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='Entidad utilizada para realizar la gestión de los cargos que pertenecerán a un departamento';

--
-- Volcado de datos para la tabla `pecar_cargo`
--

INSERT INTO `pecar_cargo` (`PEDEP_CODIGO`, `PECAR_CODIGO`, `PECAR_DESCRI`) VALUES
('ADM', '001', 'Gerente general'),
('ADM', '002', 'Asistente administrativo'),
('BOD', '001', 'Bodeguero'),
('CAJ', '001', 'Cajero'),
('PRO', '001', 'Maestro heladero'),
('PRO', '002', 'Auxiliar de producción'),
('SIS', '001', 'Analista de sistemas'),
('VEN', '001', 'Heladero vendedor'),
('VEN', '002', 'Supervisor de ventas');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `pedep_depar`
--

CREATE TABLE `pedep_depar` (
  `PEDEP_CODIGO` char(3) NOT NULL COMMENT 'Código del departamento',
  `PEDEP_DESCRIP` varchar(50) DEFAULT NULL COMMENT 'Descripción del departamento'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='Entidad utilizada para realizar la gestión de los diferentes departamentos de la empresa';

--
-- Volcado de datos para la tabla `pedep_depar`
--

INSERT INTO `pedep_depar` (`PEDEP_CODIGO`, `PEDEP_DESCRIP`) VALUES
('ADM', 'Administración'),
('BOD', 'Bodega'),
('CAJ', 'Caja'),
('PRO', 'Producción'),
('SIS', 'Tecnología'),
('VEN', 'Ventas y Atención');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `peesc_civil`
--

CREATE TABLE `peesc_civil` (
  `PEESC_CODIGO` char(1) NOT NULL COMMENT 'Código del estado civil (S, C, D, V, U)',
  `PEESC_DESCRI` varchar(50) DEFAULT NULL COMMENT 'Descripción del estado civil'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='Entidad utilizada para la gestión del estado civil de una persona';

--
-- Volcado de datos para la tabla `peesc_civil`
--

INSERT INTO `peesc_civil` (`PEESC_CODIGO`, `PEESC_DESCRI`) VALUES
('C', 'Casado'),
('D', 'Divorciado'),
('S', 'Soltero'),
('U', 'Unión libre'),
('V', 'Viudo');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `pegen_genero`
--

CREATE TABLE `pegen_genero` (
  `PEGEN_CODIGO` char(1) NOT NULL COMMENT 'Código del género (M, F, O)',
  `PEGEN_DESCRI` varchar(50) DEFAULT NULL COMMENT 'Descripción del género'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='Entidad utilizada para gestionar el género de una persona';

--
-- Volcado de datos para la tabla `pegen_genero`
--

INSERT INTO `pegen_genero` (`PEGEN_CODIGO`, `PEGEN_DESCRI`) VALUES
('F', 'Femenino'),
('M', 'Masculino');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `peper_perso`
--

CREATE TABLE `peper_perso` (
  `PEPER_CODIGO` char(10) NOT NULL COMMENT 'Código único identificador de la persona',
  `PEGEN_CODIGO` char(1) NOT NULL COMMENT 'Código del género',
  `PEESC_CODIGO` char(1) NOT NULL COMMENT 'Código del estado civil',
  `PEPER_APELLI` varchar(50) NOT NULL COMMENT 'Apellidos de la persona',
  `PEPER_NOMBRE` varchar(50) NOT NULL COMMENT 'Nombres de la persona',
  `PEPER_FECNAC` date NOT NULL COMMENT 'Fecha de nacimiento',
  `PEPER_CEDULA` varchar(10) DEFAULT NULL COMMENT 'Número de cédula de identidad ecuatoriana',
  `PEPER_PASAPO` varchar(15) DEFAULT NULL COMMENT 'Número de pasaporte o identificación extranjera',
  `PEPER_EMAIL` varchar(50) DEFAULT NULL COMMENT 'Correo electrónico de contacto',
  `PEPER_CARFAM` decimal(2,0) NOT NULL DEFAULT 0 COMMENT 'Número de cargas familiares',
  `PEPER_FOTO` varchar(100) NOT NULL DEFAULT 'default.png' COMMENT 'Ruta o nombre de la foto de perfil',
  `PEPER_DISCAPACIDAD` char(1) NOT NULL DEFAULT 'N' COMMENT 'Indicador de discapacidad (S/N)'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='Entidad utilizada para gestionar las personas que harán uso del sistema';

--
-- Volcado de datos para la tabla `peper_perso`
--

INSERT INTO `peper_perso` (`PEPER_CODIGO`, `PEGEN_CODIGO`, `PEESC_CODIGO`, `PEPER_APELLI`, `PEPER_NOMBRE`, `PEPER_FECNAC`, `PEPER_CEDULA`, `PEPER_PASAPO`, `PEPER_EMAIL`, `PEPER_CARFAM`, `PEPER_FOTO`, `PEPER_DISCAPACIDAD`) VALUES
('PER-000001', 'M', 'S', 'Sullivan', 'James', '2000-01-01', '1234567897', NULL, NULL, 0, 'PER-000001.jpg', 'N'),
('PER-000002', 'F', 'S', 'Benítez Ortega', 'Camila Andrea', '1999-04-12', '1712345675', NULL, 'camila.benitez@heladeria.example.com', 0, 'default.png', 'N'),
('PER-000003', 'M', 'C', 'Cevallos Ruiz', 'Mateo Sebastián', '1990-08-23', '0918765439', NULL, 'mateo.cevallos@heladeria.example.com', 0, 'default.png', 'N'),
('PER-000004', 'F', 'C', 'Delgado Mora', 'Valeria Sofía', '1987-11-02', '0104567896', NULL, 'valeria.delgado@heladeria.example.com', 0, 'default.png', 'N'),
('PER-000005', 'M', 'S', 'Espinoza Vega', 'Joel Alejandro', '2001-02-17', '1309876546', NULL, 'joel.espinoza@heladeria.example.com', 0, 'default.png', 'N'),
('PER-000006', 'F', 'U', 'Franco Lozada', 'Daniela Paz', '1995-06-30', '0603456781', NULL, 'daniela.franco@heladeria.example.com', 0, 'default.png', 'N');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `vecli_clien`
--

CREATE TABLE `vecli_clien` (
  `VECLI_CEDULA` char(10) NOT NULL COMMENT 'Cédula ecuatoriana del cliente (módulo 10)',
  `VECLI_NOMBRE` varchar(60) NOT NULL COMMENT 'Nombres del cliente',
  `VECLI_APELLI` varchar(60) NOT NULL COMMENT 'Apellidos del cliente',
  `VECLI_EMAIL` varchar(100) NOT NULL COMMENT 'Correo electrónico del cliente',
  `VECLI_FOTO` varchar(100) NOT NULL DEFAULT 'default.png' COMMENT 'Nombre del archivo de la foto del cliente',
  `XEEST_CODIGO` char(1) NOT NULL DEFAULT 'A' COMMENT 'Estado (A activo, I inactivo)'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='Entidad que registra los clientes de la heladería';

--
-- Volcado de datos para la tabla `vecli_clien`
--

INSERT INTO `vecli_clien` (`VECLI_CEDULA`, `VECLI_NOMBRE`, `VECLI_APELLI`, `VECLI_EMAIL`, `VECLI_FOTO`, `XEEST_CODIGO`) VALUES
('0502345671', 'Sara Isabel', 'León Ramírez', 'sara.leon@correo.example.com', 'default.png', 'A'),
('0923456784', 'Andrés Felipe', 'Herrera Castro', 'andres.herrera@correo.example.com', 'default.png', 'A'),
('1105678906', 'Paula Andrea', 'Ibarra Solís', 'paula.ibarra@correo.example.com', 'default.png', 'A'),
('1701234567', 'Lucía Fernanda', 'Gómez Paredes', 'lucia.gomez@correo.example.com', 'default.png', 'A'),
('1753289048', 'Miguel Angel', 'Caiza Oña', 'caizaangel425@gmail.com', '1753289048_1797279893934.jpg', 'A'),
('1807654320', 'Diego Martín', 'Jaramillo León', 'diego.jaramillo@correo.example.com', 'default.png', 'A');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `vedpc_detco`
--

CREATE TABLE `vedpc_detco` (
  `VEPED_CODIGO` int(11) NOT NULL COMMENT 'Pedido al que pertenece',
  `HECOM_CODIGO` char(3) NOT NULL COMMENT 'Complemento agregado',
  `VEDPC_PRECIO` decimal(6,2) NOT NULL COMMENT 'Precio del complemento al momento de la venta'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='Entidad que registra los complementos de cada pedido con el precio cobrado';

--
-- Volcado de datos para la tabla `vedpc_detco`
--

INSERT INTO `vedpc_detco` (`VEPED_CODIGO`, `HECOM_CODIGO`, `VEDPC_PRECIO`) VALUES
(1, 'QUE', 0.50),
(3, 'GAL', 0.40),
(3, 'GRA', 0.25),
(4, 'GAL', 0.40),
(4, 'PAS', 0.30),
(4, 'QUE', 0.50),
(5, 'GRA', 0.25),
(5, 'PAS', 0.30);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `veped_pedid`
--

CREATE TABLE `veped_pedid` (
  `VEPED_CODIGO` int(11) NOT NULL COMMENT 'Número secuencial del pedido',
  `VECLI_CEDULA` char(10) NOT NULL COMMENT 'Cliente que realiza el pedido',
  `HESAB_CODIGO` char(3) NOT NULL COMMENT 'Sabor de helado elegido',
  `HETCO_CODIGO` char(3) NOT NULL COMMENT 'Tipo de cono elegido',
  `XEUSU_LOGIN` varchar(64) NOT NULL COMMENT 'Login del usuario que registró el pedido',
  `VEPED_FECHA` datetime NOT NULL COMMENT 'Fecha y hora del pedido',
  `VEPED_PRESAB` decimal(6,2) NOT NULL COMMENT 'Precio del sabor al momento de la venta',
  `VEPED_PRECON` decimal(6,2) NOT NULL COMMENT 'Precio del cono al momento de la venta',
  `VEPED_SUBTOT` decimal(8,2) NOT NULL COMMENT 'Sabor + cono + complementos',
  `VEPED_IVA` decimal(8,2) NOT NULL COMMENT 'IVA 15 % del subtotal',
  `VEPED_TOTAL` decimal(8,2) NOT NULL COMMENT 'Subtotal + IVA',
  `XEEST_CODIGO` char(1) NOT NULL DEFAULT 'A' COMMENT 'Estado del pedido (A activo, I anulado)'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='Entidad que registra los pedidos de helado (cabecera con importes)';

--
-- Volcado de datos para la tabla `veped_pedid`
--

INSERT INTO `veped_pedid` (`VEPED_CODIGO`, `VECLI_CEDULA`, `HESAB_CODIGO`, `HETCO_CODIGO`, `XEUSU_LOGIN`, `VEPED_FECHA`, `VEPED_PRESAB`, `VEPED_PRECON`, `VEPED_SUBTOT`, `VEPED_IVA`, `VEPED_TOTAL`, `XEEST_CODIGO`) VALUES
(1, '1701234567', 'ALM', 'MIX', 'cbenitez', '2026-12-09 10:15:00', 1.75, 1.00, 3.25, 0.49, 3.74, 'A'),
(2, '0923456784', 'CHI', 'VAI', 'cbenitez', '2026-12-09 11:02:00', 1.50, 0.50, 2.00, 0.30, 2.30, 'A'),
(3, '1105678906', 'MEN', 'CHO', 'cbenitez', '2026-12-09 15:40:00', 1.50, 0.75, 2.90, 0.44, 3.34, 'A'),
(4, '1701234567', 'VAI', 'MIX', 'cbenitez', '2026-12-09 17:25:00', 1.25, 1.00, 3.45, 0.52, 3.97, 'A'),
(5, '1753289048', 'ALM', 'MIX', 'sullivan', '2026-12-14 15:25:39', 1.75, 1.00, 3.30, 0.50, 3.80, 'I');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `xeest_estad`
--

CREATE TABLE `xeest_estad` (
  `XEEST_CODIGO` char(1) NOT NULL COMMENT 'Código del estado de la entidad',
  `XEEST_DESCRI` varchar(50) NOT NULL COMMENT 'Descripción del estado'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='Entidad utilizada para gestionar el estado de las diferentes tablas';

--
-- Volcado de datos para la tabla `xeest_estad`
--

INSERT INTO `xeest_estad` (`XEEST_CODIGO`, `XEEST_DESCRI`) VALUES
('A', 'Activo'),
('B', 'Bloqueado'),
('I', 'Inactivo');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `xeopc_opcio`
--

CREATE TABLE `xeopc_opcio` (
  `XEOPC_CODIGO` char(3) NOT NULL COMMENT 'Código de la opción del sistema',
  `XESIS_CODIGO` char(1) NOT NULL COMMENT 'Código del subsistema al que pertenece',
  `XEOPC_DESCRI` varchar(100) NOT NULL COMMENT 'Descripción o etiqueta de la opción de menú'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='Entidad utilizada para realizar el registro de las diferentes opciones de un sistema';

--
-- Volcado de datos para la tabla `xeopc_opcio`
--

INSERT INTO `xeopc_opcio` (`XEOPC_CODIGO`, `XESIS_CODIGO`, `XEOPC_DESCRI`) VALUES
('1B1', '1', 'Departamentos'),
('1B2', '1', 'Cargos'),
('1B3', '1', 'Personas'),
('2B1', '2', 'Clientes'),
('2P1', '2', 'Registrar pedido'),
('2P2', '2', 'Consultar / anular pedidos'),
('2R1', '2', 'Reporte de pedidos por fechas'),
('2R2', '2', 'Reporte de ventas por producto'),
('3B2', '3', 'Usuarios'),
('3B3', '3', 'Perfiles'),
('3B4', '3', 'Opciones'),
('3P1', '3', 'Cambiar clave'),
('3P2', '3', 'Asignar usuario a perfil'),
('3P3', '3', 'Asignar opción a perfil'),
('4B1', '4', 'Sabores de helado'),
('4B2', '4', 'Tipos de cono'),
('4B3', '4', 'Complementos'),
('4R1', '4', 'Reporte de la carta');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `xeoxp_opcpe`
--

CREATE TABLE `xeoxp_opcpe` (
  `XEOPC_CODIGO` char(3) NOT NULL COMMENT 'Código de la opción del sistema',
  `XEPER_CODIGO` char(8) NOT NULL COMMENT 'Código del perfil asignado',
  `XEOXP_FECASI` date NOT NULL COMMENT 'Fecha de asignación de la opción al perfil',
  `XEOXP_FECRET` date DEFAULT NULL COMMENT 'Fecha de retiro de la opción'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='Entidad utilizada para llevar el registro de las opciones que pertenecen a un perfil';

--
-- Volcado de datos para la tabla `xeoxp_opcpe`
--

INSERT INTO `xeoxp_opcpe` (`XEOPC_CODIGO`, `XEPER_CODIGO`, `XEOXP_FECASI`, `XEOXP_FECRET`) VALUES
('1B1', 'ADMIN001', '2026-12-09', NULL),
('1B1', 'PERS0001', '2026-12-09', NULL),
('1B2', 'ADMIN001', '2026-12-09', NULL),
('1B2', 'PERS0001', '2026-12-09', NULL),
('1B3', 'ADMIN001', '2026-12-09', NULL),
('1B3', 'PERS0001', '2026-12-09', NULL),
('2B1', 'ADMIN001', '2026-12-09', NULL),
('2B1', 'VEND0001', '2026-12-09', NULL),
('2P1', 'ADMIN001', '2026-12-09', NULL),
('2P1', 'VEND0001', '2026-12-09', NULL),
('2P2', 'ADMIN001', '2026-12-09', NULL),
('2P2', 'VEND0001', '2026-12-09', NULL),
('2R1', 'ADMIN001', '2026-12-09', NULL),
('2R1', 'CONS0001', '2026-12-09', NULL),
('2R2', 'ADMIN001', '2026-12-09', NULL),
('2R2', 'CONS0001', '2026-12-09', NULL),
('3B2', 'ADMIN001', '2026-12-09', NULL),
('3B2', 'SEGU0001', '2026-12-09', NULL),
('3B3', 'ADMIN001', '2026-12-09', NULL),
('3B3', 'SEGU0001', '2026-12-09', NULL),
('3B4', 'ADMIN001', '2026-12-09', NULL),
('3B4', 'SEGU0001', '2026-12-09', NULL),
('3P1', 'ADMIN001', '2026-12-09', NULL),
('3P1', 'CONS0001', '2026-12-09', NULL),
('3P1', 'PERS0001', '2026-12-09', NULL),
('3P1', 'SEGU0001', '2026-12-09', NULL),
('3P1', 'VEND0001', '2026-12-09', NULL),
('3P2', 'ADMIN001', '2026-12-09', NULL),
('3P2', 'SEGU0001', '2026-12-09', NULL),
('3P3', 'ADMIN001', '2026-12-09', NULL),
('3P3', 'SEGU0001', '2026-12-09', NULL),
('4B1', 'ADMIN001', '2026-12-09', NULL),
('4B2', 'ADMIN001', '2026-12-09', NULL),
('4B3', 'ADMIN001', '2026-12-09', NULL),
('4R1', 'ADMIN001', '2026-12-09', NULL),
('4R1', 'CONS0001', '2026-12-09', NULL),
('4R1', 'VEND0001', '2026-12-09', NULL);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `xeper_perfi`
--

CREATE TABLE `xeper_perfi` (
  `XEPER_CODIGO` char(8) NOT NULL COMMENT 'Código identificador del perfil',
  `XEPER_DESCRI` varchar(100) NOT NULL COMMENT 'Descripción del perfil',
  `XEPER_OBSER` text DEFAULT NULL COMMENT 'Observaciones del perfil'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='Entidad utilizada para realizar la gestión de los diferentes perfiles';

--
-- Volcado de datos para la tabla `xeper_perfi`
--

INSERT INTO `xeper_perfi` (`XEPER_CODIGO`, `XEPER_DESCRI`, `XEPER_OBSER`) VALUES
('ADMIN001', 'Administrador del sistema', 'Acceso total a todos los subsistemas'),
('CONS0001', 'Solo consulta', 'Lectura de reportes sin modificación'),
('PERS0001', 'Gestor de personal', 'Departamentos, cargos y personas'),
('SEGU0001', 'Administrador de seguridad', 'Gestión de usuarios, perfiles y opciones'),
('VEND0001', 'Vendedor', 'Clientes, registro y consulta de pedidos');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `xesis_siste`
--

CREATE TABLE `xesis_siste` (
  `XESIS_CODIGO` char(1) NOT NULL COMMENT 'Código identificador del subsistema',
  `XESIS_DESCRI` varchar(50) NOT NULL COMMENT 'Descripción del subsistema'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='Entidad utilizada para realizar la gestión de los diferentes subsistemas';

--
-- Volcado de datos para la tabla `xesis_siste`
--

INSERT INTO `xesis_siste` (`XESIS_CODIGO`, `XESIS_DESCRI`) VALUES
('1', 'Personal'),
('2', 'Ventas'),
('3', 'Seguridad'),
('4', 'Heladería');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `xeusu_usuar`
--

CREATE TABLE `xeusu_usuar` (
  `XEUSU_PASWD` varchar(64) NOT NULL COMMENT 'Identificador de acceso o login/hash seguro',
  `XEUSU_LOGIN` varchar(64) NOT NULL COMMENT 'Nombre de usuario (login) único',
  `XEUSU_SALT` char(32) NOT NULL COMMENT 'Salt aleatorio en hexadecimal para PBKDF2',
  `XEEST_CODIGO` char(1) NOT NULL COMMENT 'Estado del usuario (A activo, I inactivo, B bloqueado)',
  `PEPER_CODIGO` char(10) NOT NULL COMMENT 'Persona asociada al usuario',
  `XEUSU_FECCRE` datetime NOT NULL COMMENT 'Fecha y hora de creación de la cuenta',
  `XEUSU_FECMOD` datetime NOT NULL COMMENT 'Fecha y hora de última modificación',
  `XEUSU_PIEFIR` varchar(100) NOT NULL COMMENT 'Pie de firma digital o leyenda de responsabilidad'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='Entidad relacionada para gestionar los usuarios que ingresan al sistema';

--
-- Volcado de datos para la tabla `xeusu_usuar`
--

INSERT INTO `xeusu_usuar` (`XEUSU_PASWD`, `XEUSU_LOGIN`, `XEUSU_SALT`, `XEEST_CODIGO`, `PEPER_CODIGO`, `XEUSU_FECCRE`, `XEUSU_FECMOD`, `XEUSU_PIEFIR`) VALUES
('628132eae65b02df0004f3c6c557a3bee55d61f568e5ab1b453dc2b51d2580a2', 'sullivan', '6ed25772c7ee425ca620e646abdf944a', 'A', 'PER-000001', '2026-12-09 08:00:00', '2026-12-09 08:00:01', 'Administrador del sistema'),
('9253b627d7da8dfd09fc5bdd12f88efad2d30c42f649a8d1c7ce4645ded46f3e', 'cbenitez', 'a1b2c3d4e5f60718293a4b5c6d7e8f90', 'A', 'PER-000002', '2026-12-09 08:05:00', '2026-12-09 08:05:00', 'Benítez Camila');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `xeuxp_usupe`
--

CREATE TABLE `xeuxp_usupe` (
  `XEUSU_PASWD` varchar(64) NOT NULL COMMENT 'Usuario del sistema',
  `XEPER_CODIGO` char(8) NOT NULL COMMENT 'Perfil asignado al usuario',
  `XEUXP_FECASI` date NOT NULL COMMENT 'Fecha de asignación del perfil al usuario',
  `XEUXP_FECRET` date DEFAULT NULL COMMENT 'Fecha de retiro del perfil'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='Entidad utilizada para realizar el registro de los diferentes usuarios que pertenecen a un perfil';

--
-- Volcado de datos para la tabla `xeuxp_usupe`
--

INSERT INTO `xeuxp_usupe` (`XEUSU_PASWD`, `XEPER_CODIGO`, `XEUXP_FECASI`, `XEUXP_FECRET`) VALUES
('628132eae65b02df0004f3c6c557a3bee55d61f568e5ab1b453dc2b51d2580a2', 'ADMIN001', '2026-12-09', NULL),
('9253b627d7da8dfd09fc5bdd12f88efad2d30c42f649a8d1c7ce4645ded46f3e', 'VEND0001', '2026-12-09', NULL);

--
-- Índices para tablas volcadas
--

--
-- Indices de la tabla `hecom_compl`
--
ALTER TABLE `hecom_compl`
  ADD PRIMARY KEY (`HECOM_CODIGO`),
  ADD KEY `FK_HR_XEEST_HECOM` (`XEEST_CODIGO`);

--
-- Indices de la tabla `hesab_sabor`
--
ALTER TABLE `hesab_sabor`
  ADD PRIMARY KEY (`HESAB_CODIGO`),
  ADD KEY `FK_HR_XEEST_HESAB` (`XEEST_CODIGO`);

--
-- Indices de la tabla `hetco_tipco`
--
ALTER TABLE `hetco_tipco`
  ADD PRIMARY KEY (`HETCO_CODIGO`),
  ADD KEY `FK_HR_XEEST_HETCO` (`XEEST_CODIGO`);

--
-- Indices de la tabla `pecar_cargo`
--
ALTER TABLE `pecar_cargo`
  ADD PRIMARY KEY (`PEDEP_CODIGO`,`PECAR_CODIGO`);

--
-- Indices de la tabla `pedep_depar`
--
ALTER TABLE `pedep_depar`
  ADD PRIMARY KEY (`PEDEP_CODIGO`);

--
-- Indices de la tabla `peesc_civil`
--
ALTER TABLE `peesc_civil`
  ADD PRIMARY KEY (`PEESC_CODIGO`);

--
-- Indices de la tabla `pegen_genero`
--
ALTER TABLE `pegen_genero`
  ADD PRIMARY KEY (`PEGEN_CODIGO`);

--
-- Indices de la tabla `peper_perso`
--
ALTER TABLE `peper_perso`
  ADD PRIMARY KEY (`PEPER_CODIGO`),
  ADD KEY `FK_PR_PEGEN_PEPER` (`PEGEN_CODIGO`),
  ADD KEY `FK_PR_PEESC_PEPER` (`PEESC_CODIGO`);

--
-- Indices de la tabla `vecli_clien`
--
ALTER TABLE `vecli_clien`
  ADD PRIMARY KEY (`VECLI_CEDULA`),
  ADD KEY `FK_VR_XEEST_VECLI` (`XEEST_CODIGO`);

--
-- Indices de la tabla `vedpc_detco`
--
ALTER TABLE `vedpc_detco`
  ADD PRIMARY KEY (`VEPED_CODIGO`,`HECOM_CODIGO`),
  ADD KEY `FK_VR_HECOM_VEDPC` (`HECOM_CODIGO`);

--
-- Indices de la tabla `veped_pedid`
--
ALTER TABLE `veped_pedid`
  ADD PRIMARY KEY (`VEPED_CODIGO`),
  ADD KEY `FK_VR_VECLI_VEPED` (`VECLI_CEDULA`),
  ADD KEY `FK_VR_HESAB_VEPED` (`HESAB_CODIGO`),
  ADD KEY `FK_VR_HETCO_VEPED` (`HETCO_CODIGO`),
  ADD KEY `FK_VR_XEUSU_VEPED` (`XEUSU_LOGIN`),
  ADD KEY `FK_VR_XEEST_VEPED` (`XEEST_CODIGO`);

--
-- Indices de la tabla `xeest_estad`
--
ALTER TABLE `xeest_estad`
  ADD PRIMARY KEY (`XEEST_CODIGO`);

--
-- Indices de la tabla `xeopc_opcio`
--
ALTER TABLE `xeopc_opcio`
  ADD PRIMARY KEY (`XEOPC_CODIGO`),
  ADD KEY `FK_XR_XESIS_XEOPC` (`XESIS_CODIGO`);

--
-- Indices de la tabla `xeoxp_opcpe`
--
ALTER TABLE `xeoxp_opcpe`
  ADD PRIMARY KEY (`XEOPC_CODIGO`,`XEPER_CODIGO`,`XEOXP_FECASI`),
  ADD KEY `FK_XR_XEPER_XEOXP` (`XEPER_CODIGO`);

--
-- Indices de la tabla `xeper_perfi`
--
ALTER TABLE `xeper_perfi`
  ADD PRIMARY KEY (`XEPER_CODIGO`);

--
-- Indices de la tabla `xesis_siste`
--
ALTER TABLE `xesis_siste`
  ADD PRIMARY KEY (`XESIS_CODIGO`);

--
-- Indices de la tabla `xeusu_usuar`
--
ALTER TABLE `xeusu_usuar`
  ADD PRIMARY KEY (`XEUSU_PASWD`),
  ADD UNIQUE KEY `AK_XEUSU_LOGIN_XEUSU` (`XEUSU_LOGIN`),
  ADD KEY `FK_XR_XEEST_XEUSU` (`XEEST_CODIGO`),
  ADD KEY `FK_XR_PEPER_XEUSU` (`PEPER_CODIGO`);

--
-- Indices de la tabla `xeuxp_usupe`
--
ALTER TABLE `xeuxp_usupe`
  ADD PRIMARY KEY (`XEUSU_PASWD`,`XEPER_CODIGO`,`XEUXP_FECASI`),
  ADD KEY `FK_XR_XEPER_XEUXP` (`XEPER_CODIGO`);

--
-- AUTO_INCREMENT de las tablas volcadas
--

--
-- AUTO_INCREMENT de la tabla `veped_pedid`
--
ALTER TABLE `veped_pedid`
  MODIFY `VEPED_CODIGO` int(11) NOT NULL AUTO_INCREMENT COMMENT 'Número secuencial del pedido', AUTO_INCREMENT=6;

--
-- Restricciones para tablas volcadas
--

--
-- Filtros para la tabla `hecom_compl`
--
ALTER TABLE `hecom_compl`
  ADD CONSTRAINT `FK_HR_XEEST_HECOM` FOREIGN KEY (`XEEST_CODIGO`) REFERENCES `xeest_estad` (`XEEST_CODIGO`) ON UPDATE CASCADE;

--
-- Filtros para la tabla `hesab_sabor`
--
ALTER TABLE `hesab_sabor`
  ADD CONSTRAINT `FK_HR_XEEST_HESAB` FOREIGN KEY (`XEEST_CODIGO`) REFERENCES `xeest_estad` (`XEEST_CODIGO`) ON UPDATE CASCADE;

--
-- Filtros para la tabla `hetco_tipco`
--
ALTER TABLE `hetco_tipco`
  ADD CONSTRAINT `FK_HR_XEEST_HETCO` FOREIGN KEY (`XEEST_CODIGO`) REFERENCES `xeest_estad` (`XEEST_CODIGO`) ON UPDATE CASCADE;

--
-- Filtros para la tabla `pecar_cargo`
--
ALTER TABLE `pecar_cargo`
  ADD CONSTRAINT `FK_PR_PEDEP_PECAR` FOREIGN KEY (`PEDEP_CODIGO`) REFERENCES `pedep_depar` (`PEDEP_CODIGO`) ON UPDATE CASCADE;

--
-- Filtros para la tabla `peper_perso`
--
ALTER TABLE `peper_perso`
  ADD CONSTRAINT `FK_PR_PEESC_PEPER` FOREIGN KEY (`PEESC_CODIGO`) REFERENCES `peesc_civil` (`PEESC_CODIGO`) ON UPDATE CASCADE,
  ADD CONSTRAINT `FK_PR_PEGEN_PEPER` FOREIGN KEY (`PEGEN_CODIGO`) REFERENCES `pegen_genero` (`PEGEN_CODIGO`) ON UPDATE CASCADE;

--
-- Filtros para la tabla `vecli_clien`
--
ALTER TABLE `vecli_clien`
  ADD CONSTRAINT `FK_VR_XEEST_VECLI` FOREIGN KEY (`XEEST_CODIGO`) REFERENCES `xeest_estad` (`XEEST_CODIGO`) ON UPDATE CASCADE;

--
-- Filtros para la tabla `vedpc_detco`
--
ALTER TABLE `vedpc_detco`
  ADD CONSTRAINT `FK_VR_HECOM_VEDPC` FOREIGN KEY (`HECOM_CODIGO`) REFERENCES `hecom_compl` (`HECOM_CODIGO`) ON UPDATE CASCADE,
  ADD CONSTRAINT `FK_VR_VEPED_VEDPC` FOREIGN KEY (`VEPED_CODIGO`) REFERENCES `veped_pedid` (`VEPED_CODIGO`) ON UPDATE CASCADE;

--
-- Filtros para la tabla `veped_pedid`
--
ALTER TABLE `veped_pedid`
  ADD CONSTRAINT `FK_VR_HESAB_VEPED` FOREIGN KEY (`HESAB_CODIGO`) REFERENCES `hesab_sabor` (`HESAB_CODIGO`) ON UPDATE CASCADE,
  ADD CONSTRAINT `FK_VR_HETCO_VEPED` FOREIGN KEY (`HETCO_CODIGO`) REFERENCES `hetco_tipco` (`HETCO_CODIGO`) ON UPDATE CASCADE,
  ADD CONSTRAINT `FK_VR_VECLI_VEPED` FOREIGN KEY (`VECLI_CEDULA`) REFERENCES `vecli_clien` (`VECLI_CEDULA`) ON UPDATE CASCADE,
  ADD CONSTRAINT `FK_VR_XEEST_VEPED` FOREIGN KEY (`XEEST_CODIGO`) REFERENCES `xeest_estad` (`XEEST_CODIGO`) ON UPDATE CASCADE,
  ADD CONSTRAINT `FK_VR_XEUSU_VEPED` FOREIGN KEY (`XEUSU_LOGIN`) REFERENCES `xeusu_usuar` (`XEUSU_LOGIN`) ON UPDATE CASCADE;

--
-- Filtros para la tabla `xeopc_opcio`
--
ALTER TABLE `xeopc_opcio`
  ADD CONSTRAINT `FK_XR_XESIS_XEOPC` FOREIGN KEY (`XESIS_CODIGO`) REFERENCES `xesis_siste` (`XESIS_CODIGO`) ON UPDATE CASCADE;

--
-- Filtros para la tabla `xeoxp_opcpe`
--
ALTER TABLE `xeoxp_opcpe`
  ADD CONSTRAINT `FK_XR_XEOPC_XEOXP` FOREIGN KEY (`XEOPC_CODIGO`) REFERENCES `xeopc_opcio` (`XEOPC_CODIGO`) ON UPDATE CASCADE,
  ADD CONSTRAINT `FK_XR_XEPER_XEOXP` FOREIGN KEY (`XEPER_CODIGO`) REFERENCES `xeper_perfi` (`XEPER_CODIGO`) ON UPDATE CASCADE;

--
-- Filtros para la tabla `xeusu_usuar`
--
ALTER TABLE `xeusu_usuar`
  ADD CONSTRAINT `FK_XR_PEPER_XEUSU` FOREIGN KEY (`PEPER_CODIGO`) REFERENCES `peper_perso` (`PEPER_CODIGO`) ON UPDATE CASCADE,
  ADD CONSTRAINT `FK_XR_XEEST_XEUSU` FOREIGN KEY (`XEEST_CODIGO`) REFERENCES `xeest_estad` (`XEEST_CODIGO`) ON UPDATE CASCADE;

--
-- Filtros para la tabla `xeuxp_usupe`
--
ALTER TABLE `xeuxp_usupe`
  ADD CONSTRAINT `FK_XR_XEPER_XEUXP` FOREIGN KEY (`XEPER_CODIGO`) REFERENCES `xeper_perfi` (`XEPER_CODIGO`) ON UPDATE CASCADE,
  ADD CONSTRAINT `FK_XR_XEUSU_XEUXP` FOREIGN KEY (`XEUSU_PASWD`) REFERENCES `xeusu_usuar` (`XEUSU_PASWD`) ON UPDATE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
