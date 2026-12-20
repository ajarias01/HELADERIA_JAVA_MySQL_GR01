package ec.edu.monster.controlador;

import ec.edu.monster.modelo.CatalogoUsuarios;
import ec.edu.monster.modelo.Validaciones;
import java.io.IOException;
import java.io.PrintWriter;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

@WebServlet("/clave")
public class ClaveServlet extends HttpServlet {

    private final CatalogoUsuarios usuarios = new CatalogoUsuarios();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        Vista.mostrar(req, resp, "frmclave");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String actual = valor(req, "actual");
        String nueva = valor(req, "nueva");
        String confirmacion = valor(req, "confirmacion");

        List<String> errores = new ArrayList<>();
        if (actual.isEmpty()) {
            errores.add("Ingrese su clave actual.");
        }
        if (!Validaciones.clave(nueva)) {
            errores.add("La nueva clave debe tener entre 8 y 64 caracteres.");
        }
        if (!nueva.equals(confirmacion)) {
            errores.add("La confirmación no coincide con la nueva clave.");
        }
        if (!nueva.isEmpty() && nueva.equals(actual)) {
            errores.add("La nueva clave debe ser distinta de la actual.");
        }
        if (errores.isEmpty()) {
            try {
                if (usuarios.cambiarClave(Vista.sesion(req).login(), actual, nueva)) {
                    req.getSession().removeAttribute("claveTemporal");
                    req.getSession().setAttribute("versionClave",
                            new ec.edu.monster.modelo.AutenticacionBD().versionClave(Vista.sesion(req).login()));
                    Vista.avisar(req, "Clave actualizada correctamente.");
                    Vista.redirigir(req, resp, "inicio");
                    return;
                }
                errores.add("La clave actual no es correcta.");
            } catch (SQLException e) {
                throw Vista.errorBD(e);
            }
        }
        req.setAttribute("errores", errores);
        Vista.mostrar(req, resp, "frmclave");
    }

    private static String valor(HttpServletRequest req, String nombre) {
        String v = req.getParameter(nombre);
        return v == null ? "" : v;
    }
}