package ec.edu.monster.controlador;

import ec.edu.monster.modelo.SesionAcceso;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.logging.Level;
import java.util.logging.Logger;

/** Utilidades comunes de los servlets. */
final class Vista {

    private static final Logger LOG = Logger.getLogger("HeladeriaGR01");

    private Vista() {
    }

    /** Hace forward a /WEB-INF/vistas/{nombre}.jsp */
    static void mostrar(HttpServletRequest req, HttpServletResponse resp, String nombre)
            throws ServletException, IOException {
        req.getRequestDispatcher("/WEB-INF/vistas/" + nombre + ".jsp").forward(req, resp);
    }

    static void redirigir(HttpServletRequest req, HttpServletResponse resp, String ruta) throws IOException {
        resp.sendRedirect(req.getContextPath() + "/" + ruta);
    }

    /** Mensaje que se muestra una sola vez en la siguiente página (patrón PRG). */
    static void avisar(HttpServletRequest req, String mensaje) {
        req.getSession().setAttribute("aviso", mensaje);
    }

    static SesionAcceso sesion(HttpServletRequest req) {
        return (SesionAcceso) req.getSession().getAttribute("sesion");
    }

    static String param(HttpServletRequest req, String nombre) {
        String v = req.getParameter(nombre);
        return v == null ? "" : v.trim();
    }

    /** Registra el error técnico en el log de GlassFish y lo convierte en un 500 amable. */
    static ServletException errorBD(Exception e) {
        LOG.log(Level.SEVERE, "Error de base de datos", e);
        return new ServletException("No se pudo completar la operación con la base de datos.", e);
    }
}
