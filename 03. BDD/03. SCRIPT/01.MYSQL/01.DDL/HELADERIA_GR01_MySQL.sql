/*==============================================================*/
/* DBMS name:      MySQL 5.0 / 8.0                              */
/* Created on:     09/12/2026 09:00:00                          */
/* Sistema:        HELADERIA_GR01 (Heladería Master Monster)     */
/*==============================================================*/

set foreign_key_checks = 0;

drop table if exists VEDPC_DETCO;

drop table if exists VEPED_PEDID;

drop table if exists VECLI_CLIEN;

drop table if exists HECOM_COMPL;

drop table if exists HETCO_TIPCO;

drop table if exists HESAB_SABOR;

drop table if exists XEUXP_USUPE;

drop table if exists XEUSU_USUAR;

drop table if exists PEPER_PERSO;

drop table if exists PECAR_CARGO;

drop table if exists PEDEP_DEPAR;

drop table if exists PEESC_CIVIL;

drop table if exists PEGEN_GENERO;

drop table if exists XEOXP_OPCPE;

drop table if exists XEPER_PERFI;

drop table if exists XEOPC_OPCIO;

drop table if exists XESIS_SISTE;

drop table if exists XEEST_ESTAD;

set foreign_key_checks = 1;

/*==============================================================*/
/* Table: XEEST_ESTAD                                           */
/*==============================================================*/
create table XEEST_ESTAD
(
   XEEST_CODIGO         CHAR(1)         NOT NULL COMMENT 'Código del estado de la entidad',
   XEEST_DESCRI         VARCHAR(50)     NOT NULL COMMENT 'Descripción del estado',
   primary key (XEEST_CODIGO)
);

alter table XEEST_ESTAD comment 'Entidad utilizada para gestionar el estado de las diferentes tablas';

/*==============================================================*/
/* Table: XESIS_SISTE                                           */
/*==============================================================*/
create table XESIS_SISTE
(
   XESIS_CODIGO         CHAR(1)         NOT NULL COMMENT 'Código identificador del subsistema',
   XESIS_DESCRI         VARCHAR(50)     NOT NULL COMMENT 'Descripción del subsistema',
   primary key (XESIS_CODIGO)
);

alter table XESIS_SISTE comment 'Entidad utilizada para realizar la gestión de los diferentes subsistemas';

/*==============================================================*/
/* Table: XEOPC_OPCIO                                           */
/*==============================================================*/
create table XEOPC_OPCIO
(
   XEOPC_CODIGO         CHAR(3)         NOT NULL COMMENT 'Código de la opción del sistema',
   XESIS_CODIGO         CHAR(1)         NOT NULL COMMENT 'Código del subsistema al que pertenece',
   XEOPC_DESCRI         VARCHAR(100)    NOT NULL COMMENT 'Descripción o etiqueta de la opción de menú',
   primary key (XEOPC_CODIGO)
);

alter table XEOPC_OPCIO comment 'Entidad utilizada para realizar el registro de las diferentes opciones de un sistema';

/*==============================================================*/
/* Table: XEPER_PERFI                                           */
/*==============================================================*/
create table XEPER_PERFI
(
   XEPER_CODIGO         CHAR(8)         NOT NULL COMMENT 'Código identificador del perfil',
   XEPER_DESCRI         VARCHAR(100)    NOT NULL COMMENT 'Descripción del perfil',
   XEPER_OBSER          TEXT            NULL COMMENT 'Observaciones del perfil',
   primary key (XEPER_CODIGO)
);

alter table XEPER_PERFI comment 'Entidad utilizada para realizar la gestión de los diferentes perfiles';

/*==============================================================*/
/* Table: XEOXP_OPCPE                                           */
/*==============================================================*/
create table XEOXP_OPCPE
(
   XEOPC_CODIGO         CHAR(3)         NOT NULL COMMENT 'Código de la opción del sistema',
   XEPER_CODIGO         CHAR(8)         NOT NULL COMMENT 'Código del perfil asignado',
   XEOXP_FECASI         DATE            NOT NULL COMMENT 'Fecha de asignación de la opción al perfil',
   XEOXP_FECRET         DATE            NULL COMMENT 'Fecha de retiro de la opción',
   primary key (XEOPC_CODIGO, XEPER_CODIGO, XEOXP_FECASI)
);

alter table XEOXP_OPCPE comment 'Entidad utilizada para llevar el registro de las opciones que pertenecen a un perfil';

