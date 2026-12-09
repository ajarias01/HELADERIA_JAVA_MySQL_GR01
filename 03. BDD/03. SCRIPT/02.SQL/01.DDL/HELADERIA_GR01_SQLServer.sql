/*==============================================================*/
/* DBMS name:      Microsoft SQL Server 2012 o superior         */
/* Created on:     09/12/2026 09:00:00                          */
/* Sistema:        HELADERIA_GR01 (Heladería Master Monster)     */
/*==============================================================*/

if exists (select 1 from sys.foreign_keys where name = 'FK_VR_VEPED_VEDPC')
   alter table VEDPC_DETCO drop constraint FK_VR_VEPED_VEDPC
go

if exists (select 1 from sys.foreign_keys where name = 'FK_VR_HECOM_VEDPC')
   alter table VEDPC_DETCO drop constraint FK_VR_HECOM_VEDPC
go

if exists (select 1 from sys.foreign_keys where name = 'FK_VR_VECLI_VEPED')
   alter table VEPED_PEDID drop constraint FK_VR_VECLI_VEPED
go

if exists (select 1 from sys.foreign_keys where name = 'FK_VR_HESAB_VEPED')
   alter table VEPED_PEDID drop constraint FK_VR_HESAB_VEPED
go

if exists (select 1 from sys.foreign_keys where name = 'FK_VR_HETCO_VEPED')
   alter table VEPED_PEDID drop constraint FK_VR_HETCO_VEPED
go

if exists (select 1 from sys.foreign_keys where name = 'FK_VR_XEUSU_VEPED')
   alter table VEPED_PEDID drop constraint FK_VR_XEUSU_VEPED
go

if exists (select 1 from sys.foreign_keys where name = 'FK_VR_XEEST_VEPED')
   alter table VEPED_PEDID drop constraint FK_VR_XEEST_VEPED
go

if exists (select 1 from sys.foreign_keys where name = 'FK_HR_XEEST_HECOM')
   alter table HECOM_COMPL drop constraint FK_HR_XEEST_HECOM
go

if exists (select 1 from sys.foreign_keys where name = 'FK_HR_XEEST_HETCO')
   alter table HETCO_TIPCO drop constraint FK_HR_XEEST_HETCO
go

if exists (select 1 from sys.foreign_keys where name = 'FK_HR_XEEST_HESAB')
   alter table HESAB_SABOR drop constraint FK_HR_XEEST_HESAB
go

if exists (select 1 from sys.foreign_keys where name = 'FK_XR_XEPER_XEUXP')
   alter table XEUXP_USUPE drop constraint FK_XR_XEPER_XEUXP
go

if exists (select 1 from sys.foreign_keys where name = 'FK_XR_XEUSU_XEUXP')
   alter table XEUXP_USUPE drop constraint FK_XR_XEUSU_XEUXP
go

if exists (select 1 from sys.foreign_keys where name = 'FK_XR_XEEST_XEUSU')
   alter table XEUSU_USUAR drop constraint FK_XR_XEEST_XEUSU
go

if exists (select 1 from sys.foreign_keys where name = 'FK_XR_PEPER_XEUSU')
   alter table XEUSU_USUAR drop constraint FK_XR_PEPER_XEUSU
go

if exists (select 1 from sys.foreign_keys where name = 'FK_PR_PEGEN_PEPER')
   alter table PEPER_PERSO drop constraint FK_PR_PEGEN_PEPER
go

if exists (select 1 from sys.foreign_keys where name = 'FK_PR_PEESC_PEPER')
   alter table PEPER_PERSO drop constraint FK_PR_PEESC_PEPER
go

if exists (select 1 from sys.foreign_keys where name = 'FK_PR_PEDEP_PECAR')
   alter table PECAR_CARGO drop constraint FK_PR_PEDEP_PECAR
go

if exists (select 1 from sys.foreign_keys where name = 'FK_XR_XEOPC_XEOXP')
   alter table XEOXP_OPCPE drop constraint FK_XR_XEOPC_XEOXP
go

if exists (select 1 from sys.foreign_keys where name = 'FK_XR_XEPER_XEOXP')
   alter table XEOXP_OPCPE drop constraint FK_XR_XEPER_XEOXP
go

if exists (select 1 from sys.foreign_keys where name = 'FK_XR_XESIS_XEOPC')
   alter table XEOPC_OPCIO drop constraint FK_XR_XESIS_XEOPC
go

if exists (select 1 from sysobjects where id = object_id('VEDPC_DETCO') and type = 'U')
   drop table VEDPC_DETCO
go

if exists (select 1 from sysobjects where id = object_id('VEPED_PEDID') and type = 'U')
   drop table VEPED_PEDID
go

if exists (select 1 from sysobjects where id = object_id('VECLI_CLIEN') and type = 'U')
   drop table VECLI_CLIEN
go

if exists (select 1 from sysobjects where id = object_id('HECOM_COMPL') and type = 'U')
   drop table HECOM_COMPL
go

if exists (select 1 from sysobjects where id = object_id('HETCO_TIPCO') and type = 'U')
   drop table HETCO_TIPCO
go

if exists (select 1 from sysobjects where id = object_id('HESAB_SABOR') and type = 'U')
   drop table HESAB_SABOR
