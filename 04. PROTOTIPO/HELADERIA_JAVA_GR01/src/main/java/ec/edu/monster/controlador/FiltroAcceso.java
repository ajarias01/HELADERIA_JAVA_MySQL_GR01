package ec.edu.monster.controlador;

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
    private static final Map<String, Set<String>> PERMISOS = Map.of(
            "/clientes", Set.of("2B1", "2P1"),
            "/pedidos", Set.of("2P1", "2P2"),
            "/foto", Set.of("2B1", "2P1", "2P2"),
            "/sabores", Set.of("4B1"),
            "/conos", Set.of("4B2"),
            "/complementos", Set.of("4B3"),
            "/carta", Set.of("2P1", "2P2", "4B1", "4B2", "4B3"),
            "/reporte", Set.of("2R1", "2R2", "4R1"));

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