/*==============================================================*/
/* Table: PEGEN_GENERO                                          */
/*==============================================================*/
create table PEGEN_GENERO
(
   PEGEN_CODIGO         CHAR(1)         NOT NULL COMMENT 'Código del género (M, F, O)',
   PEGEN_DESCRI         VARCHAR(50)     NULL COMMENT 'Descripción del género',
   primary key (PEGEN_CODIGO)
);

alter table PEGEN_GENERO comment 'Entidad utilizada para gestionar el género de una persona';

/*==============================================================*/
/* Table: PEESC_CIVIL                                           */
/*==============================================================*/
create table PEESC_CIVIL
(
   PEESC_CODIGO         CHAR(1)         NOT NULL COMMENT 'Código del estado civil (S, C, D, V, U)',
   PEESC_DESCRI         VARCHAR(50)     NULL COMMENT 'Descripción del estado civil',
   primary key (PEESC_CODIGO)
);

alter table PEESC_CIVIL comment 'Entidad utilizada para la gestión del estado civil de una persona';

/*==============================================================*/
/* Table: PEDEP_DEPAR                                           */
/*==============================================================*/
create table PEDEP_DEPAR
(
   PEDEP_CODIGO         CHAR(3)         NOT NULL COMMENT 'Código del departamento',
   PEDEP_DESCRIP        VARCHAR(50)     NULL COMMENT 'Descripción del departamento',
   primary key (PEDEP_CODIGO)
);

alter table PEDEP_DEPAR comment 'Entidad utilizada para realizar la gestión de los diferentes departamentos de la empresa';

/*==============================================================*/
/* Table: PECAR_CARGO                                           */
/*==============================================================*/
create table PECAR_CARGO
(
   PEDEP_CODIGO         CHAR(3)         NOT NULL COMMENT 'Código del departamento asociado',
   PECAR_CODIGO         CHAR(3)         NOT NULL COMMENT 'Código del cargo dentro del departamento',
   PECAR_DESCRI         VARCHAR(50)     NULL COMMENT 'Descripción del cargo',
   primary key (PEDEP_CODIGO, PECAR_CODIGO)
);

alter table PECAR_CARGO comment 'Entidad utilizada para realizar la gestión de los cargos que pertenecerán a un departamento';

/*==============================================================*/
/* Table: PEPER_PERSO                                           */
/*==============================================================*/
create table PEPER_PERSO
(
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
   primary key (PEPER_CODIGO)
);

alter table PEPER_PERSO comment 'Entidad utilizada para gestionar las personas que harán uso del sistema';

/*==============================================================*/
/* Table: XEUSU_USUAR                                           */
/*==============================================================*/
create table XEUSU_USUAR
(
   XEUSU_PASWD          VARCHAR(64)     NOT NULL COMMENT 'Identificador de acceso o login/hash seguro',
   XEUSU_LOGIN          VARCHAR(64)     NOT NULL COMMENT 'Nombre de usuario (login) único',
   XEUSU_SALT           CHAR(32)        NOT NULL COMMENT 'Salt aleatorio en hexadecimal para PBKDF2',
   XEEST_CODIGO         CHAR(1)         NOT NULL COMMENT 'Estado del usuario (A activo, I inactivo, B bloqueado)',
   PEPER_CODIGO         CHAR(10)        NOT NULL COMMENT 'Persona asociada al usuario',
   XEUSU_FECCRE         DATETIME        NOT NULL COMMENT 'Fecha y hora de creación de la cuenta',
   XEUSU_FECMOD         DATETIME        NOT NULL COMMENT 'Fecha y hora de última modificación',
   XEUSU_PIEFIR         VARCHAR(100)    NOT NULL COMMENT 'Pie de firma digital o leyenda de responsabilidad',
   primary key (XEUSU_PASWD),
   unique key AK_XEUSU_LOGIN_XEUSU (XEUSU_LOGIN)
);

alter table XEUSU_USUAR comment 'Entidad relacionada para gestionar los usuarios que ingresan al sistema';

/*==============================================================*/
/* Table: XEUXP_USUPE                                           */
/*==============================================================*/
create table XEUXP_USUPE
(
   XEUSU_PASWD          VARCHAR(64)     NOT NULL COMMENT 'Usuario del sistema',
   XEPER_CODIGO         CHAR(8)         NOT NULL COMMENT 'Perfil asignado al usuario',
   XEUXP_FECASI         DATE            NOT NULL COMMENT 'Fecha de asignación del perfil al usuario',
   XEUXP_FECRET         DATE            NULL COMMENT 'Fecha de retiro del perfil',
   primary key (XEUSU_PASWD, XEPER_CODIGO, XEUXP_FECASI)
);

