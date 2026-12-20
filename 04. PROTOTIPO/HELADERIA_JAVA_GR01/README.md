# HELADERIA_JAVA_GR01 — Sistema de Gestión Heladería Master Monster (SGHM)

Java 17+ · Jakarta EE (Servlets, JSP, JSTL) · MVC · MariaDB/MySQL (XAMPP) · JasperReports · Payara/GlassFish · NetBeans (Maven).

## Puesta en marcha
1. **XAMPP**: encender *MySQL*. En phpMyAdmin → *Importar* → `sql/heladeria_gr01.sql`
   (si la base ya existe, elimínela antes: el script no usa `IF NOT EXISTS`).
   - Si ya tenía una versión anterior de la base y quiere conservar sus datos, ejecute **una sola vez y en orden**
     los parches que le falten: `sql/02_cliente_estado.sql` (estado de clientes), `sql/03_persona_estado.sql`
     (estado de personas) y `sql/04_cambios_iteracion6.sql` (clientes con código propio y documento opcional,
     y las opciones nuevas de cada subsistema).
2. **NetBeans**: *Open Project* → esta carpeta. Servidor: Payara 6/7 o GlassFish 7/8, JDK 17 o superior.
3. *Clean and Build* (la primera vez descarga JasperReports y el conector MariaDB) y *Run*.
4. `http://localhost:8080/HeladeriaGR01`

Conexión, IVA, carpetas de imágenes y tiempo de verificación de sesión: `src/main/resources/config.properties`.

## Usuarios de prueba
| Usuario | Clave | Perfil |
|---|---|---|
| sullivan | Sulley2026! | ADMIN001 (administrador) |
| cbenitez | Helado2026! | VEND0001 (vendedor; clave temporal: se cambia al primer ingreso) |

## Módulos
Cada subsistema se divide en tres secciones: **administración de tablas básicas**, **reportes** y **procesos**.
Las opciones cuya pantalla aún no existe abren una plantilla genérica «en construcción».

| Subsistema | Tablas básicas | Reportes | Procesos |
|---|---|---|---|
| Personal | Departamentos, Cargos, Personas | Reporte de personal *(en construcción)* | Asignar cargo a persona *(en construcción)* |
| Ventas | Clientes | Pedidos por fechas, Ventas por producto | Registrar pedido, Consultar / anular pedidos |
| Heladería | Sabores, Tipos de cono, Complementos | Carta vigente | Actualización de precios *(en construcción)* |
| Seguridad | Usuarios, Perfiles, Opciones | Reporte de usuarios y perfiles *(en construcción)* | Cambiar clave, Asignar usuarios a perfil (lista doble), Asignar opciones a perfil (árbol) |

## Códigos y datos generados por el sistema
- **Clientes**: código `CLI-000001`; el documento es opcional (cédula, pasaporte o sin documento) y se elige en un listbox.
- **Personas**: código `PER-000001`; mismo listbox de documento. Se inactivan, no se eliminan.
- **Departamentos**: código de 3 letras a partir del nombre (Producción → PRO).
- **Cargos**: código numérico dentro del departamento, visible como `PRO-003`.
- **Usuarios**: el login (inicial del nombre + primer apellido), la clave temporal y el pie de firma
  (nombre y apellido) los genera el sistema. La clave se muestra una sola vez.

## Reglas de seguridad destacadas
- Claves con PBKDF2-SHA256 (210 000 iteraciones, salt por usuario); clave temporal obligatoria de cambiar; bloqueo a los 5 intentos.
- Token anti-CSRF en todo POST; sesión de 20 minutos.
- Menú y permisos según los perfiles y opciones vigentes. Los cambios (bloqueo, perfiles, clave) se aplican a las sesiones abiertas en `sesion.refresco.segundos`.
- *Usuarios* y *Asignar usuario a perfil* son exclusivos de ADMIN001. Nunca se deja al sistema sin un administrador activo.
