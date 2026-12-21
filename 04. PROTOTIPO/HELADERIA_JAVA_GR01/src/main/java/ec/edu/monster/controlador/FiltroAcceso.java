package ec.edu.monster.controlador;

import ec.edu.monster.modelo.AutenticacionBD;
import ec.edu.monster.modelo.Configuracion;
import ec.edu.monster.modelo.SesionAcceso;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.security.MessageDigest;
import java.sql.SQLException;
import java.util.Objects;
import java.util.Map;
import java.util.Set;

/**
 * Control de acceso de todo el sistema:
 * sesión iniciada, clave temporal (RN-022), token anti-CSRF (RN-024)
 * y opciones del perfil (OBJ-004).
 */
@WebFilter("/*")
public class FiltroAcceso extends HttpFilter {

    /** Ruta del servlet -> opciones que la habilitan (basta una). */
    private static final Map<String, Set<String>> PERMISOS = Map.ofEntries(
            Map.entry("/clientes", Set.of("2B1", "2P1")),
            Map.entry("/pedidos", Set.of("2P1", "2P2")),
            Map.entry("/foto", Set.of("2B1", "2P1", "2P2", "1B3")),
            Map.entry("/sabores", Set.of("4B1")),
            Map.entry("/conos", Set.of("4B2")),
            Map.entry("/complementos", Set.of("4B3")),
            Map.entry("/carta", Set.of("2P1", "2P2", "4B1", "4B2", "4B3")),
            Map.entry("/reporte", Set.of("2R1", "2R2", "4R1")),
            Map.entry("/usuarios", Set.of("3B2")),
            Map.entry("/asignacion", Set.of("3P2")),
            Map.entry("/perfiles", Set.of("3B3", "3P3")),
            Map.entry("/opciones", Set.of("3B4")),
            Map.entry("/departamentos", Set.of("1B1")),
            Map.entry("/cargos", Set.of("1B2")),
            Map.entry("/persona", Set.of("1B3")));
    // /construccion no va aquí: EnConstruccionServlet valida cada op con el perfil del usuario.

    /** RN-018: además de la opción, el usuario debe tener vigente el perfil ADMIN001. */
    private static final Set<String> SOLO_ADMINISTRADOR = Set.of("/usuarios", "/asignacion");

    /** Cada cuántos milisegundos se vuelve a verificar la cuenta y los permisos del usuario. */
    private static final long REFRESCO_MS =
            Long.parseLong(Configuracion.valor("sesion.refresco.segundos", "30")) * 1000L;

    private final AutenticacionBD autenticacion = new AutenticacionBD();

    @Override
    protected void doFilter(HttpServletRequest req, HttpServletResponse resp, FilterChain chain)
            throws IOException, ServletException {
        req.setCharacterEncoding("UTF-8");
        resp.setHeader("X-Content-Type-Options", "nosniff");
        resp.setHeader("X-Frame-Options", "DENY");

        String ruta = req.getServletPath();
        if (esPublica(ruta)) {
            chain.doFilter(req, resp);
            return;
        }

        HttpSession sesion = req.getSession(false);
        SesionAcceso acceso = sesion == null ? null : (SesionAcceso) sesion.getAttribute("sesion");
        if (acceso == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        // Si el administrador bloqueó la cuenta, cambió la clave o modificó perfiles, se aplica en pocos segundos
        Long verificado = (Long) sesion.getAttribute("verificadoEn");
        long ahora = System.currentTimeMillis();
        if (verificado == null || ahora - verificado > REFRESCO_MS) {
            try {
                SesionAcceso nueva = autenticacion.refrescar(acceso.login());
                boolean claveIgual = Objects.equals(autenticacion.versionClave(acceso.login()), sesion.getAttribute("versionClave"));
                if (nueva == null || !claveIgual) {
                    sesion.invalidate();
                    req.getSession().setAttribute("aviso", "Su sesión se cerró porque la cuenta fue modificada. Ingrese nuevamente.");
                    resp.sendRedirect(req.getContextPath() + "/login");
                    return;
                }
                sesion.setAttribute("sesion", nueva);
                sesion.setAttribute("verificadoEn", ahora);
                acceso = nueva;
            } catch (SQLException e) {
                throw new ServletException("No se pudo verificar la sesión.", e);
            }
        }

        // RN-022: con clave temporal solo puede cambiarla o salir
        if (Boolean.TRUE.equals(sesion.getAttribute("claveTemporal"))
                && !ruta.equals("/clave") && !ruta.equals("/logout")) {
            resp.sendRedirect(req.getContextPath() + "/clave");
            return;
        }

        // RN-024: todo POST debe traer el token de la sesión
        if ("POST".equalsIgnoreCase(req.getMethod()) && !tokenValido(req, sesion)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "La solicitud no es válida o la página caducó. Vuelva a intentarlo.");
            return;
        }

        if (SOLO_ADMINISTRADOR.contains(ruta) && !acceso.administrador()) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Esta opción es exclusiva del administrador del sistema.");
            return;
        }
        Set<String> requeridas = PERMISOS.get(ruta);
        if (requeridas != null && !acceso.puede(requeridas.toArray(String[]::new))) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Su perfil no tiene acceso a esta opción.");
            return;
        }
        chain.doFilter(req, resp);
    }

    private static boolean esPublica(String ruta) {
        return ruta.equals("/login") || ruta.startsWith("/css/") || ruta.startsWith("/js/")
                || ruta.startsWith("/img/") || ruta.equals("/favicon.ico");
    }

    static boolean tokenValido(HttpServletRequest req, HttpSession sesion) {
        Object esperado = sesion.getAttribute("csrf");
        String recibido = req.getParameter("csrf");
        return esperado != null && recibido != null
                && MessageDigest.isEqual(esperado.toString().getBytes(), recibido.getBytes());
    }
}