go

if exists (select 1 from sysobjects where id = object_id('XEUXP_USUPE') and type = 'U')
   drop table XEUXP_USUPE
go

if exists (select 1 from sysobjects where id = object_id('XEUSU_USUAR') and type = 'U')
   drop table XEUSU_USUAR
go

if exists (select 1 from sysobjects where id = object_id('PEPER_PERSO') and type = 'U')
   drop table PEPER_PERSO
go

if exists (select 1 from sysobjects where id = object_id('PECAR_CARGO') and type = 'U')
   drop table PECAR_CARGO
go

if exists (select 1 from sysobjects where id = object_id('PEDEP_DEPAR') and type = 'U')
   drop table PEDEP_DEPAR
go

if exists (select 1 from sysobjects where id = object_id('PEESC_CIVIL') and type = 'U')
   drop table PEESC_CIVIL
go

if exists (select 1 from sysobjects where id = object_id('PEGEN_GENERO') and type = 'U')
   drop table PEGEN_GENERO
go

if exists (select 1 from sysobjects where id = object_id('XEOXP_OPCPE') and type = 'U')
   drop table XEOXP_OPCPE
go

if exists (select 1 from sysobjects where id = object_id('XEPER_PERFI') and type = 'U')
   drop table XEPER_PERFI
go

if exists (select 1 from sysobjects where id = object_id('XEOPC_OPCIO') and type = 'U')
   drop table XEOPC_OPCIO
go

if exists (select 1 from sysobjects where id = object_id('XESIS_SISTE') and type = 'U')
   drop table XESIS_SISTE
go

if exists (select 1 from sysobjects where id = object_id('XEEST_ESTAD') and type = 'U')
   drop table XEEST_ESTAD
go

/*==============================================================*/
/* Table: XEEST_ESTAD                                           */
/*==============================================================*/
create table XEEST_ESTAD (
   XEEST_CODIGO         char(1)              not null,
   XEEST_DESCRI         varchar(50)          not null,
   constraint PK_XEEST_ESTAD primary key (XEEST_CODIGO)
)
go

execute sp_addextendedproperty 'MS_Description', N'Entidad utilizada para gestionar el estado de las diferentes tablas',
   'schema', 'dbo', 'table', 'XEEST_ESTAD'
go

execute sp_addextendedproperty 'MS_Description', N'Código del estado de la entidad',
   'schema', 'dbo', 'table', 'XEEST_ESTAD', 'column', 'XEEST_CODIGO'
go

execute sp_addextendedproperty 'MS_Description', N'Descripción del estado',
   'schema', 'dbo', 'table', 'XEEST_ESTAD', 'column', 'XEEST_DESCRI'
go

/*==============================================================*/
/* Table: XESIS_SISTE                                           */
/*==============================================================*/
create table XESIS_SISTE (
   XESIS_CODIGO         char(1)              not null,
   XESIS_DESCRI         varchar(50)          not null,
   constraint PK_XESIS_SISTE primary key (XESIS_CODIGO)
)
go

execute sp_addextendedproperty 'MS_Description', N'Entidad utilizada para realizar la gestión de los diferentes subsistemas',
   'schema', 'dbo', 'table', 'XESIS_SISTE'
go

execute sp_addextendedproperty 'MS_Description', N'Código identificador del subsistema',
   'schema', 'dbo', 'table', 'XESIS_SISTE', 'column', 'XESIS_CODIGO'
go

execute sp_addextendedproperty 'MS_Description', N'Descripción del subsistema',
   'schema', 'dbo', 'table', 'XESIS_SISTE', 'column', 'XESIS_DESCRI'
go

/*==============================================================*/
/* Table: XEOPC_OPCIO                                           */
/*==============================================================*/
create table XEOPC_OPCIO (
   XEOPC_CODIGO         char(3)              not null,
   XESIS_CODIGO         char(1)              not null,
   XEOPC_DESCRI         varchar(100)         not null,
   constraint PK_XEOPC_OPCIO primary key (XEOPC_CODIGO)
)
go

execute sp_addextendedproperty 'MS_Description', N'Entidad utilizada para realizar el registro de las diferentes opciones de un sistema',
   'schema', 'dbo', 'table', 'XEOPC_OPCIO'
go

execute sp_addextendedproperty 'MS_Description', N'Código de la opción del sistema',
   'schema', 'dbo', 'table', 'XEOPC_OPCIO', 'column', 'XEOPC_CODIGO'
go

execute sp_addextendedproperty 'MS_Description', N'Código del subsistema al que pertenece',
   'schema', 'dbo', 'table', 'XEOPC_OPCIO', 'column', 'XESIS_CODIGO'
go

execute sp_addextendedproperty 'MS_Description', N'Descripción o etiqueta de la opción de menú',
   'schema', 'dbo', 'table', 'XEOPC_OPCIO', 'column', 'XEOPC_DESCRI'
go

/*==============================================================*/
/* Table: XEPER_PERFI                                           */
/*==============================================================*/
create table XEPER_PERFI (
   XEPER_CODIGO         char(8)              not null,
   XEPER_DESCRI         varchar(100)         not null,
   XEPER_OBSER          varchar(max)         null,
   constraint PK_XEPER_PERFI primary key (XEPER_CODIGO)
)
go

