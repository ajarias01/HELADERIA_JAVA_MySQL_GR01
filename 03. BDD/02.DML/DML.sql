-- =============================================================================
-- DML - Data Manipulation Language
-- Sistema: Sistema de Gestión de la Heladería Master Monster (SGHM)
-- Base de datos: heladeria_gr01
-- Motor: MySQL 8 / MariaDB 10.4 o superior (InnoDB, utf8mb4)
-- Grupo 1 - Desarrollo Web Avanzado (Arias Alan, Caiza Miguel, Charij Sebastián)
-- Ejecutar DESPUÉS de DDL.sql
-- Todas las cédulas cumplen el algoritmo de validación ecuatoriano (módulo 10).
-- Contraseñas: PBKDF2WithHmacSHA256, 210000 iteraciones, 256 bits, salt de 16 bytes (hex).
-- Usuarios de prueba:
--   sullivan / Sulley2026! -> perfil ADMIN001 (clave normal)
--   cbenitez / Helado2026! -> perfil VEND0001 (clave temporal)
-- Pedidos: subtotal = sabor + cono + complementos; IVA 15 % (2 decimales); total = subtotal + IVA.
-- =============================================================================

USE heladeria_gr01;
SET NAMES utf8mb4;

START TRANSACTION;

-- -----------------------------------------------------------------------------
-- ESTADO (XEEST_ESTAD)
-- -----------------------------------------------------------------------------
INSERT INTO XEEST_ESTAD (XEEST_CODIGO, XEEST_DESCRI) VALUES
('A', 'Activo'),
('B', 'Bloqueado'),
('I', 'Inactivo');

-- -----------------------------------------------------------------------------
-- SISTEMA (XESIS_SISTE)
-- -----------------------------------------------------------------------------
INSERT INTO XESIS_SISTE (XESIS_CODIGO, XESIS_DESCRI) VALUES
('1', 'Personal'),
('2', 'Ventas'),
('3', 'Seguridad'),
('4', 'Heladería');

-- -----------------------------------------------------------------------------
-- OPCION (XEOPC_OPCIO)
-- -----------------------------------------------------------------------------
INSERT INTO XEOPC_OPCIO (XEOPC_CODIGO, XESIS_CODIGO, XEOPC_DESCRI) VALUES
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

-- -----------------------------------------------------------------------------
-- PERFIL (XEPER_PERFI)
-- -----------------------------------------------------------------------------
INSERT INTO XEPER_PERFI (XEPER_CODIGO, XEPER_DESCRI, XEPER_OBSER) VALUES
('ADMIN001', 'Administrador del sistema', 'Acceso total a todos los subsistemas'),
('CONS0001', 'Solo consulta', 'Lectura de reportes sin modificación'),
('PERS0001', 'Gestor de personal', 'Departamentos, cargos y personas'),
('SEGU0001', 'Administrador de seguridad', 'Gestión de usuarios, perfiles y opciones'),
('VEND0001', 'Vendedor', 'Clientes, registro y consulta de pedidos');

-- -----------------------------------------------------------------------------
-- OPC_PER (XEOXP_OPCPE)
-- -----------------------------------------------------------------------------
INSERT INTO XEOXP_OPCPE (XEOPC_CODIGO, XEPER_CODIGO, XEOXP_FECASI, XEOXP_FECRET) VALUES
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

-- -----------------------------------------------------------------------------
-- GENERO (PEGEN_GENERO)
-- -----------------------------------------------------------------------------
INSERT INTO PEGEN_GENERO (PEGEN_CODIGO, PEGEN_DESCRI) VALUES
('F', 'Femenino'),
('M', 'Masculino');

-- -----------------------------------------------------------------------------
-- ESTADO CIVIL (PEESC_CIVIL)
-- -----------------------------------------------------------------------------
INSERT INTO PEESC_CIVIL (PEESC_CODIGO, PEESC_DESCRI) VALUES
('C', 'Casado'),
('D', 'Divorciado'),
('S', 'Soltero'),
('U', 'Unión libre'),
('V', 'Viudo');

-- -----------------------------------------------------------------------------
-- DEPARTAMENTO (PEDEP_DEPAR)
-- -----------------------------------------------------------------------------
INSERT INTO PEDEP_DEPAR (PEDEP_CODIGO, PEDEP_DESCRIP) VALUES
('ADM', 'Administración'),
('BOD', 'Bodega'),
('CAJ', 'Caja'),
('PRO', 'Producción'),
('SIS', 'Tecnología'),
('VEN', 'Ventas y Atención');