alter table XEUXP_USUPE comment 'Entidad utilizada para realizar el registro de los diferentes usuarios que pertenecen a un perfil';

/*==============================================================*/
/* Table: HESAB_SABOR                                           */
/*==============================================================*/
create table HESAB_SABOR
(
   HESAB_CODIGO         CHAR(3)         NOT NULL COMMENT 'Código del sabor',
   HESAB_DESCRI         VARCHAR(50)     NOT NULL COMMENT 'Descripción del sabor',
   HESAB_PRECIO         DECIMAL(6,2)    NOT NULL COMMENT 'Precio unitario vigente en dólares',
   HESAB_IMAGEN         VARCHAR(100)    NOT NULL DEFAULT 'default.png' COMMENT 'Nombre del archivo de imagen',
   XEEST_CODIGO         CHAR(1)         NOT NULL DEFAULT 'A' COMMENT 'Estado (A activo, I inactivo)',
   primary key (HESAB_CODIGO)
);

alter table HESAB_SABOR comment 'Entidad que registra los sabores de helado de la carta (combobox de sabores)';

/*==============================================================*/
/* Table: HETCO_TIPCO                                           */
/*==============================================================*/
create table HETCO_TIPCO
(
   HETCO_CODIGO         CHAR(3)         NOT NULL COMMENT 'Código del tipo cono',
   HETCO_DESCRI         VARCHAR(50)     NOT NULL COMMENT 'Descripción del tipo cono',
   HETCO_PRECIO         DECIMAL(6,2)    NOT NULL COMMENT 'Precio unitario vigente en dólares',
   HETCO_IMAGEN         VARCHAR(100)    NOT NULL DEFAULT 'default.png' COMMENT 'Nombre del archivo de imagen',
   XEEST_CODIGO         CHAR(1)         NOT NULL DEFAULT 'A' COMMENT 'Estado (A activo, I inactivo)',
   primary key (HETCO_CODIGO)
);

alter table HETCO_TIPCO comment 'Entidad que registra los tipos de cono de la carta (combobox de conos)';

/*==============================================================*/
/* Table: HECOM_COMPL                                           */
/*==============================================================*/
create table HECOM_COMPL
(
   HECOM_CODIGO         CHAR(3)         NOT NULL COMMENT 'Código del complemento',
   HECOM_DESCRI         VARCHAR(50)     NOT NULL COMMENT 'Descripción del complemento',
   HECOM_PRECIO         DECIMAL(6,2)    NOT NULL COMMENT 'Precio unitario vigente en dólares',
   HECOM_IMAGEN         VARCHAR(100)    NOT NULL DEFAULT 'default.png' COMMENT 'Nombre del archivo de imagen',
   XEEST_CODIGO         CHAR(1)         NOT NULL DEFAULT 'A' COMMENT 'Estado (A activo, I inactivo)',
   primary key (HECOM_CODIGO)
);

alter table HECOM_COMPL comment 'Entidad que registra los complementos (extras) que se agregan al helado';

/*==============================================================*/
/* Table: VECLI_CLIEN                                           */
/*==============================================================*/
create table VECLI_CLIEN
(
   VECLI_CEDULA         CHAR(10)        NOT NULL COMMENT 'Cédula ecuatoriana del cliente (módulo 10)',
   VECLI_NOMBRE         VARCHAR(60)     NOT NULL COMMENT 'Nombres del cliente',
   VECLI_APELLI         VARCHAR(60)     NOT NULL COMMENT 'Apellidos del cliente',
   VECLI_EMAIL          VARCHAR(100)    NOT NULL COMMENT 'Correo electrónico del cliente',
   VECLI_FOTO           VARCHAR(100)    NOT NULL DEFAULT 'default.png' COMMENT 'Nombre del archivo de la foto del cliente',
   primary key (VECLI_CEDULA)
);

alter table VECLI_CLIEN comment 'Entidad que registra los clientes de la heladería';

/*==============================================================*/
/* Table: VEPED_PEDID                                           */
/*==============================================================*/
create table VEPED_PEDID
(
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
   primary key (VEPED_CODIGO)
);

alter table VEPED_PEDID comment 'Entidad que registra los pedidos de helado (cabecera con importes)';

/*==============================================================*/
/* Table: VEDPC_DETCO                                           */
/*==============================================================*/
create table VEDPC_DETCO
(
   VEPED_CODIGO         INT(11)         NOT NULL COMMENT 'Pedido al que pertenece',
   HECOM_CODIGO         CHAR(3)         NOT NULL COMMENT 'Complemento agregado',
   VEDPC_PRECIO         DECIMAL(6,2)    NOT NULL COMMENT 'Precio del complemento al momento de la venta',
   primary key (VEPED_CODIGO, HECOM_CODIGO)
);