execute sp_addextendedproperty 'MS_Description', N'Entidad utilizada para realizar la gestión de los diferentes perfiles',
   'schema', 'dbo', 'table', 'XEPER_PERFI'
go

execute sp_addextendedproperty 'MS_Description', N'Código identificador del perfil',
   'schema', 'dbo', 'table', 'XEPER_PERFI', 'column', 'XEPER_CODIGO'
go

execute sp_addextendedproperty 'MS_Description', N'Descripción del perfil',
   'schema', 'dbo', 'table', 'XEPER_PERFI', 'column', 'XEPER_DESCRI'
go

execute sp_addextendedproperty 'MS_Description', N'Observaciones del perfil',
   'schema', 'dbo', 'table', 'XEPER_PERFI', 'column', 'XEPER_OBSER'
go

/*==============================================================*/
/* Table: XEOXP_OPCPE                                           */
/*==============================================================*/
create table XEOXP_OPCPE (
   XEOPC_CODIGO         char(3)              not null,
   XEPER_CODIGO         char(8)              not null,
   XEOXP_FECASI         date                 not null,
   XEOXP_FECRET         date                 null,
   constraint PK_XEOXP_OPCPE primary key (XEOPC_CODIGO, XEPER_CODIGO, XEOXP_FECASI)
)
go

execute sp_addextendedproperty 'MS_Description', N'Entidad utilizada para llevar el registro de las opciones que pertenecen a un perfil',
   'schema', 'dbo', 'table', 'XEOXP_OPCPE'
go

execute sp_addextendedproperty 'MS_Description', N'Código de la opción del sistema',
   'schema', 'dbo', 'table', 'XEOXP_OPCPE', 'column', 'XEOPC_CODIGO'
go

execute sp_addextendedproperty 'MS_Description', N'Código del perfil asignado',
   'schema', 'dbo', 'table', 'XEOXP_OPCPE', 'column', 'XEPER_CODIGO'
go

execute sp_addextendedproperty 'MS_Description', N'Fecha de asignación de la opción al perfil',
   'schema', 'dbo', 'table', 'XEOXP_OPCPE', 'column', 'XEOXP_FECASI'
go

execute sp_addextendedproperty 'MS_Description', N'Fecha de retiro de la opción',
   'schema', 'dbo', 'table', 'XEOXP_OPCPE', 'column', 'XEOXP_FECRET'
go

/*==============================================================*/
/* Table: PEGEN_GENERO                                          */
/*==============================================================*/
create table PEGEN_GENERO (
   PEGEN_CODIGO         char(1)              not null,
   PEGEN_DESCRI         varchar(50)          null,
   constraint PK_PEGEN_GENERO primary key (PEGEN_CODIGO)
)
go

execute sp_addextendedproperty 'MS_Description', N'Entidad utilizada para gestionar el género de una persona',
   'schema', 'dbo', 'table', 'PEGEN_GENERO'
go

execute sp_addextendedproperty 'MS_Description', N'Código del género (M, F, O)',
   'schema', 'dbo', 'table', 'PEGEN_GENERO', 'column', 'PEGEN_CODIGO'
go

execute sp_addextendedproperty 'MS_Description', N'Descripción del género',
   'schema', 'dbo', 'table', 'PEGEN_GENERO', 'column', 'PEGEN_DESCRI'
go

/*==============================================================*/
/* Table: PEESC_CIVIL                                           */
/*==============================================================*/
create table PEESC_CIVIL (
   PEESC_CODIGO         char(1)              not null,
   PEESC_DESCRI         varchar(50)          null,
   constraint PK_PEESC_CIVIL primary key (PEESC_CODIGO)
)
go

execute sp_addextendedproperty 'MS_Description', N'Entidad utilizada para la gestión del estado civil de una persona',
   'schema', 'dbo', 'table', 'PEESC_CIVIL'
go

execute sp_addextendedproperty 'MS_Description', N'Código del estado civil (S, C, D, V, U)',
   'schema', 'dbo', 'table', 'PEESC_CIVIL', 'column', 'PEESC_CODIGO'
go

execute sp_addextendedproperty 'MS_Description', N'Descripción del estado civil',
   'schema', 'dbo', 'table', 'PEESC_CIVIL', 'column', 'PEESC_DESCRI'
go

/*==============================================================*/
/* Table: PEDEP_DEPAR                                           */
/*==============================================================*/
create table PEDEP_DEPAR (
   PEDEP_CODIGO         char(3)              not null,
   PEDEP_DESCRIP        varchar(50)          null,
   constraint PK_PEDEP_DEPAR primary key (PEDEP_CODIGO)
)
go

execute sp_addextendedproperty 'MS_Description', N'Entidad utilizada para realizar la gestión de los diferentes departamentos de la empresa',
   'schema', 'dbo', 'table', 'PEDEP_DEPAR'
go

execute sp_addextendedproperty 'MS_Description', N'Código del departamento',
   'schema', 'dbo', 'table', 'PEDEP_DEPAR', 'column', 'PEDEP_CODIGO'
go