-- -----------------------------------------------------------------------------
-- CARGO (PECAR_CARGO)
-- -----------------------------------------------------------------------------
INSERT INTO PECAR_CARGO (PEDEP_CODIGO, PECAR_CODIGO, PECAR_DESCRI) VALUES
('ADM', '001', 'Gerente general'),
('ADM', '002', 'Asistente administrativo'),
('BOD', '001', 'Bodeguero'),
('CAJ', '001', 'Cajero'),
('PRO', '001', 'Maestro heladero'),
('PRO', '002', 'Auxiliar de producción'),
('SIS', '001', 'Analista de sistemas'),
('VEN', '001', 'Heladero vendedor'),
('VEN', '002', 'Supervisor de ventas');

-- -----------------------------------------------------------------------------
-- PERSONA (PEPER_PERSO)
-- -----------------------------------------------------------------------------
INSERT INTO PEPER_PERSO (PEPER_CODIGO, PEGEN_CODIGO, PEESC_CODIGO, PEPER_APELLI, PEPER_NOMBRE, PEPER_FECNAC, PEPER_CEDULA, PEPER_PASAPO, PEPER_EMAIL, PEPER_CARFAM, PEPER_FOTO, PEPER_DISCAPACIDAD) VALUES
('PER-000001', 'M', 'S', 'Sullivan', 'James', '2000-01-01', '1234567897', NULL, NULL, 0, 'PER-000001.jpg', 'N'),
('PER-000002', 'F', 'S', 'Benítez Ortega', 'Camila Andrea', '1999-04-12', '1712345675', NULL, 'camila.benitez@heladeria.example.com', 0, 'default.png', 'N'),
('PER-000003', 'M', 'C', 'Cevallos Ruiz', 'Mateo Sebastián', '1990-08-23', '0918765439', NULL, 'mateo.cevallos@heladeria.example.com', 0, 'default.png', 'N'),
('PER-000004', 'F', 'C', 'Delgado Mora', 'Valeria Sofía', '1987-11-02', '0104567896', NULL, 'valeria.delgado@heladeria.example.com', 0, 'default.png', 'N'),
('PER-000005', 'M', 'S', 'Espinoza Vega', 'Joel Alejandro', '2001-02-17', '1309876546', NULL, 'joel.espinoza@heladeria.example.com', 0, 'default.png', 'N'),
('PER-000006', 'F', 'U', 'Franco Lozada', 'Daniela Paz', '1995-06-30', '0603456781', NULL, 'daniela.franco@heladeria.example.com', 0, 'default.png', 'N');

-- -----------------------------------------------------------------------------
-- USUARIO (XEUSU_USUAR)
-- -----------------------------------------------------------------------------
INSERT INTO XEUSU_USUAR (XEUSU_PASWD, XEUSU_LOGIN, XEUSU_SALT, XEEST_CODIGO, PEPER_CODIGO, XEUSU_FECCRE, XEUSU_FECMOD, XEUSU_PIEFIR) VALUES
('628132eae65b02df0004f3c6c557a3bee55d61f568e5ab1b453dc2b51d2580a2', 'sullivan', '6ed25772c7ee425ca620e646abdf944a', 'A', 'PER-000001', '2026-12-09 08:00:00', '2026-12-09 08:00:01', 'Administrador del sistema'),
('9253b627d7da8dfd09fc5bdd12f88efad2d30c42f649a8d1c7ce4645ded46f3e', 'cbenitez', 'a1b2c3d4e5f60718293a4b5c6d7e8f90', 'A', 'PER-000002', '2026-12-09 08:05:00', '2026-12-09 08:05:00', 'Benítez Camila');

-- -----------------------------------------------------------------------------
-- USUPER (XEUXP_USUPE)
-- -----------------------------------------------------------------------------
INSERT INTO XEUXP_USUPE (XEUSU_PASWD, XEPER_CODIGO, XEUXP_FECASI, XEUXP_FECRET) VALUES
('628132eae65b02df0004f3c6c557a3bee55d61f568e5ab1b453dc2b51d2580a2', 'ADMIN001', '2026-12-09', NULL),
('9253b627d7da8dfd09fc5bdd12f88efad2d30c42f649a8d1c7ce4645ded46f3e', 'VEND0001', '2026-12-09', NULL);

