-- =============================================================================
-- DDL - Data Definition Language
-- Sistema: Sistema de Gestión de la Heladería Master Monster (SGHM)
-- Base de datos: heladeria_gr01
-- Motor: MySQL 8 / MariaDB 10.4 o superior (InnoDB, utf8mb4)
-- Grupo 1 - Desarrollo Web Avanzado (Arias Alan, Caiza Miguel, Charij Sebastián)
-- =============================================================================

CREATE DATABASE IF NOT EXISTS heladeria_gr01
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE heladeria_gr01;
SET NAMES utf8mb4;

-- =============================================================================
-- ELIMINACIÓN DE TABLAS EXISTENTES (ORDEN INVERSO A DEPENDENCIAS FK)
-- =============================================================================
SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS VEDPC_DETCO;
DROP TABLE IF EXISTS VEPED_PEDID;
DROP TABLE IF EXISTS VECLI_CLIEN;
DROP TABLE IF EXISTS HECOM_COMPL;
DROP TABLE IF EXISTS HETCO_TIPCO;
DROP TABLE IF EXISTS HESAB_SABOR;
DROP TABLE IF EXISTS XEUXP_USUPE;
DROP TABLE IF EXISTS XEUSU_USUAR;
DROP TABLE IF EXISTS PEPER_PERSO;
DROP TABLE IF EXISTS PECAR_CARGO;
DROP TABLE IF EXISTS PEDEP_DEPAR;
DROP TABLE IF EXISTS PEESC_CIVIL;
DROP TABLE IF EXISTS PEGEN_GENERO;
DROP TABLE IF EXISTS XEOXP_OPCPE;
DROP TABLE IF EXISTS XEPER_PERFI;
DROP TABLE IF EXISTS XEOPC_OPCIO;
DROP TABLE IF EXISTS XESIS_SISTE;
DROP TABLE IF EXISTS XEEST_ESTAD;

SET FOREIGN_KEY_CHECKS = 1;

-- =============================================================================
-- SUBSISTEMA: SEGURIDAD
-- =============================================================================