execute sp_addextendedproperty 'MS_Description', N'Descripción del departamento',
   'schema', 'dbo', 'table', 'PEDEP_DEPAR', 'column', 'PEDEP_DESCRIP'
go

/*==============================================================*/
/* Table: PECAR_CARGO                                           */
/*==============================================================*/
create table PECAR_CARGO (
   PEDEP_CODIGO         char(3)              not null,
   PECAR_CODIGO         char(3)              not null,
   PECAR_DESCRI         varchar(50)          null,
   constraint PK_PECAR_CARGO primary key (PEDEP_CODIGO, PECAR_CODIGO)
)
go

execute sp_addextendedproperty 'MS_Description', N'Entidad utilizada para realizar la gestión de los cargos que pertenecerán a un departamento',
   'schema', 'dbo', 'table', 'PECAR_CARGO'
go

execute sp_addextendedproperty 'MS_Description', N'Código del departamento asociado',
   'schema', 'dbo', 'table', 'PECAR_CARGO', 'column', 'PEDEP_CODIGO'
go

execute sp_addextendedproperty 'MS_Description', N'Código del cargo dentro del departamento',
   'schema', 'dbo', 'table', 'PECAR_CARGO', 'column', 'PECAR_CODIGO'
go

execute sp_addextendedproperty 'MS_Description', N'Descripción del cargo',
   'schema', 'dbo', 'table', 'PECAR_CARGO', 'column', 'PECAR_DESCRI'
go

/*==============================================================*/
/* Table: PEPER_PERSO                                           */
/*==============================================================*/
create table PEPER_PERSO (
   PEPER_CODIGO         char(10)             not null,
   PEGEN_CODIGO         char(1)              not null,
   PEESC_CODIGO         char(1)              not null,
   PEPER_APELLI         varchar(50)          not null,
   PEPER_NOMBRE         varchar(50)          not null,
   PEPER_FECNAC         date                 not null,
   PEPER_CEDULA         varchar(10)          null,
   PEPER_PASAPO         varchar(15)          null,
   PEPER_EMAIL          varchar(50)          null,
   PEPER_CARFAM         decimal(2,0)         not null
      constraint DF_PEPER_CARFAM default 0,
   PEPER_FOTO           varchar(100)         not null
      constraint DF_PEPER_FOTO default 'default.png',
   PEPER_DISCAPACIDAD   char(1)              not null
      constraint DF_PEPER_DISCAPACIDAD default 'N',
   constraint PK_PEPER_PERSO primary key (PEPER_CODIGO)
)
go

execute sp_addextendedproperty 'MS_Description', N'Entidad utilizada para gestionar las personas que harán uso del sistema',
   'schema', 'dbo', 'table', 'PEPER_PERSO'
go

execute sp_addextendedproperty 'MS_Description', N'Código único identificador de la persona',
   'schema', 'dbo', 'table', 'PEPER_PERSO', 'column', 'PEPER_CODIGO'
go

execute sp_addextendedproperty 'MS_Description', N'Código del género',
   'schema', 'dbo', 'table', 'PEPER_PERSO', 'column', 'PEGEN_CODIGO'
go

execute sp_addextendedproperty 'MS_Description', N'Código del estado civil',
   'schema', 'dbo', 'table', 'PEPER_PERSO', 'column', 'PEESC_CODIGO'
go

execute sp_addextendedproperty 'MS_Description', N'Apellidos de la persona',
   'schema', 'dbo', 'table', 'PEPER_PERSO', 'column', 'PEPER_APELLI'
go

execute sp_addextendedproperty 'MS_Description', N'Nombres de la persona',
   'schema', 'dbo', 'table', 'PEPER_PERSO', 'column', 'PEPER_NOMBRE'
go

execute sp_addextendedproperty 'MS_Description', N'Fecha de nacimiento',
   'schema', 'dbo', 'table', 'PEPER_PERSO', 'column', 'PEPER_FECNAC'
go

execute sp_addextendedproperty 'MS_Description', N'Número de cédula de identidad ecuatoriana',
   'schema', 'dbo', 'table', 'PEPER_PERSO', 'column', 'PEPER_CEDULA'
go

execute sp_addextendedproperty 'MS_Description', N'Número de pasaporte o identificación extranjera',
   'schema', 'dbo', 'table', 'PEPER_PERSO', 'column', 'PEPER_PASAPO'
go

execute sp_addextendedproperty 'MS_Description', N'Correo electrónico de contacto',
   'schema', 'dbo', 'table', 'PEPER_PERSO', 'column', 'PEPER_EMAIL'
go

execute sp_addextendedproperty 'MS_Description', N'Número de cargas familiares',
   'schema', 'dbo', 'table', 'PEPER_PERSO', 'column', 'PEPER_CARFAM'
go

execute sp_addextendedproperty 'MS_Description', N'Ruta o nombre de la foto de perfil',
   'schema', 'dbo', 'table', 'PEPER_PERSO', 'column', 'PEPER_FOTO'
go

execute sp_addextendedproperty 'MS_Description', N'Indicador de discapacidad (S/N)',
   'schema', 'dbo', 'table', 'PEPER_PERSO', 'column', 'PEPER_DISCAPACIDAD'
go

