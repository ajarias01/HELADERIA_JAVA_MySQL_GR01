package ec.edu.monster.controlador;

import ec.edu.monster.modelo.AutenticacionBD;
import ec.edu.monster.modelo.Seguridad;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.SQLException;

/** CU-01 Ingresar al sistema (DS_ECUD_01): GET/POST /login y POST /logout. */
@WebServlet(urlPatterns = {"/login", "/logout"})
public class AccesoServlet extends HttpServlet {

    private final AutenticacionBD autenticacion = new AutenticacionBD();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (req.getServletPath().equals("/logout")) {
            Vista.redirigir(req, resp, "inicio");
            return;
        }
        HttpSession s = req.getSession();
        if (s.getAttribute("sesion") != null) {
            Vista.redirigir(req, resp, "inicio");
            return;
        }
        if (s.getAttribute("csrf") == null) {
            s.setAttribute("csrf", Seguridad.token());
        }
        Vista.mostrar(req, resp, "frmlogin");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (req.getServletPath().equals("/logout")) {
            HttpSession s = req.getSession(false);
            if (s != null) {
                s.invalidate();
            }
            req.getSession().setAttribute("aviso", "Sesión cerrada correctamente.");
            Vista.redirigir(req, resp, "login");
            return;
        }

        HttpSession s = req.getSession();
        if (!FiltroAcceso.tokenValido(req, s)) {
            s.setAttribute("csrf", Seguridad.token());
            req.setAttribute("error", "La página caducó. Vuelva a ingresar sus datos.");
            Vista.mostrar(req, resp, "frmlogin");
            return;
        }

        String login = Vista.param(req, "login");
        String clave = req.getParameter("clave") == null ? "" : req.getParameter("clave");
        req.setAttribute("login", login);
        if (login.isEmpty() || clave.isEmpty() || login.length() > 64 || clave.length() > 64) {
            req.setAttribute("error", "Ingrese su usuario y contraseña.");
            Vista.mostrar(req, resp, "frmlogin");
            return;
        }

        try {
            AutenticacionBD.Resultado r = autenticacion.autenticar(login, clave);
            switch (r) {
                case CORRECTO, CLAVE_TEMPORAL -> {
                    req.changeSessionId(); // evita fijación de sesión
                    s.setAttribute("sesion", autenticacion.cargarSesion(login));
                    s.setAttribute("csrf", Seguridad.token());
                    s.setAttribute("versionClave", autenticacion.versionClave(login));
                    s.setAttribute("verificadoEn", System.currentTimeMillis());
                    s.setMaxInactiveInterval(20 * 60);
                    if (r == AutenticacionBD.Resultado.CLAVE_TEMPORAL) {
                        s.setAttribute("claveTemporal", Boolean.TRUE);
                        Vista.avisar(req, "Su clave es temporal. Debe cambiarla para continuar.");
                        Vista.redirigir(req, resp, "clave");
                    } else {
                        Vista.redirigir(req, resp, "inicio");
                    }
                    return;
                }
                case BLOQUEADO -> req.setAttribute("error",
                        "La cuenta está bloqueada. Comuníquese con el administrador.");
                case INACTIVO -> req.setAttribute("error", "La cuenta está inactiva.");
                default -> req.setAttribute("error", "Usuario o contraseña incorrectos.");
            }
            Vista.mostrar(req, resp, "frmlogin");
        } catch (SQLException e) {
            throw Vista.errorBD(e);
        }
    }
}