CREATE TABLE XEEST_ESTAD (
    XEEST_CODIGO         CHAR(1)         NOT NULL COMMENT 'Código del estado de la entidad',
    XEEST_DESCRI         VARCHAR(50)     NOT NULL COMMENT 'Descripción del estado',
    PRIMARY KEY (XEEST_CODIGO)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Entidad utilizada para gestionar el estado de las diferentes tablas';

CREATE TABLE XESIS_SISTE (
    XESIS_CODIGO         CHAR(1)         NOT NULL COMMENT 'Código identificador del subsistema',
    XESIS_DESCRI         VARCHAR(50)     NOT NULL COMMENT 'Descripción del subsistema',
    PRIMARY KEY (XESIS_CODIGO)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Entidad utilizada para realizar la gestión de los diferentes subsistemas';

CREATE TABLE XEOPC_OPCIO (
    XEOPC_CODIGO         CHAR(3)         NOT NULL COMMENT 'Código de la opción del sistema',
    XESIS_CODIGO         CHAR(1)         NOT NULL COMMENT 'Código del subsistema al que pertenece',
    XEOPC_DESCRI         VARCHAR(100)    NOT NULL COMMENT 'Descripción o etiqueta de la opción de menú',
    PRIMARY KEY (XEOPC_CODIGO),
    KEY FK_XR_XESIS_XEOPC (XESIS_CODIGO),
    CONSTRAINT FK_XR_XESIS_XEOPC FOREIGN KEY (XESIS_CODIGO) REFERENCES XESIS_SISTE (XESIS_CODIGO) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Entidad utilizada para realizar el registro de las diferentes opciones de un sistema';

CREATE TABLE XEPER_PERFI (
    XEPER_CODIGO         CHAR(8)         NOT NULL COMMENT 'Código identificador del perfil',
    XEPER_DESCRI         VARCHAR(100)    NOT NULL COMMENT 'Descripción del perfil',
    XEPER_OBSER          TEXT            NULL COMMENT 'Observaciones del perfil',
    PRIMARY KEY (XEPER_CODIGO)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Entidad utilizada para realizar la gestión de los diferentes perfiles';

CREATE TABLE XEOXP_OPCPE (
    XEOPC_CODIGO         CHAR(3)         NOT NULL COMMENT 'Código de la opción del sistema',
    XEPER_CODIGO         CHAR(8)         NOT NULL COMMENT 'Código del perfil asignado',
    XEOXP_FECASI         DATE            NOT NULL COMMENT 'Fecha de asignación de la opción al perfil',
    XEOXP_FECRET         DATE            NULL COMMENT 'Fecha de retiro de la opción',
    PRIMARY KEY (XEOPC_CODIGO, XEPER_CODIGO, XEOXP_FECASI),
    KEY FK_XR_XEPER_XEOXP (XEPER_CODIGO),
    CONSTRAINT FK_XR_XEOPC_XEOXP FOREIGN KEY (XEOPC_CODIGO) REFERENCES XEOPC_OPCIO (XEOPC_CODIGO) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT FK_XR_XEPER_XEOXP FOREIGN KEY (XEPER_CODIGO) REFERENCES XEPER_PERFI (XEPER_CODIGO) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Entidad utilizada para llevar el registro de las opciones que pertenecen a un perfil';

-- =============================================================================
-- SUBSISTEMA: PERSONAL
-- =============================================================================

CREATE TABLE PEGEN_GENERO (
    PEGEN_CODIGO         CHAR(1)         NOT NULL COMMENT 'Código del género (M, F, O)',
    PEGEN_DESCRI         VARCHAR(50)     NULL COMMENT 'Descripción del género',
    PRIMARY KEY (PEGEN_CODIGO)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Entidad utilizada para gestionar el género de una persona';

CREATE TABLE PEESC_CIVIL (
    PEESC_CODIGO         CHAR(1)         NOT NULL COMMENT 'Código del estado civil (S, C, D, V, U)',
    PEESC_DESCRI         VARCHAR(50)     NULL COMMENT 'Descripción del estado civil',
    PRIMARY KEY (PEESC_CODIGO)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Entidad utilizada para la gestión del estado civil de una persona';

CREATE TABLE PEDEP_DEPAR (
    PEDEP_CODIGO         CHAR(3)         NOT NULL COMMENT 'Código del departamento',
    PEDEP_DESCRIP        VARCHAR(50)     NULL COMMENT 'Descripción del departamento',
    PRIMARY KEY (PEDEP_CODIGO)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Entidad utilizada para realizar la gestión de los diferentes departamentos de la empresa';

CREATE TABLE PECAR_CARGO (
    PEDEP_CODIGO         CHAR(3)         NOT NULL COMMENT 'Código del departamento asociado',
    PECAR_CODIGO         CHAR(3)         NOT NULL COMMENT 'Código del cargo dentro del departamento',
    PECAR_DESCRI         VARCHAR(50)     NULL COMMENT 'Descripción del cargo',
    PRIMARY KEY (PEDEP_CODIGO, PECAR_CODIGO),
    CONSTRAINT FK_PR_PEDEP_PECAR FOREIGN KEY (PEDEP_CODIGO) REFERENCES PEDEP_DEPAR (PEDEP_CODIGO) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Entidad utilizada para realizar la gestión de los cargos que pertenecerán a un departamento';

CREATE TABLE PEPER_PERSO (
    PEPER_CODIGO         CHAR(10)        NOT NULL COMMENT 'Código único identificador de la persona',
    PEGEN_CODIGO         CHAR(1)         NOT NULL COMMENT 'Código del género',
    PEESC_CODIGO         CHAR(1)         NOT NULL COMMENT 'Código del estado civil',
    PEPER_APELLI         VARCHAR(50)     NOT NULL COMMENT 'Apellidos de la persona',
    PEPER_NOMBRE         VARCHAR(50)     NOT NULL COMMENT 'Nombres de la persona',
    PEPER_FECNAC         DATE            NOT NULL COMMENT 'Fecha de nacimiento',
    PEPER_CEDULA         VARCHAR(10)     NULL COMMENT 'Número de cédula de identidad ecuatoriana',
    PEPER_PASAPO         VARCHAR(15)     NULL COMMENT 'Número de pasaporte o identificación extranjera',
    PEPER_EMAIL          VARCHAR(50)     NULL COMMENT 'Correo electrónico de contacto',
    PEPER_CARFAM         DECIMAL(2,0)    NOT NULL DEFAULT 0 COMMENT 'Número de cargas familiares',
    PEPER_FOTO           VARCHAR(100)    NOT NULL DEFAULT 'default.png' COMMENT 'Ruta o nombre de la foto de perfil',
    PEPER_DISCAPACIDAD   CHAR(1)         NOT NULL DEFAULT 'N' COMMENT 'Indicador de discapacidad (S/N)',
    PRIMARY KEY (PEPER_CODIGO),
    KEY FK_PR_PEGEN_PEPER (PEGEN_CODIGO),
    KEY FK_PR_PEESC_PEPER (PEESC_CODIGO),
    CONSTRAINT FK_PR_PEGEN_PEPER FOREIGN KEY (PEGEN_CODIGO) REFERENCES PEGEN_GENERO (PEGEN_CODIGO) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT FK_PR_PEESC_PEPER FOREIGN KEY (PEESC_CODIGO) REFERENCES PEESC_CIVIL (PEESC_CODIGO) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Entidad utilizada para gestionar las personas que harán uso del sistema';

-- =============================================================================
-- SUBSISTEMA: SEGURIDAD
-- =============================================================================

CREATE TABLE XEUSU_USUAR (
    XEUSU_PASWD          VARCHAR(64)     NOT NULL COMMENT 'Identificador de acceso o login/hash seguro',
    XEUSU_LOGIN          VARCHAR(64)     NOT NULL COMMENT 'Nombre de usuario (login) único',
    XEUSU_SALT           CHAR(32)        NOT NULL COMMENT 'Salt aleatorio en hexadecimal para PBKDF2',
    XEEST_CODIGO         CHAR(1)         NOT NULL COMMENT 'Estado del usuario (A activo, I inactivo, B bloqueado)',
    PEPER_CODIGO         CHAR(10)        NOT NULL COMMENT 'Persona asociada al usuario',
    XEUSU_FECCRE         DATETIME        NOT NULL COMMENT 'Fecha y hora de creación de la cuenta',
    XEUSU_FECMOD         DATETIME        NOT NULL COMMENT 'Fecha y hora de última modificación',
    XEUSU_PIEFIR         VARCHAR(100)    NOT NULL COMMENT 'Pie de firma digital o leyenda de responsabilidad',
    PRIMARY KEY (XEUSU_PASWD),
    UNIQUE KEY AK_XEUSU_LOGIN_XEUSU (XEUSU_LOGIN),
    KEY FK_XR_XEEST_XEUSU (XEEST_CODIGO),
    KEY FK_XR_PEPER_XEUSU (PEPER_CODIGO),
    CONSTRAINT FK_XR_XEEST_XEUSU FOREIGN KEY (XEEST_CODIGO) REFERENCES XEEST_ESTAD (XEEST_CODIGO) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT FK_XR_PEPER_XEUSU FOREIGN KEY (PEPER_CODIGO) REFERENCES PEPER_PERSO (PEPER_CODIGO) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Entidad relacionada para gestionar los usuarios que ingresan al sistema';

CREATE TABLE XEUXP_USUPE (
    XEUSU_PASWD          VARCHAR(64)     NOT NULL COMMENT 'Usuario del sistema',
    XEPER_CODIGO         CHAR(8)         NOT NULL COMMENT 'Perfil asignado al usuario',
    XEUXP_FECASI         DATE            NOT NULL COMMENT 'Fecha de asignación del perfil al usuario',
    XEUXP_FECRET         DATE            NULL COMMENT 'Fecha de retiro del perfil',
    PRIMARY KEY (XEUSU_PASWD, XEPER_CODIGO, XEUXP_FECASI),
    KEY FK_XR_XEPER_XEUXP (XEPER_CODIGO),
    CONSTRAINT FK_XR_XEPER_XEUXP FOREIGN KEY (XEPER_CODIGO) REFERENCES XEPER_PERFI (XEPER_CODIGO) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT FK_XR_XEUSU_XEUXP FOREIGN KEY (XEUSU_PASWD) REFERENCES XEUSU_USUAR (XEUSU_PASWD) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Entidad utilizada para realizar el registro de los diferentes usuarios que pertenecen a un perfil';

-- =============================================================================
-- SUBSISTEMA: HELADERÍA
-- =============================================================================

CREATE TABLE HESAB_SABOR (
    HESAB_CODIGO         CHAR(3)         NOT NULL COMMENT 'Código del sabor',
    HESAB_DESCRI         VARCHAR(50)     NOT NULL COMMENT 'Descripción del sabor',
    HESAB_PRECIO         DECIMAL(6,2)    NOT NULL COMMENT 'Precio unitario vigente en dólares',
    HESAB_IMAGEN         VARCHAR(100)    NOT NULL DEFAULT 'default.png' COMMENT 'Nombre del archivo de imagen',
    XEEST_CODIGO         CHAR(1)         NOT NULL DEFAULT 'A' COMMENT 'Estado (A activo, I inactivo)',
    PRIMARY KEY (HESAB_CODIGO),
    KEY FK_HR_XEEST_HESAB (XEEST_CODIGO),
    CONSTRAINT FK_HR_XEEST_HESAB FOREIGN KEY (XEEST_CODIGO) REFERENCES XEEST_ESTAD (XEEST_CODIGO) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Entidad que registra los sabores de helado de la carta (combobox de sabores)';

CREATE TABLE HETCO_TIPCO (
    HETCO_CODIGO         CHAR(3)         NOT NULL COMMENT 'Código del tipo cono',
    HETCO_DESCRI         VARCHAR(50)     NOT NULL COMMENT 'Descripción del tipo cono',
    HETCO_PRECIO         DECIMAL(6,2)    NOT NULL COMMENT 'Precio unitario vigente en dólares',
    HETCO_IMAGEN         VARCHAR(100)    NOT NULL DEFAULT 'default.png' COMMENT 'Nombre del archivo de imagen',
    XEEST_CODIGO         CHAR(1)         NOT NULL DEFAULT 'A' COMMENT 'Estado (A activo, I inactivo)',
    PRIMARY KEY (HETCO_CODIGO),
    KEY FK_HR_XEEST_HETCO (XEEST_CODIGO),
    CONSTRAINT FK_HR_XEEST_HETCO FOREIGN KEY (XEEST_CODIGO) REFERENCES XEEST_ESTAD (XEEST_CODIGO) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Entidad que registra los tipos de cono de la carta (combobox de conos)';

CREATE TABLE HECOM_COMPL (
    HECOM_CODIGO         CHAR(3)         NOT NULL COMMENT 'Código del complemento',
    HECOM_DESCRI         VARCHAR(50)     NOT NULL COMMENT 'Descripción del complemento',
    HECOM_PRECIO         DECIMAL(6,2)    NOT NULL COMMENT 'Precio unitario vigente en dólares',
    HECOM_IMAGEN         VARCHAR(100)    NOT NULL DEFAULT 'default.png' COMMENT 'Nombre del archivo de imagen',
    XEEST_CODIGO         CHAR(1)         NOT NULL DEFAULT 'A' COMMENT 'Estado (A activo, I inactivo)',
    PRIMARY KEY (HECOM_CODIGO),
    KEY FK_HR_XEEST_HECOM (XEEST_CODIGO),
    CONSTRAINT FK_HR_XEEST_HECOM FOREIGN KEY (XEEST_CODIGO) REFERENCES XEEST_ESTAD (XEEST_CODIGO) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Entidad que registra los complementos (extras) que se agregan al helado';

-- =============================================================================
-- SUBSISTEMA: VENTAS
-- =============================================================================

CREATE TABLE VECLI_CLIEN (
    VECLI_CEDULA         CHAR(10)        NOT NULL COMMENT 'Cédula ecuatoriana del cliente (módulo 10)',
    VECLI_NOMBRE         VARCHAR(60)     NOT NULL COMMENT 'Nombres del cliente',
    VECLI_APELLI         VARCHAR(60)     NOT NULL COMMENT 'Apellidos del cliente',
    VECLI_EMAIL          VARCHAR(100)    NOT NULL COMMENT 'Correo electrónico del cliente',
    VECLI_FOTO           VARCHAR(100)    NOT NULL DEFAULT 'default.png' COMMENT 'Nombre del archivo de la foto del cliente',
    PRIMARY KEY (VECLI_CEDULA)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Entidad que registra los clientes de la heladería';

CREATE TABLE VEPED_PEDID (
    VEPED_CODIGO         INT(11)         NOT NULL AUTO_INCREMENT COMMENT 'Número secuencial del pedido',
    VECLI_CEDULA         CHAR(10)        NOT NULL COMMENT 'Cliente que realiza el pedido',
    HESAB_CODIGO         CHAR(3)         NOT NULL COMMENT 'Sabor de helado elegido',
    HETCO_CODIGO         CHAR(3)         NOT NULL COMMENT 'Tipo de cono elegido',
    XEUSU_LOGIN          VARCHAR(64)     NOT NULL COMMENT 'Login del usuario que registró el pedido',
    VEPED_FECHA          DATETIME        NOT NULL COMMENT 'Fecha y hora del pedido',
    VEPED_PRESAB         DECIMAL(6,2)    NOT NULL COMMENT 'Precio del sabor al momento de la venta',
    VEPED_PRECON         DECIMAL(6,2)    NOT NULL COMMENT 'Precio del cono al momento de la venta',
    VEPED_SUBTOT         DECIMAL(8,2)    NOT NULL COMMENT 'Sabor + cono + complementos',
    VEPED_IVA            DECIMAL(8,2)    NOT NULL COMMENT 'IVA 15 % del subtotal',
    VEPED_TOTAL          DECIMAL(8,2)    NOT NULL COMMENT 'Subtotal + IVA',
    XEEST_CODIGO         CHAR(1)         NOT NULL DEFAULT 'A' COMMENT 'Estado del pedido (A activo, I anulado)',
    PRIMARY KEY (VEPED_CODIGO),
    KEY FK_VR_VECLI_VEPED (VECLI_CEDULA),
    KEY FK_VR_HESAB_VEPED (HESAB_CODIGO),
    KEY FK_VR_HETCO_VEPED (HETCO_CODIGO),
    KEY FK_VR_XEUSU_VEPED (XEUSU_LOGIN),
    KEY FK_VR_XEEST_VEPED (XEEST_CODIGO),
    CONSTRAINT FK_VR_VECLI_VEPED FOREIGN KEY (VECLI_CEDULA) REFERENCES VECLI_CLIEN (VECLI_CEDULA) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT FK_VR_HESAB_VEPED FOREIGN KEY (HESAB_CODIGO) REFERENCES HESAB_SABOR (HESAB_CODIGO) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT FK_VR_HETCO_VEPED FOREIGN KEY (HETCO_CODIGO) REFERENCES HETCO_TIPCO (HETCO_CODIGO) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT FK_VR_XEUSU_VEPED FOREIGN KEY (XEUSU_LOGIN) REFERENCES XEUSU_USUAR (XEUSU_LOGIN) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT FK_VR_XEEST_VEPED FOREIGN KEY (XEEST_CODIGO) REFERENCES XEEST_ESTAD (XEEST_CODIGO) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Entidad que registra los pedidos de helado (cabecera con importes)';

CREATE TABLE VEDPC_DETCO (
    VEPED_CODIGO         INT(11)         NOT NULL COMMENT 'Pedido al que pertenece',
    HECOM_CODIGO         CHAR(3)         NOT NULL COMMENT 'Complemento agregado',
    VEDPC_PRECIO         DECIMAL(6,2)    NOT NULL COMMENT 'Precio del complemento al momento de la venta',
    PRIMARY KEY (VEPED_CODIGO, HECOM_CODIGO),
    KEY FK_VR_HECOM_VEDPC (HECOM_CODIGO),
    CONSTRAINT FK_VR_VEPED_VEDPC FOREIGN KEY (VEPED_CODIGO) REFERENCES VEPED_PEDID (VEPED_CODIGO) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT FK_VR_HECOM_VEDPC FOREIGN KEY (HECOM_CODIGO) REFERENCES HECOM_COMPL (HECOM_CODIGO) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Entidad que registra los complementos de cada pedido con el precio cobrado';