/*==============================================================*/
/* Table: XEUSU_USUAR                                           */
/*==============================================================*/
create table XEUSU_USUAR (
   XEUSU_PASWD          varchar(64)          not null,
   XEUSU_LOGIN          varchar(64)          not null,
   XEUSU_SALT           char(32)             not null,
   XEEST_CODIGO         char(1)              not null,
   PEPER_CODIGO         char(10)             not null,
   XEUSU_FECCRE         datetime             not null,
   XEUSU_FECMOD         datetime             not null,
   XEUSU_PIEFIR         varchar(100)         not null,
   constraint PK_XEUSU_USUAR primary key (XEUSU_PASWD),
   constraint AK_XEUSU_LOGIN_XEUSU unique (XEUSU_LOGIN)
)
go

execute sp_addextendedproperty 'MS_Description', N'Entidad relacionada para gestionar los usuarios que ingresan al sistema',
   'schema', 'dbo', 'table', 'XEUSU_USUAR'
go

execute sp_addextendedproperty 'MS_Description', N'Identificador de acceso o login/hash seguro',
   'schema', 'dbo', 'table', 'XEUSU_USUAR', 'column', 'XEUSU_PASWD'
go

execute sp_addextendedproperty 'MS_Description', N'Nombre de usuario (login) único',
   'schema', 'dbo', 'table', 'XEUSU_USUAR', 'column', 'XEUSU_LOGIN'
go

execute sp_addextendedproperty 'MS_Description', N'Salt aleatorio en hexadecimal para PBKDF2',
   'schema', 'dbo', 'table', 'XEUSU_USUAR', 'column', 'XEUSU_SALT'
go

execute sp_addextendedproperty 'MS_Description', N'Estado del usuario (A activo, I inactivo, B bloqueado)',
   'schema', 'dbo', 'table', 'XEUSU_USUAR', 'column', 'XEEST_CODIGO'
go

execute sp_addextendedproperty 'MS_Description', N'Persona asociada al usuario',
   'schema', 'dbo', 'table', 'XEUSU_USUAR', 'column', 'PEPER_CODIGO'
go

execute sp_addextendedproperty 'MS_Description', N'Fecha y hora de creación de la cuenta',
   'schema', 'dbo', 'table', 'XEUSU_USUAR', 'column', 'XEUSU_FECCRE'
go

execute sp_addextendedproperty 'MS_Description', N'Fecha y hora de última modificación',
   'schema', 'dbo', 'table', 'XEUSU_USUAR', 'column', 'XEUSU_FECMOD'
go

execute sp_addextendedproperty 'MS_Description', N'Pie de firma digital o leyenda de responsabilidad',
   'schema', 'dbo', 'table', 'XEUSU_USUAR', 'column', 'XEUSU_PIEFIR'
go

/*==============================================================*/
/* Table: XEUXP_USUPE                                           */
/*==============================================================*/
create table XEUXP_USUPE (
   XEUSU_PASWD          varchar(64)          not null,
   XEPER_CODIGO         char(8)              not null,
   XEUXP_FECASI         date                 not null,
   XEUXP_FECRET         date                 null,
   constraint PK_XEUXP_USUPE primary key (XEUSU_PASWD, XEPER_CODIGO, XEUXP_FECASI)
)
go

execute sp_addextendedproperty 'MS_Description', N'Entidad utilizada para realizar el registro de los diferentes usuarios que pertenecen a un perfil',
   'schema', 'dbo', 'table', 'XEUXP_USUPE'
go

execute sp_addextendedproperty 'MS_Description', N'Usuario del sistema',
   'schema', 'dbo', 'table', 'XEUXP_USUPE', 'column', 'XEUSU_PASWD'
go

execute sp_addextendedproperty 'MS_Description', N'Perfil asignado al usuario',
   'schema', 'dbo', 'table', 'XEUXP_USUPE', 'column', 'XEPER_CODIGO'
go

execute sp_addextendedproperty 'MS_Description', N'Fecha de asignación del perfil al usuario',
   'schema', 'dbo', 'table', 'XEUXP_USUPE', 'column', 'XEUXP_FECASI'
go

execute sp_addextendedproperty 'MS_Description', N'Fecha de retiro del perfil',
   'schema', 'dbo', 'table', 'XEUXP_USUPE', 'column', 'XEUXP_FECRET'
go

/*==============================================================*/
/* Table: HESAB_SABOR                                           */
/*==============================================================*/
create table HESAB_SABOR (
   HESAB_CODIGO         char(3)              not null,
   HESAB_DESCRI         varchar(50)          not null,
   HESAB_PRECIO         decimal(6,2)         not null,
   HESAB_IMAGEN         varchar(100)         not null
      constraint DF_HESAB_IMAGEN default 'default.png',
   XEEST_CODIGO         char(1)              not null
      constraint DF_HESAB_CODIGO default 'A',
   constraint PK_HESAB_SABOR primary key (HESAB_CODIGO)
)
go

execute sp_addextendedproperty 'MS_Description', N'Entidad que registra los sabores de helado de la carta (combobox de sabores)',
   'schema', 'dbo', 'table', 'HESAB_SABOR'
go

execute sp_addextendedproperty 'MS_Description', N'Código del sabor',
   'schema', 'dbo', 'table', 'HESAB_SABOR', 'column', 'HESAB_CODIGO'