alter table VEDPC_DETCO comment 'Entidad que registra los complementos de cada pedido con el precio cobrado';

alter table XEOPC_OPCIO add constraint FK_XR_XESIS_XEOPC foreign key (XESIS_CODIGO)
      references XESIS_SISTE (XESIS_CODIGO) on delete restrict on update cascade;

alter table XEOXP_OPCPE add constraint FK_XR_XEOPC_XEOXP foreign key (XEOPC_CODIGO)
      references XEOPC_OPCIO (XEOPC_CODIGO) on delete restrict on update cascade;

alter table XEOXP_OPCPE add constraint FK_XR_XEPER_XEOXP foreign key (XEPER_CODIGO)
      references XEPER_PERFI (XEPER_CODIGO) on delete restrict on update cascade;

alter table PECAR_CARGO add constraint FK_PR_PEDEP_PECAR foreign key (PEDEP_CODIGO)
      references PEDEP_DEPAR (PEDEP_CODIGO) on delete restrict on update cascade;

alter table PEPER_PERSO add constraint FK_PR_PEGEN_PEPER foreign key (PEGEN_CODIGO)
      references PEGEN_GENERO (PEGEN_CODIGO) on delete restrict on update cascade;

alter table PEPER_PERSO add constraint FK_PR_PEESC_PEPER foreign key (PEESC_CODIGO)
      references PEESC_CIVIL (PEESC_CODIGO) on delete restrict on update cascade;

alter table XEUSU_USUAR add constraint FK_XR_XEEST_XEUSU foreign key (XEEST_CODIGO)
      references XEEST_ESTAD (XEEST_CODIGO) on delete restrict on update cascade;

alter table XEUSU_USUAR add constraint FK_XR_PEPER_XEUSU foreign key (PEPER_CODIGO)
      references PEPER_PERSO (PEPER_CODIGO) on delete restrict on update cascade;

alter table XEUXP_USUPE add constraint FK_XR_XEPER_XEUXP foreign key (XEPER_CODIGO)
      references XEPER_PERFI (XEPER_CODIGO) on delete restrict on update cascade;

alter table XEUXP_USUPE add constraint FK_XR_XEUSU_XEUXP foreign key (XEUSU_PASWD)
      references XEUSU_USUAR (XEUSU_PASWD) on delete restrict on update cascade;

alter table HESAB_SABOR add constraint FK_HR_XEEST_HESAB foreign key (XEEST_CODIGO)
      references XEEST_ESTAD (XEEST_CODIGO) on delete restrict on update cascade;

alter table HETCO_TIPCO add constraint FK_HR_XEEST_HETCO foreign key (XEEST_CODIGO)
      references XEEST_ESTAD (XEEST_CODIGO) on delete restrict on update cascade;

alter table HECOM_COMPL add constraint FK_HR_XEEST_HECOM foreign key (XEEST_CODIGO)
      references XEEST_ESTAD (XEEST_CODIGO) on delete restrict on update cascade;

alter table VEPED_PEDID add constraint FK_VR_VECLI_VEPED foreign key (VECLI_CEDULA)
      references VECLI_CLIEN (VECLI_CEDULA) on delete restrict on update cascade;

alter table VEPED_PEDID add constraint FK_VR_HESAB_VEPED foreign key (HESAB_CODIGO)
      references HESAB_SABOR (HESAB_CODIGO) on delete restrict on update cascade;

alter table VEPED_PEDID add constraint FK_VR_HETCO_VEPED foreign key (HETCO_CODIGO)
      references HETCO_TIPCO (HETCO_CODIGO) on delete restrict on update cascade;

alter table VEPED_PEDID add constraint FK_VR_XEUSU_VEPED foreign key (XEUSU_LOGIN)
      references XEUSU_USUAR (XEUSU_LOGIN) on delete restrict on update cascade;

alter table VEPED_PEDID add constraint FK_VR_XEEST_VEPED foreign key (XEEST_CODIGO)
      references XEEST_ESTAD (XEEST_CODIGO) on delete restrict on update cascade;

alter table VEDPC_DETCO add constraint FK_VR_VEPED_VEDPC foreign key (VEPED_CODIGO)
      references VEPED_PEDID (VEPED_CODIGO) on delete restrict on update cascade;

alter table VEDPC_DETCO add constraint FK_VR_HECOM_VEDPC foreign key (HECOM_CODIGO)
      references HECOM_COMPL (HECOM_CODIGO) on delete restrict on update cascade;