-- -----------------------------------------------------------------------------
-- SABOR (HESAB_SABOR)
-- -----------------------------------------------------------------------------
INSERT INTO HESAB_SABOR (HESAB_CODIGO, HESAB_DESCRI, HESAB_PRECIO, HESAB_IMAGEN, XEEST_CODIGO) VALUES
('ALM', 'Almendras', 1.75, 'almendras.jpg', 'A'),
('CHI', 'Chicle', 1.50, 'chicle.jpg', 'A'),
('MEN', 'Menta', 1.50, 'menta.jpg', 'A'),
('VAI', 'Vainilla', 1.25, 'vainilla.jpg', 'A');

-- -----------------------------------------------------------------------------
-- TIPO CONO (HETCO_TIPCO)
-- -----------------------------------------------------------------------------
INSERT INTO HETCO_TIPCO (HETCO_CODIGO, HETCO_DESCRI, HETCO_PRECIO, HETCO_IMAGEN, XEEST_CODIGO) VALUES
('CHO', 'Chocolate', 0.75, 'chocolate.jpg', 'A'),
('MIX', 'Mixto', 1.00, 'mixto.jpg', 'A'),
('VAI', 'Vainilla', 0.50, 'vainilla.jpg', 'A');

-- -----------------------------------------------------------------------------
-- COMPLEMENTO (HECOM_COMPL)
-- -----------------------------------------------------------------------------
INSERT INTO HECOM_COMPL (HECOM_CODIGO, HECOM_DESCRI, HECOM_PRECIO, HECOM_IMAGEN, XEEST_CODIGO) VALUES
('GAL', 'Galletas', 0.40, 'galleta.jpg', 'A'),
('GRA', 'Grageas', 0.25, 'grageas.jpg', 'A'),
('PAS', 'Pasas', 0.30, 'pasas.jpg', 'A'),
('QUE', 'Queso', 0.50, 'queso.jpg', 'A');

-- -----------------------------------------------------------------------------
-- CLIENTE (VECLI_CLIEN)
-- -----------------------------------------------------------------------------
INSERT INTO VECLI_CLIEN (VECLI_CEDULA, VECLI_NOMBRE, VECLI_APELLI, VECLI_EMAIL, VECLI_FOTO) VALUES
('1701234567', 'Lucía Fernanda', 'Gómez Paredes', 'lucia.gomez@correo.example.com', 'default.png'),
('0923456784', 'Andrés Felipe', 'Herrera Castro', 'andres.herrera@correo.example.com', 'default.png'),
('1105678906', 'Paula Andrea', 'Ibarra Solís', 'paula.ibarra@correo.example.com', 'default.png'),
('1807654320', 'Diego Martín', 'Jaramillo León', 'diego.jaramillo@correo.example.com', 'default.png'),
('0502345671', 'Sara Isabel', 'León Ramírez', 'sara.leon@correo.example.com', 'default.png');

-- -----------------------------------------------------------------------------
-- PEDIDO (VEPED_PEDID)
-- -----------------------------------------------------------------------------
INSERT INTO VEPED_PEDID (VEPED_CODIGO, VECLI_CEDULA, HESAB_CODIGO, HETCO_CODIGO, XEUSU_LOGIN, VEPED_FECHA, VEPED_PRESAB, VEPED_PRECON, VEPED_SUBTOT, VEPED_IVA, VEPED_TOTAL, XEEST_CODIGO) VALUES
(1, '1701234567', 'ALM', 'MIX', 'cbenitez', '2026-12-09 10:15:00', 1.75, 1.00, 3.25, 0.49, 3.74, 'A'),
(2, '0923456784', 'CHI', 'VAI', 'cbenitez', '2026-12-09 11:02:00', 1.50, 0.50, 2.00, 0.30, 2.30, 'A'),
(3, '1105678906', 'MEN', 'CHO', 'cbenitez', '2026-12-09 15:40:00', 1.50, 0.75, 2.90, 0.44, 3.34, 'A'),
(4, '1701234567', 'VAI', 'MIX', 'cbenitez', '2026-12-09 17:25:00', 1.25, 1.00, 3.45, 0.52, 3.97, 'A');

-- -----------------------------------------------------------------------------
-- DETALLE COMPLEMENTO (VEDPC_DETCO)
-- -----------------------------------------------------------------------------
INSERT INTO VEDPC_DETCO (VEPED_CODIGO, HECOM_CODIGO, VEDPC_PRECIO) VALUES
(1, 'QUE', 0.50),
(3, 'GRA', 0.25),
(3, 'GAL', 0.40),
(4, 'GAL', 0.40),
(4, 'PAS', 0.30),
(4, 'QUE', 0.50);

COMMIT;