go

execute sp_addextendedproperty 'MS_Description', N'Descripción del sabor',
   'schema', 'dbo', 'table', 'HESAB_SABOR', 'column', 'HESAB_DESCRI'
go

execute sp_addextendedproperty 'MS_Description', N'Precio unitario vigente en dólares',
   'schema', 'dbo', 'table', 'HESAB_SABOR', 'column', 'HESAB_PRECIO'
go

execute sp_addextendedproperty 'MS_Description', N'Nombre del archivo de imagen',
   'schema', 'dbo', 'table', 'HESAB_SABOR', 'column', 'HESAB_IMAGEN'
go

execute sp_addextendedproperty 'MS_Description', N'Estado (A activo, I inactivo)',
   'schema', 'dbo', 'table', 'HESAB_SABOR', 'column', 'XEEST_CODIGO'
go

/*==============================================================*/
/* Table: HETCO_TIPCO                                           */
/*==============================================================*/
create table HETCO_TIPCO (
   HETCO_CODIGO         char(3)              not null,
   HETCO_DESCRI         varchar(50)          not null,
   HETCO_PRECIO         decimal(6,2)         not null,
   HETCO_IMAGEN         varchar(100)         not null
      constraint DF_HETCO_IMAGEN default 'default.png',
   XEEST_CODIGO         char(1)              not null
      constraint DF_HETCO_CODIGO default 'A',
   constraint PK_HETCO_TIPCO primary key (HETCO_CODIGO)
)
go

execute sp_addextendedproperty 'MS_Description', N'Entidad que registra los tipos de cono de la carta (combobox de conos)',
   'schema', 'dbo', 'table', 'HETCO_TIPCO'
go

execute sp_addextendedproperty 'MS_Description', N'Código del tipo cono',
   'schema', 'dbo', 'table', 'HETCO_TIPCO', 'column', 'HETCO_CODIGO'
go

execute sp_addextendedproperty 'MS_Description', N'Descripción del tipo cono',
   'schema', 'dbo', 'table', 'HETCO_TIPCO', 'column', 'HETCO_DESCRI'
go

execute sp_addextendedproperty 'MS_Description', N'Precio unitario vigente en dólares',
   'schema', 'dbo', 'table', 'HETCO_TIPCO', 'column', 'HETCO_PRECIO'
go

execute sp_addextendedproperty 'MS_Description', N'Nombre del archivo de imagen',
   'schema', 'dbo', 'table', 'HETCO_TIPCO', 'column', 'HETCO_IMAGEN'
go

execute sp_addextendedproperty 'MS_Description', N'Estado (A activo, I inactivo)',
   'schema', 'dbo', 'table', 'HETCO_TIPCO', 'column', 'XEEST_CODIGO'
go

/*==============================================================*/
/* Table: HECOM_COMPL                                           */
/*==============================================================*/
create table HECOM_COMPL (
   HECOM_CODIGO         char(3)              not null,
   HECOM_DESCRI         varchar(50)          not null,
   HECOM_PRECIO         decimal(6,2)         not null,
   HECOM_IMAGEN         varchar(100)         not null
      constraint DF_HECOM_IMAGEN default 'default.png',
   XEEST_CODIGO         char(1)              not null
      constraint DF_HECOM_CODIGO default 'A',
   constraint PK_HECOM_COMPL primary key (HECOM_CODIGO)
)
go

execute sp_addextendedproperty 'MS_Description', N'Entidad que registra los complementos (extras) que se agregan al helado',
   'schema', 'dbo', 'table', 'HECOM_COMPL'
go

execute sp_addextendedproperty 'MS_Description', N'Código del complemento',
   'schema', 'dbo', 'table', 'HECOM_COMPL', 'column', 'HECOM_CODIGO'
go

execute sp_addextendedproperty 'MS_Description', N'Descripción del complemento',
   'schema', 'dbo', 'table', 'HECOM_COMPL', 'column', 'HECOM_DESCRI'
go

execute sp_addextendedproperty 'MS_Description', N'Precio unitario vigente en dólares',
   'schema', 'dbo', 'table', 'HECOM_COMPL', 'column', 'HECOM_PRECIO'
go

execute sp_addextendedproperty 'MS_Description', N'Nombre del archivo de imagen',
   'schema', 'dbo', 'table', 'HECOM_COMPL', 'column', 'HECOM_IMAGEN'
go

execute sp_addextendedproperty 'MS_Description', N'Estado (A activo, I inactivo)',
   'schema', 'dbo', 'table', 'HECOM_COMPL', 'column', 'XEEST_CODIGO'
go

/*==============================================================*/
/* Table: VECLI_CLIEN                                           */
/*==============================================================*/
create table VECLI_CLIEN (
   VECLI_CEDULA         char(10)             not null,
   VECLI_NOMBRE         varchar(60)          not null,
   VECLI_APELLI         varchar(60)          not null,
   VECLI_EMAIL          varchar(100)         not null,
   VECLI_FOTO           varchar(100)         not null
      constraint DF_VECLI_FOTO default 'default.png',
   constraint PK_VECLI_CLIEN primary key (VECLI_CEDULA)
)
go

