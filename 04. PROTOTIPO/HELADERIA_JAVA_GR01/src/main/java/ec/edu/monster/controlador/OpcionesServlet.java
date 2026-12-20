package ec.edu.monster.controlador;

import ec.edu.monster.modelo.CatalogoPerfiles;
import ec.edu.monster.modelo.OpcionSistema;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * Opción 3B4 «Opciones»: consulta de las opciones de menú del sistema y de los perfiles que las tienen.
 * Es de solo lectura: cada opción corresponde a una pantalla del sistema, así que no se crean desde aquí.
 */
@WebServlet("/opciones")
public class OpcionesServlet extends HttpServlet {

    private final CatalogoPerfiles perfiles = new CatalogoPerfiles();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            req.setAttribute("grupos", CatalogoPerfiles.agrupar(perfiles.catalogoOpciones()));
        } catch (SQLException e) {
            throw Vista.errorBD(e);
        }
        Vista.mostrar(req, resp, "frmopciones");
    }
}