execute sp_addextendedproperty 'MS_Description', N'Entidad que registra los clientes de la heladería',
   'schema', 'dbo', 'table', 'VECLI_CLIEN'
go

execute sp_addextendedproperty 'MS_Description', N'Cédula ecuatoriana del cliente (módulo 10)',
   'schema', 'dbo', 'table', 'VECLI_CLIEN', 'column', 'VECLI_CEDULA'
go

execute sp_addextendedproperty 'MS_Description', N'Nombres del cliente',
   'schema', 'dbo', 'table', 'VECLI_CLIEN', 'column', 'VECLI_NOMBRE'
go

execute sp_addextendedproperty 'MS_Description', N'Apellidos del cliente',
   'schema', 'dbo', 'table', 'VECLI_CLIEN', 'column', 'VECLI_APELLI'
go

execute sp_addextendedproperty 'MS_Description', N'Correo electrónico del cliente',
   'schema', 'dbo', 'table', 'VECLI_CLIEN', 'column', 'VECLI_EMAIL'
go

execute sp_addextendedproperty 'MS_Description', N'Nombre del archivo de la foto del cliente',
   'schema', 'dbo', 'table', 'VECLI_CLIEN', 'column', 'VECLI_FOTO'
go

/*==============================================================*/
/* Table: VEPED_PEDID                                           */
/*==============================================================*/
create table VEPED_PEDID (
   VEPED_CODIGO         int identity(1,1)    not null,
   VECLI_CEDULA         char(10)             not null,
   HESAB_CODIGO         char(3)              not null,
   HETCO_CODIGO         char(3)              not null,
   XEUSU_LOGIN          varchar(64)          not null,
   VEPED_FECHA          datetime             not null,
   VEPED_PRESAB         decimal(6,2)         not null,
   VEPED_PRECON         decimal(6,2)         not null,
   VEPED_SUBTOT         decimal(8,2)         not null,
   VEPED_IVA            decimal(8,2)         not null,
   VEPED_TOTAL          decimal(8,2)         not null,
   XEEST_CODIGO         char(1)              not null
      constraint DF_VEPED_CODIGO default 'A',
   constraint PK_VEPED_PEDID primary key (VEPED_CODIGO)
)
go

execute sp_addextendedproperty 'MS_Description', N'Entidad que registra los pedidos de helado (cabecera con importes)',
   'schema', 'dbo', 'table', 'VEPED_PEDID'
go

execute sp_addextendedproperty 'MS_Description', N'Número secuencial del pedido',
   'schema', 'dbo', 'table', 'VEPED_PEDID', 'column', 'VEPED_CODIGO'
go

execute sp_addextendedproperty 'MS_Description', N'Cliente que realiza el pedido',
   'schema', 'dbo', 'table', 'VEPED_PEDID', 'column', 'VECLI_CEDULA'
go

execute sp_addextendedproperty 'MS_Description', N'Sabor de helado elegido',
   'schema', 'dbo', 'table', 'VEPED_PEDID', 'column', 'HESAB_CODIGO'
go

execute sp_addextendedproperty 'MS_Description', N'Tipo de cono elegido',
   'schema', 'dbo', 'table', 'VEPED_PEDID', 'column', 'HETCO_CODIGO'
go

execute sp_addextendedproperty 'MS_Description', N'Login del usuario que registró el pedido',
   'schema', 'dbo', 'table', 'VEPED_PEDID', 'column', 'XEUSU_LOGIN'
go

execute sp_addextendedproperty 'MS_Description', N'Fecha y hora del pedido',
   'schema', 'dbo', 'table', 'VEPED_PEDID', 'column', 'VEPED_FECHA'
go

execute sp_addextendedproperty 'MS_Description', N'Precio del sabor al momento de la venta',
   'schema', 'dbo', 'table', 'VEPED_PEDID', 'column', 'VEPED_PRESAB'
go

execute sp_addextendedproperty 'MS_Description', N'Precio del cono al momento de la venta',
   'schema', 'dbo', 'table', 'VEPED_PEDID', 'column', 'VEPED_PRECON'
go

execute sp_addextendedproperty 'MS_Description', N'Sabor + cono + complementos',
   'schema', 'dbo', 'table', 'VEPED_PEDID', 'column', 'VEPED_SUBTOT'
go

execute sp_addextendedproperty 'MS_Description', N'IVA 15 % del subtotal',
   'schema', 'dbo', 'table', 'VEPED_PEDID', 'column', 'VEPED_IVA'
go

execute sp_addextendedproperty 'MS_Description', N'Subtotal + IVA',
   'schema', 'dbo', 'table', 'VEPED_PEDID', 'column', 'VEPED_TOTAL'
go

execute sp_addextendedproperty 'MS_Description', N'Estado del pedido (A activo, I anulado)',
   'schema', 'dbo', 'table', 'VEPED_PEDID', 'column', 'XEEST_CODIGO'
go

/*==============================================================*/
/* Table: VEDPC_DETCO                                           */
/*==============================================================*/
create table VEDPC_DETCO (
   VEPED_CODIGO         int                  not null,
   HECOM_CODIGO         char(3)              not null,
   VEDPC_PRECIO         decimal(6,2)         not null,
   constraint PK_VEDPC_DETCO primary key (VEPED_CODIGO, HECOM_CODIGO)
)
go

execute sp_addextendedproperty 'MS_Description', N'Entidad que registra los complementos de cada pedido con el precio cobrado',
   'schema', 'dbo', 'table', 'VEDPC_DETCO'
go

execute sp_addextendedproperty 'MS_Description', N'Pedido al que pertenece',
   'schema', 'dbo', 'table', 'VEDPC_DETCO', 'column', 'VEPED_CODIGO'
go

execute sp_addextendedproperty 'MS_Description', N'Complemento agregado',
   'schema', 'dbo', 'table', 'VEDPC_DETCO', 'column', 'HECOM_CODIGO'
go

execute sp_addextendedproperty 'MS_Description', N'Precio del complemento al momento de la venta',
   'schema', 'dbo', 'table', 'VEDPC_DETCO', 'column', 'VEDPC_PRECIO'
go

alter table XEOPC_OPCIO
   add constraint FK_XR_XESIS_XEOPC foreign key (XESIS_CODIGO)
      references XESIS_SISTE (XESIS_CODIGO)
         on update cascade
go

alter table XEOXP_OPCPE
   add constraint FK_XR_XEOPC_XEOXP foreign key (XEOPC_CODIGO)
      references XEOPC_OPCIO (XEOPC_CODIGO)
         on update cascade
go

alter table XEOXP_OPCPE
   add constraint FK_XR_XEPER_XEOXP foreign key (XEPER_CODIGO)
      references XEPER_PERFI (XEPER_CODIGO)
         on update cascade
go

alter table PECAR_CARGO
   add constraint FK_PR_PEDEP_PECAR foreign key (PEDEP_CODIGO)
      references PEDEP_DEPAR (PEDEP_CODIGO)
         on update cascade
go

alter table PEPER_PERSO
   add constraint FK_PR_PEGEN_PEPER foreign key (PEGEN_CODIGO)
      references PEGEN_GENERO (PEGEN_CODIGO)
         on update cascade
go

alter table PEPER_PERSO
   add constraint FK_PR_PEESC_PEPER foreign key (PEESC_CODIGO)
      references PEESC_CIVIL (PEESC_CODIGO)
         on update cascade
go

alter table XEUSU_USUAR
   add constraint FK_XR_XEEST_XEUSU foreign key (XEEST_CODIGO)
      references XEEST_ESTAD (XEEST_CODIGO)
         on update cascade
go

alter table XEUSU_USUAR
   add constraint FK_XR_PEPER_XEUSU foreign key (PEPER_CODIGO)
      references PEPER_PERSO (PEPER_CODIGO)
         on update cascade
go

alter table XEUXP_USUPE
   add constraint FK_XR_XEPER_XEUXP foreign key (XEPER_CODIGO)
      references XEPER_PERFI (XEPER_CODIGO)
         on update cascade
go

alter table XEUXP_USUPE
   add constraint FK_XR_XEUSU_XEUXP foreign key (XEUSU_PASWD)
      references XEUSU_USUAR (XEUSU_PASWD)
         on update cascade
go

alter table HESAB_SABOR
   add constraint FK_HR_XEEST_HESAB foreign key (XEEST_CODIGO)
      references XEEST_ESTAD (XEEST_CODIGO)
         on update cascade
go

alter table HETCO_TIPCO
   add constraint FK_HR_XEEST_HETCO foreign key (XEEST_CODIGO)
      references XEEST_ESTAD (XEEST_CODIGO)
         on update cascade
go

alter table HECOM_COMPL
   add constraint FK_HR_XEEST_HECOM foreign key (XEEST_CODIGO)
      references XEEST_ESTAD (XEEST_CODIGO)
         on update cascade
go

alter table VEPED_PEDID
   add constraint FK_VR_VECLI_VEPED foreign key (VECLI_CEDULA)
      references VECLI_CLIEN (VECLI_CEDULA)
         on update cascade
go

alter table VEPED_PEDID
   add constraint FK_VR_HESAB_VEPED foreign key (HESAB_CODIGO)
      references HESAB_SABOR (HESAB_CODIGO)
         on update cascade
go

alter table VEPED_PEDID
   add constraint FK_VR_HETCO_VEPED foreign key (HETCO_CODIGO)
      references HETCO_TIPCO (HETCO_CODIGO)
         on update cascade
go

alter table VEPED_PEDID
   add constraint FK_VR_XEUSU_VEPED foreign key (XEUSU_LOGIN)
      references XEUSU_USUAR (XEUSU_LOGIN)
         on update cascade
go

alter table VEPED_PEDID
   add constraint FK_VR_XEEST_VEPED foreign key (XEEST_CODIGO)
      references XEEST_ESTAD (XEEST_CODIGO)
         on update cascade
go

alter table VEDPC_DETCO
   add constraint FK_VR_VEPED_VEDPC foreign key (VEPED_CODIGO)
      references VEPED_PEDID (VEPED_CODIGO)
         on update cascade
go

alter table VEDPC_DETCO
   add constraint FK_VR_HECOM_VEDPC foreign key (HECOM_CODIGO)
      references HECOM_COMPL (HECOM_CODIGO)
         on update cascade
go

